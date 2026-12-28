# ZRIDE — Repository Audit & Capability Matrix
**Version audited:** v4.8.0 "Aurora FX edition" · **Date:** 2026-12-27 · **Auditor:** build-session AI
**Method:** direct inspection of `app/parts/` (68 part files), `scripts/build_app.py`, boot/onboarding chain (`p09_boot`, `p64_onboard`, `p04_core`), FX engine (`p55_fx`), Command Hub (`p63_superhub`), platform core (`p68_platform`), plus live browser verification (Playwright) of the flows marked ✅ tested below. Nothing in this file is claimed without either a part-file reference or a browser test.

---

## 1. App shape

- **Runtime:** single-file app `app/index.html` (~2.0 MB) assembled from 68 part fragments by `scripts/build_app.py` ( Leaflet / MQTT / PeerJS / QR vendored; zero backend at runtime).
- **Persistence:** one `localStorage` store `zride_np_v3` (`p04_core` `dbDefault()`), default-merge loader, version-stamped onboarding gate (`CFG.ONB_VER`), WORLD schema version (`WORLD.VER`, v1).
- **Auth:** welcome carousel → phone+OTP → Account Galaxy (8 roles) → role-scoped dashboard → SageX intro site → home. Version-stamped so app updates re-run the flow exactly once (this is the v4.7 fix for the "APK skips login" bug).
- **Roles:** customer/rider, driver, worker, business, emergency, entertainment, AI tools, master (all-modules). Navigation and dashboards are role-scoped (`p50_roles`, `p52_bizrole`, `p53_rolewire`, `p64_onboard`).

## 2. Shared platform primitives (spec STEP 2)

| Primitive | Status | Lives in |
|---|---|---|
| Universal search / command palette | **existing** — ⌘K palette over modules, places, restaurants, shops, jobs, workspaces | `p63_superhub` |
| Command Hub panel | **existing** — search + workspaces + timeline + platform tabs | `p63_superhub` |
| Role-aware navigation | **existing** — scoped dashboards, Master sees all | `p50/p52/p53/p64` |
| Shared identity & profiles | **existing** — `DB.user`, wallet, ratings, badges | `p04_core`, `p07_screens` |
| Activity timeline | **existing** — unified timeline w/ filters (rides/orders/work/money/hub) | `p63_superhub` `buildTl` |
| Notifications / contextual inbox | **existing** — chats inbox (DM + Soul Threads + KTM Live) | `p26_connect`, `p67_soul` |
| Saved collections & recents | **existing** — saved places, workspaces, favourites | `p09_boot`, `p63_superhub` |
| Reusable forms/cards/maps/status timelines | **existing** — shared UI kit (sheets, dialogs, tiles, list rows, map layers) | `p01b_css`, `p05_ui` |
| Typed entities & repository interfaces | **partial → core now exists** — `WORLD.put/get/list/remove` envelope CRUD (`sync` = synced/draft/pending) + schema version + migration hook; entity types are documented, JS objects remain plain JSON | `p68_platform` |
| Local demo persistence + reset + schema versioning | **existing** — `STORE v3` merge-loader, `resetDB()`, onboarding version stamp, `WORLD.VER` migrations | `p04_core`, `p68_platform` ✅ tested |
| Offline drafts & sync status | **existing (demo-honest)** — offline event flags saves as `draft`, sync pill, one-tap flush (simulated, labeled), discard path | `p68_platform` ✅ tested end-to-end |
| Accessible loading / empty / error / success states | **partial** — toasts, empty timeline copy exist; new shared generators `UI.empty()/UI.err()` + `.wstate` style; adoption across modules is incremental | `p68_platform`, `p05_ui` |

## 3. Feature packs (spec STEP 3) — A–I

