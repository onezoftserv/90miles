#!/usr/bin/env python3
"""Paints the title's picture (la-portada): Havana at sundown from the water, in the master palette.

`title_sky.png` (640x160) is the sky down to the horizon: dithered bands, stars, high thin cloud and the
sun half under. `title_clouds.png` (640x64) is a bank of cloud that wraps, drawn over the sky a little
at a time. `title_city.png` (320x56) is the shore left behind: the Malecon, the dome, the tall hotel
and the castle with its light. The sea under them is `scenes/shell/sea.gdshader`. No outside pack.

Usage: python3 -I tools/art/title.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, key_at, line, noise, rect, soft_noise  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
WIDTH, HORIZON = 640, 160
SUN = (501, 160, 36)
# The order a 4x4 dither turns its pixels on.
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
# The sky from its top to the horizon: a colour and the row it is whole at.
SKY = (("n", 0), ("i", 40), ("P", 82), ("R", 112), ("o", 134), ("t", 149), ("T", 158))


def dither(x, y, amount):
    return amount * 16 > BAYER[y % 4][x % 4] + 0.5


def sky():
    image = canvas(WIDTH, HORIZON)
    for y in range(HORIZON):
        for x in range(WIDTH):
            # The bands bow down away from the sun, as the glow does.
            away = abs(x - SUN[0]) / WIDTH
            row = y - away * away * 34
            key = SKY[0][0]
            for (one, top), (two, low) in zip(SKY, SKY[1:]):
                if row >= low:
                    key = two
                elif row > top:
                    # Flat for the first part of a band, then a dithered step into the next.
                    step = ((row - top) / (low - top) - 0.45) / 0.55
                    key = two if step > 0 and dither(x, y, step) else one
                    break
            dot(image, x, y, key)
    for i in range(90):
        x, y = int(noise(i, 1) * WIDTH), int(noise(i, 2) ** 1.6 * 70)
        dot(image, x, y, ("C", "1", "w", "s")[i % 4] if y < 44 else "m")
        if i % 15 == 0 and y < 46:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                dot(image, x + dx, y + dy, "U")
    # High thin cloud: long combed streaks that catch the light from under.
    for i, (cx, cy, half) in enumerate(((104, 58, 80), (560, 64, 84), (330, 84, 60), (56, 92, 50), (604, 98, 46), (196, 112, 60), (516, 88, 34))):
        for k in range(3):
            y = cy + k * 3
            shift = int(noise(i, k, 5) * 40) - 20
            reach = int(half * (1 - 0.28 * k))
            for dx in range(-reach, reach + 1):
                x = cx + shift + dx
                thin = 1 - (dx / reach) ** 2
                if soft_noise(x, y * 5, 14, 40 + i) < 0.2 + 0.55 * thin:
                    low = cy > 80
                    dot(image, x, y, "o" if low else "R")
                    if soft_noise(x, y * 5, 9, 60 + i) < 0.42 * thin:
                        dot(image, x, y + 1, "T" if low else "2")
    cx, cy, r = SUN
    for y in range(cy - r - 7, cy):
        for x in range(cx - r - 7, cx + r + 8):
            d = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
            if d < r:
                dot(image, x, y, "W" if d < r - 11 else "4" if d < r - 1 else "y")
            elif d < r + 6 and dither(x, y, 0.62 - (d - r) / 11):
                dot(image, x, y, "T")
    # Two bars of cloud over the sun's face.
    for y, x0, x1 in ((143, 470, 514), (144, 464, 524), (145, 473, 510), (152, 492, 536), (153, 486, 539)):
        line(image, x0, y, x1, y, "o")
    return image


def clouds():
    """A bank of cumulus standing on the horizon, lit along its tops; it wraps at 640 px."""
    high = 64
    image = canvas(WIDTH, high)
    heaps = ((80, 64, 20), (112, 60, 15), (52, 66, 13), (216, 64, 12), (236, 62, 17), (262, 66, 13), (340, 66, 11), (362, 60, 21), (390, 54, 25),
             (420, 62, 19), (444, 66, 12), (546, 66, 12), (568, 62, 16), (596, 58, 20), (624, 64, 14))
    puffs = []
    for i, (hx, hy, hr) in enumerate(heaps):
        puffs.append((hx, hy, hr))
        for k in range(5):
            a = math.pi * (1.08 + 0.21 * k)
            puffs.append((hx + math.cos(a) * hr * 0.8, hy + math.sin(a) * hr * 0.62, hr * (0.36 + 0.24 * noise(i, k, 7))))
    for y in range(high):
        for x in range(WIDTH):
            best = None
            for px, py, pr in puffs:
                dx = (x + 0.5 - px + WIDTH / 2) % WIDTH - WIDTH / 2
                dy = y + 0.5 - py
                d = math.hypot(dx, dy)
                if d < pr:
                    lit = -dy / pr * 0.8 + dx / pr * 0.35 + (d / pr) * 0.25
                    if best is None or lit > best:
                        best = lit
            if best is None:
                continue
            # The foot of the bank sinks into the haze.
            best -= max(0, y - 46) * 0.035
            for key, cut in (("4", 0.98), ("2", 0.78), ("m", 0.52), ("R", 0.3), ("P", -0.1)):
                if best > cut or (best > cut - 0.12 and dither(x, y, (best - cut + 0.12) / 0.12)):
                    dot(image, x, y, key)
                    break
            else:
                dot(image, x, y, "i")
    return image


def city():
    """The shore they leave: a row of buildings on the sea wall, dark against the glow, lamps coming on."""
    wide, high = 320, 56
    image = canvas(wide, high)
    foot = high - 5

    def block(x, w, h, key="i", rows=0, step=4, floors=5):
        rect(image, x, foot - h, w, h, key)
        line(image, x + w - 1, foot - h, x + w - 1, foot - 1, "P")
        line(image, x, foot - h, x + w - 1, foot - h, "P")
        for fy in range(foot - h + 3, foot - 2, floors):
            for fx in range(x + 2, x + w - 2, step):
                n = noise(fx, fy, 11)
                if n < 0.34:
                    dot(image, fx, fy, "y" if n < 0.12 else "o")
                    if n < 0.05:
                        dot(image, fx + 1, fy, "y")
                elif n < 0.6:
                    dot(image, fx, fy, "n")

    x = -2
    k = 0
    # The back row, hazier; then the front one on the wall.
    while x < 268:
        w = 9 + int(noise(k, 21) * 15)
        h = 9 + int(noise(k, 22) * 15 * (1 - x / 420))
        rect(image, x, foot - h, w, h, "P")
        line(image, x, foot - h, x + w - 1, foot - h, "R")
        x += w
        k += 1
    x = -3
    while x < 250:
        w = 11 + int(noise(k, 23) * 17)
        h = 7 + int(noise(k, 24) * 13 * (1 - x / 460))
        block(x, w, h)
        if noise(k, 25) < 0.4:
            rect(image, x + 3, foot - h - 3, 4, 3, "i")  # a water tank
            line(image, x + 3, foot - h - 3, x + 6, foot - h - 3, "P")
        elif noise(k, 26) < 0.5:
            line(image, x + w // 2, foot - h - 6, x + w // 2, foot - h - 1, "i")  # an aerial
            line(image, x + w // 2 - 1, foot - h - 5, x + w // 2 + 1, foot - h - 5, "i")
        x += w + (2 if noise(k, 27) < 0.25 else 0)
        k += 1
    # The tall hotel and its square brother.
    block(30, 17, 38)
    block(34, 9, 42)
    block(206, 13, 27)
    # The dome on its drum, with a lantern.
    rect(image, 104, foot - 15, 46, 15, "i")
    line(image, 104, foot - 15, 149, foot - 15, "P")
    for cx in range(107, 149, 4):
        line(image, cx, foot - 12, cx, foot - 4, "n")
    rect(image, 117, foot - 21, 20, 6, "i")
    line(image, 117, foot - 21, 136, foot - 21, "P")
    for cx in range(119, 136, 3):
        line(image, cx, foot - 19, cx, foot - 16, "o")
    for dy in range(12):
        half = round(9 * math.sqrt(1 - ((11 - dy) / 12) ** 2))
        line(image, 127 - half, foot - 33 + dy, 126 + half, foot - 33 + dy, "i")
        dot(image, 126 + half, foot - 33 + dy, "R")
        if half > 3:
            dot(image, 126 + half // 2, foot - 33 + dy, "P")
    rect(image, 125, foot - 38, 4, 5, "i")
    dot(image, 126, foot - 36, "y")
    line(image, 126, foot - 42, 126, foot - 39, "i")
    # A church's two towers.
    for tx in (168, 180):
        rect(image, tx, foot - 23, 6, 23, "i")
        line(image, tx + 5, foot - 23, tx + 5, foot - 1, "P")
        line(image, tx + 1, foot - 25, tx + 4, foot - 25, "i")
        line(image, tx + 2, foot - 27, tx + 3, foot - 26, "i")
        dot(image, tx + 2, foot - 19, "o")
    rect(image, 174, foot - 16, 6, 16, "i")
    # The sea wall with its lamps, down to the bay's mouth.
    rect(image, 0, foot, 262, 3, "n")
    line(image, 0, foot, 261, foot, "P")
    for lx in range(6, 260, 15):
        line(image, lx, foot - 5, lx, foot - 1, "n")
        dot(image, lx, foot - 6, "y")
    # Across the mouth: the castle's rock, its walls and its light.
    for cx in range(270, 320):
        s = (cx - 270) / 50
        top = foot - round(3 + 13 * math.sin(min(1.0, s * 1.5) * math.pi / 2) - max(0, s - 0.72) * 34)
        for y in range(top, foot + 3):
            dot(image, cx, y, "n" if y > top + 5 or noise(cx // 3, y // 2, 31) < 0.25 else "i")
        dot(image, cx, top, "P")
    rect(image, 280, foot - 22, 24, 9, "i")
    line(image, 280, foot - 22, 303, foot - 22, "R")
    for cx in range(281, 303, 4):
        rect(image, cx, foot - 24, 2, 2, "i")
    rect(image, 286, foot - 40, 5, 18, "i")
    line(image, 290, foot - 40, 290, foot - 23, "R")
    line(image, 285, foot - 41, 291, foot - 41, "P")
    rect(image, 287, foot - 45, 3, 4, "y")
    dot(image, 288, foot - 44, "w")
    line(image, 287, foot - 46, 289, foot - 46, "i")
    dot(image, 288, foot - 47, "i")
    # The last two rows are the shore's own dark in the water.
    for y in (foot + 3, foot + 4):
        for cx in range(wide):
            if key_at(image, cx, foot + 2) not in (".", None) and soft_noise(cx, y * 9, 7, 33) < (0.7 if y == foot + 3 else 0.42):
                dot(image, cx, y, "i")
    return image


PICTURES = {"title_sky": sky, "title_clouds": clouds, "title_city": city}


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    folder = parser.parse_args().out
    for name, paint in PICTURES.items():
        png.write_png(folder / (name + ".png"), paint())
        print("title.py: %s" % name)


if __name__ == "__main__":
    main()
