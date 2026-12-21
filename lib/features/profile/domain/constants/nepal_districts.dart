import 'package:blood_donor_finder/features/profile/domain/entities/district.dart';

/// All 77 districts of Nepal in English and Nepali.
const List<District> nepalDistricts = [
  // Koshi Province
  District(en: 'Bhojpur', ne: 'भोजपुर'),
  District(en: 'Dhankuta', ne: 'धनकुटा'),
  District(en: 'Ilam', ne: 'इलाम'),
  District(en: 'Jhapa', ne: 'झापा'),
  District(en: 'Khotang', ne: 'खोटाङ'),
  District(en: 'Morang', ne: 'मोरङ'),
  District(en: 'Okhaldhunga', ne: 'ओखलढुङ्गा'),
  District(en: 'Panchthar', ne: 'पाँचथर'),
  District(en: 'Sankhuwasabha', ne: 'सङ्खुवासभा'),
  District(en: 'Solukhumbu', ne: 'सोलुखुम्बु'),
  District(en: 'Sunsari', ne: 'सुनसरी'),
  District(en: 'Taplejung', ne: 'ताप्लेजुङ'),
  District(en: 'Terhathum', ne: 'तेह्रथुम'),
  District(en: 'Udayapur', ne: 'उदयपुर'),

  // Madhesh Province
  District(en: 'Bara', ne: 'बारा'),
  District(en: 'Dhanusha', ne: 'धनुषा'),
  District(en: 'Mahottari', ne: 'महोत्तरी'),
  District(en: 'Parsa', ne: 'पर्सा'),
  District(en: 'Rautahat', ne: 'रौतहट'),
  District(en: 'Saptari', ne: 'सप्तरी'),
  District(en: 'Sarlahi', ne: 'सर्लाही'),
  District(en: 'Siraha', ne: 'सिराहा'),

  // Bagmati Province
  District(en: 'Bhaktapur', ne: 'भक्तपुर'),
  District(en: 'Chitwan', ne: 'चितवन'),
  District(en: 'Dhading', ne: 'धादिङ'),
  District(en: 'Dolakha', ne: 'दोलखा'),
  District(en: 'Kathmandu', ne: 'काठमाडौं'),
  District(en: 'Kavrepalanchok', ne: 'काभ्रेपलाञ्चोक'),
  District(en: 'Lalitpur', ne: 'ललितपुर'),
  District(en: 'Makwanpur', ne: 'मकवानपुर'),
  District(en: 'Nuwakot', ne: 'नुवाकोट'),
  District(en: 'Ramechhap', ne: 'रामेछाप'),
  District(en: 'Rasuwa', ne: 'रसुवा'),
  District(en: 'Sindhuli', ne: 'सिन्धुली'),
  District(en: 'Sindhupalchok', ne: 'सिन्धुपाल्चोक'),

  // Gandaki Province
  District(en: 'Baglung', ne: 'बागलुङ'),
  District(en: 'Gorkha', ne: 'गोरखा'),
  District(en: 'Kaski', ne: 'कास्की'),
  District(en: 'Lamjung', ne: 'लमजुङ'),
  District(en: 'Manang', ne: 'मनाङ'),
  District(en: 'Mustang', ne: 'मुस्ताङ'),
  District(en: 'Myagdi', ne: 'म्याग्दी'),
  District(en: 'Nawalpur', ne: 'नवलपुर'),
  District(en: 'Parbat', ne: 'पर्वत'),
  District(en: 'Syangja', ne: 'स्याङ्जा'),
  District(en: 'Tanahun', ne: 'तनहुँ'),

  // Lumbini Province
  District(en: 'Arghakhanchi', ne: 'अर्घाखाँची'),
  District(en: 'Banke', ne: 'बाँके'),
  District(en: 'Bardiya', ne: 'बर्दिया'),
  District(en: 'Dang', ne: 'दाङ'),
  District(en: 'Gulmi', ne: 'गुल्मी'),
  District(en: 'Kapilvastu', ne: 'कपिलवस्तु'),
  District(en: 'Parasi', ne: 'परासी'),
  District(en: 'Palpa', ne: 'पाल्पा'),
  District(en: 'Pyuthan', ne: 'प्युठान'),
  District(en: 'Rolpa', ne: 'रोल्पा'),
  District(en: 'Rukum East', ne: 'पूर्वी रुकुम'),
  District(en: 'Rupandehi', ne: 'रुपन्देही'),

  // Karnali Province
  District(en: 'Dailekh', ne: 'दैलेख'),
  District(en: 'Dolpa', ne: 'डोल्पा'),
  District(en: 'Humla', ne: 'हुम्ला'),
  District(en: 'Jajarkot', ne: 'जाजरकोट'),
  District(en: 'Jumla', ne: 'जुम्ला'),
  District(en: 'Kalikot', ne: 'कालिकोट'),
  District(en: 'Mugu', ne: 'मुगु'),
  District(en: 'Rukum West', ne: 'पश्चिम रुकुम'),
  District(en: 'Salyan', ne: 'सल्यान'),
  District(en: 'Surkhet', ne: 'सुर्खेत'),

  // Sudurpashchim Province
  District(en: 'Achham', ne: 'अछाम'),
  District(en: 'Baitadi', ne: 'बैतडी'),
  District(en: 'Bajhang', ne: 'बझाङ'),
  District(en: 'Bajura', ne: 'बाजुरा'),
  District(en: 'Dadeldhura', ne: 'डडेल्धुरा'),
  District(en: 'Darchula', ne: 'दार्चुला'),
  District(en: 'Doti', ne: 'डोटी'),
  District(en: 'Kailali', ne: 'कैलाली'),
  District(en: 'Kanchanpur', ne: 'कञ्चनपुर'),
];

