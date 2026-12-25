#!/usr/bin/env python3
"""Turns the owner's card art into the app's bundle (ADR-0029): python3 scripts/build-card-art.py

Reads docs/design/figcraft/card-art/clean, writes apps/mobile/assets/cards. Both are out of git.
Needs Pillow.
"""
import pathlib
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
SRC = ROOT / "docs/design/figcraft/card-art/clean"
OUT = ROOT / "apps/mobile/assets/cards"
SIZE = (720, 454)  # ISO 7810 ratio, sharp at the widest card in the app
SKIP = {"mandiri-kk-traveloka"}  # one file, two cards
RENAME = {"cimbniaga": "cimb"}  # the prefix is the app's institution code

OUT.mkdir(parents=True, exist_ok=True)
for old in OUT.glob("*.webp"):
    old.unlink()
total = 0
for src in sorted(SRC.glob("*.png")):
    if src.stem in SKIP:
        continue
    art = Image.open(src).convert("RGBA")
    art = art.crop(art.getchannel("A").point(lambda a: 255 if a > 40 else 0).getbbox())
    if art.height > art.width:
        art = art.rotate(90, expand=True)
    bank, _, product = src.stem.partition("-")
    out = OUT / f"{RENAME.get(bank, bank)}-{product}.webp"
    art.resize(SIZE, Image.LANCZOS).save(out, quality=82, method=6)
    total += out.stat().st_size
print(f"{len(list(OUT.glob('*.webp')))} cards, {total / 1e6:.1f} MB")
