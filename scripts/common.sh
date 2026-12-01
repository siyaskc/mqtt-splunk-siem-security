#!/bin/bash
# Shared settings for the lab traffic scripts.
# SAFETY: these scripts generate benign and attack-like MQTT traffic for an isolated lab.
# They refuse to run against anything except a loopback broker.

BROKER="${BROKER:-127.0.0.1}"

case "$BROKER" in
  127.0.0.1|localhost|::1) ;;
  *)
    echo "Refusing to run: BROKER=$BROKER is not a loopback address. Use only your own isolated lab broker." >&2
    exit 1
    ;;
esac
