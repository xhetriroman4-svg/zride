# LOCAL DATA ARCHITECTURE — Zride

Zride is a single-file offline-first app. All data lives on-device; nothing leaves the phone
except explicitly configured provider calls (map tiles, geocoding, optional Gemini key).

## Layers
```
UI components (parts)
   ↓ global module objects (MOD.open/close, DB reads/writes)
saveDB() / loadDB()
   ↓
localStorage['zride_np_v3'] (CFG.STORE)
```

## v4.5 additions
```
DB.hub = {                     // created lazily by SH.data() (p63)
  ws: [{ id, name, emoji, ts, items: [{ id, type, label, meta, done }] }],
  recent: [actionTitle],       // last 8 palette runs
  fav: [actionTitle],          // starred actions
  evt: [{ ts, ic, t, s }]      // action audit trail → timeline, capped 60
}
DB.aura.avSide = 'r'|'l'       // mascot parked side (v4.5)
DB.aura.fx   = '' | 'auto' | 'snow' | 'rain' | 'fire' | 'lightning' | 'magic' | 'off'
                               // '' = theme-aware default (v4.5): dark→auto season, light→off
```

## Data classes and where the timeline reads them
| Class | Key | Producer parts |
|---|---|---|
| Rides / tours / bus tickets | `DB.rides`, `DB.tours`, `DB.busTickets` | p06, p15, p16 |
| Food & shop orders | `DB.orders` | p11 |
| Service bookings | `DB.bookings` | p12 |
| Jobs | `DB.jobs` | p10 |
| Money ledger | `DB.tx` {id,t,a,d,ic} | everywhere (wallet ops) |
| Notes | `DB.notes` [{t,c,p,at}] | p57 |
| Browser history / bookmarks | `DB.broHist`, `DB.broBook` | p28 |
| Command Hub | `DB.hub` | p63 |

## Conventions
- IDs: `uid()`; timestamps: `Date.now()`; money: integer NPR via `fmt()`.
- Writes go through `saveDB()` immediately; no debounced lost-write window.
- Caps: `DB.broHist` 80, `DB.hub.evt` 60, timeline render 120 — storage stays bounded.
- Export: workspace JSON via Blob download (p63 `SH.wsDetail`); no secrets are ever included.
- Reset: onboarding reset = `localStorage.clear()`; destructive actions use confirm dialogs.
- Schema safety: v4.5 fields are lazy-created (`DB.hub || defaults`), so old sessions migrate
  without a STORE key bump.

## Future backend swap
The UI never talks to storage directly from markup; every write sits in a module method
(`SH.run`, `ORDERS.place`, `Rider.order`…). Those methods are the seam where a remote
repository adapter plugs in — see `BACKEND_INTEGRATION_PLAN.md`.
