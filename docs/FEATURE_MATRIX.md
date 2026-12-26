# FEATURE MATRIX — Zride v4.5.0 "Command Hub edition"

Status legend: ✅ working · 🟨 working, needs improvement · 🅂 simulated locally (labelled) · 🅇 requires external API · 🅑 requires future backend

## The v4.5 universal layer (new)

| Feature | Status | Source | Entry point | Data | Notes |
|---|---|---|---|---|---|
| Command Hub tile + drawer row | ✅ | p63_superhub.html | dashGrid tile 0, drawer row, Ctrl/Cmd+K | — | registered via DASH.tiles wrap |
| Universal palette (search everything) | ✅ | p63 `SH.pal/actions` | Command Hub → Search tab; `hubSearch` bar on home | DB.hub.recent / .fav | fuzzy scoring + synonym map (roman-Nepali), favorites ★, recents, keyboard ↑↓ ↵ esc |
| Module search (40 tiles) | ✅ | p63 via DASH.tiles() | palette | — | synonyms per module (e.g. gadi→rides, khana→food) |
| Dynamic object search | ✅ | p63 | palette | RESTAURANTS, SHOPS_DEMO, DB.customSaved, DB.jobs, DB.hub.ws | restaurants/shops open their real screens |
| Workspace templates | ✅ | p63 `SH.TPL` | palette ("gaming…"), Workspaces tab | DB.hub.ws | 4 templates: Gaming PC build, Kathmandu weekend, Laptop resale, College project |
| Workspaces (create/edit/check/export) | ✅ | p63 | Command Hub → Workspaces | DB.hub.ws {id,name,emoji,items[{type,label,meta,done}]} | item types task/note/link/product/budget/place; budget total; JSON export; delete w/ confirm |
| Unified activity timeline | ✅ | p63 `SH.tl/buildTl` | Command Hub → Timeline | DB.rides, DB.orders, DB.bookings, DB.jobs, DB.tx, DB.busTickets, DB.tours, DB.hub.evt | day grouping (Today/Yesterday/date), 6 filters, tap opens source module, 120-entry cap |
| Action audit trail | ✅ | p63 `SH.run` | — | DB.hub.evt (60 cap) | every palette run is logged to the timeline |
| NAVFIX back-chain integration | ✅ | p63 `SH.wire` | — | — | open/close push/consume history state like native screens |
| BRAIN verbs (voice) | ✅ | p63 wrap of BRAIN.intents | "command hub", "workspace" | — | Nepali + English, unshifted to win |

## Global UX fixes shipped in v4.5

| Fix | Status | Where |
|---|---|---|
| Draggable AURA mascot with edge snap (persisted side) | ✅ | p54 pointerdown/snap, `DB.aura.avSide` |
| Compact mascot (44px) on any screen/sheet/dialog/browser/hub | ✅ | p54 900ms watcher + CSS `body.aura-compact` |
| Greeting hint only on home dashboard | ✅ | p54 boot hint gated by busy check |
| Hint bubble repositioned above avatar (no overlap) | ✅ | p54 CSS |
| FX ambient particles default off in light theme / reduced-motion, auto in dark | ✅ | p55 init, `DB.aura.fx` default '' |
| Toasts moved below the app header (no covering back buttons) | ✅ | p01_head `.toasts` top offset |
| Community raw `${''}` template text leak | ✅ removed | p31 |
| Arcade Whack-a-Momo "undefined" HUD chip | ✅ | p56 hud('momo', best label) |
| "new in v1.5.0" stale labels | ✅ | p23 sect → "Travel & city extras", row subs |
| OTP footer copy fixed ("We'll send you a standard OTP verification code.") | ✅ | p02 |
| Skeleton shimmer loaders (Health, Stay) | ✅ | p01b `.skel`, p33, p35 |
| Messages rich empty state (illustration + 3 quick actions) | ✅ | p26 |
| Browser start page (12 shortcut tiles + recents, module shortcuts) | ✅ | p28 renderStart/START |
| Home: universal search bar + "All services" section label + grid spacing | ✅ | p02, p01b |
| **Emergency tile grant on role switch (v4.4 regression — was onboarding-only)** | ✅ | p63 wrap of Boot.switchRole + DASH.render |

## Existing worlds (unchanged behaviour, all suites re-verified green)

| World | Status | Parts |
|---|---|---|
| Ride-hailing (plan, fare, negotiate, trip, receipt) | ✅ | p06, p07, p14, p20 |
| Driver / Worker / Business / Responder roles | ✅ | p08, p10, p12, p50–p53 |
| Jobs, errands, food, shops, services | ✅ | p10–p12 |
| Haggle pool, bus, tours, perks, trust, airport, rentals, fuel, voice | ✅ | p14–p23 |
| Live city map, city life, connect+video, fun, browser, feed | ✅ | p24–p29 |
| Bazaar, community, khata, health, tools/QR | ✅ | p30–p34 |
| Stay, academy, sports, market, vault, gov | ✅ | p35–p40 |
| NPC personas, date swipe, KTM Live, social, AI Studio, SageX | ✅ | p42–p47 |
| AURA (Gemini + offline fallback), BRAIN (40 offline intents) | ✅ | p54, p60 |
| FX engine, Arcade (6 games), Apps, Discover | ✅ | p55–p58 |
| 3D icon dashboard | ✅ | p62 |

## Simulation honesty
Local actors, wallets, orders, bookings, buses, tours, donors, personas remain **on-device simulations** with the same labelling as v4.4. Nothing in v4.5 fakes a backend, a payment, or a live external user.
