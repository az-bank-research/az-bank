#!/usr/bin/env bash
# Rebuild the password-protected site from the encrypted data file.
#   RADAR_KEY=... SITE_URL=https://<org>.github.io/ tools/build.sh
# Reads  data/radar.json.enc and template.html.enc (AES-256, key = RADAR_KEY)
# Writes index.html           (StatiCrypt-encrypted page, safe to publish)
set -euo pipefail
cd "$(dirname "$0")/.."
: "${RADAR_KEY:?set RADAR_KEY}"
SALT="$(cat .staticrypt-salt)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

tools/data.sh decrypt "$TMP/radar.json"
mkdir -p "$TMP/site"
openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -a -A -pass env:RADAR_KEY -in template.html.enc -out "$TMP/template.html"
python3 tools/render.py "$TMP/radar.json" "$TMP/template.html" "$TMP/site/index.html"

npx --yes staticrypt@3.5.4 "$TMP/site/index.html" \
  -p "$RADAR_KEY" --salt "$SALT" --short --remember 30 -d "$TMP/out" \
  --template-title "Bank Tarif və Kampaniya Radarı" \
  --template-instructions "Daxil olmaq üçün şifrəni yazın" \
  --template-placeholder "Şifrə" --template-button "DAXİL OL" \
  --template-remember "Məni xatırla" --template-error "Şifrə yanlışdır" \
  --template-color-primary "#1F4FD1" --template-color-secondary "#EEF2F8" >/dev/null
cp "$TMP/out/index.html" index.html
echo "built index.html ($(wc -c < index.html) bytes)"

if [ -n "${SITE_URL:-}" ]; then
  npx --yes staticrypt@3.5.4 "$TMP/site/index.html" -p "$RADAR_KEY" --salt "$SALT" --short \
    -d "$TMP/share" --share "$SITE_URL" 2>/dev/null | grep -o 'https://[^ ]*staticrypt_pwd=[0-9a-f]*' | head -1
fi
