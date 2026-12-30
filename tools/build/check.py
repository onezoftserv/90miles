"""Plays the copy of the game build.py made, from its zip (OpenSpec change el-paquete).

    python3 -I tools/build/check.py build/90-millas-0.1.863-windows.zip

An export breaks in ways the editor never shows, so nothing here runs from the source: the program out
of the zip is started as a player would start it, in a folder and with saves of its own.

- it opens and closes with no error;
- it deals what the source said it would: its card (serie_card.gd) is the one build.py left beside the zip, or the
  one --card names (la-serie);
- a solo run is started and walked with the keyboard, and the settings changed there (player.gd);
- another launch finds the name and the settings as they were left;
- a solo run is cut by killing the program, over and over, and goes on each time with nothing given
  back; then it is left for later and given up from its menu;
- after a kill the title says so, and the text a player would send ("Contar un fallo") tells the run that
  was cut, with nobody's name in it;
- a whole solo run is played by the run bot;
- two programs play a co-op run together, one hosting and one joining (coop_full_run.gd).

--window plays the first of them in a window and saves a picture of it in --logs. --quick leaves out
the two long runs. --with an older release's zip, given again for each one, is what a fix passes before
anybody gets it (build.py --meets, nos-entendemos and el-remiendo): the older copy plays four whole runs, is
closed in the middle of another, and the new one opened on the same computer finds its profile whole and goes on with that
run; then the two play a whole co-op run, every island to the shore, each hosting once (about half an hour).
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import serie  # noqa: E402

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
ERROR_LINE = re.compile(r"^(ERROR|SCRIPT ERROR|USER ERROR):.*", re.M)
COLOUR = re.compile(r"\x1b\[[0-9;]*m")
# The release engine alone prints the first as a run is taken down, once for each node its spawner let
# go of; the run is already over and nothing of it stays. The source prints the second at exit too.
ENGINE_NOISE = ("Signal: 'tree_exiting', callable: ''", "still in use at exit")
# How long after its first save each launch of the run to cut lives, in seconds.
CUTS_S = (0.0, 0.31, 0.77, 1.43, 2.09)
# What a well fed body mends before the next launch reads it; each of the wounds player.gd deals is twice this.
MENDED = 0.1
# The past the older copy plays: a run as a novice, the others as somebody who learnt. Enough of them for one to land.
PAST_RUNS = 4
KEPT = re.compile(r"^BUILD (kept|on) seed=(-?\d+) health=([\d.]+)$", re.M)
PROFILE = re.compile(r"^BUILD profile (\w+) (\S+)$", re.M)
CLASS_NAME = re.compile(r"^class_name (\w+)", re.M)


class CheckError(Exception):
    pass


def unpack(zipped: Path, folder: Path) -> Path:
    """Unzips the copy as a player would and returns its program."""
    with zipfile.ZipFile(zipped) as copy:
        copy.extractall(folder)
        for entry in copy.infolist():
            if entry.external_attr >> 16 & 0o111:
                os.chmod(folder / entry.filename, 0o755)
    programs = [path for path in folder.rglob("*") if path.suffix in (".exe", ".x86_64")]
    if len(programs) != 1:
        raise CheckError(f"{zipped.name} holds {len(programs)} programs")
    return programs[0]


def pack_tests(target: Path, tests: Path = ROOT / "game/tests") -> None:
    """The manual test scenes and their helpers, to mount over the program. The program's list of class
    names has none of theirs, so each script is given the ones it uses by path, its own included."""
    files = [path for path in tests.rglob("*") if path.is_file() and "unit" not in path.relative_to(tests).parts]
    inside = {path: f"tests/{path.relative_to(tests).as_posix()}" for path in files}
    texts = {path: path.read_text(encoding="utf-8") for path in files if path.suffix == ".gd"}
    classes = {found.group(1): path for path, text in texts.items() if (found := CLASS_NAME.search(text))}
    with zipfile.ZipFile(target, "w") as pack:
        for path, name in inside.items():
            if path not in texts:
                pack.write(path, name)
                continue
            used = [f'const {title} = preload("res://{inside[owner]}")' for title, owner in classes.items()
                    if re.search(rf"\b{title}\b", CLASS_NAME.sub("", texts[path]))]
            pack.writestr(name, "\n".join([CLASS_NAME.sub("", texts[path]), *used, ""]))


def errors_in(said: str) -> list[str]:
    return [line.group(0) for line in ERROR_LINE.finditer(said) if not any(noise in line.group(0) for noise in ENGINE_NOISE)]


class Copy:
    """The program in its folder, with saves apart from this machine's own."""

    def __init__(self, program: Path, saves: Path, logs: Path):
        self.program, self.saves, self.logs = program, saves, logs
        saves.mkdir(parents=True, exist_ok=True)
        logs.mkdir(parents=True, exist_ok=True)

    def follow(self, on: bool, script: str = "player.gd") -> None:
        """Puts `script` in charge (project settings read from beside the program), or takes it away."""
        settings = self.program.parent / "override.cfg"
        settings.unlink(missing_ok=True)
        if on:
            player = (HERE / script).as_posix()
            settings.write_text('[autoload]\nPlayer="*%s"\n' % player, encoding="utf-8", newline="\n")

    def start(self, name: str, *options: str, headless: bool = True, before: tuple[str, ...] = ()) -> tuple[str, subprocess.Popen]:
        env = dict(os.environ, APPDATA=str(self.saves), LOCALAPPDATA=str(self.saves), XDG_DATA_HOME=str(self.saves))
        # The machines that run this have no sound card.
        command = [str(self.program), "--audio-driver", "Dummy", *(["--headless"] if headless else []), *before, *(["--", *options] if options else [])]
        with open(self.logs / f"{name}.log", "wb") as log:
            return name, subprocess.Popen(command, cwd=self.program.parent, env=env, stdout=log, stderr=subprocess.STDOUT)

    def finish(self, started: tuple[str, subprocess.Popen], limit_s: float) -> str:
        name, process = started
        try:
            code = process.wait(limit_s)
        except subprocess.TimeoutExpired as late:
            process.kill()
            process.wait()
            raise CheckError(f"{name}: still running after {limit_s:.0f} s\n{self.said(name)[-1500:]}") from late
        said = self.said(name)
        wrong = errors_in(said)
        if code != 0 or wrong:
            failed = [line for line in said.splitlines() if " FAIL" in line]
            raise CheckError(f"{name}: exit {code}\n" + "\n".join((failed + wrong)[:20] or [said[-1500:]]))
        return said

    def said(self, name: str) -> str:
        return COLOUR.sub("", (self.logs / f"{name}.log").read_text(encoding="utf-8", errors="replace"))


