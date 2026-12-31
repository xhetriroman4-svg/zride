#!/usr/bin/env bash
# Zride v5.2 — FULL app journey screenshots (every flagship part)
cd /home/z/my-project/zride/app
OUT=/home/z/my-project/download/screenshots-v52
mkdir -p "$OUT"
B="agent-browser"
[ -z "$(pgrep -f 'http.server 8865')" ] && (python3 -m http.server 8865 >/tmp/s52srv.log 2>&1 &) ; sleep 1

$B open "http://localhost:8865/index.html" >/dev/null 2>&1
$B set viewport 390 844 >/dev/null 2>&1
sleep 0.9
$B screenshot "$OUT/j01_splash.png" >/dev/null 2>&1
sleep 2.2
$B screenshot "$OUT/j02_carousel1.png" >/dev/null 2>&1
$B eval "document.getElementById('wNext').click()" >/dev/null 2>&1; sleep 0.7
$B screenshot "$OUT/j03_carousel2.png" >/dev/null 2>&1
$B eval "document.getElementById('wNext').click()" >/dev/null 2>&1; sleep 0.7
$B screenshot "$OUT/j04_carousel3.png" >/dev/null 2>&1
$B eval "document.getElementById('wSkip').click()" >/dev/null 2>&1; sleep 0.5
$B screenshot "$OUT/j05_phone.png" >/dev/null 2>&1
$B eval "document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click()" >/dev/null 2>&1; sleep 0.6
$B screenshot "$OUT/j06_otp.png" >/dev/null 2>&1
$B eval "document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click()" >/dev/null 2>&1; sleep 1.3
$B screenshot "$OUT/j07_galaxy.png" >/dev/null 2>&1
$B eval "document.querySelector('#authRoles .gcard[data-role=master]').click()" >/dev/null 2>&1; sleep 1.4
$B screenshot "$OUT/j08_master_dash.png" >/dev/null 2>&1
$B eval "window.scrollTo(0,520)" >/dev/null 2>&1; sleep 0.6
$B screenshot "$OUT/j09_dash_scroll.png" >/dev/null 2>&1
$B eval "window.scrollTo(0,0)" >/dev/null 2>&1
$B eval "typeof EVERY!=='undefined'&&EVERY.open()" >/dev/null 2>&1; sleep 1.2
$B screenshot "$OUT/j10_hub.png" >/dev/null 2>&1
$B eval "EVERY.close();UI.show('scr-wallet')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j11_wallet.png" >/dev/null 2>&1
$B eval "UI.show('scr-zos')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j12_zos.png" >/dev/null 2>&1
$B eval "UI.show('scr-shop')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j13_ride_home.png" >/dev/null 2>&1
$B eval "UI.show('scr-food')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j14_food.png" >/dev/null 2>&1
$B eval "UI.show('scr-bazaar')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j15_bazaar.png" >/dev/null 2>&1
$B eval "UI.show('scr-chat')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j16_chat.png" >/dev/null 2>&1
$B eval "UI.show('scr-settings')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j17_settings.png" >/dev/null 2>&1
$B eval "UI.show('scr-tools')" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j18_tools.png" >/dev/null 2>&1
$B eval "FX.studio()" >/dev/null 2>&1; sleep 0.9
$B screenshot "$OUT/j19_fxstudio.png" >/dev/null 2>&1
$B eval "UI.closeDialog();document.querySelector('.drawer')&&document.querySelector('.drawer').classList.add('open')" >/dev/null 2>&1; sleep 0.8
$B screenshot "$OUT/j20_drawer.png" >/dev/null 2>&1
$B close >/dev/null 2>&1
echo "shot 20 journey screens -> $OUT"
ls "$OUT" | wc -l
