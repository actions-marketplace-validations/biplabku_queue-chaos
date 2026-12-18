#!/bin/bash
cd "$(dirname "$0")"
date > results/matrix.started
cat trials.txt | xargs -P 4 -I{} bash -c 'IFS="|" read m s j t e <<<"{}"; ./run.sh "$m" "$s" "$j" "$t" "$e" >/dev/null'
date > results/matrix.done
