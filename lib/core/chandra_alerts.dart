import 'formats.dart';
import 'tithi.dart';

/// "Chandra Ashtamam today / tomorrow" notification text.
class ChandraAlerts {
  ChandraAlerts._();
  static final ChandraAlerts instance = ChandraAlerts._();

  static int dayStart(int ms) {
    final c = Tithi.local(ms);
    return Tithi.utcMs(c.year, c.month, c.day, 0, 0) - istOffsetMs;
  }

  static String endText(int endMs, int todayStart) {
    if (dayStart(endMs) == todayStart) {
      return '${timeHHmm(endMs)} today';
    }
    return '${dateDMon(endMs)} ${timeHHmm(endMs)}';
  }

  /// `(title, body)` or null when no alert should be posted for [now].
  (String, String)? message({required int natalMoon, required int nowMs}) {
    if (natalMoon < 0) return null;
    final t = Tithi.instance;
    final eighth = (natalMoon + 7) % 12;
    final windows = t.transitWindows(eighth, nowMs - 172800000, 4);
    if (windows.isEmpty) return null;
    final today = dayStart(nowMs);
    final tomorrow = today + 86400000;
    final sign = Tithi.signs[eighth];
    (int, int)? live;
    for (final w in windows) {
      if (nowMs >= w.$1 && nowMs < w.$2) {
        live = w;
        break;
      }
    }
    (int, int)? next;
    for (final w in windows) {
      if (w.$1 > nowMs) {
        next = w;
        break;
      }
    }
    if (live != null) {
      final startedToday = dayStart(live.$1) == today;
      final until = endText(live.$2, today);
      if (startedToday) {
        return (
          'Chandra Ashtamam today',
          'The Moon enters $sign, the 8th from your Chandra, at ${timeHHmm(live.$1)} today, until $until.',
        );
      }
      return (
        'Chandra Ashtamam today',
        'The Moon is in $sign, the 8th from your Chandra, until $until.',
      );
    }
    if (next == null) return null;
    final startDay = dayStart(next.$1);
    final whenText = timeHHmm(next.$1);
    final until2 = endText(next.$2, today);
    if (startDay == today) {
      return (
        'Chandra Ashtamam today',
        'The Moon enters $sign, the 8th from your Chandra, at $whenText today, until $until2.',
      );
    }
    if (startDay != tomorrow) return null;
    return (
      'Chandra Ashtamam tomorrow',
      'The Moon enters $sign, the 8th from your Chandra, tomorrow (${dateDMon(next.$1)}) at $whenText, until $until2.',
    );
  }
}
