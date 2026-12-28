#!/bin/bash
# Zride v4.7.0 test suite — Soul Engine v2 (name capture "m riman", dinner intent,
# Devanagari mix, 28 personas), version-stamped onboarding (APK bug fix), KTM Live v2
# (mood radar, 16 topics, reply dedupe), NPC voice/video/screen-share calls, Twin AI,
# Life XP, chat composer fix.
B="agent-browser"
J='String.fromCharCode(10)'

cd "$(dirname "$0")/../app"
$B close >/dev/null 2>&1; sleep 1
python3 -m http.server 8853 >/tmp/http8853.log 2>&1 &
SRV=$!
sleep 1
$B set viewport 390 844 >/dev/null 2>&1
$B open "http://localhost:8853/index.html?v=47-$RANDOM" >/dev/null 2>&1
sleep 6
$B errors --clear >/dev/null 2>&1

echo "== 1. legacy APK bug: stale onboarded flag must NOT skip onboarding"
$B eval "(()=>{const d={onboarded:true,role:'rider',name:'Old'};localStorage.setItem('zride_np_v3',JSON.stringify(d));location.reload();return 'seeded legacy'})()" >/dev/null 2>&1
sleep 7
$B eval "(()=>{const N=$J;const auth=document.getElementById('scr-auth').classList.contains('show');return 'auth shown for legacy install: '+auth+N+'splash hidden: '+document.getElementById('splash').classList.contains('hide')})()" 2>&1 | head -3

echo "== 2. phone → otp → galaxy → select master (onbVer stamped)"
$B eval "(()=>{document.getElementById('wSkip').click();document.getElementById('authPhone').value='9812345678';document.getElementById('authSend').click();document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click();return 'step3: '+(document.getElementById('authStep3').offsetParent!==null)})()" 2>&1 | head -2
sleep 1
$B eval "(()=>{const m=[...document.querySelectorAll('#authRoles .gcard')].find(c=>c.dataset.role==='master');m.click();const d=JSON.parse(localStorage.getItem('zride_np_v3'));return 'role: '+d.role+' | onbVer: '+d.onbVer+' (must be 4.7)'})()" 2>&1 | head -2
sleep 2

echo "== 3. resume boot: onboarded+onbVer → straight in, no re-onboarding"
$B eval "location.reload();'reloading'" >/dev/null 2>&1; sleep 7
$B eval "(()=>{const N=$J;const auth=document.getElementById('scr-auth').classList.contains('show');return 'auth hidden on resume: '+(!auth)+N+'tiles: '+document.querySelectorAll('#dashGrid .dash-tile').length})()" 2>&1 | head -3

echo "== 4. soul engine: name capture 'm riman from nepal'"
$B eval "(()=>{CHAT.open({id:'npc-puja',name:'Puja',pid:'puja',isNPC:true});document.getElementById('chtInput').value='hey m riman from nepal';CHAT.sendTyped();return 'sent'})()" >/dev/null 2>&1
sleep 6
$B eval "(()=>{const N=$J;const bubs=[...document.querySelectorAll('#chtLog .bub')].map(b=>b.textContent);const cap=NPCB.mem.puja&&NPCB.mem.puja.knowsName;const intro=bubs.some(b=>/Riman/.test(b)&&/Puja/.test(b));return 'name captured: '+cap+N+'intro arc (name+Puja): '+intro+N+'reply: '+bubs[bubs.length-1].slice(0,60)})()" 2>&1 | head -4

echo "== 5. dinner intent + composer width"
$B eval "(()=>{document.getElementById('chtInput').value='did u eat dinner?';CHAT.sendTyped();return 'sent'})()" >/dev/null 2>&1
sleep 5
$B eval "(()=>{const N=$J;const bubs=[...document.querySelectorAll('#chtLog .bub')].map(b=>b.textContent);const last=bubs[bubs.length-1];const food=/khayeu|khayera|khana|khaana|momo/.test(last);const inp=document.getElementById('chtInput');return 'dinner→food answer: '+food+N+'reply: '+last.slice(0,60)+N+'composer: input '+inp.offsetWidth+'px visible '+(inp.offsetParent!==null)+' | send '+document.getElementById('chtSend').offsetWidth+'px'})()" 2>&1 | head -4

