"""The brush box of the own-work painters (la-isla-de-nuevo): palette keys, steady noise and the few
shapes that the ground, the buildings and the boats are built from. Standard library only; the same
call always paints the same pixels.

A picture is a `png.Image`; a colour is one letter of KEYS (`docs/ART_RULES.md` has the ramps). "." is clear.
"""
import math

import png

# One letter a palette colour. The ramps read dark to light.
KEYS = {
    "k": "#000000", "n": "#222034", "p": "#45283c", "b": "#663931", "B": "#8f563b", "o": "#df7126", "t": "#d9a066",
    "T": "#eec39a", "y": "#fbf236", "g": "#99e550", "G": "#6abe30", "e": "#37946e", "v": "#4b692f", "V": "#524b24",
    "q": "#323c39", "i": "#3f3f74", "u": "#306082", "U": "#5b6ee1", "l": "#639bff", "c": "#5fcde4", "C": "#cbdbfc",
    "w": "#ffffff", "s": "#9badb7", "a": "#847e87", "d": "#696a6a", "D": "#595652", "P": "#76428a", "r": "#ac3232",
    "R": "#d95763", "m": "#d77bba", "O": "#8f974a", "h": "#8a6f30", "1": "#ffedde", "2": "#dca68d", "3": "#b57251",
    "4": "#f6dcb4", "5": "#e4b488", "6": "#c08a5a", "7": "#2a5578", "8": "#3a6f92", "9": "#4a85a8", "z": "#8fe0f0",
    # la-isla-de-nuevo: cream sand, warm limestone and tropical water.
    "S": "#efcf9c", "Z": "#e6bf88", "W": "#fae8c4", "F": "#a8a091", "E": "#cdc5b3",
    "J": "#1f649c", "K": "#2670a8", "L": "#2b93bd", "M": "#45a9cf", "N": "#2fa9c4", "Q": "#3bb8cf",
    "X": "#4fc7d1", "Y": "#62d5d8", "x": "#8be8e0",
}
RGBA = {key: png.parse_colour(text) + (255,) for key, text in KEYS.items()}
RGBA["."] = (0, 0, 0, 0)
KEY_OF = {rgba[:3]: key for key, rgba in RGBA.items() if key != "."}


def noise(*words):
    """A steady number from 0 to 1 for a few whole numbers."""
    h = 0x9E3779B9
    for word in words:
        h ^= (int(word) & 0xFFFFFFFF)
        h = (h ^ (h >> 16)) * 0x85EBCA6B & 0xFFFFFFFF
        h = (h ^ (h >> 13)) * 0xC2B2AE35 & 0xFFFFFFFF
        h ^= h >> 16
    return h / 0x100000000


def soft_noise(x, y, period, salt, wrap=0):
    """Smooth noise from 0 to 1 on a lattice of `period` px; `wrap` (a multiple of it) makes it repeat."""
    gx, gy = math.floor(x / period), math.floor(y / period)
    fx, fy = x / period - gx, y / period - gy
    fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
    n = wrap // period if wrap else 0

    def at(ix, iy):
        return noise(ix % n if n else ix, iy % n if n else iy, salt)
    top = at(gx, gy) * (1 - fx) + at(gx + 1, gy) * fx
    low = at(gx, gy + 1) * (1 - fx) + at(gx + 1, gy + 1) * fx
    return top * (1 - fy) + low * fy


def canvas(width, height, key="."):
    image = png.blank(width, height)
    if key != ".":
        rect(image, 0, 0, width, height, key)
    return image


def dot(image, x, y, key, wrap=False):
    if wrap:
        x, y = x % image.width, y % image.height
    if 0 <= x < image.width and 0 <= y < image.height:
        image.set(x, y, RGBA[key])


def key_at(image, x, y):
    if not (0 <= x < image.width and 0 <= y < image.height) or not image.alpha(x, y):
        return "."
    return KEY_OF.get(image.get(x, y)[:3], "?")


def rect(image, x, y, width, height, key):
    for yy in range(y, y + height):
        for xx in range(x, x + width):
            dot(image, xx, yy, key)


def line(image, x0, y0, x1, y1, key, wrap=False):
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(steps + 1):
        dot(image, round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps), key, wrap)


def stamp(image, rows, x, y, wrap=False):
    """Pastes rows of keys, "." skipping, with their top left at x, y."""
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key not in ". ":
                dot(image, x + dx, y + dy, key, wrap)


def polygon(image, points, key):
    """Fills a polygon (pixel centres inside it)."""
    low, high = min(p[1] for p in points), max(p[1] for p in points)
    for y in range(math.floor(low), math.ceil(high) + 1):
        crossings = []
        for (x0, y0), (x1, y1) in zip(points, points[1:] + points[:1]):
            if (y0 <= y + 0.5 < y1) or (y1 <= y + 0.5 < y0):
                crossings.append(x0 + (y + 0.5 - y0) * (x1 - x0) / (y1 - y0))
        crossings.sort()
        for left, right in zip(crossings[::2], crossings[1::2]):
            for x in range(math.ceil(left - 0.5), math.ceil(right - 0.5)):
                dot(image, x, y, key)


def ellipse(image, cx, cy, rx, ry, key):
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            if ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1:
                dot(image, x, y, key)


def ball(image, cx, cy, rx, ry, ramp, wrap=False, cut=(0.05, 0.42, 0.72)):
    """A round volume lit from the top left: `ramp` runs dark to light, `cut` are the shares of light at
    which the next colour starts."""
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            d = nx * nx + ny * ny
            if d > 1:
                continue
            light = -0.5 * nx - 0.62 * ny + 0.6 * math.sqrt(1 - d)
            index = sum(1 for level in cut[:len(ramp) - 1] if light > level)
            dot(image, x, y, ramp[index], wrap)


def outline(image, key, inside=False, corners=False):
    """A closed 1 px line round every drawn shape: grown into the clear pixels, or `inside` on its own edge."""
    source = image.copy()
    sides = ((1, 0), (-1, 0), (0, 1), (0, -1)) + (((1, 1), (-1, 1), (1, -1), (-1, -1)) if corners else ())
    for y in range(image.height):
        for x in range(image.width):
            drawn = source.alpha(x, y) > 0
            if drawn != inside:
                continue
            for dx, dy in sides:
                nx, ny = x + dx, y + dy
                near = 0 <= nx < image.width and 0 <= ny < image.height and source.alpha(nx, ny) > 0
                if near != inside:
                    dot(image, x, y, key)
                    break
    return image


def over(image, top, x=0, y=0):
    """`top` laid on `image` at x, y; its clear pixels show what is under."""
    for yy in range(top.height):
        for xx in range(top.width):
            pixel = top.get(xx, yy)
            if pixel[3] and 0 <= x + xx < image.width and 0 <= y + yy < image.height:
                image.set(x + xx, y + yy, pixel)
    return image


def mirrored(image):
    out = png.blank(image.width, image.height)
    for y in range(image.height):
        for x in range(image.width):
            out.set(image.width - 1 - x, y, image.get(x, y))
    return out


def recoloured(image, table):
    """A copy with the keys of `table` turned into its values."""
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            key = key_at(image, x, y)
            if key in table:
                out.set(x, y, RGBA[table[key]])
    return out
