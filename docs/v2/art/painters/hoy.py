"""Paints the page of the day ("Lo que toca hoy"), its month and its line: python3 -I hoy.py

Sheets, in docs/v2/art/sheets/:
- mes_sellos.png: what stands on a square of the month (STAMPS, 22x13 each), and mes_hoy.png, today's ring, 14x15;
  mes_sellos_grandes.png (28x17 each) and mes_hoy_grande.png (20x16) are the same for a phone.
- tab_paper.png and tab_paper_shut.png, 10x10: the two halves of the switch, boxes of the theme.
- menu_hoy.png and menu_clave.png, 11x11: the pictures of the two new buttons.
Boards, in docs/v2/art/boards/hoy_*.png. Every window is laid out here pixel by pixel as the engine would, in the game's
own letters and boxes, and what does not fit stops the painter. Page: docs/v2/art/lo-que-toca-hoy.md
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import kit  # noqa: E402
import medidas_cunos as box  # noqa: E402
import png  # noqa: E402
from medidas_cunos import INK, QUIET, text_width, wrapped  # noqa: E402
from paint import canvas, recoloured  # noqa: E402
from ventana_kit import (BLUE, RED, SHEET, Face, behind, button, button_width, card, check, drawn, fits, flipped,  # noqa: E402
                         heading, lobby, over, plate, plate_of, question, rect, result, run_menu, summary, title_screen,
                         words, write)

# --- The sheets ------------------------------------------------------------------------------------

STAMPS = ("milla", "noventa", "a_medias", "sin_resultado")
STAMP = (22, 13)
# A rubber stamp that has seen better days: its frame is broken where the ink did not reach.
FRAME = (
    ".rrrrrrrrrrrr.rrrrrr..",
    "rrRrrrrrrrrrrrrrrrrrr.",
    "rr..................rr",
    "rr..................rr",
    "rR..................rr",
    "rr..................rr",
    "r...................Rr",
    "rr..................rr",
    "rr..................rr",
    "rr..................r.",
    "rr..................rr",
    ".rrrrrrrRrrrrrrrrrrrr.",
    "..rrrrrrrrrr.rrrrrrr..",
)
RING = (
    ".....uuuuuuuuuuuu.....",
    "...uuuuuuuuuuuuuuuu...",
    "..uuu............uuu..",
    ".uu................uu.",
    "uuu................uuu",
    "uu..................uu",
    "uu..................uu",
    "uu..................uu",
    "uuu................uuu",
    ".uu................uu.",
    "..uuu............uuu..",
    "...uuuuuuuuuuuuuuuu...",
    ".....uuuuuuuuuuuu.....",
)
DOTS = (
    "......................",
    "......................",
    "......................",
    "......................",
    "...rrr...rrr...rrr....",
    "...rrr...rrr...rrr....",
    "...rrr...rrr...rrr....",
)
DASH = (
    "......................",
    "......................",
    "......................",
    "......................",
    "......................",
    "....rrrrrrrrrrrrrr....",
    "....rrrrrrrrrrrrrr....",
)
# Today, gone round with a pencil as on a wall calendar: the two ends of the line do not meet.
TODAY = (
    "....rrrrrr....",
    "..rrr...rrrr..",
    ".rr........rr.",
    ".r..........r.",
    "rr..........rr",
    "r............r",
    "r............r",
    "r............r",
    "r............r",
    "rr...........r",
    ".r..........rr",
    ".rr.........r.",
    "..rrr....rrr..",
    "....rrrrr..rr.",
    "............r.",
)
# The same for a finger's square, which is taller: the large letters are 14 px wide for two digits.
TODAY_LARGE = (
    ".....rrrrrrrrrr.....",
    "...rrr........rrrr..",
    ".rrr............rrr.",
    ".r................r.",
    "rr................rr",
    "r..................r",
    "r..................r",
    "r..................r",
    "r..................r",
    "r..................r",
    "r..................r",
    "rr................rr",
    ".rr..............rr.",
    "..rrr..........rrr..",
    "....rrrrrrrrrrr..rr.",
    "..................r.",
)
LARGE = (28, 17)
# The leaf of the day on a tear-off calendar, with today gone round in red as on the month.
HOY = (
    "..nn...nn..",
    ".nssnnnssn.",
    "nrRRRRRRRrn",
    "nrrrrrrrrrn",
    "nWWrrrrrWWn",
    "nWrWWnWWrWn",
    "nWrWWnWWrWn",
    "nWrWWnWWrWn",
    "nWWrrrrrWWn",
    "nEEEEEEEEEn",
    ".nnnnnnnnn.",
)
# The key of a friend's trip.
CLAVE = (
    "...........",
    ".nnnn......",
    "nWyyyn.....",
    "nynnynnnnnn",
    "nyn.nyyyyWn",
    "nyn.ntttttn",
    "nynntnntntn",
    "ntttBn.nBnn",
    ".nnnn..n.n.",
    "...........",
    "...........",
)
# The switch is two tabs of a folder: the open one is the paper of the card under it and has no lower line; the shut
# one stands behind, darker, and the card's line passes in front of it.
TAB = (
    ".nnnnnnnn.",
    "nwwwwwwwwn",
    "nw111111Zn",
    "nw111111Zn",
    "nw111111Zn",
    "nw111111Zn",
    "nw111111Zn",
    "nw111111Zn",
    "nw111111Zn",
    "nw111111Zn",
)
TAB_SHUT = (
    ".nnnnnnnn.",
    "nSSSSSSSSn",
    "nSttttttBn",
    "nSttttttBn",
    "nSttttttBn",
    "nSttttttBn",
    "nSttttttBn",
    "nSttttttBn",
    "nSttttttBn",
    "nnnnnnnnnn",
)


def stretched(rows, width, height):
    """A stamp larger by its middle, its corners and the breaks of its ink where they were."""
    wide, tall = len(rows[0]), len(rows)
    out = [row[:wide // 2] + row[wide // 2] * (width - wide) + row[wide // 2:] for row in rows]
    return tuple(out[:tall // 2] + [out[tall // 2]] * (height - tall) + out[tall // 2:])


def stamped(image, kind, x, y, mile=0, large=False):
    """The stamp of a square with its digits, which are the game's letters in the stamp's ink."""
    size, face = (LARGE, "grande") if large else (STAMP, "chica")
    sheet = SHEET["mes_sellos_grandes" if large else "mes_sellos"]
    over(image, kit.cut(sheet, STAMPS.index(kind) * size[0], 0, *size), x, y)
    if kind in ("milla", "noventa"):
        text = str(mile)
        write(image, text, x + (size[0] - text_width(text, face) + 1) // 2, y + 3, RED if kind == "milla" else BLUE, face)


# --- The words, from the changes' own specs ----------------------------------------------------------

TITLE = ("Lo que toca hoy", "Today's ration")
DATE = ("Sábado 13 de marzo · cambia en 3 h 12 min", "Saturday, March 13 · changes in 3 h 12 min")
MINE, OURS = ("Por mi cuenta", "By myself"), ("Con mi gente", "With my people")
GOT = ("Hoy te tocó Músico.", "You got Músico (musician) today.")
SAME = ("Las mismas islas pa' to' el mundo, y nadie lleva na' de otros viajes. Cuenta una sola vez.",
        "Same islands for everybody, and nobody brings anything from other runs. It only counts once.")
VOLUNTEER = ("Sábado de trabajo voluntario: hoy toca con medida. Ya te anotaron.",
             "Volunteer Saturday: today's comes with a measure. They signed you up already.")
MEDIDA = "La venganza del cangrejo"
PLAIN = ("Asaltan desde la primera noche.", "Crabs raid from the first night on.")
ALONE, GO_ON, AGAIN = (("Salir solo", "Set out alone"), ("Seguir el de hoy", "Continue today's"),
                       ("Repetir por amor al arte", "Again, for the love of it"))
GO_ON_AGAIN = ("Seguir la repetición", "Continue the repeat")
COPY = ("Copiar resultado", "Copy the result")
BACK = ("Volver", "Back")
OFICIO = ((("mark_skill", "Ánimo: su música le levanta el ánimo al grupo"), ("mark_knows", "Sabe hacer: Maracas de coco"),
           ("mark_kit", "Lleva: Maracas de coco"),
           ("mark_mania", "Manía: Cuida los dedos: en el banco y construyendo va más lento.")),
          (("mark_skill", "Morale: music that lifts the party's spirits"), ("mark_knows", "Can make: Coconut maracas"),
           ("mark_kit", "Carries: Coconut maracas"),
           ("mark_mania", "Quirk: Careful with those fingers: slower at the bench and at building.")))
HALF = ("Lo tienes a medias: isla 3, día 4. Si lo sigues, es otra tanda.",
        "You left it unfinished: island 3, day 4. Pick it up and that's one more sitting.")
UPDATED = ("El juego se actualizó: las islas que faltan ya son otras.",
           "The game was updated: the islands still ahead are different ones now.")
WENT = ("Ya fuiste, y quedó así:", "You already went, and here's how it turned out:")
RESULT = ("Milla 52, día 4", "Mile 52, day 4")
MAY = ("Puedes repetirlo por amor al arte: ni suma ni se apunta.",
       "You can do it again for the love of it: it doesn't count and nobody writes it down.")
AGAIN_HALF = ("La repetición la tienes a medias: isla 2, día 2.", "You left the repeat unfinished: island 2, day 2.")
WINDOW = ("El viaje 'tá abierto en otra ventana. Si se cerró solo, dale unos segundos.",
          "The run is open in another window. If it closed on its own, give it a few seconds.")
CLOCK = ("Tu reloj dice que hoy es 1 de enero de 2019. Ponlo en hora, que con esa fecha no dan na'.",
         "Your clock says it's January 1, 2019. Set it right: nobody's handing out anything on that date.")
OLD = ("El del viernes 12 de marzo sigue a medias: isla 3, día 4.",
       "The one from Friday, March 12 is still unfinished: island 3, day 4.")
OLD_DONE = ("El del viernes 12 de marzo quedó así: Abandonó en la milla 20.",
            "The one from Friday, March 12 turned out like this: Gave up at mile 20.")
OLD_OURS = ("El del grupo, del viernes 12 de marzo, sigue a medias: isla 3, día 4.",
            "The party's from Friday, March 12 is still unfinished: island 3, day 4.")
OLD_OURS_DONE = ("El del grupo, del viernes 12 de marzo, quedó así: Abandonaron en la milla 20.",
                 "The party's from Friday, March 12 turned out like this: Gave up at mile 20.")
THAT = ("Seguir ese", "Continue that one")
ELSEWHERE = ("Lo empezaste en otra computadora: allá lo sigues.", "You started it on another computer. Continue it there.")
REFUSED = ("El viaje no se pudo guardar. ¿Queda espacio en el disco?",
           "The run could not be saved. Is there room on the disk?")
WITH_OTHERS = ("Con tu gente son otras islas. De dos a cuatro balseros.",
               "With your people, the islands are different. Two to four players.")
GO_TOGETHER = ("Ir con mi gente", "Go with my people")
PARTY_HALF = ("El del grupo 'tá a medias: isla 3, día 4, con Papo.",
              "The party's is unfinished: island 3, day 4, with Papo.")
PARTY_ON = ("Seguir el del grupo", "Continue the party's")
PARTY_AWAY = ("El del grupo se quedó en casa de quien hospedó: allá saben en qué anda.",
              "The party's run stayed at the host's place: they'd know how it's going.")
PARTY_RESULT = ("Llegaron 2 de 3, día 6, con 1 más", "2 of 3 made it, day 6, with 1 in tow")
PARTY_MAY = ("Quien no ha ido puede ir contigo por amor al arte, pero gasta su día.",
             "Whoever hasn't gone can go with you for the love of it, but it uses up their day.")
PARTY_AGAIN = ("Repetir con mi gente", "Again with my people")
PARTY_REPEAT = ("La repetición del grupo quedó a medias: isla 2, día 2.", "The party's repeat is unfinished: island 2, day 2.")
PARTY_WINDOW = ("El del grupo 'tá abierto en otra ventana. Si se cerró solo, dale unos segundos.",
                "The party's is open in another window. If it closed on its own, give it a few seconds.")
HALFWAY = ("Entraste a medio camino.", "You came in halfway.")
WENT_ALONG = ("Fuiste por amor al arte: el día 'tá gastao y no se apuntó na'.",
              "You went for the love of it: the day is spent and nothing went in the book.")
LINE, OWN_LINE = ("La cola de hoy", "Today's line"), ("Tu propia cola", "Your own line")
TRUST = ("Aquí nadie revisa: se confía en tu palabra.", "Nobody checks here: we take your word for it.")
PERFECT = ("Nadie delante y nadie detrás: la cola perfecta.", "Nobody ahead, nobody behind: the perfect line.")
LAST = ("El último eres tú. Por ahora.", "You're last in line. For now.")
FIRST_EVER = ("Aquí van tus viajes. El primero no tiene que hacer cola.",
              "Your runs go here. The first one doesn't have to wait in line.")
MONTH = ("Marzo de 2027", "March 2027")


def medida_row(image, x, y, width, look, english):
    """Saturday's: a button with the medida's picture, its name and its plain line."""
    tall = 38 if look.phone else 26
    over(image, plate("button", width, tall), x, y)
    rect(image, x + 1, y + 1, 22, tall - 2, "7")
    rect(image, x + 23, y + 1, 1, tall - 2, "n")
    over(image, box.picture("cangrejo"), x + 1, y + 1 + (tall - 18) // 2)
    write(image, MEDIDA, x + 29, y + (4 if look.phone else 4), "1", look.face)
    write(image, PLAIN[english], x + 29, y + (20 if look.phone else 14), "C", look.face)
    return y + tall


# --- The left half: the two trips ------------------------------------------------------------------

def waiting(image, text, label, x, y, width, look):
    """A trip of another day, on top of everything: a slip with its words at the left and its button, if it has one, at
    the right."""
    wide = button_width(label, look) if label else -6
    rows = wrapped(text, width - wide - 18, look.face)
    tall = max(len(rows) * look.line + 6, look.tall + 6)
    over(image, plate("panel_paper", width, tall), x, y)
    top = y + (tall - len(rows) * look.line) // 2 + 1
    for one in rows:
        write(image, one, x + 6, top + look.drop, INK, look.face)
        top += look.line
    if label:
        button(image, label, x + width - wide - 5, y + (tall - look.tall) // 2, look)
    return y + tall


def oficio_rows(image, x, y, width, look, english):
    """What the oficio is good for, as the window where one is picked says it, a row closer."""
    for mark, text in OFICIO[english]:
        rows = wrapped(text, width - 17, look.face)
        over(image, box.ui(mark), x, y + (len(rows) * 10 - 11) // 2 - (len(rows) == 1))
        y = words(image, text, x + 17, y, width - 17, look) + 4
    return y - 1


def oficio_picture(image, x, y):
    """The oficio's picture with the player in it, dressed as they are, as the window of the oficios shows it."""
    if image:
        over(image, box.ui("oficio_musico"), x, y)
        kit.shadow(image, x + 83, y + 57, 14)
        over(image, kit.pose(kit.person(hair="hair_0"), "down"), x + 68, y + 26)


