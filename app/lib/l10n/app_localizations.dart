import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MeetDoc'**
  String get appTitle;

  /// No description provided for @earlyAccess.
  ///
  /// In en, this message translates to:
  /// **'Early access · demo data'**
  String get earlyAccess;

  /// No description provided for @loginHeadline.
  ///
  /// In en, this message translates to:
  /// **'Book doctor visits without the waiting room'**
  String get loginHeadline;

  /// No description provided for @loginSub.
  ///
  /// In en, this message translates to:
  /// **'Log in with your mobile number. We\'ll send a 6-digit code.'**
  String get loginSub;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileNumber;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number'**
  String get invalidPhone;

  /// No description provided for @enterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {phone}'**
  String enterCode(String phone);

  /// No description provided for @demoCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Early access: any 6 digits work, for example 123456.'**
  String get demoCodeHint;

  /// No description provided for @invalidCode.
  ///
  /// In en, this message translates to:
  /// **'Enter all 6 digits'**
  String get invalidCode;

  /// No description provided for @consent.
  ///
  /// In en, this message translates to:
  /// **'I agree to the Privacy Policy and to MeetDoc using my number to send codes and visit updates.'**
  String get consent;

  /// No description provided for @consentNeeded.
  ///
  /// In en, this message translates to:
  /// **'Please accept the Privacy Policy to continue'**
  String get consentNeeded;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get verifyContinue;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get changeNumber;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get setupTitle;

  /// No description provided for @setupSub.
  ///
  /// In en, this message translates to:
  /// **'Doctors see your name and company with each request.'**
  String get setupSub;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @territory.
  ///
  /// In en, this message translates to:
  /// **'Territory'**
  String get territory;

  /// No description provided for @employeeCode.
  ///
  /// In en, this message translates to:
  /// **'Employee code (optional)'**
  String get employeeCode;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get navSearch;

  /// No description provided for @navVisits.
  ///
  /// In en, this message translates to:
  /// **'My visits'**
  String get navVisits;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @todaysPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s plan'**
  String get todaysPlan;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{confirmed} confirmed · {pending} waiting for reply'**
  String planSummary(int confirmed, int pending);

  /// No description provided for @noVisitsToday.
  ///
  /// In en, this message translates to:
  /// **'No confirmed visits today.'**
  String get noVisitsToday;

  /// No description provided for @outcomePrompt.
  ///
  /// In en, this message translates to:
  /// **'{count} past visit(s) need an outcome.'**
  String outcomePrompt(int count);

  /// No description provided for @mark.
  ///
  /// In en, this message translates to:
  /// **'Mark'**
  String get mark;

  /// No description provided for @directions.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get directions;

  /// No description provided for @slotLength.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min slot'**
  String slotLength(int minutes);

  /// No description provided for @reminderAt.
  ///
  /// In en, this message translates to:
  /// **'Reminder at {time}'**
  String reminderAt(String time);

  /// No description provided for @findDoctor.
  ///
  /// In en, this message translates to:
  /// **'Find a doctor'**
  String get findDoctor;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Name, specialty or area'**
  String get searchHint;

  /// No description provided for @allAreas.
  ///
  /// In en, this message translates to:
  /// **'All areas'**
  String get allAreas;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No doctors match your search.'**
  String get noResults;

  /// No description provided for @nextOpen.
  ///
  /// In en, this message translates to:
  /// **'Next open: {slot}'**
  String nextOpen(String slot);

  /// No description provided for @noOpenSlots.
  ///
  /// In en, this message translates to:
  /// **'No open slots in the next 2 weeks'**
  String get noOpenSlots;

  /// No description provided for @notAccepting.
  ///
  /// In en, this message translates to:
  /// **'Not accepting MR visits right now'**
  String get notAccepting;

  /// No description provided for @verified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// No description provided for @slotMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min slots'**
  String slotMinutes(int minutes);

  /// No description provided for @pickDay.
  ///
  /// In en, this message translates to:
  /// **'Pick a day'**
  String get pickDay;

  /// No description provided for @dayBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get dayBlocked;

  /// No description provided for @dayFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get dayFull;

  /// No description provided for @visitsTaken.
  ///
  /// In en, this message translates to:
  /// **'{taken} of {max} MR visits taken'**
  String visitsTaken(int taken, int max);

  /// No description provided for @noSlotsDay.
  ///
  /// In en, this message translates to:
  /// **'No open slots on this day.'**
  String get noSlotsDay;

  /// No description provided for @legendOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get legendOpen;

  /// No description provided for @legendTaken.
  ///
  /// In en, this message translates to:
  /// **'Taken or held'**
  String get legendTaken;

  /// No description provided for @heldNote.
  ///
  /// In en, this message translates to:
  /// **'{date}, {time}. Held for you until the doctor replies.'**
  String heldNote(String date, String time);

  /// No description provided for @requestSlot.
  ///
  /// In en, this message translates to:
  /// **'Request this slot'**
  String get requestSlot;

  /// No description provided for @selectSlot.
  ///
  /// In en, this message translates to:
  /// **'Select a time'**
  String get selectSlot;

  /// No description provided for @confirmRequest.
  ///
  /// In en, this message translates to:
  /// **'Confirm request'**
  String get confirmRequest;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @timeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get timeLabel;

  /// No description provided for @clinicLabel.
  ///
  /// In en, this message translates to:
  /// **'Clinic'**
  String get clinicLabel;

  /// No description provided for @whatNext.
  ///
  /// In en, this message translates to:
  /// **'What happens next'**
  String get whatNext;

  /// No description provided for @step1Title.
  ///
  /// In en, this message translates to:
  /// **'Slot is held for you'**
  String get step1Title;

  /// No description provided for @step1Body.
  ///
  /// In en, this message translates to:
  /// **'No other MR can request this time while the doctor decides.'**
  String get step1Body;

  /// No description provided for @step2Title.
  ///
  /// In en, this message translates to:
  /// **'Doctor replies'**
  String get step2Title;

  /// No description provided for @step2Body.
  ///
  /// In en, this message translates to:
  /// **'Approve, decline or suggest a new time. You get a notification.'**
  String get step2Body;

  /// No description provided for @step3Title.
  ///
  /// In en, this message translates to:
  /// **'No reply by {time}?'**
  String step3Title(String time);

  /// No description provided for @step3Body.
  ///
  /// In en, this message translates to:
  /// **'The request expires and the slot is released.'**
  String get step3Body;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get changeTime;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Request sent to {doctor}'**
  String requestSent(String doctor);

  /// No description provided for @slotJustTaken.
  ///
  /// In en, this message translates to:
  /// **'Sorry, that slot was just taken. Pick another time.'**
  String get slotJustTaken;

  /// No description provided for @myVisits.
  ///
  /// In en, this message translates to:
  /// **'My visits'**
  String get myVisits;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @filterAction.
  ///
  /// In en, this message translates to:
  /// **'Action needed'**
  String get filterAction;

  /// No description provided for @filterPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get filterPending;

  /// No description provided for @filterConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get filterConfirmed;

  /// No description provided for @filterPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get filterPast;

  /// No description provided for @noVisits.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get noVisits;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusApproved;

  /// No description provided for @statusCounter.
  ///
  /// In en, this message translates to:
  /// **'New time suggested'**
  String get statusCounter;

  /// No description provided for @statusDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get statusDeclined;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusNoShow.
  ///
  /// In en, this message translates to:
  /// **'Not held'**
  String get statusNoShow;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @statusOutcome.
  ///
  /// In en, this message translates to:
  /// **'Outcome needed'**
  String get statusOutcome;

  /// No description provided for @youAsked.
  ///
  /// In en, this message translates to:
  /// **'You asked for {slot}.'**
  String youAsked(String slot);

  /// No description provided for @doctorSuggests.
  ///
  /// In en, this message translates to:
  /// **'Doctor suggests {slot}.'**
  String doctorSuggests(String slot);

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @acceptNewTime.
  ///
  /// In en, this message translates to:
  /// **'Accept new time'**
  String get acceptNewTime;

  /// No description provided for @notHeld.
  ///
  /// In en, this message translates to:
  /// **'Not held'**
  String get notHeld;

  /// No description provided for @completedNote.
  ///
  /// In en, this message translates to:
  /// **'Completed + note'**
  String get completedNote;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelVisitQ.
  ///
  /// In en, this message translates to:
  /// **'Cancel this visit?'**
  String get cancelVisitQ;

  /// No description provided for @keep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get keep;

  /// No description provided for @expiresNote.
  ///
  /// In en, this message translates to:
  /// **'Expires at slot time if no reply'**
  String get expiresNote;

  /// No description provided for @doctorApproved.
  ///
  /// In en, this message translates to:
  /// **'{doctor} approved your visit'**
  String doctorApproved(String doctor);

  /// No description provided for @doctorSuggested.
  ///
  /// In en, this message translates to:
  /// **'{doctor} suggested a new time'**
  String doctorSuggested(String doctor);

  /// No description provided for @proposalTaken.
  ///
  /// In en, this message translates to:
  /// **'That time is no longer free, so the request was declined.'**
  String get proposalTaken;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @howDidItGo.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get howDidItGo;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @whyNotHeld.
  ///
  /// In en, this message translates to:
  /// **'Why was it not held?'**
  String get whyNotHeld;

  /// No description provided for @iCouldntMakeIt.
  ///
  /// In en, this message translates to:
  /// **'I couldn\'t make it'**
  String get iCouldntMakeIt;

  /// No description provided for @doctorUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Doctor was not available'**
  String get doctorUnavailable;

  /// No description provided for @chooseReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason'**
  String get chooseReason;

  /// No description provided for @visitNote.
  ///
  /// In en, this message translates to:
  /// **'Visit note'**
  String get visitNote;

  /// No description provided for @privateNote.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this'**
  String get privateNote;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'What did you discuss?'**
  String get noteHint;

  /// No description provided for @noteHelp.
  ///
  /// In en, this message translates to:
  /// **'Optional. No patient details, please.'**
  String get noteHelp;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @pushNotifications.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get pushNotifications;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Remind me 1 hour before a visit'**
  String get reminders;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @languageSub.
  ///
  /// In en, this message translates to:
  /// **'Choose the language for the app, notifications and SMS.'**
  String get languageSub;

  /// No description provided for @moreLanguages.
  ///
  /// In en, this message translates to:
  /// **'More Indian languages can be added after the pilot.'**
  String get moreLanguages;

  /// No description provided for @namesStay.
  ///
  /// In en, this message translates to:
  /// **'Doctor names, clinics and addresses stay as entered.'**
  String get namesStay;

  /// No description provided for @mapsError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open Google Maps.'**
  String get mapsError;

  /// No description provided for @demoNotice.
  ///
  /// In en, this message translates to:
  /// **'This early-access version uses demo doctors and resets when you close the app. A pretend doctor replies to your requests in a few seconds.'**
  String get demoNotice;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
