# Documented delivery guarantees (accessed 2026-11-30)
| queue | quote | source URL |
|---|---|---|
| bullmq | "that job is moved back to the waiting list, or to the failed set." | https://docs.bullmq.io/guide/jobs/stalled |
| sidekiq (BasicFetch) | "If Sidekiq crashes while processing that job, it is lost forever." | https://github.com/sidekiq/sidekiq/wiki/Reliability |
| celery (default ack) | "the default behavior is to acknowledge the message in advance, just before it’s executed" | https://docs.celeryq.dev/en/stable/userguide/tasks.html |
| celery (acks_late / reject_on_worker_lost) | "the worker will acknowledge tasks when the worker process executing them abruptly exits or is signaled" | https://docs.celeryq.dev/en/stable/userguide/configuration.html |
| rq | no statement found | https://python-rq.org/docs/workers/ |
| arq | "cancelled immediately and will remain in the queue to be run again" | https://arq-docs.helpmanual.io/ |
| dramatiq | no statement found | https://dramatiq.io/guide.html ; https://dramatiq.io/cookbook.html |
| huey | "tasks that are mid-execution are lost and will not be retried automatically." | https://huey.readthedocs.io/en/latest/guide.html |
| asynq | no statement found | https://github.com/hibiken/asynq/wiki/Life-of-a-Task |
| faktory | "The worker must send an ACK or FAIL for the Job's JID by that time or the job will be released for re-execution." | https://github.com/contribsys/faktory/wiki/Worker-Lifecycle |
| resque | no statement found | https://github.com/resque/resque/blob/master/README.markdown |
| good_job | "Jobs will be automatically retried if the process is interrupted while performing a job" | https://github.com/bensheldon/good_job/blob/main/README.md |
| solid_queue | "jobs in progress will be marked as failed so that they can be inspected" | https://github.com/rails/solid_queue/blob/main/README.md |
| graphile-worker | no statement found | https://worker.graphile.org/docs/job-queue (404) ; https://worker.graphile.org/docs/tasks |
| pg-boss | no statement found | https://pgboss.io/ |
| river | "These jobs will eventually be rescued so they can be reworked, but not for an hour" | https://riverqueue.com/docs/graceful-shutdown |
| oban | "Any jobs left running after the shutdown grace period may be rescued later." | https://oban.hexdocs.pm/Oban.html |
| agenda | "The lock is useful if the job crashes or times out." | https://github.com/agenda/agenda/blob/main/README.md |
| apalis (Postgres and Redis) | no statement found | https://docs.rs/apalis/latest/apalis/ |

## Notes
- All 12 quotes verified verbatim against the live pages on 2026-11-30 (raw page fetch + exact string match). Oban checked at hexdocs.pm/oban/Oban.html.
- celery (reliable) row: the quote is from the `task_reject_on_worker_lost` entry and describes behaviour WITHOUT that setting (acks_late alone still acks when the child dies); the setting exists to change it. Quote it with that context.
- rq: page only describes graceful SIGINT/SIGTERM ("the worker wait until the currently running task is finished, stop the work loop and gracefully register its own death."); nothing on crash or SIGKILL.
- dramatiq: docs only say "Dramatiq assumes all actors are idempotent."; no explicit delivery guarantee found.
- asynq: Life-of-a-Task wiki lacks crash/lease text; not checked README.
- resque: README only mentions immediate shutdown on TERM causing `Resque::TermException`.
- graphile-worker / pg-boss: checked pages did not state crash behavior; pg-boss only says "automatic retries with exponential backoff".
- apalis: only a feature-legend line, "Task leases: time-limited task ownership, visibility timeouts, or orphan recovery."; no per-backend guarantee. Postgres and Redis not distinguished.
- river: quote is from the "Stuck programs" section (crash or forced stop); the job-retries page had nothing on crashes.
- oban: quote covers shutdown grace period only; Lifeline plugin described as rescuing orphaned jobs but no exact crash quote captured.
- agenda: quote is indirect; README fetch also indicated default lock lifetime of 10 minutes (not verbatim-verified).
- solid_queue: quote is for signal-kill; a dead process's jobs are failed via heartbeat prune (ProcessPrunedError), not verbatim-verified.
- celery acks_late default quote is from the tasks page; the config page text read was truncated at 100k chars.
