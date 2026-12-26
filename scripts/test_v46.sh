#!/bin/bash
# Zride v4.6.0 test suite — Account Galaxy (8 account types, scoped dashboards, master,
# SageX first-run tour, welcome carousel) + Infinity Lab (branches, radar, scenario lab,
# capsules, experiments, constellation).
# NOTE: checks are batched into few evals — rapid-fire evals race the renderer in
# agent-browser and silently return {} (pattern from test_v44.sh).
B="agent-browser"
J='String.fromCharCode(10)'

cd "$(dirname "$0")/../app"
$B close >/dev/null 2>&1; sleep 1
python3 -m http.server 8852 >/tmp/http8852.log 2>&1 &
SRV=$!
sleep 1
$B set viewport 390 844 >/dev/null 2>&1
$B open "http://localhost:8852/index.html?v=46-$RANDOM" >/dev/null 2>&1
sleep 6
$B errors --clear >/dev/null 2>&1

$B eval "localStorage.clear();location.reload();'fresh'" >/dev/null 2>&1; sleep 7

echo "== 1. welcome carousel"
$B eval "(()=>{const N=$J;const s0=document.getElementById('authStep0');const slides=document.querySelectorAll('#scr-auth .wslide').length;const vis=s0&&s0.offsetParent!==null;document.getElementById('wNext').click();const s2on=[...document.querySelectorAll('.wslide')][1].classList.contains('on');document.getElementById('wSkip').click();const f=document.getElementById('authPhone');const r=f.getBoundingClientRect();return 'carousel: '+vis+' | slides: '+slides+' | next→slide2: '+s2on+N+'skip→phone visible: '+(f.offsetParent!==null&&r.width>150&&r.top>0&&r.bottom<844)})()" 2>&1 | head -4
sleep 1

echo "== 2. OTP demo hint + verify → galaxy"
$B eval "(()=>{document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click();const hint=document.getElementById('authStep2').querySelector('.foot-note').textContent;document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click();return 'hint: '+hint.slice(0,44)+' | step3: '+(document.getElementById('authStep3').offsetParent!==null)})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{const c=[...document.querySelectorAll('#authRoles .gcard')].map(x=>x.querySelector('h4').textContent);return 'cards '+c.length+': '+c.join(', ')})()" 2>&1 | head -3
sleep 1

echo "== 3. galaxy detail panel (master)"
$B eval "(()=>{document.querySelector('[data-info=master]').click();const d=document.getElementById('galaxyDetail');return 'detail: '+(d.offsetParent!==null)+' | feats: '+d.querySelectorAll('li').length+' | btn: '+(document.getElementById('gdGo')?document.getElementById('gdGo').textContent:'-')})()" 2>&1 | head -3
sleep 1

echo "== 4. customer pick → SageX first-run tour"
$B eval "(()=>{UI.closeDialog();document.querySelectorAll('#authRoles .gcard')[0].click();return 'picked: '+DB.role})()" 2>&1 | head -3
sleep 5
$B eval "(()=>{const N=$J;const t=document.getElementById('sxTour');return 'sagex open: '+document.getElementById('sxWrap').classList.contains('on')+N+'tour: '+(t?'SHOWN — '+t.querySelector('h3').textContent:'MISSING')})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{document.getElementById('sxTgo').click();const p=document.getElementById('sxHomePill');return 'explore → pill: '+(p&&p.classList.contains('on'))})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{document.getElementById('sxHomePill').click();const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);const ok={rides:t.includes('rides'),food:t.includes('food'),sagex:t.includes('sagex'),infinity:t.includes('infinity'),noJobs:!t.includes('jobs'),noMarket:!t.includes('market'),noBazaar:!t.includes('bazaar'),noAI:!t.includes('aistudio'),noEmergency:!t.includes('emergency')};return 'sagex closed: '+!document.getElementById('sxWrap').classList.contains('on')+$J+'customer tiles: '+t.length+' (hub first: '+(t[0]==='hub')+')'+$J+'scope ok: '+JSON.stringify(ok)})()" 2>&1 | head -4
sleep 1

echo "== 5. master: everything + crown"
$B eval "(()=>{Boot.switchRole('master');return 'role: '+DB.role})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{const N=$J;const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'tiles: '+t.length+N+'all there: jobs='+t.includes('jobs')+' aistudio='+t.includes('aistudio')+' emergency='+t.includes('emergency')+' infinity='+t.includes('infinity')+' arcade='+t.includes('arcade')+N+'crown chip: '+(document.getElementById('masterChip')?document.getElementById('masterChip').classList.contains('on'):'none')})()" 2>&1 | head -4
sleep 1

echo "== 6. scoped roles"
$B eval "(()=>{UI.closeDialog();Boot.switchRole('entertainment');return 'ent'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{UI.closeDialog();const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'ENT '+t.length+': arcade='+t.includes('arcade')+' fun='+t.includes('fun')+' date='+t.includes('date')+' social='+t.includes('social')+' | noJobs='+!t.includes('jobs')+' noFood='+!t.includes('food')})()" 2>&1 | head -3
$B eval "(()=>{Boot.switchRole('ai');return 'ai'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{UI.closeDialog();const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'AI '+t.length+': aistudio='+t.includes('aistudio')+' aura='+t.includes('aura')+' vault='+t.includes('vault')+' | noArcade='+!t.includes('arcade')})()" 2>&1 | head -3
$B eval "(()=>{Boot.switchRole('driver');return 'drv'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'DRIVER '+t.length+': rides='+t.includes('rides')+' | noJobs='+!t.includes('jobs')+' noArcade='+!t.includes('arcade')})()" 2>&1 | head -3
$B eval "(()=>{Boot.switchRole('worker');return 'wrk'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'WORKER '+t.length+': jobs='+t.includes('jobs')+' academy='+t.includes('academy')+' infinity='+t.includes('infinity')})()" 2>&1 | head -3
$B eval "(()=>{Boot.switchRole('responder');return 'rsp'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'RESPONDER '+t.length+': emergency='+t.includes('emergency')+' health='+t.includes('health')})()" 2>&1 | head -3
$B eval "(()=>{Boot.switchRole('rider');return 'back to customer'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{UI.closeDialog();const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'CUSTOMER again '+t.length+': emergency hidden='+!t.includes('emergency')})()" 2>&1 | head -3

