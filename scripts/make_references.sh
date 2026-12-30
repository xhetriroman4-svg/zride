#!/usr/bin/env bash
# Generate beautified REFERENCE designs for the 6 weakest screens (detailed prompts)
REF=/home/z/my-project/download/references-v52
mkdir -p "$REF"

z-ai image -s 768x1344 -o "$REF/galaxy.png" -p "Premium mobile app UI design, 390x844 phone screen, dark violet night sky theme: 'Choose your world' account selection screen. Header: bold white title 'Choose your world' with small subtitle. Grid of 8 account cards in 2 columns, equal heights, generous padding, rounded 20px glassmorphism surfaces with subtle neon rim light, each card has one crisp emoji badge in a soft glowing circle, clear two-line labels, nothing truncated. Last card is special golden 'Master' card with crown glow. Deep-space star speckles in background, elegant violet gradient, flawless readable contrast, dribbble-quality UI screenshot, no watermark." &

z-ai image -s 768x1344 -o "$REF/wallet.png" -p "Premium mobile fintech wallet UI design, 390x844 phone screen, dark theme: large perfectly-fitting holographic balance card (deep indigo to violet gradient) with crisp white balance figure 'रु 12,480', small gold coins badge, tidy income/expense pill chips with green and red accents. Below: clean transaction list with colorful icon circles, merchant names, amounts aligned right in white, dates in muted gray, perfectly even spacing, rounded rows. Zride wallet header. Premium dark aesthetic, subtle glows, flawless typography, dribbble-quality UI screenshot, no watermark." &

z-ai image -s 768x1344 -o "$REF/zos.png" -p "Premium mobile fintech ledger dashboard UI, 390x844 phone screen, dark theme: 'Z-OS' header with plasma-glow accent. Hero summary strip with total balance in large type, then elegant rounded cards grouped into sections (Khata ledger, Balances, Quick actions) with clear section headers, monospace-aligned numbers, small colorful icon chips per row, soft separators, one primary gradient CTA button. Structured, scannable, premium dark violet fintech aesthetic, perfect spacing, dribbble-quality UI screenshot, no watermark." &

z-ai image -s 768x1344 -o "$REF/ride.png" -p "Premium ride-hailing app home UI design, 390x844 phone screen, dark theme: big greeting header 'Namaste, Roman', rounded search card 'Where are you going?', row of saved-place shortcut chips with icons (Home, Office, Airport), a fare estimator card showing distance, time and price with violet gradient, horizontal scroller of ride-type cards (Bike, Auto, Car) with icons, prices and ETAs. Dark premium theme, violet and gold accents, glassmorphism cards, soft glows, generous spacing, dribbble-quality UI screenshot, no watermark." &

z-ai image -s 768x1344 -o "$REF/food.png" -p "Premium food delivery app home UI design, 390x844 phone screen, dark theme: category chip scroller (Pizza, Momo, Chowmein, Thakali, Burger) with colorful circular icons, hero banner card with appetizing food photo and promo badge, 2-column grid of restaurant cards with photos, names, star ratings, delivery time and small price chips. Dark premium theme, warm orange-red accents, rounded cards, perfect spacing and typography, appetizing, dribbble-quality UI screenshot, no watermark." &

z-ai image -s 768x1344 -o "$REF/chat.png" -p "Premium messaging app home UI design, 390x844 phone screen, dark theme: tidy header with avatar and online badge, search bar, conversation list with 6 rows: colorful gradient avatar circles, contact names in white, last-message preview in muted gray, timestamps, violet unread badges, one pinned group chat on top with soft highlight. Dark premium theme, rounded rows, soft glows, flawless spacing, a messaging app that looks alive, dribbble-quality UI screenshot, no watermark." &

wait
ls -la "$REF"
