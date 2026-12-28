import 'dasha.dart';
import 'festivals.dart';
import 'formats.dart';
import 'jyotisha.dart';
import 'l10n.dart';
import 'models.dart';
import 'panchangam.dart';
import 'tithi.dart';

class AlertEntry {
  const AlertEntry(this.title, this.body);
  final String title;
  final String body;

  Map<String, String> toJson() => {'t': title, 'b': body};
}

class WidgetDayInfo {
  const WidgetDayInfo({
    required this.title,
    required this.tithi,
    required this.sub,
    required this.sun,
    required this.kalam,
    required this.good,
  });

  final String title;
  final String tithi;
  final String sub;
  final String sun;
  final String kalam;
  final String good;

  Map<String, String> toJson() => {
        'title': title,
        'tithi': tithi,
        'sub': sub,
        'sun': sun,
        'kalam': kalam,
        'good': good,
      };
}

class AlertPlan {
  const AlertPlan({
    required this.morning,
    required this.personal,
    required this.widget,
  });

  final Map<String, AlertEntry> morning;
  final Map<String, AlertEntry> personal;
  final Map<String, WidgetDayInfo> widget;
}

String _dateKey(int ms) {
  final c = Tithi.local(ms);
  return '${c.year.toString().padLeft(4, '0')}-${c.month.toString().padLeft(2, '0')}-${c.day.toString().padLeft(2, '0')}';
}

String _shortDate(int ms) {
  final c = Tithi.local(ms);
  return '${c.day} ${lGregMonthShort(c.month - 1)}';
}

