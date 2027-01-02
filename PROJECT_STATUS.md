# PROJECT STATUS — Zride v6.7.0 (FULL POWER)

> Latest: **v6.7.0** (2027-01-02) — boss: "our ai still has too many bugs; check and test text
> chat, voice call, video call, screenshare work without any bugs or errors; ai cant send
> long messages, it must have limited context — make ai use its max power full intelligence
> and should work with all its features and capabilities" — ALL FIXED AND TESTED.
>
> **ROOT CAUSE FOUND (the real "bugs")**: the free GLM key hit **1302 rate-limit waves** —
> 1302 was NOT in any busy pattern, so a single 1302 killed the whole call/cupid chain and
> text chat took 30s. Now: 1302/429/速率限制 are BUSY everywhere (worker + client), the
> worker boxes a rate-limited rung for only 25s and keeps moving, the fast lane takes a
> 900ms-breathed second pass at the calm pool, calls (brainLine) and Cupid fall back to the
> patient ladder instead of dying, a client pacing gate (450ms) stops burst stampedes, and
> **vision frame-hashing skips unchanged frames entirely** (a video/screen call used to burn
> the whole per-minute API cap alone: 12 vision calls/min + chat + smallTalk).
>
> **FULL POWER (p73 v4)**: `needDeep()` 3-way classifier — casual banter → fast lane (human
> speed); **'long'** asks (story/essay/steps) → 3400-token budget with thinking OFF (words,
> not CoT — 20s faster); **'deep'** asks (explain/why/plan/math/code) → reasoning ON +
> 3400 tokens. `finish_reason:'length'` auto-retries with a tripled budget — **a reply is
> never cut mid-sentence again**. Long replies MERGE into ~800-char bubbles (22 sections →
> ~6 full bubbles, zero content dropped — v6.6 silently dropped anything past 3 bubbles).
> Tool results feed the brain at 3500 chars (was 1200), history 16 turns, maxSteps 12,
> vision descriptions 800 tokens (was 300), timeout 30s.
>
> **CALL FIXES (p78/p76)**: typed messages now BARGE-IN while she talks; smallTalk waits
> 22s + stays out while a reply is pending + speaks the user's language (no more "silent
> for a whole hour!" in English); the vision "SAME" no-change word leaked as "Same!"/"SAME…"
> and got SPOKEN — now hard-normalized; screen-share mode shows the honest "sharing" banner
> + live labels; hangup-before-pickup no longer logs a garbage duration; [[DO:]] app control
> works in voice/video calls too, not just screen share; Nepali-only ban (no TUMI/AAP) on
> calls; Cupid personas retry through waves before falling back to scripts.
>
> Tests: **test_v67.sh 58/58 GREEN** (static + worker harness + browser + live GLM casual
> chat + COMPLETE long-form story + voice call answered mid-wave + hangup, zero console
> errors). APK **32/6.7.0**.

# PROJECT STATUS — Zride v6.6.0 (HUMAN BRAIN)

