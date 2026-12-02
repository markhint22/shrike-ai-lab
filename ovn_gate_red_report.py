#!/usr/bin/env python3
"""ovn_gate_red_report.py - diagnose a RED branch_hygiene gate in one command (q-contract, 2026-11-25). READ-ONLY: only reads a log (and, with --git, `git log`).

    ovn_gate_red_report.py [--log PATH|-] [--repo NAME] [--since YYYY-MM-DD] [--passes] [--json] [--git DIR [--ref REF]]
    ssh box 'grep -a -E "=== |MERGED|gate FAILED|^FAILED |^ERROR " ~/overnight-queue/logs/branch_hygiene.log' | ovn_gate_red_report.py --log - --git ~/LocalProjects/gitlark

Source: logs/branch_hygiene.log (default $OVN_DIR/logs/branch_hygiene.log, else next to this script). Format (branch_hygiene.sh):
  [branch-hygiene TS] === NAME (repos/NAME) ===        starts a pass for NAME
  [branch-hygiene TS]   MERGED NAME feat (+N) -> develop   the pass landed (green)
  [branch-hygiene TS]   gate FAILED (...) for NAME      the pass is red
  FAILED tests/x.py::t - msg  /  ERROR tests/x.py       pytest short-summary lines of the failing gate
q-gate-diag (2026-12-01): the cause line comes from the failure records branch_hygiene.sh writes (state/gate_fail_detail/<repo>-<lane>-<ts>.json: failing step, exit code, duration, failing ids, last output lines,
docker context, tip sha); --records DIR points elsewhere (default $OVN_STATE_DIR, else <OVN_DIR or this script's dir>/state; --records none disables). No record in the streak window = the old log-only output.
Per repo it prints each RED STREAK (consecutive gate-failed passes): first-failure time, last red time, how it ended (green merge time, or STILL RED), pass count,
the failing test ids (with the number of passes each id failed in, and whether the id was in the FIRST red pass = the cause, or appeared later), the failure CLASS
(contract = openapi/api-tags tests, other), and with --git the commits that landed on REF (default origin/overnight/feature) between the last green merge and the first
red pass (the suspects) and since. Without a clone the commit lines are skipped. Exit 0 always (advisory); --json for machines."""
import argparse, json, os, re, subprocess, sys
from datetime import datetime, timedelta

HDR = re.compile(r"^\[branch-hygiene (\d{4}-\d\d-\d\d \d\d:\d\d:\d\d)\]\s+(.*)$")
SEC = re.compile(r"^=== (\S+) \(")
FEATLINE = re.compile(r"^feature branch: (\S+)")
MERGED = re.compile(r"^MERGED (\S+) ")
RED = re.compile(r"^gate FAILED \([^)]*\) for (\S+)")
TESTID = re.compile(r"^(FAILED|ERROR) (\S+?)(?: - .*)?$")
# the box logs in its local time (CST, UTC-6): git is asked in the same zone (override: OVN_GATE_RED_TZ="+0000", OVN_GATE_RED_TZ_POSIX="UTC0")
LOG_TZ = os.environ.get("OVN_GATE_RED_TZ", "-0600")
LOG_TZ_POSIX = os.environ.get("OVN_GATE_RED_TZ_POSIX", "CST6")
CONTRACT_RE = re.compile(r"test_openapi|test_api_tags|openapi_meta|openapi_tags|test_main_openapi")


def classify(ids):
    if not ids:
        return "unknown"
    return "contract" if all(CONTRACT_RE.search(i) for i in ids) else ("mixed" if any(CONTRACT_RE.search(i) for i in ids) else "other")


def parse(fh, repo=None, since=None):
    passes, cur = [], None
    for raw in fh:
        line = raw.rstrip("\n")
        m = HDR.match(line)
        if m:
            ts, body = m.group(1), m.group(2).strip()
            s = SEC.match(body)
            if s:
                cur = {"repo": s.group(1), "ts": ts, "status": "other", "ids": []}
                if (repo is None or cur["repo"] == repo) and (since is None or ts >= since):
                    passes.append(cur)
                else:
                    cur = None
                continue
            if cur is None:
                continue
            fb = FEATLINE.match(body)
            if fb:
                cur["lane"] = fb.group(1)
                continue
            mm = MERGED.match(body)
            if mm and mm.group(1) == cur["repo"]:
                cur["status"] = "merged"
                continue
            rr = RED.match(body)
            if rr and rr.group(1) == cur["repo"]:
                cur["status"] = "red"
            continue
        if cur is not None:
            t = TESTID.match(line.strip())
            if t and ("/" in t.group(2) or "::" in t.group(2)):
                if t.group(2) not in cur["ids"]:
                    cur["ids"].append(t.group(2))
    return passes


