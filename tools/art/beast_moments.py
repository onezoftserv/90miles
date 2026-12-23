"""The animals' moments (con-dientes): the pictures of a warning, a bite, a death and a dive, painted by the
animals' own painter (beasts.py) and laid after the cells its sheets already had. The game takes them by name:
`windup` goes by the warning, `bite` by the bite, `die` is the body as it is thrown and then as it lies, and a
`dive` of four is fold, plunge, splash and out.

`beasts` is handed in, for it is the program that runs: nothing here is run by itself. Standard library only.
"""
import math

import paint
import png


class New:
    """The `index`th cell painted here, whatever number it gets in the sheet."""

    def __init__(self, index):
        self.index = index


def _limb(b, cell, points, key, dark, thick=2):
    """A leg off the ground, bent through its points: joint, knee, paw."""
    part = cell.part()
    for i in range(thick):
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            paint.line(part, round(x0) + i, round(y0), round(x1) + i, round(y1), key if i else dark)
    cell.lay(part)


def _over(image):
    """The picture upside down, a pixel for a pixel."""
    out = png.blank(image.width, image.height)
    for y in range(image.height):
        for x in range(image.width):
            if image.alpha(x, y):
                out.set(x, image.height - 1 - y, image.get(x, y))
    return out


def _moved(image, dx, dy):
    out = png.blank(image.width, image.height)
    for y in range(image.height):
        for x in range(image.width):
            if image.alpha(x, y) and 0 <= x + dx < image.width and 0 <= y + dy < image.height:
                out.set(x + dx, y + dy, image.get(x, y))
    return out


# --- Dogs -----------------------------------------------------------------------------------------------------

_DOG_JAWS = {
    "wide": ["333.......", ".3322.222k", "..322y222.", "3322222w..", ".32222rr..", ".3222rr...", "..3222w4..", "...22444.."],
    "shut": ["333.......", ".3322.....", ".3322kk22.", "332222222k", ".322wwwww.", "..32444w..", "...2244..."],
    "dead": ["..33......", ".332222...", "3322k2k22.", "33222k222k", ".32k2k444.", "..224444r."],
    "hurt": ["333.......", ".33222....", "3322kk22k.", ".3222222..", "..322rr...", "..32244..."],
}


def dog_moment(b, spec, kind):
    """A dog in the air with its jaws open, down on what it bit, thrown by a blow, and on its side."""
    cell = b.Cell(36, 26)
    ramp, far, ground = spec["ramp"], spec["far"], 24
    back, wild = ramp[:3], spec["tail"] == "low"
    if kind == "dead":
        # On its side: the back away from us, the legs out straight along the sand, the head flat.
        cell.lay(b.tube(cell.part(), b.smooth([(7, 17, 1.4), (3.6, 18.6, 1.3), (1.4, 21.4, 0.9)]), back), ramp[3])
        for points in ([(12, 19), (13, 21), (12, 23.6)], [(23, 19), (26, 21), (29, 21.6)]):
            _limb(b, cell, points, far, far)
        top = [(6, 16), (9, 13.6), (15, 13.6), (21, 12.8), (26, 15)]
        low = [(6, 19), (9, 20.6), (15, 19.4), (21, 20.8), (26, 19)]
        shape = b.Body(top, low, back, ramp[0], 0.66)
        cell.lay(shape.paint(cell.part(), lit=0.2), ramp[3])
        if spec["patch"]:
            for x in (16, 18, 20):
                paint.line(cell.image, x, 15, x, 18, ramp[2])
        for points in ([(9, 18), (8, 21), (5, 23.6)], [(20, 19), (22, 22), (25, 23.6)]):
            _limb(b, cell, points, ramp[1], ramp[2])
        b._head(cell, _DOG_JAWS["dead"], 25, 14, ramp, ramp[3])
        return cell.done()
    pose = {
        # rump, chest, head, tail, legs: near hind, far hind, near fore, far fore.
        "leap": {
            "rump": (8, 14.6), "chest": (23, 9.6), "head": (24, 3), "jaws": "wide", "tail": [(8, 15, 1.3), (4, 15.6, 1.4), (0.8, 18, 0.9)],
            "hind": [(10, 18), (6, 20), (2, 23)], "hind_far": [(12, 18), (9, 21), (6, 24)], "fore": [(23, 14), (28, 15), (32, 13)], "fore_far": [(22, 15), (26, 18), (30, 17)],
        },
        "snap": {
            "rump": (7, 10.4), "chest": (22, 14.6), "head": (24, 11), "jaws": "shut", "tail": [(7, 11, 1.3), (4, 8.4, 1.4), (1.6, 5.4, 0.9)],
            "hind": [(9, 15), (6, 19), (7, 23.6)], "hind_far": [(11, 15), (9, 19), (11, 23.6)], "fore": [(22, 19), (25, 21), (27, 23.6)], "fore_far": [(20, 19), (22, 21), (23, 23.6)],
        },
        "thrown": {
            "rump": (8, 12.6), "chest": (22, 9.6), "head": (22, 2), "jaws": "hurt", "tail": [(8, 13, 1.3), (4, 15, 1.3), (3, 19, 0.9)],
            "hind": [(10, 17), (13, 20), (11, 23)], "hind_far": [(12, 17), (16, 19), (16, 22)], "fore": [(22, 14), (26, 17), (24, 20)], "fore_far": [(20, 15), (22, 18), (19, 20)],
        },
    }[kind]
    (rx, rump), (cx, chest) = pose["rump"], pose["chest"]
    for name in ("hind_far", "fore_far"):
        _limb(b, cell, pose[name], far, far)
    tail = pose["tail"] if wild or kind == "thrown" else [(rx, rump, 1.3), (rx - 3, rump - 3, 1.2), (rx - 4, rump - 6, 0.9)]
    cell.lay(b.tube(cell.part(), b.smooth(tail), back), ramp[3])
    middle = (rump + chest) / 2
    top = [(rx - 1, rump + 1), (rx + 2, rump - 0.6), ((rx + cx) / 2, middle + 0.4), (cx - 1, chest - 0.8), (cx + 3.4, chest + 0.8)]
    low = [(rx - 1, rump + 5), (rx + 2, rump + 6.2), ((rx + cx) / 2, middle + 6.0 * spec["belly"] + 0.4), (cx - 1, chest + 7.0), (cx + 3.4, chest + 4.4)]
    shape = b.Body(top, low, back, ramp[0], 0.86)
    cell.lay(shape.paint(cell.part(), lit=0.22), ramp[3])
    if spec["patch"]:
        cell.poly([(x, shape.lines(x)[0] + dy) for x, dy in ((12, 0), (18, 0), (17, 3), (13, 3.4))], spec["patch"])
        for x in (17, 19, 21):
            high, low_y = shape.lines(x)
            cell.dot(x, round(high + 0.55 * (low_y - high)), ramp[2])
            cell.dot(x, round(high + 0.7 * (low_y - high)), ramp[2])
    _limb(b, cell, pose["hind"], ramp[1], ramp[2], 3)
    _limb(b, cell, pose["fore"], ramp[1], ramp[2])
    hx, hy = pose["head"]
    cell.poly([(cx - 2, chest), (hx + 1.5, hy + 2), (hx + 5, hy + 6), (cx + 3.6, chest + 4)], ramp[1])
    b._head(cell, _DOG_JAWS[pose["jaws"]], hx, hy, ramp, ramp[3])
    if kind == "snap":
        cell.spray((35, 12, "w"), (35, 21, "w"))
    return cell.done()