echo "== 7. Infinity Lab — branches"
$B eval "(()=>{INF.open();const s=document.getElementById('scr-infinity');return 'open: '+s.classList.contains('show')+' | tabs: '+document.querySelectorAll('#infTabs button').length})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{INF.branchForm();document.getElementById('brTitle').value='Repair or replace laptop?';document.getElementById('brA').value='Repair it';document.getElementById('brAc').value='18000';document.getElementById('brAb').value='4';document.getElementById('brB').value='Buy used';document.getElementById('brBc').value='55000';document.getElementById('brBb').value='5';document.getElementById('brGo').click();const w=document.querySelector('#infBody .infwin');return 'branch saved: '+DB.infinity.branches.length+' | winner: '+(w?w.textContent.slice(9,50):'NONE')})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{document.querySelector('#infBody [data-plan]').click();const w=SH.data().ws[0];return 'plan→workspace: '+(w?w.name+' • '+w.items.length+' items':'NONE')})()" 2>&1 | head -3
sleep 1

echo "== 8. radar"
$B eval "(()=>{INF.tab='radar';INF.render();const n=document.querySelectorAll('#infBody .radarCard').length;const f=document.querySelector('#infBody .radarCard h5');return 'radar cards: '+n+' | first: '+(f?f.textContent.slice(0,40):'empty ok')})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{const b=document.querySelector('#infBody [data-roff]');if(b)b.click();const n2=document.querySelectorAll('#infBody .radarCard').length;return 'after dismiss: '+n2+' | dismissed total: '+INF.data().radarOff.length})()" 2>&1 | head -3
sleep 1

echo "== 9. scenario lab"
$B eval "(()=>{INF.tab='lab';INF.render();document.getElementById('sl_price').value=30000;document.getElementById('sl_price').oninput();const rows=[...document.querySelectorAll('#infBody .infrow b')].map(x=>x.textContent);return 'live margin: '+rows[0]+' | monthly: '+rows[1]})()" 2>&1 | head -3
sleep 1
$B eval "(()=>{document.getElementById('labSave').click();document.getElementById('scName').value='Momo test';document.getElementById('scGo').click();return 'scenarios: '+DB.infinity.scenarios.length})()" 2>&1 | head -3
sleep 1

echo "== 10. capsules"
$B eval "(()=>{INF.tab='capsule';INF.render();document.getElementById('capNew').click();document.getElementById('capGoal').value='Laptop resale business';document.getElementById('capBudget').value='100000';document.getElementById('capGo').click();const c=DB.infinity.capsules[0];return 'capsule: '+c.goal+' | budget '+c.budget})()" 2>&1 | head -3
sleep 1
# proactive reload — mirrors a real app restart; Infinity Lab data must survive (localStorage)
$B eval "location.reload();'restart'" >/dev/null 2>&1; sleep 7

echo "== 11. experiment notebook (after restart — data persisted)"
$B eval "(()=>{if(typeof INF==='undefined')return 'APP NOT LOADED';INF.open('note');document.getElementById('expNew').click();document.getElementById('expHyp').value='Evening posts get more calls';document.getElementById('expCh').value='post at 7pm';document.getElementById('expMe').value='calls/listing';document.getElementById('expGo').click();document.querySelector('#infBody [data-expres]').click();document.getElementById('expRes').value='12 vs 4 calls';document.querySelector('[data-v=worked]').click();return 'capsules persisted: '+DB.infinity.capsules.length+' | verdict: '+DB.infinity.experiments[0].verdict})()" 2>&1 | head -3
sleep 1

echo "== 12. constellation"
$B eval "(()=>{INF.tab='web';INF.render();const n=document.querySelectorAll('#infBody .infnode').length;document.querySelector('#infBody .infnode').dispatchEvent(new MouseEvent('click',{bubbles:true}));const sel=INF.data()._sel;document.querySelectorAll('#infBody .infnode')[1].dispatchEvent(new MouseEvent('click',{bubbles:true}));return 'nodes: '+n+' | link made: '+INF.data().links.length+' (sel was '+sel+')'})()" 2>&1 | head -3
sleep 1

echo "== 13. wiring: BRAIN verbs, drawer, escape"
$B eval "(()=>{const ids=BRAIN.intents().slice(0,2).map(x=>x.id);return 'brain intents: '+ids.join(',')})()" 2>&1 | head -3
$B eval "(()=>{UI.drawer(true);const r=document.querySelector('[data-nav=infrow]');UI.drawer(false);return 'drawer row: '+!!r})()" 2>&1 | head -3
$B eval "(()=>{INF.open();document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}));return 'esc closes lab: '+!document.getElementById('scr-infinity').classList.contains('show')})()" 2>&1 | head -3
sleep 1

echo "== 14. version strings"
$B eval "(()=>{const m=document.querySelector('meta[name=version]');const items=(typeof DRAWER!=='undefined')?DRAWER.items():[];const about=items.find(x=>x.t==='About Zride');return 'about: '+(about?about.s:'-')})()" 2>&1 | head -3

echo "== 15. errors"
$B errors 2>&1 | head -5

kill $SRV 2>/dev/null
echo "SUITE DONE"
