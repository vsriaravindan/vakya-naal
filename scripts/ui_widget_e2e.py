#!/usr/bin/env python3
"""Adds the panchangam widget to the emulator home screen through the real
user path: open the app, tap 'Add widget to home screen' in More, confirm
the launcher's pin dialog, then read the launcher UI back to prove the
widget rendered with live panchangam text.

Run by scripts/ci_e2e.sh after the real debug APK is installed and launched.
Writes its step dumps to artifacts/ for debugging.
"""
import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET

PKG = os.environ.get('APP_PKG', 'app.vakyanaal.calendar')
ART = 'artifacts'
os.makedirs(ART, exist_ok=True)


def adb(*args, timeout=40):
    try:
        return subprocess.run(['adb', *args], capture_output=True, text=True, timeout=timeout).stdout
    except subprocess.TimeoutExpired:
        return ''


def dump():
    """Returns the parsed uiautomator hierarchy, or None after 3 failed tries."""
    for _ in range(3):
        adb('shell', 'uiautomator', 'dump', '/sdcard/ui.xml', timeout=60)
        xml = adb('shell', 'cat', '/sdcard/ui.xml')
        if '<hierarchy' in xml:
            try:
                return ET.fromstring(xml)
            except ET.ParseError:
                pass
        time.sleep(1.0)
    return None


def text_of(node):
    return (node.attrib.get('text') or node.attrib.get('content-desc') or '').strip()


def center(node):
    m = re.match(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.attrib.get('bounds', ''))
    if not m:
        return None
    x1, y1, x2, y2 = map(int, m.groups())
    return (x1 + x2) // 2, (y1 + y2) // 2


def tap(node):
    c = center(node)
    if not c:
        return False
    adb('shell', 'input', 'tap', str(c[0]), str(c[1]))
    return True


def find(root, pred):
    if root is None:
        return None
    for n in root.iter('node'):
        if pred(n):
            return n
    return None


def save(root, name):
    if root is not None:
        try:
            ET.ElementTree(root).write(os.path.join(ART, name), encoding='utf-8', xml_declaration=True)
        except OSError:
            pass


def home_has_widget():
    """Reads every launcher page's UI text (swiping as needed) for live widget text."""
    for page in range(3):
        time.sleep(1.2)
        root = dump()
        save(root, 'widget_step4_home.xml')
        joined = '\n'.join(text_of(n) for n in root.iter('node')) if root is not None else ''
        if 'Rahu kalam' in joined and 'Sunrise' in joined and 'Good time' in joined:
            print('HOME_WIDGET_TEXT:', ' | '.join(t for t in joined.split('\n') if t)[:900])
            return True
        adb('shell', 'input', 'swipe', '950', '1200', '150', '1200', '300')
    return False


def main():
    # 1) Bring the app to the front (it is already installed with state).
    adb('shell', 'am', 'start', '-n', PKG + '/.MainActivity')
    time.sleep(3.0)

    # 2) Open the More tab.
    root = dump()
    save(root, 'widget_step1_app.xml')
    more = find(root, lambda n: text_of(n) == 'More')
    if more is None:
        print('WIDGET_FAIL: More tab not found')
        return 1
    tap(more)
    time.sleep(1.5)

    # 3) Scroll More until the 'Add widget to home screen' button is visible.
    btn = None
    for _ in range(16):
        root = dump()
        btn = find(root, lambda n: 'Add widget to home screen' in text_of(n))
        if btn is not None:
            break
        adb('shell', 'input', 'swipe', '540', '1650', '540', '850', '350')
        time.sleep(1.0)
    save(root, 'widget_step2_more.xml')
    if btn is None:
        print('WIDGET_FAIL: Add widget button not found in More')
        return 1
    c = center(btn)
    print('TAP_PIN_BUTTON', c)
    tap(btn)

    # 4) Confirm the launcher's pin dialog ('Add').
    added = False
    for _ in range(14):
        time.sleep(1.2)
        root = dump()
        save(root, 'widget_step3_dialog.xml')
        if root is None:
            continue
        other_pkg = lambda n: not n.attrib.get('package', '').startswith(PKG)
        c = find(root, lambda n: other_pkg(n) and n.attrib.get('resource-id', '').endswith(':id/button1'))
        if c is None:
            # Pixel Launcher's pin sheet button reads "Add to home screen";
            # other launchers use "Add"/"ADD"/"OK" — accept any Add button.
            c = find(root, lambda n: other_pkg(n) and n.attrib.get('clickable') == 'true'
                     and 'add' in text_of(n).lower() and 'cancel' not in text_of(n).lower())
        if c is not None:
            print('TAP_DIALOG_CONFIRM', text_of(c), center(c))
            tap(c)
            added = True
            break
    if not added:
        print('WIDGET_FAIL: launcher pin confirmation not found')
        return 1

    time.sleep(2.5)
    adb('shell', 'input', 'keyevent', 'KEYCODE_HOME')

    # 5) Prove the widget is on the home screen with live panchangam text.
    if not home_has_widget():
        print('WIDGET_FAIL: widget text not found on home screen')
        return 1
    print('WIDGET_OK: home-screen widget shows live panchangam text')
    return 0


if __name__ == '__main__':
    sys.exit(main())
