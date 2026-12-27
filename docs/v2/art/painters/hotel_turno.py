"""Paints the shift and the shows of `doblando-turno`: the hotel's cap on every head, its rack, the tray and the cup,
the ring of an errand, Yusimí and her calls, El Gran Pepín, the conga and the guard with his coffee.

docs/v2/art/hotel-turno.md says what each picture is for. Run as `python3 -I docs/v2/art/painters/hotel_turno.py`.
Letters are paint.KEYS.
"""
import functools
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import amarillo  # noqa: E402
import animales  # noqa: E402
import balsa  # noqa: E402
import companions  # noqa: E402
import gestures  # noqa: E402
import hotel  # noqa: E402
import hotel_gente  # noqa: E402
import letters  # noqa: E402
import palette  # noqa: E402
import pasajeros  # noqa: E402
import png  # noqa: E402
import poses  # noqa: E402
from paint import RGBA, canvas, dot, key_at, line, mirrored, outline, over, rect, stamp  # noqa: E402

PEOPLE = kit.SHEETS / "people"

# ---- the cap -----------------------------------------------------------------------------------------

## The cap by itself, over a bare head, each facing's rows from row 2 of its cell: a turquoise crown, a white peak and
## two light strokes where a word would be; from behind the strap and the hair over it.
CAP_TOP = 2
CAP = {
    "down": (
        ".............kkkkkk.............",
        "...........kkYXXXXNkk...........",
        "..........kYXXXXXXXNNk..........",
        "..........kXwwwwwwXNNk..........",
        ".........kXXXXXXXXXNNLk.........",
        ".........kXXXwwwwXXNNLk.........",
        ".........kNNNNNNNNNNLLk.........",
        ".........kwwwwwwwwwwCCk.........",
        ".........kkwwwwwwwwCskk.........",
        "...........kkkkkkkkkk...........",
    ),
    "side": (
        "................................",
        "..............kkkkk.............",
        "............kkYXXXNkk...........",
        "...........kYXXXXXXwwk..........",
        "..........kYXXXXXXXXNk..........",
        "..........kXXXXXXXwwNk..........",
        "..........kNNNNNNNNNNkkkk.......",
        "..........kkkkkkkkwwwwwwwk......",
        ".................kkCCCCCskk.....",
        "...................kkkkkk.......",
    ),
    "up": (
        ".............kkkkkk.............",
        "...........kkYXXXXNkk...........",
        "..........kYXXXXXXXNNk..........",
        "..........kXXXXXXXXNNk..........",
        ".........kXXXXXXXXXNNLk.........",
        ".........kXXXXkkkkXNNLk.........",
        ".........kNNNk....kNLLk.........",
        ".........kNNNkNNNLkLLLk.........",
        ".........kkkkkkkkkkkkkk.........",
    ),
}
## The heads a player can have: the pack's eight and the five that are won (Pinta.HAIRS, Pinta.won_parts).
HEADS = tuple(f"hair_{index}" for index in range(8)) + ("hair_barba", "hair_cinta_roja", "hair_espendru",
                                                        "hair_gorra_roja", "hair_yarey")
## The first row where the hair comes out from under it, a facing; and of a head that is a hat, what is under the hat.
HAIR_FROM = {"down": 8, "side": 8, "up": 8}
HATS = ("hair_cinta_roja", "hair_gorra_roja", "hair_yarey")
HAT_HAIR_FROM = {"down": 12, "side": 10, "up": 10}

## An afro does not go under a cap: it comes out as a cloud at the temples and behind. This takes the place of its hair
## (from row 8).
ESPENDRU = {
    "down": (
        "................................",
        "........k..............k........",
        ".......kqk............kqk.......",
        ".......kqqqk........kqqnk.......",
        "......kqDqqn........nqDqnk......",
        "......kqqqqn........nqqqnk......",
        "......knqqnk........knqnnk......",
        ".......knnnk........knnnk.......",
        "........kkk..........kkk........",
    ),
    "side": (
        "................................",
        "........kk......................",
        ".......kqqqqqqqqn...............",
        "......kqDqqqDqqqn...............",
        "......kqqqqqqqnn................",
        "......kqqDqqqnn.................",
        "......knqqqqnn..................",
        ".......knnnnn...................",
        "........kknn....................",
    ),
    "up": (
        "................................",
        "........k..............k........",
        ".......kqkqqqqqqqqqqqqkqk.......",
        ".......kqqDqqqqqDqqqqqqnk.......",
        "......kqDqqqqDqqqqqDqqqqnk......",
        "......kqqqqqqqqqqqqqqqDnnk......",
        "......knqqqDqqqqDqqqqqnnnk......",
        ".......knnqqqqqqqqqqnnnnk.......",
        "........kknnnnnnnnnnnnkk........",
        "..........kkkkkkkkkkkk..........",
    ),
}


def cap(facing):
    image = canvas(kit.CELL, kit.CELL)
    stamp(image, CAP[facing], 0, CAP_TOP)
    return image


def capped_frame(hair, facing):
    """A head's standing frame with the cap on: the hair that hangs lower than its edge, and the cap over it."""
    if hair == "hair_espendru":
        source = canvas(kit.CELL, kit.CELL)
        stamp(source, ESPENDRU[facing], 0, 8)
        return over(source, cap(facing))
    source = kit.pose(kit.part(hair, PEOPLE), facing) if hair else canvas(kit.CELL, kit.CELL)
    out = canvas(kit.CELL, kit.CELL)
    first = (HAT_HAIR_FROM if hair in HATS else HAIR_FROM)[facing]
    for y in range(first, kit.CELL):
        for x in range(kit.CELL):
            # A dark edge with no hair beside it was the edge of what the cap has taken the place of.
            near = ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1))
            by = [key_at(source, x + dx, y + dy) for dx, dy in near if y + dy >= first]
            if by[0] == "n" if hair in HATS else by[0] != "." and any(key not in ".k" for key in by):
                out.set(x, y, source.get(x, y))
    if facing == "up":
        # What is seen of the hair in the gap over the strap.
        for x in range(14, 18):
            colour = source.get(x, 8) if source.alpha(x, 8) and hair not in HATS else source.get(x, 11)
            if colour[3]:
                out.set(x, 8, colour)
    return over(out, cap(facing))


def capped(hair, body="body_man"):
    """A head with the hotel's cap on, as a 320x128 part of its own: it walks, crouches, swims and lies by the rules
    every head follows (companions.sheet_of)."""
    frames = {facing: capped_frame(hair, facing) for facing in poses.FACINGS}
    rims = palette.outline_set(palette.TUNING)
    return companions.sheet_of(frames, "hair_gorra_del_hotel", kit.part(body), rims, (0, 0, 0))


def caps():
    """The thirteen heads with the cap on, each a part of its own beside the head it is made from."""
    for hair in HEADS:
        kit.write(capped(hair), f"{hair}_gorra", PEOPLE)


# ---- people and what they do with their hands --------------------------------------------------------

GESTURES = kit.HERE / "gestures_hotel_turno.txt"
GAME_GESTURES = kit.ROOT / "tools" / "art" / "gestures.txt"
_acts = {}


def acts():
    """(gesture, facing) -> its frames' recipe: the game's with these at their end, as they will be in one file."""
    if not _acts:
        text = "\n".join(path.read_text(encoding="utf-8") for path in (GAME_GESTURES, GESTURES))
        _acts.update({(g.name, g.facing): g.frames for g in gestures.settle(gestures.parse(text))})
    return _acts


## A frame of a gesture asks for the whole dressed person again; it is always the same one.
_dressed = functools.lru_cache(maxsize=None)(kit.person)


class Doing:
    """Somebody by the parts they are put together from (body, skin, outfit, hair, item, cloth), who can take any
    gesture of the game's or of these; `capped` puts the hotel's cap on their head."""

    def __init__(self, body="body_man", skin=1, outfit="", hair="hair_1", item="", cloth=kit.PLAYERS["blue"], cap=False,
                 burnt=False):
        self.who = {"body": body, "skin": skin, "outfit": outfit or OUTFITS[body], "hair": hair, "item": item,
                    "cloth": cloth}
        if cap:
            self.who["hair"] = f"{hair}_gorra"
        self.burnt, self.kept = burnt, {}
        self.sheet = self._done(kit.person(folder=PEOPLE, **self.who))

    def _done(self, image):
        """The guest who fell asleep in the sun, in his colour."""
        if not self.burnt:
            return image
        table = hotel_gente.BURNT.items()
        return kit._swap(image, {png.parse_colour(a)[:3]: png.parse_colour(b)[:3] for a, b in table})

    def pose(self, name="down", frame=0):
        return kit.pose(self.sheet, name, frame)

    def frame(self, gesture, facing="down", index=0):
        key = (gesture, facing, index)
        if key not in self.kept:
            pasajeros.WHO["_turno"] = self.who
            person, kit.person = kit.person, _dressed
            try:
                self.kept[key] = self._done(pasajeros.frame_on("_turno", acts()[gesture, facing][index]))
            finally:
                kit.person = person
        return self.kept[key].copy()


OUTFITS = {"body_man": "outfit_tee_shorts", "body_woman": "outfit_tee_saya"}

# ---- the tray and the cup ----------------------------------------------------------------------------

## The glass on the tray: full of ice; half way; and what gets there if nobody runs.
GLASS = {
    "hielo": (
        "..kkkk..",
        "kkwwCwkk",
        "kwwCwwCk",
        "kCwwsCwk",
        "kzwCzwsk",
        "kMzwwzMk",
        "kMMsCMLk",
        ".kMMMLk.",
        ".kkkkkk.",
    ),
    "a_medias": (
        "........",
        "........",
        "kkkwwkkk",
        "kzwwCwzk",
        "kMCwwCMk",
        "kMMCsMLk",
        "kMMMMMLk",
        ".kMMMLk.",
        ".kkkkkk.",
    ),
    "agua": (
        "........",
        "........",
        "kkkkkkkk",
        "kzzzzzzk",
        "kwwwwwCk",
        "kMMMMMLk",
        "kMMMMLLk",
        ".kMMMLk.",
        ".kkkkkk.",
    ),
}
## The tray is an oval: wide in front of whoever carries it, narrow from the side.
TRAY = {"down": (7, 21), "side": (18, 12), "up": (4, 21)}
TRAY_FOOT = 23
## Where the glass stands on it, on their left: in the middle it would hide a face.
GLASS_ON = {"down": 20, "side": 21, "up": 4}
## A small cup on its saucer, and two breaths of steam over it.
CUP = (
    ".kkkkkkk..",
    ".kbbbbbkk.",
    ".kwwwwCkCk",
    ".kXXXXNkk.",
    "..kwwCk...",
    "kwwwwwwwsk",
    ".kkkkkkkk.",
)
CUP_AT = {"down": (11, 18), "side": (20, 16), "up": (11, 18)}
STEAM = (((4, -2), (3, -3), (4, -5)), ((3, -2), (4, -4), (5, -5)))
## From the front it goes by the face and not over it, and from behind, where the cup is not seen, over a shoulder.
STEAM_BEHIND = (((-2, 0), (-3, -1)), ((-3, 0), (-2, -1)))


def bandeja(state="hielo", facing="down"):
    """The tray with its glass, in the body's own cell. It is held level: it does not rise with the step."""
    image = canvas(kit.CELL, kit.CELL)
    left, wide = TRAY[facing]
    for y, (inset, keys) in enumerate(((1, "wCs"), (0, "CCs"), (0, "XXN"))):
        for x in range(left + 1 + inset, left + wide - 1 - inset):
            dot(image, x, TRAY_FOOT - 3 + y, keys[0 if x < left + 5 else 1 if x < left + wide - 4 else 2])
    outline(image, "k")
    glass = canvas(8, 9)
    stamp(glass, GLASS[state], 0, 0)
    return closed(over(image, glass, GLASS_ON[facing], TRAY_FOOT - 11))


def taza(facing="down", beat=0):
    """The cup on its saucer, in the body's own cell."""
    image = canvas(kit.CELL, kit.CELL)
    x0, y0 = CUP_AT[facing]
    if facing != "up":
        stamp(image, CUP, x0, y0)
    image = closed(image)
    for dx, dy in (STEAM if facing == "side" else STEAM_BEHIND)[beat]:
        dot(image, x0 + dx, y0 + dy, "w")
    return image


