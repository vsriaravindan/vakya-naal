#!/usr/bin/env python3
"""Generate Vakya Naal's Vakya tables and test reference vectors.

The Vakya (Vakyakarana) model implemented here is the traditional Tamil
panchangam calculation: Kali ahargana, the Sun's Bhupajna table, the Moon's
248-row table, Rahu's fraction, the star-planet Mandala/Cycle tables and the
Vakya precession/Cara/Rasimanas for sunrise and Lagna. The reference
implementation is PyJHora's `jhora.panchanga.vakya_panchanga`, which passes
the 68 worked-example checks of "Vakyakarana with Laghuprakasika by
Sundararaja" (Kuppanna Sastri & Sarma, Kuppanna Sastri Research Institute,
Madras, 1962).

Writes:
  assets/data/vakya_tables.json   moon table (249 rows) + five star-planet tables
  test/fixtures/vakya_reference.json   panchanga cases, birth charts, book examples

Usage:
  /home/ubuntu/tools/dinam-venv/bin/python tools/gen_vakya_reference.py
"""
from __future__ import annotations

import json
import math
import os
import sys

from jhora import const, utils
from jhora.panchanga import vakya_panchanga as vp

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DATA = os.path.join(ROOT, "assets", "data")
FIXTURE = os.path.join(ROOT, "test", "fixtures", "vakya_reference.json")

PLANET_KEYS = ["sun", "moon", "mars", "mercury", "jupiter", "venus", "saturn", "rahu", "ketu"]
DASHA_CYCLE = ["Ketu", "Sukran", "Suryan", "Chandran", "Sevvai", "Rahu", "Guru", "Sani", "Budhan"]
DASHA_YEARS = [7.0, 20.0, 6.0, 10.0, 7.0, 18.0, 16.0, 19.0, 17.0]
SIDEREAL_YEAR_DAYS = 365.2587565  # Vakya / Surya Siddhanta year used by the Vakya model
DASHA_LORDS = {0: "Suryan", 1: "Chandran", 2: "Sevvai", 3: "Budhan", 4: "Guru", 5: "Sukran", 6: "Sani", 7: "Rahu", 8: "Ketu"}

PANCHANGA_CASES = [
    ("1900-06-15 06:00 Dindigul", (1900, 6, 15), (6, 0), ("Dindigul", 10.3624, 77.9695)),
    ("1925-01-01 12:00 Chennai", (1925, 1, 1), (12, 0), ("Chennai", 13.0827, 80.2707)),
    ("1950-01-01 12:00 Dindigul", (1950, 1, 1), (12, 0), ("Dindigul", 10.3624, 77.9695)),
    ("1975-11-20 05:15 Coimbatore", (1975, 11, 20), (5, 15), ("Coimbatore", 11.0168, 76.9558)),
    ("1990-08-15 10:30 Madurai", (1990, 8, 15), (10, 30), ("Madurai", 9.9252, 78.1198)),
    ("2001-02-03 23:45 Chennai", (2001, 2, 3), (23, 45), ("Chennai", 13.0827, 80.2707)),
    ("2019-03-05 14:20 Madurai", (2019, 3, 5), (14, 20), ("Madurai", 9.9252, 78.1198)),
    ("2025-01-01 06:00 Dindigul", (2025, 1, 1), (6, 0), ("Dindigul", 10.3624, 77.9695)),
    ("2026-12-27 12:00 Dindigul", (2026, 12, 27), (12, 0), ("Dindigul", 10.3624, 77.9695)),
    ("2026-12-27 17:45 Dindigul", (2026, 12, 27), (17, 45), ("Dindigul", 10.3624, 77.9695)),
    ("2027-01-14 06:30 Dindigul", (2027, 1, 14), (6, 30), ("Dindigul", 10.3624, 77.9695)),
    ("2100-03-21 18:00 Chennai", (2100, 3, 21), (18, 0), ("Chennai", 13.0827, 80.2707)),
    ("2149-11-11 06:30 Delhi", (2149, 11, 11), (6, 30), ("Delhi", 28.6139, 77.2090)),
]

