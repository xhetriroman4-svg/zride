# ZRIDE v6.5.0 — "ZARA REALTIME" — detailed implementation plan

Boss ask (this session): "text chat, voice call, video chat, screenshare realtime with ai is not
working, it only feels like demo… voice call — listen to what user says and respond, if user speaks
while ai is talking pause speaking then listen, only after user finishes talking then ai should
talk… screenshare — ai connected to voice call first with all its features then share screen at
realtime so ai can talk, see, hear, control realtime… aura doesn't seem to work like ai, feels
offline — test the GLM API, fix until perfect… remove offline ai, gemini api settings and others
not needed… remove all the speaking voices already created (i only hear english / things i didn't
want)… instead a real human-like GIRL voice guide reading full Nepali script, e.g. on first open:
'Namaste, Zride app ma tapailai welcome xa, aba naya account banaunako lagi tapaiko number type
garnush'… and guide at every part of the app… then more ideas, tools, features, capabilities."

---

## 0. GLM API — root cause found by live testing (2027-01-02)

Direct probes against both upstreams with our key:

| combo | result |
|---|---|
| bigmodel / glm-4.5-flash | 1305 busy (fluctuates — OK 10 min later) |
| bigmodel / glm-4.7-flash | 1305 busy |
| z.ai / glm-4.5-flash | 1305 busy (fluctuates) |
| z.ai / glm-4.7-flash | **works intermittently** (first probe OK, later busy) |
| z.ai / glm-4.6v-flash (vision pool) | **works reliably, even for text-only + tool calls** |
| bigmodel / glm-4.6v-flash text-only | **works** |
| glm-4-flash / glm-z1-flash / glm-4.5v-flash | 1211 unknown model |
| glm-4.5-air | 1113 not free |

Conclusion: every free text pool 1305s ("访问量过大") in waves; the 4.6v pool is calm.
Fix = **server-side failover in the Pages Function** (fast retries, no client round-trips):

1. Try requested model @ z.ai → on 1305/timeout try same model @ bigmodel (and back once).
2. Text models only: if both upstreams are 1305 for 4.5/4.7, fall back to **glm-4.6v-flash**
   (free vision model that also answers text + tools) on both upstreams.
3. Response headers `X-ZBrain-Upstream` / `X-ZBrain-Model` show what served it.
4. Client keeps its endpoint×model sweep — now almost never needed.
5. Verify loop: 6 consecutive live curls through the deployed proxy must be ≥5/6 green before ship.

## 1. TEXT CHAT (ZARA) — real online AI only

- AURA/ZB chat path: **GLM only**. Remove: ZARA-Lite on-device banks, DDG/Wikipedia extractive
  answers from the chat path, BRAIN.handle scripted fallback, Pollinations mentions, Gemini
  key/model settings (AURA settings screen rebuilt), Gemini provider in AI Studio BYO list.
- When GLM truly fails (all sweeps): ONE honest line in the user's language
  (np/ro/en via ZB.lang) — "GLM servers all busy, try again in a moment" + sub
  'ZARA · connection issue ⚠️'. No fake offline answers, ever.
- Persona v2 (few-shot + hard bans + language mirror + comedy) stays; latency: deep thinking on
  first call only (v6.4 behavior) + the new proxy makes the first call succeed immediately.

## 2. VOICE CALL (AICALL 'voice') — detailed behavior prompt

State machine: `IDLE → CONNECTING → LISTENING → THINKING → SPEAKING → LISTENING → …`

1. LISTENING — mic open (web: continuous SpeechRecognition ne-NP→hi-IN→en-IN; APK: invisible
   native SpeechRecognizer loop, partial results streamed to JS). Status pill "🎧 सुन्दै…".
2. User finishes (final transcript) → THINKING ("🤔 सोच्दै…") — one GLM call with call history +
   last-vision context, max 220 tokens, thinking disabled, persona sys() (mirror language,
   short spoken lines, no emoji, comedy but caring).
3. SPEAKING ("💬 बोल्दै…") — reply is spoken as **full Devanagari Nepali** through the female
   ne-NP voice (romanized replies converted via ZB.toDev → transliterator chain). Sentence-level:
   long replies are split and spoken in order, state stays SPEAKING until the last sentence ends.
4. **BARGE-IN (web)**: recognition stays ON while she speaks. Interim result arrives:
   - normalize both (lowercase, strip punctuation/spaces);
   - if interim ⊆ spoken-line → it's her own echo from the speaker → ignore;
   - else (≥5 chars, grows on next event) → **INTERRUPT**: `speechSynthesis.cancel()`,
     speaking=false, status "🎧 सुन्दै…", she stays silent until the user's final transcript
     arrives, then THINKING → SPEAKING. She may acknowledge the interruption ("ho ho, bhanus!").
5. **APK**: no partial-mic during TTS (speaker echo would false-trigger) → half-duplex:
   while she speaks, a big "tap ⏹ to interrupt" affordance is shown; tapping stops TTS and opens
   the mic instantly; otherwise the mic re-opens automatically when TTS ends (utterance bridge).
6. Mute / hangup / timer / wave visualizations as before; auto "keep-alive" line only if the
   user is quiet >25s, max once per call.

## 3. VIDEO CALL (AICALL 'video') — she SEES you while talking