def need(said: str, words: str, what: str) -> None:
    if words not in said:
        raise CheckError(f"{what}: never said {words!r}\n{said[-1500:]}")


def cut(copy: Copy, times: tuple[float, ...] = CUTS_S, name_of: str = "cut") -> tuple[str, float]:
    """Kills the program in the middle of a run it saves every frame, and sees the next launch go on with it.
    Returns the run and the health its file ends with."""
    last: tuple[str, float] | None = None
    for number, after_s in enumerate(times, 1):
        name, process = copy.start(f"{name_of}{number}", "--do=cut")
        try:
            end = time.monotonic() + 120
            while "BUILD kept" not in copy.said(name) and process.poll() is None and time.monotonic() < end:
                time.sleep(0.05)
            time.sleep(after_s)
        finally:
            ended = process.poll()
            process.kill()
            process.wait()
        said = copy.said(name)
        if ended is not None or errors_in(said) or "BUILD FAIL" in said:
            raise CheckError(f"{name}: exit {ended}\n{said[-1500:]}")
        last = goes_on(name, said, last)
    return last


def leave(copy: Copy, last: tuple[str, float], name: str = "leave") -> str:
    """The launch after the cut: it says so, goes on with that run, leaves it for later and gives it up."""
    said = copy.finish(copy.start(name, "--do=leave"), 240)
    need(said, "BUILD done leave fails=0", name)
    goes_on(name, said, last)
    need(said, f"BUILD told {last[0]}", name)
    return said


