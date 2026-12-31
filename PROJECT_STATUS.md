# PROJECT STATUS — Zride v6.3.0 (ZRIDE CUPID & LIVE — dating AI + real-time AI calls)

> Latest: **v6.3.0** (2027-01-01) — the dating app gets a real heart and the AI gets a voice line.
> **LANGUAGE MIRRORING FIXED** (the "replies only in Nepali script" bug): the persona prompt with the
> language rules was being silently overridden by an older duplicate `sys()` declared later in the same
> object literal — removed; the brain now mirrors the user exactly (romanized in → "aw hunxa ma ride book
> garidenxu" out, Devanagari in → Devanagari out, English in → English out) and the reply NEVER mixes scripts.
> **VOICE ALWAYS NEPALI-DEVANAGARI**: every spoken line goes through the hidden `[[TTS:]]` block or the new
> `ZB.toDev()` converter (romanized→Devanagari, cached) before TTS — the accent now sounds like a real
> Nepali human. Also fixed a real "speaks undefined" bug (the old code passed a string to `V.line()` which
> expects `{np,rom,en}`); ZARA now speaks through one single voice path (ZAndroid.tts / V.speak female
> ne-NP→hi-IN / speechSynthesis). **REAL-TIME AI CALLS (AICALL)**: voice / video / screen-share calls where
> the AI actually hears you (continuous speech recognition with ne-NP→hi-IN→en-IN fallback), thinks (persona
> GLM with call history + what she currently sees), and talks back (Devanagari TTS + subtitles + in-call text
> chat). In video/screen mode she SEES you (frame → vision model every 9 s) and comments live; quiet-call
> small-talk keeps it alive. Available from the ZARA chat header (📞 📹) and every dating chat. **ZRIDE CUPID**:
> the dating hub (Swipe / Matches / Radar) with AI-generated profile photos (pollinations, seeded so photos
> stay stable), 40 personas (28 + 12 new), filters (gender / age range / area / interests), like / superlike /
> nope / comment / message, profile WALLS with posts + comments the persona answers, matches with unread
> badges + unmatch, crush radar (distance-sorted nearest singles with live blips), love meter (GLM chemistry %
> + funny reason), send-a-rose (Rs 99 from the wallet), verified badges, dating safety tips; the old v4 deck
> stays as "classic". **LOVE ENGINE**: dating personas now reply through GLM with a strict human identity
> (short bubbles, typing delays + read times via the NPCB pacing engine, mirror language, own opinions, memory
> of the match) with the scripted engine as offline fallback — hooked into the real CHAT messenger.
> **VIDEO ROULETTE**: "find someone near me" radar search like ride booking → connects the nearest person
> (filters: girls/boys/anyone + age) into a live AI video call; skip re-rolls; after-call rating + auto-match.
> **LIVE ROOMS**: public rooms anyone can create or join — a stage with up to 10 seats (camera, screen share,
> voice via TTS), unlimited viewers who text chat, AI locals who join/talk on stage, hearts, raise-hand with
> host invite, viewer counts, BroadcastChannel sync (two tabs = two real participants). **Responsive fixes**:
> the ZARA chat box now really fills the screen in full-screen mode (the messages list was capped at 46vh —
> "opens only half"), 40px touch-sized input (16px font = no mobile zoom-on-focus), safe-area padding, and a
> Leaflet double-init guard. Brain: 135 tools (new: love.swipe / love.match / love.message / love.roulette /
> love.rooms / love.room_join / ai.call / cupid.status). APK 26/6.3.0. Test: `scripts/test_v63.sh`.

# PROJECT STATUS — Zride v6.2.0 (ZARA LIVE — the AI becomes a person)

> Latest: **v6.2.0** (2026-12-31) — the brain reports fixed (the free GLM pool 429s/1305s in waves: the chain now
> retries patiently 3× per message with a 22 s timeout, hangs models go to a 10-minute cooldown, glm-4.5-flash
> first, and a key-less Pollinations plain-chat model is the final fallback — the AI never goes silent).
> **ZARA persona**: human, funny (comedy mode default), caring when needed; deep thinking ON for chat (GLM
> reasoning); mood engine (cheerful/playful/caring/sassy/focused + energy %) with a live chip; **language
> mirroring** — romanized Nepali by default, full Devanagari if the user writes Devanagari, English if English,
> with a final anti-mixing check. **ZARA Live UI**: full-screen responsive chat (mobile/tablet/desktop, minimize
> button), typing indicator + word-by-word human reveal, LIVE camera & screen-share vision buttons (the AI
> watches every 8 s and comments + acts), hear (mic/native bridge) + talk (voice on by default), proactive
> greetings and ambient nudges (trip/cart awareness). **Power user layer**: MCP-style manifest + mcp.call
> (127 tools), in-app **plugin system** (JS plugins register new tools, sandboxed, persisted), terminal pipes
> (grep -i/wc/head/tail) + mcp/plugins/ask/diary/study/budget/dj/zara/vision commands, and new tools: diary
> (AI reflections), AI tutor, budget advisor, radio DJ, zara.status. Fixed: JS sandboxes (eval/window shadowing
> needed sloppy mode), pipe grep -i. Roadmap: docs/SUPERAPP_ROADMAP_V62.md. APK 25/6.2.0.

# PROJECT STATUS — Zride v6.1.0 (Z-BRAIN TOOLBOX — 116 tools for the brain)

> Latest: **v6.1.0** (2026-12-31) — the brain gets a toolbox: **48 new tools (116 total)**, all free and key-less,
> researched and live-tested (`scripts/test_v61.sh`): **Nepal & city** — Kathmandu air quality with health advice
> (open-meteo AQ, live AQI 164 during the test), Nepal earthquake feed (USGS, distance from Kathmandu), place search /
> reverse geocode (Nominatim), driving routes (OSRM), Nepali land & gold unit converter (ropani/aana/paisa/dam,
> bigha/kattha/dhur, tola/lal), emergency numbers. **Money & news** — live FX (open.er-api), crypto (CoinGecko),
> Nepali headlines from BBC Nepali / Onlinekhabar / Ratopati through the new allow-listed RSS proxy
> (`/api/brain/fetch?url=`), Hacker News, GitHub repo info. **Knowledge & fun** — Wikipedia summaries, NASA picture
> of the day, jokes, advice, dog photos, song lyrics, dice/coin/random. **AI** — free image generation (pollinations)
> shown in the console. **Device & media** — camera eyes (vision model), QR scan + QR maker (vendored libs), file
> save/pick, calendar `.ics` events, share sheet/clipboard, notifications, countdown + Pomodoro, GPS walk/ride
> tracking, device info, fullscreen, wake lock. **Utilities** — text tools (14 ops), passwords, SHA-256, UUID,
> wallet CSV/JSON export, notes export, memory forget. **Automations** — the brain runs a goal every N minutes
> (`automation.add/list/remove/speak`, min 5, max 10). Weather tool now also answers "will it rain?" (next 12 h
> probability) + sunrise/sunset. Every permission-gated API has a hard timeout so the brain can never hang.
> Console: 10 new example chips, tools grouped by pack, v6.1 badge. APK 24/6.1.0. Previous: v6.0.0 below.

# PROJECT STATUS — Zride v6.0.0 (Z-BRAIN edition — the app is the body, GLM is the brain)

> Latest: **v6.0.0** (2026-12-31) — **Z-BRAIN**: a real AI brain operating the app through **tool calling**
> on **free GLM models** (`glm-4.7-flash` → `glm-4.5-flash`, vision `glm-4.6v-flash`; key hardcoded in
> `p73_zbrain.html`, no env config). **61 tools** over real app APIs (navigate every screen/module, read the
> screen, click/fill like a human, plan + book rides via `Rider`/`Pricing`, search menus → cart → `ORDERS.place`,
> bazaar search + message sellers via `CHAT`, wallet, chat threads, FX/theme, voice, memory, reminders, weather /
> web search / wiki / BS-date / calc / translate, sandboxed terminal + js). **Agent loop** plan → act → observe →
> report (≤ 10 steps, repeat-call guard, sticky endpoint×model fallback with busy-retry, attempt trace).
> **Senses**: DOM "eyes" every turn, optional screen-share → vision model every 6 s, ears via Web Speech +
> new **Android `ZAndroid` bridge** (speech + native TTS fallback), on-device activity memory.
> **CORS fix**: bigmodel.cn/z.ai send no CORS headers on preflight, so `app/worker/_worker.js` (Cloudflare Pages
> Function at `/api/brain/*`) answers CORS for web/localhost/APK, injects the key and rate-limits per IP.
> **UI**: `scr-brain` console (status, goal box, live steps, terminal, eyes, memory, activity, tools), AURA
> chat → brain (`AURA.think` → `ZB.chat`; offline → scripted `BRAIN` → local guide), 🧠 chip, Everything-Hub tile.
> **SageX**: Download-APK button/card/footer → `/Zride.apk` (hosted by the deploy). Verified live in browser:
> wallet task (navigate + read + Nepali report), ride to Thamel (1.7 km, Rs 180), momo order placed (Rs 458),
> bazaar search + seller message — all through the proxy. `scripts/test_v60.sh` 66 checks (+ LIVE=1 deploy checks),
> `scripts/smoke_v60.sh` journey. APK 23/6.0.0. Design: docs/ZBRAIN_PLAN.md. Previous: v5.x below.

# PROJECT STATUS — Zride v5.1.0 (ZARA talks + FX squares edition)

> Latest: **v5.1.0** (2026-12-30) — **quiet FX rotation**: the `#fxTag` scene-name pill and ZARA's
> per-scene callouts ("aile lightning vaayeko xa") are gone; the 21 scenes now crossfade silently
> every 5s. **ZARA TALKS at real events**: ride booked → **driver accepted** ("तपाईंले बुक गरेको राइड
> ड्राइभरले accept गरिसकेको छ र तपाईंको location मा आउँदैछ" / "Tapaile book gareko ride driver le
> accept gari sakeko xa rw tapaiko location ma audai xa") → trip started → arrived+rate, plus
> food-order stages (confirmed/preparing/on-way/delivered), wallet top-up/low, driver order
> accepted, ride scheduled, OTP sent — 20+ curated Devanagari+romanized+English lines, wired via
> `ZRv5.bus.emit('say')` in the ride flow (p06) + a widened toast→voice map (14 patterns).
> **FXSQ squares** (the boss's 🟧 request): `.fxsq` badges with living lightning / burning fire /
> aurora / plasma / ice INSIDE, text on top — on the splash wordmark, both ZRIDE brand chips, the
> three welcome-carousel headlines, all 8 Account-Galaxy card titles, the Everything Hub hero,
> the FX Studio title, Z-OS title and the wallet balance (with a `.wv` span so JS updates don't
> destroy the layers); auto-upgraded by a MutationObserver so any future `data-fxsq` element is
> squared. **v5.1 beauty layer**: CTA sheen sweep on `.btn.yellow`, tile hover lift on pointer:fine.
> Stale v4.4/v4.9 version stamps replaced (About dialog, drawer footer, map footers); FX Studio
> copy no longer mentions the removed ⚡ button. VLM full-page review: 8.4/10, all squares render
> with living FX + readable text ("ship-ready"); zero console errors across boot→auth→galaxy→
> master→hub→wallet→Z-OS. New `scripts/test_v51.sh` 43 green; test_v50 40, test_v49 44, test_v48
> 41, test_v43 + test_v42 flows green (stale v4.9 checks updated in-file). APK 21/5.1.0.
> Beauty roadmap: docs/BEAUTY_PLAN.md. Previous: v5.0.0 ZARA Voice OS (below).

# PROJECT STATUS — Zride v5.0.0 (ZARA Voice OS edition)

> Latest: **v5.0.0** (2026-12-29) — ZRv5 backbone (`bus`, `store`, `ZR_FLAGS`, `perfLevel`) +
> **ZARA**, the offline Nepali girl-voice guide (speechSynthesis ne-NP→hi-IN→en fallback, Devanagari
> + romanized subtitle bubble, welcome + 8 account-type walkthrough + dashboard intro + per-tile
> hints + toast-driven event announcements like "tapaiko driver location ma aa-isakyo", listen mode
> routed into AURA); ultra-realistic anime ZARA avatar (smaller, draggable, click=chat, long-press=
> voice on/off); FX v2.1: 21 scenes, ⚡ button REMOVED (fully automatic 5s rotation), UI-hiding
> backdrops stripped, galaxy/rainglass cut for lag, adaptive perfGuard; Z-OS pack: khataVoice udharo
> parser (Nepanglish/Devanagari/English + confidence), min-transfer group split, .zpack
> export/import with SHA-256 tamper rejection, syncQueue (idempotent, backoff), actionEngine
> (dry-run→confirm→undo), searchIndex v2; build manifest + duplicate-DOM-ID guard (caught + fixed
> a real dup from the v4.9 merge); Z-OS screen in Command Hub + Everything Hub;
> `scripts/test_v50.sh` 40 checks green + v42-v48 suites green. APK versionCode 20 / 5.0.0.
> Previous: v4.9.0 cinematic FX + Everything Hub (see docs/V50_PLAN.md for the full audit matrix).

# PROJECT STATUS — Zride v4.9.0 (Cinematic FX + Everything edition)

> Latest: **v4.9.0** (2026-12-29) — two v4.9 tracks merged:
> (a) **Cinematic FX engine v2** — 23 realistic scenes (snow · fire · lightning · thunder ·
> rain · storm · meteor · comet · screen-crack · stars · aurora · galaxy · fireworks ·
> explosion · magic · fireflies · petals · bubbles · embers · confetti · rain-on-glass ·
> jellyfish · butterflies) with pre-rendered glow/flake/star sprites + cached night/sea/
> meadow/city backdrops, recursive forked lightning (3-pass core, ground glow), gradient
> wavy flame tongues + turbulent blobs, spiderweb glass crack, dual-tail comets; auto-rotation
> every 5s (default ON); ⚡ FAB = pure ON/OFF toggle (long-press = FX Studio); **zero haptics
> app-wide**; custom gradient PC cursor + touch ripples; dark-mode input visibility fix;
> Sora / Exo 2 / Orbitron fonts (offline fallback); lightning-bordered ZRIDE chip + `.tx-bolt`
> text FX; new part `p55b_fx2.html` (scenes 11-23, studio, soundscapes incl. glass-crack).
> (b) **Everything Hub** — tap the brand chip (header + drawer) to open every module ever
> shipped (10 categories, live search, hero text FX); Cloudflare Pages live at
> zride.pages.dev (see `scripts/deploy_cloudflare.sh`).
> `test_v49.sh` + `test_v48.sh` green, legacy suites green. APK versionCode 19 / 4.9.0.

# PROJECT STATUS — Zride v4.9.0 (everything edition)

> **LIVE: https://zride.pages.dev** — Cloudflare Pages, direct upload of the single-file app
> (redeploy: `CF_API_TOKEN=<token> bash scripts/deploy_cloudflare.sh`)

> Latest: **v4.9.0** (2026-12-27) — 18th FX scene **Screen Crack** (prismatic glass-shatter
> web, fracture rings, glinting shards, glass-tink soundscape) joining the 5s auto-rotation,
> plus the **Everything Hub**: tapping the brand chip (header or drawer — now with
> lightning-bolt + fire-glow FX) opens an icons homepage of every module ever shipped
> (dash registry + curated extras, 10 categories, live search, hero text FX).
> `scripts/test_v49.sh` (41 checks green) + all legacy suites green. APK versionCode 19 /
> versionName 4.9.0.
> Previous: v4.8.0 Aurora FX engine (17 scenes, FX Studio, dark default, WORLD platform),
> v4.7.0 soul engine (28 personas, 51 intents, KTM Live v2, Soul Calls), v4.6.0
> Account Galaxy onboarding, v4.5.0 Command Hub.

# PROJECT STATUS — Zride v4.4.0 (3D icon edition) — historical recovery notes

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

## 9. v4.7.0 — Soul Engine edition (this session, 2026-12-27)

**The user-reported APK bug, reproduced and fixed.** Symptom: workspace browser showed the
intro/login/register flow, but the installed APK jumped straight to the icon homepage
("codes are available but stopped"). Root cause: `Boot.init` gated on
`DB.onboarded && DB.role` — the WebView localStorage of an upgrading device (same package
`com.zride.app`) still carries `onboarded:true` from the v4.4/v4.5 install, so the v4.6
onboarding OS was silently skipped. Reproduced by injecting that exact state in the browser.
Fix: **version-stamped onboarding** — `CFG.ONB_VER='4.7'` in p04; boot gate now requires
`DB.onbVer===CFG.ONB_VER` (p09); `ROLES.select` stamps `DB.onbVer`. Legacy installs meet the
full welcome→phone→galaxy flow exactly once after update; future version bumps re-introduce
the flow once. Bonus: `AUTH.resume()` prefills the remembered number with a "welcome back"
chip so returning users log in in two taps (p02/p05). Master welcome dialog shows once ever
(`DB._welc_*`), not on every boot.

**Chat surfaces audited live, composer bug fixed.** The "no box to type / can't send"
report was real: `.btn{width:100%}` (stacked-button design) let `#chtSend` swallow the DM
chat row and crush the input to 0 px (measured: field 30 px, input 0, button 320). Same
broken pattern in the city feed composer (fdSend) and KTM Live (klSend). Global fix in
p01b_css (compact send + growing field + focus glow) verified at 232 px input / 54 px send.
Trip chat (dlg-chat) and AURA were already fine; AI Studio has no live chat by design;
Social/community use feed comments.

**Soul Engine v2 (p42_npc.html rewritten).** 28 personas (14 girls / 14 boys, Kathmandu
flavor: Puja, Simran, Anjali, Ritu, Binita, Elina, Manisha, Karma, Nirmala, Aashish,
Sandeep, Bikash, Sujan, Dipesh, Prashant, Rohit, Sagar + the original 12), 51 intents,
250+ ready-made answers mixing English, romanized Nepali and Devanagari. Name capture now
understands Nepali texting ("hey m riman from nepal" → persona intro arc: "Riman! ramro
naam 👀 ma Puja — Kathmandu girl 😄 timro din kasto gyo?"). "did u eat dinner?" → real food
answer (dinner was previously stolen by the meet intent). Repeat-guard, affection arc,
per-burst reply diversity, language flavor only on fallback intents (topical answers are
never replaced).

**KTM Live v2 (p44).** 16 topic threads (traffic, monsoon, momo, festival, football,
load-shedding, petrol, exams, jobs, market, music, cricket, food street, weekend,
metro/Balen, dating) with romanized-Nepali + Devanagari lines; bot-to-bot reply chains
(25% chance the replied-to bot fires back); per-burst dedupe (no two bots repeat one line);
"X +2 are typing…" indicator; **Mood Radar** chip (emoji + label computed from the last 12
messages); breathing member count; auto-reactions (fixed float counter bug `rnd`→`rndi`).

**Soul Calls (p66_calls.html, new part).** Voice call, video call and screen share for NPC
chats, zero API: WebAudio ring/connect tones, animated waveform, "speaking" subtitles from
persona banks, ringing → pickup (1.6–3.4 s) → timer → hangup logged into the thread
("📞 Call ended — 02:14"); video mode shows the animated "camera" stage (persona avatar,
face-tracking box, LIVE badge, Natural/Warm/B&W/Party filters, flip-camera illusion);
screen share streams a fake Zride feed the persona comments on. Chat header now has 📞
(voice) next to 📹 (video); 📹 is visible for NPC threads (simulated) while human city
users still use real WebRTC (VIDEO/PeerJS). Real WebRTC path untouched.

**Soul Systems (p67_soul.html, new part).** (1) **Life XP** — every message/ride/order/match
earns XP, 6 titles from Newbie 🌱 to Zride Star 💫, level-up pop + vibrate, chip on the home
sheet with a breakdown dialog. (2) **Soul Threads** — matched NPCs text YOU first a few
minutes after open (openers per gender), toast + inbox unread + floating "texted you"
banner that opens the chat. (3) **Twin AI** — ✨ smart-reply strip above the DM composer:
3 tappable suggestions generated from the last incoming message (question/food/dating/
laugh/night banks). (4) Magical intro splash — aurora blobs, orbiting sparks, shimmering
wordmark, glowing progress bar, city-skyline silhouette.

**Wiring hardening.** `CHAT.open` persists `pid/isNPC/city` on new threads (call logging and
inbox flows were relying on them). Build script: p66/p67 added to the order, 143 key ids
checked (added npcCall/ncEnd/ncMute/ncShareBtn/authWelcomeBack).

**Tests.** New `scripts/test_v47.sh` (12 sections): legacy-state onboarding gate, onbVer
stamp, resume-without-re-onboarding, name capture + intro arc, dinner intent, composer
widths, Twin AI strip, XP chip, 28-persona deck, KTM Live mood+topics+dedupe, voice-call
ring→connect→hangup→thread log, video+share, dating deck. All green. All six legacy suites
(test_v4/v35/v42/v43/v44/v45/v46) re-run green on the v4.7 build. versionCode 17 /
versionName 4.7.0; APK rebuilt + signed.
