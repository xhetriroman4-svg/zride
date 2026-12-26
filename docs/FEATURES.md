# Zride — complete feature inventory (v4.2.0 "Aura edition")

Every feature ever built, grouped by the part file that owns it. 59 parts build into one
`app/index.html` (~1.8 MB, self-contained, offline-first). Update this file EVERY time you
add/change a feature — it is the memory of the project.

> Conventions: `const MOD={init(),open()}` modules; `UI.show('scr-x')` screens; `$('id')` getElementById;
> `DB` + `saveDB()` persistence; hubs (HUB3/4/5) wire tiles/drawer/assistant; sheets are z-index 220,
> dialogs 300+, FX canvas 400, torch 600.

## Core & shell (p01–p09)
| Part | Features |
|---|---|
| p01, p01b | head, Leaflet CSS, base design system (light/dark themes) |
| p02, p03, p03b | body, splash, quick actions row, drawer shell, super-app home, auth (phone+OTP), About |
| p04 | core: DB (wallet, tx, cards, promos), seed data (restaurants, shops, providers, workers, jobs), POIs, city cfg |
| p05 | UI kit: sheets, dialogs, toasts, DRAWER, ASSIST assistant bar, geolocation |
| p06–p07 | rider: plan/booking flow, fare engine, trip screen, rating, receipt share, wallet screen, history, promos, safety (SOS + trusted contacts), settings, profile, saved places, scheduled rides |
| p08 | driver side: console, orders, trip, earnings, driver profile |
| p09 | boot: role detection (rider/driver/worker), drawer boot, demo/sim toggles |

## Services suite v1.5 (p10–p23)
| Part | Features |
|---|---|
| p10 | jobs board: gigs, worker hiring, job detail |
| p11 | commerce: food, restaurants, cart, shops, merchant mode |
| p12 | services: providers, worker booking, reviews |
| p13 | explore: OSM/Nearby real places, POI, order-from-any-shop |
| p14 | haggle pool: shared rides, bargaining |
| p15 | intercity bus: seats, booking, QR ticket |
| p16 | tours: packages, planner, day trips |
| p17 | Zride Plus: membership, tiers, referrals, awards |
| p18 | trust: ratings, badges, verification |
| p19 | versatile worker console: courier/worker modes |
| p20 | glue: assistant intents, drawer wiring |
| p21 | airport meet & greet |
| p22 | hourly chauffeur + P2P rentals + fuel tracker |
| p23 | smart: NOC-style fuel prices, voice booking |

## Everything-app v2–v3.5 (p24–p41)
| Part | Features |
|---|---|
| p24 | live city map: 236 actors, map styles, MQTT real users, weather (met.no), OSM shops |
| p25 | city life: BS calendar, bills, gas/water quotes, AQI, news |
| p26 | connect: companion finder, WebRTC video (PeerJS), messenger, inbox |
| p27 | fun hub: 6 games (snake, 2048, flappy, memory, tic-tac-toe, brick), movies, anime, 12 FM radios |
| p28 | in-app browser: tabs, bookmarks, history |
| p29 | city feed: posts, chat, translator, FX rates |
| p30 | bazaar: P2P marketplace, escrow-style orders |
| p31 | community: blood donors, SOS broadcast |
| p32 | khata: shared ledger with net balances |
| p33 | health: real OSM clinics, first aid |
| p34 | tools: QR studio + scanner |
| p35 | stay: OSM hotels, QR passes |
| p36 | academy: licence mock test (25 Qs), courses |
| p37 | sports: scores, grounds |
| p38 | market: FX/crypto/gold/fuel watch |
| p39 | vault: PIN-locked secrets |
| p40 | gov: Sarkar services directory |
| p41 | hub3 wiring |