def lost(before: str, after: str) -> list[str]:
    """What the profile `before` tells of and `after` reads otherwise, by name. A newer copy may know more things."""
    old, new = dict(PROFILE.findall(before)), dict(PROFILE.findall(after))
    if not old:
        raise CheckError(f"the older copy never told its profile\n{before[-1500:]}")
    return sorted(name for name, value in old.items() if new.get(name) != value)


def upgraded(new: Copy, old: Copy, saves: Path, mount: str, name: str) -> None:
    """The player's own computer when they change the older copy for the new one: the same folder of saves."""
    before, after = Copy(old.program, saves, old.logs), Copy(new.program, saves, new.logs)
    # A player with a past: the bot plays a few runs and spends what they gave in Recuerdos.
    past_said = before.finish(before.start(f"{name}past", mount, "--scene=res://tests/manual/career.tscn", "--name=past", f"--runs={PAST_RUNS}",
                                           "--policies=novice,attentive", "--spend"), 1800)
    for said in (" won=true ", " buys "):
        # A profile where nothing happened reads the same in any copy.
        need(past_said, said, f"{name}past (give it more PAST_RUNS)")
    past = next(saves.rglob("career_past_perfil.cfg"))
    past.replace(past.with_name("perfil.cfg"))
    need(before.finish(before.start(f"{name}first", "--do=first"), 240), "BUILD done first fails=0", f"{name}first")
    last = cut(before, CUTS_S[-1:], f"{name}cut")
    # Read in a copy of the folder: the notice that the game closed suddenly shows once, and the new copy has to give it.
    apart = Copy(old.program, saves.with_name(f"{saves.name} read"), old.logs)
    shutil.copytree(saves, apart.saves, dirs_exist_ok=True)
    told = apart.finish(apart.start(f"{name}reads", "--do=second"), 120)
    need(told, f"BUILD profile runs {PAST_RUNS}\n", f"{name}reads")
    wrong = lost(told, leave(after, last, f"{name}goes-on"))
    if wrong:
        raise CheckError(f"{name}goes-on: the new copy reads other values in the profile's {', '.join(wrong)}")


def goes_on(name: str, said: str, last: tuple[str, float] | None) -> tuple[str, float]:
    """The run and the health `said` ends with, after seeing that it began with no more than `last`."""
    lines = KEPT.findall(said)
    if not lines or (last is not None and lines[0][0] != "on"):
        raise CheckError(f"{name}: the run was not gone on with\n{said[-1500:]}")
    if last is not None and (lines[0][1] != last[0] or float(lines[0][2]) > last[1] + MENDED):
        raise CheckError(f"{name}: went on with run {lines[0][1]} at {lines[0][2]} health, the file had run {last[0]} at {last[1]}")
    return lines[-1][1], float(lines[-1][2])


def card_beside(zipped: Path) -> Path:
    """Where build.py leaves the card of the source the zip was made of."""
    return zipped.with_name(re.sub(r"-[a-z]+\.zip$", "-serie.txt", zipped.name))


def same_deal(copy: Copy, source: Path) -> None:
    """The program out of the zip deals what the source said it would (build-verification "Every machine deals the same")."""
    if not source.is_file():
        raise CheckError(f"no card from the source at {source}")
    copy.follow(True, "serie_card.gd")
    try:
        said = copy.finish(copy.start("card"), 600)
    finally:
        copy.follow(False)
    try:
        wrong = serie.differences(source.read_text(encoding="utf-8"), serie.card_in(said))
    except serie.SerieError as error:
        raise CheckError(f"card: {error}") from error
    if wrong:
        raise CheckError("card: the program deals otherwise than the source:\n" + "\n".join(wrong))


def together(host: Copy, guest: Copy, shared: Path, mount: str, name: str, whole: bool = False) -> None:
    """A co-op run, `host` hosting and `guest` joining: two islands, or the whole journey."""
    shared.mkdir()
    limit_s = 2200 if whole else 1000
    run = [mount, "--scene=res://tests/manual/coop_full_run.tscn", "--port=7812", f"--dir={shared.as_posix()}",
           "--speed=2", "--seed=1", f"--deadline={limit_s}", *([] if whole else ["--islands=2"])]
    pair = [(host, host.start(f"{name}host", *run, "--mode=host", "--party=2"))]
    time.sleep(8)
    pair.append((guest, guest.start(f"{name}client", *run, "--mode=client", "--slot=1")))
    try:
        for copy, started in pair:
            need(copy.finish(started, limit_s + 100), " 0 failed", started[0])
    finally:
        for _copy, (_name, process) in pair:
            if process.poll() is None:
                process.kill()


