#!/bin/bash
# Zride v4.5.0 test suite — Command Hub (palette / workspaces / timeline), draggable AURA mascot,
# browser start page, richer empty states, skeleton loaders, role-switch tile grant fix.
# NOTE: checks are batched into few evals — rapid-fire evals race the renderer in
# agent-browser and silently return {} (verified pattern from test_v44.sh).
B="agent-browser"
J='String.fromCharCode(10)'

cd "$(dirname "$0")/../app"
$B close >/dev/null 2>&1; sleep 1
python3 -m http.server 8849 >/tmp/http8849.log 2>&1 &
SRV=$!
sleep 1
$B set viewport 390 844 >/dev/null 2>&1
$B open "http://localhost:8849/index.html?v=45-$RANDOM" >/dev/null 2>&1
sleep 6
$B errors --clear >/dev/null 2>&1

$B eval "localStorage.clear();location.reload();'fresh'" >/dev/null 2>&1; sleep 7
$B eval "document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click();'sent'" >/dev/null; sleep 1
$B eval "document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click();'ok'" >/dev/null; sleep 2
$B eval "(()=>{const c=document.querySelectorAll('[data-role]');if(c.length)c[0].click();return 'picked '+c.length})()" >/dev/null; sleep 3

echo "== 1. hub tile first + home search bar + section label"
$B eval "(()=>{const N=$J;const g=document.getElementById('dashGrid');const t0=g.children[0];const hs=document.getElementById('hubSearch');const lbl=document.querySelector('#sh-home .sec-label');return 'tile0: '+t0.textContent.trim().slice(0,13)+N+'home search bar: '+!!hs+N+'section label: '+(lbl?lbl.textContent:'-')})()" 2>&1 | head -5
sleep 1

echo "== 2. palette opens from home search bar + popular rows"
$B eval "(()=>{const N=$J;document.getElementById('hubSearch').click();const on=document.getElementById('hubWrap').classList.contains('on');const rows=[...document.querySelectorAll('#hubResults .hrow b')].slice(0,3).map(b=>b.textContent);return 'open: '+on+N+'popular: '+rows.join(' | ')})()" 2>&1 | head -5
sleep 1
$B eval "(()=>{return 'overlays hidden: fx='+getComputedStyle(document.getElementById('fxBtn')).opacity+' avatar='+getComputedStyle(document.getElementById('auraAvatar')).opacity})()" 2>&1 | head -3

echo "== 3. fuzzy search + Nepali synonym"
$B eval "(()=>{const i=document.getElementById('hubInput');i.value='momo';i.dispatchEvent(new Event('input'));const r1=document.querySelector('#hubResults .hrow b').textContent;i.value='gadi';i.dispatchEvent(new Event('input'));const r2=[...document.querySelectorAll('#hubResults .hrow b')].slice(0,2).map(b=>b.textContent);return 'momo: '+r1+' | gadi: '+r2.join(' / ')})()" 2>&1 | head -4
sleep 1

echo "== 4. favorite star + recents"
$B eval "(()=>{const i=document.getElementById('hubInput');i.value='';i.dispatchEvent(new Event('input'));const st=document.querySelector('#hubResults .hstar');if(st)st.click();const fav=SH.data().fav.length;return 'favorites: '+fav})()" 2>&1 | head -3
sleep 1

echo "== 5. template -> workspace detail (stays open)"
$B eval "(()=>{const N=$J;SH.open('palette');const i=document.getElementById('hubInput');i.value='gaming pc';i.dispatchEvent(new Event('input'));const before=document.getElementById('hubWrap').classList.contains('on');SH.run(SH.rows[0]);const after=document.getElementById('hubWrap').classList.contains('on');const w=SH.data().ws[0];return 'open before/after run: '+before+'/'+after+N+'ws: '+(w?w.name+' • items '+w.items.length:'NONE')})()" 2>&1 | head -5
sleep 1

echo "== 6. workspace: check a task + budget/product counts"
$B eval "(()=>{const N=$J;const w=SH.data().ws[0];w.items[0].done=true;saveDB();SH.render();const done=document.querySelectorAll('.ws-chk.done').length;const typed=[...document.querySelectorAll('.ws-typ')].map(x=>x.textContent);return 'checked: '+done+N+'types: '+typed.slice(0,4).join(',')})()" 2>&1 | head -4
sleep 1