def lone_half(image, state, x, y, width, look, english, *, saturday=False, picture=True, focus=True, able=False):
    """What the lone player's trip says and its button. `picture`: the oficio's own; without it, the thing it brings.
    `able`: with the rows of what the oficio is good for."""
    y = heading(image, MINE[english], x, y, width)
    if state == "reloj":
        return words(image, CLOCK[english], x, y, width, look, RED) + 2
    if picture:
        oficio_picture(image, x, y + 1)
        side, room, start = x + 120, width - 120, y
    else:
        over(image, plate("slot_well", 20, 20), x, y)
        over(image, png.read_png(kit.ART / "items" / "maracas.png"), x + 2, y + 2)
        side, room, start = x + 26, width - 26, y
    at = words(image, GOT[english], side, y, room, look)
    if state == "nuevo":
        at = words(image, SAME[english], side, at + (2 if picture else 0), room, look, QUIET)
    elif state == "sin_disco":
        at = words(image, REFUSED[english], side, at + 2, room, look, RED)
    elif state == "otra":
        at = words(image, ELSEWHERE[english], side, at + 2, room, look)
    elif state == "a_medias":
        at = words(image, HALF[english], side, at + 2, room, look)
    elif state == "actualizado":
        at = words(image, HALF[english], side, at + 2, room, look)
        at = words(image, UPDATED[english], side, at + 2, room, look, QUIET)
    elif state in ("terminado", "repetido"):
        at = words(image, WENT[english], side, at + 2, room, look)
        at = result(image, RESULT[english], side, at + 1, look)
    elif state == "ventana":
        at = words(image, WINDOW[english], side, at + 2, room, look)
    y = max(at, start + (66 if picture else 20)) + 3
    if able:
        y = oficio_rows(image, x, y + 2, width, look, english) + 3
    if state == "terminado":
        y = words(image, MAY[english], x, y, width, look, QUIET) + 2
    if state == "repetido":
        y = words(image, AGAIN_HALF[english], x, y, width, look) + 2
    if saturday:
        if state in ("nuevo", "sin_disco"):
            y = words(image, VOLUNTEER[english], x, y, width, look) + 1
        y = medida_row(image, x, y, width, look, english) + 4
    main = {"nuevo": (ALONE, "menu_solo"), "sin_disco": (ALONE, "menu_solo"), "a_medias": (GO_ON, "menu_go"), "actualizado": (GO_ON, "menu_go"),
            "terminado": (AGAIN, "menu_go"), "repetido": (GO_ON_AGAIN, "menu_go")}.get(state)
    if main:
        y = two_buttons(image, main[0][english], main[1], COPY[english] if state in ("terminado", "repetido") else "",
                        x, y, width, look, focus)
    return y


