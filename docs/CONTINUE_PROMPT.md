# CONTINUE PROMPT — copy everything below the line into a NEW chat

---

Continue developing my Zride app — the repo is on GitHub at
**github.com/xhetriroman4-svg/zride** (public, so cloning needs no token).

**1. Get the code:**
```
cd /home/z/my-project && rm -rf app scripts tools docs *.md .env && \
git clone https://github.com/xhetriroman4-svg/zride.git . && git log --oneline -3
```
(If the clone complains the directory isn't empty: `git clone https://github.com/xhetriroman4-svg/zride.git /tmp/zride && cp -r /tmp/zride/. .`)
Everything lives in `app/parts/` (65 part files). One `python3 scripts/build_app.py` rebuilds the
single-file `app/index.html` (~1.9 MB, all 138 key ids).

**2. Know the project instantly — read these three, in order:**
1. `AI_README.md` — full handoff: vision, conventions, every version's feature list, gotchas
2. `docs/FEATURES.md` — every feature ever built, part by part (61 parts)
3. `docs/CODE_MAP.md` — where every piece of code lives + the add-a-module recipe + the
   gotchas list (module object names, CITY.weather shadowing, regex rules, curly-quote trap)

It's "Zride" — a Kathmandu super-app (rides, food, jobs, dating, live city map, social, AI
studio, games, tools, offline AI brain) built as a parts pipeline into ONE self-contained
index.html, wrapped in an Android WebView APK. Pure JS modules (`const MOD={init,open,close}`),
Leaflet/OSM, MQTT/PeerJS, zero paid APIs. Current state: **v4.7.0 (versionCode 17)** — Soul Engine v2 (28 personas, name capture, Nepali+Devanagari QCurrent state: **v4.6.0 (versionCode 16)** — Account Galaxy (8 account types, role-scoped dashboards, Master) in p64 + Infinity Lab in p65; Command Hub in p63.A), KTM Live v2 (mood radar, bot chains), Soul Calls (voice/video/screen-share), Soul Systems (Life XP, Soul Threads, Twin AI), version-stamped onboarding (APK bug fix); Account Galaxy in p64 + Infinity Lab in p65; Command Hub in p63.

**3. Verify the checkpoint before touching anything:**
```
cd /home/z/my-project && python3 scripts/build_app.py     # → "OK index.html …, all 138 key ids present"
bash scripts/test_v46.sh 2>&1 | grep -E '^==|✗|SUITE'      # → 15 sections: onboarding walk + scopes + Infinity Lab
# then test_v45.sh (18), test_v44.sh, test_v43.sh (39), test_v4.sh (44), test_v42.sh (33), test_v35.sh (31) — all must stay green
```

**4. The AI brain (read this before any AI-related work)**
- `BRAIN` (p60) is the offline scripted AI: 40 Nepali/English intents + multi-turn slot filling,
  wired into `AURA.think()` — scripted answers always run FIRST (offline, instant); only
  unmatched inputs go to Gemini (default **gemini-2.5-flash**, key in AURA ⚙️ settings).
- It can drive the whole app: ride booking end-to-end (`Rider.pickResult` + `Rider.order()`),
  food cart (`CART.add` + `FOOD.openRest`), wallet, FX, theme, navigation, persona chat.
- Always-listening wake mode: AURA settings → 🎧 toggle (`BRAIN.wakeToggle`).
- To add AI control over a NEW feature: add an intent to `BRAIN.intents()` (regex + say + run)
  — see existing entries for the pattern; keep regexes linear (NO `(.+){0,26}`).

**5. Rules while developing**
- Edit part files only, never the built index.html; rebuild with `scripts/build_app.py`.
- Follow the hub pattern; the newest wiring hub is `p59_hub5.html` (`docs/CODE_MAP.md` recipe).
- After building, ALWAYS open the page in a browser and check console errors — node's syntax
  check is not sufficient (it passed a curly-quote error the browser rejected).
- Every new feature MUST be added to `docs/FEATURES.md` + `AI_README.md` + `PROJECT_STATUS.md`,
  bump `versionCode` in `app/android/AndroidManifest.xml`, extend the newest test suite, and
  keep ALL suites green with zero console errors (standing user rule).
- Never add demo/simulation wording to user-visible text; keep everything offline-capable.

**6. Publishing to GitHub** — I will paste my personal access token (fine-grained PAT,
owner `xhetriroman4-svg`) in the chat prompt. Use it ONLY for clone/push/API calls; the repo
is PUBLIC, so NEVER write the token into any file that gets committed. Push with:
`git push https://<TOKEN>@github.com/xhetriroman4-svg/zride.git main`
(If you need to rewrite history, ask me first — no silent force-pushes.)

**7. Pending roadmap** (`PROJECT_STATUS.md` §4): real Kathmandu POI data on the map (OSM
scrape: shops/jobs with call & WhatsApp buttons) → more BRAIN command verbs (edit listings,
post jobs, khata entries, schedule rides) → AURA proactive role coaching.

---

## How to use this prompt
Paste the block above into a fresh chat (add your GitHub token to it — see point 6). It
clones the public repo, reads the docs, runs the 60-second verify, and continues exactly
from the v4.7.0 checkpoint.