# --- Rat, hutia ------------------------------------------------------------------------------------------------

def rat_moment(b, kind, phase=0):
    """The rat with its back up and its teeth out, stretched on its bite, thrown, and on its back."""
    spec = b.RODENTS["rata"]
    ramp, skin = spec["ramp"], spec["skin"]
    cell = b.Cell(*spec["cell"])
    if kind == "dead":
        cell.lay(b.tube(cell.part(), b.smooth([(8, 13, 0.8), (4, 14, 0.7), (1.4, 12.4, 0.6)]), "23"))
        top = [(7, 12.4), (10, 9.8), (15, 9.4), (19, 10.6), (22, 12.6)]
        low = [(7, 13.6), (10, 14.4), (15, 14.6), (19, 14.4), (22, 13.8)]
        cell.lay(b.Body(top, low, spec["pale"] + ramp[0] + ramp[0], ramp[1] + ramp[2], 0.5).paint(cell.part(), lit=0.5), ramp[3])
        for x in (10, 12, 16, 18):  # its feet in the air
            cell.rows(x, 7 if x in (10, 18) else 6, skin, ramp[2], ramp[2])
        b._head(cell, [".222..", "2k2k22", "12k221", "1k2k11", ".111.."], 19, 10, ramp, ramp[3])
        cell.dot(25, 12, "m")
        return cell.done()
    if kind == "thrown":
        cell.lay(b.tube(cell.part(), b.smooth([(8, 9, 0.8), (5, 5.6, 0.7), (2, 6.4, 0.6)]), "23"))
        shape = b.tube(cell.part(), b.smooth([(9, 9.4, 2.4), (13, 7.4, 3.2), (18, 7, 2.4), (21.6, 8.4, 1.4)]), ramp[:3])
        cell.lay(shape, ramp[3])
        for x, y, dx in ((10, 12, -1), (12, 12, 0), (17, 10, 1), (19, 10, 2)):
            paint.line(cell.image, x, y - 1, x + dx, y + 1, ramp[2])
            cell.dot(x + dx, y + 2, skin)
        cell.rows(16, 3, ramp[2] * 2 + ".", ramp[2] + skin + ramp[2])
        cell.rows(19, 7, "k.k", ".k.")
        cell.dot(23, 9, skin)
        return cell.done()
    lunge = kind == "bite"
    if kind == "windup":
        # Back up like a cat's, head low, the lips off the teeth; then it trembles lower.
        tail = [(6, 11, 0.8), (3.4, 9.6 - phase, 0.7), (2.6, 6 - phase, 0.6)]
        spine = [(7, 11.2, 2.0), (10, 8.4 - 0.6 * phase, 3.2), (14, 8.2 - 0.4 * phase, 3.0), (17.6, 10.6, 2.0)]
        hx, hy, jaws = 15, 8, "open"
        feet = ((8, 0), (11, 0), (15, 0), (18, 0))
    else:
        # Stretched out along the ground onto what it bites; phase 1 has the teeth in.
        tail = [(5, 9.6, 0.8), (2, 8, 0.7), (0.8, 5.4, 0.6)]
        spine = [(6, 10, 2.0), (10, 9.4, 2.9), (15, 9.0, 2.7), (19, 8.6, 2.0)]
        hx, hy, jaws = 18, 5 + phase, "shut" if phase else "open"
        feet = ((4, 1), (8, 1), (18, 0), (21, 0))
    cell.lay(b.tube(cell.part(), b.smooth(tail), "23"))
    for x, up in feet[1::2]:
        cell.rows(x, 13 - up, ramp[3] * 2, ramp[3] * 2)
    cell.lay(b.tube(cell.part(), b.smooth(spine), ramp[:3]), ramp[3])
    for x in range(8, 17, 2):  # the hair that stands on its back
        if kind == "windup":
            top = next((y for y in range(16) if cell.image.alpha(x, y)), 8)
            cell.dot(x, top - 1, ramp[1])
    for x, up in feet[0::2]:
        cell.rows(x, 13 - up, ramp[1] * 2 + ".", skin * 3)
    head = {
        "open": ["..22....", ".1112...", "11222211", "11222w1.", ".22rr...", "..222w..", "...221.."],
        "shut": ["..22...", ".1112..", "1122221", "1122222", ".22www.", "..22..."],
    }[jaws]
    b._head(cell, head, hx, hy, ramp, ramp[3])
    cell.rows(hx, hy - 1, ramp[2] * 2, skin + ramp[2])
    cell.dot(hx + 3, hy + 2, "k")
    cell.dot(hx + (7 if jaws == "open" else 6), hy + 2, "m")
    if lunge and phase:
        cell.spray((25, 5, "w"), (25, 13, "w"))
    return cell.done()


