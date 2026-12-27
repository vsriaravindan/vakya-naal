#!/usr/bin/env python3
"""Build the Thiruvonam 2027–2029 booklet PDF from Vakya Naal's verified data.

Dates: Thiruvonam (Shravana) at Vakya sunrise, Dindigul (10.3624 N, 77.9695 E),
computed by the Vakya Naal Dart engine and cross-checked 42/42 against
PyJHora 5.0.8.5 vakya_panchanga. * = vriddhi (star present at two sunrises).

Usage:
  python3 tools/make_thiruvonam_pdf.py /path/to/out.pdf
Needs Google Chrome/Chromium (for HTML -> PDF) and the project font.
"""
import base64
import os
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT = os.path.join(ROOT, "assets", "fonts", "instrument_serif.otf")
CHROME_CANDIDATES = [
    "/home/ubuntu/.agent-browser/browsers/chrome-159.0.8154.112/chrome",
    "/home/ubuntu/.hermes/tools/chromium-1254/chrome-linux64/chrome",
    "google-chrome",
    "chromium",
]

YEARS = {
    2027: [
        ("January", [(10, "Sunday", "Margazhi 26", False)]),
        ("February", [(6, "Saturday", "Thai 23", False)]),
        ("March", [(5, "Friday", "Maasi 21", False)]),
        ("April", [(2, "Friday", "Panguni 19", False), (29, "Thursday", "Chithirai 16", False)]),
        ("May", [(26, "Wednesday", "Vaikasi 12", False)]),
        ("June", [(23, "Wednesday", "Aani 9", False)]),
        ("July", [(20, "Tuesday", "Aadi 4", False)]),
        ("August", [(16, "Monday", "Aadi 31", False)]),
        ("September", [(13, "Monday", "Aavani 27", False)]),
        ("October", [(10, "Sunday", "Purattasi 23", False)]),
        ("November", [(6, "Saturday", "Aippasi 20", False)]),
        ("December", [(3, "Friday", "Karthigai 17", False), (31, "Friday", "Margazhi 16", False)]),
    ],
    2028: [
        ("January", [(27, "Thursday", "Thai 13", False)]),
        ("February", [(23, "Wednesday", "Maasi 11", False)]),
        ("March", [(22, "Wednesday", "Panguni 9", False)]),
        ("April", [(18, "Tuesday", "Chithirai 6", False)]),
        ("May", [(15, "Monday", "Vaikasi 2", False)]),
        ("June", [(12, "Monday", "Vaikasi 30", False)]),
        ("July", [(9, "Sunday", "Aani 25", False)]),
        ("August", [(5, "Saturday", "Aadi 21", False)]),
        ("September", [(1, "Friday", "Aavani 16", False), (2, "Saturday", "Aavani 17", True), (29, "Friday", "Purattasi 13", False)]),
        ("October", [(26, "Thursday", "Aippasi 10", False)]),
        ("November", [(22, "Wednesday", "Karthigai 7", False)]),
        ("December", [(20, "Wednesday", "Margazhi 5", False)]),
    ],
    2029: [
        ("January", [(16, "Tuesday", "Thai 3", False)]),
        ("February", [(12, "Monday", "Thai 30", False)]),
        ("March", [(12, "Monday", "Maasi 28", False)]),
        ("April", [(8, "Sunday", "Panguni 26", False)]),
        ("May", [(5, "Saturday", "Chithirai 22", False)]),
        ("June", [(2, "Saturday", "Vaikasi 19", False), (29, "Friday", "Aani 15", False)]),
        ("July", [(26, "Thursday", "Aadi 10", False)]),
        ("August", [(23, "Thursday", "Aavani 7", False)]),
        ("September", [(19, "Wednesday", "Purattasi 3", False)]),
        ("October", [(16, "Tuesday", "Aippasi 30", False)]),
        ("November", [(12, "Monday", "Karthigai 26", False), (13, "Tuesday", "Karthigai 27", True)]),
        ("December", [(10, "Monday", "Margazhi 25", False)]),
    ],
}