def streaks(passes):
    """per repo: list of {first, last, end, n, ids{id:count}, first_ids, ...}. A streak ends at the next MERGED pass; 'other' (nothing to merge / skipped) passes neither extend nor end it."""
    out = {}
    by = {}
    for p in passes:
        by.setdefault(p["repo"], []).append(p)
    for repo, ps in by.items():
        res, cur, last_green = [], None, None
        for p in ps:
            if p["status"] == "red":
                if cur is None:
                    cur = {"repo": repo, "first": p["ts"], "last": p["ts"], "n": 0, "ids": {}, "first_ids": list(p["ids"]), "end": None, "last_green": last_green}
                cur["n"] += 1
                cur["last"] = p["ts"]
                for i in p["ids"]:
                    cur["ids"][i] = cur["ids"].get(i, 0) + 1
                cur.setdefault("passes", []).append({"ts": p["ts"], "ids": p["ids"]})
                if p.get("lane"):
                    cur.setdefault("lanes", [])
                    if p["lane"] not in cur["lanes"]:
                        cur["lanes"].append(p["lane"])
            elif p["status"] == "merged":
                if cur is not None:
                    cur["end"] = p["ts"]
                    res.append(cur)
                    cur = None
                last_green = p["ts"]
        if cur is not None:
            res.append(cur)
        out[repo] = res
    return out


REC_WINDOW_MIN = int(os.environ.get("OVN_GATE_RED_REC_WINDOW_MIN", "90"))   # a record is written at the END of a gate run: allow this long after the last red pass started


_TS_LOCAL = re.compile(r"^\d{4}-\d\d-\d\d \d\d:\d\d:\d\d$")


def _normalize_record(r):
    """a record with the field types the report relies on, or None. A type-malformed file (ts_local a number, failing_ids a string, step a list ...) must never crash the report (review 2026-12-01)."""
    if not isinstance(r, dict):
        return None
    if not (isinstance(r.get("repo"), str) and r["repo"] and isinstance(r.get("ts_local"), str) and _TS_LOCAL.match(r["ts_local"])):
        return None
    o = dict(r)
    for k in ("step", "lane", "tip", "docker_context"):
        v = o.get(k)
        o[k] = v if isinstance(v, str) else ("" if v is None else str(v))
    for k in ("failing_ids", "tail"):
        v = o.get(k)
        o[k] = [x if isinstance(x, str) else str(x) for x in v] if isinstance(v, list) else []
    for k in ("exit_code", "duration_s", "failing_ids_total"):
        v = o.get(k)
        o[k] = v if isinstance(v, (int, float)) and not isinstance(v, bool) else None
    if o["failing_ids_total"] is None:
        o["failing_ids_total"] = len(o["failing_ids"])
    o["timeout_hit"] = o.get("timeout_hit") is True
    return o


def load_records(recdir):
    """every readable state/gate_fail_detail/*.json (a corrupt or foreign file is skipped), oldest first; [] when the dir is absent or recdir == 'none'."""
    out = []
    if not recdir or recdir == "none":
        return out
    d = os.path.join(recdir, "gate_fail_detail")
    try:
        names = sorted(os.listdir(d))
    except OSError:
        return out
    for n in names:
        if not n.endswith(".json"):
            continue
        try:
            with open(os.path.join(d, n), "r", errors="replace") as fh:
                r = json.load(fh)
        except (OSError, ValueError):
            continue
        r = _normalize_record(r)
        if r is not None:
            out.append(r)
    out.sort(key=lambda r: r["ts_local"])
    return out


def streak_records(s, recs):
    """the records of one streak: same repo, a lane the streak ran (when the log named lanes), written between the first red pass and the last red pass + REC_WINDOW_MIN."""
    try:
        end = (datetime.strptime(s["last"], "%Y-%m-%d %H:%M:%S") + timedelta(minutes=REC_WINDOW_MIN)).strftime("%Y-%m-%d %H:%M:%S")
    except ValueError:
        return []
    lanes = s.get("lanes") or []
    return [r for r in recs if r["repo"] == s["repo"] and s["first"] <= r["ts_local"] <= end and (not lanes or r.get("lane") in lanes)]


def describe_cause(recs):
    """the cause of a streak from its records: the FIRST failing record (what turned the lane red) plus how the failing step varied afterwards."""
    if not recs:
        return None
    f = recs[0]
    steps = {}
    for r in recs:
        steps[r.get("step", "?")] = steps.get(r.get("step", "?"), 0) + 1
    return {"first": f, "records": len(recs), "steps": steps}


