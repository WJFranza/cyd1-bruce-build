#!/bin/bash
LOG=~/cyd1-flash-20261226.log
DIR=~/cyd-backups
mkdir -p "$DIR"
exec >>"$LOG" 2>&1
echo "=== CYD1 miner flash job started $(date) ==="
ESP=~/esp-env/bin/esptool
PORT=/dev/ttyUSB0
URL="https://github.com/BitMaker-hub/NerdMiner_v2/releases/download/nerdminer-release-V1.8.3/ESP32-2432S028R_factory.bin"
BIN=$DIR/ESP32-2432S028R_factory-V1.8.3.bin
echo "--- step 1: fresh backup of current state (Bruce) ---"
"$ESP" --chip esp32 --port $PORT --baud 921600 read-flash 0 0x400000 $DIR/cyd1-bruce-state-20261226.bin
echo "backup rc=$?"
ls -la $DIR/cyd1-bruce-state-20261226.bin
echo "backup size=$(stat -c %s $DIR/cyd1-bruce-state-20261226.bin) expected=4194304"
sha256sum $DIR/cyd1-bruce-state-20261226.bin
echo "--- step 2: download official NerdMiner V1.8.3 factory bin ---"
curl -sL --max-time 240 -o "$BIN" "$URL"
echo "download rc=$? size=$(stat -c %s "$BIN" 2>/dev/null) expected=2224128"
if [ "$(stat -c %s "$BIN" 2>/dev/null)" != "2224128" ]; then echo "DOWNLOAD SIZE MISMATCH - STOPPING, NO FLASH"; exit 1; fi
sha256sum "$BIN"
echo "--- step 3: flash at 0x0 ---"
"$ESP" --chip esp32 --port $PORT --baud 921600 write-flash 0x0 "$BIN"
echo "flash rc=$?"
echo "=== JOB DONE $(date) ==="