def mark_svg(width_mm, hole="#241330", uid="m"):
    """Transparent Vakya Naal mark (sun rising over a palm leaf)."""
    return f'''<svg xmlns="http://www.w3.org/2000/svg" viewBox="160 168 760 560" width="{width_mm}mm">
  <defs>
    <radialGradient id="{uid}sg" cx="0.4" cy="0.34" r="0.78"><stop offset="0" stop-color="#FFF2CC"/><stop offset="0.45" stop-color="#FFC65C"/><stop offset="1" stop-color="#E58A2C"/></radialGradient>
    <radialGradient id="{uid}gl" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#F6A93C" stop-opacity="0.40"/><stop offset="0.6" stop-color="#F6A93C" stop-opacity="0.10"/><stop offset="1" stop-color="#F6A93C" stop-opacity="0"/></radialGradient>
    <linearGradient id="{uid}lf" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FCF3DE"/><stop offset="0.55" stop-color="#F4E3BF"/><stop offset="1" stop-color="#E4CA98"/></linearGradient>
  </defs>
  <circle cx="512" cy="356" r="190" fill="url(#{uid}gl)"/>
  <circle cx="512" cy="356" r="102" fill="url(#{uid}sg)"/>
  <path d="M792 206 C797 232 804 239 828 242 C804 245 797 252 792 278 C787 252 780 245 756 242 C780 239 787 232 792 206 Z" fill="#F2B24C"/>
  <circle cx="242" cy="232" r="10" fill="#F6E7C6" fill-opacity="0.85"/>
  <g transform="rotate(-5 512 590)">
    <path d="M214 592 C214 538 258 502 318 500 L684 496 C748 494 806 532 842 580 C806 636 748 678 684 682 L318 684 C258 682 214 646 214 592 Z" fill="url(#{uid}lf)"/>
    <path d="M252 596 C330 628 420 640 520 640 C620 640 716 628 804 592" fill="none" stroke="#C9933F" stroke-opacity="0.55" stroke-width="6" stroke-linecap="round"/>
    <circle cx="296" cy="572" r="16" fill="{hole}"/>
    <circle cx="296" cy="572" r="16" fill="none" stroke="#C9933F" stroke-width="5"/>
    <g fill="#2A1436" fill-opacity="0.86">
      <circle cx="404" cy="560" r="12"/><circle cx="456" cy="560" r="12"/><circle cx="508" cy="560" r="12"/>
      <rect x="576" y="548" width="168" height="24" rx="12"/><rect x="576" y="592" width="108" height="24" rx="12"/>
    </g>
  </g>
</svg>'''


def icon(name, color="#AE721D"):
    """Small line icon for the notes cards."""
    if name == "sun":
        rays = "".join(
            f'<line x1="12" y1="2.5" x2="12" y2="5" transform="rotate({a} 12 12)"/>' for a in range(0, 360, 45)
        )
        return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="7mm" height="7mm" fill="none" stroke="{color}" stroke-width="1.5" stroke-linecap="round"><circle cx="12" cy="12" r="4.2"/>{rays}</svg>'
    if name == "star":
        return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="7mm" height="7mm" fill="none" stroke="{color}" stroke-width="1.5" stroke-linejoin="round"><path d="M12 3 C12.6 8.6 15.4 11.4 21 12 C15.4 12.6 12.6 15.4 12 21 C11.4 15.4 8.6 12.6 3 12 C8.6 11.4 11.4 8.6 12 3 Z"/></svg>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" width="7mm" height="7mm" fill="none" stroke="{color}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M7.6 12.3 L10.7 15.3 L16.6 8.9"/></svg>'


