#!/usr/bin/env bash
# Zride v6.6.0 "HUMAN BRAIN" — ZARA replies like a real person (fast GLM lane via the
# latency-aware worker, persona v3 with a real life + few-shots + multi-bubble texting,
# 16-turn history + 80-msg memory + relationship summary), realtime calls improved
# (human fillers, APK camera/mic permissions, MediaProjection screenshare), Cupid
# personas with stable backstories + voice notes.
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; W=app/worker/_worker.js; A=app/android/java/com/zride/app/MainActivity.java; M=app/android/AndroidManifest.xml
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
ok(){ echo "  ok  $1"; pass=$((pass+1)); }
bad(){ echo "  FAIL $1"; fail=$((fail+1)); }
PORT=8872
js(){ local R; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1);
  if [ -z "$R" ] || [ "$R" = "undefined" ] || [ "$R" = "null" ]; then sleep 2; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1); fi
  R=${R#\"}; R=${R%\"}; echo "$R"; }
waitv(){ agent-browser wait --fn "$1" --timeout ${2:-90000} >/dev/null 2>&1 || echo "  (timeout waiting: $1)"; }

echo "[1] build + guards"
python3 scripts/build_app.py >/dev/null
ck "build manifest"            "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"          "python3 scripts/check_dup_ids.py"
ck "JS syntax (all blocks)"    "python3 scripts/check_js.py | grep -q 'SYNTAX OK'"
ck "version 6.6.0 stamps"     "rg -q 'Zride v6.6.0' $P/p03_body2.html && rg -q \"ver:'6.6.0'\" $P/p73_zbrain.html && rg -q \"ver:'6.6.0'\" $P/p76_zaralive.html && rg -q \"ver:'6.6.0'\" $P/p70_zr5.html"
ck "manifest versionCode 31 / 6.6.0" "rg -q 'android:versionCode=\"31\"' $M && rg -q 'android:versionName=\"6.6.0\"' $M"

echo "[2] worker v6.6 — latency-aware routing + fast lane"
ck "health map (hnote/hscore/hgood)" "rg -qF 'function hnote(' $W && rg -qF 'function hscore(' $W && rg -qF 'function hgood(' $W"
ck "boxed rungs skipped 90s"   "rg -q 'const BOX_MS = 90000' $W"
ck "rungs sorted by health"    "rg -qF 'rungs.sort((a, b) => hscore' $W"
ck "fast lane (?lane=fast)"    "rg -qF \"get('lane') === 'fast'\" $W && rg -qF 'rungTimeout = fast ? 9000' $W"
ck "headers report who/what/ms" "rg -q 'X-ZBrain-Upstream' $W && rg -q 'X-ZBrain-Model' $W && rg -q 'X-ZBrain-Ms' $W && rg -q 'X-ZBrain-Lane' $W"
ck "4.6v text fallback kept"   "rg -q \"TEXT_FB = 'glm-4.6v-flash'\" $W"
ck "RSS proxy allowlist kept"  "rg -q 'FETCH_OK' $W"
ck "worker harness green (local)" "node scripts/test_worker_v66.mjs | grep -q 'ALL v6.6 WORKER HARNESS CHECKS DONE'"
ck "health JSON advertises v6.6" "rg -q \"worker: 'zride-brain', v: '6.6'\" $W"

echo "[3] fast brain — client (p73)"
ck "fastTimeout 12s"           "rg -q 'fastTimeout:12000' $P/p73_zbrain.html"
ck "_fastLane client runner"   "rg -qF '_fastLane(messages,opt){' $P/p73_zbrain.html && rg -q \"lane=fast\" $P/p73_zbrain.html"
ck "fast lane goes first in llm()" "rg -qF 'if(opt.fast){' $P/p73_zbrain.html"
ck "lane header read back"     "rg -q \"X-ZBrain-Upstream\" $P/p73_zbrain.html && rg -q '_lane' $P/p73_zbrain.html"
ck "chat: fast first, patient second" "rg -q 'fast:t===1' $P/p73_zbrain.html && rg -q 'deep:false,fast:t===1' $P/p73_zbrain.html"
ck "chat: no deep thinking"    "rg -q 'let deepNow=!!opt.deep&&!opt.fast;' $P/p73_zbrain.html"
ck "ask() fast"                "rg -qF 'maxTokens:700,fast:true' $P/p73_zbrain.html"
ck "toDev() fast"              "rg -qF 'maxTokens:400,fast:true' $P/p73_zbrain.html"

echo "[4] human brain v3 (p73+p54) — persona, few-shots, memory"
ck "persona v3 real life"      "rg -q 'Trichandra Campus' $P/p73_zbrain.html && rg -q 'Chabahil with Ama, Bauji' $P/p73_zbrain.html"
ck "hour-aware life"           "rg -qF 'hourLife(){' $P/p73_zbrain.html && rg -q 'micro to Trichandra' $P/p73_zbrain.html"
ck "few-shots: multi-bubble style" "rg -qF '1–3 SHORT bubbles separated by a blank line' $P/p73_zbrain.html"
ck "few-shot: are-you-a-bot humor" "rg -q 'serious allegation' $P/p73_zbrain.html"
ck "few-shot: opinions"        "rg -q 'chai obviously' $P/p73_zbrain.html"
ck "few-shot: caring when sad" "rg -q 'arre… ke bhayo' $P/p73_zbrain.html"
ck "[[TTS:]] rule kept"        "rg -q 'END EVERY reply with one hidden line' $P/p73_zbrain.html"
ck "history 16 turns"           "rg -q 'histTurns:16' $P/p73_zbrain.html"
ck "AURA memory 80 (p54+p76)"  "rg -q 'msgs.length>80' $P/p54_aura.html && rg -q 'msgs.length>80' $P/p76_zaralive.html"
ck "AURA loads long memory"     "rg -qF 'slice(-64)' $P/p54_aura.html"
ck "relationship summary tick" "rg -qF 'relTick(){' $P/p73_zbrain.html && rg -qF 'z.relN=(z.relN||0)+1' $P/p73_zbrain.html"
ck "rel summary injected in sys" "rg -q 'YOUR RELATIONSHIP SO FAR' $P/p73_zbrain.html"
ck "multi-bubble say (p73)"    "rg -qF 'n{2,}' $P/p73_zbrain.html"
ck "multi-bubble say (p76 typed)" "rg -q 'between bubbles: typing dots' $P/p76_zaralive.html"
ck "offline AI still removed"  "! rg -q 'localReply' $P/p73_zbrain.html && ! rg -q 'webAnswer' $P/p73_zbrain.html"

echo "[5] AICALL v6.6 — human fillers + APK screenshare"
ck "brainLine on fast lane"    "rg -q 'temperature:.85,fast:true' $P/p78_zlive.html"
ck "human filler after 2.3s"   "rg -qF 'fillerLine(t)' $P/p78_zlive.html && rg -q '2300' $P/p78_zlive.html"
ck "fillers in all 3 scripts"  "rg -q 'hmm, one sec' $P/p78_zlive.html && rg -q 'हम्म एक सेकेन्ड' $P/p78_zlive.html && rg -q 'hajur sochdai xu' $P/p78_zlive.html"
ck "filler speaks without history" "rg -qF '_speakRaw(txt){' $P/p78_zlive.html"
ck "APK screenshare fallback"   "rg -qF 'ZAndroid.screen' $P/p78_zlive.html && rg -qF '_screenFrame(b64){' $P/p78_zlive.html"
ck "ZARA routes APK frames"     "rg -qF 'ZARA._screenFrame' $P/p76_zaralive.html || rg -qF '_screenFrame(b64){' $P/p76_zaralive.html"
ck "frame heartbeat (ping)"     "rg -qF '_screenPing(){' $P/p76_zaralive.html && rg -q '_screenLastPing' $P/p76_zaralive.html"
ck "capture fail handled"       "rg -qF '_screenFail(){' $P/p76_zaralive.html"
ck "ZARA call persona has a life" "rg -q 'BBA 3rd year at Trichandra Campus' $P/p78_zlive.html"

echo "[6] Cupid v6.6 — stable personas + voice notes"
ck "stable backstories (LOVE.life)" "rg -qF 'life(p){' $P/p77_cupid.html && rg -q 'DB.cupid.lives' $P/p77_cupid.html"
ck "never-break few-shot"      "rg -q 'momo khayera proof dinxu' $P/p77_cupid.html"
ck "insist-on-bot → playfully offended" "rg -q 'playfully offended' $P/p77_cupid.html"
ck "persona brain on fast lane" "rg -q 'temperature:.85,fast:true' $P/p77_cupid.html"
ck "voice notes toggle"        "rg -qF 'voiceOn(){' $P/p77_cupid.html && rg -q 'chtSpeak' $P/p77_cupid.html"
ck "voice note on last bubble" "rg -qF 'i===bubbles.length-1&&self.voiceOn()' $P/p77_cupid.html"
ck "call buttons find cupid personas" "rg -qF 'LOVE.find&&LOVE.find(key)' $P/p66_calls.html"
ck "gender filter stays (girl/boy search)" "rg -qF \"p.gender===(f.g==='f'?'f':'m')\" $P/p77_cupid.html"

echo "[7] APK realtime — permissions + MediaProjection"
ck "onPermissionRequest grants cam/mic" "rg -qF 'onPermissionRequest(final PermissionRequest request)' $A && rg -q 'RESOURCE_VIDEO_CAPTURE' $A && rg -q 'request.grant' $A"
ck "camera+mic asked at startup"  "rg -qF 'need.add(Manifest.permission.CAMERA)' $A && rg -qF 'need.add(Manifest.permission.RECORD_AUDIO)' $A"
ck "screen() bridge"          "rg -qF 'public void screen()' $A && rg -q 'createScreenCaptureIntent' $A"
ck "screenStop() bridge"      "rg -qF 'public void screenStop()' $A"
ck "MediaProjection service"  "rg -q 'class ScreenService extends Service' $A && rg -q 'createVirtualDisplay' $A && rg -q 'ImageReader.newInstance' $A"
ck "frames pushed to ZARA"    "rg -q 'ZARA._screenFrame' $A && rg -q 'Base64.NO_WRAP' $A"
ck "FGS mediaProjection type"  "rg -q 'FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION' $A && rg -q 'foregroundServiceType=\"mediaProjection\"' $M"
ck "FGS permissions declared" "rg -q 'FOREGROUND_SERVICE_MEDIA_PROJECTION' $M && rg -q 'POST_NOTIFICATIONS' $M"
ck "bridge version 6.6.0"     "rg -q '\"6.6.0\"' $A"
ck "java source shape"          "rg -q 'package com.zride.app;' $A && rg -q 'class ScreenService extends Service' $A"

echo "[8] browser suite (local build, live GLM via proxy)"
(cd app && python3 -m http.server $PORT >/dev/null 2>&1) &
SRV=$!; sleep 1
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
waitv "window.ZGUIDE && typeof ZB==='object' && ZB.count()>50" 40000
E=$(timeout 20 agent-browser errors 2>&1 | grep -ci error || true); [ "$E" -le 0 ] && ok "no page errors on boot" || bad "page errors on boot ($E)"

G=$(js "ZB.ver"); [ "$G" = "6.6.0" ] && ok "ZB.ver 6.6.0" || bad "ZB.ver ($G)"
G=$(js "ZB.cfg.fastTimeout===12000&&ZB.cfg.histTurns===16?'yes':'no'"); [ "$G" = "yes" ] && ok "cfg: fastTimeout 12s + histTurns 16" || bad "cfg ($G)"
G=$(js "ZB.hourLife().length>20?'yes':'no'"); [ "$G" = "yes" ] && ok "hourLife() returns a life" || bad "hourLife ($G)"
G=$(js "ZB.sys('kasto chha').includes('Trichandra')&&ZB.sys('kasto chha').includes('YOUR LIFE')?'yes':'no'"); [ "$G" = "yes" ] && ok "sys(): persona v3 with a real life" || bad "sys persona ($G)"
G=$(js "ZB.sys('hello').includes('RELATIONSHIP SO FAR')||ZB.sys('hello').includes('WHO YOU ARE TALKING TO')?'yes':'no'"); [ "$G" = "yes" ] && ok "sys(): relationship slot present" || bad "rel slot ($G)"

G=$(js "AURA.msgs=[]; ZB.say('bubble one\n\nbubble two\n\nbubble three'); 'sent'")
waitv "AURA.msgs.filter(m=>m.r==='ai').length>=3" 15000
sleep 1
G=$(js "AURA.msgs.filter(m=>m.r==='ai').length===3?'yes: '+AURA.msgs.map(m=>m.txt.slice(0,10)).join('|'):'no '+AURA.msgs.length")
[ "${G%% *}" = "yes:" ] && ok "multi-bubble: \\n\\n splits into 3 bubbles" || bad "multi-bubble ($G)"

G=$(js "AICALL.fillerLine('kasto chha').length>5?'yes':'no'"); [ "$G" = "yes" ] && ok "filler line (romanized)" || bad "filler ($G)"
G=$(js "AICALL.fillerLine('hello how are you').match(/sec|hold|second/i)?'yes':'no'"); [ "$G" = "yes" ] && ok "filler line (English)" || bad "filler en ($G)"
G=$(js "typeof AICALL._speakRaw==='function'&&typeof AICALL._screenFrame==='function'?'yes':'no'"); [ "$G" = "yes" ] && ok "_speakRaw + _screenFrame live" || bad "call helpers ($G)"

G=$(js "const p=LOVE.find('riya'); const s1=LOVE.life(p); const s2=LOVE.life(p); (s1.length>60&&s1===s2&&DB.cupid.lives.riya===s1)?'yes':'no'"); [ "$G" = "yes" ] && ok "cupid backstory: stable + persisted" || bad "backstory ($G)"
G=$(js "LOVE.sys(LOVE.find('riya'),{affection:.5},{mode:'romanized Nepali'}).includes('never contradict it')?'yes':'no'"); [ "$G" = "yes" ] && ok "cupid sys: stable-life rule" || bad "cupid sys ($G)"
G=$(js "CUPID.open('swipe'); CUPID.openChat(LOVE.find('riya')); (document.querySelector('#chtSpeak')&&document.querySelector('#chtVoice'))?'yes':'no'"); [ "$G" = "yes" ] && ok "persona chat: 🔊 voice + 📞 call buttons" || bad "chat buttons ($G)"
G=$(js "const key=CHAT.peer.pid; ((typeof LOVE!=='undefined'&&LOVE.find&&LOVE.find(key))||NPC_PERSONAS.find(x=>x.id===key))?'yes':'no'"); [ "$G" = "yes" ] && ok "call button finds the cupid persona (p66 fix)" || bad "persona find ($G)"

# live GLM: ZARA chat round-trip (fast lane) — timed
G=$(js "(async()=>{const t0=Date.now(); const r=await ZB.chat('namaste! fast test — ekdam choto reply dinus'); window.__z66={ms:Date.now()-t0,r}; return 'saved'})()")
waitv "window.__z66 && window.__z66.r && !/क्षमा गर्नुहोस्|servers are all busy/.test(window.__z66.r)" 60000
G=$(js "window.__z66&&window.__z66.r&&!/क्षमा गर्नुहोस्|servers are all busy/.test(window.__z66.r)?'yes in '+window.__z66.ms+'ms':'no'"); [ "${G%% *}" = "yes" ] && ok "ZARA chat live (fast lane) — ${G#yes in }" || bad "chat live ($G)"

# live GLM: relationship memory fills in
G=$(js "AURA.msgs=[{r:'me',txt:'malai momo ekdum man parcha, hoki sathi? aaja Bhatbhateni tira jana paryo ra bihana exam pani xa'},{r:'ai',txt:'haha momo queen! ma pani steam momo mai rakxu'},{r:'me',txt:'btw mero naam Roman ho, malai ride book garna sajilo hunchha yo app ma'},{r:'ai',txt:'nice! maile chai wallet ra khata pani herne xu'},{r:'me',txt:'kati ramro! next week Pokhara jana bhaneko thiye, plan garum?'},{r:'ai',txt:'hunxa ma sanga herum, budget pani heridina'},{r:'me',txt:'thanks sathi, timro naam sodhna birseko'},{r:'ai',txt:'ZARA ni 🙃 aaba timro naam bhane, malai mero memory ma rakhu'}]; DB.zbrain.relN=11; try{ZB.relTick()}catch(e){}; 'ticked'")
sleep 8
G=$(js "(DB.zbrain&&DB.zbrain.rel&&DB.zbrain.rel.length>10)?'yes: '+DB.zbrain.rel.slice(0,40):'no'"); [ "${G%% *}" = "yes:" ] && ok "relationship summary stored (${G#yes: })" || bad "rel summary ($G)"

# live GLM: AI call round-trip with filler machinery ready
G=$(js "AICALL.start(AICALL.zara,'voice'); 'started'"); waitv "AICALL.on===true" 8000
G=$(js "AICALL.userSaid('kasto chha? choto answer dinus'); 'sent'")
waitv "(AICALL.hist||[]).some(h=>!h.me && h.t.length>3)" 45000
G=$(js "(AICALL.hist||[]).filter(h=>!h.me&&h.t.length>3).length>0?'yes':'no'"); [ "$G" = "yes" ] && ok "voice call: live GLM reply (fast lane)" || bad "call reply ($G)"
G=$(js "AICALL.hangup(); AICALL.on===false?'done':'still'"); [ "$G" = "done" ] && ok "call hangs up cleanly" || bad "hangup ($G)"

E=$(timeout 20 agent-browser console 2>&1 | grep -ci error || true); [ "$E" -le 1 ] && ok "no console errors in session" || bad "console errors ($E)"
agent-browser close >/dev/null 2>&1 || true
pkill -f "http.server $PORT" 2>/dev/null || true

echo "-----------------------------"
echo "v6.6 tests: $pass passed, $fail failed"
[ "$fail" -eq 0 ] && echo "ALL GREEN" || exit 1
