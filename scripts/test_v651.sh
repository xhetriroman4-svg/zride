#!/usr/bin/env bash
# Zride v6.5.1 "STUCK SCREEN FIX" — the AURA icon froze the app on phones.
# Root cause: AURA.chat() (wrapped in p76) called ZARA.fs(true) on <768px screens,
# and ZARA.fs() called AURA.chat(true) back — one avatar tap recursed ~10,000
# levels, each firing SND.tick() (a WebAudio oscillator) + proactive() churn.
# Android WebView froze (ANR): "screen can't be clicked or swiped, feels stuck".
# Also fixed in the same pass: X-close left body.auraFsLock + .fs behind,
# AURA.toggle re-opened the chat it just closed, settings opened UNDER the
# fullscreen chat, fs+min stacked into a header-only strip.
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; A=app/android/java/com/zride/app/MainActivity.java
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
ok(){ echo "  ok  $1"; pass=$((pass+1)); }
bad(){ echo "  FAIL $1"; fail=$((fail+1)); }
PORT=8871
js(){ local R; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1);
  if [ -z "$R" ] || [ "$R" = "undefined" ] || [ "$R" = "null" ]; then sleep 2; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1); fi
  R=${R#\"}; R=${R%\"}; echo "$R"; }
waitv(){ agent-browser wait --fn "$1" --timeout ${2:-90000} >/dev/null 2>&1 || echo "  (timeout waiting: $1)"; }

echo "[1] build + guards"
python3 scripts/build_app.py >/dev/null
ck "build manifest"            "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"          "python3 scripts/check_dup_ids.py"
ck "JS syntax (all blocks)"    "python3 scripts/check_js.py | grep -q 'SYNTAX OK'"
ck "version 6.5.1 stamps"      "rg -q 'Zride v6.5.1' $P/p03_body2.html && rg -q \"ver:'6.5.1'\" $P/p73_zbrain.html && rg -q \"ver:'6.5.1'\" $P/p76_zaralive.html && rg -q \"ver:'6.5.1'\" $P/p70_zr5.html"
ck "manifest versionCode 29 / 6.5.1" "rg -q 'android:versionCode=\"29\"' app/android/AndroidManifest.xml && rg -q 'android:versionName=\"6.5.1\"' app/android/AndroidManifest.xml"
ck "MainActivity 6.5.1"        "rg -q '\"6.5.1\"' $A"

echo "[2] THE RECURSION FIX — static"
ck "fs() re-entrancy guard"    "rg -qF 'if(this._fsIn)return' $P/p76_zaralive.html && rg -qF 'this._fsIn=true' $P/p76_zaralive.html && rg -qF \"finally{this._fsIn=false;}\" $P/p76_zaralive.html"
ck "guard wraps tick+proactive" "rg -qF 'try{AURA.chat(true);}catch(e){}this.proactive();try{SND.tick();}catch(e){}' $P/p76_zaralive.html"
ck "ZARA.close() complete path" "rg -qF 'close(){const c=document' $P/p76_zaralive.html && rg -qF \"c.classList.remove('fs','min','on')\" $P/p76_zaralive.html && rg -qF \"classList.remove('auraFsLock')\" $P/p76_zaralive.html"
ck "X → ZARA.close()"          "rg -qF \"xb.onclick=()=>ZARA.close();\" $P/p76_zaralive.html"
ck "toggle honest (closes when open)" "rg -qF 'if(AURA.chatOpen()){ZARA.close();return;}' $P/p76_zaralive.html"
ck "chat(false) strips fs+lock" "rg -qF \"else{const c=document.querySelector('#auraChat');\" $P/p76_zaralive.html && rg -qF \"if(ZARA.talk)ZARA.talkToggle(false);}\" $P/p76_zaralive.html"
ck "settings leaves the fs chat first" "rg -qF 'ZARA.close();}catch(e){}return _set();' $P/p76_zaralive.html"
ck "header tap in fs → floating panel" "rg -qF \"if(document.querySelector('#auraChat').classList.contains('fs'))ZARA.fs(false);\" $P/p76_zaralive.html"
ck "close stops live vision + talk" "rg -qF 'this._stopVision();' $P/p76_zaralive.html"
ck "no old always-reopen wrapper" "! rg -qF '_tg();try{ZARA.fs(true);}' $P/p76_zaralive.html"

echo "[3] browser suite — phone viewport (the freeze scenario)"
(cd app && python3 -m http.server $PORT >/dev/null 2>&1) &
SRV=$!; sleep 1
agent-browser set device "Pixel 7" >/dev/null 2>&1 || true
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
waitv "window.ZGUIDE && typeof ZB==='object' && ZARA && AURA.chatOpen()===false" 40000
agent-browser eval "localStorage.clear()" >/dev/null 2>&1; agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
waitv "window.ZGUIDE && typeof ZB==='object'" 40000

E=$(timeout 20 agent-browser errors 2>&1 | grep -ci error || true); [ "$E" -le 0 ] && ok "no page errors on boot" || bad "boot errors ($E)"

# THE freeze scenario: one avatar tap must NOT recurse
G=$(js "window.__n=0; window.__t=0; const _f=ZARA.fs.bind(ZARA); ZARA.fs=function(o){window.__n++;return _f(o);}; const _k=SND.tick.bind(SND); SND.tick=function(){window.__t++;return _k();}; document.getElementById('auraAvatar').click(); 'clicked'")
sleep 2
G=$(js "JSON.stringify({fs:window.__n,tick:window.__t})"); G=${G//\\/}
FSN=$(echo "$G" | sed -n 's/.*"fs":\([0-9]*\).*/\1/p'); TKN=$(echo "$G" | sed -n 's/.*"tick":\([0-9]*\).*/\1/p')
[ "${FSN:-99}" -le 6 ] && ok "avatar tap: fs() called ${FSN}x (was ~9,700 — recursion dead)" || bad "recursion still alive ($G)"
[ "${TKN:-99}" -le 5 ] && ok "avatar tap: ${TKN} audio ticks (was ~9,600)" || bad "audio spam ($G)"
G=$(js "const c=document.querySelector('#auraChat'); c.classList.contains('on')&&c.classList.contains('fs')?'yes':'no'"); [ "$G" = "yes" ] && ok "chat opens fullscreen on phone" || bad "open ($G)"

# X closes EVERYTHING
agent-browser eval "document.getElementById('auraX').click()" >/dev/null 2>&1; sleep 1
G=$(js "(()=>{const c=document.querySelector('#auraChat'); return JSON.stringify({on:c.classList.contains('on'),fs:c.classList.contains('fs'),min:c.classList.contains('min'),lock:document.body.classList.contains('auraFsLock')})})()"); G=${G//\\/}
echo "$G" | grep -q '"on":false,"fs":false,"min":false,"lock":false' && ok "X strips on+fs+min+scroll-lock (no frozen app)" || bad "X left state behind ($G)"
G=$(js "(()=>{const b=document.querySelector('#sh-home .body')||document.querySelector('.body'); return (b&&b.scrollHeight>b.clientHeight)?'yes':'no'})()"); [ "$G" = "yes" ] && ok "home screen still scrollable after close" || bad "scroll ($G)"

# toggle honest: open → close → open
agent-browser eval "AURA.toggle()" >/dev/null 2>&1; sleep 0.6
G=$(js "AURA.chatOpen()?'yes':'no'"); [ "$G" = "yes" ] && ok "toggle opens" || bad "toggle open ($G)"
agent-browser eval "AURA.toggle()" >/dev/null 2>&1; sleep 0.6
G=$(js "(!AURA.chatOpen()&&!document.body.classList.contains('auraFsLock')&&!document.querySelector('#auraChat').classList.contains('fs'))?'yes':'no'"); [ "$G" = "yes" ] && ok "toggle truly closes (old bug: reopened instantly)" || bad "toggle close ($G)"

# settings must be visible (chat closed first)
agent-browser eval "ZARA.fs(true)" >/dev/null 2>&1; sleep 0.6
agent-browser eval "AURA.settings()" >/dev/null 2>&1; sleep 0.8
G=$(js "(()=>{const s=document.getElementById('auraSetWrap'); const hit=document.elementFromPoint(innerWidth/2,innerHeight/2); return (s.classList.contains('on')&&hit&&hit.closest('#auraSetWrap'))?'yes':'no'})()"); [ "$G" = "yes" ] && ok "settings visible above a closed chat (was trapped under fs)" || bad "settings ($G)"
agent-browser eval "document.getElementById('auraSetBack').click()" >/dev/null 2>&1; sleep 0.4

# brain close tool path
agent-browser eval "AURA.chat(true)" >/dev/null 2>&1; sleep 0.6
agent-browser eval "AURA.cmd({do:'close'})" >/dev/null 2>&1; sleep 0.5
G=$(js "(!AURA.chatOpen()&&!document.body.classList.contains('auraFsLock'))?'yes':'no'"); [ "$G" = "yes" ] && ok "brain close tool strips state too" || bad "cmd close ($G)"

# header tap in fullscreen → floating panel (no fs+min strip state)
agent-browser eval "ZARA.fs(true)" >/dev/null 2>&1; sleep 0.5
agent-browser eval "document.getElementById('auraHeadBar').dispatchEvent(new MouseEvent('click',{bubbles:true}))" >/dev/null 2>&1; sleep 0.6
G=$(js "(()=>{const c=document.querySelector('#auraChat'); return JSON.stringify({on:c.classList.contains('on'),fs:c.classList.contains('fs'),lock:document.body.classList.contains('auraFsLock')})})()"); G=${G//\\/}
echo "$G" | grep -q '"on":true,"fs":false,"lock":false' && ok "header tap in fs → floating panel" || bad "header tap ($G)"

# desktop: centered window still correct
agent-browser set viewport 1280 800 >/dev/null 2>&1
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
sleep 4
waitv "window.ZARA && typeof ZB==='object'" 60000
agent-browser eval "document.getElementById('auraAvatar').click()" >/dev/null 2>&1; sleep 1.5
G=$(js "(()=>{const c=document.querySelector('#auraChat'),r=c.getBoundingClientRect(); return JSON.stringify({w:Math.round(r.width),fs:c.classList.contains('fs'),on:c.classList.contains('on')})})()"); G=${G//\\/}
echo "$G" | grep -q '"w":560,"fs":true,"on":true' && ok "desktop: 560px centered window opens" || bad "desktop window ($G)"
agent-browser eval "ZARA.close()" >/dev/null 2>&1
G=$(js "(!document.querySelector('#auraChat').classList.contains('fs')&&!document.body.classList.contains('auraFsLock'))?'yes':'no'"); [ "$G" = "yes" ] && ok "desktop close clean" || bad "desktop close ($G)"

E=$(timeout 20 agent-browser console 2>&1 | grep -ci error || true); [ "$E" -le 1 ] && ok "no console errors in session" || bad "console errors ($E)"
agent-browser close >/dev/null 2>&1 || true
pkill -f "http.server $PORT" 2>/dev/null || true

echo "[4] LIVE deploy checks"
if [ "${LIVE:-0}" = "1" ]; then
  L=$(curl -sS --max-time 25 https://zride.pages.dev/ 2>/dev/null || echo '')
  echo "$L" | grep -q 'this._fsIn' && ok "live HTML ships the recursion guard" || bad "live guard"
  echo "$L" | grep -q 'ZARA.close()' && ok "live HTML ships ZARA.close" || bad "live close"
  echo "$L" | grep -q '6.5.1' && ok "live HTML is v6.5.1" || bad "live version"
  H=$(curl -sS --max-time 15 https://zride.pages.dev/api/brain/chat/completions/health 2>/dev/null || echo '{}')
  echo "$H" | grep -q 'failover' && ok "live proxy has the failover ladder" || bad "live proxy ladder"
else
  echo "  (LIVE=1 not set — skipping live checks)"
fi

echo
echo "RESULT: $pass ok, $fail fail"
[ "$fail" -eq 0 ] && echo "ALL GREEN ✅" || { echo "FAILURES PRESENT ❌"; exit 1; }
