"""Films the release page's pictures from the running game (OpenSpec change la-vidriera).

    python3 -I tools/page/page.py --godot godot

plays the scenes of game/tests/manual/vidriera_tomas.gd in the real game, frame by frame, and writes to
build/page/:

    trailer-es.mp4, trailer-en.mp4   the trailer, 1920x1080 at 60 frames a second, with the game's sound
    shots/es/*.png, shots/en/*.png   the screenshots, 1920x1080, each game pixel three wide
    covers/*.png                     the cover in the sizes the stores ask for

What is shown, in which order and with which words is all in cut.json, beside this file: a shot's `at`
and `s` are seconds of its take, `zoom` 2 shows the middle half of the view twice as large, `hud` keeps
the game's own numbers on screen. Nothing is drawn by hand, so after the art changes the same command
makes everything again.

    --only trailer|shots|covers      one of the three
    --languages es                   one language
    --keep                           use the takes already filmed (after a change of cut.json alone)

Needs Godot, ffmpeg with x264, Pillow, and a screen or xvfb-run. Import the project first (CLAUDE.md
"Testing"). About ten minutes on four cores.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CUT = Path(__file__).resolve().with_name("cut.json")
TAKES = ROOT / "game/tests/manual/vidriera_tomas.gd"
FPS = 60
VIEW = (640, 360)
SCALE = 3
LANGUAGES = ("es", "en")
TAKE_LIMIT_S = 900
LOUDNESS = -14.0
MARK = re.compile(r"^VIDRIERA (\w+) ?(.*)$", re.M)
ERROR_LINE = re.compile(r"^(?:\x1b\[[0-9;]*m)*(SCRIPT ERROR:.*|USER ERROR:.*)$", re.M)


class PageError(Exception):
    pass


@dataclass(frozen=True, order=True)
class Take:
    """One filming of a scene: the same scene with and without the HUD is filmed twice."""
    name: str
    language: str
    hud: bool

    @property
    def folder(self) -> str:
        return f"{self.name}-{self.language}" + ("-hud" if self.hud else "")


@dataclass
class Film:
    """What a take's log says: its first and last frame, and the frames worth a picture."""
    rolls: int
    cuts: int
    stills: dict[str, int] = field(default_factory=dict)


def read_log(text: str) -> Film:
    failed = ERROR_LINE.search(text)
    if failed:
        raise PageError(failed.group(1).strip())
    marks = MARK.findall(text)
    for word, rest in marks:
        if word == "failed":
            raise PageError(rest)
    found = {word: rest for word, rest in marks if word in ("rolls", "cuts")}
    if len(found) != 2:
        raise PageError("the take did not reach its end")
    stills = {name: int(frame) for word, rest in marks if word == "still" for name, frame in [rest.rsplit(" ", 1)]}
    return Film(int(found["rolls"]), int(found["cuts"]), stills)


def takes_of(cut: dict, languages: list[str], what: set[str]) -> list[Take]:
    wanted = set()
    for language in languages:
        if "trailer" in what:
            wanted |= {Take(shot["take"], language, shot.get("hud", False)) for shot in cut["trailer"]}
        if "shots" in what:
            wanted |= {Take(shot["take"], language, shot.get("hud", False)) for shot in cut["shots"]}
    return sorted(wanted)


def problems(cut: dict, takes_text: str) -> list[str]:
    """What is wrong with cut.json, before ten minutes of filming find out."""
    known = set(re.findall(r"^func _toma_(\w+)\(", takes_text, re.M))
    found = []
    for i, shot in enumerate(cut["trailer"]):
        where = f"trailer shot {i + 1} ({shot['take']})"
        if shot["take"] not in known:
            found.append(f"{where}: there is no such take")
        if ("es" in shot) != ("en" in shot):
            found.append(f"{where}: its words are in one language only")
        if shot["s"] <= 0 or shot["at"] < 0:
            found.append(f"{where}: at {shot['at']} for {shot['s']} s")
        if shot.get("zoom", 1) not in (1, 2):
            found.append(f"{where}: zoom is 1 or 2, so every game pixel stays whole")
        if shot.get("size", 48) not in (32, 48):
            found.append(f"{where}: its letters are 32 or 48, the title font's sharp sizes")
    for shot in cut["shots"]:
        if shot["take"] not in known:
            found.append(f"screenshot {shot['name']}: there is no take {shot['take']}")
    for group in ("shots", "covers"):
        names = [each["name"] for each in cut[group]]
        found += [f"{group}: two are called {name}" for name in sorted(set(names)) if names.count(name) > 1]
    if not (ROOT / "game" / cut["music"]).is_file():
        found.append(f"the trailer's music, {cut['music']}, is not in the game")
    return found


