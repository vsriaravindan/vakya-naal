import 'names.dart';
import 'ta_strings.dart';

enum AppLang { en, ta }

/// App language state and localization helpers.
///
/// The UI is written in English source strings; when Tamil is active every
/// visible string goes through [L10n.tr] (exact dictionary lookup in [kTa])
/// or one of the name/date/reading helpers below. English mode is a pure
/// pass-through, so nothing changes for English users.
class L10n {
  L10n._();
  static AppLang lang = AppLang.en;
  static bool get isTa => lang == AppLang.ta;

  static void set(String code) => lang = code == 'ta' ? AppLang.ta : AppLang.en;

  static String tr(String en) => isTa ? (kTa[en] ?? en) : en;

  static String trArgs(String template, Map<String, String> args) {
    var s = isTa ? (kTa[template] ?? template) : template;
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }
}

String tr(String en) => L10n.tr(en);
String trArgs(String template, Map<String, String> args) =>
    L10n.trArgs(template, args);

// ------------------------------------------------------------------ names

const List<String> _gregMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const List<String> _gregMonthsTa = [
  'ஜனவரி', 'பிப்ரவரி', 'மார்ச்', 'ஏப்ரல்', 'மே', 'ஜூன்',
  'ஜூலை', 'ஆகஸ்ட்', 'செப்டம்பர்', 'அக்டோபர்', 'நவம்பர்', 'டிசம்பர்',
];
const List<String> _gregMonthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const List<String> _gregMonthsShortTa = [
  'ஜன', 'பிப்', 'மார்', 'ஏப்', 'மே', 'ஜூன்',
  'ஜூலை', 'ஆக', 'செப்', 'அக்', 'நவ', 'டிச',
];
const List<String> _weekdayLongMon = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];
const List<String> _weekdayLongMonTa = [
  'திங்கட்கிழமை', 'செவ்வாய்க்கிழமை', 'புதன்கிழமை', 'வியாழக்கிழமை', 'வெள்ளிக்கிழமை', 'சனிக்கிழமை', 'ஞாயிற்றுக்கிழமை',
];
const List<String> _weekdayShortMon = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> _weekdayShortMonTa = ['திங்', 'செவ்', 'புத', 'வியா', 'வெள்', 'சனி', 'ஞாயி'];
const List<String> _weekdayLongSun = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];
const List<String> _weekdayShortSun = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
const List<String> _weekdayLongSunTa = [
  'ஞாயிற்றுக்கிழமை', 'திங்கட்கிழமை', 'செவ்வாய்க்கிழமை', 'புதன்கிழமை', 'வியாழக்கிழமை', 'வெள்ளிக்கிழமை', 'சனிக்கிழமை',
];
const List<String> _weekdayShortSunTa = ['ஞாயி', 'திங்', 'செவ்', 'புத', 'வியா', 'வெள்', 'சனி'];

const List<String> _yogaEn = [
  'Vishkambha', 'Priti', 'Ayushman', 'Saubhagya', 'Shobhana', 'Atiganda',
  'Sukarma', 'Dhriti', 'Shula', 'Ganda', 'Vriddhi', 'Dhruva', 'Vyaghata',
  'Harshana', 'Vajra', 'Siddhi', 'Vyatipata', 'Variyan', 'Parigha', 'Shiva',
  'Siddha', 'Sadhya', 'Shubha', 'Shukla', 'Brahma', 'Indra', 'Vaidhriti',
];
const List<String> _yogaTa = [
  'விஷ்கம்பம்', 'பிரீதி', 'ஆயுஷ்மான்', 'சௌபாக்யம்', 'சோபனம்', 'அதிகண்டம்',
  'சுகர்மம்', 'திருதி', 'சூலம்', 'கண்டம்', 'விருத்தி', 'துருவம்', 'வியாகாதம்',
  'ஹர்ஷணம்', 'வஜ்ரம்', 'சித்தி', 'வியதிபாதம்', 'வரியான்', 'பரிகம்', 'சிவம்',
  'சித்தம்', 'சாத்யம்', 'சுபம்', 'சுக்லம்', 'பிரம்மம்', 'இந்திரம்', 'வைதிருதி',
];
const List<String> _karanaMoveEn = ['Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara', 'Vanija', 'Vishti'];
const List<String> _karanaMoveTa = ['பவம்', 'பாலவம்', 'கௌலவம்', 'தைதிலம்', 'கரம்', 'வணிஜம்', 'விஷ்டி'];

/// Tamil names for the nine dasha lords, keyed by the English app names.
const Map<String, String> _lordTa = {
  'Ketu': 'கேது',
  'Sukran': 'வெள்ளி',
  'Suryan': 'சூரியன்',
  'Chandran': 'சந்திரன்',
  'Sevvai': 'செவ்வாய்',
  'Rahu': 'ராகு',
  'Guru': 'குரு',
  'Sani': 'சனி',
  'Budhan': 'புதன்',
};

const Map<String, String> _taraTa = {
  'Janma': 'ஜென்ம',
  'Sampat': 'சம்பத்',
  'Vipat': 'விபத்',
  'Kshema': 'க்ஷேம',
  'Pratyari': 'பிரத்யரி',
  'Sadhaka': 'சாதக',
  'Vadha': 'வத',
  'Mitra': 'மித்ர',
  'Atimitra': 'அதிமித்ர',
};

const Map<String, String> _dignityTa = {
  'Exalted': 'உச்சம்',
  'Debilitated': 'நீசம்',
  'Own sign': 'சொந்த வீடு',
  'Neutral': 'நடுநிலை',
  'Chaya graha': 'நிழல் கிரகம்',
  'Shadow graha': 'நிழல் கிரகம்',
};

