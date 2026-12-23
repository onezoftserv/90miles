"""The two boards of the first page (docs/v2/art/README.md): everybody and most things of v2 beside a person, at one
size. It reads the finished sheets, so build.py paints it last: python3 -I docs/v2/art/painters/todos.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import png  # noqa: E402
from paint import over  # noqa: E402

DATA, PEOPLE = kit.OUT / "data", kit.SHEETS / "people"
WIDE, TIMES = 400, 3


def sheet(name, *cell):
    """A region of a finished sheet, without the clear border round it."""
    image = kit.cut(png.read_png(kit.SHEETS / f"{name}.png"), *cell)
    return trimmed(image)


def trimmed(image):
    drawn = [(x, y) for y in range(image.height) for x in range(image.width) if image.alpha(x, y)]
    left, top = min(x for x, _ in drawn), min(y for _, y in drawn)
    return kit.cut(image, left, top, max(x for x, _ in drawn) - left + 1, max(y for _, y in drawn) - top + 1)


def who(name):
    return trimmed(kit.pose(kit.somebody(name, DATA, PEOPLE)))


def shade(out, middle, foot, width):
    """The soft shadow under what stands: the ground at three quarters, as the game's is."""
    for y in range(-2, 3):
        half = width / 2 * (1 - (y / 3) ** 2) ** 0.5
        for x in range(round(middle - half), round(middle + half) + 1):
            if 0 <= x < out.width and 0 <= foot + y < out.height:
                out.set(x, foot + y, tuple(v * 3 // 4 for v in out.get(x, foot + y)[:3]) + (255,))


def row(under, things, tall):
    """A person and the things, feet on one line, spread over the whole width."""
    me = trimmed(kit.pose(kit.person(hair="hair_1")))
    line = [me] + things
    out = kit.ground(under, WIDE, tall)
    free = WIDE - sum(image.width for image in line)
    if free < 2 * (len(line) + 1):
        raise SystemExit(f"todos: a row of {under} is {2 * (len(line) + 1) - free} px too wide")
    x = 0.0
    for image in line:
        x += free / (len(line) + 1)
        if under != "sea":
            shade(out, round(x) + image.width // 2, tall - 6, image.width)
        over(out, image, round(x), tall - 5 - image.height)
        x += image.width
    return out


def umbrella():
    both = png.read_png(kit.SHEETS / "sombrilla.png")
    out = kit.cut(both, 0, 0, 40, 52)
    over(out, kit.cut(both, 40, 0, 40, 52), 0, 0)
    return trimmed(out)


def cart():
    """The cart's two halves with its man between them, as the picture of the golf course sorts them."""
    golf = png.read_png(kit.SHEETS / "landfall_golf.png")
    out = png.blank(56, 48)
    over(out, kit.cut(golf, 224, 147, 52, 30), 0, 0)
    over(out, kit.pose(kit.somebody("el_del_carrito", DATA, PEOPLE), "side"), 2, 4)
    over(out, kit.cut(golf, 276, 147, 52, 48), 0, 0)
    return trimmed(out)


def first():
    """vecinos-de-mar, y-la-balsa, felo-y-el-tareco, el-amarillo, la-lata and donde-caimos."""
    sea = [sheet("vecinos", 0, 48 * index, 64, 48) for index in range(9)]
    rows = [
        row("sea", sea[:5], 56),
        row("sea", sea[5:], 56),
        row("beach", [who("el_funcionario"), who("el_funcionario_visera"), who("el_funcionario_orejeras"),
                      who("el_funcionario_casco"), umbrella()]
            + [sheet("ventanilla", 24 * index, 0, 24, 52) for index in range(3)]
            + [who("el_vendedor"), who("cliente_vendedor")], 62),
        row("beach", [who("felo"), sheet("cartel_felo", 0, 0, 26, 30)]
            + [sheet("tareco", 40 * index, 0, 40, 40) for index in range(6)], 52),
        row("beach", [who("el_amarillo"), sheet("farol", 8, 0, 8, 12), sheet("rumbo_papel", 0, 0, 30, 32),
                      sheet("sign_lata", 0, 0, 24, 34), sheet("lata", 16, 0, 16, 16), sheet("lata", 0, 0, 16, 16),
                      cart(), who("el_de_la_carpeta"), sheet("landfall_perros", 120, 0, 29, 22),
                      sheet("landfall_perros", 91, 68, 29, 18), sheet("landfall_perros", 152, 42, 34, 22)], 58),
        row("beach", [sheet("landfall_ventanita", *cell)
                      for cell in ((0, 166, 32, 26), (32, 166, 32, 32), (64, 166, 32, 32), (96, 166, 32, 32))]
            + [sheet("landfall_perros", 150, 0, 32, 32)], 52),
    ]
    return rows


def second():
    """vecinos-que-vuelven, se-vende-balsa, el-frio-y-el-merengue, hay-puesto, un-pasito-al-fondo, y-la-balsa-otra-vez
    and otros-cuatro-sitios."""
    boat = [sheet("vecinos_dos", 0, 48 * index, 64, 48) for index in (0, 1, 4)]
    return [
        row("sea", boat + [sheet("vecinos_dos", 0, 288, 64, 48), sheet("puerco", 256, 0, 32, 24)], 56),
        row("beach", [who("la_del_bote"), who("el_del_bote"), sheet("balsa_en_venta", 0, 0, 56, 64),
                      sheet("cartel_venta", 0, 0, 26, 39), who("el_que_busca_al_perro")]
            + [sheet("boba", 38 * index, 0, 38, 28) for index in (0, 2)] + [sheet("nido_boba", 108, 0, 36, 24),
                                                                         sheet("seagull_laugh", 16, 0, 16, 16)], 72),
        row("beach", [who("pasajero_puerco"), sheet("puerco", 64, 0, 32, 24), who("pasajero_sabe"),
                      who("pasajero_novio"), who("balsera_novia"), sheet("cajita", 0, 0, 16, 16),
                      sheet("tareco", 520, 0, 40, 40), sheet("tareco", 560, 0, 40, 40),
                      sheet("tareco", 640, 0, 40, 40)], 52),
        row("beach", [who("pasajero_paquete"), sheet("bultos", 0, 0, 48, 40), sheet("bultos", 0, 80, 48, 40),
                      who("pasajero_la_ex"), who("pasajero_el_ex"), who("pasajero_civil")]
            + [sheet("maletin", 24 * index, 0, 24, 30) for index in (0, 3)], 52),
        row("beach", [who("el_de_las_toallas"), sheet("landfall_piscina", 242, 153, 34, 42), who("la_de_la_lista"),
                      sheet("landfall_cola", 128, 94, 32, 32), sheet("landfall_cola", 160, 94, 32, 32),
                      sheet("landfall_cola", 0, 94, 64, 46)], 56),
        row("beach", [sheet("landfall_pelicula", *cell) for cell in ((118, 126, 40, 31), (190, 126, 62, 46))]
            + [sheet("landfall_quince", *cell) for cell in ((274, 40, 62, 48), (274, 90, 36, 31), (46, 122, 32, 32),
                                                            (80, 122, 28, 30))], 58),
    ]


def main():
    for name, rows in (("todos", first()), ("todos_dos", second())):
        kit.write(kit.scaled(kit.stacked(rows, 2), TIMES), name, kit.BOARDS)


if __name__ == "__main__":
    main()