def crop_of(shot: dict) -> tuple[int, int, int, int]:
    """The part of the 640x360 view a shot shows, as width, height, left, top."""
    zoom = shot.get("zoom", 1)
    width, height = VIEW[0] // zoom, VIEW[1] // zoom
    x, y = shot.get("center", (VIEW[0] // 2, VIEW[1] // 2))
    return width, height, min(max(x - width // 2, 0), VIEW[0] - width), min(max(y - height // 2, 0), VIEW[1] - height)


def shot_command(shot: dict, film: Film, folder: Path, caption: Path | None, out: Path) -> list[str]:
    """ffmpeg's command for one shot of the trailer: its frames, cut and enlarged, its words and its sound."""
    first = film.rolls + round(shot["at"] * FPS)
    count = round(shot["s"] * FPS)
    if first + count > film.cuts:
        raise PageError(f"{shot['take']}: asks for {shot['at'] + shot['s']:.1f} s and the take has {(film.cuts - film.rolls) / FPS:.1f}")
    width, height, left, top = crop_of(shot)
    size = f"{VIEW[0] * SCALE}:{VIEW[1] * SCALE}"
    command = ["ffmpeg", "-y", "-v", "error", "-framerate", str(FPS), "-start_number", str(first), "-i", str(folder / "f%08d.png"),
               "-ss", f"{first / FPS:.4f}", "-t", f"{count / FPS:.4f}", "-i", str(folder / "f.wav")]
    picture = f"[0:v]crop={width}:{height}:{left}:{top},scale={size}:flags=neighbor"
    if caption is None:
        graph = f"{picture}[v]"
    else:
        command += ["-loop", "1", "-framerate", str(FPS), "-i", str(caption)]
        graph = f"{picture}[p];[2:v]scale={size}:flags=neighbor[c];[p][c]overlay=0:0[v]"
    graph += f";[1:a]volume={shot.get('game', 0.8)},afade=t=in:d=0.04,afade=t=out:st={count / FPS - 0.06:.4f}:d=0.06,apad[a]"
    return command + ["-filter_complex", graph, "-map", "[v]", "-map", "[a]", "-frames:v", str(count), "-t", f"{count / FPS:.4f}",
                      "-c:v", "libx264", "-preset", "veryfast", "-crf", "12", "-pix_fmt", "yuv420p", "-r", str(FPS),
                      "-c:a", "pcm_s16le", "-ar", "48000", "-ac", "2", str(out)]


def run(command: list[str], limit_s: float = 600) -> subprocess.CompletedProcess:
    try:
        done = subprocess.run(command, capture_output=True, text=True, errors="replace", timeout=limit_s)
    except subprocess.TimeoutExpired as late:
        raise PageError(f"{command[0]} was still running after {limit_s:.0f} s") from late
    if done.returncode != 0:
        raise PageError(f"{command[0]} ended with {done.returncode}: {(done.stderr or done.stdout).strip()[-900:]}")
    return done


def on_screen(command: list[str]) -> list[str]:
    if sys.platform != "linux" or os.environ.get("DISPLAY"):
        return command
    if shutil.which("xvfb-run") is None:
        raise PageError("there is no screen, and no xvfb-run to stand in for one")
    return ["xvfb-run", "-a", "-s", "-screen 0 1280x720x24", *command]


class Page:
    def __init__(self, godot: str, out: Path, jobs: int, keep: bool) -> None:
        self.godot, self.out, self.jobs, self.keep = godot, out, jobs, keep
        self.reel = out / "takes"
        self.films: dict[Take, Film] = {}

    def film(self, takes: list[Take]) -> None:
        with ThreadPoolExecutor(self.jobs) as pool:
            for take, film in zip(takes, pool.map(self._film, takes)):
                self.films[take] = film

    def _film(self, take: Take) -> Film:
        folder = self.reel / take.folder
        log = folder / "log.txt"
        if self.keep and log.exists():
            return read_log(log.read_text(encoding="utf-8"))
        shutil.rmtree(folder, ignore_errors=True)
        folder.mkdir(parents=True)
        command = [self.godot, "--path", str(ROOT / "game"), "--rendering-driver", "opengl3", "--fixed-fps", str(FPS),
                   "--write-movie", str(folder / "f.png"), "res://tests/manual/vidriera.tscn", "--",
                   f"--toma={take.name}", f"--language={take.language}", f"--hud={int(take.hud)}"]
        try:
            done = run(on_screen(command), TAKE_LIMIT_S)
            film = read_log(done.stdout + done.stderr)
        except PageError as why:
            raise PageError(f"take {take.folder}: {why}") from why
        log.write_text(done.stdout + done.stderr, encoding="utf-8")
        # The frames nobody will look at: what the take needed to set itself up, but for a still in it.
        for frame in set(range(film.rolls)) - set(film.stills.values()):
            (folder / f"f{frame:08d}.png").unlink(missing_ok=True)
        print(f"  filmed {take.folder}: {(film.cuts - film.rolls) / FPS:.1f} s", flush=True)
        return film

    def paint(self, cut: dict, languages: list[str], what: set[str]) -> None:
        """The captions and the covers, in one run of the game."""
        words, covers = [], []
        if "trailer" in what:
            (self.reel / "words").mkdir(parents=True, exist_ok=True)
            words = [{"file": str(self.caption(i, language)), "text": shot[language], "place": shot.get("place", "low"),
                      "size": shot.get("size", 48)}
                     for language in languages for i, shot in enumerate(cut["trailer"]) if language in shot]
        if "covers" in what:
            (self.out / "covers").mkdir(parents=True, exist_ok=True)
            covers = [{**cover, "file": str(self.out / "covers" / f"{cover['name']}.png")} for cover in cut["covers"]]
        if not words and not covers:
            return
        self.reel.mkdir(parents=True, exist_ok=True)
        papers = self.reel / "papers.json"
        papers.write_text(json.dumps({"captions": words, "covers": covers}), encoding="utf-8")
        done = run(on_screen([self.godot, "--path", str(ROOT / "game"), "--rendering-driver", "opengl3", "--audio-driver", "Dummy",
                              "res://tests/manual/vidriera_papel.tscn", "--", f"--papers={papers}"]))
        said = done.stdout + done.stderr
        wrong = ERROR_LINE.search(said) or re.search(r"^VIDRIERA (failed.*)$", said, re.M)
        if wrong or "VIDRIERA painted" not in said:
            raise PageError(f"captions and covers: {wrong.group(1) if wrong else 'nothing painted'}")

    def caption(self, index: int, language: str) -> Path:
        return self.reel / "words" / f"{index:02d}-{language}.png"

    def trailer(self, cut: dict, language: str) -> Path:
        parts = self.reel / f"parts-{language}"
        shutil.rmtree(parts, ignore_errors=True)
        parts.mkdir(parents=True)
        commands = []
        for i, shot in enumerate(cut["trailer"]):
            take = Take(shot["take"], language, shot.get("hud", False))
            words = self.caption(i, language) if language in shot else None
            commands.append(shot_command(shot, self.films[take], self.reel / take.folder, words, parts / f"{i:02d}.mkv"))
        with ThreadPoolExecutor(max(1, self.jobs // 2)) as pool:
            list(pool.map(run, commands))
        listed = parts / "list.txt"
        listed.write_text("".join(f"file '{i:02d}.mkv'\n" for i in range(len(commands))), encoding="utf-8")
        length = sum(round(shot["s"] * FPS) for shot in cut["trailer"]) / FPS
        out = self.out / f"trailer-{language}.mp4"
        graph = (f"[0:v]fade=t=out:st={length - 0.8:.3f}:d=0.8[v];[1:a]aresample=48000,volume={cut['music_level']}[m];"
                 f"[0:a][m]amix=inputs=2:duration=first:normalize=0,loudnorm=I={LOUDNESS}:TP=-2:LRA=11,aresample=48000,"
                 f"afade=t=out:st={length - 1.6:.3f}:d=1.6[a]")
        run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", str(listed), "-stream_loop", "-1",
             "-i", str(ROOT / "game" / cut["music"]), "-filter_complex", graph, "-map", "[v]", "-map", "[a]", "-t", f"{length:.3f}",
             "-c:v", "libx264", "-preset", "medium", "-crf", "19", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
             "-c:a", "aac", "-b:a", "256k", str(out)], 1800)
        return out

    def shots(self, cut: dict, language: str) -> list[Path]:
        from PIL import Image  # only the screenshots need it
        folder = self.out / "shots" / language
        folder.mkdir(parents=True, exist_ok=True)
        made = []
        for shot in cut["shots"]:
            take = Take(shot["take"], language, shot.get("hud", False))
            frame = self.films[take].stills.get(shot["still"])
            if frame is None:
                raise PageError(f"screenshot {shot['name']}: {take.name} has no still {shot['still']}")
            with Image.open(self.reel / take.folder / f"f{frame:08d}.png") as picture:
                large = picture.convert("RGB").resize((VIEW[0] * SCALE, VIEW[1] * SCALE), Image.Resampling.NEAREST)
            made.append(folder / f"{shot['name']}.png")
            large.save(made[-1], optimize=True)
        return made


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--out", type=Path, default=ROOT / "build/page")
    parser.add_argument("--only", choices=("trailer", "shots", "covers"), action="append")
    parser.add_argument("--languages", nargs="+", choices=LANGUAGES, default=list(LANGUAGES))
    parser.add_argument("--jobs", type=int, default=min(4, os.cpu_count() or 1))
    parser.add_argument("--keep", action="store_true")
    asked = parser.parse_args()
    what = set(asked.only or ("trailer", "shots", "covers"))
    cut = json.loads(CUT.read_text(encoding="utf-8"))
    try:
        wrong = problems(cut, TAKES.read_text(encoding="utf-8"))
        if wrong:
            raise PageError("cut.json:\n  " + "\n  ".join(wrong))
        page = Page(asked.godot, asked.out.resolve(), asked.jobs, asked.keep)
        page.paint(cut, asked.languages, what)
        page.film(takes_of(cut, asked.languages, what))
        for language in asked.languages:
            if "trailer" in what:
                print(f"  {page.trailer(cut, language)}", flush=True)
            if "shots" in what:
                print(f"  {len(page.shots(cut, language))} screenshots in {page.out / 'shots' / language}", flush=True)
        if "covers" in what:
            print(f"  {len(cut['covers'])} covers in {page.out / 'covers'}", flush=True)
    except PageError as why:
        print(f"page: {why}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
