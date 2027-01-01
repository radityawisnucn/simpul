#!/usr/bin/env python3
"""Rewrites SVG path data as the absolute M, L, C and Z that svg_path.dart reads.

Usage: svg-to-mlcz.py < paths.txt     lines of name=<path data>, any commands
Used for lib/features/bills/presentation/brand_marks.dart (ADR-0052)."""
import math
import re
import sys

COUNT = dict(M=2, L=2, H=1, V=1, C=6, S=4, Q=4, T=2, A=7, Z=0)
NUMBER = re.compile(r"[\s,]*([+-]?(?:\d+\.?\d*|\.\d+)(?:[eE][+-]?\d+)?)")
FLAG = re.compile(r"[\s,]*([01])")


def commands(data):
    """(letter, numbers) with repeats written out; arc flags may be glued."""
    for m in re.finditer(r"([MLHVCSQTAZmlhvcsqtaz])([^MLHVCSQTAZmlhvcsqtaz]*)", data):
        letter, rest, at = m[1], m[2], 0
        n = COUNT[letter.upper()]
        if n == 0:
            yield letter, []
            continue
        while rest[at:].strip(" ,\n"):
            out = []
            for i in range(n):
                flag = letter in "Aa" and i in (3, 4)
                hit = (FLAG if flag else NUMBER).match(rest, at)
                out.append(float(hit[1]))
                at = hit.end()
            yield letter, out
            letter = {"M": "L", "m": "l"}.get(letter, letter)


def arc(x0, y0, rx, ry, turn, large, sweep, x, y):
    """The arc as cubics (SVG 1.1, F.6.5)."""
    if rx == 0 or ry == 0 or (x0, y0) == (x, y):
        return [(x0, y0, x, y, x, y)]
    rx, ry, phi = abs(rx), abs(ry), math.radians(turn)
    cos, sin = math.cos(phi), math.sin(phi)
    dx, dy = (x0 - x) / 2, (y0 - y) / 2
    px, py = cos * dx + sin * dy, cos * dy - sin * dx
    grow = px * px / (rx * rx) + py * py / (ry * ry)
    if grow > 1:
        rx, ry = rx * math.sqrt(grow), ry * math.sqrt(grow)
    under = rx * rx * py * py + ry * ry * px * px
    k = math.sqrt(max(0, (rx * rx * ry * ry - under) / under)) * (-1 if large == sweep else 1)
    cx1, cy1 = k * rx * py / ry, -k * ry * px / rx
    cx, cy = cos * cx1 - sin * cy1 + (x0 + x) / 2, sin * cx1 + cos * cy1 + (y0 + y) / 2
    a = math.atan2((py - cy1) / ry, (px - cx1) / rx)
    d = math.atan2((-py - cy1) / ry, (-px - cx1) / rx) - a
    d += 2 * math.pi if sweep and d < 0 else -2 * math.pi if not sweep and d > 0 else 0
    parts = max(1, math.ceil(abs(d) / (math.pi / 2) - 1e-9))
    step = d / parts
    t = 4 / 3 * math.tan(step / 4)

    def put(ux, uy):
        return cx + rx * ux * cos - ry * uy * sin, cy + rx * ux * sin + ry * uy * cos

    out = []
    for _ in range(parts):
        b = a + step
        out.append((
            *put(math.cos(a) - t * math.sin(a), math.sin(a) + t * math.cos(a)),
            *put(math.cos(b) + t * math.sin(b), math.sin(b) - t * math.cos(b)),
            *put(math.cos(b), math.sin(b)),
        ))
        a = b
    return out


def absolute(data):
    x = y = sx = sy = 0.0
    last, hx, hy, out = "", 0.0, 0.0, []
    for letter, n in commands(data):
        up = letter.upper()
        if letter.islower():
            if up == "H":
                n = [n[0] + x]
            elif up == "V":
                n = [n[0] + y]
            elif up == "A":
                n = n[:5] + [n[5] + x, n[6] + y]
            else:
                n = [v + (y if i % 2 else x) for i, v in enumerate(n)]
        if up == "Z":
            out.append(("Z", ()))
            x, y = sx, sy
        elif up == "M":
            out.append(("M", n))
            x, y = sx, sy = n
        elif up in "LHV":
            x, y = (n[0], y) if up == "H" else (x, n[0]) if up == "V" else n
            out.append(("L", (x, y)))
        elif up in "CS":
            if up == "S":
                first = (2 * x - hx, 2 * y - hy) if last in ("C", "S") else (x, y)
                n = [*first, *n]
            out.append(("C", n))
            hx, hy, x, y = n[2:]
        elif up in "QT":
            if up == "T":
                n = [*((2 * x - hx, 2 * y - hy) if last in ("Q", "T") else (x, y)), *n]
            hx, hy, ex, ey = n
            out.append(("C", (x + 2 / 3 * (hx - x), y + 2 / 3 * (hy - y), ex + 2 / 3 * (hx - ex), ey + 2 / 3 * (hy - ey), ex, ey)))
            x, y = ex, ey
        elif up == "A":
            for c in arc(x, y, *n):
                out.append(("C", c))
            x, y = n[5:]
        last = up
    return out


def written(v):
    s = f"{v:.2f}".rstrip("0").rstrip(".")
    return "0" if s in ("-0", "") else s


if __name__ == "__main__":
    for line in sys.stdin:
        name, data = line.rstrip("\n").split("=", 1)
        print(name + "=" + "".join(c + " ".join(map(written, n)) for c, n in absolute(data)))
