#!/usr/bin/env python3
"""scripts/ovn_verify_defer.py - DEFERRED verdict for a GUT VERIFY clause whose test file a LATER sibling step creates (package q-order, 2026-11-24).

THE DEFECT (box logs 2026-11-23..24): xlite feature groups are emitted as  T1 `static func wasted_text` in scripts/battle/overkill_text.gd  then  T2 "create tests/test_overkill_text_wasted.gd".
T1's VERIFY is  grep -q 'static func wasted_text' scripts/battle/overkill_text.gd && godot ... -gtest=res://tests/test_overkill_text_wasted.gd -gexit.  The test file is the LATER step's
deliverable, so GUT prints "Could not find script ... Nothing was run", shadow_check says FAIL (GUT-target-missing), auto-credit REFUSES ("the item's own VERIFY: clause FAILED") and the green push is
landed-uncredited (3 rows) / the post-deploy verify log fills with FAIL rows (15 in the window; 48 GUT-target-missing rows over 29 files since 10-18).

RULE. A clause is DEFERRABLE only when EVERY -gtest target that is missing from the tree is the LEAD path of a LATER, still OPEN (not parked) line of the SAME [feat:] group in the progress file.
A target nobody plans to create (a hallucinated path such as xlite/tests/x.gd) is never deferrable: it stays a FAIL. The step's own line is never a creator (the verify runs after the step: a file the
step itself should have made and did not is a real failure).
  DEFER-ARTIFACT <t>  the clause is `<artifact probe> && godot ... -gtest=<t>`: godot only ran because the probe (the step's own artifact: grep -q 'static func x' file) passed -> credit may proceed
  DEFER-ONLY <t>      the clause has no probe: nothing proves the step's artifact exists -> indeterminate (UNRUNNABLE, never FAIL, never credited)
  NO <reason>         not deferrable: FAIL stays FAIL

MODE OVN_VERIFY_DEFER = off | shadow | enforce (default shadow: would-defer rows go to state/verify_defer_shadow.log, the verdict is unchanged). Fail-safe: any error prints `NO error` rc 0.

  ovn_verify_defer.py check PROG LINE --tree DIR [--cmd CLAUSE]   one clause, prints the verdict
  ovn_verify_defer.py trivial --tree DIR --cmd CLAUSE             prints every existing -gtest target that holds NO test function (comma list), else nothing

q-stage-quality (2026-11-28): xlite 56742381 landed tests/test_codex_view_abilities.gd as ONE `const _X = preload(...)` line (no `func test_`, no assert) and the step that "created" it was credited
(its clause also names a real test file whose tests passed; GUT ran 0 tests of the trivial one). Two rules, BOTH default SHADOW (no corpus proves zero false positives yet):
  OVN_VERIFY_DEFER_OWN_TEST=off|shadow|enforce  a deferral never credits a step whose own lead file is a TEST file with no test function (`func test_` GUT, `def test_` py, `it(`/`test(` js/ts):
      enforce -> `NO own-test-trivial <lead>`; shadow -> the verdict is unchanged and ` WOULD-NO own-test-trivial <lead>` is appended for the log row.
  OVN_GUT_TRIVIAL_TARGET=off|shadow|enforce (lib_verify_clause.sh)  a GUT clause that PASSED while a -gtest target that exists holds no test function is not verified for real: enforce -> FAIL.
"""
import os
import re
import shlex
import sys

FEAT = re.compile(r"\[feat:([^\]\s]+)\]")
PATH = re.compile(r"[\w@./-]+\.(?:py|ts|tsx|js|jsx|vue|mjs|gd|kt|swift)\b")
PARKED = re.compile(r"AUTO-SKIP|HUMAN-ONLY|BLOCKED|\[CLAUDE\]|\(retired")
OPEN = re.compile(r"^\s*- \[ \]")
GTEST = re.compile(r"-gtest=(\S+)")


def mode(m=None):
    v = (m or os.environ.get("OVN_VERIFY_DEFER", "shadow") or "shadow").strip().lower()
    return v if v in ("off", "shadow", "enforce") else "shadow"


