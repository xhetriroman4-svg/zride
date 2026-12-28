#!/usr/bin/env python3
"""v4.4.0 — update docs to the 3D icon edition + stage every deliverable into download/."""
import pathlib, re, subprocess, zipfile, os

R = pathlib.Path('/home/z/my-project')
V = '4.4.0'

# ---------- README.md ----------
p = R / 'README.md'; s = p.read_text()
s = s.replace(
    '**Current version: v4.3.0 "Aura brain edition"** (versionCode 13) · **61 parts** · 39 dashboard',
    '**Current version: v4.4.0 "3D icon edition"** (versionCode 14) · **62 parts** · 39 dashboard')
s = s.replace(
    '| **Aura brain v4.3** |',
    '| **3D icon edition v4.4** | **Every dashboard tile & quick chip is now a glossy 3D squircle icon** (gradient body + gloss + bevel + press physics, built from the app\'s own glyph language) · **AURA chat box rebuilt**: visible header with clear minimize / clear-chat / close buttons, always fits the screen (clamped above open sheets), reliably scrollable · **Chats (Messages) can now be deleted**: ✕ per chat + tap-twice "clear all" · mobile responsive sweep (320/360/390/414 px, no horizontal scroll, 16px inputs = no keyboard zoom) · weather fetch self-destruct bug fixed |\n| **Aura brain v4.3** |')
p.write_text(s)

# ---------- AI_README.md ----------
p = R / 'AI_README.md'; s = p.read_text()
s = s.replace('## v4.3.0 — Aura brain edition (2026-12-26)',
"""## v4.4.0 — 3D icon edition (2026-12-26)
**User-visible:** dashboard tiles & quick chips are glossy 3D squircle icons (22 hand-built SVG
symbols `#ic3d-*` in p62; unknown tiles get an emoji-on-gradient fallback) · AURA chat panel
rebuilt — z-index 320, settings sheet 340, big labeled SVG header buttons (minimize / clear /
eyes / settings / close), `max-height:clamp(...)` so the header never leaves the screen when a
bottom sheet is open, dvh units, messages always scrollable · Messages screen: per-chat ✕
delete + tap-twice "clear all", thread counts & timestamps, flexible chat log height · global
responsive sweep (no horizontal overflow 320–414px, 3-column grid under 360px, 16px inputs).
**Bugs fixed:** `CITY.weather()` overwrote itself with its data (second refresh threw — data
now lives in `CITY.wx`); `MAP.fly` / livemap markers guarded against undefined coords.
**Parts:** 62 (`p62_icons3d.html`). versionCode 14, versionName 4.4.0.

## v4.3.0 — Aura brain edition (2026-12-26)""")
s = s.replace('**State at handoff**: v4.3.0 (versionCode 13) — everything up to v4.2 (see below) PLUS the Aura',
              '**State at handoff**: v4.4.0 (versionCode 14) — everything up to v4.3 (see below) PLUS the 3D\nicon edition, the AURA chat-box rebuild, chat management and the responsive sweep.')
s = s.replace("versionCode='13' versionName='4.3.0'", "versionCode='14' versionName='4.4.0'")
p.write_text(s)

# ---------- PROJECT_STATUS.md ----------
p = R / 'PROJECT_STATUS.md'; s = p.read_text()
s = s.replace('# PROJECT STATUS — Zride v4.3.0 (Aura brain edition)',
              '# PROJECT STATUS — Zride v4.4.0 (3D icon edition)')
s = s.replace('**Zride v4.3.0 "Aura brain edition" — versionCode 13, versionName 4.3.0, all 61 parts present:**',
              '**Zride v4.4.0 "3D icon edition" — versionCode 14, versionName 4.4.0, all 62 parts present:**\n\nv4.4 changes: 3D icons on every dashboard tile & quick chip (p62 `ICONS3D`); AURA chat panel\nrebuilt (minimize / clear / close buttons, always-fully-visible clamp, scrollable messages);\nMessages can be deleted individually or all at once; responsive sweep verified at 320/360/390;\nweather self-overwrite + LatLng guards fixed. Test suites: v44 + v43 + v4 + v35 all green.')
