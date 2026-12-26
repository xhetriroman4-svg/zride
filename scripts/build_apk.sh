#!/bin/bash
# Build the signed, installable Zride APK without Gradle.
# Paths are relative to this repo; the Android SDK lives outside the repo
# (install it first with scripts/setup_sdk.sh, or set ANDROID_SDK_HOME).
set -e
REPO=$(cd "$(dirname "$0")/.." && pwd)
SDK=${ANDROID_SDK_HOME:-/home/z/my-project/android-sdk}
BT=$SDK/build-tools/34.0.0
PLAT=$SDK/platforms/android-34/android.jar
PROJ=$REPO/app/android
APP=$REPO/app
OUT=$REPO/app/build
KS=$REPO/scripts/zride.keystore

echo "[1/9] Assembling app + icons..."
python3 $REPO/scripts/build_app.py
python3 $REPO/scripts/make_icons.py > /dev/null
mkdir -p $PROJ/assets
cp $APP/index.html $PROJ/assets/index.html
echo "      assets/index.html: $(du -h $PROJ/assets/index.html | cut -f1)"

echo "[2/9] Debug keystore..."
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -alias zride -keyalg RSA -keysize 2048 \
    -validity 10000 -storepass zride123 -keypass zride123 \
    -dname "CN=Zride Demo, OU=Demo, O=Zride, L=Accra, C=GH" 2>/dev/null
fi

echo "[3/9] Compiling resources (aapt2 compile)..."
rm -rf $OUT && mkdir -p $OUT/dex $OUT/javac
$BT/aapt2 compile --dir $PROJ/res -o $OUT/res.zip

echo "[4/9] Linking APK (manifest + assets + resources)..."
$BT/aapt2 link -o $OUT/base.apk \
  -I $PLAT \
  --manifest $PROJ/AndroidManifest.xml \
  -A $PROJ/assets \
  --min-sdk-version 24 --target-sdk-version 34 \
  --auto-add-overlay \
  $OUT/res.zip

echo "[5/9] Compiling Java -> dex..."
java -jar $REPO/tools/ecj.jar -source 8 -target 8 \
  -classpath $PLAT -nowarn -d $OUT/javac \
  $PROJ/java/com/zride/app/MainActivity.java
find $OUT/javac -name '*.class' > $OUT/classlist.txt
$BT/d8 --release --min-api 24 --lib $PLAT --output $OUT/dex $(cat $OUT/classlist.txt)

echo "[6/9] Packaging dex + repacking (resources.arsc uncompressed)..."
cd $OUT
zip -q -j base.apk dex/classes.dex
rm -rf unpack final.apk && mkdir unpack && cd unpack
unzip -q ../base.apk
zip -q -X -0 ../final.apk resources.arsc     # resources.arsc MUST be stored (targetSdk 30+)
zip -q -rX -9 ../final.apk . -x resources.arsc
cd ..

echo "[7/9] Aligning (zipalign)..."
$BT/zipalign -f -p 4 final.apk aligned.apk

echo "[8/9] Signing (apksigner)..."
$BT/apksigner sign \
  --ks "$KS" --ks-key-alias zride \
  --ks-pass pass:zride123 --key-pass pass:zride123 \
  --out $OUT/Zride.apk aligned.apk

echo "[9/9] Verifying..."
$BT/apksigner verify --print-certs $OUT/Zride.apk | head -6
$BT/aapt2 dump badging $OUT/Zride.apk | grep -E "package|application-label|sdkVersion|native-code" | head -5
mkdir -p $REPO/download
cp $OUT/Zride.apk $REPO/download/Zride.apk
ls -lh $OUT/Zride.apk
echo "APK BUILD COMPLETE: $OUT/Zride.apk"
