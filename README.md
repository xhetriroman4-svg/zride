# Zride 🛺 — Kathmandu Super App

> **झोला गाडी (Zride)** — one self-contained HTML "super app" for Kathmandu, Nepal + a hand-built
> Android WebView APK. Rides, delivery, food, shops, errands, odd jobs, tours, airport Meet & Greet,
> vehicle rentals, fuel tracker, voice booking — all in one file.

**Current version: v1.5.0** (versionCode 6) · 21 screens · 3 roles (Rider / Driver / Worker)

⚠️ **Demo project** — everything (drivers, couriers, restaurants, payments) is simulated on-device
with seeded demo data and clearly labelled `DEMO`. There is no backend, no server, no real payments.

## What's inside

| Module | What it does |
|---|---|
| Rides | Ride-hailing with live map (Leaflet + OSM), classes, surge, scheduled rides, intercity |
| Delivery | Cycle-courier parcel delivery, batch errands (2–3 stops, nearest-first) |
| Commerce | Food ordering, local shops, merchant self-onboarding |
| Work | Errands + odd-jobs marketplace (post/accept/negotiate), unified worker hub |
| Airport ✈️ | TIA arrivals board, fixed flat fare zones, Meet & Greet with 45 min free waiting |
| Rentals 🔑 | Hourly chauffeur packages + P2P vehicle marketplace with escrow deposits |
| Smart ⛽ | Fuel price cards, trip fuel-cost calculator, pump finder on map |
| Voice 🎙️ | Voice booking (Web Speech API + typed fallback) |
| Trust | Women-first matching, SOS chips, live trip-share, cross-role reputation, gamification |

## Structure

```
app/parts/        23 HTML part files (p01_head … p23_smart) — the source of truth
app/index.html    merged build (~600 KB, one file, opens in any browser)
app/android/      AndroidManifest + icons
scripts/          build_app.py (merge), build_apk.sh (APK), zride.keystore (demo signing)
download/         Zride.apk, Zride-full-project.zip, AI_README.md (complete AI handoff)
AI_README.md      everything an AI/human needs to continue development
```

## Build

```bash
python3 scripts/build_app.py    # merge parts → app/index.html (prints OK + id count)
bash scripts/build_apk.sh       # needs local android-sdk/ build tools (not in repo)
```

The web app itself has zero dependencies: open `app/index.html` in a browser and it runs.
The APK pipeline expects `android-sdk/` build tools (gitignored — fetch per `scripts/setup_sdk.sh`).

## Roadmap

Corporate accounts → family accounts → rental handover photos → Nepali voice commands →
scheduled airport pickups. Full details + known gotchas in [AI_README.md](AI_README.md).
