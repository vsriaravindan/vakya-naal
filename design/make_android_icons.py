#!/usr/bin/env python3
"""Generate Android vector drawables + PNG previews for the Vakya Naal mark.

Source of truth: design/logo.svg (1024 geometry: rising sun above a palm-leaf
manuscript with cord hole and verse marks). Android vectors use a 1500
viewport with the 1024 artwork centred so it sits inside the adaptive-icon
safe zone.
Run: /home/ubuntu/tools/dinam-venv/bin/python design/make_android_icons.py
"""
import os
import cairosvg

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, "android", "app", "src", "main", "res")

LEAF = ("M214 592 C214 538 258 502 318 500 L684 496 C748 494 806 532 842 580 "
        "C806 636 748 678 684 682 L318 684 C258 682 214 646 214 592 Z")
RIDGE = "M252 596 C330 628 420 640 520 640 C620 640 716 628 804 592"
SUN = "M614 356 A102 102 0 1 0 410 356 A102 102 0 1 0 614 356 Z"
STAR = "M792 206 C797 232 804 239 828 242 C804 245 797 252 792 278 C787 252 780 245 756 242 C780 239 787 232 792 206 Z"
DOT = "M252 232 A10 10 0 1 0 232 232 A10 10 0 1 0 252 232 Z"
HOLE = "M312 572 A16 16 0 1 0 280 572 A16 16 0 1 0 312 572 Z"
MARKS = [
    "M416 560 A12 12 0 1 0 392 560 A12 12 0 1 0 416 560 Z",
    "M468 560 A12 12 0 1 0 444 560 A12 12 0 1 0 468 560 Z",
    "M520 560 A12 12 0 1 0 496 560 A12 12 0 1 0 520 560 Z",
]
HEADER = ('<?xml version="1.0" encoding="utf-8"?>\n'
          '<vector xmlns:android="http://schemas.android.com/apk/res/android"\n'
          '    android:width="{w}dp" android:height="{h}dp"\n'
          '    android:viewportWidth="{vw}" android:viewportHeight="{vh}">\n')
FOOTER = '</vector>\n'
BG = "#ff21112c"


def write_vector(path, width, height, vw, vh, tx, ty, colors, detailed=True):
    leaf, ridge, sun, star, marks, hole = colors
    lines = [HEADER.format(w=width, h=height, vw=vw, vh=vh),
             f'  <group android:translateX="{tx}" android:translateY="{ty}">\n']
    lines.append(f'    <path android:fillColor="{leaf}" android:pathData="{LEAF}" />\n')
    if detailed:
        lines.append(f'    <path android:strokeColor="{ridge}" android:strokeWidth="6" android:strokeLineCap="round" android:pathData="{RIDGE}" />\n')
        lines.append(f'    <path android:fillColor="{hole[0]}" android:pathData="{HOLE}" />\n')
        lines.append(f'    <path android:strokeColor="{hole[1]}" android:strokeWidth="5" android:pathData="{HOLE}" />\n')
        for m in MARKS:
            lines.append(f'    <path android:fillColor="{marks}" android:pathData="{m}" />\n')
        lines.append(f'    <path android:fillColor="{marks}" android:pathData="M588 548 L744 548 A12 12 0 0 1 744 572 L588 572 A12 12 0 0 1 588 548 Z" />\n')
        lines.append(f'    <path android:fillColor="{marks}" android:pathData="M588 592 L696 592 A12 12 0 0 1 696 616 L588 616 A12 12 0 0 1 588 592 Z" />\n')
    lines.append(f'    <path android:fillColor="{sun}" android:pathData="{SUN}" />\n')
    lines.append(f'    <path android:fillColor="{star}" android:pathData="{STAR}" />\n')
    if detailed:
        lines.append(f'    <path android:fillColor="{BG}" android:pathData="{DOT}" />\n')
    lines.append('  </group>\n')
    with open(path, "w") as f:
        f.write("".join(lines) + FOOTER)
    print("wrote", os.path.relpath(path, ROOT))


def main():
    colored = ("#fff6e7c6", "#ffc9933f", "#fff4b04a", "#fff2b24c", "#ff2a1436", (BG, "#ffc9933f"))
    mono = ("#ff000000", "#ff000000", "#ff000000", "#ff000000", "#ff000000", ("#ff000000", "#ff000000"))
    write_vector(os.path.join(RES, "drawable/ic_launcher_foreground.xml"), 108, 108, 1500, 1500, 238, 238, colored)
    write_vector(os.path.join(RES, "drawable/ic_launcher_monochrome.xml"), 108, 108, 1500, 1500, 238, 238, mono, detailed=False)
    white = ("#ffffffff", "#ffffffff", "#ffffffff", "#ffffffff", "#ffffffff", ("#ffffffff", "#ffffffff"))
    write_vector(os.path.join(RES, "drawable/ic_notification.xml"), 24, 24, 24, 24, 238 * 24 / 1500, 238 * 24 / 1500, white, detailed=False)
    for d in ("drawable", "drawable-night"):
        write_vector(os.path.join(RES, d, "splash_mark.xml"), 108, 108, 1500, 1500, 238, 238, colored)
    svg = os.path.join(ROOT, "design", "logo.svg")
    cairosvg.svg2png(url=svg, write_to=os.path.join(ROOT, "design", "icon-1024.png"), output_width=1024, output_height=1024)
    cairosvg.svg2png(url=svg, write_to=os.path.join(ROOT, "design", "icon-512.png"), output_width=512, output_height=512)
    print("rendered icon-1024.png, icon-512.png")


if __name__ == "__main__":
    main()