def _head(line):
    h = re.sub(r"VERIFY:.*$", "", line or "", flags=re.S)
    h = re.sub(r"^\s*- \[[ xX]\]\s*", "", h)
    return re.sub(r"\[[^\]]*\]", " ", h)


def lead_path(line):
    m = PATH.search(_head(line))
    return m.group(0).lstrip("./") if m else ""


# basename-shaped only: a helper / __init__ / conftest / fixture under tests/ is not a test file and legitimately holds no test function (corpus replay: 700+ false hits with a directory clause)
TEST_PATH = re.compile(r"(^|/)test_[^/]*$|_test\.(gd|py|go)$|\.(test|spec)\.[jt]sx?$")
TEST_FUNC = {
    ".gd": re.compile(r"^[ \t]*func[ \t]+test_", re.M),
    ".py": re.compile(r"^[ \t]*(?:async[ \t]+)?def[ \t]+test_", re.M),
}
TEST_FUNC_JS = re.compile(r"\b(?:it|test)(?:\.\w+)*[ \t]*[(`]")   # it( test( it.only( it.each(...)( and the it.each`table` form


def own_mode(m=None):
    v = (m or os.environ.get("OVN_VERIFY_DEFER_OWN_TEST", "shadow") or "shadow").strip().lower()
    return v if v in ("off", "shadow", "enforce") else "shadow"


def is_test_path(p):
    return bool(TEST_PATH.search(p or ""))


EXTENDS_RE = re.compile(r"^[ \t]*(?:@\w+[ \t]+)*(?:class_name[ \t]+\w+[ \t]+)?extends[ \t]+(?:\"([^\"]+)\"|'([^']+)'|([A-Za-z_][A-Za-z0-9_.]*))", re.M)
GUT_BASES = ("GutTest", "res://addons/gut/test.gd")
_SKIP_DIRS = {".git", ".godot", "node_modules", "addons", ".venv", "venv", "__pycache__"}
# engine classes a project base can never inherit tests from: a test file that extends one of these and has no `func test_` of its own is trivial (None would mean "cannot judge" and credit it)
ENGINE_BASES = frozenset("""Object RefCounted Resource Node Node2D Node3D Control CanvasItem CanvasLayer Window Viewport SubViewport Sprite2D Sprite3D AnimatedSprite2D AnimationPlayer Area2D Area3D
CharacterBody2D CharacterBody3D RigidBody2D RigidBody3D StaticBody2D StaticBody3D Camera2D Camera3D Timer Label Button Panel Container VBoxContainer HBoxContainer MarginContainer GridContainer
TextureRect ColorRect ProgressBar LineEdit RichTextLabel TileMap AudioStreamPlayer AudioStreamPlayer2D Marker2D Path2D Line2D Polygon2D CollisionShape2D MeshInstance3D Theme Texture2D Script
PackedScene Tween HTTPRequest Thread Mutex Semaphore""".split())


def inherit_mode():
    v = (os.environ.get("OVN_GUT_EXTENDS_INHERIT", "on") or "on").strip().lower()
    return "off" if v == "off" else "on"


def _find_class(tree, name):
    """path of the .gd file declaring `class_name <name>` under tree (skips addons/.godot), else None"""
    rx = re.compile(r"^[ \t]*class_name[ \t]+%s\b" % re.escape(name), re.M)
    for root, dirs, files in os.walk(tree):
        dirs[:] = [d for d in dirs if d not in _SKIP_DIRS]
        for fn in files:
            if fn.endswith(".gd"):
                fp = os.path.join(root, fn)
                try:
                    with open(fp, encoding="utf-8", errors="replace") as f:
                        if rx.search(f.read()):
                            return fp
                except OSError:
                    pass
    return None


