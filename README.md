# Splunk-Based SIEM Monitoring Framework for MQTT Brokers in IoT Environments

A lightweight, rule-based security monitoring framework that ingests native **Mosquitto** broker logs into **Splunk** and detects MQTT-specific attacks in real time, with no protocol changes, no client changes and no model training.

![Methodology workflow](docs/images/methodology-workflow.png)

## Overview

MQTT brokers sit at the centre of most IoT deployments, yet their audit logs are rarely used for security. Most published MQTT defences rely on cryptography or machine-learning IDS models that need labelled data and offline training. This project shows that the logs a stock Mosquitto broker already produces are enough to drive transparent, explainable detection inside a SIEM.

**Detected attack types**

| Rule | Attack | Detection idea |
|---|---|---|
| R1 | Authentication brute force / connection abuse | Many connects or many distinct client IDs from one source IP per minute |
| R2 | Topic flooding (DoS) | More than 200 publishes to one topic in 10 s |
| R4 | Unauthorized publish | Publish to a topic outside the whitelist |
| R5 | Session hijacking | Same client ID seen from more than one source IP |
| Low and slow | Stealthy low-rate publishing | Per-client publish-rate baseline (mean and standard deviation) |

## Architecture

```
IoT clients / traffic generators
            |
     Mosquitto broker  -->  /var/log/mosquitto/mosquitto.log
            |
   Splunk file monitor  -->  index=mqtt  (sourcetype=mqtt_logs)
            |
   Detection searches (SPL: threshold, sequence, behaviour)
            |
   index=alerts  -->  dashboards and alerts for the analyst
```

Details in [`docs/architecture.md`](docs/architecture.md).

## MQTT rule setup

1. **Detailed broker logging.** [`configs/mosquitto/mosquitto.conf.snippet`](configs/mosquitto/mosquitto.conf.snippet) enables `log_type all`, connection messages and timestamps.
2. **Topic ACL.** [`configs/mosquitto/aclfile`](configs/mosquitto/aclfile) allows `home/#` and `factory/#` and denies `restricted/#`, which is the basis of the unauthorized-publish scenario.
3. **Topic whitelist for R4.** The search treats `home/sensor/temp`, `home/sensor/hum` and `home/actuator/*` as legitimate; everything else is flagged.

Example log line the rules parse:

```
1762818515: Received PUBLISH from stealth-1 (d0, q0, r0, m0, 'sensors/strange', ... (4 bytes))
```

## Splunk SIEM integration

- [`configs/splunk/inputs.conf`](configs/splunk/inputs.conf): monitor the Mosquitto log into `index=mqtt`, `sourcetype=mqtt_logs`.
- [`configs/splunk/indexes.conf`](configs/splunk/indexes.conf): `mqtt` and `alerts` indexes.
- [`splunk/searches/`](splunk/searches/): the detection searches. Each writes hits to `index=alerts sourcetype=alert:mqtt` with rule ID, severity and description.

See [`splunk/README.md`](splunk/README.md) for the rule table.

## Setup

Requirements: Kali Linux or Ubuntu with 4 GB RAM or more, Mosquitto with `mosquitto-clients`, and Splunk Free or an Enterprise trial.

```bash
# 1. Broker and logging
bash configs/mosquitto/log-setup.sh
#    then append configs/mosquitto/mosquitto.conf.snippet to /etc/mosquitto/mosquitto.conf,
#    copy configs/mosquitto/aclfile to /etc/mosquitto/aclfile, and restart:
sudo systemctl restart mosquitto

# 2. Splunk: create the indexes and the file monitor
#    use configs/splunk/indexes.conf and configs/splunk/inputs.conf,
#    or Settings > Add Data > Monitor > /var/log/mosquitto/mosquitto.log (index mqtt, sourcetype mqtt_logs)

# 3. Verify ingestion in Splunk Search
#    index=mqtt sourcetype=mqtt_logs

# 4. Generate traffic and run the detections
chmod +x scripts/*.sh
./scripts/run_scenario.sh flood 5
```

Paste any search from `splunk/searches/` into Splunk Search, or save it as a scheduled or real-time alert.

## Use cases

- **SOC training and demos:** a small, reproducible lab showing how broker logs become alerts.
- **IoT edge monitoring:** low-overhead rule-based detection where ML pipelines are impractical.
- **Research baseline:** an explainable reference to compare ML-based MQTT IDS approaches against.
- **Detection engineering:** examples of R1 to R5 style correlation searches for Mosquitto logs.

## Results

Splunk detection output and time-series charts for every scenario are in [`results/`](results/README.md).

| Brute force | Topic flood |
|---|---|
| ![Brute force](results/screenshots/chart-bruteforce.png) | ![Topic flood](results/screenshots/chart-topic-flood.png) |

Monitoring overhead measured in the lab:

| Metric | Normal | Attack | Peak |
|---|---|---|---|
| CPU | 1.3% | 10.5% | 12.8% |
| Memory | 2.59 GB | 3.12 GB | 3.45 GB |
| Disk writes | 34 KB/s | 139 KB/s | 215 KB/s |
| Network I/O | 45 KB/s | 892 KB/s | 1.2 MB/s |

Formal precision, recall, false-positive rate and latency measurements follow [`docs/experiment-protocol.md`](docs/experiment-protocol.md); record runs in [`results/ground_truth_template.csv`](results/ground_truth_template.csv).

## Repository structure

```
.
├── README.md
├── configs/
│   ├── mosquitto/        # logging config, ACL, log setup script
│   └── splunk/           # inputs.conf, indexes.conf
├── splunk/
│   ├── README.md
│   └── searches/         # detection and evaluation SPL
├── scripts/              # lab traffic generators (loopback only)
├── docs/
│   ├── architecture.md
│   ├── experiment-protocol.md
│   ├── related-work.csv
│   └── images/
└── results/
    ├── README.md
    ├── ground_truth_template.csv
    └── screenshots/
```

## Limitations

- Controlled single-host laboratory study; not an enterprise-scale evaluation.
- Rule thresholds need calibration for each deployment.
- Splunk Free limits ingestion volume.
- Behaviour baselines can drift in production.

## Ethical use

The attack scripts generate traffic against a local lab broker only and refuse non-loopback targets. Do not point them at systems you do not own.

## Author

**Muhammed Siyas K C**

This project is for educational and research purposes.
