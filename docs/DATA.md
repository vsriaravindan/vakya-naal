# How Vakya Naal calculates the panchangam

Vakya Naal uses the **Vakya (Vakyakarana) astronomical model** — the
traditional arithmetic almanac method of Tamil panchangams — not modern
ephemeris positions. There is no Swiss Ephemeris data in this app. Every
number is computed on the phone from the Kali ahargana with the Vakya tables
and rules.

## 1. Source text and reference implementation

- **Text:** *Vakyakarana with Laghuprakasika by Sundararaja*, edited by
  T. S. Kuppanna Sastri and K. V. Sarma, Kuppuswami Sastri Research
  Institute, Madras, 1962 (Chapter I Sun/Moon/Rahu and reduction to local
  sunrise; Chapter II star-planets; Chapter III precession, Cara, Rasimanas,
  Lagna).
- **Reference implementation:** PyJHora 5.0.8.5, module
  `jhora.panchanga.vakya_panchanga` (AGPL-3.0-or-later). Its own test suite
  (`tests/test_book_vakya.py`) checks **68 worked-example values across 14
  topics** from the book; running it prints `VP BOOK EXAMPLES: 68/68 checks
  match the book`.
- **Port:** `lib/core/vakya.dart` is a Dart port of that engine. Its tables
  are exported to `assets/data/vakya_tables.json` (50 KB).

## 2. What the model does

Let *K* be Kali days: `K = JD_UT + 75.7885/360 + 0.25 − 588466` (Ujjain mean
sunrise of Friday 18 Feb 3102 BCE is K = 0).

| Body / quantity | Vakya rule |
| --- | --- |
| Sun | Kali year & elapsed days since Mesha sankramana; Bhupajna deduction table at 10-day steps (38 values); true longitude = 60′/day × elapsed − Bhupajna; daily motion 60′ − (b−a)/10 |
| Moon | Sodhya 1,600,984; successsive division by 12372, 3031 and 248 gives the mnemonic r (1..248); three multipliers + Dhruva (7r 2° 0′ 7″); add table value V[r]; correction (daily motion − 13°11′) × (32·q3 − 8·q2) arc-seconds |
| Rahu / Ketu | 1,600,066 subtracted, then 9/169,809 of the remainder removed; remainder mod 6792 days → 360° − (rem/566)×30°; Ketu = Rahu + 180° |
| Mars, Mercury, Jupiter, Venus, Saturn | Sodhya day and Dhruva with Mandala divisions (largest first), then Cycle days; each cycle has a table of corrected mnemonics (arc minutes + samskara × Dhruva/60); daily motion by linear interpolation; longitude = value + Dhruva |
| Interpolation between day-ends | Linear with the daily motion for all bodies except the Sun (which is continuous) — II.19b |
| Precession (ayanamsa) | `(Kali years − 3600 − (Kali years − 3600)/121)/60`, reflected above 24° as 48 − p (III.1) |
| Sunrise / sunset | 06:00 / 18:00 local mean time ± half Cara + Bhujantara, converted from LMT to IST by Desantara (I.14b–16a, III.6–9) |
| Cara & Rasimanas | Equinoctial shadow = 12 tan(lat); Cara per rasi 20, 16, 6⅔ vinadis per angula; 12 Rasimanas from 278, 299, 323 (III.7–10a) |
| Lagna | udayamana method: walk the Rasimanas from the Sayana Sun (Sun + Vakya precession) for the vinadis since Vakya sunrise; subtract precession (III.10b–16a) |
| Tithi, nakshatra, yoga, karana | Directly from the Vakya longitudes: Moon−Sun elongation / 12°; Moon / 13°20′; Sun+Moon / 13°20′; elongation / 6° (60 karanas) |
| Tamil month / day | Sun's sidereal rasi (Mesham = Chittirai); Tamil Nadu sunset rule: month starts on the civil day of the Vakya sankranti if it falls before that day's sunset, else the next civil day (days counted in IST civil dates). Vakya Makara sankranti 15 Jan 2027 00:53 IST → Thai 1 = 15 Jan; Vakya Dhanu sankranti 16 Dec 2027 22:36 IST → Margazhi 1 = 17 Dec. Verified 1,460/1,460 days against PyJHora `vakya_panchanga` (`docs/ACCURACY.md`) |
| Vimshottari dasha | From the Vakya Moon's nakshatra and fraction; the Vakya / Surya Siddhanta year **365.2587565 days** |
| Ashtakavarga | Parashari benefic-place tables via PyJHora, applied to the Vakya signs |
| Gochara | Classical favourable-house rules (Sun 3,6,10,11; Moon 1,3,6,7,10,11; Mars 3,6,11; Mercury 2,4,6,8,10,11; Jupiter 2,5,7,9,11; Venus 1,2,3,4,5,8,9,11,12; Saturn 3,6,11; Rahu 3,6,10,11; Ketu 3,6,11) with weights Saturn 3.0, Jupiter 2.8, Rahu/Ketu 1.5, Sun/Mars 1.2, Mercury 1.0, Venus 0.8, Moon 0.6, applied to Vakya longitudes |

