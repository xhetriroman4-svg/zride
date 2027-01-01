# ZRIDE — PROJECT STATUS
Live: https://zride.pages.dev · APK: https://zride.pages.dev/Zride.apk · Repo: xhetriroman4-svg/zride

## v6.5.0 "ZARA REALTIME" (APK 28, versionCode 28) — CURRENT
Boss ask: realtime text/voice/video/screenshare with the AI (not a demo), test+fix the GLM API
until perfect, remove offline AI + Gemini settings, remove ALL old speaking voices, add a real
human-like NEPALI GIRL GUIDE voice (full Devanagari) at every part of the app, more ideas/tools.

- **GLM API fixed for real**: live probes showed every free flash pool 1305s in waves while the
  glm-4.6v-flash pool stays calm → the Pages proxy now runs a SERVER-SIDE FAILOVER LADDER
  (requested model z.ai→bigmodel→z.ai→bigmodel, then text models fall back to 4.6v on both),
  X-ZBrain-Upstream/Model headers, hard errors stop early. Live-tested: 6/6 round-trips green
  (one via the 4.6v rung). App endpoints unchanged (proxy first ×2, direct ×2 backup).
- **Offline AI removed**: ZARA-Lite banks / webAnswer / BRAIN chat fallback deleted; when GLM
  truly fails she says one honest line in the user's language ("GLM servers all busy — try again
  in a few moments"). No fake offline answers, ever.
- **Gemini purged**: AURA settings rebuilt as "ZARA brain — GLM (free, built-in)" (no key UI),
  Gemini provider removed from AI Studio BYO list, all marketing copy updated.
- **REALTIME calls (AICALL p78)**: mic stays OPEN while she talks — interim results pass an
  echo filter (normalized containment against the line being spoken) → **barge-in**: TTS stops,
  she listens, answers when you finish. State pills (🎧 सुन्दै… / 🤔 / 💬 बोल्दै…). APK gets the
  invisible SpeechRecognizer (no popup) + tap-🎙️-to-interrupt. Voice cadence: vision tick 5s.
- **Screenshare control**: on screen calls her sys() may end lines with [[DO:target]] (wallet,
  food, ride, home, chat, cupid, live, tools, jobs, settings, profile, back) — the app navigates
  live while she talks; a ⚡ chip logs each action in the call chat.
- **नेपाली girl guide (new part p80, ZGUIDE)**: ~20 full-Devanagari scripts (the exact welcome
  the boss dictated, OTP, role choice, dashboard, ride, food, wallet, ZARA, live calls, cupid,
  live rooms, bazaar, khata, jobs, arcade, health, social, SOS), spoken by the female ne-NP
  voice (APK native first), captioned on screen (zaraBubble), one-time-per-part memory, toggle
  in ZARA settings + long-press avatar, never talks over chat replies or AI calls.
- **Voice purge**: ride events, per-tile hints, toast→voice map, reminder/timer voices and the
  'say' bus listener are gone — the only voices now are ZARA's chat replies, AI calls, and the
  guide. Toasts/UI/sounds unchanged.
- **Chat UI**: #auraChat.fs hardened (position fixed inset 0, 100dvh, !important, body scroll
  lock); every chat-open path goes fullscreen on phones.
- **New tools (160→166)**: live.call, live.hangup, guide.explain, camera.translate (camera
  OCR → Nepali + spoken), math.snap (camera → step-by-step solution), mood.camera.
- **MainActivity**: invisible SpeechRecognizer with partial→JS bridge (ZB._partial),
  _earsEnd re-arm, speechStop(), female-voice preference, English lines get US locale,
  version 6.5.0, APK versionCode 28.
- Tests: `scripts/test_v65.sh` **77/77 green** (static + browser + live GLM round-trips:
  chat, call, vision, [[DO:]] navigation). Worker harness: `scripts/test_worker_v65.mjs`.
  Supersedes test_v64 (offline-brain checks there are intentionally obsolete).

