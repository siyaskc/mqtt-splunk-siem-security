# Architecture

![Methodology workflow](images/methodology-workflow.png)

The framework has three layers:

1. **IoT clients and traffic generators.** Legitimate sensors plus simulated attackers (see `scripts/`).
2. **Mosquitto broker.** Writes connection, subscription and publish events to `/var/log/mosquitto/mosquitto.log`. No change to the MQTT protocol or the clients.
3. **Splunk SIEM.** Monitors the log file, extracts fields with regular expressions, runs detection searches and presents alerts and dashboards.

## Data flow

1. Traffic generation: normal and malicious MQTT traffic.
2. Broker logging: every client event is appended to the Mosquitto log.
3. Ingestion: Splunk monitors the file into `index=mqtt` (`sourcetype=mqtt_logs`).
4. Detection: saved searches apply layered logic and write hits to `index=alerts`.
5. Analyst view: dashboards and alerts show the evidence fields behind each rule.

## Detection layers

| Layer | Idea | Example |
|---|---|---|
| Threshold | Volume over a time window | More than 200 publishes to one topic in 10 s (R2) |
| Sequence and state | Suspicious combinations of events | Same client ID from more than one source IP (R5) |
| Behaviour | Deviation from a learned baseline | Per-client publish rate baseline (low and slow) |

## Reference figures

| Pub/sub model | Original architecture sketch |
|---|---|
| ![MQTT pub/sub](images/mqtt-broker-pubsub.png) | ![Architecture](images/mqtt-architecture.png) |

Related work compared in the project paper is listed in [`related-work.csv`](related-work.csv).
