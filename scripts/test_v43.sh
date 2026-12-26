#!/bin/bash
# Zride v4.3.0 test suite — offline BRAIN (Nepali commands, ride/food flows), wake mode,
# NavFix (grip swipe, home pill, back chain) + regressions
B="agent-browser"
R(){ echo "== $1"; $B eval "$2" 2>&1 | head -3; }

cd "$(dirname "$0")/../app"
python3 -m http.server 8849 >/tmp/http8849.log 2>&1 &
SRV=$!
sleep 1
$B open "http://localhost:8849/index.html?v=43-$RANDOM"
sleep 6
$B errors --clear >/dev/null 2>&1

$B eval "localStorage.clear();location.reload();'fresh'" >/dev/null 2>&1; sleep 7
$B eval "(()=>{document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click();return 'sent'})()" >/dev/null; sleep 1
$B eval "(()=>{document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click();return 'ok'})()" >/dev/null; sleep 2
$B eval "(()=>{const c=document.querySelectorAll('[data-role]');if(c.length)c[0].click();return 'picked'})()" >/dev/null; sleep 2

R "1. boot v4.3"        "(()=>{AURA.cfg().voice=0;saveDB();return 'tiles: '+document.querySelectorAll('#dashGrid .dash-tile').length+' | BRAIN: '+(typeof BRAIN)+' | NAVFIX: '+(typeof NAVFIX)+' | model: '+AURA.cfg().model})()"
R "2. model migration"   "(()=>{DB.aura.model='gemini-1.5-flash';const m=AURA.cfg().model;saveDB();return 'upgraded to: '+m})()"
R "3. ask-ride flow"    "(()=>{AURA.chat(true);AURA.addMsg('me','malai ride book gari dey');AURA.think('malai ride book gari dey');const t=AURA.msgs[AURA.msgs.length-1].txt;return 'reply: '+t.slice(0,60)+' | ctx: '+BRAIN.ctx.intent})()"
R "4. dest → route"      "(()=>{AURA.addMsg('me','thamel');AURA.think('thamel');return 'planned: '+(S.planned&&S.planned.dest?S.planned.dest.name:'none')})()"
sleep 4
R "5. route ready"       "(()=>{return 'dest: '+(S.planned&&S.planned.dest?S.planned.dest.name:'none')+' | km: '+(S.planned&&S.planned.distKm?S.planned.distKm.toFixed(1):'-')+' | ctx: '+BRAIN.ctx.step+' | lastAI: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)})()"
R "6. confirm → ride"    "(()=>{AURA.addMsg('me','ha');AURA.think('ha');return 'confirm reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)})()"
sleep 2
R "7. trip booked"       "(()=>{return 'trip: '+(S.trip?('phase='+S.trip.phase+' fare='+Math.round(S.trip.fare.total)):'none')+' | wait sheet: '+document.getElementById('sh-wait').classList.contains('up')})()"
R "8. reset + direct"    "(()=>{S.trip=null;S.planned=null;BRAIN.ctx=null;AURA.addMsg('me','malai thamel jane gadi chahiyo');AURA.think('malai thamel jane gadi chahiyo');return 'direct reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)})()"
sleep 4
R "9. direct route"      "(()=>{return 'dest: '+(S.planned&&S.planned.dest?S.planned.dest.name:'none')+' | dist: '+(S.planned&&S.planned.distKm?S.planned.distKm.toFixed(1):'-')})()"
R "10. balance"          "(()=>{AURA.addMsg('me','malai balance kati chha');AURA.think('malai balance kati chha');return 'reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)})()"
R "11. topup voice"      "(()=>{const w=DB.wallet;AURA.addMsg('me','500 top up gara');AURA.think('500 top up gara');return 'wallet '+w+'→'+DB.wallet+' | reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,50)})()"
R "12. BS date"          "(()=>{AURA.addMsg('me','aaja ko date kati ho');AURA.think('aaja ko date kati ho');return 'reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,80)})()"
R "13. time"             "(()=>{AURA.addMsg('me','kati bayo');AURA.think('kati bayo');return 'reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,50)})()"
R "14. weather"          "(()=>{AURA.addMsg('me','aaja ko mausam kasto chha');AURA.think('aaja ko mausam kasto chha');return 'asked'})()"
sleep 3
R "15. weather reply"    "(()=>{return AURA.msgs[AURA.msgs.length-1].txt.slice(0,90)})()"
R "16. FX by voice"      "(()=>{AURA.addMsg('me','himo parne gara');AURA.think('himo parne gara');return 'fx: '+FX.mode_})()"
R "17. dark by voice"    "(()=>{const d0=document.body.classList.contains('dark');AURA.addMsg('me','dark mode gara');AURA.think('dark mode gara');return 'toggled: '+(document.body.classList.contains('dark')!==d0)})()"
R "18. music by voice"   "(()=>{AURA.addMsg('me','music bajau');AURA.think('music bajau');return 'soc: '+document.getElementById('socWrap').classList.contains('on')+' tab: '+SOCIAL.tab})()"
R "19. persona by voice" "(()=>{AURA.addMsg('me','aashika sanga kura garna man chha');AURA.think('aashika sanga kura garna man chha');return 'chat: '+document.getElementById('chtName').textContent.slice(0,20)})()"
R "20. food flow"        "(()=>{SOCIAL.close();AURA.addMsg('me','malai momo khana man chha');AURA.think('malai momo khana man chha');return 'reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)+' | ctx: '+BRAIN.ctx.intent})()"
R "21. food confirm"     "(()=>{AURA.addMsg('me','momo order gari dey');AURA.think('momo order gari dey');return 'cart: '+CART.items.length+' item: '+(CART.items[0]?CART.items[0].n:'-')})()"
R "22. chitchat"         "(()=>{BRAIN.ctx=null;AURA.addMsg('me','namaste');AURA.think('namaste');return 'reply: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)})()"
R "23. help"             "(()=>{AURA.addMsg('me','help');AURA.think('help');const t=AURA.msgs[AURA.msgs.length-1].txt;return 'help lists: '+(t.includes('ride')&&t.includes('momo')&&t.includes('mausam'))})()"
R "24. unknown → chitchat" "(()=>{AURA.cfg().key='';AURA.addMsg('me','kathmandu ko raja ko naam');AURA.think('kathmandu ko raja ko naam');return 'fallback: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,60)})()"
R "25. wake gate"        "(()=>{return 'isCmd ride: '+BRAIN.isCommand('malai ride book gari dey')+' | isCmd smalltalk: '+BRAIN.isCommand('hello my friend')})()"
R "26. wake toggle"      "(()=>{BRAIN.wakeToggle(true);const on1=BRAIN.wake;BRAIN.wakeToggle(false);return 'wake on:'+on1+' → off:'+BRAIN.wake+' | SR: '+(!!(window.SpeechRecognition||window.webkitSpeechRecognition))})()"
R "27. settings model"   "(()=>{AURA.settings();return 'custom model field: '+(!!document.getElementById('auraModelCustom'))+' | wake toggle: '+(!!document.querySelector('[data-tog=wake]'))+' | model list: '+document.getElementById('auraModelIn').value})()"
R "28. grip closes home" "(()=>{document.getElementById('auraSetWrap').classList.remove('on');UI.show('scr-search');UI.closeSheet('sh-home');return 'home up: '+document.getElementById('sh-home').classList.contains('up')})()"
sleep 1
R "29. home pill"        "(()=>{const p=document.getElementById('homePill');return 'pill on: '+p.classList.contains('on')+' | map visible height: '+Math.round(document.getElementById('map').getBoundingClientRect().height)})()"
R "30. pill reopens"     "(()=>{document.getElementById('homePill').click();return 'home up again: '+document.getElementById('sh-home').classList.contains('up')})()"
R "31a. open arcade"     "(()=>{ARCADE.open();return 'arc on: '+document.getElementById('arcWrap').classList.contains('on')})()"
R "31b. press back"      "(()=>{history.back();return 'back pressed'})()"
sleep 1
R "31. back closed arc"  "(()=>{return 'arc after back: '+document.getElementById('arcWrap').classList.contains('on')})()"
R "32a. open screen"    "(()=>{UI.show('scr-jobs');return 'shown: '+(document.querySelector('.screen.show')||{}).id})()"
R "32b. press back"      "(()=>{history.back();return 'back pressed'})()"
sleep 1
R "32c. press back 2"    "(()=>{history.back();return 'back2 pressed'})()"
sleep 1
R "32. back to home"     "(()=>{return 'screen after back: '+(document.querySelector('.screen.show')||{}).id})()"
R "33. screen backs"     "(()=>{const ids=['scr-jobs','scr-health','scr-food','scr-wallet','scr-settings','scr-khata'];const res=[];ids.forEach(id=>{UI.show(id);const b=document.querySelector('#'+id+' [data-close], #'+id+' .ibtn');if(b){b.click();const gone=(document.querySelector('.screen.show')||{}).id!==id;res.push(id+':'+(gone?'ok':'STUCK'));}else res.push(id+':nobutton');});return res.join(' ')})()"
R "34. scrollables"      "(()=>{UI.openSheet('sh-home');const b=document.getElementById('sh-home').querySelector('.body');const r=[];['scr-jobs','scr-food','scr-health'].forEach(id=>{UI.show(id);const sc=document.getElementById(id);let ok=sc.scrollHeight<=sc.clientHeight+8||(()=>{for(const ch of sc.querySelectorAll('*')){const st=getComputedStyle(ch);if(/(auto|scroll)/.test(st.overflowY)&&ch.scrollHeight>ch.clientHeight+4)return true;}return false;})();r.push(id+':'+(ok?'scroll':'BLOCKED'))});return 'homebody:'+(b.scrollHeight>b.clientHeight?'scrolls':'fits')+' | '+r.join(' ')})()"
R "35. v42 regression"  "(()=>{FX.mode('fire');const f=FX.mode_;FX.mode('off');AURA.cmd({do:'open',mod:'discover'});const d=document.getElementById('dsWrap').classList.contains('on');DISCOVER.close();return 'fx:'+f+' discover:'+d})()"

echo "== 36. errors"; $B errors 2>&1 | head -6
kill $SRV 2>/dev/null
echo "SUITE DONE"