def two_buttons(image, label, icon, other, x, y, width, look, focus=False):
    """A half's own button and, after an end, "Copiar resultado" beside it; for a finger, under it and as wide."""
    if look.phone:
        button(image, label, x, y, look, icon=icon, focus=focus, width=width)
        if other:
            y += look.tall + look.gap
            button(image, other, x, y, look, width=width)
        return y + look.tall
    end = button(image, label, x, y, look, icon=icon, focus=focus,
                 width=0 if other else max(140, button_width(label, look, True)))
    if other:
        end = button(image, other, end + 6, y, look)
    fits(end <= x + width, f"{label} and what is beside it end at {end} of {x + width}")
    return y + look.tall


def party_half(image, state, x, y, width, look, english, focus=False):
    """The party's: what it says and its button. With a wrong clock there is no such half: the clock's line says it."""
    y = heading(image, OURS[english], x, y, width)
    label, other = {"nuevo": GO_TOGETHER, "a_medias": PARTY_ON, "terminado": PARTY_AGAIN, "entro": PARTY_AGAIN,
                    "fue": PARTY_AGAIN, "repetido": GO_ON_AGAIN, "repetido_fuera": GO_ON_AGAIN}.get(state), ""
    if state in ("terminado", "entro", "repetido"):
        y = result(image, PARTY_RESULT[english], x, y, look, landed=True) + 3
        other = COPY[english]
    said = {"nuevo": (WITH_OTHERS,), "a_medias": (PARTY_HALF,), "fuera": (PARTY_AWAY,), "terminado": (PARTY_MAY,),
            "entro": (HALFWAY, PARTY_MAY), "fue": (WENT_ALONG,), "repetido": (PARTY_REPEAT,),
            "repetido_fuera": (PARTY_AWAY, PARTY_REPEAT), "ventana": (PARTY_WINDOW,)}[state]
    for one in said:
        y = words(image, one[english], x, y, width, look, QUIET if one is PARTY_MAY else INK) + 3
    if not label:
        return y - 3
    return two_buttons(image, label[english], "menu_host", other, x, y, width, look, focus)


