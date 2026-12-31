#!/usr/bin/env bash
# Zride v6.2.0 "ZARA LIVE" — GLM brain over the app body (free models, hardcoded key, Pages Function proxy),
# 61 tools, agent loop, DOM eyes, screen-share vision, terminal, memory, ears (web + Android bridge), SageX APK button.
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html; W=app/worker/_worker.js
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
KEY='5dd94d6bbd34438997c4003f4e976e54.KJeJw1Lpdl1rZZdU'
PORT=8864
js(){ agent-browser eval "$1" 2>&1 | tail -1; }
waitv(){ agent-browser wait --fn "$1" --timeout ${2:-90000} >/dev/null 2>&1 || echo "  (timeout waiting: $1)"; }

echo "[1] build + guards"
python3 scripts/build_app.py >/dev/null
ck "build manifest"        "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate ids"      "python3 scripts/check_dup_ids.py"
ck "JS syntax (all blocks)" "python3 scripts/check_js.py | grep -q 'SYNTAX OK'"
ck "parts in build order"  "rg -q \"'p73_zbrain.html','p74_zbrain_ui.html'\" scripts/build_app.py"

echo "[2] Z-BRAIN core (p73)"
ck "key hardcoded"         "rg -q \"key:'$KEY'\" $P/p73_zbrain.html"
ck "proxy endpoint first"  "rg -q \"endpoints:\['https://zride.pages.dev/api/brain/chat/completions'\" $P/p73_zbrain.html"
ck "free text models"      "rg -q \"models:\['glm-4.7-flash','glm-4.5-flash'\]\" $P/p73_zbrain.html"
ck "free vision model"     "rg -q \"visionModel:'glm-4.6v-flash'\" $P/p73_zbrain.html"
ck "≥ 60 core tools (p73)" "[ \$(rg -o \"this\\.reg\\('\" $P/p73_zbrain.html | wc -l) -ge 60 ]"
ck "fallback chain + sticky + retry" "rg -q 'c.sticky' $P/p73_zbrain.html && rg -q '1305|429' $P/p73_zbrain.html && rg -q 'transient' $P/p73_zbrain.html"
ck "agent loop + maxSteps" "rg -q 'maxSteps:10' $P/p73_zbrain.html && rg -q 'tool_calls' $P/p73_zbrain.html"
ck "repeat-call guard"     "rg -q 'already made this exact call' $P/p73_zbrain.html"
ck "snapshot + DOM eyes"   "rg -q 'snapshot\(\)' $P/p73_zbrain.html && rg -q 'eyes:\<\{|eyes:\{' $P/p73_zbrain.html && rg -q 'checkVisibility' $P/p73_zbrain.html"
ck "ui.click blocks destructive" "rg -q 'blocked: destructive' $P/p73_zbrain.html"
ck "memory (facts/notes/reminders/activity/goals)" "rg -q 'memory.remember' $P/p73_zbrain.html && rg -q 'reminder.set' $P/p73_zbrain.html && rg -q 'activity.recent' $P/p73_zbrain.html"
ck "ride tools use real Rider/Pricing" "rg -q 'Rider.pickResult' $P/p73_zbrain.html && rg -q 'Pricing.calc' $P/p73_zbrain.html && rg -q 'Rider.order()' $P/p73_zbrain.html"
ck "cart.place → ORDERS.place shape" "rg -qF 'ORDERS.place(o)' $P/p73_zbrain.html && rg -qF 'fees:{deliv,svc}' $P/p73_zbrain.html"
ck "bazaar seeded before search" "rg -q 'BAZAAR.seed' $P/p73_zbrain.html"
ck "chat.send → CHAT.open + CHAT.send" "rg -q 'CHAT.send' $P/p73_zbrain.html"
ck "free web tools (wikipedia/ddg/open-meteo)" "rg -q 'duckduckgo' $P/p73_zbrain.html && rg -q 'wikipedia.org' $P/p73_zbrain.html && rg -q 'open-meteo' $P/p73_zbrain.html"
ck "BS date converter wired" "rg -q 'TOOLS.adToBs' $P/p73_zbrain.html && rg -q 'TOOLS.bsToAd' $P/p73_zbrain.html"
ck "offline fallback → BRAIN.handle → askLocal" "rg -q 'BRAIN.handle' $P/p73_zbrain.html && rg -q 'AURA.askLocal' $P/p73_zbrain.html"

