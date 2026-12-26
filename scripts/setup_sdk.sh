#!/bin/bash
# Set up Android SDK command-line tools for building the Zride APK (no Gradle needed)
set -e
SDK=/home/z/my-project/android-sdk
mkdir -p "$SDK/cmdline-tools"
cd "$SDK"
echo "[1/4] Downloading cmdline-tools..."
curl -sSL -o cmdtools.zip https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
unzip -q cmdtools.zip -d cmdline-tools
mv cmdline-tools/cmdline-tools cmdline-tools/latest
rm cmdtools.zip
export ANDROID_HOME="$SDK"
export PATH="$SDK/cmdline-tools/latest/bin:$PATH"
echo "[2/4] Accepting licenses..."
yes | sdkmanager --licenses > /dev/null 2>&1 || true
echo "[3/4] Installing build-tools 34.0.0, platform android-34, platform-tools..."
yes | sdkmanager "platform-tools" "platforms;android-34" "build-tools;34.0.0" > "$SDK/install.log" 2>&1
echo "[4/4] Done. Verifying..."
ls "$SDK/build-tools/34.0.0/" | head -20
ls "$SDK/platforms/"
echo "SDK SETUP COMPLETE"
