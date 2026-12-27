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
# A line of the game's own, whatever it says, and how long the first may take.
WORD = re.compile(r"^\w/godot\b", re.M)
FIRST_WORD_S = 60.0
# Where the copy to try has its numbers (PhoneFrame._lay_out).
NUMBERS = re.compile(r"PHONE NUMBERS \((\d+), (\d+)\)")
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
COPY = "/data/local/tmp/90-millas.apk"
FILL_MB = 100


def worked_s(stat: str) -> float:
    """How long a program has worked, from its /proc/<pid>/stat: hundredths of a second, after a name in brackets."""
    fields = stat.rsplit(") ", 1)[-1].split()
    return (int(fields[11]) + int(fields[12])) / 100


def available_mb(meminfo: str) -> int:
    """What programs may still take. The oldest phones do not say it, and there it is what is free or only kept in case."""
    kept = {name: int(size) for name, size in re.findall(r"^(\w+):\s+(\d+) kB", meminfo, re.M)}
    return kept.get("MemAvailable", sum(kept.get(name, 0) for name in ("MemFree", "Buffers", "Cached"))) // 1024


def tell(what: str) -> None:
    print(f"PHONE COST {what}", flush=True)


class Measure:
    def __init__(self, phone: check.Phone, emulator: bool) -> None:
        self.phone = phone
        self.emulator = emulator
        self.numbers = ("0", "0")

    def says(self, *args: str) -> str:
        """What the phone answers. An old Android that has just started cuts an answer short now and then."""
        try:
            return self.phone.shell(*args)
        except check.CheckError:
            time.sleep(3.0)
            return self.phone.shell(*args)

    def what_it_is(self) -> None:
        def prop(name: str) -> str:
            return self.says("getprop", name).strip()
        memory = self.says("cat", "/proc/meminfo")
        total = re.search(r"MemTotal:\s+(\d+) kB", memory)
        size = " ".join(self.says("wm", "size").split())
        # The oldest phones have no `nproc`.
        cores = self.says("cat", "/proc/cpuinfo").count("processor\t")
        tell(f"{prop('ro.product.model')}, Android {prop('ro.build.version.release')}, {prop('ro.product.cpu.abilist')}, {cores} cores, "
             f"{int(total.group(1)) // 1024 if total else 0} MB, {available_mb(memory)} MB free, {size}")

    def starts(self) -> float:
        """Starts the game and gives the moment, and does it again when it says nothing at all: two threads that ask for their first picture at the same
        moment can stop for ever inside an emulated Android 10's own drawing library (2 of 33 starts on December 27, 2026),
        before the engine's first word."""
        for _again in range(3):
            self.phone.run("logcat", "-c")
            began = time.monotonic()
            self.phone.start()
            while time.monotonic() < began + FIRST_WORD_S:
                if WORD.search(self.phone.log()):
                    return began
                time.sleep(0.5)
            tell(f"it says nothing in {FIRST_WORD_S:.0f} s, before the engine's first word: started again")
            self.phone.shell("am", "force-stop", check.PACKAGE)
            time.sleep(3.0)
        raise check.CheckError("the game never says a word")

    def opens(self, apk: Path) -> None:
        phone = self.phone
        if phone.pid() or check.PACKAGE in phone.shell("pm", "list", "packages", check.PACKAGE):
            phone.run("uninstall", check.PACKAGE)
        # In two steps: an old Android takes minutes over the second, and says nothing.
        began = time.monotonic()
        phone.run("push", str(apk), COPY, seconds=600)
        pushed = time.monotonic()
        said = phone.run("shell", "pm", "install", "-r", COPY, seconds=900)
        phone.shell("rm", COPY)
        if "Success" not in said:
            raise check.CheckError(f"it cannot be installed: {said.strip()[-300:]}")
        tell(f"it arrives in {pushed - began:.0f} s and is installed in {time.monotonic() - pushed:.0f} s")
        phone.shell("settings", "put", "secure", "immersive_mode_confirmations", "confirmed")
        phone.shell("input", "keyevent", check.KEY_WAKE)
        phone.shell("wm", "dismiss-keyguard")
        for time_ in ("the first time", "the second"):
            began = self.starts()
            screen = phone.until("TITLE", "MENU", "the title shows", 240)
            after = check.last_said(phone.log, OPENS, 60.0)
            self.numbers = NUMBERS.findall(phone.log())[-1]
            tell(f"opens {time_}: {time.monotonic() - began:.0f} s by this computer's clock, the engine's {int(after or 0) / 1000:.1f} s")
            phone.width, phone.height = screen.width, screen.height
            if time_ == "the first time":
                phone.shot("title")
                phone.shell("am", "force-stop", check.PACKAGE)
                time.sleep(3.0)

    def tap_numbers(self) -> None:
        self.phone.shell("input", "tap", *self.numbers)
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
            if not self.phone.pid():
                raise check.CheckError("the game closed while it was measured")
            if time.monotonic() > end:
                raise check.CheckError("the measure does not end")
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
        # The first tap tells about it and the second takes it.
        phone.tap(check.OFICIO)
        time.sleep(1.0)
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
            # An old program on a new Android leaves a notice over whatever comes next.
            phone.shell("input", "keyevent", check.KEY_BACK)
            time.sleep(1.0)
        phone.shell("input", "keyevent", check.KEY_HOME)
        time.sleep(2.0)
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
        phone.as_root()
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
            doing = check.what_it_does(phone) if asked.emulator else []
            for line in [*check.end_of(phone.run("logcat", "-d", "-v", "time")), *doing]:
                print(f"  {line[:300]}", flush=True)
            phone.shot("stopped")
            wrong = 1
            break
    (check.OUT / "log.txt").write_text(phone.run("logcat", "-d", "-v", "time"), encoding="utf-8")
    return wrong


if __name__ == "__main__":
    sys.exit(main())
