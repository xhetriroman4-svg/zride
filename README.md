# Zride 🛺 — Kathmandu Super App

> **Zride** — one self-contained HTML "super app" for Kathmandu, Nepal + a hand-built Android
> WebView APK. Rides, delivery, food, shops, jobs, tours, dating, live city chat, social, AI
> studio, games, tools — everything in one offline-first file.

**Current version: v6.5.0 "ZARA Realtime"** (versionCode 28) · **79 parts** · GLM-only online brain with the **server-side failover proxy** (z.ai→bigmodel→glm-4.6v ladder, tested 6/6 live — no more "AI feels offline"), offline AI + Gemini settings fully removed · **REAL-TIME AI**: voice/video/screenshare calls with **barge-in** (speak while she talks — she pauses, listens, then answers), continuous mic, echo filter, state pills (सुन्दै/बोल्दै), tap-to-interrupt in the APK, live camera/screen vision every 5s, **[[DO:target]] app control during screenshare** · **नेपाली girl guide**: one real female Nepali voice reads full-Devanagari scripts at every part of the app (welcome → OTP → dashboard → wallet/food/ride/chat/…), toggle in settings + avatar long-press · voice purge: ride events/tile hints/toast announcements are silent (visual only) · new tools: live.call / live.hangup / guide.explain / camera.translate (OCR→Nepali) / math.snap / mood.camera — **166 tools** · APK 28/6.5.0 · `scripts/test_v65.sh` 77/77 green
dashboard tiles · **8 account types** (Customer / Driver / Worker / Business / Emergency /
Entertainment / AI Tools / **Master**) — every account gets its own role-scoped dashboard

**LIVE: https://zride.pages.dev** — deployed on Cloudflare Pages (redeploy:
`CF_API_TOKEN=<token> bash scripts/deploy_cloudflare.sh`; also ships `/Zride.apk` and the
`/api/brain/*` Pages Function that proxies GLM with CORS for web + APK)

Free stack throughout: Leaflet/OSM maps, MQTT/PeerJS realtime, Web Speech, and AI via the
user's own free-tier keys (Gemini etc.) — no backend required.

## What's inside (short list — full inventory in `docs/FEATURES.md`)

| World | Highlights |
|---|---|
| Ride & city | ride-hailing with live map, delivery, food, shops, errands, jobs board, haggle pool, intercity bus, tours, airport Meet & Greet, hourly chauffeur, P2P rentals, fuel tracker, voice booking |
| Everything v2–v3.5 | live city map (236 actors + real users), city life (BS calendar, bills, AQI), connect (companion finder + WebRTC video), fun hub, in-app browser, feed, bazaar, community blood donors, khata ledger, health, QR tools, stay, academy, sports, market watch, vault, Sarkar services |
| SageX v4 | NPC chat engine (12 personas, zero API), Date swipe, Kathmandu Live public chat (20 AI locals), Social suite (feed/reels/watch/music), AI Studio (image/text/music/video + BYO-API + plans), SageX scroll site, role system with responder MDT console |
| **Aura v4.2** | **AURA** — Gemini-powered AI guide that talks, listens, sees (camera/screen), senses when you're stuck and can drive the whole app · **FX** effects (snow, fire, lightning, magic) · **Arcade** (6 new games) · **Apps** (notes, calculator, pomodoro, voice memos, torch, converter) · **Discover** — Apple-style 3D scroll showcase |
| **3D icon edition v4.4** | **Every dashboard tile & quick chip is now a glossy 3D squircle icon** (gradient body + gloss + bevel + press physics, built from the app's own glyph language) · **AURA chat box rebuilt**: visible header with clear minimize / clear-chat / close buttons, always fits the screen (clamped above open sheets), reliably scrollable · **Chats (Messages) can now be deleted**: ✕ per chat + tap-twice "clear all" · mobile responsive sweep (320/360/390/414 px, no horizontal scroll, 16px inputs = no keyboard zoom) · weather fetch self-destruct bug fixed |
| **Account Galaxy v4.6** | 🌌 **onboarding OS**: welcome carousel → phone → **Account Galaxy** (8 animated account cards with detail panels) · **role-scoped dashboards** (each account sees only its own features; Master unlocks all 42 tiles + 👑) · Customer accounts open the **SageX website with a guided tour** and a 🏠 Go-to-Home pill · 🧪 **Infinity Lab**: Future Branch Explorer (weighted decisions → plans), Opportunity Radar (matches from your own data, with reasons), Cross-Module Scenario Lab (seller/rider/customer economics, live sliders), Context Capsules (portable goal bundles), Experiment Notebook, Knowledge Constellation |
| **Command Hub v4.5** | ⚡ **Command Hub** — universal palette (fuzzy + Nepali synonyms, favorites, keyboard), **Workspaces** (typed plans with budget totals + templates), **unified Timeline** (rides/orders/jobs/money/audit) · draggable edge-snapping AURA mascot that never covers content · theme-aware ambient FX · browser start page · skeleton loaders · richer empty states
| **Aura brain v4.3** | **BRAIN** — offline scripted AI (no API!): understands Nepali + English commands by text or voice and *does* them — "malai ride book gari dey" books the actual ride; always-listening wake mode; Gemini (2.5-flash) when online · full Android back navigation + swipe-down sheets |

## Structure

```
app/parts/        63 HTML part files (p01_head … p63_superhub) — the source of truth
app/index.html    merged build (~1.8 MB, one file, opens in any browser)
app/vendor/       leaflet, mqtt, peerjs, qrcode-generator, jsQR
app/android/      manifest (versionCode 16) + icons
app/design/       AI design references (ref_home42, ref_aura42, ref_fx42, ref_discover42)
scripts/          build_app.py (merge), build_apk.sh (APK), test suites, zride.keystore
docs/             FEATURES.md + FEATURE_MATRIX (full inventory) · CODE_MAP.md (dev guide) · SUPER_APP_PLAN · CONTINUE_PROMPT.md
AI_README.md      the complete AI handoff document — read this first
PROJECT_STATUS.md current state + roadmap
```

## Build & test

```bash
python3 scripts/build_app.py     # merge parts → app/index.html (prints OK + 129 key ids)
bash scripts/test_v45.sh          # 18 Command Hub checks — also test_v44.sh, test_v43.sh (39), test_v4.sh (44), test_v42.sh (33), test_v35.sh (31)
bash scripts/build_apk.sh         # needs local android-sdk/ (gitignored — see setup_sdk.sh)
```

The web app itself has zero dependencies: open `app/index.html` in a browser and it runs.
AURA's full brain needs a free Gemini key (aistudio.google.com) — paste it in AURA ⚙️ settings;
everything else works offline.

## Continue development in a new chat

Use the copy-paste prompt in **[docs/CONTINUE_PROMPT.md](docs/CONTINUE_PROMPT.md)** — it clones
this repo, points the session at the three docs it must read, and includes the 60-second
verification steps. Full conventions + gotchas in [AI_README.md](AI_README.md);
feature list in [docs/FEATURES.md](docs/FEATURES.md).

## Roadmap

Real Kathmandu POI data on the map (OSM scrape: shops/jobs with call & WhatsApp buttons) →
AURA brain deepening (more app-control verbs, proactive coaching) → see PROJECT_STATUS.md §4.
