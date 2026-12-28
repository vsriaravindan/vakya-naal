import 'tithi.dart';

enum Tone { festival, fast, moon, star }

class Mark {
  const Mark(this.id, this.name, this.major, this.tone);
  final String id;
  final String name;
  final bool major;
  final Tone tone;
}

/// Festival marks for a day, from tithi / nakshatra / Tamil month rules.
class Festivals {
  Festivals._();
  static final Festivals instance = Festivals._();

  /// Tamil solar month (0 = Chittirai .. 11 = Panguni) and day for the civil
  /// day whose sunrise is [sunrise].
  ///
  /// Tamil Nadu sunset rule (the rule Drik Panchang and PyJHora's
  /// TAMIL_NADU_SUNSET_RULE use): the month begins on the civil day on which
  /// the Sun enters its rasi if that sankranti falls before that day's
  /// sunset; a sankranti after sunset begins the month on the next civil day.
  /// An evening sankranti therefore moves day 1 to the next date, while a
  /// sankranti between midnight and sunrise still makes that same date day 1.
  /// Day numbers are counted in IST civil dates, never by dividing sunrise
  /// timestamps (consecutive sunrises are not 24 h apart).
  (int, int) monthAndDay(int sunrise, double lat, double lon) {
    final t = Tithi.instance;
    final monthAtSunrise = t.monthAt(sunrise);
    final span = t.monthSpanFor(sunrise);
    int startDay(int ingress) {
      var d = Tithi.dayStartOf(ingress);
      if (ingress >= t.sunsetFor(ingress, lat, lon)) d += 86400000;
      return d;
    }

    final today = Tithi.dayStartOf(sunrise);
    var month = monthAtSunrise;
    var first = startDay(span[0]);
    final nextFirst = startDay(span[1]);
    if (today >= nextFirst) {
      month = (monthAtSunrise + 1) % 12;
      first = nextFirst;
    }
    return (month, ((today - first) ~/ 86400000) + 1);
  }

