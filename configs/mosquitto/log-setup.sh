#!/bin/bash
# Prepare the Mosquitto log file used as the Splunk data source.
# Run on the broker host (Kali Linux / Ubuntu).
set -e

sudo apt update
sudo apt install -y mosquitto mosquitto-clients python3 python3-pip sysstat dstat

sudo mkdir -p /var/log/mosquitto
sudo touch /var/log/mosquitto/mosquitto.log
sudo chown mosquitto:mosquitto /var/log/mosquitto/mosquitto.log
sudo chmod 664 /var/log/mosquitto/mosquitto.log

echo "Now append configs/mosquitto/mosquitto.conf.snippet to /etc/mosquitto/mosquitto.conf,"
echo "copy configs/mosquitto/aclfile to /etc/mosquitto/aclfile, then:"
echo "  sudo systemctl enable --now mosquitto && sudo systemctl restart mosquitto"
echo "  sudo tail -f /var/log/mosquitto/mosquitto.log"
