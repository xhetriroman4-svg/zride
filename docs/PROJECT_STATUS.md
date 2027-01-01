# ZRIDE — PROJECT STATUS
Live: https://zride.pages.dev · APK: https://zride.pages.dev/Zride.apk · Repo: xhetriroman4-svg/zride

## v6.5.1 "STUCK SCREEN FIX" (APK 29, versionCode 29) — CURRENT
Boss bug report: *clicking the AURA AI icon caused a bug and the screen couldn't be clicked
or swiped — the app felt stuck.* Root-caused live on the deployed build and fixed.

- **THE freeze (root cause)**: on phones (<768px) the wrapped `AURA.chat(true)` called
  `ZARA.fs(true)`, and `ZARA.fs()` called `AURA.chat(true)` back — **mutual recursion**.
  One avatar tap recursed **~9,700 levels**, and EVERY level fired `SND.tick()` (a WebAudio
  oscillator) + `proactive()` interval churn — **~9,600 oscillators in one burst**. Desktop
  Chrome survived; **Android WebView froze the UI thread (ANR)** — screen untappable, exactly
  the boss's report. Measured live with counters: 9,743 fs() / 9,644 tick() calls per tap.
  FIX: `_fsIn` re-entrancy guard in `ZARA.fs()` — now **4 fs() / 3–4 ticks per tap**.
- **X-close left the app scroll-locked**: `auraX` only removed the `on` class; `fs` +
  `body.auraFsLock` stayed behind → the app behind couldn't scroll. FIX: `ZARA.close()` —
  one complete close path (chat + fs + min + lock + talk loop + live vision all torn down);
  X, `AURA.chat(false)` (any caller, incl. the brain's close tool) and `AURA.toggle` all
  land there now.
- **AURA.toggle could never close**: the old wrapper ran `_tg()` then forced `fs(true)` —
  closing instantly reopened. Now honest: open when closed, truly close when open.
- **Settings trapped under the chat**: the settings sheet is z-340, the fs chat z-4000 —
  opening settings while chatting showed nothing. Now the chat closes first.
- **fs+min stack state**: tapping the header bar in fullscreen produced a header-only
  fullscreen strip. Now it returns to the floating panel (still `AURA.min()` elsewhere).
- **Repo hygiene**: `app/android/assets/index.html` had gone stale (v5.2-era) — the APK
  rebuild refreshes it from the live build every time (build_apk.sh step 1).
- Tests: `scripts/test_v651.sh` **30/30 green** (static + phone-viewport browser suite:
  recursion counters, every close/toggle/settings path, desktop window regression) and
  `scripts/test_v65.sh` **77/77 green** (full v6.5 feature regression incl. live GLM
  chat/call/vision/[[DO:]]) after the fix.

## v6.5.0 "ZARA REALTIME" (APK 28, versionCode 28) — previous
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

