"""Build the game's own pixel fonts from letters drawn in plain text (openspec change letra-propia).

tools/art/letters/chica.txt and grande.txt hold one block a letter: "= <letter> [drop=n] [adv=n]
[bold=0]", then its rows from the top, "#" painted and "." empty. A letter stands on the line unless
`drop` says how many of its rows hang under it. From them this writes TrueType files whose every pixel
is a square of whole units, so at its own size (8 or 16) a letter falls exactly on the picture's pixels:

- NoventaChica.ttf: the small letters, one pixel a stroke, 7 px capitals.
- NoventaGrande.ttf: the big ones, made bold (each row painted again one pixel to the right).

What is not drawn is put together here:
- Accented letters (COMPOSED): a drawn letter and a mark (MARKS). A capital gives up one row (SQUASH)
  so its accent does not climb far over the row.
- Keys: "[E]" is one glyph, a key's cap with the name cut out of it, for every name in teclas.txt. The
  text stays "[E]"; the font's ligatures (GSUB "liga") draw the cap, so no script knows about it.

Standard library only, and the same files byte for byte every time.

Usage: python -I tools/art/letters.py [--letters tools/art/letters] [--out game/assets/fonts]
       [--sheet <png>]   also draws every letter on one picture, to look at
"""
import argparse
import pathlib
import struct
import sys
import unicodedata

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_LETTERS = HERE / "letters"
DEFAULT_OUT = HERE.parents[1] / "game" / "assets" / "fonts"
UPEM = 1024
COPYRIGHT = "90 Millas, own work"
KEYS_FILE = "teclas.txt"

ACUTE, GRAVE, CIRCUMFLEX, TILDE, DIERESIS = "\u0301", "\u0300", "\u0302", "\u0303", "\u0308"
RING, CARON, DOT, CEDILLA, OGONEK, MACRON = "\u030a", "\u030c", "\u0307", "\u0327", "\u0328", "\u0304"
# Marks by face: rows from the top. Those in UNDER hang from the line, the rest stand over the letter.
MARKS = {
    "chica": {
        ACUTE: [".#", "#."], GRAVE: ["#.", ".#"], CIRCUMFLEX: [".#.", "#.#"], TILDE: [".#.#", "#.#."],
        DIERESIS: ["#.#"], RING: [".#.", "#.#", ".#."], CARON: ["#.#", ".#."], DOT: ["#"], MACRON: ["###"],
        CEDILLA: [".#", "#."], OGONEK: ["#.", ".#"],
    },
    "grande": {
        ACUTE: ["..#", ".#."], GRAVE: ["#..", ".#."], CIRCUMFLEX: [".#.", "#.#"], TILDE: [".#..#", "#.##."],
        DIERESIS: ["#..#", "#..#"], RING: [".#.", "#.#", ".#."], CARON: ["#.#", ".#."], DOT: ["#", "#"], MACRON: ["####"],
        CEDILLA: [".#", ".#", "#."], OGONEK: ["#.", "#.", ".#"],
    },
}
UNDER = (CEDILLA, OGONEK)
# Every letter this side of Latin-1 and Latin Extended-A that a drawn letter and one mark make.
COMPOSED = "".join(
    chr(code) for code in range(0xC0, 0x180)
    if len(unicodedata.normalize("NFD", chr(code))) == 2 and unicodedata.normalize("NFD", chr(code))[1] in MARKS["chica"]
)
# The row (from the top, 0 first) a capital gives up under an accent, by face.
SQUASH = {
    "chica": {"A": 1, "E": 1, "I": 2, "O": 2, "U": 2, "N": 1, "S": 1, "C": 3, "G": 1, "Z": 3, "Y": 5, "R": 1, "T": 3, "D": 3, "W": 1, "J": 2, "H": 1, "K": 0, "L": 2},
    "grande": {"A": 5, "E": 2, "I": 4, "O": 4, "U": 4, "N": 0, "S": 2, "C": 4, "G": 2, "Z": 1, "Y": 7, "R": 2, "T": 5, "D": 4, "W": 1, "J": 3, "H": 2, "K": 0, "L": 4},
}
# Letters drawn elsewhere or the same as another.
SAME = {"\u00a0": " ", "\u2010": "-", "\u2011": "-", "\u00ad": "-", "\u201a": ",", "\u2212": "\u2212", "\u25b4": "\u25b2", "\u25be": "\u25bc", "\u25ba": "\u25b6", "\u25c4": "\u25c0", "\u2714": "\u2713", "\u2716": "\u2715"}


