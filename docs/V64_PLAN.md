# Zride v6.4.0 — "ZARA AWAAZ" (the voice release)

Boss report: "zara is not working as expected, not able to reply so many things, low
intelligence, no human-like response, can't hear ai speaking, add more ideas/features/tools,
plan first, then push github + deploy cloudflare."

## 0. ROOT CAUSES FOUND (live-tested on zride.pages.dev, 2027-01-01)

| # | Finding | Evidence | Fix |
|---|---------|----------|-----|
| R1 | **Proxy 500 on missing `model`** — the Pages Function forwards the body as-is; a body without `model` makes bigmodel.cn crash with a Java NPE (`Cannot invoke String.toLowerCase() … getModel() is null`) | `curl -X POST zride.pages.dev/api/brain/chat/completions` → 500 | worker injects `"model":"glm-4.5-flash"` default |
| R2 | **Pollinations fallback is DEAD** — `text.pollinations.ai` now answers **403 FORBIDDEN** (needs a key); `gen.pollinations.ai` → 404. Every "last resort" reply silently fell through to the old scripted v4.2 brain → robotic answers → "anyone can find out it's ai" | curl 403/404 | replace with a smart on-device **ZARA-Lite** fallback (joke/shayari banks, DDG+Wikipedia extractive answers, real task handling via BRAIN) |
| R3 | **`[[TTS:]]` block often missing** — GLM ignores the hidden-voice-line instruction about half the time (`ZB.lastTTS = null` in live test), so voice depends on a *second* LLM call (`toDev`) that itself fails when GLM is busy → **silence** | live test: `"tts":null` | enforce rule at top AND end of system prompt + local romanized→Devanagari **transliterator** as offline fallback (voice must never go silent) |
| R4 | **Voice priority bug in APK** — `ZARA.speak()` prefers web `speechSynthesis` when the WebView exposes *any* voice, but WebView speech is often silent (no audio pipeline); the native `ZAndroid.tts` (which works, ne-NP→hi-IN) is skipped | code path in p76 `speak()` | if `window.ZAndroid` exists → **always** native TTS first |
| R5 | **Voice off for upgraders** — `voice:true` default only applies when `auraCfg.voice === undefined`; users upgrading from v5.x keep `voice:0` forever → "i still can't hear ai speaking" | `AURA.cfg()` logic p54 | one-time migration forces voice ON (flag `zv64voice`), user can still mute after |
| R6 | **Busy-lock chatter** — a 2nd message during a running goal hits "brain is busy", then retries with 3.5 s sleeps; up to ~46 s before the dead fallback (R2) → feels like "not able to reply" | ZB.chat loop p73 | serialize chats with a FIFO queue + cut chatTries 3→2 + shorter waits |
| R7 | **Empty content with deep thinking** — `max_tokens:900` with `thinking:enabled`; reasoning can eat the budget → empty `content` → extra "stop acting" LLM round-trip | _call() | bump deep maxTokens to 1500; empty-content → one retry with thinking disabled |
| R8 | **Reply quality** — replies are long, self-describing ("Zride ko AI sathi"), Hindi leakage ("sab kuch"), repeated "Hajur" — reads like a chatbot. Mic language `en-IN` (misses Nepali) | live replies | persona v2 with 6 one-shot examples, anti-AI-phrase blocklist, shorter texting style, temperature 0.72; ears default `ne-NP` |

## 1. BRAIN RELIABILITY (p73) — she must reply, always

- `llm()`: busy sleep 1.2 s→0.8 s; if ALL models cooled down, clear cooldowns once (never a dead brain).
- `_call()`: `maxTokens` 900→1100 (deep 1500). If `content` empty AND no tool_calls AND no reasoning text → throw (chain moves on). If only `reasoning_content` has the answer → return it as content.
- `chat()`: 2 patient attempts (was 3), 1.5 s pause; then **ZB.localReply()** (new, replaces dead Pollinations):
  - real intents (ride/food/wallet/…) still go through `BRAIN.handle` (it performs REAL app actions offline);
  - questions → DDG instant answer + Wikipedia snippets → 2-line extractive answer (no LLM needed);
  - jokes/shayari/compliments → on-device banks (60+ lines, romanized + Devanagari + English);
  - always a charming "GLM aile busy xa, 30 sec pachi pheri — tara ma yeta nai xu" line, never a dead end.
