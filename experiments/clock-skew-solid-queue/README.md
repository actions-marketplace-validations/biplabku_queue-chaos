# Clock skew between hosts: solid_queue

Two "hosts" (containers) run the same Solid Queue supervisor against one Postgres 16. Host B's clock is shifted with
libfaketime (`FAKETIME=+360`). Defaults unless noted: `process_alive_threshold` 5 min, `process_heartbeat_interval` 60 s.
Tested: solid_queue 1.7.2, Rails 8.1.

    docker build -t sq-skew .
    ./run.sh boot +360 60 bug1          # A runs 4 x 60 s jobs, then B starts 6 min ahead
    ./run.sh boot +0 60 ctrl1           # control
    ./run.sh steady +360 400 st1        # B already running (serves another queue), periodic prune
    ./run.sh boot +360 60 fix1 "-e SQ_DBTIME=1"   # prototype fix: heartbeats written/checked with DB now()
    ./matrix.sh                         # all trials in trials.txt, 4 in parallel

Each trial appends one line to results/summary.csv (finished / failed jobs, END lines logged by host A).
Results from 2026-12-17 are in results/summary.csv and ../../FINDINGS.md.
