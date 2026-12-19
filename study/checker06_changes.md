checker 0.6: 1322 valid runs (1178 fault-matrix, 144 mutant/historical), 1 invalid skipped, 127 without events log
  results-asynq-smoke: 13
  results-celery-partition-long: 3
  results-celery-unacked: 3
  results-d10: 252
  results-d14: 179
  results-goodjob-smoke-v2: 2
  results-harsh: 360
  results-historical: 58
  results-killonly: 6
  results-kombu-ab2-base: 3
  results-kombu-ab2-pr: 3
  results-mergetest: 4
  results-mutants: 86
  results-oban-smoke: 7
  results-oban-smoke-mixlock: 1
  results-oban-smoke-nosup: 7
  results-partition: 160
  results-partition-smoke: 4
  results-pgboss-smoke: 8
  results-poison: 62
  results-resource: 47
  results-restart: 6
  results-river-smoke: 7
  results-rq-smoke: 9
  results-sidekiq-smoke: 15
  results-sidekiq-trace: 8
  results-sidekiq-trace-mixed: 3
  results-triage: 6
verdict changes vs stored result: 21 runs
  results-d10/river/pause-s1/postgres-pause-seed1-1795927696.json (was 0.5): lease_overlap 1->0
  results-d10/river/pause-s3/postgres-pause-seed3-1795927783.json (was 0.5): lease_overlap 1->0
  results-d14/sidekiq/term-start-s2/redis-term-seed2-1796003720.json (was 0.5): concurrent 4->0
  results-d14/sidekiq/term-start-s1/redis-term-seed1-1796003637.json (was 0.5): concurrent 4->0
  results-harsh/sidekiq/s10/redis-mix-seed10-1795912682.json (was 0.5): concurrent 1->0
  results-harsh/sidekiq/s16/redis-mix-seed16-1795911237.json (was 0.5): concurrent 1->0
  results-harsh/sidekiq/s20/redis-mix-seed20-1795912212.json (was 0.5): concurrent 1->0
  results-harsh/sidekiq/s6/redis-mix-seed6-1795911881.json (was 0.5): concurrent 2->0
  results-harsh/sidekiq/s7/redis-mix-seed7-1795912124.json (was 0.5): concurrent 2->0
  results-harsh/sidekiq/s14/redis-mix-seed14-1795910750.json (was 0.5): concurrent 2->0
  results-harsh/sidekiq/s15/redis-mix-seed15-1795910994.json (was 0.5): concurrent 2->0
  results-harsh/sidekiq/s12/redis-mix-seed12-1795913169.json (was 0.5): concurrent 2->0
  results-harsh/asynq/s4/redis-mix-seed4-1795913381.json (was 0.5): concurrent 1->0
  results-harsh/asynq/s16/redis-mix-seed16-1795912524.json (was 0.5): concurrent 1->0
  results-harsh/asynq/s7/redis-mix-seed7-1795913649.json (was 0.5): concurrent 1->0
  results-harsh/arq/s17/redis-mix-seed17-1795925102.json (was 0.5): concurrent 1->0
  results-harsh/arq/s16/redis-mix-seed16-1795925007.json (was 0.5): concurrent 1->0
  results-harsh/arq/s15/redis-mix-seed15-1795924913.json (was 0.5): concurrent 1->0
  results-resource/disk/apalis-pg/s5/postgres-diskfull-seed5-1795934699.json (was 0.5): concurrent 7->0
  results-resource/disk/apalis-pg/s2/postgres-diskfull-seed2-1795934471.json (was 0.5): lease_overlap 8->5
  results-river-smoke/pause/postgres-pause-seed1-1795885413.json (was 0.5): lease_overlap 1->0

