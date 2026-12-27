/// Tamil and transliterated names shared by the engine and the UI.
///
/// The transliteration follows the spelling Tamil almanacs use (Mesham,
/// Ayilyam, Margazhi, Theipirai ...) and each list carries the Tamil script
/// form shown under the English label in the app.
library;

const List<String> tithiNames = [
  'Pratipada', 'Dwitiya', 'Tritiya', 'Chaturthi', 'Panchami', 'Shashthi',
  'Saptami', 'Ashtami', 'Navami', 'Dasami', 'Ekadasi', 'Dwadasi',
  'Trayodasi', 'Chaturdasi', 'Amavasya',
];

const List<String> tithiTamil = [
  'பிரதமை', 'துவிதியை', 'திருதியை', 'சதுர்த்தி', 'பஞ்சமி', 'சஷ்டி',
  'சப்தமி', 'அஷ்டமி', 'நவமி', 'தசமி', 'ஏகாதசி', 'துவாதசி',
  'திரயோதசி', 'சதுர்தசி', 'அமாவாசை',
];

const List<String> rasiNames = [
  'Mesham', 'Rishabam', 'Mithunam', 'Kadagam', 'Simmam', 'Kanni',
  'Thulaam', 'Vrichigam', 'Dhanusu', 'Makaram', 'Kumbam', 'Meenam',
];

const List<String> rasiTamil = [
  'மேஷம்', 'ரிஷபம்', 'மிதுனம்', 'கடகம்', 'சிம்மம்', 'கன்னி',
  'துலாம்', 'விருச்சிகம்', 'தனுசு', 'மகரம்', 'கும்பம்', 'மீனம்',
];

const List<String> nakshatraNames = [
  'Ashwini', 'Bharani', 'Karthigai', 'Rohini', 'Mirugashirisham',
  'Thiruvathirai', 'Punarpoosam', 'Poosam', 'Ayilyam', 'Magam', 'Pooram',
  'Uthiram', 'Hastham', 'Chithirai', 'Swathi', 'Vishakam', 'Anusham',
  'Kettai', 'Moolam', 'Pooradam', 'Uthiradam', 'Thiruvonam', 'Avittam',
  'Sadhayam', 'Poorattathi', 'Uthirattathi', 'Revathi',
];

const List<String> nakshatraTamil = [
  'அசுவினி', 'பரணி', 'கிருத்திகை', 'ரோகிணி', 'மிருகசீரிஷம்',
  'திருவாதிரை', 'புனர்பூசம்', 'பூசம்', 'ஆயில்யம்', 'மகம்', 'பூரம்',
  'உத்திரம்', 'அஸ்தம்', 'சித்திரை', 'சுவாதி', 'விசாகம்', 'அனுஷம்',
  'கேட்டை', 'மூலம்', 'பூராடம்', 'உத்திராடம்', 'திருவோணம்', 'அவிட்டம்',
  'சதயம்', 'பூரட்டாதி', 'உத்திரட்டாதி', 'ரேவதி',
];

const List<String> tamilMonths = [
  'Chithirai', 'Vaikasi', 'Aani', 'Aadi', 'Aavani', 'Purattasi',
  'Aippasi', 'Karthigai', 'Margazhi', 'Thai', 'Maasi', 'Panguni',
];

const List<String> tamilMonthsTamil = [
  'சித்திரை', 'வைகாசி', 'ஆனி', 'ஆடி', 'ஆவணி', 'புரட்டாசி',
  'ஐப்பசி', 'கார்த்திகை', 'மார்கழி', 'தை', 'மாசி', 'பங்குனி',
];

/// Sunday-first weekday names (matches `DateTime.weekday % 7`).
const List<String> weekdayTamil = [
  'ஞாயிறு', 'திங்கள்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி',
];

/// English weekday names, Sunday first.
const List<String> weekdayEnglishSunFirst = [
  'Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
];

const List<String> weekdayShortSunFirst = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

/// Tamil planet names in the app's order: Sun, Moon, Mars, Mercury, Jupiter,
/// Venus, Saturn, Rahu, Ketu (the order of the ephemeris tables).
const List<String> planetTamilNames = [
  'Suryan', 'Chandran', 'Sevvai', 'Budhan', 'Guru', 'Sukran', 'Sani', 'Rahu', 'Ketu',
];

const List<String> planetEnglishNames = [
  'Sun', 'Moon', 'Mars', 'Mercury', 'Jupiter', 'Venus', 'Saturn', 'Rahu', 'Ketu',
];

const List<String> planetTamilScript = [
  'சூரியன்', 'சந்திரன்', 'செவ்வாய்', 'புதன்', 'வியாழன்', 'வெள்ளி', 'சனி', 'ராகு', 'கேது',
];

/// Planet keys used by preferences, lookup tables and tests.
const List<String> planetKeys = [
  'sun', 'moon', 'mars', 'mercury', 'jupiter', 'venus', 'saturn', 'rahu', 'ketu',
];

const List<String> rasiLords = [
  'Sevvai', 'Sukran', 'Budhan', 'Chandran', 'Suryan', 'Budhan',
  'Sukran', 'Sevvai', 'Guru', 'Sani', 'Sani', 'Guru',
];

/// Vimshottari nakshatra lords in the standard order.
const List<String> nakshatraLords = [
  'Ketu', 'Sukran', 'Suryan', 'Chandran', 'Sevvai', 'Rahu', 'Guru', 'Sani', 'Budhan',
];

String tithiScript(int n) {
  if (n == 15) return 'பௌர்ணமி';
  if (n == 30) return 'அமாவாசை';
  return tithiTamil[(n - 1) % 15];
}

String nakshatraScript(int i) => nakshatraTamil[i % 27];

String tithiName(int n) {
  if (n == 15) return 'Pournami';
  if (n == 30) return 'Amavasya';
  return tithiNames[(n - 1) % 15];
}
