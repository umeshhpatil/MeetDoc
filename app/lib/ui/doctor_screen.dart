import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

/// Doctor detail and slot picker (GET /doctors/{id}/slots).
class DoctorScreen extends StatefulWidget {
  const DoctorScreen({super.key, required this.doctor});
  final Doctor doctor;

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  DateTime? _day;
  int? _slot;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final d = widget.doctor;
    final days = s.mrDays(d);
    _day ??= days.firstWhere((day) => s.openSlots(d, day).isNotEmpty,
        orElse: () => days.isEmpty ? s.today : days.first);
    final day = _day!;
    if (_slot != null && !s.isOpen(d, day, _slot!)) _slot = null;

    final hoursText = [
      for (final e in (d.hours.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key))))
        fmtWeekday(context, e.key)
    ].join(', ');
    final r = d.hours.values.first.first;

    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.white),
      body: ListView(padding: EdgeInsets.zero, children: [
        Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Avatar(d.initials, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(d.name,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w700)),
                      Text('${d.specialty} · ${d.clinic}',
                          style: const TextStyle(
                              fontSize: 13, color: AppColors.muted)),
                      Text('${d.address}, ${d.area}',
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.muted)),
                    ]),
              ),
            ]),
            TextButton.icon(
              style: TextButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () => openDirections(context, d),
              icon: const Icon(Icons.directions, size: 18),
              label: Text('${t.directions} · Google Maps'),
            ),
            Wrap(spacing: 8, runSpacing: 8, children: [
              _Pill(
                  '$hoursText · ${fmtTime(context, s.today, r.start)}–${fmtTime(context, s.today, r.end)}'),
              _Pill(t.slotMinutes(d.slotMinutes)),
              if (d.verified)
                _Pill(t.verified,
                    bg: const Color(0xFFDCFCE7), fg: const Color(0xFF166534)),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.pickDay,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            SizedBox(
              height: 68,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: days.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, i) => _DayButton(
                  day: days[i],
                  selected: days[i] == day,
                  label: s.isBlocked(d, days[i])
                      ? t.dayBlocked
                      : s.isFull(d, days[i])
                          ? t.dayFull
                          : null,
                  onTap: () => setState(() {
                    _day = days[i];
                    _slot = null;
                  }),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(
                child: Text(fmtDay(context, day),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              Text(t.visitsTaken(s.approvedOn(d, day), d.maxPerDay),
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.muted)),
            ]),
            const SizedBox(height: 10),
            _slotGrid(context, s, d, day),
            const SizedBox(height: 10),
            Row(children: [
              _legendBox(Colors.white, AppColors.border),
              Text(' ${t.legendOpen}    ',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              _legendBox(AppColors.line, AppColors.line),
              Text(' ${t.legendTaken}',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ]),
          ]),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            if (_slot != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                    t.heldNote(fmtDay(context, day),
                        '${fmtTime(context, day, _slot!)}–${fmtTime(context, day, _slot! + d.slotMinutes)}'),
                    style: const TextStyle(fontSize: 13, color: AppColors.body)),
              ),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _slot == null
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ConfirmScreen(
                            doctor: d, date: day, start: _slot!))),
                child: Text(_slot == null ? t.selectSlot : t.requestSlot),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _slotGrid(BuildContext context, AppState s, Doctor d, DateTime day) {
    final t = AppLocalizations.of(context);
    final slots = s.allSlots(d, day);
    if (slots.isEmpty || s.openSlots(d, day).isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(t.noSlotsDay,
            style: const TextStyle(color: AppColors.muted)),
      );
    }
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.4,
      children: [
        for (final m in slots)
          _SlotButton(
            label: fmtTime(context, day, m),
            open: s.isOpen(d, day, m),
            selected: _slot == m,
            onTap: () => setState(() => _slot = m),
          ),
      ],
    );
  }

  Widget _legendBox(Color fill, Color border) => Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
            color: fill,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(3)),
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text,
      {this.bg = const Color(0xFFF1F5F9), this.fg = AppColors.body});
  final String text;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration:
            BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(text,
            style: TextStyle(
                fontSize: 12, fontWeight: FontWeight.w500, color: fg)),
      );
}

