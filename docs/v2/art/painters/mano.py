"""Paints the card of the raised hands ("A mano alzada"): python3 -I mano.py

Sheets, in docs/v2/art/sheets/: manos.png, 48x15, a hand for each place of the party (12x15, PLACES), and
mano_flecha.png, 26x13, the arrow's post pointing left and right (13x13).
Boards, in docs/v2/art/boards/mano_*.png. Page: docs/v2/art/a-mano-alzada.md
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import kit  # noqa: E402
import medidas_cunos as box  # noqa: E402
import png  # noqa: E402
from medidas_cunos import text_width, wrapped  # noqa: E402
from paint import canvas, recoloured, stamp  # noqa: E402
from ventana_kit import SHEET, Face, check, fits, over, plate, plate_of, rect, write  # noqa: E402

PLACES = ("blue", "red", "yellow", "green")
HAND = (12, 15)
# M and D: the player's own cloth where the light falls on it, and in the shade. The friend's shape goes on the palm in ink.
PALM = (
    "......n.n...",
    "....nnMnMn..",
    "...nMnMnMnn.",
    "...nMnMnMnMn",
    ".nnnMnMnMnMn",
    "nMnnMnMnMnMn",
    "nMMnMMMMMMMn",
    "nMMMMMMMMMMn",
    ".nMMMMMMMMMn",
    ".nDMMMMMMMMn",
    "..nDMMMMMMMn",
    "...nDMMMMDn.",
    "....nDDDDn..",
    "....nwwwwn..",
    "....nnnnnn..",
)
SHAPES = (("....", "nnnn", "nnnn", "nnnn", "nnnn"), (".nnn.", "n...n", "n...n", "n...n", ".nnn."),
          ("..n..", ".nnn.", "nnnnn", ".nnn.", "..n.."), (".....", "..n..", ".nnn.", ".nnn.", "nnnnn"))
FLECHA = (
    "....nn.......",
    "...nZn.......",
    "..nZZnnnnnnn.",
    ".nZZZZZZZZZtn",
    "nZZTTnnTnnTtn",
    ".nTTTTTTTTTtn",
    "..nTTnnnnnnn.",
    "...ntnttn....",
    "....nnttn....",
    ".....nttn....",
    ".....nttn....",
    ".....nBBn....",
    "......nn.....",
)
FLECHA_SIZE = (13, 13)

TITLE = ("A mano alzada: %d s", "Show of hands: %d s")
FARO = ("El cayo del faro", "The lighthouse cay")
REEF = ("El cayo del arrecife", "The reef cay")
# Every name a heading can have, and every small print (`el-amarillo` and `mas-letra-chiquita`): all of them are measured.
NAMES = (FARO, REEF, ("El faro a oscuras", "The dark lighthouse"), ("El hoyo azul", "The blue hole"),
         ("El cayo del manglar", "The mangrove cay"), ("La desembocadura", "The river mouth"),
         ("El cayo de piedra", "The rocky cay"), ("La cantera", "The quarry"),
         ("El cayo de la tormenta", "The storm cay"), ("El hotel a medio hacer", "The half-built hotel"),
         ("El arrecife del naufragio", "The shipwreck reef"), ("El cementerio de yates", "The yacht graveyard"),
         ("El último banco", "The last sandbar"), ("La boya", "The buoy"))
PRINTS = {
    "veril": ("por el veril. Mucho más corto, dos tiburones más.", "along the drop-off. Much shorter, two extra sharks."),
    "bajo": ("por el bajo. Sin tiburones, largo y con yerba.", "over the shoals. No sharks, long and weedy."),
    "lancha": ("con el guardacostas. To' barrido: ni basura ni na' que recoger.",
               "with the cutter. Swept clean: no trash, nothing to pick up."),
    "crucero": ("detrás del crucero. Más que recoger y más que esquivar.",
                "behind the cruise ship. More to pick up, more to dodge."),
    "vecina": ("con la otra balsa. Compañía, si les caes bien.", "with the other raft. Company, if they'll have you."),
    "novedad": ("sin novedad.", "nothing to report."),
    "corriente": ("con corriente de lao. Mucho más corto, y a remar.",
                  "with a crosscurrent. Much shorter, but you have to paddle."),
    "neblina": ("con neblina. Mar quieta. Lo bueno y lo malo se ven tarde.",
                "in fog. Calm sea. The good and the bad both show up late."),
    "turbonada": ("con turbonada. Agua pa' llevar, si queda en qué llevarla.",
                  "with a squall. Water to go, if you've got room left for it."),
    "avioneta": ("y de día pasa la avioneta. Al que ve: agua y guardacostas.",
                 "and a plane by day. Sees you? Water, then the American cutter."),
    "visita": ("y viene visita. La guardia pa' la punta, y su chalupa sola.",
               "and company's coming. Guards to the point, dinghy unattended."),
    "ya_paso": ("y allá ya pasó lo que iba a pasar.", "and whatever was going to happen there already did."),
}


def hand(place):
    """The open hand of one place: its cloth's tones, and its shape on the palm."""
    light, base, dark, _ = kit.PLAYERS[PLACES[place]]
    out = canvas(*HAND)
    tones = {"M": base, "D": dark} if place == 2 else {"M": light, "D": base}  # the light of the yellow cloth is white
    for y, row in enumerate(PALM):
        for x, letter in enumerate(row):
            if letter in tones:
                out.set(x, y, tuple(int(tones[letter][i:i + 2], 16) for i in (1, 3, 5)) + (255,))
            elif letter != ".":
                stamp(out, (letter,), x, y)
    stamp(out, SHAPES[place], 5, 6)
    return out