class LettersError(ValueError):
    """A letters file this tool cannot read."""


class Face:
    """What a face is made to: pixel sizes and names."""

    def __init__(self, key, name, em, ascent, descent, x_height, space, bold, cap_pad):
        self.key = key
        self.name = name
        self.em = em
        self.ascent = ascent
        self.descent = descent
        self.x_height = x_height
        self.space = space
        self.bold = bold
        self.cap_pad = cap_pad


# The small face keeps the box of the font it took the place of (Press Start 2P, still its fallback for
# letters neither draws): 8 px high, capitals from its top row, one row under the line, all of it over
# the baseline. Accents and tails reach past the box into the two free pixels between rows.
FACES = {
    "chica": Face("chica", "Noventa Chica", 8, 7, 1, 5, 4, False, 2),
    "grande": Face("grande", "Noventa Grande", 16, 12, 4, 7, 5, True, 2),
}


class Glyph:
    """A letter's pixels: rows from the top, the row number of the top one over the line, its advance."""

    __slots__ = ("rows", "top", "advance", "bold")

    def __init__(self, rows, top, advance, bold=True):
        self.rows = rows
        self.top = top
        self.advance = advance
        self.bold = bold

    @property
    def width(self):
        return max((len(row) for row in self.rows), default=0)

    def pixels(self):
        """Every painted pixel as (x, y), y the row over the line (0 is the first over it)."""
        return {(x, self.top - 1 - i) for i, row in enumerate(self.rows) for x, mark in enumerate(row) if mark == "#"}


def read(path):
    """The letters file at `path`, by letter."""
    glyphs = {}
    head = None
    rows = []

    def close():
        if head is None:
            return
        letter, options = head
        if not rows:
            raise LettersError(f"{path.name}: '{letter}' has no rows")
        if len({len(row) for row in rows}) != 1:
            raise LettersError(f"{path.name}: the rows of '{letter}' are not all as wide")
        if any(set(row) - set("#.") for row in rows):
            raise LettersError(f"{path.name}: '{letter}' has a mark that is not # or .")
        if letter in glyphs:
            raise LettersError(f"{path.name}: '{letter}' is drawn twice")
        glyphs[letter] = Glyph(list(rows), len(rows) - options.get("drop", 0), options.get("adv", len(rows[0]) + 1), options.get("bold", 1) != 0)

    for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
        if line.startswith("= "):
            close()
            words = line[2:].split()
            if not words or len(words[0]) != 1:
                raise LettersError(f"{path.name}:{number}: a block names one letter")
            options = {}
            for word in words[1:]:
                key, _, value = word.partition("=")
                if key not in ("drop", "adv", "bold") or not value.isdigit():
                    raise LettersError(f"{path.name}:{number}: '{word}' is not drop=, adv= or bold=")
                options[key] = int(value)
            head = (words[0], options)
            rows = []
        elif line and set(line) <= set("#."):
            if head is None:
                raise LettersError(f"{path.name}:{number}: rows before any letter")
            rows.append(line)
        elif line and not line.startswith("# "):
            raise LettersError(f"{path.name}:{number}: cannot read '{line}'")
    close()
    return glyphs


def embolden(glyph):
    """`glyph` with every row painted again one pixel to the right."""
    rows = []
    for row in glyph.rows:
        wide = row + "."
        rows.append("".join("#" if mark == "#" or (i > 0 and wide[i - 1] == "#") else "." for i, mark in enumerate(wide)))
    return Glyph(rows, glyph.top, glyph.advance + 1)


