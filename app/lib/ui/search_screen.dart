import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../l10n/app_localizations.dart';
import 'doctor_screen.dart';
import 'theme.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  String? _area;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final results = s.search(_query, _area);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        Text(t.findDoctor,
            style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: t.searchHint,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          ChoiceChip(
            label: Text(t.allAreas),
            selected: _area == null,
            onSelected: (_) => setState(() => _area = null),
          ),
          for (final a in s.areas)
            ChoiceChip(
              label: Text(a),
              selected: _area == a,
              onSelected: (_) => setState(() => _area = a),
            ),
        ]),
        const SizedBox(height: 16),
        if (results.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(t.noResults,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted)),
          ),
        for (final d in results) _DoctorCard(d),
      ],
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard(this.d);
  final Doctor d;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final s = context.watch<AppState>();
    final next = d.acceptsMr ? s.nextOpen(d) : null;
    final String tail;
    final Color tailColor;
    if (!d.acceptsMr) {
      tail = t.notAccepting;
      tailColor = AppColors.muted;
    } else if (next == null) {
      tail = t.noOpenSlots;
      tailColor = AppColors.muted;
    } else {
      tail = t.nextOpen(fmtSlot(context, next.date, next.start));
      tailColor = AppColors.teal;
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Opacity(
        opacity: d.acceptsMr ? 1 : 0.6,
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: d.acceptsMr
                ? () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DoctorScreen(doctor: d)))
                : null,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(children: [
                Avatar(d.initials),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(d.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15)),
                        const SizedBox(height: 2),
                        Text('${d.specialty} · ${d.clinic}',
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.muted)),
                        Text('${d.address}, ${d.area}',
                            style: const TextStyle(
                                fontSize: 12, color: AppColors.muted)),
                        const SizedBox(height: 4),
                        Text(tail,
                            style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: tailColor)),
                      ]),
                ),
                if (d.acceptsMr)
                  const Icon(Icons.chevron_right, color: AppColors.muted),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
