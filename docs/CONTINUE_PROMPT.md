# CONTINUE PROMPT — copy everything below this line into a NEW chat

---

Clone my Zride app and continue developing it.

**1. Get the code** (replace `YOUR_PAT` with your GitHub personal access token; if the repo is already public you can drop the token part):
```
cd /home/z/my-project && rm -rf app scripts tools docs *.md && \
git clone https://YOUR_PAT@github.com/xhetriroman4-svg/zride.git . && git log --oneline -3
```
If the clone says the directory isn't empty, run `git clone https://github.com/xhetriroman4-svg/zride.git /tmp/zride && cp -r /tmp/zride/. .` instead. Everything lives in `app/parts/` (59 part files) — one `python3 scripts/build_app.py` rebuilds the single-file `app/index.html`.

**2. Know the project instantly** — read these three files first, in this order:
1. `docs/FEATURES.md` — every feature ever built, part by part (59 parts → one app)
2. `docs/CODE_MAP.md` — where every piece of code lives + how to add a module correctly
3. `PROJECT_STATUS.md` — current state (v4.2.0, versionCode 12) + what's pending

It's "Zride" — a Kathmandu super-app (rides, food, jobs, dating, live city map, social, AI studio, games, tools) built as a parts-pipeline into ONE offline-first self-contained index.html, wrapped in an Android WebView APK. Core stack: pure JS modules (`const MOD={init,open}`), Leaflet/OSM maps, MQTT/PeerJS realtime, no paid APIs.

**3. Verify the checkpoint before touching anything** (should print all-OK):
```
cd /home/z/my-project && python3 scripts/build_app.py    # → "OK index.html …, all 125 key ids present"
node -e "const s=[...fs=require('fs').readFileSync('app/index.html','utf8').matchAll(/<script>([\s\S]*?)<\/script>/g)];let b=0;s.forEach(x=>{try{new Function(x[1])}catch(e){b++}});console.log(b?'BAD':'all '+s.length+' scripts parse OK')"
bash scripts/test_v42.sh   # 33 checks; then bash scripts/test_v4.sh (44) and scripts/test_v35.sh (31)
```

**4. Rules while developing**
- Edit part files only (`app/parts/pNN_*.html`), never the built `app/index.html`; rebuild with `scripts/build_app.py`.
- Follow the hub pattern: newest wiring lives in `p59_hub5.html` (DASH.tiles / DRAWER.render / ASSIST.send / Boot.init wraps) — see `docs/CODE_MAP.md` for the exact recipe.
- Every new feature MUST be added to `docs/FEATURES.md` + `AI_README.md` state block + `PROJECT_STATUS.md`, bump `versionCode` in `app/android/AndroidManifest.xml`, extend the newest test suite, and keep ALL suites green with zero console errors.
- AURA (p54) is the in-app AI: Gemini BYO key (settings sheet), voice, camera/screen vision, stuck detection, and a command protocol that can drive the whole app — route any new "AI controls the app" work through `AURA.cmd()`.
- Never add demo/simulation wording to user-visible text; keep everything offline-capable.

**5. Pending roadmap** (from `PROJECT_STATUS.md` §4): real Kathmandu POI scraping (OSM shops/jobs per location with call/WhatsApp links), a "brain" upgrade for AURA (deeper auto-control), then your next idea.

After finishing any work: commit (`git add -A && git commit -m "Zride v… — …"`) and push to `origin main`.

---

## How to use this prompt
1. In a fresh chat, paste the whole block above (from "Clone my Zride app…").
2. Replace `YOUR_PAT` — create one at github.com → Settings → Developer settings → Personal access tokens (repo scope). Optional: ask the chat session to push after each milestone, which keeps GitHub authoritative.
3. What the receiving session will do: clone → read the three docs → run the 60-second verify → continue exactly from the checkpoint with full knowledge of conventions and history.
