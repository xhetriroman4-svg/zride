# AI_README — Zride: Kathmandu Super App (complete handoff for any AI session)

> **Read this file first.** It contains everything about this project: vision, architecture, every
> feature built, how it's made, how to build/test it, conventions you MUST follow, and the full
> roadmap of what is left. After reading it you should be able to continue development from the
> exact checkpoint this document describes. **Companion docs (read after this):** `docs/FEATURES.md`
> (every feature by part), `docs/CODE_MAP.md` (file map + add-a-module recipe),
> `docs/CONTINUE_PROMPT.md` (the copy-paste prompt for a brand-new chat).

## v4.7.0 — Soul Engine edition (2026-12-27)
**User-visible:** (1) **APK onboarding bug fixed** — the installed app used to skip the
register/login/account flow and open the icon homepage directly because an upgrading
device's old WebView localStorage still had `onboarded:true`. Onboarding is now
**version-stamped** (`CFG.ONB_VER`, `DB.onbVer`): any install whose stamp differs from the
build meets the full welcome→phone→galaxy flow exactly once; returning users get a
"welcome back" chip with the number prefilled (2-tap login). Master welcome dialog shows
once ever. (2) **Chat composer fixed everywhere** — `.btn{width:100%}` was crushing the
message input to 0 px in DM chat / city feed / KTM Live; a global composer rule keeps the
send button compact and the input growing, with a violet focus glow. (3) **Soul Engine v2**
— 28 personas (14 girls / 14 boys), 51 intents, 250+ ready-made answers in English +
romanized Nepali + Devanagari; understands "hey m riman from nepal" (name capture →
persona intro arc that asks a follow-up like "khaana khayeu?"); "did u eat dinner?" gets a
real food answer; repeat-guard + per-burst reply diversity + affection arc.
(4) **KTM Live v2** — 16 topic threads, bot-to-bot reply chains, dedupe, "X +2 are
typing…", **Mood Radar** chip, breathing member count, auto-reactions.
(5) **Soul Calls** — voice call, video call and screen share with NPC chats (WebAudio
tones, waveform, subtitles, camera stage with filters + face-tracking box, fake shared
feed), 📞 button added next to 📹; real WebRTC (PeerJS) still used for human city users.
(6) **Soul Systems** — **Life XP** (actions → XP → 6 titles, level-up pop, home chip),
**Soul Threads** (matched NPCs text you first after a few minutes), **Twin AI** (✨ 3
tappable smart-reply suggestions above the composer), **magical intro splash** (aurora,
orbit sparks, shimmer wordmark, skyline).
**Parts:** 67 (`p66_calls.html`, `p67_soul.html`). versionCode 17, versionName 4.7.0.
Build checks now 143 ids (+`npcCall`,`ncEnd`,`ncMute`,`ncShareBtn`,`authWelcomeBack`).
Test suite: `test_v47.sh` (12 sections) — ALL suites green (v47 + v46 + v45 + v44 + v43 +
v4 + v42 + v35), zero console errors.

## v4.6.0 — Account Galaxy edition (2026-12-27)
**User-visible:** the first-run experience is rebuilt as a full onboarding OS:
**welcome carousel** (3 animated slides on an aurora backdrop, skip/continue) → **phone
registration** (+977 chip, big always-visible field, honest "demo build — code 1234" label)
→ **Account Galaxy** — 8 account types as animated cards with ℹ️ detail panels (what each
unlocks): **Customer** (internal id `rider`, relabelled), Driver, Worker, Business,
Emergency unit, **Entertainment** (new), **AI Tools** (new), **Master** (new).
**Role-scoped dashboards:** every role sees ONLY its own tiles via the `GALAXY.SCOPES`
whitelist (Customer 35, Entertainment 17, AI 10, Driver 12, Worker 16, Responder 11;
Master = all 42 + crown chip 👑 on the home sheet). **Customer first-run:** after account
creation the app opens the **SageX website with a welcome tour** (what the site is for) and
a floating "🏠 Go to Home" pill — the icon homepage comes after the site visit, per spec.
**Infinity Lab** (🧪 tile + drawer row, screen `scr-infinity`, 6 tabs): Future **Branch
Explorer** (weighted decision branches, winner banner, "turn into plan" → creates a real
Command Hub workspace), **Opportunity Radar** (scans jobs/skills/places/wallet, reason +
score + dismiss), **Cross-Module Scenario Lab** (6 live sliders → margin / monthly profit /
break-even / rider earnings / customer spend, save + presets), **Context Capsules**
(goal + notes + tasks + budget → copy-as-text / download .json), **Experiment Notebook**
(hypothesis → result → verdict), **Knowledge Constellation** (SVG graph of your
goals/decisions/notes/places — manual links only, honestly labelled). BRAIN verbs:
"account type", "infinity/branch/radar/scenario". Esc closes the lab; NAVFIX registered.
**Parts (at v4.6):** 65 (`p64_onboard.html`, `p65_infinity.html`). versionCode 16, versionName 4.6.0.
New ids in build checks: `authStep0`, `authRoles`, `galaxyDetail`, `scr-infinity`,
`infTabs`, `infBody`, `infCount`, `wNext`, `wSkip`.
Test suite: `test_v46.sh` (15 sections incl. full fresh-onboarding walk) — ALL suites
green (v46 + v45 + v44 + v43 + v4 + v42 + v35), zero console errors.

## v4.5.0 — Command Hub edition (2026-12-27)
**User-visible:** ⚡ **Command Hub** (new tile 0 + drawer row + home search bar + Ctrl/Cmd+K):
universal palette — fuzzy search with typo tolerance + roman-Nepali synonyms across every
module, restaurants, shops, saved places, jobs and workspaces (favorites ★, recents,
↑↓/↵/esc keyboard); **Workspaces** — typed plan items (task/note/link/product/budget/place),
progress, budget total, JSON export, 4 Nepal-context templates; **Timeline** — unified
history of rides/orders/bookings/jobs/money/bus/tours/palette-audit with day groups + 6
filters. **AURA mascot is now draggable with edge snap** (side persisted), collapses to a
44px badge whenever a screen/sheet/dialog/browser/hub is open, and greets only on home.
**FX defaults are theme-aware** (dark → season auto, light → off, reduced-motion → off).
Browser opens a start page (12 shortcut tiles + recents); Messages has an actionable empty
state; Health/Stay show shimmer skeletons while OSM search runs; toasts sit below the header.
**Bugs fixed:** Community `${''}` raw-text leak; Arcade momo HUD "undefined"; stale
"new in v1.5.0" labels; OTP footer copy; **emergency tile now granted on role switch**
(v4.4 regression — verified against a pristine checkout before fixing).
**Parts:** 63 (`p63_superhub.html`). versionCode 15, versionName 4.5.0.
New ids in build checks: `hubWrap`, `hubTabs`, `hubBody`, `hubSearch`.
Test suite: `test_v45.sh` (18 checks) — all suites green, zero console errors.

## v4.4.0 — 3D icon edition (2026-12-26)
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

## v4.3.0 — Aura brain edition (2026-12-26)

