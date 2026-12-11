import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'language_screen.dart';
import 'profile_setup_screen.dart';
import 'theme.dart';

const languageNames = {'en': 'English', 'hi': 'हिन्दी', 'mr': 'मराठी'};

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final p = s.profile!;
    final initials = p.name
        .split(' ')
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(title.toUpperCase(),
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: AppColors.muted)),
        );
    Widget kv(String k, String v) => ListTile(
          title: Text(k, style: const TextStyle(color: AppColors.muted)),
          trailing: Text(v.isEmpty ? '—' : v,
              style: const TextStyle(fontWeight: FontWeight.w600)),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(t.profile,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        Row(children: [
          Avatar(initials, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.name,
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w600)),
              Text(s.phone ?? '',
                  style:
                      const TextStyle(fontSize: 13, color: AppColors.muted)),
            ]),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => const ProfileSetupScreen(editing: true))),
            child: Text(t.edit),
          ),
        ]),
        section(t.work),
        Card(
          child: Column(children: [
            kv(t.company, p.company),
            kv(t.territory, p.territory),
            kv(t.employeeCode.replaceAll(RegExp(r'\s*\(.*\)'), ''),
                p.employeeCode),
          ]),
        ),
        section(t.settings),
        Card(
          child: Column(children: [
            ListTile(
              leading: const Icon(Icons.translate, color: AppColors.teal),
              title: Text(t.language),
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(languageNames[s.locale.languageCode] ?? '',
                    style: const TextStyle(color: AppColors.muted)),
                const Icon(Icons.chevron_right, color: AppColors.muted),
              ]),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const LanguageScreen())),
            ),
            SwitchListTile(
              title: Text(t.pushNotifications),
              value: s.pushNotifications,
              onChanged: s.setPush,
            ),
            SwitchListTile(
              title: Text(t.reminders),
              value: s.reminders,
              onChanged: s.setReminders,
            ),
          ]),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(children: [
            ListTile(
              title: Text(t.privacyPolicy),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => showDialog<void>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text(t.privacyPolicy),
                  content: Text(t.demoNotice),
                ),
              ),
            ),
            ListTile(
              title: Text(t.logout,
                  style: const TextStyle(
                      color: Color(0xFFB91C1C), fontWeight: FontWeight.w600)),
              onTap: s.logOut,
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Text(t.demoNotice,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }
}
