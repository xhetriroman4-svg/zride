# PROJECT STATUS — Zride v6.5.2 (STUCK-SCREEN BUGFIX, hardened)

> Latest: **v6.5.2** (2027-01-01) — the boss reported the AURA stuck-screen bug AGAIN on the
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