def carrying(who, what, facing="down", index=0, beat=0, gesture=""):
    """A frame of somebody with a tray ("hielo", "a_medias", "agua") or the cup ("cafe") in both hands: behind the body
    when they face away."""
    body = who.frame(gesture or ("taza" if what == "cafe" else "bandeja"), facing, index)
    thing = taza(facing, beat) if what == "cafe" else bandeja(what, facing)
    if facing == "up":
        return over(thing, body)
    return over(body, thing)


## Crouched and swimming no gesture has them: the sheet's own cell, with the tray this much lower in it, and the cup, that
## is held, a pixel less. Whoever crouches has set the tray on the ground before their feet, and over it are their mouth
## and their shirt: any higher it is a head on a platter. In the water the tray floats before the chest, a pixel over its
## place, for a body that swims is cut at row WATER of its cell.
LOWER = {"crouch": 7, "swim": -1}
WATER = 19


def carrying_low(who, what, pose="crouch", facing="down", frame=0):
    """Somebody who crouches with the tray or the cup in hand, or swims with the tray, in a cell of 32x36."""
    row = FACINGS.index(facing) * kit.CELL
    column = {"crouch": 6, "swim": 8}[pose] + frame
    body = kit.cut(who.sheet, column * kit.CELL, row, kit.CELL, WATER + 1 if pose == "swim" else kit.CELL)
    if pose == "swim":
        for x in range(kit.CELL):
            if body.alpha(x, WATER):
                dot(body, x, WATER, "w")
    thing, low = (taza(facing), LOWER[pose] - 1) if what == "cafe" else (bandeja(what, facing), LOWER[pose])
    image = canvas(kit.CELL, kit.CELL + 4)
    for picture, y in ((thing, low), (body, 0)) if facing == "up" else ((body, 0), (thing, low)):
        over(image, picture, 0, y)
    return image


# ---- the rack ----------------------------------------------------------------------------------------

## The hat stand in the lobby: white bentwood on three feet, four curled hooks. It was made for four. Its cell is as tall
## as it is, 39 px: one of 40 would open round whoever stands behind it.
RACK = (34, 39)
## The middle of its foot, column and row: it stands on the cell's point.
RACK_FOOT = (17, 37)
RACK_AT = (33, 21)
## A hook of its left side from the pole outwards, and one of its feet.
HOOK = ((-1, 0), (-2, 0), (-3, -1), (-4, -1), (-5, -2), (-6, -3), (-6, -4), (-5, -5))
FOOT = ((-1, 0), (-2, 1), (-3, 2), (-4, 3), (-5, 4), (-6, 5), (-7, 5))
## Where the two caps hang, first one and then the other: across from each other, or it is a pair of scales.
HANG = ((1, 6), (19, 13))
## A cap on a hook, its peak out to the right.
HUNG = (
    "...kkkkk......",
    ".kkYXXXNkk....",
    "kYXXXXXXwwk...",
    "kXXXXXXXXNk...",
    "kXXXXXXwwNk...",
    "kNNNNNNNNNkkk.",
    ".kkkkkkwwwwwwk",
    "......kkCCCsk.",
    "........kkkk..",
)


def stand():
    """The rack with nothing on it."""
    image = canvas(RACK[0], RACK[1] + 1)
    x = RACK_FOOT[0]
    rect(image, x - 1, 6, 1, 31, "w")
    rect(image, x, 6, 1, 31, "s")
    rect(image, x - 1, 24, 2, 2, "X")
    for y in (12, 19):
        for dx, dy in HOOK:
            for side, keys in ((-1, "ws"), (1, "Ca")):
                xx = x + dx if side < 0 else x - 1 - dx
                dot(image, xx, y + dy, keys[0])
                if dx > -6:
                    dot(image, xx, y + dy + 1, keys[1])
    for dx, dy in FOOT:
        for side, keys in ((-1, "ws"), (1, "sa")):
            xx = x + dx if side < 0 else x - 1 - dx
            dot(image, xx, 31 + dy, keys[0])
            dot(image, xx, 32 + dy, keys[1])
    rect(image, x - 1, 36, 1, 3, "w")
    rect(image, x, 36, 1, 3, "s")
    stamp(image, (".YX.", "YXXN", "XXNN", ".NN."), x - 2, 2)
    return kit.cut(outline(image, "n"), 0, 1, *RACK)


def hung(caps=2):
    """The caps that hang on it, alone in the rack's own cell: they are laid over it."""
    image, one = canvas(*RACK), canvas(14, 9)
    stamp(one, HUNG, 0, 0)
    for (left, top), picture in list(zip(HANG, (mirrored(one), one)))[:caps]:
        over(image, picture, left, top)
    return image


def rack(caps=2):
    return over(stand(), hung(caps))


# ---- the conga ---------------------------------------------------------------------------------------

## Whoever goes behind the guard, first to last: hotel_gente's people.
DANCERS = ("cantante", "bongo", "guitarra", "tres", "ella", "el", "toalla", "quemado")
## The guard's road from east of the pool's corner to the boats, and his pace (2.2 tiles a second).
CORNER, LANDING = (19 * 16 + 8, 24 * 16 + 8), 18 * 16
PACE_PX = 2.2 * 16
## How long he stands by the boats, in seconds.
STANDS = 8
## How far behind him the first goes and how far each after the one before: the last is within the 8 tiles.
FIRST, NEXT = 22, 15
## Two by two: each goes this far to one side of the middle of the road, the next to the other.
BESIDE = 5
## While the line meets itself and him on the road back it keeps this far to its right.
KEEPS_RIGHT = 7
## The bend is rounded this far before and after the corner; the turn at the end of the road, this far.
BEND, TURN = 12, 8


def _smooth(share):
    share = max(0.0, min(1.0, share))
    return share * share * (3 - 2 * share)


def place(walked, right, end=LANDING):
    """A point of the conga's road, `walked` px after the corner (before it: less than 0), `right` px to the right of
    whoever walks it, and the way they face. It bends, it turns round at the `end`, it comes back and bends again, and
    nowhere does it jump."""
    if walked < end / 2:
        angle = _smooth((walked + BEND) / (2 * BEND)) * math.pi / 2
        x = CORNER[0] + max(0.0, -walked)
        y = CORNER[1] + max(0.0, walked)
        # Facing west the right hand is north; facing south it is west.
        x, y = x - right * math.sin(angle), y - right * math.cos(angle)
        way = "left" if walked < 0 else "down"
    elif walked < 1.5 * end:
        past = walked - end
        angle = _smooth((past + TURN) / (2 * TURN)) * math.pi
        x = CORNER[0] - right * math.cos(angle)
        y = CORNER[1] + end - abs(past) + right * math.sin(angle)
        way = "down" if past < -TURN / 2 else "right" if past < TURN / 2 else "up"
    else:
        past = walked - 2 * end
        angle = _smooth((past + BEND) / (2 * BEND)) * math.pi / 2
        x = CORNER[0] + max(0.0, past) + right * math.cos(angle)
        y = CORNER[1] + max(0.0, -past) + right * math.sin(angle)
        way = "up" if past < 0 else "right"
    return x, y, way


## From the first of them to the last.
LENGTH = FIRST + NEXT * (len(DANCERS) - 1)


def _passes(led, end):
    """0 to 1: how far to its right the line keeps while it goes by whoever stands at `end`, him among them."""
    return _smooth((led - end) / 24) * _smooth((end + LENGTH + 24 - led) / 24)


def conga_at(led, end=LANDING):
    """Where the eight are when he has walked `led` px since the corner (0 there, 288 by the boats, 576 back at the
    corner, and more when he stands there and they go by him): (who, x, y, way), first to last."""
    apart = max(_passes(led, end), _passes(led, 2 * end))
    found = []
    for index, who in enumerate(DANCERS):
        side = (BESIDE - 3 * apart) * (-1 if index % 2 else 1)
        found.append((who, *place(led - FIRST - NEXT * index, side + KEEPS_RIGHT * apart, end)))
    return found


def at_home(who):
    """Their own place at the show: hotel_gente's."""
    couple = hotel_gente.FLOOR["couple"]
    # The point of the couple is half way between the two.
    pair = {"ella": (couple[0] - 7, couple[1]), "el": (couple[0] + 7, couple[1])}
    return pair.get(who) or hotel_gente.STAGE.get(who) or hotel_gente.FLOOR[who]


def _legs(points, walked):
    """A point `walked` px along straight legs from corner to corner, and the way it faces; None once it is past."""
    for (ax, ay), (bx, by) in zip(points, points[1:]):
        far = math.hypot(bx - ax, by - ay)
        if walked <= far and far:
            share = walked / far
            if abs(bx - ax) > abs(by - ay):
                way = "right" if bx > ax else "left"
            else:
                way = "down" if by > ay else "up"
            return ax + (bx - ax) * share, ay + (by - ay) * share, way
        walked -= far
    return None


def everybody_at(seconds):
    """The eight at any moment, `seconds` after he set off (less than 0 before it): from their places at the show down
    to the road, there as he leaves, the whole trip, and past him home again. Whoever is at home has no way (None)."""
    found, back = [], 2 * LANDING / PACE_PX + STANDS
    for index, who in enumerate(DANCERS):
        x, y = at_home(who)
        if seconds < 0:
            sx, sy, _way = conga_at(0)[index][1:]
            legs = [(x, y), (x, sy), (sx, sy)]
            long = sum(math.hypot(b[0] - a[0], b[1] - a[1]) for a, b in zip(legs, legs[1:]))
            walked = long + seconds * PACE_PX
            found.append((who, *(_legs(legs, walked) if walked > 0 else (x, y, None))))
            continue
        led = round_at(seconds) if seconds < back else 2 * LANDING + (seconds - back) * PACE_PX
        spot = conga_at(led)[index]
        if seconds > back and spot[1] >= x and spot[3] == "right":
            # On the road, below their own place: up to it, from where they turned off.
            turned = turns_off(index)
            low = conga_at(turned)[index][2]
            up = _legs([(x, low), (x, y)], led - turned)
            spot = (who, *(up or (x, y, None)))
        found.append(spot)
    return found


def turns_off(index):
    """How far he has walked, or would have, when a number of the line leaves the paving for their own place."""
    return 2 * LANDING + FIRST + NEXT * index + at_home(DANCERS[index])[0] - CORNER[0]


def holds_on(index, seconds):
    """Whether a number of the line has its hands on whoever goes before: both are in it, from the second he sets off
    until one of the two turns off for home. Without that hands in the air are of somebody who gives up."""
    past = seconds - 2 * LANDING / PACE_PX - STANDS
    led = round_at(seconds) if past < 0 else 2 * LANDING + past * PACE_PX
    return index > 1 and seconds >= 0 and led < min(turns_off(index), turns_off(index - 1))


def round_at(seconds):
    """How far he has walked `seconds` after he set off from the corner: down, 8 s by the boats, and back."""
    down = LANDING / PACE_PX
    if seconds < down:
        return max(0.0, seconds * PACE_PX)
    if seconds < down + STANDS:
        return float(LANDING)
    return min(2.0 * LANDING, LANDING + (seconds - down - STANDS) * PACE_PX)


## Six frames are 1.2 s, a round of the son; his own step is 0.16 s.
CONGA_FPS, STEP_S = 5, 0.16
FACES = {"down": ("down", False), "up": ("up", False), "right": ("side", False), "left": ("side", True)}
_crowd = {}


def dancer(name):
    if name not in _crowd:
        who = dict(hotel_gente.WHO[name])
        _crowd[name] = Doing(who["body"], who["skin"], who["outfit"], who["hair"], who.get("item", ""),
                             who.get("cloth", kit.PLAYERS["blue"]), burnt=name == "quemado")
    return _crowd[name]


