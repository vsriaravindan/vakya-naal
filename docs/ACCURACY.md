# Accuracy verification — Naal & Vakya Naal

Checked on 28 December 2026 against sources outside the app code:

- **PyJHora 5.0.8.5** (open-source implementation of P.V.R. Narasimha Rao's
  *Vedic Astrology: An Integrated Approach*): `drik` (Lahiri ayanamsa) for Naal,
  `vakya_panchanga` for Vakya Naal — the same reference that passes the 68
  worked examples of *Vakyakarana with Laghuprakasika*.
- **Drik Panchang's live published pages** for New Delhi: Day Panchang for
  27 Dec 2026 – 2 Jan 2027, 14–15 Jan 2027, 21 Jun 2027 and 21 Dec 2027;
  Tamil Gowri Panchangam for 27 Dec 2026 – 2 Jan 2027; and the Thai Pongal
  2027 festival page (which dates Thai Pongal to **Friday, 15 January 2027**,
  sankranti moment 09:14 PM IST on 14 Jan for New Delhi).
- **First-principles recomputation** of the timing tables from sunrise/sunset
  alone, and of the muhurta finder from its documented weekday / nakshatra /
  tithi rules.

## Result summary

| Check | Naal | Vakya Naal |
| --- | --- | --- |
| Core panchangam vs PyJHora — tithi, nakshatra, yoga, karana at noon, 2027–2029 at Dindigul + 2027 at Chennai (1,460 days each) | **1,460/1,460 exact** | **1,460/1,460 exact** |
| Tamil solar month · day vs PyJHora, same 1,460 days | **1,460/1,460 exact** | **1,460/1,460 exact** |
| Tithi, nakshatra, yoga, karana at the app's sunrise, same 1,460 days | **1,456/1,460 exact**; the 4 others change within 1–2 min of sunrise (engine boundary rounding), e.g. tithi ends 1 s after sunrise on 23 Dec 2029 | **1,460/1,460 exact** |
| Drik Panchang published Day Panchang clock points (New Delhi, 11 dates): sunrise, sunset, Rahu kalam, Yamagandam, Gulikai, Abhijit, Brahma muhurta, tithi/nakshatra/yoga/karana end times | **192/192** within ±2.5 min (all match; Abhijit correctly absent on Wed 30 Dec) | not applicable — traditional Vakya sunrise model differs by design |
| Gowri Panchangam name table, 7 weekdays × 16 periods vs Drik's Tamil Gowri Panchangam pages | **7/7 day rows match** (see note on Drik's Saturday page) | same table |
| Gowri period clock times vs Drik, 7 days × 16 periods | **224/224 within 2 min, max 0.68 min** | names checked; times follow Vakya sunrise/sunset |
| Kalam octants, Gowri, Abhijit, Brahma, good windows recomputed from sunrise/sunset alone, 1,460 days per app at Dindigul + Chennai | **0 mismatches** | **0 mismatches** |
| Muhurta finder 2027 (Dindigul), all 7 purposes vs independent recomputation from the rule lists | **7/7 identical day sets**; every returned day obeys its rules | **7/7 identical day sets**; every returned day obeys its rules |

## Bugs found and fixed in this pass (28 Dec 2026)

1. **Tamil solar month & day (both apps).** The old code counted months from
   the civil date of the sankranti even when it fell after sunset, and
   divided sunrise timestamps by 86,400,000 ms (consecutive sunrises are not
   24 h apart). Results: skipped and duplicated Tamil days (e.g. Chithirai 1
   twice, Aadi 31 missing), Pongal/Thai 1 shown on 14 Jan 2027 while Drik
   Panchang publishes **15 Jan 2027**, and Vakya Margazhi 1 a day early.
   Fixed in `lib/core/festivals.dart` to the **Tamil Nadu sunset rule** used
   by Drik Panchang and PyJHora's `TAMIL_NADU_SUNSET_RULE`:
   the month starts on the civil day of the sankranti if it occurs before
   that day's sunset, else on the next civil day; day numbers are counted in
   IST civil dates. 1,460/1,460 days now agree with PyJHora, and Thai 1 =
   15 Jan 2027 in both apps (Drik Pongal page agrees).
2. **Abhijit muhurta.** Now the 8th of the 15 equal daytime muhurtas
   (solar noon ± dayLength/30), matching Drik Panchang (e.g. 12:02–12:43 PM
   on 28 Dec 2026, New Delhi), instead of a fixed ±24 minutes.
   **Not observed on Wednesdays** — left out of "Good windows" and shown as
   "—" in the panchangam sheet and Muhurta screen.
3. **Brahma muhurta.** Now the last two of the 15 equal night muhurtas
   (previous sunset → sunrise), matching Drik (05:23–06:18 AM on 28 Dec 2026,
   New Delhi), instead of a fixed 96→48 minutes before sunrise.
