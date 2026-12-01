#!/bin/bash
# Broker publish throughput over 1000 messages. Run once with Splunk monitoring off and once with it on.
# Usage: ./measure_throughput.sh [label]
source "$(dirname "$0")/common.sh"

LABEL="${1:-run}"
N=1000

START=$(date +%s)
for i in $(seq 1 $N); do
  mosquitto_pub -h "$BROKER" -t "throughput/test" -m "msg_$i" >/dev/null 2>&1
done
END=$(date +%s)

DUR=$((END - START))
[ "$DUR" -eq 0 ] && DUR=1
echo "[$LABEL] duration=${DUR}s throughput=$((N / DUR)) msg/s"
# throughput_degradation % = (baseline - monitored) / baseline * 100
