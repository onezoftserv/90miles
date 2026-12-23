"""Films the release page's pictures from the running game (OpenSpec change la-vidriera).

    python3 -I tools/page/page.py --godot godot

plays the scenes of game/tests/manual/vidriera_tomas.gd in the real game, frame by frame, and writes to
build/page/:

    trailer-es.mp4, trailer-en.mp4   the trailer, 1920x1080 at 60 frames a second, with the game's sound
    shots/es/*.png, shots/en/*.png   the screenshots, 1920x1080, each game pixel three wide
    clips/balsa-es.mp4, ...          the pieces of the trailer that go with the short posts, title included
    covers/*.png                     the cover in the sizes the stores ask for
    covers/itch-cover.gif            the same one moving, for itch.io, which plays it under the mouse
    moving/*.gif                     short pieces without words, for the text of the page
    90-millas-prensa.zip             all of it that a journalist would use, with PRENSA.txt

What is shown, in which order and with which words is all in cut.json, beside this file: a shot's `at`
and `s` are seconds of its take, `zoom` 2 shows the middle half of the view twice as large, `hud` keeps
the game's own numbers on screen, and `clip` puts it in the clip of that name too, or of each name in
a list. Nothing is drawn by
hand, so after the art changes the same command makes everything again.

    --only trailer|shots|covers      one of the three (the clips and the moving pictures come with
                                     the trailer), or press: the zip alone, of what is already there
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
import zipfile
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
# The covers that say something outside a store: the rest are the same picture in other sizes.
PRESS_ZIP = "90-millas-prensa.zip"
PRESS_COVERS = ("steam-logo", "itch-cover", "trailer-card", "steam-hero")
# A moving picture: the part of the view it shows, two pixels to each of the game's (itch.io's column of
# text is 560 wide), one frame in four, and itch.io's limit.
MOVING = (280, 158)
MOVING_STEP = 4
GIF_LIMIT = 3_000_000
TAKE_LIMIT_S = 900
LOUDNESS = -14.0
# ffmpeg's usual way of packing AAC put a click over the thunder that is not in the sound it was given
# (5 dB above the loudest it may be): the plain one doesn't, and with a few more bits it stays closer too.
SOUND = ("-c:a", "aac", "-aac_coder", "fast", "-b:a", "320k")
PEAK_LIMIT_DB = -0.1
MARK = re.compile(r"^VIDRIERA (\w+) ?(.*)$", re.M)
PEAK = re.compile(r"Overall\s*\n.*Peak level dB: (-?[\d.]+)")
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
            wanted |= {Take(shot["take"], languages[0], False) for shot in cut["moving"]}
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
        if shot.get("size", 48) not in (32, 48):
            found.append(f"{where}: its letters are 32 or 48, the title font's sharp sizes")
    if "clip" in cut["trailer"][-1]:
        found.append("the trailer's last shot closes every clip, so it belongs to none")
    for kind, group in (("screenshot", "shots"), ("moving picture", "moving")):
        found += [f"{kind} {shot['name']}: there is no take {shot['take']}" for shot in cut[group] if shot["take"] not in known]
    for where, shot in [(f"trailer shot {i + 1} ({shot['take']})", shot) for i, shot in enumerate(cut["trailer"])] + [(f"screenshot {shot['name']}", shot) for shot in cut["shots"]]:
        if shot.get("zoom", 1) not in (1, 2):
            found.append(f"{where}: zoom is 1 or 2, so every game pixel stays whole")
    for group in ("shots", "covers", "moving"):
        names = [each["name"] for each in cut[group]]
        found += [f"{group}: two are called {name}" for name in sorted(set(names)) if names.count(name) > 1]
    if not (ROOT / "game" / cut["music"]).is_file():
        found.append(f"the trailer's music, {cut['music']}, is not in the game")
    return found


def clips_of(cut: dict) -> dict[str, list[int]]:
    """Each clip's shots, by their place in the trailer: `"clip"` names the one a shot goes in, or a list of them.
    The title closes them all: a clip travels without its page."""
    found: dict[str, list[int]] = {}
    for i, shot in enumerate(cut["trailer"]):
        names = shot.get("clip", [])
        for name in [names] if isinstance(names, str) else names:
            found.setdefault(name, []).append(i)
    return {name: shots + [len(cut["trailer"]) - 1] for name, shots in found.items()}


def drop_old_shots(folder: Path, kept: set[str]) -> None:
    """A screenshot that changed its name or its number leaves the old file behind, and a person who uploads
    the folder would not know which of the two is good."""
    for path in folder.glob("[0-9][0-9]-*.png"):
        if path.name not in kept:
            path.unlink()


def press_files(cut: dict) -> dict[str, str]:
    """What the press gets: its place under build/page, by its place in the zip."""
    files = {}
    for language in LANGUAGES:
        files[f"avances/trailer-{language}.mp4"] = f"trailer-{language}.mp4"
        files |= {f"avances/{name}-{language}.mp4": f"clips/{name}-{language}.mp4" for name in clips_of(cut)}
        files |= {f"fotos/{language}/{shot['name']}.png": f"shots/{language}/{shot['name']}.png" for shot in cut["shots"]}
    return files | {f"portadas/{name}.png": f"covers/{name}.png" for name in PRESS_COVERS}


def crop_of(shot: dict) -> tuple[int, int, int, int]:
    """The part of the 640x360 view a shot shows, as width, height, left, top."""
    zoom = shot.get("zoom", 1)
    width, height = shot.get("window", (VIEW[0] // zoom, VIEW[1] // zoom))
    x, y = shot.get("center", (VIEW[0] // 2, VIEW[1] // 2))
    return width, height, min(max(x - width // 2, 0), VIEW[0] - width), min(max(y - height // 2, 0), VIEW[1] - height)


def fades_of(shots: list[dict], index: int) -> tuple[bool, bool]:
    """Whether a shot's sound comes in and goes out: not where the same take goes on in the shot beside it."""
    def goes_on(before: int) -> bool:
        if not 0 <= before < len(shots) - 1:
            return False
        first, then = shots[before], shots[before + 1]
        return (first["take"], first.get("hud", False)) == (then["take"], then.get("hud", False)) and round((first["at"] + first["s"]) * FPS) == round(then["at"] * FPS)
    return not goes_on(index - 1), not goes_on(index)


