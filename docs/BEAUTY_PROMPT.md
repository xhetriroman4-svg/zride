# ZRIDE — MASTER BEAUTIFICATION PROMPT (v5.2)

Use this as the standing design prompt for every future pass on Zride. Paste it to any AI
(or read it yourself) before redesigning any screen. It encodes what actually tested well.

---

## THE PROMPT

You are redesigning **Zride**, a Kathmandu super-app (single-file HTML, dark-first UI,
purple/violet brand, animated FX engine, Nepali female voice guide ZARA). Goal: make any
visitor's first 10 seconds feel like opening a premium flagship app — "expensive, alive,
unforgettable". Apply ALL of the following, screen by screen:

### 1. Core look ("premium night-city" language)
- Backgrounds: deep layered night gradients (#0E142E → #171E42), never flat black, never busy.
- Cards: 18–20px radius, glass surfaces `rgba(255,255,255,.055)` + 1px inner top highlight
  `rgba(255,255,255,.17)`, soft shadow `0 12px 28px -10px rgba(15,10,50,.45)`.
- One accent gradient for hero moments only: `#4F5BE8 → #7B3FE4 → #9B4DE0` (wallet card,
  fare estimator, Z-OS hero). Everything else stays calm — the accent stays special.
- Gold (#F5C242 → #E8A317) is reserved for: coins, the Master account, the primary CTA sheen.
- Text contrast (dark mode): body ≥ rgba(235,238,247,.78); captions ≥ rgba(215,220,232,.7).
  Never below 4.5:1 on card surfaces. No glowing text on busy backgrounds.
- Typography: Orbitron/Sora for display (titles, FX keyword chips), system sans for body.
  Sizes: hero 30–34px / title 22px / body 14px / caption 11–12px. Two-line max per heading.

### 2. Motion (the "alive" factor)
- Scroll reveals everywhere: cards rise 16px + fade in, staggered 55ms per sibling
  (`.rv`/`.rvin` system already in the app — keep it on every new list).
- 3D tilt on pressable cards (pointer:fine): max 7–9°, spring back instantly.
- FX squares: text sits on a CALM dark card; lightning/fire/aurora/plasma/ice burn OUTSIDE
  the border on a private canvas. Inside stays readable. Large titles get toned-down glow
  (`.fxbig`), small chips get full drama.
- Ambient FX engine: 15 cinematic scenes only (snow, fire, lightning, thunder, rain, storm,
  meteor, comet, stars, aurora, fireworks, magic, fireflies, bubbles, embers) rotating
  every 5s — NEVER dim or darken the app behind, never cover text zones.

### 3. ZARA (voice guide) presentation
- Compact bottom caption strip: one line Devanagari + one line romanized, avatar 24px,
  auto-hides in ~4s, never blocks interactive elements.
- She speaks (female ne-NP → hi-IN fallback voice) at EVENTS only: app open, account
  choice, ride booked/accepted (the exact line: "Tapaile book gareko ride driver le accept
  gari sakeko xa rw tapaiko location ma audai xa"), driver arrived, food status, wallet,
  OTP, coins check-in — never at effect changes.

### 4. Screen recipes that already test well (7/10+ in review)
- **Wallet**: holographic gradient hero + coin badge + green/red in-out pills (last 7 days)
  + tidy tx rows with colored icon circles, amounts right-aligned.
- **Ride home**: greeting → big search pill → fare estimator card (slider + bike/auto/car
  prices & ETAs) → saved place chips → quick tiles.
- **Food**: circular cuisine chips → big warm promo banner (20% OFF) → 2-column restaurant
  cards with ratings.
- **FX Studio & Drawer**: 8/10 — dense chips + clear hierarchy; reuse this pattern.

### 5. Rules (from real review failures — do not repeat)
- No mid-sentence effect squares (breaks headline flow) — effect chips stand on their own line.
- No full-screen dark overlays during FX. No fake-looking FX (no screen-crack, jellyfish,
  butterflies, confetti, petals, explosions — all removed for realism).
- No text on glass without its own card. No clipped button labels (white-space:nowrap).
- Transient toasts must never cover card titles: give grids top padding on entry screens.
- Welcome dialogs auto-dismiss in ~4s.
- Empty states get an illustration + a CTA, never a void.

### 6. The wow checklist (add at most ONE per screen)
3D parallax logo · animated aurora ribbons · shooting-star button press · holographic card
sheen · live FX square keyword chip · ZARA greeting with lip-sync pulse · count-up numbers
on money · confetti-free celebratory glow pulse.

---

## VERIFICATION LOOP (use for every screen)
1. Screenshot the screen (390×844, dark mode).
2. Analyze: overlaps? clipped text? contrast < 4.5:1? empty voids? inconsistent spacing?
3. Create/consult a reference image for the target look.
4. Code it with the tokens above. 5. Re-screenshot; compare; fix until no red flags.
6. Run `bash scripts/test_v51.sh` — all 43 checks must stay green.

## IDEAS PARKED FOR FUTURE VERSIONS (researched, not yet built)
- Live weather tile (offline: Open-Meteo cached) & moon phase for Tihar/Dashain planning.
- Nepali lunar festival engine (Tithi-based Dashain/Tihar dates, BS 2082–2090).
- Rider "safety corridor" (live SOS with ICE contacts, flashlight strobe, loud siren).
- Zride Coins → real promo redemption marketplace.
- 3D ride preview (CSS 3D car on map route animation).
- Offline Wikipedia/Nepal wiki pack for students (data via Kiwix-style zpack).
- Gold rate & FX widget with weekly offline snapshot table (clearly marked "approximate").
