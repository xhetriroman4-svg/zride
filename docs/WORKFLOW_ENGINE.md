# WORKFLOW ENGINE — current state and design (v4.5)

## What exists today
Zride does not yet ship a visual workflow builder. The primitives it already has:

1. **Deterministic local actions** — every module exposes `open()`/state methods; the palette
   runs them through one registry (`SH.actions()`), each run audited into `DB.hub.evt`.
2. **Multi-turn command flows** — BRAIN's ctx state machine (p60) already chains
   intent → slot-filling → confirm → execute for rides and food. That loop
   (`detect → ask → confirm → run → audit`) is the seed of the workflow engine.
3. **Workspaces as plans** — `DB.hub.ws` items (task/note/link/product/budget/place) with
   progress tracking; templates pre-seed multi-step plans.

## Design for the builder (next phase)
```
Recipe = trigger + steps[]
step   = { use: registryActionId, input: <const | fromStep | objectRef>, confirm?: true }
trigger = manual | on-event (e.g. ride completed) | schedule (local, in-app only)
```
- Actions are ONLY chosen from the shared registry (no arbitrary code, no eval).
- Every step with `confirm:true` pauses for explicit approval (reuse reversible-action dialog pattern).
- Run history = timeline entries with a recipe id; failures are shown, never hidden.
- Import/export as JSON alongside workspace export.

## Non-goals for this phase
No background execution, no cross-app automation, no server triggers, no claiming unattended
runs. Browser limitations (no reliable background timers) are documented, not worked around.
