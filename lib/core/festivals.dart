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

  /// Tamil solar month and day at the sunrise of a civil day.
  ///
  /// A month begins on the civil date (IST) on which the Vakya Sun enters its
  /// rasi: if the sankranti falls on or before a day, that day is day 1. A
  /// sankranti before sunrise therefore starts the month on that same date
  /// (e.g. Vakya Makara sankranti 15 Jan 2027 06:23 IST -> Thai 1 = 15 Jan).
  (int, int) monthAndDay(int sunrise, double lat, double lon) {
    final t = Tithi.instance;
    final local = Tithi.local(sunrise);
    final dayDate = DateTime.utc(local.year, local.month, local.day);
    final nextSunrise = t.sunriseFor(sunrise + 86400000, lat, lon);
    final nextMonth = t.monthAt(nextSunrise);
    final ingress = t.monthStartFor(nextSunrise);
    final ingLocal = Tithi.local(ingress);
    final ingressDate = DateTime.utc(ingLocal.year, ingLocal.month, ingLocal.day);
    int month;
    DateTime firstDate;
    if (!dayDate.isBefore(ingressDate)) {
      month = nextMonth;
      firstDate = ingressDate;
    } else {
      // The month at next sunrise has not begun yet on this civil date: still
      // the previous solar month, counted from its own sankranti.
      month = (nextMonth + 11) % 12;
      final prevIngress = t.monthStartFor(ingress - 86400000);
      final pLocal = Tithi.local(prevIngress);
      firstDate = DateTime.utc(pLocal.year, pLocal.month, pLocal.day);
    }
    final day = dayDate.difference(firstDate).inDays + 1;
    return (month, day);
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
