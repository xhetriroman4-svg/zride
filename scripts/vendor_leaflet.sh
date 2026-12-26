#!/bin/bash
# Vendor free/open-source Leaflet 1.9.4 for inlining into the single-file app
set -e
mkdir -p /home/z/my-project/app/vendor
cd /home/z/my-project/app/vendor
curl -sSL -o leaflet.js https://unpkg.com/leaflet@1.9.4/dist/leaflet.js
curl -sSL -o leaflet.css https://unpkg.com/leaflet@1.9.4/dist/leaflet.css
echo "leaflet.js: $(wc -c < leaflet.js) bytes, leaflet.css: $(wc -c < leaflet.css) bytes"
head -c 120 leaflet.js; echo; head -c 80 leaflet.css
