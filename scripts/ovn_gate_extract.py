#!/usr/bin/env python3
"""ovn_gate_extract.py <kind> <output file>  (q-ts-recorder 2026-12-03)

Pull failing ids and the first meaningful error out of one failing gate step's raw output, for the gate failure record
(branch_hygiene.sh hyg_rec_cap). Read only. Output: line 1 = first error (one line, <= 300 chars), lines 2.. = ids (<= 500).
kind: vitest | pytest | gradle | text (text = auto: tsc, eslint, coverage threshold, docker, gradle, generic).

Why it exists: the 2026-12-02 iptv_apps vitest gate failed 7 times with ids=[] and first_error="": the gate discards vitest's
stderr (the `FAIL <file> > <suite> > <test>` summary and `ERROR: Coverage for ...` live there) and the old first-error
pattern did not know vitest's stdout `->` / failed-file lines. Formats below were taken from real vitest 1.6.1 runs (stdout of
the 12-02 gate logs, stderr of a scratch run), real vue-tsc lines from the box logs, and eslint/gradle/docker samples.
"""
import os
import re
import sys

ANSI = re.compile(r"\x1b\[[0-9;?]*[A-Za-z]")
MAXIDS = 500
MAXLEN = 300
MAXLINE = 4000   # review 2026-12-03: a 200 KB line of spaces made the lazy `.*?\s*$` patterns quadratic (>60 s); every line is cut here before any regex sees it

WARN = re.compile(
    r"^\s*(npm\s+(warn|notice)|warning[: ]|\(node:\d+\)|\(Use `node|ExperimentalWarning|deprecat|debugger attached|"
    r"> task\b.*\b(up-to-date|no-source|from-cache)|>\s+Task\b(?!.*FAILED)|\s*$|[-=_\u23af]{3,}$)", re.I)
PASSLINE = re.compile(r"^\s*(\u2713|\u2714|PASS\b|ok\b)")

TSC = re.compile(r"^(?P<file>[^\s(][^()]*?)\((?P<l>\d+),(?P<c>\d+)\):\s*error\s+(?P<code>TS\d+):\s*(?P<msg>.*)$")
TSC2 = re.compile(r"^(?P<file>\S+?):(?P<l>\d+):(?P<c>\d+)\s*-\s*error\s+(?P<code>TS\d+):\s*(?P<msg>.*)$")
COV = re.compile(r"ERROR:\s*Coverage for (?P<m>\w+)\s*\((?P<got>[\d.]+)%\)\s*does not meet\s*(?:global\s+)?threshold\s*\((?P<want>[\d.]+)%\)", re.I)
COV2 = re.compile(r"ERROR:\s*Coverage for (?P<m>\w+)\s*\((?P<got>[\d.]+)%\)\s*does not meet\s*[`'\"]?(?P<f>[^`'\"]+?)[`'\"]?\s*threshold\s*\((?P<want>[\d.]+)%\)", re.I)
VFAIL = re.compile(r"^\s*(?:FAIL|\u00d7|\u274c)\s+(?P<id>\S.*?)\s*$")
VSUB = re.compile(r"^\s*[\u276f>\u00d7\u2717]\s+(?P<id>\S+\.(?:test|spec)\.\w+\s>\s.+?)\s*$")
VFILE = re.compile(r"^\s*\u276f\s+(?P<id>\S+\.(?:test|spec)\.\w+)\s*\(.*\b\d+ failed\b")
VARROW = re.compile(r"^\s*(?:\u2192|->)\s+(?P<msg>\S.*)$")
VSUM = re.compile(r"^\s*(Test Files|Tests)\s+.*\bfailed\b")
ERRLINE = re.compile(r"^\s*(?:[A-Za-z]*Error|Error|TypeError|ReferenceError|SyntaxError|AssertionError)\b[:\s]")
UNHANDLED = re.compile(r"Unhandled (?:Rejection|Error)|Vitest caught \d+ unhandled", re.I)
TIMEOUT = re.compile(r"(?:Test|Hook) timed out in \d+ms", re.I)
ESL_FILE = re.compile(r"^(?P<f>/\S+|[A-Za-z]:\\\S+|\./\S+|\S+\.(?:vue|ts|tsx|js|jsx|mjs|cjs))\s*$")
ESL_ERR = re.compile(r"^\s+(?P<l>\d+):(?P<c>\d+)\s+error\s+(?P<msg>.+?)\s{2,}(?P<rule>\S+)\s*$")
GRADLE_ID = re.compile(r"^(?P<id>\S.*?) FAILED$")
GRADLE_E = re.compile(r"^e:\s+(?P<m>.*)$")
GRADLE_WW = re.compile(r"^\*\s*What went wrong:")
DOCKER = re.compile(r"(?:ERROR: failed to solve|COPY failed|failed to calculate checksum|executor failed running|returned a non-zero code|"
                    r"error building image|unable to prepare context|pull access denied|manifest unknown|"
                    r"^#\d+ ERROR)", re.I)
