// Early-access build: all data lives on the phone and resets when the app
// is closed. Later this class is replaced by calls to the Laravel API; the
// slot rules below mirror the server rules in MeetDoc-MVP.md section 6.

import 'dart:async';

import 'package:material_ui/material_ui.dart';

enum VisitStatus {
  pending,
  approved,
  counterProposed,
  declined,
  cancelled,
  completed,
  noShow,
}

enum NoShowParty { mr, doctor }

/// A time range in minutes after midnight, e.g. 14:00-15:00 = 840-900.
class TimeRange {
  const TimeRange(this.start, this.end);
  final int start;
  final int end;
}

class Doctor {
  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.clinic,
    required this.address,
    required this.area,
    required this.lat,
    required this.lng,
    required this.slotMinutes,
    required this.maxPerDay,
    required this.hours,
    this.acceptsMr = true,
    this.verified = true,
    Set<DateTime>? blocks,
  }) : blocks = blocks ?? {};

  final String id;
  final String name;
  final String specialty;
  final String clinic;
  final String address;
  final String area;
  final String city = 'Pune';
  final double lat;
  final double lng;
  final int slotMinutes;
  final int maxPerDay;

  /// Weekday (DateTime.monday..sunday) to MR visiting hours.
  final Map<int, List<TimeRange>> hours;
  final bool acceptsMr;
  final bool verified;
  final Set<DateTime> blocks;

  String get initials {
    final parts = name.replaceFirst('Dr. ', '').split(' ');
    return parts.take(2).map((p) => p[0]).join();
  }

  Uri get directionsUri => Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
}

class Appointment {
  Appointment({
    required this.id,
    required this.doctorId,
    required this.date,
    required this.start,
    required this.end,
    required this.status,
    this.proposedDate,
    this.proposedStart,
    this.proposedEnd,
    this.declineReason,
  });

  final String id;
  final String doctorId;
  DateTime date;
  int start;
  int end;
  VisitStatus status;
  DateTime? proposedDate;
  int? proposedStart;
  int? proposedEnd;
  String? declineReason;
  NoShowParty? noShowParty;
  String? note;

  /// Holds a slot only while pending or approved (spec section 6).
  bool get holdsSlot =>
      status == VisitStatus.pending || status == VisitStatus.approved;

  DateTime get startsAt => date.add(Duration(minutes: start));
  DateTime get endsAt => date.add(Duration(minutes: end));
}

class MrProfile {
  MrProfile({
    required this.name,
    required this.company,
    required this.territory,
    this.employeeCode = '',
  });
  String name;
  String company;
  String territory;
  String employeeCode;
}