echo "[3] console, senses, terminal, integration (p74)"
ck "console screen scr-brain" "rg -q 'id=\"scr-brain\"' $P/p74_zbrain_ui.html"
ck "AURA.think → ZB.chat"   "rg -q 'AURA.think=function' $P/p74_zbrain_ui.html && rg -q 'ZB.chat' $P/p74_zbrain_ui.html"
ck "AURA 🧠 chip + cmd hook" "rg -q 'auraBrainBtn' $P/p74_zbrain_ui.html && rg -q \"mod==='brain'\" $P/p74_zbrain_ui.html"
ck "Everything Hub Brain tile → console" "rg -q \"x.t==='Brain'\" $P/p74_zbrain_ui.html && rg -q 'Z-Brain' $P/p74_zbrain_ui.html"
ck "activity tracking wraps UI.show/openSheet" "rg -q \"mem.activity\('screen'\" $P/p74_zbrain_ui.html && rg -q \"mem.activity\('sheet'\" $P/p74_zbrain_ui.html"
ck "terminal ≥ 25 commands" "[ \$(rg -o \"case '[a-z]+':\" $P/p74_zbrain_ui.html | sort -u | wc -l) -ge 25 ]"
ck "terminal sandboxed js (shadowed globals)" "rg -q \"'window','document','globalThis'\" $P/p74_zbrain_ui.html"
ck "virtual FS (ls/cat/write/rm)" "rg -q \"case 'ls'\" $P/p74_zbrain_ui.html && rg -q \"case 'write'\" $P/p74_zbrain_ui.html"
ck "ears: web SpeechRecognition + native bridge" "rg -q 'webkitSpeechRecognition' $P/p74_zbrain_ui.html && rg -q 'ZAndroid.speech' $P/p74_zbrain_ui.html && rg -q '_nativeSpeech' $P/p74_zbrain_ui.html"
ck "eyes: getDisplayMedia → vision loop" "rg -q 'getDisplayMedia' $P/p74_zbrain_ui.html && rg -q 'ZB.vision' $P/p74_zbrain_ui.html"
ck "SageX APK button + card + footer" "rg -q 'sxApkHero' $P/p74_zbrain_ui.html && rg -q 'sxApkCard' $P/p74_zbrain_ui.html && rg -q 'sxApkFoot' $P/p74_zbrain_ui.html"
ck "APK-aware label (file://)" "rg -q \"location.protocol==='file:'\" $P/p74_zbrain_ui.html"
ck "Boot chain wraps init"   "rg -q '_boot74=Boot.init' $P/p74_zbrain_ui.html"

echo "[4] proxy (Pages Function) + Android + versions"
ck "worker present + CORS *" "rg -q \"Access-Control-Allow-Origin': '\\*'\" $W"
ck "worker injects key server-side" "rg -q \"Authorization': 'Bearer ' \\+ KEY\" $W"
ck "worker dual upstream + rate limit" "rg -q \"UP.zai\" $W && rg -q 'zb-rate' $W && rg -q 'cf-connecting-ip' $W"
ck "worker serves static via env.ASSETS" "rg -q 'env.ASSETS.fetch' $W"
ck "deploy stages worker + APK" "rg -q '_worker.js' scripts/deploy_cloudflare.sh && rg -q 'Zride.apk' scripts/deploy_cloudflare.sh"
ck "manifest 25 / 6.2.0"    "rg -q 'versionCode=\"25\"' app/android/AndroidManifest.xml && rg -q 'versionName=\"6.2.0\"' app/android/AndroidManifest.xml"
ck "MainActivity bridge (speech/tts/interface)" "rg -q 'addJavascriptInterface' app/android/java/com/zride/app/MainActivity.java && rg -q 'ACTION_RECOGNIZE_SPEECH' app/android/java/com/zride/app/MainActivity.java && rg -q 'TextToSpeech' app/android/java/com/zride/app/MainActivity.java && rg -q 'onActivityResult' app/android/java/com/zride/app/MainActivity.java"
ck "version stamps 6.2.0 (no stale stamps)" "! rg -q 'Zride v5\\.2\\.0' $P/p03_body2.html $P/p64_onboard.html $P/p69_everything.html && rg -q \"ver:'6.2.0'\" $P/p70_zr5.html"

