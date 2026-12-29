#!/usr/bin/env bash
# Zride v4.8.0 "Aurora FX edition" — build + feature regression suite
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }

echo "[1] build"
python3 scripts/build_app.py
ck "index rebuilt" "test -s $I"

echo "[2] Aurora FX engine"
ck "fx canvas present"      "rg -q 'id=\"fxCanvas\"' $P/p55_fx.html"
ck "21 scenes registered"   "[ $(rg -o 'this.E.[a-z]*=.name:' $P/p55_fx.html $P/p55b_fx2.html | wc -l) -eq 21 ]"
ck "rotation every 5s"      "rg -q 'setInterval\\(\\{?\\{?if\\(!document.hidden&&this.auto_.*5000' $P/p55_fx.html || rg -q '},5000\\);' $P/p55_fx.html"
ck "crossfade on switch"    "rg -q 'cv.style.opacity=0' $P/p55_fx.html"
ck "forked lightning"       "rg -q 'mkBolt' $P/p55_fx.html && rg -q 'boltPts' $P/p55_fx.html"
ck "thunder shake"          "rg -q 'fx-shake' $P/p55_fx.html"
ck "soundscapes engine"     "rg -q 'const FXSND=' $P/p55b_fx2.html"
ck "FX studio dialog"       "rg -q 'FX.studio' $P/p63_superhub.html && rg -q 'studio' $P/p55b_fx2.html"
ck "FX exposed on window"   "rg -q 'window.FX=FX' $P/p55_fx.html"
ck "quiet rotation (no name pill)" "! rg -q 'fxTag' $P/p55_fx.html"

echo "[3] dark mode default"
ck "dbDefault dark:true"    "rg -q 'settings:\\{dark:true' $P/p04_core.html"
ck "one-time migration"     "rg -q 'darkSet' $P/p04_core.html"

echo "[4] animated text FX"
ck "splash gradient text"   "rg -q '#splash h1\\{' $P/p55_fx.html"
ck "brand chip gradient"    "rg -q '.brand-chip b\\{' $P/p55_fx.html"
ck "fire text class"        "rg -q '.tx-fire' $P/p55_fx.html"

echo "[5] WORLD platform core"
ck "part registered"        "rg -q \"p68_platform\" scripts/build_app.py"
ck "WORLD api"              "rg -q 'const WORLD=' $P/p68_platform.html"
ck "schema versioning"      "rg -q 'migrate\\(' $P/p68_platform.html"
ck "offline drafts"         "rg -q 'draftCount' $P/p68_platform.html"
ck "activity bus"           "rg -q 'activity\\(ic,t,s\\)' $P/p68_platform.html"
ck "platform hub tab"       "rg -q 'data-t=\"platform\"' $P/p63_superhub.html"
ck "palette entries"        "rg -q 'Platform status' $P/p63_superhub.html"
ck "sync pill"              "rg -q 'id=\"syncPill\"' $P/p68_platform.html"
ck "state helpers"          "rg -q 'UI.empty=' $P/p68_platform.html"

echo "[6] versions"
ck "manifest 21/5.1.0"      "rg -q 'versionCode=\"21\"' app/android/AndroidManifest.xml && rg -q '5.1.0' app/android/AndroidManifest.xml"
ck "about v5.1.0"           "rg -qF 'v5.1.0 • zara talks + fx squares edition' $P/p64_onboard.html"

echo "[7] key ids still present"
for id in fxCanvas fxFlash zaraBubble scr-zos syncPill hubWrap hubTabs hubBody hubSearch authStep0 authRoles npcCall authWelcomeBack; do
  ck "id:$id" "rg -q \"id=\\\"$id\\\"\" $I"
done

echo "[8] JS syntax (all script blocks)"
rm -f /tmp/v48chk_*.js
python3 - <<'EOF'
import re,pathlib
html=pathlib.Path('app/index.html').read_text()
for i,s in enumerate(re.findall(r'<script>(.*?)</script>',html,re.S)):
    pathlib.Path(f'/tmp/v48chk_{i}.js').write_text(s)
EOF
bad=0; for f in /tmp/v48chk_*.js; do [ -e "$f" ] || continue; node --check "$f" >/dev/null 2>&1 || bad=$((bad+1)); done
ck "all blocks parse" "[ $bad -eq 0 ]"

echo
echo "PASS $pass / FAIL $fail"
[ $fail -eq 0 ]
