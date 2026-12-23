"""Says how the game does on the phone or emulator joined by adb (OpenSpec change telefono-humilde).

    python3 -I tools/build/build.py --for android-measure --trial          (an emulator of a computer)
    python3 -I tools/build/build.py --for android --trial                  (a real phone)
    python3 -I tools/build/measure_android.py --emulator build/90-millas-0.1.900-android-measure-trial.apk

Three things, about four minutes: how long the game takes to open; what each of the places that ask most of a phone
takes (the game's own measure, PhoneMeasure, started by a tap on its numbers); and whether the phone closes the game
when somebody leaves it to answer a message, looks at a few other programs, and then other programs fill the memory
100 MB at a time (that last part only on an emulator). It never fails a build: it tells. Pictures and the whole of
what it found go to build/check-android/. What the app kept on that phone is erased first.

An emulator draws with the computer's processor, so its pictures a second say nothing. What counts there is the work
of one picture, the memory and what Android does with the game.

Standard library only, with adb on the PATH (or in ANDROID_HOME).
"""
import argparse
import re
import subprocess
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import check_android as check  # noqa: E402

OPENS = re.compile(r"PHONE OPENS after (\d+) ms")
MEASURED = re.compile(r"PHONE MEASURE (.*)")
# PhoneFrame.readout_numbers: the middle of the numbers, in units from the glass's right edge and from its top with
# bars at the sides and without.
NUMBERS_LEFT = 40
NUMBERS_TOP, NUMBERS_TOP_BARE = 76, 36
BAR = 40
# What somebody looks at when a message comes; one the phone lacks is left out.
OTHERS = [
    ("messages", ["-a", "android.intent.action.SENDTO", "-d", "sms:5550100"]),
    ("contacts", ["-a", "android.intent.action.VIEW", "-d", "content://contacts/people/"]),
    ("settings", ["-a", "android.settings.SETTINGS"]),
    ("a page", ["-a", "android.intent.action.VIEW", "-d", "http://localhost/"]),
    ("calendar", ["-a", "android.intent.action.VIEW", "-d", "content://com.android.calendar/time/"]),
    ("camera", ["-a", "android.media.action.STILL_IMAGE_CAMERA"]),
]
FILLED = "/data/local/tmp/filled"
FILL_MB = 100


def numbers_at(width: int, height: int) -> tuple[int, int]:
    """Where the trial copy's numbers are on a screen with no camera hole."""
    scale = check.picture_scale(width, height)
    bars = (width - check.PICTURE[0] * scale) / 2 >= BAR * scale
    return int(width - NUMBERS_LEFT * scale), int((NUMBERS_TOP if bars else NUMBERS_TOP_BARE) * scale)


def worked_s(stat: str) -> float:
    """How long a program has worked, from its /proc/<pid>/stat: hundredths of a second, after a name in brackets."""
    fields = stat.rsplit(") ", 1)[-1].split()
    return (int(fields[11]) + int(fields[12])) / 100


def available_mb(meminfo: str) -> int:
    found = re.search(r"MemAvailable:\s+(\d+) kB", meminfo)
    return int(found.group(1)) // 1024 if found else 0


def tell(what: str) -> None:
    print(f"PHONE COST {what}", flush=True)