**The offline AI brain (p60) — works with NO API key, in Nepali and English:**
- **BRAIN** — scripted intelligence wrapped into AURA: 40 intents (rides, food, wallet, weather,
  BS date, time, FX, theme, music, personas, dating, jobs, help, SOS, small talk…), a romanized-
  Nepali normalizer ("gari dey/garideu/gara/garna" → one token), multi-turn slot filling — the
  exact flow the user asked for: "malai ride book gari dey" → "Kata jane?" → "thamel" → route +
  fare → "ha" → **Rider.order() actually books the trip**; "malai momo khana man chha" → dish
  question → cart filled at the real restaurant. Human-like randomized Nepali-English replies.
- **Always-listening wake mode** — mic stays on (opt-in, AURA settings 🎧 toggle): say
  "malai food book gari dey" from any screen and AURA hears, replies, and does it. Command-gated
  (ignores non-commands); auto-restarts recognition; survives reloads via cfg.
- **Hybrid**: scripted brain answers first (instant, offline); only unmatched inputs go to
  Gemini (now **gemini-2.5-flash** by default — old 1.5/2.0 models auto-upgrade; any model name
  typeable in settings). No key → human-like offline chitchat fallback.
- **NavFix (p61)** — every sheet's grip DRAGS DOWN to close (home sheet now swipeable to reveal
  the full map + tap-grip to close + "⌂ home" floating pill to reopen); **Android/system back is
  real app-back**: module → live map → drawer → sheet → screen → home (history-balanced pushes).
- Two long-hidden bugs fixed: catastrophic-backtracking regex (page freeze on longer inputs) and
  a `setInterval(…,0)` landmine in city chat (now RT connects in sandbox), plus the citylife
  weather card reading non-existent `CITY.wx`/`loadWeather` (now uses `CITY.weather` data).

**Verified:** `test_v43.sh` 39/39 (ride flow → real booking, food → real cart, wallet top-up,
BS date, live weather reply, FX/theme/music/persona by voice, wake gate, grip/pill, back chain,
6 screens' back buttons, scrollables) + `test_v4.sh` 44/44 + `test_v35.sh` 31/31 regressions,
65 script blocks parse, zero console errors on fresh boot.

## v4.2.0 — Aura edition (2026-12-26)

**New modules (6 parts, p54–p59):**
- **AURA (p54)** — the app's living AI brain: Gemini chat (user's own free key; settings sheet with
  key/model/voice/eyes/effects toggles — ⚙️ in chat or long-press the avatar), speaks answers,
  listens (speech recognition), SEES via camera or screen-share (frame → Gemini vision), watches
  screens & clicks to know what you're doing, senses stuck users (45 s idle or errors → proactive
  popup + speech), and can DRIVE the whole app via a command protocol (open module / back / drawer /
  theme / wallet top-up / fx mode). Full offline rule-based guide with no key. 3D anime avatar
  (blink, talk, glow ring, aura bob, alert states).
- **FX (p55)** — ambient effects on one canvas: snow, rain, fire embers, lightning (bolt + flash +
  vibrate), magic sparkles; auto-season mode (winter snow, monsoon rain, Tihar embers); 3D
  press-tilt on every tile; tap sparkle bursts; round FAB switcher.
- **Arcade (p56)** — 6 NEW games: Whack-a-Momo, KTM Runner, Pong vs AI, Space Defense, Mini-Mines
  (long-press flags), Word KTM — shared high-score board (DB.arcade).
- **Apps (p57)** — Notes (search/pin), Calculator (expression-guarded), Pomodoro ring, Voice memos
  (MediaRecorder, offline), Torch (+strobe), Converter (incl. tola/ana).
- **Discover (p58)** — Apple-style scroll showcase: scroll-driven 3D phone, parallax orbs, sticky
  horizontal 3D card strip, IO reveals, count-up stats, SVG stroke draw, starfield canvas.
- **HUB5 (p59)** — wires AURA/Discover/Arcade/Apps tiles (dashboard = 39 tiles), drawer rows,
  assistant intents, version strings.

**Design refs:** `app/design/ref_{home,aura,fx,discover}42.png` (+copies in `download/`).
**APK:** versionCode 12, versionName 4.2.0, signed, verified.
**Tests:** `test_v42.sh` 33/33 green; `test_v4.sh` 44/44 + `test_v35.sh` 31/31 regressions clean;
63 script blocks parse; zero console errors on fresh boot.

## v4.0.0 — SageX edition (2026-12-26)

**New modules (7 parts, p42–p48):**
- **NPC Engine (p42)** — 12 hand-crafted Nepali personas (Aashika, Bibek, Prerana, Roshan, Sabina, Nima, Gita, Anish, Maya, Deepak, Sunita, Kiran) with ages/jobs/areas/backstories, 40+ intent classifier, memory (name capture, likes, affection, topics), anti-abuse & jailbreak-safe replies, human typing simulation (read time + per-char typing, multi-bubble). Zero API.
- **Date (p43)** — swipe-card dating with drag gestures, match dialog, persona-deck filter; matches hand off to Messenger with NPC-engine chat.
- **Kathmandu Live (p44)** — public group chat: 20 AI locals bantering about traffic/monsoon/momo/festivals/football; 1–3 reply to each human message with typing indicators; mention routing; emoji reactions.
- **Social (p45)** — feed (posts, likes, comments with NPC repliers), reels grid, watch list, WebAudio music player with 6 synth tracks + visualizer.
- **AI Studio (p46)** — 4 working generators (procedural image art, template text, motif music into Music, animated video loops), gallery, BYO-API keys (OpenAI-compatible, Gemini, Groq, Pollinations, Stability, custom endpoint), Sage+ / Sage+ Pro plan tiers.
- **SageX (p47)** — Apple-style scroll website inside the app: reveal-on-scroll, sticky horizontal product strip driven by scroll progress, count-up numbers, parallax feature art, SVG stroke draw, marquee; fully responsive (375px verified no horizontal scroll).
- **HUB4 (p48)** — wires all of the above into dash tiles, drawer, assistant intents, version strings.

**APK:** versionCode 11, versionName 4.0.0, signed, verified.
**Tests:** scripts/test_v4.sh — 36 checks, zero console errors; v3.5 suite regression clean.


## 0. NEW-CHAT QUICK START (read this, then continue)

**State at handoff**: v4.4.0 (versionCode 14) — everything up to v4.3 (see below) PLUS the 3D
icon edition, the AURA chat-box rebuild, chat management and the responsive sweep.
brain edition (p60–p61): the offline scripted BRAIN (40 Nepali/English intents, multi-turn ride &
food booking flows that drive the real app), always-listening wake mode, Gemini default upgraded
to gemini-2.5-flash (any model name typeable), and NavFix (grip drag-to-close + home sheet swipe
reveals the map + "⌂ home" pill + full Android back chain). All 65 script blocks parse;
`test_v43.sh` (39) + `test_v4.sh` (44) + `test_v35.sh` (31) green, zero console errors on fresh
boot, dashboard = 39 tiles. The repo is pushed to GitHub (`xhetriroman4-svg/zride`, main) —
`docs/CONTINUE_PROMPT.md` is the copy-paste prompt to continue from it in a new chat. See
`PROJECT_STATUS.md` §4 for the pending roadmap.

