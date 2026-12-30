#!/usr/bin/env bash
# Zride v5.2.0 "ZARA talks + FX squares" — quiet FX rotation, event voice, FXSQ badges
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
br(){ local out; out=$(agent-browser eval "$2" 2>&1 | tail -1)
  if [[ "$out" == *"true"* || "$out" == *"ok"* ]]; then echo "  ok  $1"; pass=$((pass+1));
  else echo "  FAIL $1 → $out"; fail=$((fail+1)); fi }

echo "[1] build + guards"
python3 scripts/build_app.py
ck "manifest emitted"      "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"      "python3 scripts/check_dup_ids.py"

echo "[2] quiet FX — no scene-name texts anywhere, rotation intact"
ck "no fxTag element"      "! rg -q 'fxTag' $P/p55_fx.html $P/p70_zr5.html $I"
ck "no FX callout in ZARA" "! rg -q 'prabhav' $P/p70_zr5.html"
ck "tag() removed"         "! rg -q 'this\.tag\(' $P/p55_fx.html"
ck "15 scenes live, 6 fakes cut"  "[ \$(rg -o 'this.E.[a-z]*=.name:' $P/p55_fx.html $P/p55b_fx2.html | wc -l) -eq 15 ]"
ck "5s rotation kept"     "rg -q 'this.ri=setInterval' $P/p55_fx.html"

echo "[3] ZARA talks at real events (corpus + wiring)"
ck "driver-accepted line"  "rg -q 'accept गरिसकेको छ र तपाईंको location मा आउँदैछ' $P/p70_zr5.html"
ck "romanized exact line"  "rg -q 'Tapaile book gareko ride driver le accept gari sakeko xa rw tapaiko location ma audai xa' $P/p70_zr5.html"
ck "trip start + done"     "rg -q 'trip_start:' $P/p70_zr5.html && rg -q 'trip_done:' $P/p70_zr5.html"
ck "wallet lines"          "rg -q 'wallet_top:' $P/p70_zr5.html && rg -q 'wallet_low:' $P/p70_zr5.html"
ck "food flow lines"       "rg -q 'food_confirmed:' $P/p70_zr5.html && rg -q 'food_preparing:' $P/p70_zr5.html && rg -q 'food_onway:' $P/p70_zr5.html && rg -q 'food_delivered:' $P/p70_zr5.html"
ck "driver + otp lines"    "rg -q 'driver_order:' $P/p70_zr5.html && rg -q 'otp_sent:' $P/p70_zr5.html"
ck "corpus >= 20 lines"    "[ \$(rg -o '^ *[a-z_]+:\{np:' $P/p70_zr5.html | wc -l) -ge 20 ]"
ck "toast→voice mappings"  "rg -q 'wallet topped up' $P/p70_zr5.html && rg -q 'restaurant confirmed' $P/p70_zr5.html && rg -q 'verification code sent' $P/p70_zr5.html"
ck "ride flow emits"       "rg -q 'ZRv5.L.ride_booked' $P/p06_rider.html && rg -q 'ZRv5.L.ride_accepted' $P/p06_rider.html"
ck "trip flow emits"       "rg -q 'ZRv5.L.trip_start' $P/p06_rider.html && rg -q 'ZRv5.L.trip_done' $P/p06_rider.html"
ck "fx key deleted"        "! rg -q \"fx:\{np:\" $P/p70_zr5.html"