def shot_command(shot: dict, film: Film, folder: Path, caption: Path | None, out: Path, fades: tuple[bool, bool] = (True, True)) -> list[str]:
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
    comes_in = "afade=t=in:d=0.04," if fades[0] else ""
    goes_out = f"afade=t=out:st={count / FPS - 0.06:.4f}:d=0.06," if fades[1] else ""
    graph += f";[1:a]volume={shot.get('game', 0.8)},{comes_in}{goes_out}apad[a]"
    return command + ["-filter_complex", graph, "-map", "[v]", "-map", "[a]", "-frames:v", str(count), "-t", f"{count / FPS:.4f}",
                      "-c:v", "libx264", "-preset", "veryfast", "-crf", "12", "-pix_fmt", "yuv420p", "-r", str(FPS),
                      "-c:a", "pcm_s16le", "-ar", "48000", "-ac", "2", str(out)]


def gif_command(frames: Path, first: int, count: int, fps: float, step: int, picture: str, out: Path) -> list[str]:
    """ffmpeg's command for a picture that moves and goes round: few colours, and no dots between them."""
    graph = (f"[0:v]trim=end_frame={count},{picture}framestep={step},split[a][b];[a]palettegen=reserve_transparent=0[p];"
             "[b][p]paletteuse=dither=none:diff_mode=rectangle")
    return ["ffmpeg", "-y", "-v", "error", "-framerate", str(fps), "-start_number", str(first), "-i", str(frames),
            "-filter_complex", graph, "-loop", "0", str(out)]


def run(command: list[str], limit_s: float = 600) -> subprocess.CompletedProcess:
    try:
        done = subprocess.run(command, capture_output=True, text=True, errors="replace", timeout=limit_s)
    except subprocess.TimeoutExpired as late:
        raise PageError(f"{command[0]} was still running after {limit_s:.0f} s") from late
    if done.returncode != 0:
        raise PageError(f"{command[0]} ended with {done.returncode}: {(done.stderr or done.stdout).strip()[-900:]}")
    return done


def peak_of(measured: str, film: str = "the film") -> float:
    """The loudest a finished film gets, in dB: above zero it clicks, whatever was filmed."""
    found = PEAK.search(measured)
    if found is None:
        raise PageError(f"nobody could measure how loud {film} gets: {measured.strip()[-300:]}")
    if float(found[1]) > PEAK_LIMIT_DB:
        raise PageError(f"the sound of {film} goes up to {float(found[1]):.1f} dB: it clicks")
    return float(found[1])