# --- The right half: the line and the month ----------------------------------------------------------

SQUARE = (39, 18)
MARCH = {1: 20, 2: 35, 3: 6, 5: 90, 6: 52, 8: "sin_resultado", 9: 70, 10: 35, 12: 6}


def switch(image, x, y, english, look, ours=False):
    """The two tabs; the open one is taller and joins the card."""
    for i, label in enumerate((MINE[english], OURS[english])):
        wide = 136 if look.phone else 100
        left = x + 6 + i * (wide + 3)
        is_open = (i == 1) == ours
        whole = 33 if look.phone else 19
        name, top, tall = ("tab_paper", y, whole) if is_open else ("tab_paper_shut", y + 2, whole - 3)
        over(image, plate_of(SHEET[name], wide, tall), left, top)
        write(image, label, left + (wide - text_width(label, look.face) + 1) // 2, top + (12 if look.phone else 5), INK,
              look.face)


def line_rows(image, rows, x, y, width, look, step):
    """The line: place, name and result, the player's own on a band. The name gives way to the result down to 56 px, and
    there the result leaves its last parts out. A row of dots over one's own says that there are others between it and
    the row before."""
    before = 0
    for place, name, told, own in rows:
        if own:
            rect(image, x - 2, y - 1, width + 4, step, "S")
            for dot in range(0, width + 4 if int(place) > before + 1 else 0, 4):
                rect(image, x - 2 + dot, y - 1, 2, 1, "B")
        left = x + (26 if look.phone else 20)
        least = min(56, text_width(name, look.face))
        while x + width - text_width(told, look.face) - 6 - left < least:
            told = told.rpartition(", ")[0]
        told_wide = text_width(told, look.face)
        if place:
            before = int(place)
            write(image, f"{place}.", x + (18 if look.phone else 12) - text_width(f"{place}.", look.face), y + 1, QUIET,
                  look.face)
        room = x + width - told_wide - 6 - left
        shown = name
        while text_width(shown, look.face) > room:
            shown = shown.rstrip("…")[:-1] + "…"
        write(image, shown, left, y + 1, INK, look.face)
        write(image, told, x + width - told_wide + 1, y + 1, INK if own else QUIET, look.face)
        y += step
    return y


