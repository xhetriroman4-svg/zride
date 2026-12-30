#!/usr/bin/env bash
# Zride v5.2 — voice self-test + dimming check + FXSQ canvas verification
cd /home/z/my-project/zride/app
OUT=/home/z/my-project/download/screenshots-v52
mkdir -p "$OUT"
B="agent-browser"
[ -z "$(pgrep -f 'http.server 8865')" ] && (python3 -m http.server 8865 >/tmp/s52srv.log 2>&1 &) ; sleep 1

$B open "http://localhost:8865/index.html" >/dev/null 2>&1
$B set viewport 390 844 >/dev/null 2>&1
sleep 2.2

echo "=== [1] VOICE ENGINE SELF-TEST ==="
$B eval "window.__spoke=0;const _s=window.speechSynthesis;if(_s){const _o=_s.speak.bind(_s);_s.speak=u=>{window.__spoke++;return _o(u)}};'hooked'" >/dev/null 2>&1
# gesture unlock happens on pointerdown — agent-browser clicks below
$B eval "document.body.dispatchEvent(new PointerEvent('pointerdown',{bubbles:true}));'gesture'" >/dev/null 2>&1
$B eval "typeof speechSynthesis!=='undefined'&&speechSynthesis.getVoices().length" 2>/dev/null
$B eval "ZRv5.voice.unlocked" 2>/dev/null
$B eval "ZRv5.voice.test();'test-queued'" >/dev/null 2>&1
sleep 2
$B eval "JSON.stringify({spoke:window.__spoke,unlocked:ZRv5.voice.unlocked,voice:ZRv5.voice.voice?ZRv5.voice.voice.name:null,log:ZRv5.voice.log.slice(0,4)})" 2>/dev/null

echo ""
echo "=== [2] EVENT LINES SPEAK (ride flow) ==="
$B eval "ZRv5.voice.q.length=0;ZRv5.voice.say('ride_booked');ZRv5.voice.say('ride_accepted');ZRv5.voice.say('driver_arrived');'queued'" >/dev/null 2>&1
sleep 6
$B eval "JSON.stringify({spoke:window.__spoke,queueLeft:ZRv5.voice.q.length,lastLog:ZRv5.voice.log.slice(-3)})" 2>/dev/null

echo ""
echo "=== [3] NO DIMMING CHECK (thunder/storm brightness) ==="
$B eval "FX.mode('thunder');'thunder'" >/dev/null 2>&1
sleep 2.5
$B eval "
(function(){
  const cv=document.getElementById('fxCanvas');
  const cx=cv.getContext('2d');
  const w=cv.width,h=cv.height;
  // sample the whole canvas quickly at stride
  const d=cx.getImageData(0,0,w,h).data;
  let sumA=0,n=0,dark=0;
  for(let i=3;i<d.length;i+=4*97){sumA+=d[i];n++;if(d[i]>60&&d[i-1]<60&&d[i-2]<60&&d[i-3]<60)dark++;}
  return JSON.stringify({meanAlpha:(sumA/n).toFixed(1),darkPx:dark,sampled:n});
})()" 2>/dev/null

echo ""
echo "=== [4] FXSQ v2 CANVASES DRAWING (FX outside squares) ==="
$B eval "JSON.stringify({squares:document.querySelectorAll('.fxsq').length,canvases:document.querySelectorAll('.fxsq .fxcv').length})" 2>/dev/null
sleep 1.5
$B eval "
(function(){
  const cv=document.querySelector('.fxsq .fxcv');
  if(!cv)return 'no canvas';
  const cx=cv.getContext('2d');
  const d=cx.getImageData(0,0,cv.width,cv.height).data;
  let lit=0,n=0;
  for(let i=3;i<d.length;i+=4*7){if(d[i]>30){lit++}n++;}
  return JSON.stringify({canvas:cv.width+'x'+cv.height,litRatio:(lit/n).toFixed(3)});
})()" 2>/dev/null
$B screenshot "$OUT/v52_1_splash_sq.png" >/dev/null 2>&1

echo ""
echo "=== [5] FIRE SQUARE + BOLT SQUARE VISUALS ==="
$B eval "FX.mode('fire');'fire'" >/dev/null 2>&1
sleep 2.5
$B screenshot "$OUT/v52_2_fire_fx.png" >/dev/null 2>&1

echo ""
echo "=== [6] CONSOLE ERRORS CHECK ==="
$B eval "window.__errs||0" 2>/dev/null
echo "done"
