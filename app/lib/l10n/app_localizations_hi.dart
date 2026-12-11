// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'MeetDoc';

  @override
  String get earlyAccess => 'अर्ली एक्सेस · डेमो डेटा';

  @override
  String get loginHeadline =>
      'वेटिंग रूम के बिना डॉक्टर से मिलने का समय बुक करें';

  @override
  String get loginSub =>
      'अपने मोबाइल नंबर से लॉग इन करें। हम 6 अंकों का कोड भेजेंगे।';

  @override
  String get mobileNumber => 'मोबाइल नंबर';

  @override
  String get sendCode => 'कोड भेजें';

  @override
  String get invalidPhone => '10 अंकों का मोबाइल नंबर डालें';

  @override
  String enterCode(String phone) {
    return '$phone पर भेजा गया कोड डालें';
  }

  @override
  String get demoCodeHint => 'अर्ली एक्सेस: कोई भी 6 अंक चलेंगे, जैसे 123456।';

  @override
  String get invalidCode => 'सभी 6 अंक डालें';

  @override
  String get consent =>
      'मैं प्राइवेसी पॉलिसी से सहमत हूँ और MeetDoc मेरे नंबर पर कोड और विज़िट अपडेट भेज सकता है।';

  @override
  String get consentNeeded => 'आगे बढ़ने के लिए प्राइवेसी पॉलिसी स्वीकार करें';

  @override
  String get verifyContinue => 'सत्यापित करें और आगे बढ़ें';

  @override
  String get changeNumber => 'नंबर बदलें';

  @override
  String get setupTitle => 'आपके बारे में';

  @override
  String get setupSub => 'डॉक्टर हर अनुरोध के साथ आपका नाम और कंपनी देखते हैं।';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get company => 'कंपनी';

  @override
  String get territory => 'टेरिटरी';

  @override
  String get employeeCode => 'कर्मचारी कोड (वैकल्पिक)';

  @override
  String get requiredField => 'ज़रूरी है';

  @override
  String get continueLabel => 'आगे बढ़ें';

  @override
  String get navToday => 'आज';

  @override
  String get navSearch => 'खोजें';

  @override
  String get navVisits => 'मेरी विज़िट';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String get todaysPlan => 'आज का प्लान';

  @override
  String planSummary(int confirmed, int pending) {
    return '$confirmed पक्की · $pending जवाब का इंतज़ार';
  }

  @override
  String get noVisitsToday => 'आज कोई पक्की विज़िट नहीं है।';

  @override
  String outcomePrompt(int count) {
    return '$count पिछली विज़िट का नतीजा बताना बाकी है।';
  }

  @override
  String get mark => 'दर्ज करें';

  @override
  String get directions => 'रास्ता देखें';

  @override
  String slotLength(int minutes) {
    return '$minutes मिनट का स्लॉट';
  }

  @override
  String reminderAt(String time) {
    return '$time पर रिमाइंडर';
  }

  @override
  String get findDoctor => 'डॉक्टर खोजें';

  @override
  String get searchHint => 'नाम, स्पेशलिटी या इलाका';

  @override
  String get allAreas => 'सभी इलाके';

  @override
  String get noResults => 'आपकी खोज से कोई डॉक्टर नहीं मिला।';

  @override
  String nextOpen(String slot) {
    return 'अगला खाली स्लॉट: $slot';
  }

  @override
  String get noOpenSlots => 'अगले 2 हफ़्तों में कोई खाली स्लॉट नहीं';

  @override
  String get notAccepting => 'अभी MR विज़िट नहीं ले रहे';

  @override
  String get verified => 'सत्यापित';

  @override
  String slotMinutes(int minutes) {
    return '$minutes मिनट के स्लॉट';
  }

  @override
  String get pickDay => 'दिन चुनें';

  @override
  String get dayBlocked => 'बंद';

  @override
  String get dayFull => 'भरा हुआ';

  @override
  String visitsTaken(int taken, int max) {
    return '$max में से $taken MR विज़िट बुक';
  }

  @override
  String get noSlotsDay => 'इस दिन कोई खाली स्लॉट नहीं।';

  @override
  String get legendOpen => 'खाली';

  @override
  String get legendTaken => 'बुक या होल्ड';

  @override
  String heldNote(String date, String time) {
    return '$date, $time। डॉक्टर के जवाब तक आपके लिए होल्ड रहेगा।';
  }

  @override
  String get requestSlot => 'यह स्लॉट माँगें';

  @override
  String get selectSlot => 'समय चुनें';

  @override
  String get confirmRequest => 'अनुरोध पक्का करें';

  @override
  String get dateLabel => 'तारीख';

  @override
  String get timeLabel => 'समय';

  @override
  String get clinicLabel => 'क्लिनिक';

  @override
  String get whatNext => 'आगे क्या होगा';

  @override
  String get step1Title => 'स्लॉट आपके लिए होल्ड है';

  @override
  String get step1Body =>
      'डॉक्टर के फ़ैसले तक कोई और MR यह समय नहीं माँग सकता।';

  @override
  String get step2Title => 'डॉक्टर जवाब देते हैं';

  @override
  String get step2Body =>
      'मंज़ूर, मना या नया समय सुझाते हैं। आपको सूचना मिलेगी।';

  @override
  String step3Title(String time) {
    return '$time तक जवाब नहीं?';
  }

  @override
  String get step3Body => 'अनुरोध खत्म हो जाता है और स्लॉट खाली हो जाता है।';

  @override
  String get sendRequest => 'अनुरोध भेजें';

  @override
  String get changeTime => 'समय बदलें';

  @override
  String requestSent(String doctor) {
    return '$doctor को अनुरोध भेजा गया';
  }

  @override
  String get slotJustTaken =>
      'माफ़ कीजिए, यह स्लॉट अभी बुक हो गया। दूसरा समय चुनें।';

  @override
  String get myVisits => 'मेरी विज़िट';

  @override
  String get filterAll => 'सभी';

  @override
  String get filterAction => 'कार्रवाई ज़रूरी';

  @override
  String get filterPending => 'बाकी';

  @override
  String get filterConfirmed => 'पक्की';

  @override
  String get filterPast => 'पिछली';

  @override
  String get noVisits => 'अभी यहाँ कुछ नहीं है।';

  @override
  String get statusPending => 'बाकी';

  @override
  String get statusApproved => 'पक्की';

  @override
  String get statusCounter => 'नया समय सुझाया';

  @override
  String get statusDeclined => 'मना किया';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get statusCompleted => 'पूरी हुई';

  @override
  String get statusNoShow => 'नहीं हुई';

  @override
  String get statusExpired => 'समय निकल गया';

  @override
  String get statusOutcome => 'नतीजा बताएँ';

  @override
  String youAsked(String slot) {
    return 'आपने $slot माँगा था।';
  }

  @override
  String doctorSuggests(String slot) {
    return 'डॉक्टर $slot सुझाते हैं।';
  }

  @override
  String get reject => 'मना करें';

  @override
  String get acceptNewTime => 'नया समय मानें';

  @override
  String get notHeld => 'नहीं हुई';

  @override
  String get completedNote => 'पूरी हुई + नोट';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get cancelVisitQ => 'यह विज़िट रद्द करें?';

  @override
  String get keep => 'रहने दें';

  @override
  String get expiresNote => 'जवाब न मिलने पर स्लॉट के समय खत्म';

  @override
  String doctorApproved(String doctor) {
    return '$doctor ने आपकी विज़िट मंज़ूर की';
  }

  @override
  String doctorSuggested(String doctor) {
    return '$doctor ने नया समय सुझाया';
  }

  @override
  String get proposalTaken => 'वह समय अब खाली नहीं है, इसलिए अनुरोध रद्द हुआ।';

  @override
  String get view => 'देखें';

  @override
  String get howDidItGo => 'विज़िट कैसी रही?';

  @override
  String get completed => 'पूरी हुई';

  @override
  String get whyNotHeld => 'विज़िट क्यों नहीं हुई?';

  @override
  String get iCouldntMakeIt => 'मैं नहीं पहुँच सका';

  @override
  String get doctorUnavailable => 'डॉक्टर उपलब्ध नहीं थे';

  @override
  String get chooseReason => 'कारण चुनें';

  @override
  String get visitNote => 'विज़िट नोट';

  @override
  String get privateNote => 'यह सिर्फ़ आप देख सकते हैं';

  @override
  String get noteHint => 'क्या बात हुई?';

  @override
  String get noteHelp => 'वैकल्पिक। कृपया मरीज़ की जानकारी न लिखें।';

  @override
  String get save => 'सेव करें';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get edit => 'बदलें';

  @override
  String get work => 'काम';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get language => 'भाषा';

  @override
  String get pushNotifications => 'पुश सूचनाएँ';

  @override
  String get reminders => 'विज़िट से 1 घंटा पहले याद दिलाएँ';

  @override
  String get privacyPolicy => 'प्राइवेसी पॉलिसी';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get languageSub => 'ऐप, सूचनाओं और SMS की भाषा चुनें।';

  @override
  String get moreLanguages =>
      'पायलट के बाद और भारतीय भाषाएँ जोड़ी जा सकती हैं।';

  @override
  String get namesStay => 'डॉक्टर के नाम, क्लिनिक और पते वैसे ही रहेंगे।';

  @override
  String get mapsError => 'Google Maps नहीं खुल सका।';

  @override
  String get demoNotice =>
      'यह अर्ली-एक्सेस वर्ज़न डेमो डॉक्टरों के साथ है और ऐप बंद करने पर रीसेट हो जाता है। एक डेमो डॉक्टर कुछ सेकंड में आपके अनुरोध का जवाब देता है।';
}
