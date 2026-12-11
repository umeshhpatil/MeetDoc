import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

/// First-login details (PUT /mr/profile). Also used to edit the profile.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, this.editing = false});
  final bool editing;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name, _company, _territory, _code;

  @override
  void initState() {
    super.initState();
    final p = context.read<AppState>().profile;
    _name = TextEditingController(text: p?.name);
    _company = TextEditingController(text: p?.company);
    _territory = TextEditingController(text: p?.territory);
    _code = TextEditingController(text: p?.employeeCode);
  }

  @override
  void dispose() {
    for (final c in [_name, _company, _territory, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    context.read<AppState>().saveProfile(MrProfile(
          name: _name.text.trim(),
          company: _company.text.trim(),
          territory: _territory.text.trim(),
          employeeCode: _code.text.trim(),
        ));
    if (widget.editing) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String? req(String? v) =>
        (v == null || v.trim().isEmpty) ? t.requiredField : null;
    Widget field(TextEditingController c, String label,
            {bool required = true}) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TextFormField(
            controller: c,
            textCapitalization: TextCapitalization.words,
            validator: required ? req : null,
            decoration: InputDecoration(labelText: label),
          ),
        );
    return Scaffold(
      appBar: widget.editing ? AppBar() : null,
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(t.setupTitle,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(t.setupSub,
                  style:
                      const TextStyle(fontSize: 14, color: AppColors.muted)),
              const SizedBox(height: 24),
              field(_name, t.fullName),
              field(_company, t.company),
              field(_territory, t.territory),
              field(_code, t.employeeCode, required: false),
              const SizedBox(height: 12),
              FilledButton(
                  onPressed: _save,
                  child: Text(widget.editing ? t.save : t.continueLabel)),
            ],
          ),
        ),
      ),
    );
  }
}
