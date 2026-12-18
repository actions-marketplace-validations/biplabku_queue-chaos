# Clock-source scan (2026-12-17), static only, nothing run yet
Shallow clones (HEAD): solid_queue b9c646a, asynq b40eda4, others in scratchpad. Script: local vs DB/Redis clock reads.

## Candidates (by expected value)
1. solid_queue: heartbeat written with worker's Ruby clock (process.rb:26 touch), pruned by another process's clock
   (prunable.rb:9 `last_heartbeat_at < 5.minutes.ago`; supervisor + dispatcher maintenance). Prune = fail_all_claimed_executions
   (ProcessPrunedError) + deregister, while the worker is still running the job. Multi-host deploy, host B clock ~4-5 min
   ahead -> B prunes A's live workers, in-flight jobs marked failed. No clock requirement in README. Fix idea: DB now().
2. asynq: lease expiry = worker clock now+30s (rdb.go:365,1470); recoverer cutoff = own clock now-30s (recoverer.go:91).
   Skew > ~60 s, or forward jump > 60 s on recovering host -> running tasks retried = duplicate execution.
   Code comment acknowledges skew (30 s tolerance), so maintainers may call it by design. Medium.
3. Not yet read: Oban Lifeline/Cron leader, rq cron (new feature), Graphile cron (mostly DB time), Celery beat/kombu visibility.
   Likely immune: River, Graphile Worker core, pg-boss (TestClock aligns JS + Postgres time on purpose).

## Next (Dec 18)
libfaketime per container; 2 "hosts" (separate supervisors) for solid_queue; worker skew -5m; checker: job marked failed
while its worker still logs START->END. asynq: 2 servers, one +90 s. 5 seeds each + no-skew control.
