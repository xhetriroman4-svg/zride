#!/bin/bash
# Zride v4.4.0 test suite — 3D icons, AURA chat minimize/clear/scroll, messenger
# chat management (delete + clear all), mobile responsive sweep.
# NOTE: checks are batched into few evals — rapid-fire evals race the renderer
# in agent-browser and silently return {} (verified: identical calls pass when
# run with breathing room).
B="agent-browser"
J='String.fromCharCode(10)'

cd "$(dirname "$0")/../app"
$B close >/dev/null 2>&1; sleep 1   # fresh browser — old tabs keep running Zride and choke the renderer
python3 -m http.server 8849 >/tmp/http8849.log 2>&1 &
SRV=$!
sleep 1
$B set viewport 390 844 >/dev/null 2>&1
$B open "http://localhost:8849/index.html?v=44-$RANDOM"
sleep 6
$B errors --clear >/dev/null 2>&1

$B eval "localStorage.clear();location.reload();'fresh'" >/dev/null 2>&1; sleep 7
$B eval "document.getElementById('authPhone').value='9801234567';document.getElementById('authSend').click();'sent'" >/dev/null; sleep 1
$B eval "document.getElementById('authOtp').value='1234';document.getElementById('authVerify').click();'ok'" >/dev/null; sleep 2
$B eval "(()=>{const c=document.querySelectorAll('[data-role]');if(c.length)c[0].click();return 'picked '+c.length})()" >/dev/null; sleep 3

echo "== 1. boot + 3D icons"
$B eval "(()=>{AURA.cfg().voice=0;saveDB();const N=$J;const tiles=document.querySelectorAll('#dashGrid .dash-tile').length;const d3=document.querySelectorAll('#dashGrid .dtic svg.d3').length;const em=document.querySelectorAll('#dashGrid .dtic.emoji3d').length;const q3=document.querySelectorAll('.quickrow .q3').length;const qf=document.querySelectorAll('.quickrow .q3.full').length;const box=document.querySelector('#dashGrid [data-t=rides] .d3').getBoundingClientRect();const href=document.querySelector('#dashGrid [data-t=rides] .d3 use').getAttribute('href');return 'tiles: '+tiles+' | 3D: '+d3+' | emoji3D fallback: '+em+N+'quick chips: '+q3+' (full 3D: '+qf+')'+N+'rides icon: '+href+' '+Math.round(box.width)+'x'+Math.round(box.height)+'px'})()" 2>&1 | head -6
sleep 2

echo "== 2. AURA panel: open / minimize / expand / clear / scroll"
$B eval "(()=>{const N=$J;const out=[];const el=document.getElementById('auraChat');AURA.chat(true);out.push('open: '+el.classList.contains('on'));AURA.min();const minH=el.offsetHeight;out.push('minimize: '+el.classList.contains('min')+' @ '+minH+'px (header only)');AURA.min();out.push('expand: '+!el.classList.contains('min'));AURA.clear();out.push('clear: msgs='+AURA.msgs.length+' dom='+document.querySelectorAll('#auraMsgs .a-msg').length);for(let i=0;i<20;i++)AURA.addMsg('ai','scroll test '+i+' — kathmandu super app zride test line');const m=document.getElementById('auraMsgs');out.push('scrollable: '+(m.scrollHeight>m.clientHeight)+' (sh='+m.scrollHeight+' ch='+m.clientHeight+')');out.push('at bottom: '+(m.scrollTop+m.clientHeight>=m.scrollHeight-8));const r=el.getBoundingClientRect();out.push('panel: '+Math.round(r.width)+'x'+Math.round(r.height)+' top='+Math.round(r.top)+' bottom='+Math.round(r.bottom)+' vh='+innerHeight+' | fully visible: '+(r.top>=0&&r.bottom<=innerHeight+1));const zs=getComputedStyle(el).zIndex;AURA.settings();const zs2=getComputedStyle(document.getElementById('auraSetWrap')).zIndex;document.getElementById('auraSetBack').click();out.push('z-order: chat='+zs+' settings='+zs2+' ok='+(+zs2>+zs));return out.join(N)})()" 2>&1 | head -10
sleep 2