def hutia_moment(b, kind):
    """The hutia thrown, and on its back with its round belly up."""
    spec = b.RODENTS["hutia"]
    ramp, skin = spec["ramp"], spec["skin"]
    cell = b.Cell(*spec["cell"])
    if kind == "thrown":
        cell.lay(b.tube(cell.part(), b.smooth([(9, 13, 1.7), (5, 9, 1.5), (4, 5, 1.1)]), "Bbp"), ramp[3])
        for x, dx in ((11, -2), (22, 2)):
            _limb(b, cell, [(x, 16), (x + dx, 20)], ramp[3], ramp[3])
        cell.lay(b.tube(cell.part(), b.smooth([(10, 14, 4.2), (15, 12, 5.4), (21, 11, 4.2)]), ramp[:3]), ramp[3])
        for x, dx in ((14, -1), (19, 2)):
            _limb(b, cell, [(x, 16), (x + dx, 21)], ramp[1], ramp[2])
        b._head(cell, [".112222.", "11222222", "12k2k222", "122k2222", ".2k2k444", "..24444."], 21, 5, ramp, ramp[3])
        cell.rows(20, 3, ".33.".replace("3", ramp[3]), ramp[3] + ramp[1] * 2 + ramp[3], ramp[3] + ramp[1] + skin + ramp[3])
        cell.rows(28, 7, "kk")
        return cell.done()
    cell.lay(b.tube(cell.part(), b.smooth([(8, 20, 1.6), (4, 21, 1.5), (1.4, 20, 1.0)]), "Bbp"), ramp[3])
    top = [(6, 18.4), (9, 13.8), (14, 12.4), (19, 13.2), (24, 17)]
    low = [(6, 20.6), (9, 22.2), (14, 22.8), (19, 22.6), (24, 21.6)]
    cell.lay(b.Body(top, low, spec["pale"] + ramp[0] + ramp[1], ramp[1] + ramp[2], 0.6).paint(cell.part(), lit=0.5), ramp[3])
    for x, bend in ((9, -1), (12, 0), (18, 0), (21, 1)):
        _limb(b, cell, [(x, 14), (x + bend, 10)], ramp[1], ramp[2])
        cell.rows(x + bend, 9, skin * 2)
    b._head(cell, ["..2222..", ".2k2k222", "1222k222", "112k2k44", ".1122444", "..11222."], 22, 17, ramp, ramp[3])
    cell.rows(29, 19, "kk")
    return cell.done()


# --- Iguana ----------------------------------------------------------------------------------------------------

def iguana_moment(b, kind):
    """The iguana with its tail cocked over it, on its bite, letting go, thrown, and on its back."""
    cell = b.Cell(36, 20)
    ramp = "OvVq"

    def skin(length, light):
        return "4OV" if int(length) % 5 == 0 else "OvV"
    if kind == "dead":
        cell.lay(b.tube(cell.part(), b.smooth([(15, 16, 2.0), (10, 16.6, 1.6), (5, 15.6, 1.2), (1, 17, 0.7)]), skin), "q")
        top = [(13, 14.2), (17, 12.2), (22, 12.0), (26, 13.8), (30, 14.4)]
        low = [(13, 17.6), (17, 18.4), (22, 18.6), (26, 18.2), (30, 17.4)]
        cell.lay(b.Body(top, low, "44O", "vV", 0.62).paint(cell.part(), lit=0.5), "q")
        for x, bend in ((15, -2), (18, 0), (23, 0), (26, 2)):
            _limb(b, cell, [(x, 12), (x + bend, 9)], "v", "V")
        cell.rows(28, 13, "4444O.", "4k4kOO", "44kOOO", "Ok4kvv", ".vvvv.")
        return cell.done()
    if kind == "thrown":
        cell.lay(b.tube(cell.part(), b.smooth([(15, 10, 2.0), (10, 12, 1.6), (6, 8, 1.2), (2, 3, 0.7)]), skin), "q")
        for x, dx in ((17, -2), (25, 2)):
            _limb(b, cell, [(x, 11), (x + dx, 16)], "q", "q")
        top = [(13, 8), (17, 5.4), (22, 4.8), (27, 5.4)]
        low = [(13, 11.2), (17, 12), (22, 11.6), (27, 9.4)]
        cell.lay(b.Body(top, low, "OvV", "4O", 0.8).paint(cell.part(), lit=0.26), "q")
        for x, dx in ((15, -3), (22, 3)):
            _limb(b, cell, [(x, 11), (x + dx, 15)], "v", "V")
        cell.lay(b._stamp(cell, [".OOOO...", "vOkOkOO.", "vvkvvvvO", "vkvkrr..", ".vvvOO.."], 25, 3), "q")
        return cell.done()
    lunge = kind != "cocked"
    base, ground = 16, 18
    if lunge:
        tail = [(13, base - 2.4, 2.0), (8, base - 1.4, 1.6), (4, base - 3.4, 1.2), (1, base - 7, 0.7)]
        top = [(10, base - 3.2), (15, base - 5.0), (21, base - 5.4), (26, base - 5.8)]
        low = [(10, base - 0.6), (15, base + 0.4), (21, base + 0.2), (26, base - 2.0)]
        feet = ((9, -2), (22, 2))
    else:
        tail = [(16, base - 2.4, 2.0), (10, base - 3.6, 1.7), (6, base - 8, 1.3), (9, base - 12.6, 0.9), (13, base - 13.4, 0.6)]
        top = [(13, base - 3.4), (17, base - 5.6), (22, base - 6.6), (26, base - 8.2)]
        low = [(13, base - 0.6), (17, base + 0.6), (22, base + 0.6), (26, base - 3.6)]
        feet = ((14, 0), (22, 0))
    cell.lay(b.tube(cell.part(), b.smooth(tail), skin), "q")
    for x, dx in feet:
        cell.rows(x + 3 - dx, ground - 2, "qqq", "qqqq")
    shape = b.Body(top, low, "OvV", "4O", 0.8)
    cell.lay(shape.paint(cell.part(), lit=0.26), "q")
    for x in range(round(top[0][0]) + 1, 26, 2):
        cell.dot(x, round(shape.lines(x)[0]) - 1, "4" if x % 4 else "O")
    for x in (16, 19, 22):
        high, low_y = shape.lines(x)
        cell.dot(x, round((high + low_y) / 2), "V")
        cell.dot(x + 1, round((high + low_y) / 2) + 1, "V")
    for x, dx in feet:
        cell.rows(x + dx, ground - 3, "vv.", "Ov.", "vvvv")
    head, hx, hy = {
        "cocked": (["..44....", ".OOOOO..", "vOOyOOOO", "vvOkvww.", "vvvrr...", ".vvvwOO.", "..444..."], 25, 4),
        "wide": (["..44.....", ".OOOOOO..", "vOOyOOOOO", "vvOkvvww.", "vvvrrr...", "vvvrrr...", ".vvvvwww.", "..vvvOOO."], 26, 7),
        "shut": (["..44.....", ".OOOOO...", "vOOkkOOO.", "vvOvvvvOO", ".vvwwwww.", "..vvvvO.."], 26, 9),
    }[kind]
    cell.lay(b._stamp(cell, head, hx, hy), "q")
    if kind == "cocked":
        cell.rows(hx + 1, hy + 6, "4644", ".464", "..4.")
    return cell.done()