p.write_text(s)

# ---------- CONTINUE_PROMPT ----------
p = R / 'docs/CONTINUE_PROMPT.md'
if p.exists():
    s = p.read_text()
    s = re.sub(r'v?4\.3\.0', 'v4.4.0', s)
    p.write_text(s)

# ---------- stage deliverables ----------
D = R / 'download'; D.mkdir(exist_ok=True)
subprocess.run(['cp', str(R/'app/build/Zride.apk'), str(D/'Zride.apk')], check=True)
subprocess.run(['cp', str(R/'app/index.html'), str(D/'index.html')], check=True)
for f in ['ref_home42.png','ref_aura42.png','ref_fx42.png','ref_discover42.png',
          'v44_home_3dicons.png','v44_aura_chat.png','v44_aura_minimized.png','v44_chats_inbox.png']:
    subprocess.run(['cp', str(R/'app/design'/f), str(D/f)], check=True)

z = D / 'Zride-v4.4-source.zip'
if z.exists(): z.unlink()
zf = zipfile.ZipFile(z, 'w', zipfile.ZIP_DEFLATED, compresslevel=9)
for pat in ['app/parts/*.html','app/vendor/*.js','app/vendor/*.css','app/design/*.png',
            'app/android/AndroidManifest.xml','app/android/java/com/zride/app/MainActivity.java',
            'scripts/*.py','scripts/*.sh','scripts/*.keystore','docs/*.md']:
    for f in sorted(R.glob(pat)):
        zf.write(f, str(f.relative_to(R)))
for f in ['app/index.html','app/build/Zride.apk','README.md','AI_README.md','PROJECT_STATUS.md']:
    zf.write(R/f, f)
zf.close()

(D/'README.md').write_text(
'''Zride v4.4.0 "3D icon edition" deliverables (versionCode 14):

- Zride.apk — signed Android app: glossy 3D icons, rebuilt AURA chat box
  (minimize / clear / close, always fully visible, scrollable), deletable chats,
  offline Nepali AI brain, wake mode, back navigation
- index.html — full single-file app (62 parts)
- Zride-v4.4-source.zip — every part + vendor + android + scripts + all docs + refs
- v44_*.png — proof screenshots (3D home, AURA chat, minimized, chats inbox)
- ref_*.png — the website design references the app was styled after
- ../docs/CONTINUE_PROMPT.md — copy-paste prompt for continuing in a new chat
''')

# ---------- verify ----------
from PIL import Image
print('--- verification ---')
ok = True
for name in ['ref_home42.png','v44_home_3dicons.png','v44_aura_chat.png','v44_aura_minimized.png','v44_chats_inbox.png']:
    im = Image.open(D/name).convert('L'); h = im.histogram(); nw = 1-h[255]/sum(h)
    print(f'{name}: {Image.open(D/name).size} non-white {nw:.2f}', 'OK' if nw > 0.05 else 'BLANK!')
    ok &= nw > 0.05
zz = zipfile.ZipFile(D/'Zride-v4.4-source.zip')
print('zip:', len(zz.namelist()), 'entries, integrity', 'OK' if zz.testzip() is None else 'BAD')
ok &= zz.testzip() is None
badge = subprocess.run([str(R/'android-sdk/build-tools/34.0.0/aapt2'),'dump','badging',str(D/'Zride.apk')],
                       capture_output=True, text=True).stdout.split('\n')[0]
print('apk:', badge[:95])
ok &= "versionCode='14'" in badge and "versionName='4.4.0'" in badge
print('index.html:', (D/'index.html').stat().st_size, 'bytes')
print('ALL OK' if ok else 'PROBLEMS FOUND')
