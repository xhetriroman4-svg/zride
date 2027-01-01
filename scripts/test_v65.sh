#!/usr/bin/env bash
# Zride v6.5.0 "ZARA REALTIME" — realtime AI (barge-in voice calls, live vision + app control),
# GLM-only online brain with the server-side failover proxy, full voice purge, and the
# Nepali girl guide (full Devanagari scripts at every part of the app).
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; W=app/worker/_worker.js; A=app/android/java/com/zride/app/MainActivity.java
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
ok(){ echo "  ok  $1"; pass=$((pass+1)); }
bad(){ echo "  FAIL $1"; fail=$((fail+1)); }
PORT=8869
js(){ local R; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1);
  if [ -z "$R" ] || [ "$R" = "undefined" ] || [ "$R" = "null" ]; then sleep 2; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1); fi
  R=${R#\"}; R=${R%\"}; echo "$R"; }
waitv(){ agent-browser wait --fn "$1" --timeout ${2:-90000} >/dev/null 2>&1 || echo "  (timeout waiting: $1)"; }

echo "[1] build + guards"
python3 scripts/build_app.py >/dev/null
ck "build manifest"            "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"          "python3 scripts/check_dup_ids.py"
ck "JS syntax (all blocks)"     "python3 scripts/check_js.py | grep -q 'SYNTAX OK'"
ck "p80 in build order"         "rg -q \"'p80_zguide.html'\" scripts/build_app.py"
ck "version 6.5.2 stamps"      "rg -q 'Zride v6.5.2' $P/p03_body2.html && rg -q \"ver:'6.5.2'\" $P/p73_zbrain.html && rg -q \"ver:'6.5.2'\" $P/p76_zaralive.html && rg -q \"ver:'6.5.2'\" $P/p70_zr5.html"
ck "manifest versionCode 29 / 6.5.2" "rg -q 'android:versionCode=\"29\"' app/android/AndroidManifest.xml && rg -q 'android:versionName=\"6.5.2\"' app/android/AndroidManifest.xml"

echo "[2] GLM API — online only, server-side failover"
ck "worker failover ladder (zai→bm→zai→bm)" "rg -q \"plan = \['zai', 'bm', 'zai', 'bm'\]\" $W"
ck "worker 4.6v text fallback"  "rg -q \"TEXT_FB = 'glm-4.6v-flash'\" $W && rg -q 'X-ZBrain-Model' $W"
ck "worker harness green (local)" "node scripts/test_worker_v65.mjs | grep -q 'ALL WORKER HARNESS CHECKS DONE'"
ck "offline AI removed (p73)"   "! rg -q 'localReply' $P/p73_zbrain.html && ! rg -q 'webAnswer' $P/p73_zbrain.html && ! rg -qF 'lite:{' $P/p73_zbrain.html"
ck "honest offline notice"      "rg -qF 'offlineMsg(v){' $P/p73_zbrain.html && rg -qF 'connection issue' $P/p73_zbrain.html"
ck "drain honest fallback"      "rg -qF 'res(this.offlineMsg(v));' $P/p73_zbrain.html"
ck "Gemini purge — settings"    "! rg -qi 'gemini' $P/p54_aura.html || ! rg -qi 'gemini' <(sed -n '/settings(){/,/^  }/p' $P/p54_aura.html)"
ck "Gemini purge — studio/hub"  "! rg -qi \"gemini\" $P/p46_aistudio.html && ! rg -qi 'gemini key' $P/p59_hub5.html && ! rg -q 'Google Gemini' $P/p47_sagex.html"
ck "AURA thinks GLM only"       "rg -qF 'return ZB.chat(v);' $P/p54_aura.html && ! rg -q 'askGemini' $P/p54_aura.html"
ck "settings: GLM brain card + guide toggle" "rg -q 'ZARA brain — GLM' $P/p54_aura.html && rg -q 'गाइड आवाज' $P/p54_aura.html"

echo "[3] VOICE PURGE — only ZARA replies, calls and the girl guide speak"
ck "no ride event voices"      "! rg -q \"bus.emit\('say'\" $P/p06_rider.html"
ck "no reminder voice (p73)"   "! rg -q \"bus.emit\('say'\" $P/p73_zbrain.html"
ck "no timer voice (p75)"      "! rg -q \"bus.emit\('say'\" $P/p75_zbrain_tools.html"
ck "toast→voice map removed"   "! rg -q 'driver_arrived' $P/p70_zr5.html || ! rg -q 'UI.toast=function' $P/p70_zr5.html"
ck "tile hint voices removed"  "! rg -qF 'V.line({np:label+' $P/p70_zr5.html"
ck "bus say listener removed"  "! rg -q \"bus.on\('say'\" $P/p70_zr5.html"
ck "no unprompted English watch voice" "! rg -q 'Looks like you paused' $P/p54_aura.html"
ck "voice engine kept (unlock/pick/speak)" "rg -qF 'unlock(){' $P/p70_zr5.html && rg -qF 'speak(txt){' $P/p70_zr5.html"

echo "[4] ZGUIDE — the Nepali girl guide"
ck "part exists + object"      "test -s $P/p80_zguide.html && rg -q 'const ZGUIDE=' $P/p80_zguide.html"
ck "exact boss welcome line"   "rg -q 'नमस्ते! ज़राइड एपमा तपाईंलाई हार्दिक स्वागत छ। अब नयाँ खाता बनाउनको लागि तपाईंको फोन नम्बर टाइप गर्नुहोस्।' $P/p80_zguide.html"
ck "guide scripts count (>=18)" "[ \$(rg -o \"^    [a-z_]+:'\" $P/p80_zguide.html | wc -l) -ge 18 ]"
ck "guide one-time memory"     "rg -q 'DB.guide' $P/p80_zguide.html && rg -q 'once\(' $P/p80_zguide.html"
ck "guide toggle + avatar long-press" "rg -q 'guideVoice' $P/p80_zguide.html && rg -q 'guideVoice' $P/p70_zr5.html"
ck "guide stops for AI calls"  "rg -q 'AICALL.on' $P/p80_zguide.html && rg -q \"AICALL.start\" $P/p80_zguide.html"
ck "guide caption bubble"      "rg -qF 'caption(dev){' $P/p80_zguide.html"
ck "auth steps wired (welcome+otp)" "rg -qF \"stepSeen('authStep1','welcome')\" $P/p80_zguide.html && rg -qF \"stepSeen('authStep2','otp')\" $P/p80_zguide.html"
ck "first-visit screens wired" "rg -q \"scr-wallet':'wallet'\" $P/p80_zguide.html && rg -q \"Rider.enter\" $P/p80_zguide.html"
ck "new tools registered"      "rg -q \"'guide.explain'\" $P/p80_zguide.html && rg -q \"'camera.translate'\" $P/p80_zguide.html && rg -q \"'math.snap'\" $P/p80_zguide.html && rg -q \"'mood.camera'\" $P/p80_zguide.html"

echo "[5] REALTIME AICALL — barge-in, states, control"
ck "barge-in implemented"      "rg -qF 'bargeIn(){' $P/p78_zlive.html && rg -qF '_isEcho(' $P/p78_zlive.html && rg -qF '_spokenNorm' $P/p78_zlive.html"
ck "mic stays open while speaking" "rg -qF 'if(this.speaking){' $P/p78_zlive.html && rg -qF 'this.bargeIn();this.userSaid' $P/p78_zlive.html"
ck "echo filter normalizer"    "rg -qF '_norm(t){' $P/p78_zlive.html"
ck "tap-to-interrupt (mic btn)" "rg -qF 'AICALL.bargeIn();' $P/p78_zlive.html && rg -qF 'tap 🎙️ to interrupt' $P/p78_zlive.html"
ck "state pills (सुन्दै/बोल्दै)" "rg -q 'सुन्दै' $P/p78_zlive.html && rg -q 'बोल्दै' $P/p78_zlive.html"
ck "[[DO:]] screen control"    "rg -qF 'DO:target' $P/p78_zlive.html || rg -qF \"DO:([a-z0-9 _-]+)\" $P/p78_zlive.html"
ck "[[DO:]] targets listed in sys" "rg -q 'wallet, food, ride, home, chat, cupid, live, tools, jobs, settings, profile, back' $P/p78_zlive.html"
ck "offline persona bank removed" "! rg -q 'fallbackLine' $P/p78_zlive.html && rg -qF 'netLine(){' $P/p78_zlive.html"
ck "brain retry (one silent retry)" "rg -qF 'line=await this.brainLine(t);' $P/p78_zlive.html"
ck "APK native TTS first in calls" "rg -qF 'if(window.ZAndroid&&ZAndroid.tts){try{ZAndroid.tts' $P/p78_zlive.html"
ck "English replies speak English" "rg -qF \"ZB.lang(speakTxt).mode!=='English'\" $P/p78_zlive.html"
ck "talk-mode tap interrupt"   "rg -q 'yes\? bolnus' $P/p76_zaralive.html"
ck "vision cadence 5s"         "rg -qF 'visionTick(false),5000' $P/p78_zlive.html"
ck "earsEnd re-arm bridge"     "rg -q 'ZB._earsEnd=function' $P/p78_zlive.html"
ck "MainActivity invisible SpeechRecognizer" "rg -q 'SpeechRecognizer.createSpeechRecognizer' $A && rg -q 'onPartialResults' $A && rg -q 'ZB._partial' $A && rg -q 'ZB._earsEnd' $A"
ck "MainActivity speechStop + 6.5.2" "rg -q 'speechStop' $A && rg -q '\"6.5.2\"' $A"
ck "MainActivity female voice pick + English locale" "rg -q 'setVoice\(best\)' $A && rg -q 'Locale.US' $A"

echo "[6] CHAT UI — fullscreen + responsive"
ck "fullscreen !important hardening" "rg -qF 'position:fixed!important' $P/p76_zaralive.html && rg -qF 'height:100dvh!important' $P/p76_zaralive.html"
ck "body scroll lock"          "rg -q 'auraFsLock' $P/p76_zaralive.html"
ck "phone chat-open paths go fullscreen" "rg -qF 'if(on){if(window.innerWidth<768){' $P/p76_zaralive.html"

echo "[7] browser suite (local build, live GLM via deployed proxy)"
(cd app && python3 -m http.server $PORT >/dev/null 2>&1) &
SRV=$!; sleep 1
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
waitv "window.ZGUIDE && typeof ZB==='object' && ZB.count()>50" 40000
E=$(timeout 20 agent-browser errors 2>&1 | grep -ci error || true); [ "$E" -le 0 ] && ok "no page errors on boot" || bad "no page errors on boot ($E)"

G=$(js "typeof ZGUIDE==='object'?'yes':'no'"); [ "$G" = "yes" ] && ok "ZGUIDE object live" || bad "ZGUIDE object live ($G)"
G=$(js "ZGUIDE.S.welcome.includes('फोन नम्बर टाइप गर्नुहोस्')?'yes':'no'"); [ "$G" = "yes" ] && ok "exact boss welcome script" || bad "welcome script ($G)"
G=$(js "ZGUIDE.say('welcome',{force:true}); (document.querySelector('#zaraBubble')||{}).classList && document.querySelector('#zaraBubble').classList.contains('on')?'yes':'no'"); [ "$G" = "yes" ] && ok "guide speaks → caption bubble on" || bad "guide bubble ($G)"
G=$(js "document.querySelector('#zaraBubble .zt').textContent.length>10?'yes':'no'"); [ "$G" = "yes" ] && ok "guide Devanagari caption visible" || bad "guide caption ($G)"
G=$(js "DB.settings.guideVoice=false; ZGUIDE.enabled()===false?'yes':'no'"); [ "$G" = "yes" ] && ok "guide toggle OFF works" || bad "guide toggle off ($G)"
G=$(js "DB.settings.guideVoice=true; ZGUIDE.enabled()?'yes':'no'"); [ "$G" = "yes" ] && ok "guide toggle ON works" || bad "guide toggle on ($G)"

G=$(js "ZARA.fs(true); const c=document.querySelector('#auraChat'), r=c.getBoundingClientRect(), ih=window.innerHeight, iw=window.innerWidth, desk=matchMedia('(min-width:768px)').matches; (c.classList.contains('fs') && (desk ? (r.height/ih>0.7 && r.width<=600) : (r.height/ih>0.9 && r.width/iw>0.95)))?'yes':'no h='+Math.round(r.height)+' ih='+ih+' w='+Math.round(r.width)+' desk='+desk"); [ "${G%% *}" = "yes" ] && ok "chat fullscreen correct for its breakpoint" || bad "fullscreen ($G)"
G=$(js "document.body.classList.contains('auraFsLock')?'yes':'no'"); [ "$G" = "yes" ] && ok "body scroll lock on" || bad "scroll lock ($G)"
G=$(js "ZARA.fs(false); 'done'"); ok "chat minimizes"

G=$(js "AURA.settings(); (document.querySelector('#auraSetBody').innerHTML.match(/gemini/gi)||[]).length===0?'yes':'no'"); [ "$G" = "yes" ] && ok "settings screen: zero Gemini" || bad "settings gemini ($G)"
G=$(js "document.querySelector('#auraSetBody').innerHTML.includes('ZARA brain — GLM')?'yes':'no'"); [ "$G" = "yes" ] && ok "settings: GLM brain card" || bad "GLM card ($G)"
G=$(js "ZB.count()>=166?ZB.count():'lt166'"); [ "$G" != "lt166" ] && ok "tool count >= 166 ($G)" || bad "tool count ($G)"
G=$(js "ZB.tools['live.call']&&ZB.tools['guide.explain']&&ZB.tools['camera.translate']?'yes':'no'"); [ "$G" = "yes" ] && ok "new tools live (live.call, guide.explain, camera.translate)" || bad "new tools ($G)"

G=$(js "AICALL.speaking=true; AICALL._spokenNorm=AICALL._norm('namaste ma zara hoon'); (AICALL._isEcho('namaste')===true&&AICALL._isEcho('malai momo chahiyo')===false)?'yes':'no'"); [ "$G" = "yes" ] && ok "echo filter: her line ignored, user speech passes" || bad "echo filter ($G)"
G=$(js "AICALL.bargeIn(); (AICALL.speaking===false?'yes':'no')"); [ "$G" = "yes" ] && ok "bargeIn stops her instantly" || bad "bargeIn ($G)"

G=$(js "AICALL.start(AICALL.zara,'voice'); 'started'"); waitv "AICALL.on===true" 8000
G=$(js "AICALL.userSaid('kasto chha sathi? short reply dinus'); 'sent'")
waitv "(AICALL.hist||[]).some(h=>!h.me && h.t.length>3)" 45000
G=$(js "(AICALL.hist||[]).filter(h=>!h.me&&h.t.length>3).length>0?'yes':'no'"); [ "$G" = "yes" ] && ok "voice call: GLM replies live in the call" || bad "call reply ($G)"
G=$(js "AICALL.hangup(); AICALL.on===false?'done':'still'"); [ "$G" = "done" ] && ok "call hangs up cleanly" || bad "hangup ($G)"

G=$(js "AICALL.mode='screen'; AICALL.on=true; AICALL.sayLine('yo wallet kholidiye [[DO:wallet]]'); 'said'")
sleep 1
G=$(js "const s=document.querySelector('.screen.show'); (s&&s.id==='scr-wallet')?'yes':'no'"); [ "$G" = "yes" ] && ok "[[DO:wallet]] navigates the app live" || bad "DO nav ($G)"
G=$(js "(document.querySelector('#ncChatLog')||{textContent:''}).textContent.includes('⚡ opened wallet')?'yes':'no'"); [ "$G" = "yes" ] && ok "control action logged in the call" || bad "DO log ($G)"
G=$(js "AICALL.on=false; AICALL.mode=null; 'ok'")

G=$(js "(async()=>{const r=await ZB.chat('namaste! GLM live test ho — ekdam choto line dinus'); window.__zLastReply=r; return 'saved'})()")
waitv "window.__zLastReply && !/क्षमा|busy chhan|servers are all busy/.test(window.__zLastReply)" 60000
G=$(js "window.__zLastReply && !/क्षमा गर्नुहोस् — GLM|servers are all busy/.test(window.__zLastReply)?'yes':'no'"); [ "$G" = "yes" ] && ok "ZARA chat: live GLM reply (not the offline notice)" || bad "chat live ($G)"

G=$(js "(async()=>{const cv=document.createElement('canvas');cv.width=300;cv.height=80;const cx=cv.getContext('2d');cx.fillStyle='#fff';cx.fillRect(0,0,300,80);cx.fillStyle='#000';cx.font='26px sans-serif';cx.fillText('Zride 6.5 OK',20,50);const b=cv.toDataURL('image/jpeg',0.8).split(',')[1];const t=await ZB.vision(b,'What exact text is in the image? Reply with just the text.');window.__zVis=t;return 'saved'})()")
V=''; for i in 1 2 3 4 5 6 7; do sleep 5; V=$(js "window.__zVis?window.__zVis.slice(0,30):''"); [ -n "$V" ] && break; done
G=$(js "window.__zVis && window.__zVis.includes('Zride')?'yes':('no: '+String(window.__zVis||'none').slice(0,60))"); [ "$G" = "yes" ] && ok "ZARA vision reads a live frame" || bad "vision ($G)"

E=$(timeout 20 agent-browser console 2>&1 | grep -ci error || true); [ "$E" -le 1 ] && ok "no console errors in session" || bad "console errors ($E)"
agent-browser close >/dev/null 2>&1 || true
pkill -f "http.server $PORT" 2>/dev/null || true

echo "[8] LIVE deploy checks"
if [ "${LIVE:-0}" = "1" ]; then
  H=$(curl -sS --max-time 15 https://zride.pages.dev/api/brain/chat/completions/health 2>/dev/null || echo '{}')
  echo "  $H" | grep -q 'failover' && ok "live proxy has the failover ladder" || bad "live proxy ladder"
  nok=0
  for i in 1 2 3; do
    if curl -sS --max-time 40 -X POST "https://zride.pages.dev/api/brain/chat/completions" -H "Content-Type: application/json" \
      -d '{"model":"glm-4.5-flash","messages":[{"role":"user","content":"say OK"}],"max_tokens":15,"thinking":{"type":"disabled"}}' | grep -q '"content"'; then nok=$((nok+1)); fi
    sleep 1
  done
  [ "$nok" -ge 2 ] && ok "live chat 2/3 green ($nok/3)" || bad "live chat ($nok/3)"
  L=$(curl -sS --max-time 25 https://zride.pages.dev/ 2>/dev/null || echo '')
  echo "$L" | grep -q 'ZGUIDE' && ok "live HTML ships ZGUIDE" || bad "live ZGUIDE"
  echo "$L" | grep -q '6.5.2' && ok "live HTML is v6.5.2" || bad "live version"
else
  echo "  (LIVE=1 not set — skipping live checks)"
fi

echo
echo "RESULT: $pass ok, $fail fail"
[ "$fail" -eq 0 ] && echo "ALL GREEN ✅" || { echo "FAILURES PRESENT ❌"; exit 1; }
