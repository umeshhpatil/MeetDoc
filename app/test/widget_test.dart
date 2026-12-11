import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meetdoc/app_state.dart';
import 'package:meetdoc/main.dart';
import 'package:provider/provider.dart';

void main() {
  // Wednesday 9 Dec 2026, 10:00.
  DateTime clock() => DateTime(2026, 12, 9, 10);

  group('slot rules', () {
    test('slots come from doctor hours in slot-length steps', () {
      final s = AppState(clock: clock);
      final d = s.doctor('kulkarni'); // Mon/Wed/Fri 11:30-12:30, 10 min
      final slots = s.allSlots(d, s.today);
      expect(slots.first, 11 * 60 + 30);
      expect(slots.length, 6);
      // 11:40 is held by the seeded approved visit.
      expect(s.isOpen(d, s.today, 11 * 60 + 40), isFalse);
      expect(s.isOpen(d, s.today, 11 * 60 + 50), isTrue);
    });

    test('a request holds the slot; cancelling releases it', () {
      final s = AppState(clock: clock);
      final d = s.doctor('kulkarni');
      final a = s.request(d, s.today, 11 * 60 + 50)!;
      expect(s.isOpen(d, s.today, 11 * 60 + 50), isFalse);
      expect(s.request(d, s.today, 11 * 60 + 50), isNull);
      s.cancel(a);
      expect(s.isOpen(d, s.today, 11 * 60 + 50), isTrue);
    });

    test('past times, blocked days and doctors not accepting are closed', () {
      final s = AppState(clock: () => DateTime(2026, 12, 9, 12));
      final d = s.doctor('kulkarni');
      expect(s.isOpen(d, s.today, 11 * 60 + 50), isFalse);
      final apte = s.doctor('apte');
      expect(s.nextOpen(apte), isNull);
      final joshi = s.doctor('joshi');
      final blocked = joshi.blocks.first;
      expect(s.openSlots(joshi, blocked), isEmpty);
    });

    test('daily cap closes the day', () {
      final s = AppState(clock: clock);
      final d = s.doctor('kulkarni'); // max 4
      for (final m in [11 * 60 + 30, 11 * 60 + 50, 12 * 60]) {
        s.request(d, s.today, m)!.status = VisitStatus.approved;
      }
      expect(s.isFull(d, s.today), isTrue);
      expect(s.openSlots(d, s.today), isEmpty);
    });

    test('accepting a suggested time that was taken declines it', () {
      final s = AppState(clock: clock);
      final p = s.appointments
          .firstWhere((a) => a.status == VisitStatus.counterProposed);
      final d = s.doctor(p.doctorId);
      s.request(d, p.proposedDate!, p.proposedStart!);
      expect(s.acceptProposal(p), isFalse);
      expect(p.status, VisitStatus.declined);
    });

    test('pretend doctor approves after the reply delay', () async {
      final s = AppState(clock: clock)..replyDelay = Duration.zero;
      final d = s.doctor('deshpande');
      final a = s.request(d, s.today.add(const Duration(days: 1)), 16 * 60)!;
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(a.status, VisitStatus.approved);
    });
  });

  testWidgets('login then profile then home', (tester) async {
    // A typical Android phone screen.
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => AppState(clock: clock),
      child: const MeetDocApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Send code'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '9822041736');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '123456');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.text('Verify and continue'));
    await tester.pumpAndSettle();
    expect(find.text('About you'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Rahul Mehta');
    await tester.enterText(fields.at(1), 'Acme Pharma');
    await tester.enterText(fields.at(2), 'Pune West');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text("Today's plan"), findsOneWidget);
    expect(find.text('Dr. Sameer Joshi'), findsOneWidget);
  });
}