- Chat queue: `ZB.q` serializes incoming messages (FIFO). "stop" interrupts the current run.
- `histTurns` 8→10 (longer memory), mood keeps ticking.

## 2. PERSONA v2 — human, funny, never robotic (p73 `sys()`)

- 6 one-shot examples (2 romanized, 2 Devanagari, 2 English) instead of abstract instructions.
- HARD BAN list: "as an AI", "I cannot", "sure!", "certainly", "sab kuch" (Hindi), repeated
  "Hajur" openings, describing herself unprompted, formal paragraphs.
- Style: 1–4 short texting lines, lowercase-leaning, "la/ni/xera/feri", ONE emoji max,
  a question or reaction back. Comedy: light roast + dramatic exaggeration + momo analogies.
- [[TTS:]] rule appears in the FIRST paragraph AND the FINAL CHECK (models obey the last instruction best); app-side scrubber hides any leaked block.
- If asked "are you AI/bot": playful dodge, never clinical, never break character.

## 3. VOICE — ZARA AWAAZ (p76/p74/MainActivity)

- Native-first: `ZAndroid.tts` ALWAYS first inside the APK (WebView speech is unreliable); web keeps the v5.2 picked-voice engine + gesture unlock.
- Migration: one-time force `voice:1` for upgraders + toast.
- `toDev()` offline fallback: **local romanized→Devanagari transliterator** (table + syllable rules, ~150 lines) when GLM can't convert — voice survives GLM outages.
- Per-bubble 🔊: tap any ZARA message to hear it.
- Voice self-test: first chat open shows "🔊 Tap to hear ZARA" chip (primes audio + proves device TTS).
- **Talk mode (hands-free)**: 🎙️ toggle — continuous loop hear→think→speak→hear.
  Web: SpeechRecognition `ne-NP` (auto-fallback `en-IN`), auto-restart, paused while she speaks.
  APK: loops `ZAndroid.speech()`; new bridge `ttsStop()` for barge-in (stops TTS when user speaks).

## 4. NEW TOOLS & FEATURES — new part `p79_awaaz.html` (~24 tools → 150+ total)

ZARA BRIEFING (flagship): "Good morning sathi!" digest — weather + BS date/festival +
top news + your rashi + agenda + one joke, composed by GLM, **spoken aloud**, card on home,
tool + terminal command `briefing` + ZARA can be asked "mero briefing deu".

Love & fun: joke.random (bank+LLM), shayari.generate, love.pickup, name.meaning,
dream.meaning, tarot.read, lucky.today, dare.party (truth-or-dare pack), quiz.nepal (10-Q GK quiz).
Nepal utility: rasifal.today (12 rashi, cached per day), fm.radio (radio-browser.info Nepali
FM + in-app player sheet), blood.donor (register/search local registry), room.khoj (rental
listings + post), job.khoj (jobs + post), tutor.khoj (tuitions), gold.rate + cricket.live
(honest LLM+web answers with "offline check" disclaimer), convert.nepali (ropani/aana/dhur ↔ m², mana/pathi).
Productivity & safety: habit.track (21-day streaks), split.bill, alarm.zara (ZARA voice
alarm line), notes.summarize, password.gen, ice.card (blood type/allergies/contacts, shown in SOS).

All new tools registered in `ZB.tools` (MCP manifest picks them up automatically) + ZB.go
navigation entries + tools UI cards.

## 5. WORKER (_worker.js)

- Parse body; inject `"model":"glm-4.5-flash"` when missing (R1 fix), keep everything else identical.

## 6. VERSION + TESTS + SHIP

- Version `6.4.0 "ZARA AWAAZ"`; APK versionCode **27**; MainActivity `version()` → 6.4.0, +`ttsStop()`.
- `scripts/test_v64.sh`: all v63 checks + model-inject, ZARA-Lite fallback, transliterator,
  talk-mode wiring, voice migration, 24 new tools present, briefing tool, no dead pollinations URL.
- Build → check_js → local browser flows (incl. live GLM round-trips in all 3 scripts).
- APK 27 build+sign, Cloudflare deploy (script), GitHub push, docs + NEXT_SESSION_PROMPT update.