**Verify in 60 seconds** (do this before touching anything):
```bash
cd /home/z/my-project && python3 scripts/build_app.py   # → "OK index.html ~1.8 MB, all 125 key ids present"
bash scripts/test_v43.sh 2>&1 | grep -E '^==|✗|SUITE'   # → all 39 checks, no ✗
android-sdk/build-tools/34.0.0/aapt2 dump badging app/build/Zride.apk | grep ^package  # → versionCode='14' versionName='4.4.0'
```
If all pass, the checkpoint is intact — build on it. If not, re-run `bash scripts/build_apk.sh`.

**Where things live**: source of truth = `app/parts/p01…p23.html` (merged by `scripts/build_app.py`
into `app/index.html`); APK via `scripts/build_apk.sh` → `download/Zride.apk`; user deliverables
always under `/home/z/my-project/download/` (refresh the zip after each release with
`git archive --prefix=Zride-app/ -o download/Zride-full-project.zip HEAD` — the zip IS the
project export; there is no separate mirror directory). **Untracked (git-ignored)**: `download/`,
`upload/`, `app/android/assets/index.html` — build outputs & local deliverables only; a fresh
clone rebuilds them via the scripts above.

**Next priorities (Phase 2, in order)**: 1) **Corporate accounts** (company profile, employee
rides billed monthly, admin view — highest user value); 2) family accounts (book for a child +
live-watch); 3) rental handover photos & damage flow; 4) Nepali-language voice commands; 5)
scheduled airport pickups with queue priority. Feature banks in §5 roadmap item 14.

**MUST-READ gotchas before coding** (learned the hard way, all in the History bullets + §6
conventions): `$` = getElementById (NOT a CSS selector — use `$$('sel')[0]`); the rider home
screen id is `scr-search` (no `scr-rider`); `fmt()` already prefixes "Rs."; single-quote bash
evals so `$$` isn't shell-expanded; keep new code as runtime wraps/injections (p18–p23 pattern),
never rewrite old module internals; NEVER add "demo/simulation" wording to user-visible text —
the v3.5 direction removed it all (`scripts/dedemo_sweep.py` + AI-verify passes).

**Canonical GitHub repo**: https://github.com/xhetriroman4-svg/zride (branch `main`). ⚠ The
GitHub repo only holds the v1.5.0 checkpoint (p01–p23); everything after that (p24–p53 + all
fixes) lives in THIS workspace tree only. If this workspace is empty or recycled, the recovery
pipeline is documented in `PROJECT_STATUS.md` §1 (GitHub base + shared-chat replay — it has
already been executed once successfully). Push every finished checkpoint to `origin main` to
make GitHub authoritative.

---

## 1. What this project is

**Zride** is a mobile "super app" for **Kathmandu, Nepal** — a ride-hailing app (Yango/inDrive
inspired) upgraded into a location-based super app: rides, cycle-courier delivery, food ordering,
local shops, quick errands, an odd-jobs marketplace (post/accept/negotiate jobs with map pins),
professional services, a unified worker hub, gamification, a demo admin console, a business
dashboard and a game-style "Explore 3D" city map.

**Current version: v1.5.0 (versionCode 6) — delivered as `download/Zride.apk` (signed, verified).**

**v1.5.0 additions**: Airport Meet & Greet (simulated TIA arrivals board with real airlines +
live countdown, fixed flat TIA fare zones, 45 min free waiting — books through the NORMAL
Rider pipeline with a fixed fare), Rentals (hourly chauffeur packages with a TOURS-style live
runner + P2P owner marketplace with escrow deposits and self-onboarding), Fuel (valley price
cards, trip fuel-cost calculator, pump finder flying the map), Voice booking (Web Speech API
with typed fallback; parses airport/rentals/fuel intents and POI destinations), receipt
share (share/clipboard/execCommand fallback). Modules AIRPORT, RENTALS, SMART in parts
p21–p23, same wrap/injection pattern — zero edits to v1.4.0 module internals.

**v1.4.0 additions**: Women-First safety matching + SOS upgrade (tel: call chips, live trip-share),
batch errands (2–3 stops, nearest-first, weight→vehicle match), merchant self-onboarding,
SuperPoints redemption, festival engine (theme/quest/promo), categorized wallet ledger, unified
cross-role reputation (modules TRUST, VERSAT, GLUE in parts p18–p20 — built mostly as runtime
wraps/injections over existing screens, zero edits to v1.3.0 module internals).

### The hard architectural constraint (do not violate)
- This sandbox **cannot run servers, databases or full-stack frameworks**. There is NO backend.
- The entire app is **one self-contained `index.html`** (Leaflet + OSM tiles + all CSS/JS inline,
  ~540 KB) loaded by a hand-built **Android WebView APK** (`com.zride.app`).
- All "backend" behaviour (drivers, couriers, restaurants, workers, payments) is **simulated
  on-device** with `setTimeout`/`setInterval` and seeded demo data, and is **clearly labelled
  DEMO** in the UI. Never pretend a real payment/booking succeeded; never invent "real"
  businesses or workers without the DEMO label.
- If the user asks for a web page/dashboard, deliver a static single-file HTML — never a
  Next.js/full-stack project.

---

## 2. First actions for a new AI session

```bash
# 1) Rebuild the app bundle from parts (ALWAYS do this after editing anything in app/parts/):
python3 /home/z/my-project/scripts/build_app.py
#    → prints "OK index.html ~600 KB, all 87 key ids present" (fails if an id is missing)

# 2) Rebuild + sign the APK (takes ~1-2 min):
bash /home/z/my-project/scripts/build_apk.sh
#    → output: app/build/Zride.apk, copied to download/Zride.apk

# 3) Test in headless browser (no device needed):
agent-browser open "file:///home/z/my-project/app/index.html?v=N"   # change N to bust cache
agent-browser errors            # page errors (note: log ACCUMULATES across loads)
agent-browser eval "S.role"     # run JS in the page
agent-browser screenshot /tmp/render/x.png
```
- Keystore for signing: `scripts/zride.keystore` (passwords are inside `scripts/build_apk.sh`;
  **never print them**). Losing this keystore means users can't upgrade in place.
- Toolchain: `android-sdk/` (aapt2, ecj, d8, apksigner via `android-sdk/build-tools/34.0.0`)
  and `tools/ecj.jar`. Do **not** delete; not tracked in git (see `.gitignore`).
- `app/build/` is disposable build output (gitignored, regenerated by the build script).
- `upload/` holds the user's uploaded files — treat as input, never modify/delete.
- `.env` contains platform credentials — never print or move it.

---

## 3. File map