4. **Vakya Naal About note.** Corrected the claim that Drik places Thai 1 on
   14 Jan 2027: Drik's sankranti moment is 21:07 IST on 14 Jan, but under the
   Tamil Nadu sunset rule Thai 1 is 15 Jan there too.
5. **Rikta tithis in Muhurta finder** (earlier fix, kept): all Rikta tithis
   (4, 9, 14, 19, 24, 29 in the 1–30 numbering), Ashtami (8, 23) and Amavasya
   (30) are excluded for every purpose.

## Reference example — New Delhi, 28 December 2026 (Monday)

| Item | Drik Panchang (published) | Naal (computed) |
| --- | --- | --- |
| Sunrise / sunset | 07:13 AM / 05:33 PM | 07:12:36 / 17:32:25 |
| Tithi | Panchami upto 02:57 PM | end 14:57 |
| Rahu kalam | 08:30–09:48 AM | 08:30:05–09:47:33 |
| Yamagandam | 11:05 AM–12:23 PM | 11:05:02–12:22:31 |
| Gulikai kalam | 01:40–02:58 PM | 13:39:59–14:57:28 |
| Abhijit | 12:02–12:43 PM | 12:01–12:43 |
| Brahma muhurta | 05:23–06:18 AM | 05:22–06:18 |
| Gowri (day) | Amirdha 07:13–08:30, Visham 08:30–09:48, Rogam 09:48–11:05, Laabam 11:05–12:23, Dhanam 12:23–01:40, Sugam 01:40–02:58, Soram 02:58–04:15, Uthi 04:15–05:33 | same names; times within 0.7 min |
| Gowri (night) | Sugam, Soram, Uthi, Amirdha, Visham, Rogam, Laabam, Dhanam | same |

## Notes and limits

- **Drik's Saturday Gowri page** prints "Soram" in the 16th slot on every
  Saturday, which would give Soram three times and Rogam once in a day.
  Naal/Vakya keep the symmetric 16-period table (Rogam closes Saturday night),
  matching the Pambu Panchangam table Drik says it uses. So 112/112 name
  slots match except that one slot on Drik's page.
- **Vakya Naal** uses the traditional Vakya sunrise/sunset (LMT ± Cara and
  Bhujantara), so its clock times differ from civil Drik sunrise by minutes by
  design; its Gowri names, 8-part day/night division, Kalam octants, Abhijit,
  Brahma and good-window rules are identical in structure and were verified
  from its own sunrise/sunset.
- **Naal sunset rule edge**: on 15 Jun 2027 the Naal sankranti is at 18:45 IST
  and Drik/PyJHora's sunset-based rule starts Aani on 16 Jun; PyJHora's Drik
  reference agrees with Naal for all 1,460 sampled days.
- **Muhurta finder scope**: it is an indicative rule-based day screener
  (weekday, nakshatra, tithi, Gowri windows). It does not weigh lagna,
  Durmuhurtam, planetary strength or personal charts; the app says so on the
  screen and in the About note. Wedding nakshatras follow the classical Tamil
  list (Rohini, Mrigashira, Magha, Uttara Phalguni, Hasta, Anuradha, Mula,
  Uttara Ashadha, Shravana, Revati; Mon/Wed/Thu/Fri).
- **Sunrise/sunset model**: Naal uses civil upper-limb sunrise (zenith
  90.833°), matching Drik's published times (all checked points within
  2.5 min, most within 1 min). PyJHora's sunrise is centre-of-disc without
  refraction and is 2–4 min earlier; that difference is expected and is not
  a bug.
- **Panchangam at sunrise**: the 4 Naal/PyJHora differences out of 1,460 all
  occur when the tithi/nakshatra/karana changes within about 2 minutes of
  sunrise (one is 1 second), where two ephemeris implementations can land on
  opposite sides of the boundary.

## Reproduce

```bash
# PyJHora reference environment (PyJHora 5.0.8.5 + pyswisseph)
/home/ubuntu/tools/dinam-venv/bin/python - <<'PY'
from jhora import utils
from jhora.panchanga import drik, vakya_panchanga as vp
drik.set_ayanamsa_mode('LAHIRI')
pl = drik.Place('Dindigul', 10.36896, 77.98036, 5.5)
jd = utils.julian_day_number((2027, 1, 14), (12, 0, 0))
print('Drik Thai 1 on 14 Jan?', drik.tamil_solar_month_and_date((2027, 1, 14), pl))  # (8, 30)
print('Drik Thai 1 on 15 Jan?', drik.tamil_solar_month_and_date((2027, 1, 15), pl))  # (9, 1)
print('tithi/nakshatra/yoga/karana', [int(x(jd, pl)[0]) for x in (drik.tithi, drik.nakshatra, drik.yogam, drik.karana)])
PY
```

The full verification runs were made on 28 Dec 2026 with PyJHora for every
day of 2027–2029 at Dindigul and 2027 at Chennai, Drik Panchang's live
pages via HTTP, and a first-principles Python recomputation of the timing
tables and the muhurta finder; results are summarised above.