## SageX edition v4.0–v4.1 (p42–p53)
| Part | Features |
|---|---|
| p42 | NPC engine: 12 Nepali personas, 40-intent classifier, memory, jailbreak/abuse-safe, typing simulation — zero API |
| p43 | Date: swipe cards, match, persona chat |
| p44 | Kathmandu Live: public group chat, 20 AI locals, mentions, reactions |
| p45 | Social: feed, reels grid, watch, WebAudio music player + visualizer |
| p46 | AI Studio: image/text/music/video generators, gallery, BYO-API keys (OpenAI, Gemini, Groq, Pollinations, Stability, custom), Sage+ plans |
| p47 | SageX: Apple-style scroll website (reveal, sticky strip, count-ups, parallax, SVG draw) |
| p48 | hub4 wiring |
| p49 | beauty pass: gradient tiles, glass sheets, glow accents, bubble chats |
| p50 | role select at onboarding (5 roles) |
| p51 | responder MDT console: SOS dispatch, accept/resolve, history |
| p52 | BIZ role entry |
| p53 | role wiring, emergency tile, SOS→dispatch feed |

## Aura edition v4.2 (p54–p59)
| Part | Features |
|---|---|
| p54 | **AURA** — AI brain: Gemini chat (BYO free key, visible settings), voice talk (speech synthesis) & listen (recognition), eyes (camera + screen share → frame → Gemini vision), watches clicks/screens, stuck detection (45 s idle / errors → proactive help), offline rule-based guide, command driver: open/back/drawer/theme/wallet/fx; anime SVG avatar with blink/talk/glow/aura-ring |
| p55 | **FX** — ambient effects on one canvas: snow, rain, fire, lightning (+flash+vibrate), magic sparkles; seasonal auto (winter snow, monsoon rain, Tihar embers); 3D press-tilt on tiles; tap sparkle bursts; FAB switcher |
| p56 | **Arcade** — 6 new games: Whack-a-Momo, KTM Runner, Pong vs AI, Space Defense, Mini-Mines (flag on long-press), Word KTM; shared high-score board |
| p57 | **Apps** — Notes (search/pin), Calculator (guarded eval), Pomodoro (work/rest ring), Voice memos (MediaRecorder), Torch (+strobe), Converter (incl. tola/ana) |
| p58 | **Discover** — Apple-style 3D scroll showcase: rotating 3D phone, parallax orbs, sticky horizontal 3D card strip, IO reveals, count-up stats, SVG draw, starfield canvas |
| p59 | hub5 wiring: 4 new tiles (AURA, Discover, Arcade, Apps), drawer rows, assistant intents, version strings |

## Aura brain edition v4.3 (p60–p61) — NEW
| Part | Features |
|---|---|
| p60 | **BRAIN** — the offline scripted AI (no API needed): 40 intents in Nepali + English, romanized-Nepali normalizer, multi-turn slot filling that drives the real app ("malai ride book gari dey" → "kata jane?" → "thamel" → fare → "ha" → Rider.order() books the trip; "malai momo khana man chha" → real restaurant cart), live-data replies (weather via met.no, BS date, wallet balance), FX/theme/navigation by voice, persona chat opener, human-like randomized replies + offline chitchat fallback; **always-listening wake mode** (opt-in 🎧 toggle: mic stays on, command-gated, auto-restart); Gemini fallback for unmatched inputs (default gemini-2.5-flash; old models auto-upgrade; any model name typeable) |
| p61 | **NavFix** — grip drag-to-close on every sheet (home sheet swipes/taps down to reveal the full map), floating "⌂ home" pill to reopen the dashboard, and the full **Android/system back chain** (module → live map → drawer → sheet → screen → home) with history-balanced push/consume |

## Cross-cutting
- Android WebView APK pipeline (`scripts/build_apk.sh`, versionCode **12**, signed with `scripts/zride.keystore`)
- Test suites: `test_v35.sh` (31), `test_v4.sh` (44), `test_v42.sh` (33), `test_v43.sh` (39) — all green, zero console errors on fresh boot
- Design references: `app/design/ref_home42.png`, `ref_aura42.png`, `ref_fx42.png`, `ref_discover42.png`
- De-demo sweep (`scripts/dedemo_sweep.py`) keeps user-facing text product-grade