> Previous: **v6.6.0** (2027-01-02) — boss: (1) "AI is not like a human, reply just like u"
> (2) "realtime voice/video/screen calls still not realtime" (3) "dating boy/girl personas
> must be undetectable" — ALL DONE and verified live.
>
> **FAST BRAIN** — the robot-feeling killer was LATENCY: the worker now runs **latency-aware
> routing** (per-isolate health map: EWMA ms + failure count per upstream|model, 90s box on
> sudden slowdown, unknown≈4.5s) so the calm z.ai `glm-4.6v` pool (~0.3s live-tested) answers
> FIRST instead of last; `?lane=fast` = 9s fail-fast + straight-to-calm-pool when the
> requested model is boxed; `X-ZBrain-Upstream/-Model/-Ms/-Lane` headers on every round-trip.
> Client `_fastLane()` (proxy `?lane=fast`, 12s cap, one pass); `_chatOne` attempt 1 = fast
> lane with deep thinking OFF (reasoning burned 20s+/reply and emptied the token budget);
> `ask()`/`toDev()` on the fast lane too. **Live-verified: chat 1.5–4.3s round-trips.**
>
> **HUMAN BRAIN v3 (p73)** — persona rewritten with a real life (Trichandra BBA 3rd year,
> Chabahil home, Ama/Bauji/little brother Aayush, momo nights, TU exams), hour-aware
> "RIGHT NOW" life, 7 few-shot conversations (multi-bubble texting, teasing, opinions,
> "are you a bot" humor, caring-when-sad); replies arrive as TEXT in **1–3 bubbles**
> (blank-line split) with typing dots + human pacing (p76); memory up: histTurns 10→16,
> AURA chat 24→80 msgs, plus a **rolling relationship summary** (≤40 words, fast lane,
> every 12 user msgs) injected into `sys()` — she remembers your name, likes and plans.
>
> **APK REALTIME FIXES** — `onPermissionRequest` now GRANTS camera+mic (WebView's silent
> default-DENY was why video calls never opened the camera); CAMERA/RECORD_AUDIO asked at
> startup independently; **MediaProjection screenshare bridge** — `ZAndroid.screen()` +
> ScreenService FGS captures 720px JPEG frames every 3s → `ZARA._screenFrame(b64)` feeds
> the same vision pipeline the web uses (WebView has no `getDisplayMedia`); `file://`
> origin kept so upgraders keep their localStorage.
>
> **AICALL v6.6** — brainLine on the fast lane; human fillers after 2.3s of silence
> ("hmm ek second…" in all 3 scripts, spoken without polluting call history); the ZARA call
> persona carries her real life now. **CUPID v6.6** — stable backstories per persona
> (`LOVE.life`, persisted in `DB.cupid.lives`, "never contradict it"), never-break-character
> few-shots (playfully offended when accused), voice notes (🔊/🔇 `chtSpeak`), 📞/📹 call
> buttons find CUPID_EXTRA personas too (p66 fix).
>
> Tests: **`test_v66.sh` 83/83 green** (static + worker harness + browser + live GLM
> chat/call/rel-memory), `test_worker_v66.mjs` green, test_v652 regression 21/21.
> APK **31/6.6.0** (789K, ScreenService in dex) — live `zride.pages.dev/Zride.apk`
> byte-identical to the build. Deploy verified: health `v6.6`, fast + std lanes answering.

# PROJECT STATUS — Zride v6.5.2 (STUCK-SCREEN BUGFIX, hardened)

> Previous: **v6.5.2** (2027-01-01) — the boss reported the AURA stuck-screen bug AGAIN on the
> v6.5.0 APK ("tapping the AURA icon → screen can't be clicked or swiped"). The v6.5.1 web fix
> (the `_fsIn` re-entrancy guard + ONE true close path) was never in the installed APK, so the
> phone still froze. v6.5.2 makes the whole class of bug impossible and ships it EVERYWHERE:
> **(1)** avatar-drag **pointercancel** cleanup — a touch-scroll takeover used to leak a window
> `pointermove` listener that dragged the avatar with every later touch; **(2)** **auto-heal
> watchdog** every 1.2s — a leaked `body.auraFsLock`, a hidden `fs` overlay, or a jammed
> `_fsIn` is stripped automatically, so the app can never stay frozen no matter what code
> path, crash, or Android lifecycle event happens; **(3)** the **Android BACK button now closes
> the AURA overlay** (and the Z-Brain console) instead of backgrounding the app — the escape
> hatch; **(4)** APK **versionCode 30** rebuilt with all of it.
>
> Session also recovered the lost local tree: the local clone was still at v5.2 while the
> remote already had the full v6.x history — now on the canonical tree (remote part names
> p76_zaralive / p78_zlive / p79_awaaz). The local v6.5.1 recovery was verified
> **byte-identical** to the deployed build before rebasing. Deploy verified live: worker
> health OK, GLM busy-ladder answers on every free model (4.7→4.5→4.6v). Test suites:
> test_v652.sh 30/30 green (static + phone-viewport browser), test_v651.sh 30/30,
> worker harness 6/6. Previous: v6.5.1 (below) — the original recursion fix.

# PROJECT STATUS — Zride v6.4.0 (ZARA AWAAZ — the voice + reliability release)

> Latest: **v6.4.0** (2027-01-01) — "my AI is not able to reply to so many things, low
> intelligence, can't hear her speak" → root-caused, fixed, and shipped with a 25-tool bonus.
> Live-tested evidence for every fix is in `docs/V64_PLAN.md` §0.

## What was actually broken (all found by probing the LIVE site)

