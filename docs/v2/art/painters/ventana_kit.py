"""The game's windows for the boards of the day's trip: its boxes, letters and buttons, laid out as the engine does.

Used by hoy.py, clave.py and mano.py. On no image (None) nothing is painted and every place is worked out, which is how
the painters measure all that a window may have to hold. `medidas_cunos` has the letters and the boxes underneath.
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import kit  # noqa: E402
import medidas_cunos as box  # noqa: E402
import paint  # noqa: E402
import png  # noqa: E402
from medidas_cunos import INK, QUIET, text_width, wrapped  # noqa: E402
from paint import canvas, recoloured, stamp  # noqa: E402

RED, BLUE = "r", "u"
# The pictures of a painter's own that a button or a box may ask for by name, before what the game has.
SHEET = {}


def drawn(rows, width=None, height=None):
    image = canvas(width or len(rows[0]), height or len(rows))
    stamp(image, rows, 0, 0)
    return image


def write(image, text, x, y, key=INK, face="chica"):
    return box.write(image, text, x, y, key, face) if image else x + text_width(text, face)


def over(image, top, x=0, y=0):
    if image:
        paint.over(image, top, x, y)


def rect(image, x, y, width, height, key):
    if image:
        paint.rect(image, x, y, width, height, key)


def plate(name, width, height, edge=3):
    """A box of the theme at a size, laid once for each size."""
    if (name, width, height) not in PLATES:
        PLATES[name, width, height] = box.plate(name, width, height, edge)
    return PLATES[name, width, height]


PLATES = {}


def plate_of(source, width, height, edge=3, foot=0):
    """As `plate`, of a box that is not in the game yet, or of one whose foot is thicker than its other edges."""
    out = png.blank(width, height)

    def at(value, size, whole, last):
        if value < edge:
            return value
        return whole - (size - value) if value >= size - last else edge + (value - edge) % (whole - edge - last)
    for y in range(height):
        for x in range(width):
            out.set(x, y, source.get(at(x, width, source.width, edge), at(y, height, source.height, foot or edge)))
    return out


class Face:
    """The two sizes the menus have: a computer's, and a phone's (`FingerMenus`), which is also «Grande»."""

    def __init__(self, phone):
        self.phone = phone
        self.face = "grande" if phone else "chica"
        self.line = 16 if phone else 10
        self.tall = 32 if phone else 20
        self.gap = 4 if phone else 5
        self.drop = 3 if phone else 0  # the large letters stand lower in their row


def words(image, text, x, y, width, look, key=INK):
    """A paragraph: the row under its last."""
    for one in wrapped(text, width, look.face):
        write(image, one, x, y + look.drop, key, look.face)
        y += look.line
    return y


def button_width(label, look, icon=False):
    return text_width(label, look.face) + (30 if icon else 12) + (6 if look.phone else 0)


def button(image, label, x, y, look, *, width=0, icon="", focus=False, tall=0):
    """A button of the theme: its picture at the left and its word in the middle of the rest."""
    tall = tall or look.tall
    width = width or button_width(label, look, bool(icon))
    over(image, plate("button", width, tall), x, y)
    left = 0
    if icon:
        shown = SHEET[icon] if icon in SHEET else box.ui(icon)
        over(image, shown, x + 7, y + (tall - shown.height) // 2)
        left = 7 + shown.width
    room = width - left
    tops = box.glyphs(look.face)["H"].top
    write(image, label, x + left + (room - text_width(label, look.face) + 1) // 2, y + (tall - tops) // 2,
          "y" if focus else "1", look.face)
    if focus:
        over(image, plate("focus_ring", width + 2, tall + 2, 2), x - 1, y - 1)
    return x + width


def heading(image, text, x, y, width):
    """A heading of the summary's: large letters and a line after them."""
    end = write(image, text, x, y + 2, INK, "grande")
    if end + 6 < x + width:
        rect(image, end + 5, y + 9, x + width - end - 5, 1, "B")
    return y + 18


def card(image, x, y, width, height):
    over(image, plate("window_paper", width, height), x, y)