CHART_CASES = [
    ("1990-08-15 10:30 Madurai", (1990, 8, 15), (10, 30), ("Madurai", 9.9252, 78.1198)),
    ("2001-02-03 23:45 Chennai", (2001, 2, 3), (23, 45), ("Chennai", 13.0827, 80.2707)),
    ("1975-11-20 05:15 Coimbatore", (1975, 11, 20), (5, 15), ("Coimbatore", 11.0168, 76.9558)),
]


def fmt_hours(h):
    h = float(h) % 24.0
    hh = int(h)
    mm = int(round((h - hh) * 60))
    if mm == 60:
        hh += 1
        mm = 0
    return f"{hh % 24:02d}:{mm:02d}"


def iso_from_local_jd(jd):
    y, m, d, _ = utils.jd_to_gregorian(jd)
    return f"{y:04d}-{m:02d}-{d:02d}"


def write_tables():
    moon = vp._load_moon()
    planets = vp._load_planets()
    out = {
        "source": "Vakyakarana with Laghuprakasika by Sundararaja (Kuppanna Sastri & Sarma, 1962); tables extracted via PyJHora 5.0.8.5 vakya_panchanga (AGPL-3.0-or-later)",
        "arc360": vp.ARC360,
        "kaliEpochJdn": vp.KALI_EPOCH_JDN,
        "ujjainLongitude": vp._UJJAIN_LONGITUDE,
        "moon": [float(x) for x in moon],
        "planets": {},
    }
    # planets keyed by swe-style key -> {cycle: [[day, arcmin, sam, samNeg|null], ...]}
    name_by_key = {
        const._MARS: "mars", const._MERCURY: "mercury", const._JUPITER: "jupiter",
        const._VENUS: "venus", const._SATURN: "saturn",
    }
    for key, cycles in planets.items():
        name = name_by_key[key]
        out["planets"][name] = {
            str(cyc): [[int(day), float(arc), float(sam), (None if sn is None or (isinstance(sn, float) and math.isnan(sn)) else float(sn))]
                       for (day, arc, sam, sn) in rows]
            for cyc, rows in cycles.items()
        }
    os.makedirs(DATA, exist_ok=True)
    with open(os.path.join(DATA, "vakya_tables.json"), "w") as f:
        json.dump(out, f, separators=(",", ":"))
    print("wrote vakya_tables.json:", os.path.getsize(os.path.join(DATA, "vakya_tables.json")), "bytes;",
          "moon rows", len(moon), "planet cycles", {k: len(v) for k, v in out["planets"].items()})