/// Builds the next [days] days of morning notification text, personal transit
/// alerts and home-widget text. Pure Dart so both apps use the same logic.
AlertPlan buildAlertPlan({
  required PrefsData prefs,
  required int nowMs,
  required double lat,
  required double lon,
  int days = 45,
}) {
  final t = Tithi.instance;
  final pn = Panchangam.instance;
  final fest = Festivals.instance;
  final morning = <String, AlertEntry>{};
  final personal = <String, AlertEntry>{};
  final widget = <String, WidgetDayInfo>{};

  final today = Tithi.dayStartOf(nowMs);
  final hasBirth = prefs.birthMs > 0 && prefs.natalMoon >= 0;
  final natal = prefs.natalMoon;
  final natalNak = prefs.natalNak;
  final tree = hasBirth ? Vimshottari.forBirthMoment(prefs.birthMs) : null;

  for (var d = 0; d < days; d++) {
    final dayMs = today + d * 86400000;
    final key = _dateKey(dayMs);
    final sunrise = t.sunriseFor(dayMs, lat, lon);
    final sunset = t.sunsetFor(dayMs, lat, lon);
    final nextSunrise = t.sunriseFor(sunset + 12 * 3600000, lat, lon);
    final prevSunset = t.sunsetFor(sunrise - 86400000, lat, lon);
    final tithi = t.at(sunrise)[0];
    final nak = t.nakshatraAt(sunrise);
    final marks = fest.forDay(dayMs, lat, lon, prefs.tithiBasis == 'sunrise' ? sunrise : sunset);
    final good = pn.goodWindows(dayMs, sunrise, sunset, nextSunrise, prevSunset);
    final (rk, _, _) = pn.kalam(dayMs, sunrise, sunset);
    final md = fest.monthAndDay(sunrise, lat, lon);

    // Morning panchangam entry.
    if (prefs.morningAlert) {
      final dateTxt = _shortDate(dayMs);
      final lines = <String>[
        trArgs('Tithi: {tithi} · Nakshatra: {nak}', {
          'tithi': lBareTithi(tithi),
          'nak': lNak(nak),
        }),
        trArgs('Sunrise {rise} · Sunset {set}', {
          'rise': timeHmmA(sunrise),
          'set': timeHmmA(sunset),
        }),
        trArgs('Rahu kalam {time}', {
          'time': '${timeHHmm(rk.start)}–${timeHHmm(rk.end)}',
        }),
        if (good.isNotEmpty)
          trArgs('Good time {time}', {
            'time': '${timeHHmm(good.first.start)}–${timeHHmm(good.first.end)}',
          }),
        if (marks.isNotEmpty)
          trArgs('Today: {marks}', {'marks': marks.take(3).map((m) => tr(m.name)).join(', ')}),
      ];
      if (hasBirth) {
        final taraNum = (((nak - natalNak) + 27) % 27) + 1;
        const taraNames = ['Janma', 'Sampat', 'Vipat', 'Kshema', 'Pratyari', 'Sadhaka', 'Vadha', 'Mitra', 'Atimitra'];
        final tara = taraNames[(taraNum - 1) % 9];
        lines.add(trArgs('Tara bala: {tara}', {'tara': lTara(tara)}));
        final eighth = (natal + 7) % 12;
        final wins = t.transitWindows(eighth, dayMs, 1);
        if (wins.isNotEmpty && Tithi.dayStartOf(wins.first.$1) == dayMs) {
          lines.add(tr('Chandra Ashtamam starts today'));
        }
      }
      morning[key] = AlertEntry(
        trArgs('Morning panchangam · {date}', {'date': dateTxt}),
        lines.join('\n'),
      );
    }

    // Home widget day info.
    final markNames = marks.take(2).map((m) => tr(m.name)).join(', ');
    final firstGood = good.isNotEmpty ? '${timeHHmm(good.first.start)}–${timeHHmm(good.first.end)}' : tr('None');
    widget[key] = WidgetDayInfo(
      title: trArgs('{date} · {month} {mday}', {
        'date': _shortDate(dayMs),
        'month': lTamilMonth(md.$1),
        'mday': '${md.$2}',
      }),
      tithi: lTithiLabel(tithi),
      sub: markNames.isEmpty ? lNak(nak) : '${lNak(nak)} · $markNames',
      sun: trArgs('Sunrise {rise} · Sunset {set}', {
        'rise': timeHmmA(sunrise),
        'set': timeHmmA(sunset),
      }),
      kalam: trArgs('Rahu kalam {time}', {
        'time': '${timeHHmm(rk.start)}–${timeHHmm(rk.end)}',
      }),
      good: trArgs('Good time {time}', {'time': firstGood}),
    );

    // Personal transit alerts.
    if (prefs.personalAlerts && hasBirth) {
      final events = <String>[];
      final nextDay = dayMs + 86400000;
      if (tree != null) {
        final a0 = tree.activeAt(dayMs + 3600000);
        final a1 = tree.activeAt(nextDay - 3600000);
        if (a0[0].lord != a1[0].lord || a0[1].lord != a1[1].lord) {
          events.add(trArgs('Dasha change: {maha} / {antar}', {
            'maha': lLord(a1[0].lord),
            'antar': lLord(a1[1].lord),
          }));
        }
      }
      final ssNow = sadeSatiAt(dayMs, natal);
      final ssNext = sadeSatiAt(nextDay, natal);
      if (ssNow.label != ssNext.label) {
        events.add(trArgs('Sade Sati: {label}', {'label': ssNext.label}));
      }
      const transitKeys = [
        ('saturn', 'Sani'),
        ('jupiter', 'Guru'),
        ('rahu', 'Rahu'),
        ('ketu', 'Ketu'),
      ];
      for (final p in transitKeys) {
        final s0 = t.grahaSignAt(p.$1, dayMs);
        final s1 = t.grahaSignAt(p.$1, nextDay);
        if (s0 != s1) {
          final house = ((s1 - natal) + 12) % 12 + 1;
          events.add(trArgs('{planet} peyarchi: {from} → {to} ({house} from your Chandra)', {
            'planet': lLord(p.$2),
            'from': lRasi(s0),
            'to': lRasi(s1),
            'house': lOrdinal(house),
          }));
        }
      }
      if (nak == natalNak) {
        events.add(tr('Janma nakshatra day'));
      }
      final eighth = (natal + 7) % 12;
      final wins = t.transitWindows(eighth, dayMs, 1);
      if (wins.isNotEmpty && Tithi.dayStartOf(wins.first.$1) == dayMs) {
        events.add(trArgs('Chandra Ashtamam starts at {time}', {'time': timeHmmA(wins.first.$1)}));
      }
      if (events.isNotEmpty) {
        personal[key] = AlertEntry(
          trArgs('Your day · {date}', {'date': _shortDate(dayMs)}),
          events.join('\n'),
        );
      }
    }
  }
  return AlertPlan(morning: morning, personal: personal, widget: widget);
}