echo "== 6. twin AI strip + XP"
$B eval "(()=>{const strip=document.getElementById('twinStrip');return 'twin strip visible: '+strip.classList.contains('on')+' | suggestions: '+strip.querySelectorAll('.twin').length})()" 2>&1 | head -2
$B eval "(()=>{const xp0=DB.xp||0;const have=document.getElementById('xpChip');return 'xp after 2 msgs: '+xp0+' | xp chip on home: '+(have&&have.classList.contains('on'))})()" 2>&1 | head -2

echo "== 7. persona deck: 14 girls + 14 boys = 28"
$B eval "(()=>{const g=NPC_PERSONAS.filter(p=>p.gender==='f').length,m=NPC_PERSONAS.filter(p=>p.gender==='m').length;return 'personas: '+NPC_PERSONAS.length+' ('+g+'f/'+m+'m) | intents: '+NPCB.intents.length})()" 2>&1 | head -2

echo "== 8. KTM Live: mood radar + topics + send"
$B eval "(()=>{KTM_LIVE.open();return 'mood chip: '+document.getElementById('klMood').textContent.slice(0,30)+' | topics: '+KTM_LIVE.topics.length})()" 2>&1 | head -2
sleep 2
$B eval "(()=>{document.getElementById('klInput').value='k chha everyone? ma naya aayeko manchhe';document.getElementById('klSend').click();return 'sent'})()" >/dev/null 2>&1
sleep 7
$B eval "(()=>{const N=$J;const msgs=document.querySelectorAll('#klLog .klmsg').length;const last=[...document.querySelectorAll('#klLog .klmsg .kbub')].slice(-3).map(b=>b.textContent);const dup=(last[0]===last[1]&&last.length>1);return 'group msgs: '+msgs+N+'identical back-to-back replies: '+dup+N+'last: '+last.join(' || ').slice(0,90)})()" 2>&1 | head -4

echo "== 9. voice call: ring → connect → hangup logs thread"
$B eval "(()=>{KTM_LIVE.close();CALL.voice(NPC_PERSONAS.find(p=>p.id==='puja'));return 'call on: '+document.getElementById('npcCall').classList.contains('on')})()" 2>&1 | head -2
sleep 5
$B eval "(()=>{const N=$J;const st=document.getElementById('ncStatus').textContent;const timer=document.getElementById('ncTimer').textContent;CALL.hangup();const th=(DB.threads||[]).find(t=>t.pid==='puja'||t.id==='puja'||t.id==='npc-puja');const log=th?th.msgs[th.msgs.length-1].t:'no thread';return 'status was: '+st+' | timer: '+timer+N+'thread logged: '+log})()" 2>&1 | head -3

echo "== 10. video call + screen share"
$B eval "(()=>{CALL.video(NPC_PERSONAS.find(p=>p.id==='puja'));return 'cam shown: '+(document.getElementById('ncCam').style.display!=='none')})()" >/dev/null 2>&1
sleep 5
$B eval "(()=>{CALL.share();const s=document.getElementById('ncShare');return 'share panel: '+(s.style.display!=='none')+' | feed posts: '+document.querySelectorAll('#nsFeed .ns-post').length})()" 2>&1 | head -2
sleep 3
$B eval "(()=>{CALL.hangup();return 'hung up: '+!document.getElementById('npcCall').classList.contains('on')})()" 2>&1 | head -2

echo "== 11. dating deck opens with 28-persona pool"
$B eval "(()=>{DATE.open();const p=DATE.deck.length;return 'deck size: '+p+' | filter girls: '+(NPC_PERSONAS.filter(x=>x.gender==='f').length)})()" 2>&1 | head -2

echo "== 12. errors"
$B errors 2>&1 | tail -3

kill $SRV 2>/dev/null
echo "SUITE DONE"
