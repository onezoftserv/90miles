"""Paints the buildings (a-la-medida, docs/ART_RULES.md): houses, the lighthouse, the hotel and the
shacks, each at the size of the people who use it. A door opening is at least 14x26.

A building is seen from the front and a little from above: the front wall, then the roof's near slope over
it. The light comes from the top left, so the right edge of everything is a tone darker, and the eaves lay
a dark band on the wall. Colours are the letters of paint.KEYS. The pictures go in fixes/structures/, whole,
and structures.py copies them; the same run always gives the same bytes. No packs, standard library only.

Usage: python -I tools/art/houses.py [names] [--out tools/art/fixes/structures]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import ball, canvas, dot, ellipse, key_at, line, noise, outline, over, polygon, rect, recoloured, soft_noise, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes" / "structures"
FLOOR_OUT = HERE / "fixes" / "terrain"

# Ramps, dark to light: seam, shade, body, light, edge.
PINE = "pbB6t"
DRIFT = "pbB65"
PINK = "b32T1"
GREEN = "qeeYx"
BLUE = "n789z"
LIME = "aasCw"
TIN = "DasCw"
CONCRETE = "DdaFE"


# --- walls ----------------------------------------------------------------------------------------

def boards(image, x, y, width, height, ramp, salt, plank=5, worn=0.0):
    """A wall of boards laid across: each lit along its top, shaded along its foot, with joints that never
    line up, a few nail heads and, `worn`, patches where the paint is gone to the wood."""
    seam, shade, body, light, edge = ramp
    for row in range(height):
        at = row % plank
        board = row // plank
        for col in range(width):
            key = body
            if at == 0:
                key = light
            elif at == plank - 1:
                key = seam if noise(col // 4, board, salt) < 0.3 else shade
            elif noise(col // 5, row, salt + 1) < 0.14:
                key = shade
            elif at == 1 and noise(col // 4, board, salt + 2) < 0.22:
                key = light
            if worn and at not in (0, plank - 1) and noise((col + at) // 5, board, salt + 3) < worn:
                key = "B" if at == plank - 2 else "6"
            dot(image, x + col, y + row, key)
        joint = int(noise(board, salt + 4) * width)
        if at not in (plank - 1,) and 4 < joint < width - 4:
            dot(image, x + joint, y + row, seam)
            if at == 2:
                dot(image, x + joint - 2, y + row, seam)
                dot(image, x + joint + 2, y + row, seam)


def upright_boards(image, x, y, width, height, ramp, salt, plank=5):
    seam, shade, body, light, _edge = ramp
    for col in range(width):
        at, board = col % plank, col // plank
        for row in range(height):
            key = light if at == 0 else (seam if at == plank - 1 else body)
            if key == body and noise(board, row // 5, col, salt) < 0.16:
                key = shade
            dot(image, x + col, y + row, key)


def plaster(image, x, y, width, height, ramp, salt, cracks=2):
    """A limewashed wall: flat, with a stained foot and a few places where it fell off."""
    seam, shade, body, light, edge = ramp
    for row in range(height):
        for col in range(width):
            key = light
            if row >= height - 5 and noise((x + col) // 3, row // 2, salt) < 0.25 + 0.15 * (row - height + 5):
                key = body
            elif noise(col // 6, row // 3, salt + 1) < 0.07:
                key = body
            dot(image, x + col, y + row, key)
    for i in range(cracks):
        cx = x + 4 + int(noise(i, salt + 2) * (width - 12))
        cy = y + 5 + int(noise(i, salt + 3) * (height - 14))
        for dx, dy in ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1), (3, 1), (1, 2), (2, 2)):
            dot(image, cx + dx, cy + dy, shade if dy == 0 else body)
        dot(image, cx + 3, cy, seam)


def eaves_shadow(image, x, y, width, table, deep=3):
    """The dark band a roof throws on the wall under it, soft at its foot."""
    for row in range(deep):
        for col in range(width):
            if row == deep - 1 and (x + col) % 2:
                continue
            key = key_at(image, x + col, y + row)
            if key in table:
                dot(image, x + col, y + row, table[key])


def side_shade(image, x, y, width, height, table):
    for row in range(height):
        for col in range(width):
            key = key_at(image, x + col, y + row)
            if key in table:
                dot(image, x + col, y + row, table[key])


# One tone down for whatever a shadow falls on.
DOWN = {"t": "6", "6": "B", "B": "b", "b": "p", "5": "6", "T": "5", "1": "T", "2": "3", "3": "B", "w": "C", "C": "s", "s": "a", "a": "d", "d": "D",
        "E": "F", "F": "a", "Y": "e", "x": "Y", "z": "9", "9": "8", "8": "7", "7": "n", "e": "q", "D": "q", "4": "5", "W": "S", "S": "Z", "Z": "6",
        "o": "B", "r": "p", "g": "G", "G": "e", "R": "r", "m": "R"}


# --- roofs ----------------------------------------------------------------------------------------

def slope(top_left, top_right, foot_left, foot_right, top, height):
    """The left and right ends of each row of a roof's near slope."""
    for row in range(height):
        t = row / max(height - 1, 1)
        yield top + row, round(top_left + (foot_left - top_left) * t), round(top_right + (foot_right - top_right) * t)