const Map<String, String> _gowriTa = {
  'Uthi': 'உத்தி',
  'Amirtham': 'அமிர்தம்',
  'Rogam': 'ரோகம்',
  'Labam': 'லாபம்',
  'Dhanam': 'தனம்',
  'Sugam': 'சுகம்',
  'Soram': 'சோரம்',
  'Visham': 'விஷம்',
};

String lRasi(int i) => L10n.isTa ? rasiTamil[i % 12] : rasiNames[i % 12];
String lNak(int i) => L10n.isTa ? nakshatraScript(i) : nakshatraNames[i % 27];
String lTamilMonth(int i) => L10n.isTa ? tamilMonthsTamil[i % 12] : tamilMonths[i % 12];
String lGregMonth(int m0) => L10n.isTa ? _gregMonthsTa[m0 % 12] : _gregMonths[m0 % 12];
String lGregMonthShort(int m0) => L10n.isTa ? _gregMonthsShortTa[m0 % 12] : _gregMonthsShort[m0 % 12];
String lWeekdayLongMon(int i) => L10n.isTa ? _weekdayLongMonTa[i % 7] : _weekdayLongMon[i % 7];
String lWeekdayShortMon(int i) => L10n.isTa ? _weekdayShortMonTa[i % 7] : _weekdayShortMon[i % 7];
String lWeekdayLongSun(int i) => L10n.isTa ? _weekdayLongSunTa[i % 7] : _weekdayLongSun[i % 7];
String lWeekdayShortSun(int i) => L10n.isTa ? _weekdayShortSunTa[i % 7] : _weekdayShortSun[i % 7];
String lWeekdayLong(int weekday1to7) => lWeekdayLongMon(weekday1to7 - 1);
String lWeekdayShort(int weekday1to7) => lWeekdayShortMon(weekday1to7 - 1);
String lPlanet(int index) => L10n.isTa ? planetTamilScript[index] : planetTamilNames[index];
String lLord(String en) => L10n.isTa ? (_lordTa[en] ?? en) : en;
String lYoga(int i) => L10n.isTa ? _yogaTa[i % 27] : _yogaEn[i % 27];
String lTara(String en) => L10n.isTa ? (_taraTa[en] ?? en) : en;
String lDignity(String en) => L10n.isTa ? (_dignityTa[en] ?? en) : en;
String lGowri(String en) => L10n.isTa ? (_gowriTa[en] ?? en) : en;

String lKarana(int k) {
  if (!L10n.isTa) return kKaranaEn(k);
  if (k <= 1) return 'கிம்ஸ்துக்னம்';
  if (k >= 60) return 'நாகம்';
  if (k >= 58) return const ['சகுனி', 'சதுஷ்பாதம்', 'நாகம்'][k - 58];
  return _karanaMoveTa[(k - 2) % 7];
}

String kKaranaEn(int k) {
  if (k <= 1) return 'Kimstughna';
  if (k >= 60) return 'Naga';
  if (k >= 58) return const ['Shakuni', 'Chatushpada', 'Naga'][k - 58];
  return _karanaMoveEn[(k - 2) % 7];
}

String lBareTithi(int n) => L10n.isTa ? tithiScript(n) : tithiName(n);

String lPaksha(int n) => L10n.isTa ? (n <= 15 ? 'சுக்ல பட்சம்' : 'கிருஷ்ண பட்சம்') : (n <= 15 ? 'Sukla Paksham' : 'Krsna Paksham');

String lPakshaTamil(int n) => L10n.isTa ? (n <= 15 ? 'வளர்பிறை' : 'தேய்பிறை') : (n <= 15 ? 'Valarpirai' : 'Theipirai');

String lPakshaLine(int n) => '${lPaksha(n)} · ${lPakshaTamil(n)}';

String lTithiLabel(int n) {
  if (!L10n.isTa) return '${n <= 15 ? 'Sukla (valarpirai)' : 'Krsna (theipirai)'} ${tithiName(n)}';
  return '${n <= 15 ? 'சுக்ல பட்சம் (வளர்பிறை)' : 'கிருஷ்ண பட்சம் (தேய்பிறை)'} ${tithiScript(n)}';
}

String lShortLabel(int n) {
  if (!L10n.isTa) return '${n <= 15 ? 'Sukla ' : 'Krsna '}${tithiName(n)}';
  return '${n <= 15 ? 'சுக்ல ' : 'கிருஷ்ண '}${tithiScript(n)}';
}

/// Ordinal in the active language: English 1st/2nd…, Tamil 1-வது etc.
String lOrdinal(int n) {
  if (!L10n.isTa) {
    switch (n) {
      case 1:
        return '1st';
      case 2:
        return '2nd';
      case 3:
        return '3rd';
      case 12:
        return '12th';
      default:
        return '${n}th';
    }
  }
  return '$n-வது';
}

/// House ordinal used in Tamil sentences: 3-ம் வீடு etc.
String lHousePos(int n) => L10n.isTa ? '$n-ம்' : lOrdinal(n);

/// "pada 2" / "பாதம் 2".
String lPada(int p) => L10n.isTa ? 'பாதம் $p' : 'pada $p';

/// Default placeholder labels stored in preferences that should read in the
/// active language ('Me', 'Custom', 'Unnamed').
String lDefault(String v) {
  if (!L10n.isTa) return v;
  switch (v) {
    case 'Me':
      return 'நான்';
    case 'Custom':
      return 'தனிப்பயன்';
    case 'Unnamed':
      return 'பெயரில்லாதது';
  }
  return v;
}

/// Translates each `·`-separated part of a composed span name (e.g. the
/// merged good window "Amirtham · Labam").
String lSpanName(String name) =>
    name.contains(' · ') ? name.split(' · ').map(tr).join(' · ') : tr(name);
