<div align="center">
  <img src="./assets/banner.svg" width="100%" alt="MQTT + Splunk SIEM banner"/>
</div>

<div align="center">
  <img src="https://img.shields.io/badge/Stack-Splunk_SPL_·_Mosquitto_·_Bash-0F172A?style=for-the-badge&labelColor=0F172A&logo=splunk&logoColor=22D3EE" alt="Tech stack"/>
  <img src="https://img.shields.io/badge/Detection-Rule--based,_no_ML-0F172A?style=for-the-badge&labelColor=0F172A" alt="Detection"/>
  <img src="https://img.shields.io/badge/Use-Education_&_research-0F172A?style=for-the-badge&labelColor=0F172A" alt="Use"/>
</div>

<img align="right" src="./assets/readme-hero.svg" width="300" alt="Minimal diagram of IoT nodes around a Mosquitto broker feeding a log pipeline and a topic flood alert"/>

A lightweight, rule-based security monitoring framework that ingests native **Mosquitto** broker logs into **Splunk** and detects MQTT-specific attacks in real time, with no protocol changes, no client changes and no model training.

<br clear="all"/>

![Methodology workflow](docs/images/methodology-workflow.png)

---

<h2 align="center">Features</h2>

- **Five detections:** brute force (R1), topic flood (R2), unauthorized publish (R4), session hijack (R5), low-and-slow
- **Zero changes:** no protocol changes, no client changes, no model training
- **Stock logs only:** native Mosquitto broker logs, parsed with SPL
- **Loopback-only attack scripts:** they refuse to point at anything that isn't your local lab

<h2 align="center">Architecture</h2>

The broker writes its normal log file, Splunk monitors it into `index=mqtt`, and scheduled SPL searches write findings to `index=alerts` for the analyst.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#0f172a','primaryTextColor':'#e5e7eb','primaryBorderColor':'#22d3ee','secondaryColor':'#0f172a','tertiaryColor':'#0b1220','lineColor':'#64748b','edgeLabelBackground':'#0b1220','clusterBkg':'#0b1220','clusterBorder':'#1f2937','fontFamily':'monospace'}}}%%
flowchart TB
    D["IoT devices<br/>sensors · actuators · clients"] --> B["Mosquitto MQTT broker<br/>mosquitto.log"]
    B --> F["Splunk ingestion<br/>file monitor · index=mqtt"]
    F --> S["SPL threat detection<br/>threshold · sequence · behaviour"]
    S --> A["Alerts<br/>index=alerts · dashboards"]
    classDef core fill:#0f172a,stroke:#22d3ee,stroke-width:2px,color:#e5e7eb;
    classDef edge fill:#0b1220,stroke:#334155,stroke-width:1.5px,color:#cbd5e1;
    class S core;
    class D,B,F,A edge;
```

Details in [`docs/architecture.md`](docs/architecture.md).

---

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

<br/>

<h2 align="center">Setup & Usage</h2>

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

### Security notes

- The lab uses no MQTT credentials and expects a loopback-only broker (the Mosquitto 2.x default when no `listener` is configured).
- Before opening a network listener, set `allow_anonymous false`, add a `password_file` and enable TLS. Never commit the password file, private keys or Splunk HEC tokens.
- Broker logs and packet captures can contain client IPs and identifiers. Keep them out of Git and sanitise screenshots before adding them.

## Use cases

- **SOC training and demos:** a small, reproducible lab showing how broker logs become alerts.
- **IoT edge monitoring:** low-overhead rule-based detection where ML pipelines are impractical.
- **Research baseline:** an explainable reference to compare ML-based MQTT IDS approaches against.
- **Detection engineering:** examples of R1 to R5 style correlation searches for Mosquitto logs.

<br/>

<h2 align="center">Results / Specs</h2>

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

## Known issues in the searches

- **R1 and R5 treat `IP:port` as the source IP.** Each new connection therefore looks like a new source: R1 may not reach its per-source thresholds, and R5 can fire on ordinary reconnects from one host. The R5 screenshot shows this, with several `::1:<port>` values for one client.
- **The R4 whitelist does not match the benign traffic script.** `benign_traffic.sh` publishes to `home/kitchen/temp`, `home/livingroom/humidity` and `factory/line1/status`, so R4 flags them as unauthorized.

## Ethical use

The attack scripts generate traffic against a local lab broker only and refuse non-loopback targets. Do not point them at systems you do not own.

## Author

**Muhammed Siyas K C**

This project is for educational and research purposes.
