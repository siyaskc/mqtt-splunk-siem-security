# Lab traffic scripts

Bash scripts that generate benign and attack-like MQTT traffic against a Mosquitto broker for detection testing.

> **Use only against your own isolated lab broker.** `common.sh` refuses to run unless `BROKER` is a loopback address (default `127.0.0.1`).

| Script | Scenario | Default |
|---|---|---|
| `benign_traffic.sh` | Three sensors publishing every second | 120 s |
| `attack_bruteforce.sh` | 50 distinct client IDs connecting 0.1 s apart | 50 clients |
| `attack_flood.sh` | Back-to-back publishes to `flood/topic` | 30 s |
| `attack_unauthorized.sh` | Publishes to `restricted/device1` (denied by ACL) | 20 messages |
| `attack_clientid_reuse.sh` | Two subscribers sharing client ID `hijack_client` | about 7 s |
| `attack_low_slow.sh` | One publish every 2 s to `slow/topic` | 180 s |
| `run_scenario.sh` | Runs a scenario N times with benign background traffic and a 60 s cooldown | 5 runs |
| `measure_throughput.sh` | 1000-message publish timing for the overhead comparison | 1000 msgs |

Each script prints `start_time` and `end_time` lines; copy those into `results/ground_truth_template.csv` when scoring a run.

```bash
chmod +x scripts/*.sh
./scripts/run_scenario.sh flood 5
```
