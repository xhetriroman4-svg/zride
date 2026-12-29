#!/usr/bin/env bash
# Zride v5.1.0 — element-level FXSQ pixel evidence (v2, correct visibility timing)
cd /home/z/my-project/zride/app
OUT=/home/z/my-project/download/screenshots-v51
mkdir -p "$OUT"
rm -f "$OUT"/el_*.png
(python3 -m http.server 8867 >/tmp/s67.log 2>&1 &)
sleep 1
B="agent-browser"
$B open "http://localhost:8867/index.html" >/dev/null 2>&1
$B set viewport 390 844 >/dev/null 2>&1
sleep 0.5
$B screenshot "#splash h1.fxsq" "$OUT/el_splash_bolt.png" >/dev/null 2>&1
sleep 2.6
$B screenshot ".wslide.on span.fxsq" "$OUT/el_carousel_fire.png" >/dev/null 2>&1
$B eval "document.getElementById('wSkip').click()" >/dev/null 2>&1; sleep 0.4
$B eval "document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click()" >/dev/null 2>&1; sleep 0.4
$B eval "document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click()" >/dev/null 2>&1; sleep 1.2
$B screenshot "h4.fxsq" "$OUT/el_galaxy_aurora.png" >/dev/null 2>&1
$B eval "document.querySelector('#authRoles .gcard[data-role=master]').click()" >/dev/null 2>&1; sleep 1.6
$B screenshot ".brand-chip b.fxsq" "$OUT/el_chip_bolt.png" >/dev/null 2>&1
$B eval "typeof EVERY!=='undefined'&&EVERY.open()" >/dev/null 2>&1; sleep 1
$B screenshot ".ev-hero span.fxsq" "$OUT/el_hub_fire.png" >/dev/null 2>&1
$B eval "EVERY.close();UI.show('scr-wallet')" >/dev/null 2>&1; sleep 0.8
$B screenshot "#walletBal" "$OUT/el_wallet_aurora.png" >/dev/null 2>&1
$B eval "UI.show('scr-zos')" >/dev/null 2>&1; sleep 0.8
$B screenshot "h2 span.fxsq" "$OUT/el_zos_plasma.png" >/dev/null 2>&1
$B close >/dev/null 2>&1
pkill -f "http.server 8867" 2>/dev/null
echo done