PYFAIL = re.compile(r"^(FAILED|ERROR) (?P<id>\S.*?)(?: - .*)?$")
GENERIC_ERR = re.compile(r"^\s*(?:E\s{2,}|Traceback|ImportError|ModuleNotFoundError|AssertionError|error TS\d+|Cannot find module|"
                         r"COPY failed|MULTIPLE HEADS|SCRIPT ERROR|npm ERR|ERROR\b|Error:|FATAL|fatal:|panic:|Segmentation fault)")


def clean(s):
    s = ANSI.sub("", s).replace("\r", "").replace("\x00", "")
    s = re.sub(r"\s+", " ", s).strip()
    return s[:MAXLEN]


def lines_of(path):
    try:
        with open(path, "rb") as fh:
            data = fh.read()
    except OSError:
        return []
    if len(data) > 40_000_000:
        data = data[-40_000_000:]
    return [ANSI.sub("", l[:MAXLINE]).rstrip("\r") for l in data.decode("utf-8", "replace").split("\n")]


def add(ids, seen, v):
    if len(ids) >= MAXIDS:   # review 2026-12-03: bounded memory for a log with a million distinct failing lines (main() only ever prints MAXIDS)
        return
    v = clean(v)
    if v and v not in seen:
        seen.add(v)
        ids.append(v)


def first_nonwarn(ls):
    """Fallback: the first line that is neither blank, a warning, nor a passing-test line."""
    for l in ls:
        if not l.strip() or WARN.match(l) or PASSLINE.match(l):
            continue
        return clean(l)
    return ""


def tsc_ids(ls, ids, seen):
    first = ""
    for l in ls:
        m = TSC.match(l.strip()) or TSC2.match(l.strip())
        if m:
            add(ids, seen, "%s %s" % (m.group("file"), m.group("code")))
            if not first:
                first = clean("%s(%s,%s): error %s: %s" % (m.group("file"), m.group("l"), m.group("c"), m.group("code"), m.group("msg")))
    return first


def coverage(ls, ids, seen):
    first = ""
    for l in ls:
        m = COV.search(l) or COV2.search(l)
        if m:
            add(ids, seen, "coverage:%s %s%%<%s%%" % (m.group("m"), m.group("got"), m.group("want")))
            if not first:
                first = clean(l)
    return first


