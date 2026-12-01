# Splunk content

## Detection rules

| Rule | File | Logic | Severity |
|---|---|---|---|
| R1 Brute force | [`R1_bruteforce.spl`](searches/R1_bruteforce.spl) | More than 50 connect/refused events or more than 20 distinct client IDs from one source IP per minute | High |
| R2 Topic flood | [`R2_topic_flood.spl`](searches/R2_topic_flood.spl) | More than 200 publishes to one topic in 10 s | High |
| R4 Unauthorized publish | [`R4_unauthorized_publish.spl`](searches/R4_unauthorized_publish.spl) | Publish to a topic outside the whitelist (`home/sensor/temp`, `home/sensor/hum`, `home/actuator/*`) | Medium |
| R5 Session hijack | [`R5_session_hijack.spl`](searches/R5_session_hijack.spl) | Same client ID seen from more than one source IP | High |
| Low and slow | [`low_and_slow_baseline.spl`](searches/low_and_slow_baseline.spl) | Per-client per-minute publish baseline (mean and standard deviation) | Baseline |

Each alerting search writes its hits to `index=alerts sourcetype=alert:mqtt` with `| collect`, so create the `alerts` index first (see `configs/splunk/indexes.conf`).

Rule IDs follow the lab searches; R3 (behaviour deviation) is covered by the low-and-slow baseline search.

[`evaluation_variants.spl`](searches/evaluation_variants.spl) holds the simplified searches used for threshold-sensitivity testing and ingestion-latency measurement.

## Log format the rules expect

```
1762818515: Received PUBLISH from stealth-1 (d0, q0, r0, m0, 'sensors/strange', ... (4 bytes))
```

The rules use `rex` against the raw Mosquitto log, so keep `log_type all` and `connection_messages true` enabled.
