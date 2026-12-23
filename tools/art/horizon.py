#!/usr/bin/env python3
"""Paints the small signs that say what is coming (lo-que-viene), into `game/assets/art/ui/`:

- `crossing_marks.png`: the crossing's strip (`scenes/crossing/crossing_hud.gd`). A row of 18x12 cells: the cay left
  behind, the cay ahead and Florida's lit coast, then what the party rides, one for each `DataEnums.Vessel`.
- `tide_mark.png`: the tide beside the clock (`scenes/ui/tide_mark.gd`). A row of 14x18 cells: a painted post on the
  shore, with the water at six heights from low tide up to where no sand is left.
- `boat_chip_day.png`, `boat_chip_night.png`, `boat_chip_outline.png`: the patrol boat on the horizon, 17x10
  (`scenes/ui/patrol_horizon.gd`).
- `squall_bank.png`: the clouds along the top a minute before a squall (`scenes/ui/horizon_line.gd`), 128 px that repeat.

Own work, in the master palette, with the light from the top left.

Usage: python3 -I tools/art/horizon.py [--out FOLDER]
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, noise, over, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"

# --- The crossing's strip. A cell's last two rows are under water, which the strip draws over them. ---

MARK = (18, 12)
LEFT_BEHIND = [
    "..................",
    "..................",
    "..................",
    "...vv.vv..........",
    "..vvvbvvv.........",
    "..v..b..v.........",
    ".....b............",
    ".....b...v........",
    "...hhbhhvvv.......",
    ".hhhhhhhhhhhh.....",
    "hhhhhhhhhhhhhhh...",
    "hhhhhhhhhhhhhhhh..",
]
AHEAD = [
    "..................",
    "........GG.GGG....",
    ".......GGgGgGGG...",
    "......GG.GBG.GG...",
    "......G..GB...G...",
    ".........B........",
    ".........B..GG....",
    "....GG...B.GgGG...",
    "...GgGGS4BSGGGG...",
    "..S4444444444SSS..",
    ".S444444444SSSSSS.",
    "SS4444444SSSSSSSSS",
]
COAST = [
    "..................",
    ".........d........",
    ".....ii..i........",
    ".....iy.iii.......",
    ".ii..ii.iyi..ii...",
    ".iy..yi.iii..yi.i.",
    ".ii.iiiiyii.iiiyii",
    "iyiiiyiiiiyiiyiiii",
    "iiiyiiiyiyiiiiiyiy",
    "GGgGGGgGGGGgGGGGgG",
    "S4444444444444444S",
    "SS44444444444444SS",
]
RIDES = [
    # RAFT
    ["..................",
     ".......b..........",
     ".......b1.........",
     ".......b11........",
     ".......b111.......",
     ".......b1111......",
     ".......bEEEE......",
     ".......b..........",
     "..tTTTTTTTTTTt....",
     "..BBbBBBbBBBbB....",
     "...sd..sd..sd.....",
     "...dD..dD..dD....."],
    # BOAT
    ["..................",
     "..................",
     "..................",
     "..................",
     "......22..........",
     "......BB..........",
     "..dd..Uu..........",
     "..dD..uu.....11...",
     "..R1111111111RR...",
     "..rRRRRRRRRRRR....",
     "...bbbbbbbbbb.....",
     "....bbbbbbbb......"],
    # TURTLE
    ["..................",
     "..................",
     "..................",
     "..................",
     "......22..........",
     "......BB..........",
     "......Uu..........",
     "....GGgGGgG.......",
     "...GeGGeGGeG..GG..",
     "..veeveeveevvgGkG.",
     ".vv.vvvvvvvv.vGG..",
     "....GG....GG......"],
    # SWIMMERS
    ["..................",
     "..................",
     "..........222.....",
     ".........22.22....",
     "........22...22...",
     "......bbbb....2...",
     "......bb222...22..",
     "......b2k22..w.2..",
     "...w...222..w.w...",
     "..w.UUUUu....w....",
     ".w22UUUUUu........",
     "22222uuuu........."],
    # DOLPHIN_POD
    ["..................",
     "..................",
     "..................",
     "..................",
     "......s...........",
     ".....ssa..........",
     "....sCCsssa.......",
     "...sssssssssa.....",
     "..aassCCCCsskss...",
     "s.aaCCC..CCCaaass.",
     "aaa..........aa...",
     ".aa..............."],
    # CAR
    ["..................",
     "..................",
     "......cccccc......",
     ".....c1c.11cc.....",
     "....cc11c111cc....",
     "..zccccccccccccz..",
     ".cXccccXcccccccyc.",
     ".sXXXXXXXXXXXXXss.",
     "..NNnnNNNNNNnnNN..",
     ".uUUudduUUUudduUu.",
     ".uuuuuuuuuuuuuuuu.",
     "................."+"."],
    # BOARD
    ["......b...........",
     "......bR..........",
     "......bRR.........",
     "......b11R........",
     "......b111R.......",
     "......bRRRRR......",
     "....22bRRRRRR.....",
     "....BBb...........",
     "....Uub...........",
     ".1111111111111....",
     "..EEEEEEEEEEEE1...",
     ".....d............"],
]


def crossing_marks():
    cells = [LEFT_BEHIND, AHEAD, COAST] + RIDES
    image = canvas(MARK[0] * len(cells), MARK[1])
    for index, rows in enumerate(cells):
        stamp(image, rows, index * MARK[0], 0)
    return image


# --- The tide beside the clock. ---

POST = (14, 18)
# How far the water's top is from the cell's bottom, low tide first; at the last no sand is left.
LEVELS = (3, 6, 9, 11, 13, 15)
SHORE = (3, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 8)


def tide_cell(level):
    w, h = POST
    image = canvas(w, h)
    drowned = level == len(LEVELS) - 1
    # The shore climbs to the right; the last tide takes it.
    for x in range(w):
        tall = SHORE[x] - (6 if drowned else 0)
        for y in range(h - max(tall, 0), h):
            top = y == h - tall
            dot(image, x, y, "W" if top else ("S" if y < h - tall + 3 else "Z"))
    # The post, painted in bands to read the water by.
    for y in range(1, h - 2):
        band = (y // 3) % 2
        dot(image, 5, y, "w" if band else "R")
        dot(image, 6, y, "E" if band else "r")
    rect(image, 5, 0, 2, 1, "1")
    surface = h - LEVELS[level]
    for y in range(surface, h):
        for x in range(w):
            under = key_at(image, x, y)
            if under in ("W", "S", "Z"):
                continue
            if under == ".":
                key = "M" if y == surface else ("L" if y < surface + 4 else "K")
            else:
                key = "9" if under in ("w", "E", "1") else "8"
            dot(image, x, y, key)
    # Foam where the water meets the sand, and a crest or two.
    for x in range(w):
        if key_at(image, x, surface) == "M" and (key_at(image, x + 1, surface) in ("W", "S", "Z") or x in (1, 2, 9)):
            dot(image, x, surface, "x")
    if level == 0:
        # What the ebb leaves on the sand.
        stamp(image, ["R.R", "RRR"], 10, h - 10)
    return image


def tide_mark():
    image = canvas(POST[0] * len(LEVELS), POST[1])
    for level in range(len(LEVELS)):
        over(image, tide_cell(level), level * POST[0], 0)
    return image


# --- The patrol boat on the horizon, its bow to the right. ---

CHIP = [
    "......kk.k.......",
    ".....kwwkk.......",
    "....kkkkkkkk.....",
    "....kEcECEck.....",
    "....kEcECEckk....",
    "kkkkkkkkkkkkkkkkk",
    "kEwwwwwwwwwwwwwk.",
    "kRRsRRssssssssk..",
    ".kaaaaaaaaaaak...",
    "..kkkkkkkkkkk....",
]
NIGHT = {"w": "s", "E": "a", "c": "y", "C": "a", "R": "p", "s": "i", "a": "n"}


def boat_chip(kind):
    rows = CHIP
    if kind == "outline":
        rows = ["".join("k" if key == "k" else "." for key in row) for row in CHIP]
    elif kind == "night":
        rows = ["".join(NIGHT.get(key, key) for key in row) for row in CHIP]
        # The lamp on the roof is lit.
        rows[1] = ".....kyykk......."
    image = canvas(len(rows[0]), len(rows))
    stamp(image, rows, 0, 0)
    return image


# --- The squall's clouds. ---

BANK = (128, 18)


def squall_bank():
    w, h = BANK
    image = canvas(w, h)
    # Two rows of cloud: a far one, lower and paler, and the near one that hides its top. Every other cloud
    # first and then the ones between, so that the picture's two ends join like any two of them.
    for salt, count, low, body, under, rim in ((5, 8, 3.0, "D", "d", "a"), (23, 10, -1.5, "n", "q", "D")):
        for index in list(range(0, count, 2)) + list(range(1, count, 2)):
            x = (index + 0.5 * noise(index, salt)) * w / count
            y = low + 2.5 * noise(index, salt + 3)
            rx, ry = w / count * 0.62 + 3.0 * noise(index, salt + 1), 6.0 + 2.5 * noise(index, salt + 2)
            for shift in (-w, 0, w):
                ellipse(image, x + shift, y, rx, ry, rim)
                ellipse(image, x + shift, y - 1.0, rx, ry, under)
                ellipse(image, x + shift - 1.0, y - 2.6, rx - 1.0, ry, body)
    # Rain under the bellies, leaning with the wind.
    for index in range(18):
        x = int((index + noise(index, 41)) * w / 18)
        y0 = h - 1
        while y0 > 0 and key_at(image, x, y0) == ".":
            y0 -= 1
        for step in range(2 + int(noise(index, 43) * 3)):
            if y0 + 1 + step < h:
                dot(image, x - step // 2, y0 + 1 + step, "9" if step else "a", True)
    return image


PICTURES = {
    "crossing_marks.png": crossing_marks,
    "tide_mark.png": tide_mark,
    "boat_chip_day.png": lambda: boat_chip("day"),
    "boat_chip_night.png": lambda: boat_chip("night"),
    "boat_chip_outline.png": lambda: boat_chip("outline"),
    "squall_bank.png": squall_bank,
}


def main(argv=None):
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, paint in PICTURES.items():
        png.write_png(out / name, paint())
    print(f"horizon.py: wrote {len(PICTURES)} pictures to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
