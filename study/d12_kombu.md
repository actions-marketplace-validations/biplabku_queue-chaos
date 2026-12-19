checker 0.6: 6 valid runs (6 fault-matrix, 0 mutant/historical), 0 invalid skipped, 0 without events log
  results-kombu-ab2-base: 3
  results-kombu-ab2-pr: 3
verdict changes vs stored result: 0 runs

| exp | queue | backend | mode | fault | runs | jobs | lost (95% CI %) | concurrent (95% CI %) | dup_unexplained (95% CI %) | lease_overlap (95% CI %) |
|---|---|---|---|---|---|---|---|---|---|---|
| kombu-ab2-base | _local | redis | reliable | partition | 3 | 1800 | 9 [0.26-0.95] | 0 | 0 | 0 |
| kombu-ab2-pr | _local | redis | reliable | partition | 3 | 1800 | 0 | 0 | 0 | 0 |