def _gd_has_tests(path, tree, depth=0):
    """True / False / None. A GUT file that `extends "res://x/base_test.gd"` (or a class_name base) inherits the base's test_ functions: it is judged by the chain, and an
    unresolvable base is None (cannot judge, never trivial). OVN_GUT_EXTENDS_INHERIT=off restores the old own-text-only judgement."""
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            txt = f.read()
    except OSError:
        return None
    if TEST_FUNC[".gd"].search(txt):
        return True
    if inherit_mode() == "off":
        return False
    m = EXTENDS_RE.search(txt)
    if not m:
        return False
    base = m.group(1) or m.group(2) or m.group(3)
    if base in GUT_BASES or base.startswith("res://addons/gut/"):
        return False
    if base.split(".")[0] in ENGINE_BASES and not (m.group(1) or m.group(2)):
        return False   # an engine base (extends Node): no tests to inherit; a project class_name of the same name would shadow it, which Godot forbids
    if depth >= 5:
        return None
    if base.startswith("res://"):
        bp = os.path.join(tree, base[6:])
    elif m.group(1) or m.group(2):
        bp = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(path)), base))   # a quoted path without res:// is relative to this file
    else:
        bp = _find_class(tree, base.split(".")[0])
    if not bp or not os.path.isfile(bp):
        return None
    return _gd_has_tests(bp, tree, depth + 1)


def has_test_func(path, tree=None):
    """True when the file holds at least one test function; None when the language is not one we can judge (never treated as trivial)."""
    ext = os.path.splitext(path)[1].lower()
    if ext == ".gd":
        if tree is None:
            tree = _tree_of(path)
        return _gd_has_tests(path, tree)
    rx = TEST_FUNC.get(ext) or (TEST_FUNC_JS if ext in (".js", ".jsx", ".ts", ".tsx", ".mjs") else None)
    if rx is None:
        return None
    try:
        with open(path, encoding="utf-8", errors="replace") as f:
            return bool(rx.search(f.read()))
    except OSError:
        return None


def _tree_of(path):
    """the repo root above a test path: the nearest ancestor holding project.godot or .git, else the file's directory"""
    d = os.path.dirname(os.path.abspath(path))
    while True:
        if os.path.exists(os.path.join(d, "project.godot")) or os.path.exists(os.path.join(d, ".git")):
            return d
        n = os.path.dirname(d)
        if n == d:
            return os.path.dirname(os.path.abspath(path))
        d = n


def trivial_targets(cmd, tree):
    """existing -gtest targets of a GUT clause that hold no `func test_`."""
    out = []
    for t in targets(cmd):
        fp = os.path.join(tree, t)
        if os.path.isfile(fp) and has_test_func(fp, tree) is False:
            out.append(t)
    return out


def targets(cmd):
    out = []
    for m in GTEST.finditer(cmd or ""):
        for part in m.group(1).strip("'\"").split(","):
            part = part.strip("'\"")
            if part.startswith("res://"):
                part = part[6:]
            if part.endswith(".gd"):
                out.append(part)
    return out


_NULL_REDIR = re.compile(r"\s+(?:\d?>>?\s*/dev/null|2>&1)(?=\s|$)")


def _split_and(text):
    """split on `&&` that sits outside quotes; None when a `;` / `|` / `||` / single `&` / newline / command substitution appears outside single quotes."""
    segs, cur, q, i = [], [], "", 0
    while i < len(text):
        c = text[i]
        if q == "'":
            cur.append(c)
            if c == "'":
                q = ""
        elif c == "\\" and i + 1 < len(text):
            cur.append(text[i:i + 2])
            i += 1
        elif c == "`" or (c == "$" and text[i + 1:i + 2] == "("):
            return None
        elif q == '"':
            cur.append(c)
            if c == '"':
                q = ""
        elif c in "'\"":
            q = c
            cur.append(c)
        elif c == "&" and text[i + 1:i + 2] == "&":
            segs.append("".join(cur))
            cur = []
            i += 1
        elif c in ";|&\n\r":
            return None
        else:
            cur.append(c)
        i += 1
    segs.append("".join(cur))
    return segs


