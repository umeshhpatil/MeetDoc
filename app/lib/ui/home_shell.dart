import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'theme.dart';
import 'visit_note_screen.dart';
import 'visits_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pages = [
      TodayScreen(onFindDoctor: () => setState(() => _tab = 1),
          onOpenVisits: () => setState(() => _tab = 2)),
      const SearchScreen(),
      const VisitsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const EarlyAccessBanner(),
          Expanded(child: IndexedStack(index: _tab, children: pages)),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: Colors.white,
        indicatorColor: AppColors.tealLight,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.calendar_today_outlined),
              selectedIcon: const Icon(Icons.calendar_today),
              label: t.navToday),
          NavigationDestination(
              icon: const Icon(Icons.search), label: t.navSearch),
          NavigationDestination(
              icon: const Icon(Icons.list_alt_outlined),
              selectedIcon: const Icon(Icons.list_alt),
              label: t.navVisits),
          NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: t.navProfile),
        ],
      ),
    );
  }
}

class TodayScreen extends StatelessWidget {
  const TodayScreen(
      {super.key, required this.onFindDoctor, required this.onOpenVisits});
  final VoidCallback onFindDoctor;
  final VoidCallback onOpenVisits;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final plan = s.todaysPlan;
    final outcome = s.outcomeNeeded;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text('${fmtDay(context, s.today)} · Kothrud',
            style: const TextStyle(
                fontSize: 13,
                color: AppColors.muted,
                fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(t.todaysPlan,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        Text(t.planSummary(plan.length, s.pendingCount),
            style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 16),
        if (outcome.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              border: Border.all(color: const Color(0xFFFED7AA)),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(children: [
              const Icon(Icons.schedule, color: AppColors.amber),
              const SizedBox(width: 12),
              Expanded(
                  child: Text(t.outcomePrompt(outcome.length),
                      style: const TextStyle(fontSize: 13))),
              FilledButton(
                style: FilledButton.styleFrom(
                    backgroundColor: AppColors.amber,
                    minimumSize: const Size(64, 44)),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => VisitNoteScreen(appointment: outcome.first))),
                child: Text(t.mark),
              ),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        if (plan.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
                Text(t.noVisitsToday,
                    style: const TextStyle(color: AppColors.muted)),
                const SizedBox(height: 12),
                FilledButton(onPressed: onFindDoctor, child: Text(t.findDoctor)),
              ]),
            ),
          ),
        for (final a in plan) _PlanItem(a),
      ],
    );
  }
}

class _PlanItem extends StatelessWidget {
  const _PlanItem(this.a);
  final Appointment a;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.read<AppState>();
    final d = s.doctor(a.doctorId);
    final time = fmtTime(context, a.date, a.start);
    final upcoming = a.startsAt.isAfter(s.now);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 64,
          child: Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Text(time,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, fontSize: 14)),
          ),
        ),
        Expanded(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 8, 4),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(d.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15))),
                      statusChip(context, s, a),
                      const SizedBox(width: 8),
                    ]),
                    const SizedBox(height: 4),
                    Text('${d.specialty} · ${d.clinic}',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.muted)),
                    if (upcoming && s.reminders) ...[
                      const SizedBox(height: 4),
                      Text(
                          t.reminderAt(
                              fmtTime(context, a.date, a.start - 60)),
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.teal,
                              fontWeight: FontWeight.w500)),
                    ],
                    Row(children: [
                      TextButton.icon(
                        style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(44, 44)),
                        onPressed: () => openDirections(context, d),
                        icon: const Icon(Icons.directions, size: 18),
                        label: Text(t.directions),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(t.slotLength(a.end - a.start),
                            textAlign: TextAlign.right,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.muted)),
                      ),
                      const SizedBox(width: 8),
                    ]),
                  ]),
            ),
          ),
        ),
      ]),
    );
  }
}
