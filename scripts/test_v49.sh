#!/usr/bin/env bash
# Zride v4.9.0 "everything edition" — build + feature regression suite
set -e
cd "$(dirname "$0")/.."
P=app/parts; I=app/index.html
pass=0; fail=0
ck(){ if eval "$2" >/dev/null 2>&1; then echo "  ok  $1"; pass=$((pass+1)); else echo "  FAIL $1"; fail=$((fail+1)); fi }

echo "[1] build"
python3 scripts/build_app.py
ck "index rebuilt" "test -s $I"

echo "[2] screen-crack FX scene (18th)"
ck "crack scene registered"   "rg -q 'this\\.E\\.crack=\\{name' $P/p55_fx.html"
ck "in rotation ORDER"        "rg -q \"'explosion','crack','fireworks'\" $P/p55_fx.html"
ck "18 scenes total"          "[ \$(rg -o 'this\\.E\\.[a-z]+=\\{name' $P/p55_fx.html | wc -l) -eq 18 ]"
ck "fracture web builder"     "rg -q 'shatter\\(x,y\\)' $P/p55_fx.html"
ck "prismatic crack lines"    "rg -q 'hsla\\(195,95%,72%' $P/p55_fx.html"
ck "glass shards particle"    "rg -q \"k:'shard'\" $P/p55_fx.html"
ck "crushed-glass star"       "rg -q 'crushed-glass star' $P/p55_fx.html"
ck "glass tink sound"         "rg -q 'tink\\(p\\)' $P/p55_fx.html"
ck "crack state reset"        "rg -q 'this\\.cracks=\\[\\];this\\.cRings' $P/p55_fx.html"
ck "rotation every 5s"        "rg -q '},5000\\);' $P/p55_fx.html"
ck "studio says 18 scenes"    "rg -q '18 living scenes' $P/p55_fx.html"

echo "[3] crack coverage in AURA / hub5 / brain"
ck "AURA fx list has crack"   "rg -q 'explosion|crack|fireworks' $P/p54_aura.html"
ck "hub5 fx chip crack"       "rg -q \"'explosion','crack','fireworks'\" $P/p59_hub5.html"
ck "assistant crack regex"    "rg -q 'crack|shatter' $P/p59_hub5.html"
ck "brain fx_crack intent"    "rg -q \"id:'fx_crack'\" $P/p60_brain.html"

echo "[4] Everything Hub — the all-modules icons homepage"
ck "part file registered"     "rg -q 'p69_everything' scripts/build_app.py"
ck "overlay present"          "rg -q 'id=\"evWrap\"' $P/p69_everything.html"
ck "brand chip wired"         "rg -q 'brand-chip' $P/p69_everything.html && rg -q 'this\\.open\\(\\);' $P/p69_everything.html"
ck "dash registry import"     "rg -q 'DASH\\.tiles\\(\\)' $P/p69_everything.html"
ck "curated extras exist"     "rg -q 'EXTRAS:\\[' $P/p69_everything.html && rg -q 'DATE\\.open\\(\\)' $P/p69_everything.html"
ck "search filter"            "rg -q 'id=\"evSearch\"' $P/p69_everything.html"
ck "category grouping"        "rg -q 'CATS:\\[\\[\"' $P/p69_everything.html || rg -q \"CATS:\\[\\['mob'\" $P/p69_everything.html"
ck "drawer entry + version"   "rg -q \"id:'everything'\" $P/p69_everything.html && rg -q 'v4\\.9\\.0 • everything edition' $P/p69_everything.html"
ck "exposed on window"        "rg -q 'window.EVERY=EVERY' $P/p69_everything.html"
ck "ids in built html"        "rg -q 'id=\"evWrap\"' $I && rg -q 'id=\"evBody\"' $I"

echo "[5] brand chip lightning/fire FX"
ck "bolt pulse keyframes"     "rg -q '@keyframes evbolt' $P/p69_everything.html"
ck "chip cursor+press"        "rg -q 'brand-chip:active' $P/p69_everything.html"
ck "fire-glow on wordmark"    "rg -q 'drop-shadow\\(0 1px 9px rgba\\(255,120,30' $P/p69_everything.html"
ck "hero uses tx-fire"        "rg -q 'tx-fire\">Everything Hub' $P/p69_everything.html"
ck "hero uses tx-aurora"      "rg -q 'tx-aurora' $P/p69_everything.html"

echo "[6] v4.9.0 version stamps"
ck "manifest 19/4.9.0"        "rg -q 'versionCode=\"19\"' app/android/AndroidManifest.xml && rg -q 'versionName=\"4.9.0\"' app/android/AndroidManifest.xml"
ck "drawer footer stamp"      "rg -q 'v4.9.0 • everything edition' $P/p03_body2.html"
ck "app footer stamp"         "rg -q 'Zride v4.9.0' $P/p03_body2.html"

echo "[7] v4.8.0 features still intact"
ck "17+1 scenes canvas"       "rg -q 'id=\"fxCanvas\"' $P/p55_fx.html"
ck "forked lightning"         "rg -q 'boltScene' $P/p55_fx.html"
ck "soundscapes engine"       "rg -q 'const FXSND=' $P/p55_fx.html"
ck "FX studio dialog"         "rg -q 'studio\\(\\)' $P/p55_fx.html"
ck "WORLD platform core"      "rg -q 'const WORLD=' $P/p68_platform.html"
ck "dark default"             "rg -q 'settings:\\{dark:true' $P/p04_core.html"
ck "splash gradient text"     "rg -q '#splash h1\\{' $P/p55_fx.html"

echo
echo "v4.9.0 suite: $pass passed, $fail failed"
[ "$fail" = "0" ] && echo "ALL GREEN ✅" || exit 1