def check(zipped: Path, logs: Path, window: bool, quick: bool, older: list[Path], card: Path | None = None) -> None:
    with tempfile.TemporaryDirectory(prefix="90 millas ", ignore_cleanup_errors=True) as held:
        folder = Path(held)
        copy = Copy(unpack(zipped, folder / "amigo"), folder / "saves", logs.resolve())
        version = re.search(r"90-millas-(.+)-\w+\.zip$", zipped.name).group(1)
        tests = folder / "tests.zip"
        mount = f"--tests={tests.as_posix()}"

        copy.finish(copy.start("open", before=("--quit-after", "120")), 120)
        print("PASS it opens and closes", flush=True)

        # A zip made before there was a series has no card beside it; one that was named has to be there.
        if card is not None or card_beside(zipped).is_file():
            same_deal(copy, card or card_beside(zipped))
            print("PASS it deals what the source deals", flush=True)
        else:
            print("no card beside the zip: what it deals is not compared", flush=True)

        copy.follow(True)
        shot = ["--shot=" + (copy.logs / "window.png").as_posix()] if window else []
        said = copy.finish(copy.start("solo", "--do=first", *shot, headless=not window), 240)
        need(said, "BUILD done first fails=0", "solo")
        need(said, f"BUILD version {version}", "solo")
        if window:
            need(said, "BUILD PASS the window shows the run", "solo")
        print("PASS a solo run, played with the keyboard" + (" in a window" if window else ""), flush=True)

        need(copy.finish(copy.start("again", "--do=second"), 120), "BUILD done second fails=0", "again")
        print("PASS another launch keeps the name and the settings", flush=True)
        leave(copy, cut(copy))
        print(f"PASS a run cut {len(CUTS_S)} times goes on, is left for later and given up", flush=True)
        pack_tests(tests)
        for number, release in enumerate(older, 1):
            old = Copy(unpack(release, folder / f"older {number}"), folder / f"older saves {number}", logs.resolve())
            old.follow(True)
            upgraded(copy, old, folder / f"same computer {number}", mount, f"older{number}-")
            print(f"PASS opened after {release.name}, it has the same profile and goes on with its run", flush=True)
            together(copy, old, folder / f"new hosts {number}", mount, f"older{number}-new-hosts-", whole=True)
            together(old, copy, folder / f"old hosts {number}", mount, f"older{number}-old-hosts-", whole=True)
            print(f"PASS plays a whole run with {release.name}, each hosting once", flush=True)
        if quick:
            return

        said = copy.finish(copy.start("bot", mount, "--scene=res://tests/manual/endurance.tscn", "--runs=1", "--from=1", "--check=0"), 900)
        need(said, "fails=0", "bot")
        print("PASS a whole solo run by the bot", flush=True)

        together(copy, copy, folder / "shared", mount, "")
        print("PASS two programs host, join and play together", flush=True)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Play the copy of the game build.py made.")
    parser.add_argument("zip", type=Path)
    parser.add_argument("--logs", type=Path, default=ROOT / "build/check")
    parser.add_argument("--window", action="store_true", help="play the solo run in a window and keep a picture of it")
    parser.add_argument("--quick", action="store_true", help="leave out the bot's run and the co-op run")
    parser.add_argument("--with", dest="older", type=Path, action="append", default=[], help="an older release's zip: its saves and a co-op run with it; may be given again")
    parser.add_argument("--card", type=Path, help="the card made from the source (default: the one beside the zip)")
    asked = parser.parse_args(argv)
    try:
        check(asked.zip, asked.logs, asked.window, asked.quick, asked.older, asked.card)
    except CheckError as error:
        print(f"FAIL {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