def on_screen(command: list[str], size: tuple[int, int] = (1280, 720)) -> list[str]:
    if sys.platform != "linux" or os.environ.get("DISPLAY"):
        return command
    if shutil.which("xvfb-run") is None:
        raise PageError("there is no screen, and no xvfb-run to stand in for one")
    return ["xvfb-run", "-a", "-s", f"-screen 0 {size[0]}x{size[1]}x24", *command]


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
            for cover in covers:
                if "frames" in cover:
                    folder = self.reel / "covers" / cover["name"]
                    shutil.rmtree(folder, ignore_errors=True)
                    folder.mkdir(parents=True)
                    cover["frames_file"] = str(folder / "f%08d.png")
        if not words and not covers:
            return
        self.reel.mkdir(parents=True, exist_ok=True)
        papers = self.reel / "papers.json"
        papers.write_text(json.dumps({"captions": words, "covers": covers}), encoding="utf-8")
        done = run(on_screen([self.godot, "--path", str(ROOT / "game"), "--rendering-driver", "opengl3", "--audio-driver", "Dummy",
                              "--fixed-fps", str(FPS), "res://tests/manual/vidriera_papel.tscn", "--", f"--papers={papers}"]))
        said = done.stdout + done.stderr
        wrong = ERROR_LINE.search(said) or re.search(r"^VIDRIERA (failed.*)$", said, re.M)
        if wrong or "VIDRIERA painted" not in said:
            raise PageError(f"captions and covers: {wrong.group(1) if wrong else 'nothing painted'}")
        for cover in covers:
            if "frames" in cover:
                self.gif(gif_command(Path(cover["frames_file"]), 0, cover["frames"], cover["fps"], 1, "", Path(cover["file"]).with_suffix(".gif")))

    def gif(self, command: list[str]) -> Path:
        run(command)
        made = Path(command[-1])
        if made.stat().st_size > GIF_LIMIT:
            raise PageError(f"{made.name} has {made.stat().st_size / 1e6:.1f} MB, and itch.io takes {GIF_LIMIT / 1e6:.0f}: make it shorter")
        return made

    def moving(self, cut: dict, language: str) -> list[Path]:
        """The short pieces for the text of the page. They have no words, so one language makes them for both."""
        (self.out / "moving").mkdir(exist_ok=True)
        made = []
        for shot in cut["moving"]:
            take = Take(shot["take"], language, False)
            film = self.films[take]
            first, count = film.rolls + round(shot["at"] * FPS), round(shot["s"] * FPS)
            if first + count > film.cuts:
                raise PageError(f"{shot['name']}: asks for {shot['at'] + shot['s']:.1f} s and the take has {(film.cuts - film.rolls) / FPS:.1f}")
            width, height, left, top = crop_of({"window": MOVING, **shot})
            picture = f"crop={width}:{height}:{left}:{top},scale={width * 2}:{height * 2}:flags=neighbor,"
            made.append(self.gif(gif_command(self.reel / take.folder / "f%08d.png", first, count, FPS, MOVING_STEP, picture, self.out / "moving" / f"{shot['name']}.gif")))
        return made

    def caption(self, index: int, language: str) -> Path:
        return self.reel / "words" / f"{index:02d}-{language}.png"

    def trailer(self, cut: dict, language: str) -> list[Path]:
        """The trailer, and the clips made of its shots."""
        parts = self.reel / f"parts-{language}"
        shutil.rmtree(parts, ignore_errors=True)
        parts.mkdir(parents=True)
        commands = []
        for i, shot in enumerate(cut["trailer"]):
            take = Take(shot["take"], language, shot.get("hud", False))
            words = self.caption(i, language) if language in shot else None
            commands.append(shot_command(shot, self.films[take], self.reel / take.folder, words, parts / f"{i:02d}.mkv", fades_of(cut["trailer"], i)))
        with ThreadPoolExecutor(max(1, self.jobs // 2)) as pool:
            list(pool.map(run, commands))
        made = [self._joined(cut, parts, list(range(len(commands))), self.out / f"trailer-{language}.mp4")]
        (self.out / "clips").mkdir(exist_ok=True)
        return made + [self._joined(cut, parts, shots, self.out / "clips" / f"{name}-{language}.mp4") for name, shots in clips_of(cut).items()]

    def _joined(self, cut: dict, parts: Path, shots: list[int], out: Path) -> Path:
        """These shots one after another, with the music under them."""
        listed = parts / f"{out.stem}.txt"
        listed.write_text("".join(f"file '{i:02d}.mkv'\n" for i in shots), encoding="utf-8")
        length = sum(round(cut["trailer"][i]["s"] * FPS) for i in shots) / FPS
        graph = (f"[0:v]fade=t=out:st={length - 0.8:.3f}:d=0.8[v];[1:a]aresample=48000,volume={cut['music_level']}[m];"
                 f"[0:a][m]amix=inputs=2:duration=first:normalize=0,loudnorm=I={LOUDNESS}:TP=-2:LRA=11,aresample=48000,"
                 f"afade=t=out:st={length - 1.6:.3f}:d=1.6[a]")
        run(["ffmpeg", "-y", "-v", "error", "-f", "concat", "-safe", "0", "-i", str(listed), "-stream_loop", "-1",
             "-i", str(ROOT / "game" / cut["music"]), "-filter_complex", graph, "-map", "[v]", "-map", "[a]", "-t", f"{length:.3f}",
             "-c:v", "libx264", "-preset", "medium", "-crf", "19", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
             *SOUND, str(out)], 1800)
        peak_of(run(["ffmpeg", "-hide_banner", "-nostats", "-i", str(out), "-vn", "-af",
                     "astats=measure_perchannel=none:measure_overall=Peak_level", "-f", "null", "-"]).stderr, out.name)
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
                width, height, left, top = crop_of(shot)
                large = picture.convert("RGB").crop((left, top, left + width, top + height)).resize((VIEW[0] * SCALE, VIEW[1] * SCALE), Image.Resampling.NEAREST)
            made.append(folder / f"{shot['name']}.png")
            large.save(made[-1], optimize=True)
        drop_old_shots(folder, {path.name for path in made})
        return made

    def press(self, cut: dict) -> Path:
        files = press_files(cut)
        missing = [place for place in files.values() if not (self.out / place).is_file()]
        if missing:
            raise PageError(f"the press zip waits for {', '.join(missing)}")
        credits = self.reel / "CREDITOS.txt"
        self.reel.mkdir(parents=True, exist_ok=True)
        run([self.godot, "--headless", "--path", str(ROOT / "game"), "-s", str(ROOT / "tools/build/credits_text.gd"), "--", str(credits)])
        made = self.out / PRESS_ZIP
        with zipfile.ZipFile(made, "w", zipfile.ZIP_STORED) as zipped:
            for name, path in {"LEEME.txt": CUT.with_name("PRENSA.txt"), "CREDITOS.txt": credits}.items():
                text = path.read_text(encoding="utf-8").replace("\r\n", "\n").replace("\n", "\r\n")
                zipped.writestr(f"90 Millas prensa/{name}", text.encode("utf-8-sig"))
            for name, place in files.items():
                zipped.write(self.out / place, f"90 Millas prensa/{name}")
        return made


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--out", type=Path, default=ROOT / "build/page")
    parser.add_argument("--only", choices=("trailer", "shots", "covers", "press"), action="append")
    parser.add_argument("--languages", nargs="+", choices=LANGUAGES, default=list(LANGUAGES))
    parser.add_argument("--jobs", type=int, default=min(4, os.cpu_count() or 1))
    parser.add_argument("--keep", action="store_true")
    asked = parser.parse_args()
    # One language alone makes no zip: it carries both.
    what = set(asked.only or ("trailer", "shots", "covers", *["press"] * (set(asked.languages) == set(LANGUAGES))))
    cut = json.loads(CUT.read_text(encoding="utf-8"))
    try:
        wrong = problems(cut, TAKES.read_text(encoding="utf-8"))
        if wrong:
            raise PageError("cut.json:\n  " + "\n  ".join(wrong))
        page = Page(asked.godot, asked.out.resolve(), asked.jobs, asked.keep)
        page.paint(cut, asked.languages, what)
        page.film(takes_of(cut, asked.languages, what))
        if "trailer" in what:
            print("\n".join(f"  {made}" for made in page.moving(cut, asked.languages[0])), flush=True)
        for language in asked.languages:
            if "trailer" in what:
                print("\n".join(f"  {made}" for made in page.trailer(cut, language)), flush=True)
            if "shots" in what:
                print(f"  {len(page.shots(cut, language))} screenshots in {page.out / 'shots' / language}", flush=True)
        if "covers" in what:
            print(f"  {len(cut['covers'])} covers in {page.out / 'covers'}", flush=True)
        if "press" in what:
            zipped = page.press(cut)
            print(f"  {zipped} ({zipped.stat().st_size / 1e6:.0f} MB)", flush=True)
        elif (page.out / PRESS_ZIP).is_file():
            print(f"  {page.out / PRESS_ZIP} still has the ones from before: --only press makes it again", flush=True)
    except PageError as why:
        print(f"page: {why}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
