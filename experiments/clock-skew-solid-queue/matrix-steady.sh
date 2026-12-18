#!/bin/bash
cd "$(dirname "$0")"
date > results/steady.started
cat trials-steady.txt | xargs -P 5 -I{} bash -c 'IFS="|" read m s j t e <<<"{}"; ./run.sh "$m" "$s" "$j" "$t" "$e" >/dev/null'
date > results/steady.done