def square(image, left, top, wide, tall, look, day, today, played, held):
    """A day: its number at the left, how its trip went at the right, a line round it, in ink while it has the focus."""
    coming = day > today
    rect(image, left, top, wide, tall, "4" if coming else "w")
    edge = "n" if held else "5" if coming else "6"
    for xx, yy, w, h in ((left, top, wide, 1), (left, top + tall - 1, wide, 1), (left, top, 1, tall),
                         (left + wide - 1, top, 1, tall)):
        rect(image, xx, yy, w, h, edge)
    number, ring = str(day), SHEET["mes_hoy_grande" if look.phone else "mes_hoy"]
    write(image, number, left + 1 + (ring.width - text_width(number, look.face) + 1) // 2,
          top + (3 if look.phone else (tall - 8) // 2), QUIET if coming else INK, look.face)
    if day == today:
        over(image, ring, left + 1, top + (1 if look.phone else (tall - ring.height + 1) // 2))
    what = played.get(day)
    if what is not None:
        kind = what if isinstance(what, str) else "noventa" if what == 90 else "milla"
        size = LARGE if look.phone else STAMP
        stamped(image, kind, left + wide - size[0] - 2, top + tall - size[1] - (1 if look.phone else 3), what, look.phone)
    if held:
        over(image, plate("focus_ring", wide + 2, tall + 2, 2), left - 1, top - 1)


def month(image, x, y, width, look, english, days, today, played, focus, title=None):
    """The month's card: its name between two arrows, seven squares a row from day 1, five rows always."""
    wide, tall = (width - 6) // 7, 36 if look.phone else SQUARE[1]
    grid = x + (width - 7 * wide - 6) // 2
    name = title or MONTH[english]
    step = 32 if look.phone else 16
    for i, left in enumerate((x, x + width - (44 if look.phone else 22))):
        shown = plate("button", 44 if look.phone else 22, step)
        arrow = box.ui("step_arrow")
        if i == 1:  # there is no month after this one yet
            if image:
                box.laid(image, shown, left, y, 0.3)
            arrow = recoloured(arrow, {key: INK for key in "1wCWE"})
        else:
            over(image, shown, left, y)
            arrow = flipped(arrow)
        over(image, arrow, left + (shown.width - arrow.width) // 2, y + (step - arrow.height) // 2)
    write(image, name, x + (width - text_width(name, "grande")) // 2, y + (step - 12) // 2 + 1, INK, "grande")
    y += step + 3
    for day in range(1, days + 1):
        square(image, grid + (day - 1) % 7 * (wide + 1), y + (day - 1) // 7 * (tall + 1), wide, tall, look, day, today,
               played, day == int(focus or 0))
    return y + 5 * (tall + 1) - 1


# --- The whole page --------------------------------------------------------------------------------

PAGE = (12, 4, 616, 352)
LEFT, RIGHT = 297, 293
TOP = 41

# A Wednesday by oneself; a Saturday still to go, on the party's list; and the same Saturday, gone and last in line.
WEDNESDAY = ("Miércoles 10 de marzo · cambia en 3 h 12 min", "Wednesday, March 10 · changes in 3 h 12 min")
EARLY = {1: 20, 2: 35, 3: 6, 5: 90, 6: 52, 8: "sin_resultado", 9: 70}
OURS_MARCH = {2: 20, 4: "sin_resultado", 6: 90, 7: 52, 11: 70, 12: "a_medias"}
FRIENDS = ((("1", "Yuni", "Llegó, día 6, con 2 más", False), ("2", "Dayana", "Milla 88, día 9", False),
            ("3", "Robertico", "Milla 6, día 1, en 3 tandas", False), ("", "Papo", "en camino", False)),
           (("1", "Yuni", "Made it, day 6, with 2 in tow", False), ("2", "Dayana", "Mile 88, day 9", False),
            ("3", "Robertico", "Mile 6, day 1, in 3 sittings", False), ("", "Papo", "on the way", False)))
TOGETHER = ((("1", "Yuni", "Llegaron 3 de 3, día 6, con 2 más", False),
             ("2", "Ñico de la Loma del Burro", "Llegaron 2 de 4, día 12, con 2 más, en 3 tandas", False),
             ("3", "Dayana", "Milla 88, día 9, en 2 tandas", False),
             ("4", "El Flaco de la B", "Abandonaron en la milla 80, en 3 tandas", False),
             ("5", "Robertico", "Milla 60, día 5", False), ("", "Papo y 3 más", "en camino", False)),
            (("1", "Yuni", "3 of 3 made it, day 6, with 2 in tow", False),
             ("2", "Ñico de la Loma del Burro", "2 of 4 made it, day 12, with 2 in tow, in 3 sittings", False),
             ("3", "Dayana", "Mile 88, day 9, in 2 sittings", False),
             ("4", "El Flaco de la B", "Gave up at mile 80, in 3 sittings", False),
             ("5", "Robertico", "Mile 60, day 5", False), ("", "Papo and 3 more", "on the way", False)))
CROWD = ((("1", "Yuni", "Llegó, día 6, con 2 más", False), ("2", "Dayana", "Milla 88, día 9, en 2 tandas", False),
          ("3", "Ñico de la Loma del Burro", "Abandonó en la milla 80, en 3 tandas", False),
          ("4", "El Flaco de la B", "Se quedó en el cayo, milla 75", False), ("5", "Robertico", "Milla 60, día 5", False),
          ("9", "Tú", "Milla 52, día 4", True), ("", "Papo y 3 más", "en camino", False)),
         (("1", "Yuni", "Made it, day 6, with 2 in tow", False), ("2", "Dayana", "Mile 88, day 9, in 2 sittings", False),
          ("3", "Ñico de la Loma del Burro", "Gave up at mile 80, in 3 sittings", False),
          ("4", "El Flaco de la B", "Stayed on the cay, mile 75", False), ("5", "Robertico", "Mile 60, day 5", False),
          ("9", "You", "Mile 52, day 4", True), ("", "Papo and 3 more", "on the way", False)))
OWN = ((("1", "5 de marzo", "Llegó, día 6, con 2 más", False), ("2", "9 de marzo", "Milla 70, día 5", False),
        ("3", "6 de marzo", "Milla 52, día 4", False), ("4", "2 de marzo", "Milla 35, día 3", False),
        ("5", "1 de marzo", "Milla 20, día 4, en 3 tandas", False)),
       (("1", "March 5", "Made it, day 6, with 2 in tow", False), ("2", "March 9", "Mile 70, day 5", False),
        ("3", "March 6", "Mile 52, day 4", False), ("4", "March 2", "Mile 35, day 3", False),
        ("5", "March 1", "Mile 20, day 4, in 3 sittings", False)))
SAID = {
    "hoy": ("Hoy. Todavía 'tás a tiempo.", "Today. There's still time."),
    "13": ("13 de marzo. Milla 52, día 4. Músico.", "March 13. Mile 52, day 4. Músico (musician)."),
    "5": ("5 de marzo. Llegó, día 6, con 2 más. Médico.", "March 5. Made it, day 6, with 2 in tow. Médico (doctor)."),
    "4": ("4 de marzo. Ese día no saliste con tu gente. El mar siguió ahí.",
          "March 4. You didn't go out with your people that day. The sea was still there."),
    "largo": ("6 de marzo. Llegaron 2 de 3, día 12, con 2 más, en 3 tandas. Con La venganza del cangrejo. Ex-militar. "
              "Terminado en otra serie. Entraste a medio camino.",
              "March 6. 2 of 3 made it, day 12, with 2 in tow, in 3 sittings. With La venganza del cangrejo. Ex-militar. "
              "Finished on another series. You came in halfway."),
}


def left_half(image, x, y, foot, look, english, state, party, old, saturday, focus):
    """What waits from other days, the lone trip, the party's and the way out: three cards and a button. The lone trip's
    takes all that is left. When a day asks for more than there is, the three roll together over the way out, with
    their bar in the 8 px between the two halves. Returns what is to spare, which is under 0 when they roll."""
    held = foot - look.tall - 5 - y
    slips = [(text[english], label[english] if label else "") for text, label in old]
    above = sum(waiting(None, *one, 0, 0, LEFT, look) + 4 for one in slips)
    below = party_half(None, party, 0, 0, LEFT - 12, look, english) + 15 if party else 0
    room = held - above - below

    def used(picture, able):
        return lone_half(None, state, 0, 0, LEFT - 12, look, english, saturday=saturday, picture=picture, able=able) + 10
    picture = used(True, False) <= room
    able = picture and state == "nuevo" and not saturday and used(True, True) <= room
    taken = used(picture, able)
    if not image:
        return room - taken
    whole = canvas(LEFT, above + max(room, taken) + below, "T")
    at = 0
    for one in slips:
        at = waiting(whole, *one, 0, at, LEFT, look) + 4
    card(whole, 0, at, LEFT, max(room, taken))
    lone_half(whole, state, 6, at + 4, LEFT - 12, look, english, saturday=saturday, picture=picture, able=able, focus=focus)
    if party:
        card(whole, 0, whole.height - below + 4, LEFT, below - 4)
        party_half(whole, party, 6, whole.height - below + 8, LEFT - 12, look, english)
    down = max(0, above + taken - held)  # as far as the button in focus asks, and no more
    over(image, kit.cut(whole, 0, down, LEFT, held), x, y)
    if whole.height > held:
        over(image, plate("scroll_track", 6, held, 2), x + LEFT + 1, y)
        over(image, plate("scroll_grabber", 6, held * held // whole.height, 2), x + LEFT + 1, y + down * held // whole.height)
    button(image, BACK[english], x, foot - look.tall, look, width=80)
    return room - taken


def page(english, state="nuevo", party="nuevo", *, old=(), saturday=False, rows=OWN, store=False, last=False,
         played=MARCH, today=13, days=31, focus="", said="hoy", ours=False, title=None, date=None):
    """The whole 640x360 at a computer."""
    look = Face(False)
    image = behind()
    wx, wy, ww, wh = PAGE
    over(image, plate("panel_paper", ww, wh), wx, wy)
    middle = wx + ww // 2
    write(image, TITLE[english], middle - text_width(TITLE[english], "grande") // 2, wy + 8, INK, "grande")
    told = (date or DATE)[english]
    write(image, told, middle - text_width(told) // 2, wy + 27, QUIET)
    x, y, foot = wx + 9, wy + TOP, wy + wh - 8

    left_half(image, x, y, foot, look, english, state, party, old, saturday, not focus)

    # The right: the tabs, and on one card the line and the month.
    x = wx + ww - 9 - RIGHT
    card(image, x, y + 17, RIGHT, foot - y - 17)
    switch(image, x, y, english, look, ours)
    x, width = x + 7, RIGHT - 14
    end = the_line(image, x, y + 22, width, look, english, rows, store, last)
    grid = foot - 5 - 42 - 5 * (SQUARE[1] + 1) - 19
    fits(end + 1 <= grid, f"the line ends at {end}, the month begins at {grid}")
    said_under(image, x, month(image, x, grid, width, look, english, days, today, played, focus, title) + 5, width, look,
               SAID[said][english])
    return image


def the_line(image, x, y, width, look, english, rows, store, last):
    y = heading(image, (LINE if store else OWN_LINE)[english], x, y, width)
    if not rows[english]:
        return words(image, FIRST_EVER[english], x, y, width, look)
    y = line_rows(image, rows[english], x, y, width, look, 18 if look.phone else 11)
    if last:
        y = words(image, LAST[english], x, y + 1, width, look) - 1
    return words(image, (TRUST if store else PERFECT)[english], x, y + 2, width, look, QUIET)


def said_under(image, x, y, width, look, text):
    """What the square in focus says: four rows at most, so nothing under the month ever moves."""
    fits(len(wrapped(text, width, look.face)) <= (5 if look.phone else 4), f"too long under the month: {text}")
    return words(image, text, x, y, width, look)


def phone(english, state="nuevo", party="nuevo", *, old=(), saturday=False, rows=OWN, store=False, last=False,
          played=MARCH, today=13, days=31, focus="", said="hoy", rolled=(0, 0)):
    """The same on a phone, and at a computer with the large letters: the two halves roll each by itself, and the head
    and the way out stay. `rolled`: how far down each is."""
    look = Face(True)
    image = behind()
    wx, wy, ww, wh = 8, 4, 624, 352
    over(image, plate("panel_paper", ww, wh), wx, wy)
    write(image, TITLE[english], wx + 10, wy + 9, INK, "grande")
    told = DATE[english]
    write(image, told, wx + ww - 10 - text_width(told, "grande"), wy + 9, QUIET, "grande")
    top, held = wy + 28, wh - 28 - 44
    wide = 296
    for side, how_far in enumerate(rolled):
        whole = canvas(wide, 900, "T")
        if side == 0:
            y = 1
            for text, label in old:
                y = waiting(whole, text[english], label[english], 0, y, wide, look) + 4
            tall = lone_half(None, state, 0, 0, wide - 12, look, english, saturday=saturday) + 12
            card(whole, 0, y, wide, tall)
            lone_half(whole, state, 6, y + 5, wide - 12, look, english, saturday=saturday)
            y += tall + 4
            tall = party_half(None, party, 0, 0, wide - 12, look, english) + 12
            card(whole, 0, y, wide, tall)
            party_half(whole, party, 6, y + 5, wide - 12, look, english)
            y += tall + 1
        else:
            x, room = 6, wide - 12
            end = the_line(None, x, 38, room, look, english, rows, store, last) + 6
            grid = month(None, x, end, room, look, english, days, today, played, focus) + 5
            y = grid + 5 * look.line + 6
            card(whole, 0, 31, wide, y - 31)
            switch(whole, 0, 0, english, look)
            the_line(whole, x, 38, room, look, english, rows, store, last)
            said_under(whole, x, month(whole, x, end, room, look, english, days, today, played, focus) + 5, room, look,
                       SAID[said][english])
        how_far = min(how_far, max(0, y - held))
        x = wx + 6 + side * (wide + 14)
        over(image, kit.cut(whole, 0, how_far, wide, held), x, top)
        if y > held:
            for name, start, size in (("scroll_track", 0, held), ("scroll_grabber", how_far * held // y, held * held // y)):
                over(image, plate(name, 6, size, 2), x + wide + 2, top + start)
    button(image, BACK[english], wx + ww - 8 - 128, wy + wh - 40, look, width=128)
    return image


def sheets():
    stamps, large = canvas(STAMP[0] * len(STAMPS), STAMP[1]), canvas(LARGE[0] * len(STAMPS), LARGE[1])
    for i, rows in enumerate((FRAME, RING, DOTS, DASH)):
        over(stamps, drawn(rows, *STAMP), i * STAMP[0], 0)
        if i < 2:
            over(large, drawn(stretched(rows, *LARGE)), i * LARGE[0], 0)
        else:
            over(large, drawn(rows), i * LARGE[0] + 3, 2)
    SHEET.update({"mes_sellos": stamps, "mes_sellos_grandes": large, "mes_hoy": drawn(TODAY),
                  "mes_hoy_grande": drawn(TODAY_LARGE), "tab_paper": drawn(TAB),
                  "tab_paper_shut": drawn(TAB_SHUT), "menu_hoy": drawn(HOY), "menu_clave": drawn(CLAVE)})
    return SHEET


LONE = ("nuevo", "a_medias", "actualizado", "terminado", "repetido", "ventana", "reloj", "sin_disco", "otra")
PARTY = ("nuevo", "a_medias", "fuera", "terminado", "entro", "fue", "repetido", "repetido_fuera", "ventana")


# What a slip can say, the longest of each kind: the trips of a player alone and those of a party. A guest's own day, when
# nobody saw how it ended, comes under a trip of theirs that waits.
SATURDAY_TOO = " Con La venganza del cangrejo.", " With La venganza del cangrejo."
SLIPS = (
    (("El del sábado 26 de septiembre sigue a medias: isla 6, día 12." + SATURDAY_TOO[0],
      "The one from Saturday, September 26 is still unfinished: island 6, day 12." + SATURDAY_TOO[1]), THAT),
    (("La repetición del sábado 26 de septiembre sigue a medias: isla 6, día 12." + SATURDAY_TOO[0],
      "Your repeat of Saturday, September 26 is still unfinished: island 6, day 12." + SATURDAY_TOO[1]), THAT),
    (("El del miércoles 30 de septiembre quedó así: Se quedó en el cayo, milla 52.",
      "The one from Wednesday, September 30 turned out like this: Stayed on the cay, mile 52."), COPY))
OUR_SLIPS = (
    (("El del grupo, del sábado 26 de septiembre, sigue a medias: isla 6, día 12." + SATURDAY_TOO[0],
      "The party's from Saturday, September 26 is still unfinished: island 6, day 12." + SATURDAY_TOO[1]), THAT),
    (("La repetición del grupo, del sábado 26 de septiembre, sigue a medias: isla 6, día 12." + SATURDAY_TOO[0],
      "The party's repeat of Saturday, September 26 is still unfinished: island 6, day 12." + SATURDAY_TOO[1]), THAT),
    (("El del grupo, del miércoles 30 de septiembre, quedó así: Se quedaron en el cayo, milla 52.",
      "The party's from Wednesday, September 30 turned out like this: They stayed on the cay, mile 52."), COPY))
UNSEEN = (("No viste cómo acabó el del grupo del 30 de septiembre, como cuando se va la luz en la novela.",
           "You didn't see how the party's run of September 30 ended, like when the power goes out during the novela."), "")


def every_day():
    """Every left half there can be, in both languages, laid out and measured. There is one file for the trip of a player
    alone and one for the party they host, so one of another day waits only over a trip of today's that is not in that
    file: not started, or known from another computer or from a friend's game."""
    look, room, foot = Face(False), [], PAGE[3] - 8
    for english in (0, 1):
        for saturday in (False, True):
            for state in LONE:
                mine = ((),) + tuple((one,) for one in SLIPS if state in ("nuevo", "sin_disco", "otra", "terminado", "reloj"))
                for party in PARTY if state != "reloj" else ("",):
                    ours = ((),) + tuple((one,) for one in OUR_SLIPS
                                         if party in ("", "nuevo", "fuera", "terminado", "entro", "fue"))
                    ours += tuple(one + (UNSEEN,) for one in ours if party in ("", "nuevo"))
                    for old in (one + other for one in mine for other in ours):
                        room.append((left_half(None, 9, TOP, foot, look, english, state, party, old,
                                               saturday and state != "reloj", True),
                                     english, saturday, state, party, len(old)))
    return sorted(room)


def states_board(english):
    """Each of the two halves in every state it has, and the slips of another day, twice as large."""
    look, wide = Face(False), LEFT
    columns = [[], [], []]
    for state, column in zip(LONE, (0, 0, 0, 0, 1, 1, 1, 1, 1)):
        tall = lone_half(None, state, 0, 0, wide - 12, look, english) + 10
        shown = canvas(wide, tall, "T")
        card(shown, 0, 0, wide, tall)
        lone_half(shown, state, 6, 4, wide - 12, look, english, focus=state == "nuevo")
        columns[column].append(shown)
    for state in PARTY:
        tall = party_half(None, state, 0, 0, wide - 12, look, english) + 11
        shown = canvas(wide, tall, "T")
        card(shown, 0, 0, wide, tall)
        party_half(shown, state, 6, 4, wide - 12, look, english)
        columns[2].append(shown)
    for text, label in ((OLD, THAT), (OLD_DONE, COPY), (OLD_OURS, THAT), UNSEEN):
        said = text[english], label[english] if label else ""
        shown = canvas(wide, waiting(None, *said, 0, 0, wide, look), "T")
        waiting(shown, *said, 0, 0, wide, look)
        min(columns, key=lambda column: sum(one.height + 8 for one in column)).append(shown)
    tall = 8 + max(sum(one.height + 8 for one in column) for column in columns)
    board = canvas(3 * wide + 32, tall, "T")
    for i, column in enumerate(columns):
        y = 8
        for one in column:
            over(board, one, 8 + i * (wide + 8), y)
            y += one.height + 8
    return kit.scaled(board, 2)


WAYS = (("Seguir el viaje", "menu_go"), ("Jugar a solas", "menu_solo"), ("Hospedar partida", "menu_host"),
        ("Unirse", "menu_join"), ("Lo que toca hoy", "menu_hoy"), ("Recuerdos", "menu_recuerdos"))
ON_TITLE = "Las mismas islas para todo el mundo y un solo intento que cuenta. Hoy todavía no has ido por tu cuenta."
GOAL = "Pa' la próxima, un recuerdo: Foto de la familia. Termina tu primer viaje, llegues o no."
IN_LOBBY = "Lo que toca hoy, 13 de marzo. Cuenta una sola vez. A ti te tocó Médico."
FULLEST = (("Ya cambió el día: esto es lo nuevo.", INK),
           ("Ya fueron hoy: Papo, Dayana, El Flaco de la B. Este va por amor al arte. No suma, y el día te lo gasta "
            "igual. A ti te tocó Médico.", INK),
           ("Quien hospeda va por el 14 de marzo y tu reloj por el 13 de marzo. Uno de los dos anda perdido.", QUIET))
PLAY = (("Seguir", "menu_resume"), ("Libreta", "menu_libreta"), ("Mapa", "menu_map"), ("Ajustes", "menu_settings"),
        ("Controles", "menu_controls"), ("Guardar y salir", "menu_leave"), ("Abandonar viaje", "menu_abandon"))


def around_board():
    """The title, the lobby, the run's menu with its question, and the summary, one to one."""
    title = title_screen(WAYS, "Lo que toca hoy", ON_TITLE, goal=GOAL)
    plain, _ = lobby("A bordo (3/4)", ((IN_LOBBY, INK),),
                     ((("Tu pinta", "menu_pinta", False), ("Recuerdos", "menu_recuerdos", False),
                       ("Quitar lo de hoy", "menu_hoy", False)),
                      (("Empezar viaje", "menu_go", True), ("Cerrar partida", "menu_quit", False))), crew=3,
                     medida=lambda image, x, y, width: medida_row(image, x, y, width, Face(False), 0))
    full, tall = lobby("A bordo (4/4)", FULLEST,
                       ((("Tu pinta", "menu_pinta", False), ("Recuerdos", "menu_recuerdos", False),
                         ("Quitar lo de hoy", "menu_hoy", False)),
                        (("Empezar viaje", "menu_go", True), ("Cerrar partida", "menu_quit", False))),
                       medida=lambda image, x, y, width: medida_row(image, x, y, width, Face(False), 0))
    menu = run_menu((("Lo que toca hoy · 13 de marzo", "1"), ("Pes 1 · Con 0 · Med 0 · Nav 0", "s")), PLAY, "Seguir")
    asks = question(png.read_png(kit.CAPTURES / "menu_pausa.png"), "¿Abandonar el viaje?",
                    "Se acaba aquí y queda apuntada la milla 0. El intento es como el pan: uno al día.", "Cancelar",
                    "Abandonar")
    ends = summary(("Lo que toca hoy, 13 de marzo. Milla 0, día 1. Queda apuntado.",),
                   (("Repetir por amor al arte", "menu_go", True), ("Copiar resultado", "", False),
                    ("Recuerdos", "menu_recuerdos", False), ("Tu pinta", "menu_pinta", False),
                    ("Volver al inicio", "menu_quit", False)))
    print(f"hoy: the fullest lobby is {tall} px tall")
    rows = [kit.side_by_side(pair, 8) for pair in ((title, ends), (plain, full), (menu, asks))]
    return kit.stacked(rows, 8)


def things_board():
    """The small pictures at 6x, on what they stand on, beside a person."""
    board = canvas(372, 88, "T")
    over(board, kit.pose(kit.person(hair="hair_0"), "down"), 0, 4)
    menu_look = Face(False)
    for i, (label, icon) in enumerate((("Lo que toca hoy", "menu_hoy"), ("Tengo una clave", "menu_clave"))):
        button(board, label, 34, 6 + i * 26, menu_look, icon=icon, width=116, focus=i == 1)
    switch(board, 156, 6, 0, menu_look)
    rect(board, 158, 24, 210, 8, "1")
    small = {**MARCH, 11: "a_medias", 13: 52}
    for at, days in ((34, (4, 5, 6)), (34 + 3 * 41, (11, 13, 14))):
        for i, day in enumerate(days):
            square(board, at + i * 41, 62, 40, 18, menu_look, day, 13, small, day == 6)
    square(board, 34 + 6 * 41, 62, 40, 18, menu_look, 12, 13, {12: "sin_resultado"}, False)
    return kit.scaled(board, 4)


# Two slips for a Saturday 13 of March whose left half has to roll.
STAYED = (("El del viernes 12 de marzo quedó así: Se quedó en el cayo, milla 52.",
           "The one from Friday, March 12 turned out like this: Stayed on the cay, mile 52."), COPY)
REPEAT_WAITS = (("La repetición del grupo, del sábado 6 de marzo, sigue a medias: isla 3, día 4." + SATURDAY_TOO[0],
                 "The party's repeat of Saturday, March 6 is still unfinished: island 3, day 4." + SATURDAY_TOO[1]), THAT)


def main():
    for name, image in sheets().items():
        check(name, image)
        kit.write(image, name)
    room = every_day()
    fits(all(one[0] >= 0 for one in room if not one[-1] or (one[-1] == 1 and not one[2])),
         f"a day with nothing else waiting has to roll: {room[0]}")
    rolls = [one for one in room if one[0] < 0]
    print(f"hoy: {len(room)} left halves; {len(rolls)} roll, by {-room[0][0]} px at most: {room[0][1:]}")
    ended = {**MARCH, 13: 52}
    kit.write(things_board(), "hoy_cosas", kit.BOARDS)
    kit.write(kit.scaled(page(0, date=WEDNESDAY, today=10, played=EARLY), 2), "hoy_pagina", kit.BOARDS)
    kit.write(kit.scaled(page(1, old=(STAYED, REPEAT_WAITS), saturday=True, rows=TOGETHER, store=True,
                              ours=True, played=OURS_MARCH, focus="6", said="largo"), 2), "hoy_pagina_llena", kit.BOARDS)
    kit.write(kit.scaled(page(0, "terminado", "terminado", saturday=True, rows=CROWD, store=True, last=True, played=ended,
                              focus="13", said="13"), 2), "hoy_pagina_despues", kit.BOARDS)
    page(1, "terminado", "terminado", saturday=True, rows=CROWD, store=True, last=True, played=ended)
    for english in (0, 1):
        kit.write(states_board(english), "hoy_estados_en" if english else "hoy_estados", kit.BOARDS)
    first = phone(0, saturday=True, rows=FRIENDS, store=True)
    second = phone(1, "terminado", "terminado", saturday=True, rows=CROWD, store=True, last=True, played=ended, focus="13", said="13",
                   rolled=(90, 900))
    kit.write(kit.scaled(kit.stacked([first, second], 8), 2), "hoy_telefono", kit.BOARDS)
    kit.write(around_board(), "hoy_alrededor", kit.BOARDS)


if __name__ == "__main__":
    main()
