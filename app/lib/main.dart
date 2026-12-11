import 'dart:async';

import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app_state.dart';
import 'l10n/app_localizations.dart';
import 'ui/home_shell.dart';
import 'ui/login_screen.dart';
import 'ui/profile_setup_screen.dart';
import 'ui/theme.dart';

void main() {
  runApp(ChangeNotifierProvider(
    create: (_) => AppState(),
    child: const MeetDocApp(),
  ));
}

final messengerKey = GlobalKey<ScaffoldMessengerState>();

class MeetDocApp extends StatelessWidget {
  const MeetDocApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      title: 'MeetDoc',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: messengerKey,
      theme: buildTheme(),
      locale: state.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ],
      home: const _DemoEventListener(child: _Root()),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    if (!state.loggedIn) return const LoginScreen();
    if (state.profile == null) return const ProfileSetupScreen();
    return const HomeShell();
  }
}

/// Shows a snackbar when the pretend doctor answers a request, standing in
/// for the push notification of the real app.
class _DemoEventListener extends StatefulWidget {
  const _DemoEventListener({required this.child});
  final Widget child;

  @override
  State<_DemoEventListener> createState() => _DemoEventListenerState();
}

class _DemoEventListenerState extends State<_DemoEventListener> {
  StreamSubscription<DemoEvent>? _sub;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sub ??= context.read<AppState>().events.listen((e) {
      if (!mounted) return;
      final t = AppLocalizations.of(context);
      final text = e.kind == 'approved'
          ? t.doctorApproved(e.doctorName)
          : t.doctorSuggested(e.doctorName);
      messengerKey.currentState
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(text),
          behavior: SnackBarBehavior.floating,
        ));
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