class Measure:
    def __init__(self, phone: check.Phone, emulator: bool) -> None:
        self.phone = phone
        self.emulator = emulator

    def what_it_is(self) -> None:
        def prop(name: str) -> str:
            return self.phone.shell("getprop", name).strip()
        memory = self.phone.shell("cat", "/proc/meminfo")
        total = re.search(r"MemTotal:\s+(\d+) kB", memory)
        size = " ".join(self.phone.shell("wm", "size").split())
        cores = self.phone.shell("nproc").strip()
        tell(f"{prop('ro.product.model')}, Android {prop('ro.build.version.release')}, {prop('ro.product.cpu.abilist')}, {cores} cores, "
             f"{int(total.group(1)) // 1024 if total else 0} MB, {available_mb(memory)} MB free, {size}")

    def opens(self, apk: Path) -> None:
        phone = self.phone
        if phone.pid() or check.PACKAGE in phone.shell("pm", "list", "packages", check.PACKAGE):
            phone.run("uninstall", check.PACKAGE)
        phone.run("install", str(apk), seconds=600)
        phone.shell("settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
        phone.shell("input", "keyevent", check.KEY_WAKE)
        phone.shell("wm", "dismiss-keyguard")
        for time_ in ("the first time", "the second"):
            phone.run("logcat", "-c")
            began = time.monotonic()
            phone.start()
            screen = phone.until("TITLE", "MENU", "the title shows", 240)
            after = phone.said(OPENS, 60)
            tell(f"opens {time_}: {time.monotonic() - began:.0f} s by this computer's clock, the engine's {int(after or 0) / 1000:.1f} s")
            phone.width, phone.height = screen.width, screen.height
            if time_ == "the first time":
                phone.shot("title")
                phone.shell("am", "force-stop", check.PACKAGE)
                time.sleep(3.0)

    def tap_numbers(self) -> None:
        x, y = numbers_at(self.phone.width, self.phone.height)
        self.phone.shell("input", "tap", str(x), str(y))
        time.sleep(3.0)

    def places(self) -> None:
        self.phone.run("logcat", "-c")
        self.tap_numbers()
        end = time.monotonic() + 600
        told = 0
        while True:
            found = MEASURED.findall(self.phone.log())
            for line in found[told:]:
                tell(line.strip())
                self.phone.shot(f"place_{told}")
                told += 1
            if found and found[-1].strip() == "END":
                break
            if time.monotonic() > end or not self.phone.pid():
                raise check.CheckError("the measure does not end" if self.phone.pid() else "the game closed while it was measured")
            time.sleep(1.0)
        time.sleep(2.0)
        self.phone.shot("measured")

    def left(self) -> None:
        """Out of a run to answer a message, and back."""
        phone = self.phone
        # Back to the player's own title, and into a run.
        self.tap_numbers()
        phone.until("TITLE", "MENU", "the title is back", 240)
        time.sleep(3.0)
        phone.shell("input", "keyevent", check.KEY_BACK)
        time.sleep(1.0)
        phone.shot("before_a_run")
        phone.tap(check.NAME_DONE)
        phone.tap(check.SOLO)
        time.sleep(2.0)
        phone.tap(check.OFICIO)
        phone.until("RUN", "PLAY", "a run", 240)
        time.sleep(5.0)
        pid = phone.pid()
        phone.shell("input", "keyevent", check.KEY_HOME)
        time.sleep(5.0)
        before = worked_s(phone.shell("cat", f"/proc/{pid}/stat"))
        time.sleep(10.0)
        after = worked_s(phone.shell("cat", f"/proc/{pid}/stat"))
        tell(f"out of sight it works {(after - before) * 10:.1f}% of a core")
        self.weighs()
        for name, intent in OTHERS:
            said = phone.shell("am", "start", *intent)
            time.sleep(6.0)
            if "Error" in said or "unable to resolve" in said:
                continue
            tell(f"with {name} open the game is {'still there' if phone.pid() == pid else 'CLOSED'}, {available_mb(phone.shell('cat', '/proc/meminfo'))} MB free")
        phone.start()
        phone.until_back_in_front("back from the message", 240)
        tell(f"and back in it: {'the same run' if phone.pid() == pid else 'it opened again'}")
        if self.emulator:
            self.fills(phone.pid())

    def weighs(self) -> None:
        for line in self.phone.shell("dumpsys", "meminfo", check.PACKAGE).splitlines():
            if re.match(r"\s*(Native Heap:|Code:|Graphics:|Private Other:|System:|TOTAL( PSS)?:)", line):
                tell("memory " + " ".join(line.split()))

    def fills(self, pid: str) -> None:
        """How much other programs may take before Android closes the game that waits out of sight."""
        phone = self.phone
        phone.shell("input", "keyevent", check.KEY_HOME)
        time.sleep(3.0)
        phone.run("root")
        phone.run("wait-for-device")
        phone.shell("mkdir", "-p", FILLED)
        phone.shell("mount", "-t", "tmpfs", "-o", "size=8g", "tmpfs", FILLED)
        tell(f"before anything more is opened: {available_mb(phone.shell('cat', '/proc/meminfo'))} MB free")
        for turn in range(1, 41):
            try:
                phone.run("shell", f"dd if=/dev/urandom of={FILLED}/{turn} bs=1048576 count={FILL_MB} 2>/dev/null", seconds=60)
            except (check.CheckError, subprocess.TimeoutExpired):
                tell(f"the phone itself gave up at {turn * FILL_MB} MB")
                break
            time.sleep(1.5)
            if phone.pid() != pid:
                tell(f"Android closes the game when other programs take {turn * FILL_MB} MB more, "
                     f"{available_mb(phone.shell('cat', '/proc/meminfo'))} MB free after it")
                break
        phone.run("shell", f"umount {FILLED} || true")


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Say how the game does on the phone or emulator joined by adb.")
    parser.add_argument("apk", type=Path)
    parser.add_argument("--emulator", action="store_true", help="an emulator, whose memory may be filled")
    asked = parser.parse_args(argv)
    check.OUT.mkdir(parents=True, exist_ok=True)
    phone = check.Phone()
    measure = Measure(phone, asked.emulator)
    wrong = 0
    for part in (measure.what_it_is, lambda: measure.opens(asked.apk), measure.places, measure.left):
        try:
            part()
        except (check.CheckError, subprocess.TimeoutExpired) as error:
            tell(f"STOPPED: {error}")
            phone.shot("stopped")
            wrong = 1
            break
    (check.OUT / "log.txt").write_text(phone.run("logcat", "-d", "-v", "time"), encoding="utf-8")
    return wrong


if __name__ == "__main__":
    sys.exit(main())
