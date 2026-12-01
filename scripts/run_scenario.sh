#!/bin/bash
# Run one evaluation scenario N times with benign background traffic, as in docs/experiment-protocol.md.
# Usage: ./run_scenario.sh <bruteforce|flood|unauthorized|clientid|lowslow> [runs]
source "$(dirname "$0")/common.sh"
DIR="$(cd "$(dirname "$0")" && pwd)"

SCENARIO="${1:?usage: run_scenario.sh <bruteforce|flood|unauthorized|clientid|lowslow> [runs]}"
RUNS="${2:-5}"
BG=120

case "$SCENARIO" in
  bruteforce)   ATTACK=("$DIR/attack_bruteforce.sh" 50) ;;
  flood)        ATTACK=("$DIR/attack_flood.sh" 30) ;;
  unauthorized) ATTACK=("$DIR/attack_unauthorized.sh" 20) ;;
  clientid)     ATTACK=("$DIR/attack_clientid_reuse.sh") ;;
  lowslow)      ATTACK=("$DIR/attack_low_slow.sh" 180); BG=240 ;;
  *) echo "unknown scenario: $SCENARIO" >&2; exit 1 ;;
esac

for i in $(seq 1 "$RUNS"); do
  echo "Starting $SCENARIO run $i at $(date -Iseconds)"
  "$DIR/benign_traffic.sh" "$BG" &
  sleep 20
  "${ATTACK[@]}"
  wait
  sleep 60
done
