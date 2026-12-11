// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'MeetDoc';

  @override
  String get earlyAccess => 'अर्ली ॲक्सेस · डेमो डेटा';

  @override
  String get loginHeadline => 'वेटिंग रूमशिवाय डॉक्टरांची भेट बुक करा';

  @override
  String get loginSub =>
      'तुमच्या मोबाइल नंबरने लॉग इन करा. आम्ही 6 अंकी कोड पाठवू.';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get sendCode => 'कोड पाठवा';

  @override
  String get invalidPhone => '10 अंकी मोबाइल नंबर टाका';

  @override
  String enterCode(String phone) {
    return '$phone वर पाठवलेला कोड टाका';
  }

  @override
  String get demoCodeHint => 'अर्ली ॲक्सेस: कोणतेही 6 अंक चालतील, उदा. 123456.';

  @override
  String get invalidCode => 'सर्व 6 अंक टाका';

  @override
  String get consent =>
      'मी प्रायव्हसी पॉलिसीशी सहमत आहे आणि MeetDoc माझ्या नंबरवर कोड व भेटींचे अपडेट पाठवू शकते.';

  @override
  String get consentNeeded => 'पुढे जाण्यासाठी प्रायव्हसी पॉलिसी स्वीकारा';

  @override
  String get verifyContinue => 'पडताळा आणि पुढे जा';

  @override
  String get changeNumber => 'नंबर बदला';

  @override
  String get setupTitle => 'तुमच्याबद्दल';

  @override
  String get setupSub =>
      'डॉक्टरांना प्रत्येक विनंतीसोबत तुमचे नाव आणि कंपनी दिसते.';

  @override
  String get fullName => 'पूर्ण नाव';

  @override
  String get company => 'कंपनी';

  @override
  String get territory => 'टेरिटरी';

  @override
  String get employeeCode => 'कर्मचारी कोड (ऐच्छिक)';

  @override
  String get requiredField => 'आवश्यक';

  @override
  String get continueLabel => 'पुढे जा';

  @override
  String get navToday => 'आज';

  @override
  String get navSearch => 'शोधा';

  @override
  String get navVisits => 'माझ्या भेटी';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String get todaysPlan => 'आजच्या भेटी';

  @override
  String planSummary(int confirmed, int pending) {
    return '$confirmed निश्चित · $pending उत्तराची वाट';
  }

  @override
  String get noVisitsToday => 'आज एकही निश्चित भेट नाही.';

  @override
  String outcomePrompt(int count) {
    return '$count मागील भेटींचा निकाल नोंदवायचा आहे.';
  }

  @override
  String get mark => 'नोंदवा';

  @override
  String get directions => 'दिशा पाहा';

  @override
  String slotLength(int minutes) {
    return '$minutes मिनिटांचा स्लॉट';
  }

  @override
  String reminderAt(String time) {
    return '$time ला रिमाइंडर';
  }

  @override
  String get findDoctor => 'डॉक्टर शोधा';

  @override
  String get searchHint => 'नाव, स्पेशालिटी किंवा परिसर';

  @override
  String get allAreas => 'सर्व परिसर';

  @override
  String get noResults => 'तुमच्या शोधाशी जुळणारे डॉक्टर नाहीत.';

  @override
  String nextOpen(String slot) {
    return 'पुढचा मोकळा स्लॉट: $slot';
  }

  @override
  String get noOpenSlots => 'पुढील 2 आठवड्यांत मोकळा स्लॉट नाही';

  @override
  String get notAccepting => 'सध्या MR भेटी घेत नाहीत';

  @override
  String get verified => 'पडताळलेले';

  @override
  String slotMinutes(int minutes) {
    return '$minutes मिनिटांचे स्लॉट';
  }

  @override
  String get pickDay => 'दिवस निवडा';

  @override
  String get dayBlocked => 'बंद';

  @override
  String get dayFull => 'भरलेला';

  @override
  String visitsTaken(int taken, int max) {
    return '$max पैकी $taken MR भेटी बुक';
  }

  @override
  String get noSlotsDay => 'या दिवशी मोकळा स्लॉट नाही.';

  @override
  String get legendOpen => 'मोकळा';

  @override
  String get legendTaken => 'बुक किंवा राखीव';

  @override
  String heldNote(String date, String time) {
    return '$date, $time. डॉक्टरांचे उत्तर येईपर्यंत तुमच्यासाठी राखीव.';
  }

  @override
  String get requestSlot => 'हा स्लॉट मागा';

  @override
  String get selectSlot => 'वेळ निवडा';

  @override
  String get confirmRequest => 'विनंती निश्चित करा';

  @override
  String get dateLabel => 'तारीख';

  @override
  String get timeLabel => 'वेळ';

  @override
  String get clinicLabel => 'क्लिनिक';

  @override
  String get whatNext => 'पुढे काय होईल';

  @override
  String get step1Title => 'स्लॉट तुमच्यासाठी राखीव आहे';

  @override
  String get step1Body => 'डॉक्टर ठरवेपर्यंत दुसरा MR ही वेळ मागू शकत नाही.';

  @override
  String get step2Title => 'डॉक्टर उत्तर देतात';

  @override
  String get step2Body =>
      'मंजूर, नकार किंवा नवी वेळ सुचवतात. तुम्हाला सूचना मिळेल.';

  @override
  String step3Title(String time) {
    return '$time पर्यंत उत्तर नाही?';
  }

  @override
  String get step3Body => 'विनंती रद्द होते आणि स्लॉट मोकळा होतो.';

  @override
  String get sendRequest => 'विनंती पाठवा';

  @override
  String get changeTime => 'वेळ बदला';

  @override
  String requestSent(String doctor) {
    return '$doctor यांना विनंती पाठवली';
  }

  @override
  String get slotJustTaken =>
      'माफ करा, हा स्लॉट आत्ताच बुक झाला. दुसरी वेळ निवडा.';

  @override
  String get myVisits => 'माझ्या भेटी';

  @override
  String get filterAll => 'सर्व';

  @override
  String get filterAction => 'कृती आवश्यक';

  @override
  String get filterPending => 'प्रलंबित';

  @override
  String get filterConfirmed => 'निश्चित';

  @override
  String get filterPast => 'मागील';

  @override
  String get noVisits => 'इथे अजून काही नाही.';

  @override
  String get statusPending => 'प्रलंबित';

  @override
  String get statusApproved => 'निश्चित';

  @override
  String get statusCounter => 'नवी वेळ सुचवली';

  @override
  String get statusDeclined => 'नाकारली';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get statusNoShow => 'झाली नाही';

  @override
  String get statusExpired => 'मुदत संपली';

  @override
  String get statusOutcome => 'निकाल नोंदवा';

  @override
  String youAsked(String slot) {
    return 'तुम्ही $slot मागितले होते.';
  }

  @override
  String doctorSuggests(String slot) {
    return 'डॉक्टर $slot सुचवतात.';
  }

  @override
  String get reject => 'नाकारा';

  @override
  String get acceptNewTime => 'नवी वेळ स्वीकारा';

  @override
  String get notHeld => 'झाली नाही';

  @override
  String get completedNote => 'पूर्ण + नोंद';

  @override
  String get cancel => 'रद्द करा';

  @override
  String get cancelVisitQ => 'ही भेट रद्द करायची?';

  @override
  String get keep => 'ठेवा';

  @override
  String get expiresNote => 'उत्तर न आल्यास स्लॉटच्या वेळी रद्द';

  @override
  String doctorApproved(String doctor) {
    return '$doctor यांनी तुमची भेट मंजूर केली';
  }

  @override
  String doctorSuggested(String doctor) {
    return '$doctor यांनी नवी वेळ सुचवली';
  }

  @override
  String get proposalTaken =>
      'ती वेळ आता मोकळी नाही, म्हणून विनंती नाकारली गेली.';

  @override
  String get view => 'पाहा';

  @override
  String get howDidItGo => 'भेट कशी झाली?';

  @override
  String get completed => 'पूर्ण';

  @override
  String get whyNotHeld => 'भेट का झाली नाही?';

  @override
  String get iCouldntMakeIt => 'मी पोहोचू शकलो नाही';

  @override
  String get doctorUnavailable => 'डॉक्टर उपलब्ध नव्हते';

  @override
  String get chooseReason => 'कारण निवडा';

  @override
  String get visitNote => 'भेटीची नोंद';

  @override
  String get privateNote => 'हे फक्त तुम्हाला दिसते';

  @override
  String get noteHint => 'काय चर्चा झाली?';

  @override
  String get noteHelp => 'ऐच्छिक. कृपया रुग्णाची माहिती लिहू नका.';

  @override
  String get save => 'जतन करा';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get edit => 'बदला';

  @override
  String get work => 'काम';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get language => 'भाषा';

  @override
  String get pushNotifications => 'पुश सूचना';

  @override
  String get reminders => 'भेटीच्या 1 तास आधी आठवण करा';

  @override
  String get privacyPolicy => 'प्रायव्हसी पॉलिसी';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get languageSub => 'ॲप, सूचना आणि SMS ची भाषा निवडा.';

  @override
  String get moreLanguages => 'पायलटनंतर आणखी भारतीय भाषा जोडता येतील.';

  @override
  String get namesStay =>
      'डॉक्टरांची नावे, क्लिनिक आणि पत्ते जसे आहेत तसेच राहतील.';

  @override
  String get mapsError => 'Google Maps उघडता आले नाही.';

  @override
  String get demoNotice =>
      'ही अर्ली-ॲक्सेस आवृत्ती डेमो डॉक्टरांसह आहे आणि ॲप बंद केल्यावर रीसेट होते. एक डेमो डॉक्टर काही सेकंदांत तुमच्या विनंतीला उत्तर देतो.';
}
