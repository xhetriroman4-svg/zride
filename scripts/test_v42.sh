#!/bin/bash
# Zride v4.2.0 headless test suite (single agent-browser session) — AURA, FX, Arcade, Apps, Discover
B="agent-browser"
R(){ echo "== $1"; $B eval "$2" 2>&1 | head -3; }

cd "$(dirname "$0")/../app"
python3 -m http.server 8849 >/tmp/http8849.log 2>&1 &
SRV=$!
sleep 1

$B open "http://localhost:8849/index.html?v=v42"
sleep 6
$B errors --clear >/dev/null 2>&1

# --- login (fresh) ---
$B eval "localStorage.clear();location.reload();'fresh'" >/dev/null 2>&1; sleep 7
$B eval "(()=>{document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click();return 'sent'})()" >/dev/null; sleep 1
$B eval "(()=>{document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click();return 'ok'})()" >/dev/null; sleep 2
$B eval "(()=>{const c=document.querySelectorAll('[data-role]');if(c.length)c[0].click();return 'picked'})()" >/dev/null; sleep 2

R "1. boot + new tiles"    "(()=>{const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'tiles '+t.length+' | aura:'+t.includes('aura')+' discover:'+t.includes('discover')+' arcade:'+t.includes('arcade')+' apps:'+t.includes('apps')})()"
R "2. AURA avatar up"      "(()=>{return 'avatar on: '+document.getElementById('auraAvatar').classList.contains('on')})()"
R "3. AURA chat open"      "(()=>{AURA.toggle();return 'chat: '+document.getElementById('auraChat').classList.contains('on')})()"
R "4. AURA settings"       "(()=>{AURA.settings();return 'settings: '+document.getElementById('auraSetWrap').classList.contains('on')+' | key field: '+(!!document.getElementById('auraKeyIn')&&!!document.getElementById('auraModelIn'))})()"
R "5. AURA key save"       "(()=>{document.getElementById('auraKeyIn').value='TESTKEY123';document.getElementById('auraKeySave').click();return 'cfg key set: '+(AURA.cfg().key==='TESTKEY123')})()"
R "6. AURA settings close" "(()=>{document.getElementById('auraSetBack').click();return 'closed: '+(!document.getElementById('auraSetWrap').classList.contains('on'))})()"
R "7. AURA offline brain"  "(()=>{AURA.cfg().key='';AURA.addMsg('me','open date');const t=AURA.askLocal('open date');return 'msgs: '+AURA.msgs.filter(m=>m.r==='ai').length+' | date open: '+document.getElementById('scr-date').classList.contains('show')})()"
R "8. AURA cmd theme"      "(()=>{const d1=document.body.classList.contains('dark');AURA.cmd({do:'theme'});return 'dark toggled: '+(document.body.classList.contains('dark')!==d1)})()"
R "9. AURA cmd wallet"     "(()=>{const w=DB.wallet;const r=AURA.cmd({do:'wallet',amount:250});return 'topup +250: '+(DB.wallet===w+250)+' ('+r+')'})()"
R "10. AURA cmd fx"        "(()=>{AURA.cmd({do:'fx',mode:'snow'});return 'fx now: '+FX.mode_})()"
R "11. AURA tracking"      "(()=>{return 'log entries: '+AURA.log.length+' | knows screen: '+(AURA.screen().length>0)})()"
R "12. FX modes"           "(()=>{FX.mode('fire');const f=FX.mode_;FX.mode('lightning');const l=FX.mode_;FX.mode('magic');const m=FX.parts.length;FX.mode('off');const o=!FX.raf;return 'fire:'+f+' lightning:'+l+' magic parts:'+m+' off ok:'+o})()"
R "13. FX burst"           "(()=>{FX.mode('magic');FX.burst(50,50);const n=FX.parts.length;FX.mode('off');return 'burst parts: '+n})()"
R "14. Arcade open"        "(()=>{ARCADE.open();return 'arc: '+document.getElementById('arcWrap').classList.contains('on')+' | games: '+ARCADE.games.length})()"
R "15. Whack-a-Momo"       "(()=>{ARCADE.g='momo';ARCADE.render();return 'grid: '+document.querySelectorAll('#momoGrid .arc-cell').length})()"
R "16. Mines board"        "(()=>{ARCADE.g='mines';ARCADE.render();return 'cells: '+document.querySelectorAll('#minesGrid .arc-cell').length})()"
R "17. Word game"          "(()=>{ARCADE.g='word';ARCADE.render();return 'letters: '+document.querySelectorAll('#wKeys button').length+' | word shown: '+(document.getElementById('wOut').textContent.includes('_'))})()"
R "18. Runner canvas"      "(()=>{ARCADE.g='run';ARCADE.render();return 'canvas: '+(document.getElementById('runCv').width===360)})()"
R "19. Arcade close+apps"  "(()=>{ARCADE.close();APPS.open('notes');return 'apps: '+document.getElementById('appsWrap').classList.contains('on')})()"
R "20. Notes add"          "(()=>{DB.notes=[];DB.notes.unshift({t:'test note',c:'hello v42',at:Date.now()});saveDB();APPS.render();return 'cards: '+document.querySelectorAll('#appsBody .note-card').length})()"
R "21. Calculator"         "(()=>{APPS.tab='calc';APPS.render();const q=APPS.calcEval('12×3');const g=APPS.calcEval('alert(1)');return '12*3='+q+' | guard(blocked): '+(g===undefined)})()"
R "22. Pomodoro render"    "(()=>{APPS.tab='pomo';APPS.render();return 'ring: '+(document.getElementById('pomoT').textContent==='25:00')})()"
R "23. Converter"          "(()=>{APPS.tab='conv';APPS.render();document.getElementById('cvIn').value=2;document.getElementById('cvIn').oninput();return '2km in m: '+document.getElementById('cvOut').value})()"
R "24. Torch"              "(()=>{APPS.torch(true);const on=document.getElementById('torchScreen').classList.contains('on');APPS.torch(false);return 'torch toggled: '+on})()"
R "25. Discover open"      "(()=>{APPS.close();DISCOVER.open();return 'ds: '+document.getElementById('dsWrap').classList.contains('on')})()"
R "26. Discover sections"  "(()=>{return 'reveal targets: '+document.querySelectorAll('#dsWrap .ds-r').length+' | stats: '+document.querySelectorAll('#dsWrap [data-cnt]').length+' | strip cards: '+document.querySelectorAll('#dsStrip .ds-card').length})()"
R "27. Discover 3D phone"  "(()=>{return 'phone exists: '+!!document.getElementById('dsPhone')+' | orbs: '+document.querySelectorAll('#dsHero .ds-orb').length})()"
R "28. Discover scroll"    "(()=>{const w=document.getElementById('dsWrap');w.style.scrollBehavior='auto';w.scrollTop=900;return 'scrolled to: '+w.scrollTop})()"
R "29. Discover close"     "(()=>{DISCOVER.close();return 'closed: '+(!document.getElementById('dsWrap').classList.contains('on'))})()"
R "30. Drawer v4.2 row"    "(()=>{UI.drawer(true);const row=document.querySelectorAll('[data-nav=hub5row]').length;const fxrow=document.querySelectorAll('[data-nav=hub5fx]').length;UI.drawer(false);return 'hub5 rows: '+row+' fx row: '+fxrow})()"
R "31. Version string"     "(()=>{const items=DRAWER.items('rider');const a=items.find(i=>i.t==='About Zride');return 'about: '+a.s})()"
R "32. v4 regression"      "(()=>{AURA.cmd({do:'open',mod:'discover'});const ok=document.getElementById('dsWrap').classList.contains('on');DISCOVER.close();return 'aura opens discover: '+ok})()"
echo "== 33. errors"; $B errors 2>&1 | head -6

kill $SRV 2>/dev/null
echo "SUITE DONE"