CSS = r"""
@font-face { font-family: 'Instrument Serif'; src: url(data:font/otf;base64,__FONT__) format('opentype'); font-weight: 400; font-style: normal; }
@page { size: A4; margin: 0; }
* { box-sizing: border-box; }
html, body { margin: 0; padding: 0; }
body { font-family: 'DejaVu Sans', 'Helvetica Neue', Arial, sans-serif; color: #1F1A2C; -webkit-print-color-adjust: exact; print-color-adjust: exact; }
.page { width: 210mm; height: 297mm; position: relative; overflow: hidden; page-break-after: always; background: #F7F0E2; }
.page:last-child { page-break-after: auto; }
.serif { font-family: 'Instrument Serif', Georgia, serif; font-weight: 400; }
.caps { text-transform: uppercase; letter-spacing: 0.22em; font-size: 7.6pt; font-weight: 700; }

/* ---------- cover ---------- */
.cover { background: linear-gradient(152deg, #3A1B48 0%, #22112F 52%, #100816 100%); color: #FBF3E3; }
.cover .glow { position: absolute; left: -60mm; top: -70mm; width: 190mm; height: 190mm; border-radius: 50%; background: radial-gradient(circle, rgba(242,178,76,0.26) 0%, rgba(242,178,76,0.08) 38%, rgba(242,178,76,0) 70%); }
.cover .glow2 { position: absolute; right: -50mm; bottom: -60mm; width: 160mm; height: 160mm; border-radius: 50%; background: radial-gradient(circle, rgba(235,154,46,0.15) 0%, rgba(235,154,46,0) 68%); }
.cover .frame { position: absolute; left: 9mm; top: 9mm; right: 9mm; bottom: 9mm; border: 0.35mm solid rgba(242,178,76,0.42); border-radius: 4mm; }
.cover .inner { position: absolute; left: 0; right: 0; top: 0; text-align: center; }
.cover .mark { margin-top: 30mm; }
.cover .kicker { margin-top: 10mm; color: #E4CDA0; letter-spacing: 0.34em; font-size: 8pt; font-weight: 700; text-transform: uppercase; }
.cover h1 { font-family: 'Instrument Serif', Georgia, serif; font-weight: 400; font-size: 92pt; line-height: 0.96; margin: 7mm 0 0 0; color: #FBF3E3; letter-spacing: 0.005em; }
.cover .years { font-family: 'Instrument Serif', Georgia, serif; font-size: 31pt; color: #F0B24C; margin-top: 4mm; letter-spacing: 0.06em; }
.cover .rule { width: 46mm; height: 0.35mm; background: linear-gradient(90deg, rgba(242,178,76,0), #F0B24C, rgba(242,178,76,0)); margin: 8mm auto 0 auto; }
.cover .lede { width: 122mm; margin: 7mm auto 0 auto; font-size: 10.4pt; line-height: 1.65; color: #DDD2E8; font-weight: 400; }
.cover .stats { display: flex; justify-content: center; gap: 14mm; margin-top: 15mm; }
.cover .stat .n { font-family: 'Instrument Serif', Georgia, serif; font-size: 34pt; color: #FBF3E3; line-height: 1; }
.cover .stat .l { margin-top: 2.2mm; font-size: 7.2pt; letter-spacing: 0.2em; text-transform: uppercase; color: #BCA9CE; font-weight: 700; }
.cover .stat + .stat { border-left: 0.25mm solid rgba(242,178,76,0.35); padding-left: 14mm; }
.cover .foot { position: absolute; left: 0; right: 0; bottom: 19mm; text-align: center; }
.cover .foot .brand { font-family: 'Instrument Serif', Georgia, serif; font-size: 17pt; color: #F6E7C6; }
.cover .foot .sub { font-size: 7.8pt; letter-spacing: 0.16em; text-transform: uppercase; color: #A995BE; margin-top: 2mm; font-weight: 700; }

/* ---------- year pages ---------- */
.yearpage { padding: 17mm 19mm 15mm 19mm; }
.yearhead { display: flex; align-items: center; justify-content: space-between; }
.brandline { display: flex; align-items: center; gap: 3mm; }
.brandline .wm { font-family: 'Instrument Serif', Georgia, serif; font-size: 15pt; color: #21112C; line-height: 1; }
.brandline .tag { font-size: 6.8pt; letter-spacing: 0.2em; text-transform: uppercase; color: #8A7F6D; font-weight: 700; margin-top: 1mm; }
.yr-top { margin-top: 10mm; display: flex; align-items: flex-end; justify-content: space-between; }
.yr { font-family: 'Instrument Serif', Georgia, serif; font-size: 66pt; line-height: 0.86; color: #21112C; }
.yr-meta { text-align: right; padding-bottom: 1.5mm; }
.yr-meta .n { font-family: 'Instrument Serif', Georgia, serif; font-size: 17pt; color: #AE721D; }
.yr-meta .s { font-size: 7.6pt; letter-spacing: 0.14em; text-transform: uppercase; color: #857A69; font-weight: 700; margin-top: 1.2mm; }
.yr-rule { height: 0.3mm; background: #DCCBB0; margin-top: 5.5mm; position: relative; }
.yr-rule:before { content: ''; position: absolute; left: 0; top: -0.35mm; width: 24mm; height: 1mm; background: #AE721D; }
.months { margin-top: 2.5mm; }
.mrow { display: flex; align-items: center; min-height: 16.1mm; border-bottom: 0.25mm solid #E3D7C2; padding: 1.6mm 0; }
.mrow:last-child { border-bottom: none; }
.mname { width: 36mm; font-family: 'Instrument Serif', Georgia, serif; font-size: 21pt; color: #21112C; line-height: 1; }
.mdates { flex: 1; display: flex; align-items: stretch; gap: 5mm; flex-wrap: nowrap; }
.mdate { min-width: 38mm; }
.mdate .top { display: flex; align-items: baseline; gap: 2mm; }
.mdate .d { font-family: 'Instrument Serif', Georgia, serif; font-size: 27pt; line-height: 0.95; color: #21112C; }
.mdate .d.vr { color: #AE721D; }
.mdate .wd { font-size: 7.3pt; letter-spacing: 0.13em; text-transform: uppercase; font-weight: 700; color: #7B7161; }
.mdate .tm { margin-top: 0.8mm; font-size: 8.7pt; color: #8B806F; }
.mdate .tm b { color: #3C3348; font-weight: 700; }
.vrstars { color: #AE721D; }
.yearfoot { position: absolute; left: 19mm; right: 19mm; bottom: 10.5mm; display: flex; justify-content: space-between; align-items: center; border-top: 0.25mm solid #DCCBB0; padding-top: 3mm; font-size: 7pt; letter-spacing: 0.12em; text-transform: uppercase; color: #8E8371; font-weight: 700; }
.yearfoot .pg { font-family: 'Instrument Serif', Georgia, serif; font-size: 13pt; color: #21112C; letter-spacing: 0; text-transform: none; }
.watermark { position: absolute; right: -22mm; bottom: 22mm; width: 100mm; opacity: 0.055; }

/* ---------- notes page ---------- */
.notes { padding: 17mm 19mm 15mm 19mm; }
.notes h2 { font-family: 'Instrument Serif', Georgia, serif; font-weight: 400; font-size: 37pt; line-height: 1.02; color: #21112C; margin: 8mm 0 0 0; }
.notes .lead { margin-top: 4mm; font-size: 10pt; line-height: 1.65; color: #4B4355; width: 150mm; }
.cards { margin-top: 8mm; display: flex; flex-direction: column; gap: 4mm; }
.card { background: #FFFCF5; border: 0.25mm solid #E5D9C4; border-radius: 3.5mm; padding: 5mm 5.5mm 4.6mm 5.5mm; display: flex; gap: 4.5mm; align-items: flex-start; }
.card .ic { flex: 0 0 11mm; height: 11mm; border-radius: 50%; background: #F3E7CF; display: flex; align-items: center; justify-content: center; }
.card h3 { font-family: 'Instrument Serif', Georgia, serif; font-weight: 400; font-size: 18pt; margin: 0 0 1.2mm 0; color: #21112C; line-height: 1; }
.card p { margin: 0; font-size: 9.3pt; line-height: 1.58; color: #4B4355; }
.card p b { color: #21112C; }
.vrbox { margin-top: 6mm; background: linear-gradient(135deg, #2C1638, #1B0E26); color: #FBF3E3; border-radius: 3.5mm; padding: 5.5mm 6mm; display: flex; align-items: center; justify-content: space-between; }
.vrbox .t { font-family: 'Instrument Serif', Georgia, serif; font-size: 16pt; }
.vrbox .l { font-size: 7pt; letter-spacing: 0.18em; text-transform: uppercase; color: #C6B2D6; font-weight: 700; margin-top: 1.2mm; }
.vrbox .y { text-align: right; font-family: 'Instrument Serif', Georgia, serif; font-size: 15pt; color: #F0B24C; line-height: 1.3; }
.notesfoot { position: absolute; left: 19mm; right: 19mm; bottom: 11mm; display: flex; justify-content: space-between; align-items: center; border-top: 0.25mm solid #DCCBB0; padding-top: 3.4mm; }
.notesfoot .wm { font-family: 'Instrument Serif', Georgia, serif; font-size: 15pt; color: #21112C; }
.notesfoot .r { text-align: right; font-size: 7.3pt; color: #8A7F6D; line-height: 1.5; letter-spacing: 0.03em; }
"""


