"""Plays the Android copy on a phone or an emulator joined by adb (OpenSpec change con-los-dedos).

    python3 -I tools/build/build.py --for android-emulator --trial
    python3 -I tools/build/check_android.py --emulator build/90-millas-0.1.900-android-emulator.apk

Installs it over nothing, then plays its first minute with fingers: the name window, a run, the stick, the
phone's back, leaving the app and coming back, and going on with the run after the phone ended it. The copy writes its card at the first start (serie_card.gd, la-serie), which has to be the one build.py made from the
source beside the APK, or the one --card names. The copy
must be a --trial one: it writes what is on screen, the player's name and how far east they stand in the
phone's log ("PHONE RUN PLAY · Yunior @ 312 ..."), which is what this reads. Pictures of each step and the whole log go to build/check-android/. Everything the app kept on
that phone is erased first, so never point it at a phone somebody plays on.

With --leaves=20 it does one thing more: in a run it leaves the game and comes back that many times, each
after another wait. It is for the rare black screen on coming back, and GitHub does it by hand (Actions >
Android > Run workflow). When a check fails on an emulator, the end of the phone's log and what every
thread of the game was doing are printed.

Standard library only, with adb on the PATH (or in ANDROID_HOME).
"""
import argparse
import os
import re
import shutil
import struct
import subprocess
import sys
import time
from collections.abc import Callable
from pathlib import Path
from typing import NamedTuple

sys.path.insert(0, str(Path(__file__).resolve().parent))
import serie  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "build/check-android"
PACKAGE = "io.github.onezoftserv.noventamillas"
PICTURE = (640, 360)
WORTH_FILLING = 1.1
# The phone's own setting for "back" by sliding in from an edge, which an emulated one starts without.
GESTURES = "com.android.internal.systemui.navbar.gestural"
# Where an emulated phone keeps its backups: in itself, with no account.
LOCAL_BACKUP = "com.android.localtransport/.LocalTransport"
# Points of the 640x360 picture: the title's first button, the same one while a run waits to be gone on
# with, the name window's field and its button, an oficio.
SOLO = (108, 220)
GO_ON = (108, 220)
HOST = (532, 220)
SEND = (528, 185)
NAME = (320, 170)
NAME_DONE = (254, 209)
OFICIO = (104, 57)
WHO = "Yunior"
# In units from the glass's left and bottom edges: clear of a camera hole, and pushed too little to run.
STICK = (110, 60)
PUSH = 38
# This much further east, in the picture's pixels, is a walk.
WALKED = 12
SCREEN_LINE = re.compile(r"PHONE (\w+) (\w+) · (.*?) @ (-?\d+) · (\d+) fps · ([\d.]+) ms · (\d+)% · (\d+) MB · \((\d+)(?:\.0)?, (\d+)(?:\.0)?\)")
# What says why a game left for a moment came back to a black screen, or did not come back.
ABOUT_THE_GAME = re.compile(rf"godot|{re.escape(PACKAGE)}|\bANR\b|lowmemorykiller|am_(?:kill|proc_died|anr)|AndroidRuntime|DEBUG   ", re.I)
# On a slow emulator Android's own windows (the one that shares) stop answering too: only the game's silence counts.
BROKEN = re.compile(rf"SCRIPT ERROR|FATAL|USER ERROR|Fatal signal|ANR in {re.escape(PACKAGE)}|E[/ ]godot\s*: ERROR")
# Pictures of what a phone shows before the title, one after another.
STARTING = 4
# From the tap on the icon to the title nothing is lighter than this (0 to 255): the game opens on a dark ground.
LIGHTEST = 90
# The start on film, at the phone's own pace: how long, and in what square both ways of holding it fit.
FILM = "/sdcard/90-millas-start.mp4"
FILM_S = 20
FILM_SIDE = 1200
# The window the phone gives its keys to is the game's.
IN_FRONT = re.compile(r"mCurrentFocus=.*" + re.escape(PACKAGE))
# Seconds away from the game, one after another.
AWAY_S = (0.3, 2.0, 0.8, 5.0, 0.1, 1.2)
KEY_HOME, KEY_BACK, KEY_WAKE = "3", "4", "224"
KEY_VOLUME_UP, KEY_VOLUME_DOWN = "24", "25"


class CheckError(Exception):
    pass


class Screen(NamedTuple):
    """What a line of the trial copy says."""
    flow: str
    mode: str
    name: str
    x: int
    width: int
    height: int