```
/home/z/my-project/
├── AI_README.md              ← this file (also copied into download/Zride-app/)
├── app/
│   ├── index.html            ← GENERATED single-file app (never edit directly)
│   ├── parts/                ← SOURCE OF TRUTH — edit these, then run build_app.py
│   │   ├── p01_head.html     (400 ln) <head>, all base CSS, {{LEAFLET_CSS}} placeholder
│   │   ├── p01b_css.html     extra CSS for super-app screens (dash grid, jobcards, 3D tilt,
│   │   │                                commerce, badges, admin, assistant)
│   │   ├── p02_body1.html    splash, map, topbar (menu/assistant ✨/wallet chip), auth screen
│   │   │                                (phone → OTP → role: Ride/Drive/Work), rider home sheet
│   │   │                                (area chip, dash grid, where-to, quick row), search screen,
│   │   │                                plan sheet (route bar, class row, #icRoutes chips, delivery
│   │   │                                fields, pay/promo rows), wait/trip/rate/receipt sheets
│   │   ├── p03_body2.html    driver sheets (dhome/dorder/dtrip), drawer, wallet/history/promos/
│   │   │                                safety/settings/profile/saved/sched/about/dearn/dprof
│   │   │                                screens + dialogs (pay, chat, SOS, breakdown, cancel,
│   │   │                                topup, card, schedule)
│   │   ├── p03b_super.html   ALL super-app markup: extra SVG symbols (i-moto, i-cycle, i-spark,
│   │   │                                i-store, i-tools), scr-jobs (+#jobFAB), dlg-jobpost,
│   │   │                                sh-jobdet, scr-errands, sh-errdet, scr-food, scr-rest,
│   │   │                                dlg-cart, sh-order, scr-shops, scr-shop, scr-services,
│   │   │                                scr-provider, scr-worker, scr-wprof, scr-activity,
│   │   │                                scr-ach, scr-admin, scr-business, sh-poi, dlg-assist,
│   │   │                                dlg-dashedit, dlg-withdraw
│   │   ├── p04_core.html     helpers ($, $$, esc, fmt[NPR], hav, …) + CFG (city, center,
│   │   │                                SERVICE_AREA, CITIES, INTERCITY routes, tile chain,
│   │   │                                STORE key) + CLASSES (NPR pricing) + PROMOS + Nepali
│   │   │                                names/plates/cars + Kathmandu POIS + dbDefault/loadDB/
│   │   │                                saveDB + Pricing + GEO (Photon→Nominatim→POI fallback;
│   │   │                                OSRM route → synthetic fallbackRoute) + NET + AREA
│   │   │                                (service-area guard) + ERRAND (Rs. 70/km quote engine)
│   │   │                                + JOBCATS + seed data (DEMO_JOBS, RESTAURANTS,
│   │   │                                SHOPS_DEMO, PROVIDERS, DEMO_WORKERS, BADGES,
│   │   │                                CHALLENGES, AINTENTS)
│   │   ├── p05_ui.html       UI framework (toast/screen/sheet/dialog helpers), global state S,
│   │   │                                MAP module (Leaflet init, service-boundary circle, tile
│   │   │                                fallback chain, markers, car icons incl. moto/cycle,
│   │   │                                route drawing, map-click dispatch incl. S.pickOnMap),
│   │   │                                AUTH (phone → OTP → 3 role buttons), DRAWER (role-aware
│   │   │                                nav: rider/driver/worker + activity/ach/explore/
│   │   │                                business/admin/settings/switch/about)
│   │   ├── p06_rider.html    SIM (16 simulated drivers wandering Kathmandu), Rider module
│   │   │                                (search/pickup/dest/stop, class cards, NPR fare engine
│   │   │                                via Pricing, intercity route chips, order flow with
│   │   │                                service-area guards, trip lifecycle & animation, chat,
│   │   │                                rating, receipt, cancel, schedule, share)
│   │   ├── p07_screens.html  DIALOGS (generic, form, call, sos, support, addCard, pushChat)
│   │   │                                + Screens (wallet, topup, send, hist, promos, safety,
│   │   │                                settings, profile, saved, sched, dearn, dprof, about…)
│   │   ├── p08_driver.html   Driver module (online toggle, incoming order offers with 15s
│   │   │                                countdown, accept→arrive→ontrip→complete, earnings
│   │   │                                with 12% fee, weekly bars, ratings)
│   │   ├── p09_boot.html     Rider.enter override, Boot (GPS locate gated to Kathmandu bbox,
│   │   │                                start(role), switchRole cycle rider→driver→worker→rider,
│   │   │                                init: AUTH/Rider/Driver/JOBS/ERRANDS/FOOD/SHOPS/SVC/
│   │   │                                WORKER/ASSIST/BIZ init → MAP.init → SIM → locate →
│   │   │                                DASH.render)
│   │   ├── p10_jobs.html     shared helpers (nearName, needArea, JOB_IC, mkPoi, starRate)
│   │   │                                + DASH (11 service tiles incl. Pool/Bus/Tours, customize
│   │   │                                dialog, nearby-jobs
│   │   │                                & business strips, area chip) + JOBS (post/prefill/
│   │   │                                filter/detail/offers/negotiation/escrow/lifecycle/
│   │   │                                bot-offers & bot-poster simulation/complete/dispute)
│   │   │                                + ERRANDS (type chips, map pin, quote preview, publish,
│   │   │                                courier bot flow, receipt, reimbursement confirm with
│   │   │                                wallet-cash split) + ACTIVITY (orders/errands/bookings)
│   │   │                                + ASSISTANT (rule-based Nepali/English intents →
│   │   │                                prefilled actions)
│   │   ├── p11_commerce.html priceOf (owner-edited prices) + CART + ORDERS (place, 6-step
│   │   │                                tracking, courier assignment + map animation, cancel,
│   │   │                                rate) + FOOD (list/search/cuisine chips, restaurant
│   │   │                                profile, menu qty, checkout dialog: mode/address/payment,
│   │   │                                fees: items + delivery + 10% svc) + SHOPS (same with
│   │   │                                ERRAND-quote courier fee) + BIZ (claim demo business,
│   │   │                                open/close, price editing, incoming-order management)
│   │   ├── p12_services.html SVC (trade chips/search, provider profile, hourly booking +
│   │   │                                quote request flows, bot confirm/reply) + WORKER
│   │   │                                (worker hub: availability toggle, scored feed
│   │   │                                pay/dist/skills/urgency, tasks, earnings + withdraw,
│   │   │                                simulated courier gigs dialog, work preferences screen)
│   │   └── p13_explore.html  EXPLORE (layer chips jobs/errands/food/shops/services, LOD
│   │   │                                clustering, POI sheet with actions, 3D tilt toggle via
│   │   │                                CSS class on #mapwrap, exit) + GAME (points, badges,
│   │   │                                daily challenges, leaderboard) + ADMIN (stats grid,
│   │   │                                disputes resolve, tx table, coverage config) +
│   │   │                                Screens.withdraw (source: wallet or worker earnings)
│   │   ├── p14_haggle_pool.html  HAGGLE (Name-Your-Fare: slider 60–110% of standard fare,
│   │   │                                simulated drivers accept/counter/pass; accepted fare
│   │   │                                locks into S.planned.agreedFare, cleared on route/class
│   │   │                                change) + POOL (carpooling: seeded demo pools + user-
│   │   │                                hosted pools in DB.poolRides, join/seat reservation,
│   │   │                                per-seat split fare, bot joiners, departure timer →
│   │   │                                builds S.planned with P.pool meta + per-seat agreedFare
│   │   │                                → Rider.order(); trip status shows co-riders)
│   │   ├── p15_bus.html      BUS (intercity coach ticketing: 6 destinations × 4 operators,
│   │   │                                deterministic booked-seat maps via seeded hash, 2+2 seat
│   │   │                                grid picker (max 6 seats), passenger/boarding/payment
│   │   │                                sheet, Rs. 20 service fee, decorative demo-QR SVG
│   │   │                                tickets, simulated arrival, cancel: >24h full refund /
│   │   │                                else 20% (min Rs. 50) → wallet)
│   │   ├── p16_tours.html    TOURS (5 guided day packages + custom planner: pick 2–6 POIs
│   │   │                                → nearest-neighbour order → km/h/fare estimate →
│   │   │                                sequential map trip: leg animation, stop markers, stay
│   │   │                                countdowns, progress bar, end early or complete →
│   │   │                                starRate → receipt into DB.rides with cls:'tour')
│   │   └── p17_perks.html    PERKS (Zride Plus weekly Rs. 199 / monthly Rs. 499 membership:
│   │   │                                wallet purchase, 10% ride discount ≤ Rs. 150, free
│   │   │                                cancellations, savings tracker + loyalty tiers
│   │   │                                Bronze/Silver/Gold/Platinum from DB.points + referral
│   │   │                                system: stable DB.refCode, Web Share/clipboard share,
│   │   │                                simulate-friend join → both +Rs. 50, 3-friend milestone
│   │   │                                +Rs. 150)
│   │   ├── p18_trust.html    TRUST (v1.4.0: Women-First matching — wraps SIM.spawn to tag
│   │   │                                driver gender + SIM.nearest to force female matches when
│   │   │                                DB.settings.women; safety screen injections: ♀ toggle in
│   │   │                                Ride preferences, tappable tel: emergency chips
│   │   │                                (100/102/101/1144/safety line), live trip-share link card
│   │   │                                that enables during trips; also wraps UI.show to refresh)
│   │   ├── p19_versat.html   VERSAT (v1.4.0: batch errands — entry card injected in scr-errands,
│   │   │                                sh-batch sheet: pick 2–3 real demo shops, nearest-neighbour
│   │   │                                ordering, weight→vehicle match (bicycle/motorbike/tempoo/
│   │   │                                mini-truck), ERRAND.quote + Rs. 40/extra stop → publishes a
│   │   │                                type:'batch' errand that flows through the REAL
│   │   │                                ERRANDS.simulate courier pipeline) + merchant self-onboarding
│   │   │                                (sh-merchant: name + category → DB.merchant + starter menu →
│   │   │                                'YOUR STORE' card prepended into Local Shops via SHOPS.render
│   │   │                                wrap → manage via Business dashboard)
│   │   └── p20_glue.html     GLUE (v1.4.0: SuperPoints redemption vouchers 100→Rs.50/250→150/
│   │   │                                500→350 wrapped into PERKS.render; festival engine — settings
│   │   │                                toggle, body.festival theme, FESTIVAL10 promo sync, Tihar quest
│   │   │                                (3 activities → Rs. 100 voucher via GAME.award wrap, card via
│   │   │                                GAME.render wrap); categorized wallet ledger injected above
│   │   │                                txList; unified cross-role reputation card in profile — all
│   │   │                                hooking via UI.show wrap)
│   └── vendor/               leaflet.css/js, mqtt.min.js, peerjs.min.js, qrcode.min.js, jsQR.js (all vendored, offline)
├── android-sdk/              build toolchain (gitignored)
├── tools/ecj.jar             Java compiler for the APK build
├── scripts/
│   ├── build_app.py          parts → index.html assembly + id sanity checks (edit `order`
│   │                         and `checks` lists when adding parts/screens)
│   ├── build_apk.sh          assets copy → aapt2 → ecj → d8 → zipalign → apksigner →
│   │                         download/Zride.apk (keystore: scripts/zride.keystore)
│   ├── make_icons.py         generates mipmap launcher icons
│   ├── vendor_leaflet.sh     re-download/vendor Leaflet (needs internet)
│   ├── setup_sdk.sh          re-provision android-sdk (needs internet)
│   └── zride.keystore        signing key — CRITICAL, keep
├── download/                 DELIVERABLES: Zride.apk, Zride-full-project.zip, Zride-app/
│                             (full source copy), README.md (user-facing)
├── upload/                   user's uploads (do not touch)
├── skills/                   platform skills (gitignored, not app code)
└── .env                      platform credentials (never print)
```