def fmt_row(month, dates):
    items = []
    for day, wd, tamil, vr in dates:
        month_name, tday = tamil.rsplit(" ", 1)
        star = '<span class="vrstars">*</span>' if vr else ""
        cls = "d vr" if vr else "d"
        items.append(
            f'<div class="mdate"><div class="top"><span class="{cls}">{day}{star}</span><span class="wd">{wd}</span></div>'
            f'<div class="tm"><b>{month_name}</b> {tday}</div></div>'
        )
    return f'<div class="mrow"><div class="mname">{month}</div><div class="mdates">{"".join(items)}</div></div>'


def build_html(font_b64):
    css = CSS.replace("__FONT__", font_b64)
    pages = []
    # cover
    pages.append(f"""
<section class="page cover">
  <div class="glow"></div><div class="glow2"></div><div class="frame"></div>
  <div class="inner">
    <div class="mark">{mark_svg(58, hole="#2A1638", uid="cv")}</div>
    <div class="kicker">Vakya panchangam · Tamil almanac</div>
    <h1>Thiruvonam</h1>
    <div class="years">2027 — 2029</div>
    <div class="rule"></div>
    <div class="lede">The monthly Thiruvonam (Shravana) days of the traditional Vakya panchangam — every date computed from the Vakyakarana model for Dindigul, with the Tamil month and day beside it.</div>
    <div class="stats">
      <div class="stat"><div class="n">42</div><div class="l">Thiruvonam days</div></div>
      <div class="stat"><div class="n">36</div><div class="l">Months · 3 years</div></div>
      <div class="stat"><div class="n">2</div><div class="l">Vriddhi days *</div></div>
    </div>
  </div>
  <div class="foot">
    <div class="brand">Vakya Naal</div>
    <div class="sub">Built by Sri Aravindan · Dindigul · Vakya sunrise rule</div>
  </div>
</section>""")
    # year pages
    for i, year in enumerate((2027, 2028, 2029), start=2):
        months = YEARS[year]
        ndays = sum(len(d) for _, d in months)
        extra = sum(1 for _, d in months if len(d) > 1)
        rows = "".join(fmt_row(m, d) for m, d in months)
        extra_txt = (f"{extra} month with two dates" if extra == 1 else f"{extra} months with two dates") if extra else ""
        pages.append(f"""
<section class="page yearpage">
  <div class="yearhead">
    <div class="brandline">{mark_svg(9.5, hole="#F7F0E2", uid=f"hd{i}")}
      <div><div class="wm">Vakya Naal</div><div class="tag">Vakya panchangam</div></div>
    </div>
    <div class="caps" style="color:#8A7F6D">Thiruvonam · Shravana</div>
  </div>
  <div class="yr-top">
    <div class="yr">{year}</div>
    <div class="yr-meta"><div class="n">{ndays} Thiruvonam days</div><div class="s">{extra_txt or 'One in every month'}</div></div>
  </div>
  <div class="yr-rule"></div>
  <div class="months">{rows}</div>
  <div class="watermark">{mark_svg(100, hole="#F7F0E2", uid=f"w{i}")}</div>
  <div class="yearfoot"><span>Vakya Naal · Vakya panchangam</span><span>Dindigul · Vakya sunrise</span><span class="pg">{i} / 5</span></div>
</section>""")
    # notes page
    pages.append(f"""
<section class="page notes">
  <div class="yearhead">
    <div class="brandline">{mark_svg(9.5, hole="#F7F0E2", uid="nt")}
      <div><div class="wm">Vakya Naal</div><div class="tag">Vakya panchangam</div></div>
    </div>
    <div class="caps" style="color:#8A7F6D">Notes</div>
  </div>
  <h2>How these dates<br>are counted</h2>
  <div class="lead">These are the traditional Vakya dates, not Drik panchangam dates. Every row was computed for Dindigul with Vakya Naal's Vakyakarana engine.</div>
  <div class="cards">
    <div class="card"><div class="ic">{icon('sun')}</div><div><h3>The rule</h3><p>A date is <b>Thiruvonam</b> when the Moon is in <b>Thiruvonam (Shravana)</b>, the 22nd nakshatra, at <b>Vakya sunrise</b>. The star runs about 27 days, so most calendar months carry one Thiruvonam, and some carry two. The Tamil month and day are printed beside each date.</p></div></div>
    <div class="card"><div class="ic">{icon('star')}</div><div><h3>Vriddhi days &mdash; the star at two sunrises</h3><p>A Thiruvonam marked <b style="color:#AE721D">*</b> touches two consecutive sunrises. Within 2027&ndash;2029 that happens on <b>2 September 2028</b> (Aavani 17) and <b>13 November 2029</b> (Karthigai 27). Both days are shown; usually the first is observed, or both by family and temple custom. The same thing happened on 14 December 2026.</p></div></div>
    <div class="card"><div class="ic">{icon('check')}</div><div><h3>Accuracy &amp; place</h3><p>All <b>42 dates</b> from the app's Dart Vakya engine matched <b>PyJHora's vakya_panchanga</b> 42/42. Because sunrise decides the day, a city further east or west can drop a second vriddhi date when the star ends within minutes of sunrise &mdash; e.g. on 13 November 2029 Thiruvonam ends 06:32 IST with Dindigul sunrise at 06:25. The first date stays the same everywhere.</p></div></div>
  </div>
  <div class="vrbox">
    <div><div class="t">Two sunrises, one star</div><div class="l">Vriddhi Thiruvonam in this booklet</div></div>
    <div class="y">2 Sep 2028 *<br>13 Nov 2029 *</div>
  </div>
  <div class="notesfoot">
    <div><div class="wm">Vakya Naal 1.0.0</div><div style="font-size:7.4pt;color:#8A7F6D;margin-top:1mm">github.com/vsriaravindan/vakya-naal</div></div>
    <div class="r">Vakyakarana model &middot; Kali ahargana<br>Built by Sri Aravindan &middot; 5 / 5</div>
  </div>
</section>""")
    return f"<!DOCTYPE html><html><head><meta charset='utf-8'><title>Thiruvonam 2027–2029 — Vakya Naal</title><style>{css}</style></head><body>{''.join(pages)}</body></html>"