echo "== 3. messenger: chats / delete / clear-all / scroll"
$B eval "(()=>{const N=$J;const out=[];CHAT.open({id:'p1',name:'Sita Karki',emoji:'👩',peer:true});CHAT.send('namaste');out.push('chat open: '+document.getElementById('chtName').textContent);CHAT.open({id:'npc-aashika',name:'Aashika',emoji:'🎤',isNPC:true,pid:'aashika'});CHAT.open({id:'city',name:'Kathmandu City Chat',city:true});out.push('threads: '+CHAT.threads().length);const n0=CHAT.threads().length;CHAT.inbox();out.push('inbox: cards='+document.querySelectorAll('#msgThreads .jobcard').length+' clrBtn='+!!document.getElementById('clrAllChats')+' delBtns='+document.querySelectorAll('#msgThreads .thr-del').length);const del=document.querySelector('#msgThreads .thr-del');const victim=del.dataset.d;del.click();out.push('delete one: '+n0+'→'+CHAT.threads().length+' (removed '+victim+')');const c=document.getElementById('clrAllChats');c.click();const armed=c.textContent;c.click();out.push('clear-all 2-tap: armed=“'+armed.slice(0,22)+'…” threads='+CHAT.threads().length);CHAT.open({id:'p2',name:'Puja',emoji:'👩',peer:true});for(let i=0;i<25;i++)CHAT.send('msg '+i);const l=document.getElementById('chtLog');out.push('chat scrollable: '+(l.scrollHeight>l.clientHeight)+' | input font: '+getComputedStyle(document.getElementById('chtInput')).fontSize);return out.join(N)})()" 2>&1 | head -10
sleep 2

echo "== 4. responsive: 390 / 360 / 320 + brain + fx regression"
$B eval "(()=>{const N=$J;const out=[];const d=document.documentElement;out.push('390px: docW='+d.scrollWidth+' win='+innerWidth+' overflow='+(d.scrollWidth>innerWidth+1));return out.join(N)})()" 2>&1 | head -3
$B set viewport 360 740 >/dev/null 2>&1; sleep 2
$B eval "(()=>{const N=$J;const out=[];const d=document.documentElement;const cols=getComputedStyle(document.getElementById('dashGrid')).gridTemplateColumns.split(' ').length;const b=document.querySelector('#dashGrid [data-t=rides] .d3').getBoundingClientRect();out.push('360px: docW='+d.scrollWidth+' win='+innerWidth+' overflow='+(d.scrollWidth>innerWidth+1));out.push('360px: grid cols='+cols+' | icon '+Math.round(b.width)+'x'+Math.round(b.height)+'px | 3D count='+document.querySelectorAll('#dashGrid .dtic svg.d3').length);AURA.chat(true);AURA.addMsg('me','malai balance kati chha');AURA.think('malai balance kati chha');out.push('brain: '+AURA.msgs[AURA.msgs.length-1].txt.slice(0,50));FX.mode('snow');const f=FX.mode_;FX.mode('off');AURA.cmd({do:'open',mod:'discover'});const disc=document.getElementById('dsWrap').classList.contains('on');DISCOVER.close();AURA.chat(false);out.push('fx: '+f+' | discover: '+disc);return out.join(N)})()" 2>&1 | head -8
sleep 1
$B set viewport 320 700 >/dev/null 2>&1; sleep 2
$B eval "(()=>{const d=document.documentElement;DASH.render();return '320px: docW='+d.scrollWidth+' win='+innerWidth+' overflow='+(d.scrollWidth>innerWidth+1)+' | cols='+getComputedStyle(document.getElementById('dashGrid')).gridTemplateColumns.split(' ').length})()" 2>&1 | head -3
$B set viewport 390 844 >/dev/null 2>&1; sleep 1

echo "== 5. errors"
$B errors 2>&1 | head -6
kill $SRV 2>/dev/null
$B close >/dev/null 2>&1
echo "SUITE DONE"
