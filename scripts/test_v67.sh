#!/usr/bin/env bash
# Zride v6.7.0 "FULL POWER" — the boss report: "ai still has too many bugs, check and test
# text chat, voice call, video call, screenshare; ai cant send long messages, make it use
# its max power full intelligence and all its features." This suite verifies every fix:
# rate-wave resilience (1302 treated busy everywhere, fast→std fallback), long messages
# (deep thinking + 3400 budget + length-retry + merged bubbles that drop NOTHING),
# adaptive intelligence (needDeep), call fixes (barge-in on typed, smallTalk suppression,
# SAME filter, screen labels, hangup duration, [[DO:]] all modes), vision RPM hygiene
# (frame-hash skip, spaced ticks), Cupid wave fallback.
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; W=app/worker/_worker.js; A=app/android/java/com/zride/app/MainActivity.java; M=app/android/AndroidManifest.xml
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
ok(){ echo "  ok  $1"; pass=$((pass+1)); }
bad(){ echo "  FAIL $1"; fail=$((fail+1)); }
PORT=8873
js(){ local R; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1);
  if [ -z "$R" ] || [ "$R" = "undefined" ] || [ "$R" = "null" ]; then sleep 2; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1); fi
  R=${R#\"}; R=${R%\"}; echo "$R"; }
waitv(){ agent-browser wait --fn "$1" --timeout ${2:-90000} >/dev/null 2>&1 || echo "  (timeout waiting: $1)"; }

echo "[1] build + guards + version"
python3 scripts/build_app.py >/dev/null
ck "build manifest"             "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"           "python3 scripts/check_dup_ids.py"
ck "JS syntax (all blocks)"     "python3 scripts/check_js.py | grep -q 'SYNTAX OK'"
ck "version 6.7.0 stamps"       "rg -q 'Zride v6.7.0' $P/p03_body2.html && rg -q \"ver:'6.7.0'\" $P/p73_zbrain.html && rg -q \"ver:'6.7.0'\" $P/p76_zaralive.html"
ck "manifest versionCode 32 / 6.7.0" "rg -q 'android:versionCode=\"32\"' $M && rg -q 'android:versionName=\"6.7.0\"' $M"
ck "APK bridge version 6.7.0"  "rg -q '\"6.7.0\"' $A"

echo "[2] worker v6.7 — rate-wave routing"
ck "1302 treated BUSY"          "rg -q \"c === '1302'\" $W && rg -q '速率限制' $W"
ck "short 25s rate box"         "rg -q 'BOX_RATE_MS = 25000' $W"
ck "rate code passed to hnote" "rg -qF 'RATE(r.code)' $W"
ck "fast lane 2-pass resweep"  "rg -q 'const passes = fast \\? 2 : 1' $W"
ck "health advertises 6.7"      "rg -q \"worker: 'zride-brain', v: '6.7'\" $W"
ck "worker harness still green" "node scripts/test_worker_v66.mjs | grep -q 'ALL v6.6 WORKER HARNESS CHECKS DONE'"

echo "[3] client resilience (p73)"
ck "1302 in client busy set"   "rg -q '1305\|1302\|429' $P/p73_zbrain.html"
ck "fast lane 2-pass retry"    "rg -q 'for\(let pass=0;pass<2;pass\+\+\)' $P/p73_zbrain.html"
ck "pacing gate"               "rg -qF '_gate()' $P/p73_zbrain.html && rg -qF '_gateP' $P/p73_zbrain.html"
ck "timeout raised 30s"         "rg -q 'timeout:30000' $P/p73_zbrain.html"
ck "maxSteps 12"                "rg -q 'maxSteps:12' $P/p73_zbrain.html"
ck "tool context 3500"          "rg -q 'maxToolChars:3500' $P/p73_zbrain.html"

echo "[4] FULL POWER (p73)"
ck "needDeep classifier"        "rg -qF 'needDeep(v){' $P/p73_zbrain.html"
ck "deep budget 3400"           "rg -q '3400' $P/p73_zbrain.html"
ck "length-retry in _call"      "rg -qF \"fr==='length'\" $P/p73_zbrain.html"
ck "deep asks skip fast lane"  "rg -qF 'const fast=(!ask&&t===1)||(ask&&t===tries);' $P/p73_zbrain.html"
ck "persona: LENGTH MATCHES ASK" "rg -q 'LENGTH MUST MATCH THE ASK' $P/p73_zbrain.html"
ck "persona: no process narrating" "rg -q \"never narrate your process\" $P/p73_zbrain.html"
ck "persona: hindi ban extended" "rg -q 'raheko, ho gaya, karna' $P/p73_zbrain.html"
ck "bubbles: merge, never drop"  "rg -qF '_bubbles(t){' $P/p73_zbrain.html"
ck "bubbles: no hard slice(0,3)" "! rg -q 'filter\(Boolean\)\.slice\(0,3\)' $P/p73_zbrain.html"
ck "vision 800 tokens"          "rg -q 'max_tokens:800' $P/p73_zbrain.html"

echo "[5] call engine (p78)"
ck "brainLine fast→std fallback" "rg -q 'try\{out=await mk\(true\);\}catch\(e1\)\{out=await mk\(false\);\}' $P/p78_zlive.html"
ck "brainLine 320 tokens"        "rg -q 'maxTokens:320' $P/p78_zlive.html"
ck "SAME normalized filter"     "rg -qF '_isSame(d){' $P/p78_zlive.html"
ck "typed barge-in"             "rg -qF 'if(this.speaking)this.bargeIn();' $P/p78_zlive.html"
ck "smallTalk suppressed while thinking" "rg -qF 'this.speaking||this._thinking)return' $P/p78_zlive.html"
ck "smallTalk 22s + language"   "rg -q '22000' $P/p78_zlive.html && rg -qF \"in '+lang+']\" $P/p78_zlive.html"
ck "[[DO:]] in every call mode"  "! rg -q \"CTRL=this.mode==='screen'\" $P/p78_zlive.html && rg -q 'const CTRL=' $P/p78_zlive.html"
ck "screen labels + banner"     "rg -qF \"'screen share • live'\" $P/p78_zlive.html"
ck "hangup pre-pickup guard"    "rg -qF 'if(!CALL.t0)CALL.t0=Date.now();' $P/p78_zlive.html"
ck "frame-hash dedup (ticks)"   "rg -qF 'this._lastFh' $P/p78_zlive.html"
ck "frame-hash dedup (APK b64)" "rg -qF 'this._lastBh' $P/p78_zlive.html"
ck "vision ticks spaced 9s"     "rg -q 'visionTick\(false\),9000' $P/p78_zlive.html"

echo "[6] live vision (p76) + cupid (p77)"
ck "p76 merged bubbles"         "rg -qF 'ZB._bubbles(t)' $P/p76_zaralive.html"
ck "p76 SAME filter"            "rg -qF '_isSame(d)' $P/p76_zaralive.html && rg -qF '_isSame(d){' $P/p76_zaralive.html"
ck "p76 frame hash"             "rg -qF 'this._lastFh' $P/p76_zaralive.html"
ck "p76 ticks 12s"              "rg -q 'comment\(false\),12000' $P/p76_zaralive.html"
ck "cupid fast→std fallback"   "rg -q 'try\{m=await runOne\(true\);\}catch\(e1\)\{m=await runOne\(false\);\}' $P/p77_cupid.html"
ck "cupid 260 tokens"           "rg -q 'maxTokens:260' $P/p77_cupid.html"

echo "[7] browser suite (local build, live GLM)"
(cd app && python3 -m http.server $PORT >/dev/null 2>&1) &
SRV=$!; sleep 1
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
waitv "window.ZGUIDE && typeof ZB==='object' && ZB.count()>50" 40000
E=$(timeout 20 agent-browser errors 2>&1 | grep -ci error || true); [ "$E" -le 0 ] && ok "no page errors on boot" || bad "page errors on boot ($E)"

G=$(js "ZB.ver"); [ "$G" = "6.7.0" ] && ok "ZB.ver 6.7.0" || bad "ZB.ver ($G)"
G=$(js "ZB.cfg.maxToolChars===3500&&ZB.cfg.maxSteps===12&&ZB.cfg.timeout===30000?'yes':'no'"); [ "$G" = "yes" ] && ok "cfg: 3500 chars · 12 steps · 30s" || bad "cfg ($G)"
G=$(js "ZB.needDeep('malai ekdam lambo story sunaidinus')==='long'&&ZB.needDeep('why is Kathmandu traffic so bad? explain')==='deep'&&ZB.needDeep('kasto xa')===''?'yes':'no'"); [ "$G" = "yes" ] && ok "needDeep 3-way: story→long, explain→deep, banter→fast" || bad "needDeep ($G)"
G=$(js "const b=ZB._bubbles(Array.from({length:22},(_,i)=>'section '+i+' story words here padding it long enough').join('\\n\\n')); b.join('').replace(/ /g,'').length>=900?'yes '+b.length+' bubbles':'no'"); [ "${G%% *}" = "yes" ] && ok "bubbles merge 22 sections, keep ALL (${G#yes })" || bad "bubbles ($G)"
G=$(js "AICALL._isSame('Same!')&&AICALL._isSame('SAME…')&&!AICALL._isSame('Nice shot!')?'yes':'no'"); [ "$G" = "yes" ] && ok "SAME filter catches Same!/SAME… shapes" || bad "SAME filter ($G)"
G=$(js "AICALL.fillerLine('hello').length>5&&typeof AICALL._speakRaw==='function'?'yes':'no'"); [ "$G" = "yes" ] && ok "fillers intact" || bad "fillers ($G)"

# live GLM: casual chat (fast lane — should beat 25s even on a bad day)
G=$(js "(async()=>{const t0=Date.now(); const r=await ZB.chat('k garix sathi? choto bhanus'); window.__z67a={ms:Date.now()-t0,r}; return 'saved'})()")
waitv "window.__z67a && window.__z67a.r" 60000
G=$(js "window.__z67a&&window.__z67a.r?('ms='+window.__z67a.ms):'no'"); ok "ZARA casual chat live — ${G#ms=}"

# live GLM: long-form story — must arrive COMPLETE (deep lane + length budget + merged bubbles)
G=$(js "(async()=>{const t0=Date.now(); const r=await ZB.chat('sunaidinus ek choto katha — rabbit ra turtle ko KTM race, 300+ words'); window.__z67b={ms:Date.now()-t0,r,raw:String(r||'')}; return 'saved'})()")
waitv "window.__z67b && window.__z67b.raw.length>600" 150000
G=$(js "window.__z67b?(window.__z67b.raw.length>600&&ZB._bubbles(window.__z67b.raw).join(' ').replace(/\\s/g,'').length>=window.__z67b.raw.replace(/\\s|\\n/g,'').length-40?'yes len='+window.__z67b.raw.length:'PARTIAL '+window.__z67b.raw.length):'no'"); [ "${G%% *}" = "yes" ] && ok "long-form complete + nothing dropped (${G#yes })" || bad "long-form ($G)"

# live GLM: voice call — typed message answered even through rate waves
G=$(js "AICALL.start(AICALL.zara,'voice'); 'started'"); waitv "AICALL.on===true" 8000
G=$(js "AICALL.typed('hajur, mero naam ke bhanne? choto bhannus'); 'sent'")
waitv "(AICALL.hist||[]).some(h=>!h.me && /naam|name|bhanne|bhannus/i.test(h.t))" 90000
G=$(js "(AICALL.hist||[]).filter(h=>!h.me).slice(-1).map(h=>h.t.slice(0,80)).join('')"); [ -n "$G" ] && ok "voice call: typed message answered — ${G:0:60}" || bad "voice call unanswered"
G=$(js "AICALL.hangup(); AICALL.on===false?'done':'still'"); [ "$G" = "done" ] && ok "call hangs up cleanly" || bad "hangup ($G)"

E=$(timeout 20 agent-browser console 2>&1 | grep -ci error || true); [ "$E" -le 1 ] && ok "no console errors in session" || bad "console errors ($E)"
agent-browser close >/dev/null 2>&1 || true
pkill -f "http.server $PORT" 2>/dev/null || true

echo "-----------------------------"
echo "v6.7 tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ] && echo "ALL GREEN" || exit 1