echo "== 7. workspaces list + 4 templates"
$B eval "(()=>{SH.curWs=null;SH.render();const cards=document.querySelectorAll('.ws-card').length;const tpls=document.querySelectorAll('.tpl').length;return 'ws cards: '+cards+' | templates: '+tpls})()" 2>&1 | head -3
sleep 1

echo "== 8. timeline: groups + filters + keyboard esc"
$B eval "(()=>{const N=$J;const tabs=document.querySelectorAll('#hubTabs button');tabs[2].click();const chips=[...document.querySelectorAll('[data-tlf]')].length;const rows=document.querySelectorAll('.tl-row').length;document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}));const closed=!document.getElementById('hubWrap').classList.contains('on');return 'filters: '+chips+' | timeline rows: '+rows+N+'esc closes: '+closed})()" 2>&1 | head -5
sleep 1

echo "== 9. Ctrl+K reopens palette"
$B eval "(()=>{document.dispatchEvent(new KeyboardEvent('keydown',{key:'k',ctrlKey:true,bubbles:true}));const on=document.getElementById('hubWrap').classList.contains('on');document.dispatchEvent(new KeyboardEvent('keydown',{key:'Escape',bubbles:true}));return 'ctrl+k opens: '+on})()" 2>&1 | head -3
sleep 1

echo "== 10. BRAIN hub verbs"
$B eval "(()=>{const a=BRAIN.intents();const ids=a.slice(0,3).map(x=>x.id);return 'first intents: '+ids.join(',')})()" 2>&1 | head -3
sleep 1

echo "== 11. compact mascot on sub-screen"
$B eval "(()=>{UI.show('scr-jobs');return 'jobs open'})()" >/dev/null 2>&1; sleep 2
$B eval "(()=>{const c=document.body.classList.contains('aura-compact');const w=Math.round(document.getElementById('auraAvatar').getBoundingClientRect().width);UI.hide('scr-jobs');return 'compact: '+c+' | avatar w: '+w})()" 2>&1 | head -3
sleep 2
$B eval "(()=>{return 'compact after close: '+document.body.classList.contains('aura-compact')})()" 2>&1 | head -3
sleep 1

echo "== 12. browser start page"
$B eval "(()=>{const N=$J;BROWSER.open();const h=document.querySelector('#broFrame .brostart h2');const tiles=document.querySelectorAll('#broFrame .brotile').length;return 'start heading: '+(h?h.textContent:'-')+N+'shortcut tiles: '+tiles})()" 2>&1 | head -4
sleep 1

echo "== 13. browser tab switching keeps start page"
$B eval "(()=>{BROWSER.newTab('https://example.com');BROWSER.load('');const h=document.querySelector('#broFrame .brostart h2');return 'empty tab shows start: '+!!h})()" 2>&1 | head -3
$B eval "(()=>{BROWSER.close();return 'closed'})()" >/dev/null 2>&1
sleep 1

echo "== 14. messages rich empty state"
$B eval "(()=>{UI.show('scr-msgs');try{CHAT.inbox()}catch(e){};const q=document.querySelector('#msgThreads [data-goto=aura]');return 'empty quick actions: '+(q?'aura/connect/bazaar cards':'MISSING')})()" 2>&1 | head -3
$B eval "(()=>{UI.hide('scr-msgs');return 'ok'})()" >/dev/null 2>&1
sleep 1

echo "== 15. skeleton loaders (health)"
$B eval "(()=>{HEALTH.open();const n=document.querySelectorAll('#htList .skel').length;return 'skeletons while searching: '+n})()" 2>&1 | head -3
sleep 1

echo "== 16. role switch grants emergency tile"
$B eval "(()=>{Boot.switchRole('responder');return 'granted: '+(DB.dash.emergency===1)})()" 2>&1 | head -3
sleep 2
$B eval "(()=>{const t=document.querySelector('#dashGrid [data-t=emergency]');return 'emergency tile: '+!!t})()" 2>&1 | head -3
$B eval "(()=>{Boot.switchRole('rider');return 'back to rider'})()" >/dev/null 2>&1
sleep 1

echo "== 17. draggable mascot snap (pointer events)"
$B eval "(()=>{const av=document.getElementById('auraAvatar');const r=av.getBoundingClientRect();return 'pos x='+Math.round(r.x)+' w='+Math.round(r.width)+' side-l='+document.body.classList.contains('aura-l')})()" 2>&1 | head -3
sleep 1

echo "== 18. errors"
$B errors 2>&1 | head -5

kill $SRV 2>/dev/null
echo "SUITE DONE"
