# Results

## Splunk evidence

| Scenario | Detection search output | Time-series chart |
|---|---|---|
| Brute force (R1) | [screenshot](screenshots/detect-r1-bruteforce.png) | [chart](screenshots/chart-bruteforce.png) |
| Topic flood (R2) | [screenshot](screenshots/detect-r2-topic-flood.png) | [chart](screenshots/chart-topic-flood.png) |
| Unauthorized publish (R4) | [screenshot](screenshots/detect-r4-unauthorized-publish.png) | [chart](screenshots/chart-unauthorized-publish.png) |
| Session hijack (R5) | [screenshot](screenshots/detect-r5-session-hijack.png) | [chart](screenshots/chart-session-hijack.png) |
| Low and slow | [screenshot](screenshots/detect-low-and-slow.png) | [chart](screenshots/chart-low-and-slow.png) |

The captures are from Splunk 9.3.0 on the lab broker (data from 9 to 10 November 2025).

## Resource overhead

Measured during the lab runs (values as reported in the project write-up):

| Metric | Normal | Attack (during scenario) | Peak |
|---|---|---|---|
| CPU | 1.3% | 10.5% | 12.8% |
| Memory | 2.59 GB | 3.12 GB | 3.45 GB |
| Disk writes | 34 KB/s | 139 KB/s | 215 KB/s |
| Network I/O | 45 KB/s | 892 KB/s | 1.2 MB/s |

## Quantitative detection metrics

Precision, recall, FPR, FNR and detection latency are computed from labelled runs using [`ground_truth_template.csv`](ground_truth_template.csv). The protocol is in [`../docs/experiment-protocol.md`](../docs/experiment-protocol.md). Fill the CSV after running the scenarios and add the resulting table here.