class _DayButton extends StatelessWidget {
  const _DayButton(
      {required this.day,
      required this.selected,
      required this.onTap,
      this.label});
  final DateTime day;
  final bool selected;
  final VoidCallback onTap;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final weekday = fmtWeekday(context, day.weekday);
    final num = day.day.toString();
    final fg = selected ? Colors.white : AppColors.ink;
    return Material(
      color: selected
          ? AppColors.teal
          : (label != null ? AppColors.line : Colors.white),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: selected ? AppColors.teal : AppColors.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          width: 64,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(weekday,
                locale: Locale(locale),
                style: TextStyle(
                    fontSize: 12,
                    color: selected ? AppColors.tealLight : AppColors.muted)),
            Text(num,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w600, color: fg)),
            if (label != null)
              Text(label!,
                  style: TextStyle(
                      fontSize: 10,
                      color: selected ? Colors.white : AppColors.muted)),
          ]),
        ),
      ),
    );
  }
}

class _SlotButton extends StatelessWidget {
  const _SlotButton(
      {required this.label,
      required this.open,
      required this.selected,
      required this.onTap});
  final String label;
  final bool open;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!open) {
      return Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.line, borderRadius: BorderRadius.circular(10)),
        child: Text(label,
            style: const TextStyle(
                color: AppColors.muted,
                decoration: TextDecoration.lineThrough)),
      );
    }
    return Material(
      color: selected ? AppColors.tealTint : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
            color: selected ? AppColors.teal : AppColors.border,
            width: selected ? 2 : 1),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Center(
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? AppColors.teal : AppColors.ink)),
        ),
      ),
    );
  }
}

class ConfirmScreen extends StatelessWidget {
  const ConfirmScreen(
      {super.key,
      required this.doctor,
      required this.date,
      required this.start});
  final Doctor doctor;
  final DateTime date;
  final int start;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final d = doctor;
    final time =
        '${fmtTime(context, date, start)} – ${fmtTime(context, date, start + d.slotMinutes)}';
    Widget row(String k, Widget v) => Container(
          decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFEEF0F3)))),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(children: [
            Text(k, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(width: 12),
            Expanded(
                child: Align(alignment: Alignment.centerRight, child: v)),
          ]),
        );
    Widget step(int n, String title, String body) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.tealLight,
                child: Text('$n',
                    style: const TextStyle(
                        color: AppColors.tealDark,
                        fontWeight: FontWeight.w700,
                        fontSize: 13))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(body,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.muted)),
                  ]),
            ),
          ]),
        );
    const bold = TextStyle(fontWeight: FontWeight.w600);
    return Scaffold(
      appBar: AppBar(title: Text(t.confirmRequest)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Column(children: [
              Row(children: [
                Avatar(d.initials),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 16)),
                        Text('${d.specialty} · ${d.clinic}',
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.muted)),
                      ]),
                ),
              ]),
              const SizedBox(height: 12),
              row(t.dateLabel, Text(fmtDay(context, date), style: bold)),
              row(t.timeLabel, Text(time, style: bold)),
              row(
                t.clinicLabel,
                TextButton.icon(
                  style: TextButton.styleFrom(padding: EdgeInsets.zero),
                  onPressed: () => openDirections(context, d),
                  icon: const Icon(Icons.directions, size: 16),
                  label: Text('${d.address}, ${d.area}'),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.whatNext,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, fontSize: 15)),
                  step(1, t.step1Title, t.step1Body),
                  step(2, t.step2Title, t.step2Body),
                  step(3, t.step3Title(fmtTime(context, date, start)),
                      t.step3Body),
                ]),
          ),
        ),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () {
              final s = context.read<AppState>();
              final messenger = ScaffoldMessenger.of(context);
              final nav = Navigator.of(context);
              final a = s.request(d, date, start);
              if (a == null) {
                messenger.showSnackBar(
                    SnackBar(content: Text(t.slotJustTaken)));
                nav.pop();
                return;
              }
              messenger.showSnackBar(
                  SnackBar(content: Text(t.requestSent(d.name))));
              nav.popUntil((r) => r.isFirst);
            },
            child: Text(t.sendRequest),
          ),
        ),
      ),
    );
  }
}