/// Finds a district by its stored English name (case-insensitive), then Nepali.
District? findDistrictByName(String? name) {
  final normalized = name?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  for (final district in nepalDistricts) {
    if (district.en.toLowerCase() == normalized ||
        district.ne.toLowerCase() == normalized) {
      return district;
    }
  }
  return null;
}

/// Filters districts by English or Nepali name, case-insensitively.
List<District> searchDistricts(String query) {
  final normalized = query.trim().toLowerCase();
  if (normalized.isEmpty) {
    return nepalDistricts;
  }
  return nepalDistricts
      .where(
        (district) =>
            district.en.toLowerCase().contains(normalized) ||
            district.ne.toLowerCase().contains(normalized),
      )
      .toList(growable: false);
}

const Map<String, String> _districtAliases = {
  'kavre': 'Kavrepalanchok',
  'kabhre': 'Kavrepalanchok',
  'kavre palanchok': 'Kavrepalanchok',
  'chitawan': 'Chitwan',
  'makawanpur': 'Makwanpur',
  'dhanusa': 'Dhanusha',
  'kapilbastu': 'Kapilvastu',
  'tanahu': 'Tanahun',
  'sindhupalchowk': 'Sindhupalchok',
  'dolkha': 'Dolakha',
  'tehrathum': 'Terhathum',
  'sankhuwashabha': 'Sankhuwasabha',
  'nawalparasi east': 'Nawalpur',
  'east nawalparasi': 'Nawalpur',
  'nawalparasi west': 'Parasi',
  'west nawalparasi': 'Parasi',
  'eastern rukum': 'Rukum East',
  'rukum eastern': 'Rukum East',
  'western rukum': 'Rukum West',
  'rukum western': 'Rukum West',
  'pokhara': 'Kaski',
  'biratnagar': 'Morang',
  'birgunj': 'Parsa',
  'butwal': 'Rupandehi',
  'nepalgunj': 'Banke',
  'dharan': 'Sunsari',
  'bharatpur': 'Chitwan',
  'hetauda': 'Makwanpur',
  'janakpur': 'Dhanusha',
  'itahari': 'Sunsari',
  'damak': 'Jhapa',
  'ghorahi': 'Dang',
  'tulsipur': 'Dang',
  'kalaiya': 'Bara',
  'gaur': 'Rautahat',
  'malangwa': 'Sarlahi',
  'jaleshwar': 'Mahottari',
  'dhangadhi': 'Kailali',
  'mahendranagar': 'Kanchanpur',
  'charikot': 'Dolakha',
  'dhunche': 'Rasuwa',
  'bidur': 'Nuwakot',
  'kamalamai': 'Sindhuli',
  'sindhulimadi': 'Sindhuli',
};

const List<String> _placeSuffixes = [
  ' district',
  ' municipality',
  ' metropolitan city',
  ' sub metropolitan city',
  ' sub-metropolitan city',
  ' rural municipality',
  ' gaunpalika',
  ' nagarpalika',
  ' जिल्ला',
  ' नगरपालिका',
  ' महानगरपालिका',
  ' उपमहानगरपालिका',
  ' गाउँपालिका',
  ' गाविस',
];

String _normalizePlaceName(String value) {
  var normalized = value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[.,()]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  var changed = true;
  while (changed) {
    changed = false;
    for (final suffix in _placeSuffixes) {
      if (normalized.endsWith(suffix)) {
        normalized = normalized
            .substring(0, normalized.length - suffix.length)
            .trim();
        changed = true;
      }
    }
  }
  return normalized;
}

/// Matches reverse-geocoded place names (district, city, or alias) to a
/// canonical Nepali district.
District? matchDistrictFromPlaceNames(Iterable<String?> names) {
  for (final name in names) {
    if (name == null || name.trim().isEmpty) {
      continue;
    }
    final normalized = _normalizePlaceName(name);
    if (normalized.isEmpty) {
      continue;
    }
    final alias = _districtAliases[normalized];
    final match = findDistrictByName(alias ?? normalized);
    if (match != null) {
      return match;
    }
  }
  return null;
}
