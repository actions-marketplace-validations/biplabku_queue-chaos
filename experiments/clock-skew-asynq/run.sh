#!/bin/bash
# One trial. Usage: run.sh SKEW(Go duration, e.g. 90s or 0s) JOB_S TAG
# A (true clock) starts, gets 4 tasks of JOB_S s; B (wall clock +SKEW) starts 5 s later. B's recoverer runs every 60 s.
set -u; SKEW=$1; JOB_S=$2; TAG=$3; N=aq-$TAG; OUT=results/$TAG.log
{
docker network create $N >/dev/null
docker run -d --rm --name $N-redis --network $N --network-alias redis redis:7 >/dev/null; sleep 2
docker run -d --rm --name $N-A --network $N -e HOSTNAME_TAG=A ${IMG:-aq-skew} qa serve >/dev/null; sleep 3
docker run --rm --network $N ${IMG:-aq-skew} qa enqueue 4 $JOB_S; sleep 5
docker run -d --rm --name $N-B --network $N -e HOSTNAME_TAG=B -e QC_SKEW=$SKEW ${IMG:-aq-skew} qa serve >/dev/null
sleep $((JOB_S + 120))
echo "--- events (real docker timestamps)"
for h in A B; do docker logs -t $N-$h 2>&1 | awk -v h=$h '{ $1 = $1 " [" h "]"; print }' ; done | sort
docker rm -f $N-A $N-B $N-redis >/dev/null 2>&1; docker network rm $N >/dev/null
} > $OUT 2>&1
python3 - "$OUT" "$TAG" "$SKEW" <<'PY' | tee -a results/summary.csv
import sys,re,collections
out,tag,skew=sys.argv[1:]; ev=collections.defaultdict(list)
for l in open(out):
    m=re.match(r'(\S+) \[\w\] (A|B) (START|END|CANCELED) (\d+)',l)
    if m: ev[int(m[4])].append((m[1],m[2],m[3]))
dup=conc=0
for tid,e in ev.items():
    starts=[x for x in e if x[2]=='START']
    if len(starts)>1:
        dup+=1
        # concurrent if a second START happens before the first run's END/CANCELED
        first=starts[0]; end=[x for x in e if x[1]==first[1] and x[2]!='START' and x[0]>first[0]]
        if not end or starts[1][0] < min(x[0] for x in end): conc+=1
ends=sum(1 for e in ev.values() for x in e if x[2]=='END'); canc=sum(1 for e in ev.values() for x in e if x[2]=='CANCELED')
runs=[sum(1 for x in e if x[2]=="START") for e in ev.values()]
print(f"{tag},skew={skew},tasks={len(ev)},max_runs_per_task={max(runs) if runs else 0},total_starts={sum(runs)},rerun_tasks={dup},concurrent_reruns={conc},END_events={ends},CANCELED={canc}")
PY
