# PROJECT STATUS — Zride v4.4.0 (3D icon edition)

> Written 2026-12-26. §1 records how this tree was originally recovered after the sandbox
> recycle; §2–§3 were extended the same day with v4.2 (p54–p59) and v4.3 (p60–p61). Read
> `AI_README.md` first for architecture and conventions (parts pipeline, module pattern,
> DB/UI/S/HUB idioms), then `docs/FEATURES.md` + `docs/CODE_MAP.md`.

## 1. How this tree was produced (recovery pipeline)

The original sandbox was recycled, so this session rebuilt the source from two sources:

1. **GitHub base** — `github.com/xhetriroman4-svg/zride` (HEAD `f671eef`) provides `p01–p23`
   (v1.5.0 parts), `app/vendor/leaflet.*`, `app/android/*`, `scripts/build_apk.sh`,
   `scripts/setup_sdk.sh`, `scripts/zride.keystore`, `tools/ecj.jar`.
2. **Shared-chat replay** — the second shared chat (`https://chat.z.ai/s/4bf687fb-…`) itself
   performed a full restore of the v3.5 state in its first assistant message (it rewrote
   `p24–p41` + `build_app.py` + `dedemo_sweep.py` from the older share, re-downloaded vendor
   libs). This session replayed ALL 602 tool calls of that chat in execution order:
   63 Writes, 57 Edits, 38 MultiEdits, and every file-modifying bash patch (python-heredoc
   patches, `sed -i`s, `dedemo_sweep.py`). Every patch that printed an assert/result in the
   original was confirmed to produce the identical output here.
   Raw message dumps: `recovered/share_c8f05b62_messages.json`,
   `recovered/share_4bf687fb_messages.json`; readable transcripts: `docs/transcript_chat*.txt`.

Vendor libs (byte sizes match the original run exactly):
`mqtt.min.js` 329535 (jsdelivr mqtt@5.10.1), `peerjs.min.js` 92865 (unpkg peerjs@1.5.4),
`qrcode.min.js` 56694 (**qrcode-generator@1.4.4** — the `qrcode@1.5.3` URL 404s, the original
fell back to this), `jsQR.js` 256885 (jsdelivr jsqr@1.4.0), `leaflet.*` from the repo.

## 2. Current state (what is in this tree)

**Zride v4.4.0 "3D icon edition" — versionCode 14, versionName 4.4.0, all 62 parts present:**

v4.4 changes: 3D icons on every dashboard tile & quick chip (p62 `ICONS3D`); AURA chat panel
rebuilt (minimize / clear / close buttons, always-fully-visible clamp, scrollable messages);
Messages can be deleted individually or all at once; responsive sweep verified at 320/360/390;
weather self-overwrite + LatLng guards fixed. Test suites: v44 + v43 + v4 + v35 all green.

| Layer | Parts | Content |
| --- | --- | --- |
| v1.5 core | p01–p23 | rider/driver/worker flows, jobs, commerce, services, explore, haggle pool, bus, tours, perks, trust, airport, rentals, fuel, voice booking |
| v2–v3.5 | p24–p41 | live city map (236 actors), city life, connect (MQTT/peerjs video), fun, browser, feed, bazaar, community, khata, health, tools/QR, stay, academy, sports, market, vault, gov |
| v4.0 | p42–p48 | NPC engine (12 personas, no API), Date swipe, Kathmandu Live group chat (20 AI locals), Social suite, AI Studio (4 generators + BYO-API + plans), SageX scroll site, hub4 |
| v4.0.1 | p49 | beauty pass (tinted tiles, glass sheets, gradient CTAs/bubbles, dark-neon AI Studio) |
| v4.1 | p50–p53 | role select at onboarding (rider/driver/worker/business/responder), responder MDT console, BIZ role entry, wiring (build order, DB defaults, emergency tile grant) |
| **v4.3 (new)** | p60–p61 | **BRAIN** offline scripted AI (40 Nepali/English intents, multi-turn ride/food booking, wake mode, Gemini 2.5 fallback), **NavFix** (grip drag-to-close, home-sheet map reveal + pill, Android back chain) |
| v4.2 | p54–p59 | **AURA** Gemini AI guide (voice, vision, stuck detection, app control, offline fallback), **FX** effects engine (snow/rain/fire/lightning/magic, 3D tilt, tap bursts), **Arcade** (6 new games + score board), **Apps** (notes/calc/pomodoro/memos/torch/converter), **Discover** (Apple-style 3D scroll showcase), hub5 wiring (39 tiles) |