---

## 4. How the app is made

### 4.1 Build pipeline
1. `scripts/build_app.py` concatenates `app/parts/` in a FIXED ORDER (see `order` list):
   `p01, p01b, p02, p03, p03b, __LEAFLET__(js+css inline), p04…p23` → `app/index.html`,
   then asserts 81 required element ids exist (edit its `checks` list when adding screens).
2. `scripts/build_apk.sh` copies `app/index.html` → `app/android/assets/`, compiles a minimal
   WebView Activity with aapt2/ecj/d8 (no Gradle), aligns + signs with `scripts/zride.keystore`,
   writes `app/build/Zride.apk` → copies to `download/Zride.apk`.
   - **Version source of truth: `app/android/AndroidManifest.xml`** (the old
     `--version-code/--version-name` aapt2 flags were removed in v1.3.0 — they used to override
     the manifest silently). Currently versionCode 4, versionName 1.3.0, minSdk 24, targetSdk 34.
   - The WebView sets an **identifying User-Agent** (`Zride/1.x (Android)` + contact email) —
     required by OSM tile/Nominatim usage policy (plain WebView UAs get 403-blocked).
3. Version bumps: edit `AndroidManifest.xml` versionCode/versionName, drawer/about/settings
   footers in the parts.

### 4.2 Runtime architecture
- **One global JS namespace, single `<script>` per part.** All modules are `const` objects;
  a duplicate declaration across parts breaks the whole app (this happened with `SHOPS` data
  vs `SHOPS` module → data renamed `SHOPS_DEMO`). When adding names, grep first.
- **UI framework** (`p05`): `.screen` (full-screen overlays, `.show`), `.sheet` (bottom sheets,
  `.up` + `--bsh` padding var), `.dlg` (modal dialogs, `.open`). `UI.toast(msg,type)`,
  `UI.openSheet/closeSheet/closeSheets`, `UI.dialog/closeDialog`, `DIALOGS.generic/form`.
- **Map**: Leaflet, `#map` inside `#mapwrap`. Tile providers tried in order on `tileerror`
  (≥4 errors → next): openstreetmap.fr → tile.openstreetmap.de (FOSSGIS) → Wikimedia →
  tile.openstreetmap.org. A dashed `L.circle` shows the Kathmandu service boundary.
- **Map click dispatch** (MAP.init): `S.pickOnMap` (generic "pick a location" callback used by
  job post / errand / cart address) → `S.saveMapPos` (saved places) → rider planning pin.
- **Geocoding**: GEO.search = Photon (KTM-biased) → Nominatim (viewbox-bounded to the valley)
  → offline nearest-POI synthesis. GEO.reverse same chain. GEO.route = OSRM → `fallbackRoute`
  (curved synthetic path) so the app still works fully offline.
- **Simulation**: SIM spawns 16 drivers near the user; `CFG.TIME_SCALE=6` speeds trip timers.
  Bot actors: demo job offers (JOBS.simulate), demo poster accepting/rejecting worker offers,
  demo poster confirming completion (JOBS.botPosterConfirm), demo courier accepting errands
  (ERRANDS.simulate), order restaurant/courier timers (ORDERS.track), gig offers (WORKER.simulateGig).
- **Persistence**: `localStorage['zride_np_v3']` (CFG.STORE) — bump the key when you change the
  DB shape in a breaking way (v1.2.0 reset old Ghana-era data intentionally).
- **Sounds**: SND (WebAudio beeps; needs a user gesture — unlocked on first tap).
- **Roles**: `S.role` ∈ rider | driver | worker; role screens: `Rider.enter` / `Driver.enter` /
  `WORKER.enter`; `Boot.switchRole()` cycles; drawer + settings row trigger it.