def git_commits(gdir, ref, after, before=None):
    cmd = ["git", "-C", gdir, "log", ref, "--format=%h %ad %s", "--date=format-local:%m-%d %H:%M", "--after=" + after + " " + LOG_TZ]
    if before:
        cmd.append("--before=" + before + " " + LOG_TZ)
    env = dict(os.environ, TZ=LOG_TZ_POSIX)
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=30, env=env)
        return [l for l in r.stdout.splitlines() if l.strip()] if r.returncode == 0 else None
    except Exception:
        return None


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--log")
    ap.add_argument("--repo")
    ap.add_argument("--since")
    ap.add_argument("--passes", action="store_true", help="list failing ids per red pass")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--git")
    ap.add_argument("--ref", default="origin/overnight/feature")
    ap.add_argument("--records", help="state dir holding gate_fail_detail/ (default $OVN_STATE_DIR or <OVN_DIR|script dir>/state; 'none' = ignore the records)")
    a = ap.parse_args(argv)
    log = a.log
    if not log:
        base = os.environ.get("OVN_DIR") or os.path.dirname(os.path.abspath(__file__))
        log = os.path.join(base, "logs", "branch_hygiene.log")
    fh = sys.stdin if log == "-" else open(log, "r", errors="replace")
    passes = parse(fh, a.repo, a.since)
    st = streaks(passes)
    # last pass per repo (is it currently red?)
    nowred = {}
    for p in passes:
        if p["status"] in ("red", "merged"):
            nowred[p["repo"]] = p["status"]
    rows = []
    recdir = a.records or os.environ.get("OVN_STATE_DIR") or os.path.join(os.environ.get("OVN_DIR") or os.path.dirname(os.path.abspath(__file__)), "state")
    recs = load_records(recdir)
    for repo, ss in sorted(st.items()):
        for s in ss:
            s["class"] = classify(list(s["ids"]))
            s["cause"] = describe_cause(streak_records(s, recs))
            if a.git:
                before = s["first"]
                after = s["last_green"] or (datetime.strptime(s["first"], "%Y-%m-%d %H:%M:%S") - timedelta(hours=6)).strftime("%Y-%m-%d %H:%M:%S")
                s["suspects"] = git_commits(a.git, a.ref, after, before)
                s["since"] = git_commits(a.git, a.ref, before, s["end"])
            rows.append(s)
    if a.json:
        print(json.dumps({"streaks": rows, "current": nowred}, indent=1))
        return 0
    if not rows:
        print("no red streaks in range (passes parsed: %d)" % len(passes))
        return 0
    for s in rows:
        state = "ended %s" % s["end"] if s["end"] else "STILL RED"
        print("== %s: RED %s -> %s (%s), %d red pass(es), class=%s" % (s["repo"], s["first"], s["last"], state, s["n"], s["class"]))
        c = s.get("cause")
        if c:
            f = c["first"]
            print("   cause (gate_fail_detail %s): step=%s exit=%s duration=%ss%s tip=%s%s" % (f.get("ts_local", "?"), f.get("step", "?"), f.get("exit_code"), f.get("duration_s"),
                  (" " + f["docker_context"]) if f.get("docker_context") else "", (f.get("tip") or "?")[:10], "  [timeout]" if f.get("timeout_hit") else ""))
            if len(c["steps"]) > 1 or c["records"] > 1:
                print("     %d record(s); steps: %s" % (c["records"], ", ".join("%s x%d" % kv for kv in sorted(c["steps"].items(), key=lambda kv: -kv[1]))))
            ids = f.get("failing_ids") or []
            if ids:
                print("     failing ids (%s of %s): %s" % (len(ids), f.get("failing_ids_total", len(ids)), ", ".join(i[:80] for i in ids[:5]) + (" ..." if len(ids) > 5 else "")))
            for l in (f.get("tail") or [])[-3:]:
                print("     | " + l[:160])
        else:
            print("   cause: no gate_fail_detail record in this window (log head/tail cap only)")
        print("   first-failure ids (cause): %s" % (", ".join(s["first_ids"]) or "(none captured: log head/tail cap)"))
        for i, n in sorted(s["ids"].items(), key=lambda kv: -kv[1]):
            tag = "" if i in s["first_ids"] else "  [appeared later]"
            print("     %-90s %3d pass(es)%s" % (i[:90], n, tag))
        if a.passes:
            for p in s.get("passes", []):
                print("     pass %s: %s" % (p["ts"], ", ".join(p["ids"]) or "-"))
        if a.git:
            for key, title in (("suspects", "landed between last green (%s) and first red" % (s["last_green"] or "?")), ("since", "landed from first red to %s" % (s["end"] or "now"))):
                c = s.get(key)
                print("   commits %s: %s" % (title, "n/a (no clone/ref)" if c is None else len(c)))
                for l in (c or [])[:12]:
                    print("      " + l)
    return 0


if __name__ == "__main__":
    sys.exit(main())
