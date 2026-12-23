"""Takes the phone's screenshots for Google Play from the running game (OpenSpec change la-ficha-del-telefono).

    python3 -I tools/page/phone_shots.py --godot godot

plays the same scenes as page.py, with the game inside the phone's glass (its buttons, its large letters),
and writes build/page/phone/es/*.png and build/page/phone/en/*.png, 1920x1080, in the order the page shows
them. Google Play takes from two to eight and shows the first ones largest.

    --languages es      one language
    --only 03-almendron one picture

Needs what page.py needs, but no ffmpeg. About ten minutes on four cores.
"""
import argparse
import os
import shutil
import sys
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import page  # noqa: E402

# A phone of 16:9, the only shape Google Play takes for the pictures it may show larger.
SCREEN = (1920, 1080)
MOST = 8


@dataclass(frozen=True)
class Shot:
    name: str
    take: str
    still: str


SHOTS: tuple[Shot, ...] = (
    Shot("01-almendron", "almendron", "almendron_10"),
    Shot("02-patrulla", "patrulla", "patrulla_03"),
    Shot("03-rayo", "mar", "mar_rayo"),
    # Before anybody's words stand on the bride and the cake.
    Shot("04-boda", "boda", "boda_00"),
    Shot("05-balsa", "balsa", "balsa_a_medias"),
    Shot("06-guardacostas", "guardacostas", "guardacostas_08"),
    Shot("07-golpe-de-mar", "tromba", "tromba_04"),
    Shot("08-pelota", "pelota", "pelota_bateada"),
)


def command_of(godot: str, take: str, language: str, folder: Path) -> list[str]:
    return [godot, "--path", str(page.ROOT / "game"), "--rendering-driver", "opengl3", "--audio-driver", "Dummy",
            "--fixed-fps", str(page.FPS), "--resolution", f"{SCREEN[0]}x{SCREEN[1]}", "res://tests/manual/vidriera.tscn", "--",
            f"--toma={take}", f"--language={language}", "--hud=1", "--phone", f"--stills={folder}"]


def film(godot: str, take: str, language: str, folder: Path) -> page.Film:
    shutil.rmtree(folder, ignore_errors=True)
    folder.mkdir(parents=True)
    try:
        done = page.run(page.on_screen(command_of(godot, take, language, folder), SCREEN), page.TAKE_LIMIT_S)
        (folder / "log.txt").write_text(done.stdout + done.stderr, encoding="utf-8")
        return page.read_log(done.stdout + done.stderr)
    except page.PageError as why:
        raise page.PageError(f"take {take} in {language}: {why}") from why


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--out", type=Path, default=page.ROOT / "build/page")
    parser.add_argument("--languages", nargs="+", choices=page.LANGUAGES, default=list(page.LANGUAGES))
    parser.add_argument("--only", choices=[shot.name for shot in SHOTS], action="append")
    parser.add_argument("--jobs", type=int, default=min(4, os.cpu_count() or 1))
    asked = parser.parse_args()
    out = asked.out.resolve()
    wanted = [(shot, language) for language in asked.languages for shot in SHOTS if not asked.only or shot.name in asked.only]

    def one(work: tuple[Shot, str]) -> Path:
        shot, language = work
        folder = out / "takes" / f"{shot.take}-{language}-phone"
        film(asked.godot, shot.take, language, folder)
        taken = folder / f"{shot.still}.png"
        if not taken.is_file():
            raise page.PageError(f"picture {shot.name}: take {shot.take} has no still {shot.still}")
        kept = out / "phone" / language / f"{shot.name}.png"
        kept.parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(taken, kept)
        print(f"  {kept}", flush=True)
        return kept

    try:
        with ThreadPoolExecutor(asked.jobs) as pool:
            list(pool.map(one, wanted))
    except page.PageError as why:
        print(f"phone_shots: {why}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
