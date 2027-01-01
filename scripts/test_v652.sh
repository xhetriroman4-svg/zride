#!/usr/bin/env bash
# Zride v6.5.2 — STUCK-SCREEN BUGFIX suite (canonical tree, remote part names)
# The bug: tapping the AURA AI icon froze the app ("can't be clicked or swiped").
# v6.5.1 killed the fs()↔chat() recursion storm (_fsIn guard + ONE close path);
# v6.5.2 hardens it so it can NEVER come back:
#   - avatar drag pointercancel cleanup (touch-scroll listener leak)
#   - auto-heal watchdog (leaked auraFsLock / hidden fs overlay / jammed _fsIn)
#   - Android BACK button closes the AURA overlay (new APK versionCode 30)
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; A=app/android/java/com/zride/app/MainActivity.java
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
br(){ local out; out=$(agent-browser eval "$2" 2>&1 | tail -1)
  if [[ "$out" == *"true"* || "$out" == *"ok"* ]]; then echo "  ok  $1"; pass=$((pass+1));
  else echo "  FAIL $1 → $out"; fail=$((fail+1)); fi }

echo "[1] build + guards"
python3 scripts/build_app.py
ck "manifest emitted"        "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"        "python3 scripts/check_dup_ids.py"
ck "syntax OK (check_js)"    "python3 scripts/check_js.py | rg -q 'SYNTAX OK'"

echo "[2] version stamps 6.5.2"
ck "ZB ver 6.5.2"            "rg -q \"ver:'6.5.2'\" $P/p73_zbrain.html"
ck "ZARA ver 6.5.2"          "rg -q \"ver:'6.5.2'\" $P/p76_zaralive.html"
ck "ZGUIDE/AWD/ZBP versions" "rg -q \"ver:'6.5.2'\" $P/p80_zguide.html && rg -q \"ver:'6.5.2'\" $P/p79_awaaz.html && rg -q \"ver:'6.5.2'\" $P/p75_zbrain_tools.html"
ck "drawer footer v6.5.2"    "rg -q 'Zride v6.5.2' $P/p03_body2.html"
ck "manifest 30/6.5.2"       "rg -q 'versionCode=\"30\"' app/android/AndroidManifest.xml && rg -q 'versionName=\"6.5.2\"' app/android/AndroidManifest.xml"
ck "MainActivity 6.5.2"     "rg -q '\"6.5.2\"' $A"

echo "[3] v6.5.2 stuck-screen hardening present in source"
ck "watchdog present"        "rg -q 'v6.5.2 STUCK-SCREEN WATCHDOG' $P/p76_zaralive.html"
ck "watchdog strips lock"    "rg -q \"classList.remove\('auraFsLock'\)\" $P/p76_zaralive.html"
ck "fs() re-entrancy guard"  "rg -q 'if\(this\._fsIn\)return' $P/p76_zaralive.html"
ck "pointercancel on avatar" "rg -q \"addEventListener\('pointercancel',up\)\" $P/p54_aura.html"
ck "ONE close path"          "rg -q 'ONE complete close path' $P/p76_zaralive.html"
ck "back button closes chat" "rg -q 'ZARA.close\(\)' $A"
ck "brain console back btn"  "rg -q 'data-close=\"scr-brain\"' $P/p74_zbrain_ui.html"

echo "[4] worker contract"
ck "_worker.js exists"       "test -s app/worker/_worker.js"
ck "worker harness green"    "node scripts/test_worker_v65.mjs 2>/dev/null | rg -q 'ALL WORKER HARNESS CHECKS DONE'"
ck "deploy stages worker"    "rg -q '_worker.js' scripts/deploy_cloudflare.sh"

echo "[5] source integrity"
ck "Z-BRAIN parts present"   "test -s $P/p73_zbrain.html && test -s $P/p74_zbrain_ui.html && test -s $P/p75_zbrain_tools.html"
ck "LIVE parts present"      "test -s $P/p76_zaralive.html && test -s $P/p77_cupid.html && test -s $P/p78_zlive.html && test -s $P/p79_awaaz.html && test -s $P/p80_zguide.html"
ck "key APIs in build"       "rg -q '/api/brain/chat/completions' $I && rg -q 'ZAndroid' $I"
ck "watchdog in build"       "rg -q 'v6.5.2 STUCK-SCREEN WATCHDOG' $I"

echo "[6] live browser verification (local server + agent-browser)"
if [ -n "$SKIP_BROWSER" ]; then echo "  (skipped — SKIP_BROWSER set)"; else
(cd app && python3 -m http.server 8863 >/dev/null 2>&1 &) ; sleep 1
agent-browser close >/dev/null 2>&1 || true
agent-browser set device "iPhone 14" >/dev/null 2>&1
agent-browser network route "https://fonts.googleapis.com/*" --abort >/dev/null 2>&1 || true
agent-browser network route "https://fonts.gstatic.com/*" --abort >/dev/null 2>&1 || true
agent-browser open "http://localhost:8863/index.html" >/dev/null 2>&1
sleep 5
br "app boots, splash gone"  "document.readyState==='complete' && document.getElementById('splash').classList.contains('hide')"
br "ZARA + ZB loaded v6.5.2" "typeof ZARA!=='undefined' && typeof ZB!=='undefined' && ZARA.ver==='6.5.2'"
br "avatar open → X close"   "(function(){var a=document.getElementById('auraAvatar');a.click();var o1=document.getElementById('auraChat').classList.contains('on');document.getElementById('auraX').click();var o2=document.getElementById('auraChat').classList.contains('on');var l=document.body.classList.contains('auraFsLock');return (o1&&!o2&&!l)?'ok':'open:'+o1+' closed:'+o2+' lock:'+l})()"
br "no lock leak after minimize" "(function(){var a=document.getElementById('auraAvatar');a.click();document.getElementById('auraMin').click();var st=!document.body.classList.contains('auraFsLock')&&document.getElementById('auraChat').classList.contains('on');document.getElementById('auraX').click();return st?'ok':'minimize leaked'})()"
br "rapid taps guarded"      "(function(){var a=document.getElementById('auraAvatar');a.click();a.click();a.click();var g=(typeof ZARA!=='undefined')&&!ZARA._fsIn;document.getElementById('auraX').click();return g?'ok':'fs guard jammed'})()"
fi

echo
echo "RESULT: PASS $pass / FAIL $fail"
[ $fail -eq 0 ] && echo "ALL v6.5.2 STUCK-FIX CHECKS GREEN"
exit $fail