# --- Moray, snakes, crocodiles ----------------------------------------------------------------------------------

def moray_moment(b, kind):
    """The moray out to its neck on its bite, its jaws shut on it, and limp over the rim of its hole."""
    cell = b.Cell(28, 28)

    def skin(length, light):
        return "yOV" if int(length * 1.3) % 5 == 3 and light > -0.3 else "OvV"
    spine, hinge, gape, nose, eye = {
        "wide": ([(9.6, 28, 3.6), (7.6, 21, 3.6), (10, 14.6, 3.4), (15, 12.6, 3.0)], (17, 12.2), 1.05, 0.0, "t"),
        "shut": ([(9.6, 28, 3.6), (7.6, 21.4, 3.6), (10, 15.6, 3.4), (15, 13.8, 3.0)], (17, 13.8), 0.16, -0.08, "t"),
        "dead": ([(11, 28, 3.4), (9.5, 21.6, 3.4), (13, 16.6, 3.2), (17.4, 18.6, 2.8)], (18.4, 20.6), 0.3, -0.9, "k"),
    }[kind]
    b._hole(cell, 12.5, 25, 8)
    fin = cell.part()
    b.tube(fin, b.smooth([(x - 1.6, y - 0.6, r) for x, y, r in spine]), "OV")
    cell.lay(fin)
    cell.lay(b.tube(cell.part(), b.smooth(spine), skin), "V")
    for x in range(4, 22):
        for y in range(26, 28):
            if cell.image.alpha(x, y) and not (kind == "dead" and x > 16):
                paint.dot(cell.image, x, y, "a" if y == 26 and 5 < x < 20 else "D")
    b._jaws(cell, hinge, 9, 3.4, gape, nose, "OvV", eye, "w")
    if kind == "wide":
        cell.spray((22, 3, "w"), (25, 4, "C"), (3, 14, "C"), (24, 21, "C"))
    elif kind == "shut":
        cell.spray((27, 9, "w"), (24, 8, "C"), (26, 19, "w"), (3, 16, "C"))
    return cell.done()


def snake_moment(b, name, kind):
    """A snake thrown out of its coils as far as its neck goes, its jaws shut, and limp on them."""
    spec = b.SNAKES[name]
    cell = b.Cell(*spec["cell"])
    skin, line = spec["skin"], spec["line"]
    x, y, wide, tall, r = spec["coil"]
    b.coil(cell, x - 1.5, y, wide, tall, r, skin, line)
    size = spec["head"]
    right = spec["cell"][0] - 1.5 - size
    base = y - r * 1.9
    if kind == "dead":
        spine = [(x - wide * 0.5, base + 2, r * 0.95), (x - wide * 0.1, base - 1.2, r * 0.9), (x + wide * 0.5, base + 1.2, r * 0.85), (x + wide * 0.86, y + 0.4, r * 0.8)]
        gape, nose, eye = 0.35, -0.35, "k"
    else:
        b.coil(cell, x - 2.4, y - r * 1.25, wide * 0.66, tall * 0.8, r * 0.95, skin, line, 5.0)
        up = spec["reach"] * (0.5 if kind == "wide" else 0.36)
        spine = [(x - wide * 0.5, base + 1.5, r * 0.95), (x - wide * 0.4, base - up, r * 0.9), (x + wide * 0.3, base - up * 1.2, r * 0.82), (right, base - up * 0.7, r * 0.8)]
        gape, nose, eye = (1.05, 0.05, spec["eye"]) if kind == "wide" else (0.14, -0.1, spec["eye"])
    points = b.smooth(spine)
    cell.lay(b.tube(cell.part(), points, lambda length, light: skin(length + 1.0, light)), line)
    b._jaws(cell, (points[-1][0] + 1.0, points[-1][1]), size, size * 0.42, gape, nose, spec["scalp"], spec["chin"], eye)
    return cell.done()


