# TLA+ models (PLAN.md "Formal section")

Claim.tla: claim/lease protocol with worker crashes. Bug variant 1 = non-atomic claim.

Run (needs Java 11+ and tla2tools.jar from https://github.com/tlaplus/tlaplus/releases):

    java -cp tla2tools.jar tlc2.TLC -config Claim_buggy.cfg Claim.tla   # expect NoLostJob violated
    java -cp tla2tools.jar tlc2.TLC -config Claim_fixed.cfg Claim.tla   # expect no error

Bounds: 2 jobs, 2 workers, at most 2 crashes. Results hold only within these bounds.
Harness counterpart for variant 1: asyncq <= 0.2.0 BRPOP-then-ZADD job loss (link the FINDINGS entry before claiming).
Results 2026-11-30 (TLC 1.7.4, OpenJDK, outputs in tlc_*.out):
| config | bounds (jobs/workers/crashes) | result | distinct states |
|---|---|---|---|
| Claim_buggy  | 2/2/2 | NoLostJob violated; 3-state trace: Pop(w1,j1) -> Crash(w1) -> j1 in no structure | 64 (stopped at violation) |
| Claim_fixed  | 2/2/2 | no error (TypeOK, NoLostJob, AllDone) | 166 |
| Claim_fixed3 | 3/3/3 | no error | 3,946 |
Harness counterpart: asyncq 0.2.0 vs 0.2.1 (FINDINGS.md "asyncq bug #5"; results-atomicity/): kill every 0.2 s,
12,000 jobs x 2 seeds per version: 0.2.0 lost 10 + 12 = 22/24,000; 0.2.1 lost 0/24,000.
Caveat for the paper: asyncq is the author's own crate (excluded from the study's numbers); say so where this is used.
Model note: the 0.2.0 bug covered every multi-command transition (claim, reap, ack, promotion); the model covers claim only.

## FetchError.tla: bug variant 2 (transient broker error treated as fatal)
DieOnError = apalis-core 1.2.0 (`State::Dead` on any fetch_next / heartbeat error); Supervised = process restarts
dead workers. Claim is atomic; property of interest is AllDone (liveness).
| config | bounds (jobs/workers/broker restarts) | result | distinct states |
|---|---|---|---|
| FetchError_buggy | 2/2/2 | stuck: AllDone violated (with -deadlock) / deadlock (default). Trace: job 1 done -> broker down -> both workers FetchError -> dead -> broker up -> job 2 never runs | 238 |
| FetchError_buggy_supervised | 2/2/2 and 3/3/3 | no error | 382 / 11,318 |
| FetchError_fixed (retry) | 2/2/2 and 3/3/3 | no error | 70 / 602 |
Harness counterpart (FINDINGS.md lines ~58-64, 89-96): apalis-redis worker exits on broker restart in every seed
(apalis-redis #127), 0.8% lost unsupervised vs 0 supervised; apalis-postgres exits in 7/10 runs, 0.1% lost
unsupervised vs 0 supervised. Upstream: apalis-redis #127 (maintainer engaged), #128 reconnect example.
Limit: the model has no timing, so it cannot show why apalis-postgres dies only when a query is in flight (7/10).