The app's default panchangam basis is **Vakya sunrise** (toggle to sunset in
Today or More). Kalam (Rahu kalam, Yamagandam, Kuligai), Abhijit, Brahma
muhurta and Gowri use the Vakya sunrise/sunset and the weekday of the civil
day: Kalam are fixed daytime octants; Gowri divides day and night into 8
equal parts (weekday table matches Drik Panchang's Tamil Gowri pages);
Abhijit is the 8th of 15 daytime muhurtas (noon ± day/30) and is not
observed on Wednesdays; Brahma muhurta is the last two of 15 night muhurtas
(previous sunset → sunrise); good windows are the 5 auspicious day Gowri
periods plus Abhijit (not Wednesday) and Brahma, minus Rahu kalam, Yamagandam
and Kuligai. Recomputed from first principles for 1,460 days with 0
mismatches (`docs/ACCURACY.md`).

## 3. Shipped data

| Asset | Contents |
| --- | --- |
| `assets/data/vakya_tables.json` | 249-row Moon table; Mars 15, Mercury 22, Jupiter 11, Venus 5, Saturn 29 cycle tables (day, arc-min, samskara, samskara for negative Dhruva); Ujjain longitude 75.7885, epoch 588466 |
| `assets/data/tithi.json` | 93,136 `[tithi, startMinuteSince1950]` rows, 1899-12-31 → 2151-01-02, from the Vakya elongation — for the Kotlin receivers |
| `assets/data/moon.json` | 40,268 `[moonSign, startMinuteSince1950]` rows, from the Vakya Moon — for the Kotlin receivers |
| `assets/data/places.json` | 6,540 Indian places (GeoNames via PyJHora, CC BY 4.0) + Tamil Nadu additions |

`tools/gen_vakya_events.dart` (pure Dart, runs in 3 s) regenerates
`tithi.json` and `moon.json`. The Kotlin `TithiNative.kt` carries the same
Vakya sunrise/sunset formulas (Bhupajna Sun, precession, Cara, Bhujantara) so
background wallpaper/notification jobs agree with the screen.

## 4. Validation

`test/engine_test.dart` (38 tests) checks three layers:

1. **Book worked examples** (from the Vakyakarana text, via PyJHora's
   `test_book_vakya.py`): Sun, Moon, Rahu, Ketu, Mars, Venus at Kali day
   18,44,004; precession at Kali years 5048 and 5060; Rasimanas (44, 36, 14);
   Sayana Lagna at 47 nadis (Ex. 23) and 1 nadi (Ex. 24). Tolerances are the
   book's own rounding (2″–60″). Dart matches every one.
2. **PyJHora `vakya_panchanga` outputs** in `test/fixtures/vakya_reference.json`:
   - 13 panchanga cases from 1900 to 2149 (Dindigul, Chennai, Madurai,
     Coimbatore, Delhi): tithi, nakshatra, yoga, karana exact; nine graha
     signs exact with degrees ≤ 0.002°; Lagna ≤ 0.01°; Vakya sunrise and
     sunset within 1 minute (the reference rounds to the nearest minute, the
     app truncates).
   - 3 birth charts (1990-08-15 10:30 Madurai, 2001-02-03 23:45 Chennai,
     1975-11-20 05:15 Coimbatore): Rasi ≤ 0.01°, Navamsa signs exact, Moon
     nakshatra/pada exact, Vimshottari 9 mahadashas and 9 antardashas (lords
     and dates within 2 s, same year length), Bhinnashtakavarga 8×12 and
     Sarvashtakavarga (337) exact.
3. **Vakya-specific behaviour**: tithi spans, sunrise/sunset ranges across
   India, retrograde from Vakya motion, next Saturn transit, Moon-sign
   windows, navamsa, 120 Vakya-year cycle, gochara scores, Sade Sati.

Known, intentional differences from Drik (verified in tests):

- 27 Dec 2026, Dindigul: Vakya tithi 19 (Krsna Chaturthi) at sunrise and
  sunset; Drik says Krsna Panchami at sunset. Vakya sunrise 06:35 / sunset
  17:58 vs civil 06:33 / 18:04.
- Vakya Makara sankranti 15 Jan 2027 06:23 IST (Drik: 14 Jan 21:04) → Vakya
  Pongal 15 Jan, Maatu Pongal 16 Jan.
- December 2026 marks: Ekadasi 4 and 20; Pradosham 6 and 21; Amavasya 8 and
  9 (vriddhi); Purnima 24; Thiruvonam 13 and 14; Kiruthigai 22.

## 5. Regenerating

```bash
python3 -m venv /home/ubuntu/tools/dinam-venv
/home/ubuntu/tools/dinam-venv/bin/pip install pyswisseph PyJHora cairosvg pillow
cd /home/ubuntu/projects/vakya-naal
/home/ubuntu/tools/dinam-venv/bin/python tools/gen_vakya_reference.py   # tables + fixture
dart run tools/gen_vakya_events.dart                                    # native event tables
/home/ubuntu/tools/dinam-venv/bin/python design/make_android_icons.py   # icons + PNGs
flutter test test/engine_test.dart
```

## 6. Licences and credits

- Vakyakarana with Laghuprakasika by Sundararaja (Kuppanna Sastri & Sarma,
  1962) — the rules and tables implemented.
- PyJHora — AGPL-3.0-or-later; Vakya tables exported from it and used as the
  reference implementation; Ashtakavarga tables likewise.
- GeoNames — CC BY 4.0 (places).
- Instrument Serif — SIL OFL 1.1.
- Vakya Naal name, mark and source — built by Sri Aravindan, AGPL-3.0-or-later.
  Independent project; not affiliated with or endorsed by any traditional
  panchangam publisher.
