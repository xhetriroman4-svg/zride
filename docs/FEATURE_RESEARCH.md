# FEATURE RESEARCH — inputs behind v4.5.0 (sources studied, capabilities adopted)

Method: study publicly available apps for *capabilities*, implement original local-first
versions; no proprietary assets, logos, or code copied.

| Category | Studied | Capability adopted in v4.5 | Zride implementation |
|---|---|---|---|
| Launchers / OS | Raycast, macOS Spotlight, VS Code palette | command palette w/ keyboard nav, recents, favorites | `SH` palette (p63), Ctrl/Cmd+K, ↑↓ ↵ esc |
| Super apps | WeChat mini-program hub, Grab, Gojek | single entry tile that reaches everything | Command Hub tile at dashboard position 0 + drawer row |
| Search | Google Maps universal search, Notion quick-find | typo-tolerant fuzzy + synonyms across object types | scoring fn + roman-Nepali synonym map |
| GTD / PM tools | Notion, Todoist, Trello | goal → plan with checklist + progress | Workspaces (DB.hub.ws) + 4 starter templates |
| Budget trackers | Wallet by BudgetBakers, Khata books | budget lines inside a plan | workspace `budget` item type with auto total |
| Activity feeds | iOS Screen Time, banking app timelines | unified chronological activity w/ filters | SH timeline merging rides/orders/jobs/money/audit |
| Browsers | Chrome / DuckDuckGo / Arc start pages | start page with shortcuts + recents | BROWSER renderStart (p28) |
| Assistants | Gemini/ChatGPT mobile assistants | assistant that never covers content | draggable edge-snapping mascot + compact mode |
| OS UX | Android 12+ dynamic color, iOS reduce-motion | motion respect | prefers-reduced-motion → FX off; FX off on light theme |
| Loading UX | Facebook / LinkedIn skeletons | shimmer skeletons instead of blank lists | `.skel` + Health/Stay loaders |
| Empty states | Telegram, Gmail zero-state | actionable empty state (not dead text) | Messages quick-action cards |
| Navigation | Android predictive back | back closes overlays in order | SH registers in NAVFIX history chain |

## Rejected ideas (and why)
- Fake "AI agents" / simulated multi-agent teams — dishonest without a model backend.
- Real payment / wallet transfer flows — licensed-domain risk; documented for backend phase.
- Runtime OSM scraping at scale — Overpass rate limits; keep bundled/fallback data approach.
- Third-party plugin execution in-page — sandboxing out of scope for a single-file app.

## Licensing notes
- Leaflet (BSD-2), OSM data (ODbL attribution shown), qrcode-generator (MIT), jsQR (Apache-2.0),
  MQTT.js (MIT), PeerJS (MIT) — already vendored and attributed.
- All v4.5 code and text is original to this repo.