# How long the phone may take to write its card.
CARD_S = 600.0
# What a trial copy writes when it hosts (PhoneFrame._log_network).
NET_LINE = re.compile(r"PHONE NET (.*)")
# How it says that the time before ended (PhoneFrame, from the log the game keeps on the phone).
LAST_LINE = re.compile(r"PHONE LAST (\w+)")
# con-el-telefono-callao: the media volume, as the game reads it.
SOUND_LINE = re.compile(r"PHONE SOUND (-?\d+)")
# What the game writes in its log (RunTrail) once it knows that it was left.
CLOSED = "[90] closed"
# The window on top while the phone asks what to send a text with.
CHOOSER = re.compile(r"(?:ResumedActivity|topResumedActivity).*(?:Chooser|Resolver|intentresolver)", re.IGNORECASE)


def picture_scale(width: int, height: int) -> float:
    """PhoneFit.best_scale: a whole number, or all of the screen where that wins a tenth or more."""
    whole = max(1, min(width // PICTURE[0], height // PICTURE[1]))
    most = min(width / PICTURE[0], height / PICTURE[1])
    return most if most >= whole * WORTH_FILLING else whole


def on_glass(point: tuple[int, int], width: int, height: int) -> tuple[int, int]:
    """Where a point of the picture is on a screen: the picture is in its middle."""
    scale = picture_scale(width, height)
    return (int((width - PICTURE[0] * scale) // 2 + point[0] * scale), int((height - PICTURE[1] * scale) // 2 + point[1] * scale))


def ground_in(held: bytes) -> tuple[int, int, int] | None:
    """The colour beside the icon in what `screencap` gives with no -p: the width, the height, two numbers more and
    every point's four. Nothing while the phone still stands upright, which is not the game."""
    width, height = struct.unpack_from("<II", held)
    if width < height:
        return None
    at = len(held) - 4 * width * height + 4 * (height // 4 * width + width // 4)
    return held[at], held[at + 1], held[at + 2]


def last_screen(log: str) -> Screen | None:
    """The last line the trial copy wrote."""
    found = SCREEN_LINE.findall(log)
    if not found:
        return None
    flow, mode, name, x, *_speed, width, height = found[-1]
    return Screen(flow, mode, name, int(x), int(width), int(height))


def last_time(log: str) -> str:
    """How the trial copy says that the session before this one ended."""
    found = LAST_LINE.findall(log)
    return found[-1] if found else "nothing"


def errors_in(log: str) -> list[str]:
    return [line.strip() for line in log.splitlines() if BROKEN.search(line)]


def end_of(log: str, most: int = 80) -> list[str]:
    """The last things the phone said about the game, for a check that failed: the game's own words, and what
    the system did with it (its windows, its memory, whether it stopped answering). The trial copy's line of
    every second is printed apart."""
    return [line for line in log.splitlines() if ABOUT_THE_GAME.search(line) and not SCREEN_LINE.search(line)][-most:]


def own_threads(stacks: str) -> list[str]:
    """Of `debuggerd -b`, the phone's main thread and the one that draws, which in Godot is the game's."""
    found = []
    for thread in re.split(r"\n\s*\n", stacks):
        named = re.search(r'^"([^"]+)" sysTid=', thread, re.M)
        if named and (named.group(1).startswith("GLThread") or PACKAGE.endswith(named.group(1).lstrip("."))):
            found += thread.strip().splitlines()[:40]
    return found or stacks.strip().splitlines()[:20]


def key_devices(state: str) -> list[str]:
    """The /dev/input paths of the keyboards with letters in what "dumpsys input" says."""
    found: list[str] = []
    for device in re.split(r"\n\s+(?=-?\d+: )", state.split("Input Reader State")[0]):
        path = re.search(r"Path: (/dev/input/\w+)", device)
        if path and re.search(r"Classes: .*ALPHAKEY", device):
            found.append(path.group(1))
    return found


class Phone:
    def __init__(self) -> None:
        self.adb = shutil.which("adb") or str(Path(os.environ.get("ANDROID_HOME", "")) / "platform-tools/adb")
        self.width, self.height = 0, 0
        self.shots = 0

    def run(self, *args: str, binary: bool = False, seconds: int = 120):
        done = subprocess.run([self.adb, *args], capture_output=True, check=False, timeout=seconds)
        if done.returncode != 0:
            raise CheckError(f"adb {' '.join(args[:3])}: {(done.stderr or done.stdout).decode(errors='replace').strip()[:400]}")
        return done.stdout if binary else done.stdout.decode("utf-8", errors="replace")

    def shell(self, *args: str) -> str:
        return self.run("shell", *args)

    def log(self) -> str:
        return self.run("logcat", "-d", "-v", "tag", "-s", "godot:*", "AndroidRuntime:E", "libc:F", "DEBUG:F", "ActivityManager:E")

    def shot(self, called: str) -> None:
        self.shots += 1
        (OUT / f"{self.shots:02d}_{called}.png").write_bytes(self.run("exec-out", "screencap", "-p", binary=True))

    def film(self) -> subprocess.Popen:
        """Starts filming the screen; the phone stops by itself."""
        return subprocess.Popen([self.adb, "shell", "screenrecord", "--time-limit", str(FILM_S), "--bit-rate", "1500000",
                                 "--size", f"{FILM_SIDE}x{FILM_SIDE}", FILM], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

    def keep_film(self, filming: subprocess.Popen) -> None:
        """A film is to be looked at: a phone that cannot make one fails nothing."""
        try:
            filming.wait(timeout=FILM_S + 20)
            self.run("pull", FILM, str(OUT / "start.mp4"))
            self.shell("rm", FILM)
        except (CheckError, subprocess.TimeoutExpired) as error:
            print(f"PHONE CHECK no film of the start: {error}", flush=True)

    def tap(self, point: tuple[int, int]) -> None:
        x, y = on_glass(point, self.width, self.height)
        self.shell("input", "tap", str(x), str(y))
        time.sleep(2.0)

    def finger(self, what: str, x: float, y: float) -> None:
        self.shell("input", "motionevent", what, str(round(x)), str(round(y)))

    def start(self) -> None:
        """As a tap on its icon does: starts it, or brings back the one that is running."""
        found = self.shell("cmd", "package", "resolve-activity", "--brief", "-c", "android.intent.category.LAUNCHER", PACKAGE)
        name = found.strip().splitlines()[-1]
        if not name.startswith(PACKAGE):
            raise CheckError(f"the program has no icon to start it by: {found.strip()}")
        said = self.shell("am", "start", "-f", "0x10200000", "-a", "android.intent.action.MAIN", "-c", "android.intent.category.LAUNCHER", "-n", name)
        if "Error" in said:
            raise CheckError(f"it does not start: {said.strip()}")

    def drawer(self) -> None:
        """A picture of the phone's list of programs, with the game's icon cut as this phone cuts them."""
        self.shell("input", "keyevent", KEY_HOME)
        time.sleep(2.0)
        size = re.findall(r"(\d+)x(\d+)", self.shell("wm", "size"))
        # The size is said for a phone held upright, which is how the list of programs is on an emulator.
        width, height = (int(side) for side in size[-1])
        self.shell("input", "swipe", str(width // 2), str(height * 9 // 10), str(width // 2), str(height // 5), "250")
        time.sleep(2.0)
        self.shot("icon")

    def pid(self) -> str:
        """The game's process, "" when it has closed. An old Android now and then finds none though it runs."""
        for _ask in range(3):
            done = subprocess.run([self.adb, "shell", "pidof", PACKAGE], capture_output=True, check=False, timeout=60)
            found = done.stdout.decode().strip()
            if found:
                return found
            time.sleep(0.5)
        return ""

    def stacks(self) -> str:
        """What every thread of the game is doing now, to tell a slow picture from one that will never come.
        Only an emulator lets us ask."""
        pid = self.pid()
        if not pid:
            return "the game is not running"
        self.as_root()
        try:
            return self.run("shell", "debuggerd", "-b", pid, seconds=60)
        finally:
            self.as_itself()

    def as_root(self) -> None:
        self.turn("root")

    def as_itself(self) -> None:
        self.turn("unroot")

    def turn(self, into: str) -> None:
        """The phone's own part of adb starts again for this, and at times is not there yet when it is asked."""
        for last in (False, False, True):
            try:
                self.run(into)
                break
            except CheckError:
                if last:
                    raise
                time.sleep(3.0)
                self.run("wait-for-device")
        self.run("wait-for-device")

    def take_keys_away(self) -> None:
        """An emulator always has a keyboard with letters, and Godot brings up a phone's own only without one."""
        self.as_root()
        for path in key_devices(self.shell("dumpsys", "input")):
            self.shell("rm", path)
            print(f"PHONE CHECK took away the emulator's keyboard {path}", flush=True)
        self.as_itself()
        time.sleep(2.0)

    def keyboard(self, seconds: float) -> bool:
        """Whether the phone's keyboard comes up within `seconds`."""
        end = time.monotonic() + seconds
        while "mInputShown=true" not in self.shell("dumpsys", "input_method"):
            if time.monotonic() >= end:
                return False
            time.sleep(1.0)
        return True

    def until_it_writes(self, what: str, seconds: float) -> None:
        """Waits for a line newer than those the log has."""
        end = time.monotonic() + seconds
        written = len(SCREEN_LINE.findall(self.log()))
        while len(SCREEN_LINE.findall(self.log())) <= written:
            if time.monotonic() >= end:
                self.shot("silent")
                raise CheckError(f"{what}: the game writes nothing more")
            time.sleep(1.0)

    def until_back_in_front(self, what: str, seconds: float) -> None:
        """Waits for another program's window to be gone and for the game to write again: its last line is older
        than that window, and a key pressed before then is not the game's."""
        end = time.monotonic() + seconds
        while not IN_FRONT.search(self.shell("dumpsys", "window")):
            if time.monotonic() >= end:
                self.shot("covered")
                raise CheckError(f"{what}: another window is still in front")
            time.sleep(1.0)
        self.until_it_writes(what, end - time.monotonic())

    def until(self, flow: str, mode: str, what: str, seconds: float) -> Screen:
        """Waits for the log to say that `flow mode` is on screen."""
        return self.until_true(lambda now: (now.flow, now.mode) == (flow, mode), what, seconds)

    def until_true(self, wanted: Callable[[Screen], bool], what: str, seconds: float) -> Screen:
        end = time.monotonic() + seconds
        while time.monotonic() < end:
            now = last_screen(self.log())
            if now is not None and wanted(now):
                print(f"PHONE CHECK {what}", flush=True)
                return now
            time.sleep(1.0)
        self.shot("stuck")
        raise CheckError(f"{what}: the screen still says {last_screen(self.log())}")


def edges(phone: Phone) -> None:
    """A thumb that walks in from the screen's edge is not the phone's "back", and in a menu it is. The first one
    only brings the phone's bars out, so there are two each time."""
    y = phone.height * 0.75
    for _thumb in range(2):
        phone.shell("input", "swipe", "1", str(round(y)), str(phone.width // 5), str(round(y)), "250")
        time.sleep(0.8)
    time.sleep(1.5)
    phone.until("RUN", "PLAY", "a thumb from the edge walks and opens nothing", 10)
    phone.shot("edge")
    phone.shell("input", "keyevent", KEY_BACK)
    phone.until("RUN", "MENU", "the menu opens again", 20)
    # From the right, where the menu has nothing to press.
    for _thumb in range(2):
        phone.shell("input", "swipe", str(phone.width - 2), str(phone.height // 2), str(phone.width * 4 // 5), str(phone.height // 2), "250")
        time.sleep(0.8)
    phone.until("RUN", "PLAY", "and there the edge is the phone's back", 10)


def more_than(count: Callable[[], int], before: int, seconds: float, pause: float = 1.0) -> bool:
    """Waits up to `seconds` for `count` to pass `before`, and says whether it did."""
    end = time.monotonic() + seconds
    while count() <= before:
        if time.monotonic() >= end:
            return False
        time.sleep(pause)
    return True


def last_said(read: Callable[[], str], line: re.Pattern[str], seconds: float, pause: float = 1.0) -> str:
    """The last `line` in the log that `read` gives, waiting for the first one up to `seconds`; "" for none. A slow
    emulator draws a picture every two seconds, and what the game says after two seconds of its own comes then."""
    end = time.monotonic() + seconds
    while True:
        found = line.findall(read())
        if found or time.monotonic() >= end:
            return found[-1] if found else ""
        time.sleep(pause)


def surfaces_made(log: str) -> int:
    """How many times the phone lost the picture and PhoneSurface brought it back: with none, the leaves prove nothing."""
    return log.count("PHONE SURFACE nothing drawn")


def leaves(phone: Phone, times: int) -> None:
    """Leaves a run and comes back to it `times` times. A phone's own animations take under half a second, so the
    shortest waits come back while the game is still leaving."""
    for turn in range(times):
        phone.shell("input", "keyevent", KEY_HOME)
        time.sleep(AWAY_S[turn % len(AWAY_S)])
        phone.start()
        phone.until_back_in_front(f"back {turn + 1} of {times}, after {AWAY_S[turn % len(AWAY_S)]} s", 60)
        print(f"PHONE CHECK left and back {turn + 1} of {times}", flush=True)
        if last_screen(phone.log()).mode == "MENU":
            phone.shell("input", "keyevent", KEY_BACK)
            phone.until("RUN", "PLAY", "and the run goes on", 60)
    if times:
        print(f"PHONE CHECK the lost picture was made again {surfaces_made(phone.log())} times", flush=True)


def card_beside(apk: Path) -> Path:
    """Where build.py leaves the card of the source the APK was made of."""
    return apk.with_name(re.sub(r"-android-emulator\.apk$", "-serie.txt", apk.name))


def same_deal(read: Callable[[], str], source: Path, seconds: float, pause: float = 2.0) -> list[str]:
    """What went wrong with the card the phone writes to its log: it has to be the one the source made."""
    if not source.is_file():
        return [f"no card from the source at {source}"]
    end = time.monotonic() + seconds
    while True:
        try:
            written = serie.card_in(read())
            break
        except serie.SerieError:
            if time.monotonic() >= end:
                return [f"the phone wrote no whole card in {seconds:.0f} s"]
            time.sleep(pause)
    wrong = serie.differences(source.read_text(encoding="utf-8"), written)
    print("PHONE CHECK " + ("the phone deals otherwise than the source" if wrong else "it deals what the source deals"), flush=True)
    return [f"the phone deals otherwise than the source: {'; '.join(wrong)}"] if wrong else []


def play(phone: Phone, apk: Path, leave: int = 0, card: Path | None = None) -> list[str]:
    """Plays the first minute; what went wrong without stopping it."""
    wrong: list[str] = []
    if phone.pid() or PACKAGE in phone.shell("pm", "list", "packages", PACKAGE):
        phone.run("uninstall", PACKAGE)
    phone.run("install", str(apk), seconds=300)
    if "android.permission.VIBRATE: granted=true" not in phone.shell("dumpsys", "package", PACKAGE):
        wrong.append("the game may not shake the phone")
    phone.shell("settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
    phone.shell("input", "keyevent", KEY_WAKE)
    phone.shell("wm", "dismiss-keyguard")
    # Before the game starts: Android makes a program that is open again when this changes.
    phone.shell("cmd", "overlay", "enable-exclusive", "--category", GESTURES)
    time.sleep(3.0)
    phone.run("logcat", "-c")
    phone.drawer()
    filming = phone.film()
    time.sleep(1.0)
    begun = time.monotonic()
    phone.start()
    for _picture in range(STARTING):
        ground = ground_in(phone.run("exec-out", "screencap", binary=True))
        phone.shot("starting")
        if ground is not None and max(ground) > LIGHTEST:
            wrong.append(f"the start shows a light sheet {ground} before the night of the title")
    shown = phone.until("TITLE", "MENU", "the title shows", 120)
    print(f"PHONE CHECK the title took {time.monotonic() - begun:.0f} s", flush=True)
    phone.width, phone.height = shown.width, shown.height
    if phone.width < phone.height:
        raise CheckError(f"the game stands upright: {phone.width}x{phone.height}")
    phone.keep_film(filming)
    time.sleep(3.0)
    phone.shot("title")
    # Before the first tap: the phone works on its card a slice a frame.
    if card is not None:
        wrong += same_deal(phone.log, card, CARD_S)
    phone.tap(NAME)
    if phone.keyboard(20.0):
        time.sleep(2.0)
        phone.shot("keyboard")
        phone.shell("input", "text", WHO)
        phone.shell("input", "keyevent", "66")
        time.sleep(3.0)
        phone.shot("named")
        if phone.keyboard(0.0):
            wrong.append("the keyboard stays after the name is given")
        phone.until_true(lambda now: now.name == WHO, "the name is the one written", 10)
    else:
        phone.shot("no_keyboard")
        wrong.append("a tap on the name brings no keyboard: " + phone.shell("am", "get-config").splitlines()[0])
        phone.tap(NAME_DONE)
    phone.tap(SOLO)
    phone.shot("oficio")
    phone.tap(OFICIO)
    phone.shot("oficio_shown")
    phone.tap(OFICIO)
    phone.until("RUN", "PLAY", "a run starts by fingers", 90)
    time.sleep(4.0)
    stood = phone.until("RUN", "PLAY", "the player stands on the island", 10)
    phone.shot("run")
    scale = picture_scale(phone.width, phone.height)
    x, y = STICK[0] * scale, phone.height - STICK[1] * scale
    phone.finger("DOWN", x, y)
    phone.finger("MOVE", x + PUSH * scale, y)
    phone.until_true(lambda now: now.x >= stood.x + WALKED, "a thumb on the stick walks east", 30)
    phone.shot("walking")
    phone.finger("UP", x + PUSH * scale, y)
    phone.shell("input", "keyevent", KEY_BACK)
    phone.until("RUN", "MENU", "the phone's back opens the menu", 20)
    phone.shot("menu")
    phone.shell("input", "keyevent", KEY_BACK)
    phone.until("RUN", "PLAY", "and closes it", 20)
    edges(phone)
    leaves(phone, leave)
    before = phone.pid()
    phone.shell("input", "keyevent", KEY_HOME)
    time.sleep(5.0)
    phone.start()
    time.sleep(5.0)
    if not before or phone.pid() != before:
        raise CheckError("the game ended when it was left for a moment")
    phone.until("RUN", "MENU", "a run that was left waits in the menu", 20)
    phone.shot("back_again")
    (OUT / "memory.txt").write_text(phone.shell("dumpsys", "meminfo", PACKAGE), encoding="utf-8")
    # The phone may end a game that is out of sight: the run must be there the next time. On a slow emulator the game
    # hears that it was left only when it has drawn its picture, which takes seconds.
    closed = phone.log().count(CLOSED)
    phone.shell("input", "keyevent", KEY_HOME)
    more_than(lambda: phone.log().count(CLOSED), closed, 30)
    phone.shell("am", "force-stop", PACKAGE)
    phone.start()
    time.sleep(2.0)
    phone.until("TITLE", "MENU", "it starts again after the phone ended it", 90)
    time.sleep(3.0)
    phone.shot("title_again")
    if last_time(phone.log()) != "closed":
        wrong.append(f"the game that the phone ended out of sight counts as {last_time(phone.log())}")
    wrong += hosts(phone)
    phone.tap(GO_ON)
    on = phone.until("RUN", "PLAY", "and the run that was left goes on", 90)
    if abs(on.x - stood.x) > 200:
        wrong.append(f"the run goes on far from where it was: {on.x} and not about {stood.x}")
    phone.shot("gone_on")
    wrong += silent(phone)
    return wrong


def silent(phone: Phone) -> list[str]:
    """The phone's volume down to nothing: the game must know, to write what cannot be heard."""
    before = last_said(phone.log, SOUND_LINE, 30.0)
    if before in ("", "-1", "0"):
        return [f"the game does not know the phone's volume: {before or 'it says nothing'}"]
    # As its owner does it, by the button at the phone's side: one press, one step down.
    end = time.monotonic() + 60.0
    while last_said(phone.log, SOUND_LINE, 0.0) != "0" and time.monotonic() < end:
        phone.shell("input", "keyevent", KEY_VOLUME_DOWN)
        time.sleep(1.0)
    time.sleep(4.0)
    phone.shot("silent")
    now = last_said(phone.log, SOUND_LINE, 0.0)
    for _press in range(int(before)):
        phone.shell("input", "keyevent", KEY_VOLUME_UP)
    return [] if now == "0" else [f"with the phone's volume at zero the game still reads {now}"]


def hosts(phone: Phone) -> list[str]:
    """A phone that hosts: its address, and the invitation given to the phone's own menu for sending."""
    wrong: list[str] = []
    phone.tap(HOST)
    phone.until("LOBBY", "MENU", "a phone hosts", 30)
    networks = last_said(phone.log, NET_LINE, 30.0)
    phone.shot("lobby")
    print(f"PHONE CHECK its networks: {networks or 'none'}", flush=True)
    if not networks:
        wrong.append("the phone does not say which networks it is on")
    phone.tap(SEND)
    time.sleep(3.0)
    phone.shot("sending")
    if not last_said(lambda: phone.shell("dumpsys", "activity", "activities"), CHOOSER, 20.0):
        wrong.append("the invitation opens no menu to send it with")
    else:
        phone.shell("input", "keyevent", KEY_BACK)
        phone.until_back_in_front("the game is back after sending", 40)
    phone.until("LOBBY", "MENU", "the lobby is still open after sending", 20)
    phone.shell("input", "keyevent", KEY_BACK)
    phone.until("TITLE", "MENU", "the phone's back closes the lobby", 20)
    time.sleep(1.0)
    return wrong


def what_it_does(phone: Phone) -> list[str]:
    """The threads that draw and that hear the phone, from all the game has."""
    try:
        return own_threads(phone.stacks())
    except (CheckError, subprocess.TimeoutExpired) as error:
        return [f"its threads cannot be read: {error}"]


def dies(phone: Phone) -> list[str]:
    """The game dies in the middle of a run: it knows the next time, from the log it keeps. Only an emulator lets us."""
    phone.as_root()
    phone.shell("kill", "-9", phone.pid())
    phone.as_itself()
    time.sleep(3.0)
    phone.start()
    time.sleep(2.0)
    phone.until("TITLE", "MENU", "it starts again after it died", 90)
    time.sleep(3.0)
    phone.shot("title_after_a_fault")
    said = last_time(phone.log())
    return [] if said == "crashed" else [f"the game that died in a run counts as {said}"]


def new_phone(phone: Phone, apk: Path) -> list[str]:
    """The phone's own backup has the game's files, and a copy installed afresh gets them back. It takes the game
    away, so only on an emulator, which keeps the backup in itself."""
    was = last_screen(phone.log()).name
    # A program in sight is not copied.
    phone.shell("input", "keyevent", KEY_HOME)
    time.sleep(4.0)
    phone.shell("bmgr", "enable", "true")
    phone.shell("bmgr", "transport", LOCAL_BACKUP)
    said = phone.shell("bmgr", "backupnow", PACKAGE)
    if f"Package {PACKAGE} with result: Success" not in said:
        return [f"the phone's backup leaves the game out: {' '.join(said.split())[:300]}"]
    phone.run("uninstall", PACKAGE)
    phone.run("install", str(apk), seconds=300)
    phone.start()
    phone.until_it_writes("on a new phone", 90)
    now = phone.until("TITLE", "MENU", "a new phone shows the title", 60)
    time.sleep(3.0)
    phone.shot("new_phone")
    if now.name != was:
        return [f"a new phone calls the player {now.name} and not {was}"]
    phone.tap(GO_ON)
    phone.until("RUN", "PLAY", "and the run goes on there", 90)
    phone.shot("new_phone_run")
    return []


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Play the Android copy on the phone or emulator joined by adb.")
    parser.add_argument("apk", type=Path)
    parser.add_argument("--emulator", action="store_true", help="it is an emulator, whose own keyboard is taken away first")
    parser.add_argument("--leaves", type=int, default=0, help="leave the run and come back this many times more")
    parser.add_argument("--card", type=Path, help="the card made from the source (default: the one beside the APK)")
    asked = parser.parse_args(argv)
    # An APK made before there was a series, or on a real phone, writes none; one that was named has to be there.
    card = asked.card or (card_beside(asked.apk) if asked.emulator and card_beside(asked.apk).is_file() else None)
    OUT.mkdir(parents=True, exist_ok=True)
    phone = Phone()
    problem = ""
    log = ""
    doing: list[str] = []
    wrong: list[str] = []
    try:
        if asked.emulator:
            phone.take_keys_away()
        wrong = play(phone, asked.apk, asked.leaves, card)
        if asked.emulator:
            wrong += dies(phone)
            wrong += new_phone(phone, asked.apk)
        problem = "; ".join(wrong)
    except (CheckError, subprocess.TimeoutExpired) as error:
        problem = "; ".join([*wrong, str(error)])
        if asked.emulator:
            doing = what_it_does(phone)
    try:
        log = phone.run("logcat", "-d", "-v", "time")
    except (CheckError, subprocess.TimeoutExpired) as error:
        problem = problem or str(error)
    (OUT / "log.txt").write_text(log, encoding="utf-8")
    broken = errors_in(phone.log()) if log else []
    for line in broken[:20]:
        print(line)
    for line in SCREEN_LINE.finditer(log):
        print(line.group(0))
    if problem or broken:
        for line in end_of(log):
            print(f"  {line[:300]}")
        for line in doing:
            print(f"  {line[:200]}")
        print(f"check_android: {problem or f'{len(broken)} errors in the log'}", file=sys.stderr)
        return 1
    print("PHONE CHECK PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
