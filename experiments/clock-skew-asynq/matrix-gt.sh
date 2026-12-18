#!/bin/bash
cd "$(dirname "$0")"; date > results/gt.started
cat trials-gt.txt | xargs -P 4 -I{} bash -c 'IFS="|" read s j t img <<<"{}"; IMG=${img:-aq-skew} ./run.sh "$s" "$j" "$t" >/dev/null'
date > results/gt.done