## What the first two lead with, held up: her maraca, the cowbell of the man of the bongos; and where the hand that
## holds it is, by facing.
MARACA = (".kkkk.", "kmRRrk", "kRRRrk", ".krrk.", "..Bk..", "..Bk..")
COWBELL = (".kkk..", "kCsak.", "kCsak.", "kCssak", "kssaak", "kkkkkk")
LEADS = {"cantante": MARACA, "bongo": COWBELL}
RAISED = {"down": (25, 8), "side": (27, 7), "up": (7, 8)}
## The guitar and the tres on the backs of the two who go behind them, hung by a strap from the left shoulder to the
## right hip, their strings outwards as they are after one has swung them round: from behind the whole of it, with its
## hole and its bridge; edge on from the side; and from the front the neck over a shoulder. "#", "+" and "*" are the wood,
## its shade and its light rim.
SLUNG = {
    "up": (
        ".kkkk.........",
        "ksBbsk........",
        ".kBbk.........",
        "ksBbsk........",
        ".kkBbk........",
        "..kBbk........",
        "..kkBbk.......",
        "...kBbk.......",
        "...kkBbk......",
        "....kBbkkk....",
        "....kkBb#+k...",
        "....k*nn##+k..",
        "....k*nn##+k..",
        ".....k*##+k...",
        ".....k*##+k...",
        "....k*####+k..",
        "....k*bbb#+k..",
        "....k*####+k..",
        ".....k++++k...",
        "......kkkk....",
    ),
    "side": (
        ".kkkk.",
        ".kBbk.",
        "ksBbk.",
        ".kBbk.",
        "ksBbk.",
        ".kkBk.",
        "..kBk.",
        "..kBk.",
        "..kkkk",
        ".k*#+k",
        ".k*#+k",
        "..k#+k",
        ".k*#+k",
        "k*##+k",
        "k*##+k",
        ".k++k.",
        "..kk..",
    ),
    "down": (
        ".kkkk.",
        "ktBbsk",
        "kBBbk.",
        "ktBbsk",
        ".kBk..",
        ".kBk..",
        ".kBk..",
        "kBk...",
        "kBk...",
    ),
}
SLUNG_AT = {"up": (9, 6), "side": (6, 8), "down": (21, 9)}
WOODS = {"guitarra": ("3", "b", "t"), "tres": ("S", "6", "B")}
## The strap over the shirt, from the shoulder the neck is over.
STRAP = {"up": ((10, 18), (11, 19), (12, 20), (13, 21)),
         "side": ((15, 19), (15, 20), (14, 21), (14, 22)),
         "down": ((19, 18), (18, 19), (17, 20), (16, 21), (15, 22), (14, 23))}


def _slung(name, facing):
    rows, woods = SLUNG[facing], dict(zip("#+*", WOODS[name]))
    return _plain(["".join(woods.get(key, key) for key in row) for row in rows])


def _marks(figure, facing, by):
    """The burnt guest's trunk is still white where his shirt was, in front and behind; the arms of the gesture have been
    drawn over it in the colour of the rest of him."""
    white = [png.parse_colour(text)[:3] for text in ("#ffedde", "#eec39a")]
    reds = [png.parse_colour(text)[:3] for text in hotel_gente.BURNT.values()]
    marks = kit.pose(kit.part("item_marcas", PEOPLE), facing)
    for y in range(18, kit.CELL):
        for x in range(kit.CELL):
            if marks.alpha(x, y) and marks.get(x, y)[:3] in white and figure.get(x + by[0], y + by[1])[:3] in reds:
                figure.set(x + by[0], y + by[1], marks.get(x, y))
                # a trunk that has risen with the step is a row longer under them
                if not marks.alpha(x, y + 1) or marks.get(x, y + 1)[:3] not in white:
                    under = y + by[1] + 1
                    if figure.get(x + by[0], under)[:3] in reds[:-1]:
                        figure.set(x + by[0], under, marks.get(x, y))
    return figure


def _long_dress(figure, index):
    """The singer's from the side: the foot of the step is seen under its hem. Beside the skirt, where the walk of a short
    one has it, it is one hand more."""
    for y, first in ((24, 11), (25, 12), (26, 11), (27, 11)):
        for x in range(kit.CELL):
            if not first <= x <= 18:
                figure.set(x, y, RGBA["."])
    for x in range((1, 2, 0)[index % 3]):
        dot(figure, 20 + x, 28, "3B"[x])
    return figure


def in_line(name, facing, index, holds=True):
    """A frame of one of the eight, in a 32x32 cell: the first two lead, the other six have their hands on whoever goes
    before, or hanging where there is nobody (`holds`); the guitar and the tres are on their players' backs."""
    leads = name in LEADS
    gesture = "guia" if leads else "conga" if holds else "suelta"
    move = acts()[gesture, facing][index]
    figure = dancer(name).frame(gesture, facing, index)
    dx, dy = move.torso
    if name == "quemado":
        figure = _marks(figure, facing, move.torso)
    if leads:
        if name == "cantante" and facing == "side":
            figure = _long_dress(figure, index)
        x, y = RAISED[facing]
        thing = canvas(6, 6)
        stamp(thing, LEADS[name], 0, 0)
        out = canvas(kit.CELL, kit.CELL)
        # The arms are drawn where they are: on the hop the body goes up and what is held does not.
        over(out, mirrored(thing) if facing == "up" else thing, x - 3 + dx, y - 4)
        return closed(over(figure, out))
    if name in WOODS:
        for x, y in STRAP[facing]:
            dot(figure, x + dx, y + dy, "b")
        x, y = SLUNG_AT[facing]
        if facing == "up":
            return closed(over(figure, _slung(name, facing), x + dx, y + dy))
        out = canvas(kit.CELL, kit.CELL)
        over(out, _slung(name, facing), x + dx, y + dy)
        return closed(over(out, figure))
    return closed(figure)


def at_the_show(names, beat):
    """Those of the eight who are at their own places, doing what hotel_gente has them do there; the couple dance with
    each other as soon as both are."""
    found, pair = [], {"ella", "el"} <= set(names)
    for name in names:
        x, y = at_home(name)
        if name in ("guitarra", "tres"):
            image = hotel_gente.strings(name, beat % 4)
        elif name in ("bongo", "toalla", "cantante"):
            paint, many = {"bongo": (hotel_gente.bongos, 4), "toalla": (hotel_gente.with_towel, 4),
                           "cantante": (hotel_gente.singer, 6)}[name]
            image = paint(beat % many)
        elif name == "ella" and pair:
            (x, y), foot = hotel_gente.FLOOR["couple"], hotel_gente.PAIR_FOOT
            found.append(hotel.Thing(hotel_gente.couple(beat % 6), x - foot[0], y - foot[1], y,
                                     shade=("30x6", x, y + 3), who=(x, y, hotel.SOMEBODY)))
            continue
        elif name == "el" and pair:
            continue
        else:
            image = hotel_gente.dancing(name, "down", beat - 2 * (name == "quemado"))
        found.append(hotel_gente.thing(image, x, y))
    return found


def conga(seconds):
    """The eight as Things, `seconds` after he set off from the corner."""
    found, home = [], []
    for index, (name, x, y, way) in enumerate(everybody_at(seconds)):
        if way is None:
            home.append(name)
            continue
        facing, flip = FACES[way]
        beat = (int(seconds * CONGA_FPS) + 3 * (index % 2) - (name == "quemado")) % 6
        figure = in_line(name, facing, beat, holds_on(index, seconds))
        found.append(hotel.person(mirrored(figure) if flip else figure, round(x), round(y), hotel.SOMEBODY))
    return found + at_the_show(home, int(seconds / hotel_gente.FRAME_S))


def guard_step(seconds):
    """The frame of his walk, 0 while he stands."""
    walks = 0 < round_at(seconds) < 2 * LANDING and round_at(seconds) != LANDING
    return int(seconds / STEP_S) % 6 if walks else 0


def guard_at(seconds):
    """Where he is and the way he faces: while he stands by the boats, west over the sand, as every night, and at the
    corner, before and after, the stage."""
    x, y, way = place(round_at(seconds), 0)
    if LANDING / PACE_PX <= seconds < LANDING / PACE_PX + STANDS:
        way = "left"
    elif not 0 <= seconds < 2 * LANDING / PACE_PX + STANDS:
        way = "right"
    return round(x), round(y), way


# ---- on the island -----------------------------------------------------------------------------------

def things(state):
    """What of these stands on the island at `state`: the rack always, with `caps` on it (2); `juego` the frame Yusimí
    is in during the pool's game (what, index); with `show` "mago" the magician in `mago` (what, index) and `humo`, a
    frame of his smoke, beside him; with "conga" the line itself, `conga` seconds after the guard left the corner."""
    x, y = hotel.feet(*RACK_AT)
    found = [hotel.Thing(rack(state.get("caps", 2)), x - RACK_FOOT[0], y - RACK_FOOT[1], y, shade=("23x5", x, y + 1.5))]
    if state.get("juego"):
        found.append(stage_thing(yusimi(*state["juego"])))
    if state.get("show") == "mago":
        found.append(stage_thing(pepin(*state.get("mago", ("espera", 0)))))
        if state.get("humo") is not None:
            found.append(smoke_thing(state["humo"], STAGE_SPOT[0] + GOES, STAGE_SPOT[1]))
    if state.get("show") == "conga" and state.get("conga") is not None:
        found += conga(state["conga"])
    return found


# ---- Yusimí ------------------------------------------------------------------------------------------

YUSIMI = {"body": "body_woman", "skin": 2, "outfit": "outfit_yusimi", "hair": "hair_yusimi",
          "cloth": hotel_gente.TURQUOISE}
## A cell of the two who hold the stage, where in it a body's own 32x32 goes, and the pixel that is their point.
STAGE, STAGE_AT, STAGE_FOOT = (56, 48), (12, 16), (28, 43)
## Her megaphone at her mouth, to the right; it is bigger than her head. Its handle is a picture of its own: on the
## floor it is under it.
MEGAPHONE = (
    "................kkk...",
    ".............kkkNXYk..",
    "...........kkwwNnnnXk.",
    ".........kkwwwwNnnnnXk",
    ".......kkwwwwwwNnnnnXk",
    ".kkkkkkwwwwwwwNnnnnnXk",
    "kddkwwwwwwwwwwNnnDnnXk",
    "kdDkCCCCCCCCCCNnnnnnXk",
    "kdDkCCCCCCCCCCNnnnnnXk",
    "kDDksssCCCCCCCNnnnnnXk",
    ".kkkkkksssCCCCNnnnnnXk",
    ".......kksssCCCNnnnNXk",
    ".........kkkssCNnnnNXk",
    "............kksCNnnNk.",
    "..............kkkNNk..",
    ".................kk...",
)
HANDLE = ("kkkk", "kDak", "kDDk", "kkkk")
## The bird that takes her for what she says she is.
BIRD = (
    "..kkk.....",
    ".kwCsk....",
    "okkCsskkk.",
    "..kCsssaak",
    "..kCCsaaDk",
    "...kksskk.",
    "....oko...",
)


NEXT_TO = ((1, 0), (-1, 0), (0, 1), (0, -1))


def rows_of(rows, line=""):
    """Rows of keys as a picture; closed by the key `line` where the rows leave it open."""
    image = canvas(max(map(len, rows)) + 2, len(rows) + 2)
    stamp(image, rows, 1, 1)
    return outline(image, line) if line else image


def closed(image, open_keys="", line="k"):
    """The picture with a line where a drawing laid over another left the edge of one without any. Closed in black, the
    dark tones that came to its edge are black too: `check.py` wants that of whoever acts."""
    out = image.copy()
    if line == "k":
        for y in range(image.height):
            for x in range(image.width):
                if key_at(image, x, y) in "npq" and any(not image.alpha(x + dx, y + dy) for dx, dy in NEXT_TO
                                                        if 0 <= x + dx < image.width and 0 <= y + dy < image.height):
                    out.set(x, y, RGBA["k"])
    for y in range(image.height):
        for x in range(image.width):
            if image.alpha(x, y) or not (0 < x < image.width - 1 or 0 < y < image.height - 1):
                continue
            by = [key_at(image, x + dx, y + dy) for dx, dy in NEXT_TO]
            if any(key not in ".kn" and key not in open_keys for key in by):
                out.set(x, y, RGBA[line])
    return out


def on_stage(body, over_it=(), under_it=()):
    """A body's 32x32 cell in a stage cell, with things (picture, x, y) in the body's own pixels, over and under it."""
    image = canvas(*STAGE)
    for picture, x, y in under_it:
        over(image, picture, STAGE_AT[0] + x, STAGE_AT[1] + y)
    over(image, body, *STAGE_AT)
    for picture, x, y in over_it:
        over(image, picture, STAGE_AT[0] + x, STAGE_AT[1] + y)
    return closed(image)


