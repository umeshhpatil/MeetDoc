import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';
import 'visit_note_screen.dart';

enum _Filter { all, action, pending, confirmed, past }

class VisitsScreen extends StatefulWidget {
  const VisitsScreen({super.key});

  @override
  State<VisitsScreen> createState() => _VisitsScreenState();
}

class _VisitsScreenState extends State<VisitsScreen> {
  _Filter _filter = _Filter.all;

  bool _needsAction(AppState s, Appointment a) =>
      a.status == VisitStatus.counterProposed || s.needsOutcome(a);

  bool _isPast(AppState s, Appointment a) =>
      s.isExpired(a) ||
      const {
        VisitStatus.declined,
        VisitStatus.cancelled,
        VisitStatus.completed,
        VisitStatus.noShow,
      }.contains(a.status);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final list = s.appointments.where((a) {
      return switch (_filter) {
        _Filter.all => true,
        _Filter.action => _needsAction(s, a),
        _Filter.pending =>
          a.status == VisitStatus.pending && !s.isExpired(a),
        _Filter.confirmed =>
          a.status == VisitStatus.approved && !s.needsOutcome(a),
        _Filter.past => _isPast(s, a),
      };
    }).toList()
      ..sort((a, b) {
        // Things to act on first, then upcoming, then past (newest first).
        int rank(Appointment x) =>
            _needsAction(s, x) ? 0 : (_isPast(s, x) ? 2 : 1);
        final r = rank(a).compareTo(rank(b));
        if (r != 0) return r;
        return rank(a) == 2
            ? b.startsAt.compareTo(a.startsAt)
            : a.startsAt.compareTo(b.startsAt);
      });
    final actionCount = s.appointments.where((a) => _needsAction(s, a)).length;
    final labels = {
      _Filter.all: t.filterAll,
      _Filter.action: '${t.filterAction} · $actionCount',
      _Filter.pending: t.filterPending,
      _Filter.confirmed: t.filterConfirmed,
      _Filter.past: t.filterPast,
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(t.myVisits,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final f in _Filter.values)
            ChoiceChip(
              label: Text(labels[f]!),
              selected: _filter == f,
              onSelected: (_) => setState(() => _filter = f),
            ),
        ]),
        const SizedBox(height: 14),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(t.noVisits,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
          ),
        for (final a in list) _VisitCard(a),
      ],
    );
  }
}

class _VisitCard extends StatelessWidget {
  const _VisitCard(this.a);
  final Appointment a;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final d = s.doctor(a.doctorId);
    final slot = fmtSlot(context, a.date, a.start);
    final children = <Widget>[
      Row(children: [
        Expanded(
            child: Text(d.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 15))),
        statusChip(context, s, a),
      ]),
      const SizedBox(height: 4),
    ];

    if (a.status == VisitStatus.counterProposed) {
      children.addAll([
        Text(t.youAsked(slot),
            style: const TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                decoration: TextDecoration.lineThrough)),
        Text(t.doctorSuggests(fmtSlot(context, a.proposedDate!, a.proposedStart!)),
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
              child: OutlinedButton(
                  onPressed: () => s.rejectProposal(a), child: Text(t.reject))),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  minimumSize: const Size(64, 44)),
              onPressed: () {
                if (!s.acceptProposal(a)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t.proposalTaken)));
                }
              },
              child: Text(t.acceptNewTime),
            ),
          ),
        ]),
      ]);
    } else {
      children.add(Text('$slot · ${d.clinic}',
          style: const TextStyle(fontSize: 13, color: AppColors.muted)));
      if (a.declineReason != null && a.status == VisitStatus.declined) {
        children.add(Text('"${a.declineReason}"',
            style: const TextStyle(fontSize: 13, color: AppColors.muted)));
      }
      if (a.note != null) {
        children.add(Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(a.note!,
              style: const TextStyle(fontSize: 13, color: AppColors.body)),
        ));
      }
      if (s.needsOutcome(a)) {
        children.addAll([
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 44)),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => VisitNoteScreen(appointment: a))),
              child: Text(t.howDidItGo),
            ),
          ),
        ]);
      } else if (a.status == VisitStatus.pending && !s.isExpired(a)) {
        children.add(Row(children: [
          Expanded(
              child: Text(t.expiresNote,
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.muted))),
          TextButton(
              onPressed: () => _confirmCancel(context, s), child: Text(t.cancel)),
        ]));
      } else if (a.status == VisitStatus.approved) {
        children.add(Row(children: [
          TextButton.icon(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => openDirections(context, d),
            icon: const Icon(Icons.directions, size: 18),
            label: Text(t.directions),
          ),
          const Spacer(),
          TextButton(
              onPressed: () => _confirmCancel(context, s), child: Text(t.cancel)),
        ]));
      }
    }

    final highlight = a.status == VisitStatus.counterProposed
        ? const Color(0xFFBFDBFE)
        : s.needsOutcome(a)
            ? const Color(0xFFFED7AA)
            : Colors.transparent;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: highlight)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children),
        ),
      ),
    );
  }

  Future<void> _confirmCancel(BuildContext context, AppState s) async {
    final t = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.cancelVisitQ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false), child: Text(t.keep)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true), child: Text(t.cancel)),
        ],
      ),
    );
    if (yes == true) s.cancel(a);
  }
}