def sheets():
    hands, boards = canvas(HAND[0] * 4, HAND[1]), canvas(26, 13)
    for place in range(4):
        over(hands, hand(place), place * HAND[0], 0)
    left = canvas(*FLECHA_SIZE)
    stamp(left, FLECHA, 0, 0)
    over(boards, left, 0, 0)
    for y in range(13):
        for x in range(13):
            boards.set(13 + 12 - x, y, left.get(x, y))
    SHEET.update({"manos": hands, "mano_flecha": boards})
    return {"manos": hands, "mano_flecha": boards}


def rows_of(name, told, width, look):
    return wrapped(f"{name}, {told}" if told else name, width, look.face)


def the_card(image, headings, up, shown, seconds, english, look, *, mine=0, keys=True, top=44, touch=False, voters=4):
    """The card, from its first row under the goal's. `headings`: two (name, print); `up`: the places with a hand up for
    each; `shown`: which one the arrow shows; `mine`: this player's place; `voters`: how many can vote."""
    words_wide = 288 if look.phone else 240
    line, cap = (16, 16) if look.phone else (10, 12)
    side, hands, gap = 18 if look.phone else 36, 4 * 12, 0 if touch else 3
    told = [rows_of(name, text, words_wide, look) for name, text in headings]
    fits(all(len(rows) <= 2 for rows in told), f"a heading of the vote takes three rows: {told}")
    block = [36 if touch else 33 if look.phone else 22] * 2
    head = 19 if touch else 21 if look.phone else 17
    wide, tall = 8 + side + words_wide + 4 + hands + 4, 4 + head + sum(block) + gap + 5
    fits(wide <= 370, f"the card of the vote takes {wide} px between the meters and the friends")
    x = 320 - wide // 2
    if not image:
        return top + tall
    over(image, plate("window_dark", wide, tall), x, top)
    title = TITLE[english] % seconds
    write(image, title, 320 - text_width(title, look.face) // 2, top + (4 if touch else 5), "1", look.face)
    y, spots = top + 3 + head, x + wide - 4 - hands
    rect(image, x + 6, y - 4, wide - 12, 2, "i")
    rect(image, x + 6, y - 4, (wide - 12) * seconds // 15, 2, "o" if seconds <= 5 else "y")
    for i, rows in enumerate(told):
        high = block[i] - (2 if touch else 0)
        # The row this player's hand is in: blue under its words, and the hands always on the window's dark.
        if touch:
            over(image, plate("button" if mine in up[i] else "slot_empty", spots - x - 7, high), x + 4, y)
        elif mine in up[i]:
            rect(image, x + 4, y, spots - x - 7, high, "u")
        if keys:
            low = y + (1 if look.phone else (high - cap) // 2)
            over(image, plate_of(box.ui("key_cap"), 13, cap, 3, 4), x + 7, low)
            write(image, "↑↓"[i], x + 7 + (13 - text_width("↑↓"[i], look.face) + 1) // 2,
                  low + (cap - box.glyphs(look.face)["H"].top) // 2 - 1, "n", look.face)
        if shown == i:
            under = look.phone and keys
            over(image, kit.cut(SHEET["mano_flecha"], 13 * i, 0, *FLECHA_SIZE), x + 7 + (0 if look.phone else 16),
                 y + high - 14 if under else y + (high - 13) // 2)
        start = y + (high - (len(rows) - 1) * line - (11 if look.phone else 9)) // 2 + (0 if look.phone else 1)
        for j, one in enumerate(rows):
            write(image, one, x + 8 + side, start + j * line, "1", look.face)
        for place in range(voters):  # each hand has the spot of its place on both rows, with a dot while it is not there
            if place in up[i]:
                over(image, kit.cut(SHEET["manos"], place * HAND[0], 0, *HAND), spots + place * 12, y + (high - 15) // 2)
            else:
                rect(image, spots + place * 12 + 5, y + high // 2, 2, 2, "i")
        y += block[i] + gap
        if i == 0 and gap:
            rect(image, x + 6, y - 2, wide - 12, 1, "i")
    return top + tall


def things_board():
    """The four hands beside their players, and with no colour; the two boards; at 6x."""
    board = canvas(236, 40, "T")
    hairs = ("hair_0", "hair_espendru", "hair_2", "hair_3")
    for place, name in enumerate(PLACES):
        over(board, kit.pose(kit.person(hair=hairs[place], cloth=kit.PLAYERS[name]), "down"), 2 + place * 42, 4)
        rect(board, 27 + place * 42, 12, 16, 19, "n")
        over(board, hand(place), 29 + place * 42, 14)
    rect(board, 172, 2, 60, 19, "n")
    for place in range(4):
        one = hand(place)
        grey = canvas(*HAND)
        for y in range(HAND[1]):
            for x in range(HAND[0]):
                r, g, b, a = one.get(x, y)
                if a:
                    level = round(0.3 * r + 0.59 * g + 0.11 * b)
                    grey.set(x, y, (level, level, level, 255))
        over(board, grey, 176 + place * 13, 4)
    rect(board, 172, 23, 60, 16, "n")
    over(board, SHEET["mano_flecha"], 188, 25)
    return kit.scaled(board, 6)


def on(base, x, y, places):
    """The friends on the island, each at a place of their own."""
    hairs = ("hair_0", "hair_espendru", "hair_2", "hair_3")
    for place, pose, fx, fy in places:
        sheet = kit.person(hair=hairs[place], cloth=kit.PLAYERS[PLACES[place]])
        kit.shadow(base, x + fx, y + fy, 12)
        over(base, kit.pose(sheet, pose), x + fx - 16, y + fy - 30)


def screen(name):
    """Half of a board of el-amarillo's, which is the game's own picture with him at the arrow, and the friends' window."""
    big = png.read_png(kit.BOARDS / f"{name}.png") if (kit.BOARDS / f"{name}.png").exists() else \
        png.read_png(kit.HERE.parent / "boards" / f"{name}.png")
    out = png.blank(640, 360)
    for y in range(360):
        for x in range(640):
            out.set(x, y, big.get(x * 2, y * 2))
    over(out, png.read_png(kit.CAPTURES / "hud_amigos.png"), 526, 4)
    return out


def main():
    for name, image in sheets().items():
        check(name, image)
        kit.write(image, name)
    kit.write(things_board(), "mano_cosas", kit.BOARDS)
    look, large = Face(False), Face(True)
    day = screen("amarillo_pantalla_dia")
    the_card(day, ((FARO[0], PRINTS["novedad"][0]), (REEF[0], PRINTS["veril"][0])), ({1}, {0, 3}), 0, 11, 0, look)
    large_day = png.read_png(kit.CAPTURES / "hud_grande.png")
    the_card(large_day, ((REEF[0], PRINTS["avioneta"][0]), (FARO[0], PRINTS["visita"][0])), ({0, 1, 2}, {3}), 0, 9, 0, large)
    kit.write(kit.scaled(kit.stacked([day, large_day], 8), 2), "mano_pantalla", kit.BOARDS)
    every = [(name, told) for name in NAMES for told in PRINTS.values()]
    for english in (0, 1):
        for which in (look, large):
            for touch in (False, True)[:1 + which.phone]:
                low = max(the_card(None, ((a[0][english], a[1][english]),) * 2, ((), ()), 0, 15, english, which, touch=touch)
                          for a in every)
                print(f"mano: the tallest card ends at y {low}: {'large' if which.phone else 'small'} letters"
                      f"{', to touch' if touch else ''}")
                fits(low <= 146, "the card of the vote reaches the player's name")
    cards = []
    for args in ((((FARO, "novedad"), (REEF, "veril")), ({1}, set()), 0, 15, 0, look, {"mine": 1}),
                 (((FARO, "novedad"), (REEF, "veril")), ({1, 2}, {0, 3}), 1, 4, 1, look, {}),
                 (((FARO, "avioneta"), (REEF, "lancha")), ({1}, {3}), 0, 13, 0, look, {"keys": False, "voters": 4}),
                 (((REEF, "avioneta"), (FARO, "visita")), ({0, 1, 2}, {3}), 0, 9, 0, large, {}),
                 (((FARO, "novedad"), (REEF, "veril")), ({0}, {1, 2}), 1, 7, 1, large, {"touch": True, "keys": False})):
        headings = tuple((name[args[4]], PRINTS[told][args[4]]) for name, told in args[0])
        end = the_card(None, headings, *args[1:6], top=4, **args[6])
        shown = canvas(640, end + 4, "9")
        the_card(shown, headings, *args[1:6], top=4, **args[6])
        cards.append(kit.cut(shown, 124, 0, 392, end + 4))
    kit.write(kit.scaled(kit.stacked(cards, 4), 2), "mano_fichas", kit.BOARDS)


if __name__ == "__main__":
    main()
