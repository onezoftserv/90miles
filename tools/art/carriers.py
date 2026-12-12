"""Draw the escape routes' carriers and the raft's locker and stove (art-carriers).

Every sheet is drawn here in code, in the master palette, by hand-placed shapes and pixel grids:
no pack is read. It writes, under --out (game/assets/art by default):

- creatures/dolphin.png: a dolphin's back breaking the water, side-on, facing east: six 24x16
  frames (ripple, rise, arc, arc with a blow, sink with the fluke, splash). The sighting shows a
  pod of three out of step; the crossing swims the same frames beside the riders.
- creatures/fishing_boat.png: the fishing boat at its lamp's hour, side-on, facing east: four
  64x32 frames (a 1 px bob, the lamp bright and dim).
- creatures/turtle.png: Vieja from above, head north, 64x32: four frames caught in the ghost net
  (flippers pulling) and four frames swimming free.
- structures/turtle_deck.png: Vieja as the crossing's deck, 64x32: whole, worn and breaking, four
  swimming frames each (row by row), rimmed in the dark tones as a vessel is.
- structures/boat_deck.png: the fishing boat from above, bow north, 64x72: whole, worn and
  breaking. Its open middle deck lies under the crossing's deck rect.
- structures/raft_locker.png: el cajon, 16x16: empty, some, full.
- structures/raft_stove.png: el fogon de lata, 16x16: out, and three lit flicker frames.

Actors (creatures/) are rimmed in black, structures in the outline set's dark tones (art-prop-polish
D1). Run again it writes the same bytes.

Usage: python -I tools/art/carriers.py [--out game/assets/art]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402
import rim  # noqa: E402

# The keys every grid and shape uses, all master palette colours.
KEYS = {
    "K": "#000000", "V": "#222034", "L": "#45283c", "O": "#323c39",
    "o": "#663931", "r": "#8f563b", "n": "#df7126", "t": "#d9a066", "p": "#eec39a",
    "y": "#fbf236", "g": "#99e550", "G": "#6abe30", "e": "#37946e", "d": "#4b692f",
    "v": "#524b24", "A": "#595652", "B": "#3f3f74", "b": "#306082", "Q": "#5b6ee1",
    "P": "#639bff", "c": "#5fcde4", "S": "#cbdbfc", "W": "#ffffff", "H": "#9badb7",
    "T": "#847e87", "D": "#696a6a", "R": "#ac3232", "m": "#d95763", "f": "#8f974a",
    "s": "#8a6f30",
}
BLACK = (0, 0, 0)


class Canvas:
    """A grid of keys ('.' is clear), drawn on with shapes and pasted grids."""

    def __init__(self, width, height):
        self.width = width
        self.height = height
        self.cells = [["."] * width for _ in range(height)]

    def get(self, x, y):
        if 0 <= x < self.width and 0 <= y < self.height:
            return self.cells[y][x]
        return "."

    def put(self, x, y, key):
        if 0 <= x < self.width and 0 <= y < self.height:
            self.cells[y][x] = key

    def rect(self, x, y, w, h, key):
        for yy in range(y, y + h):
            for xx in range(x, x + w):
                self.put(xx, yy, key)

    def grid(self, rows, x=0, y=0):
        """Pastes a grid of keys; '.' leaves what is under it."""
        for dy, row in enumerate(rows):
            for dx, key in enumerate(row):
                if key != ".":
                    self.put(x + dx, y + dy, key)

    def copy(self):
        out = Canvas(self.width, self.height)
        out.cells = [row[:] for row in self.cells]
        return out

    def shifted(self, dx, dy):
        out = Canvas(self.width, self.height)
        for y in range(self.height):
            for x in range(self.width):
                out.put(x + dx, y + dy, self.cells[y][x])
        return out

    def opaque(self, x, y):
        return self.get(x, y) != "."

    def image(self):
        out = png.blank(self.width, self.height)
        for y in range(self.height):
            for x in range(self.width):
                key = self.cells[y][x]
                if key != ".":
                    out.set(x, y, png.parse_colour(KEYS[key]) + (255,))
        return out


def inside_polygon(points, px, py):
    """Whether (px, py) is inside the polygon (even-odd rule)."""
    found = False
    j = len(points) - 1
    for i in range(len(points)):
        xi, yi = points[i]
        xj, yj = points[j]
        if (yi > py) != (yj > py) and px < (xj - xi) * (py - yi) / (yj - yi) + xi:
            found = not found
        j = i
    return found


def polygon_cells(points, width, height):
    return [(x, y) for y in range(height) for x in range(width) if inside_polygon(points, x + 0.5, y + 0.5)]


def ellipse_cells(cx, cy, rx, ry, width, height):
    return [(x, y) for y in range(height) for x in range(width)
            if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1.0]


def mirror(points, axis):
    return [(2 * axis - x, y) for x, y in points]


def lerp_points(a, b, t):
    return [(ax + (bx - ax) * t, ay + (by - ay) * t) for (ax, ay), (bx, by) in zip(a, b)]


def sheet(frames, columns=None):
    """Frames (Canvases of one size) laid in rows of `columns` into one Image."""
    columns = columns or len(frames)
    w, h = frames[0].width, frames[0].height
    rows = (len(frames) + columns - 1) // columns
    out = png.blank(w * columns, h * rows)
    for index, frame in enumerate(frames):
        out.paste(frame.image(), (index % columns) * w, (index // columns) * h)
    return out, (w, h)


def rimmed(frames, actor, columns=None):
    image, cell = sheet(frames, columns)
    outline = palette.outline_set()
    if actor:
        return rim.rim(image, outline, cell=cell, outline=BLACK)
    dark = [c for c in outline if tuple(c) != BLACK]
    return rim.rim(image, dark, cell=cell)


# --- the dolphin ---------------------------------------------------------------------------

# Side-on, facing east, the water line at row 12 (rows under it are the sea's). P highlight, Q the
# blue-grey body, B its shade, S the pale belly and beak, W foam. Each grid is 24 wide.
DOLPHIN_FRAMES = [
    [  # 0: a ripple where it will come up
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "..............KKK.......",
        "....KKKK....KKSWSKK.....",
        "...KSWWSKKKKSWWWWWSKK...",
        "....KKKK....KKKKKKK.....",
    ],
    [  # 1: the head and the front of the back rise
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "...............KKKK.....",
        ".............KKPPPPKK...",
        "............KPPQQQQPPK..",
        "...........KPQQQQQQKQK..",
        "........KKKPQQQQQQQSSSKK",
        "......KKSWWKKKKKKKKKKKKW",
        ".......KKKKK....KSWWK...",
    ],
    [  # 2: the arc, the fin up
        "........................",
        "........................",
        "........................",
        "........................",
        "...........KK...........",
        "..........KPBK..........",
        ".........KPQBK..........",
        "......KKKPQQBKKKK.......",
        "....KKPPPPPPPPPPPKKK....",
        "...KPPQQQQQQQQQQQPPPKK..",
        "..KQQQQQQQQQQQQQQQQQKQK.",
        ".KQBBBBQQQQQQQQQQQSSSSKK",
        "KWKKKKKKKKKKKKKKKKKKKKWK",
        ".KWWK....KSWK.....KWWK..",
    ],
    [  # 3: the arc with a blow from the blowhole
        "...................KK...",
        "..................KWWK..",
        ".................KWSWK..",
        "..................KSK...",
        "...........KK.....KWK...",
        "..........KPBK.....K....",
        ".........KPQBK..........",
        "......KKKPQQBKKKK.......",
        "....KKPPPPPPPPPPPKKK....",
        "...KPPQQQQQQQQQQQPPPKK..",
        "..KQQQQQQQQQQQQQQQQQKQK.",
        ".KQBBBBQQQQQQQQQQQSSSSKK",
        "KWKKKKKKKKKKKKKKKKKKKKWK",
        ".KWWK....KSWK.....KWWK..",
    ],
    [  # 4: it sinks, the fluke last
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "...KK...................",
        "..KPBK..................",
        "..KQBKK......KK.........",
        "...KQQBK....KPBK........",
        "....KQQBKKKKPQBKKK......",
        ".....KQQQQQPPPPPQQKK....",
        "...KWKKKKKKKKKKKKKKWWK..",
        "....KWWK...KSWWK..KKK...",
    ],
    [  # 5: the splash it leaves
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        ".....K...K..............",
        "....KWK.KWK..K..........",
        "...KWSWKWSWKKWK.........",
        "..KSWWWWWWWWWWSK........",
        ".KSWWSSWWSSWWWWSK.......",
        "..KKKKKKKKKKKKKK........",
    ],
]


def dolphin_frames():
    frames = []
    for rows in DOLPHIN_FRAMES:
        canvas = Canvas(24, 16)
        canvas.grid(rows)
        frames.append(canvas)
    return frames


# --- Vieja, the turtle ---------------------------------------------------------------------

TURTLE_W, TURTLE_H = 64, 32
AXIS = 32.0
# Left side shapes; the right side mirrors them on AXIS. Two flipper poses, A reaching forward and
# out, B swept back along the shell; frames step between them.
FRONT_A = [(24.5, 9.0), (19.0, 5.0), (12.0, 2.5), (5.0, 2.0), (2.0, 3.5), (4.0, 5.5), (11.0, 7.5), (18.0, 11.0), (22.0, 14.5), (25.5, 14.0)]
FRONT_B = [(24.5, 10.0), (19.0, 10.5), (12.0, 13.0), (6.0, 17.0), (3.5, 20.0), (7.0, 20.5), (13.0, 18.5), (19.0, 16.0), (23.0, 15.5), (25.5, 14.0)]
BACK_A = [(23.0, 24.0), (18.5, 27.0), (15.5, 30.5), (19.0, 31.5), (22.5, 29.0), (25.0, 27.0)]
BACK_B = [(23.0, 24.0), (19.0, 25.0), (15.0, 26.5), (15.5, 29.0), (20.0, 28.5), (25.0, 27.0)]
SHELL = (AXIS, 17.5, 15.5, 11.5)
HEAD = (AXIS, 5.0, 4.5, 5.0)


def turtle_body(t, wear=0):
    """Vieja at flipper pose t (0 = A, 1 = B), unrimmed. wear 1 scuffs the shell, 2 cracks it
    and shuts her eyes half (a tired turtle at the end of her strength)."""
    canvas = Canvas(TURTLE_W, TURTLE_H)
    w, h = TURTLE_W, TURTLE_H
    front = lerp_points(FRONT_A, FRONT_B, t)
    back = lerp_points(BACK_A, BACK_B, 1.0 - t)
    limbs = []
    for side in (front, back):
        limbs.append(polygon_cells(side, w, h))
        limbs.append(polygon_cells(mirror(side, AXIS), w, h))
    # Flippers and the tail: olive skin, a pale leading edge, darker scales.
    for cells in limbs:
        top = {}
        for x, y in cells:
            top.setdefault(x, y)
            top[x] = min(top[x], y)
        for x, y in cells:
            key = "f"
            if y == top[x]:
                key = "p" if (x + y) % 5 else "f"
            elif (x * 3 + y * 2) % 7 == 0:
                key = "d"
            canvas.put(x, y, key)
    for x, y in ellipse_cells(AXIS, 30.0, 2.0, 2.0, w, h):
        canvas.put(x, y, "d")
    # The head: olive with a pale jaw, dark scales, eyes.
    hx, hy, hrx, hry = HEAD
    for x, y in ellipse_cells(hx, hy, hrx, hry, w, h):
        dx = x + 0.5 - hx
        key = "f"
        if y <= 1:
            key = "p" if abs(dx) < 2 else "f"
        elif (x + y * 2) % 5 == 0 and y < 7:
            key = "d"
        canvas.put(x, y, key)
    eye = "d" if wear >= 2 else "K"
    canvas.put(29, 4, eye)
    canvas.put(34, 4, eye)
    if wear < 2:
        canvas.put(29, 3, "p")
        canvas.put(34, 3, "p")
    # The shell: a brown loggerhead's, lit from the upper left, a dark marginal band, five
    # vertebral scutes down the middle and four costal scutes a side.
    sx, sy, srx, sry = SHELL
    for x, y in ellipse_cells(sx, sy, srx, sry, w, h):
        u = (x + 0.5 - sx) / srx
        v = (y + 0.5 - sy) / sry
        d = math.sqrt(u * u + v * v)
        light = -0.6 * u - 0.8 * v
        key = "r"
        if d > 0.86:
            key = "o"
            if d < 0.95 and ((y if abs(u) > 0.6 else x) % 3 == 0):
                key = "r"
        else:
            ax = abs(x + 0.5 - sx)
            if 4.0 <= ax < 5.0:
                key = "o"
            elif ax < 4.0 and int(y - 7) % 5 == 4:
                key = "o"
            elif ax >= 5.0 and (int(y - 7) % 6 == 5 or (ax > 9.5 and ax < 10.5 and 9 < y < 25)):
                key = "o"
            elif light > 0.35:
                key = "t"
            elif light < -0.45:
                key = "o" if d > 0.7 else "r"
            if key == "r" and light > 0.15 and (x + y) % 4 == 0:
                key = "t"
        canvas.put(x, y, key)
    if wear >= 1:
        for x, y in [(22, 12), (23, 13), (39, 21), (40, 21), (27, 24), (36, 10)]:
            canvas.put(x, y, "s")
    if wear >= 2:
        for x, y in [(34, 9), (35, 10), (35, 11), (36, 12), (36, 13), (37, 14), (24, 18), (25, 19), (26, 19), (27, 20)]:
            canvas.put(x, y, "V")
        for x, y in [(20, 15), (21, 16), (43, 22), (42, 23), (30, 26)]:
            canvas.put(x, y, "W")
    return canvas


def netted(canvas, phase):
    """The ghost net over her: a diamond mesh of pale line on her and a fringe round her, its knots
    showing, a float or two."""
    out = canvas.copy()
    for y in range(out.height):
        for x in range(out.width):
            near = any(canvas.opaque(x + dx, y + dy) for dx in (-1, 0, 1) for dy in (-1, 0, 1))
            if not near:
                continue
            a = (x + y + phase) % 7
            b = (x - y + 63) % 7
            if a == 0 or b == 0:
                out.put(x, y, "W" if a == 0 and b == 0 else "S")
    for x, y in [(8, 7 + phase), (55, 6 + phase), (44, 29)]:
        out.rect(x, y, 2, 2, "n")
    return out


def turtle_frames():
    steps = [0.0, 0.33, 0.67, 1.0, 0.67, 0.33]
    swim = [turtle_body(t) for t in (0.0, 0.5, 1.0, 0.5)]
    caught = [netted(turtle_body(t), i % 2) for i, t in enumerate((0.15, 0.3, 0.15, 0.0))]
    del steps
    return caught + swim


def turtle_deck_frames():
    frames = []
    for wear in (0, 1, 2):
        for t in (0.0, 0.5, 1.0, 0.5):
            frames.append(turtle_body(t, wear))
    return frames


# --- the fishing boat, side-on -------------------------------------------------------------

def boat_side(bob, lamp_bright):
    """The boat facing east: a white wooden hull with a blue band and a red bottom, a small
    wheelhouse aft, a short mast with the lamp forward, a net heaped on deck. The water line is row
    27; bob 1 drops hull and house 1 px."""
    c = Canvas(64, 32)
    o = bob
    hull = [(4.0, 17.0 + o), (54.0, 17.0 + o), (60.0, 13.0 + o), (62.0, 13.0 + o), (57.0, 25.0 + o), (52.0, 28.0), (10.0, 28.0), (5.0, 23.0 + o)]
    for x, y in polygon_cells(hull, 64, 32):
        rel = y - o
        key = "W"
        if rel >= 25:
            key = "R"
        elif rel >= 22:
            key = "S" if rel == 22 else "W"
        elif rel == 19 or rel == 20:
            key = "Q" if rel == 19 else "b"
        if rel == 17 and x < 55:
            key = "r"
        if key == "W" and x > 50 and rel < 19:
            key = "S"
        c.put(x, y, key)
    # The bottom paint meets the sea: the last row is water-dark.
    for x in range(10, 53):
        c.put(x, 27, "o" if c.get(x, 27) == "R" else c.get(x, 27))
    # A name board and rub rail.
    for x in range(36, 46):
        c.put(x, 21 + o, "t" if x % 3 else "r")
    # The wheelhouse aft.
    c.rect(10, 8 + o, 14, 9, "S")
    c.rect(10, 7 + o, 15, 1, "b")
    c.rect(9, 6 + o, 17, 1, "B")
    c.rect(12, 10 + o, 3, 3, "B")
    c.rect(16, 10 + o, 3, 3, "B")
    c.rect(20, 10 + o, 3, 3, "c" if lamp_bright else "B")
    c.rect(10, 15 + o, 14, 1, "H")
    # The heaped net and a float.
    for x, y in [(29, 15), (30, 14), (31, 14), (32, 14), (33, 15), (34, 15), (35, 16), (28, 16)]:
        c.put(x, y + o, "H")
    for x in range(28, 36):
        c.put(x, 16 + o, "T" if x % 2 else "H")
    c.rect(31, 13 + o, 2, 1, "n")
    # The mast and its stay, the lamp hung forward on a spar.
    c.rect(41, 2 + o, 1, 15, "o")
    for i in range(10):
        c.put(42 + i, 3 + o + i, "r" if i % 2 else "o")
    c.rect(41, 4 + o, 7, 1, "o")
    c.rect(47, 5 + o, 1, 1, "o")
    lamp = "y" if lamp_bright else "n"
    c.rect(46, 6 + o, 3, 3, "V")
    c.put(47, 7 + o, lamp)
    if lamp_bright:
        c.put(46, 7 + o, "p")
        c.put(48, 7 + o, "p")
        c.put(47, 8 + o, "p")
    # Ripples at the bow and stern on the water line.
    for x in ([59, 60, 61] if bob else [58, 59, 60]):
        c.put(x, 26, "W")
    for x in ([2, 3, 4] if bob else [3, 4, 5]):
        c.put(x, 27, "S")
    return c


def boat_side_frames():
    return [boat_side(0, True), boat_side(1, True), boat_side(0, False), boat_side(1, True)]


# --- the fishing boat from above, bow north --------------------------------------------------

BOAT_W, BOAT_H = 64, 72


def boat_deck(wear):
    c = Canvas(BOAT_W, BOAT_H)
    outer = [(32.0, 0.0), (40.0, 4.0), (50.0, 12.0), (58.0, 22.0), (61.0, 32.0), (61.5, 60.0), (60.0, 66.0), (55.0, 70.5),
             (9.0, 70.5), (4.0, 66.0), (2.5, 60.0), (3.0, 32.0), (6.0, 22.0), (14.0, 12.0), (24.0, 4.0)]
    hull = set(polygon_cells(outer, BOAT_W, BOAT_H))
    for x, y in hull:
        c.put(x, y, "W")
    # The gunwale: a 3 px rail round the edge, white paint over a blue band, the deck inside.
    def depth(x, y):
        for d in range(1, 5):
            if any((x + dx, y + dy) not in hull for dx in range(-d, d + 1) for dy in range(-d, d + 1)):
                return d
        return 5
    for x, y in hull:
        d = depth(x, y)
        if d == 1:
            key = "S" if x > 32 else "W"
        elif d == 2:
            key = "Q" if y % 7 else "b"
        elif d == 3:
            key = "r"
        else:
            # Deck planks run fore and aft, 4 px wide, with butt joints staggered.
            key = "t"
            if x % 4 == 0:
                key = "r"
            elif (y + (x // 4) * 9) % 23 == 0:
                key = "r"
            elif x % 4 == 1 and (y // 3) % 2 == 0:
                key = "p"
        c.put(x, y, key)
    # A hatch forward and a coil of line.
    c.rect(26, 10, 12, 8, "o")
    c.rect(27, 11, 10, 6, "r")
    for x in range(27, 37, 3):
        c.rect(x, 11, 1, 6, "o")
    for x, y in ellipse_cells(46.5, 21.5, 3.0, 3.0, BOAT_W, BOAT_H):
        c.put(x, y, "t" if (x + y) % 2 else "s")
    c.put(46, 21, "o")
    # The heaped net to port and two floats.
    for x, y in ellipse_cells(13.0, 26.0, 5.0, 4.0, BOAT_W, BOAT_H):
        c.put(x, y, "H" if (x * 2 + y) % 3 else "T")
    c.rect(10, 24, 2, 2, "n")
    c.rect(15, 27, 2, 2, "n")
    # The wheelhouse aft: a white roof, its shade, a stack pipe and a lamp.
    c.rect(16, 52, 32, 16, "V")
    c.rect(17, 53, 30, 14, "S")
    c.rect(17, 53, 30, 2, "W")
    c.rect(17, 64, 30, 3, "H")
    c.rect(18, 55, 1, 9, "W")
    c.rect(40, 57, 3, 3, "D")
    c.put(41, 58, "V")
    c.rect(24, 58, 4, 3, "n")
    c.put(25, 59, "y")
    # The tiller post at the stern.
    c.rect(31, 68, 2, 2, "o")
    if wear >= 1:
        for x, y in [(6, 40), (6, 41), (57, 30), (58, 47), (57, 48), (20, 44), (44, 36), (36, 61)]:
            c.put(x, y, "A" if c.get(x, y) in "WSQb" else "o")
    if wear >= 2:
        for x, y in [(30, 30), (31, 31), (31, 32), (32, 33), (33, 33), (34, 34), (5, 50), (5, 51), (6, 52), (58, 55), (58, 56)]:
            c.put(x, y, "V")
        for x, y in ellipse_cells(26.0, 44.0, 4.0, 2.0, BOAT_W, BOAT_H):
            c.put(x, y, "c" if (x + y) % 3 else "P")
        c.rect(41, 50, 2, 2, "D")
        c.rect(40, 48, 2, 2, "A")
    return c


# --- el cajon and el fogon -----------------------------------------------------------------

LOCKER = [
    "................",
    "................",
    "................",
    "................",
    "................",
    "..VVVVVVVVVVVVV.",
    "..VppptttppptpV.",
    "..VtttttttttttV.",
    "..VrrrrrrrrrrrV.",
    "..VoooooooooooV.",
    "..VrrrHrrrrHrrV.",
    "..VttrrrrrrrrrV.",
    "..VoooooooooooV.",
    "..VrrHrVVrrHrrV.",
    "..VrrrrrrrrrrrV.",
    "..VVVVVVVVVVVVV.",
]
# Full: the lid leans back open on what is heaped inside (a fish, a bottle, the red cloth).
LOCKER_OPEN_TOP = [
    "................",
    "................",
    "...VVVVVVVVVVV..",
    "...VppptttpppV..",
    "...VrrrrrrrrrV..",
    "..VVVVVVVVVVVVV.",
    "..VLHSHLeLmmLLV.",
    "..VSHSHLeGmRRLV.",
    "..VrrrrrrrrrrrV.",
]


def locker_frames():
    empty = Canvas(16, 16)
    empty.grid(LOCKER)
    some = empty.copy()
    # A cloth corner caught under the lid, hanging down the front.
    some.grid(["mm", "Rm", ".R"], 4, 8)
    full = empty.copy()
    full.rect(0, 0, 16, 9, ".")
    full.grid(LOCKER_OPEN_TOP)
    return [empty, some, full]


STOVE = [
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
    "................",
    "....VVVVVVVV....",
    "...VSWWWWWWSV...",
    "...VDDDDDDDDV...",
    "...VHSHHHHHTV...",
    "...VSWHoHoHTV...",
    "...VHSHHHHHTV...",
    "..VooHTTTTTToV..",
    "..VVVVVVVVVVVV..",
]


def stove_frames():
    out = Canvas(16, 16)
    out.grid(STOVE)
    frames = [out]
    flames = [
        ["...n....n..", "..nyn..nyn.", "..nyn.nyyn.", "...ynnyyn.."],
        ["....n...n..", "...nyn.nyn.", "..nyynnyyn.", "...nyyyyn.."],
        ["...n.n...n.", "..nynyn.ny.", "..nyyynyyn.", "...nyyyyn.."],
    ]
    for rows in flames:
        lit = out.copy()
        lit.grid(rows, 3, 6)
        # The holes glow and the top shows the fire inside.
        for x in (7, 9):
            lit.put(x, 12, "y")
        for x in range(5, 11):
            lit.put(x, 10, "n")
        frames.append(lit)
    return frames


SHEETS = {
    "creatures/dolphin.png": (dolphin_frames, True, None),
    "creatures/fishing_boat.png": (boat_side_frames, True, None),
    "creatures/turtle.png": (turtle_frames, True, None),
    "structures/turtle_deck.png": (turtle_deck_frames, False, 4),
    "structures/boat_deck.png": (lambda: [boat_deck(w) for w in (0, 1, 2)], False, None),
    "structures/raft_locker.png": (locker_frames, False, None),
    "structures/raft_stove.png": (stove_frames, False, None),
}


# The SpriteFrames each sheet is read through: animation -> (fps, frame indices in sheet order).
FRAMES = {
    "creatures/dolphin_frames.tres": ("creatures/dolphin.png", (24, 16), 6, {
        "surface": (6.0, [0, 1, 2, 3]),
        "dive": (6.0, [4, 5]),
    }),
    "creatures/fishing_boat_frames.tres": ("creatures/fishing_boat.png", (64, 32), 4, {
        "lamp": (2.0, [0, 1, 2, 3]),
    }),
    "creatures/turtle_frames.tres": ("creatures/turtle.png", (64, 32), 8, {
        "caught": (4.0, [0, 1, 2, 3]),
        "swim": (4.0, [4, 5, 6, 7]),
    }),
    "structures/turtle_deck_frames.tres": ("structures/turtle_deck.png", (64, 32), 4, {
        "whole": (4.0, [0, 1, 2, 3]),
        "worn": (4.0, [4, 5, 6, 7]),
        "breaking": (3.0, [8, 9, 10, 11]),
    }),
    "structures/boat_deck_frames.tres": ("structures/boat_deck.png", (64, 72), 3, {
        "whole": (5.0, [0]),
        "worn": (5.0, [1]),
        "breaking": (5.0, [2]),
    }),
    "structures/raft_locker_frames.tres": ("structures/raft_locker.png", (16, 16), 3, {
        "empty": (5.0, [0]),
        "some": (5.0, [1]),
        "full": (5.0, [2]),
    }),
    "structures/raft_stove_frames.tres": ("structures/raft_stove.png", (16, 16), 4, {
        "out": (5.0, [0]),
        "lit": (8.0, [1, 2, 3]),
    }),
}


def frames_tres(sheet_path, cell, columns, animations):
    """A SpriteFrames resource over `sheet_path`, one AtlasTexture per frame used."""
    lines = ['[gd_resource type="SpriteFrames" format=3]', "",
             f'[ext_resource type="Texture2D" path="res://assets/art/{sheet_path}" id="1_sheet"]', ""]
    used = sorted({i for _, indices in animations.values() for i in indices})
    for index in used:
        x = (index % columns) * cell[0]
        y = (index // columns) * cell[1]
        lines += [f'[sub_resource type="AtlasTexture" id="AtlasTexture_{index}"]', 'atlas = ExtResource("1_sheet")',
                  f"region = Rect2({x}, {y}, {cell[0]}, {cell[1]})", ""]
    entries = []
    for name, (fps, indices) in animations.items():
        frames = ", ".join('{\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_%d")\n}' % i for i in indices)
        entries.append('{\n"frames": [%s],\n"loop": true,\n"name": &"%s",\n"speed": %s\n}' % (frames, name, fps))
    lines += ["[resource]", "animations = [" + ", ".join(entries) + "]", ""]
    return "\n".join(lines)


def build():
    return {path: rimmed(make(), actor, columns) for path, (make, actor, columns) in SHEETS.items()}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(palette.ART))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    for path, image in build().items():
        target = out / path
        target.parent.mkdir(parents=True, exist_ok=True)
        png.write_png(target, image)
        print(f"wrote {target}")
    for path, (sheet_path, cell, columns, animations) in FRAMES.items():
        target = out / path
        target.write_text(frames_tres(sheet_path, cell, columns, animations), encoding="utf-8")
        print(f"wrote {target}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