def croc_moment(b, spec, kind):
    """A crocodile's eyes shut on the water, thrown with its head up, and belly up."""
    cell = b.Cell(*spec["cell"])
    line, h = spec["line"], spec["tall"]
    if kind == "blink":
        image = b._croc_eyes(spec, 0)
        eye = 2 + spec["tail"] + spec["body"] + round(0.1 * spec["head"])
        big = h > 5
        for y in range(line - 6, line):
            for x in range(eye - 1, eye + 6):
                if image.alpha(x, y) and paint.key_at(image, x, y) == "y":
                    paint.dot(image, x, y, spec["back"][1])
                elif image.alpha(x, y) and paint.key_at(image, x, y) == "k" and 0 < x - eye + 1 < 5 and y > line - (6 if big else 4) and image.alpha(x - 1, y) and image.alpha(x + 1, y):
                    paint.dot(image, x, y, spec["back"][2])
        return image
    if kind == "thrown":
        neck = b.croc_body(cell, spec, line + 0.3 * h, 3, rear=1.2 * h, legs=False)
        b.croc_head(cell, spec, (neck[0], neck[1] - 0.1 * h), 0.5, 0.7)
        x = 2 + spec["tail"]
        cell.spray(*((x + dx, line + dy, key) for dx, dy, key in [(-4, -5, "w"), (3, -7, "C"), (8, -6, "w"), (spec["body"] + 6, -1, "w"), (spec["body"] + 9, 1, "C")]))
        return cell.done()
    # Belly up: its own side turned over about the water, a foot in the air.
    whole = b.Cell(*spec["cell"])
    neck = b.croc_body(whole, spec, line - 0.2 * h, 0, legs=True, curl=0.0)
    b.croc_head(whole, spec, (neck[0], neck[1] - 0.1 * h), 0.1, -0.05)
    turned = _over(whole.image)
    paint.over(cell.image, _moved(turned, 0, 2 * line - spec["cell"][1] + 1))
    return cell.done()


# --- Sharks ------------------------------------------------------------------------------------------------------

def shark_moment(b, spec, kind):
    """A shark thrown on its side by the blow, and belly up on the water."""
    cell, at, middle, tall, lean = b.shark_side(spec, 0 if kind == "thrown" else 1, rise=round(1.5 * spec["stout"]) if kind == "thrown" else 0, tilt=(5.0 if kind == "thrown" else 0.0) * spec["stout"])
    b.shark_fins(cell, spec, at, middle, tall, lean)
    b.shark_face(cell, spec, at, middle, tall, lean)
    line, width = spec["line"], spec["cell"][0]
    if kind == "thrown":
        x0 = round(at(0.3))
        cell.spray(*((x, y, key) for x, y, key in [(width - 3, line - 1, "w"), (width - 6, line - 4, "C"), (x0 - 3, line - 3, "w"), (x0 + 1, line - 5, "C"), (x0 - 6, line, "C"), (width - 9, line - 6, "w")]))
        return cell.done()
    turned = b.Cell(*spec["cell"])
    height = spec["cell"][1]
    # Turned about the middle of its body, which stays where it was.
    shift = round(2 * middle) - height + 1
    paint.over(turned.image, _moved(_over(cell.image), 0, shift))
    x0 = round(at(0.4))
    turned.spray((x0 - 4, line + 1, "C"), (x0 + 6, line + 2, "w"), (round(at(1.0)) + 1, line + 1, "C"))
    return turned.done()


# --- Birds -------------------------------------------------------------------------------------------------------

def _drops(cell, cx, foot, step):
    """The water a dive throws up round (cx, foot): `step` 0 the crown, 1 what still falls."""
    if step == 0:
        ring = [(-9, 0, "C"), (-7, -2, "w"), (-6, -5, "w"), (-4, -1, "w"), (-3, -3, "C"), (4, -3, "w"), (5, -1, "w"), (7, -4, "w"), (8, -1, "C"), (9, -6, "w"), (11, -1, "C"), (0, 1, "w"), (-2, 1, "w"), (3, 1, "w"), (6, 1, "C"), (-6, 1, "C")]
    else:
        ring = [(-6, 0, "C"), (-3, 1, "w"), (1, 0, "C"), (4, 1, "w"), (7, 0, "C"), (-1, -3, "w"), (3, -4, "C"), (6, -6, "w")]
    cell.spray(*((cx + dx, foot + dy, key) for dx, dy, key in ring))