def find_chrome():
    for c in CHROME_CANDIDATES:
        if os.path.sep in c and os.path.exists(c):
            return c
        from shutil import which
        w = which(c)
        if w:
            return w
    raise SystemExit("no chrome/chromium found")


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else "/home/ubuntu/projects/Vakya-Naal-Thiruvonam-2027-2029.pdf"
    with open(FONT, "rb") as f:
        font_b64 = base64.b64encode(f.read()).decode()
    html = build_html(font_b64)
    tmpdir = tempfile.mkdtemp(prefix="thiru_pdf_")
    html_path = os.path.join(tmpdir, "thiruvonam.html")
    with open(html_path, "w") as f:
        f.write(html)
    chrome = find_chrome()
    cmd = [chrome, "--headless=new", "--no-sandbox", "--disable-gpu", "--disable-dev-shm-usage",
           "--no-pdf-header-footer", "--print-to-pdf-no-header", f"--print-to-pdf={out}",
           "--virtual-time-budget=4000", f"file://{html_path}"]
    res = subprocess.run(cmd, capture_output=True, text=True)
    if res.returncode != 0 or not os.path.exists(out):
        print(res.stdout[-1500:]); print(res.stderr[-1500:]); raise SystemExit("chrome pdf failed")
    print("wrote", out, os.path.getsize(out), "bytes")
    # keep the html beside the generator for inspection when asked
    keep = os.path.join(ROOT, "docs", "thiruvonam-2027-2029.html")
    with open(keep, "w") as f:
        f.write(html)
    print("wrote", keep)


if __name__ == "__main__":
    main()
