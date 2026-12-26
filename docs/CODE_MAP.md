# Zride — code map & developer instructions

Where every piece of code lives, and the rules for changing it. Read together with
`AI_README.md` (full conventions) and `docs/FEATURES.md` (feature list).

## Layout

```
app/
  index.html          ← BUILT single-file app (never edit by hand — regenerate)
  parts/p01…p61.html  ← THE SOURCE. Each part = <style> + markup + <script> module
  vendor/             ← leaflet, mqtt.min.js, peerjs.min.js, qrcode.min.js (qrcode-generator@1.4.4!), jsQR.js
  android/            ← manifest (versionCode 12 / 4.2.0), MainActivity (permissions), icons
  design/ref_*.png    ← AI design references (v1.5 set + v4.2 set)
scripts/
  build_app.py        ← concatenates parts in ORDER → app/index.html + asserts 125 key ids
  build_apk.sh        ← aapt2+d8+apksigner → app/build/Zride.apk (no Gradle)
  setup_sdk.sh        ← one-time Android SDK install
  test_v35.sh|test_v4.sh|test_v42.sh ← headless agent-browser suites
  dedemo_sweep.py     ← strips demo wording from parts
  make_icons.py, vendor_leaflet.sh, zride.keystore
tools/ecj.jar
docs/                 ← FEATURES.md, CODE_MAP.md (this), CONTINUE_PROMPT.md, transcripts
recovered/            ← raw JSON of both source chats + replay log (recovery evidence)
```

## Key globals (defined in p04/p05, used everywhere)
| Symbol | Meaning |
|---|---|
| `$` / `$$` | getElementById / querySelectorAll (NOT a CSS selector for `$`!) |
| `DB` + `saveDB()` / `loadDB()` | single persistent state object (localStorage) |
| `S` | volatile session state (role, userPos, planned ride…) |
| `UI` | show/hide screens, sheets, dialogs, toasts; `UI.drawer(bool)` |
| `DIALOGS.generic(title, html)` | quick modal |
| `SND.tick()`, `esc()` | sound + HTML-escape helpers |
| `DASH` / `DRAWER` / `ASSIST` / `Boot` | dashboard, side nav, assistant bar, boot chain |
| `HUB3` / `HUB4` / `HUB5` | wiring layers — each wraps DASH.tiles, DRAWER.render, ASSIST.send, Boot.init |
| `BRAIN` (p60) | offline scripted AI — wraps `AURA.think`; intents + multi-turn ctx + wake mode |
| `SH` (p63) | **Command Hub** — `SH.open('palette'|'ws'|'tl')`, `SH.actions()` shared action registry, `SH.data()` = DB.hub {ws, recent, fav, evt} |
| `NAVFIX` (p61) | grip drag-to-close, home pill, Android back chain — wraps UI.openSheet/show/dialog + module opens |

## How to add a module (the p54–p59 pattern)
1. Create `app/parts/pNN_name.html` with `const NAME={init(){},open(){},close(){}}`, a full-screen sheet `z-index:220`, class `on` toggling.
2. Register in `scripts/build_app.py` `order` list (append before the hub that wires it).
3. Add tiles/rows/intents in the latest hub part (now `p63_superhub.html` for the SH tile;
   for plain tiles follow `p59_hub5.html`'s `dash()/drawer()/assist()` wraps). Also add your
   module id to the `SYN` map in `SH.actions()` so it is searchable with synonyms.
4. Wrap `Boot.init` ONLY in the hub part: `const _prev=Boot.init; Boot.init=async function(){loadDB(); NAME.init(); await _prev(); HUBN.init();}`.
5. Bump `app/android/AndroidManifest.xml` versionCode/versionName, update drawer About string in the hub's `versionStrings()`.
6. Extend the newest test suite (`test_v45.sh`), run: `python3 scripts/build_app.py && node syntax-check && bash scripts/test_v45.sh` and the older suites (no regressions allowed).
7. Update `docs/FEATURES.md` (this is the rule the user set: every new feature MUST be added to the READMEs), `AI_README.md` state block, `PROJECT_STATUS.md`.

## z-index ladder
sheets 220 · AURA settings 230 · avatar 240 / chat 245 · FX FAB 239 · FX canvas 400 · dialogs 300+ (under FX, decorative) · torch 600

## Gemini API (used by AURA p54 + AI Studio p46)
`POST https://generativelanguage.googleapis.com/v1beta/models/<model>:generateContent?key=<KEY>`
body `{systemInstruction:{parts:[{text}]}, contents:[{role,parts:[{text}|{inline_data:{mime_type,data}}]}]}` —
reply `j.candidates[0].content.parts[0].text`. Models: gemini-2.0-flash (default), 2.0-flash-lite, 1.5-flash.
Key stored in `DB.aura.key` (AURA settings sheet) or `DB.apiKeys.gemini` (AI Studio). Never hardcode keys.

## Gotchas learned the hard way
- Rider home screen id is `scr-search` (no `scr-rider`); `fmt()` already prefixes "Rs."
- `DB.wallet` is a NUMBER (not object); tx entries `{id,t,a,d,ic}`
- Single-quote bash evals so `$$` isn't shell-expanded
- Keep new code as wraps/injections (HUB pattern), never rewrite old module internals
- qrcode.min.js must be qrcode-generator@1.4.4 (`createSvgTag` API) — npm `qrcode` 404s
- Never add "demo/simulation" wording to user-visible text (de-demo is a hard direction)
- AURA/FX init before `await _prev()` (they need loadDB + their own DOM); hub wiring after
- Module object names (for BRAIN intents / AURA.cmd): FOOD (not "Commerce"), BROWSER, CONNECT,
  CITYLIFE, TOOLS, FUN, DATE, KTM_LIVE, SOCIAL, AISTUDIO, SAGEX, ARCADE, APPS, DISCOVER, LIVE**MAP**
  (not "LIVE"), Rider (ride booking: `Rider.pickResult(point)` then `Rider.order()`)
- NEVER write nested quantifier regexes like `(.+){0,26}` — catastrophic backtracking froze the
  page (use `.{0,26}`); never `setInterval(fn,0)` (floods the event loop)
- `CITY.weather` is a METHOD until the first fetch succeeds, then it becomes the DATA object —
  always `typeof CITY.weather!=='function'`-guard reads (citylife card now does this)
- curly quotes ‘’ inside JS string DELIMITERS = SyntaxError in browser (node check may pass;
  the browser boot is the real gate — always open the page after building)
