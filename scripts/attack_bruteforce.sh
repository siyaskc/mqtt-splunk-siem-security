#!/bin/bash
# Brute-force style connection burst: many distinct client IDs connecting in quick succession.
# Usage: ./attack_bruteforce.sh [count]   (default 50)   -- lab use only
source "$(dirname "$0")/common.sh"

COUNT=${1:-50}

echo "[BRUTE_FORCE] start_time=$(date -Iseconds)"
for i in $(seq 1 "$COUNT"); do
  mosquitto_sub -h "$BROKER" -t "test/topic" -i "attack_client_$i" -C 1 >/dev/null 2>&1 &
  sleep 0.1
done
wait
echo "[BRUTE_FORCE] end_time=$(date -Iseconds)"
