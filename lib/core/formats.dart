import 'tithi.dart';

const List<String> gregMonths = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];
const List<String> gregMonthsShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];
const List<String> weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const List<String> weekdayLong = [
  'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday',
];

const List<String> yogaNames = [
  'Vishkambha', 'Priti', 'Ayushman', 'Saubhagya', 'Shobhana', 'Atiganda',
  'Sukarma', 'Dhriti', 'Shula', 'Ganda', 'Vriddhi', 'Dhruva', 'Vyaghata',
  'Harshana', 'Vajra', 'Siddhi', 'Vyatipata', 'Variyan', 'Parigha', 'Shiva',
  'Siddha', 'Sadhya', 'Shubha', 'Shukla', 'Brahma', 'Indra', 'Vaidhriti',
];
const List<String> karanaMovable = [
  'Bava', 'Balava', 'Kaulava', 'Taitila', 'Gara', 'Vanija', 'Vishti',
];

const List<String> houseGloss = [
  'the body and the self',
  'family and speech',
  'effort and siblings',
  'home and mother',
  'children and study',
  'health and obstacles',
  'partnership',
  'endings and what stays hidden',
  'fortune and teachers',
  'work and standing',
  'gains',
  'loss and retreat',
];

const List<String> houseTopic = [
  'yourself and your health',
  'family, speech and savings',
  'effort and siblings',
  'home and mother',
  'children and study',
  'health and obstacles',
  'partnership and marriage',
  'endings and what is out of sight',
  'fortune and teachers',
  'work and standing',
  'gains and friends',
  'expenses and rest',
];

const List<String> paliPool = [
  'Goodness', 'Fulfilment', 'Yoga', 'Expense', 'Calmness', 'Separation', 'Wish',
  'Opposition', 'Confusion', 'Praise', 'Effort', 'Peace', 'Friendship', 'Delay',
  'Happiness', 'Comfort', 'Encouragement', 'Victory', 'Wellbeing', 'Profit',
  'Hope', 'Disappointment', 'Enthusiasm', 'Obstruction', 'Pride', 'Thought',
  'Fame', 'Eagerness', 'Competition', 'Pleasure', 'Hardship', 'Favourable',
  'Success', 'Joy', 'Fatigue', 'Gain', 'Patience',
];

const List<String> paliHeavy = [
  'Separation', 'Opposition', 'Confusion', 'Delay', 'Disappointment',
  'Obstruction', 'Hardship', 'Fatigue', 'Expense',
];

const Set<String> palanHeavy = {
  'acham', 'alaichal', 'asathi', 'avathi', 'eemaatram', 'ethirppu', 'irangkal',
  'izhappu', 'kashtam', 'kavalai', 'kavanam', 'koobam', 'kurootham', 'kuzhappam',
  'manakkavalai', 'marathi', 'nashtam', 'nooy', 'pagai', 'payam', 'peeraasai',
  'piidai', 'piramai', 'pirayaasai', 'pirivu', 'pootti', 'poraamai', 'salanam',
  'sanysalam', 'selavu', 'sikkal', 'sinam', 'siramam', 'soorvu', 'soothanai',
  'thaamatham', 'thadai', 'thadangkal', 'thollai', 'thoolvi', 'thunabam',
  'thunpam', 'thuyaram', 'varuttham', 'veethanai', 'viimpu',
};

const Set<String> palanNeutral = {
  'aasai', 'asaithi', 'kadamai', 'mudivu', 'muyarsi', 'niraivu', 'ooyvu',
  'oyvu', 'payanam', 'pirayaanam', 'seythi', 'siratthai', 'theervu', 'veelai',
  'viruppam',
};

String two(int n) => n.toString().padLeft(2, '0');

String fmtDate(int d, int mo, int y) =>
    '${two(d)}-${two(mo)}-${y.toString().padLeft(4, '0')}';

/// Accepts `DD-MM-YYYY` (or `YYYY-MM-DD`, detected when the first part is > 31).
(int, int, int)? parseDate(String text) {
  final p = <int>[];
  for (final part in text.trim().split('-')) {
    final v = int.tryParse(part);
    if (v != null) p.add(v);
  }
  if (p.length != 3) return null;
  return p[0] > 31 ? (p[2], p[1], p[0]) : (p[0], p[1], p[2]);
}

String fmtDateIso(String iso) {
  final date = parseDate(iso);
  return date == null ? iso : fmtDate(date.$1, date.$2, date.$3);
}

String fmtTime12(String text) {
  final p = <int>[];
  for (final part in text.trim().split(':')) {
    final v = int.tryParse(part);
    if (v != null) p.add(v);
  }
  if (p.length < 2) return text;
  final h24 = p[0];
  final h12 = h24 == 0 ? 12 : (h24 > 12 ? h24 - 12 : h24);
  return '${two(h12)}:${two(p[1])} ${h24 < 12 ? 'AM' : 'PM'}';
}