- Voice loop of §2 unchanged (mic stays on, barge-in active).
- Camera (front) frame captured every 4.5s (+1.5s after connect): 448px JPEG → glm-4.6v-flash
  → "react with ONE short line, or SAME if nothing changed" → spoken through the same queue,
  never while she's already speaking (queued or dropped if busy).
- The latest vision description is injected into every THINKING call ("what you currently see").
- Camera off → still a voice call; PiP shows "you".

## 4. SCREENSHARE CALL (AICALL 'screen') — voice call FIRST, then eyes, then HANDS

1. Entering screen mode starts from the full voice call of §2 (ears + brain + voice).
2. getDisplayMedia (12s permission timeout) → her vision tick every 4.5s as §3, banner
   "🖥 screen live — ZARA is watching".
3. **CONTROL**: while screen-sharing, her sys() gains:
   "The app itself is your body. If the user asks you to open/show/go to something in the app,
   end your spoken line with a tag [[DO:target]] where target is one of: wallet, food, ride,
   home, chat, cupid, live, tools, jobs, settings, profile, back. The app executes it instantly."
   The app parses the tag → ZB.go(target) → the shared screen visibly navigates while she
   talks ("here, I opened your wallet 🙃"). Tag stripped from the caption; a "⚡ opened X" chip
   is logged in the call chat. Destructive actions stay blocked (ZB.go whitelist already).
4. If getDisplayMedia is unavailable (APK WebView) → honest message + fallback to camera mode.

## 5. VOICE PURGE — every existing unwanted speaking voice removed

- p06 rider events (ride_booked / ride_accepted / trip_start / trip_done) → voice OFF
  (toasts + UI remain).
- p70 ZRv5: dashboard intro, account walkthrough, per-tile hint voices, toast→voice map,
  bus 'say' listener → REMOVED. Kept: the TTS engine (pick/unlock/speak), avatar, FXSQ, bubble UI
  (repurposed by the guide).
- p73 reminders / p75 timer: voice removed, toast + ping remain.
- ZARA chat replies + AI calls + the new GUIDE keep speaking (that's the wanted voice).
- Result: the ONLY voices in the app are (a) ZARA answering you, (b) ZARA on a call,
  (c) the Nepali girl guide.

## 6. NEPALI GIRL GUIDE (new part p80, ZGUIDE) — full Devanagari scripts

- Voice: APK → ZAndroid.tts (ne-NP female, pitch 1.1); web → ZRv5.voice female ne-NP→hi-IN.
  ALWAYS full Nepali Devanagari text (no English lines, no romanized).
- Caption bubble (zaraBubble) shows the Devanagari line + avatar so the text is readable.
- `DB.settings.guideVoice` toggle (default ON) — switch lives in ZARA settings; long-pressing
  the avatar toggles it too.
- One-time-per-key memory (DB.guide.said) so each part is explained once, never spammy.
- Script map (first open → whole journey), e.g.:
  - welcome (exact boss line): "नमस्ते! ज़राइड एपमा तपाईंलाई हार्दिक स्वागत छ। अब नयाँ खाता
    बनाउनको लागि तपाईंको फोन नम्बर टाइप गर्नुहोस्।"
  - otp: "कोड तपाईंको फोनमा पठाइएको छ — कोड टाइप गरेर अगाडि बढ्नुहोस्।"
  - choose role / dashboard / ride / food / wallet / chat with ZARA / live call / cupid /
    bazaar / khata / jobs / arcade / settings — one warm 1–2 sentence Devanagari line each
    (~20 lines), fired on first visit to that part.
- `ZGUIDE.stop()` when a real AI call starts (never two voices at once).

## 7. NEW TOOLS / FEATURES (160 → 167)

1. `live.call` {mode voice|video|screen} — ZARA starts a realtime call for you (tool-callable).
2. `live.hangup`.
3. `guide.explain` — ZARA explains the current screen out loud (Devanagari).
4. `camera.translate` — point the camera at any text → vision extracts it → Nepali translation,
   shown as a card + spoken.
5. `math.snap` — camera → equation → step-by-step solution.
6. `mood.camera` — "ma kasto dekhchhu?" — friendly roast-compliment from the vision model.
7. UI: call state pills (🎧/🤔/💬), tap-to-interrupt on APK, ⚡chips for [[DO:]] actions.

## 8. CHAT UI — fullscreen + responsive

- #auraChat.fs hardened: position fixed inset 0, 100dvh + fallback, !important wins over the
  base clamp rules, body scroll-lock, safe-area padding, ≥16px inputs (no zoom-on-focus).
  Opening the chat via avatar/hub always goes fullscreen on phones (<768px).

## 9. RELEASE

- Version 6.5.0, versionCode 28, model info strings updated.
- tests: `LIVE=1 bash scripts/test_v65.sh` — static grep suite + browser suite + live GLM
  round-trips (chat + vision + call sys) + guide/purge checks; keep v64 suite green where
  still valid (updated where the offline brain was intentionally removed).
- push GitHub → deploy Cloudflare → curl the live proxy 6× → VLM spot-check screens
  (call overlay, guide bubble, settings) → rebuild APK 28 → update docs + NEXT_SESSION_PROMPT.