def compose(glyphs, face, letter):
    """An accented `letter`, from its base and its mark, or None when the base is not drawn."""
    base_letter, mark = unicodedata.normalize("NFD", letter)
    dotless = {"i": "\u0131"}.get(base_letter, base_letter)
    base = glyphs.get(dotless if mark not in UNDER else base_letter)
    if base is None:
        return None
    mark_rows = MARKS[face.key][mark]
    pixels = base.pixels()
    under = mark in UNDER
    if base_letter == "j":
        pixels = {(x, y) for x, y in pixels if y <= face.x_height - 1}
    top = max(y for _, y in pixels) + 1
    if not under and base_letter.isupper():
        gone = base.top - 1 - SQUASH[face.key].get(base_letter, 1)
        pixels = {(x, y - (1 if y > gone else 0)) for x, y in pixels if y != gone}
        top -= 1
    elif not under and base_letter in "bdfhklt":
        # Tall small letters: the mark stands beside the top, not over it.
        return None
    mark_width = len(mark_rows[0])
    width = base.width
    left = (width - mark_width + 1) // 2 if not under else (width - mark_width) // 2
    shift = max(0, -left)
    out = {(x + shift, y) for x, y in pixels}
    for i, row in enumerate(mark_rows):
        y = (-1 - i) if under else top + len(mark_rows) - i
        out |= {(left + shift + x, y) for x, pixel in enumerate(row) if pixel == "#"}
    advance = max(base.advance + shift, max(x for x, _ in out) + 2)
    return from_pixels(out, advance)


def from_pixels(pixels, advance):
    if not pixels:
        return Glyph([], 0, advance)
    top = max(y for _, y in pixels) + 1
    bottom = min(y for _, y in pixels)
    width = max(x for x, _ in pixels) + 1
    rows = ["".join("#" if (x, y) in pixels else "." for x in range(width)) for y in range(top - 1, bottom - 1, -1)]
    return Glyph(rows, top, advance)


def key_cap(glyphs, face, name):
    """The cap of the key called `name`: a plate with rounded corners and the name cut out of it, one
    pixel over the capitals and one under the line. A name is cut in capitals without accents, as keys
    print it; None when a letter of it is not drawn."""
    plain = "".join(c for c in unicodedata.normalize("NFD", name.upper()) if not unicodedata.combining(c))
    cap_top = glyphs["H"].top
    hole = set()
    pen = face.cap_pad
    for letter in plain:
        if letter == " ":
            pen += face.space - 1
            continue
        glyph = glyphs.get(letter)
        if glyph is None:
            return None
        # Arrows and other low marks stand in the middle of the cap.
        lift = (cap_top - len(glyph.rows)) // 2 - (glyph.top - len(glyph.rows)) if not letter.isalnum() and letter not in ".,;:'" else 0
        hole |= {(pen + x, y + lift) for x, y in glyph.pixels() if 0 <= y + lift < cap_top}
        pen += glyph.advance
    width = pen - 1 + face.cap_pad
    # A key is never narrower than it is tall, less two.
    least = cap_top + 2
    if width < least:
        push = (least - width) // 2
        hole = {(x + push, y) for x, y in hole}
        width = least
    plate = {(x, y) for x in range(width) for y in range(-1, cap_top + 1)}
    plate -= {(0, -1), (0, cap_top), (width - 1, -1), (width - 1, cap_top)}
    return from_pixels(plate - hole, width + 1)


def build_face(face, drawn, keys):
    """(glyph names in order, glyphs by name, letter to name, key name to glyph name)."""
    glyphs = {}
    for letter, glyph in drawn.items():
        glyphs[letter] = glyph
    if "\u0131" in glyphs:
        for letter in COMPOSED:
            if letter not in glyphs:
                made = compose(glyphs, face, letter)
                if made is not None:
                    glyphs[letter] = made
    if face.bold:
        glyphs = {letter: embolden(glyph) if drawn.get(letter, glyph).bold else glyph for letter, glyph in glyphs.items()}
    glyphs[" "] = Glyph([], 0, face.space)
    for letter, other in SAME.items():
        if other in glyphs and letter not in glyphs:
            glyphs[letter] = glyphs[other]
    order = sorted(glyphs)
    caps = {}
    for name in keys:
        cap = key_cap(glyphs, face, name)
        if cap is None or any(letter not in glyphs for letter in name):
            raise LettersError(f"{KEYS_FILE}: '{name}' has a letter {face.name} does not draw")
        caps[name] = cap
    return order, glyphs, caps


# --- Outlines -------------------------------------------------------------------------------------


