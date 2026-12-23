"""Paints every drawing of v2 again: python3 -I docs/v2/art/painters/build.py [name ...]

With `V2_ART_OUT=<folder>` it writes there and not in docs/v2/art, to compare (the pictures of the landing places
need data/*_ground.png copied into it first). Several painters at once, one Python each, in no order: no painter
reads what another one writes.
"""
import concurrent.futures
import os
import pathlib
import subprocess
import sys

HERE = pathlib.Path(__file__).resolve().parent
PAINTERS = ("vecinos", "balsa", "felo", "amarillo", "lata", "caimos_golf", "caimos_marina", "caimos_ventanita",
            "caimos_perros", "luces")
## Reads the sheets the others write, so it goes last.
LAST = "todos"


def paint(name):
    return name, subprocess.run([sys.executable, "-I", str(HERE / f"{name}.py")], capture_output=True, text=True)


def told(name, done):
    print(f"{name}: {'done' if not done.returncode else 'BROKEN'}")
    if done.returncode:
        print(done.stdout[-2000:], done.stderr[-2000:])
    return done.returncode != 0


def main(names):
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count() or 1) as pool:
        broken = sum([told(*made) for made in pool.map(paint, [n for n in names or PAINTERS if n != LAST])])
    if not names or LAST in names:
        broken += told(*paint(LAST))
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
