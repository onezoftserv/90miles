"""The animals' painter (los-bichos-de-nuevo): sharks, whale, dolphins, crocodiles, rays, snakes, fish, rats,
birds and dogs drawn from their profiles, frame by frame, into tools/art/fixes/creatures/. creatures.py then
rims them and copies them into the game. Standard library only; the same call always paints the same pixels.

An animal seen from the side is a top line and a bottom line over x (`Body`), lit from above, light below, with a
swim wave that grows toward the tail; fins, legs and heads are polygons and rows of letters (paint.KEYS) laid on it.
Every part has a darker line of its own colour round it, and the whole animal one black line.

Usage: python3 -I tools/art/beasts.py [--out tools/art/fixes/creatures] [--frames game/assets/art/creatures] [--only id,id]
then   python3 -I tools/art/creatures.py
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import beast_moments  # noqa: E402
import paint  # noqa: E402
import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_OUT = HERE / "fixes" / "creatures"


def curve(points, x):
    """The height at x of a smooth line through (x, y) points (a Catmull-Rom spline over x)."""
    if x <= points[0][0]:
        return points[0][1]
    if x >= points[-1][0]:
        return points[-1][1]
    for i in range(len(points) - 1):
        (x0, y0), (x1, y1) = points[i], points[i + 1]
        if x0 <= x <= x1:
            span = x1 - x0
            before, after = points[max(i - 1, 0)], points[min(i + 2, len(points) - 1)]
            m0 = (y1 - before[1]) / max(x1 - before[0], 1e-6) * span
            m1 = (after[1] - y0) / max(after[0] - x0, 1e-6) * span
            t = (x - x0) / span
            t2, t3 = t * t, t * t * t
            return (2 * t3 - 3 * t2 + 1) * y0 + (t3 - 2 * t2 + t) * m0 + (3 * t2 - 2 * t3) * y1 + (t3 - t2) * m1
    return points[-1][1]


def edge(image, key, table=None):
    """The part's own edge pixels turned into `key` (or by `table`, from their colour)."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if not source.alpha(x, y):
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < image.width and 0 <= ny < image.height) or not source.alpha(nx, ny):
                    paint.dot(image, x, y, table.get(paint.key_at(source, x, y), key) if table else key)
                    break
    return image


class Cell:
    """One frame: parts laid on each other, each lined in its own dark tone, then one black line round all."""

    def __init__(self, width, height):
        self.width, self.height = width, height
        self.image = png.blank(width, height)
        self.free = png.blank(width, height)

    def part(self):
        return png.blank(self.width, self.height)

    def lay(self, part, line=None):
        """`part` over what is drawn; with `line` its edge that crosses the drawing is lined."""
        if line:
            lined = part.copy()
            for y in range(self.height):
                for x in range(self.width):
                    if not part.alpha(x, y):
                        continue
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < self.width and 0 <= ny < self.height and not part.alpha(nx, ny) and self.image.alpha(nx, ny):
                            paint.dot(lined, x, y, line)
                            break
            part = lined
        paint.over(self.image, part)

    def poly(self, points, key, line=None):
        part = self.part()
        paint.polygon(part, [(x, y) for x, y in points], key)
        self.lay(part, line)

    def rows(self, x, y, *rows):
        paint.stamp(self.image, rows, x, y)

    def dot(self, x, y, key):
        paint.dot(self.image, x, y, key)

    def spray(self, *dots):
        """Drops and foam that keep no black line: (x, y, key)."""
        for x, y, key in dots:
            paint.dot(self.free, x, y, key)

    def done(self):
        paint.outline(self.image, "k")
        loose = []
        for y in range(self.height):
            for x in range(self.width):
                if self.free.alpha(x, y) and not self.image.alpha(x, y) and not self._touched(x, y):
                    loose.append((x, y))
        for x, y in loose:
            self.image.set(x, y, self.free.get(x, y))
        return self.image

    def _touched(self, x, y):
        """Whether a drop at (x, y) would sit on the animal's own line."""
        return any(0 <= x + dx < self.width and 0 <= y + dy < self.height and self.image.alpha(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))


class Body:
    """A long animal from the side: `top` and `low` are its lines over x (y grows down), `back` its colours from
    light to dark along the back, `belly` from light to dark under, `split` the line between them as a share
    of the height over x. `wave(x)` moves a column up or down (a swimmer's tail)."""

    def __init__(self, top, low, back, belly, split, wave=None):
        self.top, self.low, self.back, self.belly = top, low, back, belly
        self.split = split if isinstance(split, list) else [(0, split), (999, split)]
        self.wave = wave or (lambda x: 0.0)

    def lines(self, x):
        shift = self.wave(x + 0.5)
        return curve(self.top, x + 0.5) + shift, curve(self.low, x + 0.5) + shift

    def paint(self, image, x0=None, x1=None, lit=0.2, dark=0.86):
        start = self.top[0][0] if x0 is None else x0
        end = self.top[-1][0] if x1 is None else x1
        for x in range(math.floor(start), math.ceil(end)):
            high, low = self.lines(x)
            if low - high < 0.6:
                low = high + 0.6
            split = curve(self.split, x + 0.5)
            for y in range(math.floor(high), math.ceil(low) + 1):
                v = (y + 0.5 - high) / (low - high)
                if not 0 <= v <= 1:
                    continue
                if v < split:
                    share = v / split
                    index = 0 if share < lit else (1 if share < 0.62 else 2)
                    key = self.back[min(index, len(self.back) - 1)]
                else:
                    key = self.belly[0 if v < dark else min(1, len(self.belly) - 1)]
                paint.dot(image, x, y, key)
        return image


def tube(image, points, ramp, cut=(-0.15, 0.55), x_light=-0.45, y_light=-0.75):
    """A round, bending length through (x, y, radius) points, lit from the top left: `ramp` light to dark, or a
    function that gives the ramp at a length along it (a banded snake)."""
    fine = []
    along = 0.0
    for (x0, y0, r0), (x1, y1, r1) in zip(points, points[1:]):
        steps = max(2, round(max(abs(x1 - x0), abs(y1 - y0)) * 3))
        for i in range(steps):
            s = i / steps
            fine.append((x0 + (x1 - x0) * s, y0 + (y1 - y0) * s, r0 + (r1 - r0) * s, along + math.hypot(x1 - x0, y1 - y0) * s))
        along += math.hypot(x1 - x0, y1 - y0)
    fine.append((*points[-1], along))
    for y in range(image.height):
        for x in range(image.width):
            best = None
            for cx, cy, r, length in fine:
                d = math.hypot(x + 0.5 - cx, y + 0.5 - cy) / max(r, 0.3)
                if d <= 1 and (best is None or d < best[0]):
                    best = (d, (x + 0.5 - cx) / max(r, 0.3), (y + 0.5 - cy) / max(r, 0.3), length)
            if best is None:
                continue
            light = best[1] * x_light + best[2] * y_light
            index = 0 if light > cut[1] else (1 if light > cut[0] else 2)
            paint.dot(image, x, y, paint_key(ramp(best[3], light) if callable(ramp) else ramp, index))
    return image


def smooth(points, steps=6):
    """A Catmull-Rom line through (x, y, radius) points, as more points."""
    out = []
    for i in range(len(points) - 1):
        p0, p1, p2, p3 = points[max(i - 1, 0)], points[i], points[i + 1], points[min(i + 2, len(points) - 1)]
        for s in range(steps):
            t = s / steps
            out.append(tuple(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3) for a, b, c, d in zip(p0, p1, p2, p3)))
    out.append(points[-1])
    return out


def paint_key(ramp, index):
    return ramp[min(index, len(ramp) - 1)]


