#!/usr/bin/env bash
# Zride v5.1.0 — visual evidence: FX squares, ZARA, quiet rotation
cd /home/z/my-project/zride/app
OUT=/home/z/my-project/download/screenshots-v51
mkdir -p "$OUT"
(python3 -m http.server 8864 >/tmp/s51srv.log 2>&1 &)
sleep 1
B="agent-browser"
$B open "http://localhost:8864/index.html" >/dev/null 2>&1
$B set viewport 390 844 >/dev/null 2>&1
sleep 0.7
$B screenshot "$OUT/v51_1_splash_fxsq.png" >/dev/null 2>&1
sleep 2.4
$B screenshot "$OUT/v51_2_carousel_fire.png" >/dev/null 2>&1
$B eval "document.getElementById('wNext').click()" >/dev/null 2>&1; sleep 0.6
$B screenshot "$OUT/v51_3_carousel_aurora.png" >/dev/null 2>&1
$B eval "document.getElementById('wSkip').click()" >/dev/null 2>&1; sleep 0.5
$B eval "document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click()" >/dev/null 2>&1; sleep 0.5
$B eval "document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click()" >/dev/null 2>&1; sleep 1.2
$B screenshot "$OUT/v51_4_galaxy_squares.png" >/dev/null 2>&1
$B eval "document.querySelector('#authRoles .gcard[data-role=master]').click()" >/dev/null 2>&1; sleep 1.2
$B screenshot "$OUT/v51_5_master_dash.png" >/dev/null 2>&1
$B eval "typeof EVERY!=='undefined'&&EVERY.open()" >/dev/null 2>&1; sleep 1
$B screenshot "$OUT/v51_6_hub_fire_sq.png" >/dev/null 2>&1
$B eval "EVERY.close();UI.show('scr-wallet')" >/dev/null 2>&1; sleep 0.8
$B screenshot "$OUT/v51_7_wallet_aurora.png" >/dev/null 2>&1
$B eval "UI.show('scr-zos')" >/dev/null 2>&1; sleep 0.8
$B screenshot "$OUT/v51_8_zos_plasma.png" >/dev/null 2>&1
$B eval "FX.mode('lightning');ZRv5.voice.line(ZRv5.L.ride_accepted)" >/dev/null 2>&1; sleep 1
$B screenshot "$OUT/v51_9_zara_talks.png" >/dev/null 2>&1
sleep 4
$B eval "ZRv5.voice.say('driver_arrived')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/v51_10_zara_bubble.png" >/dev/null 2>&1
$B close >/dev/null 2>&1
pkill -f "http.server 8864" 2>/dev/null
echo "done → $OUT"
