import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';

class AppColors {
  static const teal = Color(0xFF0F766E);
  static const tealDark = Color(0xFF115E59);
  static const tealLight = Color(0xFFCCFBF1);
  static const tealTint = Color(0xFFF0FDFA);
  static const ink = Color(0xFF14202B);
  static const muted = Color(0xFF55606B);
  static const body = Color(0xFF3B4652);
  static const line = Color(0xFFE3E6EA);
  static const border = Color(0xFFCBD1D8);
  static const ground = Color(0xFFF5F6F8);
  static const amber = Color(0xFFB45309);
  static const blue = Color(0xFF1D4ED8);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.teal,
    primary: AppColors.teal,
    surface: Colors.white,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.ground,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.ground,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: shape,
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 44),
        foregroundColor: AppColors.body,
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: shape,
    ),
  );
}

// ---------- formatting ----------

String fmtTime(BuildContext context, DateTime d, int minutes) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.jm(locale).format(d.add(Duration(minutes: minutes)));
}

String fmtDay(BuildContext context, DateTime d) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat('EEE d MMM', locale).format(d);
}

String fmtSlot(BuildContext context, DateTime d, int minutes) =>
    '${fmtDay(context, d)}, ${fmtTime(context, d, minutes)}';

String fmtWeekday(BuildContext context, int weekday) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  // 2024-01-01 was a Monday.
  return DateFormat.E(locale).format(DateTime(2024, 1, weekday));
}

Future<void> openDirections(BuildContext context, Doctor d) async {
  final t = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final ok = await launchUrl(d.directionsUri,
      mode: LaunchMode.externalApplication);
  if (!ok) messenger.showSnackBar(SnackBar(content: Text(t.mapsError)));
}

// ---------- small shared widgets ----------

class StatusChip extends StatelessWidget {
  const StatusChip(this.label, this.bg, this.fg, {super.key});
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(99)),
        child: Text(label,
            style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.w600, color: fg)),
      );
}

StatusChip statusChip(BuildContext context, AppState s, Appointment a) {
  final t = AppLocalizations.of(context);
  if (s.isExpired(a)) {
    return StatusChip(t.statusExpired, AppColors.line, AppColors.body);
  }
  if (s.needsOutcome(a)) {
    return StatusChip(
        t.statusOutcome, const Color(0xFFFFEDD5), const Color(0xFF9A3412));
  }
  return switch (a.status) {
    VisitStatus.pending => StatusChip(
        t.statusPending, const Color(0xFFFEF3C7), const Color(0xFF92400E)),
    VisitStatus.approved => StatusChip(
        t.statusApproved, const Color(0xFFDCFCE7), const Color(0xFF166534)),
    VisitStatus.counterProposed => StatusChip(
        t.statusCounter, const Color(0xFFDBEAFE), const Color(0xFF1E40AF)),
    VisitStatus.declined =>
      StatusChip(t.statusDeclined, AppColors.line, AppColors.body),
    VisitStatus.cancelled =>
      StatusChip(t.statusCancelled, AppColors.line, AppColors.body),
    VisitStatus.completed => StatusChip(
        t.statusCompleted, const Color(0xFFDCFCE7), const Color(0xFF166534)),
    VisitStatus.noShow =>
      StatusChip(t.statusNoShow, AppColors.line, AppColors.body),
  };
}

class Avatar extends StatelessWidget {
  const Avatar(this.initials, {super.key, this.size = 48});
  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            color: AppColors.tealLight,
            borderRadius: BorderRadius.circular(size * 0.3)),
        child: Text(initials,
            style: TextStyle(
                color: AppColors.tealDark,
                fontWeight: FontWeight.w700,
                fontSize: size * 0.36)),
      );
}

class EarlyAccessBanner extends StatelessWidget {
  const EarlyAccessBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Container(
      width: double.infinity,
      color: AppColors.ink,
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(t.earlyAccess,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 11)),
    );
  }
}
