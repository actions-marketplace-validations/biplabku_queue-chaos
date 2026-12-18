# Clock skew between servers: asynq

Two asynq servers (Concurrency 4) on one Redis 7. Server B's wall clock runs ahead. Go reads time through the vDSO, not
libc, so libfaketime has no effect; instead the image patches Go's `time.Now()` to add `$QC_SKEW` (see qcskew.go).
Only processes started with `QC_SKEW` set are shifted; Redis and server A keep the real clock.
Tested: asynq v0.26.0 and master b40eda4 (`--build-arg ASYNQ_REF=master`).

    docker build -t aq-skew .
    ./run.sh 90s 150 s90-1          # A runs 4 x 150 s tasks; B starts 5 s later, 90 s ahead
    ./run.sh 0s 150 ctrl-1          # control
    docker build -f Dockerfile.gt -t aq-skew-gt .   # prototype: ExtendLease with ZADD XX GT
    IMG=aq-skew-gt ./run.sh 90s 150 gt90-1
    ./matrix.sh                     # all trials in trials.txt, 4 in parallel

Events are timed with docker's own log timestamps (real clock). results/summary.csv: starts per task, re-runs that began
while the first run was still going. Results from 2026-12-17 are in results/summary.csv and ../../FINDINGS.md.