def outline(pixels):
    """The edges of `pixels` as closed paths of corner points, outer paths clockwise (y up)."""
    edges = {}
    for x, y in pixels:
        if (x, y + 1) not in pixels:
            edges.setdefault((x, y + 1), []).append((x + 1, y + 1))
        if (x + 1, y) not in pixels:
            edges.setdefault((x + 1, y + 1), []).append((x + 1, y))
        if (x, y - 1) not in pixels:
            edges.setdefault((x + 1, y), []).append((x, y))
        if (x - 1, y) not in pixels:
            edges.setdefault((x, y), []).append((x, y + 1))
    paths = []
    while edges:
        start = min(edges)
        path = [start]
        came = None
        at = start
        while True:
            ways = edges[at]
            if len(ways) == 1 or came is None:
                to = min(ways)
            else:
                # Two pixels touch by a corner: turn right, so each keeps its own path.
                right = (came[1], -came[0])
                to = next((way for way in ways if (way[0] - at[0], way[1] - at[1]) == right), min(ways))
            ways.remove(to)
            if not ways:
                del edges[at]
            came = (to[0] - at[0], to[1] - at[1])
            at = to
            if at == start:
                break
            path.append(at)
        corners = [p for i, p in enumerate(path) if not _straight(path[i - 1], p, path[(i + 1) % len(path)])]
        paths.append(corners)
    return paths


def _straight(a, b, c):
    return (a[0] == b[0] == c[0]) or (a[1] == b[1] == c[1])


# --- TrueType -------------------------------------------------------------------------------------


def _glyf(glyph, unit, lift):
    pixels = {(x, y + lift) for x, y in glyph.pixels()}
    if not pixels:
        return b"", (0, 0, 0, 0), 0, 0
    paths = [[(x * unit, y * unit) for x, y in path] for path in outline(pixels)]
    points = [p for path in paths for p in path]
    box = (min(x for x, _ in points), min(y for _, y in points), max(x for x, _ in points), max(y for _, y in points))
    out = bytearray(struct.pack(">hhhhh", len(paths), *box))
    end = -1
    for path in paths:
        end += len(path)
        out += struct.pack(">H", end)
    out += struct.pack(">H", 0)
    out += bytes([1] * len(points))
    for axis in (0, 1):
        last = 0
        for point in points:
            out += struct.pack(">h", point[axis] - last)
            last = point[axis]
    while len(out) % 4:
        out.append(0)
    return bytes(out), box, len(points), len(paths)


def _cmap(codes):
    """A format 4 table of `codes` (code point to glyph index)."""
    runs = []
    for code in sorted(codes):
        if runs and code == runs[-1][1] + 1 and codes[code] - code == runs[-1][2]:
            runs[-1][1] = code
        else:
            runs.append([code, code, codes[code] - code])
    runs.append([0xFFFF, 0xFFFF, 1])
    count = len(runs)
    power = 1
    selector = 0
    while power * 2 <= count:
        power *= 2
        selector += 1
    body = struct.pack(">HHHH", count * 2, power * 2, selector, count * 2 - power * 2)
    body += b"".join(struct.pack(">H", run[1]) for run in runs) + struct.pack(">H", 0)
    body += b"".join(struct.pack(">H", run[0]) for run in runs)
    body += b"".join(struct.pack(">H", run[2] & 0xFFFF) for run in runs)
    body += struct.pack(">H", 0) * count
    table = struct.pack(">HHH", 4, len(body) + 6, 0) + body
    return struct.pack(">HHHHLHHL", 0, 2, 0, 3, 20, 3, 1, 20) + table


def _gsub(ligatures):
    """The ligature table: `ligatures` maps a tuple of glyph indices to the one that takes its place."""
    firsts = sorted({sequence[0] for sequence in ligatures})
    sets = []
    for first in firsts:
        entries = sorted((s for s in ligatures if s[0] == first), key=lambda s: (-len(s), s))
        tables = [struct.pack(">HH", ligatures[s], len(s)) + b"".join(struct.pack(">H", g) for g in s[1:]) for s in entries]
        at = 2 + 2 * len(tables)
        head = struct.pack(">H", len(tables))
        for table in tables:
            head += struct.pack(">H", at)
            at += len(table)
        sets.append(head + b"".join(tables))
    coverage = struct.pack(">HH", 1, len(firsts)) + b"".join(struct.pack(">H", g) for g in firsts)
    at = 6 + 2 * len(sets)
    subtable = struct.pack(">HHH", 1, at, len(sets))
    at += len(coverage)
    for one in sets:
        subtable += struct.pack(">H", at)
        at += len(one)
    subtable += coverage + b"".join(sets)
    lookup = struct.pack(">HHHH", 4, 0, 1, 8) + subtable
    lookups = struct.pack(">HH", 1, 4) + lookup
    features = struct.pack(">H4sH", 1, b"liga", 8) + struct.pack(">HHH", 0, 1, 0)
    language = struct.pack(">HHHH", 0, 0xFFFF, 1, 0)
    script = struct.pack(">HH", 4, 0) + language
    scripts = struct.pack(">H4sH4sH", 2, b"DFLT", 14, b"latn", 14) + script
    scripts_at = 10
    features_at = scripts_at + len(scripts)
    lookups_at = features_at + len(features)
    return struct.pack(">HHHHH", 1, 0, scripts_at, features_at, lookups_at) + scripts + features + lookups


