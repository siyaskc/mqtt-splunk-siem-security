#!/bin/bash
# Unauthorized publishing to a topic denied by configs/mosquitto/aclfile (restricted/#).
# Usage: ./attack_unauthorized.sh [count]   (default 20)   -- lab use only
source "$(dirname "$0")/common.sh"

COUNT=${1:-20}

echo "[UNAUTHORIZED] start_time=$(date -Iseconds)"
for i in $(seq 1 "$COUNT"); do
  mosquitto_pub -h "$BROKER" -t "restricted/device1" -m "unauthorized_data_$i" -i "unauth_client" >/dev/null 2>&1
  sleep 0.5
done
echo "[UNAUTHORIZED] end_time=$(date -Iseconds)"
