#!/usr/bin/env python3
"""Add seeds to the main-study cells so each has N runs (paper revision, Dec 2026).

Cells = (queue, backend, mode, fault[-phase]) from the same result dirs paper_tables.py uses.
Each cell is rerun with its most common saved config (seed/out replaced). Cells with any
anomaly in the saved runs get --hot seeds in total, clean cells get --cold.
New runs go to --out/<queue>-<backend>-<mode>-<fault>/s<seed>; existing outputs are skipped,
so the script can be stopped and restarted.

  python3 tools/seed_rerun.py --plan                # print the plan only
  python3 tools/seed_rerun.py --run [--limit N]     # run (use caffeinate -is)
"""
import argparse, collections, glob, json, os, re, subprocess, sys, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, ROOT)
sys.path.insert(0, os.path.join(ROOT, "scripts"))
from paper_tables import queue_name, SKIP, SEPARATE  # noqa: E402
from report import CLASSES  # noqa: E402

ARGS = ["backend", "fault", "mix", "disk_mb", "diskfull_s", "disk_margin_mb", "jobs", "work_ms", "long_every",
        "long_ms", "workers", "concurrency", "stuck_ms", "fault_every", "pause_s", "partition_s", "grace_s",
        "fault_window", "drain", "rate", "faults", "phase", "phase_delay_ms", "phase_timeout_s", "term_scope",
        "contract"]
SKIPKEYS = {"seed", "out"}
MATRIX_FAULTS = {"kill", "term", "pause", "broker-restart", "partition", "diskfull"}


def cell_key(r):
    c = r["config"]
    fault = c.get("fault", "?") + (f"-{c['phase']}" if c.get("phase") not in (None, "", "any") else "")
    return (queue_name(c), c.get("backend", "?"), r.get("mode", "") or "-", fault)


def load():
    cells = collections.defaultdict(list)
    for d in sorted(glob.glob(os.path.join(ROOT, "results*"))):
        b = os.path.basename(d)
        if not os.path.isdir(d) or SKIP.search(b) or SEPARATE.search(b) or b.startswith("results-seeds"):
            continue
        for jf in glob.glob(os.path.join(d, "**", "*.json"), recursive=True):
            try:
                r = json.load(open(jf))
                r["config"]
            except Exception:
                continue
            if "result" not in r:
                continue
            cells[cell_key(r)].append(r)
    return cells


def plan(cells, hot, cold):
    out = []
    for key, runs in sorted(cells.items()):
        if key[3] not in MATRIX_FAULTS or key[0] == "?" or key[0].startswith(("asyncq", "_local")):
            continue
        cfgs = collections.Counter(json.dumps({k: v for k, v in r["config"].items() if k not in SKIPKEYS},
                                              sort_keys=True) for r in runs)
        cfg = json.loads(cfgs.most_common(1)[0][0])
        same = [r for r in runs if json.dumps({k: v for k, v in r["config"].items() if k not in SKIPKEYS},
                                              sort_keys=True) == cfgs.most_common(1)[0][0]]
        # matrix tags L (loss) and X (concurrent execution); redelivery/dup_complete are normal at-least-once
        anomalous = any(len(r["result"].get(c, [])) for r in runs for c in ("lost", "concurrent"))
        have = sorted({r["config"].get("seed", 0) for r in same})
        target = hot if anomalous else cold
        need = [s for s in range(1, target + 1) if s not in have][: max(0, target - len(have))]
        mode = runs[0].get("mode", "") or ""
        out.append(dict(key=key, cfg=cfg, mode=mode, have=len(have), target=target, need=need,
                        hot=anomalous, variants=len(cfgs)))
    return out


def cmd_for(p, seed, outdir):
    c = p["cfg"]
    a = ["python3", "chaos.py", "--adapter", c["adapter"], "--seed", str(seed), "--out", outdir]
    for k in ARGS:
        if k in c and c[k] not in (None, ""):
            a += ["--" + k.replace("_", "-"), str(c[k])]
    if c.get("supervise"):
        a.append("--supervise")
    return a


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--hot", type=int, default=20)
    ap.add_argument("--cold", type=int, default=10)
    ap.add_argument("--out", default="results-seeds20")
    ap.add_argument("--plan", action="store_true")
    ap.add_argument("--run", action="store_true")
    ap.add_argument("--limit", type=int, default=0)
    a = ap.parse_args()
    ps = plan(load(), a.hot, a.cold)
    total = sum(len(p["need"]) for p in ps)
    if a.plan or not a.run:
        for p in ps:
            flag = "HOT " if p["hot"] else "cold"
            print(f"{flag} {'/'.join(p['key'])}: have {p['have']} -> {p['target']} (+{len(p['need'])})"
                  f"{'  [' + str(p['variants']) + ' configs]' if p['variants'] > 1 else ''}")
        print(f"cells {len(ps)} (hot {sum(p['hot'] for p in ps)}), new runs {total}")
        return
    os.chdir(ROOT)
    log = open(os.path.join(a.out + ".progress.log"), "a")
    done = 0
    # interleave cells so a partial run still covers every cell
    queue = [(p, s) for i in range(max((len(p["need"]) for p in ps), default=0)) for p in ps if i < len(p["need"])
             for s in [p["need"][i]]]
    for p, s in queue:
        name = re.sub(r"[^\w.-]+", "_", "-".join(p["key"]))
        outdir = os.path.join(a.out, name, f"s{s}")
        if glob.glob(os.path.join(outdir, "*.json")):
            continue
        os.makedirs(outdir, exist_ok=True)
        env = dict(os.environ, CHAOS_MODE=p["mode"])
        t = time.time()
        r = subprocess.run(cmd_for(p, s, outdir), env=env, capture_output=True, text=True)
        line = next((l for l in r.stdout.splitlines() if "jobs=" in l), r.stderr.strip()[-200:])
        log.write(f"{time.strftime('%F %T')} {name} s{s} rc={r.returncode} {time.time() - t:.0f}s {line}\n")
        log.flush()
        done += 1
        if a.limit and done >= a.limit:
            break


if __name__ == "__main__":
    main()