def _placed(pictures):
    """Pictures at their places of a body's own pixels, alone in a stage cell."""
    image = canvas(*STAGE)
    for picture, x, y in pictures:
        over(image, picture, STAGE_AT[0] + x, STAGE_AT[1] + y)
    return image


def yusimi(what="espera", index=0):
    """A frame of hers: "espera", "pregona" (to the right), "pregunta" (the megaphone turned round: its big end is at
    her ear and the small one is for whoever answers), "camina", "estatua", "abajo", "aplaude"."""
    who = _stage("yusimi", YUSIMI)
    loud, held = canvas(22, 20), canvas(22, 20)
    stamp(loud, MEGAPHONE, 0, 0)
    stamp(held, HANDLE, 5, 11)
    over(held, loud)
    floor = [(mirrored(loud), -12, 15)]
    if what == "pregona":
        return on_stage(who.frame("pregona", "side", index), [(held, 21, 10 - index)])
    if what == "pregunta":
        return on_stage(who.frame("pregunta", "down", index), [(mirrored(held), 21, 6)])
    if what == "camina":
        return on_stage(who.frame("marcha", "down", index), (), floor)
    if what == "estatua":
        bird = rows_of(BIRD)
        return on_stage(who.frame("estatua", "down", index), [(bird, 10, -6)] if index else [], floor)
    if what == "aplaude" and index:
        # The clap itself, three strokes at each side of her hands.
        claps = [(rows_of(("w..", ".w.", "...", "ww.", "...", ".w.", "w..")), 24, 15)]
        claps.append((mirrored(claps[0][0]), 3, 15))
        return over(on_stage(who.frame(what, "down", index), (), floor), _placed(claps))
    if what in ("abajo", "aplaude"):
        return on_stage(who.frame(what, "down", index), (), floor)
    body = who.pose()
    if index:
        # A blink: her head's part has the eyes, a row higher than the body's, so that there is skin over her smile.
        blink(body, 13, "b")
    return on_stage(body, (), floor)


def blink(body, top, skin):
    """The eyes of a head's own part shut, in the frame that stands: `top` is the row of their lids, in the letter of
    the `skin` round them."""
    for x in (13, 14, 17, 18):
        for y, key in enumerate((skin, "k", skin)):
            body.set(x, top + y, RGBA[key])


def _stage(name, who):
    if name not in _crowd:
        _crowd[name] = Doing(who["body"], who["skin"], who["outfit"], who["hair"], cloth=who["cloth"])
    return _crowd[name]


## The rows of hotel_yusimi.png, top to bottom: what, how many frames.
YUSIMI_ROWS = (("espera", 2), ("pregona", 2), ("pregunta", 2), ("camina", 4), ("estatua", 2), ("abajo", 2),
               ("aplaude", 2))

# ---- El Gran Pepín -----------------------------------------------------------------------------------

PEPIN = {"body": "body_man", "skin": 0, "outfit": "outfit_pepin", "hair": "hair_pepin",
         "cloth": hotel_gente.TURQUOISE}
## The tablecloth, light and in a fold: checks of three pixels, coral and cream.
CHECKS = {"#": ("R", "w"), "+": ("r", "E")}
## His cape behind him from the front, and what of it is on his shoulders; "#" lies in the light and "+" in a fold.
CAPE = (18, (
    "..........############..........",
    ".........##############.........",
    ".........##+########+##.........",
    "........###+########+###........",
    "........##+##########+##........",
    ".......###+##########+###.......",
    ".......##+############+##.......",
    ".......##+############+##.......",
    "......##+##############+##......",
    "......##+##############+##......",
    "......#+################+#......",
    "......#+################+#......",
))
CAPE_SIDE = (17, (
    "...........####.................",
    "..........######................",
    ".........##+####................",
    ".........##+###.................",
    "........##+####.................",
    "........##+###..................",
    ".......###+###..................",
    ".......##+###...................",
    "......###+###...................",
    "......##+###....................",
    ".....###+###....................",
    ".....##+###.....................",
))
SHOULDERS = (18, (
    "..........##.........##.........",
    "...........##.......##..........",
))
SHOULDERS_SIDE = (17, (
    "............####................",
    ".............####...............",
))
## The same cloth held up by a corner, and while it is whisked away.
CURTAIN = (
    "..###############+....",
    ".########+########+##.",
    "########+#########+###",
    "########+########+####",
    "#######+#########+####",
    "#######+########+#####",
    "######+#########+#####",
    "######+########+######",
    "######+########+######",
    "#####+########+#######",
    "#####+########+#######",
    "#####+#######+########",
    "#####+#######+########",
    "####+########+########",
    "####+#######+#########",
    "####+#######+########+",
    "####+######+#########+",
    "###+#######+########+#",
    "###+#######+########+#",
    "###+######+########+##",
    "###+######+########+##",
    "##+#######+#######+###",
    "##+######+########+###",
    ".#+######+#######+###.",
    "..+..####+...####+....",
)
WHISKED = (
    "...........###........",
    ".........#######......",
    "........###+#####.....",
    ".......###+#######....",
    "......###+####+####...",
    ".....###+####+######..",
    "....###+####+########.",
    "...###+####+####+####.",
    "..###+####+####+#####.",
    ".###+####+####+######.",
    "###+####+####+####+##.",
    "##+####+####+####+##..",
    ".#+###+####+####+##...",
    "...##.+###.+###+##....",
    ".......##...###.......",
)

## And where it was let go of, in a heap on the boards.
HEAP = (
    "...##.............",
    "..####+....##+....",
    "..+###++..####+...",
    ".#+####+#+####++..",
    "##+####+##+####+#.",
    "##++###+###+###+##",
    "###+####+##++###+#",
    ".##..#####...###..",
)


## What a stew leaves on a tablecloth: an uneven yellow ring, and round it the cloth that was scrubbed pale.
STAIN = (
    "..www...",
    ".whhtw..",
    "whtSthw.",
    "wttSSthw",
    "whtttthw",
    ".whhthw.",
    "..wwhw..",
    "....w...",
)