/// What happened in the background, for the snackbar listener in main.dart.
class DemoEvent {
  DemoEvent(this.kind, this.doctorName);
  final String kind; // 'approved' | 'suggested'
  final String doctorName;
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class AppState extends ChangeNotifier {
  AppState({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  DateTime get now => _clock();
  DateTime get today => dateOnly(now);

  // ---------- session ----------
  Locale locale = const Locale('en');
  String? phone;
  MrProfile? profile;
  bool pushNotifications = true;
  bool reminders = true;

  bool get loggedIn => phone != null;

  void setLocale(Locale l) {
    locale = l;
    notifyListeners();
  }

  void logIn(String number) {
    phone = number;
    notifyListeners();
  }

  void saveProfile(MrProfile p) {
    profile = p;
    notifyListeners();
  }

  void logOut() {
    phone = null;
    profile = null;
    notifyListeners();
  }

  void setPush(bool v) {
    pushNotifications = v;
    notifyListeners();
  }

  void setReminders(bool v) {
    reminders = v;
    notifyListeners();
  }

  // ---------- data ----------
  final List<Doctor> doctors = [];
  final List<Appointment> appointments = [];
  final _events = StreamController<DemoEvent>.broadcast();
  Stream<DemoEvent> get events => _events.stream;
  int _nextId = 100;

  /// How long the pretend doctor takes to answer a request.
  Duration replyDelay = const Duration(seconds: 6);

  Doctor doctor(String id) => doctors.firstWhere((d) => d.id == id);

  /// Pending requests whose slot has started are treated as expired.
  bool isExpired(Appointment a) =>
      a.status == VisitStatus.pending && !a.startsAt.isAfter(now);

  /// Approved visits whose slot has started need an outcome from the MR.
  bool needsOutcome(Appointment a) =>
      a.status == VisitStatus.approved && !a.startsAt.isAfter(now);

  List<Appointment> get todaysPlan {
    final list = appointments
        .where((a) => a.status == VisitStatus.approved && a.date == today)
        .toList()
      ..sort((a, b) => a.start.compareTo(b.start));
    return list;
  }

  int get pendingCount => appointments
      .where((a) => a.status == VisitStatus.pending && !isExpired(a))
      .length;

  List<Appointment> get outcomeNeeded =>
      appointments.where(needsOutcome).toList();

  int approvedOn(Doctor d, DateTime date) => appointments
      .where((a) =>
          a.doctorId == d.id &&
          a.date == date &&
          (a.status == VisitStatus.approved ||
              a.status == VisitStatus.completed))
      .length;

  bool isBlocked(Doctor d, DateTime date) => d.blocks.contains(date);

  bool isFull(Doctor d, DateTime date) => approvedOn(d, date) >= d.maxPerDay;

  /// Every slot start on [date] from the doctor's hours, open or not.
  List<int> allSlots(Doctor d, DateTime date) {
    final ranges = d.hours[date.weekday] ?? const [];
    final out = <int>[];
    for (final r in ranges) {
      for (var m = r.start; m + d.slotMinutes <= r.end; m += d.slotMinutes) {
        out.add(m);
      }
    }
    return out;
  }

  /// Doctor hours minus held appointments, blocks, the daily cap and past
  /// times. Mirrors GET /doctors/{id}/slots.
  bool isOpen(Doctor d, DateTime date, int start) {
    if (!d.acceptsMr || isBlocked(d, date) || isFull(d, date)) return false;
    if (!date.add(Duration(minutes: start)).isAfter(now)) return false;
    return !appointments.any((a) =>
        a.doctorId == d.id && a.date == date && a.start == start && a.holdsSlot);
  }

  List<int> openSlots(Doctor d, DateTime date) =>
      allSlots(d, date).where((s) => isOpen(d, date, s)).toList();

  /// Days in the next two weeks on which the doctor sees MRs.
  List<DateTime> mrDays(Doctor d, {int days = 14}) => [
        for (var i = 0; i < days; i++) today.add(Duration(days: i)),
      ].where((day) => (d.hours[day.weekday] ?? const []).isNotEmpty).toList();

  ({DateTime date, int start})? nextOpen(Doctor d) {
    for (final day in mrDays(d)) {
      final open = openSlots(d, day);
      if (open.isNotEmpty) return (date: day, start: open.first);
    }
    return null;
  }

  List<Doctor> search(String query, String? area) {
    final q = query.trim().toLowerCase();
    return doctors.where((d) {
      if (area != null && d.area != area) return false;
      if (q.isEmpty) return true;
      return d.name.toLowerCase().contains(q) ||
          d.specialty.toLowerCase().contains(q) ||
          d.clinic.toLowerCase().contains(q) ||
          d.area.toLowerCase().contains(q);
    }).toList()
      ..sort((a, b) => (b.acceptsMr ? 1 : 0) - (a.acceptsMr ? 1 : 0));
  }

  List<String> get areas => doctors.map((d) => d.area).toSet().toList()..sort();

  // ---------- actions (PATCH /appointments/{id}) ----------

  /// Returns null if the slot was taken in the meantime.
  Appointment? request(Doctor d, DateTime date, int start) {
    if (!isOpen(d, date, start)) return null;
    final a = Appointment(
      id: '${_nextId++}',
      doctorId: d.id,
      date: date,
      start: start,
      end: start + d.slotMinutes,
      status: VisitStatus.pending,
    );
    appointments.add(a);
    notifyListeners();
    Timer(replyDelay, () => _pretendDoctorReplies(a));
    return a;
  }

  /// Early access only: the doctor side is not built yet, so a pretend
  /// doctor answers. Dr. Bhide suggests another time; everyone else approves.
  void _pretendDoctorReplies(Appointment a) {
    if (a.status != VisitStatus.pending) return;
    final d = doctor(a.doctorId);
    if (d.id == 'bhide') {
      final alt = _laterOpenSlot(d, a);
      if (alt != null) {
        a.status = VisitStatus.counterProposed;
        a.proposedDate = alt.date;
        a.proposedStart = alt.start;
        a.proposedEnd = alt.start + d.slotMinutes;
        _events.add(DemoEvent('suggested', d.name));
        notifyListeners();
        return;
      }
    }
    if (isFull(d, a.date)) {
      a.status = VisitStatus.declined;
      a.declineReason = 'Day is full';
    } else {
      a.status = VisitStatus.approved;
      _events.add(DemoEvent('approved', d.name));
    }
    notifyListeners();
  }

  ({DateTime date, int start})? _laterOpenSlot(Doctor d, Appointment a) {
    for (final day in mrDays(d)) {
      if (!day.isAfter(a.date)) continue;
      final open = openSlots(d, day);
      if (open.isNotEmpty) return (date: day, start: open.first);
    }
    return null;
  }

  void cancel(Appointment a) {
    a.status = VisitStatus.cancelled;
    notifyListeners();
  }

  /// Returns false if the suggested time is no longer free (spec section 6).
  bool acceptProposal(Appointment a) {
    final d = doctor(a.doctorId);
    final date = a.proposedDate!;
    final start = a.proposedStart!;
    // The original slot is already released, so only the new one matters.
    if (!isOpen(d, date, start)) {
      a.status = VisitStatus.declined;
      a.declineReason = 'Suggested time was taken';
      notifyListeners();
      return false;
    }
    a
      ..date = date
      ..start = start
      ..end = a.proposedEnd!
      ..status = VisitStatus.approved;
    notifyListeners();
    return true;
  }

  void rejectProposal(Appointment a) {
    a.status = VisitStatus.declined;
    notifyListeners();
  }

  void complete(Appointment a, String note) {
    a.status = VisitStatus.completed;
    a.note = note.trim().isEmpty ? null : note.trim();
    notifyListeners();
  }

  void noShow(Appointment a, NoShowParty party, String note) {
    a.status = VisitStatus.noShow;
    a.noShowParty = party;
    a.note = note.trim().isEmpty ? null : note.trim();
    notifyListeners();
  }

  @override
  void dispose() {
    _events.close();
    super.dispose();
  }

  // ---------- demo data (Kothrud, Pune) ----------
  void _seed() {
    const tue = DateTime.tuesday, thu = DateTime.thursday;
    const mon = DateTime.monday, wed = DateTime.wednesday;
    const fri = DateTime.friday, sat = DateTime.saturday;
    Map<int, List<TimeRange>> on(List<int> days, int from, int to) =>
        {for (final d in days) d: [TimeRange(from, to)]};

    doctors.addAll([
      Doctor(
          id: 'joshi',
          name: 'Dr. Sameer Joshi',
          specialty: 'Cardiologist',
          clinic: 'Joshi Heart Care',
          address: 'Paud Road',
          area: 'Kothrud',
          lat: 18.5074,
          lng: 73.8077,
          slotMinutes: 10,
          maxPerDay: 6,
          hours: on([tue, thu, sat], 14 * 60, 15 * 60)),
      Doctor(
          id: 'kulkarni',
          name: 'Dr. Anjali Kulkarni',
          specialty: 'Paediatrician',
          clinic: 'Sai Child Clinic',
          address: 'Karve Road',
          area: 'Kothrud',
          lat: 18.5051,
          lng: 73.8165,
          slotMinutes: 10,
          maxPerDay: 4,
          hours: on([mon, wed, fri], 11 * 60 + 30, 12 * 60 + 30)),
      Doctor(
          id: 'deshpande',
          name: 'Dr. Meera Deshpande',
          specialty: 'General Physician',
          clinic: 'Deshpande Clinic',
          address: 'Mayur Colony',
          area: 'Kothrud',
          lat: 18.5110,
          lng: 73.8050,
          slotMinutes: 15,
          maxPerDay: 4,
          hours: on([mon, tue, wed, thu, fri, sat], 16 * 60, 17 * 60)),
      Doctor(
          id: 'bhide',
          name: 'Dr. Aparna Bhide',
          specialty: 'Cardiologist',
          clinic: 'Lifeline Clinic',
          address: 'Karve Nagar',
          area: 'Karve Nagar',
          lat: 18.4900,
          lng: 73.8190,
          slotMinutes: 10,
          maxPerDay: 6,
          hours: on([mon, wed, fri, sat], 17 * 60 + 30, 18 * 60 + 30)),
      Doctor(
          id: 'sayyed',
          name: 'Dr. Imran Sayyed',
          specialty: 'Physician',
          clinic: 'Sayyed Clinic',
          address: 'Kothrud Depot',
          area: 'Kothrud',
          lat: 18.5030,
          lng: 73.7950,
          slotMinutes: 5,
          maxPerDay: 8,
          hours: on([mon, wed, sat], 13 * 60, 14 * 60)),
      Doctor(
          id: 'rao',
          name: 'Dr. Kavita Rao',
          specialty: 'Dermatologist',
          clinic: 'Rao Skin Clinic',
          address: 'Bhusari Colony',
          area: 'Kothrud',
          lat: 18.5080,
          lng: 73.7880,
          slotMinutes: 10,
          maxPerDay: 5,
          hours: on([tue, thu, sat], 15 * 60, 16 * 60)),
      Doctor(
          id: 'patil',
          name: 'Dr. Rohan Patil',
          specialty: 'Orthopaedic',
          clinic: 'Patil Bone & Joint',
          address: 'Erandwane',
          area: 'Erandwane',
          lat: 18.5100,
          lng: 73.8300,
          slotMinutes: 15,
          maxPerDay: 4,
          hours: on([mon, tue, wed, thu, fri], 12 * 60, 13 * 60)),
      Doctor(
          id: 'gokhale',
          name: 'Dr. Nikhil Gokhale',
          specialty: 'ENT',
          clinic: 'Gokhale ENT',
          address: 'Dahanukar Colony',
          area: 'Kothrud',
          lat: 18.4980,
          lng: 73.8120,
          slotMinutes: 10,
          maxPerDay: 4,
          hours: on([tue, fri], 11 * 60, 12 * 60)),
      Doctor(
          id: 'apte',
          name: 'Dr. Vivek Apte',
          specialty: 'Cardiologist',
          clinic: 'Apte Hospital OPD',
          address: 'Mayur Colony',
          area: 'Kothrud',
          lat: 18.5120,
          lng: 73.8030,
          slotMinutes: 10,
          maxPerDay: 4,
          acceptsMr: false,
          hours: on([mon, thu], 14 * 60, 15 * 60)),
    ]);

    // Block one Joshi day next week so the "Blocked" state shows up.
    final joshi = doctor('joshi');
    final blocked = mrDays(joshi).where((d) => d.isAfter(today.add(const Duration(days: 5))));
    if (blocked.isNotEmpty) joshi.blocks.add(blocked.first);

    Appointment add(String doc, DateTime date, int start, VisitStatus s,
        {int len = 10}) {
      final a = Appointment(
          id: '${_nextId++}',
          doctorId: doc,
          date: date,
          start: start,
          end: start + len,
          status: s);
      appointments.add(a);
      return a;
    }

    // Today's plan, whatever weekday it is.
    add('kulkarni', today, 11 * 60 + 40, VisitStatus.approved);
    add('joshi', today, 14 * 60 + 20, VisitStatus.approved);
    add('deshpande', today, 16 * 60 + 15, VisitStatus.approved, len: 15);
    // Yesterday's visit still needing an outcome.
    add('rao', today.subtract(const Duration(days: 1)), 15 * 60 + 10,
        VisitStatus.approved);
    // A suggested new time waiting for the MR.
    final p = add('patil', today.add(const Duration(days: 1)), 12 * 60,
        VisitStatus.counterProposed, len: 15);
    p
      ..proposedDate = today.add(const Duration(days: 4))
      ..proposedStart = 12 * 60 + 30
      ..proposedEnd = 12 * 60 + 45;
    // Pending and declined examples.
    add('gokhale', today.add(const Duration(days: 5)), 11 * 60 + 10,
        VisitStatus.pending);
    add('bhide', today.subtract(const Duration(days: 2)), 17 * 60 + 30,
        VisitStatus.declined)
      .declineReason = 'Out at a conference this week';
  }
}