def seabird_moment(b, name, kind):
    """The pelican as it folds, half in the water, coming up out of it, thrown, and on its back."""
    spec = b.SEABIRDS[name]
    cell = b.Cell(*spec["cell"])
    wing, body, head = spec["wing"], spec["body"], spec["head"]
    r = spec["stout"]
    if kind == "fold":
        # Over on its nose with its elbows high, about to fall.
        cell.poly([(20, 13), (22, 4), (28, 1), (30, 5), (27, 13)], wing[2])
        cell.poly([(8, 9), (3, 6), (3, 10), (10, 13)], spec["tips"])
        cell.lay(b.tube(cell.part(), b.smooth([(9, 10, 1.6), (16, 12, r), (23, 14, r), (28, 17, 2.4)]), body))
        part = cell.part()
        near = [(24, 13), (20, 4), (12, 1), (5, 3), (12, 7), (15, 14)]
        paint.polygon(part, near, wing[0])
        paint.polygon(part, [(12, 1), (5, 3), (12, 7), (15, 14), (17, 9)], wing[1])
        paint.polygon(part, [(12, 1), (5, 3), (12, 7)], spec["tips"])
        cell.lay(part, wing[2])
        cell.lay(b.tube(cell.part(), [(28, 17, 2.2), (30, 18, 2.4)], head), wing[2])
        cell.poly([(31, 17), (33, 16.4), (42, 23), (41, 25), (32, 21)], "o")
        paint.line(cell.image, 33, 17, 41, 23, "t")
        cell.dot(30, 17, "k")
        return cell.done()
    if kind == "under":
        # Its head and breast are in: the tail, the feet and the wings' ends stand out of the splash.
        cell.poly([(15, 16), (12, 10), (16, 8), (20, 15)], spec["tips"])
        cell.lay(b.tube(cell.part(), b.smooth([(18, 14, 2.4), (21, 19, r), (23, 24, r)]), body))
        part = cell.part()
        paint.polygon(part, [(8, 15), (14, 15), (22, 21), (21, 27), (15, 24)], wing[0])
        paint.polygon(part, [(8, 15), (15, 24), (21, 27), (18, 21)], wing[1])
        cell.lay(part, wing[2])
        cell.poly([(27, 14), (31, 13), (28, 24), (24, 24)], wing[1], wing[2])
        paint.line(cell.image, 19, 13, 17, 9, "D")
        paint.line(cell.image, 22, 13, 22, 9, "D")
        for y in range(26, 32):
            for x in range(cell.width):
                cell.image.set(x, y, (0, 0, 0, 0))
        out = b.Cell(*spec["cell"])
        paint.over(out.image, cell.image)
        _drops(out, 22, 28, 0)
        return out.done()
    if kind == "out":
        image = b.seabird_fly(name, 0, 4)
        out = b.Cell(*spec["cell"])
        paint.over(out.free, image)
        _drops(out, 21, 30, 1)
        flown = out.done()
        paint.over(flown, image)
        return flown
    if kind == "thrown":
        cell.poly([(22, 12), (29, 4), (37, 3), (34, 9), (29, 15)], wing[2])
        cell.poly([(10, 14), (4, 10), (3, 14), (10, 18)], spec["tips"])
        cell.lay(b.tube(cell.part(), b.smooth([(11, 16, 1.8), (18, 15, r), (25, 13, r)]), body))
        part = cell.part()
        paint.polygon(part, [(24, 13), (19, 20), (12, 27), (8, 25), (13, 19), (17, 13)], wing[0])
        paint.polygon(part, [(12, 27), (8, 25), (13, 19), (16, 20)], spec["tips"])
        cell.lay(part, wing[2])
        paint.line(cell.image, 14, 20, 11, 22, "D")
        cell.lay(b.tube(cell.part(), b.smooth([(26, 12, 2.0), (30, 8, 2.0), (28, 5, 2.4)]), head), wing[2])
        cell.poly([(30, 4), (41, 1), (42, 3), (33, 8), (29, 7)], "o")
        paint.line(cell.image, 30, 4, 41, 1, "t")
        cell.rows(27, 4, "k.k", ".k.", "k.k")
        return cell.done()
    # On its back on the sand: feet up, a wing out flat, the long bill along the ground.
    ground = spec["cell"][1] - 2
    cell.poly([(9, ground - 6), (3, ground - 3), (4, ground - 1), (11, ground - 1)], spec["tips"])
    part = cell.part()
    paint.polygon(part, [(12, ground - 3), (17, ground - 6), (22, ground - 2), (17, ground + 0.6), (6, ground + 0.6)], wing[1])
    cell.lay(b.tube(cell.part(), b.smooth([(10, ground - 4, 2.0), (16, ground - 5, r + 1), (22, ground - 4.4, r + 0.4), (27, ground - 2.4, 2.2)]), spec["belly"] + body[0] + body[1]), wing[2])
    cell.lay(part, wing[2])
    for x, dx in ((14, -1), (18, 1)):
        paint.line(cell.image, x, ground - 9, x + dx, ground - 13, "D")
        cell.rows(x + dx - 1, ground - 14, "DDD")
    cell.lay(b.tube(cell.part(), [(27, ground - 2.4, 2.0), (29.4, ground - 2.2, 2.3)], head), wing[2])
    cell.poly([(31, ground - 4), (42, ground - 1.6), (42, ground), (33, ground + 0.4), (30, ground)], "o")
    paint.line(cell.image, 31, ground - 4, 41, ground - 2, "t")
    cell.rows(28, ground - 4, "k.k", ".k.", "k.k")
    return cell.done()