def result(image, text, x, y, look, landed=False):
    """How a trip came out, stamped as on its square of the month: the same frame round the words, and the same ink."""
    tall, wide = 24 if look.phone else 17, text_width(text, look.face) + 16
    if image:
        over(image, plate_of(kit.cut(SHEET["mes_sellos"], 22 if landed else 0, 0, 22, 13), wide, tall, 5), x, y)
    write(image, text, x + 8, y + (tall - box.glyphs(look.face)["H"].top + 1) // 2, BLUE if landed else RED, look.face)
    return y + tall


def flipped(image):
    out = png.blank(image.width, image.height)
    for y in range(image.height):
        for x in range(image.width):
            out.set(image.width - 1 - x, y, image.get(x, y))
    return out


def behind():
    """The title's picture with no logo, in the shade a window lays over it."""
    image = png.blank(640, 360)
    over(image, box.ui("boot_splash"))
    over(image, kit.cut(box.ui("title_sky"), 150, 0, 340, 100), 150, 0)
    box.laid(image, canvas(640, 360, "k"), 0, 0, 0.4)
    return image


def check(name, image):
    """The colours and the clean edges the game's own checks ask of a sheet; a hole in one stops the painter."""
    found = kit.problems(image, outlined=(), name=name)
    if found:
        raise SystemExit("\n".join(found))


def fits(is_so, what):
    if not is_so:
        raise SystemExit(what)


# --- The windows the game has already, as they are today, for what goes into them ------------------------

CREW = (("Yuni (hospeda)", "hair_0", "blue"), ("Papo", "hair_espendru", "red"), ("Dayana", "hair_2", "yellow"),
        ("El Flaco de la B", "hair_3", "green"))


def flow(image, buttons, x, y, width, look, tall, gap=6):
    """A row of buttons in the middle of `width`: (label, icon, focus) each."""
    wide = [button_width(label, look, bool(icon)) for label, icon, _ in buttons]
    fits(sum(wide) + gap * (len(wide) - 1) <= width, f"too many buttons in a row: {[b[0] for b in buttons]}")
    at = x + (width - sum(wide) - gap * (len(wide) - 1)) // 2
    for (label, icon, focus), one in zip(buttons, wide):
        button(image, label, at, y, look, icon=icon, focus=focus, tall=tall)
        at += one + gap
    return y + tall


def two(image, left, right, x, y, width, tall, look):
    """The two buttons of a window's foot, half of `width` each."""
    half = (width - 6) // 2
    for i, (label, icon, focus) in enumerate((left, right)):
        button(image, label, x + i * (half + 6), y, look, icon=icon, focus=focus, width=half, tall=tall)
    return y + tall


def title_screen(rows, focus, told, *, goal=""):
    """The title with its menu: `rows` are (label, picture) of the ways to play, from the top."""
    image = png.blank(640, 360)
    over(image, box.ui("boot_splash"))
    over(image, box.ui("title_logo"), 160, 14)
    flavour = "De Cuba a la Florida: 90 millas de mar."
    left = 320 - text_width(flavour) // 2
    write(image, flavour, left + 1, 101, "n")
    write(image, flavour, left, 100, "1")
    if goal:
        wide = text_width(goal) + 18
        over(image, plate("window_thin", wide, 12, 2), 320 - wide // 2, 122)
        over(image, box.ui("goal_mark"), 320 - wide // 2 + 4, 124)
        write(image, goal, 320 - wide // 2 + 12, 124, "1")
    look, top = Face(False), 333 - 24 * (len(rows) + 2) + 3
    y = top
    for label, icon in rows:
        menu_row(image, label, icon, 72, y, 176, 21, focus == label)
        if focus == label:
            text = wrapped(told, 138)
            tall = len(text) * 10 + 12
            over(image, plate("panel_paper", 156, tall), 256, y)
            for i, one in enumerate(text):
                write(image, one, 264, y + 7 + i * 10, INK)
        y += 24
    for i, (label, icon) in enumerate((("Ajustes", "menu_settings"), ("Controles", "menu_controls"),
                                       ("Créditos", "menu_credits"), ("Salir", "menu_quit"))):
        menu_row(image, label, icon, 72 + (i % 2) * 90, y + (i // 2) * 24, 86, 21, False)
    write(image, "v0.1", 611, 345, "1")
    return image


def menu_row(image, label, icon, x, y, width, tall, focus):
    """A row of a menu: the picture and its word at the left."""
    over(image, plate("button", width, tall), x, y)
    shown = SHEET[icon] if icon in SHEET else box.ui(icon)
    over(image, shown, x + 6 - (shown.width - 11) // 2, y + (tall - shown.height) // 2)
    write(image, label, x + 22, y + (tall - 8) // 2, "y" if focus else "1")
    if focus:
        over(image, plate("focus_ring", width + 2, tall + 2, 2), x - 1, y - 1)


def lobby(title, lines, rows, *, crew=4, medida=None):
    """The host's lobby: `lines` (text, ink) under its title, `rows` of buttons, and `medida(image, x, y, width)`."""
    look = Face(False)

    def lay(image, top):
        x, y, width = 128, top + 6, 384
        write(image, title, 320 - text_width(title, "grande") // 2, y + 2, INK, "grande")
        y += 21
        for text, key in lines:
            for one in wrapped(text, width):
                write(image, one, 320 - text_width(one) // 2, y, key)
                y += 10
            y += 3
        y += 1
        if medida:
            y = medida(image, x + 40, y, width - 80) + 5
        if image:
            over(image, box.ui("lobby_raft"), 136, y)
            for i, (_, hair, cloth) in enumerate(CREW[:crew]):
                over(image, kit.pose(kit.person(hair=hair, cloth=kit.PLAYERS[cloth]), "down"), 166 + i * 92, y + 15)
        y += 66
        for i, (name, _, _) in enumerate(CREW[:crew]):
            write(image, name, 182 + i * 92 - text_width(name) // 2, y, INK)
        y += 15
        rect(image, x, y, width, 1, "B")
        y += 8
        write(image, "Para unirse: 192.168.1.70", x, y + 5, INK)
        small = Face(False)
        button(image, "Copiar invitación", x + width - 92, y, small, width=92, tall=18)
        for i, one in enumerate(wrapped("Eso vale en la misma casa. Si Windows pregunta por la red, dale permiso al "
                                        "juego.", 270)):
            write(image, one, x, y + 24 + i * 10, QUIET)
        button(image, "Desde otra casa", x + width - 92, y + 24, small, width=92, tall=18)
        y += 50
        rect(image, x, y, width, 1, "B")
        y += 8
        for row in rows:
            if len(row) == 2:
                y = two(image, *row, 176, y, 287, 26, look) + 6
            else:
                y = flow(image, row, x, y, width, look, 26) + 6
        return y + 2
    tall = lay(None, 0)
    fits(tall <= 352, f"the lobby takes {tall} px")
    image = behind()
    top = (361 - tall) // 2
    over(image, plate("panel_paper", 398, tall), 121, top)
    lay(image, top)
    return image, tall


def run_menu(lines, buttons, focus, under="menu_pausa"):
    """The run's menu over the darkened run: `lines` (text, ink) over its buttons, and as wide as the longest asks."""
    wide = max(168, *((text_width(text) + 17) // 2 * 2 for text, _ in lines))
    image = png.read_png(kit.CAPTURES / f"{under}.png")
    tall = 10 + len(lines) * 13 + len(buttons) * 24 - 3
    x, y = 320 - wide // 2, 182 - tall // 2 + 10
    for yy in range(140, 230):  # the capture has a box of its own there, two pixels wider
        for side in range(12):
            image.set(x - 1 - side, yy, image.get(x - 14, yy))
            image.set(x + wide + side, yy, image.get(x + wide + 14, yy))
    name = "Pausa"
    tab = text_width(name, "grande") + 10
    over(image, plate("window_dark", wide, tall), x, y)
    over(image, plate("tab_dark", tab, 18), 320 - tab // 2, y - 17)
    write(image, name, 320 - text_width(name, "grande") // 2, y - 13, "w", "grande")
    y += 5
    for text, key in lines:
        write(image, text, 320 - text_width(text) // 2, y, key)
        y += 13
    y -= 1 if lines else 0
    for label, icon in buttons:
        menu_row(image, label, icon, x + 8, y, wide - 16, 20, label == focus)
        y += 24
    return image


def question(image, asks, told, no, yes):
    """The box that asks before something that cannot be undone, with its first button in focus."""
    look, wide = Face(False), 302
    rows = wrapped(told, wide - 20)
    tall = 26 + len(rows) * 10 + 8 + 20 + 8
    x, y = 320 - wide // 2, 180 - tall // 2
    over(image, plate("window_dark", wide, tall), x, y)
    write(image, asks, 320 - text_width(asks, "grande") // 2, y + 8, "w", "grande")
    for i, one in enumerate(rows):
        write(image, one, 320 - text_width(one) // 2, y + 27 + i * 10, "1")
    flow(image, ((no, "", True), (yes, "", False)), x, y + tall - 28, wide, look, 20)
    return image


def summary(lines, buttons):
    """The game's own summary with `lines` more over the one it has, and its foot's `buttons`: its well gives the room."""
    now, more = png.read_png(kit.CAPTURES / "menu_resumen.png"), 11 * len(lines)
    out = kit.cut(now, 0, 0, 640, 360)
    over(out, kit.cut(now, 33, 53, 573, 240 - more), 33, 53 + more)
    over(out, kit.cut(now, 33, 282, 573, 70), 33, 282)
    rect(out, 34, 41, 570, 12 + more, "T")
    for i, text in enumerate((*lines, "Milla 0 de 90. Primera marca: ya hay a quién ganarle.")):
        write(out, text, 320 - text_width(text) // 2, 42 + i * 10, INK if i < len(lines) else QUIET)
    rect(out, 40, 321, 560, 26, "T")
    flow(out, buttons, 36, 324, 568, Face(False), 20)
    return out