| exp | queue | backend | mode | fault | runs | jobs | lost (95% CI %) | concurrent (95% CI %) | dup_unexplained (95% CI %) | lease_overlap (95% CI %) |
|---|---|---|---|---|---|---|---|---|---|---|
| asynq-smoke | hibiken-asynq | redis | - | broker-restart | 1 | 600 | 0 | 0 | 0 | 0 |
| asynq-smoke | hibiken-asynq | redis | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| asynq-smoke | hibiken-asynq | redis | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| asynq-smoke | hibiken-asynq | redis | - | partition | 1 | 600 | 0 | 0 | 0 | 0 |
| asynq-smoke | hibiken-asynq | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 8 [0.23-0.87] |
| asynq-smoke | hibiken-asynq | redis | - | term | 6 | 2800 | 0 | 0 | 0 | 0 |
| celery-partition-long | celery | redis | reliable | partition | 3 | 1800 | 9 [0.26-0.95] | 0 | 0 | 0 |
| celery-unacked | celery | redis | reliable | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | arq | redis | - | broker-restart | 3 | 1800 | 788 [41.50-46.08] | 0 | 0 | 0 |
| d10 | arq | redis | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | arq | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | arq | redis | - | partition | 3 | 1800 | 1536 [83.62-86.89] | 0 | 0 | 0 |
| d10 | arq | redis | - | pause | 3 | 1800 | 28 [1.08-2.24] | 0 | 0 | 0 |
| d10 | arq | redis | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | dramatiq | redis | - | broker-restart | 3 | 1800 | 8 [0.23-0.87] | 0 | 0 | 0 |
| d10 | dramatiq | redis | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | dramatiq | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | dramatiq | redis | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | dramatiq | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 14 [0.46-1.30] |
| d10 | dramatiq | redis | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | faktory | faktory | - | broker-restart | 3 | 1780 | 0 | 0 | 0 | 0 |
| d10 | faktory | faktory | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | faktory | faktory | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | faktory | faktory | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | faktory | faktory | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | faktory | faktory | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | good_job | postgres | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | good_job | postgres | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | good_job | postgres | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | good_job | postgres | - | partition | 3 | 1800 | 0 | 1 [0.01-0.31] | 0 | 0 |
| d10 | good_job | postgres | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | good_job | postgres | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | graphile-worker | postgres | - | broker-restart | 3 | 1800 | 764 [40.18-44.74] | 0 | 0 | 0 |
| d10 | graphile-worker | postgres | - | kill | 3 | 1800 | 24 [0.90-1.98] | 0 | 0 | 0 |
| d10 | graphile-worker | postgres | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | graphile-worker | postgres | - | partition | 3 | 1800 | 848 [44.81-49.42] | 0 | 0 | 0 |
| d10 | graphile-worker | postgres | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | graphile-worker | postgres | - | term | 4 | 1600 | 40 [1.84-3.39] | 0 | 0 | 0 |
| d10 | hibiken-asynq | redis | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | hibiken-asynq | redis | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | hibiken-asynq | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | hibiken-asynq | redis | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | hibiken-asynq | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | hibiken-asynq | redis | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | huey | redis | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | huey | redis | - | kill | 3 | 1800 | 21 [0.76-1.78] | 0 | 0 | 0 |
| d10 | huey | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | huey | redis | - | partition | 3 | 1800 | 44 [1.83-3.27] | 0 | 0 | 0 |
| d10 | huey | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | huey | redis | - | term | 4 | 1600 | 40 [1.84-3.39] | 0 | 0 | 0 |
| d10 | oban | postgres | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | oban | postgres | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | oban | postgres | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | oban | postgres | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | oban | postgres | - | pause | 3 | 1800 | 0 | 0 | 0 | 20 [0.72-1.71] |
| d10 | oban | postgres | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | pg-boss | postgres | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | pg-boss | postgres | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | pg-boss | postgres | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | pg-boss | postgres | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | pg-boss | postgres | - | pause | 3 | 1800 | 0 | 0 | 0 | 20 [0.72-1.71] |
| d10 | pg-boss | postgres | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | resque | redis | - | broker-restart | 3 | 1800 | 1392 [75.34-79.21] | 0 | 0 | 0 |
| d10 | resque | redis | - | kill | 3 | 1800 | 23 [0.85-1.91] | 0 | 0 | 0 |
| d10 | resque | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | resque | redis | - | partition | 3 | 1800 | 1504 [81.77-85.20] | 0 | 0 | 0 |
| d10 | resque | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | resque | redis | - | term | 4 | 1600 | 48 [2.27-3.96] | 0 | 0 | 0 |
| d10 | river | postgres | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | river | postgres | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | river | postgres | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | river | postgres | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | river | postgres | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | river | postgres | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | rq | redis | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | rq | redis | - | kill | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | rq | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | rq | redis | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | rq | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | rq | redis | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | sidekiq | redis | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | sidekiq | redis | - | kill | 3 | 1800 | 22 [0.81-1.84] | 0 | 0 | 0 |
| d10 | sidekiq | redis | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | sidekiq | redis | - | partition | 3 | 1800 | 37 [1.49-2.82] | 0 | 0 | 0 |
| d10 | sidekiq | redis | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | sidekiq | redis | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d10 | solid_queue | postgres | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | solid_queue | postgres | - | kill | 3 | 1800 | 17 [0.59-1.51] | 0 | 0 | 0 |
| d10 | solid_queue | postgres | - | none | 2 | 1200 | 0 | 0 | 0 | 0 |
| d10 | solid_queue | postgres | - | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | solid_queue | postgres | - | pause | 3 | 1800 | 0 | 0 | 0 | 0 |
| d10 | solid_queue | postgres | - | term | 4 | 1600 | 0 | 0 | 0 | 0 |
| d14 | agenda | mongo | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | agenda | mongo | - | none | 1 | 400 | 0 | 49 [9.39-15.83] | 60 [11.83-18.83] | 0 |
| d14 | agenda | mongo | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 20 [0.72-1.71] |
| d14 | agenda | mongo | - | term-start | 3 | 1200 | 21 [1.15-2.66] | 102 [7.05-10.21] | 118 [8.27-11.65] | 0 |
| d14 | apalis | postgres | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | apalis | postgres | - | none | 7 | 1052 | 2 [0.05-0.69] | 19 [1.16-2.80] | 99 [7.79-11.33] | 0 |
| d14 | apalis | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 32 [1.26-2.50] |
| d14 | apalis | postgres | - | term-start | 3 | 1200 | 18 [0.95-2.36] | 41 [2.53-4.60] | 206 [15.14-19.40] | 0 |
| d14 | apalis | redis | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | apalis | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 24 [0.90-1.98] |
| d14 | apalis | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | arq | redis | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | arq | redis | - | pause-end | 3 | 1800 | 22 [0.81-1.84] | 0 | 0 | 0 |
| d14 | arq | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | bullmq | redis | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | bullmq | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 5 [0.12-0.65] |
| d14 | bullmq | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | celery | redis | reliable | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | celery | redis | reliable | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | celery | redis | reliable | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | dramatiq | redis | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | dramatiq | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 14 [0.46-1.30] |
| d14 | dramatiq | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | faktory | faktory | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | faktory | faktory | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | faktory | faktory | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | good_job | postgres | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | good_job | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | good_job | postgres | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | graphile-worker | postgres | - | kill-end | 3 | 1800 | 25 [0.94-2.04] | 0 | 0 | 0 |
| d14 | graphile-worker | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | graphile-worker | postgres | - | term-start | 3 | 1200 | 28 [1.62-3.35] | 0 | 0 | 0 |
| d14 | hibiken-asynq | redis | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | hibiken-asynq | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | hibiken-asynq | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | huey | redis | - | kill-end | 3 | 1800 | 17 [0.59-1.51] | 0 | 0 | 0 |
| d14 | huey | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | huey | redis | - | term-start | 3 | 1200 | 28 [1.62-3.35] | 0 | 0 | 0 |
| d14 | oban | postgres | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | oban | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 11 [0.34-1.09] |
| d14 | oban | postgres | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | pg-boss | postgres | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | pg-boss | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 25 [0.94-2.04] |
| d14 | pg-boss | postgres | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | resque | redis | - | kill-end | 3 | 1800 | 18 [0.63-1.58] | 0 | 0 | 0 |
| d14 | resque | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | resque | redis | - | term-start | 3 | 1200 | 36 [2.17-4.13] | 0 | 0 | 0 |
| d14 | river | postgres | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | river | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 2 [0.03-0.40] |
| d14 | river | postgres | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | rq | redis | - | kill-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | rq | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | rq | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | sidekiq | redis | - | kill-end | 3 | 1800 | 23 [0.85-1.91] | 0 | 0 | 0 |
| d14 | sidekiq | redis | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | sidekiq | redis | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| d14 | solid_queue | postgres | - | kill-end | 3 | 1800 | 26 [0.99-2.11] | 0 | 0 | 0 |
| d14 | solid_queue | postgres | - | pause-end | 3 | 1800 | 0 | 0 | 0 | 0 |
| d14 | solid_queue | postgres | - | term-start | 3 | 1200 | 0 | 0 | 0 | 0 |
| goodjob-smoke-v2 | good_job | postgres | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| goodjob-smoke-v2 | good_job | postgres | - | none | 1 | 600 | 0 | 0 | 0 | 0 |
| harsh | apalis | postgres | - | mix | 20 | 24390 | 0 | 1 [0.00-0.02] | 3 [0.00-0.04] | 0 |
| harsh | apalis | redis | - | mix | 20 | 36000 | 0 | 7 [0.01-0.04] | 17 [0.03-0.08] | 0 |
| harsh | arq | redis | - | mix | 20 | 36000 | 3 [0.00-0.02] | 0 | 0 | 0 |
| harsh | bullmq | redis | - | mix | 20 | 36000 | 11 [0.02-0.05] | 0 | 0 | 0 |
| harsh | celery | redis | reliable | mix | 20 | 36000 | 31 [0.06-0.12] | 16 [0.03-0.07] | 2 [0.00-0.02] | 0 |
| harsh | dramatiq | redis | - | mix | 20 | 36000 | 3 [0.00-0.02] | 0 | 3 [0.00-0.02] | 0 |
| harsh | faktory | faktory | - | mix | 20 | 9120 | 0 | 0 | 0 | 0 |
| harsh | good_job | postgres | - | mix | 20 | 32760 | 0 | 169 [0.44-0.60] | 1 [0.00-0.02] | 0 |
| harsh | graphile-worker | postgres | - | mix | 20 | 36000 | 340 [0.85-1.05] | 0 | 0 | 0 |
| harsh | hibiken-asynq | redis | - | mix | 20 | 35160 | 0 | 0 | 0 | 0 |
| harsh | huey | redis | - | mix | 20 | 36000 | 263 [0.65-0.82] | 0 | 0 | 0 |
| harsh | oban | postgres | - | mix | 20 | 36000 | 0 | 14 [0.02-0.07] | 0 | 0 |
| harsh | pg-boss | postgres | - | mix | 20 | 36000 | 0 | 0 | 0 | 0 |
| harsh | resque | redis | - | mix | 20 | 36000 | 222 [0.54-0.70] | 0 | 0 | 0 |
| harsh | river | postgres | - | mix | 20 | 36000 | 0 | 0 | 0 | 0 |
| harsh | rq | redis | - | mix | 20 | 36000 | 3 [0.00-0.02] | 0 | 1 [0.00-0.02] | 0 |
| harsh | sidekiq | redis | - | mix | 20 | 36000 | 218 [0.53-0.69] | 0 | 0 | 0 |
| harsh | solid_queue | postgres | - | mix | 20 | 34140 | 108 [0.26-0.38] | 17 [0.03-0.08] | 2 [0.00-0.02] | 0 |
| killonly | apalis | redis | - | kill | 3 | 5400 | 0 | 0 | 0 | 0 |
| killonly | dramatiq | redis | - | kill | 3 | 5400 | 0 | 0 | 0 | 0 |
| kombu-ab2-base | _local | redis | reliable | partition | 3 | 1800 | 9 [0.26-0.95] | 0 | 0 | 0 |
| kombu-ab2-pr | _local | redis | reliable | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
| mergetest | rq | redis | - | clockskew | 2 | 200 | 0 | 0 | 0 | 0 |
| mergetest | rq | redis | - | cmdhold | 1 | 100 | 0 | 0 | 0 | 0 |
| mergetest | rq | redis | - | kill | 1 | 200 | 0 | 0 | 0 | 0 |
| oban-smoke | oban | postgres | - | broker-restart | 1 | 600 | 0 | 0 | 0 | 0 |
| oban-smoke | oban | postgres | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| oban-smoke | oban | postgres | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| oban-smoke | oban | postgres | - | partition | 1 | 600 | 0 | 0 | 0 | 0 |
| oban-smoke | oban | postgres | - | pause | 1 | 600 | 0 | 0 | 0 | 8 [0.68-2.61] |
| oban-smoke | oban | postgres | - | term | 2 | 800 | 0 | 0 | 0 | 0 |
| oban-smoke-mixlock | oban | postgres | - | none | 1 | 300 | 288 [93.14-97.70] | 0 | 0 | 0 |
| oban-smoke-nosup | oban | postgres | - | broker-restart | 1 | 600 | 0 | 0 | 0 | 0 |
| oban-smoke-nosup | oban | postgres | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| oban-smoke-nosup | oban | postgres | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| oban-smoke-nosup | oban | postgres | - | partition | 1 | 600 | 0 | 0 | 0 | 0 |
| oban-smoke-nosup | oban | postgres | - | pause | 1 | 600 | 0 | 0 | 0 | 11 [1.03-3.25] |
| oban-smoke-nosup | oban | postgres | - | term | 2 | 800 | 0 | 0 | 0 | 0 |
| partition | apalis | postgres | - | partition | 20 | 12000 | 0 | 0 | 0 | 0 |
| partition | apalis | redis | - | partition | 20 | 12000 | 0 | 0 | 0 | 0 |
| partition | asyncq | postgres | - | partition | 20 | 12000 | 0 | 0 | 0 | 45 [0.28-0.50] |
| partition | asyncq | redis | - | partition | 20 | 12000 | 0 | 0 | 0 | 0 |
| partition | asyncq-0.1.9 | redis | - | partition | 20 | 12000 | 12 [0.06-0.17] | 172 [1.24-1.66] | 83 [0.56-0.86] | 98 [0.67-0.99] |
| partition | bullmq | redis | - | partition | 20 | 12000 | 0 | 0 | 0 | 0 |
| partition | celery | redis | default | partition | 20 | 12000 | 71 [0.47-0.75] | 0 | 0 | 0 |
| partition | celery | redis | reliable | partition | 20 | 12000 | 46 [0.29-0.51] | 0 | 0 | 0 |
| partition-smoke | asyncq | redis | - | partition | 2 | 1200 | 0 | 0 | 0 | 0 |
| partition-smoke | asyncq-0.1.9 | redis | - | partition | 2 | 1200 | 0 | 16 [0.82-2.15] | 0 | 24 [1.35-2.96] |
| pgboss-smoke | pg-boss | postgres | - | broker-restart | 1 | 600 | 0 | 0 | 0 | 0 |
| pgboss-smoke | pg-boss | postgres | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| pgboss-smoke | pg-boss | postgres | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| pgboss-smoke | pg-boss | postgres | - | partition | 1 | 600 | 0 | 0 | 0 | 0 |
| pgboss-smoke | pg-boss | postgres | - | pause | 1 | 600 | 0 | 0 | 0 | 4 [0.26-1.70] |
| pgboss-smoke | pg-boss | postgres | - | term | 3 | 1400 | 0 | 0 | 0 | 0 |
| poison | agenda | mongo | - | none | 3 | 900 | 21 [1.53-3.54] | 0 | 0 | 0 |
| poison | apalis | postgres | - | none | 3 | 900 | 32 [2.53-4.98] | 0 | 0 | 0 |
| poison | apalis | redis | - | none | 3 | 900 | 70 [6.20-9.71] | 0 | 0 | 0 |
| poison | arq | redis | - | none | 3 | 900 | 43 [3.57-6.37] | 0 | 0 | 0 |
| poison | bullmq | redis | - | none | 4 | 1200 | 24 [1.35-2.96] | 0 | 0 | 0 |
| poison | celery | redis | reliable | none | 4 | 1200 | 24 [1.35-2.96] | 24 [1.35-2.96] | 0 | 0 |
| poison | dramatiq | redis | - | none | 3 | 900 | 60 [5.21-8.49] | 0 | 0 | 0 |
| poison | faktory | faktory | - | none | 3 | 900 | 25 [1.89-4.07] | 0 | 0 | 0 |
| poison | good_job | postgres | - | none | 4 | 1200 | 856 [68.71-73.82] | 20 [1.08-2.56] | 0 | 0 |
| poison | graphile-worker | postgres | - | none | 3 | 900 | 38 [3.09-5.74] | 0 | 0 | 0 |
| poison | hibiken-asynq | redis | - | none | 3 | 900 | 44 [3.66-6.50] | 0 | 0 | 0 |
| poison | huey | redis | - | none | 3 | 900 | 53 [4.53-7.62] | 0 | 0 | 0 |
| poison | oban | postgres | - | none | 3 | 900 | 32 [2.53-4.98] | 0 | 0 | 0 |
| poison | pg-boss | postgres | - | none | 3 | 900 | 33 [2.62-5.10] | 0 | 0 | 0 |
| poison | resque | redis | - | none | 3 | 900 | 18 [1.27-3.14] | 0 | 0 | 0 |
| poison | river | postgres | - | none | 4 | 1200 | 57 [3.68-6.10] | 0 | 0 | 0 |
| poison | rq | redis | - | none | 3 | 900 | 18 [1.27-3.14] | 18 [1.27-3.14] | 0 | 0 |
| poison | sidekiq | redis | - | none | 4 | 1200 | 73 [4.87-7.58] | 0 | 0 | 0 |
| poison | solid_queue | postgres | - | none | 3 | 900 | 72 [6.40-9.96] | 0 | 0 | 0 |
| resource | apalis | postgres | - | diskfull | 5 | 2580 | 0 | 0 | 10 [0.21-0.71] | 33 [0.91-1.79] |
| resource | good_job | postgres | - | diskfull | 5 | 1700 | 0 | 0 | 5 [0.13-0.69] | 0 |
| resource | graphile-worker | postgres | - | diskfull | 5 | 2960 | 0 | 0 | 0 | 0 |
| resource | oban | postgres | - | diskfull | 12 | 9200 | 0 | 15 [0.10-0.27] | 16 [0.11-0.28] | 1 [0.00-0.06] |
| resource | pg-boss | postgres | - | diskfull | 5 | 2520 | 0 | 0 | 2 [0.02-0.29] | 0 |
| resource | river | postgres | - | diskfull | 5 | 2240 | 0 | 0 | 0 | 0 |
| resource | solid_queue | postgres | - | diskfull | 10 | 5800 | 0 | 16 [0.17-0.45] | 41 [0.52-0.96] | 0 |
| restart | oban | postgres | - | broker-restart | 3 | 5400 | 0 | 0 | 0 | 0 |
| restart | solid_queue | postgres | - | broker-restart | 3 | 5070 | 0 | 14 [0.16-0.46] | 1 [0.00-0.11] | 0 |
| river-smoke | river | postgres | - | broker-restart | 1 | 600 | 0 | 0 | 0 | 0 |
| river-smoke | river | postgres | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| river-smoke | river | postgres | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| river-smoke | river | postgres | - | partition | 1 | 600 | 0 | 0 | 0 | 0 |
| river-smoke | river | postgres | - | pause | 1 | 600 | 0 | 0 | 0 | 0 |
| river-smoke | river | postgres | - | term | 2 | 800 | 0 | 0 | 0 | 0 |
| rq-smoke | rq | redis | - | broker-restart | 2 | 1200 | 546 [42.70-48.33] | 0 | 0 | 0 |
| rq-smoke | rq | redis | - | kill | 1 | 600 | 0 | 0 | 0 | 0 |
| rq-smoke | rq | redis | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| rq-smoke | rq | redis | - | partition | 2 | 1200 | 546 [42.70-48.33] | 0 | 0 | 0 |
| rq-smoke | rq | redis | - | pause | 1 | 600 | 0 | 0 | 0 | 0 |
| rq-smoke | rq | redis | - | term | 2 | 800 | 0 | 0 | 0 | 0 |
| sidekiq-smoke | sidekiq | redis | - | broker-restart | 1 | 600 | 0 | 0 | 0 | 0 |
| sidekiq-smoke | sidekiq | redis | - | kill | 2 | 1200 | 5 [0.18-0.97] | 0 | 0 | 0 |
| sidekiq-smoke | sidekiq | redis | - | none | 1 | 300 | 0 | 0 | 0 | 0 |
| sidekiq-smoke | sidekiq | redis | - | partition | 2 | 1200 | 48 [3.03-5.26] | 0 | 0 | 0 |
| sidekiq-smoke | sidekiq | redis | - | pause | 1 | 600 | 0 | 0 | 0 | 0 |
| sidekiq-smoke | sidekiq | redis | - | term | 8 | 4800 | 5 [0.04-0.24] | 0 | 0 | 0 |
| sidekiq-trace | sidekiq | redis | - | term | 8 | 4800 | 2 [0.01-0.15] | 0 | 0 | 0 |
| sidekiq-trace-mixed | sidekiq | redis | - | term | 3 | 1800 | 1 [0.01-0.31] | 0 | 0 | 0 |
| triage | celery | redis | default | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
| triage | dramatiq | redis | - | broker-restart | 3 | 1800 | 0 | 0 | 0 | 0 |
