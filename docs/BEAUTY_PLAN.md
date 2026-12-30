# ZRIDE BEAUTY PLAN — making every visitor say "wow"

> Created in v5.1.0 (2026-12-30). This is the master plan for making Zride very, very
> beautiful, attractive and cool — the plan the boss asked for. Section 1 is already
> shipped in v5.1.0; sections 2-6 are the roadmap for the next sessions.

## 0. Guiding principles (never break these)

1. **Beauty must never hide text or UI.** Every FX layer sits behind content
   (`z-index:-1` + a readable scrim), stays translucent, and never eats a tap.
2. **Performance is a feature of beauty.** Only GPU-friendly work (transform, opacity,
   filter on small surfaces). The FX engine already ships a perfGuard + High/Balanced/Eco
   levels — every new effect must respect them.
3. **One visual language.** Orbitron/Exo 2 display type, Sora body, the Zride violet→
   cyan→amber gradient family, dark-glass surfaces. New screens copy the system, not
   invent a new one.
4. **Verify with eyes, not just tests.** Screenshot → VLM review → fix → re-shoot until
   the verdict is "ship-ready" (this is how the v5.1 FX squares reached 8.4/10).

## 1. SHIPPED in v5.1.0 ✅

- **FXSQ squares** — the boss's 🟧 request: rounded dark squares with *living FX inside*
  (⚡ lightning flashes, 🔥 burning fire, 🌌 aurora bands, plasma sheen, ❄ ice sparkle),
  white text on top, glow ring + colored edge per variant. Applied to: splash wordmark,
  header + drawer ZRIDE chips, the 3 welcome-carousel headlines, all 8 Account-Galaxy
  card titles, Everything Hub hero, FX Studio title, Z-OS title, wallet balance,
  ZARA's subtitle tag. `data-fxsq="bolt|fire|aurora|plasma|ice"` on any future element
  gets squared automatically (MutationObserver).
- **Quiet FX rotation** — no more scene-name pills or announcements; 21 cinematic
  scenes crossfade silently every 5s.
- **ZARA talks at real events** — voice + Devanagari/romanized subtitles at ride
  booked / driver accepted / trip start / arrived / food stages / wallet / OTP.
- **Beauty layer** — CTA sheen sweep on primary buttons, tile hover lift (PC),
  bolder text contrast inside FX squares.
- Stale v4.4/v4.9 version stamps cleaned up everywhere.

## 2. First-impression corridor (splash → carousel → phone → galaxy) — polish the entry

- [ ] Splash: city-skyline parallax + a slow camera push-in; the bolt logo draws
      itself (SVG stroke animation) before the FXSQ wordmark lands.
- [ ] Carousel: give each slide its own ambient tint (violet / teal / amber) that
      crossfades with the slide; add a subtle 3D tilt on the mascot art.
- [ ] Phone step: big friendly +977 field with country flag chip, animated keypad
      glow; OTP boxes fill with a small pop.
- [ ] Galaxy: stagger the 8 cards in a true orbit (they already pop in — add a slow
      idle float per card); selected card gets an FXSQ-style aura pulse.

## 3. Home & dashboards — the "expensive app" feel

- [ ] Header: glass blur on scroll, weather-aware greeting gradient (sunny = warm).
- [ ] Tiles: keep 3D icons; add a soft colored ambient glow under each tile that
      matches its icon (already prototyped in hub chips); pressed state spring is
      already in — add a tiny icon jiggle on press.
- [ ] Section headers: replace plain h2 with FXSQ on the two most important screens
      per role (e.g. Rides + Wallet for customers), keep the rest clean.
- [ ] Numbers everywhere (balance, fares, XP) get a count-up animation on first paint.
- [ ] Empty states and skeleton loaders already exist — add a mascot illustration to
      the three most-visited empty states.

## 4. Motion system — one timing language app-wide

- [ ] Standardize: enter 240ms cubic-bezier(.2,.8,.2,1), exit 160ms, press spring
      cubic-bezier(.34,1.56,.64,1) — already used in places, make it global (p01b_css
      tokens: --easeIn/--easeOut/--spring).
- [ ] Screen transitions: current fade is fine — add a 6px slide-up on open for
      sheets (pill/sheet already springy).
- [ ] FX Studio: intensity slider should live-preview the scene behind the dialog.

## 5. "Wow" moments (the cool factor)

- [ ] Booking a ride: when the driver accepts, a lightning bolt strikes from the top
      of the screen to the driver pin (ties into ZARA's accept line).
- [ ] Wallet top-up: coins of light fall into the balance FXSQ square.
- [ ] Level-up (Life XP): full-screen aurora burst + ZARA says congrats.
- [ ] Everything Hub: category sections get a one-time staggered icon cascade on
      first open (it already has hero FX).

## 6. Verification loop (how we keep it beautiful)

1. `bash scripts/shoot_v51.sh` (full pages) + `shoot_v51_el.sh` (element crops).
2. `z-ai vision` review with the 4 questions: text readable? FX alive? bugs? /10.
3. Fix in parts (never the built index.html), rebuild, re-shoot, re-review.
4. Keep `test_v51.sh` + legacy suites green after every change — beauty never
   breaks a flow.

## 7. Non-goals / guardrails

- No new fonts, no new color families, no full-screen modal takeovers, no autoplay
  audio (ZARA speaks only after the first user gesture), no effects above text
  without a scrim, no more than ~15 simultaneous animated elements per screen on
  Eco perf level.
