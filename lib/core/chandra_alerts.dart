import 'formats.dart';
import 'l10n.dart';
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
      return trArgs('{time} today', {'time': timeHHmm(endMs)});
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
    final sign = lRasi(eighth);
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
          tr('Chandra Ashtamam today'),
          trArgs('The Moon enters {sign}, the 8th from your Chandra, at {time} today, until {until}.', {
            'sign': sign,
            'time': timeHHmm(live.$1),
            'until': until,
          }),
        );
      }
      return (
        tr('Chandra Ashtamam today'),
        trArgs('The Moon is in {sign}, the 8th from your Chandra, until {until}.', {
          'sign': sign,
          'until': until,
        }),
      );
    }
    if (next == null) return null;
    final startDay = dayStart(next.$1);
    final whenText = timeHHmm(next.$1);
    final until2 = endText(next.$2, today);
    if (startDay == today) {
      return (
        tr('Chandra Ashtamam today'),
        trArgs('The Moon enters {sign}, the 8th from your Chandra, at {when} today, until {until}.', {
          'sign': sign,
          'when': whenText,
          'until': until2,
        }),
      );
    }
    if (startDay != tomorrow) return null;
    return (
      tr('Chandra Ashtamam tomorrow'),
      trArgs('The Moon enters {sign}, the 8th from your Chandra, tomorrow ({date}) at {when}, until {until}.', {
        'sign': sign,
        'date': dateDMon(next.$1),
        'when': whenText,
        'until': until2,
      }),
    );
  }
}
