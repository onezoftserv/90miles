#!/usr/bin/env python3
"""Paints the smoke at the view's edge that says somebody keeps a fire over there (el-humo-se-ve):
`game/assets/art/ui/smoke_sign.png`, a loop of 8 cells of 26x40 in a row (`scenes/ui/smoke_signs.gd`).

Puffs leave a small fire, grow, lean with the wind and come apart. Each has its own dark edge, so it reads on
sand, on sea and at night. Own work, in the master palette.

Usage: python3 -I tools/art/smoke.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import ball, canvas, dot, outline, over, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
NAME = "smoke_sign.png"
CELL = (26, 40)
FRAMES = 8
PUFFS = 4
W, H = CELL
# Where the smoke leaves the fire.
FOOT = (7, 32)
SMOKE = ["a", "s", "E", "w"]
FLAMES = (("...o..", "..oo..", ".oyyo.", ".oywo."), ("..o...", "..oo..", ".oyo..", ".oywyo"))


def puff(age, side):
    """One puff `age` old, 0 as it leaves the fire and 1 as it is gone."""
    image = canvas(W, H)
    x = FOOT[0] + 11.0 * age ** 1.5 + 0.8 * math.sin(age * 7.0 + side)
    y = FOOT[1] - 27.0 * age
    if age > 0.86:
        # Coming apart.
        far = (age - 0.86) * 14.0
        for dx, dy, r in ((-3 - far, 1, 2.0), (3 + far, -1, 1.6), (0, -2 - far, 1.4)):
            ball(image, x + dx, y + dy, r, r, SMOKE[1:])
    else:
        r = 1.5 + 4.4 * min(age * 1.35, 1.0)
        ball(image, x, y, r, r * 0.86, SMOKE)
        if r > 3.0:
            ball(image, x + side * r * 0.62, y + r * 0.24, r * 0.62, r * 0.56, SMOKE)
            ball(image, x - side * r * 0.34, y - r * 0.42, r * 0.56, r * 0.5, SMOKE[1:])
    outline(image, "n")
    return image


def fire(image, frame):
    """The little fire, or what is seen of it: two sticks and a flame."""
    small = canvas(W, H)
    rect(small, FOOT[0] - 4, H - 4, 8, 2, "B")
    rect(small, FOOT[0] - 4, H - 4, 8, 1, "t")
    stamp(small, FLAMES[(frame // 2) % 2], FOOT[0] - 3, H - 8)
    outline(small, "n")
    over(image, small)


def smoke():
    sheet = canvas(W * FRAMES, H)
    for frame in range(FRAMES):
        cell = canvas(W, H)
        ages = [((frame / FRAMES + i) / PUFFS, -1 if i % 2 else 1) for i in range(PUFFS)]
        for age, side in sorted(ages, reverse=True):
            over(cell, puff(age, side))
        fire(cell, frame)
        over(sheet, cell, frame * W, 0)
    return sheet


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    png.write_png(out / NAME, smoke())
    print(f"smoke.py: wrote {NAME} to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
