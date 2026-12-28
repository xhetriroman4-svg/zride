# ZRIDE v5.0 — "ZARA VOICE OS" — audit, contracts & roadmap

## 1. Super-App Audit & Synergy Matrix (v4.9 baseline → v5.0)

| Existing (v4.9) | New in v5.0 (this release) | Backbone hook |
|---|---|---|
| 8 account types + Master, Account Galaxy | ZARA Nepali girl-voice guide on every surface: welcome, account walkthrough (8 role lines), dashboard intro, per-tile hints, toast-driven announcements (driver arrived, ride booked, order placed) | `ZRv5.voice` + `ZRv5.L` corpus |
| 42 tiles, Command Hub, Everything Hub | Command search v2 (fuzzy, Nepali/English synonyms, tiles + hub actions) | `ZRv5.searchIndex` |
| Khata ledger (manual entry) | Voice-to-Khata udharo parser (Nepanglish/Devanagari/English) with confidence score + confirm card | `ZRv5.khataVoice` → `KHATA` |
| Split widget (equal only) | Group split with minimum-transfer debt simplifier | `ZRv5.split` |
| localStorage DB, no portability | `.zpack` versioned export/import: SHA-256 checksum, tamper rejection, dry-run summary, auto-backup | `ZRv5.zpack` |
| No mutation queue | Idempotent sync queue (exponential backoff, demo drain — no fake backend) | `ZRv5.syncQueue` |
| AURA executes directly | Action engine: dry-run preview → confirm → execute → undo stack | `ZRv5.actionEngine` |
| FX 23 scenes, ⚡ toggle, backdrops | 21 scenes, **no button** (fully automatic), no UI-hiding backdrops, adaptive perfGuard | `FX.perf/qScale` |
| Old SVG AURA avatar | Ultra-realistic anime ZARA avatar (smaller, draggable, click = chat, long-press = voice on/off) | p54 + p70 |

## 2. Core schema contracts (implemented in `app/parts/p70_zr5.html` + `p71_os.html`)

- `ZRv5.bus`: `on(topic, fn) → off()`, `emit(topic, data)`; `'*'` wildcard mirror. Emits: `say`, `store:put`, `store:rm`, `zpack:imported`, `khata:entry`, `action:done`, `action:undo`, `sync:queued`.
- `ZRv5.store` envelope: `{id, coll, v, at, data}` in `localStorage['zr5:<coll>:<id>']`.
- `syncQueue` record: `{mutationId, idempotencyKey, entityType, entityId, op, payload, baseVersion, status, attempts, nextRetryAt, createdAt}` in `localStorage['zr5:queue']`.
- `.zpack` file: `{zpack: 1, sum: sha256, body: JSON string}` — `body = {zpack, exportedAt, slices}`.
- `khataEntry` (parse result): `{op: credit|debit|expense, amount, person, note, confidence}`.
- `actionDAG` step: `{label, preview, execFn, undoFn}` → `history[0..20]`.
- `ZR_FLAGS`: `{voiceGuide, zos, zpack, khataVoice, split, searchIndex, actionEngine, perfGuard}`.
- `ZRv5.perfLevel()`: `High | Balanced | Eco` (DB.settings.perf) → `perfScale()` 1/.8/.55.

## 3. What is DONE vs DEFERRED (honest status)

DONE and tested (`scripts/test_v50.sh` — 40 checks, all green; v42-v48 suites green):
build + SHA-256 manifest + duplicate-DOM-ID guard, ZARA voice guide + anime avatar, FX v2.1
(21 scenes, no backdrops, perfGuard, zero haptics), khataVoice parser (4-language cases),
min-transfer split, zpack round-trip + tamper rejection, action undo invariant, searchIndex,
320/360/414px overflow + 16px input checks, Z-OS screen wired into Command Hub + Everything Hub.

DEFERRED to the next slice (spec items not yet built — no stubs shipped):
A2-5 bid/counter room + fareShield + safety check-in + chokepoints (B1-5 partial: haggle pool exists),
B6-10 chat action bubbles/channels/collections/status/Q&A, C13-15 storefront drops/escrow/trust,
D16-20 slash docs/backlinks/Cmd+K hub palette key/habits/calendar, E21-24 audio scratchpad/card forge/
utility belt/macro builder, F25-28 action DAG RBAC + model router + capsules v2 + dream bridge,
G29-31 rescue radar/blood matchboard/QR mesh. Cloudflare redeploy needs `CF_API_TOKEN`.

## 4. Rebuild & verify
```
python3 scripts/build_app.py          # → app/index.html + app/build-manifest.json
bash scripts/test_v50.sh               # full v5 suite (browser-driven)
bash scripts/build_apk.sh              # APK 20/5.0.0
```
