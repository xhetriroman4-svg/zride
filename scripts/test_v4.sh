#!/bin/bash
# Zride v4.0.0 headless test suite (single agent-browser session)
B="agent-browser"
R(){ echo "== $1"; $B eval "$2" 2>&1 | head -3; }

# serve the app
cd "$(dirname "$0")/../app"
python -m http.server 8849 >/tmp/http8849.log 2>&1 &
SRV=$!
sleep 1

$B open "http://localhost:8849/index.html"
sleep 6

R "1. boot state"        "'role '+S.role+' | tiles '+document.querySelectorAll('#dashGrid .dash-tile').length"
R "2. new tiles present (as Master — v4.6 role scoping hides AI Studio from Customer)" "(()=>{Boot.switchRole('master');const t=[...document.querySelectorAll('#dashGrid .dash-tile')].map(x=>x.dataset.t);return 'date:'+t.includes('date')+' ktmlive:'+t.includes('ktmlive')+' social:'+t.includes('social')+' aistudio:'+t.includes('aistudio')+' sagex:'+t.includes('sagex')+' infinity:'+t.includes('infinity')+' | master tiles: '+t.length})()"
R "3. NPC personas"      "(()=>{return 'personas: '+NPC_PERSONAS.length+' | intents: '+NPCB.intents.length+' | mem: '+!!NPCB.memFor})()"
R "4. NPC reply"         "(()=>{const r=NPCB.reply('aashika','hi I am Roman, momo chai?',{userName:'Roman'});return 'bubbles: '+r.bubbles.length+' | knows name: '+NPCB.memFor('aashika').knowsName})()"
R "5. NPC jailbreak"     "(()=>{const r=NPCB.reply('bibek','are you an AI bot? who created you?');return 'jailbreak-safe: '+r.bubbles[0].slice(0,30)})()"
R "6. NPC abuse"         "(()=>{const r=NPCB.reply('aashika','you stupid bot');return 'abuse-safe: '+r.bubbles[0].slice(0,20)})()"
R "7. dating open"       "(()=>{DATE.open();return 'date shown: '+document.getElementById('scr-date').classList.contains('show')})()"
R "8. dating deck"       "(()=>{return 'deck: '+DATE.deck.length+' | cur: '+(DATE.cur&&DATE.cur.name)})()"
R "9. dating swipe"      "(()=>{DATE.swipe(1);return 'swiped'})()"
R "10. ktm live open"    "(()=>{KTM_LIVE.open();return 'kl on: '+document.getElementById('klWrap').classList.contains('on')})()"
R "11. ktm roster"       "(()=>{return 'online: '+KTM_LIVE.online.length})()"
R "12. ktm human msg"    "(()=>{KTM_LIVE.human('hello everyone, k chha?');return 'human msg queued, log: '+KTM_LIVE.log.length})()"
R "13. social open"      "(()=>{SOCIAL.open('feed');return 'social on: '+document.getElementById('socWrap').classList.contains('on')})()"
R "14. social tabs"      "(()=>{SOCIAL.tab='reels';SOCIAL.paintTabs();SOCIAL.render();return 'reels: '+document.querySelectorAll('#socBody .igcell').length})()"
R "15. social watch"     "(()=>{SOCIAL.tab='watch';SOCIAL.render();return 'watch rows: '+document.querySelectorAll('#socBody .vidrow').length})()"
R "16. music render"     "(()=>{SOCIAL.tab='music';SOCIAL.render();return 'tracks: '+SOCIAL.tracks.length})()"
R "17. music play"       "(()=>{SOCIAL.playTrack(SOCIAL.tracks[0].id);return 'playing: '+SOCIAL.playing+' | cur: '+SOCIAL.cur.t})()"
R "18. music stop"       "(()=>{SOCIAL.pause();return 'paused: '+(!SOCIAL.playing)})()"
R "19. social close"     "(()=>{SOCIAL.close();return 'closed: '+(!document.getElementById('socWrap').classList.contains('on'))})()"
R "20. aistudio open"    "(()=>{AISTUDIO.open('tools');return 'aist on: '+document.getElementById('aistWrap').classList.contains('on')})()"
R "21. aist tools"       "(()=>{AISTUDIO.toolUI('image');return 'image ui: '+!!document.getElementById('agCanvas')})()"
R "22. image gen"        "(()=>{AISTUDIO.drawArt(document.getElementById('agCanvas'),'himalaya sunset test','🎨 Painterly');const c=document.getElementById('agCanvas');return 'canvas: '+c.width+'x'+c.height+' drawn: '+(c.getContext('2d').getImageData(10,10,1,1).data[3]>0)})()"
R "23. text gen"         "(()=>{const t=AISTUDIO.genText('caption','momo and monsoon');return 'text: '+t.slice(0,40)})()"
R "24. music gen"        "(()=>{const t=AISTUDIO.genMusic('rainy evening','🌧️ Rainy');return 'track: '+t.t+' '+t.bpm+'bpm'})()"
R "25. video frame"      "(()=>{const c=document.createElement('canvas');c.width=400;c.height=250;AISTUDIO.drawVideoFrame(c,'sunset drift','🌄 Sunset',2.5);return 'video frame drawn: '+(c.getContext('2d').getImageData(10,10,1,1).data[3]>0)})()"
R "26. aist keys"        "(()=>{AISTUDIO.tab='keys';AISTUDIO.render();return 'providers: '+AISTUDIO.providers.length+' rows: '+document.querySelectorAll('#aistBody .apiset').length})()"
R "27. aist plans"       "(()=>{AISTUDIO.tab='plans';AISTUDIO.render();return 'plans: '+document.querySelectorAll('#aistBody .plancard').length})()"
R "28. aist close"       "(()=>{AISTUDIO.close();return 'closed'})()"
R "29. sagex open"       "(()=>{SAGEX.open();return 'sx on: '+document.getElementById('sxWrap').classList.contains('on')})()"
R "30. sagex reveal"     "(()=>{return 'revealed: '+document.querySelectorAll('#sxWrap .sxr.in').length+' of '+document.querySelectorAll('#sxWrap .sxr').length})()"
R "31. sagex strip"      "(()=>{return 'strip cards: '+document.querySelectorAll('#sxStrip .sxcard').length+' transform: '+document.getElementById('sxStrip').style.transform})()"
R "32. sagex close"      "(()=>{SAGEX.close();return 'closed: '+(!document.getElementById('sxWrap').classList.contains('on'))})()"
R "33. chat npc thread"  "(()=>{const p=NPC_PERSONAS[0];DATE.openChat(p);return 'thread: '+JSON.stringify(DB.threads[DB.threads.length-1].name)})()"
R "34. ride regression"  "(()=>{Rider.enter();return 'rider home: '+document.getElementById('sh-home').classList.contains('up')})()"
R "36. role defs"        "(()=>{return 'roles: '+ROLES.list().length+' defs: '+Object.keys(ROLES.DEFS).length})()"
R "37. responder enter"  "(()=>{Boot.switchRole('responder');return 'respWrap: '+document.getElementById('respWrap').classList.contains('on')+' sub: '+document.getElementById('respSub').textContent})()"
R "38. resp online"      "(()=>{RESPONDER.toggle();return 'online: '+RESPONDER.online+' queue>0: '+(RESPONDER.queue.filter(d=>d.state==='new').length>0)})()"
R "39. resp accept"      "(()=>{const b=document.querySelector('#respPane [data-accept]');if(!b)return 'no dispatch (ok)';b.click();return 'active: '+(RESPONDER.active?RESPONDER.active.what.slice(0,20):'none')})()"
R "40. resp resolve"     "(()=>{if(RESPONDER.active){RESPONDER.resolve();}return 'handled: '+DB.responder.handled+' active: '+(RESPONDER.active?'stuck':'cleared')})()"
R "41. role switcher"    "(()=>{Boot.switchRole('business');return 'biz role: '+DB.role+' screen: '+document.getElementById('scr-business').classList.contains('show')})()"
R "42. worker switch"    "(()=>{Boot.switchRole('worker');return 'worker: '+document.getElementById('scr-worker').classList.contains('show')})()"
R "43. rider switch"     "(()=>{Boot.switchRole('rider');return 'rider: '+document.getElementById('sh-home').classList.contains('up')+' role: '+DB.role})()"
R "44. emerg tile (v4.6: customer dashboard hides the console; responder/master only)" "(()=>{const hiddenAsRider=!document.querySelector('#dashGrid [data-t=emergency]');Boot.switchRole('responder');const shownAsResponder=!!document.querySelector('#dashGrid [data-t=emergency]');Boot.switchRole('rider');const hiddenAgain=!document.querySelector('#dashGrid [data-t=emergency]');return 'hidden as rider: '+hiddenAsRider+' | shown as responder: '+shownAsResponder+' | hidden again: '+hiddenAgain+' | grants: dash.emergency='+(DB.dash.emergency===1)})()"
R "35. livemap regression" "(()=>{LIVEMAP.enter();LIVEMAP.exit();return 'livemap ok'})()"
echo "== 36. errors"; $B errors 2>&1 | head -10
echo "SUITE DONE"
kill $SRV 2>/dev/null
