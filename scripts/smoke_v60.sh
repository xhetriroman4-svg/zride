#!/usr/bin/env bash
# Z-Brain v6.0 smoke test: real browser + real GLM API (free models)
cd "$(dirname "$0")/.."
python3 scripts/build_app.py >/dev/null || exit 1
pkill -f "http.server 8863" 2>/dev/null; sleep 0.5
cd app && (python3 -m http.server 8863 >/tmp/t60srv.log 2>&1 &) && cd .. && sleep 1
agent-browser open "http://localhost:8863/index.html" >/dev/null 2>&1
agent-browser set viewport 420 900 >/dev/null 2>&1
agent-browser wait 2500 >/dev/null 2>&1
agent-browser wait --fn "typeof ZB!=='undefined'&&ZB.count()>40" --timeout 20000 >/dev/null 2>&1 || echo "!! ZB not ready"
agent-browser wait --fn "typeof DB!=='undefined'&&DB&&typeof Boot!=='undefined'" --timeout 15000 >/dev/null 2>&1 || echo "!! DB not ready"
agent-browser eval "try{Boot.start('rider')}catch(e){'enter failed: '+e}" 2>&1 | tail -1
agent-browser wait 1500 >/dev/null 2>&1
echo "--- static ---"
agent-browser eval "JSON.stringify({tools:ZB.count(),models:ZB.cfg.models,screen:ZB.cur(),snap:ZB.snapshot().screen,eyes:ZB.eyes.dom(200).title,bal:ZB.bal()})" 2>&1 | tail -1
echo "--- direct tool: app.navigate wallet ---"
agent-browser eval "ZB.exec('app.navigate',{target:'wallet'})" 2>&1 | tail -1
agent-browser eval "document.querySelector('.screen.show')&&document.querySelector('.screen.show').id" 2>&1 | tail -1
echo "--- terminal: nav food ---"
agent-browser eval "ZB.term.exec('nav food')" 2>&1 | tail -1
agent-browser eval "document.querySelector('.screen.show')&&document.querySelector('.screen.show').id" 2>&1 | tail -1
echo "--- agent run (REAL API): open wallet + balance ---"
agent-browser eval "window.__r=null;ZB.run('Open my wallet and tell me my balance').then(r=>window.__r=r).catch(e=>window.__r={err:String(e)});'started'" 2>&1 | tail -1
agent-browser wait --fn "window.__r" --timeout 90000 >/dev/null 2>&1 || echo "!! timeout"
agent-browser eval "JSON.stringify(window.__r)" 2>&1 | tail -1
agent-browser eval "document.querySelector('.screen.show')&&document.querySelector('.screen.show').id" 2>&1 | tail -1
echo "--- agent run 2 (REAL API): multi-step ride to Thamel ---"
agent-browser eval "window.__r2=null;ZB.run('Plan me a ride to Thamel and tell me the fare (do not book)').then(r=>window.__r2=r).catch(e=>window.__r2={err:String(e)});'started'" 2>&1 | tail -1
agent-browser wait --fn "window.__r2" --timeout 90000 >/dev/null 2>&1 || echo "!! timeout"
agent-browser eval "JSON.stringify(window.__r2)" 2>&1 | tail -1
echo "--- agent run 3 (REAL API): order 2 plates of momo ---"
agent-browser eval "window.__r4=null;ZB.run('Order 2 plates of momo for me').then(r=>window.__r4=r);'started'" 2>&1 | tail -1
agent-browser wait --fn "window.__r4" --timeout 90000 >/dev/null 2>&1 || echo "!! timeout"
agent-browser eval "JSON.stringify(window.__r4)" 2>&1 | tail -1
agent-browser eval "JSON.stringify(ZB.tools['cart.view'].f({}))" 2>&1 | tail -1
echo "--- console UI + SageX APK button ---"
agent-browser eval "ZB.ui.open();document.querySelector('.screen.show').id" 2>&1 | tail -1
agent-browser eval "ZB.tools['app.navigate'].f({target:'sagex'});'ok'" 2>&1 | tail -1
agent-browser wait 800 >/dev/null 2>&1
agent-browser eval "JSON.stringify({apkHero:!!document.querySelector('#sxApkHero'),apkCard:!!document.querySelector('#sxApkCard'),href:(document.querySelector('#sxApkHero')||{}).getAttribute&&document.querySelector('#sxApkHero').getAttribute('href')})" 2>&1 | tail -1
echo "--- fallback: all endpoints broken → local brain ---"
agent-browser eval "window.__r3=null;ZB.cfg.endpoints=['https://invalid.example/x'];ZB.chat('open wallet').then(r=>window.__r3=r);'started'" 2>&1 | tail -1
agent-browser wait --fn "window.__r3" --timeout 30000 >/dev/null 2>&1 || echo "!! timeout"
agent-browser eval "JSON.stringify(window.__r3)" 2>&1 | tail -1
agent-browser reload >/dev/null 2>&1; agent-browser wait 2500 >/dev/null 2>&1
echo "--- console errors (fresh session) ---"
agent-browser console 2>&1 | grep -i "error\|✗" | head -8; echo "(end of errors)"
pkill -f "http.server 8863" 2>/dev/null || true