def checks(rows, stain=None, at=(0, 0)):
    """Rows of "#" and "+" as the tablecloth; `stain` is where the stew was spilled. `at` moves the checks."""
    image = canvas(max(map(len, rows)) + 2, len(rows) + 2)
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key in CHECKS:
                dot(image, x + 1, y + 1, CHECKS[key][((x + at[0]) // 3 + (y + at[1]) // 3) % 2])
    if stain:
        spot = canvas(image.width, image.height)
        stamp(spot, STAIN, stain[0] - 1, stain[1] - 1)
        for y in range(image.height):
            for x in range(image.width):
                if spot.alpha(x, y) and image.alpha(x, y):
                    image.set(x, y, spot.get(x, y))
    return outline(image, "k")


def _worn(cape, stain=None):
    top, rows = cape
    return checks(rows, stain), -1, top - 1


def bald(what, facing, index):
    """Him without his hat: his moustache stays."""
    return _stage("pepin sin", dict(PEPIN, hair="hair_pepin_sin")).frame(what, facing, index)


def top_hat(lifted=0):
    """His hat by itself, which is all there is of him when nobody goes up and he does it himself: on the boards, and
    `lifted` by the end of a handkerchief that wants to be out."""
    hat = kit.cut(kit.pose(kit.part("hair_pepin", PEOPLE), "down"), 6, 0, 20, 10)
    if not lifted:
        return hat
    image = canvas(20, 10 + lifted)
    over(image, rows_of(("mmw", "Pmw", ".w."), line="k"), 12, 10 + lifted - 5)
    return over(image, hat)


def pepin(what="espera", index=0):
    """A frame of his: "espera", "discurso", "invita", "tapa" (the cloth up at his left, in front of whoever goes),
    "pase", "asombro", "busca", "clama" (to the right), "venia", and "sombrero", his hat and nobody under it."""
    who = _stage("pepin", PEPIN)
    cape, shoulders = _worn(CAPE, (20, 7)), _worn(SHOULDERS)
    if what == "sombrero":
        hat, image = top_hat(3 * index), canvas(*STAGE)
        return over(image, hat, STAGE_FOOT[0] - 10, STAGE_FOOT[1] + 3 - hat.height)
    if what == "espera":
        body = who.pose()
        if index:
            blink(body, 12, "T")
        return on_stage(body, [shoulders], [cape])
    if what in ("discurso", "invita"):
        return on_stage(who.frame(what, "down", index), [shoulders], [cape])
    if what == "tapa":
        return on_stage(who.frame(what, "down", index), [(checks(CURTAIN, (13, 14)), 18 + index, 5)])
    if what == "pase":
        if index:
            return on_stage(who.frame(what, "down", index), [(checks(WHISKED[7:], (12, 1)), 20, 19)])
        return on_stage(who.frame(what, "down", index), [(checks(WHISKED, (13, 6)), 18, -6)])
    if what == "asombro":
        # His hands are at his face: the cloth is on the boards, where whoever it hid was standing.
        return on_stage(bald(what, "down", index), [(top_hat(), 6, (-3, -8)[index]), (checks(HEAP, (3, 2)), 23, 22)])
    if what == "busca":
        return on_stage(who.frame(what, "down", index), [(checks(WHISKED[3:], (13, 4)), 20 + index, 17)])
    if what == "clama":
        return on_stage(who.frame(what, "side", index), [_worn(SHOULDERS_SIDE)], [_worn(CAPE_SIDE, (6, 6))])
    return on_stage(bald(what, "down", index), [shoulders, (top_hat(), 8, 21 + index)], [cape])


PEPIN_ROWS = (("espera", 2), ("discurso", 2), ("invita", 2), ("tapa", 2), ("pase", 2), ("asombro", 2), ("busca", 2),
              ("clama", 2), ("venia", 2), ("sombrero", 2))

# ---- his smoke and his rope --------------------------------------------------------------------------

## A cell of the smoke and the pixel of it that is the point of whoever stands in it.
SMOKE, SMOKE_FOOT = (44, 52), (22, 46)
## The puffs of each frame: x, y, how wide and how tall, from the back to the front. It comes up from the boards, covers
## one person whole, opens in the middle and goes up in pieces that get smaller.
PUFFS = (
    ((12, 43, 6, 4), (32, 43, 6, 4), (19, 41, 6, 5), (27, 42, 6, 4), (16, 45, 7, 3), (28, 46, 7, 3)),
    ((11, 38, 6, 6), (33, 37, 6, 6), (18, 30, 7, 6), (27, 32, 6, 6), (13, 44, 8, 5), (31, 44, 8, 5), (22, 39, 9, 8)),
    ((13, 20, 7, 7), (31, 19, 7, 6), (21, 14, 8, 7), (10, 31, 7, 7), (34, 30, 7, 8), (22, 26, 11, 10), (13, 42, 9, 7),
     (32, 42, 8, 7), (22, 39, 11, 10)),
    ((14, 15, 7, 5), (31, 13, 7, 6), (21, 10, 7, 5), (8, 26, 5, 6), (37, 25, 5, 6), (6, 33, 3, 4), (10, 43, 8, 5),
     (34, 43, 8, 4), (17, 45, 4, 3), (12, 38, 4, 4)),
    ((10, 12, 6, 4), (15, 9, 4, 3), (32, 8, 6, 3), (37, 10, 4, 3), (6, 25, 3, 4), (39, 21, 3, 4), (6, 44, 5, 2)),
    ((9, 6, 4, 2), (13, 5, 3, 2), (35, 3, 4, 2), (4, 20, 2, 3), (40, 15, 2, 2)),
)
## What he forgot in it: a lilac handkerchief with white dots and a white hem that comes down swinging, by frame.
DROPPED = {3: (13, 19), 4: (22, 29), 5: (14, 39)}
KERCHIEF = (
    ("w.........", "wwww......", ".wmmwww...", ".wmmmmmwww", "..wmwmmwPw", "..wmmmPPw.", "...wwwPPw.", "......www."),
    ("....w....", "...wmw...", "..wmmmw..", ".wmwmmmw.", "wmmmmmmmw", ".wmmmwPw.", "..wmPPw..", "...wPw...", "....w...."),
    (".........w", "......wwww", "...wwwmmw.", "wwwmmmmmw.", "wPwmmwmw..", ".wPPmmmw..", ".wPPwww...", ".www......"),
)


def smoke(frame):
    """A frame of the puff: one cloud with one line round it, its lumps told by their lower edge alone. Greys, lighter
    above, and never a white screen."""
    image = canvas(*SMOKE)
    for x, y, wide, tall in PUFFS[frame]:
        for yy in range(SMOKE[1]):
            for xx in range(SMOKE[0]):
                dx, dy = (xx + 0.5 - x) / wide, (yy + 0.5 - y) / tall
                if dx * dx + dy * dy > 1:
                    continue
                light = (dx + 0.22) ** 2 + (dy + 0.28) ** 2
                dot(image, xx, yy, "w" if light < 0.3 else "C" if light < 0.92 else "s")
    outline(image, "a" if frame > 3 else "d")
    if frame in DROPPED:
        x, y = DROPPED[frame]
        over(image, rows_of(KERCHIEF[frame - 3], line="n"), x, y)
    return image


## The coil every rope is, made of four handkerchiefs: each is pinched where it is tied to the next one.
PANUELOS = (
    "................",
    "....kkk.kkk.....",
    "...kRmRkwwwkk...",
    "..kRmRRkwXwwwk..",
    ".kkRRrkkkwwwXk..",
    ".kRRkk...kkwCkk.",
    ".kRrk......kkyk.",
    ".kRmk......kyyk.",
    ".krRkkk...kyyyk.",
    "..kkmmkkkkyyok..",
    "...km1mmmkkokk..",
    "...kmmmm1mmkmmk.",
    "....kPPmmmmm1mk.",
    ".....kkkPPPPPk..",
    ".......kkkkkk...",
    "................",
)


def rope_of_kerchiefs():
    return closed(_plain(PANUELOS))


# ---- the calls and the ring --------------------------------------------------------------------------

## What the body of a call does, 28x28: cream on the dark of the window, the hotel's shirt, so it is anybody.
CALLS = {
    "camina": (
        (
            "..........nnnnn.............",
            ".........n11112n............",
            "........n1111122n...........",
            "........n1111122n...........",
            "........n1111122n...........",
            ".........n11122n............",
            "..........n222n.............",
            ".........nXXXXnn............",
            "........nXXXXXNNn...........",
            ".......nXXnXXNnXXn..........",
            "......nXXnnXXNnnXXnnn.......",
            ".....nXXn.nXXNn.nXX112n.....",
            "....n11n..nXXNn..nnn2n......",
            "....n12n..nXXNn....n........",
            ".....nn...nXXNn.............",
            "..........nwwCCn............",
            ".........nwwCnCCn...........",
            "........nwwCn.nCCn..........",
            ".......n112n...n11nn........",
            "......n112n.....n112n.......",
            ".....n112n.......n112nn.....",
            "....n112n.........n1122n....",
            "...n1112n..........nn22n....",
            "...n1112n............nn.....",
            "....nnnn....................",
        ),
        (
            "...........nnnnn............",
            "..........n11112n...........",
            ".........n1111122n..........",
            ".........n1111122n..........",
            ".........n1111122n..........",
            "..........n11122n...........",
            "...........n222n............",
            "..........nXXXNn............",
            ".........nXXXXNNn...........",
            ".........nXXXXNXn...........",
            ".........nXXXXNXn...........",
            ".........nXXXXNXn...........",
            ".........nXXXX11n...........",
            "..........nXXX12n...........",
            "..........nXXNNn............",
            "..........nwwCCn............",
            "..........nwwCCn............",
            "..........nwwCCnn...........",
            "..........n11n112n..........",
            "..........n11nn112n.........",
            "..........n11n.n112n........",
            "..........n11n.n1112n.......",
            "..........n111nnn112n.......",
            "..........n1112n.nnn........",
            "...........nnnn.............",
        ),
    ),
    "estatua": (
        (
            "...................nn.......",
            "..........nnnnn...n11n......",
            ".........n11112n..n12n......",
            "........n1111122nnXXn.......",
            "........n1111122nnXNn.......",
            "........n1111122nXXn........",
            ".........n11122nnXNn........",
            "..........n222nnXXn.........",
            ".......nnnXXXXXXXn..........",
            ".....nnXXXXXXXXNn...........",
            "....n1XXnnXXXNnn............",
            "....n12n.nXXXNn.............",
            ".....nn..nXXXNn.............",
            ".........nXXXNn.............",
            ".........nwwCCnnn...........",
            ".........nwwCCC112n.........",
            "..........n11nnn12n.........",
            "..........n11n.n12n.........",
            "..........n11n..nn..........",
            "..........n11n..............",
            "......nnnnn112nnnnn.........",
            ".....nCCCCCCCCCCCCsn........",
            ".....nsssssssssssaan........",
            "....nCCCCCCCCCCCCCCsn.......",
            "....nssssssssssssaaan.......",
            "....nnnnnnnnnnnnnnnnn.......",
        ),
    ),
    "abajo": (
        (
            "............nnnnn...........",
            "...........nYYYXXn..........",
            "...........nYYXXXn..........",
            "...........nYYXXXn..........",
            "........nnnnYYXXXnnnn.......",
            "........nYYYYYXXXXXXn.......",
            ".........nYYYYXXXXXn........",
            "..........nYYYXXXXn.........",
            "...........nYYXXXn..........",
            "............nYXXn...........",
            ".............nXn............",
            "............nnnnn...........",
            "...........n11112n..........",
            "..........n1111122n.........",
            "..........n1111122n.........",
            "..........n1111122n.........",
            "...........n11122n..........",
            ".......nnnnnn222nnnnn.......",
            "......nXXXXXXXXXXXNNNn......",
            ".....nXXnXXXXXXXXNNnNXn.....",
            ".....nXn112nXXXXn112nXn.....",
            ".....n1n1112wwCC1112n1n.....",
            ".....nnnn112nnnn112nnnn.....",
            "........n1112nn1112n........",
            ".........nnnn..nnnn.........",
        ),
    ),
}
CALL = 28


def called(what, beat=0):
    image = canvas(CALL, CALL)
    rows = CALLS[what][beat % len(CALLS[what])]
    stamp(image, rows, 0, CALL - 1 - len(rows))
    return closed(image, line="n")


LARGE = letters.build(letters.DEFAULT_LETTERS)[1][1][1]
## At the foot of the view, over the item bar and 3 px over the row where the game gives its notices (its foot_y, 306):
## higher it is over the face of whoever plays, or of whoever calls.
CALL_AT = (320, 286)


def call_window(image, what, word, beat=0, at=CALL_AT):
    """The entertainer's call on the screen of whoever is in the game: the body and the word, in the large letters."""
    wide, tall = CALL + 12 + letters.width_of(word, LARGE) + 12, CALL + 6
    left, top = at[0] - wide // 2, at[1] - tall // 2
    balsa.plate(image, left, top, wide, tall)
    over(image, called(what, beat), left + 6, top + 3)
    for shift, key in ((1, "n"), (0, "1")):
        letters.draw(image, word, left + CALL + 12 + shift, top + 23 + shift, LARGE, RGBA[key])
    return left, top, wide, tall


## The ring of the picture: eight dashes laid flat on the ground and in them the two soles that go there, one a step
## before the other. Drawn over the night, not under it.
RING, RING_FOOT = (38, 26), (19, 13)
SOLES = (
    ".......ww.",
    "......wwww",
    ".ww...wwww",
    "wwww...ww.",
    "wwww...ww.",
    ".ww...www.",
    ".ww....ww.",
    ".www......",
    ".ww.......",
)


def ring(frame):
    """0 to 3: it waits, and breathes. 4 to 7: somebody stands on it and she is looking: two dashes more each half
    second."""
    image = canvas(*RING)
    out = (0, 1, 2, 1)[frame] if frame < 4 else 0
    done = 2 * max(0, frame - 3)
    cx, cy, rx, ry = RING[0] / 2, RING[1] / 2, 15 + out, 9 + out / 2
    for y in range(RING[1]):
        for x in range(RING[0]):
            dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            turn = (math.atan2(dy, dx) / (math.pi / 4) + 10) % 8
            if 0.82 <= math.hypot(dx, dy) <= 1.0 and 0.16 <= turn % 1 <= 0.84:
                dot(image, x, y, "X" if int(turn) < done else "w")
    stamp(image, SOLES, 14, 8)
    return outline(image, "n")


# ---- what is small -----------------------------------------------------------------------------------

## gorra_del_hotel in the bag, 16x16, and its 7x7 for the row of the meters' window.
CAP_ICON = (
    "................",
    "................",
    "....kkkkk.......",
    "..kkYXXXNkk.....",
    ".kYYXXXXXNNk....",
    ".kYXXXXwwXNk....",
    ".kYXXXXXXXNk....",
    ".kXXXXXwwwNk....",
    ".kXXXXXXXXNk....",
    ".kNNNNNNNNNkkk..",
    ".kLLLLLkwwwwwwk.",
    "..kkkkkkwwwwwCk.",
    ".......kkCCCsk..",
    ".........kkkk...",
    "................",
    "................",
)
CAP_TINY = (
    ".......",
    "..XXX..",
    ".YXXwN.",
    "YXXXXN.",
    "NNNNNN.",
    "...wwww",
    "....CCs",
)


def cap_icon():
    return _plain(CAP_ICON)


def _plain(rows):
    image = canvas(max(map(len, rows)), len(rows))
    stamp(image, rows, 0, 0)
    return image


## The coffee that somebody ran with: it leaves the cup, it is on the ground, and the cup beside it.
SPILL, SPILL_FOOT = (24, 20), (12, 15)
SPILLS = (
    (
        "........................",
        ".........b..............",
        "......b.....b...........",
        "........bb.....b........",
        ".....bbBBbb..b..........",
        ".......bbb..............",
        "........kkkkk...........",
        ".......kkbbbwk..........",
        "......kCkwwwXk..........",
        ".......kkXXXwk..........",
        ".........kkkk...........",
    ),
    (
        "........................",
        "........................",
        "........................",
        "...b..............b.....",
        "........................",
        "......b.....b...........",
        "........................",
        "...........kkkkk........",
        ".......b..kXwwwbk.......",
        "..b.......kXwwbbk...b...",
        ".....bbbbbkXwwbbkbb.....",
        "....bbBbbbbkkkkkbbbb....",
        "....bbbbbbbbbbbbbbbb....",
        "......bbbbbbbbbbbb......",
    ),
    (
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "........................",
        "...........kkkkk........",
        "..........kXwwwbkk......",
        "...bb.....kXwwbbkCk.....",
        "..bbbb.bbbkXwwbbkkbb....",
        "...bbbbBBbbkkkkkbbbbb...",
        "..bbbBBbbbbbbbbbbbbbbb..",
        "...bbbbbbbbbbbbbbbbbb...",
        ".....bbbbb..bbbbb.......",
    ),
)


def spill(frame):
    image = canvas(*SPILL)
    stamp(image, SPILLS[frame], 0, 3)
    return image


# ---- the guard with a cup ----------------------------------------------------------------------------

## Where the cup is on him: at his chest, and at his mouth; his other hand has the lantern by night.
CUP_HELD = {"down": (4, 14), "side": (21, 16)}
CUP_DRUNK = {"down": (13, 16), "side": (20, 13)}
MUG = ("kkkkk.", "kbbbkk", "kwwCkC", "kXXNkk", ".kkk..")
## At his mouth from the front it is tipped up: one sees its side, its stripe to his lips, and no coffee, that would be
## a dark mouth in his face.
TIPPED = ("kkkkkk..", "kXXXNkk.", "kXXNNkCk", "kwwwCkk.", ".kkkk...")


## His trunk from the side with no arm on it, from the row under his neck.
TRUNK = ("kXXwk.", "kXXXk.", "KXXXxk", "KXXXxk", "wwwwxk", "XXXXxk")


@functools.lru_cache(maxsize=None)
def _trunk(night=False):
    """hotel_gente's sheet of his body without the arm of the walk on the cup's side, hand and all, and by night without
    the lantern's: the arms that hold them are drawn in their place, and he has two."""
    sheet, whole, clear = hotel_gente._dressed("evelio").copy(), hotel_gente._dressed("evelio"), RGBA["."]
    for step, lift in enumerate(hotel_gente.BOB):
        left = step * kit.CELL
        for row, cups in ((0, "left"), (2 * kit.CELL, "right")):
            for side in ("left", "right") if night else (cups,):
                if lift:
                    # The shirt under a hand that swings before it: that side of a step in which the hand is behind.
                    like = 1 if side == "left" else 4
                    for y in range(18, 23):
                        for x in range(10, 14) if side == "left" else range(18, 22):
                            sheet.set(left + x, row + y, whole.get(like * kit.CELL + x, row + y))
                for y in range(21 + lift, 25 + lift):
                    for x in range(6, 12) if side == "left" else range(20, 26):
                        sheet.set(left + x, row + y, clear)
        for y, keys in enumerate(TRUNK, 19 + lift):
            for x in range(8, 24):
                sheet.set(left + x, kit.CELL + y, clear)
            for x, key in enumerate(keys, 13):
                dot(sheet, left + x, kit.CELL + y, key)
    return sheet


def _hand(name, facing):
    """An arm of his from this file, in his own skin and shirt, as a picture of his 32x32 cell."""
    image = canvas(kit.CELL, kit.CELL)
    inks = hotel_gente._inks("evelio")
    for (x, y), key in acts()[name, facing][0].pixels.items():
        image.set(x, y, inks[key])
    return image


def evelio_with_cup(facing="down", step=0, sips=False, night=False, beat=0):
    """The guard as he walks with his coffee: he carries it at his chest, and `sips` it with his eyes shut."""
    keys = (hotel_gente.picture(hotel_gente.KEYS_HUNG[hotel_gente.SWING[step]], "k"), *hotel_gente.BELT[facing])
    things, arms = [keys], []
    if night:
        arms.append("~farol" if facing == "up" else "farol")
        things.append((hotel_gente.lantern("lit"), *hotel_gente.HANGS[facing]))
    head = (0, -1) if sips else (0, 0)
    things.append((_hand("sorbo" if sips else "buchito", facing), 0, 0))
    steam = [(24 + dx, 16 + dy) for dx, dy in STEAM_BEHIND[beat]] if facing == "up" else []
    if facing != "up":
        x, y = (CUP_DRUNK if sips else CUP_HELD)[facing]
        things.append((_plain(TIPPED if sips and facing == "down" else MUG), x, y))
        steam += [] if sips else [(x + dx - 2, y + dy) for dx, dy in STEAM[beat]]
    whole, his = hotel_gente._dressed, _trunk(night)
    hotel_gente._dressed = lambda _name: his
    try:
        image = hotel_gente.frame("evelio", facing, step, arms, things, head=head, eyes_shut=sips)
    finally:
        hotel_gente._dressed = whole
    image = closed(image, "wy1o")
    for x, y in steam:
        dot(image, hotel_gente.AT[0] + x, hotel_gente.AT[1] + y + hotel_gente.BOB[step], "w")
    return image


# ---- whole screens -----------------------------------------------------------------------------------

## Where whoever holds the stage stands: before the microphone, that neither of the two needs.
STAGE_SPOT = (399, 365)
## How far to his left whoever goes is drawn, behind the cloth.
GOES = 16


def stage_thing(image, x=STAGE_SPOT[0], y=STAGE_SPOT[1]):
    return hotel.Thing(image, x - STAGE_FOOT[0], y - STAGE_FOOT[1], y, shade=("12x7", x, y + 1.5),
                       who=(x, y, hotel.SOMEBODY))


def smoke_thing(frame, x, y):
    """The puff, over whoever goes and under Pepín and his cloth, which are in front of it."""
    return hotel.Thing(smoke(frame), x - SMOKE_FOOT[0], y - SMOKE_FOOT[1], y - 0.5, opens=False)


def loaded(who, facing, index=0, flip=False):
    """Somebody with four planks in both arms, as the game draws a load in hand."""
    figure = who.frame("carry", facing, index)
    icon = png.read_png(kit.ART / "items" / "hardwood.png")
    load = canvas(kit.CELL, kit.CELL)
    x, y = {"down": (8, 14), "side": (13, 13), "up": (8, 12)}[facing]
    for step in range(3):
        over(load, icon, x, y - 2 * step + 1)
    out = over(load, figure) if facing == "up" else over(figure, load)
    return mirrored(out) if flip else out


def guest_of(body, skin, hair, colour, pose="down", frame=0):
    """A player who passes for a guest: the wristband and a towel on (hotel_huesped), in a pose of the sheet."""
    sheet = kit.person(body, skin, OUTFITS[body], hair, cloth=kit.PLAYERS[colour], folder=PEOPLE)
    try:
        import hotel_huesped
        for part in (hotel_huesped.wristband(), hotel_huesped.towel()):
            over(sheet, part)
    except Exception:  # the board does not wait for what a guest wears
        pass
    return kit.pose(sheet, pose, frame)


## On the road between the corner and the boats whoever leads has everybody else behind and over them on the screen: their
## words go to the west of the line, over the lounge chairs, the tip of the tail this far west of the middle of the road
## (whoever keeps to the right there reaches 21) and this far over their point, level with their face.
WORDS_WEST, WORDS_UP = 24, 17


def call_west(image, text, x, y):
    """A call window (CallWindows) to the west of a point, with its tail at its right end."""
    rows = balsa.rows_of(text, balsa.WORDS_PX)
    wide, tall = max(map(balsa.width, rows)) + 8, len(rows) * balsa.ROW
    left, top = max(2, x - balsa.TAIL - wide), y - tall // 2
    balsa.plate(image, left, top, wide, tall)
    for index, row in enumerate(rows):
        balsa.written(image, row, left + 4 + (wide - 8 - balsa.width(row)) // 2, top + index * balsa.ROW)
    for step in range(balsa.TAIL):
        rect(image, left + wide + step, y - 2 + step, 1, 5 - 2 * step, "n")


def screen_conga(seconds=4.5, words=True):
    """Half past ten: the conga on its way to the boats, past somebody with four planks in both arms."""
    corner, player = (64, 356), (288, 462)
    x, y, way = guard_at(seconds)
    facing, flip = FACES[way]
    state = {"hour": "night", "show": "conga", "conga": seconds, "guard": (x, y), "raft": "hooked",
             "guard_facing": "left" if flip else facing, "guard_step": guard_step(seconds)}
    me = Doing("body_woman", 1, "", "hair_3", cloth=kit.PLAYERS["red"])
    view = hotel.screen(corner, state, player, [hotel.person(loaded(me, "side"), *player)])
    if words:
        singer = everybody_at(seconds)[0]
        call_west(view, "¡Quien no baile, que alumbre! ¡Y quien no alumbre, que empuje!",
                  CORNER[0] - WORDS_WEST - corner[0], round(singer[2]) - corner[1] - WORDS_UP)
    return view


def mark(frame=0):
    """What stands over the place or the person an errand goes to next: white, with the hotel's stripe."""
    image = canvas(11, 9)
    rows = ("nnnnnnnnnnn", "nwwwwwwwwCn", ".nXXXXXXNn.", "..nwwwwCn..", "...nwwCn...", "....nCn....", ".....n.....")
    stamp(image, rows, 0, 1 + frame)
    return image


## How far from a place's point the mark's tip is, right and down. A guest of the pool's rim is as tall as they sit; at
## the counter it is clear of the cook's cap, at a chair of the towel over its back, at the tap and the line of what is
## drawn there (hotel_playa). RIM, on whoever asks from there, is also where the words go up from.
MARKS = {"rim": (0, -26), "evelio": (0, -33), "counter": (0, -36), "chair": (0, -33), "ring": (0, -14),
         "tap": (-12, -34), "line": (5, -37)}
## The mark is this tall: whoever has it over them has their words over it.
MARK_PX = 9


def marked(view, place, x, y, frame=0):
    """The mark over a place whose point is at x, y of the view."""
    dx, dy = MARKS[place]
    return over(view, mark(frame), x + dx - 5, y + dy - 7)


## The meters' window on the pictures of the HUD, and how much a row more adds to it.
METERS, ROW_PX = (4, 4, 132, 56), 10


def errand_row(view, says="De turno", left=None, late=False):
    """The row of a cap, last in the meters' window: what is on, and of an errand the bar with what is left of its 40 s.
    Once they are up the open eye takes the cap's place, and the word is in the alert's red."""
    x, y, wide, tall = METERS
    top = y + tall - 3
    foot, under = kit.cut(view, x, top, wide, 3), kit.cut(view, x, top - ROW_PX, wide, ROW_PX)
    for yy in range(ROW_PX):
        for xx in range(4, wide - 4):
            under.set(xx, yy, under.get(4, yy))
    over(view, under, x, top)
    over(view, foot, x, top + ROW_PX)
    over(view, png.read_png(kit.ART / "ui" / "eye_open_plate.png") if late else _plain(CAP_TINY),
         x + (3 if late else 5), top + 1)
    word = canvas(80, ROW_PX + 2)
    balsa.written(word, says, 0, 0)
    for px, py in ((px, py) for py in range(word.height) for px in range(word.width)):
        if late and key_at(word, px, py) == "1":
            dot(word, px, py, "R")
    over(view, word, x + (17 if late else 15), top)
    if left is not None:
        rect(view, x + wide - 37, top + 1, 32, 7, "n")
        rect(view, x + wide - 36, top + 2, 30, 5, "i")
        rect(view, x + wide - 36, top + 2, round(30 * left), 5, "X")
    return view


def board_row():
    """The row on shift, with an errand at half its time, with its time up, and with the guard's coffee in hand."""
    corner = hotel.feet(30, 26)
    shots = [kit.cut(errand_row(hotel.screen((corner[0] - 60, corner[1] - 30), {"hour": "day"}), *row), 0, 0, 140, 74)
             for row in (("De turno",), ("El hielo", 0.5), ("El hielo", 0, True), ("El café",))]
    board(kit.stacked([kit.side_by_side(shots[at:at + 2], 2) for at in (0, 2)], 2), "fila", 5)


def screen_juego():
    """Eleven in the morning: the call to be a statue is up. She is one, with somebody on her head already; of the three
    guests by the stage two have it and one is still getting down from the call before. A cap goes by with the ice."""
    corner = (140, 206)
    state = {"hour": "day", "caps": 1, "juego": ("estatua", 1), "guard": hotel.feet(37, 24), "guard_facing": "left"}
    me = guest_of("body_man", 1, "hair_4", "blue")
    also = [((352, 396), guest_of("body_woman", 2, "hair_5", "green", "up")),
            ((436, 404), guest_of("body_man", 0, "hair_2", "red", "crouch"))]
    waiter = Doing("body_woman", 0, "", "hair_6", cloth=kit.PLAYERS["yellow"], cap=True)
    extra = [hotel.person(me, 396, 408)] + [hotel.person(figure, x, y) for (x, y), figure in also]
    extra.append(hotel.person(carrying(waiter, "a_medias", "side", 1), 318, 284))
    view = hotel.screen(corner, state, None, extra)
    call_window(view, "estatua", "¡Estatua!")
    return view


def screen_mago():
    """Half past ten at night: he asks, the guard has eyes for him alone, and somebody is about to go up."""
    corner, player = (110, 190), (398, 394)
    state = {"hour": "night", "show": "mago", "mago": ("invita", 0), "guard": hotel.feet(19, 24),
             "guard_facing": "side", "guard_act": "show", "raft": "hooked"}
    me = Doing("body_man", 2, "", "hair_2", cloth=kit.PLAYERS["green"])
    view = hotel.screen(corner, state, player, [hotel.person(kit.pose(me.sheet, "up"), *player)])
    hotel.call(view, "¿Alguien quiere desaparecer? ¡Sin empujar, que mañana hay otra función!",
               STAGE_SPOT[0] - corner[0], STAGE_SPOT[1] - corner[1] - 37)
    hotel.press(view, "[E] Desaparecer", player[0] - corner[0], player[1] - corner[1] + 8)
    return view


def screen_turno():
    """Ten in the morning, with a cap on: the ice gets there as water. She who asked sits on the pool's north rim."""
    corner, player, asked = (0, 116), (190, 296), (216, 296)
    me = Doing("body_woman", 1, "", "hair_3", cloth=kit.PLAYERS["red"], cap=True)
    state = {"hour": "day", "caps": 1, "guard": hotel.feet(27, 24), "guard_facing": "left"}
    figure = carrying(me, "agua", "side", 0)
    view = hotel.screen(corner, state, None, [hotel.person(figure, *player)])
    x, y = asked[0] - corner[0], asked[1] - corner[1]
    marked(view, "rim", x, y)
    hotel.call(view, "Esto es agua. Pero fue hielo: se le respeta la trayectoria.", x, y + MARKS["rim"][1] - MARK_PX)
    hotel.press(view, "[E] Entregar", x, y + 15)
    errand_row(view, "El hielo", 0.7)
    return view


# ---- the sheets --------------------------------------------------------------------------------------

FACINGS = ("down", "side", "up")
STATES = ("hielo", "a_medias", "agua")


def grid(rows, cell):
    """Cells of one size laid in rows, left to right."""
    out = canvas(cell[0] * max(len(row) for row in rows), cell[1] * len(rows))
    for y, row in enumerate(rows):
        for x, image in enumerate(row):
            over(out, image, x * cell[0], y * cell[1])
    return out


# People and what they carry have a black line (`characters/hotel/`, `finds/`, the icons); what stands on the island and
# the marks of the HUD a navy one (`structures/`).
BLACK_LINED = ("gorra_del_hotel", "soga_panuelos", "hotel_perchero_gorras", "hotel_bandeja", "hotel_cafe",
               "hotel_cafe_botado", "hotel_yusimi", "hotel_pepin", "hotel_conga", "hotel_evelio_cafe")


@functools.lru_cache(maxsize=None)
def sheets():
    """Every sheet of this piece by its file's name: (its cells in rows, the size of a cell, what may be on its edge
    without a line)."""
    small = (kit.CELL, kit.CELL)
    guard = [[evelio_with_cup(facing, step, sips, night, step // 3) for sips in (False, True) for step in range(6)]
             for night in (False, True) for facing in FACINGS]
    return {
        "gorra_del_hotel": ([[cap_icon()]], (16, 16), ()),
        "status_gorra": ([[_plain(CAP_TINY)]], (7, 7), None),
        "hotel_perchero": ([[stand()]], RACK, ()),
        "hotel_perchero_gorras": ([[hung(2), hung(1)]], RACK, ()),
        "hotel_bandeja": ([[bandeja(state, facing) for state in STATES] for facing in FACINGS], small, ()),
        "hotel_cafe": ([[taza(facing, beat) for beat in (0, 1)] for facing in FACINGS], small, ("w",)),
        "hotel_cafe_botado": ([[spill(frame) for frame in range(3)]], SPILL, ("b", "B")),
        "hotel_anillo": ([[ring(frame) for frame in range(8)]], RING, ()),
        "hotel_marca": ([[mark(0), mark(1)]], (11, 9), ()),
        "hotel_yusimi": ([[yusimi(what, index) for index in range(many)] for what, many in YUSIMI_ROWS], STAGE,
                         ("w",)),
        "hotel_ordenes": ([[called("camina", 0), called("camina", 1), called("estatua"), called("abajo")]],
                          (CALL, CALL), ()),
        "hotel_pepin": ([[pepin(what, index) for index in range(many)] for what, many in PEPIN_ROWS], STAGE, ()),
        "hotel_humo": ([[smoke(frame) for frame in range(6)]], SMOKE, ("d", "a")),
        "soga_panuelos": ([[rope_of_kerchiefs()]], (16, 16), ()),
        # The eight in the line, and under them the last six again with nobody to hold on to.
        "hotel_conga": ([[in_line(name, facing, index, holds) for index in range(6)]
                         for holds, names in ((True, DANCERS), (False, DANCERS[2:]))
                         for name in names for facing in FACINGS], small, ()),
        "hotel_evelio_cafe": (guard, hotel_gente.CELL, ("w",)),
    }


def files():
    """The sheets, and beside each head with the cap on its LookPart. Yusimí and Pepín are sheets and never a look."""
    for name, (rows, cell, _edge) in sheets().items():
        kit.write(grid(rows, cell), name)
    caps()
    for name in HEADS:
        text = amarillo.part_file(f"{name}_gorra", "Gorra del hotel", "Hotel cap", 2)
        (PEOPLE / f"{name}_gorra.tres").write_text(text, encoding="utf-8")


def jumps():
    """Whoever of the conga goes farther than 2 px from one frame of the game to the next, on the whole trip."""
    found, before = [], everybody_at(-4)
    for frame in range(-239, 34 * 60):
        now = everybody_at(frame / 60)
        for (who, ax, ay, _was), (_who, bx, by, _way) in zip(before, now):
            if math.hypot(bx - ax, by - ay) > 2:
                found.append(f"{who} jumps {math.hypot(bx - ax, by - ay):.1f} px at {frame / 60:.2f} s")
        before = now
    return found


## The sheets with faces, and which of their pixels are of a face so pale that its own skin may touch its eyes: El Gran
## Pepín's, and the gentleman's of the couple.
EYED = {"hotel_yusimi": None, "hotel_pepin": lambda _x, _y: True, "hotel_evelio_cafe": None,
        "hotel_conga": lambda _x, y: (DANCERS + DANCERS[2:])[y // kit.CELL // 3] == "el"}


def eyes_of(image):
    """How many whole eyes a cell shows: two whites one over the other, with their pupil beside them."""
    return sum(key_at(image, x, y) == key_at(image, x, y + 1) == "w"
               and any(key_at(image, x + side, y) == "k" and key_at(image, x + side, y + 1) == "D" for side in (-1, 1))
               for y in range(image.height) for x in range(image.width))


def check():
    """What breaks the art rules in any cell of this piece, whether an eye touches anything light, and whether anybody in
    the conga jumps."""
    found = jumps()
    for name, pale in EYED.items():
        found += hotel_gente.grins(name, grid(*sheets()[name][:2]), pale)
    for name, who in (("yusimi", YUSIMI), ("pepin", PEPIN), ("pepin sin", dict(PEPIN, hair="hair_pepin_sin"))):
        for facing, wanted in (("down", 2), ("side", 1)):
            # An eye that something lies on is one that nobody drew: the check above would not see it.
            if eyes_of(_stage(name, who).pose(facing)) != wanted:
                found.append(f"{name} {facing} has not {wanted} whole eyes")
    for name, (rows, cell, edge) in sheets().items():
        for y, row in enumerate(rows):
            for x, image in enumerate(row):
                if (image.width, image.height) != tuple(cell):
                    found.append(f"{name} {x},{y} is {image.width}x{image.height}")
                found += kit.problems(image, () if edge is None else ("k",) if name in BLACK_LINED else ("n",),
                                      f"{name} {x},{y}", edge or ())
    for index, hair in enumerate(HEADS):
        sheet = Doing(("body_man", "body_woman")[index % 2], index % 3, "", hair, cap=True).sheet
        for row in range(4):
            for column in range(sheet.width // kit.CELL):
                cell = kit.cut(sheet, column * 32, row * 32, 32, 32)
                found += kit.problems(cell, ("k",), f"{hair}_gorra {column},{row}")
    who = Doing(cap=True)
    for facing in FACINGS:
        for what in ("a_medias", "cafe"):
            for index in range(6):
                found += kit.problems(carrying(who, what, facing, index), ("k",), f"{what} {facing} {index}", ("w",))
    return found

# ---- the boards --------------------------------------------------------------------------------------

def board(image, name, times):
    kit.write(kit.scaled(image, times), f"hotel_turno_{name}", kit.BOARDS)


def stood(image, foot, x, y, picture, size="12x7"):
    """A picture with its point at x, y, on its shadow."""
    hotel.shadow(image, size, x, y + 1.5)
    over(image, picture, x - foot[0], y - foot[1])


def together(width=320):
    """Everything of this piece in three rows on sand, on boards and on the hotel's paving, each beside a person."""
    me = Doing("body_man", 1, "", "hair_1", cloth=kit.PLAYERS["red"], cap=True)
    she = Doing("body_woman", 2, "", "hair_espendru", cloth=kit.PLAYERS["yellow"], cap=True)
    top, middle, low = kit.ground("beach", width, 60), kit.ground("planks", width, 60), kit.ground("beach", width, 60)
    # A stretch of the hotel's road under the third row.
    laid = hotel.world((16 * 26, 16 * 24 - 2), 48, 20)[0]
    for x in range(0, width, 48):
        over(low, laid, x, 36)
    for x, caps in ((22, 2), (64, 1), (106, 0)):
        stood(top, RACK_FOOT, x, 48, rack(caps), "23x5")
    stood(top, amarillo.FEET, 140, 48, me.pose())
    for x, what, who, facing in ((172, "hielo", me, "down"), (202, "a_medias", she, "side"), (234, "agua", me, "up"),
                                 (262, "cafe", she, "down"), (292, "cafe", me, "side")):
        stood(top, amarillo.FEET, x, 48, carrying(who, what, facing, 1))
    stood(middle, STAGE_FOOT, 34, 48, yusimi("pregona"))
    stood(middle, STAGE_FOOT, 92, 48, yusimi("estatua", 1))
    stood(middle, STAGE_FOOT, 132, 48, pepin("invita"))
    stood(middle, STAGE_FOOT, 172, 48, pepin("tapa"))
    stood(middle, STAGE_FOOT, 226, 48, pepin("asombro", 1))
    over(middle, smoke(2), 262 - SMOKE_FOOT[0], 48 - SMOKE_FOOT[1])
    over(middle, rope_of_kerchiefs(), 292, 36)
    stood(low, amarillo.FEET, 16, 46, me.pose("side"))
    over(low, ring(0), 50 - RING_FOOT[0], 46 - RING_FOOT[1])
    over(low, ring(6), 96 - RING_FOOT[0], 46 - RING_FOOT[1])
    stood(low, amarillo.FEET, 96, 46, me.pose())
    for index in range(3):
        over(low, spill(index), 118 + 26 * index, 32)
    over(low, cap_icon(), 200, 34)
    over(low, _plain(CAP_TINY), 222, 40)
    over(low, mark(), 236, 36)
    stood(low, hotel_gente.FOOT, 266, 46, evelio_with_cup("down", 1))
    stood(low, hotel_gente.FOOT, 298, 46, evelio_with_cup("side", 1, True))
    return kit.stacked([top, middle, low], 2)


def board_caps():
    """The whole table: thirteen heads from three sides, three of them in the other poses, and the caps of v2 and the
    game's red one beside it."""
    wide = 13 * 26
    out = kit.ground("beach", wide, 34 * 6)
    for column, hair in enumerate(HEADS):
        colour = tuple(kit.PLAYERS)[column % 4]
        who = Doing(("body_man", "body_woman")[column % 2], column % 3, "", hair, cloth=kit.PLAYERS[colour], cap=True)
        for row, facing in enumerate(FACINGS):
            over(out, kit.pose(who.sheet, facing), column * 26 - 3, row * 34 + 1)
    x = 0
    for hair, colour in (("hair_1", "blue"), ("hair_espendru", "red"), ("hair_barba", "green")):
        who = Doing("body_man", 1, "", hair, cloth=kit.PLAYERS[colour], cap=True)
        for pose, frame in (("side", 2), ("crouch", 0), ("downed", 0)):
            over(out, kit.pose(who.sheet, pose, frame), x, 3 * 34 + 1)
            x += 36
    over(out, kit.ground("sea", wide, 34), 0, 4 * 34)
    x = 0
    for hair, colour in (("hair_1", "blue"), ("hair_espendru", "red"), ("hair_barba", "green")):
        who = Doing("body_man", 1, "", hair, cloth=kit.PLAYERS[colour], cap=True)
        for pose in ("swim", "swim_side", "swim_up"):
            over(out, kit.pose(who.sheet, pose), x, 4 * 34 + 1)
            x += 36
    over(out, Doing("body_man", 1, "", "hair_1", cap=True).pose(), 0, 5 * 34 + 1)
    others = ("hair_gorra_roja", "hair_el_amarillo", "hair_que_sabe", "hair_funcionario_visera", "hair_de_civil",
              "hair_evelio", "hair_cuco")
    x = 40
    for hair in others:
        sheet = kit.person("body_man", 1, "outfit_tee_shorts", hair, folder=hotel.folder_of(hair))
        over(out, kit.pose(sheet), x, 5 * 34 + 1)
        x += 40
    board(out, "gorras", 4)


def board_hands():
    """The tray and the cup: standing, walking and running, from three sides, and the coffee of whoever ran; crouched
    with either, and swimming with the tray."""
    me = Doing("body_man", 2, "", "hair_4", cloth=kit.PLAYERS["green"], cap=True)
    she = Doing("body_woman", 0, "", "hair_3", cloth=kit.PLAYERS["blue"], cap=True)
    out = kit.ground("beach", 306, 36 * 5)
    for row, (who, what) in enumerate(((me, "hielo"), (she, "a_medias"), (she, "cafe"))):
        for column, (facing, index) in enumerate((f, i) for f in FACINGS for i in (0, 1, 4)):
            over(out, carrying(who, what, facing, index, index % 2), column * 34, row * 36 + 2)
    for column, (facing, index) in enumerate((("down", 1), ("side", 1), ("side", 2), ("up", 4))):
        over(out, carrying(me, "a_medias", facing, index, 0, "apura"), column * 34, 3 * 36 + 2)
    over(out, she.frame("run", "side", 1), 140, 3 * 36 + 2)
    for column in range(3):
        over(out, spill(column), 176 + 42 * column, 3 * 36 + 14)
    over(out, kit.ground("sea", 306 - 136, 36), 136, 4 * 36)
    crouched = [(who, what, facing) for who, what in ((me, "hielo"), (she, "cafe")) for facing in ("down", "side")]
    for column, (who, what, facing) in enumerate(crouched):
        over(out, carrying_low(who, what, "crouch", facing), column * 34, 4 * 36)
    for column, (what, facing) in enumerate((("hielo", "down"), ("hielo", "side"), ("agua", "side"), ("agua", "up"))):
        over(out, carrying_low(me, what, "swim", facing, column % 2), 144 + column * 40, 4 * 36 + 10)
    board(out, "manos", 5)


def board_frames(name, paint, rows, under):
    cells = [paint(what, index) for what, many in rows for index in range(many)]
    out = kit.ground(under, 60 * 5, 50 * -(-len(cells) // 5))
    for index, cell in enumerate(cells):
        over(out, cell, index % 5 * 60 + 2, index // 5 * 50 + 1)
    board(out, name, 5)


def board_smoke():
    """The trick by night, a frame of the smoke at a time, and the hat of whoever did it himself."""
    volunteer = Doing("body_woman", 1, "", "hair_6", cloth=kit.PLAYERS["yellow"])
    at = (STAGE_SPOT[0] + GOES, STAGE_SPOT[1])
    moments = ((("invita", 0), None, True), (("tapa", 0), 0, True), (("tapa", 1), 1, True), (("pase", 0), 2, False),
               (("pase", 1), 3, False), (("asombro", 0), 4, False), (("asombro", 0), 5, False),
               (("busca", 0), None, False), (("clama", 0), None, False), (("sombrero", 1), None, False))
    shots = []
    for (what, index), puff, there in moments:
        state = {"hour": "night", "show": "mago", "mago": (what, index), "humo": puff, "raft": "hooked"}
        extra = [hotel.person(volunteer.pose(), *at)] if there else []
        for thing in extra:
            thing.foot -= 1
        shots.append(hotel.screen((344, 300), state, None, extra, size=(104, 84)))
    board(kit.stacked([kit.side_by_side(shots[:5], 2), kit.side_by_side(shots[5:], 2)], 2), "humo", 3)


def moment(seconds, corner, size, hour="day", extra=(), player=None):
    """The conga `seconds` after he set off from the corner, in a window of the island."""
    x, y, way = guard_at(seconds)
    facing, flip = FACES[way]
    state = {"hour": hour, "show": "conga", "conga": seconds, "guard": (x, y), "raft": "hooked",
             "guard_facing": "left" if flip else facing, "guard_step": guard_step(seconds)}
    return hotel.screen(corner, state, player, extra, size=size)


def board_corner():
    """The corner every half second, by day so that everybody is seen, and by night, when only the lantern tells it."""
    for hour in ("day", "night"):
        shots = [moment(0.5 + index / 2, (256, 350), (176, 150), hour) for index in range(6)]
        rows = [kit.side_by_side(shots[:3], 2), kit.side_by_side(shots[3:], 2)]
        board(kit.stacked(rows, 2), "conga_esquina" if hour == "day" else "conga_esquina_noche", 3)


def board_home():
    """Before he sets off and after he is back at the corner: down from the show to the road, and home again."""
    shots = [moment(seconds, (300, 318), (174, 112)) for seconds in (-1.5, 25.6, 27.2, 29.2)]
    board(kit.stacked([kit.side_by_side(shots[:2], 2), kit.side_by_side(shots[2:], 2)], 2), "conga_vuelta", 4)


def board_line():
    """The eight, two beats from the front, from the side and from behind; and the last six with nobody to hold on to."""
    out = kit.ground("shingle", 34 * 8, 36 * 9)
    for column, name in enumerate(DANCERS):
        for row, (facing, index) in enumerate((f, i) for f in FACINGS for i in (0, 3)):
            over(out, in_line(name, facing, index), column * 34 + 1, row * 36 + 2)
        for row, facing in enumerate(FACINGS if name not in LEADS else ()):
            over(out, in_line(name, facing, 1, False), column * 34 + 1, (6 + row) * 36 + 2)
    board(out, "conga_gente", 4)


def board_boats():
    """The end of the road by night: the line dances where it is, and so do two players, one with four planks."""
    dancer_, loaded_ = (Doing("body_man", 1, "", "hair_2", cloth=kit.PLAYERS["green"]),
                        Doing("body_woman", 1, "", "hair_3", cloth=kit.PLAYERS["red"]))
    extra = [hotel.person(dancer_.frame("conga", "up", 1), 336, 655),
             hotel.person(loaded(loaded_, "side"), 284, 652)]
    board(moment(LANDING / PACE_PX + 4.2, (180, 556), (280, 176), "night", extra, (284, 652)), "conga_botes", 5)


def board_ring():
    """The ring by day, the only hours there is one, at the four places Doreen asks for, first to last: it waits, and
    somebody is on it while she looks; the last is in the pool."""
    me, wet = Doing("body_man", 1, "", "hair_1", cloth=kit.PLAYERS["red"], cap=True), canvas(48, 48)
    animales.swimmer(wet, me.sheet, 24, 24)
    shots = []
    for x, y in (hotel.feet(15, 28), hotel.feet(15, 26), hotel.feet(15, 24), hotel.feet(15, 22)):
        for on in (False, True):
            extra = [hotel.Thing(ring(5 if on else 0), x - RING_FOOT[0], y - RING_FOOT[1], flat=True)]
            if on and hotel.glyph(x // 16, y // 16) == "p":
                extra.append(hotel.Thing(wet, x - 24, y - 24, foot=y, who=(x, y, hotel.PLAYER)))
            elif on:
                extra.append(hotel.person(me.pose("down"), x, y))
            shots.append(hotel.screen((x - 48, y - 40), {"hour": "day", "doreen": 2}, None, extra, size=(96, 72)))
    rows = [kit.side_by_side(shots[index::2], 2) for index in (0, 1)]
    board(kit.stacked(rows, 2), "anillo", 4)


def board_marks():
    """The mark over every place an errand goes to: the counter, a guest of the rim, a towel on its chair, a ring; the tap,
    the line and the light by night, the first with its prompt, and the guard while the coffee is on its way to him."""
    me = Doing("body_man", 1, "", "hair_1", cloth=kit.PLAYERS["red"], cap=True)
    tray = carrying(me, "hielo", "side", 0)
    corner = hotel.feet(15, 24)
    flat = hotel.Thing(ring(0), corner[0] - RING_FOOT[0], corner[1] - RING_FOOT[1], flat=True)
    by_day = [("counter", hotel.feet(27, 17), (-20, 16), me.pose("up"), {"cook": 5}, []),
              ("rim", hotel.feet(13, 18), (-26, 4), tray, {}, []),
              ("chair", hotel.feet(17, 30), (-24, 8), me.pose("side"), {}, []),
              ("ring", corner, (-34, 14), me.pose("side"), {"doreen": 2}, [flat])]
    by_night = [("tap", hotel.feet(23, 15), (-30, 14), me.pose("side"), {"tap": 0}, []),
                ("line", hotel.feet(26, 14), (-8, 20), me.pose("up"), {}, []),
                ("counter", hotel.feet(27, 17), (-20, 16), me.pose("up"), {}, []),
                ("evelio", hotel.feet(24, 24), (-30, 12), carrying(me, "cafe", "side", 0), {}, [])]
    rows = []
    for hour, places in (("day", by_day), ("night", by_night)):
        shots = []
        for place, (x, y), (dx, dy), figure, state, extra in places:
            state = dict({"hour": hour, "guard": (x, y) if place == "evelio" else None}, **state)
            if place == "evelio":
                state["hour"] = "day"
            at = (x + dx, y + dy)
            view = hotel.screen((x - 52, y - 60), state, at, [hotel.person(figure, *at)] + extra, False, (104, 88))
            marked(view, place, 52, 60)
            if place == "tap":
                # With the mark up the prompt of that place has its foot where the words of a person would.
                hotel.asks(view, ["[E] Cerrar la pila"], 52, bottom=60 + MARKS["tap"][1] - MARK_PX)
            shots.append(view)
        rows.append(kit.side_by_side(shots, 2))
    board(kit.stacked(rows, 2), "marca", 4)


def board_calls():
    """The three calls in both languages, as they stand over the picture of whoever is in the game."""
    out = kit.cut(hotel.world((150, 380), 390, 126)[0], 0, 0, 390, 126)
    for row, words in enumerate((("¡A caminar!", "¡Estatua!", "¡Abajo!"), ("Walk!", "Statue!", "Crouch!"))):
        for column, (what, word) in enumerate(zip(("camina", "estatua", "abajo"), words)):
            call_window(out, what, word, row, (66 + 130 * column, 30 + 62 * row))
    board(out, "ordenes", 4)


def board_coffee():
    """The guard with his coffee beside himself without it, by day and by night, carrying it and at it."""
    rows = []
    for night in (False, True):
        out = kit.ground("shingle", 48 * 6 + 32, 42)
        over(out, hotel_gente.evelio("down", 1, night), -6, 1)
        for index, (facing, sips) in enumerate((f, s) for f in FACINGS for s in (False, True)):
            over(out, evelio_with_cup(facing, 1 + 3 * sips, sips, night, index % 2), 32 + index * 48, 1)
        rows.append(kit.at_hour(out, "night") if night else out)
    board(kit.stacked(rows, 2), "buchito", 5)


def board_hours():
    """The same row at noon, at dusk, by night and in fog."""
    out = kit.ground("beach", 320, 50)
    me = Doing("body_man", 1, "", "hair_1", cloth=kit.PLAYERS["blue"], cap=True)
    stood(out, amarillo.FEET, 14, 40, me.pose())
    stood(out, amarillo.FEET, 42, 40, carrying(me, "hielo", "side", 1))
    stood(out, RACK_FOOT, 74, 40, rack(1), "23x5")
    stood(out, STAGE_FOOT, 124, 40, yusimi("camina", 1))
    stood(out, STAGE_FOOT, 160, 40, pepin("invita"))
    over(out, smoke(3), 200 - SMOKE_FOOT[0], 44 - SMOKE_FOOT[1])
    line = ("cantante", "bongo", "guitarra", "ella", "quemado")
    for index in (1, 3, 0, 2, 4):  # going east, the second of each pair is the one behind
        stood(out, amarillo.FEET, 304 - index * 17, 42 - 6 * (index % 2), in_line(line[index], "side", index))
    board(kit.stacked([kit.at_hour(out, hour) for hour in ("day", "dawn", "night", "fog")], 2), "horas", 4)


def boards():
    board(together(), "cosas", 5)
    board_caps()
    board_hands()
    board_frames("yusimi", yusimi, YUSIMI_ROWS, "planks")
    board_frames("pepin", pepin, PEPIN_ROWS, "planks")
    board_smoke()
    board_corner()
    board_home()
    board_line()
    board_boats()
    board_ring()
    board_marks()
    board_row()
    board_calls()
    board_coffee()
    board_hours()
    for paint in (screen_conga, screen_juego, screen_mago, screen_turno):
        board(paint(), paint.__name__.replace("screen", "pantalla"), 2)


def main():
    hotel.people()  # the conga is made of hotel_gente's
    kit.recipe_parts(kit.HERE / "people_hotel_turno.json", PEOPLE)
    files()
    boards()
    found = check()
    for problem in found:
        print(problem, file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