def sheet(cells, columns):
    """The cells in rows of `columns`; a None leaves its cell clear."""
    width = next(c.width for c in cells if c is not None)
    height = next(c.height for c in cells if c is not None)
    rows = -(-len(cells) // columns)
    out = png.blank(width * columns, height * rows)
    for index, cell in enumerate(cells):
        if cell is not None:
            paint.over(out, cell, index % columns * width, index // columns * height)
    return out


# --- Sharks -------------------------------------------------------------------------------------------------

SHARKS = {
    # id: cell, body length and how stout, colours (back light to dark, belly light to dark), fin height, water line
    "reef_shark": {"cell": (32, 28), "length": 27, "stout": 1.0, "back": "sadD", "belly": "wCs", "fin": 7, "line": 12, "tail": "small"},
    "tiburon_toro": {"cell": (40, 36), "length": 34, "stout": 1.5, "back": "aadD", "belly": "EFa", "fin": 9, "line": 16, "tail": "big"},
    "el_tigre": {"cell": (72, 52), "length": 54, "stout": 2.3, "back": "FadD", "belly": "WEF", "fin": 13, "line": 24, "tail": "great", "drum": True, "bars": True},
    "cornuda": {"cell": (44, 32), "length": 36, "stout": 1.15, "back": "sadD", "belly": "wCs", "fin": 9, "line": 15, "tail": "big", "hammer": True},
}
# The tail seen from the side, whole and as it swings away: 1 light, 2 middle, 3 dark; its right end meets the body.
TAILS = {
    "small": [["22.....", ".122...", "..122..", "...122.", "...1222", "...2223", "..233..", ".23....", ".3....."],
              [".2.....", ".12....", "..122..", "...12..", "...1222", "...2223", "..23...", "..3....", "......."],
              ["..2....", "..12...", "...2...", "...12..", "...1222", "...2223", "...3...", "...3...", "......."]],
    "big": [["222......", ".1222....", "..1222...", "...1222..", "....1222.", "....12222", "....22222", "....22223", "...2333..", "..233....", ".233.....", ".33......"],
            [".22......", ".122.....", "..1222...", "...122...", "....1222.", "....12222", "....22222", "....22223", "...233...", "..233....", "..33.....", "........."],
            ["..22.....", "..122....", "...12....", "...122...", "....1222.", "....12222", "....22222", "....22223", "....33...", "...23....", "...3.....", "........."]],
    "great": [["222.........", "12222.......", ".112222.....", "...12222....", "....12222...", ".....12222..", ".....1122222", "......122222", "......222222", "......222223", ".....2233333", "....2233....", "...2233.....", "..2233......", ".2233.......", ".233........", ".33........."],
              ["..22........", ".12222......", "..11222.....", "....1222....", "....12222...", ".....12222..", ".....1122222", "......122222", "......222222", "......222223", ".....2233333", ".....223....", "....223.....", "....23......", "...233......", "...33.......", "............"],
              ["....2.......", "...1222.....", "....1222....", ".....122....", ".....1222...", ".....12222..", ".....1122222", "......122222", "......222222", "......222223", "......233333", "......23....", "......23....", ".....23.....", ".....33.....", "............", "............"]],
}
# How far over the body's middle the tail's drawing starts.
TAIL_UP = {"small": 5.2, "big": 6.4, "great": 9.4}


def _inked(rows, ramp):
    return ["".join(ramp[int(c) - 1] if c in "1234" else c for c in row) for row in rows]


def shark_side(spec, phase, jaw=0, rise=0, tilt=0.0):
    """A shark from the side, swimming right. `phase` 0 to 3 is the tail's beat, `jaw` 0 to 2 how open the mouth,
    `rise` how many pixels the body is out of the water, `tilt` how many the nose is over the tail."""
    width, height = spec["cell"]
    cell = Cell(width, height)
    length, stout, back, belly = spec["length"], spec["stout"], spec["back"], spec["belly"]
    x0, tall = width - 2 - length, 3.3 * stout
    middle = spec["line"] + tall - 0.6 - rise
    swing = (0, 1, 2, 1)[phase]

    def at(share):
        return x0 + share * length

    def lean(x):
        return tilt * (0.5 - (x - x0) / length)
    top = [(at(0.1), middle - 1.0), (at(0.3), middle - 0.6 * tall), (at(0.52), middle - tall), (at(0.72), middle - 0.95 * tall), (at(0.88), middle - 0.6 * tall), (at(1.0), middle - 0.05 * tall)]
    low = [(at(0.1), middle + 0.9), (at(0.3), middle + 0.45 * tall), (at(0.52), middle + 0.85 * tall), (at(0.72), middle + 0.8 * tall), (at(0.9), middle + 0.55 * tall), (at(1.0), middle + 0.25 * tall)]
    tail = _inked(TAILS[spec["tail"]][swing], back)
    tail_y = round(middle - TAIL_UP[spec["tail"]] + lean(at(0.1)))
    cell.rows(round(at(0.12)) - len(tail[0]) + 1, tail_y, *tail)
    body = Body(top, low, back[:3], belly[:2], [(at(0.1), 0.7), (at(0.45), 0.58), (at(0.8), 0.6), (at(1.0), 0.8)], lean)
    cell.lay(body.paint(cell.part()))
    if spec.get("bars"):
        # A tiger's bars, darker than its back, broken off before the belly.
        for i, share in enumerate((0.2, 0.27, 0.34, 0.42, 0.5, 0.58, 0.66)):
            high, low_y = body.lines(at(share))
            deep = 0.62 if i % 2 else 0.46
            start = round(high + 0.5)
            for y in range(start, round(high + deep * (low_y - high))):
                cell.dot(round(at(share)) - (y - start) // 3, y, "q")
                if y - start < 3:
                    cell.dot(round(at(share)) - (y - start) // 3 + 1, y, "q")
    return cell, at, middle, tall, lean


def shark_fins(cell, spec, at, middle, tall, lean):
    back = spec["back"]
    fin = spec["fin"]
    foot = middle - tall + lean(at(0.5)) + 1.2
    # Dorsal fin: its tip laid back over the tail, a lit front edge, a hollow rear edge.
    part = cell.part()
    paint.polygon(part, [(at(0.40), foot - fin), (at(0.45), foot - fin), (at(0.56), foot - 0.45 * fin), (at(0.68), foot), (at(0.44), foot), (at(0.45), foot - 0.4 * fin)], paint_key(back, 1))
    cell.lay(part)
    paint.line(cell.image, round(at(0.44)), round(foot - fin + 0.5), round(at(0.545)), round(foot - 0.48 * fin), back[0])
    # Pectoral: down and back from behind the head; a small fin on the back and one under, near the tail.
    chest = middle + lean(at(0.7))
    cell.poly([(at(0.76), chest + 0.35 * tall), (at(0.58), chest + 1.8 * tall), (at(0.53), chest + 1.8 * tall), (at(0.62), chest + 0.35 * tall)], back[2], back[3])
    rear = middle + lean(at(0.25))
    cell.poly([(at(0.22), rear - 0.95 * tall), (at(0.25), rear - 0.95 * tall), (at(0.34), rear - 0.4 * tall), (at(0.24), rear - 0.4 * tall)], back[1])
    cell.poly([(at(0.26), rear + 0.95 * tall), (at(0.23), rear + 0.95 * tall), (at(0.29), rear + 0.4 * tall), (at(0.37), rear + 0.5 * tall)], back[2])


def shark_face(cell, spec, at, middle, tall, lean, jaw=0):
    back = spec["back"]
    head = middle + lean(at(0.85))
    for i in range(2 if tall < 4 else 3):
        x = round(at(0.735)) - 2 * i
        paint.line(cell.image, x, round(head - 0.3 * tall), x, round(head + 0.25 * tall), back[3])
    cell.dot(round(at(0.875)), round(head - 0.3 * tall), "k")
    if spec.get("hammer"):
        _hammer(cell, spec, at(1.0), head)
        return
    if jaw == 0:
        paint.line(cell.image, round(at(0.86)), round(head + 0.32 * tall), round(at(0.95)), round(head + 0.2 * tall), back[2])


def shark_away(spec, phase):
    """Swimming away from us: the fin edge on, the back under it and the tail that beats at the bottom."""
    width, height = spec["cell"]
    cell = Cell(width, height)
    back, stout, line = spec["back"], spec["stout"], spec["line"]
    mid, half = width / 2, 3.6 * stout
    swing = (-1.6, 0.0, 1.6, 0.0)[phase] * stout
    # Side fins, then the back narrowing to the tail, then the tail's edge, then the fin.
    for side in (-1, 1):
        cell.poly([(mid + side * half * 0.6, line + 0.5), (mid + side * (half + 3.2 * stout), line + 3.6 * stout), (mid + side * (half + 2.4 * stout), line + 4.2 * stout), (mid + side * half * 0.5, line + 3.0 * stout)], back[2])
    length = min(height - 2 - line, 11 * stout)
    crown = line + half * 0.55
    spine = [(mid, crown, half), (mid, line + 0.42 * length, half * 0.84), (mid - swing * 0.35, line + 0.68 * length, half * 0.42), (mid + swing * 0.5, line + 0.84 * length, half * 0.26)]
    # The tail stands on its edge: a tall thin blade that swings.
    blade = [(mid + swing * 0.5 - 1, line + 0.6 * length), (mid + swing * 0.5 + 1, line + 0.6 * length), (mid + swing * 1.7 + 1, line + length), (mid + swing * 1.7 - 1, line + length)]
    cell.lay(tube(cell.part(), smooth(spine), back[:3]), back[3])
    cell.poly(blade, back[1], back[3])
    _edge_fin(cell, spec, mid, round(crown - half * 0.45) + 1)
    return cell.done()


def shark_toward(spec, phase):
    """Swimming at us: the fin edge on, the head with its eyes out at the sides, and the mouth under it."""
    width, height = spec["cell"]
    cell = Cell(width, height)
    back, belly, stout, line = spec["back"], spec["belly"], spec["stout"], spec["line"]
    mid, half = width / 2, 3.9 * stout
    dip = (0, 1, 0, -1)[phase] * 0.5 * stout
    tall = min(height - 2 - line, 7.5 * stout)
    for side in (-1, 1):
        cell.poly([(mid + side * half * 0.7, line + 0.35 * tall), (mid + side * (half + 3.4 * stout), line + 0.8 * tall + side * dip), (mid + side * (half + 2.2 * stout), line + 0.95 * tall + side * dip), (mid + side * half * 0.6, line + 0.75 * tall)], back[2])
    head = cell.part()
    paint.ball(head, mid, line + 0.48 * tall, half, 0.52 * tall, [back[2], back[1], back[0]], cut=(0.1, 0.62))
    for y in range(round(line + 0.66 * tall), height):
        for x in range(width):
            if head.alpha(x, y):
                paint.dot(head, x, y, belly[0])
    cell.lay(head, back[3])
    mouth = round(line + 0.72 * tall)
    paint.line(cell.image, round(mid - half * 0.45), mouth, round(mid + half * 0.45) - 1, mouth, back[3])
    for side in (-1, 1):
        cell.dot(math.floor(mid + side * half * 0.72), round(line + 0.45 * tall), "k")
    _edge_fin(cell, spec, mid, line + 2)
    return cell.done()


def _edge_fin(cell, spec, mid, foot):
    back, fin = spec["back"], spec["fin"]
    left = math.floor(mid) - 1
    for i in range(fin):
        y = foot - 1 - i
        if i < fin * 0.45:
            cell.rows(left - (1 if i == 0 else 0), y, (back[0] if i == 0 else "") + back[0] + back[1] + (back[2] if i == 0 else ""))
        else:
            cell.dot(left if i < fin - 1 else left, y, back[0])
            if i < fin * 0.8:
                cell.dot(left + 1, y, back[2])


JAWS = {
    "small": [["1111......", "11111111..", "1111k11111", "12111111..", "1222kkk...", "wwwwwwww..", ".wwwww...."],
              ["...1111...", "..1111111.", ".111k11111", "1111111kkk", "1211wrwrw.", "1221rrrr..", "wwwwrrr...", ".wwwwwrw..", "..wwwwwww.", "...wwww..."]],
    "big": [["11111.......", "111111111...", "1111111k1111", "111111111111", "121211111kk.", "1212122kkk..", "bbbbbbbbbb..", ".bbbbbbbb..."],
            ["....11111...", "..111111111.", ".11111k11111", "111111111111", "11111111kkkk", "12121wrwrwrw", "12121rrrrr..", "bbbbbrrrr...", "bbbbbrrrw...", ".bbbbbrwrwr.", "..bbbbbbbbb.", "...bbbbbbb.."]],
    "great": [["1111..............", "1111111111........", "11111111111111....", "11111111kk11111111", "111111111111111111", "111111111111111111", "12121211111111111.", "1212121211111kkk..", "1212121222kkkkk...", "bbbbbbbbbbbbbbb...", "bbbbbbbbbbbbbb....", "bbbbbbbbbbb......."],
              ["......111111......", "....11111111111...", "..1111111111111111", ".111111111kk111111", "111111111111111111", "111111111111111111", "1111111111111kkkkk", "12121211wrwwrwwrw.", "12121211rwrrwrrw..", "121212bbrrrrrrr...", "121212bbrrrrrr....", "bbbbbbbbrrrrrr....", "bbbbbbbbrrrrrwr...", "bbbbbbbbbrwrwrwrw.", ".bbbbbbbbbwbwbwbw.", "..bbbbbbbbbbbbbbb.", "...bbbbbbbbbbbbb..", ".....bbbbbbbbb...."]],
}


def shark_strike(spec, step):
    """The strike: it sinks and gathers itself, comes up with the jaws opening, bites, and falls back in its foam."""
    rise, tilt, jaw = [(-2, -1.5, -1), (2, 3.0, 0), (4, 4.0, 1), (-1, -1.0, -1)][step]
    stout = spec["stout"]
    cell, at, middle, tall, lean = shark_side(spec, (1, 0, 2, 1)[step], rise=round(rise * stout), tilt=tilt * stout)
    shark_fins(cell, spec, at, middle, tall, lean)
    line, width = spec["line"], spec["cell"][0]
    if jaw < 0 or spec.get("hammer"):
        shark_face(cell, spec, at, middle, tall, lean)
    else:
        rows = [row.replace("b", spec["belly"][0]) for row in _inked(JAWS[spec["tail"]][jaw], spec["back"][1:] + spec["back"][-1])]
        cell.rows(width - 1 - len(rows[0]), round(middle + lean(at(0.86)) - len(rows) / 2 + (0 if jaw else 0.5)), *rows)
    # Foam where the body breaks the water, thrown up by the bite.
    x0 = round(at(0.3))
    if step == 0:
        cell.spray(*((x0 + i, line + 2 - (i % 3 == 0), "wC"[i % 2]) for i in range(-4, 5)))
    elif step == 1:
        cell.spray(*((x, y, key) for x, y, key in [(width - 3, line + 4, "w"), (width - 5, line + 6, "C"), (width - 13, line - 2, "w"), (x0 - 2, line - 1, "C"), (x0 + 1, line + 1, "w")]))
    elif step == 2:
        cell.spray(*((x, y, key) for x, y, key in [(width - 2, line - 5, "w"), (width - 4, line - 8, "C"), (width - 14, line - 6, "w"), (x0 - 1, line - 3, "w"), (x0 - 4, line, "C"), (width - 2, line + 5, "w"), (width - 16, line - 9, "C")]))
    else:
        cell.spray(*((x, y, key) for x, y, key in [(width - 3, line - 3, "C"), (width - 7, line - 5, "w"), (width - 12, line - 2, "w"), (x0 + 1, line - 4, "C"), (x0 - 3, line - 1, "w"), (width - 5, line - 1, "w")]))
    return cell.done()


def _hammer(cell, spec, nose, head):
    """The hammer head, seen a little from above: a bar across the nose with an eye at each end."""
    back = spec["back"]
    part = cell.part()
    x = round(nose) - 3
    y = round(head) - 6
    paint.stamp(part, _inked([".112.", "1222.", "1222.", ".122.", ".1222", ".1222", ".1222", ".1223", ".223.", ".223.", "2223.", "2233.", ".233."], back), x, y)
    cell.lay(part, back[3])
    cell.dot(x + 1, y + 1, "k")
    cell.dot(x + 1, y + 11, "k")


def _drum(image, phase):
    """The hunters' float it drags: a drum on a line (el-tigre)."""
    y = (19, 20, 21, 20)[phase]
    out = png.blank(image.width, image.height)
    paint.stamp(out, ["..n.....", ".kkkkkk.", "kooyyook", "kowwwwok", "kowwwwok", "koooorok", "korrrrrk", ".kkkkkk."], 0, y)
    paint.line(out, 7, y + 3, 13, 23, "4")
    paint.over(out, image)
    return out


def shark(spec):
    side = []
    for phase in range(4):
        parts = shark_side(spec, phase)
        shark_fins(parts[0], spec, *parts[1:])
        shark_face(parts[0], spec, *parts[1:])
        side.append(parts[0].done())
    if spec.get("hammer"):
        return sheet(side + [shark_strike(spec, i) for i in range(4)], 4)
    if spec.get("drum"):
        strikes = [_drum(shark_strike(spec, i), i) for i in range(4)]
        return sheet([_drum(cell, i) for i, cell in enumerate(side)] + strikes + [shark_away(spec, i) for i in range(4)] + [shark_toward(spec, i) for i in range(4)], 4)
    return sheet(side + [shark_strike(spec, i) for i in range(4)] + [shark_away(spec, i) for i in range(4)] + [shark_toward(spec, i) for i in range(4)], 4)


# --- Dolphins -----------------------------------------------------------------------------------------------

def _splash(image, rows, x, y):
    """Foam beside what is drawn: a drop that would touch it is left out, so the foam keeps no black line."""
    foam = png.blank(image.width, image.height)
    paint.stamp(foam, rows, x, y)
    for yy in range(image.height):
        for xx in range(image.width):
            if foam.alpha(xx, yy) and not image.alpha(xx, yy) and all(paint.key_at(image, xx + dx, yy + dy) in ".wC" for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                paint.over(image, foam.crop(xx, yy, 1, 1), xx, yy)


def _dolphin(image, x, y, step):
    """One dolphin of the pod, its middle over the water at x, y: 0 coming out, 1 over the top, 2 going in, 3 under."""
    back, belly = "987", "wC"
    if step == 3:
        _splash(image, ["...wCw.....wCw...", ".wC...ww.ww...Cw.", "...CwwC...CwwC..."], x - 8, y - 1)
        return
    cell = Cell(image.width, image.height)
    slope = (-0.75, 0.0, 0.8)[step]
    lift = (5, 11, 5)[step]
    length = (24, 26, 24)[step]
    x0 = x - length / 2

    def bend(px):
        s = (px - x) / (length / 2)
        return y - lift + slope * (px - x) + (5.0 if step == 1 else 2.4) * s * s

    def at(share):
        return x0 + share * length
    fat = 1.0 + 0.18 * abs(slope)
    top = [(at(0.06), -0.6 * fat), (at(0.3), -2.3 * fat), (at(0.55), -3.3 * fat), (at(0.78), -2.9 * fat), (at(0.88), -1.6 * fat), (at(1.0), -0.3 * fat)]
    low = [(at(0.06), 0.8 * fat), (at(0.3), 1.9 * fat), (at(0.55), 3.0 * fat), (at(0.78), 2.5 * fat), (at(0.88), 1.2 * fat), (at(1.0), 0.8 * fat)]
    # Flukes: flat, seen on their edge, then the fin and the flipper.
    tx, ty = at(0.05), bend(at(0.05))
    cell.poly([(tx + 2, ty - 1), (tx - 3, ty - 3 - 2 * slope), (tx - 1.5, ty + 0.2), (tx - 3, ty + 3 - 2 * slope), (tx + 2, ty + 1.2)], back[1])
    body = Body(top, low, back, belly, [(at(0.0), 0.8), (at(0.45), 0.6), (at(0.8), 0.62), (at(1.0), 0.55)], bend)
    cell.lay(body.paint(cell.part()))
    fx = at(0.47)
    foot = bend(fx) - 2.7 * fat
    cell.poly([(fx - 3.4, foot - 3.6), (fx - 1.6, foot - 3.8), (fx + 3, foot + 1.2 + slope * 3), (fx - 2.4, foot + 1.2 - slope * 2)], back[1])
    px = at(0.68)
    cell.poly([(px + 1.5, bend(px) + 1.5), (px - 2.5, bend(px) + 6), (px - 4.2, bend(px) + 5.6), (px - 2, bend(px) + 1.5)], back[2])
    cell.dot(round(at(0.82)), round(bend(at(0.82)) - 0.6), "k")
    cell.dot(round(at(0.9)), round(bend(at(0.9)) + 0.6), back[2])
    paint.outline(cell.image, "k")
    # What is under the water does not show; foam where it goes through.
    for yy in range(y, image.height):
        for xx in range(image.width):
            cell.image.set(xx, yy, (0, 0, 0, 0))
    paint.over(image, cell.image)
    if step == 0:
        _splash(image, ["w..C......", ".wC.w.....", "wCwwwCw...", ".CwCwwCwC."], x - 14, y - 3)
        _splash(image, ["C"], x - 3, y - 6)
    elif step == 1:
        _splash(image, ["w.......C", ".C.....w.", ".........", "C..w..C.."], x - 5, y - 4)
        _splash(image, ["..wCw....CwCw..", "wC..wCwCw....Cw"], x - 7, y - 1)
    else:
        _splash(image, ["......C..w", ".....w.Cw.", "...wCwwwCw", ".CwCwwCwC."], x + 4, y - 3)
        _splash(image, ["w"], x + 5, y - 6)


def dolphin_pod():
    cells = []
    for step in range(4):
        image = png.blank(64, 28)
        _dolphin(image, 46, 19, (step + 2) % 4)
        _dolphin(image, 18, 24, step)
        cells.append(image)
    return sheet(cells, 4)


# --- The sperm whale ---------------------------------------------------------------------------------------

WHALE_BACK, WHALE_BELLY = "adDq", "dD"


def _whale_body(cell, lift, arch=0.0, tail=True):
    """The whale from the side: a square head a third of its length, a hump and knuckles, wrinkled flanks."""
    line = 40 - lift
    top = [(10, line + 6), (22, line + 1), (38, line - 5), (50, line - 9), (56, line - 12.5), (62, line - 10.5), (84, line - 13), (108, line - 16), (134, line - 18), (146, line - 17), (150, line - 13)]
    low = [(10, line + 9), (22, line + 11), (38, line + 15), (60, line + 18), (90, line + 19), (112, line + 17), (128, line + 13), (146, line + 9), (150, line + 5)]

    def bend(x):
        s = (x - 80) / 70
        return arch * s * s
    if tail:
        ty = line + 7 + bend(12)
        cell.poly([(16, ty - 3), (8, ty - 9), (2, ty - 9), (6, ty), (2, ty + 7), (8, ty + 7), (16, ty + 3)], WHALE_BACK[1])
    body = Body(top, low, WHALE_BACK[:3], WHALE_BELLY, [(0, 0.8), (90, 0.82), (130, 0.9), (150, 0.95)], bend)
    part = body.paint(cell.part(), lit=0.16)
    cell.lay(part)
    # Knuckles down the tail stock.
    for x in (30, 36, 42, 48):
        high = body.lines(x)[0]
        paint.stamp(cell.image, ["." + WHALE_BACK[0] + ".", WHALE_BACK[1] * 3], x - 1, round(high) - 1)
    # Wrinkles: broken long strokes along the flank, darker, and a few lit ones.
    for i in range(22):
        x = 26 + round(paint.noise(i, 3) * 78)
        high, low_y = body.lines(x)
        y = round(high + (0.26 + 0.5 * paint.noise(i, 7)) * (low_y - high))
        for j in range(6 + round(9 * paint.noise(i, 11))):
            if j % 6 != 5 and x + j < 112:
                cell.dot(x + j, y + round(bend(x + j) - bend(x)) - (1 if j % 9 == 4 else 0), WHALE_BACK[0 if i % 4 == 0 and y < high + 0.5 * (low_y - high) else 3])
    # The head: its fold, old scars, the eye low behind the jaw, the thin pale jaw.
    for y in range(round(line - 11), round(line + 8)):
        cell.dot(114 + (1 if y % 5 == 0 else 0) - round((y - line) * 0.12), y, WHALE_BACK[3])
    for x0, y0, x1, y1 in ((132, -13, 139, -9), (128, -9, 133, -6), (138, -5, 144, -8), (122, -13, 125, -9)):
        paint.line(cell.image, x0, round(line + y0 + bend(x0)), x1, round(line + y1 + bend(x1)), WHALE_BACK[0])
    eye, jaw = round(line + 4 + bend(118)), line + bend(130)
    cell.rows(117, eye, "D.D", "DkD", "aqa")
    paint.line(cell.image, 122, round(jaw + 9), 143, round(jaw + 6), WHALE_BACK[3])
    cell.poly([(121, jaw + 11), (142, jaw + 8), (144, jaw + 10), (138, jaw + 12.5), (122, jaw + 15)], "F", WHALE_BACK[3])
    # The flipper.
    fin = line + bend(106)
    cell.poly([(104, fin + 11), (112, fin + 12), (103, fin + 24), (97, fin + 23)], WHALE_BACK[2], WHALE_BACK[3])
    return body


def _blow(cell, step):
    """The breath: forward and to the left of the head's front, thrown, open, and falling apart."""
    x, y = 146, 20
    if step == 0:
        cell.spray(*((x + dx, y + dy, key) for dx, dy, key in [(0, 0, "w"), (1, -1, "w"), (0, -2, "C"), (2, -3, "w"), (1, -4, "C"), (3, -4, "w"), (2, -6, "C"), (1, -1, "w"), (2, -2, "w"), (3, -5, "C")]))
        return
    part = png.blank(cell.width, cell.height)
    if step == 1:
        for cx, cy, r in ((x + 1, y - 2, 2.2), (x + 3, y - 7, 3.4), (x + 5, y - 12, 4.4), (x + 1, y - 14, 3.6), (x + 7, y - 16, 3.8)):
            paint.ball(part, cx, cy, r, r, "sCw", cut=(0.05, 0.4))
    else:
        for cx, cy, r in ((x - 2, y - 16, 4.4), (x + 5, y - 13, 3.8), (x + 8, y - 17, 3.0), (x - 6, y - 12, 2.6)):
            paint.ball(part, cx, cy, r, r, "sCw", cut=(0.15, 0.5))
        for dx, dy in ((-4, -7), (1, -8), (6, -6), (-1, -4), (4, -3), (9, -9)):
            paint.dot(part, x + dx, y + dy, "C")
    paint.over(cell.free, part)


def _flukes(cell, foot, up):
    """The tail going down last: the two flukes spread, water running off them."""
    x, back = 80, WHALE_BACK
    top = foot - up
    # The stock widens to the water; a lit left side, a dark right one.
    stock = [(x - 7, foot + 8), (x - 5, foot), (x - 2.5, top + 7), (x + 2.5, top + 7), (x + 5, foot), (x + 7, foot + 8)]
    cell.poly(stock, back[1])
    cell.poly([(x + 1, top + 7), (x + 2.5, top + 7), (x + 5, foot), (x + 7, foot + 8), (x + 2, foot + 8)], back[2])
    left = [(x, top + 11), (x - 6, top + 9), (x - 17, top + 7.5), (x - 28, top + 3), (x - 36, top - 5), (x - 27, top - 4.5), (x - 14, top - 2), (x - 5, top + 0.5), (x, top + 4)]
    cell.poly(left, back[1])
    cell.poly([(2 * x - px, py) for px, py in reversed(left)], back[2])
    for px, py in ((-34, -4), (-30, -4), (-26, -3), (-22, -3), (-18, -2), (-14, -1), (-10, 0), (-6, 1)):
        paint.line(cell.image, x + px, top + py, x + px + 3, top + py, back[0])
        paint.line(cell.image, x - px - 4, top + py, x - px - 1, top + py, back[1])
    for px in (-24, -16, -9):
        paint.line(cell.image, x + px, top + 1, x + px + 4, top + 7, back[2])
        paint.line(cell.image, x - px - 1, top + 1, x - px - 5, top + 7, back[3])
    paint.line(cell.image, x - 2, top + 9, x - 5, foot + 5, back[0])
    drops = [(-27, 6, "w"), (-27, 9, "C"), (-18, 8, "C"), (-18, 11, "w"), (-10, 10, "w"), (10, 10, "C"), (12, 13, "w"), (19, 7, "w"), (19, 10, "C"), (27, 6, "C"), (27, 8, "w"), (-22, 14, "C"), (23, 13, "w")]
    cell.spray(*((x + dx, top + dy, key) for dx, dy, key in drops if top + dy < foot + 6))


def cachalote():
    cells = []
    for lift in (0, 1):
        cell = Cell(160, 64)
        _whale_body(cell, lift)
        cells.append(cell.done())
    for step in range(3):
        cell = Cell(160, 64)
        _whale_body(cell, 1 if step < 2 else 0)
        _blow(cell, step)
        cells.append(cell.done())
    # The dive: the back rounds, the hump goes over, the flukes come up and slide under.
    cell = Cell(160, 64)
    _whale_body(cell, 0, arch=18.0, tail=False)
    cells.append(cell.done())
    cell = Cell(160, 64)
    top = [(34, 48), (50, 40), (66, 31), (76, 26), (82, 29), (96, 33), (112, 41), (126, 49)]
    body = Body(top, [(34, 52), (80, 60), (126, 52)], WHALE_BACK[:3], WHALE_BELLY, 0.9)
    cell.lay(body.paint(cell.part(), lit=0.12))
    for x in (54, 60, 66):
        cell.rows(x - 1, round(body.lines(x)[0]) - 1, "." + WHALE_BACK[0] + ".", WHALE_BACK[1] * 3)
    cells.append(cell.done())
    for up in (24, 8):
        cell = Cell(160, 64)
        _flukes(cell, 40, up)
        cells.append(cell.done())
    return sheet(cells, 3)


# --- Crocodiles --------------------------------------------------------------------------------------------

CROCS = {
    "cocodrilo": {"cell": (56, 28), "line": 17, "body": 20, "tail": 17, "head": 15, "tall": 3.4, "back": "Ovq", "belly": "4t", "scute": 3},
    "el_viejo": {"cell": (88, 44), "line": 27, "body": 32, "tail": 27, "head": 24, "tall": 5.4, "back": "OvVn", "belly": "t6", "scute": 4, "old": True},
}


def _turned(points, hinge, angle):
    c, s = math.cos(angle), math.sin(angle)
    return [(hinge[0] + x * c + y * s, hinge[1] - x * s + y * c) for x, y in points]


def croc_head(cell, spec, hinge, gape, nose=0.0):
    """The long head on its hinge: `gape` how far the jaws are open (radians), `nose` how far up it points."""
    back, belly = spec["back"], spec["belly"]
    length, h = spec["head"], spec["tall"]
    up, down = nose + gape * 0.62, nose - gape * 0.38
    upper = [(-0.12 * length, 0.4 * h), (-0.1 * length, -0.62 * h), (0.1 * length, -1.0 * h), (0.24 * length, -1.0 * h), (0.36 * length, -0.52 * h), (0.8 * length, -0.36 * h), (0.86 * length, -0.62 * h), (0.97 * length, -0.6 * h), (1.0 * length, -0.1 * h), (0.98 * length, 0.14 * h), (0.0, 0.14 * h)]
    lower = [(-0.12 * length, -0.3 * h), (0.0, 0.0), (0.95 * length, 0.02), (0.96 * length, 0.34 * h), (0.6 * length, 0.52 * h), (0.1 * length, 0.72 * h), (-0.16 * length, 0.6 * h)]
    if gape > 0.05:
        throat = [(0.0, 0.0), *_turned([(0.8 * length, 0.05 * h)], (0, 0), up), *_turned([(0.62 * length, 0.1)], (0, 0), down)]
        cell.poly([(hinge[0] + x - 1, hinge[1] + y) for x, y in throat], "r")
        cell.poly([(hinge[0] + x * 0.45 - 1, hinge[1] + y * 0.45) for x, y in throat], "p")
    cell.poly(_turned(lower, hinge, down), belly[0], back[2])
    cell.poly(_turned([(x, y + 0.3 * h) for x, y in lower[1:4]] + [(0.5 * length, 0.62 * h), (0.0, 0.8 * h)], hinge, down), belly[1])
    head = cell.part()
    paint.polygon(head, _turned(upper, hinge, up), back[1])
    paint.polygon(head, _turned([(-0.1 * length, -0.62 * h), (0.1 * length, -1.0 * h), (0.24 * length, -1.0 * h), (0.36 * length, -0.52 * h), (0.8 * length, -0.36 * h), (0.86 * length, -0.62 * h), (0.97 * length, -0.6 * h), (0.97 * length, -0.36 * h), (0.36 * length, -0.2 * h), (0.0, -0.5 * h)], hinge, up), back[0])
    cell.lay(head, back[2])
    # Teeth: the upper row hangs over the lip, the lower one stands when the mouth is open.
    count = 5 if length < 20 else 8
    for i in range(count):
        share = 0.24 + 0.7 * i / (count - 1)
        x, y = _turned([(share * length, 0.24 * h)], hinge, up)[0]
        cell.dot(math.floor(x), math.floor(y), "w")
        if spec.get("old") and i % 2:
            cell.dot(math.floor(x), math.floor(y) + 1, "w")
        if gape > 0.05 and i:
            x, y = _turned([(share * length * 0.96, -0.12 * h)], hinge, down)[0]
            cell.dot(math.floor(x), math.floor(y), "w")
    # The eye on its bump, the nostril.
    x, y = _turned([(0.17 * length, -0.66 * h)], hinge, up)[0]
    cell.dot(math.floor(x), math.floor(y), "y")
    cell.dot(math.floor(x) + 1, math.floor(y), "k")
    if spec.get("old"):
        cell.dot(math.floor(x), math.floor(y) + 1, "y")
        cell.dot(math.floor(x) + 1, math.floor(y) + 1, "k")
        # The old scar over the eye.
        sx, sy = _turned([(0.45 * length, -0.36 * h)], hinge, up)[0]
        paint.line(cell.image, math.floor(sx), math.floor(sy), math.floor(sx) + 3, math.floor(sy) + 2, belly[0])
    x, y = _turned([(0.92 * length, -0.42 * h)], hinge, up)[0]
    cell.dot(math.floor(x), math.floor(y), "k")


def croc_body(cell, spec, y, phase=0, rear=0.0, legs=True, curl=1.0):
    """The low body with its rows of scutes and the tail that swings; its middle at row `y`. Returns the neck."""
    back, belly = spec["back"], spec["belly"]
    body, tail, h = spec["body"], spec["tail"], spec["tall"]
    x0 = 2
    swing = (0.0, 0.9, 0.0, -0.9)[phase] * curl * h * 0.3

    def bend(x):
        s = max(0.0, (x0 + tail - x) / tail)
        front = max(0.0, (x - x0 - tail - body * 0.4) / (body * 0.6))
        return swing * math.sin(s * 3.4) * 1.6 + s * s * 0.4 * h - rear * front * front
    joint, neck = x0 + tail, x0 + tail + body
    if legs:
        for x, back_leg in ((joint + 0.16 * body, True), (joint + 0.78 * body, False)):
            foot = y + 1.55 * h
            top_y = y + bend(x) + 0.3 * h
            cell.poly([(x - 1.2, top_y), (x + 0.26 * h * 3, top_y), (x + (1.6 if back_leg else 2.2), foot), (x - (2.2 if back_leg else 1.0), foot)], back[2])
            cell.rows(round(x) - 2, round(foot) - 1, back[2] * (4 if h < 5 else 6))
    top = [(x0, y + 0.2 * h), (x0 + 0.5 * tail, y - 0.3 * h), (joint, y - 0.8 * h), (joint + 0.4 * body, y - 1.0 * h), (neck, y - 0.78 * h), (neck + 2, y - 0.7 * h)]
    low = [(x0, y + 0.45 * h), (x0 + 0.5 * tail, y + 0.42 * h), (joint, y + 0.78 * h), (joint + 0.5 * body, y + 1.0 * h), (neck, y + 0.6 * h), (neck + 2, y + 0.5 * h)]
    shape = Body(top, low, back[:3], belly, [(x0, 0.95), (joint, 0.74), (neck, 0.7)], bend)
    part = shape.paint(cell.part(), lit=0.26)
    cell.lay(part, back[2])
    # Scutes: a saw along the back, taller at the root of the tail, and two rows of plates on the side.
    step = spec["scute"]
    for i, x in enumerate(range(round(x0 + 0.2 * tail), round(neck), step)):
        high = shape.lines(x)[0]
        big = abs(x - joint) < 0.55 * tail
        cell.dot(x, round(high) - 1, back[1])
        cell.dot(x + 1, round(high) - 1, back[2])
        if big and h > 5:
            cell.dot(x, round(high) - 2, back[0])
        if joint - 2 < x < neck - 1:
            mid_y = round(high + 0.55 * h)
            cell.dot(x, mid_y, back[2])
            if h > 5:
                cell.dot(x + 1, mid_y, back[2])
                cell.dot(x + 2, mid_y + 3, back[2])
    return neck, y + bend(neck)


def _croc_eyes(spec, phase):
    """Hidden: the eyes and the nostrils on the water, a ring round them, and nothing else."""
    cell = Cell(*spec["cell"])
    back, line, h = spec["back"], spec["line"], spec["tall"]
    eye = 2 + spec["tail"] + spec["body"] + round(0.1 * spec["head"])
    nose = eye + round(0.7 * spec["head"])
    big = h > 5
    y = line - (3 if big else 2) + (1 if phase else 0) * 0
    if big:
        cell.rows(eye - 1, y - 2, "." + back[0] * 4 + ".", back[0] + "yky" + "k" + back[1], back[1] * 6, back[1] * 6)
        cell.rows(nose - 1, y, "." + back[0] * 3 + ".", back[1] + "k" + back[1] + "k" + back[1], back[1] * 5)
        for i in range(5):
            cell.rows(14 + i * 7 + phase, line - 2, back[1] + back[2], back[2] * 3)
    else:
        cell.rows(eye, y - 1, "." + back[0] + back[0] + ".", back[0] + "yk" + back[1], back[1] * 4)
        cell.rows(nose, y, back[0] + "k", back[1] * 3)
    ring = [(eye - 5 - phase, line, "C"), (eye - 4 - phase, line, "C"), (eye + 7 + phase, line, "C"), (nose + 5 + phase, line, "w"), (nose + 6 + phase, line, "C"), (nose - 3, line, "C")]
    cell.spray(*ring)
    return cell.done()


def croc(spec, kind, phase=0):
    cell = Cell(*spec["cell"])
    line, h = spec["line"], spec["tall"]
    if kind == "rise":
        neck = croc_body(cell, spec, line + 0.5 * h, 1, rear=0.6 * h, legs=False)
        croc_head(cell, spec, (neck[0], neck[1] - 0.1 * h), 0.0, 0.12)
    elif kind == "open":
        neck = croc_body(cell, spec, line + 0.3 * h, 2, rear=1.1 * h, legs=False)
        croc_head(cell, spec, (neck[0], neck[1] - 0.1 * h), 0.55, 0.25)
    elif kind == "lunge":
        neck = croc_body(cell, spec, line + 0.1 * h, 3, rear=1.5 * h, legs=False)
        croc_head(cell, spec, (neck[0], neck[1]), 0.95, 0.3)
        x = 2 + spec["tail"]
        cell.spray(*((x + dx, line + dy, key) for dx, dy, key in [(-3, -5, "w"), (2, -8, "C"), (6, -7, "w"), (-6, -3, "C"), (spec["body"] + 4, 1, "w"), (spec["body"] + 8, -1, "C"), (spec["body"] + 2, -2, "w")]))
    elif kind == "bite":
        neck = croc_body(cell, spec, line + 0.3 * h, 1 if phase else 3, rear=0.9 * h, legs=False)
        croc_head(cell, spec, (neck[0], neck[1] - 0.1 * h), 0.12 if phase else 0.26, 0.16)
    elif kind == "swim":
        neck = croc_body(cell, spec, line + 0.55 * h, phase, legs=False)
        croc_head(cell, spec, (neck[0], neck[1] - 0.1 * h), 0.0, 0.0)
    elif kind == "sleep":
        neck = croc_body(cell, spec, line + 0.55 * h, phase, legs=False, curl=0.3)
        croc_head(cell, spec, (neck[0], neck[1] + 0.05 * h), 0.0, -0.03)
        x, y = _turned([(0.17 * spec["head"], -0.66 * h)], (neck[0], neck[1] + 0.05 * h), -0.03)[0]
        for dy in (0, 1):
            cell.rows(math.floor(x), math.floor(y) + dy, (spec["back"][0] if dy == 0 else spec["back"][3]) * 2)
    return cell.done()


def crocodile(spec):
    cells = [_croc_eyes(spec, 0), _croc_eyes(spec, 1), croc(spec, "rise"), croc(spec, "open"), croc(spec, "lunge")]
    if spec.get("old"):
        cells += [croc(spec, "swim", 0), croc(spec, "swim", 1), croc(spec, "swim", 2), croc(spec, "swim", 3), croc(spec, "sleep")]
    else:
        cells += [croc(spec, "bite", 0), croc(spec, "bite", 1)]
    return sheet(cells, 5)


# --- Ray, moray and snakes ------------------------------------------------------------------------------------

RAY = [  # the wings from above: L light edge, 1 to 3 the back, o spots
    ["..........1..........", ".......111L11........", ".....1112121211......", "...11122y222y22111...", ".1112222222222222211.", "1122o222222222222o221", ".12222222o222o222222.", "..3222o222222222o233.", "....3322222o222233...", "......332222233......", "........32223........", ".........323.........", "..........3.........."],
    ["..........1..........", ".......111L11........", "11...1112121211....11", ".111122221y222y1112..", "..112222222222222211.", "..12o222222222222o21.", "...2222222o222o22222.", "...3222o222222222o3..", "....3322222o222233...", "......332222233......", "........32223........", ".........323.........", "..........3.........."],
]


def raya():
    ink = {"1": "E", "2": "F", "3": "D", "o": "D", "L": "W", "y": "y"}
    cells = []
    for wing, tail in ((0, 0), (1, 1), (0, 2), (1, 3)):
        cell = Cell(28, 26)
        rows = ["".join(ink.get(c, ".") for c in row) for row in RAY[wing]]
        # The tail trails behind (down-left on the sand); a pricked ray whips it over its back, the barb white.
        if tail < 2:
            line = [(13, 20), (12, 22), (9, 23), (6, 23), (3, 21)] if tail == 0 else [(13, 20), (14, 22), (17, 23), (20, 23), (23, 21)]
            for a, b in zip(line, line[1:]):
                paint.line(cell.image, *a, *b, "D")
            cell.dot(line[-1][0], line[-1][1], "F")
        cell.rows(3, 8, *rows)
        if tail >= 2:
            line = [(13, 18), (14, 14), (16, 9), (19, 5), (23, 3)] if tail == 2 else [(13, 18), (15, 14), (18, 11), (22, 10), (25, 12)]
            part = cell.part()
            for a, b in zip(line, line[1:]):
                paint.line(part, *a, *b, "D")
                paint.line(part, a[0] - 1, a[1], b[0] - 1, b[1], "F")
            ex, ey = line[-1]
            part_tip = [(ex, ey, "w"), (ex + 1, ey + (0 if tail == 2 else 1), "w"), (ex - 1, ey + 1, "C"), (ex - 1, ey - 1, "w")]
            for x, y, key in part_tip:
                paint.dot(part, x, y, key)
            cell.lay(part, "D")
            cell.spray(*(((3, 22, "C"), (1, 18, "w"), (25, 22, "C")) if tail == 2 else ((2, 20, "w"), (5, 24, "C"), (26, 19, "w"))))
        cells.append(cell.done())
    return sheet(cells, 4)


def bubbles(cell, step, at, key="w", small="C"):
    """Four steps of a slow breath: a bubble forms at (x, y), rises swinging and pops."""
    x, y = at
    if step == 0:
        cell.spray((x, y, small))
    elif step == 1:
        cell.spray((x, y - 3, key), (x + 1, y - 3, small), (x, y - 2, small), (x + 1, y - 2, small))
    elif step == 2:
        cell.spray((x + 1, y - 7, key), (x + 2, y - 7, small), (x + 1, y - 6, small), (x + 2, y - 6, small), (x - 1, y, small))
    else:
        cell.spray((x, y - 10, small), (x + 3, y - 10, small), (x + 1, y - 12, small), (x + 2, y - 8, small), (x - 1, y - 3, key))


def _jaws(cell, hinge, length, h, gape, nose, back, belly, eye, teeth="w", mouth="r"):
    """A snake's or an eel's head on its hinge: `back` light, middle, dark."""
    up, down = nose + gape * 0.55, nose - gape * 0.45
    upper = [(-0.42 * length, 0.3 * h), (-0.4 * length, -0.75 * h), (0.0, -1.05 * h), (0.5 * length, -0.8 * h), (0.95 * length, -0.35 * h), (1.0 * length, 0.05 * h), (0.0, 0.2 * h)]
    lower = [(-0.4 * length, -0.2 * h), (0.0, 0.0), (0.88 * length, 0.0), (0.86 * length, 0.4 * h), (0.3 * length, 0.75 * h), (-0.4 * length, 0.75 * h)]
    if gape > 0.05:
        cell.poly([(hinge[0] - 1, hinge[1]), *_turned([(0.75 * length, 0.05 * h)], hinge, up), *_turned([(0.68 * length, 0.05 * h)], hinge, down)], mouth)
    cell.poly(_turned(lower, hinge, down), belly, back[2])
    head = cell.part()
    paint.polygon(head, _turned(upper, hinge, up), back[1])
    paint.polygon(head, _turned([(x, y if y < 0 else -0.3 * h) for x, y in upper[1:5]] + [(0.4 * length, -0.42 * h), (-0.4 * length, -0.3 * h)], hinge, up), back[0])
    cell.lay(head, back[2])
    if gape > 0.05:
        for share in (0.5, 0.86):
            x, y = _turned([(share * length, 0.34 * h)], hinge, up)[0]
            cell.dot(math.floor(x), math.floor(y), teeth)
            x, y = _turned([(share * length * 0.92, -0.26 * h)], hinge, down)[0]
            cell.dot(math.floor(x), math.floor(y), teeth)
    x, y = _turned([(0.28 * length, -0.5 * h)], hinge, up)[0]
    cell.dot(math.floor(x), math.floor(y), eye)
    cell.dot(math.floor(x) + 1, math.floor(y), "k")


def _hole(cell, x, y, wide):
    """The hollow in the reef it lives in: a dark mouth with a lit rim of rock."""
    paint.ellipse(cell.image, x, y, wide, 3.4, "D")
    paint.ellipse(cell.image, x, y - 0.4, wide - 0.6, 2.9, "a")
    paint.ellipse(cell.image, x, y, wide - 1.6, 2.2, "n")


def morena():
    cells = []
    for step in range(4):
        cell = Cell(28, 28)
        bubbles(cell, step, (13, 24))
        cells.append(cell.done())
    ramp = "GOvV"

    def skin(length, light):
        return "yOV" if int(length * 1.3) % 5 == 3 and light > -0.3 else "OvV"
    poses = [
        ([(12, 27, 3.0), (12.5, 24, 3.0)], (12.5, 22), 0.0, 0.15),
        ([(11, 28, 3.3), (10.5, 22, 3.3), (12.5, 17, 3.0)], (13.5, 14.5), 0.42, 0.0),
        ([(11, 28, 3.6), (8.5, 21, 3.5), (9.5, 14, 3.4), (13.5, 10, 3.0)], (15.5, 8.5), 0.95, 0.12),
    ]
    for index, (spine, hinge, gape, nose) in enumerate(poses):
        cell = Cell(28, 28)
        _hole(cell, 12.5, 25, 8 if index else 7)
        # The fin that runs down its back.
        fin = cell.part()
        tube(fin, smooth([(x - 1.6, y - 0.6, r) for x, y, r in spine]), "yOV"[1:])
        cell.lay(fin)
        neck = tube(cell.part(), smooth(spine), skin)
        cell.lay(neck, "V")
        # Its own rim hides where the body goes in.
        for x in range(4, 22):
            for y in range(26, 28):
                if cell.image.alpha(x, y):
                    paint.dot(cell.image, x, y, "a" if y == 26 and 5 < x < 20 else "D")
        _jaws(cell, hinge, 9, 3.4, gape, nose, "OvV", "t" if index else "O", "w")
        if index == 2:
            cell.spray((24, 3, "w"), (26, 7, "C"), (3, 12, "C"), (22, 20, "C"))
        cells.append(cell.done())
    return sheet(cells, 7)


def coil(cell, x, y, wide, tall, r, skin, line, start=0.0):
    """One loop of a coiled snake lying round (x, y): the far half, then the near half over it."""
    def arc(a0, a1):
        return [(x + math.cos(a) * wide, y - math.sin(a) * tall, r) for a in (a0 + (a1 - a0) * i / 10 for i in range(11))]
    far = tube(cell.part(), arc(0.0, math.pi), lambda length, light: skin(length + start, light))
    cell.lay(far, line)
    near = tube(cell.part(), arc(math.pi, 2 * math.pi), lambda length, light: skin(length + start + 2.4, light))
    cell.lay(near, line)


def snake(spec, kind):
    """A snake in its coils: `spec` gives the cell, the coils, the skin and the head."""
    cell = Cell(*spec["cell"])
    skin, line = spec["skin"], spec["line"]
    x, y, wide, tall, r = spec["coil"]
    squeeze = 1.0 if kind == "tight" else 0.0
    if kind == "peek":
        coil(cell, x, y, wide, tall, r, skin, line)
        spine = [(x - wide * 0.4, y - 1, r * 0.95), (x, y - tall - 0.5, r * 0.9), (x + wide * 0.45, y - tall - 0.2, r * 0.8)]
        gape, nose = 0.0, -0.1
    else:
        coil(cell, x, y, wide - squeeze, tall, r + squeeze * 0.35, skin, line)
        coil(cell, x - 0.4, y - r * 1.25, wide * 0.72 - squeeze * 0.6, tall * 0.8, r * 0.95 + squeeze * 0.3, skin, line, 5.0)
        up = spec["reach"] * (0.62 if kind == "up" else 1.0)
        base = y - r * 1.9
        spine = [(x - wide * 0.35, base + 1.5, r * 0.95), (x - wide * 0.55, base - up * 0.45, r * 0.9), (x - wide * 0.1, base - up * 0.95, r * 0.85), (x + wide * 0.35, base - up, r * 0.8)]
        gape, nose = {"up": (0.0, 0.0), "strike": (0.95, 0.15), "tight": (0.32, -0.05)}[kind]
    points = smooth(spine)
    neck = tube(cell.part(), points, lambda length, light: skin(length + 1.0, light))
    cell.lay(neck, line)
    head = (points[-1][0] + 1.2, points[-1][1])
    _jaws(cell, head, spec["head"], spec["head"] * 0.42, gape, nose, spec["scalp"], spec["chin"], spec["eye"])
    if kind in ("peek", "up"):
        # The black tongue tastes the air.
        tx, ty = _turned([(spec["head"] * 1.05, 0.1)], head, nose)[0]
        cell.done()
        for dx, dy in ((0, 0), (1, 0), (2, -1), (2, 1)):
            cell.dot(math.floor(tx) + 1 + dx, math.floor(ty) + dy, "k")
        return cell.image
    return cell.done()


def _boa_skin(length, light):
    step = length % 7.0
    if step < 3.0:
        return "Bbb"
    return "ttB"


def _sea_snake_skin(length, light):
    return "inn" if length % 6.4 < 3.0 else "wCs"


SNAKES = {
    "boa": {"cell": (36, 30), "coil": (15.0, 23.6, 9.6, 2.6, 2.7), "skin": _boa_skin, "line": "k", "reach": 9.0, "head": 9.0, "scalp": "tBb", "chin": "5", "eye": "y"},
    "serpiente": {"cell": (28, 28), "coil": (11.5, 23.2, 7.4, 2.0, 1.9), "skin": _sea_snake_skin, "line": "k", "reach": 9.0, "head": 7.0, "scalp": "iin", "chin": "C", "eye": "y"},
}


def snakes(name):
    spec = SNAKES[name]
    cells = []
    for step in range(4):
        cell = Cell(*spec["cell"])
        if name == "serpiente":
            bubbles(cell, step, (12, 24))
        else:
            # Leaves that stir where it sleeps, and once a look.
            leaves = [[(8, 26), (20, 25)], [(9, 25), (20, 26), (15, 24)], [(10, 25), (21, 25), (14, 23)], [(9, 26), (21, 26), (15, 24)]][step]
            for x, y in leaves:
                cell.rows(x, y - 1, ".O", "Ov")
            if step in (1, 2):
                cell.rows(15, 26, "yBy")
        cells.append(cell.done())
    kinds = ["peek", "up", "strike"] + (["tight"] if name == "boa" else [])
    cells += [snake(spec, kind) for kind in kinds]
    return sheet(cells, len(cells))


# --- Small fish -----------------------------------------------------------------------------------------------

def fish(cell, x, y, length, tall, back, belly, phase, split=0.55, pointed=1.0):
    """A slim fish swimming right, its tail end at x and its middle on row y."""
    beat = (0.0, 1.0, 0.0, -1.0)[phase]

    def bend(at):
        s = max(0.0, 1.0 - (at - x) / length)
        return beat * s * s * tall * 0.3
    top = [(x, y - 0.14 * tall), (x + 0.2 * length, y - 0.26 * tall), (x + 0.55 * length, y - 0.52 * tall), (x + 0.8 * length, y - 0.42 * tall), (x + length, y - 0.02 * tall * pointed)]
    low = [(x, y + 0.14 * tall), (x + 0.2 * length, y + 0.26 * tall), (x + 0.55 * length, y + 0.5 * tall), (x + 0.8 * length, y + 0.4 * tall), (x + length, y + 0.12 * tall)]
    shape = Body(top, low, back, belly, split, bend)
    cell.lay(shape.paint(cell.part(), lit=0.35), back[-1])
    return shape, round(y + bend(x))


def picua():
    """The barracuda: a pike's body, a jaw that juts out under the snout, dark spots on the flank."""
    cells = []
    for frame in range(5):
        cell = Cell(32, 14)
        phase = (0, 1, 3, 1, 3)[frame]
        shape, tail = fish(cell, 5, 7, 24, 6.4, "zsa", "wC", phase, 0.5)
        fork = [["33...", ".233.", "..223", "..223", ".233.", "33..."], [".3...", ".23..", "..223", "..223", ".33..", "3...."], ["3....", ".33..", "..223", "..223", ".23..", ".3..."]][(0, 1, 0, 2)[phase]]
        cell.rows(1, tail - 3, *_inked(fork, "sad"))
        # Two back fins set far apart, the lower fins, the spots.
        for x, up in ((12, True), (20, True), (13, False), (19, False)):
            high, low = shape.lines(x)
            if up:
                cell.rows(x - 2, math.floor(high) - 1, "a..", "aad")
            else:
                cell.rows(x - 2, math.floor(low), "aad", "a..")
        for x in (10, 14, 17, 21):
            high, low = shape.lines(x)
            cell.dot(x, round(low - 1.6), "d")
        # The head: long, the lower jaw longer, teeth between.
        cell.rows(23, 5, "sss....", "syksaa.", "ssswkwk", ".CCCCCa") if frame < 3 else cell.rows(23, 4, "sss..aa", "sykaaw.", "sssrr..", ".CCw.w.", "...CCCa")
        if frame >= 3:
            cell.spray(*((0, 3 + frame, "w"), (3, 1, "C"), (1, 11, "C")) if frame == 3 else ((1, 2, "w"), (0, 9, "C"), (4, 12, "w")))
        cells.append(cell.done())
    return sheet(cells, 5)


def remora():
    """The sucker fish: the ridged plate on its head, a dark band down its side."""
    cells = []
    for frame in range(4):
        cell = Cell(22, 12)
        clings = frame >= 2
        y = 7 if not clings else 6
        shape, tail = fish(cell, 4, y, 15, 5.0, "add", "sd", (0, 1, 1, 3)[frame], 0.46, 0.4)
        cell.rows(1, tail - 2, *_inked([["33.", ".23", ".22", ".23", "33."], [".3.", ".23", ".22", ".33", "3.."]][frame % 2], "add"))
        for x in range(7, 18):
            high, low = shape.lines(x)
            cell.dot(x, round((high + low) / 2), "n")
        # The plate: pale, ruled across.
        high = math.floor(shape.lines(14)[0])
        cell.rows(12, high - 1, "sDsDsDs", "aaaaaaa") if not clings else cell.rows(12, high - 1, "wDwDwDw", "aaaaaaa")
        cell.dot(17, y, "w")
        cell.dot(18, y, "k")
        cell.rows(10, math.floor(shape.lines(10)[1]), "dd", "d.")
        cells.append(cell.done())
    return sheet(cells, 4)


def agujon():
    """The needlefish: a blue sliver with a beak; it leaps in a bow."""
    cells = []
    for frame in range(4):
        cell = Cell(34, 16)
        if frame < 2:
            spine = [(4, 9 + frame, 1.0), (10, 9, 1.7), (18, 9, 1.8), (23, 9, 0.8)]
            beak = [(24, 9), (31, 9)]
        elif frame == 2:
            spine = [(4, 13, 1.0), (10, 10, 1.7), (17, 6.5, 1.8), (22, 5, 0.8)]
            beak = [(23, 5), (29, 2)]
        else:
            spine = [(4, 9, 1.0), (10, 6, 1.7), (17, 5, 1.8), (22, 7, 0.8)]
            beak = [(23, 8), (29, 12)]
        body = tube(cell.part(), smooth(spine), "lUCw"[:3])
        for x in range(cell.width):
            ys = [y for y in range(cell.height) if body.alpha(x, y)]
            if ys:
                paint.dot(body, x, ys[0], "u")
                paint.dot(body, x, ys[-1], "w")
                for y in ys[1:-1]:
                    paint.dot(body, x, y, "z")
        cell.lay(body)
        paint.line(cell.image, *beak[0], *beak[1], "u")
        cell.dot(math.floor(spine[-1][0]) - 1, math.floor(spine[-1][1]), "k")
        x, y = 1, round(spine[0][1])
        cell.rows(x, y - 2, "u..", ".uu", ".zu", ".u.", "u..") if frame % 2 == 0 else cell.rows(x, y - 2, ".u.", ".uu", ".zu", "u..", "...")
        fx, fy = round(spine[1][0]) - 1, round(spine[1][1])
        cell.rows(fx, fy - 3, "u.", "uu")
        cell.rows(fx, fy + 2, "u.")
        if frame >= 2:
            cell.spray(*((2, 15, "w"), (6, 14, "C"), (0, 12, "C")) if frame == 2 else ((5, 14, "C"), (9, 13, "w"), (3, 12, "w")))
        cells.append(cell.done())
    return sheet(cells, 4)


# --- Four legs ------------------------------------------------------------------------------------------------

def leg(cell, x, top, foot, stride, lift, key, dark, thick=2, back=False):
    """A leg from its joint to its paw: `stride` how far the paw is ahead, `lift` how high it is off the ground."""
    knee_y = round((top + foot) / 2) + (0 if back else 0)
    knee_x = x + (stride // 2 if stride > 0 else -(-stride // 2)) + (-1 if back else (1 if lift else 0))
    paw_x, paw_y = x + stride, foot - lift
    part = cell.part()
    for i in range(thick):
        ink = key if i else dark
        paint.line(part, x + i, top, knee_x + i, knee_y, ink)
        paint.line(part, knee_x + i, knee_y, paw_x + i, paw_y, ink)
    paint.dot(part, paw_x + thick, paw_y, key)
    cell.lay(part)


GAIT = [((2, 0), (-2, 0)), ((0, 0), (0, 2)), ((-2, 0), (2, 0)), ((0, 2), (0, 0))]  # near and far: (stride, lift)

DOG_HEADS = {
    # 1 light, 2 middle, 3 dark, e eye, k nose, r tongue, w teeth, 4 pale
    "stray": {
        "calm": ["...33....", "..3322...", ".332222..", ".332e2222", ".3322222k", "..3222441", "...2244.."],
        "open": ["...33....", "..3322.2k", ".332e2222", ".33222241", ".33222rr.", "..32222r.", "...22444."],
        "low": ["..33.....", ".33222...", ".332e222.", ".3322222k", "..322444.", "...244..."],
        "sleep": ["..33.....", ".33222...", ".332kk22.", ".3322222k", "..344444."],
    },
    "wild": {
        "calm": ["..3......", "..33.3...", "..3233...", ".32222...", ".322y22..", ".3222222k", "..322244.", "...244..."],
        "open": ["..3......", ".3233....", ".32222.2k", ".322y2224", ".3222wrw.", "..3222w..", "...22444."],
        "low": [".33......", "..3323...", ".32222...", ".322y222.", ".3222222k", "..32wwww.", "...2444.."],
        "sleep": ["..3.3....", ".32222...", ".322y222.", ".3222222k", "..344444."],
        "shut": [".33......", "..3333...", ".322kk22.", ".3222222k", "..344444."],
        "cowed": ["333......", "..3322...", ".322y22..", ".3222222k", "..322244.", "...244..."],
        "chew": [".33......", "..3323...", ".322k22..", ".3322222.", "..322222k", "..3.2224.", "....244.."],
        "bite": [".33......", "..3323...", ".322k22..", ".3322222.", "..3.2222k", "...322ww.", "....r44.."],
    },
}
DOGS = {
    "stray_dog": {"head": "stray", "ramp": "5t6B", "far": "B", "belly": 1.0, "lean": 0.0, "patch": None, "tail": "up"},
    "perro_jibaro": {"head": "wild", "ramp": "3Bbp", "far": "p", "belly": 0.72, "lean": 1.0, "patch": "D", "tail": "low"},
    # Tied to its stake: the dog stands `at` px to the right in a wider cell.
    "fisherman_dog": {"head": "wild", "ramp": "aDqn", "far": "n", "belly": 0.9, "lean": 0.0, "patch": None, "tail": "up", "cell": (52, 26), "at": 14},
}


def _head(cell, rows, x, y, ramp, line):
    ink = {"1": ramp[0], "2": ramp[1], "3": ramp[2], "4": ramp[0], "e": "k"}
    part = cell.part()
    paint.stamp(part, ["".join(ink.get(c, c) for c in row) for row in rows], x, y)
    cell.lay(part, line)


def dog(spec, kind, phase=0):
    """A dog facing right: standing, trotting, barking, set to spring, eating, cowed, sitting or lying down."""
    cell = Cell(36, 26)
    ramp, far, ground = spec["ramp"], spec["far"], 24
    wild = spec["tail"] == "low"
    heads = DOG_HEADS[spec["head"]]
    back = ramp[:3]
    if kind in ("lie", "sleep", "calm"):
        breath = 0.7 if phase else 0.0
        top = [(5, 20), (9, 16.6 - breath), (16, 16 - breath), (23, 17), (27, 19)]
        low = [(5, 23.4), (9, 24.4), (16, 24.6), (23, 24.6), (27, 24)]
        cell.lay(Body(top, low, back, ramp[0], 0.8).paint(cell.part(), lit=0.24), ramp[3])
        # The tail lies round, the front paws under the chin.
        cell.lay(tube(cell.part(), smooth([(7, 21, 1.4), (4, 22.5, 1.2), (6, 24, 1.0), (11, 24, 0.9)]), ramp[1:]), ramp[3])
        cell.rows(24, 22, ramp[1] * 8, ramp[0] * 8)
        if spec["patch"]:
            cell.poly([(11, 17), (17, 16.4), (18, 20), (13, 21)], spec["patch"])
        _head(cell, heads["shut" if kind == "calm" else "sleep"], 23, 14 + phase if kind == "lie" else 17 if kind == "calm" else 16, ramp, ramp[3])
        return cell.done()
    if kind == "sit":
        lean = phase
        cell.lay(tube(cell.part(), smooth([(9, 22, 1.3), (6, 23, 1.2), (3, 22 - 2 * phase, 0.9)]), ramp[1:]), ramp[3])
        body = cell.part()
        paint.polygon(body, [(9, 24.5), (8, 20), (11, 15), (17, 10), (22, 10), (23, 15), (20, 20), (19, 24.5)], ramp[1])
        paint.polygon(body, [(9, 19), (12, 14.4), (17, 10), (21, 10), (16, 14), (12, 18)], ramp[0])
        cell.lay(body, ramp[3])
        cell.poly([(9, 24.6), (9, 20), (13, 17.6), (17, 20), (17, 24.6)], ramp[1], ramp[3])
        cell.rows(14, 23, ramp[1] * 5, ramp[0] * 5)
        leg(cell, 20, 16, 24, 0, 0, ramp[1], ramp[2])
        _head(cell, heads["low" if phase else "calm"], 18 + lean, 5 + lean, ramp, ramp[3])
        return cell.done()
    lift = {"stand": 0, "move": (0, 1, 0, 1)[phase], "bark": 1 if phase else 0, "set": -2, "eat": -1, "cowed": -3}[kind]
    lean = spec["lean"]
    front = {"set": 3.2, "bark": -1.0 if phase else 0.0}.get(kind, lean * 0.6)
    chest = 14.8 - lift + front
    rump = 14.4 - (0 if kind == "set" else lift) - (0.6 if kind == "set" else 0)
    near, away = GAIT[phase] if kind == "move" else ((0, 0), (1, 0))
    if kind == "set":
        near, away = (2, 0), (3, 0)
    # The far legs first, in shadow.
    leg(cell, 10, round(rump + 5), ground, (away[0] if kind == "move" else 1), away[1], far, far, back=True)
    leg(cell, 22, round(chest + 5), ground, -away[0] if kind == "move" else away[0], near[1] if kind == "move" else 0, far, far)
    # The tail.
    wag = {"stand": (0, 1, -1)[phase % 3], "move": (0, 1, 0, -1)[phase], "bark": phase, "set": phase, "eat": phase, "cowed": phase}[kind]
    if kind == "cowed":  # tucked under its belly
        tail = [(8, rump + 2, 1.3), (7.6, rump + 6, 1.3), (11, rump + 7.4 - 0.6 * wag, 1.0), (14, rump + 7.6 - wag, 0.8)]
    elif wild:
        tail = [(8, rump + 1.4, 1.3), (5, rump + 4, 1.4), (3.6 + wag * 0.6, rump + 8, 1.0)] if kind != "set" else [(8, rump + 1, 1.3), (4, rump + 1 + wag, 1.4), (1.6, rump + 0.4 + wag, 0.9)]
    else:
        tail = [(8, rump + 1.4, 1.3), (5, rump - 1, 1.3), (3.4 + wag, rump - 5, 1.1), (5.4 + wag, rump - 7, 0.9)]
    cell.lay(tube(cell.part(), smooth(tail), ramp[:3]), ramp[3])
    tuck = spec["belly"]
    top = [(7, rump + 1.4), (10, rump - 0.2), (16, (rump + chest) / 2 + 0.6 * lean), (21, chest - 0.6), (25.5, chest + 0.6)]
    low = [(7, rump + 5.4), (10, rump + 6.6), (15, (rump + chest) / 2 + 6.0 * tuck + 0.6), (21, chest + 7.2), (25.5, chest + 4.6)]
    shape = Body(top, low, back, ramp[0], 0.86)
    cell.lay(shape.paint(cell.part(), lit=0.22), ramp[3])
    if spec["patch"]:
        cell.poly([(12, shape.lines(12)[0]), (18, shape.lines(18)[0]), (17, shape.lines(17)[0] + 3), (13, shape.lines(13)[0] + 3.4)], spec["patch"])
        for x in (17, 19, 21):  # the ribs
            high, low_y = shape.lines(x)
            cell.dot(x, round(high + 0.55 * (low_y - high)), ramp[2])
            cell.dot(x, round(high + 0.7 * (low_y - high)), ramp[2])
    leg(cell, 9, round(rump + 4), ground, near[0] if kind == "move" else -1, near[1], ramp[1], ramp[2], 3, back=True)
    leg(cell, 21, round(chest + 5), ground, -near[0] if kind == "move" else (0 if kind != "set" else 2), away[1] if kind == "move" else 0, ramp[1], ramp[2])
    # The neck and the head.
    drop = (3 if kind != "set" else 1) * lean
    hx, hy = 23, round(chest - 7 + drop)
    if kind == "bark":
        hy -= phase
    if kind == "set":
        hx, hy = 24, round(chest - 4)
    if kind == "cowed":
        hx, hy = 23, round(chest - 3)
    if kind == "eat":  # the head at the ground, its jaw working
        hx, hy = 24, ground - 6 - phase
    cell.poly([(20, chest), (hx + 1.5, hy + 2.4), (hx + 5, hy + 5), (25.8, chest + 4)], ramp[1])
    paint.line(cell.image, 20, math.floor(chest) - 1, hx + 1, hy + 2, ramp[0])
    pose = {"stand": "calm", "move": "calm", "bark": "open" if phase == 0 else "calm", "set": "low", "cowed": "cowed", "eat": "bite" if phase else "chew"}[kind]
    if kind == "bark" and wild:
        pose = "open" if phase else "low"
    _head(cell, heads[pose], hx, hy, ramp, ramp[3])
    return cell.done()


def _tied(cell, spec, slack, taut=False):
    """The stake in the sand and the rope to the dog's neck, laid in front of its wider cell."""
    width, height = spec["cell"]
    image = png.blank(width, height)
    paint.over(image, cell, spec["at"], 0)
    wide = Cell(width, height)
    end = {"lie": (18, 21), "sit": (32, 17), "stand": (35, 17)}[slack]
    if taut:
        rope = [(5, 15), end]
    else:
        rope = [(5, 16), ((5 + end[0]) / 2 - 2, 24), end]
    for a, b in zip(rope, rope[1:]):
        paint.line(wide.image, round(a[0]), round(a[1]), round(b[0]), round(b[1]), "t")
    paint.outline(wide.image, "k")
    paint.over(wide.image, image)
    wide.rows(2, 11, "kkkkk", "k3Bbk", "k3Bbk", "ktttk", "kttBk", "k3Bbk", "k3Bbk", "k3Bbk", "k3Bbk", "k3Bbk", "k3Bbk", "k3Bbk", "kBbbk", "kkkkk")
    if slack == "stand":  # the collar
        wide.rows(35, 14, "rr", "Rr", "rr")
    return wide.image


def dogs(name):
    spec = DOGS[name]
    if name == "fisherman_dog":
        made = [("sleep", 0, "lie", False), ("sleep", 1, "lie", False), ("sit", 0, "sit", False), ("sit", 1, "sit", False), ("stand", 0, "stand", False), ("stand", 1, "stand", False), ("bark", 1, "stand", True), ("bark", 0, "stand", True)]
        return sheet([_tied(dog(spec, kind, phase), spec, slack, taut) for kind, phase, slack, taut in made], 8)
    rest = [dog(spec, "sit", 0), dog(spec, "sit", 1)] if name == "stray_dog" else [dog(spec, "set", 0), dog(spec, "set", 1)]
    lying = "sleep" if name == "stray_dog" else "lie"
    cells = [dog(spec, "stand", i) for i in range(3)] + [dog(spec, "move", i) for i in range(4)] + [dog(spec, "bark", 0), dog(spec, "bark", 1)] + rest + [dog(spec, lying, 0), dog(spec, lying, 1)]
    if name == "perro_jibaro":
        cells += [dog(spec, kind, phase) for kind in ("eat", "calm", "cowed") for phase in (0, 1)]
    return sheet(cells, len(cells))


RODENTS = {
    # "size" stretches the body; the rat is long and low with a bare tail, the hutia round, blunt and clearly bigger.
    "rata": {"cell": (26, 16), "ramp": "sadq", "pale": "s", "skin": "m", "tail": "2", "x": 8, "length": 12, "tall": 7.0, "leg": 2},
    "hutia": {"cell": (32, 24), "ramp": "tBbp", "pale": "6", "skin": "2", "tail": "b", "x": 7, "length": 18, "tall": 12.5, "leg": 3},
}


def rodent(name, kind, phase=0):
    spec = RODENTS[name]
    cell = Cell(*spec["cell"])
    ramp, h, length, x0 = spec["ramp"], spec["tall"], spec["length"], spec["x"]
    rat = name == "rata"
    ground = spec["cell"][1] - 2
    hop = {"move": (0, 1, 1, 0)[phase]}.get(kind, 0)
    squash = {"cower": 0.72, "sleep": 0.8 + 0.06 * phase, "steal": 0.96, "pinch": 1.04}.get(kind, 1.0)
    stretch = 1.0 + ({"move": (0.0, 0.1, 0.0, -0.06)[phase]}.get(kind, 0.0))
    tall, long = h * squash, length * stretch
    flat = kind in ("cower", "sleep")
    foot = ground - hop
    base = foot - (0 if flat else spec["leg"] - 1)
    # The tail: bare and long on the rat, furred and thick on the hutia.
    sway = {"move": (0, 1, 0, -1)[phase], "idle": (0, 1, 0)[phase % 3], "steal": phase * 2, "pinch": 1 - 2 * phase}.get(kind, 0)
    if rat:
        points = [(x0 + 1, base - 1, 0.8), (x0 - 3, base + 0.6 - 0.5 * sway, 0.7), (x0 - 6, base - 1.4 - sway, 0.6)]
        cell.lay(tube(cell.part(), smooth(points), spec["tail"] + "3"))
    else:
        points = [(x0 + 2, base - 2, 1.7), (x0 - 2, base - 0.6, 1.5), (x0 - 5, base - 1.6 - sway, 1.1)]
        cell.lay(tube(cell.part(), smooth(points), "Bbp"), ramp[3])
    if not flat:
        steps = {"move": ((2, -1), (3, -3), (-1, 1), (-2, 2))[phase]}.get(kind, (0, 0))
        thick = 2 if rat else 3
        for x, step in ((x0 + 0.26 * long, steps[1]), (x0 + 0.86 * long, steps[0])):  # the far feet
            cell.rows(round(x) - step, foot - 1, ramp[3] * thick, ramp[3] * (thick + 0))
    top = [(x0 - 0.5, base - 0.3 * tall), (x0 + 0.18 * long, base - 0.78 * tall), (x0 + 0.42 * long, base - tall), (x0 + 0.72 * long, base - 0.86 * tall), (x0 + 0.95 * long, base - 0.66 * tall), (x0 + 1.1 * long, base - 0.5 * tall)]
    low = [(x0 - 0.5, base), (x0 + 0.2 * long, base + 0.8), (x0 + 0.6 * long, base + 0.8), (x0 + 0.95 * long, base - 0.05 * tall), (x0 + 1.1 * long, base - 0.12 * tall)]
    cell.lay(Body(top, low, ramp[:3], spec["pale"], 0.8).paint(cell.part(), lit=0.3), ramp[3])
    if not flat:
        for x, step in ((x0 + 0.18 * long, steps[0]), (x0 + 0.78 * long, steps[1])):  # the near feet
            cell.rows(round(x) + step, foot - 1, ramp[1] * thick + ".", (spec["skin"] if rat else ramp[2]) * (thick + 1))
    if not rat and not flat:
        # The round haunch.
        cx, cy = x0 + 0.24 * long, base - 0.32 * tall
        part = cell.part()
        paint.ellipse(part, cx, cy, 4.2, 4.0, ramp[1])
        paint.ellipse(part, cx - 0.6, cy - 0.8, 2.8, 2.4, ramp[0])
        cell.lay(part, ramp[3])
    # The head: long and pointed on the rat, blunt on the hutia.
    hx, hy = round(x0 + 0.86 * long), round(base - 0.62 * tall)
    if kind == "steal":
        hy += 1
    if kind == "idle" and phase == 1:
        hy -= 1
    if rat:
        head = ["..22...", ".1112..", "1122211", ".222222"] if kind != "pinch" else ["..22...", ".1112..", "1122211", ".2222..", "..2221."]
        _head(cell, ["....."] + head, hx - 2, hy - 2, ramp, ramp[3])
        ear = ["33.", "3m3", ".33"] if kind != "steal" else ["...", "333", ".mm"]
        cell.rows(hx - 2, hy - 3, *[r.replace("3", ramp[2]) for r in ear])
        cell.dot(hx + 2, hy, "k")
        cell.dot(hx + 5, hy + 1, "m")
        if kind == "steal":  # something held in its teeth
            cell.rows(hx + 4, hy + 2 + phase, "TT5", "T55")
        if kind == "pinch":
            cell.dot(hx + 4, hy + 2, "w")
            cell.spray((hx + 7, hy - 1 + phase, "w"), (hx + 7, hy + 2 - phase, "w"))
    else:
        if flat:
            hy += 1
        head = [".112222.", "11222222", "12222222", "12222222", ".2244444", "..24444."]
        _head(cell, head, hx - 1, hy - 2, ramp, ramp[3])
        cell.rows(hx - 2, hy - 4, ".33.", "3223", "33m3") if kind != "cower" else cell.rows(hx - 3, hy - 2, "333.", "3mm3")
        ink = {"3": ramp[3], "2": ramp[1], "m": spec["skin"]}
        ears = [".33.", "3223", "3m23"] if kind != "cower" else ["333.", "3mm3"]
        cell.rows(hx - 2 - (kind == "cower"), hy - (4 if kind != "cower" else 2), *["".join(ink.get(c, c) for c in r) for r in ears])
        if kind == "sleep":
            cell.rows(hx + 3, hy, ramp[3] * 2)
        else:
            cell.dot(hx + 3, hy, "k")
            cell.dot(hx + 3, hy - 1, "w" if kind == "cower" else ramp[0])
        cell.rows(hx + 6, hy, "kk")
    return cell.done()


def rata():
    cells = [rodent("rata", "idle", 0), rodent("rata", "idle", 1)] + [rodent("rata", "move", i) for i in range(4)] + [rodent("rata", "steal", 0), rodent("rata", "steal", 1), rodent("rata", "pinch", 0), rodent("rata", "pinch", 1)]
    return sheet(cells, 10)


def hutia():
    cells = [rodent("hutia", "idle", i) for i in range(3)] + [rodent("hutia", "move", i) for i in range(4)] + [rodent("hutia", kind, i) for kind in ("cower", "sleep") for i in range(2)]
    return sheet(cells, 11)


def iguana_pose(kind, phase=0):
    """A long lizard with a comb of spines, a dewlap and a banded tail twice its body."""
    cell = Cell(36, 20)
    ground = 18
    ramp = "OvVq"
    flat = kind in ("bask", "cower")
    raised = {"idle": (2.0, 3.0)[phase % 2], "move": (1.4, 2.2)[phase % 2], "bay": 4.4}.get(kind, 0.0)
    base = ground - (0.4 if flat else 2)
    sway = {"move": (1.6, -1.6)[phase % 2], "bay": 2.0}.get(kind, 0.0)

    def skin(length, light):
        return "4OV" if int(length) % 5 == 0 else "OvV"
    tail = [(16, base - 2.0, 2.0), (11, base - 0.8 - (2 if kind == "bay" else 0), 1.6), (6, base + 0.2 - abs(sway) * 0.4, 1.2), (1.6, base - 0.8 - sway, 0.7)]
    cell.lay(tube(cell.part(), smooth(tail), skin), ramp[3])
    if not flat:
        step = (2, -2)[phase % 2] if kind == "move" else 0
        cell.rows(16 - step, ground - 2, "q" * 3, "qqqq")
        cell.rows(24 + step, ground - 2, "q" * 3, "qqqq")
    top = [(13, base - 3.4), (17, base - 5.6), (22, base - 6.0 - raised * 0.3), (26, base - 5.4 - raised)]
    low = [(13, base - 0.6), (17, base + 0.6), (22, base + 0.6), (26, base - 1.6 - raised * 0.8)]
    shape = Body(top, low, "OvV", "4O", 0.8)
    cell.lay(shape.paint(cell.part(), lit=0.26), ramp[3])
    for x in range(14, 26, 2):  # the comb
        high = round(shape.lines(x)[0])
        cell.dot(x, high - 1, "4" if x % 4 else "O")
    for x in (16, 19, 22):
        high, low_y = shape.lines(x)
        cell.dot(x, round((high + low_y) / 2), "V")
        cell.dot(x + 1, round((high + low_y) / 2) + 1, "V")
    if not flat:
        cell.rows(14 + step, ground - 3, "vv.", "Ov.", "vvvv")
        cell.rows(22 - step, ground - 3, "vv.", "Ov.", "vvvv")
    else:
        cell.rows(14, ground - 1, "Vvvv")
        cell.rows(24, ground - 1, "vvvO")
    hx, hy = 25, round(base - 7 - raised + (1.4 if flat else 0))
    if kind == "cower":
        hy += 1
    head = {
        "bay": ["..44....", ".OOOOO..", "vOOyOOOO", "vvOkvvv.", "vvvrr...", ".vvvvOO.", "..444..."],
        "bask": [".OOOO...", "vOOOOOO.", "vvkkvvvO", ".4444vv.", "........"],
        "cower": [".OOOO...", "vOykOOO.", "vvvvvvvO", ".4444vv."],
    }.get(kind, [".4OOO...", "vOOyOOO.", "vvOkvvvO", ".vvvvvv.", "..4544..", "..44...."])
    cell.lay(_stamp(cell, head, hx, hy), ramp[3])
    if kind == "bay":  # the dewlap spread wide
        cell.rows(hx + 1, hy + 6, "4644", ".464", "..4.")
    return cell.done()


def _stamp(cell, rows, x, y):
    part = cell.part()
    paint.stamp(part, rows, x, y)
    return part


def iguana():
    return sheet([iguana_pose("idle", 0), iguana_pose("idle", 1), iguana_pose("move", 0), iguana_pose("move", 1), iguana_pose("bask"), iguana_pose("bay"), iguana_pose("cower")], 7)


# --- Birds ----------------------------------------------------------------------------------------------------

def pajarito():
    """The little yellow-breasted warbler: hops and pecks, then flies in quick beats."""
    ink = {"1": "O", "2": "V", "3": "q", "y": "y", "o": "o", "k": "k", "w": "w", "b": "h"}
    stand = ["............", ".....222....", "....22k22...", "....2w2222oo", "...12yyyy...", "..1122yyyy..", ".112233yyy..", "1112333yy...", "11.2333w....", "3....b.b....", ".....b.b...."]
    peck = ["............", "............", "............", ".112222.....", "1122332222..", "1.2333y2k2..", "...33yyy22oo", "....ywyyy...", ".....b.b....", ".....b.b....", "............"]
    cells = []
    for index, rows in enumerate((stand, peck)):
        cell = Cell(18, 18)
        cell.rows(3, 6 if index == 0 else 7, *["".join(ink.get(c, ".") for c in r) for r in rows])
        cells.append(cell.done())
    wings = {
        0: [(7, 10), (3, 5), (2, 1), (6, 2), (10, 6), (11, 10)],
        1: [(7, 10), (3, 8), (0, 5), (5, 5), (9, 7), (11, 10)],
        2: [(7, 9), (4, 12), (3, 16), (7, 15), (10, 12), (11, 9)],
        3: [(7, 9), (3, 11), (1, 14), (6, 13), (10, 11), (11, 9)],
    }
    for phase in range(4):
        cell = Cell(18, 18)
        # The far wing, a sliver ahead of the near one.
        tip = wings[phase][2]
        cell.poly([(10, 9), (13, 9), (15 - tip[0] / 3, tip[1] + 1), (12 - tip[0] / 3, tip[1] + 1)], "V")
        body = ["......222...", "1....22k22..", "1122222w22oo", ".1222yyyy...", "...yyyyy....", "....yy......"]
        cell.rows(3, 7 - (1 if phase == 2 else 0), *["".join(ink.get(c, ".") for c in r) for r in body])
        part = cell.part()
        paint.polygon(part, wings[phase], "O")
        paint.polygon(part, [wings[phase][0], wings[phase][1], tip, ((tip[0] + 9) / 2, (tip[1] + 9) / 2)], "V")
        paint.line(part, round((tip[0] + 11) / 2), round((tip[1] + 9) / 2), 10, 9, "w")
        cell.lay(part, "q")
        cells.append(cell.done())
    return sheet(cells, 6)


def frigate(wing, tilt=0, dive=False):
    """The frigatebird: long crooked wings, a forked tail, the red throat and the hooked bill. `wing` 0 up,
    1 level, 2 down, 3 level and swept."""
    cell = Cell(44, 32)
    if dive:
        # Nose down to the right, wings folded back.
        cell.poly([(9, 3), (13, 2), (26, 13), (22, 16)], "n")
        cell.poly([(4, 7 + tilt), (12, 7), (24, 15), (20, 19), (13, 13)], "i")
        body = tube(cell.part(), smooth([(7, 5, 0.8), (14, 10, 1.6), (21, 16, 2.6), (26, 20, 2.2), (29, 23, 1.9)]), "inn")
        cell.lay(body)
        cell.poly([(7, 5), (1, 3 + tilt), (4, 7)], "n")
        cell.poly([(9, 7), (4, 11), (10, 10)], "n")
        cell.poly([(23, 21), (26, 25), (29, 25), (29, 23), (26, 20)], "r")
        cell.dot(29, 22, "w")
        paint.line(cell.image, 31, 24, 36, 29, "s")
        paint.line(cell.image, 31, 25, 35, 29, "a")
        cell.dot(35, 30, "a")
        return cell.done()
    y = 17 + tilt
    near = {
        0: [(25, y), (21, y - 9), (13, y - 15), (6, y - 16), (11, y - 11), (15, y - 5), (17, y + 1)],
        1: [(25, y), (20, y - 5), (12, y - 6), (1, y - 1), (10, y - 2), (15, y + 1), (18, y + 2)],
        2: [(25, y), (20, y + 2), (13, y + 9), (5, y + 12), (14, y + 12), (20, y + 7), (24, y + 3)],
        3: [(25, y), (20, y - 2), (12, y - 1), (2, y + 5), (11, y + 3), (16, y + 3), (21, y + 3)],
    }[wing]
    away = {
        0: [(27, y - 1), (27, y - 9), (32, y - 15), (38, y - 16), (33, y - 9), (31, y - 1)],
        1: [(26, y - 1), (27, y - 7), (33, y - 10), (42, y - 8), (34, y - 6), (31, y - 1)],
        2: [(26, y), (29, y + 5), (35, y + 9), (41, y + 10), (34, y + 4), (31, y - 1)],
        3: [(26, y - 1), (28, y - 5), (34, y - 6), (42, y - 3), (34, y - 3), (31, y - 1)],
    }[wing]
    cell.poly(away, "n")
    # The forked tail, then the body.
    cell.poly([(15, y), (3, y + (4 if wing != 3 else 7)), (10, y + 3), (15, y + 3)], "n")
    cell.poly([(15, y + 1), (6, y + 8), (12, y + 5), (17, y + 3)], "q")
    body = tube(cell.part(), smooth([(14, y + 1.6, 1.0), (20, y + 0.8, 2.6), (27, y - 0.4, 2.7), (32, y - 2, 2.0)]), "inn")
    cell.lay(body)
    part = cell.part()
    paint.polygon(part, near, "i")
    # The long feathers behind the wing's arm are darker; a pale bar crosses the arm.
    trail = near[2:] + [((near[0][0] + near[1][0]) / 2 - 2, (near[0][1] + near[1][1]) / 2 + 1)]
    paint.polygon(part, trail, "n")
    paint.line(part, round(near[1][0]), round(near[1][1]) + 1, round(near[2][0]), round(near[2][1]) + 1, "u")
    cell.lay(part, "k")
    # The red throat, the eye, the long hooked bill.
    cell.poly([(27, y), (28, y + 3.6), (31, y + 4), (33, y + 1), (33, y - 1)], "r")
    cell.dot(29, y + 1, "R")
    cell.dot(32, y - 3, "w")
    cell.rows(34, y - 3, "sssss..", "aaaaass", ".....as")
    return cell.done()


def rabihorcado():
    cells = [frigate(1), frigate(1, 1), frigate(0, 1), frigate(1), frigate(2, -1), frigate(3), frigate(0, dive=True), frigate(0, 1, True)]
    return sheet(cells, 8)


SEABIRDS = {
    # The brown pelican, grey with a pale head and a bill as long as its neck; the booby, dark with a white belly.
    "pelican": {"cell": (44, 32), "body": "EFa", "wing": "FaD", "tips": "q", "belly": "W", "head": "WEF", "stout": 3.4, "neck": True},
    "pajaro_bobo": {"cell": (38, 28), "body": "Bbp", "wing": "Bbp", "tips": "p", "belly": "w", "head": "Bbp", "stout": 2.7, "neck": False},
}


def _bill(cell, name, x, y, drop=0):
    """The bill from (x, y): the pelican's long one with its pouch, or the booby's pale dagger."""
    if name == "pelican":
        cell.poly([(x, y - 1), (x + 13, y + 2.6 + drop), (x + 13, y + 4 + drop), (x + 5, y + 5.4 + drop), (x - 0.4, y + 3)], "o")
        paint.line(cell.image, x, y - 1, x + 12, y + 2 + drop, "t")
        cell.dot(x + 12, y + 3 + drop, "b")
    else:
        cell.poly([(x, y - 1), (x + 7, y + 1.4 + drop), (x, y + 2)], "s")
        paint.line(cell.image, x, y - 1, x + 5, y + drop, "C")


def seabird_stand(name, phase):
    """On its feet on the sand or a post: the neck drawn up, then settled with the bill down."""
    spec = SEABIRDS[name]
    cell = Cell(*spec["cell"])
    ground = spec["cell"][1] - 2
    body, wing, head = spec["body"], spec["wing"], spec["head"]
    r = spec["stout"] + 1.6
    x, y = 16, ground - 4 - r
    for leg_x in (x - 1, x + 3):
        key = "D" if name == "pelican" else "y"
        paint.line(cell.image, leg_x, round(y + r) - 1, leg_x, ground - 1, key)
        cell.rows(leg_x, ground, key * 3)
    cell.poly([(x - 6, y - 1), (x - 13, y + 3), (x - 12, y + 5), (x - 4, y + 3)], spec["tips"])
    cell.lay(tube(cell.part(), smooth([(x - 6, y + 1.4, r * 0.55), (x - 1, y, r * 0.95), (x + 5, y - 0.6, r * 0.9)]), body))
    cell.poly([(x + 1, y + r * 0.35), (x + 9, y - 1), (x + 8, y + r * 0.6), (x + 2, y + r - 0.4)], spec["belly"])
    part = cell.part()
    paint.polygon(part, [(x + 4, y - r * 0.6), (x + 3, y + r * 0.4), (x - 5, y + r * 0.6), (x - 12, y + 4), (x - 6, y - r * 0.5)], wing[1])
    paint.polygon(part, [(x + 4, y - r * 0.6), (x - 6, y - r * 0.5), (x - 9, y + 1), (x + 1, y - r * 0.1)], wing[0])
    for i in range(3):
        paint.line(part, x - 9 + i * 3, round(y + 2), x - 6 + i * 3, round(y + r * 0.5), wing[2])
    cell.lay(part, wing[2])
    down = phase * (2 if name == "pelican" else 1)
    if spec["neck"]:
        neck = [(x + 6, y - 1, 2.6), (x + 8.6, y - 5, 2.0), (x + 7.4, y - 10 + down, 1.9), (x + 9, y - 13 + down, 2.4)]
        hx, hy = x + 9, round(y - 13 + down)
    else:
        neck = [(x + 6, y - 1, 2.8), (x + 8, y - 5 + down, 2.3), (x + 9, y - 7 + down, 2.4)]
        hx, hy = x + 9, round(y - 7 + down)
    cell.lay(tube(cell.part(), smooth(neck), head), wing[2])
    _bill(cell, name, hx + 2, hy, 3 if phase and spec["neck"] else 0)
    cell.dot(hx + 1, hy - 1, "k")
    if not spec["neck"]:
        cell.dot(hx + 1, hy, "C")
    return cell.done()


def seabird_fly(name, wing, tilt=0):
    """On the wing, as the frigatebird: 0 the wings up, 1 level, 2 down, 3 level and swept."""
    spec = SEABIRDS[name]
    cell = Cell(*spec["cell"])
    width = spec["cell"][0]
    k = width / 44
    y = 17 * k + tilt
    r = spec["stout"]
    near = {
        0: [(24, 0), (20, -8), (13, -13), (6, -14), (9, -8), (13, -2), (16, 1)],
        1: [(24, 0), (19, -5), (12, -6), (2, -2), (9, -1), (14, 1), (17, 2)],
        2: [(24, 0), (20, 2), (14, 8), (7, 12), (15, 11), (20, 7), (23, 3)],
        3: [(24, 0), (19, -2), (12, -1), (3, 4), (11, 3), (15, 3), (20, 3)],
    }[wing]
    away = {
        0: [(24, -1), (25, -8), (29, -12), (33, -13), (31, -7), (29, -1)],
        1: [(24, -1), (26, -6), (31, -8), (38, -6), (33, -4), (29, -1)],
        2: [(24, 0), (27, 4), (32, 7), (37, 8), (32, 3), (29, -1)],
        3: [(24, -1), (26, -4), (31, -5), (38, -2), (33, -2), (29, -1)],
    }[wing]
    near, away = ([(x * k, y + dy * k) for x, dy in points] for points in (near, away))
    cell.poly(away, spec["wing"][2])
    cell.poly([(13 * k, y), (4 * k, y - 0.5), (4 * k, y + 3), (14 * k, y + 3)], spec["tips"])
    cell.lay(tube(cell.part(), smooth([(12 * k, y + 1.4, r * 0.5), (19 * k, y + 0.8, r), (26 * k, y, r * 0.95), (30 * k, y - 0.6, r * 0.8)]), spec["body"]))
    cell.poly([(16 * k, y + r * 0.7), (27 * k, y + r * 0.35), (26 * k, y + r), (19 * k, y + r * 1.3)], spec["belly"])
    # The pelican flies with its head drawn back on its shoulders.
    hx, hy = round(30 * k), round(y - (3 if spec["neck"] else 1))
    cell.lay(tube(cell.part(), smooth([(27 * k, y - 0.6, 2.0), (hx, hy, 2.4)]), spec["head"]), spec["wing"][2])
    _bill(cell, name, hx + 2, hy)
    part = cell.part()
    paint.polygon(part, near, spec["wing"][0])
    paint.polygon(part, near[2:] + [((near[0][0] + near[1][0]) / 2 - 2, (near[0][1] + near[1][1]) / 2 + 1)], spec["wing"][1])
    paint.polygon(part, [near[2], near[3], near[4]], spec["tips"])
    cell.lay(part, spec["wing"][2])
    cell.dot(hx + 1, hy, "k")
    return cell.done()


def seabird_dive(name, splash):
    spec = SEABIRDS[name]
    cell = Cell(*spec["cell"])
    cell.poly([(8, 2), (13, 1), (24, 12), (20, 15)], spec["wing"][2])
    cell.lay(tube(cell.part(), smooth([(9, 4, 1.4), (15, 9, 3.0), (21, 14, 3.0), (25, 18, 2.2)]), spec["body"]))
    part = cell.part()
    paint.polygon(part, [(3, 5), (11, 5), (22, 13), (18, 17), (11, 12)], spec["wing"][0])
    paint.polygon(part, [(3, 5), (11, 12), (18, 17), (16, 13), (9, 8)], spec["wing"][1])
    cell.lay(part, spec["wing"][2])
    cell.lay(tube(cell.part(), [(26, 19, 2.3), (27, 20, 2.4)], spec["head"]), spec["wing"][2])
    cell.poly([(27.6, 20), (30, 19.4), (36, 28), (34, 29), (28, 23)], "o")
    paint.line(cell.image, 30, 20, 35, 28, "t")
    cell.dot(27, 19, "k")
    if splash:
        for x, y, key in ((26, 27, "w"), (24, 29, "C"), (28, 29, "w"), (30, 30, "w"), (38, 26, "w"), (40, 28, "C"), (39, 30, "w"), (41, 25, "C"), (22, 27, "C"), (42, 29, "w"), (37, 23, "w"), (25, 24, "w")):
            cell.spray((x, y, key))
    return cell.done()


def pelican():
    return sheet([seabird_stand("pelican", 0), seabird_stand("pelican", 1), seabird_fly("pelican", 0, 1), seabird_fly("pelican", 1), seabird_fly("pelican", 2, -1), seabird_fly("pelican", 3), seabird_dive("pelican", False), seabird_dive("pelican", True)], 8)


def pajaro_bobo():
    return sheet([seabird_stand("pajaro_bobo", 0), seabird_stand("pajaro_bobo", 1), seabird_fly("pajaro_bobo", 0, 1), seabird_fly("pajaro_bobo", 1), seabird_fly("pajaro_bobo", 2, -1), seabird_fly("pajaro_bobo", 3)], 6)


# --- Small stings ---------------------------------------------------------------------------------------------

def alacran():
    """A scorpion: under its stone only the tail shows; bristled it backs out with its claws open."""
    cells = []
    for frame in range(2):
        cell = Cell(24, 18)
        if frame:
            for x, y, r in ((6, 14, 1.0), (4, 11, 0.9), (5, 9, 0.8)):
                paint.ellipse(cell.image, x, y, r, r, "B")
            cell.dot(6, 8, "o")
        part = cell.part()
        paint.polygon(part, [(5, 16.6), (6, 12), (9, 9.4), (14, 9), (18, 11), (19.6, 16.6)], "a")
        paint.polygon(part, [(7, 12), (9, 9.4), (14, 9), (16.6, 10.6), (12, 12), (9, 13)], "s")
        paint.polygon(part, [(5, 16.6), (19.6, 16.6), (18.6, 13), (14, 15), (8, 15.4)], "d")
        cell.lay(part)
        for x, y in ((11, 13), (15, 12), (9, 14)):
            cell.dot(x, y, "d")
        cells.append(cell.done())
    for frame in range(2):
        cell = Cell(24, 18)
        # The stone behind it.
        cell.rows(0, 13, ".aa", "aad", "ddd", "DDD")
        for i, x in enumerate((7, 9, 11, 13)):  # legs
            out = (i + frame) % 2
            paint.line(cell.image, x, 13, x - 1 + out, 16, "b")
        body = tube(cell.part(), smooth([(6, 12.4, 1.8), (10, 12.4, 2.3), (14, 12.4, 1.9)]), "oBb")
        cell.lay(body, "b")
        for x in (8, 10, 12):
            cell.dot(x, 11, "t")
            cell.dot(x, 12, "b")
        lean = frame
        tail = [(5, 11.4, 1.3), (2.8, 8.4, 1.2), (3.6, 4.6, 1.2), (7.4 + lean, 3, 1.1), (10.4 + lean, 4.6 + lean, 0.9)]
        cell.lay(tube(cell.part(), smooth(tail, 4), lambda length, light: "tob" if int(length) % 3 else "Bbb"), "b")
        cell.dot(11 + lean, 6 + lean, "r")
        cell.dot(12 + lean, 7 + lean, "w")
        gap = frame
        cell.rows(15, 8 - gap, "...oo", "..ot.", ".Bt..", "BBtoo") if frame else cell.rows(15, 8, "..oo.", ".ot.o", ".Btto", "BB...")
        cell.rows(15, 13, "BB...", ".Bto.", "..oto", "...o.") if frame else cell.rows(15, 13, "BBtoo", ".Bt..", "..oo.")
        cell.dot(14, 11, "k")
        cells.append(cell.done())
    return sheet(cells, 4)


def hormigas():
    """The fire ants' heap: loose crumbs, the hole on top and ants in a line; stirred up they boil over."""
    cells = []
    for frame in range(4):
        cell = Cell(24, 18)
        part = cell.part()
        paint.polygon(part, [(1, 16.6), (4, 13), (8, 8.6), (11, 6.4), (14, 6.6), (17, 9), (20, 13), (23, 16.6)], "6")
        paint.polygon(part, [(4, 13), (8, 8.6), (11, 6.4), (13, 7), (9, 11), (6, 15), (3, 15.4)], "5")
        paint.polygon(part, [(14, 7), (17, 9), (20, 13), (23, 16.6), (15, 16.6), (17, 13)], "3")
        for i in range(26):
            x, y = 2 + int(paint.noise(i, 1) * 20), 7 + int(paint.noise(i, 2) * 10)
            if part.alpha(x, y):
                paint.dot(part, x, y, "4" if i % 3 == 0 else "3")
        paint.ellipse(part, 12, 8.4, 2.4, 1.2, "p")
        cell.lay(part)
        count = 7 if frame < 2 else 15
        for i in range(count):
            turn = (i / count + frame * 0.07) * 2 * math.pi
            spread = 0.45 + 0.5 * paint.noise(i, 5)
            x = round(12 + math.cos(turn) * 9 * spread)
            y = round(12.4 + math.sin(turn) * 4 * spread)
            if cell.image.alpha(x, y):
                cell.dot(x, y, "r" if i % 2 else "p")
                cell.dot(x + 1, y, "p")
        cell.done()
        if frame >= 2:  # the ones that run out over the sand
            for x, y in ((1, 12), (3, 9), (20, 9), (22, 12), (6, 5), (17, 5)):
                cell.dot(x + (frame % 2), y + (x + frame) % 2, "k")
        cells.append(cell.image)
    return sheet(cells, 4)


def erizos():
    """Three urchins on the rock: a round body with a lit edge in a crown of black spines that lean with the swell."""
    cells = []
    for frame in range(4):
        cell = Cell(26, 20)
        sway = frame % 2
        prick = 1.4 if frame >= 2 else 0.0
        for cx, cy, r, count in ((7, 12.4, 3.0, 11), (19, 13, 2.8, 10), (13, 8.4, 3.4, 12)):
            part = cell.part()
            for i in range(count):
                a = (i + 0.5) / count * 2 * math.pi
                reach = r + 2.2 + (i % 2) * 0.8 + prick * (0.6 + 0.4 * (i % 2))
                x = cx + math.cos(a) * reach + (sway if math.sin(a) > 0.2 else 0)
                y = cy - math.sin(a) * reach * 0.9
                paint.line(part, round(cx), round(cy), math.floor(x), math.floor(y), "k")
            paint.ellipse(part, cx, cy, r + 0.4, r + 0.2, "k")
            paint.ellipse(part, cx, cy, r - 0.5, r - 0.7, "n")
            paint.ellipse(part, cx - 0.4, cy - 0.5, r - 1.1, r - 1.4, "i")
            paint.dot(part, math.floor(cx - 1), math.floor(cy - r + 1), "l")
            paint.dot(part, math.floor(cx), math.floor(cy - r + 1), "l")
            paint.dot(part, math.floor(cx - 2), math.floor(cy - r + 2), "U")
            paint.over(cell.image, part)
        if frame >= 2:
            cell.spray((2, 2 + sway, "w"), (23, 4 - sway, "w"), (18, 1 + sway, "C"))
            for y in range(cell.height):
                for x in range(cell.width):
                    if cell.free.alpha(x, y) and not cell.image.alpha(x, y) and not cell._touched(x, y):
                        cell.image.set(x, y, cell.free.get(x, y))
        cells.append(cell.image)
    return sheet(cells, 4)


MAKERS = {name: (lambda spec=spec: shark(spec)) for name, spec in SHARKS.items()}
MAKERS.update({name: (lambda spec=spec: crocodile(spec)) for name, spec in CROCS.items()})
MAKERS.update({"raya": raya, "morena": morena, "boa": lambda: snakes("boa"), "serpiente": lambda: snakes("serpiente")})
MAKERS.update({"picua": picua, "remora": remora, "agujon": agujon, "stray_dog": lambda: dogs("stray_dog"), "perro_jibaro": lambda: dogs("perro_jibaro"), "fisherman_dog": lambda: dogs("fisherman_dog")})
MAKERS.update({"rata": rata, "hutia": hutia, "iguana": iguana, "pajarito": pajarito, "rabihorcado": rabihorcado, "alacran": alacran, "hormigas": hormigas, "erizos": erizos})
MAKERS.update({"pelican": pelican, "pajaro_bobo": pajaro_bobo})
MAKERS["dolphin_pod"] = dolphin_pod
MAKERS["cachalote"] = cachalote


# --- The frames each animation plays --------------------------------------------------------------------------

# id: (cell, columns, {animation: (frames per second, loops, [cells])}). The names are the creature's states.
_SIDE, _HIT, _AWAY, _NEAR = [0, 1, 2, 3], [4, 5, 6, 7], [8, 9, 10, 11], [12, 13, 14, 15]


def _swimmer(fps):
    out = {"idle": (fps * 0.6, True, _SIDE)}
    for state, speed in (("patrol", 1.0), ("circle", 1.2), ("move", 1.2)):
        for way, cells in (("side", _SIDE), ("up", _AWAY), ("down", _NEAR)):
            out[f"{state}_{way}"] = (fps * speed, True, cells)
    out["strike"] = (8.0, False, _HIT)
    return out


_HIDER = {"idle": (4.0, True, [0, 1, 2, 3]), "hidden": (4.0, True, [0, 1, 2, 3]), "rise": (6.0, False, [4, 5, 6]), "sink": (6.0, False, [5, 4])}
_DOG = {"idle": (3.0, True, [0, 1, 0, 2]), "move": (10.0, True, [3, 4, 5, 6])}
_LIE = [11, 12]
_FLY = [2, 3, 4, 5]
FRAMES = {
    "reef_shark": ((32, 28), 4, _swimmer(5.0)),
    "tiburon_toro": ((40, 36), 4, _swimmer(5.0)),
    "el_tigre": ((72, 52), 4, {"idle": (3.0, True, _SIDE), "idle_up": (3.0, True, _AWAY), "idle_down": (3.0, True, _NEAR), "move_side": (5.0, True, _SIDE), "move_up": (5.0, True, _AWAY), "move_down": (5.0, True, _NEAR), "strike": (8.0, False, _HIT)}),
    "cornuda": ((44, 32), 4, {"idle": (4.0, True, _SIDE), "strike": (6.0, True, _HIT)}),
    "dolphin_pod": ((64, 28), 4, {"swim": (4.0, True, _SIDE)}),
    "cachalote": ((160, 64), 3, {"idle": (1.0, True, [0, 1]), "breathe": (6.0, True, [2, 3, 4, 0]), "dive": (2.0, False, [5, 6, 7, 8])}),
    "cocodrilo": ((56, 28), 5, {"idle": (1.5, True, [0, 1]), "hidden": (1.5, True, [0, 1]), "rise": (2.5, False, [2, 3]), "sink": (6.0, False, [4, 3, 2, 0]), "hold": (6.0, True, [4, 5, 6, 5, 6])}),
    "el_viejo": ((88, 44), 5, {"idle": (1.5, True, [0, 1]), "guard": (1.5, True, [0, 1]), "rise": (3.0, False, [2, 3]), "sink": (6.0, False, [4, 3, 2]), "hunt": (6.0, True, [5, 6, 7, 8]), "return": (5.0, True, [5, 6, 7, 8]), "driven_off": (8.0, True, [5, 6, 7, 8]), "sleep": (1.0, True, [9])}),
    "raya": ((28, 26), 4, {"idle": (1.5, True, [0, 1]), "prick": (4.0, True, [2, 3])}),
    "morena": ((28, 28), 7, _HIDER),
    "serpiente": ((28, 28), 7, _HIDER),
    "boa": ((36, 30), 8, {**_HIDER, "hold": (3.0, True, [7, 5])}),
    "picua": ((32, 14), 5, {"idle": (4.0, True, [0, 1, 0, 2]), "move": (10.0, True, [0, 1, 0, 2]), "dart": (10.0, True, [3, 4]), "bite": (8.0, False, [3, 0])}),
    "remora": ((22, 12), 4, {"idle": (2.0, True, [0, 1]), "cling": (3.0, True, [2, 3])}),
    "agujon": ((34, 16), 4, {"idle": (3.0, True, [0, 1]), "leap": (6.0, True, [2, 3])}),
    "rata": ((26, 16), 10, {"idle": (4.0, True, [0, 0, 1, 0]), "move": (12.0, True, [2, 3, 4, 5]), "steal": (4.0, True, [6, 7]), "pinch": (6.0, True, [8, 9])}),
    "hutia": ((32, 24), 11, {"idle": (3.0, True, [0, 1, 0, 2]), "move": (10.0, True, [3, 4, 5, 6]), "cower": (6.0, True, [7, 8]), "sleep": (1.5, True, [9, 10])}),
    "pajarito": ((18, 18), 6, {"idle": (2.0, True, [0, 1]), "move": (10.0, True, _FLY)}),
    "rabihorcado": ((44, 32), 8, {"idle": (2.0, True, [0, 1]), "move": (7.0, True, _FLY), "watch": (2.0, True, [0, 1]), "flee": (9.0, True, _FLY), "return": (7.0, True, _FLY), "dive": (4.0, True, [6, 7])}),
    "pelican": ((44, 32), 8, {"idle": (2.0, True, [0, 1]), "move": (7.0, True, _FLY), "watch": (7.0, True, _FLY), "flee": (9.0, True, _FLY), "return": (7.0, True, _FLY), "dive": (4.0, True, [6, 7])}),
    "pajaro_bobo": ((38, 28), 6, {"idle": (2.0, True, [0, 1]), "move": (8.0, True, _FLY)}),
    "stray_dog": ((36, 26), 13, {**_DOG, "bark": (6.0, True, [7, 8]), "hungry": (2.0, True, [9, 10]), "sleep": (1.5, True, _LIE)}),
    "perro_jibaro": ((36, 26), 19, {**_DOG, "growl": (6.0, True, [7, 8]), "set": (8.0, True, [9, 10]), "den": (1.5, True, _LIE), "feast": (4.0, True, [13, 14]), "calm": (1.0, True, [15, 16]), "cowed": (3.0, True, [17, 18])}),
    "fisherman_dog": ((52, 26), 8, {"idle": (1.5, True, [0, 1]), "sleep": (1.5, True, [0, 1]), "rustle": (3.0, True, [2, 3]), "alert": (4.0, True, [4, 5]), "swarm": (8.0, True, [6, 7])}),
    "iguana": ((36, 20), 7, {"idle": (3.0, True, [0, 1]), "move": (8.0, True, [2, 3]), "bask": (1.0, True, [4]), "bay": (1.0, True, [5]), "cower": (1.0, True, [6])}),
    "alacran": ((24, 18), 4, {"idle": (3.0, True, [0, 1]), "bristle": (4.0, True, [2, 3])}),
    "hormigas": ((24, 18), 4, {"idle": (1.5, True, [0, 1]), "prick": (6.0, True, [2, 3])}),
    "erizos": ((26, 20), 4, {"idle": (1.5, True, [0, 1]), "prick": (4.0, True, [2, 3])}),
}


# con-dientes: the warnings, bites, deaths and dives, after the cells above.
for _name, _moment in beast_moments.moments(sys.modules[__name__]).items():
    MAKERS[_name], FRAMES[_name] = beast_moments.with_moments(sys.modules[__name__], MAKERS[_name], FRAMES[_name], _moment)


def frames_text(name):
    """The SpriteFrames resource that plays the sheet of `name`, as FRAMES says."""
    (width, height), columns, animations = FRAMES[name]
    used = sorted({cell for _fps, _loop, cells in animations.values() for cell in cells})
    out = ['[gd_resource type="SpriteFrames" format=3]', "", f'[ext_resource type="Texture2D" path="res://assets/art/creatures/{name}.png" id="1_sheet"]', ""]
    for cell in used:
        x, y = cell % columns, cell // columns
        out += [f'[sub_resource type="AtlasTexture" id="AtlasTexture_{x}_{y}"]', 'atlas = ExtResource("1_sheet")', f"region = Rect2({x * width}, {y * height}, {width}, {height})", ""]
    blocks = []
    for animation, (fps, loop, cells) in animations.items():
        frames = "}, {".join(f'\n"duration": 1.0,\n"texture": SubResource("AtlasTexture_{cell % columns}_{cell // columns}")\n' for cell in cells)
        blocks.append(f'{{\n"frames": [{{{frames}}}],\n"loop": {"true" if loop else "false"},\n"name": &"{animation}",\n"speed": {round(fps, 2)}\n}}')
    out += ["[resource]", "animations = [" + ", ".join(blocks) + "]", ""]
    return "\n".join(out)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=pathlib.Path, default=DEFAULT_OUT)
    parser.add_argument("--frames", type=pathlib.Path, default=None, help="also write <id>_frames.tres here (game/assets/art/creatures)")
    parser.add_argument("--only", default="", help="ids, by commas")
    args = parser.parse_args(argv)
    only = [name for name in args.only.split(",") if name]
    for name, make in MAKERS.items():
        if only and name not in only:
            continue
        image = make()
        (width, height), columns, animations = FRAMES[name]
        last = max(cell for _fps, _loop, cells in animations.values() for cell in cells)
        if image.width != width * columns or image.height % height or last >= columns * (image.height // height):
            raise ValueError(f"{name}: a {image.width}x{image.height} sheet is not {columns} cells of {width}x{height} a row up to cell {last}")
        png.write_png(args.out / f"{name}.png", image)
        if args.frames:
            (args.frames / f"{name}_frames.tres").write_text(frames_text(name), encoding="utf-8", newline="\n")
    print(f"beasts: {len(only or MAKERS)} animals")
    return 0


if __name__ == "__main__":
    sys.exit(main())
