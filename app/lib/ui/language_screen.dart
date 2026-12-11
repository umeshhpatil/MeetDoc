import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  static const _options = [
    ('en', 'English', 'English'),
    ('hi', 'हिन्दी', 'Hindi'),
    ('mr', 'मराठी', 'Marathi'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text('${t.language} · भाषा')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(t.languageSub,
            style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 14),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (final (code, native, english) in _options)
              ListTile(
                minTileHeight: 60,
                selected: s.locale.languageCode == code,
                selectedTileColor: AppColors.tealTint,
                title: Text(native,
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink)),
                subtitle: Text(english),
                trailing: s.locale.languageCode == code
                    ? const Icon(Icons.check, color: AppColors.teal)
                    : null,
                onTap: () => s.setLocale(Locale(code)),
              ),
          ]),
        ),
        const SizedBox(height: 10),
        Text(t.moreLanguages,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 4),
        Text(t.namesStay,
            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ]),
    );
  }
}