echo "[4] FXSQ — squares with living FX inside, text on top"
ck "FXSQ component"        "rg -q 'window.FXSQ=' $P/p70_zr5.html && rg -q \"classList.add\\('fxsq'\" $P/p70_zr5.html"
ck "bolt+fire+aurora+plasma css" "rg -q 'fx-bolt' $P/p70_zr5.html && rg -q 'fx-fire' $P/p70_zr5.html && rg -q 'fx-aurora' $P/p70_zr5.html && rg -q 'fx-plasma' $P/p70_zr5.html"
ck "auto-upgrade observer" "rg -q 'MutationObserver' $P/p70_zr5.html"
ck "splash wordmark sq"    "rg -q 'data-fxsq=\"bolt\">Z<b>ride' $P/p02_body1.html"
ck "brand chips sq"        "[ \$(rg -c 'data-fxsq=\"bolt\"' $P/p02_body1.html $P/p03_body2.html | awk -F: '{s+=\$2}END{print s}') -ge 3 ]"
ck "carousel fx words"     "rg -q 'fxkey.*data-fxsq=\"fire\"' $P/p02_body1.html && rg -q 'data-fxsq=\"aurora\">8 WORLDS' $P/p02_body1.html && rg -q 'data-fxsq=\"plasma\">100% OFFLINE' $P/p02_body1.html"
ck "galaxy card titles sq" "rg -qF 'data-fxsq=\"aurora\">\${d.t}' $P/p64_onboard.html"
ck "hub hero fire sq"      "rg -q 'data-fxsq=\"fire\">Everything Hub' $P/p69_everything.html"
ck "wallet balance sq"     "rg -qF 'id=\"walletBal\" data-fxsq=\"aurora\"' $P/p03_body2.html && rg -q '\\.wv' $P/p07_screens.html"
ck "Z-OS plasma sq"        "rg -q 'data-fxsq=\"plasma\">Z-OS' $P/p71_os.html"
ck "beauty layer"          "rg -q 'ctaSheen' $P/p70_zr5.html"

echo "[5] versions"
ck "ZRv5 5.2.0"            "rg -q \"ver:'5.2.0'\" $P/p70_zr5.html"
ck "manifest 22/5.2.0"     "rg -q 'versionCode=\"22\"' app/android/AndroidManifest.xml && rg -q '5.2.0' app/android/AndroidManifest.xml"
ck "about line v5.2.0"     "rg -qF 'v5.2.0 • beauty engine + BS calendar edition' $P/p64_onboard.html"

echo "[6] live browser verification"
cd app && (python3 -m http.server 8863 >/tmp/t51srv.log 2>&1 &) && cd .. && sleep 1
agent-browser open "http://localhost:8863/index.html" >/dev/null 2>&1
agent-browser set viewport 390 844 >/dev/null 2>&1
agent-browser wait 2400 >/dev/null 2>&1
agent-browser wait --fn "typeof ZRv5!=='undefined'&&typeof FX!=='undefined'&&FX.E&&FX.E.snow&&typeof FXSQ!=='undefined'" --timeout 15000 >/dev/null 2>&1 || true
br "ZRv5 5.2.0 loaded"       "typeof ZRv5==='object'&&ZRv5.ver==='5.2.0'"
br "FX running, 15 scenes"    "FX.ORDER.length===15&&FX.mode_!=='off'"
br "no fxTag pill in DOM"     "!document.getElementById('fxTag')"
br "FXSQ upgraded on splash"  "document.querySelectorAll('.fxsq').length>=3"
br "galaxy titles squared"    "document.querySelectorAll('#authRoles .fxsq').length>=8"
br "ZARA exact line present"  "ZRv5.L.ride_accepted&&ZRv5.L.ride_accepted.rom.indexOf('Tapaile book gareko ride driver le accept gari sakeko xa rw tapaiko location ma audai xa')===0"
br "corpus has 20+ lines"     "Object.keys(ZRv5.L).length>=20"
br "wallet span target ok"    "(function(){var w=document.getElementById('walletBal');return !!w&&!!w.querySelector('.wv')})()"
for W in 320 360 414; do
  agent-browser set viewport $W 800 >/dev/null 2>&1; sleep 0.3
  br "no horizontal overflow @${W}px" "document.documentElement.scrollWidth<=window.innerWidth+1"
done
agent-browser close >/dev/null 2>&1
pkill -f "http.server 8863" 2>/dev/null || true

echo; echo "RESULT: PASS $pass / FAIL $fail"
[ "$fail" -eq 0 ] && echo "ALL GREEN ✅"
exit $([ "$fail" -eq 0 ] && echo 0 || echo 1)