def _name(face):
    postscript = face.name.replace(" ", "")
    records = [(0, COPYRIGHT), (1, face.name), (2, "Regular"), (3, postscript), (4, face.name), (5, "Version 1.0"), (6, postscript)]
    head = struct.pack(">HHH", 0, len(records), 6 + 12 * len(records))
    strings = b""
    for number, text in records:
        data = text.encode("utf-16-be")
        head += struct.pack(">HHHHHH", 3, 1, 0x409, number, len(data), len(strings))
        strings += data
    return head + strings


def _checksum(data):
    data = data + b"\0" * (-len(data) % 4)
    return sum(struct.unpack(f">{len(data) // 4}L", data)) & 0xFFFFFFFF


def to_ttf(face, order, glyphs, caps):
    """The face as a TrueType file."""
    unit = UPEM // face.em
    box_rows = ["#" * (face.x_height - 1)] + ["#" + "." * (face.x_height - 3) + "#"] * (glyphs["H"].top - 2) + ["#" * (face.x_height - 1)]
    shapes = [Glyph(box_rows, glyphs["H"].top, face.x_height)]
    index = {}
    for letter in order:
        index[letter] = len(shapes)
        shapes.append(glyphs[letter])
    ligatures = {}
    for name in sorted(caps):
        ligatures[tuple(index[letter] for letter in f"[{name}]")] = len(shapes)
        shapes.append(caps[name])
    glyf = b""
    loca = [0]
    metrics = b""
    boxes = []
    most_points = most_paths = widest = 0
    for shape in shapes:
        data, box, points, paths = _glyf(shape, unit, face.descent)
        glyf += data
        loca.append(len(glyf))
        advance = shape.advance * unit
        metrics += struct.pack(">Hh", advance, box[0])
        boxes.append((box, advance))
        most_points = max(most_points, points)
        most_paths = max(most_paths, paths)
        widest = max(widest, advance)
    filled = [(box, advance) for box, advance in boxes if box != (0, 0, 0, 0)]
    x_min = min(box[0] for box, _ in filled)
    y_min = min(box[1] for box, _ in filled)
    x_max = max(box[2] for box, _ in filled)
    y_max = max(box[3] for box, _ in filled)
    ascent, descent = face.em * unit, 0
    head = struct.pack(">LLLLHHQQhhhhHHhhh", 0x00010000, 0x00010000, 0, 0x5F0F3CF5, 0x000B, UPEM, 0, 0, x_min, y_min, x_max, y_max, 0, face.em, 2, 1, 0)
    hhea = struct.pack(">LhhhHhhhhhhhhhhhH", 0x00010000, ascent, -descent, 0, widest, min(box[0] for box, _ in filled), min(advance - box[2] for box, advance in filled), x_max, 1, 0, 0, 0, 0, 0, 0, 0, len(shapes))
    maxp = struct.pack(">LHHHHHHHHHHHHHH", 0x00010000, len(shapes), most_points, most_paths, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0, 0)
    codes = {ord(letter): at for letter, at in index.items()}
    average = sum(advance for _, advance in boxes) // len(boxes)
    os2 = struct.pack(">HhHHHhhhhhhhhhhh10sLLLL4sHHHhhhHHLLhhHHH", 4, average, 700 if face.bold else 400, 5, 0, UPEM // 2, UPEM // 2, 0, UPEM // 8, UPEM // 2, UPEM // 2, 0, UPEM // 2, UPEM // 16, UPEM // 4, 0, bytes(10), 0x3, 0, 0, 0, b"NVTA", 0x40, min(codes), min(max(codes), 0xFFFF), ascent, -descent, 0, max(ascent, y_max), max(descent, -y_min), 1, 0, face.x_height * unit, glyphs["H"].top * unit, 0, 32, max(len(s) for s in ligatures) if ligatures else 1)
    post = struct.pack(">LLhhLLLLL", 0x00030000, 0, -unit, unit, 0, 0, 0, 0, 0)
    tables = {
        b"OS/2": os2, b"cmap": _cmap(codes), b"glyf": glyf, b"head": head, b"hhea": hhea, b"hmtx": metrics,
        b"loca": b"".join(struct.pack(">L", at) for at in loca), b"maxp": maxp, b"name": _name(face), b"post": post,
    }
    if ligatures:
        tables[b"GSUB"] = _gsub(ligatures)
    count = len(tables)
    power = 1
    selector = 0
    while power * 2 <= count:
        power *= 2
        selector += 1
    out = struct.pack(">LHHHH", 0x00010000, count, power * 16, selector, count * 16 - power * 16)
    at = 12 + 16 * count
    body = b""
    head_at = 0
    for tag in sorted(tables):
        data = tables[tag]
        if tag == b"head":
            head_at = at + len(body)
        out += struct.pack(">4sLLL", tag, _checksum(data), at + len(body), len(data))
        body += data + b"\0" * (-len(data) % 4)
    font = bytearray(out + body)
    struct.pack_into(">L", font, head_at + 8, (0xB1B0AFBA - _checksum(bytes(font))) & 0xFFFFFFFF)
    return bytes(font)


# --- The sheet ------------------------------------------------------------------------------------


def width_of(text, glyphs):
    return sum(glyphs[letter].advance for letter in text)


def draw(image, text, x, y, glyphs, colour):
    """Paints `text` on `image` with its line at row `y`."""
    for letter in text:
        glyph = glyphs[letter]
        for px, py in glyph.pixels():
            if 0 <= x + px < image.width and 0 <= y - 1 - py < image.height:
                at = ((y - 1 - py) * image.width + x + px) * 4
                image.pixels[at:at + 4] = bytes(colour)
        x += glyph.advance
    return x


def sheet(faces):
    """Every letter and key of each face, in rows, to look at."""
    image = png.Image(480, 1000)
    for i in range(0, len(image.pixels), 4):
        image.pixels[i:i + 4] = bytes((34, 32, 52, 255))
    y = 4
    for face, (order, glyphs, caps) in faces:
        row = face.em + 6
        x = 4
        y += row
        for shape in [glyphs[letter] for letter in order] + [caps[name] for name in sorted(caps)]:
            if x + shape.advance > image.width - 4:
                x = 4
                y += row
            draw(image, "x", x, y, {"x": shape}, (255, 237, 222, 255))
            x += shape.advance + 2
        y += row
    return image


def read_keys(path):
    """The key names, one a line."""
    names = []
    for line in path.read_text(encoding="utf-8").splitlines():
        name = line.strip()
        if name and not name.startswith("# "):
            if name in names:
                raise LettersError(f"{path.name}: '{name}' is there twice")
            names.append(name)
    return names


def build(letters_dir):
    keys = read_keys(letters_dir / KEYS_FILE)
    return [(face, build_face(face, read(letters_dir / f"{face.key}.txt"), keys)) for face in FACES.values()]


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--letters", type=pathlib.Path, default=DEFAULT_LETTERS)
    parser.add_argument("--out", type=pathlib.Path, default=DEFAULT_OUT)
    parser.add_argument("--sheet", type=pathlib.Path)
    args = parser.parse_args(argv)
    try:
        faces = build(args.letters)
    except (LettersError, OSError) as error:
        print(f"letters: {error}", file=sys.stderr)
        return 1
    args.out.mkdir(parents=True, exist_ok=True)
    for face, (order, glyphs, caps) in faces:
        path = args.out / f"{face.name.replace(' ', '')}.ttf"
        path.write_bytes(to_ttf(face, order, glyphs, caps))
        print(f"letters: {path.name}, {len(order)} letters, {len(caps)} keys")
    if args.sheet is not None:
        png.write_png(args.sheet, sheet(faces))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