(int, int) parseTime(String text) {
  final t = text.trim().toUpperCase();
  final pm = t.contains('PM');
  final clean = t.replaceAll('AM', '').replaceAll('PM', '').trim();
  final p = <int>[];
  for (final part in clean.split(':')) {
    final v = int.tryParse(part);
    if (v != null) p.add(v);
  }
  if (p.length < 2) return (12, 0);
  var h = p[0] % 12;
  if (pm) h += 12;
  return (h, p[1]);
}

/// Wall-clock in IST as a UTC [DateTime] (fields are Indian local fields).
DateTime ist(int ms) => Tithi.local(ms);

String _timeHm(DateTime c) => '${two(c.hour)}:${two(c.minute)}';
String _timeHmA(DateTime c) {
  final h = c.hour % 12 == 0 ? 12 : c.hour % 12;
  return '$h:${two(c.minute)} ${c.hour < 12 ? 'AM' : 'PM'}';
}

String dateDMonY(int ms) {
  final c = ist(ms);
  return '${c.day} ${gregMonthsShort[c.month - 1]} ${c.year}';
}

String dateDMon(int ms) {
  final c = ist(ms);
  return '${c.day} ${gregMonthsShort[c.month - 1]}';
}

String dateEeeDMmmY(int ms) {
  final c = ist(ms);
  return '${weekdayShort[c.weekday - 1]}, ${c.day} ${gregMonthsShort[c.month - 1]} ${c.year}';
}

String dateEeeDMmmYUpper(int ms) => dateEeeDMmmY(ms).toUpperCase();

String dateEeeDMmm(int ms) {
  final c = ist(ms);
  return '${weekdayShort[c.weekday - 1]}, ${c.day} ${gregMonthsShort[c.month - 1]}';
}

String dateEeeDMmmYLong(int ms) {
  final c = ist(ms);
  return '${weekdayShort[c.weekday - 1]}, ${c.day} ${gregMonthsShort[c.month - 1]} ${c.year}';
}

String dateEeeeDMMMM(int ms) {
  final c = ist(ms);
  return '${weekdayLong[c.weekday - 1]}, ${c.day} ${gregMonths[c.month - 1]}';
}

String dateEeeeDMMMMY(int ms) {
  final c = ist(ms);
  return '${weekdayLong[c.weekday - 1]}, ${c.day} ${gregMonths[c.month - 1]} ${c.year}';
}

String timeHHmm(int ms) => _timeHm(ist(ms));
String timeHmmA(int ms) => _timeHmA(ist(ms));

String fmtClock(double minutesFromMidnight) {
  final total = minutesFromMidnight.truncate();
  final h = (total ~/ 60) % 24;
  final m = total % 60;
  final ap = h < 12 ? 'AM' : 'PM';
  final h2 = h % 12 != 0 ? h % 12 : 12;
  return '${two(h2)}:${two(m)} $ap';
}

String ordinal(int n) {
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

String dashaGloss(String lord) {
  switch (lord) {
    case 'Sevvai':
      return 'Driven and abrasive in equal part.';
    case 'Sukran':
      return 'Comfort, people and craft.';
    case 'Suryan':
      return 'Standing, and being seen.';
    case 'Guru':
      return 'It expands whatever is already there, for better and worse.';
    case 'Ketu':
      return 'It thins out what no longer holds.';
    case 'Rahu':
      return 'Disruptive in ways that only make sense afterwards.';
    case 'Sani':
      return 'Slow and structural: it rewards patience and punishes shortcuts.';
    case 'Chandran':
      return 'Mood, home and the mind.';
    default:
      return 'Speech, trade and study.';
  }
}

String karanaName(int tithiIndex, bool secondHalf) {
  final i = ((tithiIndex - 1) * 2) + (secondHalf ? 1 : 0);
  if (i == 0) return 'Kimstughna';
  if (i >= 57) {
    return const ['Shakuni', 'Chatushpada', 'Naga', 'Kimstughna'][i - 57];
  }
  return karanaMovable[(i - 1) % 7];
}

String shortLabel(int n) => (n <= 15 ? 'Sukla ' : 'Krsna ') + Tithi.instance.bareName(n);

String ruleText(List<int> tithis) => tithis.map((n) => Tithi.instance.label(n)).join(', ');

/// Java `Calendar.DAY_OF_WEEK`: Sunday = 1 … Saturday = 7.
int javaWeekday(DateTime d) => d.weekday % 7 + 1;

String titleCaseWord(String word) {
  if (word.isEmpty) return word;
  return word[0].toUpperCase() + word.substring(1);
}

/// Short month name in capitals, e.g. `JAN`.
String monthShortUpper(int monthIndex) => gregMonthsShort[monthIndex].toUpperCase();
