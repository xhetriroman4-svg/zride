# Z-BRAIN — v6.0.0 design plan ("the app is the body, GLM is the brain")

Status: IMPLEMENTED in `app/parts/p73_zbrain.html` (core) + `p74_zbrain_ui.html` (console, senses, integrations).

## 0. The idea in one paragraph
Zride already has hands (60+ screens, modules, ride/food/chat/wallet APIs, an action engine) and a
voice (ZARA). What it lacked was a real brain that *decides* what to do with those hands. Z-BRAIN
wires a free GLM model (Zhipu / Z.ai, hardcoded key, no server) to the app through **tool calling**:
the model receives a compact snapshot of what the user is looking at plus ~50 tools that map 1:1 to
app functions, returns `tool_calls`, the app executes them and feeds the results back, and the loop
continues until the task is done and the brain reports in the user's language. Multi-step requests
("book me a ride to Thamel", "order a plate of momo", "find a rice shop nearby, message them to
deliver after an hour") run as plan → act → observe → act → report.

## 1. Research facts (checked 2026-12-31 with the real key)
| Need | Finding |
|---|---|
| Free text model with tool calling | `glm-4.7-flash` and `glm-4.5-flash` — both Free on bigmodel.cn / z.ai pricing; `tool_calls` verified live |
| Free vision model | `glm-4.6v-flash` — Free; verified live with a base64 frame |
| Browser CORS | `open.bigmodel.cn` returns `access-control-allow-origin` for the site origin and answers preflight → direct `fetch` from `index.html` works (no proxy, no env config) |
| Overload behaviour | Free pool answers `429 / code 1305 "traffic too high"` intermittently (4.7-flash was busy 3/3 times, 4.5-flash answered every time) → the client needs a **fallback chain** |
| Free web tools with CORS `*` | Wikipedia API, DuckDuckGo Instant Answers, open-meteo (weather) |
| Thinking mode | `thinking:{type:'disabled'}` accepted → faster tool turns |

## 2. Architecture
```
 user ──types/speaks──► AURA chat ──► AURA.think() ──► ZB.chat(goal)
                                                       │
        ┌──────────────────────────────────────────────┘
        ▼
   ZB.agent.run(goal)  ── loop ≤ 10 steps ──►  ZB.llm(messages, tools)
        │                                             │  endpoints × models chain
        │  tool_calls ◄───────────────────────────────┘
        ▼
   ZB.exec(name,args) ──► one of ~50 tools ──► app API (UI.show / Rider / CART / CHAT / FX / DB …)
        │                                             │
        └── result (≤1200 chars) ──► tool message ────┘
        │
        └── final text ──► AURA.addMsg('ai') + ZARA speaks (Devanagari) / native TTS in APK
```

### 2.1 Core (`ZB` in p73)
- `cfg` — key, `endpoints` [bigmodel.cn, api.z.ai], `models` [glm-4.7-flash, glm-4.5-flash], `visionModel`, limits.
- `llm()` — tries every endpoint×model combination; **sticky** last-good combo goes first; busy (1305/429) → wait 1.2 s and retry once, then next combo; non-busy errors skip the combo immediately; 45 s abort timeout; marks `online`.
- `vision(b64,prompt)` — `glm-4.6v-flash` on both endpoints.
- `toolsSpec()` — OpenAI-style `tools[]` built from the registry; `exec(name,args)` — whitelist only, try/catch per tool, result truncated.
- `snapshot()` — screen, role, name, wallet, points, planned route, live trip, cart, time, BS date, screen-share description, remembered facts, recent activity. Injected into the system prompt every turn so the brain always knows where the user is.
- `eyes.dom()` — text snapshot of the visible UI (headings, labels, button captions) — cheap "eyes" that work in every browser and in the APK.
- `agent.run(goal)` — the loop above; stops when the model answers without tool calls, when `ZB.stop` is set, or after `maxSteps` (then forces a summary). Records steps, duration, and the goal in `DB.zbrain.goals`.
- `chat(text)` — AURA entry point; on total failure falls back to the scripted `BRAIN.handle()` intents, then `AURA.askLocal()` — the app never goes silent offline.
- `mem` — `DB.zbrain = {facts, notes, reminders, activity, goals, fs}` persisted with `saveDB()`; reminders checked every 30 s (toast + ZARA).

### 2.2 Tool catalogue (~50)
| Group | Tools |
|---|---|
| Body / navigation | `app.navigate`, `app.back`, `app.open_drawer`, `app.close_sheets`, `app.screen_read`, `app.screen_search`, `app.toast`, `app.info`, `ui.click`, `ui.fill` |
| Rides | `ride.list_places`, `ride.set_route`, `ride.book`, `ride.status`, `ride.cancel`, `ride.open_schedule`, `ride.open_chat` |
| Food & shops | `food.search`, `food.add_to_cart`, `food.open_restaurant`, `cart.view`, `cart.place`, `cart.clear`, `shop.search`, `shop.open`, `shop.message`, `bazaar.search` |
| Money | `wallet.balance`, `wallet.topup` (cap Rs 5,000), `wallet.history` |
| Chat | `chat.list`, `chat.open`, `chat.send`, `chat.read` |
| Look & feel | `fx.set`, `fx.list`, `theme.set`, `settings.festival` |
| Senses | `voice.say`, `voice.listen`, `screen_share.start`, `screen_share.stop`, `screen_share.describe` |
| Knowledge | `time.now`, `date.bs`, `date.convert`, `weather.get`, `web.search`, `translate`, `calc.evaluate` |
| Memory | `memory.remember`, `memory.recall`, `notes.save`, `notes.list`, `reminder.set`, `activity.recent` |
| Power | `terminal.run`, `js.eval` (shadowed-globals sandbox), `user.profile`, `user.set_name`, `user.location`, `sos.trigger` |

Safety: tools are a whitelist (no arbitrary DOM from the model), `ui.click` refuses destructive captions (wipe / reset / delete), money is capped, every result is truncated.

### 2.3 Senses (p74)
- **Eyes (DOM)** — always on; `app.screen_read` returns `{title, text, buttons}`; the system prompt gets the first 600 chars each turn; `ui.click` matches visible button captions so the brain can "tap" anything like a human.
- **Eyes (screen share)** — `getDisplayMedia` → hidden video → frame every 6 s → 512 px JPEG → `glm-4.6v-flash` description stored in `eyes.lastSeen` and fed to every brain turn; the brain can then act inside Zride based on what it sees. (Browsers do not allow a web page to click other apps — the brain controls its own body; this is stated honestly in the UI.)
- **Ears** — web `SpeechRecognition` via the existing AURA mic; in the APK a new native bridge (`window.ZAndroid.speech()` → Android `RecognizerIntent`, result delivered back as `ZB._nativeSpeech(text)` → typed into AURA and sent). Native TTS fallback when the WebView has no voices.
- **Monitoring** — `UI.show` / `UI.openSheet` / AURA activity are wrapped to append to `DB.zbrain.activity` (last 200, on-device only); the brain sees the last six events.

### 2.4 Console UI (`scr-brain`)
Status (online dot, model in use, tools count) · goal box with Run/Stop · example-task chips · live step
log (think / tool+args / result) · tabs: **Steps · Terminal · Memory · Activity · Eyes** · screen-share
and mic toggles · tool list. Opened from the AURA header 🧠 chip, the Everything Hub "Brain" tile,
`AURA.cmd({do:'open',mod:'brain'})`, and the terminal command `brain`.

### 2.5 Terminal (sandboxed, honest)
A web app cannot spawn OS shells, so the terminal is a **sandboxed in-app shell**: `help, ai <goal>,
nav <screen>, read, click <text>, ride <dest>, book, order <item>, cart, wallet, topup <n>, chat <to> <text>,
say <text>, listen, share on|off, fx <scene>, weather, date, time, calc <expr>, search <q>, wiki <q>,
remember <fact>, recall <q>, note <text>, remind <min> <text>, ls, cat <f>, write <f> <text>, rm <f>,
js <code>, tools, screens, clear`. `js` runs with `window/document/localStorage/fetch/eval` shadowed and
only `ZB.api` exposed. The model's `terminal.run` tool executes the same commands, so the user and the
brain share one shell.

### 2.6 Sagex website — APK download
The SageX hero gets a "⬇ Download Android APK" button + a download card (`<a href="Zride.apk" download>`),
the footer gets the same link, and inside the APK itself the button becomes "✓ Installed". The deploy
script now uploads `Zride.apk` next to `index.html` so `https://zride.pages.dev/Zride.apk` works.

### 2.7 Android
`MainActivity` gains a `@JavascriptInterface` bridge (`speech()`, `tts(text)`, `version()`), result via
`onActivityResult` → `evaluateJavascript`. Manifest → versionCode 23 / versionName 6.0.0.

## 3. System prompt rules (what makes it behave like an operator)
1. You are AURA/ZARA, the brain of Zride; the app is your body; act **only through tools**.
2. After navigating, call `app.screen_read` to confirm the screen before reporting.
3. Multi-step requests: do every step (search → open → fill → order/message), then report in 2–4 sentences.
4. Ask a question **only** when a critical slot is missing (destination, dish, amount); otherwise pick sensible defaults and say what you chose.
5. Reply in the user's language (romanized Nepali / Devanagari / English); short, warm, no markdown walls.
6. Money cap, never invent tools, never claim something was done that a tool did not confirm.

## 4. Test plan (`scripts/test_v60.sh`)
Build guards · static checks (key, endpoints, models, ≥ 45 tools, hooks, Sagex button, bridge) · live API
(text + tools + vision) · browser E2E via agent-browser on a local server: tool count, snapshot, eyes,
`ZB.agent.run('Open my wallet and tell me my balance')` must end on `scr-wallet` with the balance in the
report, terminal `nav`, offline fallback path, screen-share graceful failure · APK present with
versionCode 23 · deploy verified (`/index.html` v6.0.0 and `/Zride.apk` 200).
