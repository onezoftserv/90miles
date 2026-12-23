"""The 27 achievement pictures, put together: it takes the drawings of whichever of logros_a.py to logros_f.py there are and
paints docs/v2/art/sheets/logros.png (27 columns of 22x16: won, then the dark shape), logros_sello.png (the same in
stamps of 64x64: won, then not won) and the boards logros.png and logros_chicos.png. One not drawn yet leaves its place
empty. How to draw one: logros_kit.py.

    python3 -I docs/v2/art/painters/logros.py                                  # everything, with the checks
    python3 -I docs/v2/art/painters/logros.py --store <folder>                 # and the 54 pictures of 256x256 for Steam
    python3 -I docs/v2/art/painters/logros.py --look dolphins --to <folder>    # work boards of one (or several), no checks
"""
import argparse
import importlib
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kit  # noqa: E402
import logros_kit  # noqa: E402

MODULES = ("logros_a", "logros_b", "logros_c", "logros_d", "logros_e", "logros_f")


def everything(strict=True):
    """{id: Logro} of the modules there are; one id in two of them is a mistake. With strict=False a module that does
    not load yet (somebody is in the middle of it) is told and left out."""
    found = {}
    for name in MODULES:
        if not (HERE / f"{name}.py").is_file():
            continue
        try:
            module = importlib.import_module(name)
        except Exception as error:
            if strict:
                raise
            print(f"{name}.py does not load, left out: {error!r}")
            continue
        for key, logro in module.LOGROS.items():
            if key in found:
                raise SystemExit(f"logros: {key} is in two modules, the second is {name}")
            found[key] = logro
    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--look", nargs="+", metavar="ID", default=[])
    parser.add_argument("--to", default=".")
    parser.add_argument("--store", metavar="FOLDER")
    args = parser.parse_args(argv)
    logros = everything(strict=not args.look)
    if args.look:
        for name in args.look:
            logro, to = logros[name], pathlib.Path(args.to)
            won, asleep = logro.won(), logro.asleep()
            row, dark = logros_kit.small_won(logro), logros_kit.small_asleep(logro)
            logros_kit.look(won, to / f"{name}.png")
            logros_kit.look(asleep, to / f"{name}_no.png")
            kit.write(logros_kit.shown([kit.scaled(row, 12), kit.scaled(dark, 12), row, dark]), f"{name}_row", to)
            for problem in logros_kit.check(name, logro, won, asleep, row, dark):
                print(problem)
        return 0
    done = logros_kit.export(logros, store=args.store)
    print(f"logros.py: {len(done)} of {len(logros_kit.ORDER)} painted")
    return 0


if __name__ == "__main__":
    sys.exit(main())
