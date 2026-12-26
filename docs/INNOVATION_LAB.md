# INNOVATION LAB — original v4.5 concepts (prototype status)

Concepts below are Zride-original takes; similar ideas exist elsewhere in some form —
the combination and the local-first execution are ours. Status: prototype, not novelty claims.

## 1. One action registry, three doors (SHIPPED)
The same `SH.actions()` registry powers the home search bar, the palette and (via BRAIN verbs)
voice. New modules appear in search automatically by registering a dashboard tile — no
per-module search code.

## 2. Companion, not obstacle (SHIPPED)
The AURA mascot became a draggable, edge-snapping companion that collapses to a 44px badge
whenever content is on screen. Assistants in most apps float over UI; here the mascot
physically gets out of the way and remembers where you parked it.

## 3. Goal-to-plan templates (SHIPPED)
Workspaces start from honest, Nepal-context templates (Gaming PC build with NPR price bands,
Kathmandu weekend with bus + budget, laptop resale with margin notes, college project).
Each item is typed (task/product/budget/link/place/note) so the plan can compute a budget total.

## 4. Audit-first actions (SHIPPED)
Every palette action writes an audit event BEFORE running (`DB.hub.evt`), which is then the
timeline's "Hub" filter. This is the substrate for reversible actions (preview → apply → undo)
and, later, server-side audit parity.

## 5. Theme-aware ambience (SHIPPED)
Ambient FX default to *auto-season in dark theme, off in light theme, off under
prefers-reduced-motion* — decorative particles never fight content.

## Prototypes queued (see SUPER_APP_PLAN.md)
- Context Bridge (object → object transfer with preview)
- Decision simulator / future branches as a workspace item type
- Opportunity radar (match engine with explanations)
- Personal digital twin (explicit-input planning simulator, clearly labelled)