Key v4.1 fixes carried over: module z-index 220, `pointer-events:none` on closed sheets,
`CHAT.inbox()` → `scr-msgs`, `Boot.switchRole` persisting `DB.role`, `WORKER.leave()`,
`p51` spawn scope, `p47` rAF restart + `overflow:clip`. New design refs:
`app/design/ref_{home,aura,fx,discover}42.png`.

## 3. Verification performed (all green)

- `python3 scripts/build_app.py` → **OK, all 125 key ids present** (app/index.html ≈ 1.8 MB)
- `node` syntax pass → **65/65 script blocks parse** + browser boot check (the browser is the
  real gate: node passed a curly-quote SyntaxError the browser rejected)
- `bash scripts/test_v43.sh` → **39/39** (Nepali ride conversation → real booking, food → cart,
  balance/top-up, BS date, live weather reply, FX/theme/music/persona by voice, wake gate +
  toggle, grip close → pill → reopen, Android back closes module then returns home, 6 screens'
  back buttons, all scrollables, v4.2 regression)
- Bugs found & fixed this release: catastrophic-backtracking regex in ride intent (page
  freeze), `setInterval(…,0)` landmine in city chat, `CITY.wx/loadWeather` mismatch in
  citylife weather card, `Commerce`→`FOOD` object name, ride ctx intent-id mismatch,
  `pick()` on non-array say strings
- `bash scripts/test_v42.sh` → **33/33** (avatar, chat, settings + key save, offline brain, app
  control via commands — theme/wallet/fx/open, tracking log, all FX modes + burst, all 6 arcade
  boards, notes, calculator guard, pomodoro ring, converter, torch, discover sections/3D phone/
  scroll/close, drawer rows, version string, v4 regression)
- `bash scripts/test_v4.sh` → **44/44** (NPC, dating, KTM live, social, AI studio, SageX, roles,
  responder cycle, role switching)
- `bash scripts/test_v35.sh` → **31/31** (citylife, connect, fun, browser, bazaar, khata, health,
  tools, stay, academy, sports, market, vault, gov, mqtt)
- Fresh onboarding: auth → OTP (9801234567 / 1234) → role cards → rider lands with **39 tiles**,
  AURA avatar live, **zero console errors**

Note: the `Invalid LatLng (undefined, undefined)` entry that appears in v4/v3.5 suite output is
the same transient the original sessions observed (responder accept→fly before GPS fix); it does
not occur in a fresh session.

## 4. Pending work — the roadmap

The AI agent "brain" is now built twice over: AURA p54 (Gemini voice/vision/app-control) and
BRAIN p60 (offline scripted Nepali intents + wake mode, v4.3). Still open from the earlier
request:

> Real Kathmandu map data: scrape OSM (Overpass — endpoints already vendored) for real shops,
> jobs, photos and links at every Kathmandu location (Baneshwor, Gausala, Chabel, Baudha…);
> show them on the map with job/shop icon, title, details, contacts, call & WhatsApp buttons.

Suggested build order (see `docs/CODE_MAP.md` for the add-a-module recipe):
1. **p62 — KTM POI dataset**: pre-baked OSM scrape (`scripts/scrape_ktm_pois.py` → bundled data
   module, no runtime scraping) with real shops/jobs per location, rendered as markers/cards
   with `tel:` and `https://wa.me/977…` actions.
2. **p63 — BRAIN deepening**: more intent verbs (edit listings, post jobs, schedule rides,
   khata entries, bus tickets), plus proactive role coaching.
3. Keep all suites green, bump versionCode, update `docs/FEATURES.md` + `AI_README.md` + this file
   after every change (this is a standing rule).

Other ideas floated but not built: real per-role login backend, driver payout wallet, business
order notifications (Supabase was deferred by design), AURA proactive role coaching.

## 5. Known gaps in this restoration

- `app/index.html` was rebuilt from parts — byte count ≈ 1.69 MB vs 1.66 MB recorded in the
  final original build (~1.7% delta, all patch outputs and test results identical; treat as
  cosmetic).
- The 5 AI-generated design reference PNGs (`design_ref_*.png`) are not recoverable from the
  share (images were never part of the text). The beauty pass they informed (p49) is fully
  present; regenerate refs if wanted.
- `app/build/Zride.apk` must be rebuilt via `scripts/setup_sdk.sh` + `scripts/build_apk.sh`
  (signed with `scripts/zride.keystore`); the original APK binary is gone with the old sandbox.
- GitHub remote is NOT set up in this sandbox. The previous chats never pushed (the user
  wanted to check first). To push: create a PAT and add the remote, or keep committing locally.

## 6. v4.5.0 — Command Hub edition (this session, 2026-12-27)

