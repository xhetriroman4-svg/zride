# SUPER APP PLAN — where Zride goes next

v4.5.0 landed the first layer of the "universal operating system" from the Infinity brief:
a shared action registry, universal search, goal workspaces and one unified timeline.
Everything below is sequenced so each phase keeps the app buildable and all test suites green.

## Guiding rules (unchanged)
1. Local-first: every feature must work with no network and no keys.
2. One app, not a menu: new modules must read/write shared objects (DB) and register in the palette.
3. Parts pipeline only: edit `app/parts/pNN_*.html`, rebuild with `scripts/build_app.py`, never edit `app/index.html`.
4. Honest labels: simulated ≠ real. No demo wording removal regression.

## Phase 1 — Universal object & action registry (partially done)
- DONE: action registry lives in `SH.actions()` (modules, screens, quick actions, dynamic objects).
- NEXT: extract it into a standalone `ACTIONS` registry consumed by the palette, AURA tool calls and long-press object menus, so context menus, AURA and the palette share one vocabulary (find/compare/create/save/link/schedule/calculate/draft/preview/export/archive/restore).

## Phase 2 — Context Bridge & living objects
- Long-press (or palette-run) any object → "send to…" menu: listing → comparison, comparison → budget line, budget → shopping list, job post → calendar event, document → flashcards, AI reply → task in workspace.
- Give saved objects dynamic state: price history + desired price for products, deadline + status for jobs, then surface them in the timeline (they already flow through `DB.hub.evt`).

## Phase 3 — AURA deepening
- Context-aware assist: AURA reads the current screen id (already tracked in `AURA.screen()`) and offers screen-specific actions from the registry.
- Goal-to-Workspace: a BRAIN intent ("plan: build a laptop business with 100k") that generates a workspace from templates + pricing tools.
- Decision simulator / future-branch explorer as a Workspace item type (weighted criteria, side-by-side).

## Phase 4 — Commerce & local services
- Reverse marketplace (buyer requests) on top of Bazaar listings; offer/counteroffer flow using the same negotiation helpers as ride haggle.
- Device resale studio: structured spec builder + honest condition grading + exchange calculator; output feeds a Bazaar listing draft.
- Group buying proposals with savings calculator (simulated commitments).

## Phase 5 — Productivity & knowledge
- Knowledge canvas (zoomable spatial board) whose cards are the same workspace items, so everything stays in one object system.
- Flashcard generator from notes (APPS notes → Academy deck), spaced repetition in Academy.

## Phase 6 — Social & entertainment polish
- Creator studio (content calendar, caption drafts) writing drafts into Social.
- Interactive story engine on top of the NPC persona engine (branches = scripted state machines, no fake AI claims).

## Phase 7 — Experimental (prototype-only, clearly labelled)
- Personal digital twin: planning simulator over explicit inputs (budget, study hours) — deterministic math, no prediction claims.
- Opportunity radar: match engine over DB (jobs ↔ worker skills, listings ↔ budget, travel plan ↔ dates) with a "why this match" explanation and dismissal.

## What we deliberately did NOT do
- No backend, no payments, no real messaging transport, no OSM runtime scraping at scale, no third-party code loading, no fake "AI agent" theatrics. See `BACKEND_INTEGRATION_PLAN.md` for the contracts that will replace the local adapters.