def _simple_probe(seg):
    """ONE simple artifact probe: `grep -q ... F` | `test -f F` | `[ -f F ]`. No pipe, no list, no substitution, no other redirect than to /dev/null."""
    seg = _NULL_REDIR.sub("", seg.strip())
    if not seg or re.search(r"[<>(){}]", re.sub(r"'[^']*'|\"[^\"]*\"", "", seg)):
        return False
    try:
        w = shlex.split(seg)
    except ValueError:
        return False
    if not w:
        return False
    if w[0] == "grep":
        flags = [a for a in w[1:] if re.fullmatch(r"-[A-Za-z]+|--[a-z-]+", a)]
        rest = [a for a in w[1:] if a not in flags]
        quiet = any(re.fullmatch(r"-[A-Za-z]*q[A-Za-z]*", a) or a in ("--quiet", "--silent") for a in flags)
        return quiet and len(rest) >= 2
    if w[0] == "test":
        return len(w) == 3 and w[1] == "-f"
    if w[0] == "[":
        return len(w) == 4 and w[1] == "-f" and w[3] == "]"
    return False


def _has_artifact_probe(pre):
    """`pre` = the clause text before the godot launcher. The LAST `&&` piece is the launcher (or its stand-in); every piece before it must be ONE simple probe."""
    segs = _split_and(pre)
    if not segs or len(segs) < 2:
        return False
    return all(_simple_probe(s) for s in segs[:-1])


UT_S = re.compile(r"unittest\s+discover\b.*?(?:^|\s)-s\s+['\"]?([^\s'\"]+)", re.S)
UT_P = re.compile(r"unittest\s+discover\b.*?(?:^|\s)-p\s+['\"]?([^\s'\"*?\[]+)['\"]?(?=\s|$)", re.S)


def ut_mode(m=None):
    v = (m or os.environ.get("OVN_VERIFY_DEFER_UNITTEST", "shadow") or "shadow").strip().lower()
    return v if v in ("off", "shadow", "enforce") else "shadow"


def unittest_target(cmd):
    """`python3 -m unittest discover -s D -p F` (F a literal file name, no glob) -> 'D/F' (relative, ./ stripped), else ''"""
    if "unittest" not in (cmd or "") or "discover" not in cmd:
        return ""
    ms, mp = UT_S.search(cmd), UT_P.search(cmd)
    if not ms or not mp:
        return ""
    d = ms.group(1).rstrip("/")
    f = mp.group(1)
    if not f.endswith(".py"):
        return ""
    return os.path.normpath(os.path.join(d, f)).lstrip("./")


def _later_creators(prog_lines, ln, line, missing, alts=None):
    """None when every missing target is the lead path of a later OPEN line of the same [feat:] group (or one of its `alts`), else the NO reason"""
    m = FEAT.search(line)
    if not m:
        return "NO no-feat-group"
    feat = m.group(1)
    later = [l for l in prog_lines[ln:] if OPEN.match(l) and not PARKED.search(l) and ("[feat:%s]" % feat) in l]
    leads = set(lead_path(l) for l in later)
    for t in missing:
        if t not in leads and not any(a in leads for a in (alts or {}).get(t, ())):
            return "NO no-later-open-sibling-creates %s" % t
    return None


def _own_test_suffix(line, tree, verdict):
    om = own_mode()
    lead = lead_path(line)
    if om != "off" and lead and is_test_path(lead):
        lp = os.path.join(tree, lead)
        triv = has_test_func(lp, tree) is False if os.path.isfile(lp) else None   # None = the step's own test file is missing
        if triv or triv is None:
            why = "own-test-trivial %s" % lead if triv else "own-test-missing %s" % lead
            if om == "enforce":
                return "NO " + why
            return verdict + " WOULD-NO " + why
    return verdict


