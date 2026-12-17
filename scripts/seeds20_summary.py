#!/usr/bin/env python3
"""Summarise the extended-seed campaign (results-seeds20) against the seed_rerun plan.
Usage: python3 scripts/paper_tables.py --md > T.md; python3 tools/seed_rerun.py --plan > P.txt
       python3 scripts/seeds20_summary.py T.md P.txt
Prints totals for hot/cold cells and lists every cell whose new runs show lost/concurrent/dup_unexplained."""
import re, sys
T, P = sys.argv[1], sys.argv[2]
plan = {}
for l in open(P):
    m = re.match(r"(hot|cold)\s+(\S+)/(\S+)/(\S+)/(\S+): have (\d+) -> (\d+)", l.strip(), re.I)
    if m: plan[(m[2], m[3], m[4], m[5])] = (m[1].lower(), int(m[6]), int(m[7]))
num = lambda s: 0 if s == "0" else int(s.split()[0].replace(",", ""))
rows = {}
for l in open(T):
    c = [x.strip() for x in l.strip().strip("|").split("|")]
    if len(c) >= 11 and c[0] == "seeds20":
        rows[(c[1], c[2], c[3], c[4])] = dict(runs=int(c[5]), jobs=int(c[6].replace(",", "")), lost=num(c[7]), conc=num(c[8]), dup=num(c[9]))
for kind in ("cold", "hot"):
    ks = [k for k, v in plan.items() if v[0] == kind]
    got = [rows[k] for k in ks if k in rows]
    print(f"{kind}: cells={len(ks)} with_new_runs={len(got)} new_runs={sum(r['runs'] for r in got)} new_jobs={sum(r['jobs'] for r in got)}"
          f" seeds_before_min={min((plan[k][1] for k in ks), default=0)} target={sorted({plan[k][2] for k in ks})}")
print("cells with anomalies in new runs (kind, cell, runs, lost, concurrent, dup_unexplained):")
for k, r in sorted(rows.items()):
    if r["lost"] or r["conc"] or r["dup"]:
        print(f"  {plan.get(k, ('?',))[0]:4} {'/'.join(k):40} runs={r['runs']:3} lost={r['lost']} conc={r['conc']} dup={r['dup']}")
missing = [k for k in rows if k not in plan]
if missing: print("not in plan:", missing)

# Per-run reproduction for every cell with anomalies (from each run's saved result, checker 0.6).
import glob, json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
print("\nper-run: cell  kind  runs_with[lost,conc,dup]/runs  (old seeds before)")
for d in sorted(glob.glob(os.path.join(ROOT, "results-seeds20", "*"))):
    if not os.path.isdir(d): continue
    n = 0; hit = [0, 0, 0]
    for jf in glob.glob(os.path.join(d, "s*", "*.json")):
        r = json.load(open(jf)).get("result", {})
        if not r: continue
        n += 1
        for i, key in enumerate(("lost", "concurrent", "dup_unexplained")):
            if r.get(key): hit[i] += 1
    name = os.path.basename(d)
    k = next((k for k in plan if f"{k[0]}-{k[1]}-{k[3] if k[2]=='-' else k[2]+'-'+k[3]}" in name or name.startswith(f"{k[0]}-{k[1]}-") and name.endswith(k[3]) and (k[2] == '-' or k[2] in name)), None)
    kind = plan[k][0] if k else "?"; before = plan[k][1] if k else "?"
    print(f"  {name:45} {kind:4} {hit}/{n}  (before {before})")
