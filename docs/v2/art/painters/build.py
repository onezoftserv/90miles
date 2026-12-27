"""Paints every drawing of v2 again: python3 -I docs/v2/art/painters/build.py [name ...]

With `V2_ART_OUT=<folder>` it writes there and not in docs/v2/art, to compare (the pictures of the landing places
need data/*_ground.png copied into it first). Several painters at once, one Python each, a round after another: whoever
reads what another one writes is in a later round.
"""
import concurrent.futures
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROUNDS = (
    ("vecinos", "balsa", "felo", "amarillo", "lata", "caimos_golf", "caimos_marina", "caimos_ventanita",
     "caimos_perros", "luces", "vuelven", "pasajeros", "caimos_piscina", "caimos_cola", "caimos_pelicula",
     "caimos_quince", "luces_a", "luces_b", "rompientes", "logros"),
    ("venta", "animales", "merengue", "pasito", "sitios_a"),
    ("todos",),
    # The hotel of v2. Its people one after another, because their boards read the heads the others paint; what does not
    # move last, side by side, with the ground and the picture of the whole island among them.
    ("hotel_gente",),
    ("hotel_huesped",),
    ("hotel_turno",),
    ("hotel_playa", "hotel_casas", "hotel_piso"),
    # The challenges. The raft's hole first: what burns puts it on its board.
    ("medidas_hueco", "medidas_caja", "medidas_foto", "medidas_lancha", "medidas_cunos"),
    ("medidas_palo",),
    # The day's trip, a friend's trip and the raised hands. `ventana_kit` has the windows all three stand in.
    ("hoy", "clave", "mano"),
)


def paint(name):
    return name, subprocess.run([sys.executable, "-I", str(HERE / f"{name}.py")], capture_output=True, text=True)


def told(name, done):
    print(f"{name}: {'done' if not done.returncode else 'BROKEN'}")
    if done.returncode or done.stderr.strip():  # a painter of the hotel that could not be asked says so there, and goes on
        print(done.stdout[-2000:], done.stderr[-2000:])
    return done.returncode != 0


def main(names):
    unknown = sorted(set(names) - {name for round_names in ROUNDS for name in round_names})
    if unknown:
        print(f"no painter called {', '.join(unknown)}: they are {', '.join(sorted(sum(ROUNDS, ())))}")
        return 2
    broken = 0
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count() or 1) as pool:
        for round_names in ROUNDS:
            broken += sum([told(*made) for made in pool.map(paint, [n for n in round_names if not names or n in names])])
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
