#!/bin/bash
# One trial. Usage: run.sh MODE(boot|steady) SKEW JOB_S TAG [EXTRA docker -e flags for all app containers]
#  boot:   A starts, claims 4 jobs; then B (clock offset SKEW) starts -> B's supervisor prunes at boot.
#  steady: B (offset SKEW) starts first; A starts later and claims 4 jobs; B's periodic prune (every alive_threshold) runs while they run.
set -u; MODE=$1; SKEW=$2; JOB_S=$3; TAG=$4; EXTRA=${5:-}; N=sq-$TAG; OUT=results/$TAG.log
BQ=""; [ $MODE = steady ] && BQ="-e SQ_QUEUES=other"  # steady: B serves another queue, so only A runs the jobs
LIB=/usr/lib/aarch64-linux-gnu/faketime/libfaketime.so.1
{
docker network create $N >/dev/null
docker run -d --rm --name $N-db --network $N --network-alias db -e POSTGRES_PASSWORD=pw -e POSTGRES_DB=sq postgres:16 >/dev/null
until docker exec $N-db pg_isready -U postgres -d sq >/dev/null 2>&1; do sleep 1; done; sleep 2
R="docker run --rm --network $N $EXTRA -e HOSTNAME_TAG"
$R=setup sq-skew ruby app.rb setup
startA() { $R=A -d --name $N-A --hostname hostA sq-skew ruby app.rb supervise >/dev/null; }
startB() { docker run --rm --network $N $EXTRA $BQ -e HOSTNAME_TAG=B -d --name $N-B --hostname hostB -e LD_PRELOAD=$LIB -e FAKETIME="$SKEW" sq-skew ruby app.rb supervise >/dev/null; }
if [ $MODE = boot ]; then startA; sleep 8; $R=client sq-skew ruby app.rb enqueue 4 $JOB_S; sleep 6; startB; sleep $((JOB_S + 15))
else startB; sleep 20; startA; sleep 8; $R=client sq-skew ruby app.rb enqueue 4 $JOB_S; sleep $((JOB_S + 30)); fi
echo "--- report"; $R=report sq-skew ruby app.rb report
echo "--- host A log"; docker logs $N-A 2>&1 | tail -80
echo "--- host B log"; docker logs $N-B 2>&1 | tail -30
docker rm -f $N-A $N-B $N-db >/dev/null 2>&1; docker network rm $N >/dev/null
} > $OUT 2>&1
fin=$(grep -o 'jobs finished=[0-9]*' $OUT | cut -d= -f2); fail=$(grep -o 'failed=[0-9]*' $OUT | head -1 | cut -d= -f2)
ends=$(grep -c '^A .* END ' $OUT); pruned=$(grep -c 'ProcessPrunedError' $OUT)
echo "$TAG,$MODE,$SKEW,$JOB_S,\"$EXTRA\",finished=$fin,failed=$fail,ends=$ends,prune_msgs=$pruned" | tee -a results/summary.csv