| Pack | Status | Where / notes |
|---|---|---|
| **A Automation Studio** (triggers/conditions/actions, run history) | **missing** (closest: AURA command tags, KTM Live bot chains) | future: `p69_automation` |
| **B Local intelligence** (road reports, multi-stop, group trips, map layers) | **partial** — live map HUD, city layers, group trips/pools, tours planner | `p24_livemap`, `p14_haggle_pool`, `p16_tours` |
| **C Commerce engine** (requests↔offers, negotiation, auctions, trade-in, bundles) | **partial** — bazaar posts, haggle pool (offer/counteroffer), market w/ compare | `p30_bazaar`, `p14`, `p38_market` |
| **D Business OS** (leads, invoices, inventory, CSV, booking page) | **partial** — business role dashboards, Khata ledger, merchant tools | `p32_khata`, `p52_bizrole` |
| **E Creative studio** (poster/menu editor, layers, export, whiteboard) | **partial** — Infinity Lab scenario/notebook tools; full canvas editor missing | `p65_infinity` |
| **F Social & gaming** (communities, channels, tournaments, moderation) | **partial** — community board, KTM Live topics, gaming in Fun/Arcade, Soul social bots | `p31_community`, `p44_ktmlive`, `p56_arcade` |
| **G Personal workspace** (notes, boards, calendar, splitting, focus) | **partial** — notes/pomodoro/converter apps, Khata split | `p34_tools`, `p32_khata` |
| **H AURA command center** (NL intent routing, typed plans, confirm-before-effect) | **existing (demo)** — AURA guide + offline BRAIN (51 intents) with confirm-gated side effects | `p54_aura`, `p60_brain` |
| **I Nepal utility layer** (landmark addresses, NPR/cash, low-data, lost & found, public issue reports) | **partial** — NPR/cash flows, landmark POIs, offline banner; lost-and-found board missing | `p40_gov`, `p24`, `p25_citylife` |

## 4. Cross-module workflows (spec STEP 4)

| Workflow | Status |
|---|---|
| Buyer request → seller offers → meetup → ride | **partial** — bazaar + haggle pool exist, ride-linking not wired |
| Restaurant poster → storefront → food order → delivery | **partial** — food ordering + order tracking timeline exist; poster→storefront link missing |
| Worker task → quote → booking → completion → review | **existing** — services/errands status machine with reviews |
| Event → group vote → itinerary → transport | **partial** — pools + tours planner; event-vote bridge missing |
| Business lead → invoice → delivery → receipt | **partial** — Khata ledger + merchant orders; lead→invoice automation missing |

## 5. Backend roadmap (spec STEP 5)

Documented in `docs/BACKEND_INTEGRATION_PLAN.md` (schema, APIs, authz, messaging, payments, moderation). Runtime stays honest: no module claims a live backend; payments/dispatch are simulated and labeled. `WORLD` isolates the seam — future server adapters replace `WORLD.put/flush` internals only.

## 6. Shipped in v4.8.0 (this audit session)

1. **Aurora FX engine** (`p55_fx`, full rewrite) — 17 canvas scenes (snow/rain/storm/lightning/thunder/fire/embers/fireworks/explosion/meteor/magic/aurora/fireflies/stars/petals/bubbles/confetti), auto-rotation every 5 s with crossfade + name tag, forked-bolt lightning with restrikes & ground glow, thunder camera-shake + vibration, synthesized WebAudio soundscapes (no audio files, no APIs, opt-in), FX Studio dialog (long-press ✨ FAB), intensity levels, AURA/BRAIN/assistant/hub command integration. ✅ browser-tested: rotation timing, 8 scenes, studio, zero console errors.
2. **Dark mode default** — `settings.dark:true` + one-time `darkSet` migration for existing installs. ✅ tested.
3. **Animated text FX** — flowing-gradient splash wordmark, gradient brand chip, fire/neon/thunder text classes (`tx-aurora/tx-fire/tx-neon/tx-thunder`). ✅ tested.
4. **WORLD platform core** (`p68_platform`) — envelope repository, schema v1 + migration hook, offline drafts w/ sync pill + flush/discard, activity bus → timeline, ⚙ Platform tab in Command Hub, honest limitations card, `UI.empty/err` shared states. ✅ tested end-to-end (stage → offline → flush → synced).

## 7. Honest limitations

- All persistence is device-local demo storage; "sync" is visibly labeled as a simulation.
- Packs A/E/I have the largest gaps (automation, canvas editor, lost-and-found).
- The 17-scene FX engine keeps particle budgets capped (≤240) and DPR ≤ 2; low-end devices can use Chill intensity.
- APK: WebView must enable DOM storage for auth persistence (already configured); onboarding re-runs once per app version by design.
