#!/bin/sh
# Stop seed_rerun.py cleanly after a given time: wait until a run finishes, then kill the runner.
# Usage: tools/stop_after.sh HH:MM <progress.log>
T=$1; LOG=$2
while [ "$(date +%H:%M)" \< "$T" ]; do sleep 60; done
n=$(wc -l < "$LOG")
while [ "$(wc -l < "$LOG")" -eq "$n" ]; do sleep 2; done
pkill -f "seed_rerun.py --run" && echo "$(date '+%F %T') stopped cleanly after $(wc -l < "$LOG") runs" >> "$LOG.stop"