def vitest(ls):
    ids, seen = [], set()
    first = ""
    for l in ls:
        m = VFAIL.match(l)
        if m:
            i = re.sub(r"\s*\[\s*.*?\s*\]\s*$", "", m.group("id")) if " > " not in m.group("id") else m.group("id")
            if not re.match(r"^(?:Suites?|Tests?)\s+\d+", i):
                add(ids, seen, i)
    sub = []
    for l in ls:
        m = VSUB.match(l)
        if m:
            sub.append(m.group("id"))
    for i in sub:
        add(ids, seen, i)
    if not ids:
        for l in ls:
            m = VFILE.match(l)
            if m:
                add(ids, seen, m.group("id"))
    cov_first = coverage(ls, ids, seen)
    # first error: arrow message under a failing test, then Error lines, unhandled, timeout, coverage, summary
    for i, l in enumerate(ls):
        m = VARROW.match(l)
        if m and any(VSUB.match(x) or VFILE.match(x) for x in ls[max(0, i - 3):i]):
            first = clean(m.group("msg"))
            break
    if not first:
        for l in ls:
            if ERRLINE.match(l) and not WARN.match(l):
                first = clean(l)
                break
    if not first:
        for l in ls:
            if UNHANDLED.search(l) or TIMEOUT.search(l):
                first = clean(l)
                break
    if not first:
        first = cov_first
    if not first:
        for l in ls:
            if VSUM.match(l):
                first = clean(l)
                break
    return ids, first


def pytest(ls):
    ids, seen = [], set()
    first = ""
    for l in ls:
        m = PYFAIL.match(l)
        if m:
            add(ids, seen, m.group("id"))
    for l in ls:
        if re.match(r"^E\s{2,}\S", l):
            first = clean(l[1:])
            break
    return ids, first


def gradle(ls):
    ids, seen = [], set()
    first = ""
    for l in ls:
        m = GRADLE_ID.match(l)
        if m and not re.match(r"^(> Task|FAILURE|Execution failed)", l):
            add(ids, seen, m.group("id"))
    for l in ls:
        m = GRADLE_E.match(l)
        if m:
            add(ids, seen, "kotlin: " + m.group("m"))
            if not first:
                first = clean(l)
    if not first:
        for i, l in enumerate(ls):
            if GRADLE_WW.match(l):
                for x in ls[i + 1:i + 4]:
                    if x.strip():
                        first = clean(x)
                        break
                break
    if not first:
        for l in ls:
            if re.match(r"^\s*(java\.lang\.\w+|\S+Exception|\S+Error)\b", l):
                first = clean(l)
                break
    return ids, first


def eslint(ls, ids, seen):
    cur, first = "", ""
    for l in ls:
        if ESL_FILE.match(l):
            cur = l.strip()
            continue
        m = ESL_ERR.match(l)
        if m and cur:
            add(ids, seen, "%s:%s %s" % (cur, m.group("l"), m.group("rule")))
            if not first:
                first = clean("%s:%s:%s %s (%s)" % (cur, m.group("l"), m.group("c"), m.group("msg"), m.group("rule")))
    return first


def text(ls):
    ids, seen = [], set()
    first = tsc_ids(ls, ids, seen)
    n_tsc = len(ids)
    c = coverage(ls, ids, seen)
    e = eslint(ls, ids, seen)
    if n_tsc == 0 and not ids:
        gi, gf = gradle(ls)
        for i in gi:
            add(ids, seen, i)
        first = first or gf
    docker = ""
    for l in ls:
        if DOCKER.search(l):
            docker = clean(l)
            break
    first = first or c or e
    if not first:
        for l in ls:
            if GENERIC_ERR.match(l):
                first = clean(l)
                break
    if not first:
        first = docker
    return ids, first


def main(argv):
    kind = argv[1] if len(argv) > 1 else "text"
    ls = lines_of(argv[2]) if len(argv) > 2 else []
    if kind == "vitest":
        ids, first = vitest(ls)
    elif kind == "pytest":
        ids, first = pytest(ls)
    elif kind == "gradle":
        ids, first = gradle(ls)
    else:
        ids, first = text(ls)
    if not first:
        first = first_nonwarn(ls)
        if first and os.environ.get("OVN_GX_MARK") == "1":
            first = "\x1f" + first   # a guess, not a matched error: the caller may prefer a better source (branch_hygiene.sh gate-fail line)
    sys.stdout.write(first.replace("\n", " ") + "\n")
    for i in ids[:MAXIDS]:
        sys.stdout.write(i.replace("\n", " ") + "\n")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv))
    except Exception:  # the recorder must never fail a gate
        sys.exit(0)