def frigate_moment(b, kind):
    """The frigatebird as it folds, with its bill in the water, coming away, thrown, and on its back."""
    cell = b.Cell(44, 32)
    if kind == "fold":
        cell.poly([(22, 13), (26, 4), (33, 1), (34, 4), (29, 14)], "n")
        cell.poly([(10, 9), (1, 4), (5, 9), (2, 11), (12, 13)], "n")
        cell.lay(b.tube(cell.part(), b.smooth([(9, 10, 1.0), (16, 12, 2.4), (23, 14, 2.6), (28, 17, 2.0)]), "inn"))
        part = cell.part()
        near = [(24, 14), (21, 4), (13, 0.6), (5, 2), (12, 5), (15, 13)]
        paint.polygon(part, near, "i")
        paint.polygon(part, [(13, 0.6), (5, 2), (12, 5), (15, 13), (17, 7)], "n")
        paint.line(part, 21, 5, 13, 2, "u")
        cell.lay(part, "k")
        cell.poly([(24, 15), (26, 20), (30, 20), (30, 17)], "r")
        cell.dot(29, 16, "w")
        paint.line(cell.image, 31, 18, 38, 22, "s")
        paint.line(cell.image, 31, 19, 37, 23, "a")
        cell.dot(37, 24, "a")
        return cell.done()
    if kind == "under":
        # It never wets its wings: it takes the thing off the surface with its bill and its tail high.
        cell.poly([(24, 13), (29, 3), (36, 1), (35, 5), (30, 15)], "n")
        cell.poly([(12, 9), (5, 2), (8, 9), (4, 11), (13, 14)], "n")
        cell.lay(b.tube(cell.part(), b.smooth([(11, 10, 1.0), (18, 14, 2.5), (25, 18, 2.7), (29, 22, 2.0)]), "inn"))
        part = cell.part()
        near = [(25, 17), (21, 7), (13, 2), (6, 1), (13, 8), (16, 16)]
        paint.polygon(part, near, "i")
        paint.polygon(part, [(13, 2), (6, 1), (13, 8), (16, 16), (17, 10)], "n")
        paint.line(part, 21, 8, 13, 3, "u")
        cell.lay(part, "k")
        cell.poly([(24, 20), (26, 25), (30, 25), (30, 22)], "r")
        cell.dot(30, 21, "w")
        paint.line(cell.image, 31, 23, 36, 28, "s")
        paint.line(cell.image, 31, 24, 35, 28, "a")
        out = b.Cell(44, 32)
        paint.over(out.image, cell.image)
        _drops(out, 34, 29, 1)
        return out.done()
    if kind == "out":
        image = b.frigate(0, 3)
        out = b.Cell(44, 32)
        out.spray((38, 23, "w"), (40, 26, "C"), (37, 28, "C"), (35, 25, "w"))
        flown = out.done()
        paint.over(flown, image)
        return flown
    if kind == "thrown":
        cell.poly([(22, 13), (29, 4), (39, 1), (35, 8), (30, 15)], "n")
        cell.poly([(12, 15), (2, 9), (6, 15), (1, 17), (12, 19)], "n")
        cell.lay(b.tube(cell.part(), b.smooth([(11, 17, 1.0), (18, 16, 2.6), (25, 13, 2.6), (29, 9, 2.0)]), "inn"))
        part = cell.part()
        paint.polygon(part, [(24, 15), (20, 22), (12, 29), (5, 30), (12, 21), (17, 15)], "i")
        paint.polygon(part, [(12, 29), (5, 30), (12, 21), (16, 20)], "n")
        cell.lay(part, "k")
        cell.poly([(26, 14), (30, 14), (32, 10), (29, 9)], "r")
        cell.rows(28, 6, "w.w", ".w.")
        cell.rows(31, 7, "ssss", "...a")
        return cell.done()
    ground = 24  # its feet are that high in its cell: it is a bird of the air
    cell.poly([(11, ground - 4), (1, ground - 5), (5, ground - 2), (1, ground), (11, ground)], "n")
    cell.lay(b.tube(cell.part(), b.smooth([(10, ground - 2.6, 1.6), (17, ground - 4, 3.4), (24, ground - 3.6, 2.8), (29, ground - 2, 1.9)]), "uin"), "k")
    part = cell.part()
    paint.polygon(part, [(15, ground - 3), (20, ground - 5), (24, ground - 1), (18, ground + 0.6), (4, ground + 0.6)], "i")
    paint.polygon(part, [(12, ground - 1.6), (17, ground - 1), (16, ground + 0.6), (4, ground + 0.6)], "n")
    cell.lay(part, "k")
    for x in (15, 18):
        paint.line(cell.image, x, ground - 7, x, ground - 9, "D")
        cell.dot(x + 1, ground - 10, "D")
    cell.poly([(24, ground - 6), (28, ground - 7), (30, ground - 4), (25, ground - 3)], "r")
    cell.rows(29, ground - 3, "w.w", ".w.")
    cell.rows(32, ground - 2, "sssss.", "aaaaas", ".....a")
    return cell.done()


# --- Turning --------------------------------------------------------------------------------------------------------

# An animal half way round (del-agua-a-la-balsa): seen from the front, its head already the new way, the rest of it
# short behind. 1 to 4 are its back's ramp, light to dark; the rest are keys. Each stands on its sheet's ground.
_TURNED = {
    "stray_dog": (10, 8, "5t6B", [
        "......33...33...", ".....3223.3223..", "2....321111123..", "22....2k111k2...", ".22...2112112...", "..2..32wwkww23..", "..22..3wwwww3...",
        "..2333323332222.", "..3332221112222.", "..3332221111222.", "...33322111222..", "...33.3221122...", "...33.22..22....", "...33.22..22....",
        "...33.21..21....", "...3..11..11....", "......44..44...."]),
    "perro_jibaro": (10, 8, "3Bbp", [
        "......3......3..", ".....323....323.", ".....3223..3223.", "......21111112..", "..DD..2y1111y2..", ".33DD.32111123..", ".333DD.32kk23...",
        "3333322231132...", "33.3322223322...", "33.33222211222..", "3..33322211222..", "3..3333221122...", "...33.3222222...", "...33.22..22....", "...33.22..22....",
        "...3..32..32....", "......44..44...."]),
    "hutia": (8, 7, "tBbp", [
        "......33....33..", ".....3223..3223.", ".....3211111123.", "..1113k1111k13..", ".11113222222223.", ".1112326662623..", "122223266kk623..",
        "122222326666233.", "32222223333332..", "3322222222222...", "33322222111222..", "3333322211122...", ".33333322222....", "...444.....444..", "..3333....3333..", "..444......444.."]),
    "rata": (8, 6, "sadq", [
        "....mm...mm...", "....mm111mm...", "..11.k111k....", ".11112111k1...", ".122223ss3....", "2.22222mm3....", ".222223333....", "22333322222...", "..mm....mm...."]),
    "iguana": (11, 4, "OvVq", [
        "......4.4.......", ".....41114......", "....2y111y2.....", "....2k111k2.....", "4..122111221....", ".1.12222222.....", "1.4.1444441.....",
        ".411.24442......", "41111.444.1.....", "2211122222222...", "2242211111122.2.", ".2.2242222242.2.", ".22.22222222.22.", "444..........444"]),
    # Old and wide: the snout at us, its teeth over the lip, the eyes on their bumps, the plates of its back behind.
    "el_viejo": (30, 18, "OvVn", [
        "...........3..3...........", "..........232232..........", ".........22222222.........", "........3223223223........", "........2222222222........", ".......322322322322.......",
        "...111..2222222222..111...", "..11yk112222222222111yk1..", "..12yk111111111111111yk2..", ".32221111111111111111222..", ".322211111111111111112233.", "..3221tt1111111111112233..",
        "..32222k11111111k222233...", "..3w22w22w22w22w22w2w33...", "...6ww666w66w666w66ww3....", "...t6666666666666666tt....", ".....tttttttttttttttt....."]),
}


