#!/bin/bash
# Zride v3.5.0 headless test suite (single agent-browser session)
# NOTE: single-quote evals so $$ isn't shell-expanded
B="agent-browser"
R(){ echo "== $1"; $B eval "$2" 2>&1 | head -3; }

# self-contained: serve the app and open it (previously this suite depended on
# whatever page a prior suite had left open, which made it flaky)
cd "$(dirname "$0")/../app"
$B close >/dev/null 2>&1; sleep 1
python3 -m http.server 8849 >/tmp/http8849_v35.log 2>&1 &
SRV=$!
sleep 1
$B set viewport 390 844 >/dev/null 2>&1
$B open "http://localhost:8849/index.html?v=35-$RANDOM" >/dev/null 2>&1
sleep 7
$B errors --clear >/dev/null 2>&1

R "1. boot state"        "'role '+S.role+' | tiles '+document.querySelectorAll('#dashGrid .dash-tile').length"
R "2. exit livemap"      '(()=>{LIVEMAP.exit();return "exit ok: "+document.getElementById("liveHud").style.display})()'
R "3. citylife open"      "(()=>{CITYLIFE.open();return 'citylife shown: '+document.getElementById('scr-citylife').classList.contains('show')})()"
R "4. BS date"            "(()=>{const bs=CITYLIFE.bsToday();return 'BS: '+bs.day+' '+bs.month+' '+bs.year+' ('+bs.greg+')'})()"
R "5. bills present"      "(()=>{const n=document.querySelectorAll('#clBills .billrow').length;return 'bills: '+n})()"
R "6. gas quote"         "(()=>{CITYLIFE.gasQuote();return 'gas quote: '+document.getElementById('clGasQuote').textContent.slice(0,40)})()"
R "7. connect open"      "(()=>{CONNECT.open();return 'connect: '+document.getElementById('scr-connect').classList.contains('show')})()"
R "8. connect find"      "(()=>{return 'peers: '+CONNECT_PEERS.length})()"
R "9. fun open"          "(()=>{FUN.open();return 'games: '+FUN.games.length})()"
R "10. browser open"     "(()=>{BROWSER.open('');return 'browser on: '+document.getElementById('browWrap').classList.contains('on')})()"
R "11. browser load"     "(()=>{BROWSER.load('https://en.m.wikipedia.org/wiki/Nepal');return 'tab: '+BROWSER.tabs[0].title})()"
R "12. browser close"    "(()=>{BROWSER.close();return 'closed'})()"
R "13. feed open"        "(()=>{FEED.open();return 'feed: '+document.getElementById('scr-feed').classList.contains('show')})()"
R "14. bazaar open"      "(()=>{BAZAAR.open();return 'ads: '+DB.bazaar.length})()"
R "15. bazaar publish"   "(()=>{BAZAAR.guessCat('iPhone 13 blue')+' | '+BAZAAR.guessCat('Honda Dio scooty')})()"
R "16. community open"    "(()=>{COMMUNITY.open();return 'donors: '+COMMUNITY.DONORS.length+' | feed: '+DB.cmFeed.length})()"
R "17. khata open"       "(()=>{KHATA.open();return 'parties: '+DB.khata.length})()"
R "18. khata net"        "(()=>{const p=DB.khata[0];return 'net of '+p.name+': '+KHATA.net(p)})()"
R "19. health open"      "(()=>{HEALTH.open();return 'health: '+document.getElementById('scr-health').classList.contains('show')})()"
R "20. tools qr"         "(()=>{TOOLS.open();return 'tools: '+document.getElementById('scr-tools').classList.contains('show')})()"
R "21. qr gen"           "(()=>{TOOLS.genQR('https://zride.app');return 'qr svg: '+!!document.querySelector('#qrOut svg')})()"
R "22. stay open"        "(()=>{STAY.open();return 'stay: '+document.getElementById('scr-stay').classList.contains('show')})()"
R "23. academy open"     "(()=>{ACADEMY.open();return 'qs: '+ACADEMY.QS.length+' | courses: '+ACADEMY.COURSES.length})()"
R "24. sports open"      "(()=>{SPORTS.open();return 'sports: '+document.getElementById('scr-sports').classList.contains('show')})()"
R "25. market open"      "(()=>{MARKET.open();return 'market: '+document.getElementById('scr-market').classList.contains('show')})()"
R "26. vault open"       "(()=>{VAULT.open();return 'vault: '+document.getElementById('scr-vault').classList.contains('show')})()"
R "27. gov open"         "(()=>{GOV.open();return 'gov: '+document.getElementById('scr-gov').classList.contains('show')})()"
R "28. msgs inbox"       "(()=>{CHAT.inbox();return 'threads: '+DB.threads.length})()"
R "29. mqtt connect"     "(()=>{RT.connect();return 'mqtt client created: '+(!!RT.client)+' connected: '+RT.connected})()"
R "30. ride regression"  "(()=>{Rider.enter();return 'rider home: '+document.getElementById('sh-home').classList.contains('up')})()"
echo "== 31. errors"; $B errors 2>&1 | head -8
kill $SRV 2>/dev/null
echo "SUITE DONE"
