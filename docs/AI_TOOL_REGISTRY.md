# AI TOOL REGISTRY — AURA/BRAIN/palette tool inventory (v4.5)

Three entry points share the app's action surface:
1. **BRAIN intents** (p60, offline scripted, Nepali + English) — `BRAIN.intents()`
2. **AURA** (p54, Gemini when a key is configured; BRAIN answers first)
3. **Command Hub palette** (p63 `SH.actions()`) — keyboard/mouse/tap

## Registry shape
| Tool | Entry | Input | Output | Permissions | Local/external |
|---|---|---|---|---|---|
| open any module (40 tiles) | palette + BRAIN | title/synonyms | screen opens | none | local |
| fuzzy object search | palette | text | ranked actions | none | local |
| ride booking flow | BRAIN `ride_to`/`ride_imp` | destination text/voice | planned ride → confirm | area guard | local sim |
| food ordering | BRAIN `food`/`food_direct` | dish/restaurant | cart + confirm | none | local sim |
| wallet read / topup dialog | BRAIN `balance`, palette | amount | dialog / speech | confirm for topup | local sim |
| theme / FX / persona control | BRAIN + palette | named value | app state change | none | local |
| workspace create-from-template | palette + BRAIN `hub_ws` | name/template | DB.hub.ws write | none | local |
| workspace item check/add/export | Workspaces tab | item text/type | DB write / JSON file | none | local |
| timeline query | Timeline tab | filter chip | merged history view | read-only | local |
| notes create | APPS (p57), palette | text | DB.notes | none | local |
| QR generate/scan | TOOLS (p34) | text/camera | SVG / open URL | camera only on scan | local |
| map fly-to saved place | palette | place | map camera | location (device) | local |
| hotels / POI search | Stay/Health/Nearby (p33/p35/p24) | category | Overpass API fetch w/ offline fallback | network | **external** |
| geocode / route | GEO (p04) | address | Photon→Nominatim→OSRM→synthetic | network | **external** |
| weather / AQI | CITYLIFE (p25) | city | wttr.in / open-meteo adapters | network | **external** |
| Gemini chat/vision | AURA (p54) | text/image | model reply | user's own API key | **external, key required** |

## Rules encoded in v4.5
- `SH.run()` writes an audit entry to `DB.hub.evt` before executing the action (preview→apply trail, undo-ready shape).
- BRAIN intents from p63 are `unshift`ed so hub verbs win over generic matches.
- External providers fail gracefully to offline fallbacks; nothing pretends a network call succeeded.
- No tool claims to be a real transaction, a real user, or an uncached model answer.
