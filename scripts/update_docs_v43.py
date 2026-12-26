#!/usr/bin/env python3
"""v4.3 docs pass: FEATURES, CODE_MAP, PROJECT_STATUS, README + verify."""
import pathlib

R = pathlib.Path('/home/z/my-project')

# ---------- FEATURES.md ----------
f = R / 'docs/FEATURES.md'
s = f.read_text()
old_hdr = '## Aura edition v4.2 (p54–p59) — NEW'
assert old_hdr in s
s = s.replace(old_hdr, '## Aura edition v4.2 (p54–p59)')
assert '| p59 | hub5 wiring: 4 new tiles (AURA, Discover, Arcade, Apps), drawer rows, assistant intents, version strings v4.2.0 |' in s
s = s.replace(
    '| p59 | hub5 wiring: 4 new tiles (AURA, Discover, Arcade, Apps), drawer rows, assistant intents, version strings v4.2.0 |',
    '''| p59 | hub5 wiring: 4 new tiles (AURA, Discover, Arcade, Apps), drawer rows, assistant intents, version strings |

## Aura brain edition v4.3 (p60–p61) — NEW
| Part | Features |
|---|---|
| p60 | **BRAIN** — the offline scripted AI (no API needed): 40 intents in Nepali + English, romanized-Nepali normalizer, multi-turn slot filling that drives the real app ("malai ride book gari dey" → "kata jane?" → "thamel" → fare → "ha" → Rider.order() books the trip; "malai momo khana man chha" → real restaurant cart), live-data replies (weather via met.no, BS date, wallet balance), FX/theme/navigation by voice, persona chat opener, human-like randomized replies + offline chitchat fallback; **always-listening wake mode** (opt-in 🎧 toggle: mic stays on, command-gated, auto-restart); Gemini fallback for unmatched inputs (default gemini-2.5-flash; old models auto-upgrade; any model name typeable) |
| p61 | **NavFix** — grip drag-to-close on every sheet (home sheet swipes/taps down to reveal the full map), floating "⌂ home" pill to reopen the dashboard, and the full **Android/system back chain** (module → live map → drawer → sheet → screen → home) with history-balanced push/consume |''')
s = s.replace('- Test suites: `test_v35.sh` (31), `test_v4.sh` (44), `test_v42.sh` (33) — all green, zero console errors on fresh boot',
              '- Test suites: `test_v35.sh` (31), `test_v4.sh` (44), `test_v42.sh` (33), `test_v43.sh` (39) — all green, zero console errors on fresh boot')
f.write_text(s)
print('FEATURES.md ok')

# ---------- CODE_MAP.md ----------
c = R / 'docs/CODE_MAP.md'
s = c.read_text()
old = "```\napp/\n  index.html          ← BUILT single-file app (never edit by hand — regenerate)\n  parts/p01…p59.html  ← THE SOURCE. Each part = <style> + markup + <script> module"
assert old in s
s = s.replace('parts/p01…p59.html', 'parts/p01…p61.html')
anchor = '| `HUB3` / `HUB4` / `HUB5` | wiring layers — each wraps DASH.tiles, DRAWER.render, ASSIST.send, Boot.init |'
assert anchor in s
s = s.replace(anchor, anchor + '\n| `BRAIN` (p60) | offline scripted AI — wraps `AURA.think`; intents + multi-turn ctx + wake mode |\n| `NAVFIX` (p61) | grip drag-to-close, home pill, Android back chain — wraps UI.openSheet/show/dialog + module opens |')
# gotchas
g = '- AURA/FX init before `await _prev()` (they need loadDB + their own DOM); hub wiring after'
assert g in s
s = s.replace(g, g + '''
- Module object names (for BRAIN intents / AURA.cmd): FOOD (not "Commerce"), BROWSER, CONNECT,
  CITYLIFE, TOOLS, FUN, DATE, KTM_LIVE, SOCIAL, AISTUDIO, SAGEX, ARCADE, APPS, DISCOVER, LIVE**MAP**
  (not "LIVE"), Rider (ride booking: `Rider.pickResult(point)` then `Rider.order()`)
- NEVER write nested quantifier regexes like `(.+){0,26}` — catastrophic backtracking froze the
  page (use `.{0,26}`); never `setInterval(fn,0)` (floods the event loop)
- `CITY.weather` is a METHOD until the first fetch succeeds, then it becomes the DATA object —
  always `typeof CITY.weather!=='function'`-guard reads (citylife card now does this)
- curly quotes ‘’ inside JS string DELIMITERS = SyntaxError in browser (node check may pass;
  the browser boot is the real gate — always open the page after building)''')
c.write_text(s)
print('CODE_MAP.md ok')

