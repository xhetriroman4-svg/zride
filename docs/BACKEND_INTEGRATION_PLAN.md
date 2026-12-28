# BACKEND INTEGRATION PLAN — future contracts (NOT implemented by design)

The current phase is frontend/local-first. This document fixes the seams so a real backend
can replace local simulation without rewriting UI. Nothing below exists in code yet.

## Repository seams (method-level contracts)
| Local today | Future adapter |
|---|---|
| `DB.jobs` reads/writes in JOBS (p10) | `JobRepository.list/create/apply/complete()` |
| `ORDERS.place(o)` (p11) | `OrderService.submit()` → order state machine |
| `Rider.order()` / `S.planned` (p06) | `RideService.prepareQuote()/book()` |
| `DB.tx` wallet ops | `WalletService.ledger()` (server-authoritative balance) |
| `CHAT` threads (p26) | `ConversationRepository` + realtime channel |
| `BAZAAR` listings (p30) | `ListingRepository.create/search()` |
| `SH.actions()` (p63) | same registry, server-backed object sources |
| `SH.data().ws` (p63) | `WorkspaceRepository` (sync + conflict rule: last-write-wins per item) |

## Shared state machine (must be preserved by any backend)
`draft → pending → confirmed → active → completed | cancelled | failed`
Local simulations must keep labelling; a remote "confirmed" may only come from the server.

## Auth
Phone + OTP stays cosmetic until a real provider is integrated:
`POST /auth/otp/send` → `POST /auth/otp/verify` → token storage via secure storage, NOT localStorage.
Client-side role checks (rider/driver/worker/business/responder) remain UI routing only.

## Realtime
- Replace MQTT/PeerJS demo channels with the backend's transport (WebSocket/SSE).
- `LIVEMAP` actor spawning (`SIM`) is local; a backend would push actor deltas.

## Payments
- `dlg-topup`, cards, cash records stay demo. Future: authorized provider SDK, server-side
  settlement, receipts from server. No client-side money movement, ever.

## AI
- AURA already separates: offline BRAIN intents (no network) → Gemini via user's own key.
- Future: server proxy for provider keys, per-user quotas, and audit of tool calls
  (`SH.run` audit trail is the client-side half of that).

## Events for the hub timeline
Remote adapters should emit the same shape as `DB.hub.evt` entries:
`{ts, ic, t, s, ref:{type,id}}` so the timeline unifies local + server history.

## Security requirements when this lands
Server-side authorization for every cross-user object, input validation duplicated server-side,
rate limits on OTP/search, no secrets in the client bundle, audit logging for consequential actions.