def tin_roof(image, rows, salt, rust=0.16, ramp=TIN, sheet=15, rib=4):
    """Corrugated sheets: ribs down the slope, each row of sheets lapping the next, rust from the nails."""
    shade2, shade, body, light, edge = ramp
    rows = list(rows)
    top, height = rows[0][0], len(rows)
    for y, left, right in rows:
        for x in range(left, right):
            at = (x + 100) % rib
            key = (light, body, body, shade)[at]
            lap = (y - top) % sheet
            patch = noise((x + 100) // 12, (y - top) // sheet, salt)
            if lap == 0 and y > top:
                key = shade2
            elif lap == 1 and at < 2 and y > top:
                key = edge
            elif patch < rust * 1.6:
                rusty = noise((x + 100) // 2, (y - top) // 3, salt + 1)
                if rusty < 0.72 - 0.03 * lap:
                    key = ("o", "3", "3", "b")[at] if rusty < 0.34 else ("t", "3", "3", "B")[at]
            elif noise((x + 100) // 3, (y - top) // 4, salt + 2) < rust * 0.35:
                key = ("t", "3", "B", "B")[at]
            if x >= right - 4 and key in (light, body, edge):
                key = {light: body, body: shade, edge: light}[key]
            dot(image, x, y, key)
    y, left, right = rows[-1]
    for x in range(left, right):
        dot(image, x, y, light if (x + 100) % rib < 2 else shade)
        dot(image, x, y + 1, shade2)
    y, left, right = rows[0]
    for x in range(left, right):
        dot(image, x, y, edge if x < right - 5 else body)
    return height


def tile_roof(image, rows, salt, ramp="pbroo", moss=0.0):
    """Clay tiles in rows, each a small arch with its mouth dark."""
    seam, shade, body, light, edge = ramp
    rows = list(rows)
    top = rows[0][0]
    for y, left, right in rows:
        course = (y - top) // 5
        at = (y - top) % 5
        for x in range(left, right):
            col = (x + 100 + (course % 2) * 3) % 6
            tile = (x + 100 + (course % 2) * 3) // 6
            if at == 4:
                key = seam if col in (0, 5) else shade
            elif col == 5:
                key = shade
            elif col == 0 and at > 0:
                key = body
            elif at == 0:
                key = edge if col in (1, 2) else body
            else:
                key = light if col in (1, 2, 3) else body
            tone = noise(tile, course, salt)
            if tone < 0.16 and key == light:
                key = "3"
            elif tone > 0.86 and key == light:
                key = "t"
            if moss and noise(tile, course, salt + 1) < moss and at > 1:
                key = "v" if col % 2 else "O"
            if x >= right - 5 and key in (light, edge, "t"):
                key = body
            dot(image, x, y, key)
    y, left, right = rows[0]
    for x in range(left, right):
        dot(image, x, y - 1, edge if (x // 4) % 2 else light)
        dot(image, x, y - 2, "t" if (x // 4) % 2 else edge)


def thatch_roof(image, rows, salt, ramp="pBhtS", green=0.05):
    """Palm guano in layers, each ending in a ragged fringe over the next."""
    dark, shade, body, light, edge = ramp
    rows = list(rows)
    top, height = rows[0][0], len(rows)
    layer = 8
    for y, left, right in rows:
        for x in range(left, right):
            hang = int(noise(x, (y - top) // layer, salt) * 3)
            at = (y - top + hang) % layer
            strand = noise(x // 1, (y - top + hang) // layer, salt + 1)
            if at == 0:
                key = dark
            elif at == 1:
                key = shade
            elif at >= layer - 2:
                key = edge if strand > 0.6 else light
            else:
                key = light if strand > 0.62 else (body if strand > 0.22 else shade)
            if noise(x // 2, (y - top) // 5, salt + 2) < green and at > 2:
                key = "O"
            if x >= right - 4 and key in (light, edge):
                key = body
            dot(image, x, y, key)
    y, left, right = rows[-1]
    for x in range(left, right):
        drop = int(noise(x, 9, salt + 3) * 5)
        for d in range(drop):
            dot(image, x, y + 1 + d, (body, shade, shade, dark)[min(d, 3)] if noise(x, 5, salt) > 0.3 else light)


# --- openings -------------------------------------------------------------------------------------

def door(image, x, y, width, height, ramp, frame="b", ajar=False, inside="n", knob="t"):
    """A panelled door in its frame, or, `ajar`, the dark room behind it with the leaf against the wall."""
    seam, shade, body, light, _edge = ramp
    rect(image, x - 2, y - 2, width + 4, height + 2, frame)
    line(image, x - 2, y - 2, x + width + 1, y - 2, DOWN.get(frame, frame) if frame != "w" else "w")
    if ajar:
        rect(image, x, y, width, height, inside)
        rect(image, x, y + height - 6, width, 6, "p")
        leaf = max(3, width // 3)
        rect(image, x, y, leaf, height, shade)
        line(image, x, y, x, y + height - 1, body)
        line(image, x + leaf - 1, y, x + leaf - 1, y + height - 1, seam)
        return
    rect(image, x, y, width, height, body)
    line(image, x, y, x, y + height - 1, light)
    line(image, x, y, x + width - 1, y, light)
    line(image, x + width - 1, y, x + width - 1, y + height - 1, shade)
    inner = (width - 6) // 2
    for px in (x + 2, x + 4 + inner):
        for py, tall in ((y + 3, height // 2 - 5), (y + height // 2 + 1, height // 2 - 4)):
            rect(image, px, py, inner, tall, shade)
            line(image, px, py, px + inner - 1, py, seam)
            line(image, px, py, px, py + tall - 1, seam)
            line(image, px + inner - 1, py + 1, px + inner - 1, py + tall - 1, light)
    dot(image, x + width - 2, y + height // 2, knob)


def window(image, x, y, width, height, frame="w", sill="C", glass="i", shutters=None, open_wide=True):
    """Four panes of dark glass (WindowLights lights that colour) and, with `shutters` (a ramp), louvred
    leaves folded back on the wall on either side. Returns the panes."""
    rect(image, x, y, width, height, frame)
    half, tall = (width - 3) // 2, (height - 3) // 2
    panes = []
    for px in (x + 1, x + 2 + half):
        for py in (y + 1, y + 2 + tall):
            rect(image, px, py, half, tall, glass)
            panes.append((px, py, half, tall))
    line(image, x - 1, y + height, x + width, y + height, sill)
    line(image, x - 1, y + height + 1, x + width, y + height + 1, DOWN.get(sill, "d"))
    if shutters:
        seam, shade, body, light, _edge = shutters
        for left in (x - 6, x + width + 1):
            rect(image, left, y, 5, height, body)
            for row in range(1, height - 1, 2):
                line(image, left + 1, y + row, left + 3, y + row, shade)
                line(image, left + 1, y + row + 1, left + 3, y + row + 1, light)
            line(image, left + 4, y, left + 4, y + height - 1, seam)
            line(image, left, y + height - 1, left + 4, y + height - 1, seam)
    return panes


# --- things ---------------------------------------------------------------------------------------

POT = ("..G.g.", ".GgGGe", "GgeGev", ".veev.", "3oo33b", ".3o3b.", ".33bb.")
TANK = (".LLLLLLL.", "LMMMMLLKK", "KLMMLLKKJ", "LMMLLLKKJ", "LMMLLLKKJ", "KLLLLKKKJ", "LMMLLLKKJ", "LMMLLLKKJ", "KLLLLKKJJ", ".JKKKJJJ.")
# Aerials are all line, so they are drawn in the outline's own colour.
AERIAL = ("n...n...n", ".n..n..n.", "nnnnnnnnn", "....n....", "..n.n.n..", "..nnnnn..", "....n....", "....n....", "....n....", "....n....")
TYRE = ("..DDDD..", ".DddddD.", "Dd.qq.qD", "Dq....dD", "Dq....dD", "DqDqqddD", ".DDddDD.", "..DDDD..")
BUOY = (".oo.", "oott", "wwCC", "oooB", ".oB.")
FISH = ("ss.s", ".ass", "ss.a")
CRATE = ("tttttttt", "6p66p66p", "tttttttt", "6p66p66p", "BBBBBBBB")
ROCKER = ("..6......", "..66.....", "..6B.....", "..6B.....", "..6B6666.", "..6BBBB6.", "..666666.", "..6...B..", "6.6...B.6", ".6666666.")
LANTERN = (".n.", "nyn", "yoy", "nnn")
JARS = ("C.C", "zoz", "8o8")


def steps(image, x, y, width):
    rect(image, x, y, width, 2, "E")
    rect(image, x, y + 2, width, 1, "F")
    rect(image, x - 1, y + 3, width + 2, 1, "a")


def posts(image, xs, y, tall=4, key="p"):
    for x in xs:
        rect(image, x, y, 3, tall, key)


def wire(image, x0, y0, x1, y1, key="p", bow=0):
    """A cord from peg to peg, hanging `bow` px in the middle."""
    steps_ = max(abs(x1 - x0), 1)
    for i in range(steps_ + 1):
        s = i / steps_
        dot(image, round(x0 + (x1 - x0) * s), round(y0 + (y1 - y0) * s + 4 * bow * s * (1 - s)), key)


def finish(image, line_key="n", aerials=(), lines=()):
    """The closed outline, and after it what is nothing but line: aerials, rails, bars."""
    outline(image, line_key)
    for x, y in aerials:
        stamp(image, AERIAL, x, y)
    for x0, y0, x1, y1 in lines:
        line(image, x0, y0, x1, y1, line_key)
    return image


# --- the buildings --------------------------------------------------------------------------------
# All the family's and the fishermen's houses share a plan: a kitchen on the west side, a window at
# WINDOW, a door at DOOR, so one scene lights them all.

WINDOW = (28, 53, 11, 13)
DOOR = (53, 50, 14, 28)


def kitchen(image, salt, back="p", ramp="nbB63", things=()):
    """The lean-to kitchen: open in front, its shelf, stove and pots in the dark, under its own tin."""
    rect(image, 3, 46, 18, 32, back)
    rect(image, 3, 46, 18, 5, "n")
    for x in (3, 18):
        rect(image, x, 46, 3, 32, ramp[2])
        line(image, x, 46, x, 77, ramp[3])
        line(image, x + 2, 46, x + 2, 77, ramp[1])
    line(image, 6, 57, 17, 57, "6")
    line(image, 6, 58, 17, 58, "b")
    stamp(image, JARS, 7, 54)
    stamp(image, JARS, 12, 54)
    rect(image, 6, 68, 12, 10, "F")
    line(image, 6, 68, 17, 68, "E")
    rect(image, 8, 71, 5, 5, "n")
    stamp(image, (".o.", "oyo"), 9, 74)
    stamp(image, (".aaaa.", "assaad", "dssaad", ".dddd."), 8, 64)
    for rows, x, y in things:
        stamp(image, rows, x, y)
    tin_roof(image, slope(6, 22, 1, 24, 36, 11), salt, 0.3)


def wooden_house(ramp, salt, roof="tin", trim="5", shutters=None, open_door=False, worn=0.05, door_ramp=BLUE):
    """The plan: boards on short piles, window, door and roof. Decor goes over it."""
    image = canvas(80, 84)
    kitchen(image, salt + 1)
    boards(image, 20, 42, 56, 36, ramp, salt + 2, worn=worn)
    side_shade(image, 72, 42, 4, 36, DOWN)
    rect(image, 20, 42, 2, 36, trim)
    rect(image, 74, 42, 2, 36, DOWN.get(trim, "b"))
    eaves_shadow(image, 20, 42, 56, DOWN, 5)
    if roof == "tin":
        tin_roof(image, slope(23, 73, 16, 80, 12, 30), salt + 3)
    else:
        thatch_roof(image, slope(25, 71, 15, 80, 10, 32), salt + 3, green=0.03)
    window(image, *WINDOW, trim, "t", shutters=shutters)
    door(image, *DOOR, door_ramp, trim, ajar=open_door)
    steps(image, 50, 78, 20)
    posts(image, (4, 14, 22, 34, 44, 72), 78)
    return image


def family_house():
    """The storm key's family: wreck wood under a patched tin roof wired down against the wind, green
    shutters, a blue tank and an aerial, a plant by the door."""
    image = wooden_house(PINE, 21, shutters=GREEN)
    for x0, x1 in ((34, 31), (62, 65)):
        line(image, x0, 12, x1, 41, "D")
        line(image, x0 + 1, 12, x1 + 1, 41, "w")
        line(image, x1, 42, x1, 46, "n")
        stamp(image, ("EFa", "FFa", "aad"), x1 - 1, 46)
    stamp(image, POT, 45, 72)
    stamp(image, TANK, 41, 5)
    return finish(image, aerials=((62, 2),))


def fisher_house(state=""):
    """The middle house, green: its net and floats on the wall. `state` is the set piece's: "balsa", a raft
    built in the living room that does not fit through the door, and "tumbada", the wall pulled down to get
    it out."""
    image = wooden_house(GREEN, 31, trim="1", shutters=None, open_door=True, door_ramp=PINE, worn=0.09)
    # a net hung from two nails, gathered at its foot, and its floats
    for y in range(48, 66):
        half = 5 if y < 56 else max(1, 5 - (y - 55) // 2)
        for x in range(46 - half, 46 + half + 1):
            if (x + y) % 4 == 0 or (x - y) % 4 == 0:
                dot(image, x, y, "T" if y % 2 else "t")
            elif key_at(image, x, y) in "eYx":
                dot(image, x, y, "q")
    line(image, 41, 48, 51, 48, "1")
    stamp(image, BUOY, 42, 64)
    stamp(image, BUOY, 46, 66)
    if state == "balsa":
        # the raft's nose fills the doorway: two tubes, planks across, a rope round it
        rect(image, 53, 50, 14, 28, "n")
        for cx in (54, 67):
            ellipse(image, cx, 71, 6.5, 6.5, "n")
            ellipse(image, cx, 71, 5.7, 5.7, "D")
            ellipse(image, cx - 1, 70, 4, 4, "d")
            ellipse(image, cx - 1.5, 69, 2.6, 2.2, "a")
            ellipse(image, cx, 71, 2.6, 2.6, "n")
        for i, y in enumerate((58, 61, 64)):
            rect(image, 47, y, 27, 2, "t" if i % 2 == 0 else "6")
            rect(image, 47, y + 2, 27, 1, "B")
        for x in (50, 60, 70):
            line(image, x, 57, x, 67, "1")
        rect(image, 59, 44, 2, 14, "6")
        # and its other end stands before the window
        rect(image, 27, 62, 12, 2, "t")
        rect(image, 27, 64, 12, 1, "B")
        rect(image, 26, 65, 14, 2, "D")
    elif state == "tumbada":
        hole = ((44, 78), (43, 70), (46, 64), (44, 57), (49, 51), (55, 48), (62, 50), (68, 47), (71, 55), (69, 62), (72, 69), (71, 78))
        polygon(image, hole, "n")
        for y in range(70, 78, 3):
            for x in range(44, 72):
                if key_at(image, x, y) == "n":
                    dot(image, x, y, "B")
                    dot(image, x, y + 1, "b")
                    dot(image, x, y + 2, "p")
        rect(image, 52, 56, 9, 7, "7")
        rect(image, 53, 57, 7, 5, "9")
        stamp(image, ("..o..", ".ooo.", "vvvvv"), 54, 59)
        for x, y, w in ((43, 58, 6), (45, 66, 4), (66, 53, 5), (67, 65, 5), (43, 73, 5), (68, 72, 4)):
            rect(image, x, y, w, 2, "Y")
            rect(image, x, y + 2, w, 1, "e")
        for x, y in ((40, 79), (52, 80), (63, 79)):
            rect(image, x, y, 10, 2, "Y")
            line(image, x, y + 2, x + 9, y + 2, "e")
            dot(image, x + 3, y + 1, "p")
    return finish(image, aerials=((30, 2),))


def blue_house():
    """The northern house, blue: fish drying on a line, an orange crate, a string of lamps."""
    image = wooden_house(BLUE, 41, trim="w", shutters=None, open_door=True, door_ramp=PINE, worn=0.12)
    line(image, 23, 47, 51, 47, "n")
    for i, x in enumerate(range(25, 50, 5)):
        stamp(image, ("as.", "sCa", ".sa", "a.s") if i % 2 else (".as", "asC", "as.", "s.a"), x, 48)
    stamp(image, CRATE, 41, 73)
    stamp(image, (".oo.oo", "otooto"), 42, 71)
    stamp(image, TANK, 32, 4)
    return finish(image)


def thatched_house():
    """The southern house, pink under guano: a tyre by the door, a rocking chair, washing in the kitchen."""
    image = wooden_house(PINK, 51, roof="thatch", trim="1", shutters=BLUE, open_door=True, door_ramp=GREEN, worn=0.06)
    stamp(image, TYRE, 69, 70)
    stamp(image, ROCKER, 42, 68)
    return finish(image)


def keepers_house(shut=False):
    """The lighthouse keeper's: limewash, clay tiles, a chimney; `shut`, years after the last keeper."""
    image = canvas(84, 88)
    plaster(image, 6, 44, 72, 38, LIME, 61, cracks=5 if shut else 2)
    side_shade(image, 73, 44, 5, 38, DOWN)
    # a blue skirting, as the old houses have
    rect(image, 6, 74, 72, 8, "8" if not shut else "9")
    line(image, 6, 74, 77, 74, "9" if not shut else "s")
    rect(image, 73, 74, 5, 8, "7")
    eaves_shadow(image, 6, 44, 72, DOWN, 5)
    rect(image, 58, 4, 9, 14, "3")
    rect(image, 58, 4, 9, 2, "t")
    rect(image, 64, 6, 3, 12, "B")
    for y in (9, 13):
        line(image, 58, y, 66, y, "b")
    tile_roof(image, slope(18, 66, 1, 83, 12, 33), 62, moss=0.22 if shut else 0.02)
    frame = "7"
    for x in (15, 58):
        window(image, x, 52, 11, 15, "w", "C", "n", shutters=None if shut else BLUE)
        if shut:
            for y, w in ((54, 15), (58, 13), (63, 15)):
                rect(image, x - 2, y, w, 2, "6")
                rect(image, x - 2, y + 2, w, 1, "B")
                dot(image, x, y, "n")
                dot(image, x + 9, y, "n")
    door(image, 35, 52, 14, 30, PINE if not shut else "pbbB3", "C")
    rect(image, 32, 46, 20, 3, "C")
    line(image, 32, 49, 51, 49, "a")
    if shut:
        for x in range(34, 50):
            dot(image, x, 60 + (x - 34) // 2, "6")
            dot(image, x, 61 + (x - 34) // 2, "B")
            dot(image, x, 68 - (x - 34) // 2, "6")
            dot(image, x, 69 - (x - 34) // 2, "B")
        for y in range(16, 27):
            for x in range(24, 36):
                if ((x - 30) / 6.5) ** 2 + ((y - 21) / 4.5) ** 2 + noise(x // 2, y // 2, 63) * 0.4 < 1:
                    dot(image, x, y, "n" if y > 18 else "p")
        line(image, 25, 22, 35, 20, "b")
        for x in list(range(7, 32)) + list(range(52, 78)):
            tall = 2 + int(noise(x // 2, 64) * 6)
            for d in range(tall):
                dot(image, x, 81 - d, "v" if d < 2 else ("G" if noise(x, d, 65) < 0.4 else "e"))
        for i in range(26):  # a vine up the corner
            x, y = 74 + round(2 * math.sin(i / 3)), 78 - i
            dot(image, x, y, "v")
            if i % 3 == 0:
                stamp(image, ("Ge", "ve"), x - 1, y - 1)
    else:
        stamp(image, ROCKER, 25, 72)
        stamp(image, POT, 51, 75)
        stamp(image, LANTERN, 41, 47)
    steps(image, 32, 82, 20)
    return finish(image)


def lighthouse(dark=False):
    """The tower of 1859: whitewashed stone that tapers, a gallery with its rail, a black lantern. `dark`:
    nobody tends it, panes out, rust runs, a creeper has it by the foot."""
    image = canvas(56, 176)
    mid = 28
    top, foot = 46, 164
    for y in range(top, foot):
        t = (y - top) / (foot - top)
        half = 10.5 + 8.5 * t ** 1.25
        for x in range(round(mid - half), round(mid + half)):
            across = (x + 0.5 - (mid - half)) / (2 * half)
            course, brick = (y - top) // 6, 0
            shift = 5 if course % 2 else 0
            if across < 0.08:
                key = "C"
            elif across < 0.62:
                key = "w"
            elif across < 0.82:
                key = "C"
            else:
                key = "s"
            joint = (y - top) % 6 == 5
            up = (x + shift) % 10 == 0
            if (joint or up) and noise(x // 4, course, 71) < 0.34:
                key = {"w": "C", "C": "s", "s": "a"}[key]
            bare = noise((x + shift) // 10, course, 72)
            if bare < (0.16 if dark else 0.06) and not joint and not up and 0.06 < across:
                key = {"w": "E", "C": "F", "s": "a"}[key]
            dot(image, x, y, key)
    # windows up the stair, each a step round
    for y, x in ((66, 27), (92, 25), (118, 29)):
        rect(image, x - 2, y - 1, 7, 12, "E")
        line(image, x - 2, y - 1, x + 4, y - 1, "F")
        rect(image, x - 1, y, 5, 10, "n")
        dot(image, x - 1, y, "i" if not dark else "n")
        line(image, x - 2, y + 11, x + 4, y + 11, "a")
    # the foot: three courses of stone and the door
    for i, (y, half) in enumerate(((160, 21), (165, 23), (170, 25))):
        rect(image, mid - half, y, 2 * half, 5, "F")
        line(image, mid - half, y, mid + half - 1, y, "E")
        line(image, mid - half, y + 4, mid + half - 1, y + 4, "d")
        rect(image, mid + half - 6, y + 1, 6, 4, "a")
        for x in range(mid - half + 4 + 3 * i, mid + half - 2, 9):
            line(image, x, y + 1, x, y + 3, "a")
    rect(image, 18, 136, 20, 35, "E")
    line(image, 18, 136, 37, 136, "w")
    line(image, 37, 137, 37, 170, "F")
    door(image, 21, 141, 14, 29, PINE if dark else BLUE, "a")
    rect(image, 20, 171, 16, 3, "E")
    # gallery
    rect(image, 14, 42, 28, 5, "D")
    line(image, 14, 42, 41, 42, "a")
    line(image, 14, 46, 41, 46, "q")
    for x in (17, 22, 32, 37):
        stamp(image, ("DD", ".D"), x, 47)
    rect(image, 11, 40, 34, 2, "d")
    line(image, 11, 40, 44, 40, "s")
    # lantern: the glass, its bars, the dome
    rect(image, 19, 18, 18, 22, "q")
    for x, w in ((20, 4), (25, 6), (32, 4)):
        for y in range(20, 38):
            key = "c" if y < 27 else "L"
            if dark:
                key = "i" if noise(x, y // 5, 75) < 0.55 else "n"
            elif x == 25 and 25 <= y <= 32:
                key = "W" if 27 <= y <= 30 else "z"
            for dx in range(w):
                dot(image, x + dx, y, key)
        if not dark:
            line(image, x, 20, x, 24, "w")
    if dark:
        for x, y in ((21, 23), (27, 30), (33, 25)):
            stamp(image, ("z.", ".z"), x, y)
    line(image, 19, 29, 36, 29, "q")
    for y in range(6, 18):
        half = 11 * math.sqrt(max(0.0, 1 - ((18 - y) / 13) ** 2))
        for x in range(round(mid - half), round(mid + half)):
            across = (x + 0.5 - mid + half) / (2 * half)
            dot(image, x, y, "d" if 0.15 < across < 0.35 else ("D" if across < 0.62 else "q"))
    rect(image, 16, 17, 24, 2, "D")
    line(image, 16, 17, 39, 17, "a")
    rect(image, 27, 1, 2, 5, "n")
    rect(image, 26, 4, 4, 3, "D")
    if dark:
        for x, y, tall in ((16, 47, 12), (23, 48, 7), (33, 47, 17), (39, 48, 9)):
            for d in range(tall):
                if noise(x, d, 76) < 0.86:
                    dot(image, x, y + d, "3" if d < tall * 0.6 else "2")
                if d < tall // 2:
                    dot(image, x + 1, y + d, "t")
        for i in range(62):
            for j in range(3 if i < 34 else 2):
                x = 13 + round(3 * math.sin(i / 5 + j)) + j * 3 + i // 9
                y = 168 - i
                if noise(i, j, 77) < 0.86 - i / 110:
                    stamp(image, ("Ge", "ev") if noise(i, j, 78) < 0.4 else ("ev", "vq"), x, y)
    rail = [(x, 31, x, 39) for x in range(10, 47, 4)] + [(10, 31, 46, 31), (10, 35, 46, 35)]
    return finish(image, lines=rail)


def hotel():
    """A hotel begun in 2008 and never finished: three floors of posts and slabs, bars to the sky, block
    walls half up, its sign already hung."""
    image = canvas(128, 144)
    floors = ((38, 20), (72, 8), (106, 8))
    # the dark inside, floor by floor
    for y, left in floors:
        rect(image, left, y, 120 - left, 32, "q" if y < 100 else "n")
        rect(image, left, y, 120 - left, 7, "n")
        for x in range(left, 120):  # a lit strip of the floor behind
            if noise(x // 3, y, 81) < 0.8:
                dot(image, x, y + 30, "D")
            dot(image, x, y + 31, "D")
    # block walls, some only begun
    def blocks(x, y, width, height, ragged=0):
        for row in range(height):
            for col in range(width):
                up = height - row
                if ragged and up > height - int(noise(col // 8, row // 40, x, 82) * ragged):
                    continue
                at, course = row % 6, row // 6
                joint = (col + (4 if course % 2 else 0)) % 9
                key = "D" if at == 5 or joint == 0 else ("F" if at == 0 else ("d" if noise((col + (4 if course % 2 else 0)) // 9, course, 83) < 0.2 else "a"))
                dot(image, x + col, y + row, key)
    blocks(24, 44, 26, 26, 8)
    blocks(84, 50, 32, 20, 14)
    blocks(12, 78, 34, 26)
    blocks(82, 78, 34, 26, 12)
    blocks(12, 112, 24, 26)
    blocks(92, 116, 24, 22, 10)
    # window holes in the walls that stand
    for x, y in ((30, 50), (20, 84), (33, 84)):
        rect(image, x, y, 9, 11, "n")
        line(image, x, y + 11, x + 8, y + 11, "E")
        line(image, x, y, x + 8, y, "q")
    # slabs and posts
    for y, left in floors:
        for x in range(left, 121, 37):
            rect(image, x, y, 6, 33, "a")
            line(image, x, y, x, y + 32, "E")
            line(image, x + 1, y, x + 1, y + 32, "F")
            line(image, x + 5, y, x + 5, y + 32, "D")
        rect(image, left - 4, y - 6, 128 - left, 6, "F")
        line(image, left - 4, y - 6, 123, y - 6, "E")
        line(image, left - 4, y - 1, 123, y - 1, "d")
        for x in range(left - 4, 124):
            if noise(x // 2, y, 84) < 0.12:
                line(image, x, y - 3, x, y - 1, "a")
            if noise(x // 3, y, 85) < 0.1:
                dot(image, x, y - 2, "3")
    rect(image, 4, 138, 120, 4, "a")
    line(image, 4, 138, 123, 138, "E")
    line(image, 4, 141, 123, 141, "D")
    # bars to the sky and a stub of the fourth floor
    bars = []
    for x in (17, 20, 23, 90, 94, 98, 116, 119, 122):
        tall = 7 + int(noise(x, 86) * 11)
        bars.append((x, 31 - tall, x, 31))
        if noise(x, 87) < 0.5:
            bars.append((x, 31 - tall, x + 2, 29 - tall))
    rect(image, 57, 22, 6, 10, "a")
    line(image, 57, 22, 57, 31, "E")
    line(image, 62, 22, 62, 31, "D")
    # the stair, the sand that came in, a line of washing left by whoever passed
    for i in range(7):
        rect(image, 50 + i * 4, 134 - i * 4, 5, 3, "F")
        line(image, 50 + i * 4, 134 - i * 4, 54 + i * 4, 134 - i * 4, "E")
        rect(image, 50 + i * 4, 137 - i * 4, 30 - i * 4, 1, "d")
    for x in range(38, 90):
        tall = int(3.5 * math.sin((x - 38) / 52 * math.pi) + noise(x // 2, 88) * 1.6)
        for d in range(tall):
            dot(image, x, 137 - d, "S" if d == tall - 1 else "Z")
    wire(image, 52, 80, 80, 79, "C", 3)
    for x, key in ((56, "r"), (63, "w"), (71, "U")):
        rect(image, x, 83, 5, 6, key)
        dot(image, x + 2, 88, DOWN.get(key, "i"))
    # the sign: HOTEL, its O fallen askew
    rect(image, 28, 4, 58, 17, "W")
    rect(image, 28, 4, 58, 1, "w")
    rect(image, 28, 19, 58, 2, "t")
    for x in (34, 78):
        rect(image, x, 21, 2, 11, "p")
    glyphs = {"H": ("rr.rr",) * 4 + ("rrrrr",) + ("rr.rr",) * 4, "T": ("rrrrrr",) * 2 + ("..rr..",) * 7, "E": ("rrrrr", "rrrrr", "rr...", "rrrr.", "rrrr.", "rr...", "rr...", "rrrrr", "rrrrr"),
              "L": ("rr...",) * 7 + ("rrrrr",) * 2, "O": (".mmmm.", "mmmmmm", "mm..mm", "mm..mm", "mm..mm", "mm..mm", "mm..mm", "mmmmmm", ".mmmm.")}
    at = 34
    for letter in "HOTEL":
        rows = glyphs[letter]
        stamp(image, rows, at, 8 + (2 if letter == "O" else 0))
        at += len(rows[0]) + 4
    return finish(image, lines=bars)


def watch_post():
    """The coast cay's post: a bunker the sea has bitten, with a tin roof somebody put on four rusty posts."""
    image = canvas(96, 80)
    for y in range(28, 78):
        for x in range(9, 87):
            top = 36 + int(noise(x // 5, 91) * 7) - (6 if 48 < x < 66 else 0)
            if y < top:
                dot(image, x, y, "n" if y < 33 else "p")
                continue
            t = (y - top)
            key = "a"
            if t < 2:
                key = "E"
            elif x < 12:
                key = "F"
            elif x > 80:
                key = "d"
            elif (y - 30) % 11 == 0:
                key = "d"
            elif noise(x // 4, y // 3, 92) < 0.09:
                key = "F"
            elif noise(x // 3, y // 2, 93) < 0.06:
                key = "d"
            dot(image, x, y, key)
    rect(image, 24, 46, 26, 9, "F")
    rect(image, 25, 47, 24, 7, "n")
    line(image, 25, 47, 48, 47, "q")
    line(image, 24, 55, 49, 55, "E")
    door(image, 62, 49, 15, 29, "nqDda", "d", ajar=True)
    # a slogan nobody repaints
    for i, word in enumerate(("rrr.r...rrr.rrr.rrr.rrr.r", "r.r.r...r...r.r..r..r.r.r", "rrr.r...rr..rr...r..rrr.r", "r.r.r...r...r.r..r..r.r..", "r.r.rrr.rrr.r.r..r..r.r.r")):
        for d, key in enumerate(word):
            if key == "r" and noise(d // 2, i, 94) < 0.88:
                dot(image, 26 + d, 60 + i, "r" if noise(d, i, 95) < 0.7 else "R")
    for i in range(24):  # a crack
        dot(image, 14 + i // 3 + (i % 5 == 0), 52 + i, "D")
    for x in range(10, 60):
        tall = int(noise(x // 3, 96) * 4)
        for d in range(tall):
            dot(image, x, 77 - d, "S" if d == tall - 1 else "Z")
    eaves_shadow(image, 9, 28, 78, DOWN, 4)
    for x in (3, 89):
        rect(image, x, 24, 4, 54, "b")
        line(image, x, 24, x, 77, "3")
        for y in range(28, 76, 7):
            dot(image, x + 1, y, "o")
    tin_roof(image, slope(6, 90, 0, 96, 6, 22), 97, 0.42)
    return finish(image)


def lean_to():
    """The sandbar's shelter: two forked posts, a ridge, palm leaves; a mat, a lamp and a gourd inside."""
    image = canvas(80, 72)
    rect(image, 9, 28, 62, 42, "p")
    for x in range(9, 71):
        for y in range(28, 70):
            if x % 5 == 0 and noise(x, 101) < 0.9:
                dot(image, x, y, "n")
            elif y < 38 - int(noise(x // 3, 102) * 4):
                dot(image, x, y, "n")
            elif x % 5 == 2 and noise(x, y // 7, 103) < 0.5:
                dot(image, x, y, "b")
    rect(image, 9, 64, 62, 6, "b")
    line(image, 9, 64, 70, 64, "B")
    # a hammock slung from the west post to a pole, off the middle: slung across it grins like a mouth
    rect(image, 50, 30, 3, 34, "B")
    line(image, 50, 30, 50, 63, "6")
    for i in range(39):
        s = i / 38
        y = 42 + round(4 * 9 * s * (1 - s)) + round(5 * (1 - s))
        thick = 1 + round(5 * math.sin(s * math.pi))
        for d in range(thick):
            dot(image, 11 + i, y + d, ("w", "9", "C", "8", "9", "u")[d] if thick > 2 else "1")
    # the west side's end: a lamp on its hook over a shelf with a gourd and a tin
    line(image, 61, 28, 61, 32, "n")
    stamp(image, LANTERN, 60, 33)
    line(image, 54, 53, 69, 53, "6")
    line(image, 54, 54, 69, 54, "b")
    stamp(image, (".b..", ".6..", "6tB.", "tBBb", ".Bb."), 56, 48)
    stamp(image, ("9a9", "RrR", "RrR"), 63, 50)
    stamp(image, ("..t..", ".666.", "66B66", "6BBB6", ".BbB."), 13, 65)
    for x in (6, 70):
        rect(image, x, 24, 5, 46, "B")
        line(image, x, 24, x, 69, "6")
        line(image, x + 1, 24, x + 1, 69, "t" if x < 40 else "6")
        line(image, x + 4, 24, x + 4, 69, "b")
        for y in range(30, 68, 8):
            line(image, x, y, x + 4, y, "b")
        stamp(image, ("11111", "SSSSS"), x, 27)
    thatch_roof(image, slope(9, 71, 1, 79, 3, 27), 104, green=0.1)
    for x, y in ((14, 2), (31, 1), (50, 2), (63, 1)):
        stamp(image, ("G..e..", ".Ge.Gv", "..ev.."), x, y)
    return finish(image, "p")


def rental_shack():
    """The board-rental shack: half its guano down, boards in a rack, prices on a slate."""
    image = canvas(72, 72)
    boards(image, 8, 32, 56, 36, "pbB63", 111, worn=0.0)
    side_shade(image, 60, 32, 4, 36, DOWN)
    rect(image, 14, 42, 26, 14, "n")
    rect(image, 14, 50, 26, 6, "p")
    line(image, 12, 56, 41, 56, "t")
    line(image, 12, 57, 41, 57, "6")
    line(image, 12, 58, 41, 58, "b")
    stamp(image, ("C.o.c", "C.o.c", "s.B.9"), 20, 53)
    eaves_shadow(image, 8, 32, 56, DOWN, 5)
    # the slate
    rect(image, 45, 40, 15, 14, "B")
    rect(image, 46, 41, 13, 12, "q")
    stamp(image, ("CC.CCC.CC", ".........", "sss.ss.s.", ".........", "yy.sss.ss", ".........", "ss.ss.sss"), 48, 43)
    for x in (12, 60):
        posts(image, (x,), 68)
    # the thatch, whole on the west side and slipped on the east
    thatch_roof(image, slope(12, 40, 2, 44, 6, 28), 112, green=0.06)
    thatch_roof(image, slope(40, 56, 44, 69, 14, 24), 113, green=0.12)
    line(image, 40, 6, 55, 9, "6")
    line(image, 40, 7, 55, 10, "B")
    # boards for rent, leaning
    for x, body, stripe in ((2, "w", "R"), (62, "y", "o"), (67, "c", "w")):
        for i in range(44):
            half = min(2, i // 3, (43 - i) // 2)
            for d in range(-half, half + 1):
                dot(image, x + 2 + d, 26 + i, stripe if d == 0 else (body if d < 2 else DOWN.get(body, body)))
    return finish(image)


def tarp_camp():
    """A camp under a blue tarp: two poles, a cord, a bed of seedlings somebody still waters."""
    image = canvas(64, 52)
    rect(image, 8, 20, 48, 30, "p")
    rect(image, 8, 20, 48, 7, "n")
    rect(image, 8, 42, 48, 8, "b")
    line(image, 8, 42, 55, 42, "B")
    for x in range(11, 54, 6):
        stamp(image, ("g.G", ".G.", "eve"), x, 41)
    for x in range(14, 54, 6):
        stamp(image, ("G.g", ".G.", "eve"), x, 45)
    line(image, 10, 36, 53, 36, "6")
    line(image, 10, 37, 53, 37, "b")
    stamp(image, ("rrrr", "wwww", "CCCC", "ssss"), 41, 32)
    stamp(image, (".ss..", "sCas.", "saadd", ".aad."), 14, 32)
    stamp(image, JARS, 25, 33)
    for x in (5, 55):
        rect(image, x, 14, 4, 36, "6")
        line(image, x, 14, x, 49, "t")
        line(image, x + 3, 14, x + 3, 49, "B")
    for y in range(5, 22):
        t = (y - 5) / 16
        left, right = round(9 - 8 * t), round(55 + 8 * t)
        for x in range(left, right):
            sag = round(1.5 * math.sin((x - left) / (right - left) * 3 * math.pi))
            row = y - 5 + sag
            key = "l" if row < 5 else ("U" if row < 12 else "i")
            if (x - left) % 16 == 0:
                key = "U" if key == "l" else "i"
            elif (x - left) % 16 == 1 and row < 12:
                key = "c" if row < 5 else "l"
            if x > right - 5 and key == "l":
                key = "U"
            dot(image, x, y, key)
    rect(image, 30, 9, 8, 5, "C")
    rect(image, 30, 13, 8, 1, "s")
    for x in (4, 58):
        stamp(image, ("w", "1", "w"), x, 20)
    return finish(image)


def hideout():
    """The hideout in the mangrove: a blue tarp tied low between roots, a hammock's edge, a tin and a jug."""
    image = canvas(56, 36)
    for x0, x1 in ((3, 8), (9, 4), (47, 52), (53, 48)):
        for i in range(26):
            s = i / 25
            x = round(x0 + (x1 - x0) * s + 2 * math.sin(s * 3))
            rect(image, x, 9 + i, 2, 1, "3" if i % 6 else "B")
            dot(image, x + 2, 9 + i, "b")
    rect(image, 10, 16, 37, 18, "p")
    rect(image, 10, 16, 37, 6, "n")
    rect(image, 10, 29, 37, 5, "V")
    for i in range(30):
        s = i / 29
        y = 23 + round(4 * 4 * s * (1 - s))
        for d, key in enumerate("tT6B"[: 2 + round(2 * math.sin(s * math.pi))]):
            dot(image, 14 + i, y + d, key)
    stamp(image, ("CCC", "rRr", "rRr", "aaa"), 17, 30)
    stamp(image, (".r..", "CCC.", "CCCC", "CsCs", "ssss"), 36, 29)
    for y in range(5, 19):
        t = (y - 5) / 13
        left, right = round(10 - 7 * t), round(46 + 7 * t)
        for x in range(left, right):
            row = y - 5 + round(1.4 * math.sin((x - left) / (right - left) * math.pi))
            key = "l" if row < 4 else ("U" if row < 10 else "i")
            if noise(x // 5, y // 3, 121) < 0.1:
                key = "v" if y % 2 else "e"
            dot(image, x, y, key)
    for x, y in ((3, 4), (12, 2), (40, 3), (47, 5)):
        stamp(image, (".gG..", "GgGGe", "GGGev", ".eev."), x, y)
    return finish(image)


def porch_planks():
    """Three tiles by three of boards before a wooden house, their near edge lit: the shade under its eaves.
    Terrain, so it has no outline."""
    image = canvas(48, 48)
    for y in range(48):
        for x in range(48):
            board, at = x // 6, x % 6
            key = "b" if at == 5 else ("6" if at == 0 else "B")
            if key == "B" and noise(board, y // 4, 131) < 0.16:
                key = "b"
            cut = 9 + int(noise(board, 132) * 30)
            if y == cut:
                key = "p"
            elif y in (cut - 2, cut + 2) and at in (1, 3):
                key = "p"
            if y >= 46:
                key = "p" if y == 47 or at == 5 else "b"
            dot(image, x, y, key)
    return image


def porch_tiles():
    """The keeper's porch: hydraulic tiles, cream and blue, worn where people walk."""
    image = canvas(48, 48)
    for y in range(48):
        for x in range(48):
            tx, ty, ax, ay = x // 8, y // 8, x % 8, y % 8
            key = "4" if (tx + ty) % 2 else "8"
            if key == "4" and abs(ax - 3.5) + abs(ay - 3.5) < 2:
                key = "3"
            elif key == "8" and abs(ax - 3.5) + abs(ay - 3.5) < 2:
                key = "9"
            if ax == 7 or ay == 7:
                key = "5" if key in "43" else "7"
            if noise(tx, ty, 133) < 0.16:
                key = {"4": "5", "3": "5", "8": "7", "9": "7"}.get(key, key)
            if y >= 46:
                key = "a" if y == 47 else "F"
            dot(image, x, y, key)
    return image


def porch_slab():
    """The hotel's ground floor, poured and never tiled: cracks, sand and weeds."""
    image = canvas(48, 48, "F")
    for y in range(48):
        for x in range(48):
            if x % 24 == 23 or y % 24 == 23:
                dot(image, x, y, "a")
            elif noise(x // 3, y // 2, 134) < 0.07:
                dot(image, x, y, "E" if noise(x, y, 135) < 0.5 else "a")
            if y >= 46:
                dot(image, x, y, "d" if y == 47 else "a")
    for x0, y0, x1, y1 in ((4, 3, 15, 12), (15, 12, 13, 21), (30, 47, 36, 33), (36, 33, 46, 28), (26, 6, 33, 15)):
        line(image, x0, y0, x1, y1, "d")
    for x, y in ((14, 13), (35, 34), (2, 44), (44, 3)):
        stamp(image, ("G.e", ".v."), x, y)
    for x in range(48):
        for d in range(int(noise(x // 4, 136) * 4)):
            dot(image, x, 45 - d, "S")
    return image


def ship_bridge():
    """The freighter's deckhouse: two decks of streaked white steel, a bridge with its glass half gone, the
    funnel with its red band, a mast, a rail somebody dries clothes on."""
    image = canvas(112, 104)

    def steel(x, y, width, height, salt):
        for col in range(x, x + width):
            run = noise(col, salt) < 0.13
            long = 4 + int(noise(col, salt + 1) * (height - 6))
            for row in range(y, y + height):
                key = "E" if col < x + 3 else "s" if col < x + width - 5 else "a"
                if key == "s" and soft_noise(col * 2, row, 12, salt + 2) > 0.56:
                    key = "C"
                if (col - x) % 22 == 21:
                    key = "a"
                if run and row - y < long:
                    key = "o" if row - y < 2 else "3" if row - y < long * 0.6 else "6"
                rot = y + height - row
                if rot < 2 + noise(col // 4, salt + 3) * 5 + noise(col, salt + 4) * 2:
                    key = "b" if rot < 3 else "B" if noise(col, row, salt) < 0.75 else "o"
                dot(image, col, row, key)

    # the funnel, behind, leaning with the ship
    for y in range(4, 34):
        lean = (34 - y) // 9
        x = 62 + lean
        for d in range(22):
            key = "D" if y < 9 else "r" if y < 18 else "a"
            if d < 3:
                key = {"D": "d", "r": "R", "a": "E"}[key]
            elif d > 17:
                key = {"D": "q", "r": "p", "a": "D"}[key]
            elif noise(d, 141) < 0.2 and y > 8 + noise(d, 142) * 10:
                key = "B" if key == "r" else "3"
            dot(image, x + d, y, key)
    rect(image, 65, 3, 22, 2, "q")
    rect(image, 67, 3, 18, 1, "n")
    # the lower deck
    steel(6, 60, 100, 42, 143)
    for x in (14, 29, 90):
        ball(image, x + 4, 76, 5, 5, "Dadd")
        rect(image, x + 1, 73, 7, 7, "n")
        line(image, x + 2, 73, x + 4, 73, "i")
        for dx, dy in ((1, 73), (7, 73), (1, 79), (7, 79)):
            dot(image, x + dx, dy, "D")
        dot(image, x + 2, 75, "9")
        dot(image, x + 3, 74, "9")
    rect(image, 46, 69, 20, 33, "d")
    rect(image, 48, 71, 16, 31, "n")
    rect(image, 48, 96, 16, 6, "p")
    rect(image, 48, 71, 5, 31, "9")
    line(image, 48, 71, 48, 101, "M")
    line(image, 52, 71, 52, 101, "7")
    dot(image, 51, 86, "C")
    line(image, 46, 68, 65, 68, "a")
    # the walk round the bridge, its rail and what hangs on it
    rect(image, 0, 56, 112, 4, "a")
    line(image, 0, 56, 111, 56, "E")
    line(image, 0, 59, 111, 59, "D")
    eaves_shadow(image, 6, 60, 100, DOWN, 3)
    # the bridge
    steel(18, 28, 72, 28, 151)
    rect(image, 20, 33, 68, 13, "a")
    for i, x in enumerate(range(21, 87, 11)):
        rect(image, x, 34, 10, 11, "n")
        if i in (1, 4):  # the glass that is left
            rect(image, x, 34, 10, 11, "8")
            for d in range(8):
                dot(image, x + 1 + d, 42 - d, "z")
                dot(image, x + 2 + d, 42 - d, "9")
        elif i == 2:  # a shard
            for d in range(5):
                line(image, x, 44 - d, x + 4 - d, 44 - d, "9")
        elif i == 5:  # boards
            for row in (35, 39, 43):
                line(image, x - 1, row, x + 10, row - 1, "6")
                line(image, x - 1, row + 1, x + 10, row, "B")
    rect(image, 13, 24, 82, 4, "s")
    line(image, 13, 24, 94, 24, "C")
    line(image, 13, 27, 94, 27, "D")
    eaves_shadow(image, 18, 28, 72, DOWN, 2)
    # a ring nobody will need, a shirt and a sheet on the rail
    ball(image, 78, 77, 6, 6, "Rwww")
    rect(image, 76, 75, 5, 5, "a")
    for dx, dy in ((-5, 0), (5, 0), (0, -5), (0, 5)):
        rect(image, 77 + dx, 76 + dy, 3, 3, "R")
    stamp(image, ("yyyyyy", ".yyyy.", ".oyyy.", ".yyyy.", ".oyyo."), 96, 49)
    stamp(image, ("wwwwwwwww", "wCwwCwwCw", "wCwwCwwCw", "CCwwCwwCs", "sCCwCCCCs"), 3, 49)
    rails = [(x, 48, x, 55) for x in (1, 6, 12)] + [(x, 48, x, 55) for x in (95, 102, 110)]
    rails += [(1, 48, 16, 48), (91, 48, 110, 48)]
    # the mast, its yard and its wires
    rails += [(34, 1, 34, 23), (35, 6, 35, 23), (27, 7, 42, 7), (30, 12, 39, 12), (27, 8, 20, 23), (42, 8, 49, 23)]
    finish(image, "n", lines=rails)
    wire(image, 42, 7, 66, 6, "n", bow=2)
    stamp(image, ("www", "nnn"), 33, 0)
    return image


FLOORS = ("portal_tablas", "portal_losas", "portal_cemento")
BUILDINGS = {
    "casa_familia": family_house, "casa_pescador": fisher_house, "casa_pescador_balsa": lambda: fisher_house("balsa"),
    "casa_pescador_tumbada": lambda: fisher_house("tumbada"), "casa_pescador_azul": blue_house, "casa_pescador_guano": thatched_house,
    "casa_farero": keepers_house, "casa_farero_cerrada": lambda: keepers_house(True), "faro": lighthouse,
    "faro_apagado": lambda: lighthouse(True), "hotel_shell": hotel, "garita": watch_post, "lean_to": lean_to,
    "portal_tablas": porch_planks, "portal_losas": porch_tiles, "portal_cemento": porch_slab, "caseta_alquiler": rental_shack, "rancho": tarp_camp, "escondite": hideout,
    "casco_caseta": ship_bridge,
}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("names", nargs="*", default=[])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    for name in args.names or BUILDINGS:
        folder = FLOOR_OUT if name in FLOORS and args.out == str(OUT) else pathlib.Path(args.out)
        png.write_png(folder / (name + ".png"), BUILDINGS[name]())
        print(f"houses.py: {name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
