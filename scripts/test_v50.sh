#!/usr/bin/env bash
# Zride v5.0.0 "ZARA + Z-OS" — build, static + REAL browser tests (parser math, zpack tamper, undo, overflow)
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }
br(){ # br <label> <js-expression expected truthy>
  local out; out=$(agent-browser eval "$2" 2>&1 | tail -1)
  if [[ "$out" == *"true"* || "$out" == *"ok"* ]]; then echo "  ok  $1"; pass=$((pass+1));
  else echo "  FAIL $1 → $out"; fail=$((fail+1)); fi; }

echo "[1] build + manifest + duplicate DOM id guard"
python3 scripts/build_app.py
ck "manifest emitted"    "test -s app/build-manifest.json && rg -q 'sha256' app/build-manifest.json"
ck "no duplicate static ids" "python3 scripts/check_dup_ids.py"

echo "[2] FX v2.1 — no FAB, no UI-hiding backdrops, 21 scenes, perfGuard"
ck "fx button removed"    "! rg -q 'id=\"fxBtn\"' $I"
ck "15 scenes (6 fakes cut)" "[ \$(rg -o 'this.E.[a-z]*=.name:' $P/p55_fx.html $P/p55b_fx2.html | wc -l) -eq 15 ]"
ck "no scene backdrops"   "! rg -q \"bg:'night'|bg:'sea'|bg:'meadow'|bg:'city'\" $P/p55_fx.html $P/p55b_fx2.html"
ck "galaxy+rainglass cut" "! rg -q 'this.E.galaxy=|this.E.rainglass=' $P/p55_fx.html $P/p55b_fx2.html"
ck "perfGuard in FX"      "rg -q 'perf\\(\\)' $P/p55_fx.html && rg -q 'qScale' $P/p55_fx.html"

echo "[3] ZARA voice guide"
ck "ZRv5 backbone"       "rg -q 'window.ZRv5=' $P/p70_zr5.html && rg -q 'ZRv5.bus' $P/p70_zr5.html"
ck "girl voice engine"    "rg -q 'pitch=1.15' $P/p70_zr5.html"
ck "driver-arrival line"  "rg -q 'Tapaiko driver' $P/p70_zr5.html && rg -q 'आइसक्यो' $P/p70_zr5.html"
ck "welcome Nepali line"  "rg -q 'स्वागत' $P/p70_zr5.html"
ck "8 role explanations"  "[ \$(rg -o 'r_(customer|driver|worker|business|emergency|entertainment|aitools|master):' $P/p70_zr5.html | wc -l) -eq 8 ]"
ck "anime avatar embedded" "rg -q 'data:image/jpeg;base64' $P/p70_zr5.html"
ck "subtitle bubble"      "rg -q 'id=\"zaraBubble\"' $P/p70_zr5.html"

echo "[4] Z-OS pack"
ck "zpack sha-256"        "rg -q \"digest\\('SHA-256'\" $P/p71_os.html"
ck "tamper rejection"     "rg -q 'CHECKSUM MISMATCH' $P/p71_os.html"
ck "khataVoice parser"    "rg -q 'khataVoice=' $P/p71_os.html && rg -q 'udharo' $P/p71_os.html"
ck "min-transfer split"   "rg -q 'settle\\(' $P/p71_os.html"
ck "action undo stack"    "rg -q 'actionEngine=' $P/p71_os.html && rg -q 'undo\\(\\)' $P/p71_os.html"
ck "syncQueue fields"     "rg -q 'idempotencyKey' $P/p71_os.html && rg -q 'nextRetryAt' $P/p71_os.html"
ck "Z-OS screen"          "rg -q 'id=\"scr-zos\"' $P/p71_os.html"
ck "hub + everything wired" "rg -q 'ZOS.open\\(\\)' $P/p63_superhub.html $P/p69_everything.html"