### 4.3 Data model (DB in localStorage)
```js
{name, phone, email, role, onboarded,
 wallet, walletPending,          // NPR ints; walletPending = job escrow held
 tx:[{id,t,a,d,ic,note?}],       // ledger; a = signed amount
 cards[], pm:'cash'|'wallet'|…, promos[],
 rides[], recents[], scheduled[], trust[], saved{home,work}, customSaved[],
 settings{dark,sim,notif1,notif2,share,audio,dev},
 driver{online,earnings,gross,trips,rate,accept,car,plate,week[7],earnLog[]},
 stats{trips,spent,km},
 // super app:
 jobs[],        // see JOBS lifecycle below
 errands[],     // {id,type,locName,lat,lng,items,budget,weight,urgent,fee,feePay,
                //  status open|accepted|shopping|delivered|completed|cancelled,
                //  mine,workerMe,courier,actual,ts}
 orders[],      // food/shop orders {id,type,bizId,bizName,demo,items[],itemTotal,
                //  fees{deliv,svc},total,mode,addr,bizLat,bizLng,pay,status placed|confirmed|
                //  preparing|ready|onway|delivered|cancelled,courier,rating,ts}
 bookings[],    // service bookings {id,provId,proName,trade,mode hourly|quote,
                //  agreed,status requested|confirmed|quote_sent|quoted|completed,rating,ts,note}
 points, badges[], challengesSeen{day,delivToday,jobsToday,revToday,kmToday},
 worker{online,skills[],minPay,distKm,vehicle,earnings,tasks,tasksToday,rate,week[7],earnLog[]},
 business{owned{id,kind}|null, open, edits{bizId:{itemId:price}}},
 dash{jobs,food,errands,shops,services,tours},   // dashboard tile visibility
 // v1.3.0:
 poolRides[],   // user-hosted carpools {id,mine,dest{name,lat,lng},departTs,seatsTotal,
                //  seatsTaken,riders[{name,color,me?}],host,rate,perSeat}
 busTickets[],  // {id,ref ZRB-xxxxxx,op,cls,to,depDate,depTime,arr,durMin,seats[],passName,
                //  phone,boarding,pay,fare,fee:20,total,status upcoming|completed,bookedTs}
 tours[],       // {id,packId,name,emoji,price,hrs,when,stops[{name,lat,lng,stay,note}],
                //  status upcoming|running|completed|ended,ts,custom?}
 plus,          // null | {plan weekly|monthly,until,saved,started}
 refCode,       // 'ZR-xxxx-xx' stable referral code
 referrals[],   // [{name,ts}] — each joined friend credited +Rs. 50 both sides
 merchant}      // v1.4.0: self-onboarded shop {id,name,cat,hrs,lat,lng,ts,items[{name,price}]}
                // settings additions: women (Women-First matching), festival (festival engine)
```
Seed data (all DEMO-labelled): `DEMO_JOBS` (8, incl. the spec's exact "Painter needed Rs. 1000"),
`RESTAURANTS` (6 + menus), `SHOPS_DEMO` (6 + products), `PROVIDERS` (9 trades), `DEMO_WORKERS`
(5, leaderboard), `JOBCATS` (5 categories with subs), `BADGES` (6), `CHALLENGES` (4 daily),
`AINTENTS` (assistant regex intents). DB.jobs is seeded from DEMO_JOBS on first run (JOBS.init).

### 4.4 Key formulas / economics (all NPR, integer rupees)
- **Ride fare** `Pricing.calc(classId,meta,surge)`: `base + perKm*distKm*surge + perMin*durMin`,
  rounded up to whole rupees, min fare; promo discount applied (pct capped / flat); platform fee
  shown in breakdown (driver net −12%).
- **CLASSES** (base/perKm/perMin/min): Economy 60/45/2/120 · Bike 40/32/1.5/80 · Comfort
  90/55/2.5/180 · XL 110/60/3/250 · Delivery 30/70/0.5/70 · Intercity 900/45/3/1500.
  Intercity auto-selected when route > 50 km; `CFG.INTERCITY` = 6 fixed routes (coords + km +
  indicative fare) shown as chips in the plan sheet.
- **Errand/courier** `ERRAND.quote(distKm,{weight,urgent})`: 30 base + **70/km** + load tier
  (5–12kg +50, 12–25kg +120, 25kg+ +250) + urgent ×1.25, min Rs. 70. Shop delivery reuses it
  (weight ≈ items×1.2). Product budget is ALWAYS a separate line from the service fee; on
  confirmation the reimbursement splits into wallet-part + cash-part so **the wallet can never
  go negative**.
- **Job escrow**: on assignment, if `DB.wallet ≥ agreed` the amount moves wallet→walletPending
  (`j.escrowed=true`), released on customer confirmation; worker receives 90% (10% commission).
  Demo-poster jobs pay the user-worker via `JOBS.botPosterConfirm` (90% into `DB.worker.earnings`).
- **Food**: items + `restaurant.fee` delivery + max(20, 10%) service. Shops: items + ERRAND quote.
- **v1.3.0 economics**: Name-Your-Fare: slider clamped to max(60% of standard, class min)–110%;
  drivers accept ≥88%/75% of standard, counter 90–98%, else pass. Pool per-seat = ceil(economy
  fare ÷ seats ÷10)×10. Bus fare = round(km×6.8×operator multiplier ÷50)×50+50 (Morning Star
  0.55×, Greenline 1.0×, Baba 0.85×, Swiss 1.3×) + Rs. 20 fee. Tour packages fixed NPR
  (4,800–6,500); custom tour estimate = round((90 + 55×km + 2.5×min) ÷100)×100. Plus discount
  10% capped at Rs. 150/ride, applied in `Rider.renderFareFooter` (skipped when agreedFare/pool
  fare active), savings accumulate in `DB.plus.saved`.
- **Area guard**: `needArea(lat,lng,name)` → toast + false when outside
  `CFG.SERVICE_AREA` (Kathmandu, 9 km). Intercity destinations are exempt. GPS is only accepted
  inside the valley bbox (27.55–27.90, 85.10–85.55) — otherwise browse-only mode at city center.

---

## 5. Feature inventory (status at v1.3.0)

### ✅ Fully working (tested end-to-end in headless browser)
| Area | Details |
|---|---|
| Auth & roles | Phone → OTP (any 4 digits) → choose Ride / Drive / Work; role switching rider→driver→worker→rider; one account, many roles |
| Nepal config | NPR `Rs.` formatting (en-IN grouping), +977, Nepali names, BA plates, Nepal SOS numbers (100/102/101), Kathmandu center/POIs/boundary |
| Ride booking | Address search (live + offline fallback), saved places, stops, pickup-pin on map, 6 classes, upfront NPR fare + surge + promos + wallet/cards/cash, driver match & animated approach/on-trip, chat, call, SOS, cancel fees, rating, receipt, history, scheduled rides |
| Intercity | Class + route chips (Pokhara/Chitwan/Kurintar/Bandipur/Daman/Trishuli), fixed indicative fares |
| Delivery class | Parcel fields (recipient/phone/note), perKm 70 pricing |
| Odd jobs | Post (category/sub, map pin via S.pickOnMap, fixed/negotiable/hourly/custom, duration, deadline, urgent, photos-demo, verified-only), filter chips, detail sheet w/ lifecycle timeline, offers & negotiation, escrow, start→completion→confirm→payout, ratings, dispute, share (WhatsApp), bot offers on your posts |
| Job discovery | Nearby sorted by distance, My posts, My tasks, worker scored feed (pay/dist/skills/urgency + score pill) |
| Quick errands | 5 types, map pin, shopping list, budget vs fee separation, weight/urgent pricing, publish, courier accept→shopping(receipt)→delivered→confirm & reimburse, wallet/cash fee, worker-side flow, simulated courier for your posts |
| Food | 6 demo restaurants (menus in NPR, veg dots), search + cuisine chips, cart w/ qty, delivery/pickup, address pick on map, payment chips (cash/wallet/eSewa-demo/Khalti-demo), 6-step live tracking, animated cycle courier, rating |
| Shops | 6 demo shops by type, products, cart, pickup/delivery with Rs. 70/km courier fee, same order tracking |
| Services | 9 demo providers, trade chips + search, profiles (skills/rates/portfolio-demo/reviews-demo), hourly booking & quote-request flows with bot replies |
| Worker hub | Availability toggle, scored offers feed, tasks, earnings (net, weekly bars), simulated courier gigs with accept/skip dialog, work prefs (skills, distance slider, min pay, vehicle), withdraw (queued, demo) |
| Wallet & ledger | Balance + pending escrow, tx ledger with icons, top-up (eSewa demo — labelled), send money, cards, withdraw with source selection |
| Gamification | Points (+3 order, +5 job post, +10 review, +25 job complete…), 6 badges auto-unlock, 4 daily challenges w/ progress, Kathmandu leaderboard (you vs demo workers) |
| Explore 3D | Layer chips (jobs/errands/food/shops/services), LOD clustering at low zoom, POI sheet → action (view job/order/profile), 3D CSS tilt + vignette, 2D fallback, fly-to |
| Admin (demo) | Stats grid, disputes resolve/cancel, last-10 tx table, service-coverage config display |
| Business (demo) | Claim any demo restaurant/shop, open/close, edit item prices (live "OWNER-SET" tags), accept/prepare/ready/reject orders, revenue stats |
| Assistant | Offline rule-based intents (Nepali + English): grocery/errand+budget, painter/plumber/cleaning job prefill, electrician/tutor booking, food, delivery, ride, jobs; quick chips; action buttons prefill forms |
| Trust & safety | SOS (Nepal numbers + notify contacts), trusted contacts, safety screen, location privacy (neighborhood-level names until assignment), report/dispute flows, demo admin review |
| Resilience | Offline banner, tile fallback chain, geocode fallbacks, synthetic routing, empty/loading/error states |
| Name-Your-Fare 🆕 | "🎯 Name your fare" in plan sheet: slider offer → 3 simulated driver responses (accept ≥88%/75% of standard, counter 90–98% with accept/skip, pass), 22s expiry, accepted fare locks the price and flows through order, trip, receipt |
| Zride Pool 🆕 | Carpooling: 5 seeded demo pools + host-your-own (10 city destinations, departure chips, 2–4 seats), per-seat split fare, avatar faces, bot joiners with toasts, auto-departure timer → normal trip flow with pooling status + per-seat fare, +15 points |
| Bus tickets 🆕 | 6 intercity destinations × 4 operators (times, duration, amenities, seats-left), today/tomorrow/+2d dates, 2+2 seat-map picker with deterministic booked seats, passenger + boarding + payment, QR-look SVG ticket with ref, My tickets, cancel policy (>24h full / else 20% min Rs. 50 → wallet), simulated arrival |
| Tours 🆕 | 5 guided day packages (Nagarkot sunrise, Bhaktapur heritage, Chandragiri, food crawl, Dakshinkali) with itinerary timelines + custom multi-stop planner (nearest-neighbour ordering, km/h/fare estimate), sequential leg-by-leg map trip with stop markers, stay countdowns, progress, call/chat, early end or completion → rating → receipt, +40 points |
| Plus & rewards 🆕 | Weekly Rs. 199 / monthly Rs. 499 membership (10% off rides ≤ Rs. 150, free cancellations, priority matching, savings tracker), loyalty tiers Bronze→Platinum with progress bar from points, referral code + share (Web Share/clipboard) + simulate-friend join (+Rs. 50 both sides, 3-friend milestone +Rs. 150) |

### 🟡 Simulated / demo-labelled (by design, no backend)
- Drivers, couriers, workers, restaurants, shops, providers, job posters — all bot actors
- eSewa/Khalti chips: **no** real gateway; top-ups credit a demo balance, withdrawals queue as
  "pending" — the app never fakes a successful real payment
- OTP accepts any 4 digits; admin has no auth; chat is in-memory per session
- "3D" is a CSS camera tilt over 2D raster tiles (not real 3D buildings)

### ❌ Not built yet → **roadmap (next checkpoints)**
1. **Backend** (Phase: whenever a server is available) — the DB shape above maps 1:1 to tables:
   users, worker_profiles, jobs, job_offers, errands, restaurants/menus, shops/products, orders,
   bookings, wallets/wallet_transactions, notifications, reports/disputes, achievements. Use
   PostGIS for geo queries; keep the same JSON field names so the frontend swaps
   `setTimeout` simulations for real API calls.
2. **Real payments**: eSewa/Khalti merchant APIs with server-side verification; escrow on the
   server; refunds.
3. **Nepali + Romanized-Nepali i18n** (CFG.LANG exists; strings are inline English today — add a
   `T()` helper + dictionaries).
4. **Real 3D city**: vector tiles (OpenMapTiles/MapLibre GL vendored) for true 3D buildings;
   keep the current tilt as the low-end fallback.
5. **Chat persistence & media** (image attachments in job/order chats), read receipts.
6. **Identity/verification flows**: driver licence/vehicle docs, worker skill badges, business
   registration — upload + admin review UI exists in demo only.
7. **Push notifications** (FCM) + background location for real driver/courier tracking.
8. **Multi-city expansion**: flip `CFG.CITIES` entries on + per-city SERVICE_AREA list + city
   picker UI (config plumbing already centralised).
9. **Business self-onboarding** (register shop/restaurant, menu editor) beyond the demo claim flow.
10. **Smarter matching**: server-side dispatch radius, bidding auctions, scheduled jobs.
11. **Assistant upgrade**: swap the regex `AINTENTS` for an LLM API behind a backend proxy.
12. **PWA/offline cache** (service worker) and app-size/perf pass.
13. **Analytics/leaderboards server-side.** ~~Referral system~~ → **done in v1.3.0** (PERKS module).
14. **Ideas from the v1.3.0–v1.5.0 brainstorms not yet built**: corporate accounts (employee
    rides, monthly billing); family accounts (book for a child, live-watch their trip);
    rental handover photos & real damage workflow; airport queue-priority for scheduled
    pickups; receipt export as PNG/PDF (share-text done in v1.5.0).
    ~~Airport mode~~ → **done in v1.5.0** (AIRPORT board + flat zones). ~~Hourly chauffeur +
    P2P rentals~~ → **done in v1.5.0** (RENTALS). ~~Fuel tracker + pumps~~ → **done in v1.5.0**
    (SMART). ~~Voice booking~~ → **done in v1.5.0** (SMART, Web Speech + typed fallback).
    ~~Delivery pooling~~ → **done in v1.4.0**. ~~Festival mode~~ → **done in v1.4.0**.
    ~~Escrow~~ → **existed since v1.2.0** (jobs).

---

## 6. Conventions & rules (follow these or break things)

- **Currency**: always `fmt(n)` → `Rs. 1,000` (en-IN). Never USD, never `₵`. Whole rupees.
- **Escaping**: any user-entered string into HTML → `esc(s)`.
- **Area guard**: every booking/posting that uses coordinates must call `needArea(lat,lng,name)`
  first (intercity destinations exempt).
- **Demo honesty**: simulated actors get `demo:true` and visible `DEMO` badges; no fake payment
  success; buttons must never be dead — every control does something real in the simulation.
- **New screen checklist**: markup part (id unique!) → CSS if needed → module JS → init call in
  `Boot.init()` (p09) → add ids to `checks` in build_app.py → drawer/dash entry → rebuild →
  browser smoke test (`agent-browser errors` + `eval`).
- **Build after every change**; run `node --check` on extracted script blocks for syntax;
  remember `.strip()` — actually remember: **Edit tool requires a fresh Read in the current
  message** (sandbox resets file-read state between turns).
- **Testing via agent-browser**: `eval` strings run through bash — **never use `$(` or
  backticks inside** them (bash substitution); use `document.getElementById(...)` and IIFE
  `(()=>{...})()` wrappers (top-level `const` persists across evals and redeclaration throws).
  The error log accumulates across page loads — clear it when you need a clean signal.
- Parts order matters for markup (screens referenced by init) — add new markup parts before
  `__LEAFLET__`, new script parts after `p17`.
- **`$()` is getElementById ONLY** — `$('some .selector')` silently returns null! Use
  `$$('selector')[0]` for selectors. (This bit v1.3.0: a `$('bbPay .tag.on')` fallback chain.)
- **Clear the trip route with `MAP.clearRoute()`** — `MAP.drawRoute(null)` throws inside Leaflet
  (v1.3.0 bug, fixed).
- Keep the APK installable-over-old: same package + keystore, bump versionCode.

## 7. Known limitations / sharp edges
- OTP/phone is cosmetic; name defaults to "Zride User" until profile edit.
- `DB.jobs` seeds once per STORE key — deleting the demo jobs removes them until reset.
- Trip animations use the synthetic fallback route if OSRM is unreachable (ETA slightly off).
- The leaderboards/admin stats reflect only this device's ledger.
- `EXPLORE` re-renders markers on every `zoomend` (fine at current data volume; cluster if you
  scale up).
- Old sessions persist in localStorage — bump `CFG.STORE` when DB fields change shape.

## 8. Checkpoint history
- **v1.0.0** — Yango-style ride-hailing clone (Accra/Ghana demo, GHS ₵): rider + driver, simulated
  city, Leaflet/OSM stack, wallet/history/promos/SOS.
- **v1.1.0** — map reliability: tile-provider fallback chain, identifying WebView UA, Photon
  geocoder + offline POIs, nearest-first search ranking.
- **v1.2.0** — Nepal/Kathmandu super app: NPR everywhere, KTM boundary + POIs, +977,
  Nepali identity data, super-app dashboard, odd-jobs marketplace with escrow & negotiation,
  quick errands (Rs. 70/km cycle couriers, budget/reimbursement split), food + shops commerce
  with live order tracking, professional services, multi-role worker hub, Explore 3D city mode,
  gamification, demo admin + business dashboards, offline rule-based city assistant, intercity
  route chips. All acceptance tests A–K passing; 2 bugs found & fixed during testing (negative
  wallet on reimbursement; assistant budget prefill index).
- **v1.3.0** — marketplace dynamics + new verticals: Name-Your-Fare fare negotiation
  (inDrive-style), Zride Pool carpooling with per-seat split, Bus ticketing with seat maps & QR
  tickets, guided Tours + custom multi-stop day planner with sequential map trips, Zride Plus
  membership + loyalty tiers + working referral system. Tests all passing; bugs fixed during
  testing: haggle accept-row missing Book button, tour sheet crash (`driver.color`),
  `MAP.drawRoute(null)` crash → `MAP.clearRoute()`, aapt2 version flags overriding the manifest,
  missing delivery copy step in build_apk.sh.
- **v1.5.0 (current)** — airport + rentals + smart tools: TIA arrivals board (6 real airlines,
  random delay/landed states, live countdown), Meet & Greet books via the normal Rider pipeline
  with a FIXED fare (Rider._lastFare override; verified Rs. 1,200 Thamel, driver approach ✓),
  hourly chauffeur packages with live compressed-time runner (TOURS-style `S._rental`, 15 km/h
  sim pace, extra-km at Rs. 28), P2P owner marketplace (6 demo vehicles, day/helmet/deposit
  quote math verified 7900, escrow hold + owner confirmation, self-onboarding listing),
  fuel sheet (illustrative valley rates, cost calculator verified Rs. 1,725/100km/10kmp/l,
  6 demo pumps → map fly + circle marker), voice booking (Web Speech; typed fallback;
  intents airport/rental/fuel verified, POI destinations "book a ride to Patan Durbar
  Square" + bare "thamel jau" verified), receipt share (share → clipboard → execCommand
  fallback verified). Drawer gets 3 rows via DRAWER.render wrap, Services screen gets 3 cards,
  Assist gets Voice/Airport/Rent chips. **Bugs found & fixed during testing**: wrong screen id
  `scr-rider` (real rider home is `scr-search`), double "Rs." where `fmt()` already prefixes
  (airport button + fuel calc), dimensionally-wrong rental km pace (overcharged extra-km),
  voice regex capturing filler words → direct POI-name matching first, `$` is getElementById
  (NOT a querySelector — passing a selector silently returns null; use `$$('sel')[0]`), latent
  v1.4.0 duplicate-card guard in VERSAT.tagMine, missing ticker restart on rental resume,
  receipt share unavailable in Android WebView (added execCommand fallback).
- **v1.4.0** — all-in-one glue & trust: Women-First matching (SIM wrap, gender-tagged
  demo drivers), SOS upgrade (tappable tel: emergency chips, live trip-share link), batch
  errands (2–3 stops, NN route, weight→vehicle match, real courier pipeline end-to-end:
  open→accepted→shopping→delivered verified), merchant self-onboarding (shop live in Local
  Shops with YOUR STORE tag), SuperPoints redemption (100 pts→Rs. 50 verified), festival engine
  (theme + FESTIVAL10 + Tihar quest → Rs. 100 voucher verified), categorized wallet ledger,
  unified cross-role reputation. Built almost entirely as runtime wraps/injections (p18–p20) —
  zero edits to v1.3.0 module internals; only settings fields + Boot.init + version strings
  touched. Regression: core ride flow matches driver & completes approach ✓.
  **Test-harness gotcha**: in bash double-quoted `agent-browser eval "…$$…"` strings, `$$` is
  expanded to the SHELL PID → "3072 is not a function" errors that are NOT app bugs. Use
  single-quoted evals when the JS contains `$$`.

*End of handoff — continue from Section 5's roadmap or ask the user for priorities.*
