#!/usr/bin/env python3
"""Paints what flies on the raft (la-balsa-con-nombre): a pole with a washed shopping bag, some boxers, a
sock with no pair, waving in four frames. No flag of any country.

`raft_flags.png` has a row a thing and a column a frame, each cell CELL; `raft_flags_frames.tres` names a row's
animation after it. The pole's foot is at FOOT in the cell (`RaftFlagsLook.FOOT`). No outside pack.

Usage: python3 -I tools/art/raft_flags.py [--out FOLDER]
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, key_at, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/structures"
NAME = "raft_flags.png"
FRAMES_NAME = "raft_flags_frames.tres"
CELL = (24, 30)
FRAMES = 4
FOOT = (3, 28)
# The top left of what flies, beside the pole.
AT = (6, 3)
SPEED = 5.0
EDGE = "p"

# How the wind moves it. "flag": held by its side, a wave runs along it. "hang": held by its top, its lower
# part swings. "heavy": it hardly moves.
FLAG = ((0, 0, 0, 1, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0), (0, 0, 1, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0, 0),
        (0, 0, 1, 1, 0, 0, 0, -1, -1, -1, 0, 0, 0, 1), (0, 0, 0, 0, 0, 0, 1, 1, 1, 0, 0, -1, -1, -1))
HANG = ((0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0), (0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 2, 2),
        (0, 0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3), (0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1))
HEAVY = ((0,) * 12, (0,) * 12, (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1), (0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1))

# Rows of palette keys (paint.KEYS), "." clear and "_" a hole that shows what is behind, its dark rim in the
# rows round it.
THINGS = {}


def thing(look, wind, rows):
    THINGS[look] = (wind, rows.split())


# A house dress by its strap: it widens downwards.
thing("bata", "hang", """
..PP...PP..
..PPP.PPP..
...PPPPP...
...PwPPP...
...PPPPP...
..PPPPwPP..
..PPPPPPP..
.PPwPPPPPP.
.PPPPPPwPP.
PPPPwPPPPPP
mmmmmmmmmmm
""")
# A cloth coffee strainer full of wind, from its wire ring to its brown tip.
thing("colador", "flag", """
s...........
st5.........
s6t555......
s6t5555tt...
s6tt55tttBB.
s6ttttttBBbb
s6tttttBBBb.
s6tttBBBB...
s6tBBB......
s6B.........
s...........
""")
# A floor cloth, with the hole for the stick.
thing("frazada", "heavy", """
aaaaaaaaaa
dddddddddd
aaaappasaa
asap__paaa
aaap__paaa
aaaappaasa
aaaaaaaasa
aasaaaaaaa
dddddddddd
aaaaaaaaaa
.a..a..a.a
""")
# A shopping bag, washed and full of air.
thing("jabita", "flag", """
www....www.
w.w....w.w.
w.w....w.w.
wwww..wwwC.
wwwwwwwwwC.
wCwwwwwwwwC
wwCwwwwwwwC
wwwwwwwCwwC
wwwwwwCwwCs
CwwwwwwwCCs
CCCwwwCCCs.
""")
# A shower curtain with its ducks.
thing("cortina", "flag", """
w..w..w..w..w..
ooooooooooooooo
ooooooooooooooo
oowwoooooowwooo
oywwowoooywwowo
oowwwwoooowwwwo
ooowwooooooowwo
ooooooooooooooo
ooooooooooooooo
RooRRooRRooRRoo
""")
# A T-shirt by its sleeve, with letters nobody can read any more.
thing("pulover", "hang", """
yyyyy..yyyyyy
yyyyyyyyyyyyy
yyyyyyyyyyyyy
...yyyyyyy...
...yppypyy...
...yyyyyyy...
...ypypppy...
...yyyyyyy...
...yyyyyyy...
...yyyyyyy...
...tttttttt..
""")
# One sock.
thing("media", "hang", """
wwwww......
GGGGG......
wwwww......
GGGGG......
gGGGG......
gGGGG......
gGGGGGGG...
gGGGGGGGGG.
gGGGGGGGpG.
.GGGGGGGGG.
..eeeeeee..
""")
# What is left of a banner: the end that every slogan has.
thing("cartel", "flag", """
RRRRRRRRRRRRRRRR
RwRRRwRwwwRwwwR.
RwwRwwRwRwRwRRRR
RwRwRwRwRwRwwwR.
RwRRRwRwRwRRRwRR
RwRRRwRwwwRwwwR.
rrrrrrrrrrrrrrrr
""")
# Boxers made of a flour sack.
thing("calzoncillo", "hang", """
TTTTTTTTTTT
444444444W4
44444444444
44444uuu444
44444ulu444
44444444444
44444.44444
44444.44444
54444.44445
55555.55555
""")


def body(look, frame):
    """The pixels of `look` in `frame`: {(x, y): key}, from its own top left; "_" is a hole."""
    wind, rows = THINGS[look]
    found = {}
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key == ".":
                continue
            if wind == "flag":
                found[(x, y + FLAG[frame][min(x, len(FLAG[frame]) - 1)])] = key
            else:
                swing = (HANG if wind == "hang" else HEAVY)[frame]
                found[(x + swing[min(y, len(swing) - 1)], y)] = key
    return found


def cell(look, frame):
    image = canvas(*CELL)
    # The pole: a stick with its light and its dark edge, and a knob.
    foot_x, foot_y = FOOT
    for y in range(1, foot_y + 1):
        dot(image, foot_x - 1, y, EDGE)
        dot(image, foot_x, y, "t" if y < foot_y - 3 else "6")
        dot(image, foot_x + 1, y, "B")
        dot(image, foot_x + 2, y, EDGE)
    for x in (foot_x, foot_x + 1):
        dot(image, x, 0, EDGE)
        dot(image, x, foot_y + 1, EDGE)
    pixels = body(look, frame)
    holes = {at for at, key in pixels.items() if key == "_"}
    drawn = {at: key for at, key in pixels.items() if key != "_"}
    # Its dark edge, all round but not in a hole.
    for (x, y) in drawn:
        for at in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if at not in drawn and at not in holes and key_at(image, AT[0] + at[0], AT[1] + at[1]) == ".":
                dot(image, AT[0] + at[0], AT[1] + at[1], EDGE)
    for (x, y), key in drawn.items():
        dot(image, AT[0] + x, AT[1] + y, key)
    return image


def sheet():
    image = canvas(CELL[0] * FRAMES, CELL[1] * len(THINGS))
    for row, look in enumerate(THINGS):
        for frame in range(FRAMES):
            picture = cell(look, frame)
            for y in range(CELL[1]):
                for x in range(CELL[0]):
                    image.set(frame * CELL[0] + x, row * CELL[1] + y, picture.get(x, y))
    return image


def frames_text():
    """The SpriteFrames resource: an animation a thing."""
    out = ['[gd_resource type="SpriteFrames" format=3]', "",
           f'[ext_resource type="Texture2D" path="res://assets/art/structures/{NAME}" id="1_sheet"]', ""]
    for row, look in enumerate(THINGS):
        for frame in range(FRAMES):
            out += [f'[sub_resource type="AtlasTexture" id="{look}_{frame}"]', 'atlas = ExtResource("1_sheet")',
                    f"region = Rect2({frame * CELL[0]}, {row * CELL[1]}, {CELL[0]}, {CELL[1]})", ""]
    animations = []
    for look in THINGS:
        cells = ", ".join('{\n"duration": 1.0,\n"texture": SubResource("%s_%d")\n}' % (look, f) for f in range(FRAMES))
        animations.append('{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}' % (cells, look, SPEED))
    out += ["[resource]", "animations = [%s]" % ", ".join(animations), ""]
    return "\n".join(out)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    out = pathlib.Path(parser.parse_args(argv).out)
    out.mkdir(parents=True, exist_ok=True)
    png.write_png(out / NAME, sheet())
    (out / FRAMES_NAME).write_text(frames_text(), encoding="utf-8")
    print(f"raft_flags.py: wrote {out / NAME}, {len(THINGS)} things of {FRAMES} frames")
    return 0


if __name__ == "__main__":
    sys.exit(main())
