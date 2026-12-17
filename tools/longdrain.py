#!/usr/bin/env python3
"""Re-run one saved run with the same config and seed but a longer drain (delayed-recovery check).
Usage: python3 tools/longdrain.py RUN.json DRAIN_S OUTDIR"""
import json, os, subprocess, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from seed_rerun import cmd_for  # noqa: E402
jf, drain, out = sys.argv[1], sys.argv[2], sys.argv[3]
d = json.load(open(jf)); c = dict(d["config"]); c["drain"] = float(drain)
os.makedirs(out, exist_ok=True)
cmd = cmd_for({"cfg": c}, c["seed"], out)
env = dict(os.environ, CHAOS_MODE=d.get("mode", "") or "")  # same as seed_rerun
r = subprocess.run(cmd, env=env, capture_output=True, text=True, cwd=os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
print(next((l for l in r.stdout.splitlines() if "jobs=" in l), r.stderr[-300:]))
