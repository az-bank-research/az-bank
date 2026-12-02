#!/usr/bin/env bash
# Encrypt / decrypt the radar data file. The plain JSON is never committed.
#   RADAR_KEY=... tools/data.sh decrypt /tmp/radar.json
#   RADAR_KEY=... tools/data.sh encrypt /tmp/radar.json
set -euo pipefail
cd "$(dirname "$0")/.."
: "${RADAR_KEY:?set RADAR_KEY}"
ENC=data/radar.json.enc
case "${1:-}" in
  decrypt) openssl enc -d -aes-256-cbc -pbkdf2 -iter 200000 -a -A -pass env:RADAR_KEY -in "$ENC" -out "$2" ;;
  encrypt) python3 -c "import json,sys; json.load(open(sys.argv[1],encoding='utf-8'))" "$2"
           openssl enc -aes-256-cbc -pbkdf2 -iter 200000 -salt -a -A -pass env:RADAR_KEY -in "$2" -out "$ENC" ;;
  *) echo "usage: $0 decrypt|encrypt FILE" >&2; exit 1 ;;
esac