# ---------- PROJECT_STATUS.md ----------
p = R / 'PROJECT_STATUS.md'
s = p.read_text()
old = '# PROJECT STATUS — Zride v4.2.0 (Aura edition)\n\n> Written 2026-12-26. §1 records how this tree was originally recovered after the sandbox\n> recycle; §2–§3 were then extended the same day with the v4.2 build (p54–p59). Read `AI_README.md`\n> first for architecture and conventions (parts pipeline, module pattern, DB/UI/S/HUB idioms),\n> then `docs/FEATURES.md` + `docs/CODE_MAP.md`.'
assert old in s
s = s.replace(old, '''# PROJECT STATUS — Zride v4.3.0 (Aura brain edition)

> Written 2026-12-26. §1 records how this tree was originally recovered after the sandbox
> recycle; §2–§3 were extended the same day with v4.2 (p54–p59) and v4.3 (p60–p61). Read
> `AI_README.md` first for architecture and conventions (parts pipeline, module pattern,
> DB/UI/S/HUB idioms), then `docs/FEATURES.md` + `docs/CODE_MAP.md`.''')
old2 = '**Zride v4.2.0 "Aura edition" — versionCode 12, versionName 4.2.0, all 59 parts present:**'
assert old2 in s
s = s.replace(old2, '**Zride v4.3.0 "Aura brain edition" — versionCode 13, versionName 4.3.0, all 61 parts present:**')
old3 = '| **v4.2 (new)** | p54–p59 |'
assert old3 in s
s = s.replace(old3, '| **v4.3 (new)** | p60–p61 | **BRAIN** offline scripted AI (40 Nepali/English intents, multi-turn ride/food booking, wake mode, Gemini 2.5 fallback), **NavFix** (grip drag-to-close, home-sheet map reveal + pill, Android back chain) |\n| v4.2 | p54–p59 |')
old4 = '- `python3 scripts/build_app.py` → **OK, all 125 key ids present** (app/index.html ≈ 1.8 MB)\n- `node` syntax pass → **63/63 script blocks parse**'
assert old4 in s
s = s.replace(old4, '''- `python3 scripts/build_app.py` → **OK, all 125 key ids present** (app/index.html ≈ 1.8 MB)
- `node` syntax pass → **65/65 script blocks parse** + browser boot check (the browser is the
  real gate: node passed a curly-quote SyntaxError the browser rejected)
- `bash scripts/test_v43.sh` → **39/39** (Nepali ride conversation → real booking, food → cart,
  balance/top-up, BS date, live weather reply, FX/theme/music/persona by voice, wake gate +
  toggle, grip close → pill → reopen, Android back closes module then returns home, 6 screens'
  back buttons, all scrollables, v4.2 regression)
- Bugs found & fixed this release: catastrophic-backtracking regex in ride intent (page
  freeze), `setInterval(…,0)` landmine in city chat, `CITY.wx/loadWeather` mismatch in
  citylife weather card, `Commerce`→`FOOD` object name, ride ctx intent-id mismatch,
  `pick()` on non-array say strings''')
p.write_text(s)
print('PROJECT_STATUS.md ok')

# ---------- README.md ----------
r = R / 'README.md'
s = r.read_text()
old = "**Current version: v4.2.0 \"Aura edition\"** (versionCode 12) · **59 parts** · 39 dashboard\ntiles · 6 roles (Rider / Driver / Worker / Business / Responder / +AURA the AI guide)"
assert old in s
s = s.replace(old, '**Current version: v4.3.0 "Aura brain edition"** (versionCode 13) · **61 parts** · 39 dashboard\ntiles · 6 roles (Rider / Driver / Worker / Business / Responder / +AURA the AI guide)')
old = '| **Aura v4.2** | **AURA** — Gemini-powered AI guide that talks, listens, sees (camera/screen), senses when you\'re stuck and can drive the whole app · **FX** effects (snow, fire, lightning, magic) · **Arcade** (6 new games) · **Apps** (notes, calculator, pomodoro, voice memos, torch, converter) · **Discover** — Apple-style 3D scroll showcase |'
assert old in s
s = s.replace(old, old + '\n| **Aura brain v4.3** | **BRAIN** — offline scripted AI (no API!): understands Nepali + English commands by text or voice and *does* them — "malai ride book gari dey" books the actual ride; always-listening wake mode; Gemini (2.5-flash) when online · full Android back navigation + swipe-down sheets |')
s = s.replace('app/parts/        59 HTML part files (p01_head … p59_hub5) — the source of truth',
              'app/parts/        61 HTML part files (p01_head … p61_navfix) — the source of truth')
s = s.replace('bash scripts/test_v42.sh          # 33 headless checks (v4.2) — also test_v4.sh (44), test_v35.sh (31)',
              'bash scripts/test_v43.sh          # 39 headless checks (v4.3) — also test_v4.sh (44), test_v35.sh (31), test_v42.sh (33)')
s = s.replace('```bash\npython3 scripts/build_app.py     # merge parts → app/index.html (prints OK + 125 key ids)',
              '```bash\npython3 scripts/build_app.py     # merge parts → app/index.html (prints OK + 125 key ids)')
r.write_text(s)
print('README.md ok')
print('ALL DOCS UPDATED')