  List<Mark> forDay(int dayMs, double lat, double lon, int basisMs) {
    final t = Tithi.instance;
    final sunrise = t.sunriseFor(dayMs, lat, lon);
    final md = monthAndDay(sunrise, lat, lon);
    final sign = md.$1;
    final tithi = t.at(sunrise)[0];
    final nak = t.nakshatraAt(sunrise);
    final monthDay = md.$2;
    final wd = Tithi.local(sunrise).weekday;
    final out = <Mark>[];

    if (sign == 9 && monthDay == 1) {
      out.add(const Mark('PONGAL_POT', 'Pongal', true, Tone.festival));
    } else if (sign == 9 && monthDay == 2) {
      out.add(const Mark('COW', 'Maatu Pongal', true, Tone.festival));
    } else if (sign == 3 && monthDay == 18) {
      out.add(const Mark('WAVE', 'Aadi Perukku', true, Tone.festival));
    } else if (sign == 6 && tithi == 30) {
      out.add(const Mark('DEEPAM', 'Deepavali', true, Tone.festival));
    } else if (sign == 7 && tithi == 15) {
      out.add(const Mark('DEEPAM_ROW', 'Karthigai Deepam', true, Tone.festival));
    } else if (sign == 4 && tithi == 4) {
      out.add(const Mark('MODAK', 'Vinayaka Chaturthi', true, Tone.festival));
    } else if (sign == 6 && tithi == 6) {
      out.add(const Mark('VEL', 'Skanda Sashti', true, Tone.festival));
    } else if (sign == 11 && nak == 11) {
      out.add(const Mark('KALASH', 'Panguni Uthiram', true, Tone.festival));
    } else if (sign == 10 && tithi == 29) {
      out.add(const Mark('TRISHUL', 'Maha Shivaratri', true, Tone.festival));
    } else if (sign == 5 && tithi == 1) {
      out.add(const Mark('KOLAM', 'Navaratri begins', true, Tone.festival));
    }

    // Tamil solar-month festivals and vrathams (weekday: 1 Mon .. 7 Sun).
    if (sign == 0 && monthDay == 1) {
      out.add(const Mark('PUTHANDU', 'Puthandu (Tamil New Year)', true, Tone.festival));
    }
    if (sign == 0 && tithi == 15) {
      out.add(const Mark('CHITRA_POURNAMI', 'Chitra Pournami', true, Tone.festival));
    }
    if (sign == 1 && nak == 15) {
      out.add(const Mark('VAIKASI_VISAKAM', 'Vaikasi Visakam', true, Tone.festival));
    }
    if (sign == 3 && nak == 10) {
      out.add(const Mark('AADI_POORAM', 'Aadi Pooram', true, Tone.festival));
    }
    if (sign == 3 && wd == 5) {
      out.add(const Mark('AADI_VELLI', 'Aadi Velli', false, Tone.fast));
    }
    if (sign == 9 && nak == 7) {
      out.add(const Mark('THAI_POOSAM', 'Thai Poosam', true, Tone.festival));
    }
    if (sign == 9 && tithi == 30) {
      out.add(const Mark('THAI_AMAVASAI', 'Thai Amavasai', false, Tone.fast));
    }
    if (sign == 5 && wd == 6) {
      out.add(const Mark('PURATTASI_SATURDAY', 'Purattasi Saturday', false, Tone.fast));
    }
    if (sign == 7 && wd == 1) {
      out.add(const Mark('KARTHIGAI_SOMAVARAM', 'Karthigai Somavaram', false, Tone.fast));
    }
    if (sign == 8 && tithi == 11) {
      out.add(const Mark('VAIKUNTA_EKADASI', 'Vaikunta Ekadasi', true, Tone.festival));
    }
    if (sign == 8 && nak == 18) {
      out.add(const Mark('HANUMAN_JAYANTHI', 'Hanuman Jayanthi', true, Tone.festival));
    }
    if (sign == 8 && nak == 5) {
      out.add(const Mark('THIRUVATHIRAI', 'Thiruvathirai', true, Tone.festival));
    }

    final navaratri = sign == 5 || sign == 6;
    if (navaratri && tithi == 9) {
      out.add(const Mark('VEENA', 'Saraswati Pooja', true, Tone.festival));
      out.add(const Mark('AYUDHA', 'Ayutha Pooja', true, Tone.festival));
    }
    if (navaratri && tithi == 10) {
      out.add(const Mark('BOW', 'Vijayadasami', true, Tone.festival));
    }

    final basisTithi = t.at(basisMs > 0 ? basisMs : sunrise)[0];
    if (basisTithi == 13 || basisTithi == 28) {
      out.add(const Mark('BULL', 'Pradosham', false, Tone.fast));
    }
    if (tithi == 11 || tithi == 26) {
      out.add(const Mark('EKADASI', 'Ekadasi', false, Tone.fast));
    }
    if (tithi == 15) {
      out.add(const Mark('MOON_FULL', 'Purnima', false, Tone.moon));
    }
    if (tithi == 30) {
      out.add(const Mark('MOON_NEW', 'Amavasya', false, Tone.moon));
    }
    if (nak == 21) {
      out.add(const Mark('NAMAM', 'Thiruvonam', false, Tone.star));
    }
    if (nak == 2) {
      final hasDeepam = out.any((m) => m.id == 'DEEPAM');
      if (!hasDeepam) out.add(const Mark('KIRUTHIGAI', 'Kiruthigai', false, Tone.star));
    }

    // Stable sort: major marks first, original order kept inside each group.
    final indexed = out.asMap().entries.toList()
      ..sort((a, b) {
        final c = (b.value.major ? 1 : 0).compareTo(a.value.major ? 1 : 0);
        return c != 0 ? c : a.key.compareTo(b.key);
      });
    return indexed.map((e) => e.value).toList();
  }
}