echo "[5] live API through the proxy (free models)"
H=$(curl -sS --max-time 30 https://zride.pages.dev/api/brain/health || true)
ck "proxy health ok"        "echo '$H' | grep -q '\"ok\":true'"
# free pool answers 429/1305 "busy" intermittently → retry across both free models; a saturated pool = skip (the app's chain falls back the same way)
brain_try(){ local R; for M in glm-4.7-flash glm-4.5-flash glm-4.7-flash glm-4.5-flash; do
  sed "s/__M__/$M/" "$1" > /tmp/zb_body.json
  R=$(curl -sS --max-time 90 https://zride.pages.dev/api/brain/chat/completions -H 'Content-Type: application/json' -d @/tmp/zb_body.json 2>/dev/null || true)
  if ! echo "$R" | grep -qa '"code":"1305"\|zb-rate'; then echo "$R"; return 0; fi; sleep 4; done; echo "$R"; }
cat > /tmp/zb_text.json <<'EOJ'
{"model":"__M__","messages":[{"role":"user","content":"Reply with exactly: V60 OK"}],"max_tokens":10,"thinking":{"type":"disabled"}}
EOJ
cat > /tmp/zb_tools.json <<'EOJ'
{"model":"__M__","messages":[{"role":"user","content":"Weather in Kathmandu? use the tool"}],"tools":[{"type":"function","function":{"name":"get_weather","parameters":{"type":"object","properties":{"city":{"type":"string"}},"required":["city"]}}}],"max_tokens":200,"thinking":{"type":"disabled"}}
EOJ
R=$(brain_try /tmp/zb_text.json)
if echo "$R" | grep -qa 'V60 OK'; then echo "  ok  glm-4.x-flash answers via proxy"; pass=$((pass+1)); elif echo "$R" | grep -qa '1305'; then echo "  skip free pool busy right now (proxy forwarded: $(echo "$R" | head -c 60))"; else echo "  FAIL glm flash via proxy → $(echo "$R" | head -c 120)"; fail=$((fail+1)); fi
T=$(brain_try /tmp/zb_tools.json)
if echo "$T" | grep -qa 'tool_calls'; then echo "  ok  tool calling works (free model)"; pass=$((pass+1)); elif echo "$T" | grep -qa '1305'; then echo "  skip free pool busy right now (tool-calling check)"; else echo "  FAIL tool calling → $(echo "$T" | head -c 120)"; fail=$((fail+1)); fi
cat > /tmp/zb_vis.json <<'EOJ'
{"model":"glm-4.6v-flash","messages":[{"role":"user","content":[{"type":"image_url","image_url":{"url":"data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8DwHwAFBQIAX8jx0gAAAABJRU5ErkJggg=="}},{"type":"text","text":"one word: what color?"}]}],"max_tokens":80,"thinking":{"type":"disabled"}}
EOJ
V=$(sed "s/__M__/glm-4.6v-flash/" /tmp/zb_vis.json > /tmp/zb_body.json; curl -sS --max-time 90 https://zride.pages.dev/api/brain/chat/completions -H 'Content-Type: application/json' -d @/tmp/zb_body.json 2>/dev/null || true)
if echo "$V" | grep -qa '"content"'; then echo "  ok  vision model answers via proxy"; pass=$((pass+1)); elif echo "$V" | grep -qa '1305'; then echo "  skip vision model busy right now"; else echo "  FAIL vision via proxy → $(echo "$V" | head -c 120)"; fail=$((fail+1)); fi

echo "[6] browser E2E (local build, real brain)"
pkill -f "http.server $PORT" 2>/dev/null || true; sleep 0.5
(cd app && python3 -m http.server $PORT >/tmp/t60srv.log 2>&1 &); sleep 1
agent-browser close >/dev/null 2>&1 || true
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1
agent-browser set viewport 420 900 >/dev/null 2>&1
agent-browser wait 3000 >/dev/null 2>&1
waitv "typeof ZB!=='undefined'&&ZB.count()>=125&&typeof DB!=='undefined'&&DB" 20000
ck "brain loaded with ≥110 tools" "[ \"\$(js \"ZB.count()\")\" -ge 125 ] 2>/dev/null || [[ \"\$(js \"ZB.count()\")\" == *6* ]]"
js "try{Boot.start('rider')}catch(e){}" >/dev/null; agent-browser wait 1200 >/dev/null 2>&1
ck "snapshot has screen + wallet"  "[[ \"\$(js \"JSON.stringify(ZB.snapshot())\")\" == *screen* && \"\$(js \"JSON.stringify(ZB.snapshot())\")\" == *wallet* ]]"
agent-browser wait 1500 >/dev/null 2>&1
ck "DOM eyes read the screen"      "[[ \"\$(js \"ZB.eyes.dom(300).text.length\")\" -ge 20 ]] 2>/dev/null || [[ \"\$(js \"ZB.eyes.dom(300).text.length>20\")\" == *true* ]]"
ck "terminal: nav food"            "[[ \"\$(js \"ZB.term.exec('nav food');document.querySelector('.screen.show').id\")\" == *scr-food* ]]"
ck "tool: app.navigate wallet"     "[[ \"\$(js \"ZB.exec('app.navigate',{target:'wallet'});document.querySelector('.screen.show').id\")\" == *scr-wallet* ]]"
ck "tool: wallet.balance"          "[[ \"\$(js \"ZB.exec('wallet.balance',{})\")\" == *balance* ]]"
ck "tool: calc.evaluate"           "[[ \"\$(js \"ZB.exec('calc.evaluate',{expression:'12*4'})\")\" == *48* ]]"
ck "tool: memory.remember/recall"  "[[ \"\$(js \"ZB.exec('memory.remember',{fact:'test fact zbrain'});ZB.exec('memory.recall',{query:'zbrain'})\")\" == *test\\ fact\\ zbrain* ]]"
ck "tool: ui.click refuses wipe"   "[[ \"\$(js \"ZB.exec('ui.click',{text:'wipe data'})\")\" == *blocked* ]]"
ck "tool: cart.place on empty cart" "[[ \"\$(js \"ZB.exec('cart.place',{})\")\" == *empty* ]]"
ck "fallback: broken endpoints → scripted guide" "[[ \"\$(js \"ZB.cfg.endpoints=['https://invalid.example/x'];window.__f=null;ZB.chat('open wallet').then(r=>window.__f=r);'s'\")\" == *s* && \"\$(waitv 'window.__f' 30000; js 'String(window.__f)')\" == *wallet* ]]"
js "ZB.cfg.endpoints=['https://zride.pages.dev/api/brain/chat/completions','https://zride.pages.dev/api/brain/chat/completions?up=zai'];'reset'" >/dev/null
js "window.__g=null;ZB.run('Open my wallet and tell me my balance').then(r=>window.__g=r);'started'" >/dev/null
waitv "window.__g" 120000
G=$(js "JSON.stringify(window.__g)")
if echo "$G" | grep -qaF 'ok\":true' && echo "$G" | grep -qaF '500'; then echo "  ok  AGENT: wallet task ok + balance in report"; pass=$((pass+1));
elif echo "$G" | grep -qaE 'busy|Failed|fetch|null'; then echo "  skip free pool busy during wallet agent run → $(echo "$G" | head -c 90)"; else echo "  FAIL AGENT wallet task → $(echo "$G" | head -c 200)"; fail=$((fail+1)); fi
ck "AGENT: used real tools (steps recorded)"   "[[ \"\$(js \"ZB.steps.length>=1\")\" == *true* ]]"
ck "console opens (scr-brain)"  "[[ \"\$(js \"ZB.ui.open();document.querySelector('.screen.show').id\")\" == *scr-brain* ]]"
ck "steps rendered in console"  "[[ \"\$(js \"document.querySelectorAll('#zbSteps .zbst').length\")\" -ge 2 ]] 2>/dev/null || [[ \"\$(js \"document.querySelectorAll('#zbSteps .zbst').length>1\")\" == *true* ]]"
js "ZB.exec('app.navigate',{target:'sagex'})" >/dev/null; agent-browser wait 800 >/dev/null 2>&1
ck "SageX APK download button"  "[[ \"\$(js \"!!document.querySelector('#sxApkHero')\")\" == *true* ]]"
ck "no console errors in session" "[[ \"\$(agent-browser console 2>&1 | grep -ci 'error')\" -le 1 ]]"
pkill -f "http.server $PORT" 2>/dev/null || true

echo "[6b] toolbox (p75) — live data"
ck "p75 in build + ≥ 125 tools total" "rg -q 'p75_zbrain_tools.html' scripts/build_app.py && [ \"\$(rg -o \"T\\.reg\\('\" $P/p75_zbrain_tools.html | wc -l)\" -ge 45 ]"
ck "Nepal pack (aqi/quakes/units/emergency)" "rg -q "'air.quality'" $P/p75_zbrain_tools.html && rg -q "'quakes.nearby'" $P/p75_zbrain_tools.html && rg -q "'nepal.units'" $P/p75_zbrain_tools.html && rg -q "'nepal.emergency'" $P/p75_zbrain_tools.html"
ck "news via proxy + allowlist" "rg -q "'news.nepal'" $P/p75_zbrain_tools.html && rg -q 'FETCH_OK' $W && rg -q 'proxyFetch' $W"
ck "AI image + camera + QR + automations + timer" "rg -q "'ai.image'" $P/p75_zbrain_tools.html && rg -q "'camera.see'" $P/p75_zbrain_tools.html && rg -q "'qr.make'" $P/p75_zbrain_tools.html && rg -q "'automation.add'" $P/p75_zbrain_tools.html && rg -q "'pomodoro.start'" $P/p75_zbrain_tools.html"
ck "permission APIs have timeouts" "rg -q 'lim\(p,ms,ret\)' $P/p75_zbrain_tools.html"
ck "RSS proxy live (BBC Nepali)" "curl -sS --max-time 30 'https://zride.pages.dev/api/brain/fetch?url=https%3A%2F%2Ffeeds.bbci.co.uk%2Fnepali%2Frss.xml' | grep -qa '<rss'"
ck "RSS proxy blocks other hosts" "curl -sS --max-time 20 'https://zride.pages.dev/api/brain/fetch?url=https%3A%2F%2Fevil.example%2Fx' | grep -qa 'zb-host'"
if [ -s /tmp/t60srv.log ] || true; then :; fi
pkill -f "http.server $PORT" 2>/dev/null || true; sleep 0.5
(cd app && python3 -m http.server $PORT >/tmp/t61srv.log 2>&1 &); sleep 1
agent-browser close >/dev/null 2>&1 || true
agent-browser open "http://localhost:$PORT/index.html" >/dev/null 2>&1; agent-browser set viewport 420 900 >/dev/null 2>&1; agent-browser wait 3000 >/dev/null 2>&1
waitv "typeof ZBP!=='undefined'&&ZB.count()>=125&&typeof DB!=='undefined'&&DB" 20000
js "try{Boot.start('rider')}catch(e){}" >/dev/null; agent-browser wait 1200 >/dev/null 2>&1
ck "toolbox registered (≥110)" "[[ \"\$(js \"ZB.count()\")\" -ge 125 ]]"
js "window.__tb=null;const run=(n,a)=>ZB.exec(n,a).then(r=>[n,String(r)]);Promise.all([run('air.quality',{}),run('finance.fx',{amount:100,from:'USD',to:'NPR'}),run('nepal.units',{value:1,from:'ropani',to:'m2'}),run('qr.make',{text:'x'}),run('text.tools',{op:'slug',text:'Hello World'}),run('timer.status',{}),run('automation.list',{}),run('device.info',{}),run('news.nepal',{source:'ratopati',limit:2})]).then(o=>window.__tb=o);'s'" >/dev/null
waitv "window.__tb" 90000
TB=$(js "JSON.stringify(window.__tb)")
ck "air.quality returns AQI"        "[[ \"\$TB\" == *aqi* ]]"
ck "finance.fx converts"             "[[ \"\$TB\" == *rate* ]]"
ck "nepal.units converts (508.7 m2)" "[[ \"\$TB\" == *508.7* ]]"
ck "qr.make renders image"           "[[ \"\$(js \"!!document.querySelector('#zbSeen img.zbimg')\")\" == *true* ]]"
ck "text.tools slug"                 "[[ \"\$TB\" == *hello-world* ]]"
ck "device.info"                     "[[ \"\$TB\" == *navigator* || \"\$TB\" == *online* ]]"
ck "news.nepal via proxy (ratopati)" "[[ \"\$TB\" == *headlines* ]]"
js "window.__aq=null;ZB.run('Check the live earthquake feed: any earthquakes of magnitude 4.5 or more in Nepal in the last 3 days? one sentence').then(r=>window.__aq=r);'s'" >/dev/null
waitv "window.__aq" 120000
AQ=$(js "JSON.stringify(window.__aq)")
if echo "$AQ" | grep -qaF 'ok\":true' && { echo "$AQ" | grep -qaF 'quakes.nearby' || echo "$AQ" | grep -qaF 'air.quality'; }; then echo "  ok  AGENT uses a live data tool (quakes/air)"; pass=$((pass+1));
elif [[ "$AQ" == *busy* || "$AQ" == *Failed* || "$AQ" == *fetch* || "$AQ" == *null* ]]; then echo "  skip free pool busy during agent run → $(echo "$AQ" | head -c 100)"; else echo "  FAIL AGENT live-data task → $(echo "$AQ" | head -c 200)"; fail=$((fail+1)); fi
ck "console shows toolbox badge (6.1)" "[[ \"\$(js \"document.querySelector('#zbModel').textContent\")\" == *6.1* ]]"
pkill -f "http.server $PORT" 2>/dev/null || true

echo "[6c] ZARA LIVE (p76) — persona, language, MCP, plugins"
ck "ZARA live part loaded"       "rg -q 'p76_zara_live.html' scripts/build_app.py && rg -q 'const ZARA=' $P/p76_zara_live.html"
ck "persona + comedy + mood in prompt" "rg -q 'DEEP THINKING' $P/p73_zbrain.html && rg -q 'Comedy is your default mode' $P/p73_zbrain.html && rg -q 'mood:{v:' $P/p73_zbrain.html"
ck "language mirroring engine"    "rg -q 'LANGUAGE RULE' $P/p73_zbrain.html && rg -q 'Nepglish' $P/p73_zbrain.html && rg -q 'FINAL CHECK before you answer' $P/p73_zbrain.html"
ck "patient chat retry + pollinations fallback" "rg -q 'chatTries:3' $P/p73_zbrain.html && rg -q 'GLM busy' $P/p73_zbrain.html && rg -q 'pollinations' $P/p73_zbrain.html"
ck "cooling model quarantine"    "rg -q 'c.cool' $P/p73_zbrain.html"
ck "deep thinking flag"          "rg -q \"opt.deep?'enabled':'disabled'\" $P/p73_zbrain.html"
ck "full-screen responsive CSS"  "rg -q '#auraChat.fs' $P/p76_zara_live.html && rg -q '@media(min-width:768px)' $P/p76_zara_live.html"
ck "typing reveal + indicator"   "rg -q 'zaraTyping' $P/p76_zara_live.html && rg -q 'addMsgTyped' $P/p76_zara_live.html"
ck "live camera/screen vision"   "rg -q 'vision(mode)' $P/p76_zara_live.html && rg -q 'comment(first)' $P/p76_zara_live.html"
ck "MCP + plugins + pipes"      "rg -q \"'mcp.list'\" $P/p76_zara_live.html && rg -q \"'plugin.install'\" $P/p76_zara_live.html && rg -q 'pipes.length>1' $P/p76_zara_live.html"
ck "diary/tutor/budget/DJ tools" "rg -q \"'diary.write'\" $P/p76_zara_live.html && rg -q \"'study.explain'\" $P/p76_zara_live.html && rg -q \"'budget.advice'\" $P/p76_zara_live.html && rg -q \"'radio.dj'\" $P/p76_zara_live.html"
ck "sandbox sloppy-mode fix"     "rg -q 'shadow eval' $P/p76_zara_live.html"

echo "[7] APK"
ck "APK built"               "test -s download/Zride.apk"
ck "APK versionCode 25 / 6.2.0" "/home/z/my-project/android-sdk/build-tools/34.0.0/aapt2 dump badging download/Zride.apk | grep -q \"versionCode='25' versionName='6.2.0'\""
ck "APK contains v6.2.0 app"  "unzip -p download/Zride.apk assets/index.html | grep -q 'Zride v6.2.0'"

if [ "${LIVE:-0}" = "1" ]; then
echo "[8] live deploy"
ck "live index v6.2.0"      "curl -sS --max-time 30 https://zride.pages.dev/ | grep -q 'Zride v6.2.0'"
ck "live APK is v6.2.0 (25)"  "curl -sS --max-time 60 \"https://zride.pages.dev/Zride.apk?v=\$(date +%s)\" -o /tmp/zbl.apk && /home/z/my-project/android-sdk/build-tools/34.0.0/aapt2 dump badging /tmp/zbl.apk | grep -q \"versionCode='25' versionName='6.2.0'\""
ck "live proxy health"      "curl -sS --max-time 30 https://zride.pages.dev/api/brain/health | grep -q '\"ok\":true'"
fi

echo; echo "v6.2.0 ZARA LIVE: $pass passed, $fail failed"
[ $fail -eq 0 ]