echo "[5] live browser verification"
cd app && (python3 -m http.server 8862 >/tmp/t50srv.log 2>&1 &) && cd .. && sleep 1
agent-browser open "http://localhost:8862/index.html" >/dev/null 2>&1
agent-browser set viewport 390 844 >/dev/null 2>&1
agent-browser wait 2400 >/dev/null 2>&1
agent-browser wait --fn "typeof ZRv5!=='undefined'&&typeof SH!=='undefined'&&typeof FX!=='undefined'&&FX.E&&FX.E.snow" --timeout 15000 >/dev/null 2>&1 || true
br "ZRv5 loaded"          "typeof ZRv5==='object'&&ZRv5.ver==='5.2.0'"
br "FX running, 15 scenes" "FX.ORDER.length===15&&FX.mode_!=='off'"
br "no fxBtn in DOM"      "!document.getElementById('fxBtn')"
br "ZARA avatar image"    "!!document.querySelector('#auraAvatar img.zara')"
br "parse: udharo"        "(function(){var e=ZRv5.khataVoice.parse('Ram le 1200 udharo liyo');return e&&e.amount===1200&&e.person==='Ram'&&e.op==='credit'})()"
br "parse: paid back"     "(function(){var e=ZRv5.khataVoice.parse('Sita paid 500 back');return e&&e.amount===500&&e.person==='Sita'&&e.op==='debit'})()"
br "parse: kharcha"       "(function(){var e=ZRv5.khataVoice.parse('chiya 150 kharcha');return e&&e.amount===150&&e.op==='expense'})()"
br "parse: Devanagari"    "(function(){var e=ZRv5.khataVoice.parse('राम ले ९०० उधारो लियो');return !!e&&e.amount===900})()"
br "split: 2400/3 min transfers" "(function(){var r=ZRv5.split.settle(2400,['Ram','Sita','Hari']);return r&&r.share===800&&r.transfers.length===2&&r.transfers.every(t=>t.amt===800)})()"
br "split: uneven exactness" "(function(){var r=ZRv5.split.settle(1000,['A','B','C','D']);var s=r.transfers.reduce((n,t)=>n+t.amt,0);return Math.abs(s-750)<0.01})()"
br "zpack: tamper rejected" "(async function(){var raw=await ZRv5.zpack.export({notes:true});var p=JSON.parse(raw);p.body=p.body.replace('notes','NOTES');try{await ZRv5.zpack.import(JSON.stringify(p),true);return false}catch(e){return /CHECKSUM/.test(e.message)}})()"
br "zpack: round-trip ok" "(async function(){var raw=await ZRv5.zpack.export({notes:true});var s=await ZRv5.zpack.import(raw,true);return s&&s.dry===true})()"
br "undo invariant"       "(function(){DB.khata=DB.khata||[];if(!DB.khata[0])DB.khata.push({id:uid(),name:'Test',color:'#7CC0FF',recs:[]});var n=(DB.khata||[]).reduce((a,x)=>a+(x.recs||[]).length,0);ZRv5.actionEngine.run('t',()=>({}),()=>{DB.khata=DB.khata||[];DB.khata[0].recs.push({d:'t',g:1,r:0,ts:1});saveDB();return 1},()=>{DB.khata[0].recs.pop();saveDB();return 1});ZRv5.actionEngine.confirm();var n2=(DB.khata||[]).reduce((a,x)=>a+(x.recs||[]).length,0);ZRv5.actionEngine.undo();var n3=(DB.khata||[]).reduce((a,x)=>a+(x.recs||[]).length,0);return n2===n+1&&n3===n})()"
br "searchIndex finds khata" "(function(){var r=ZRv5.searchIndex.query('khata');return r.length>0&&r.every(function(x){return x&&typeof x.t==='string'})})()"
for W in 320 360 414; do
  agent-browser set viewport $W 800 >/dev/null 2>&1; sleep 0.3
  br "no horizontal overflow @${W}px" "document.documentElement.scrollWidth<=window.innerWidth+1"
done
br "inputs 16px+ (no zoom)" "(function(){var ok=true;['zosIn','zsTotal'].forEach(function(id){var e=document.getElementById(id);if(!e){ok=false;return}var fs=parseFloat(getComputedStyle(e).fontSize);if(fs<16)ok=false});return ok})()"
agent-browser close >/dev/null 2>&1
pkill -f "http.server 8862" 2>/dev/null || true

echo; echo "RESULT: PASS $pass / FAIL $fail"
[ "$fail" -eq 0 ] && echo "ALL GREEN ✅"
exit $([ "$fail" -eq 0 ] && echo 0 || echo 1)
