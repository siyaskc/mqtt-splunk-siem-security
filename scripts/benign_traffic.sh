#!/bin/bash
# Benign background traffic: three sensors publishing once per second.
# Usage: ./benign_traffic.sh [duration_seconds]   (default 120)
source "$(dirname "$0")/common.sh"

DURATION=${1:-120}

echo "[BENIGN] start_time=$(date -Iseconds)"
END=$((SECONDS + DURATION))
while [ $SECONDS -lt $END ]; do
  mosquitto_pub -h "$BROKER" -t "home/kitchen/temp"       -m "temp=25"          -i "sensor_kitchen"     >/dev/null 2>&1
  mosquitto_pub -h "$BROKER" -t "home/livingroom/humidity" -m "humidity=55"      -i "sensor_livingroom"  >/dev/null 2>&1
  mosquitto_pub -h "$BROKER" -t "factory/line1/status"     -m "status=normal"    -i "factory_sensor_1"   >/dev/null 2>&1
  sleep 1
done
echo "[BENIGN] end_time=$(date -Iseconds)"
