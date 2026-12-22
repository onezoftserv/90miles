#!/usr/bin/env python3
"""Two real game windows on a machine with no screen, played with real key presses, for the checks that
ask for a host and a client by hand. Manual only, never in CI. Linux, with Xvfb, and
`pip install python-xlib pillow`. Each window <n> has its own X display :<n> and its own profile, under
$TWO_WINDOWS_DIR (default /tmp/two_windows), so the two are two players.

  start <n> [scene] [-- game args]   e.g. start 51 res://tests/manual/two_windows.tscn -- --stage=/tmp/two_windows/stage51
  key <n> <key>[:<hold seconds>]...  X key names: key 51 Return, key 52 d:1.5 e:4
  type <n> <text>
  click <n> <x> <y>
  stage <n> <command>...             sets a scene up (commands: game/tests/manual/two_windows.gd)
  shot <n> <out.png>
  pair <left n> <right n> <out.png>  both windows side by side
  stop <n> [kill]                    kill: as a crash or a pulled cable

A window takes about 15 seconds to open. Keys pressed before that are lost. "raft" lays the raft on one
side only: ask both. The log of a window is <dir>/log<n>.txt.
"""
import os
import shutil
import signal
import subprocess
import sys
import time

from PIL import Image
from Xlib import XK, X, display
from Xlib.ext import xtest

BASE = os.environ.get("TWO_WINDOWS_DIR", "/tmp/two_windows")
GAME = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "game")
WIDTH, HEIGHT = 1280, 720
TAP_S = 0.08
KEY_NAMES = {".": "period", ":": "colon", " ": "space"}


def path(kind, n, end=""):
    return os.path.join(BASE, f"{kind}{n}{end}")


def screen(n):
    shown = display.Display(f":{n}")
    for window in shown.screen().root.query_tree().children:
        if window.get_attributes().map_state == X.IsViewable:
            window.set_input_focus(X.RevertToParent, X.CurrentTime)
    shown.sync()
    return shown


def press(shown, name, hold_s=TAP_S):
    code = shown.keysym_to_keycode(XK.string_to_keysym(name))
    if not code:
        sys.exit(f"no key called {name}")
    for event, wait_s in ((X.KeyPress, hold_s), (X.KeyRelease, TAP_S)):
        xtest.fake_input(shown, event, code)
        shown.sync()
        time.sleep(wait_s)


def clear_dead_screen(n):
    """An Xvfb that was killed leaves its lock and socket, and a new one then refuses to start."""
    try:
        with open(f"/tmp/.X{n}-lock") as lock:
            os.kill(int(lock.read()), 0)
    except (FileNotFoundError, ValueError, ProcessLookupError):
        for left in (f"/tmp/.X{n}-lock", f"/tmp/.X11-unix/X{n}"):
            if os.path.exists(left):
                os.remove(left)
    except PermissionError:
        pass


def start(n, args):
    clear_dead_screen(n)
    home = path("home", n)
    os.makedirs(home, exist_ok=True)
    if not os.path.exists(f"/tmp/.X11-unix/X{n}"):
        subprocess.Popen(["Xvfb", f":{n}", "-screen", "0", f"{WIDTH}x{HEIGHT}x24"],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        time.sleep(1.5)
    env = dict(os.environ, DISPLAY=f":{n}", HOME=home, XDG_DATA_HOME=home + "/data", XDG_CONFIG_HOME=home + "/config")
    command = [shutil.which("godot") or "godot", "--path", GAME, "--rendering-driver", "opengl3", "--audio-driver", "Dummy",
               "--resolution", f"{WIDTH}x{HEIGHT}", "--position", "0,0"]
    with open(path("log", n, ".txt"), "w") as log:
        game = subprocess.Popen(command + args, env=env, stdout=log, stderr=log, start_new_session=True)
    with open(path("pid", n), "w") as file:
        file.write(str(game.pid))


def stop(n, crash):
    with open(path("pid", n)) as file:
        os.kill(int(file.read()), signal.SIGKILL if crash else signal.SIGTERM)


def stage(n, words):
    command = " ".join(words)
    with open(path("stage", n), "w") as file:
        file.write(command)
    for _ in range(50):
        time.sleep(0.1)
        with open(path("stage", n)) as file:
            answer = file.read()
        if answer.startswith(("ok ", "no ")):
            print(answer)
            return
    sys.exit(f"window {n} did not answer: {command}")


def shot(n):
    raw = display.Display(f":{n}").screen().root.get_image(0, 0, WIDTH, HEIGHT, X.ZPixmap, 0xFFFFFFFF)
    return Image.frombytes("RGB", (WIDTH, HEIGHT), raw.data, "raw", "BGRX")


def main():
    if len(sys.argv) < 3:
        sys.exit(__doc__)
    command, n, rest = sys.argv[1], sys.argv[2], sys.argv[3:]
    os.makedirs(BASE, exist_ok=True)
    if command == "start":
        start(n, rest)
    elif command == "stop":
        stop(n, "kill" in rest)
    elif command == "stage":
        stage(n, rest)
    elif command == "key":
        shown = screen(n)
        for word in rest:
            name, _, hold = word.partition(":")
            press(shown, name, float(hold or TAP_S))
    elif command == "type":
        shown = screen(n)
        for glyph in rest[0]:
            press(shown, KEY_NAMES.get(glyph, glyph), 0.05)
    elif command == "click":
        shown = screen(n)
        xtest.fake_input(shown, X.MotionNotify, x=int(rest[0]), y=int(rest[1]))
        for event in (X.ButtonPress, X.ButtonRelease):
            shown.sync()
            time.sleep(0.15)
            xtest.fake_input(shown, event, 1)
        shown.sync()
    elif command == "shot":
        shot(n).save(rest[0])
    elif command == "pair":
        both = Image.new("RGB", (WIDTH * 2, HEIGHT))
        both.paste(shot(n), (0, 0))
        both.paste(shot(rest[0]), (WIDTH, 0))
        both.save(rest[1])
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main()