| # | Root cause | Fix |
|---|---|---|
| R1 | Pages proxy forwarded bodies without a `model` field → bigmodel.cn NPE (**500**) | `_worker.js` injects `glm-4.5-flash` default + model allowlist |
| R2 | **Pollinations (the last-resort brain) is dead** — 403 "Classic text isn't available from your region" | replaced by **ZARA-Lite**: on-device banks (jokes/shayari/smalltalk in 3 scripts) + DuckDuckGo/Wikipedia extractive answers + real app intents via BRAIN — she replies even with zero network |
| R3 | GLM ignored the `[[TTS:]]` voice-line instruction ~half the time (`lastTTS:null`) → voice depended on a second GLM call that also failed while busy → **silence** | rule enforced at prompt TOP+BOTTOM + offline **romanized→Devanagari transliterator** (`ZB.translit`, ~90 word dictionary + matra rules) as the final fallback — the voice chain can never go silent again |
| R4 | In the APK, `ZARA.speak()` preferred web `speechSynthesis` when the WebView exposed *any* voice — but WebView speech is usually silent → **native tts() (which works) was skipped** | native `ZAndroid.tts` ALWAYS first inside the APK |
| R5 | Upgraders from v5.x carry `voice:0` in saved settings — "voice on by default" only applied to fresh installs → **"i still can't hear her"** | one-time migration forces voice ON (`v64voice` flag, user can mute after) + 🔊 self-test chip on first chat open |
| R6 | A 2nd message while one was processing hit "brain is busy" → retry loop with 3.5 s sleeps → up to ~46 s silence | **FIFO chat queue** (`ZB.cfg.q` + `_drain`) — messages wait their turn, never rejected |
| R7 | `max_tokens:900` with thinking enabled → reasoning ate the budget → **empty replies** → extra "stop acting" LLM round-trip | deep maxTokens 1500 + empty-content retry with thinking off + in-run nudge |
| R8 | glm-4.7 on a 10-min timeout-cooldown got skipped even though it was only *busy* (1305 fails in ~120 ms and is transient) | **busy sweeps**: a failed sweep forgives cooldowns, breathes 2.5 s, sweeps again (chats: 3 sweeps) + cooldown 10 min → 3 min |
| R9 | Replies sounded robotic: self-describing, "Hajur" spam, Hindi leakage ("sab kuch"), 4-line formal paragraphs | persona v2: 6 few-shot texting examples, HARD BANS list, "react first, tease lightly, THEN help", temp 0.72, mic default `ne-NP` |

## New in v6.4.0 — ZARA AWAAZ (78th part `p79_awaaz.html`)

- **🎙️ TALK mode** — hands-free conversation loop: hear (continuous ne-NP recognition /
  Android RecognizerIntent) → think (ZARA) → speak (Devanagari) → hear again. Tap any ZARA
  bubble to hear it again; MainActivity got `ttsStop()` + an utterance-done → `ZARA._spoken()`
  bridge so the loop flows naturally; barge-in friendly.
- **ZARA briefing** (flagship) — "suprabhat sathi!" card on home: weather + BS date/festival +
  news flash + reminders + a joke, composed by GLM and SPOKEN aloud; also a tool + terminal cmd.
- **160 tools** (was 135): rasifal (12 rashi, cached daily), FM radio (real Nepali stations from
  radio-browser with an in-app player), blood donors (register/search), room/job/tutor khoj
  boards (seeded + user posts), Nepal quiz (GLM-generated + fallback bank), habits (streaks),
  bill splitter, ZARA voice alarm, lucky today, tarot/dream/name, gold rate, cricket,
  Nepali land units (ropani/aana/dhur ↔ m²), password generator, notes summary, ICE card.
- APK versionCode **27** / 6.4.0; `test_v64.sh` **64/64 green** (incl. live GLM round-trips).

## Stack (unchanged)

Single-file `app/index.html` (78 parts, ~2.5 MB) + Cloudflare Pages + `_worker.js` GLM proxy
(`/api/brain/*`, key server-side) + Android WebView APK (ne-NP TTS + speech bridge).
Free models: `glm-4.5-flash` / `glm-4.7-flash` + `glm-4.6v-flash` (vision).

## Next ideas (not done)

True multi-user rooms need a signaling backend (Durable Objects); live FM streams can break —
radio-browser refresh handles most cases; dating gallery photos use pollinations image URLs
(text API is dead, image endpoint still worked at last check — watch it).
