# Zride — Super-app Roadmap v6.2 (researched ideas)

What the app+AI already have: 127 brain tools (rides, food, bazaar+messages, wallet, chat, FX/AQI/quakes/news/wiki,
camera/screen vision, QR, calendar, automations, plugins/MCP, terminal), ZARA persona with language mirroring
(romanized Nepali default), deep thinking, mood engine, full-screen responsive chat. Below: the next super-app
moves, ordered by value/effort. The AI-first ones need only new TOOLS (p75/p76 pattern), not new screens.

## A. AI-first features (tools only — fastest wins)
1. **AI travel planner** (`travel.plan {days, budget}`) — itinerary from POIs + tours + weather + BS calendar
   festivals; saves as a trip card; ZARA narrates it.
2. **AI study buddy** (`study.explain` done → add `study.quiz {topic}` — quiz + score + XP via GAME.award).
3. **AI diary + mood history** (`diary.write/read` done → mood-over-time chart in the console Memory tab).
4. **Voice journal** — `files.pick`/mic → transcribe (ASR bridge in APK) → diary.write.
5. **AI chef** (`food.recipe {ingredients}`) — "make from what's in your kitchen" + bazaar shopping list.
6. **AI health buddy** (`health.symptoms {text}`) — triage-style advice + nearest clinics (health screen data),
   with clear "not a doctor" honesty.
7. **Smart recharge/data reminder** — automation template: wallet low + month end → top-up nudge.
8. **AI translator camera** — camera.see + translate tool chained: point at a sign → Nepali/English speech.
9. **Radio DJ hour** (`radio.dj` done → scheduled automation + funny station IDs between tracks).
10. **AI complaint letter** (`gov.letter {topic}`) — draft formal Nepali letters for the Gov Desk module.

## B. App features (new screens/sheets)
1. **ZRIDE WORLD sync** (docs/SUPER_APP_PLAN.md) — real P2P: MQTT presence + PeerJS calls already vendored.
2. **Offline wiki pack** — download top-200 Nepal articles into DB (wiki tool then works fully offline).
3. **Coins marketplace** — spend Zride Coins on vouchers (wallet already tracks coins).
4. **Safety corridor** — live trip share link + "watch me walk home" mode with check-ins (SOS exists).
5. **Nepali keyboard helpers** — transliteration tool in Notes (romanized ↔ Devanagari, offline).
6. **Weather on the map** — AQI pins on LIVEMAP (data already fetched).
7. **Tours with AR compass** — POI camera overlay for the walking tours module.

## C. Persona / brain (v6.3 candidates)
1. **Streaming replies** (SSE) — answers feel instant, word reveal becomes real streaming.
2. **ZARA voice as default ears** — always-listening wake word "ZARA" (Web Speech has no wake word; do a
   3-second-press shortcut + APK native hotword later).
3. **Long-term memory graph** — facts + diary + activity → weekly "ZARA remembers" digest message.
4. **MCP out** — expose the app's tools to desktop MCP clients through a local relay (needs a server; the
   Pages Function could host a read-only manifest endpoint).
5. **Multi-ZARA moods** — morning/evening personas (energy engine already exists; add greeting variety).

## D. Quality
1. Real-device APK test (speech bridge, TTS, camera, latency).
2. E2E suite grows per feature; keep every suite green before shipping.
3. Latency: sticky model + cooldowns already in; add response cache for identical asks.
