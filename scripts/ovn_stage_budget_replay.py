#!/usr/bin/env python3
"""scripts/ovn_stage_budget_replay.py - read-only replay tools for package q-stage-budget (2026-11-29). Nothing here writes to the queue state.

  budget  --runs DIR [--since YYYY-MM-DD]       per-repo / per-kind timeout table, edit-landed-at-timeout share, pass-rate of long attempts that finished (needs stage_runs *.jsonl + -sN.log)
  unittest-defer --rows FILE --repo DIR [--ref R]   replay ovn_verify_defer.check_unittest over verify_gate_shadow rows (`Ran 0 tests` clauses): the progress file and tree are taken from git history at
                                                the row time; a DEFER verdict is a true positive when the target file is created by a later commit (within 7 days), a false positive when it never lands.
"""
import collections
import glob
import json
import os
import re
import subprocess
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import ovn_verify_defer as vd  # noqa: E402


def _git(repo, *a):
    r = subprocess.run(["git", "-C", repo] + list(a), capture_output=True, text=True, errors="replace")
    return r.stdout if r.returncode == 0 else None


def unittest_defer(rows_file, repo, ref="origin/overnight/feature"):
    tot = collections.Counter()
    out = []
    for l in open(rows_file, errors="replace"):
        if "Ran 0 tests" not in l or "unittest" not in l:
            continue
        m = re.match(r"(\S+) repo=(\S+) line=(\d+) result=\S+ rc=\S+ cmd=(.*?) tail=", l)
        if not m or m.group(2) != os.path.basename(repo.rstrip("/")):
            continue
        ts, ln, cmd = m.group(1), int(m.group(3)), m.group(4)
        tot["rows"] += 1
        t = vd.unittest_target(cmd)
        if not t:
            tot["no-target"] += 1
            continue
        epoch = time.strftime("%Y-%m-%dT%H:%M:%S", time.strptime(ts, "%Y-%m-%dT%H:%M:%SZ"))
        c = (_git(repo, "rev-list", "-1", "--before=%s +0000" % epoch, ref) or "").strip()
        if not c:
            tot["no-commit"] += 1
            continue
        prog = _git(repo, "show", "%s:OVERNIGHT_PROGRESS.md" % c)
        if prog is None:
            tot["no-prog"] += 1
            continue
        exists_then = _git(repo, "cat-file", "-e", "%s:%s" % (c, t)) is not None and subprocess.run(["git", "-C", repo, "cat-file", "-e", "%s:%s" % (c, t)], capture_output=True).returncode == 0
        td = tempfile.mkdtemp(prefix="qsbr-")
        try:
            if exists_then:
                os.makedirs(os.path.dirname(os.path.join(td, t)), exist_ok=True)
                open(os.path.join(td, t), "w").close()
            lines = prog.split("\n")
            # the row's line number is the cycle's working copy, not the committed file: locate the line by its clause text instead
            at = [i + 1 for i, x in enumerate(lines) if cmd[:60] in x and vd.OPEN.match(x)]
            v = vd.check_unittest(lines, at[0], cmd, td) if at else "NO clause-line-not-found"
        finally:
            for r_, d_, f_ in os.walk(td, topdown=False):
                for f in f_:
                    os.unlink(os.path.join(r_, f))
                for d in d_:
                    os.rmdir(os.path.join(r_, d))
            os.rmdir(td)
        kind = v.split(" ")[0]
        if kind.startswith("DEFER"):
            created = (_git(repo, "log", ref, "--diff-filter=A", "--format=%ct", "--since=%s +0000" % epoch, "--", t) or "").split()
            landed = [int(x) for x in created if int(x) - time.mktime(time.strptime(epoch, "%Y-%m-%dT%H:%M:%S")) < 7 * 86400 + 6 * 3600]
            tot["DEFER-TP" if landed else "DEFER-FP"] += 1
            out.append((ts, ln, t, v, bool(landed)))
        else:
            tot[v[:40]] += 1
    return tot, out


def budget(runs, since="2026-11-05"):
    cut = time.mktime(time.strptime(since, "%Y-%m-%d"))
    rows = []
    for f in glob.glob(os.path.join(runs, "*.jsonl")):
        if os.path.getmtime(f) < cut:
            continue
        run = os.path.basename(f)[:-6]
        for l in open(f, errors="replace"):
            try:
                d = json.loads(l)
            except ValueError:
                continue
            if "attempt" in d and "verdict" in d:
                d["repo"] = run.split("-2026")[0]
                rows.append(d)
    c = collections.Counter(d["fail_reason"] or "PASS" for d in rows)
    print("attempts", len(rows), dict(c))
    to = [d for d in rows if d["fail_reason"] == "timeout"]
    g = collections.defaultdict(lambda: [0, 0.0])
    for d in to:
        g[d["repo"]][0] += 1
        g[d["repo"]][1] += d["duration_s"] / 60.0
    for k, (n, m) in sorted(g.items(), key=lambda x: -x[1][1]):
        print("timeout %-24s n=%3d gpu_min=%6.1f" % (k, n, m))
    ps = sorted(d["duration_s"] for d in rows if d["verdict"] == "pass")
    if ps:
        print("pass n=%d p50=%d p90=%d p99=%d max=%d" % (len(ps), ps[len(ps) // 2], ps[int(len(ps) * .9)], ps[int(len(ps) * .99)], ps[-1]))
    return 0


def main(a):
    if len(a) > 1 and a[1] == "unittest-defer":
        rows = a[a.index("--rows") + 1]
        repo = a[a.index("--repo") + 1]
        ref = a[a.index("--ref") + 1] if "--ref" in a else "origin/overnight/feature"
        tot, out = unittest_defer(rows, repo, ref)
        print(dict(tot))
        for o in out:
            print(o)
        return 0
    if len(a) > 1 and a[1] == "budget":
        return budget(a[a.index("--runs") + 1], a[a.index("--since") + 1] if "--since" in a else "2026-11-05")
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
