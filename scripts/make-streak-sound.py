#!/usr/bin/env python3
"""Writes the sound of a streak that goes up a level (ADR-0058).

Three plucked strings, one per loop of the knot, then the flame catches: a soft
rush of air and a chord that rings out. The bloom is at 0.48 s, where the
animation bursts. Usage: make-streak-sound.py [out.wav]"""
import math
import random
import struct
import sys
import wave

RATE = 24000
LENGTH = 2.0
BLOOM = 0.48
random.seed(3)  # the same file every time


def pluck(freq, seconds, soft):
    """Karplus-Strong: a burst of noise that a string's length turns into a tone."""
    # The averaging below holds the wave back by 0.3 of a sample.
    period = RATE / freq - 0.3
    n = int(period)
    part = period - n
    line = [random.uniform(-1, 1) for _ in range(n + 1)]
    for _ in range(soft):
        line = [(a + b) / 2 for a, b in zip(line, line[1:] + line[:1])]
    mean = sum(line) / len(line)
    line = [v - mean for v in line]
    out, at, last = [], 0, 0.0
    for _ in range(int(seconds * RATE)):
        now = line[at]
        after = line[(at + 1) % len(line)]
        tuned = now * part + after * (1 - part)
        value = 0.998 * (0.7 * tuned + 0.3 * last)
        last = tuned
        line[at] = value
        out.append(now)
        at = (at + 1) % len(line)
    return out


def rush(seconds):
    """Air: noise through a low pass that opens and closes."""
    out, low = [], 0.0
    total = int(seconds * RATE)
    for i in range(total):
        x = i / total
        opening = 0.02 + 0.16 * math.sin(math.pi * min(1, x * 1.6)) ** 2
        low += opening * (random.uniform(-1, 1) - low)
        out.append(low * math.sin(math.pi * x) ** 1.5)
    return out


mix = [0.0] * int(LENGTH * RATE)


def add(samples, at, gain):
    start = int(at * RATE)
    peak = max(map(abs, samples)) or 1
    for i, v in enumerate(samples):
        if start + i < len(mix):
            mix[start + i] += v / peak * gain


# D major with the ninth: open, without the triumph of a fanfare.
D4, A4, D5, E5, FS5, A5 = 293.66, 440.0, 587.33, 659.26, 739.99, 880.0
for i, note in enumerate((D4, A4, D5)):
    add(pluck(note, 1.2, 3), 0.16 * i, 0.42 + 0.06 * i)
add(rush(0.7), BLOOM - 0.18, 0.4)
for i, note in enumerate((D4, A4, FS5, A5, E5 * 2)):
    add(pluck(note, 1.5, 2), BLOOM + 0.012 * i, (0.5, 0.42, 0.42, 0.34, 0.16)[i])

fade = int(0.35 * RATE)
for i in range(fade):
    mix[-1 - i] *= i / fade
peak = max(map(abs, mix))
data = b"".join(struct.pack("<h", int(v / peak * 0.7 * 32767)) for v in mix)
path = sys.argv[1] if len(sys.argv) > 1 else "apps/mobile/assets/sounds/streak_up.wav"
with wave.open(path, "wb") as f:
    f.setnchannels(1)
    f.setsampwidth(2)
    f.setframerate(RATE)
    f.writeframes(data)
