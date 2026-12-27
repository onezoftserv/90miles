"""Paints the window of a friend's trip ("Tengo una clave") and where the words stand: python3 -I clave.py

Sheet, in docs/v2/art/sheets/: clave_fichas.png, 66x9: six cells of 11x9 (FICHAS), what the window says of each word.
Boards, in docs/v2/art/boards/clave_*.png. The key's picture is hoy.py's. Page: docs/v2/art/la-clave.md
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import hoy  # noqa: E402
import kit  # noqa: E402
import medidas_cunos as box  # noqa: E402
import png  # noqa: E402
from medidas_cunos import INK, QUIET, text_width, wrapped  # noqa: E402
from paint import canvas  # noqa: E402
from ventana_kit import (RED, SHEET, Face, behind, button, button_width, check, drawn, fits, flow, lobby, over, plate,  # noqa: E402
                         rect, run_menu, summary, words, write)

# A word: none yet, one of the list, one that is not in it. Alone: a phrase, which is no clave; a code whose day has not
# come; and one of another series.
FICHAS = ("vacia", "buena", "mala", "frase", "espera", "ojo")
FICHA = (11, 9)
VACIA = (
    ".BB.BBB.BB.",
    "B.........B",
    "B.........B",
    "...........",
    "B.........B",
    "B.........B",
    "...........",
    "B.........B",
    ".BB.BBB.BB.",
)
BUENA = (
    ".nnnnnnnnn.",
    "neeeeeeeeen",
    "neeeeee1een",
    "neeeee11een",
    "ne1ee11eeen",
    "ne1111eeeen",
    "nee11eeeeen",
    "neeeeeeeeen",
    ".nnnnnnnnn.",
)
MALA = (
    ".rrrrrrrrr.",
    "r.........r",
    "r.rr...rr.r",
    "r..rr.rr..r",
    "r...rrr...r",
    "r..rr.rr..r",
    "r.rr...rr.r",
    "r.........r",
    ".rrrrrrrrr.",
)
FRASE = (
    "...........",
    "..uu...uu..",
    ".uu...uu...",
    ".u....u....",
    ".uuu..uuu..",
    ".uuu..uuu..",
    ".uuu..uuu..",
    "...........",
    "...........",
)

ESPERA = (
    "...bbbbb...",
    "..bWWWWWb..",
    ".bWWWnWWWb.",
    ".bWWWnWWWb.",
    ".bWWWnnnWb.",
    ".bWWWWWWWb.",
    ".bWWWWWWWb.",
    "..bWWWWWb..",
    "...bbbbb...",
)

OJO = (
    "...nnnnn...",
    "..nyyyyyn..",
    ".nyyynyyyn.",
    ".nyyynyyyn.",
    ".nyyynyyyn.",
    ".nyyyyyyyn.",
    ".nyyynyyyn.",
    "..nyyyyyn..",
    "...nnnnn...",
)

ASKS = ("¿Cuál es la clave?", "What's the code?")
PASTE, USE, BACK = ("Pegar", "Paste"), ("Usar", "Use it"), ("Volver", "Back")
ALWAYS = ("Un viaje con clave no suma: se va por gusto.", "A run with a code doesn't count. You go for the fun of it.")
MESSAGE = ("90 MILLAS · Te paso la clave de mi viaje: guagua mango chancleta bolero · serie 3 · A ver hasta dónde llegas.",
           "90 MILLAS · Here's the code for my run: guagua mango chancleta bolero · series 3 · Let's see how far you get.")
# What is in the field, the four words' cells, the line, whether "Usar" is on.
STATES = {
    "nada": (("", ""), "vvvv", ("Cuatro palabras, el mensaje entero de un socio o la frase que se te ocurra.",
                                "Four words, a friend's whole message, or any phrase you like."), False),
    "clave": (("guagua mango chancleta bolero",) * 2, "bbbb",
              ("Clave completa: guagua mango chancleta bolero.", "That's a whole code: guagua mango chancleta bolero."),
              True),
    "mensaje": (MESSAGE, "bbbb", ("Clave completa: guagua mango chancleta bolero. Trae Operativo nacional y El encargo.",
                                  "That's a whole code: guagua mango chancleta bolero. It comes with Operativo nacional "
                                  "and El encargo."), True),
    "nada_copiado": (("", ""), "vvvv", ("No hay nada copiado.", "There's nothing copied."), False),
    "serie": (MESSAGE, "o", ("Esa clave es de la serie 3 y tu juego va por la 4: las palabras son las mismas, las "
                                "islas no.", "That code is from series 3 and your game is on 4. Same words, different "
                                "islands."), True),
    "frase": (("la balsa de mi tío Ramón",) * 2, "f",
              ("De esa frase sale un viaje. Quien la escriba igual cae en el mismo.",
               "That phrase makes a run. Whoever types it the same way gets the same one."), True),
    "error": (("guagua mango chancleto bolero",) * 2, "bbmb",
              ("«chancleto» no está en la lista. ¿Será «chancleta»?",
               "\"chancleto\" isn't on the list. Could it be \"chancleta\"?"), False),
    "sin_pista": (("guagua pasaporte chancleta bolero",) * 2, "bmbb",
                  ("«pasaporte» no está en la lista. Pregunta otra vez, que por teléfono se oye cualquier cosa.",
                   "\"pasaporte\" isn't on the list. Ask again. Over the phone you can hear anything."), False),
    "manana": (("trova limonada garza yuca",) * 2, "e",
               ("Esa clave todavía no toca. Paciencia, que en colas tenemos experiencia.",
                "That code isn't up yet. Patience: if there's one thing we know, it's waiting in line."), False),
}

# The most a line can have to say: the widest four words there are and the two widest medidas, and another series with them.
WORDS = " ".join(["guayabera"] * 4)
LONGEST = ((f"Clave completa: {WORDS}. Trae La venganza del cangrejo y Balsa de segunda mano.",
            "Esa clave es de la serie 13 y tu juego va por la 14: las palabras son las mismas, las islas no. Trae La "
            "venganza del cangrejo y Balsa de segunda mano."),
           (f"That's a whole code: {WORDS}. It comes with La venganza del cangrejo and Balsa de segunda mano.",
            "That code is from series 13 and your game is on 14. Same words, different islands. It comes with La venganza "
            "del cangrejo and Balsa de segunda mano."))


def cells(image, which, x, y, look):
    """The four words in their order, each a cell; what is said of the whole has one, beside the line."""
    for i, letter in enumerate(which):
        name = {"v": "vacia", "b": "buena", "m": "mala", "f": "frase", "e": "espera", "o": "ojo"}[letter]
        shown = kit.cut(SHEET["clave_fichas"], FICHAS.index(name) * FICHA[0], 0, *FICHA)
        over(image, shown, x + (i + 4 - len(which)) * 13, y)


def window(image, state, english, look, *, wide=0, top=None, focus="field"):
    """The window alone; its height is the same in every state."""
    typed, which, told, usable = STATES[state]
    wide = wide or (442 if look.phone else 358)
    field, side = 32 if look.phone else 16, 58
    room = wide - 24 - side
    rows = 3
    fits(all(len(wrapped(one, room, look.face)) <= rows for one in (*(one[2][english] for one in STATES.values()),
                                                                   *LONGEST[english])),
         "a line of the clave's window is too long")
    tall = 32 + field + 6 + rows * look.line + 8 + look.tall + 8 + look.line + 9
    x, y = 320 - wide // 2, (361 - tall) // 2 if top is None else top
    if not image:
        return tall
    over(image, plate("panel_paper", wide, tall), x, y)
    write(image, ASKS[english], 320 - text_width(ASKS[english], "grande") // 2, y + 8, INK, "grande")
    left, inner = x + 12, wide - 24
    y += 28
    over(image, plate("line_edit", inner, field), left, y)
    text, tops = typed[english], box.glyphs(look.face)["H"].top
    while text_width(text, look.face) > inner - 14:  # the end of a long one is what is seen, where the caret stands
        text = text[1:]
    end = write(image, text, left + 6, y + (field - tops) // 2, INK, look.face)
    rect(image, end, y + (field - tops) // 2 - 1, 1, tops + 3, INK)
    if focus == "field":
        over(image, plate("focus_ring", inner + 2, field + 2, 2), left - 1, y - 1)
    y += field + 6
    cells(image, which, left + 1, y + (4 if look.phone else 0), look)
    words(image, told[english], left + side, y, room, look, RED if "m" in which else INK)
    y += rows * look.line + 8
    names = ((PASTE[english], True), (USE[english], usable), (BACK[english], True))
    widths = [max(96 if look.phone else 60, button_width(one, look)) for one, _ in names]
    at = 320 - (sum(widths) + 12) // 2
    for (one, on), width in zip(names, widths):
        if on:
            button(image, one, at, y, look, width=width, focus=focus == one)
        else:
            box.laid(image, plate("button", width, look.tall), at, y, 0.3)
            write(image, one, at + (width - text_width(one, look.face)) // 2, y + (look.tall - tops) // 2, INK, look.face)
        at += width + 6
    y += look.tall + 8
    write(image, ALWAYS[english], 320 - text_width(ALWAYS[english], look.face) // 2, y + look.drop, QUIET, look.face)
    return tall


def states_board():
    """Everything the window can say: Spanish at the left, English at the right."""
    look = Face(False)
    tall = window(None, "nada", 0, look)
    columns = []
    for english in (0, 1):
        shown = []
        for state in STATES:
            image = canvas(640, tall + 4, "n")
            window(image, state, english, look, top=2, focus="field")
            shown.append(kit.cut(image, 320 - 181, 0, 362, tall + 4))
        columns.append(kit.stacked(shown, 4))
    return kit.scaled(kit.side_by_side(columns, 6), 2)


def whole(state, english, phone):
    image = behind()
    window(image, state, english, Face(phone))
    return image


def oficios():
    """The window of the oficios with a friend's trip in it: the line under its heading and the three of its foot."""
    now = png.read_png(kit.CAPTURES / "menu_oficio.png")
    out = kit.cut(now, 0, 0, 640, 360)
    x, y, wide = 80, 45, 480
    lines = ("Clave: guagua mango chancleta bolero", "Medidas: Operativo nacional y El encargo")
    top, more = y - 11, 11 * len(lines)
    over(out, plate("panel_paper", wide, 270 + more), x, top)
    over(out, kit.cut(now, x + 4, y + 4, wide - 8, 24), x + 4, top + 4)
    for i, text in enumerate(lines):
        write(out, text, 320 - text_width(text) // 2, top + 25 + i * 11, INK)
    over(out, kit.cut(now, x + 4, y + 29, wide - 8, 208), x + 4, top + 29 + more)
    flow(out, (("Quitar la clave", "menu_clave", False), ("Las medidas", "menu_medidas", False), ("Volver", "", False)), x,
         top + more + 243, wide, Face(False), 20)
    return out


def around_board():
    """Where else the words stand: the oficios, an ordinary lobby, the run's menu and the summary, one to one."""
    alone = (("Seguir", "menu_resume"), ("Libreta", "menu_libreta"), ("Mapa", "menu_map"), ("Ajustes", "menu_settings"),
             ("Controles", "menu_controls"), ("Las medidas", "menu_medidas"), ("Copiar la clave", "menu_clave"),
             ("Guardar y salir", "menu_leave"), ("Abandonar viaje", "menu_abandon"))
    plain, tall = lobby("A bordo (4/4)", (("Viaje con clave: guagua mango chancleta bolero. No suma, pero se goza.", INK),),
                        ((("Tu oficio: Pescador", "menu_nailon", False), ("Tu pinta", "menu_pinta", False),
                          ("Recuerdos", "menu_recuerdos", False)),
                         (("Quitar la clave", "menu_clave", False), ("Las medidas", "menu_medidas", False)),
                         (("Empezar viaje", "menu_go", True), ("Cerrar partida", "menu_quit", False))))
    print(f"clave: the host's lobby is {tall} px tall")
    menu = run_menu((("Clave: guagua mango chancleta bolero", "1"), ("Pes 1 · Con 0 · Med 0 · Nav 0", "s")), alone,
                    "Copiar la clave")
    ends = summary(("La clave de este viaje: guagua mango chancleta bolero",),
                   (("Otra vez", "menu_go", True), ("Copiar la clave", "menu_clave", False),
                    ("Recuerdos", "menu_recuerdos", False), ("Tu oficio", "menu_oficio", False),
                    ("Tu pinta", "menu_pinta", False), ("Volver al inicio", "menu_quit", False)))
    return kit.stacked([kit.side_by_side(pair, 8) for pair in ((oficios(), plain), (menu, ends))], 8)


def main():
    hoy.sheets()
    sheet = canvas(FICHA[0] * len(FICHAS), FICHA[1])
    for i, rows in enumerate((VACIA, BUENA, MALA, FRASE, ESPERA, OJO)):
        over(sheet, drawn(rows), i * FICHA[0], 0)
    SHEET["clave_fichas"] = sheet
    # The pictures of two buttons that are not of the menus' own.
    SHEET.update({"menu_medidas": box.mark(), "menu_oficio": box.ui("mark_knows"),
                  "menu_nailon": png.read_png(kit.ART / "items" / "fishing_line.png")})
    check("clave_fichas", sheet)
    kit.write(sheet, "clave_fichas")
    kit.write(states_board(), "clave_estados", kit.BOARDS)
    kit.write(kit.scaled(kit.side_by_side([whole("clave", 0, False), whole("error", 1, True)], 8), 2), "clave_pantallas",
              kit.BOARDS)
    kit.write(around_board(), "clave_alrededor", kit.BOARDS)


if __name__ == "__main__":
    main()
