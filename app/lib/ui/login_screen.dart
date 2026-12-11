import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'language_screen.dart';
import 'theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _consent = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  void _send() {
    final t = AppLocalizations.of(context);
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(() => _error = t.invalidPhone);
      return;
    }
    setState(() {
      _error = null;
      _codeSent = true;
    });
  }

  void _verify() {
    final t = AppLocalizations.of(context);
    if (_code.text.length != 6) {
      setState(() => _error = t.invalidCode);
      return;
    }
    if (!_consent) {
      setState(() => _error = t.consentNeeded);
      return;
    }
    final digits = _phone.text.replaceAll(RegExp(r'\D'), '');
    context.read<AppState>().logIn('+91 $digits');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(children: [
          const EarlyAccessBanner(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                Row(children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                        color: AppColors.teal,
                        borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.event_available,
                        color: Colors.white, size: 22),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(t.appTitle,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w700)),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const LanguageScreen())),
                    icon: const Icon(Icons.translate,
                        size: 18, color: AppColors.teal),
                    label: Text(t.language),
                  ),
                ]),
                const SizedBox(height: 32),
                Text(t.loginHeadline,
                    style: const TextStyle(
                        fontSize: 28,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const SizedBox(height: 8),
                Text(t.loginSub,
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.muted, height: 1.4)),
                const SizedBox(height: 28),
                TextField(
                  controller: _phone,
                  enabled: !_codeSent,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    labelText: t.mobileNumber,
                    prefixText: '+91  ',
                    counterText: '',
                  ),
                ),
                if (_codeSent) ...[
                  const SizedBox(height: 20),
                  Text(t.enterCode('+91 ${_phone.text}'),
                      style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _code,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 26,
                        letterSpacing: 12,
                        fontWeight: FontWeight.w600),
                    decoration: const InputDecoration(counterText: ''),
                  ),
                  const SizedBox(height: 6),
                  Text(t.demoCodeHint,
                      style: const TextStyle(
                          fontSize: 12, color: AppColors.muted)),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      onPressed: () => setState(() {
                        _codeSent = false;
                        _code.clear();
                      }),
                      child: Text(t.changeNumber),
                    ),
                  ),
                  CheckboxListTile(
                    value: _consent,
                    onChanged: (v) => setState(() => _consent = v ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    title: Text(t.consent,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.body)),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!,
                      style: const TextStyle(
                          color: Color(0xFFB91C1C), fontSize: 13)),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _codeSent ? _verify : _send,
                  child: Text(_codeSent ? t.verifyContinue : t.sendCode),
                ),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}
