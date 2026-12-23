"""Pictures through a job's log (OpenSpec change con-los-dedos).

    python3 -I tools/build/log_pictures.py write build/check-android     (in the workflow, needs pillow)
    gh api repos/<owner>/<repo>/actions/jobs/<id>/logs > job.log
    python3 -I tools/build/log_pictures.py read job.log pictures         (standard library only)

The Android workflow keeps its pictures and its film as an artifact, which a cloud session cannot fetch: the store they
are downloaded from is closed to it. The log is not, so each picture also goes there, small, as text, and a short film as it is.
"""
import base64
import io
import re
import sys
from pathlib import Path

MARK = "PICTURE"
WIDTH = 1000
LINE = 4000
FILM_MOST = 4_000_000


def lines_of(name: str, held: bytes) -> list[str]:
    text = base64.b64encode(held).decode()
    return [f"{MARK} {name} {text[at:at + LINE]}" for at in range(0, len(text), LINE)]


def pictures_in(log: str) -> dict[str, bytes]:
    found: dict[str, str] = {}
    for name, text in re.findall(rf"{MARK} ([\w.-]+) ([A-Za-z0-9+/=]+)\s*$", log, re.M):
        found[name] = found.get(name, "") + text
    return {name: base64.b64decode(text) for name, text in found.items()}


def write(folder: Path) -> None:
    from PIL import Image
    for path in sorted(folder.glob("*.png")):
        image = Image.open(path).convert("RGB")
        held = io.BytesIO()
        image.resize((WIDTH, round(image.height * WIDTH / image.width))).save(held, "JPEG", quality=65)
        print("\n".join(lines_of(f"{path.stem}.jpg", held.getvalue())))
    for path in sorted(folder.glob("*.mp4")):
        if path.stat().st_size <= FILM_MOST:
            print("\n".join(lines_of(path.name, path.read_bytes())))


def main(argv: list[str]) -> int:
    if len(argv) == 2 and argv[0] == "write":
        write(Path(argv[1]))
        return 0
    if len(argv) == 3 and argv[0] == "read":
        out = Path(argv[2])
        out.mkdir(parents=True, exist_ok=True)
        for name, held in pictures_in(Path(argv[1]).read_text(encoding="utf-8", errors="replace")).items():
            (out / Path(name).name).write_bytes(held)
            print(out / Path(name).name)
        return 0
    print(__doc__, file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
