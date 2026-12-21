#!/usr/bin/env python3
"""Resolve merge conflicts where the two branches touched different lines.

Two ticket branches that each append a key to app_en.arb or an id to
semantics_ids.dart, or each edit their own row of the ticket table, conflict
although nothing overlaps (git also conflicts on lines that are next to each
other). This merges such a file from the three index stages of an open merge
(1 base, 2 ours, 3 theirs): both sides' changes are kept, ours first where
both insert at the same place. A file where both sides changed the same
line, or where an ARB key changed on either side, is left conflicted.

Usage: merge_additive.py PATH...   (inside an open `git merge`)
Prints "resolved PATH" or "kept PATH: reason"; always exits 0.
"""
import difflib
import re
import subprocess
import sys

ENTRY = re.compile(r'^  "[^"]+":')


def stage(n, path):
    out = subprocess.run(
        ["git", "show", f":{n}:{path}"], capture_output=True, text=True
    )
    return out.stdout if out.returncode == 0 else None


def changes(base, side):
    """(start, end, new lines) per changed span of base lines."""
    ops = difflib.SequenceMatcher(None, base, side, autojunk=False).get_opcodes()
    return [(i1, i2, side[j1:j2]) for tag, i1, i2, j1, j2 in ops if tag != "equal"]


def overlap(a, b):
    """True when two changes touch the same base lines."""
    (a1, a2, _), (b1, b2, _) = a, b
    if a1 == a2 and b1 == b2:
        return False  # two inserts at one place are both kept
    if a1 == a2:
        return b1 < a1 < b2
    if b1 == b2:
        return a1 < b1 < a2
    return a1 < b2 and b1 < a2


def merge_lines(base, ours, theirs):
    mine, other = changes(base, ours), changes(base, theirs)
    if any(overlap(a, b) for a in mine for b in other):
        return None
    # Ours first at a shared insert point; identical inserts are kept once.
    both = [(c, 0) for c in mine] + [(c, 1) for c in other if c not in mine]
    both.sort(key=lambda x: (x[0][0], x[0][0] != x[0][1], x[1]))
    merged, at = [], 0
    for (i1, i2, new), _ in both:
        merged += base[at:i1] + new
        at = i2
    return merged + base[at:]


def arb_entries(text):
    """(key, lines) per top-level entry, trailing comma removed; None if odd."""
    lines = text.rstrip("\n").split("\n")
    if lines[0] != "{" or lines[-1] != "}":
        return None
    entries = []
    for line in lines[1:-1]:
        m = ENTRY.match(line)
        if m:
            entries.append([line[: line.index('":') + 1].strip().strip('"'), [line]])
        elif entries:
            entries[-1][1].append(line)
        else:
            return None
    for e in entries:
        e[1][-1] = e[1][-1].rstrip().removesuffix(",")
    return entries


def merge_arb(base, ours, theirs):
    parsed = [arb_entries(t) for t in (base, ours, theirs)]
    if None in parsed:
        return None
    b, o, t = ({k: v for k, v in p} for p in parsed)
    for side in (o, t):
        if any(side.get(k) != v for k, v in b.items()):
            return None  # a base key was changed or removed
    order = [k for k, _ in parsed[0]]
    for p in parsed[1:]:
        order += [k for k, _ in p if k not in order]
    texts = {**b, **t, **o}
    for k in o.keys() & t.keys():
        if o[k] != t[k]:
            return None  # the same new key with two meanings
    blocks = ["\n".join(texts[k]) for k in order]
    return "{\n" + ",\n".join(blocks) + "\n}\n"


def resolve(path):
    base, ours, theirs = (stage(n, path) for n in (1, 2, 3))
    if None in (base, ours, theirs):
        return "kept", "a side is missing (added or deleted on one branch)"
    if path.endswith(".arb"):
        text = merge_arb(base, ours, theirs)
    else:
        merged = merge_lines(
            base.splitlines(), ours.splitlines(), theirs.splitlines()
        )
        text = None if merged is None else "\n".join(merged) + "\n"
    if text is None:
        return "kept", "a line both sides know was changed"
    with open(path, "w") as f:
        f.write(text)
    return "resolved", ""


if __name__ == "__main__":
    for p in sys.argv[1:]:
        status, why = resolve(p)
        print(f"{status} {p}" + (f": {why}" if why else ""))
