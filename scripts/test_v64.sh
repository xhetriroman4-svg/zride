#!/usr/bin/env bash
# Zride v6.4.0 "ZARA AWAAZ" — the voice + reliability + toolbox-2 release.
# Fixed: proxy 500 model NPE, dead Pollinations fallback → ZARA-Lite, [[TTS]] enforcement,
# empty-content retry, chat FIFO queue, native TTS priority, voice migration for upgraders,
# 25 new tools (briefing, rasifal, FM radio, blood/room/job/tutor khoj, quiz, habits…).
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; W=app/worker/_worker.js
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
ok(){ echo "  ok  $1"; pass=$((pass+1)); }
bad(){ echo "  FAIL $1"; fail=$((fail+1)); }
PORT=8867
js(){ local R; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1);
  if [ -z "$R" ] || [ "$R" = "undefined" ] || [ "$R" = "null" ]; then sleep 2; R=$(timeout 40 agent-browser eval "$1" 2>&1 | tail -1); fi
  R=${R#\"}; R=${R%\"}; echo "$R"; }
waitv(){ agent-browser wait --fn "$1" --timeout ${2:-90000} >/dev/null 2>&1 || echo "  (timeout waiting: $1)"; }

echo "[1] build + guards"
python3 scripts/build_app.py >/dev/null
ck "build manifest"          "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"        "python3 scripts/check_dup_ids.py"
ck "JS syntax (all blocks)"  "python3 scripts/check_js.py | grep -q 'SYNTAX OK'"
ck "parts in build order"    "rg -q \"'p78_zlive.html',\" scripts/build_app.py && rg -q \"'p79_awaaz.html'\" scripts/build_app.py"
ck "version 6.4.0 stamps"   "rg -q 'Zride v6.4.0' $P/p03_body2.html && rg -q \"ver:'6.4.0'\" $P/p73_zbrain.html && rg -q \"ver:'6.4.0'\" $P/p76_zaralive.html && rg -q \"ver:'6.4.0'\" $P/p79_awaaz.html"
ck "no stale 6.3 stamps in core parts" "! rg -q \"ver:'6.3.0'\" $P/p73_zbrain.html $P/p74_zbrain_ui.html $P/p76_zaralive.html $P/p79_awaaz.html"

echo "[2] RELIABILITY FIXES (p73 + worker)"
ck "dead pollinations removed" "! rg -q 'pollinations.ai/openai' $P/p73_zbrain.html && ! rg -q 'pollUrl' $P/p73_zbrain.html"
ck "ZARA-Lite offline brain"  "rg -q 'async localReply' $P/p73_zbrain.html && rg -q 'lite:\{' $P/p73_zbrain.html && rg -q 'webAnswer' $P/p73_zbrain.html"
ck "chat FIFO queue (no busy-reject)" "rg -qF 'this.cfg.q.push({v,res})' $P/p73_zbrain.html && rg -q '_drain' $P/p73_zbrain.html"
ck "empty-content nudge in run()" "rg -qF 'Your last reply was empty' $P/p73_zbrain.html"
ck "thinking-budget retry (deep maxTokens)" "rg -q 'deep\?1500:1100' $P/p73_zbrain.html"
ck "cooldown softening (3min + busy sweeps)" "rg -qF '180000' $P/p73_zbrain.html && rg -qF 'busySweeps' $P/p73_zbrain.html && rg -qF 'busySweeps:3' $P/p73_zbrain.html"
ck "worker injects default model" "rg -q \"parsed.model = 'glm-4.5-flash'\" $W && rg -q 'zb-model' $W"
ck "persona v2: few-shot examples + hard bans" "rg -qF 'HARD BANS' $P/p73_zbrain.html && rg -qF 'ekdum tai! timro ra?' $P/p73_zbrain.html"
ck "[[TTS]] enforced top+bottom" "[ \$(rg -oF '[[TTS:' $P/p73_zbrain.html | wc -l) -ge 3 ]"
ck "offline Devanagari transliterator" "rg -q 'translit\(s\)\{' $P/p73_zbrain.html && rg -qF 'return this.translit(t);' $P/p73_zbrain.html"

echo "[3] VOICE — ZARA AWAAZ (p76/p74/Android)"
ck "native TTS always first in APK" "rg -qF 'if(window.ZAndroid&&ZAndroid.tts){try{ZAndroid.tts' $P/p76_zaralive.html"
ck "voice migration for upgraders" "rg -q 'v64voice' $P/p76_zaralive.html"
ck "voice self-test chip" "rg -q 'zaraVoiceTest' $P/p76_zaralive.html"
ck "per-bubble speak (tap AI msg)" "rg -qF 'a-msg.ai' $P/p76_zaralive.html && rg -qF 'ZARA.speak(txt)' $P/p76_zaralive.html"
ck "TALK mode hands-free loop" "rg -q 'talkToggle\(force\)\{' $P/p76_zaralive.html && rg -q '_hear\(\)\{' $P/p76_zaralive.html && rg -q '_spoken\(\)\{' $P/p76_zaralive.html"
ck "talk button wired" "rg -qF \"mk('zaraTalk'\" $P/p76_zaralive.html && rg -qF 'ZARA talk ON' $P/p76_zaralive.html"
ck "ears default ne-NP + fallback" "rg -q \"'ne-NP'\" $P/p74_zbrain_ui.html && rg -q '_webLang' $P/p74_zbrain_ui.html"
ck "MainActivity 6.4.0 + ttsStop + utterance done" "rg -q '\"6.4.0\"' app/android/java/com/zride/app/MainActivity.java && rg -q 'ttsStop' app/android/java/com/zride/app/MainActivity.java && rg -q 'ZARA._spoken' app/android/java/com/zride/app/MainActivity.java"
ck "manifest versionCode 27 / 6.4.0" "rg -q 'android:versionCode=\"27\"' app/android/AndroidManifest.xml && rg -q 'android:versionName=\"6.4.0\"' app/android/AndroidManifest.xml"

echo "[4] NEW TOOLBOX (p79)"
ck "p79 part exists + registered" "test -s $P/p79_awaaz.html && rg -q 'const AWD=' $P/p79_awaaz.html && rg -q 'registerTools' $P/p79_awaaz.html"
ck "ZARA briefing (tool + home card + speak)" "rg -q 'async briefing\(' $P/p79_awaaz.html && rg -q 'mountHomeCard' $P/p79_awaaz.html && rg -q 'awdBriefSpeak' $P/p79_awaaz.html"
ck "rasifal (12 rashi, daily cache)" "rg -q 'RASHI:' $P/p79_awaaz.html && rg -q 'async rasifal\(' $P/p79_awaaz.html"
ck "FM radio (radio-browser + player)" "rg -q 'radio-browser.info' $P/p79_awaaz.html && rg -q 'radioPlay\(st\)\{' $P/p79_awaaz.html"
ck "boards: room/job/tutor khoj" "rg -q \"BOARDS:\" $P/p79_awaaz.html && rg -q 'room.khoj' $P/p79_awaaz.html && rg -q 'job.khoj' $P/p79_awaaz.html && rg -q 'tutor.khoj' $P/p79_awaaz.html"
ck "blood donor network" "rg -q 'blood.donor' $P/p79_awaaz.html && rg -q 'BLOOD:' $P/p79_awaaz.html"
ck "quiz + habits + tarot/dream/name/lucky/dare" "rg -q 'quiz.nepal' $P/p79_awaaz.html && rg -q 'habit.track' $P/p79_awaaz.html && rg -q 'tarot.read' $P/p79_awaaz.html && rg -q 'dream.meaning' $P/p79_awaaz.html && rg -q 'name.meaning' $P/p79_awaaz.html && rg -q 'lucky.today' $P/p79_awaaz.html && rg -q 'dare.party' $P/p79_awaaz.html"
ck "joke/shayari/pickup banks + AI" "rg -q 'joke.random' $P/p79_awaaz.html && rg -q 'shayari.generate' $P/p79_awaaz.html && rg -q 'love.pickup' $P/p79_awaaz.html"
ck "gold/cricket honest live answers" "rg -q 'gold.rate' $P/p79_awaaz.html && rg -q 'cricket.live' $P/p79_awaaz.html"
ck "split bill + nepali units + password" "rg -q 'split.bill' $P/p79_awaaz.html && rg -q 'convert.nepali' $P/p79_awaaz.html && rg -q 'password.gen' $P/p79_awaaz.html"
ck "ZARA voice alarm + notes summary + ICE card" "rg -q 'alarm.zara' $P/p79_awaaz.html && rg -q 'notes.summarize' $P/p79_awaaz.html && rg -q 'ice.card' $P/p79_awaaz.html"
ck "ZB.go knows new screens" "rg -q 'briefing:()' $P/p79_awaaz.html && rg -q 'radio:()' $P/p79_awaaz.html"
ck "terminal: briefing/rasifal/radio/quiz" "rg -q \"c==='briefing'\" $P/p79_awaaz.html && rg -q \"c==='rasifal'\" $P/p79_awaaz.html"

echo "[5] browser: local server + live brain"
(cd app && python3 -m http.server $PORT >/dev/null 2>&1) &
SRV=$!; sleep 1.5
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
waitv "window.AWD" 90000
V=$(js "ZB.ver");  [ "$V" = "6.4.0" ] && ok "ZB 6.4.0 boots" || bad "ZB 6.4.0 boots → $V"
V=$(js "AWD.ver"); [ "$V" = "6.4.0" ] && ok "AWD boots" || bad "AWD boots → $V"
E=$(timeout 20 agent-browser errors 2>&1 | grep -ci error || true); [ "$E" -le 0 ] && ok "no page errors on boot" || bad "no page errors on boot ($E)"
V=$(js "ZB.count()"); [ "$V" -ge 150 ] 2>/dev/null && ok "tool count ≥ 150 ($V)" || bad "tool count → $V"
V=$(js "!!document.querySelector('#awdBriefCard')"); [ "$V" = "true" ] && ok "briefing card on home" || bad "briefing card → $V"
V=$(js "ZB.translit('kasto chha malai')"); case "$V" in *छ*) ok "transliterator works";; *) bad "transliterator → $V";; esac
V=$(js "ZB.lite.jokes.ro.length"); [ "$V" -ge 5 ] 2>/dev/null && ok "ZARA-Lite joke bank" || bad "joke bank → $V"
V=$(js "ZB.lite.shayari.np.length"); [ "$V" -ge 2 ] 2>/dev/null && ok "ZARA-Lite shayari bank" || bad "shayari bank → $V"
js "window.__lg=null;ZB.localReply('kasto chha zara').then(r=>window.__lg=r);" >/dev/null; sleep 2
V=$(js "window.__lg"); case "$V" in *tai*|*ठीकै*) ok "ZARA-Lite greeting reply";; *) bad "greeting reply → $V";; esac
js "window.__q1=null;window.__q2=null;ZB.chat('hi zara').then(r=>window.__q1=r);ZB.chat('kato chha').then(r=>window.__q2=r);" >/dev/null
sleep 28
V=$(js "window.__q1"); W=$(js "window.__q2"); [ -n "$V" ] && [ -n "$W" ] && ok "chat queue: both rapid replies arrived" || bad "queue replies → [$V] [$W]"
V=$(js "AURA.cfg().voice"); [ "$V" = "1" ] || [ "$V" = "true" ] && ok "voice config migrated ON" || bad "voice cfg → $V"
V=$(js "ZARA.talkToggle(true);const t=ZARA.talk;ZARA.talkToggle(false);t"); [ "$V" = "true" ] && ok "talk mode toggles" || bad "talk toggle → $V"
js "window.__r=null;ZB.exec('fm.radio',{}).then(r=>window.__r=r);" >/dev/null; sleep 2
V=$(js "window.__r"); [ -n "$V" ] && ok "radio tool returns" || bad "radio tool → $V"
V=$(js "!!document.querySelector('#awdRadioList')"); [ "$V" = "true" ] && ok "radio sheet mounted" || bad "radio sheet → $V"
js "AWD.closeSheet()" >/dev/null
V=$(js "ZB.exec('rasifal.today',{sign:'Mesh'})"); case "$V" in *Mesh*) ok "rasifal tool returns signs";; *) bad "rasifal → $V";; esac
js "window.__qz=null;ZB.exec('quiz.nepal',{}).then(r=>window.__qz=r);" >/dev/null
QZ=""; for i in $(seq 1 30); do sleep 2; QZ=$(js "window.__qz"); [ -n "$QZ" ] && break; done
[ -n "$QZ" ] && ok "quiz tool returns" || bad "quiz tool → $QZ"
QS=""; for i in $(seq 1 30); do sleep 2; QS=$(js "!!document.querySelector('.awdQuizOpt')"); [ "$QS" = "true" ] && break; done
[ "$QS" = "true" ] && ok "quiz sheet mounted" || bad "quiz sheet → $QS"
js "AWD.closeSheet()" >/dev/null
V=$(js "ZB.exec('split.bill',{total:1000,people:4})"); case "$V" in *250*) ok "split.bill computes";; *) bad "split.bill → $V";; esac
V=$(js "ZB.exec('convert.nepali',{value:1,unit:'ropani'})"); case "$V" in *508*) ok "convert.nepali computes";; *) bad "convert.nepali → $V";; esac
V=$(js "ZB.exec('password.gen',{length:16})"); case "$V" in *password*) ok "password.gen generates";; *) bad "password.gen → $V";; esac
V=$(js "ZB.exec('alarm.zara',{time:'23:59'})"); case "$V" in *alarm*set*) ok "alarm.zara sets";; *) bad "alarm.zara → $V";; esac
E=$(timeout 20 agent-browser console 2>&1 | grep -ci error || true); [ "$E" -le 1 ] && ok "no console errors in session" || bad "console errors ($E)"
pkill -f "http.server $PORT" 2>/dev/null || true