def dasha_reference(moon_lon, birth_ms):
    """Vimshottari from the Vakya Moon with the Vakya/Surya Siddhanta year."""
    nak_span = 360.0 / 27.0
    nak = int(moon_lon // nak_span)
    within = moon_lon - nak * nak_span
    elapsed = within / nak_span
    start_idx = nak % 9
    year_ms = SIDEREAL_YEAR_DAYS * 86400000.0
    first_ms = DASHA_YEARS[start_idx] * year_ms
    start = birth_ms - round(elapsed * first_ms)
    mahas = []
    idx = start_idx
    for _ in range(9):
        dur = round(DASHA_YEARS[idx] * year_ms)
        end = start + dur
        antars = []
        a_start = start
        for a in range(9):
            a_idx = (idx + a) % 9
            a_end = end if a == 8 else a_start + round(dur * DASHA_YEARS[a_idx] / 120.0)
            antars.append({"lord": DASHA_CYCLE[a_idx],
                           "start_ms": a_start, "end_ms": a_end})
            a_start = a_end
        mahas.append({"lord": DASHA_CYCLE[idx], "start_ms": start, "end_ms": end, "antars": antars})
        start = end
        idx = (idx + 1) % 9
    return {"birth_lord": DASHA_CYCLE[start_idx], "balance_years": DASHA_YEARS[start_idx] * (1.0 - elapsed), "mahadashas": mahas}


def navamsa_sign(lon):
    sign = int(lon // 30.0) % 12
    within = lon - sign * 30.0
    n = min(8, int(within // (30.0 / 9.0)))
    return (sign * 9 + n) % 12


def ashtakavarga(signs):
    """signs: list of 8 signs [sun, moon, mars, mercury, jupiter, venus, saturn, lagna]."""
    bav = [[0] * 12 for _ in range(8)]
    for p in range(8):
        table = const.ashtaka_varga_dict[str(p)]
        for c in range(8):
            base = signs[c]
            for h in table[c]:
                r = (int(h) - 1 + base) % 12
                bav[p][r] += 1
    sav = [sum(bav[p][r] for p in range(7)) for r in range(12)]
    return bav, sav


def main():
    write_tables()
    out = {"source": "PyJHora 5.0.8.5 vakya_panchanga (Vakyakarana with Laghuprakasika by Sundararaja)", "panchanga": [], "charts": [], "book_examples": []}

    for label, (y, m, d), (hh, mi), (pname, lat, lon) in PANCHANGA_CASES:
        place = vp.Place(pname, lat, lon, 5.5)
        jd = utils.julian_day_number((y, m, d), (hh, mi, 0))
        pp = vp.planetary_positions(jd, place)
        planets = {}
        for pid, (sign, deg) in pp[:9]:
            planets[PLANET_KEYS[pid]] = [int(sign), round(float(deg), 6)]
        sr = vp.sunrise(jd, place)
        ss = vp.sunset(jd, place)
        asc = vp.ascendant(jd, place)
        case = {
            "label": label,
            "date": f"{y:04d}-{m:02d}-{d:02d}",
            "time_ist": f"{hh:02d}:{mi:02d}",
            "place": {"name": pname, "lat": lat, "lon": lon},
            "tithi": int(vp.tithi(jd, place)[0]),
            "nakshatra": int(vp.nakshatra(jd, place)[0]),
            "yoga": int(vp.yogam(jd, place)[0]),
            "karana": int(vp.karana(jd, place)[0]),
            "sunrise_ist": fmt_hours(sr[0]),
            "sunset_ist": fmt_hours(ss[0]),
            "lagna": [int(asc[0]), round(float(asc[1]), 6)],
            "planets": planets,
        }
        out["panchanga"].append(case)
        print("panchanga", label, "tithi", case["tithi"], "nak", case["nakshatra"], "yoga", case["yoga"],
              "karana", case["karana"], "lagna", case["lagna"], "sunrise", case["sunrise_ist"], "sunset", case["sunset_ist"])

    for label, (y, m, d), (hh, mi), (pname, lat, lon) in CHART_CASES:
        place = vp.Place(pname, lat, lon, 5.5)
        dob, tob = (y, m, d), (hh, mi, 0)
        jd = utils.julian_day_number(dob, tob)
        birth_ms = int(round((jd - 5.5 / 24.0 - 2440587.5) * 86400000.0))
        pp = vp.planetary_positions(jd, place)
        asc = vp.ascendant(jd, place)
        rasi = {"lagna": [int(asc[0]), round(float(asc[1]), 6)]}
        nav = {"lagna": navamsa_sign(float(asc[0]) * 30.0 + float(asc[1]))}
        lons = {}
        for pid, (sign, deg) in pp[:9]:
            if pid == 0 and False:
                pass
            name = ["sun", "moon", "mars", "mercury", "jupiter", "venus", "saturn", "rahu", "ketu"][pid]
            rasi[name] = [int(sign), round(float(deg), 6)]
            lons[name] = float(sign) * 30.0 + float(deg)
        for name in ["sun", "moon", "mars", "mercury", "jupiter", "venus", "saturn", "rahu", "ketu"]:
            nav[name] = navamsa_sign(lons[name])
        signs8 = [rasi[k][0] for k in ["sun", "moon", "mars", "mercury", "jupiter", "venus", "saturn"]] + [rasi["lagna"][0]]
        bav, sav = ashtakavarga(signs8)
        dasha = dasha_reference(lons["moon"], birth_ms)
        # Moon nakshatra + pada
        nak_no, pada, _ = utils.nakshatra_pada(lons["moon"])
        case = {
            "label": label,
            "date": f"{y:04d}-{m:02d}-{d:02d}",
            "time_ist": f"{hh:02d}:{mi:02d}",
            "place": {"name": pname, "lat": lat, "lon": lon},
            "birth_ms": birth_ms,
            "rasi": rasi,
            "navamsa": nav,
            "moon_nakshatra": int(nak_no),
            "moon_pada": int(pada),
            "sav": [int(v) for v in sav],
            "bav": [[int(v) for v in row] for row in bav],
            "dasha": dasha,
        }
        out["charts"].append(case)
        print("chart", label, "lagna", rasi["lagna"], "moon", rasi["moon"], "nak", nak_no, "pada", pada,
              "dasha0", dasha["mahadashas"][0]["lord"], "sav", sum(sav))

    # Worked examples from "Vakyakarana with Laghuprakasika" (Kuppanna Sastri & Sarma, 1962)
    # as checked in PyJHora's tests/test_book_vakya.py. K = Kali days at Ujjain mean sunrise.
    out["book_examples"] = [
        {"id": "Ex2 Sun", "kali_day": 1844004, "body": "sun", "expected_deg": 5 * 30 + 23 + 28 / 60 + 33 / 3600, "tol_arcsec": 2.0},
        {"id": "Ex3 Moon", "kali_day": 1844004, "body": "moon", "expected_deg": 4 * 30 + 11 + 17 / 60 + 32 / 3600, "tol_arcsec": 2.0},
        {"id": "Ex5 Rahu", "kali_day": 1844004, "body": "rahu", "expected_deg": 1 * 30 + 1 + 6 / 60 + 34 / 3600, "tol_arcsec": 2.0},
        {"id": "Ex5 Ketu = Rahu + 6r", "kali_day": 1844004, "body": "ketu", "expected_deg": 7 * 30 + 1 + 6 / 60 + 34 / 3600, "tol_arcsec": 2.0},
        {"id": "Ex7 Mars", "kali_day": 1844004, "body": "mars", "expected_deg": 3 * 30 + 11 + 13 / 60 + 55 / 3600, "tol_arcsec": 2.0},
        {"id": "Ex8 Venus", "kali_day": 1844004, "body": "venus", "expected_deg": 6 * 30 + 2 + 26 / 60 + 27 / 3600, "tol_arcsec": 2.0},
        {"id": "Ex15 Precession Kali 5048", "precession_years": 5048, "expected_deg": 23 + 56 / 60, "tol_arcsec": 5.0},
        {"id": "Ex16 Precession Kali 5060", "precession_years": 5060, "expected_deg": 23 + 52 / 60, "tol_arcsec": 5.0},
        {"id": "Ex23 Sayana Lagna (47 nadis, Ex 22 rasimanas)",
         "lagna_example": {"sayana_sun": 179 + 14.7 / 60 + 23 + 56.5 / 60, "elapsed_vinadis": 47 * 60.0, "cara_intervals": [44.0, 36.0, 14.0]},
         "expected_deg": 4 * 30 + 6 + 31.8 / 60.0, "tol_arcsec": 60.0},
        {"id": "Ex24 Sayana Lagna (1 nadi after sunrise)",
         "lagna_example": {"sayana_sun": 6 * 30 + 22 + 26.5 / 60.0, "elapsed_vinadis": 60.0, "cara_intervals": [44.0, 36.0, 14.0]},
         "expected_deg": 6 * 30 + 28 + 26.5 / 60.0, "tol_arcsec": 2.0},
    ]
    os.makedirs(os.path.dirname(FIXTURE), exist_ok=True)
    with open(FIXTURE, "w") as f:
        json.dump(out, f, indent=1)
    print("wrote", FIXTURE, os.path.getsize(FIXTURE), "bytes")


if __name__ == "__main__":
    main()
