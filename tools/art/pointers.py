#!/usr/bin/env python3
"""Paints the mouse's pointer (desde-que-abre): `game/assets/art/ui/pointer_arrow.png`, `pointer_hand.png` (over
something a click presses) and `pointer_text.png` (over a text field), 16x16 each. The game shows them at the whole
number its window is drawn at (`scripts/ui/game_pointer.gd`, which also holds the pixel each one points with).

Usage: python3 -I tools/art/pointers.py [--out FOLDER]
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
CELL = 16

PICTURES = {
    "pointer_arrow": [
        "n.........",
        "nn........",
        "n1n.......",
        "n11n......",
        "n111n.....",
        "n1111n....",
        "n11111n...",
        "n111111n..",
        "n1111114n.",
        "n1111nnnnn",
        "n14n14n...",
        "n4n.n14n..",
        "nn..n14n..",
        "n....nn...",
    ],
    # A canvas work glove with a blue cuff.
    "pointer_hand": [
        "....nn......",
        "...nWWn.....",
        "...nW4n.....",
        "...nW4n.....",
        "...nW4nnn...",
        "...nW4nW4nn.",
        ".nnnW4nW4nWn",
        "nW4nW4W4W44n",
        "nWWWWWWWWW4n",
        ".nWWWWWWW45n",
        "..nWWWWW445n",
        "...nWWW445n.",
        "...nlUUUUun.",
        "...nllUUUun.",
        "...nnnnnnnn.",
    ],
    "pointer_text": [
        "nnnnnnn",
        "n11111n",
        "nnn1nnn",
        "..n1n..",
        "..n1n..",
        "..n1n..",
        "..n1n..",
        "..n1n..",
        "..n1n..",
        "nnn1nnn",
        "n11111n",
        "nnnnnnn",
    ],
}


def paint(rows):
    image = canvas(CELL, CELL)
    stamp(image, rows, 0, 0)
    return image


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    out = pathlib.Path(parser.parse_args(argv).out)
    out.mkdir(parents=True, exist_ok=True)
    for name, rows in PICTURES.items():
        png.write_png(out / f"{name}.png", paint(rows))
    print(f"pointers.py: wrote {len(PICTURES)} pictures in {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