def turned(b, name, cell):
    """The animal `name` in a `cell` of its sheet, from the front as it comes round to the right."""
    x, y, ramp, rows = _TURNED[name]
    painted = b.Cell(*cell)
    painted.rows(x, y, *("".join(ramp[int(key) - 1] if key in "1234" else key for key in row) for row in rows))
    return painted.done()


# --- What each sheet gets ----------------------------------------------------------------------------------------

def moments(b):
    """{id: (the cells, painted when called, {animation: (frames per second, loops, [cells])})}: a number is a cell
    the sheet had, New(i) the i-th of these. A bite and a warning go by the game's own clock, so their speed is
    only what a viewer of the sheet sees."""
    def dogs(name, warns):
        spec = b.DOGS[name]
        kinds = ["leap", "snap"] if warns else []
        out = {"die": (6.0, False, [New(len(kinds)), New(len(kinds) + 1)]), "turn": (12.0, False, [New(len(kinds) + 2)])}
        if warns:
            out.update({"windup": (6.0, False, [9, 10]), "dart": (8.0, True, [New(0)]), "bite": (8.0, False, [New(0), New(1), 10])})
        return (lambda: [dog_moment(b, spec, kind) for kind in kinds + ["thrown", "dead"]] + [turned(b, name, (36, 26))]), out

    def snakes(name):
        return (lambda: [snake_moment(b, name, kind) for kind in ("wide", "shut", "dead")]), {"bite": (8.0, False, [New(0), New(1)]), "die": (6.0, False, [New(1), New(2)])}

    def sharks(name):
        spec = b.SHARKS[name]

        def cells():
            painted = [shark_moment(b, spec, kind) for kind in ("thrown", "over")]
            return [b._drum(cell, i) for i, cell in enumerate(painted)] if spec.get("drum") else painted
        return cells, {"die": (4.0, False, [New(0), New(1)])}

    def crocs(name):
        spec = b.CROCS[name]
        rest = "guard" if spec.get("old") else "hidden"
        blink = (1.5, True, [0, 1, 0, New(0)])
        out = {"idle": blink, rest: blink, "die": (4.0, False, [New(1), New(2)])}
        painted = lambda: [croc_moment(b, spec, kind) for kind in ("blink", "thrown", "over")]
        if not spec.get("old"):
            return painted, out
        # The old one is seen whole while it hunts and swims home; with only its eyes out there is nothing to turn.
        out.update({f"{state}_turn": (12.0, False, [New(3)]) for state in ("hunt", "return")})
        return (lambda: painted() + [turned(b, name, spec["cell"])]), out
    birds = {"dive": (4.0, False, [New(0), 6, New(1), New(2)]), "die": (6.0, False, [New(3), New(4)])}
    kinds = ("fold", "under", "out", "thrown", "dead")
    out = {
        "stray_dog": dogs("stray_dog", False),
        "perro_jibaro": dogs("perro_jibaro", True),
        "rata": (lambda: [rat_moment(b, "windup", 0), rat_moment(b, "windup", 1), rat_moment(b, "bite", 0), rat_moment(b, "bite", 1), rat_moment(b, "thrown"), rat_moment(b, "dead"), turned(b, "rata", (26, 16))], {"turn": (12.0, False, [New(6)]), "windup": (6.0, False, [New(0), New(1)]), "bite": (8.0, False, [New(2), New(3)]), "die": (6.0, False, [New(4), New(5)])}),
        "hutia": (lambda: [hutia_moment(b, "thrown"), hutia_moment(b, "dead"), turned(b, "hutia", (32, 24))], {"turn": (12.0, False, [New(2)]), "die": (6.0, False, [New(0), New(1)])}),
        "iguana": (lambda: [iguana_moment(b, kind) for kind in ("cocked", "wide", "shut", "thrown", "dead")] + [turned(b, "iguana", (36, 20))], {"turn": (12.0, False, [New(5)]), "windup": (6.0, False, [5, New(0)]), "bite": (8.0, False, [New(1), New(2)]), "die": (6.0, False, [New(3), New(4)])}),
        "morena": (lambda: [moray_moment(b, kind) for kind in ("wide", "shut", "dead")], {"bite": (8.0, False, [New(0), New(1)]), "die": (6.0, False, [New(1), New(2)])}),
        "serpiente": snakes("serpiente"),
        "boa": snakes("boa"),
        "pelican": (lambda: [seabird_moment(b, "pelican", kind) for kind in kinds], birds),
        "rabihorcado": (lambda: [frigate_moment(b, kind) for kind in kinds], birds),
    }
    for name in b.SHARKS:
        out[name] = sharks(name)
    for name in b.CROCS:
        out[name] = crocs(name)
    return out


def with_moments(b, make, frames, moment):
    """The painter and the FRAMES entry of a sheet with the moment's cells after its own. A sheet of one row grows
    to the right, any other downward, so every cell keeps its number."""
    (width, height), columns, animations = frames
    painted, new = moment
    rows = max(cell for _fps, _loops, cells in animations.values() for cell in cells) // columns + 1
    count = columns * rows
    more = 1 + max(cell.index for _fps, _loops, cells in new.values() for cell in cells if isinstance(cell, New))
    wide = columns + more if rows == 1 else columns

    def made():
        image, cells = make(), painted()
        if len(cells) != more or (image.width, image.height) != (width * columns, height * rows):
            raise ValueError(f"{len(cells)} cells painted, {more} played, after a {image.width}x{image.height} sheet")
        return b.sheet([_cut(image, i % columns * width, i // columns * height, width, height) for i in range(count)] + cells, wide)
    played = {name: (fps, loops, [count + cell.index if isinstance(cell, New) else cell for cell in cells]) for name, (fps, loops, cells) in new.items()}
    return made, ((width, height), wide, {**animations, **played})


def _cut(image, x0, y0, width, height):
    out = png.blank(width, height)
    for y in range(height):
        for x in range(width):
            if image.alpha(x0 + x, y0 + y):
                out.set(x, y, image.get(x0 + x, y0 + y))
    return out
