// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MeetDoc';

  @override
  String get earlyAccess => 'Early access · demo data';

  @override
  String get loginHeadline => 'Book doctor visits without the waiting room';

  @override
  String get loginSub =>
      'Log in with your mobile number. We\'ll send a 6-digit code.';

  @override
  String get mobileNumber => 'Mobile number';

  @override
  String get sendCode => 'Send code';

  @override
  String get invalidPhone => 'Enter a 10-digit mobile number';

  @override
  String enterCode(String phone) {
    return 'Enter the code sent to $phone';
  }

  @override
  String get demoCodeHint =>
      'Early access: any 6 digits work, for example 123456.';

  @override
  String get invalidCode => 'Enter all 6 digits';

  @override
  String get consent =>
      'I agree to the Privacy Policy and to MeetDoc using my number to send codes and visit updates.';

  @override
  String get consentNeeded => 'Please accept the Privacy Policy to continue';

  @override
  String get verifyContinue => 'Verify and continue';

  @override
  String get changeNumber => 'Change number';

  @override
  String get setupTitle => 'About you';

  @override
  String get setupSub => 'Doctors see your name and company with each request.';

  @override
  String get fullName => 'Full name';

  @override
  String get company => 'Company';

  @override
  String get territory => 'Territory';

  @override
  String get employeeCode => 'Employee code (optional)';

  @override
  String get requiredField => 'Required';

  @override
  String get continueLabel => 'Continue';

  @override
  String get navToday => 'Today';

  @override
  String get navSearch => 'Search';

  @override
  String get navVisits => 'My visits';

  @override
  String get navProfile => 'Profile';

  @override
  String get todaysPlan => 'Today\'s plan';

  @override
  String planSummary(int confirmed, int pending) {
    return '$confirmed confirmed · $pending waiting for reply';
  }

  @override
  String get noVisitsToday => 'No confirmed visits today.';

  @override
  String outcomePrompt(int count) {
    return '$count past visit(s) need an outcome.';
  }

  @override
  String get mark => 'Mark';

  @override
  String get directions => 'Directions';

  @override
  String slotLength(int minutes) {
    return '$minutes min slot';
  }

  @override
  String reminderAt(String time) {
    return 'Reminder at $time';
  }

  @override
  String get findDoctor => 'Find a doctor';

  @override
  String get searchHint => 'Name, specialty or area';

  @override
  String get allAreas => 'All areas';

  @override
  String get noResults => 'No doctors match your search.';

  @override
  String nextOpen(String slot) {
    return 'Next open: $slot';
  }

  @override
  String get noOpenSlots => 'No open slots in the next 2 weeks';

  @override
  String get notAccepting => 'Not accepting MR visits right now';

  @override
  String get verified => 'Verified';

  @override
  String slotMinutes(int minutes) {
    return '$minutes min slots';
  }

  @override
  String get pickDay => 'Pick a day';

  @override
  String get dayBlocked => 'Blocked';

  @override
  String get dayFull => 'Full';

  @override
  String visitsTaken(int taken, int max) {
    return '$taken of $max MR visits taken';
  }

  @override
  String get noSlotsDay => 'No open slots on this day.';

  @override
  String get legendOpen => 'Open';

  @override
  String get legendTaken => 'Taken or held';

  @override
  String heldNote(String date, String time) {
    return '$date, $time. Held for you until the doctor replies.';
  }

  @override
  String get requestSlot => 'Request this slot';

  @override
  String get selectSlot => 'Select a time';

  @override
  String get confirmRequest => 'Confirm request';

  @override
  String get dateLabel => 'Date';

  @override
  String get timeLabel => 'Time';

  @override
  String get clinicLabel => 'Clinic';

  @override
  String get whatNext => 'What happens next';

  @override
  String get step1Title => 'Slot is held for you';

  @override
  String get step1Body =>
      'No other MR can request this time while the doctor decides.';

  @override
  String get step2Title => 'Doctor replies';

  @override
  String get step2Body =>
      'Approve, decline or suggest a new time. You get a notification.';

  @override
  String step3Title(String time) {
    return 'No reply by $time?';
  }

  @override
  String get step3Body => 'The request expires and the slot is released.';

  @override
  String get sendRequest => 'Send request';

  @override
  String get changeTime => 'Change time';

  @override
  String requestSent(String doctor) {
    return 'Request sent to $doctor';
  }

  @override
  String get slotJustTaken =>
      'Sorry, that slot was just taken. Pick another time.';

  @override
  String get myVisits => 'My visits';

  @override
  String get filterAll => 'All';

  @override
  String get filterAction => 'Action needed';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterConfirmed => 'Confirmed';

  @override
  String get filterPast => 'Past';

  @override
  String get noVisits => 'Nothing here yet.';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Confirmed';

  @override
  String get statusCounter => 'New time suggested';

  @override
  String get statusDeclined => 'Declined';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusNoShow => 'Not held';

  @override
  String get statusExpired => 'Expired';

  @override
  String get statusOutcome => 'Outcome needed';

  @override
  String youAsked(String slot) {
    return 'You asked for $slot.';
  }

  @override
  String doctorSuggests(String slot) {
    return 'Doctor suggests $slot.';
  }

  @override
  String get reject => 'Reject';

  @override
  String get acceptNewTime => 'Accept new time';

  @override
  String get notHeld => 'Not held';

  @override
  String get completedNote => 'Completed + note';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelVisitQ => 'Cancel this visit?';

  @override
  String get keep => 'Keep';

  @override
  String get expiresNote => 'Expires at slot time if no reply';

  @override
  String doctorApproved(String doctor) {
    return '$doctor approved your visit';
  }

  @override
  String doctorSuggested(String doctor) {
    return '$doctor suggested a new time';
  }

  @override
  String get proposalTaken =>
      'That time is no longer free, so the request was declined.';

  @override
  String get view => 'View';

  @override
  String get howDidItGo => 'How did it go?';

  @override
  String get completed => 'Completed';

  @override
  String get whyNotHeld => 'Why was it not held?';

  @override
  String get iCouldntMakeIt => 'I couldn\'t make it';

  @override
  String get doctorUnavailable => 'Doctor was not available';

  @override
  String get chooseReason => 'Choose a reason';

  @override
  String get visitNote => 'Visit note';

  @override
  String get privateNote => 'Only you can see this';

  @override
  String get noteHint => 'What did you discuss?';

  @override
  String get noteHelp => 'Optional. No patient details, please.';

  @override
  String get save => 'Save';

  @override
  String get profile => 'Profile';

  @override
  String get edit => 'Edit';

  @override
  String get work => 'Work';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get pushNotifications => 'Push notifications';

  @override
  String get reminders => 'Remind me 1 hour before a visit';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get logout => 'Log out';

  @override
  String get languageSub =>
      'Choose the language for the app, notifications and SMS.';

  @override
  String get moreLanguages =>
      'More Indian languages can be added after the pilot.';

  @override
  String get namesStay =>
      'Doctor names, clinics and addresses stay as entered.';

  @override
  String get mapsError => 'Couldn\'t open Google Maps.';

  @override
  String get demoNotice =>
      'This early-access version uses demo doctors and resets when you close the app. A pretend doctor replies to your requests in a few seconds.';
}