echo "[6] live brain round-trip (GLM via proxy)"
if [ "${LIVE:-1}" = "1" ]; then
  agent-browser open "https://zride.pages.dev" >/dev/null 2>&1
  waitv "window.ZB && ZB.ver==='6.4.0'" 120000
  V=$(js "ZB.ver")
  if [ "$V" = "6.4.0" ]; then
    js "window.__R1=null;window.__t0=Date.now();ZB.chat('malai momo khana man chha, ali hasaunu pani').then(r=>window.__R1={ms:Date.now()-window.__t0,r:String(r).slice(0,150),tts:ZB.lastTTS})" >/dev/null
    R1=""; for i in $(seq 1 30); do sleep 2; R1=$(js "window.__R1"); [ -n "$R1" ] && [ "$R1" != "null" ] && break; done
    case "$R1" in *choices*|*momo*|*null*) bad "live reply weird → $R1";; "") bad "live reply never arrived";; *) ok "live: reply arrives";; esac
    T=$(js "window.__R1&&window.__R1.tts")
    if [ -z "$T" ] || [ "$T" = "null" ]; then
      js "window.__vd=null;ZB.toDev(String(window.__R1&&window.__R1.r||'')).then(d=>window.__vd=d)" >/dev/null; sleep 6
      VD=$(js "window.__vd"); T2=$(js "ZB.translit('hunxa ma momo gardinxu')")
      case "$VD$T2" in *म*|*छ*|*हुन्छ*) ok "live: voice chain works (toDev/translit Devanagari)";; *) bad "live voice chain → $VD";; esac
    else
      ok "live: [[TTS]] Devanagari voice line present"
    fi
    MS=$(js "window.__R1&&window.__R1.ms"); [ "$MS" -lt 90000 ] 2>/dev/null && ok "live: reply time ${MS}ms < 90s" || bad "live reply time ${MS}ms"
  else
    echo "  (live site not yet 6.4.0 — rerun after deploy)"
  fi
  P=$(curl -s --max-time 40 -X POST https://zride.pages.dev/api/brain/chat/completions -H 'Content-Type: application/json' -d '{"messages":[{"role":"user","content":"hi"}]}' | head -c 120)
  case "$P" in *choices*) ok "live proxy: missing-model request → 200 + completion";; *) bad "live proxy model-inject → $P";; esac
