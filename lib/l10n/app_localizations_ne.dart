// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appName => 'Blood Donor Finder';

  @override
  String get language => 'भाषा';

  @override
  String get english => 'English';

  @override
  String get nepali => 'नेपाली';

  @override
  String get theme => 'थिम';

  @override
  String get light => 'उज्यालो';

  @override
  String get dark => 'अँध्यारो';

  @override
  String get system => 'सिस्टम';

  @override
  String get loading => 'लोड हुँदैछ…';

  @override
  String get back => 'पछाडि';

  @override
  String get themeToggle => 'थिम परिवर्तन गर्नुहोस्';

  @override
  String get splashTitle => 'रक्तदाता खोज';

  @override
  String get splashTagline => 'नेपालभरि छिटो र भरपर्दो रक्तदाता सञ्जाल';

  @override
  String get splashPrivacyChip => 'गोपनीयता सुरक्षित • प्रमाणित समुदाय';

  @override
  String get splashEmergencyCaption =>
      'आकस्मिक? अनुरोध गर्न १ मिनेटभन्दा कम लाग्छ';

  @override
  String get languageTitle => 'आफ्नो भाषा छान्नुहोस्';

  @override
  String get languageTitleSecondary => 'Choose your language';

  @override
  String get languageSubtitle =>
      'तपाईंले यसलाई कहिले पनि सेटिङमा परिवर्तन गर्न सक्नुहुन्छ।';

  @override
  String get languageEnglishSubtitle => 'सरल र स्पष्ट अंग्रेजी इन्टरफेस';

  @override
  String get languageNepaliSubtitle => 'सहज र स्पष्ट नेपाली भाषा';

  @override
  String get continueInEnglish => 'अंग्रेजीमा अगाडि बढ्नुहोस्';

  @override
  String get continueInNepali => 'नेपालीमा अगाडि बढ्नुहोस्';

  @override
  String get continueLabel => 'अगाडि बढ्नुहोस्';

  @override
  String get onboardingTitle1 => 'नजिकैका मिल्दा रक्तदाता भेट्टाउनुहोस्';

  @override
  String get onboardingBody1 =>
      '१ मिनेटभन्दा कम समयमा रक्त अनुरोध पठाउनुहोस् र अस्पताल नजिकका प्रमाणित दाताहरूलाई खबर गर्नुहोस्।';

  @override
  String get onboardingTitle2 => 'तपाईंको गोपनीयता सधैं सुरक्षित';

  @override
  String get onboardingBody2 =>
      'दाताले अनुरोध स्वीकार नगरेसम्म फोन नम्बर र सही स्थान कहिल्यै देखाइँदैन।';

  @override
  String get onboardingTitle3 => 'सुरक्षित र सहज समन्वय';

  @override
  String get onboardingBody3 =>
      'दाताको प्रतिक्रिया प्रत्यक्ष हेर्नुहोस्, सुरक्षित टिप्स पालना गर्नुहोस् र प्रत्येक रक्तदानको रेकर्ड राख्नुहोस्।';

  @override
  String get skip => 'छोड्नुहोस्';

  @override
  String get next => 'अर्को';

  @override
  String get getStarted => 'सुरु गर्नुहोस्';

  @override
  String get retry => 'पुन: प्रयास गर्नुहोस्';

  @override
  String get emailLoginTitle => 'इमेलबाट लगइन गर्नुहोस्';

  @override
  String get emailLoginSubtitle =>
      'आफ्नो इमेल हाल्नुहोस्, हामी ६ अङ्कको प्रमाणीकरण कोड पठाउनेछौं।';

  @override
  String get emailLabel => 'इमेल ठेगाना';

  @override
  String get emailHint => 'name@example.com';

  @override
  String get emailPrivacyNote =>
      'अनुरोध स्वीकार नगरेसम्म तपाईंको फोन नम्बर र स्थान गोप्य रहन्छ।';

  @override
  String get sendCode => 'कोड पठाउनुहोस्';

  @override
  String get otpTitle => 'प्रमाणीकरण कोड हाल्नुहोस्';

  @override
  String otpSentTo(String email) {
    return '$email मा पठाइएको छ';
  }

  @override
  String get otpInputLabel => '६ अङ्कको प्रमाणीकरण कोड';

  @override
  String resendInSeconds(int seconds) {
    return 'पुनः पठाउनुहोस् $seconds सेकेन्डमा';
  }

  @override
  String get resendCodePrompt => 'कोड प्राप्त भएन?';

  @override
  String get resend => 'पुनः पठाउनुहोस्';

  @override
  String get changeEmail => 'इमेल परिवर्तन गर्नुहोस्';

  @override
  String get verifyAndContinue => 'प्रमाणित गरी अगाडि बढ्नुहोस्';

  @override
  String get completeProfileTitle => 'प्रोफाइल पूरा गर्नुहोस्';

  @override
  String get fullNameLabel => 'पूरा नाम';

  @override
  String get phoneLabel => 'फोन नम्बर';

  @override
  String get phonePrefix => '+977';

  @override
  String get phoneHint => '98XXXXXXXX';

  @override
  String get phonePrivacyNote =>
      'दाताले स्वीकार गरेपछि मात्र तपाईंको फोन नम्बर तपाईंसँग जोडिएको व्यक्तिलाई मात्र देखाइन्छ।';

  @override
  String get saveAndGoHome => 'सुरक्षित गरी होममा जानुहोस्';

  @override
  String get logout => 'लगआउट गर्नुहोस्';

  @override
  String get homePlaceholderTitle => 'गृहपृष्ठ';

  @override
  String get homePlaceholderBody => 'गृहपृष्ठ F04 मा बनाइनेछ।';

  @override
  String get errorRequestFull =>
      'यो रगत अनुरोधका लागि आवश्यक रक्तदाताहरू पहिले नै पूरा भइसकेका छन्।';

  @override
  String get errorNotAllowed => 'तपाईंलाई यो कार्य गर्न अनुमति छैन।';

  @override
  String get errorRateLimited =>
      'धेरै प्रयासहरू भए। कृपया एकछिन पर्खेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorPhoneRequired => 'अगाडि बढ्नको लागि फोन नम्बर आवश्यक छ।';

  @override
  String get errorMustBe18 =>
      'रक्तदाताको रूपमा दर्ता हुन कम्तीमा १८ वर्ष पूरा भएको हुनुपर्छ।';

  @override
  String get errorAccountSuspended =>
      'तपाईंको खाता निलम्बन गरिएको छ। कृपया सहायता केन्द्रमा सम्पर्क गर्नुहोस्।';

  @override
  String get errorRequestClosed => 'यो रगत अनुरोध बन्द भइसकेको छ।';

  @override
  String get errorInvalidStatus =>
      'यो अनुरोधलाई त्यो स्थितिमा बन्द गर्न सकिँदैन।';

  @override
  String get errorAlreadyResponded =>
      'तपाईंले यो अनुरोधमा पहिले नै प्रतिक्रिया दिइसक्नुभएको छ।';

  @override
  String get errorInvalidEmail => 'कृपया सही इमेल ठेगाना हाल्नुहोस्।';

  @override
  String get errorOtpInvalid =>
      'त्यो कोड मिलेन। कृपया जाँच गरेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorOtpExpired =>
      'त्यो कोडको समय सकिएको छ। कृपया नयाँ कोड माग्नुहोस्।';

  @override
  String get errorTooManyRequests =>
      'धेरै प्रयासहरू भए। कृपया एकछिन पर्खेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorPhoneInvalid =>
      '९ बाट सुरु हुने १० अङ्कको सही नेपाली मोबाइल नम्बर हाल्नुहोस्।';

  @override
  String get errorPhoneTaken =>
      'यो फोन नम्बर पहिले नै अर्को खातासँग जोडिएको छ।';

  @override
  String get errorNameRequired => 'कृपया आफ्नो पूरा नाम हाल्नुहोस्।';

  @override
  String get errorNetwork =>
      'इन्टरनेट जडान छैन। कृपया जडान जाँच गरेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorUnknown => 'केही समस्या आयो। कृपया पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorConsentRequired =>
      'कृपया तपाईं १८ वर्ष वा माथिको हो र अनुरोध सूचना प्राप्त गर्न सहमत हुनुहुन्छ भनी पुष्टि गर्नुहोस्।';

  @override
  String get errorInvalidLocation =>
      'त्यो स्थान प्रयोग गर्न सकिएन। कृपया पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorInvalidDate => 'कृपया मान्य मिति छान्नुहोस्।';

  @override
  String get errorDistrictRequired => 'कृपया आफ्नो जिल्ला छान्नुहोस्।';

  @override
  String get errorNotAuthenticated =>
      'तपाईंको सत्र सकिएको छ। कृपया फेरि साइन इन गर्नुहोस्।';

  @override
  String get errorLocationServicesDisabled =>
      'स्थान सेवा बन्द छ। कृपया यो खोलेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorLocationPermissionDenied =>
      'अगाडि बढ्न स्थान अनुमति आवश्यक छ।';

  @override
  String get errorLocationPermissionDeniedForever =>
      'स्थान अनुमति रोकिएको छ। एप सेटिङमा अनुमति दिएर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorLocationUnavailable =>
      'तपाईंको स्थान पत्ता लगाउन सकिएन। कृपया जडान जाँच गरेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get errorBloodGroupRequired => 'कृपया आफ्नो रक्त समूह छान्नुहोस्।';

  @override
  String get errorDobRequired => 'कृपया आफ्नो जन्म मिति छान्नुहोस्।';

  @override
  String get errorLocationRequired =>
      'अगाडि बढ्न कृपया अनुमानित स्थानको अनुमति दिनुहोस्।';

  @override
  String get cancel => 'रद्द गर्नुहोस्';

  @override
  String get close => 'बन्द गर्नुहोस्';

  @override
  String get homeTitle => 'गृहपृष्ठ';

  @override
  String get donorHomeCardTitle => 'रक्तदाता प्रोफाइल';

  @override
  String get donorHomeCardSubtitle =>
      'रक्तदाताको रूपमा दर्ता हुनुहोस् वा आफ्नो उपलब्धता व्यवस्थापन गर्नुहोस्।';

  @override
  String get donorProfileTitle => 'रक्तदाता प्रोफाइल';

  @override
  String get donorProfileEmptyTitle =>
      'तपाईंले अझै रक्तदाताको रूपमा दर्ता गर्नुभएको छैन';

  @override
  String get donorProfileEmptyBody =>
      'हाम्रो प्रमाणित समुदायमा सहभागी हुनुहोस् र हरेक मिनेट महत्त्वपूर्ण हुँदा नजिकैका मानिसहरूलाई मिल्ने रगत खोज्न सहयोग गर्नुहोस्।';

  @override
  String get becomeDonor => 'रक्तदाता बन्नुहोस्';

  @override
  String get donorVerified => 'प्रमाणित रक्तदाता';

  @override
  String donorAge(int age) {
    return 'उमेर $age';
  }

  @override
  String get donorAgeLabel => 'उमेर';

  @override
  String get donorBloodGroupLabel => 'रक्त समूह';

  @override
  String get donorDistrictLabel => 'जिल्ला';

  @override
  String get donorLastDonationLabel => 'अन्तिम रक्तदान';

  @override
  String get donorNeverDonated => 'कहिल्यै रक्तदान गरेको छैन';

  @override
  String get donorAvailabilityTitle => 'रक्तदानका लागि उपलब्ध';

  @override
  String get donorAvailabilityOnSubtitle =>
      'तपाईंको रक्त समूहका लागि आकस्मिक रक्त अनुरोध सूचना प्राप्त हुन सक्छ।';

  @override
  String get donorAvailabilityOffSubtitle =>
      'बन्द हुँदा तपाईंलाई अनुरोध सूचना प्राप्त हुनेछैन।';

  @override
  String get donorAvailabilityUpdating => 'उपलब्धता अद्यावधिक हुँदैछ…';

  @override
  String get editProfile => 'प्रोफाइल सम्पादन गर्नुहोस्';

  @override
  String get donorProfileUpdated => 'प्रोफाइल अद्यावधिक भयो';

  @override
  String get donorPrivacyNote =>
      'सहयोग चाहिने मानिसहरूसँग तपाईंको रक्त समूह र अनुमानित क्षेत्र मात्र साझा गरिन्छ। तपाईंले अनुरोध स्वीकार नगरेसम्म फोन नम्बर र सही स्थान गोप्य रहन्छ।';

  @override
  String get donorSectionDetails => 'रक्तदाता विवरण';

  @override
  String get donorRegisterTitle => 'रक्तदाता बन्नुहोस्';

  @override
  String donorStepProgress(int step, int total) {
    return 'चरण $step / $total';
  }

  @override
  String get donorStepBloodGroupTitle => 'तपाईंको रक्त समूह कुन हो?';

  @override
  String get donorStepBloodGroupSubtitle =>
      'रक्तदाता कार्ड वा रक्त परीक्षण प्रतिवेदनमा लेखिएको रक्त समूह छान्नुहोस्।';

  @override
  String get donorBloodGroupUnknown => 'थाहा छैन? कसरी पत्ता लगाउने';

  @override
  String get donorBloodGroupHelpTitle => 'आफ्नो रक्त समूह कसरी पत्ता लगाउने';

  @override
  String get donorBloodGroupHelpBody =>
      'आफ्नो रक्तदाता कार्ड, हालैको रक्त परीक्षण प्रतिवेदन हेर्नुहोस् वा कुनै पनि स्वास्थ्य संस्थामा सोध्नुहोस्। रक्त परीक्षणले समूह पुष्टि गरेपछि पनि दर्ता गर्न सक्नुहुन्छ।';

  @override
  String get donorStepDobTitle => 'तपाईंको जन्म कहिले भयो?';

  @override
  String get donorStepDobSubtitle =>
      'रक्तदाता कम्तीमा १८ वर्ष पूरा भएको हुनुपर्छ। तपाईंको जन्म मिति सार्वजनिक रूपमा देखाइने छैन।';

  @override
  String get donorDobPickerLabel => 'जन्म मिति';

  @override
  String get donorDobPick => 'जन्म मिति छान्नुहोस्';

  @override
  String get donorStepLocationTitle =>
      'हामीलाई तपाईंको अनुमानित स्थान किन चाहिन्छ';

  @override
  String get donorStepLocationBody =>
      'हामी करिब १ कि.मि. क्षेत्रको अनुमानित स्थान प्रयोग गरेर नजिकैका रक्त अनुरोधसँग जोड्छौं। तपाईंले अनुरोध स्वीकार नगरेसम्म सही जीपीएस स्थान देखाइने छैन।';

  @override
  String get donorLocationPrivacyPoint1 =>
      'हामी तपाईंको निर्देशांकलाई दुई दशमलव स्थानसम्म मात्र राख्छौं।';

  @override
  String get donorLocationPrivacyPoint2 =>
      'तपाईंको फोन नम्बर र सही स्थान गोप्य रहन्छ।';

  @override
  String get donorLocationAllow => 'अनुमानित स्थानको अनुमति दिनुहोस्';

  @override
  String get donorLocationFinding => 'तपाईंको अनुमानित स्थान पत्ता लगाउँदै…';

  @override
  String get donorLocationFoundTitle => 'अनुमानित स्थान सुरक्षित भयो';

  @override
  String get donorLocationFoundBody =>
      'नजिकैका अनुरोधसँग जोड्न हामी तपाईंको जिल्ला र अनुमानित क्षेत्र प्रयोग गर्नेछौं।';

  @override
  String get donorLocationUpdate => 'स्थान अद्यावधिक गर्नुहोस्';

  @override
  String get donorLocationServicesTitle => 'स्थान सेवा खोल्नुहोस्';

  @override
  String get donorLocationServicesBody =>
      'यो यन्त्रमा स्थान सेवा बन्द छ। अगाडि बढ्न यो खोल्नुहोस् वा पुन: प्रयास गर्नुहोस्।';

  @override
  String get donorLocationDeniedTitle => 'स्थान अनुमति आवश्यक छ';

  @override
  String get donorLocationDeniedBody =>
      'हामी नजिकैका रक्त अनुरोध खोज्न तपाईंको अनुमानित स्थान मात्र प्रयोग गर्छौं। अगाडि बढ्न कृपया स्थान पहुँचको अनुमति दिनुहोस्।';

  @override
  String get donorLocationDeniedForeverTitle => 'स्थान अनुमति रोकिएको छ';

  @override
  String get donorLocationDeniedForeverBody =>
      'यन्त्र सेटिङमा Blood Donor Finder लाई स्थान पहुँचको अनुमति दिएर पुन: प्रयास गर्नुहोस्।';

  @override
  String get donorLocationUnavailableTitle => 'तपाईंको स्थान पत्ता लागेन';

  @override
  String get donorLocationUnavailableBody =>
      'स्थान सेवा खुलेको र जडान भएको जाँच गरेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get donorTryAgain => 'पुन: प्रयास गर्नुहोस्';

  @override
  String get donorOpenLocationSettings => 'स्थान सेटिङ खोल्नुहोस्';

  @override
  String get donorOpenAppSettings => 'एप सेटिङ खोल्नुहोस्';

  @override
  String get donorStepDistrictTitle => 'तपाईं कुन जिल्लामा बस्नुहुन्छ?';

  @override
  String get donorStepDistrictSubtitle =>
      'तपाईं रक्तदान गर्न सक्ने जिल्ला छान्नुहोस्। नजिकैका अनुरोधसँग जोड्न हामी यो प्रयोग गर्छौं।';

  @override
  String get donorDistrictSelect => 'जिल्ला छान्नुहोस्';

  @override
  String get donorDistrictSearchHint => 'जिल्ला खोज्नुहोस्';

  @override
  String get donorDistrictNoResults => 'कुनै जिल्ला भेटिएन';

  @override
  String get donorDistrictSearchClear => 'खोजी खाली गर्नुहोस्';

  @override
  String get donorStepLastDonationTitle =>
      'तपाईंले पछिल्लो पटक कहिले रक्तदान गर्नुभयो?';

  @override
  String get donorStepLastDonationSubtitle =>
      'यो ऐच्छिक छ। यसले थप सही उपलब्धता अवधि देखाउन मद्दत गर्छ।';

  @override
  String get donorLastDonationPick => 'अन्तिम रक्तदान मिति छान्नुहोस्';

  @override
  String get donorLastDonationNone => 'मैले कहिल्यै रक्तदान गरेको छैन';

  @override
  String get donorStepConsentTitle => 'समीक्षा गरी दर्ता गर्नुहोस्';

  @override
  String get donorStepConsentSubtitle =>
      'रक्तदाता सूचीमा सामेल हुनुअघि आफ्नो विवरण जाँच गरी पुष्टि गर्नुहोस्।';

  @override
  String get donorSummaryLocation => 'अनुमानित स्थान';

  @override
  String get donorSummaryLocationSet => 'तोकिएको (करिब १ कि.मि. भित्र)';

  @override
  String get donorSummaryLocationMissing => 'तोकिएको छैन';

  @override
  String get donorConsentText =>
      'म १८ वर्ष वा माथिको छु र उपलब्ध हुँदा आकस्मिक रक्त अनुरोध सूचना प्राप्त गर्न सहमत छु।';

  @override
  String get donorPrivacyPolicy => 'गोपनीयता नीति';

  @override
  String get donorTerms => 'उपयोग सर्तहरू';

  @override
  String get donorLegalPlaceholderTitle => 'छिट्टै आउँदैछ';

  @override
  String get donorLegalPlaceholderBody => 'यो कागजात एपमा छिट्टै उपलब्ध हुनेछ।';

  @override
  String get donorRegisterButton => 'रक्तदाताको रूपमा दर्ता गर्नुहोस्';

  @override
  String get donorPrevious => 'अघिल्लो';

  @override
  String get donorLeaveTitle => 'रक्तदाता दर्ता छोड्नुहुन्छ?';

  @override
  String get donorLeaveBody =>
      'तपाईंले अहिले छोड्नुभयो भने प्रगति सुरक्षित हुनेछैन।';

  @override
  String get donorStay => 'जारी राख्नुहोस्';

  @override
  String get donorLeave => 'छोड्नुहोस्';

  @override
  String get editDonorTitle => 'रक्तदाता प्रोफाइल सम्पादन गर्नुहोस्';

  @override
  String get editDonorSubtitle =>
      'सही अनुरोधसँग जोड्न आफ्नो विवरण अद्यावधिक राख्नुहोस्।';

  @override
  String get editDonorBloodGroupChangeTitle => 'रक्त समूह परिवर्तन गर्नुहुन्छ?';

  @override
  String get editDonorBloodGroupChangeBody =>
      'तपाईंको रक्त समूह मिल्ने अनुरोधसँग जोड्न प्रयोग गरिन्छ। नयाँ समूह रक्त परीक्षण वा रक्तदाता कार्डले पुष्टि गरेको हो भनी सुनिश्चित गर्नुहोस्।';

  @override
  String get editDonorBloodGroupChangeConfirm => 'रक्त समूह परिवर्तन गर्नुहोस्';

  @override
  String get editDonorLocationTitle => 'अनुमानित स्थान';

  @override
  String get editDonorLocationSet => 'स्थान तोकिएको छ';

  @override
  String get editDonorLocationNotSet =>
      'अझै स्थान सुरक्षित छैन। सुरक्षित गर्नुअघि स्थान अद्यावधिक गर्नुहोस्।';

  @override
  String get editDonorUpdateLocation => 'मेरो स्थान अद्यावधिक गर्नुहोस्';

  @override
  String get editDonorSave => 'परिवर्तन सुरक्षित गर्नुहोस्';

  @override
  String get editDonorNoProfile => 'रक्तदाता प्रोफाइल भेटिएन।';

  @override
  String get navHome => 'होम';

  @override
  String get navRequests => 'अनुरोध';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navProfile => 'प्रोफाइल';

  @override
  String get homeGreetingGeneric => 'नमस्ते';

  @override
  String homeGreetingName(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get homeSubtitleFindDonors => 'नजिकैका रक्तदाता खोज्नुहोस्';

  @override
  String homeDonorSubtitle(String district, String bloodGroup) {
    return '$district • $bloodGroup';
  }

  @override
  String get homeNotifications => 'सूचनाहरू';

  @override
  String get homeLanguageToggleTooltip => 'भाषा परिवर्तन गर्नुहोस्';

  @override
  String get languageShortNepali => 'नेपाली';

  @override
  String get languageShortEnglish => 'EN';

  @override
  String get homeRequestBloodTitle => 'रगत अनुरोध गर्नुहोस्';

  @override
  String get homeRequestBloodSubtitle => '१ मिनेटभन्दा कम लाग्छ';

  @override
  String get homeNearbyTitle => 'नजिकका आकस्मिक अनुरोधहरू';

  @override
  String get homeViewAll => 'सबै हेर्नुहोस्';

  @override
  String get homeAvailabilityPausedTitle => 'अहिले उपलब्ध छैन';

  @override
  String get homeAvailabilityToggleLabel => 'उपलब्धता परिवर्तन गर्नुहोस्';

  @override
  String get homeCouldNotLoadProfile =>
      'तपाईंको रक्तदाता प्रोफाइल लोड गर्न सकिएन';

  @override
  String get homeCouldNotLoadEligibility => 'तपाईंको योग्यता जाँच्न सकिएन';

  @override
  String get homeCouldNotLoadYourRequests => 'तपाईंका अनुरोधहरू लोड गर्न सकिएन';

  @override
  String get homeEligibilityCanDonateNow =>
      'तपाईं अहिले रक्तदान गर्न योग्य हुनुहुन्छ';

  @override
  String homeEligibilityInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिनपछि रक्तदान गर्न योग्य',
      one: '१ दिनपछि रक्तदान गर्न योग्य',
    );
    return '$_temp0';
  }

  @override
  String get homeBecomeDonorTitle => 'रक्तदाता बन्नुहोस्';

  @override
  String get homeBecomeDonorBody =>
      'नजिकैका मानिसहरूलाई उपयुक्त रगत भेट्टाउन मद्दत गर्न दर्ता गर्नुहोस्।';

  @override
  String get homeMyRequestsTitle => 'तपाईंका खुला अनुरोधहरू';

  @override
  String homeMyRequestsUnits(int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units युनिट',
      one: '१ युनिट',
    );
    return '$_temp0';
  }

  @override
  String get offlineTitle => 'तपाईं अफलाइन हुनुहुन्छ';

  @override
  String get offlineBody => 'इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get retryConnection => 'जडान पुनः प्रयास गर्नुहोस्';

  @override
  String neededByDateTime(String dateTime) {
    return '$dateTime सम्म आवश्यक';
  }

  @override
  String get nearbyRadiusLabel => 'खोज दायरा';

  @override
  String nearbyRadiusOption(int km) {
    return '$km कि.मि.';
  }

  @override
  String get nearbyFilterAll => 'सबै';

  @override
  String get nearbyFilterUrgent => 'आकस्मिक र गम्भीर';

  @override
  String get nearbyFilterCanDonate => 'रक्तदान गर्न मिल्ने';

  @override
  String get nearbyLocationExplanationTitle => 'नजिकैका अनुरोधहरू हेर्नुहोस्';

  @override
  String get nearbyLocationExplanationBody =>
      'नजिकका रक्त अनुरोधहरू हेर्न स्थान पहुँच अनुमति दिनुहोस्। तपाईंको अनुमानित स्थान दूरी अनुसार क्रमबद्ध गर्न मात्र प्रयोग गरिन्छ र अरूलाई कहिल्यै देखाइँदैन।';

  @override
  String get nearbyUseMyLocation => 'मेरो स्थान प्रयोग गर्नुहोस्';

  @override
  String get nearbyViewDetails => 'विवरण हेर्नुहोस्';

  @override
  String get nearbyDetailsTitle => 'अनुरोध विवरण';

  @override
  String get nearbyDetailHospital => 'अस्पताल';

  @override
  String get nearbyDetailBloodGroup => 'आवश्यक रक्त समूह';

  @override
  String get nearbyDetailUrgency => 'आकस्मिकता';

  @override
  String get nearbyDetailNeededBy => 'आवश्यक समय';

  @override
  String get nearbyDetailDistance => 'करिब दूरी';

  @override
  String nearbyDistanceValue(String distance) {
    return '$distance कि.मि.';
  }

  @override
  String nearbyDistanceAway(String distance) {
    return 'करिब $distance कि.मि. टाढा';
  }

  @override
  String get urgencyNormal => 'सामान्य';

  @override
  String get urgencyUrgent => 'आकस्मिक';

  @override
  String get urgencyCritical => 'गम्भीर';

  @override
  String get nearbyYouCanHelp => 'तपाईं सहयोग गर्न सक्नुहुन्छ';

  @override
  String get nearbyEmptyTitle => 'नजिकका सबै अनुरोध पूरा भएका छन्';

  @override
  String get nearbyEmptyBody =>
      'अहिले नजिकै कुनै खुला अनुरोध छैन। कसैलाई तपाईंको सहयोग चाहिएमा हामी तपाईंलाई जानकारी गराउनेछौं।';

  @override
  String get nearbyFilterEmptyTitle => 'यो फिल्टरसँग मिल्ने अनुरोध छैन';

  @override
  String get nearbyFilterEmptyBody =>
      'नजिकका अनुरोध हेर्न अर्को फिल्टर प्रयास गर्नुहोस्।';

  @override
  String get nearbyClearFilter => 'सबै देखाउनुहोस्';

  @override
  String get nearbyErrorTitle => 'नजिकका अनुरोधहरू लोड गर्न सकिएन';

  @override
  String get nearbyErrorBody =>
      'आफ्नो इन्टरनेट जडान जाँच गरेर फेरि प्रयास गर्नुहोस्।';

  @override
  String get nearbyOfflineTitle => 'तपाईं अफलाइन हुनुहुन्छ';

  @override
  String get nearbyOfflineBody =>
      'प्रत्यक्ष रक्तदाता अनुरोधका लागि इन्टरनेट जडान आवश्यक छ। अद्यावधिक हेर्न पुनः जडान गर्नुहोस्।';

  @override
  String get nearbyRetryConnection => 'जडान पुनः प्रयास गर्नुहोस्';

  @override
  String get nearbyRequestUnavailable => 'यो अनुरोध अब उपलब्ध छैन।';

  @override
  String get profileTabTitle => 'प्रोफाइल';

  @override
  String get profileFallbackName => 'तपाईंको खाता';

  @override
  String get profileAccountSection => 'खाता';

  @override
  String get profileEmailLabel => 'इमेल';

  @override
  String get profilePhoneLabel => 'फोन';

  @override
  String get profileNotAdded => 'थपिएको छैन';

  @override
  String get profileDonorCardTitle => 'मेरो रक्तदाता प्रोफाइल';

  @override
  String get profileDonorCardEmptyTitle => 'रक्तदाता बन्नुहोस्';

  @override
  String get profileDonorCardSubtitle =>
      'दर्ता हुनुहोस् वा आफ्नो उपलब्धता व्यवस्थापन गर्नुहोस्।';

  @override
  String get comingSoon => 'छिट्टै आउँदैछ';

  @override
  String get requestsPlaceholderBody =>
      'रक्त अनुरोध विवरण र प्रतिक्रियाहरू आगामी अद्यावधिकमा आउँदैछन्।';

  @override
  String get historyPlaceholderBody =>
      'तपाईंको रक्तदान र अनुरोध इतिहास छिट्टै यहाँ देखिनेछ।';

  @override
  String get notificationsPlaceholderBody =>
      'अनुरोध सूचना र अद्यावधिकहरू छिट्टै यहाँ देखिनेछन्।';

  @override
  String get newRequestPlaceholderBody =>
      'रक्त अनुरोध सिर्जना गर्ने सुविधा आगामी अद्यावधिकमा आउँदैछ।';

  @override
  String get requestNewTitle => 'रगत अनुरोध गर्नुहोस्';

  @override
  String get requestNewSubtitle =>
      'के चाहिन्छ भन्नुहोस्। नजिकैका रक्तदातालाई जानकारी दिइनेछ।';

  @override
  String requestStepOf(int step) {
    return 'चरण $step / २';
  }

  @override
  String get requestBloodGroupLabel => 'आवश्यक रक्त समूह';

  @override
  String get requestUnitsLabel => 'आवश्यक युनिट';

  @override
  String requestUnitsValue(int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units युनिट',
      one: '१ युनिट',
    );
    return '$_temp0';
  }

  @override
  String get requestUnitsDecrease => 'युनिट घटाउनुहोस्';

  @override
  String get requestUnitsIncrease => 'युनिट बढाउनुहोस्';

  @override
  String get requestHospitalLabel => 'अस्पताल';

  @override
  String get requestHospitalHint => 'अस्पतालको नाम खोज्नुहोस् वा लेख्नुहोस्';

  @override
  String get requestRecentHospitals => 'हालैका अस्पतालहरू';

  @override
  String get requestMapSelect => 'अस्पतालको स्थान छान्नुहोस्';

  @override
  String get requestMapChange => 'स्थान परिवर्तन गर्नुहोस्';

  @override
  String get requestMapSelected => 'अस्पतालको स्थान छानिएको छ';

  @override
  String get requestNeededByLabel => 'कहिलेसम्म आवश्यक छ';

  @override
  String get requestPresetWithin3Hours => '३ घण्टाभित्र';

  @override
  String get requestPresetToday => 'आज, साँझ ६ बजे';

  @override
  String get requestPresetTomorrow => 'भोलि, बिहान ९ बजे';

  @override
  String get requestPresetCustom => 'मिति र समय छान्नुहोस्';

  @override
  String get requestUrgencyLabel => 'आकस्मिकता';

  @override
  String get requestUrgencyNormalHint => 'एक-दुई दिनभित्र';

  @override
  String get requestUrgencyUrgentHint => 'केही घण्टाभित्र आवश्यक';

  @override
  String get requestUrgencyCriticalHint => 'जीवनको जोखिम, तुरुन्तै';

  @override
  String get requestNoteLabel => 'रक्तदाताका लागि टिप्पणी (ऐच्छिक)';

  @override
  String get requestNoteHint =>
      'वार्ड, प्रवेशद्वार वा अन्य उपयोगी विवरण। फोन नम्बर नराख्नुहोस्।';

  @override
  String get requestNotePrivacyWarning =>
      'टिप्पणीबाट फोन नम्बर वा व्यक्तिगत विवरण हटाउनुहोस्।';

  @override
  String get requestReviewButton => 'अनुरोध समीक्षा गर्नुहोस्';

  @override
  String get requestLeaveTitle => 'यो अनुरोध खारेज गर्नुहुन्छ?';

  @override
  String get requestLeaveBody => 'तपाईंको विवरण सुरक्षित हुनेछैन।';

  @override
  String get requestKeepEditing => 'सम्पादन जारी राख्नुहोस्';

  @override
  String get requestDiscard => 'खारेज गर्नुहोस्';

  @override
  String get requestDuplicateTitle => 'तपाईंको पहिले नै एउटा खुला अनुरोध छ';

  @override
  String get requestDuplicateBody =>
      'तपाईंले यो अनुरोध पनि पठाउन सक्नुहुन्छ। रक्तदाताले दुवै देख्न सक्छन्।';

  @override
  String get requestSendAnyway => 'जे भए पनि पठाउनुहोस्';

  @override
  String get requestCancel => 'रद्द गर्नुहोस्';

  @override
  String get requestOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। पठाउन पुनः जडान गर्नुहोस्।';

  @override
  String get requestSubmitFailed =>
      'अनुरोध पठाउन सकिएन। कृपया पुन: प्रयास गर्नुहोस्।';

  @override
  String get requestReviewTitle => 'अनुरोध समीक्षा';

  @override
  String get requestReviewSubtitle =>
      'रक्तदातालाई जानकारी दिनुअघि विवरण जाँच्नुहोस्।';

  @override
  String get requestReviewBloodGroup => 'रक्त समूह';

  @override
  String get requestReviewUnits => 'युनिट';

  @override
  String get requestReviewHospital => 'अस्पताल';

  @override
  String get requestReviewLocation => 'स्थान';

  @override
  String get requestReviewNeededBy => 'आवश्यक समय';

  @override
  String get requestReviewUrgency => 'आकस्मिकता';

  @override
  String get requestReviewNote => 'टिप्पणी';

  @override
  String get requestReviewNoNote => 'टिप्पणी थपिएको छैन';

  @override
  String get requestReviewEdit => 'सम्पादन';

  @override
  String get requestReviewPhoneTitle => 'तपाईंको फोन नम्बर';

  @override
  String get requestReviewPhonePrivacy =>
      'स्वीकार गर्ने रक्तदातासँग मात्र साझा गरिन्छ।';

  @override
  String get requestReviewChangePhone => 'परिवर्तन';

  @override
  String get requestReviewNotice =>
      'अस्पताल नजिकका मिल्ने रक्तदातालाई जानकारी दिनेछौं। यसले रक्तदाता पाइने ग्यारेन्टी गर्दैन।';

  @override
  String get requestSendRequest => 'अनुरोध पठाउनुहोस्';

  @override
  String get requestSending => 'अनुरोध पठाउँदै…';

  @override
  String get requestSuccessTitle => 'अनुरोध पठाइयो';

  @override
  String get requestSuccessBody =>
      'अस्पताल नजिकका मिल्ने रक्तदातालाई जानकारी दिइँदैछ। होमबाट प्रतिक्रिया हेर्न सक्नुहुन्छ।';

  @override
  String get requestViewRequest => 'अनुरोध हेर्नुहोस्';

  @override
  String get requestBackHome => 'होममा फर्कनुहोस्';

  @override
  String get requestPlaceholderTitle => 'अनुरोध विवरण';

  @override
  String get requestPlaceholderBody =>
      'यो अनुरोधका प्रतिक्रिया र रक्तदाता मिलान आगामी अद्यावधिकमा आउनेछन्।';

  @override
  String get requestMapTitle => 'अस्पतालको स्थान';

  @override
  String get requestMapInstructions =>
      'पिन अस्पतालको प्रवेशद्वारमा राख्न नक्सा तान्नुहोस्।';

  @override
  String get requestMapUseCurrent => 'मेरो स्थान प्रयोग गर्नुहोस्';

  @override
  String get requestMapConfirm => 'यो स्थान प्रयोग गर्नुहोस्';

  @override
  String get requestMapLocating => 'तपाईंको स्थान पत्ता लगाउँदै…';

  @override
  String get requestMapPermissionTitle => 'स्थान अनुमति आवश्यक छ';

  @override
  String get requestMapPermissionBody =>
      'नक्सा तपाईंको स्थानमा केन्द्रित गर्न स्थान पहुँच अनुमति दिनुहोस्। नक्सा तानेर पिन पनि राख्न सक्नुहुन्छ।';

  @override
  String get requestMapServicesTitle => 'स्थान सेवा खोल्नुहोस्';

  @override
  String get requestMapServicesBody =>
      'स्थान बन्द छ। नक्सा तानेर अस्पताल छान्न सक्नुहुन्छ।';

  @override
  String get requestMapUnavailable =>
      'तपाईंको स्थान पत्ता लागेन। नक्सा तानेर अस्पताल छान्नुहोस्।';

  @override
  String get requestMapOpenSettings => 'सेटिङ खोल्नुहोस्';

  @override
  String get requestMapTryAgain => 'पुन: प्रयास';

  @override
  String get requestMapBack => 'फर्कनुहोस्';

  @override
  String get requestPhoneMissing =>
      'रक्तदाताले सम्पर्क गर्न फोन नम्बर थप्नुहोस्।';

  @override
  String get requestAddPhone => 'फोन नम्बर थप्नुहोस्';

  @override
  String get completeProfileEditTitle => 'फोन नम्बर सम्पादन गर्नुहोस्';

  @override
  String get completeProfileSavePhone => 'फोन नम्बर सुरक्षित गर्नुहोस्';

  @override
  String get errorInvalidUnits => '१ देखि १० युनिटसम्म छान्नुहोस्।';

  @override
  String get errorHospitalRequired => 'अस्पतालको नाम लेख्नुहोस्।';

  @override
  String get errorInvalidHospitalName =>
      'अस्पतालको नाम २–१०० अक्षरको हुनुपर्छ।';

  @override
  String get errorNeededByRequired =>
      'रगत कहिले आवश्यक छ भन्ने समय छान्नुहोस्।';

  @override
  String get errorNeededByTooSoon =>
      'अबदेखि कम्तीमा १५ मिनेटपछिको समय छान्नुहोस्।';

  @override
  String get errorNeededByTooFar => 'अबदेखि ७ दिनभित्रको समय छान्नुहोस्।';

  @override
  String get errorNoteTooLong => 'टिप्पणी २०० अक्षरभित्र राख्नुहोस्।';

  @override
  String get errorHospitalLocationRequired =>
      'नक्सामा अस्पतालको स्थान छान्नुहोस्।';

  @override
  String get searchingTitle => 'रक्तदाता खोज्दै';

  @override
  String get searchingLoading => 'अस्पताल नजिक रक्तदाता जाँच्दै…';

  @override
  String get searchingRadarLabel => 'मिल्ने रक्तदाता खोज्दै';

  @override
  String get searchingHeroSearching => 'रक्तदाता खोज्दै';

  @override
  String get searchingHeroResponding => 'रक्तदाताले प्रतिक्रिया दिँदैछन्';

  @override
  String get searchingHeroEnoughAccepted => 'पर्याप्त रक्तदाताले स्वीकार गरे';

  @override
  String get searchingHeroFulfilled => 'अनुरोध पूरा भयो';

  @override
  String get searchingHeroCancelled => 'अनुरोध रद्द गरियो';

  @override
  String get searchingHeroExpired => 'अनुरोधको समय सकियो';

  @override
  String searchingHeroSubtitle(
    Object bloodGroup,
    Object hospital,
    Object radius,
  ) {
    return '$hospital वरपर $radius किमीभित्रका मिल्ने $bloodGroup रक्तदातालाई जानकारी दिँदैछौं।';
  }

  @override
  String get searchingHeroSubtitleEnough =>
      'यो अनुरोधका लागि पर्याप्त रक्तदाताले स्वीकार गरेका छन्।';

  @override
  String get searchingFulfilledBody =>
      'पर्याप्त रक्तदाताले स्वीकार गरेका छन्। रक्तदान मिलाउन तिनीहरूलाई हेर्नुहोस्।';

  @override
  String get searchingCancelledBody =>
      'रक्तदाताले अब यो अनुरोध देख्न वा प्रतिक्रिया दिन सक्दैनन्।';

  @override
  String get searchingExpiredBody =>
      'यो अनुरोध अब सक्रिय छैन। रगत अझै आवश्यक भए नयाँ अनुरोध बनाउनुहोस्।';

  @override
  String get searchingLoadFailedTitle => 'यो अनुरोध लोड गर्न सकिएन';

  @override
  String get searchingNotFoundTitle => 'अनुरोध भेटिएन';

  @override
  String get searchingNotFoundBody =>
      'यो अनुरोध हटाइएको हुन सक्छ, वा तपाईंसँग यसको पहुँच छैन।';

  @override
  String searchingOfflineBanner(Object time) {
    return 'अफलाइन — अन्तिम अद्यावधिक $time देखाइँदै';
  }

  @override
  String get searchingRefreshFailed =>
      'रिफ्रेस गर्न सकिएन। नवीनतम डेटा देखाइँदै';

  @override
  String get searchingLiveCounts => 'प्रत्यक्ष प्रतिक्रिया';

  @override
  String get searchingStatNotified => 'जानकारी दिइएका';

  @override
  String get searchingStatAccepted => 'स्वीकार गरेका';

  @override
  String get searchingStatDeclined => 'अस्वीकार गरेका';

  @override
  String searchingAcceptedProgress(Object accepted, Object units) {
    return '$units युनिटमध्ये $accepted स्वीकार भयो';
  }

  @override
  String get searchingAreaTitle => 'खोज क्षेत्र';

  @override
  String searchingRadiusValue(Object radius) {
    return '$radius किमीभित्र';
  }

  @override
  String searchingRadiusHint(Object maxRadius) {
    return 'आवश्यक परे खोज $maxRadius किमीसम्म फैलाउनेछौं।';
  }

  @override
  String searchingNextBatchIn(num minutes) {
    return 'अर्को ब्याच $minutes मिनेटमा';
  }

  @override
  String get searchingNextBatchSoon => 'अर्को ब्याच चाँडै सुरु हुँदैछ';

  @override
  String searchingExpiresIn(Object duration) {
    return '$duration मा समाप्त';
  }

  @override
  String get searchingExpiresSoon => 'चाँडै समाप्त हुँदैछ';

  @override
  String searchingDurationHoursMinutes(num hours, num minutes) {
    return '$hours घण्टा $minutes मिनेट';
  }

  @override
  String searchingDurationMinutes(num minutes) {
    return '$minutes मिनेट';
  }

  @override
  String get searchingAcceptedTitle => 'रक्तदाताले स्वीकार गरे';

  @override
  String get searchingAcceptedTitleEnough => 'पर्याप्त रक्तदाताले स्वीकार गरे';

  @override
  String get searchingAcceptedBody =>
      'तिनीहरू रक्तदान गर्न तयार छन्। स्वीकार गरेका रक्तदाता हेर्न अनुरोध खोल्नुहोस्।';

  @override
  String get searchingViewDonors => 'रक्तदाता हेर्नुहोस्';

  @override
  String get searchingNoDonorsTitle => 'नजिकै अहिलेसम्म कुनै रक्तदाता भेटिएन';

  @override
  String get searchingNoDonorsBody =>
      'रक्तदाता दर्ता हुँदै जाँदा हामी जाँचिरहनेछौं र क्षेत्र फैलाउनेछौं। तपाईंले यो पनि गर्न सक्नुहुन्छ:';

  @override
  String get searchingTipShare =>
      'आफ्नो अनुरोधलाई विश्वासिला मानिसहरूसँग साझा गर्नुहोस्।';

  @override
  String get searchingTipReachable =>
      'फोन नजिकै राख्नुहोस् ताकि छिटो प्रतिक्रिया दिन सक्नुहुन्छ।';

  @override
  String get searchingTipExpand =>
      'चाँडै फेरि हेर्नुहोस् — खोज क्षेत्र स्वतः फैलिन्छ।';

  @override
  String get searchingShare => 'अनुरोध साझा गर्नुहोस्';

  @override
  String get searchingShareSubject => 'रक्त अनुरोध';

  @override
  String get searchingShareFailed =>
      'साझा गर्न खोल्न सकिएन। कृपया पुन: प्रयास गर्नुहोस्।';

  @override
  String get searchingCancelRequest => 'अनुरोध रद्द गर्नुहोस्';

  @override
  String get searchingCancelTitle => 'यो अनुरोध रद्द गर्नुहुन्छ?';

  @override
  String get searchingCancelBody =>
      'रक्तदाताले अब अपडेट पाउने छैनन् र प्रतिक्रिया दिन सक्दैनन्।';

  @override
  String get searchingKeepRequest => 'अनुरोध राख्नुहोस्';

  @override
  String get searchingCancelling => 'रद्द गर्दै…';

  @override
  String get searchingCreateSimilar => 'मिल्दो अनुरोध बनाउनुहोस्';

  @override
  String get searchingDetailsTitle => 'अनुरोध विवरण';

  @override
  String get errorRequestNotFound => 'यो अनुरोध भेटिएन।';

  @override
  String get myRequestsTitle => 'मेरा अनुरोधहरू';

  @override
  String get myRequestsFilterAll => 'सबै';

  @override
  String get myRequestsFilterOpen => 'खुला';

  @override
  String get myRequestsFilterCompleted => 'सम्पन्न';

  @override
  String get myRequestsFilterClosed => 'बन्द';

  @override
  String get myRequestsStatusOpen => 'खुला';

  @override
  String get myRequestsStatusCompleted => 'सम्पन्न';

  @override
  String get myRequestsStatusCancelled => 'रद्द';

  @override
  String get myRequestsStatusExpired => 'म्याद सकिएको';

  @override
  String myRequestsAcceptedOfNeeded(int accepted, int needed) {
    return '$needed मध्ये $accepted ले स्वीकारे';
  }

  @override
  String myRequestsCreatedOn(String date) {
    return '$date मा बनाइएको';
  }

  @override
  String get myRequestsEmptyTitle => 'अहिलेसम्म कुनै रक्त अनुरोध छैन';

  @override
  String get myRequestsEmptyBody =>
      'तपाईंले पठाएका अनुरोधहरू यहाँ देखिनेछन् ताकि रक्तदाताको प्रतिक्रिया ट्र्याक गर्न सकियोस्।';

  @override
  String get myRequestsEmptyFilteredTitle => 'यस फिल्टरमा कुनै अनुरोध छैन';

  @override
  String get myRequestsEmptyFilteredBody =>
      'फिल्टर परिवर्तन गर्नुहोस् वा नयाँ रक्त अनुरोध बनाउनुहोस्।';

  @override
  String get myRequestsLoadFailedTitle => 'तपाईंका अनुरोधहरू लोड गर्न सकिएन';

  @override
  String get myRequestsOfflineBanner =>
      'तपाईं अफलाइन हुनुहुन्छ। लोड गरिएका अनुरोधहरू देखाइँदैछ।';

  @override
  String get myRequestsLoadMoreFailed => 'थप अनुरोधहरू लोड गर्न सकिएन।';

  @override
  String get myRequestsRefreshFailed => 'अनुरोधहरू रिफ्रेस गर्न सकिएन।';

  @override
  String get requestDetailTitle => 'अनुरोध विवरण';

  @override
  String get requestDetailNoteLabel => 'टिप्पणी';

  @override
  String get requestDetailMapTitle => 'अस्पतालको स्थान';

  @override
  String get requestDetailGetDirections => 'दिशा हेर्नुहोस्';

  @override
  String get requestDetailDirectionsFailed => 'यस डिभाइसमा नक्सा खोल्न सकिएन।';

  @override
  String get requestDetailTimelineTitle => 'स्थिति विवरण';

  @override
  String get requestDetailTimelineCreated => 'अनुरोध सिर्जना गरियो';

  @override
  String requestDetailTimelineNotified(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रक्तदातालाई जानकारी दिइयो',
      one: '१ रक्तदातालाई जानकारी दिइयो',
      zero: 'नजिकका रक्तदातालाई जानकारी पठाउने प्रतीक्षामा',
    );
    return '$_temp0';
  }

  @override
  String requestDetailTimelineAccepted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पहिलो रक्तदाताले स्वीकार गरे ($count)',
      one: 'पहिलो रक्तदाताले स्वीकार गरे (१)',
      zero: 'रक्तदाताले स्वीकार गर्ने प्रतीक्षामा',
    );
    return '$_temp0';
  }

  @override
  String requestDetailTimelineDonated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रक्तदान पुष्टि भयो',
      one: '१ रक्तदान पुष्टि भयो',
      zero: 'अस्पतालमा रक्तदान',
    );
    return '$_temp0';
  }

  @override
  String get requestDetailTimelineCompleted => 'सम्पन्न भयो';

  @override
  String get requestDetailTimelineCancelled => 'रद्द गरियो';

  @override
  String get requestDetailTimelineExpired => 'म्याद सकियो';

  @override
  String get requestDetailLiveTitle => 'प्रत्यक्ष खोजी';

  @override
  String get requestDetailOpenLiveSearch => 'प्रत्यक्ष खोजी खोल्नुहोस्';

  @override
  String get requestDetailDonorsTitle => 'रक्तदाताहरू';

  @override
  String requestDetailDonorNumber(int number) {
    return 'रक्तदाता $number';
  }

  @override
  String get requestDetailDonorStatusAccepted => 'स्वीकार गरेको';

  @override
  String get requestDetailDonorStatusDonated => 'रक्तदान गरेको';

  @override
  String get requestDetailDonorEmptyTitle =>
      'अहिलेसम्म कुनै रक्तदाताले स्वीकार गरेका छैनन्';

  @override
  String get requestDetailDonorEmptyBody =>
      'मिल्ने रक्तदाताले स्वीकार गरेपछि तिनीहरू यहाँ गोप्य रूपमा देखिनेछन्।';

  @override
  String get requestDetailContactButton => 'सम्पर्क';

  @override
  String get requestDetailContactSoon => 'अर्को अपडेटमा उपलब्ध हुनेछ';

  @override
  String get requestDetailAgoJustNow => 'भर्खरै स्वीकार गरियो';

  @override
  String requestDetailAgoMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes मिनेट अघि स्वीकार गरियो',
      one: '१ मिनेट अघि स्वीकार गरियो',
    );
    return '$_temp0';
  }

  @override
  String requestDetailAgoHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours घण्टा अघि स्वीकार गरियो',
      one: '१ घण्टा अघि स्वीकार गरियो',
    );
    return '$_temp0';
  }

  @override
  String requestDetailAgoDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन अघि स्वीकार गरियो',
      one: '१ दिन अघि स्वीकार गरियो',
    );
    return '$_temp0';
  }

  @override
  String get requestDetailMarkCompleted => 'सम्पन्न भएको चिन्ह लगाउनुहोस्';

  @override
  String get requestDetailCompleteTitle =>
      'अनुरोध सम्पन्न भयो भनी चिन्ह लगाउनुहुन्छ?';

  @override
  String get requestDetailCompleteBody =>
      'तपाईंले आवश्यक रगत पाइसक्नुभयो भनी पुष्टि गर्नुहोस्। जानकारी दिइएका रक्तदाताहरूलाई यो अनुरोध बन्द भएको सूचित गरिनेछ।';

  @override
  String get requestDetailConfirmComplete => 'हो, सम्पन्न भयो';

  @override
  String get requestDetailCancelBody =>
      'जानकारी दिइएका र स्वीकार गरेका रक्तदाताहरूलाई अब रगत आवश्यक नभएको सूचित गरिनेछ।';

  @override
  String get requestDetailCompleting => 'सम्पन्न गर्दै…';

  @override
  String get requestDetailBackButton => 'पछाडि जानुहोस्';

  @override
  String get requestDetailOfflineBanner =>
      'तपाईं अफलाइन हुनुहुन्छ। अन्तिम लोड गरिएको विवरण देखाइँदैछ।';

  @override
  String get requestDetailRefreshFailed => 'विवरण रिफ्रेस गर्न सकिएन।';

  @override
  String get errorMatchNotFound => 'यो अनुरोध अब उपलब्ध छैन।';

  @override
  String get requestsTabMyRequests => 'मेरा अनुरोधहरू';

  @override
  String get requestsTabForMe => 'मेरा लागि';

  @override
  String get incomingFilterPending => 'प्रतीक्षामा';

  @override
  String get incomingFilterAccepted => 'स्वीकार गरिएका';

  @override
  String get incomingFilterPast => 'पुराना';

  @override
  String get incomingFilterAll => 'सबै';

  @override
  String get incomingListTitle => 'मेरा लागि अनुरोधहरू';

  @override
  String incomingPendingBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अनुरोध प्रतीक्षामा',
      one: '१ अनुरोध प्रतीक्षामा',
    );
    return '$_temp0';
  }

  @override
  String get incomingListEmptyTitle => 'अहिलेसम्म कुनै अनुरोध छैन';

  @override
  String get incomingListEmptyBody =>
      'नजिकै कसैलाई मिल्ने रक्त समूह चाहिएको अनुरोध यहाँ देखिनेछ।';

  @override
  String get incomingListFilteredEmptyTitle => 'यो फिल्टरमा कुनै अनुरोध छैन';

  @override
  String get incomingListFilteredEmptyBody =>
      'थप अनुरोध हेर्न अर्को फिल्टर छान्नुहोस्।';

  @override
  String get incomingListLoadFailed => 'आएका अनुरोधहरू लोड गर्न सकिएन।';

  @override
  String get incomingListOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। इन्टरनेट जडान गरेर पुन: प्रयास गर्नुहोस्।';

  @override
  String get incomingListRefreshFailed => 'आएका अनुरोधहरू रिफ्रेस गर्न सकिएन।';

  @override
  String get incomingListLoadMoreFailed => 'थप अनुरोधहरू लोड गर्न सकिएन।';

  @override
  String incomingDistanceApprox(String distance) {
    return 'करिब $distance कि.मि. टाढा';
  }

  @override
  String incomingTimeLeftMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes मिनेट बाँकी',
      one: '१ मिनेट बाँकी',
      zero: 'एक मिनेटभन्दा कम बाँकी',
    );
    return '$_temp0';
  }

  @override
  String incomingTimeLeftHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours घण्टा बाँकी',
      one: '१ घण्टा बाँकी',
    );
    return '$_temp0';
  }

  @override
  String incomingTimeLeftDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन बाँकी',
      one: '१ दिन बाँकी',
    );
    return '$_temp0';
  }

  @override
  String incomingUnits(int units) {
    String _temp0 = intl.Intl.pluralLogic(
      units,
      locale: localeName,
      other: '$units युनिट आवश्यक',
      one: '१ युनिट आवश्यक',
    );
    return '$_temp0';
  }

  @override
  String get incomingStatusPending => 'प्रतीक्षामा';

  @override
  String get incomingStatusAccepted => 'स्वीकार गरिएको';

  @override
  String get incomingStatusDeclined => 'अस्वीकार गरिएको';

  @override
  String get incomingStatusDonated => 'रक्तदान गरिएको';

  @override
  String get incomingExpired => 'म्याद सकियो';

  @override
  String get incomingDetailTitle => 'नजिकै कसैलाई रगत चाहिएको छ';

  @override
  String get incomingDetailNotFoundTitle => 'अनुरोध भेटिएन';

  @override
  String get incomingDetailNotFoundBody =>
      'यो अनुरोध अब तपाईंका लागि उपलब्ध छैन।';

  @override
  String get incomingDetailLoadFailed => 'यो अनुरोध लोड गर्न सकिएन।';

  @override
  String get incomingDetailOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। यो अनुरोध हेर्न इन्टरनेट जडान गर्नुहोस्।';

  @override
  String get incomingClosedBanner => 'यो अनुरोध बन्द भइसकेको छ।';

  @override
  String get incomingAcceptButton => 'स्वीकार गर्नुहोस्';

  @override
  String get incomingDeclineButton => 'अस्वीकार गर्नुहोस्';

  @override
  String get incomingAcceptConfirmTitle => 'यो अनुरोध स्वीकार गर्नुहुन्छ?';

  @override
  String get incomingAcceptConfirmBody =>
      'तपाईंले स्वीकार गरेपछि तपाईंको नाम र फोन नम्बर रगत माग्ने व्यक्तिलाई देखाइनेछ।';

  @override
  String get incomingDeclineConfirmTitle => 'यो अनुरोध अस्वीकार गर्नुहुन्छ?';

  @override
  String get incomingDeclineConfirmBody =>
      'अस्वीकार गरेपछि तपाईंले यस अनुरोधमा प्रतिक्रिया दिन सक्नुहुने छैन।';

  @override
  String get incomingNotNow => 'अहिले होइन';

  @override
  String get incomingAcceptSuccess =>
      'तपाईंले अनुरोध स्वीकार गर्नुभयो। अब सम्पर्क विवरण उपलब्ध छन्।';

  @override
  String get incomingDeclineSuccess => 'तपाईंले अनुरोध अस्वीकार गर्नुभयो।';

  @override
  String get incomingRequestFull =>
      'पर्याप्त रक्तदाताले स्वीकार गरिसक्नुभएको छ। धन्यवाद!';

  @override
  String get incomingRequestClosed => 'यो अनुरोध बन्द भइसकेको छ।';

  @override
  String get incomingContactCardTitle => 'अनुरोधकर्ताको सम्पर्क';

  @override
  String get incomingContactUnavailable => 'सम्पर्क अब उपलब्ध छैन।';

  @override
  String get incomingContactLoading => 'सम्पर्क विवरण लोड हुँदैछ…';

  @override
  String get incomingSafetyText =>
      'रक्तदान स्वेच्छिक हो। कहिल्यै पैसा नदिनुहोस् वा नमाग्नुहोस्। अस्पतालमै भेट्नुहोस् र अस्पतालका कर्मचारीसँग पुष्टि गर्नुहोस्।';

  @override
  String get incomingReport => 'रिपोर्ट गर्नुहोस्';

  @override
  String get incomingReportComingSoon =>
      'रिपोर्ट गर्ने सुविधा आगामी अपडेटमा उपलब्ध हुनेछ।';

  @override
  String get incomingWithdrawButton => 'अब रक्तदान गर्न सक्दिनँ';

  @override
  String get incomingWithdrawTitle => 'स्वीकार गरेको फिर्ता लिनुहुन्छ?';

  @override
  String get incomingWithdrawBody =>
      'अब रक्तदान गर्न नसक्ने जानकारी अनुरोधकर्तालाई दिइनेछ।';

  @override
  String get incomingWithdrawSuccess => 'तपाईंको स्वीकृति फिर्ता लिइयो।';

  @override
  String get contactCall => 'फोन गर्नुहोस्';

  @override
  String get contactSms => 'एसएमएस';

  @override
  String get contactCopyNumber => 'नम्बर प्रतिलिपि गर्नुहोस्';

  @override
  String get contactNumberCopied => 'नम्बर प्रतिलिपि गरियो।';

  @override
  String get contactActionUnavailable =>
      'तपाईंको डिभाइसमा यो सुविधा उपलब्ध छैन। नम्बर प्रतिलिपि गर्न सक्नुहुन्छ।';

  @override
  String get contactDirections => 'अस्पताल जाने दिशा';

  @override
  String get contactDirectionsFailed => 'दिशा खोल्न सकिएन।';

  @override
  String get requesterContactSheetTitle => 'रक्तदाताको सम्पर्क';

  @override
  String get requesterContactSafetyText =>
      'कृपया रक्तदाता र अस्पतालसँग पुष्टि गर्नुहोस्।';

  @override
  String get requesterContactUnavailable => 'सम्पर्क अब उपलब्ध छैन।';

  @override
  String get requesterContactLoading => 'सम्पर्क विवरण लोड हुँदैछ…';

  @override
  String get donorLastDonationHelper =>
      'अनुरोधकर्ताले तपाईंको रक्तदान पुष्टि गर्दा यो स्वतः अद्यावधिक हुन्छ। एप बाहिर गरेको रक्तदानका लागि पनि तपाईंले यसलाई सेट गर्न सक्नुहुन्छ।';

  @override
  String get requestDetailMarkDonated => 'रक्तदान गरेको चिन्ह लगाउनुहोस्';

  @override
  String get requestDetailMarkingDonated => 'रक्तदान गरेको चिन्ह लगाउँदै…';

  @override
  String get markDonationDialogTitle =>
      'यो रक्तदान सम्पन्न भएको चिन्ह लगाउनुहुन्छ?';

  @override
  String markDonationDialogBody(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other:
          'यो रक्तदाताले रगत दान गरेको पुष्टि गर्नुहोस्। यो फिर्ता गर्न मिल्दैन। रक्तदाताको अन्तिम रक्तदान मिति अद्यावधिक हुनेछ र उनी $days दिनसम्म फेरि रक्तदान गर्न योग्य हुने छैनन्।',
      one:
          'यो रक्तदाताले रगत दान गरेको पुष्टि गर्नुहोस्। यो फिर्ता गर्न मिल्दैन। रक्तदाताको अन्तिम रक्तदान मिति अद्यावधिक हुनेछ र उनी १ दिनसम्म फेरि रक्तदान गर्न योग्य हुने छैनन्।',
    );
    return '$_temp0';
  }

  @override
  String get markDonationConfirm => 'हो, रक्तदान गरेको चिन्ह लगाउनुहोस्';

  @override
  String get markDonationCancel => 'रद्द गर्नुहोस्';

  @override
  String get markDonationSuccess =>
      'रक्तदान पुष्टि भयो। अनुरोध अद्यावधिक गर्नुभएकोमा धन्यवाद।';

  @override
  String get markDonationGapLoadFailed =>
      'रक्तदान अन्तराल लोड गर्न सकिएन। कृपया फेरि प्रयास गर्नुहोस्।';

  @override
  String get historyTitle => 'इतिहास';

  @override
  String get historyOverviewTitle => 'रक्तदान सारांश';

  @override
  String get historyTotalDonationsLabel => 'कुल रक्तदान';

  @override
  String historyDonationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रक्तदान',
      one: '१ रक्तदान',
      zero: 'अहिलेसम्म रक्तदान छैन',
    );
    return '$_temp0';
  }

  @override
  String historyNextEligibleDate(String date) {
    return 'रक्तदान गर्न अर्को योग्य मिति: $date';
  }

  @override
  String get historyOverviewRefreshFailed =>
      'रक्तदान सारांश रिफ्रेस गर्न सकिएन।';

  @override
  String get historySummaryOfflineBanner =>
      'तपाईं अफलाइन हुनुहुन्छ। पहिले लोड भएको रक्तदान सारांश देखाइएको छ।';

  @override
  String get historySummaryLoadFailed => 'रक्तदान सारांश लोड गर्न सकिएन।';

  @override
  String get historySummaryOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। रक्तदान सारांश लोड गर्न पुनः जडान गर्नुहोस्।';

  @override
  String get historyBecomeDonorTitle => 'आफ्नो रक्तदान यात्रा सुरु गर्नुहोस्';

  @override
  String get historyBecomeDonorBody =>
      'रक्तदान अभिलेख राख्न र नजिकैका मानिसहरूलाई सहयोग गर्न रक्तदाताको रूपमा दर्ता हुनुहोस्।';

  @override
  String get historyBecomeDonorAction => 'रक्तदाता बन्नुहोस्';

  @override
  String get historyDonorEmptyTitle => 'अहिलेसम्म रक्तदान अभिलेख छैन';

  @override
  String get historyDonorEmptyBody =>
      'अनुरोधकर्ताले तपाईंको रक्तदान पुष्टि गरेपछि त्यो यहाँ देखिनेछ।';

  @override
  String get historyMyDonationsTab => 'मेरा रक्तदान';

  @override
  String get historyMyRequestsTab => 'मेरा अनुरोध';

  @override
  String get historyViewAllDonations => 'सबै रक्तदान हेर्नुहोस्';

  @override
  String get historyDonationsLoadFailed => 'रक्तदान इतिहास लोड गर्न सकिएन।';

  @override
  String get historyDonationsOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। रक्तदान इतिहास लोड गर्न पुनः जडान गर्नुहोस्।';

  @override
  String get historyDonationsOfflineBanner =>
      'तपाईं अफलाइन हुनुहुन्छ। पहिले लोड भएका रक्तदान देखाइएका छन्।';

  @override
  String get historyDonationsRefreshFailed => 'रक्तदान रिफ्रेस गर्न सकिएन।';

  @override
  String get historyLoadMoreFailed => 'थप रक्तदान लोड गर्न सकिएन।';

  @override
  String get historyLoadMoreRequests => 'थप अनुरोध लोड गर्नुहोस्';

  @override
  String get historyPendingTitle => 'पुष्टिको प्रतीक्षामा';

  @override
  String get historyPendingEmptyTitle => 'पुष्टिको प्रतीक्षामा कुनै छैन';

  @override
  String get historyPendingEmptyBody =>
      'अनुरोधकर्ताले तपाईंको रक्तदान पुष्टि नगरेसम्म स्वीकार गरिएका अनुरोध यहाँ देखिन्छन्।';

  @override
  String get historyPendingBody =>
      'स्वीकार गरियो। रक्तदान मिलाउन अनुरोधकर्तासँग सम्पर्क गर्नुहोस्।';

  @override
  String historyPendingNeededBy(String date) {
    return '$date सम्म आवश्यक';
  }

  @override
  String get historyPendingLoadFailed =>
      'पुष्टिको प्रतीक्षामा रहेका अनुरोध लोड गर्न सकिएन।';

  @override
  String get historyPendingOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। प्रतीक्षामा रहेका पुष्टि हेर्न पुनः जडान गर्नुहोस्।';

  @override
  String get historyPendingOfflineBanner =>
      'तपाईं अफलाइन हुनुहुन्छ। पहिले लोड भएका पुष्टिहरू देखाइएका छन्।';

  @override
  String get historyPendingRefreshFailed =>
      'प्रतीक्षामा रहेका पुष्टि रिफ्रेस गर्न सकिएन।';

  @override
  String historyDonatedOn(String date) {
    return '$date मा रक्तदान';
  }

  @override
  String get historyRequestEmptyTitle =>
      'सम्पन्न वा बन्द भएका अनुरोध अहिलेसम्म छैनन्';

  @override
  String get historyRequestEmptyBody =>
      'तपाईंले सम्पन्न वा बन्द गर्नुभएका अनुरोध सन्दर्भका लागि यहाँ देखिनेछन्।';

  @override
  String get historyRequestCreateSimilar => 'त्यस्तै अनुरोध सिर्जना गर्नुहोस्';

  @override
  String get historyRequestsOffline =>
      'तपाईं अफलाइन हुनुहुन्छ। सम्पन्न र बन्द भएका अनुरोध हेर्न पुनः जडान गर्नुहोस्।';
}
