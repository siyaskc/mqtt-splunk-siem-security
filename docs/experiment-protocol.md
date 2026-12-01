# Experiment protocol

How to measure detection quality and monitoring overhead for the five MQTT scenarios.

## 1. Run plan

| Run type | Runs |
|---|---|
| Benign only | 5 |
| Brute force | 5 |
| Topic flood | 5 |
| Unauthorized topic | 5 |
| Client-ID reuse | 5 |
| Low and slow | 5 |
| **Total** | **30** |

Benign background traffic runs during every attack (`scripts/run_scenario.sh`).

## 2. Ground truth

Record one row per run in `results/ground_truth_template.csv`:

| Situation | TP | FP | FN | TN |
|---|---|---|---|---|
| Attack run, alert triggered | 1 | 0 | 0 | 0 |
| Attack run, no alert | 0 | 0 | 1 | 0 |
| Benign run, alert triggered | 0 | 1 | 0 | 0 |
| Benign run, no alert | 0 | 0 | 0 | 1 |

`latency_sec = alert_time - attack_start`

## 3. Metrics

```
Precision = TP / (TP + FP)
Recall    = TP / (TP + FN)
FPR       = FP / (FP + TN)
FNR       = FN / (FN + TP)
```

Report these per scenario with average detection latency.

## 4. Threshold sensitivity

| Rule | Thresholds tested |
|---|---|
| Brute force | more than 3, 5, 10 events per 10 s |
| Topic flood | more than 50, 100, 200 messages per 10 s |
| Low and slow | z-score above 2, 3, 4 |

For each, record attack detections, false positives and average latency, then choose the threshold that balances latency against false alerts. Searches are in `splunk/searches/evaluation_variants.spl`.

## 5. Overhead measurements

| Measurement | How |
|---|---|
| CPU, memory, disk, network | `dstat -cdnm --output results/overhead/overhead_run.csv 5` during each run; `sar -u 5 12`; `free -m` |
| Storage growth | `du -b /var/log/mosquitto/mosquitto.log` before and after a run |
| Ingestion latency | `eval ingestion_latency=_indextime-_time` search |
| Query runtime | Splunk Job, Inspect Job: runtime, events scanned, results |
| Broker throughput | `scripts/measure_throughput.sh` with and without Splunk monitoring |

`throughput_degradation = (baseline - monitored) / baseline x 100`
