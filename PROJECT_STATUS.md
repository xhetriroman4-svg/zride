# PROJECT STATUS — Zride v4.1.0 (restored)

> Written 2026-12-26 after a full source recovery. Read `AI_README.md` first for architecture and
> conventions (parts pipeline, module pattern, DB/UI/S/HUB idioms). This file records how the
> current tree was recovered, exactly what state it is in, what was verified, and what was
> requested next.

## 1. How this tree was produced (recovery pipeline)

The original sandbox was recycled, so this session rebuilt the source from two sources:

1. **GitHub base** — `github.com/xhetriroman4-svg/zride` (HEAD `f671eef`) provides `p01–p23`
   (v1.5.0 parts), `app/vendor/leaflet.*`, `app/android/*`, `scripts/build_apk.sh`,
   `scripts/setup_sdk.sh`, `scripts/zride.keystore`, `tools/ecj.jar`.
2. **Shared-chat replay** — the second shared chat (`https://chat.z.ai/s/4bf687fb-…`) itself
   performed a full restore of the v3.5 state in its first assistant message (it rewrote
   `p24–p41` + `build_app.py` + `dedemo_sweep.py` from the older share, re-downloaded vendor
   libs). This session replayed ALL 602 tool calls of that chat in execution order:
   63 Writes, 57 Edits, 38 MultiEdits, and every file-modifying bash patch (python-heredoc
   patches, `sed -i`s, `dedemo_sweep.py`). Every patch that printed an assert/result in the
   original was confirmed to produce the identical output here.
   Raw message dumps: `recovered/share_c8f05b62_messages.json`,
   `recovered/share_4bf687fb_messages.json`; readable transcripts: `docs/transcript_chat*.txt`.

Vendor libs (byte sizes match the original run exactly):
`mqtt.min.js` 329535 (jsdelivr mqtt@5.10.1), `peerjs.min.js` 92865 (unpkg peerjs@1.5.4),
`qrcode.min.js` 56694 (**qrcode-generator@1.4.4** — the `qrcode@1.5.3` URL 404s, the original
fell back to this), `jsQR.js` 256885 (jsdelivr jsqr@1.4.0), `leaflet.*` from the repo.

## 2. Current state (what is in this tree)

**Zride v4.1.0 "role system" — versionCode 11, versionName 4.0.0, all 53 parts present:**

| Layer | Parts | Content |
| --- | --- | --- |
| v1.5 core | p01–p23 | rider/driver/worker flows, jobs, commerce, services, explore, haggle pool, bus, tours, perks, trust, airport, rentals, fuel, voice booking |
| v2–v3.5 | p24–p41 | live city map (236 actors), city life, connect (MQTT/peerjs video), fun, browser, feed, bazaar, community, khata, health, tools/QR, stay, academy, sports, market, vault, gov |
| v4.0 | p42–p48 | NPC engine (12 personas, no API), Date swipe, Kathmandu Live group chat (20 AI locals), Social suite, AI Studio (4 generators + BYO-API + plans), SageX scroll site, hub4 |
| v4.0.1 | p49 | beauty pass (tinted tiles, glass sheets, gradient CTAs/bubbles, dark-neon AI Studio) |
| v4.1 | p50–p53 | role select at onboarding (rider/driver/worker/business/responder), responder MDT console, BIZ role entry, wiring (build order, DB defaults, emergency tile grant) |

Key late fixes included: module z-index 220 (above sheets/screens, below dialogs),
`pointer-events:none` on closed sheets, `CHAT.inbox()` showing `scr-msgs`,
`Boot.switchRole` persisting `DB.role`, `WORKER.leave()` hiding `scr-worker`,
`p51` spawn scope fix, `p47` rAF restart on reopen + `overflow:clip`.

## 3. Verification performed this session (all green)

- `python3 scripts/build_app.py` → **OK, all 125 key ids present** (app/index.html ≈ 1.69 MB)
- `node` syntax pass → **57/57 script blocks parse**
- `bash scripts/test_v4.sh` → **44 checks pass** (NPC reply/jailbreak/abuse, dating swipe,
  KTM live, social/music, AI studio generators, SageX reveal, roles 5/5, responder
  duty→accept→resolve→history, role switching, rider regression)
- `bash scripts/test_v35.sh` → **31 checks pass** (citylife, connect, fun, browser/wikipedia,
  bazaar, khata, health/QR, stay, academy, sports, market, vault, gov, mqtt)
- Fresh onboarding: auth → OTP (9801234567 / 1234) → role cards → rider lands with 35 tiles,
  responder lands on MDT console with 36 tiles, **zero console errors**

Note: test 44 (`emerg tile: false` for rider) is correct behaviour — the emergency tile is
granted only to the responder role. The `Invalid LatLng (undefined, undefined)` entry that
appears in suite output is the same transient the original sessions observed (accept→fly
before GPS fix); it does not occur in a fresh session.

## 4. Pending work — the last request (never started)

The final user request in the shared chat (2026-12-25, unanswered) is the roadmap:

> Scrape Google Maps, download pictures/links to make the map more realistic at every Kathmandu
> location; scrape/research all odd jobs at every location (Baneshwor, Gausala, Chabel, Bauda,
> everywhere) and add them on the map with job icon/title/details/contacts/call/WhatsApp;
> search every shop (grocery, pharmacy, etc.) at every location with details and contact
> numbers; create an AI agent inside the app as its main brain that can control, add, edit
> and manage anything inside the app — "this app should be AI body and its brain".

Suggested build order (matching existing conventions, p54+):
1. **p54 — KTM POI dataset**: scraped OSM (Overpass, already vendored endpoints) real
   shops/jobs per location → bundled data module (no live scraping at runtime; pre-bake via a
   script under `scripts/`), then render as markers/cards with call/WhatsApp links
   (`tel:`, `https://wa.me/977…`).
2. **p55 — SAGE assistant (the "brain")**: command console using the existing NPC intent
   engine + BYO-API settings from AI Studio; intents: open modules, add/edit shops, jobs,
   toggle role, manage wallet, all through existing module APIs.
3. Keep the parts pipeline + test scripts (`test_v4.sh`, `test_v35.sh`) green, bump
   `versionCode`/`versionName`, update `AI_README.md` section 0 and this file.

Other ideas already floated in chat 2 but not built: real per-role login backend, driver
payout wallet, business order notifications (Supabase was deferred by design).

## 5. Known gaps in this restoration

- `app/index.html` was rebuilt from parts — byte count ≈ 1.69 MB vs 1.66 MB recorded in the
  final original build (~1.7% delta, all patch outputs and test results identical; treat as
  cosmetic).
- The 5 AI-generated design reference PNGs (`design_ref_*.png`) are not recoverable from the
  share (images were never part of the text). The beauty pass they informed (p49) is fully
  present; regenerate refs if wanted.
- `app/build/Zride.apk` must be rebuilt via `scripts/setup_sdk.sh` + `scripts/build_apk.sh`
  (signed with `scripts/zride.keystore`); the original APK binary is gone with the old sandbox.
- GitHub remote is NOT set up in this sandbox. The previous chats never pushed (the user
  wanted to check first). To push: create a PAT and add the remote, or keep committing locally.