Verified the checkpoint first (build OK, 129 ids, all suites green on the incoming tree),
then ran a full 39-tile screenshot audit (before/after sweeps + contact sheets in
`shots_before/` / `shots_after/`, not committed) which surfaced the global mascot/toast/FX
overlap issues, the Community template leak, the Arcade "undefined" chip and the stale
v1.5.0 labels — all fixed. New: **p63_superhub.html** (Command Hub: palette, workspaces,
timeline) + global UX sweep + Browser start page + richer empty states + skeleton loaders +
portable build/test scripts + `test_v45.sh` (18 checks). Known v4.4 regression found and
fixed: emergency tile grant on role switch. Docs added: FEATURE_MATRIX, SUPER_APP_PLAN,
FEATURE_RESEARCH, INNOVATION_LAB, LOCAL_DATA_ARCHITECTURE, BACKEND_INTEGRATION_PLAN,
AI_TOOL_REGISTRY, WORKFLOW_ENGINE, IMPLEMENTATION_STATUS (+ FEATURES/AI_README/README/
CONTINUE_PROMPT updated). Limitation: AI reference-image generation (ref_v45_*.png) hit
API rate limits all session; APK rebuild needs the Android SDK (manifest prepared at 15/4.5.0).

## 7. v4.5.1 — publish checkpoint (2026-12-27, later session)

Restored the Android SDK (`scripts/setup_sdk.sh`, ~458 MB, lives outside the repo), rebuilt
and re-signed `Zride.apk` — **versionCode 15 / versionName 4.5.0**, apksigner-verified — and
refreshed `download/`: new APK, `Zride-v4.5-source.zip` (replaces the v4.4 zip), rebuilt
single-file `index.html`. Made `scripts/build_apk.sh` repo-relative so it works from any
clone location (set `ANDROID_SDK_HOME` or default to /home/z/my-project/android-sdk).
Browser boot check on the rebuilt bundle: Leaflet map + auth screen render, zero console
errors. Everything pushed to `origin/main` on GitHub (normal fast-forward, no force). The
GitHub token is NOT stored in this public repo — the user supplies it in the chat prompt;
`docs/CONTINUE_PROMPT.md` updated to the v4.5.0 checkpoint with that rule.

## 8. v4.6.0 — Account Galaxy edition (this session, 2026-12-27)

The user's requests: (1) first-run must SHOW registration (phone was reported hidden) and
stop jumping straight to the icon homepage; (2) a proper account-choosing flow (number →
account type), each account showing only its own features, with a Master account that sees
everything; (3) Customer accounts should land on the SageX website (with an explainer) before
the icon home; (4) new never-seen systems; (5) a more beautiful, colorful app.

Delivered: **p64_onboard.html** — welcome carousel (aurora backdrop), always-visible phone
step (+977, honest demo OTP label), Account Galaxy (8 account types with ℹ️ detail panels),
`GALAXY.SCOPES` role→tile whitelists (Customer 35 / Entertainment 17 / AI Tools 10 / Driver
12 / Worker 16 / Responder 11 / Master all 42 + 👑 crown chip), customer first-run → SageX
tour + 🏠 Go-to-Home pill, rebuilt `Boot.switchRole` for all 8 roles. **p65_infinity.html**
— Infinity Lab: Future Branch Explorer (winner scoring, "turn into plan" → real workspace),
Opportunity Radar (reason+score+dismiss), Cross-Module Scenario Lab (6 live sliders →
margin/profit/break-even/rider/customer, presets), Context Capsules (copy/download),
Experiment Notebook (verdicts), Knowledge Constellation (SVG, manual links).
7 suites green (new `test_v46.sh` 15 sections + all six legacy suites); `test_v4.sh` #2/#44
updated for scoping (documented in-file); `test_v35.sh` made self-contained (had no
server/open preamble — was silently depending on a previous suite's browser session).
versionCode 16 / versionName 4.6.0. APK rebuilt + signed. Fresh repo cleanup: `recovered/`
raw chat dumps removed (transcripts kept in `docs/`), tool-results removed.

Note on "did we build everything from the INFINITY SUPER APP spec?": the spec's Phase A/B
foundation (palette, workspaces, timeline, dashboards), role system + scoped dashboards,
and the experimental core (branches/radar/scenario/capsules/constellation/experiments) are
now real. Still open from the spec: design canvas, document/presentation studio, video
planner, community knowledge pages, creator studio, learning simulations, dream journal,
worldbuilding, personal digital twin, shared semantic action language (partial: BRAIN verbs
+ palette reuse one registry), backend adapters beyond docs. See docs/SUPER_APP_PLAN.md.
