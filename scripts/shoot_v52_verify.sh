#!/usr/bin/env bash
# v5.2 — verify new features + re-shoot upgraded screens
cd /home/z/my-project/zride/app
OUT=/home/z/my-project/download/screenshots-v52
mkdir -p "$OUT"
B="agent-browser"
[ -z "$(pgrep -f 'http.server 8865')" ] && (python3 -m http.server 8865 >/tmp/s52srv.log 2>&1 &) ; sleep 1
$B open "http://localhost:8865/index.html" >/dev/null 2>&1
$B set viewport 390 844 >/dev/null 2>&1
sleep 2.6
echo "=== [A] feature presence checks ==="
$B eval "JSON.stringify({wallet2:!!document.querySelector('.balcard.bal2'),pills:!!document.querySelector('.iopills'),coinChip:!!document.getElementById('coinChip'),fare:!!document.getElementById('fareEst'),foodHeroLater:'pending',bsTab:!!document.querySelector('[data-tl=bs]'),rv:document.querySelectorAll('.rv').length,rvin:document.querySelectorAll('.rvin').length,fxbig:document.querySelectorAll('.fxsq.fxbig').length})" 2>/dev/null
$B eval "document.getElementById('wSkip').click()" >/dev/null 2>&1; sleep 0.4
$B eval "document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click()" >/dev/null 2>&1; sleep 0.5
$B eval "document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click()" >/dev/null 2>&1; sleep 1.3
$B eval "document.querySelector('#authRoles .gcard[data-role=master]').click()" >/dev/null 2>&1; sleep 1.6
$B eval "UI.closeDialog();'ok'" >/dev/null 2>&1
echo "=== [B] home sheet with fare estimator ==="
$B eval "UI.sheets&&UI.sheets('home')||document.getElementById('sh-home').classList.add('open');'home'" >/dev/null 2>&1; sleep 1
$B screenshot "$OUT/v52_home_fare.png" >/dev/null 2>&1
$B eval "document.getElementById('frKm').value=18;document.getElementById('frKm').dispatchEvent(new Event('input'));document.getElementById('frKmLbl').textContent" 2>/dev/null
echo ""
echo "=== [C] wallet v2 ==="
$B eval "UI.show('scr-wallet')" >/dev/null 2>&1; sleep 1
$B eval "JSON.stringify({bal2:!!document.querySelector('.balcard.bal2'),inPill:document.querySelector('.pillIn')&&document.querySelector('.pillIn').textContent,outPill:document.querySelector('.pillOut')&&document.querySelector('.pillOut').textContent,coin:!!document.getElementById('coinChip')})" 2>/dev/null
$B screenshot "$OUT/v52_wallet2.png" >/dev/null 2>&1
echo ""
echo "=== [D] BS date tool ==="
$B eval "TOOLS.open();TOOLS.tab='bs';TOOLS.render();TOOLS.bsToday().y+'-'+TOOLS.bsToday().m+'-'+TOOLS.bsToday().d" 2>/dev/null
$B eval "JSON.stringify({today:TOOLS.bsToday(),t2083:TOOLS.bsToAd(2083,9,15),adCheck:TOOLS.adToBs('2026-12-30')})" 2>/dev/null
$B screenshot "$OUT/v52_bsdate.png" >/dev/null 2>&1
echo ""
echo "=== [E] food hero + render ==="
$B eval "FOOD.open();'food'" >/dev/null 2>&1; sleep 0.9
$B eval "JSON.stringify({hero:!!document.getElementById('foodHero'),cuisines:document.querySelectorAll('#foodCuisines .cat-chip').length,restaurants:document.querySelectorAll('#foodList .bizcard').length})" 2>/dev/null
$B screenshot "$OUT/v52_food_hero.png" >/dev/null 2>&1
echo ""
echo "=== [F] galaxy reveal state ==="
$B eval "JSON.stringify({rv:document.querySelectorAll('.rv').length,rvin:document.querySelectorAll('.rvin').length,gcards:document.querySelectorAll('.gcard').length})" 2>/dev/null
echo "done"
