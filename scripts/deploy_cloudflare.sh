#!/bin/bash
# Zride → Cloudflare Pages deploy (zride.pages.dev)
#
# Usage:   CF_API_TOKEN=<your Cloudflare API token> bash scripts/deploy_cloudflare.sh
#
# The token needs "Cloudflare Pages: Edit" permission. It is NEVER stored in this
# repo — pass it as an environment variable. The account ID below is not a secret
# (same practice as wrangler.toml).
set -e
cd "$(dirname "$0")/.."

ACCOUNT_ID="f57bbe732236352fd6f3b15ede9fd2df"
PROJECT="zride"
LIVE="https://${PROJECT}.pages.dev"

: "${CF_API_TOKEN:?Set CF_API_TOKEN to a Cloudflare API token with Pages:Edit, e.g.\n  CF_API_TOKEN=cfut_xxx bash scripts/deploy_cloudflare.sh}"

# 1. rebuild the single-file app from parts (so deploys always match the source)
python3 scripts/build_app.py

# 2. stage ONLY the app file — never upload parts/, android/ (keystore!) or build/
mkdir -p .deploy
cp app/index.html .deploy/index.html
cp app/worker/_worker.js .deploy/_worker.js          # Z-Brain proxy (Pages Function) — CORS + key + rate limit
[ -f download/Zride.apk ] && cp download/Zride.apk .deploy/Zride.apk   # APK download (SageX button → /Zride.apk)
ls -la .deploy

# 3. deploy via wrangler (npx fetches it on first run)
export CLOUDFLARE_API_TOKEN="$CF_API_TOKEN"
export CLOUDFLARE_ACCOUNT_ID="$ACCOUNT_ID"
export CI=true WRANGLER_SEND_METRICS=false

npx -y wrangler pages project create "$PROJECT" --production-branch main 2>/dev/null \
  || echo "project '$PROJECT' already exists (ok)"
npx -y wrangler pages deploy .deploy --project-name "$PROJECT" --branch main

echo
echo "LIVE: $LIVE"
