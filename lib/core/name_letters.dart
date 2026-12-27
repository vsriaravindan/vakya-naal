/// Traditional Namakaranam (baby-naming) syllables for the 27 nakshatras,
/// four padas each (108 syllables), as listed in the classical nakshatra
/// pada tables.
const List<List<String>> kNameLettersEn = [
  ['Chu', 'Che', 'Cho', 'La'],
  ['Li', 'Lu', 'Le', 'Lo'],
  ['A', 'I', 'U', 'E'],
  ['O', 'Va', 'Vi', 'Vu'],
  ['Ve', 'Vo', 'Ka', 'Ki'],
  ['Ku', 'Gha', 'Na', 'Chha'],
  ['Ke', 'Ko', 'Ha', 'Hi'],
  ['Hu', 'He', 'Ho', 'Da'],
  ['Di', 'Du', 'De', 'Do'],
  ['Ma', 'Mi', 'Mu', 'Me'],
  ['No', 'Ta', 'Ti', 'Tu'],
  ['Te', 'To', 'Pa', 'Pi'],
  ['Pu', 'Sha', 'Na', 'Tha'],
  ['Pe', 'Po', 'Ra', 'Ri'],
  ['Ru', 'Re', 'Ro', 'Ta'],
  ['Ti', 'Tu', 'Te', 'To'],
  ['Na', 'Ni', 'Nu', 'Ne'],
  ['No', 'Ya', 'Yi', 'Yu'],
  ['Ye', 'Yo', 'Bha', 'Bhi'],
  ['Bhu', 'Dha', 'Pha', 'Dha'],
  ['Bhe', 'Bho', 'Ja', 'Ji'],
  ['Khi', 'Khu', 'Khe', 'Kho'],
  ['Ga', 'Gi', 'Gu', 'Ge'],
  ['Go', 'Sa', 'Si', 'Su'],
  ['Se', 'So', 'Da', 'Di'],
  ['Du', 'Tha', 'Jha', 'Tra'],
  ['De', 'Do', 'Cha', 'Chi'],
];

const List<List<String>> kNameLettersTa = [
  ['சு', 'செ', 'சோ', 'ல'],
  ['லி', 'லு', 'லே', 'லோ'],
  ['அ', 'ஈ', 'உ', 'ஏ'],
  ['ஓ', 'வா', 'வீ', 'வு'],
  ['வே', 'வோ', 'கா', 'கீ'],
  ['கு', 'க', 'ங', 'ச'],
  ['கே', 'கோ', 'ஹா', 'ஹீ'],
  ['ஹு', 'ஹே', 'ஹோ', 'ட'],
  ['டி', 'டு', 'டே', 'டோ'],
  ['மா', 'மீ', 'மூ', 'மே'],
  ['நோ', 'டா', 'டீ', 'டூ'],
  ['டே', 'டோ', 'பா', 'பீ'],
  ['பூ', 'ஷ', 'ண', 'த'],
  ['பே', 'போ', 'ரா', 'ரீ'],
  ['ரூ', 'ரே', 'ரோ', 'தா'],
  ['தீ', 'தூ', 'தே', 'தோ'],
  ['நா', 'நீ', 'நூ', 'நே'],
  ['நோ', 'யா', 'யீ', 'யூ'],
  ['யே', 'யோ', 'பா', 'பீ'],
  ['பூ', 'தா', 'பா', 'ட'],
  ['பே', 'போ', 'ஜா', 'ஜீ'],
  ['கீ', 'கூ', 'கே', 'கோ'],
  ['க', 'கி', 'கு', 'கே'],
  ['கோ', 'சா', 'சீ', 'சூ'],
  ['சே', 'சோ', 'தா', 'தீ'],
  ['தூ', 'த', 'ஞ', 'த்ர'],
  ['தே', 'தோ', 'ச', 'சீ'],
];

String nameLetterFor(int nakIndex, int pada, {required bool tamil}) {
  final n = nakIndex % 27;
  final p = (pada - 1).clamp(0, 3);
  return (tamil ? kNameLettersTa : kNameLettersEn)[n][p];
}
