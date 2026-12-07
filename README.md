<img src="https://capsule-render.vercel.app/api?type=waving&height=200&color=0:FF6A00,50:FFB000,100:FFEA00&text=MQTT%20%2B%20Splunk&fontColor=1B140C&fontSize=56&fontAlignY=38&animation=fadeIn&desc=Your%20IoT%20broker%20keeps%20a%20diary.%20Splunk%20reads%20it.&descColor=1B140C&descSize=19&descAlignY=60" width="100%" alt="Gradient wave header for Splunk-Based SIEM Monitoring Framework for MQTT Brokers in IoT Environments"/>

<img align="right" src="./assets/readme-hero.svg" width="340" alt="Dark orange and neon yellow SOC scene with IoT sensors feeding an MQTT broker hub and a topic flood alert tile"/>

# Splunk-Based SIEM Monitoring Framework for MQTT Brokers in IoT Environments

### Your IoT broker has been writing a diary. Splunk finally reads it.

A lightweight, rule-based security monitoring framework that ingests native **Mosquitto** broker logs into **Splunk** and detects MQTT-specific attacks in real time, with no protocol changes, no client changes and no model training.

- 🚨 **Five detections:** brute force (R1), topic flood (R2), unauthorized publish (R4), session hijack (R5), low-and-slow
- 🧩 **Zero changes:** no protocol changes, no client changes, no model training
- 📓 **Stock logs only:** native Mosquitto broker logs, parsed with SPL
- 🔒 **Loopback-only attack scripts:** they refuse to point at anything that isn't your local lab

![Splunk](https://img.shields.io/badge/Splunk_SPL-FF6A00?style=for-the-badge&logo=splunk&logoColor=white)
![Mosquitto](https://img.shields.io/badge/Mosquitto-3C5280?style=for-the-badge&logo=eclipsemosquitto&logoColor=white)
![MQTT](https://img.shields.io/badge/MQTT-660066?style=for-the-badge&logo=mqtt&logoColor=white)
![Bash](https://img.shields.io/badge/Bash-FFEA00?style=for-the-badge&logo=gnubash&logoColor=black)
![Kali](https://img.shields.io/badge/Kali_%2F_Ubuntu-FFB000?style=for-the-badge&logo=kalilinux&logoColor=black)
![Rule based](https://img.shields.io/badge/RULE--BASED-NO_ML-FF6A00?style=for-the-badge)
![Use](https://img.shields.io/badge/USE-EDUCATION_%26_RESEARCH-1B140C?style=for-the-badge)

<br clear="all"/>

![Methodology workflow](docs/images/methodology-workflow.png)

<div align="center">
<img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=21&duration=3000&pause=900&color=FFEA00&background=1B140C&center=true&vCenter=true&width=760&height=56&lines=Mosquitto+logs+in%2C+Splunk+alerts+out;Topic+floods%2C+brute+force%2C+session+hijacks;Explainable+detection+with+zero+model+training;SOC+lab+vibes%2C+loopback+only" alt="Animated typing text for mqtt-splunk-siem-security"/>
</div>

---

## 🧭 IoT-to-Splunk Architecture

Everything runs from the log file a stock Mosquitto broker already writes. Splunk watches the file, five SPL searches look for attack patterns, and hits land in a separate alerts index.

```mermaid
%%{init: {'theme':'base','themeVariables':{'primaryColor':'#1b140c','primaryTextColor':'#FFE9B8','primaryBorderColor':'#FF6A00','lineColor':'#FFEA00','tertiaryColor':'#0d0905','edgeLabelBackground':'#0d0905','fontFamily':'monospace'}}}%%
flowchart TB
    PUB["📟 IoT publishers<br/>sensors and traffic generators"] -->|PUBLISH| BRK
    BRK -->|SUBSCRIBE / deliver| SUB["📱 IoT subscribers<br/>dashboards and actuators"]
    ATK["🧨 Lab attack scripts<br/>loopback only"] -->|"flood · brute force · hijack"| BRK

    BRK["🦟 Mosquitto broker<br/>log_type all · ACL file"] --> LOG[("📓 mosquitto.log")]
    LOG -->|"file monitor<br/>inputs.conf"| IDX[("🗄️ Splunk<br/>index=mqtt<br/>sourcetype=mqtt_logs")]

    subgraph SPL["🔍 SPL threat detection"]
        R1["R1 brute force"]
        R2["R2 topic flood"]
        R4["R4 unauthorized publish"]
        R5["R5 session hijack"]
        LS["Low and slow baseline"]
    end

    IDX --> R1
    IDX --> R2
    IDX --> R4
    IDX --> R5
    IDX --> LS
    R1 --> ALR[("🚨 index=alerts<br/>sourcetype=alert:mqtt")]
    R2 --> ALR
    R4 --> ALR
    R5 --> ALR
    LS --> ALR
    ALR --> SOC["🧑‍💻 Analyst<br/>dashboards and alerts"]

    classDef orange fill:#FF6A00,stroke:#0d0905,color:#0d0905,stroke-width:2px;
    classDef yellow fill:#FFEA00,stroke:#0d0905,color:#0d0905,stroke-width:2px;
    classDef dark fill:#1b140c,stroke:#FF6A00,color:#FFE9B8,stroke-width:2px;
    classDef amber fill:#FFB000,stroke:#0d0905,color:#0d0905,stroke-width:2px;
    class PUB,SUB,ATK dark;
    class BRK,LOG orange;
    class IDX,ALR yellow;
    class R1,R2,R4,R5,LS amber;
    class SOC dark;
```

The same flow, drawn as text, is in the **Architecture** section below. Rule IDs follow the lab searches; R3 (behaviour deviation) is covered by the low-and-slow baseline search.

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

---

## 📊 Repo Vibes

<div align="center">

<img src="https://github-readme-stats.vercel.app/api/pin/?username=siyaskc&repo=mqtt-splunk-siem-security&title_color=FF6A00&text_color=FFE9B8&icon_color=FFEA00&bg_color=1B140C&border_color=FF6A00" alt="Repository card for mqtt-splunk-siem-security"/>
<img src="https://github-readme-stats.vercel.app/api/top-langs/?username=siyaskc&layout=compact&langs_count=6&title_color=FF6A00&text_color=FFE9B8&bg_color=1B140C&border_color=FF6A00" alt="Top languages card"/>

![Last commit](https://img.shields.io/github/last-commit/siyaskc/mqtt-splunk-siem-security?style=for-the-badge&color=FF6A00&labelColor=1B140C)
![Repo size](https://img.shields.io/github/repo-size/siyaskc/mqtt-splunk-siem-security?style=for-the-badge&color=FFEA00&labelColor=1B140C)
![Top language](https://img.shields.io/github/languages/top/siyaskc/mqtt-splunk-siem-security?style=for-the-badge&color=FF6A00&labelColor=1B140C)

</div>

Made by [Muhammed Siyas K C](https://github.com/siyaskc) · [Portfolio](https://siyas.vercel.app/)

<img src="https://capsule-render.vercel.app/api?type=waving&section=footer&height=120&color=0:FFEA00,50:FFB000,100:FF6A00" width="100%" alt="Gradient wave footer"/>