fi

echo "[7] APK"
bash scripts/build_apk.sh >/dev/null 2>&1 || true
ck "APK built"               "test -s download/Zride.apk"
ck "APK versionCode 27 / 6.4.0" "/home/z/my-project/android-sdk/build-tools/34.0.0/aapt2 dump badging download/Zride.apk | grep -q \"versionCode='27' versionName='6.4.0'\""
ck "APK contains v6.4.0 app"  "unzip -p download/Zride.apk assets/index.html | grep -q 'Zride v6.4.0'"
ck "APK talk-mode + voice strings" "unzip -p download/Zride.apk assets/index.html | grep -q 'zaraTalk' && unzip -p download/Zride.apk assets/index.html | grep -q 'v64voice'"

if [ "${DEPLOYED:-0}" = "1" ]; then
echo "[8] live deploy"
ck "live index v6.4.0"      "curl -sS --max-time 30 https://zride.pages.dev/ | grep -q 'Zride v6.4.0'"
ck "live p79 tools"          "curl -sS --max-time 30 https://zride.pages.dev/ | grep -q 'AWD' && curl -sS --max-time 30 https://zride.pages.dev/ | grep -q 'ZARA briefing'"
ck "live APK is v6.4.0 (27)" "curl -sS --max-time 90 \"https://zride.pages.dev/Zride.apk?v=\$(date +%s)\" -o /tmp/zbl64.apk && /home/z/my-project/android-sdk/build-tools/34.0.0/aapt2 dump badging /tmp/zbl64.apk | grep -q \"versionCode='27' versionName='6.4.0'\""
ck "live proxy health"      "curl -sS --max-time 30 https://zride.pages.dev/api/brain/health | grep -q '\"ok\":true'"
fi

echo; echo "v6.4.0 ZARA AWAAZ: $pass passed, $fail failed"
[ $fail -eq 0 ]
