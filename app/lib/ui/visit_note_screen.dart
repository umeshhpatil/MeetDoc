import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class VisitNoteScreen extends StatefulWidget {
  const VisitNoteScreen({super.key, required this.appointment});
  final Appointment appointment;

  @override
  State<VisitNoteScreen> createState() => _VisitNoteScreenState();
}

class _VisitNoteScreenState extends State<VisitNoteScreen> {
  bool _held = true;
  NoShowParty? _party;
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _save() {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    if (_held) {
      s.complete(widget.appointment, _note.text);
    } else {
      if (_party == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.chooseReason)));
        return;
      }
      s.noShow(widget.appointment, _party!, _note.text);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    final a = widget.appointment;
    final d = s.doctor(a.doctorId);

    Widget option(String label, bool selected, VoidCallback onTap,
            {IconData? icon}) =>
        Expanded(
          child: Material(
            color: selected ? AppColors.tealTint : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                  color: selected ? AppColors.teal : AppColors.border,
                  width: selected ? 2 : 1),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: onTap,
              child: SizedBox(
                height: 52,
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (selected) ...[
                        Icon(icon ?? Icons.check,
                            size: 18, color: AppColors.teal),
                        const SizedBox(width: 6),
                      ],
                      Text(label,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: selected
                                  ? AppColors.teal
                                  : AppColors.body)),
                    ]),
              ),
            ),
          ),
        );

    Widget reason(String label, NoShowParty p) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(
              _party == p ? Icons.radio_button_checked : Icons.radio_button_off,
              color: _party == p ? AppColors.teal : AppColors.muted),
          title: Text(label),
          onTap: () => setState(() => _party = p),
        );

    return Scaffold(
      appBar: AppBar(),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [
        Text(t.howDidItGo,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        Text('${d.name} · ${fmtSlot(context, a.date, a.start)}',
            style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 18),
        Row(children: [
          option(t.completed, _held, () => setState(() => _held = true)),
          const SizedBox(width: 10),
          option(t.notHeld, !_held, () => setState(() => _held = false)),
        ]),
        if (!_held) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.whyNotHeld,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted)),
                    reason(t.iCouldntMakeIt, NoShowParty.mr),
                    reason(t.doctorUnavailable, NoShowParty.doctor),
                  ]),
            ),
          ),
        ],
        const SizedBox(height: 18),
        Row(children: [
          Expanded(
              child: Text(t.visitNote,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600))),
          const Icon(Icons.lock_outline, size: 14, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(t.privateNote,
              style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
        const SizedBox(height: 8),
        TextField(
          controller: _note,
          minLines: 5,
          maxLines: 8,
          decoration: InputDecoration(hintText: t.noteHint),
        ),
        const SizedBox(height: 6),
        Text(t.noteHelp,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ]),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(onPressed: _save, child: Text(t.save)),
        ),
      ),
    );
  }
}