def check_unittest(prog_lines, ln, cmd, tree):
    """the `unittest discover -s D -p F` twin of check(): F does not exist yet and a LATER open sibling of the same [feat:] group has D/F as its lead path.
    Same verdict shapes (DEFER-ARTIFACT when the clause carries an artifact probe before the unittest launcher, else DEFER-ONLY)."""
    if ln < 1 or ln > len(prog_lines):
        return "NO line-out-of-range"
    line = prog_lines[ln - 1]
    t = unittest_target(cmd)
    if not t:
        return "NO no-unittest-target"
    if os.path.isfile(os.path.join(tree, t)):
        return "NO target-exists"
    # xlite: the planner names the python test `tests/<f>` (the GUT dir) while the clause discovers `tools/tests/<f>`; the queue's own relocation lands it in tools/tests (corpus: 32 of 76 rows).
    # OVN_VERIFY_DEFER_UT_RELOCATE=off drops this alias.
    alts = {}
    if os.environ.get("OVN_VERIFY_DEFER_UT_RELOCATE", "on") != "off" and t.startswith("tools/tests/"):
        alts[t] = ("tests/" + t[len("tools/tests/"):],)
        if lead_path(line) in alts[t]:
            return "NO own-lead-is-alias %s" % lead_path(line)   # this step IS the test-creating one and named the wrong dir in its own clause: a real defect, not a later sibling's job
    bad = _later_creators(prog_lines, ln, line, [t], alts)
    if bad:
        return bad
    pre = cmd[:cmd.index("unittest")].rstrip()
    pre = re.sub(r"\s*(?:&&)?\s*\S*python[\d.]*\s+-m$", "", pre)   # drop the `python3 -m` launcher (and the && that joined it)
    artifact = _has_artifact_probe(pre + " && x") if pre.strip() else False
    verdict = "%s %s" % ("DEFER-ARTIFACT" if artifact else "DEFER-ONLY", t)
    return _own_test_suffix(line, tree, verdict)


def check(prog_lines, ln, cmd, tree):
    """-> 'DEFER-ARTIFACT <t,..>' | 'DEFER-ONLY <t,..>' | 'NO <reason>'"""
    if ln < 1 or ln > len(prog_lines):
        return "NO line-out-of-range"
    line = prog_lines[ln - 1]
    if "gut_cmdln" not in (cmd or ""):
        if "unittest" in (cmd or ""):
            return check_unittest(prog_lines, ln, cmd, tree)
        return "NO not-gut"
    tg = targets(cmd)
    if not tg:
        return "NO no-gtest-target"
    missing = [t for t in tg if not os.path.isfile(os.path.join(tree, t))]
    if not missing:
        return "NO target-exists"
    bad = _later_creators(prog_lines, ln, line, missing)
    if bad:
        return bad
    pre = cmd[:cmd.index("gut_cmdln")]
    pre = pre.rsplit("godot", 1)[0] if "godot" in pre else pre
    artifact = _has_artifact_probe(pre)
    verdict = "%s %s" % ("DEFER-ARTIFACT" if artifact else "DEFER-ONLY", ",".join(missing))
    return _own_test_suffix(line, tree, verdict)


def main(argv):
    try:
        if len(argv) >= 2 and argv[1] == "trivial":
            tree = argv[argv.index("--tree") + 1] if "--tree" in argv else "."
            cmd = argv[argv.index("--cmd") + 1] if "--cmd" in argv else ""
            print(",".join(trivial_targets(cmd, tree)))
            return 0
        if len(argv) >= 4 and argv[1] == "check":
            prog, ln = argv[2], int(argv[3])
            tree = argv[argv.index("--tree") + 1] if "--tree" in argv else "."
            cmd = argv[argv.index("--cmd") + 1] if "--cmd" in argv else ""
            with open(prog, encoding="utf-8", errors="replace") as f:
                lines = f.read().split("\n")
            if not cmd:
                m = re.search(r"VERIFY:\s*`([^`]+)`", lines[ln - 1] if 0 < ln <= len(lines) else "")
                cmd = m.group(1) if m else ""
            print(check(lines, ln, cmd, tree))
            return 0
    except Exception as e:  # fail-safe
        print("NO error %s" % type(e).__name__)
        return 0
    print(__doc__)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
