"""Opens the Windows zip as somebody who has just downloaded it would (OpenSpec change como-un-extrano).

    python -I tools/build/stranger.py build/90-millas-0.1.863-windows.zip

check.py asks whether the game works; this asks what a stranger meets. Nothing here reaches inside the
program: it is started by Explorer, played with the keys of the keyboard, closed with the mouse on the
window's X (or Alt+F4, where the whole screen has none), and what is on the screen is kept as pictures in
--logs to be looked at by a person. What Windows asks is answered on the button a person would press. Only
for a Windows computer that is thrown away afterwards (.github/workflows/build.yml): it changes the
screen's size and switches the firewall on.

Lines begin with PASS, FAIL, or LOOK for what only a person can judge.
"""
import argparse
import base64
import ctypes
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import time
import zlib
from ctypes import wintypes
from pathlib import Path

# A name of the kind Windows makes out of a person's.
PERSON = "José Ñico Pérez"
NAME = "Yúnior"
# The screens people have, the smallest first, with the bar of Windows 11 or not.
SCREENS = ((1366, 768), (1280, 800), (1600, 900), (1920, 1080))
KEYS = {"enter": 0x0D, "tab": 0x09, "esc": 0x1B, "down": 0x28, "up": 0x26, "d": 0x44, "f11": 0x7A}
EXTENDED = {"down", "up"}
SAVES = Path("Godot/app_userdata/90 Millas")
# The window in which Windows asks whether the network may reach the game.
ASKS = "Shell_SystemDialogProxy"
# Its "Allow", from the middle of what the taskbar leaves, where Windows puts that window.
ALLOW = (-101, 167)
# The keys that lead through the menus. test_el_camino_del_ensayo.gd presses the same ones in the game on
# every pull request, so a menu that changes says so there and not on the day of a release.
WAY = json.loads(Path(__file__).resolve().with_name("stranger_keys.json").read_text(encoding="utf-8"))


class Tell:
    fails = 0

    @classmethod
    def say(cls, kind: str, what: str) -> None:
        cls.fails += kind == "FAIL"
        print(f"{kind} {what}", flush=True)

    @classmethod
    def ask(cls, right: bool, what: str) -> bool:
        cls.say("PASS" if right else "FAIL", what)
        return right


def answer(words: list[str], limit_s: float) -> tuple[str, str] | None:
    """What a program says and what it complains of, or None when it takes longer. Then it is ended with all that
    it started: a program left behind would keep us waiting for its last word, however long."""
    one = subprocess.Popen(words, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        said, wrong = one.communicate(timeout=limit_s)
    except subprocess.TimeoutExpired:
        subprocess.run(["taskkill", "/t", "/f", "/pid", str(one.pid)], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
        return None
    return said.decode("utf-8", errors="replace"), wrong.decode("utf-8", errors="replace")


def shell(command: str, limit_s: float = 180) -> str:
    """What PowerShell says to `command`."""
    told = "[Console]::OutputEncoding=[Text.Encoding]::UTF8; $ProgressPreference='SilentlyContinue'; " + command
    coded = base64.b64encode(told.encode("utf-16-le")).decode()
    both = answer(["powershell", "-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-EncodedCommand", coded], limit_s)
    if both is None:
        return f"(no answer in {limit_s:.0f} s)"
    said, wrong = (one.strip() for one in both)
    return said or ("" if not wrong or "CLIXML" in wrong and "<S S=\"Error\">" not in wrong else "(error) " + re.sub(r"\s+", " ", wrong)[:400])


def native(*words: str, limit_s: float = 60) -> str:
    """What one of Windows' own small programs answers. They start at once, and a slow computer takes half a minute to start PowerShell."""
    both = answer(list(words), limit_s)
    return both[0] if both else ""


class Entry(ctypes.Structure):
    """One open program, as Windows writes it down (PROCESSENTRY32W)."""
    _fields_ = [("size", wintypes.DWORD), ("uses", wintypes.DWORD), ("number", wintypes.DWORD), ("heap", ctypes.c_size_t), ("module", wintypes.DWORD),
                ("threads", wintypes.DWORD), ("parent", wintypes.DWORD), ("priority", wintypes.LONG), ("flags", wintypes.DWORD), ("name", wintypes.WCHAR * 260)]


def programs() -> list[tuple[int, str]]:
    """Every open program, asked of Windows itself: with two games open, a slow computer takes minutes to start one that would say it."""
    kernel = ctypes.windll.kernel32
    kernel.CreateToolhelp32Snapshot.restype = ctypes.c_void_p
    listed = ctypes.c_void_p(kernel.CreateToolhelp32Snapshot(2, 0))
    entry, found = Entry(ctypes.sizeof(Entry)), []
    more = kernel.Process32FirstW(listed, ctypes.byref(entry))
    while more:
        found.append((entry.number, entry.name))
        more = kernel.Process32NextW(listed, ctypes.byref(entry))
    kernel.CloseHandle(listed)
    return found


def running(program: str, every: list[tuple[int, str]]) -> list[int]:
    """The process ids of `program` among the open ones."""
    # There is always one open, ours: an answer without a single one is no answer.
    if not every:
        raise RuntimeError("Windows does not say which programs are open")
    return [number for number, name in every if name.lower() == program.lower()]


def network(process: int, said: str) -> list[str]:
    """The connections and open ports of `process` in the answer of netstat."""
    rows = (line.split() for line in said.splitlines())
    return [f"{row[0]} {row[1]}" + (f" to {row[2]}" if row[0] == "TCP" else "") for row in rows if len(row) > 3 and row[0] in ("TCP", "UDP") and row[-1] == str(process)]


def trip_of(log: str) -> str:
    """The seed of the last run alone that the game's log tells of: which run it is. Empty when it tells of none."""
    told_of = re.findall(r"run: solo, seed (-?\d+)", log)
    return told_of[-1] if told_of else ""


def quoted(path: Path) -> str:
    return "'" + str(path).replace("'", "''") + "'"


# --- the desktop: windows, keys and pictures ------------------------------------------------------------

class Desk:
    """This computer's screen, as the person in front of it has it."""

    def __init__(self, logs: Path):
        self.logs = logs
        self.user, self.gdi = ctypes.windll.user32, ctypes.windll.gdi32
        self.user.SetProcessDPIAware()
        for name in ("GetDC", "GetForegroundWindow", "FindWindowW", "WindowFromPoint", "GetAncestor"):
            getattr(self.user, name).restype = ctypes.c_void_p
        for name in ("CreateCompatibleDC", "CreateCompatibleBitmap", "SelectObject"):
            getattr(self.gdi, name).restype = ctypes.c_void_p
        self.count = 0

    def size(self) -> tuple[int, int]:
        return self.user.GetSystemMetrics(0), self.user.GetSystemMetrics(1)

    def free(self) -> tuple[int, int, int, int]:
        """What the taskbar leaves: left, top, right, bottom."""
        area = wintypes.RECT()
        self.user.SystemParametersInfoW(0x30, 0, ctypes.byref(area), 0)
        return area.left, area.top, area.right, area.bottom

    def hide_taskbar(self, hidden: bool) -> None:
        """As "Automatically hide the taskbar" does."""
        class Bar(ctypes.Structure):
            _fields_ = [("size", wintypes.DWORD), ("window", wintypes.HWND), ("message", wintypes.UINT), ("edge", wintypes.UINT),
                        ("place", wintypes.RECT), ("state", wintypes.LPARAM)]
        bar = Bar(ctypes.sizeof(Bar), self.user.FindWindowW("Shell_TrayWnd", None), 0, 0, wintypes.RECT(), 1 if hidden else 0)
        ctypes.windll.shell32.SHAppBarMessage(0xA, ctypes.byref(bar))
        time.sleep(2)

    def picture(self, name: str) -> Path:
        """The whole screen as a PNG."""
        wide, high = self.size()
        screen = self.user.GetDC(None)
        memory = self.gdi.CreateCompatibleDC(ctypes.c_void_p(screen))
        bitmap = self.gdi.CreateCompatibleBitmap(ctypes.c_void_p(screen), wide, high)
        self.gdi.SelectObject(ctypes.c_void_p(memory), ctypes.c_void_p(bitmap))
        # SRCCOPY with what lies over the windows (menus, notices).
        self.gdi.BitBlt(ctypes.c_void_p(memory), 0, 0, wide, high, ctypes.c_void_p(screen), 0, 0, 0x40CC0020)
        header = struct.pack("<IiiHHIIiiII", 40, wide, -high, 1, 32, 0, 0, 0, 0, 0, 0)
        held = ctypes.create_string_buffer(wide * high * 4)
        self.gdi.GetDIBits(ctypes.c_void_p(memory), ctypes.c_void_p(bitmap), 0, high, held, ctypes.create_string_buffer(header, 44), 0)
        self.gdi.DeleteObject(ctypes.c_void_p(bitmap))
        self.gdi.DeleteDC(ctypes.c_void_p(memory))
        self.user.ReleaseDC(None, ctypes.c_void_p(screen))
        raw = held.raw
        rows = bytearray()
        for y in range(high):
            row = raw[y * wide * 4:(y + 1) * wide * 4]
            line = bytearray(wide * 3)
            line[0::3], line[1::3], line[2::3] = row[2::4], row[1::4], row[0::4]
            rows += b"\0" + line
        self.count += 1
        path = self.logs / f"{self.count:02d}-{name}.png"
        with open(path, "wb") as file:
            file.write(b"\x89PNG\r\n\x1a\n")
            for kind, body in ((b"IHDR", struct.pack(">IIBBBBB", wide, high, 8, 2, 0, 0, 0)), (b"IDAT", zlib.compress(bytes(rows), 9)), (b"IEND", b"")):
                file.write(struct.pack(">I", len(body)) + kind + body + struct.pack(">I", zlib.crc32(kind + body)))
        return path

    def windows(self, process: int | None = None) -> list[tuple[int, str, str, int]]:
        """Every window that shows: its handle, title, class and process."""
        found = []

        def each(handle, _extra):
            owner = wintypes.DWORD()
            self.user.GetWindowThreadProcessId(ctypes.c_void_p(handle), ctypes.byref(owner))
            if self.user.IsWindowVisible(ctypes.c_void_p(handle)) and (process is None or owner.value == process):
                title, kind = ctypes.create_unicode_buffer(256), ctypes.create_unicode_buffer(256)
                self.user.GetWindowTextW(ctypes.c_void_p(handle), title, 256)
                self.user.GetClassNameW(ctypes.c_void_p(handle), kind, 256)
                found.append((handle, title.value, kind.value, owner.value))
            return True

        self.user.EnumWindows(ctypes.WINFUNCTYPE(ctypes.c_bool, ctypes.c_void_p, ctypes.c_void_p)(each), None)
        return found

    def frame(self, handle: int) -> tuple[tuple[int, int, int, int], tuple[int, int, int, int]]:
        """The window with its title bar, and the picture inside it: left, top, right, bottom."""
        out, inner, corner = wintypes.RECT(), wintypes.RECT(), wintypes.POINT(0, 0)
        # What Windows draws, without the invisible border it lets the mouse grab.
        ctypes.windll.dwmapi.DwmGetWindowAttribute(ctypes.c_void_p(handle), 9, ctypes.byref(out), ctypes.sizeof(out))
        self.user.GetClientRect(ctypes.c_void_p(handle), ctypes.byref(inner))
        self.user.ClientToScreen(ctypes.c_void_p(handle), ctypes.byref(corner))
        return (out.left, out.top, out.right, out.bottom), (corner.x, corner.y, corner.x + inner.right, corner.y + inner.bottom)

    def front(self, handle: int) -> None:
        # Windows gives the keyboard to another program only after a key: Alt, alone, does nothing in the game.
        self._send(0x12, 0)
        self.user.SetForegroundWindow(ctypes.c_void_p(handle))
        self._send(0x12, 2)
        time.sleep(0.3)

    def leave(self, handle: int) -> str:
        """Closes a window as a person does: the mouse on its X, or Alt+F4 where there is none. Says which."""
        self.front(handle)
        (_left, top, right, _bottom), inner = self.frame(handle)
        if inner[1] - top > 10:
            y = (top + inner[1]) // 2
            on_it = [x for x in range(right - 60, right - 4, 4) if self._is_the_x(handle, x, y)]
            if on_it:
                self.mouse(on_it[len(on_it) // 2], y)
                return "the X"
        # The keys go to whatever is in front, so only when that is this window.
        if self.user.GetForegroundWindow() == handle:
            for key, flags in ((0x12, 0), (0x73, 0), (0x73, 2), (0x12, 2)):
                self._send(key, flags)
                time.sleep(0.08)
            return "Alt+F4"
        self.user.PostMessageW(ctypes.c_void_p(handle), 0x10, 0, 0)
        return "Windows' own word (something stood before the window)"

    def _is_the_x(self, handle: int, x: int, y: int) -> bool:
        """Windows says that this point is this window's X (HTCLOSE), and no other window lies over it."""
        what = ctypes.c_size_t(0)
        place = ctypes.c_ssize_t((y & 0xFFFF) << 16 | (x & 0xFFFF))
        self.user.SendMessageTimeoutW(ctypes.c_void_p(handle), 0x84, ctypes.c_size_t(0), place, 2, 2000, ctypes.byref(what))
        over = self.user.GetAncestor(ctypes.c_void_p(self.user.WindowFromPoint(wintypes.POINT(x, y))), 2)
        return what.value == 20 and over == handle

    def _send(self, key: int, flags: int, letter: int = 0) -> None:
        class Input(ctypes.Structure):
            _fields_ = [("kind", wintypes.DWORD), ("pad", wintypes.DWORD), ("key", wintypes.WORD), ("scan", wintypes.WORD), ("flags", wintypes.DWORD),
                        ("time", wintypes.DWORD), ("extra", ctypes.c_void_p), ("rest", ctypes.c_ubyte * 8)]
        scan = letter or self.user.MapVirtualKeyW(key, 0)
        one = Input(1, 0, 0 if letter else key, scan, flags | (4 if letter else 0), 0, None)
        self.user.SendInput(1, ctypes.byref(one), 40)

    def press(self, *names: str, hold_s: float = 0.08) -> None:
        for name in names:
            more = 1 if name in EXTENDED else 0
            self._send(KEYS[name], more)
            time.sleep(hold_s)
            self._send(KEYS[name], more | 2)
            time.sleep(0.35)

    def click(self, words: str, limit_s: float = 8) -> bool:
        """The mouse on the button or link with these words, in whatever window of Windows' own has it. Says whether there was one."""
        found = shell("Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes; $a = [Windows.Automation.AutomationElement]; "
                      f"$named = New-Object Windows.Automation.PropertyCondition($a::NameProperty, '{words}'); $end = (Get-Date).AddSeconds({limit_s}); "
                      "do { foreach ($w in $a::RootElement.FindAll('Children', [Windows.Automation.Condition]::TrueCondition)) { "
                      "if ($w.Current.ClassName -in 'Progman', 'Engine', 'CASCADIA_HOSTING_WINDOW_CLASS') { continue }; $one = $w.FindFirst('Descendants', $named); "
                      "if ($one) { $r = $one.Current.BoundingRectangle; '{0:0} {1:0}' -f ($r.X + $r.Width / 2), ($r.Y + $r.Height / 2); exit } }; Start-Sleep -Milliseconds 400 } "
                      "while ((Get-Date) -lt $end)")
        place = re.fullmatch(r"(-?\d+) (-?\d+)", found)
        if not place:
            return False
        self.mouse(int(place[1]), int(place[2]))
        return True

    def mouse(self, x: int, y: int) -> None:
        self.user.SetCursorPos(x, y)
        time.sleep(0.2)
        for flag in (0x2, 0x4):
            self.user.mouse_event(flag, 0, 0, 0, None)
            time.sleep(0.08)
        time.sleep(1.5)

    def clipboard(self) -> str:
        """The text that Ctrl+V would paste."""
        kernel = ctypes.windll.kernel32
        self.user.GetClipboardData.restype = kernel.GlobalLock.restype = ctypes.c_void_p
        for _ in range(20):
            if self.user.OpenClipboard(None):
                break
            time.sleep(0.2)
        held = self.user.GetClipboardData(13)
        place = kernel.GlobalLock(ctypes.c_void_p(held)) if held else None
        words = ctypes.wstring_at(place) if place else ""
        if place:
            kernel.GlobalUnlock(ctypes.c_void_p(held))
        self.user.CloseClipboard()
        return words

    def write(self, words: str) -> None:
        for letter in words:
            self._send(0, 0, ord(letter))
            self._send(0, 2, ord(letter))
            time.sleep(0.05)
        time.sleep(0.3)


# --- the program ----------------------------------------------------------------------------------------

class Game:
    """One start of the program, by Explorer, as with two clicks."""

    def __init__(self, program: Path, desk: Desk, data: Path):
        self.program, self.desk, self.data = program, desk, data
        self.process, self.window = 0, 0
        self.opened_s = 0.0
        self.left_by = ""

    def log(self) -> str:
        path = self.data / "logs/godot.log"
        return path.read_text(encoding="utf-8", errors="replace") if path.is_file() else ""

    def running(self) -> list[int]:
        return running(self.program.name, programs())

    def start(self, limit_s: float = 90, alone: bool = True) -> bool:
        """`alone` False: a second copy on the same computer, with saves apart, as if it were another's."""
        others = set(self.running())
        began = time.monotonic()
        if alone:
            subprocess.Popen(["explorer.exe", str(self.program)])
        else:
            apart = str(self.data.parents[2])
            subprocess.Popen([str(self.program)], cwd=self.program.parent, env=dict(os.environ, APPDATA=apart, LOCALAPPDATA=apart))
        return self.appears(others, began, limit_s)

    def appears(self, others: set[int], began: float, limit_s: float) -> bool:
        while time.monotonic() < began + limit_s:
            for one in set(self.running()) - others:
                shown = [w for w in self.desk.windows(one) if w[2] == "Engine"]
                if shown:
                    self.process, self.window = one, shown[0][0]
                    self.opened_s = time.monotonic() - began
                    return True
            time.sleep(0.3)
        return False

    def until(self, words: str, limit_s: float = 60, times: int = 1) -> bool:
        end = time.monotonic() + limit_s
        while time.monotonic() < end:
            if self.log().count(words) >= times:
                return True
            time.sleep(0.3)
        return False

    def close(self) -> bool:
        """The window's X. Whether the program was there and went away by itself; `left_by` is what it was told with."""
        if self.process not in self.running():
            self.left_by = "(it was gone already) nothing"
            return False
        self.left_by = self.desk.leave(self.window)
        for _ in range(60):
            if self.process not in self.running():
                return True
            time.sleep(0.25)
        native("taskkill", "/f", "/pid", str(self.process))
        return False


def told(what: str, answer: str) -> None:
    Tell.say("LOOK", f"{what}: {answer or 'nothing'}")


def cleared(desk: Desk) -> None:
    """The desktop with nothing in front: a new Windows 11 begins behind its own questions, and the script behind its console."""
    shell("New-Item 'HKLM:\\SOFTWARE\\Policies\\Microsoft\\Windows\\OOBE' -Force | New-ItemProperty -Name DisablePrivacyExperience -Value 1 -PropertyType DWord -Force")
    told("in front of the desktop", "; ".join(sorted({f"{w[1]} ({w[2]})" for w in desk.windows() if w[1]})))
    shell("Stop-Process -Name WWAHost, WebExperienceHostApp, CloudExperienceHostBroker, UserOOBEBroker -Force -ErrorAction SilentlyContinue")
    shell("if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe; Start-Sleep 8 }")
    shell("(New-Object -ComObject Shell.Application).MinimizeAll()")
    time.sleep(3)
    desk.picture("the-desktop")


def computer() -> None:
    told("the computer", shell("(Get-CimInstance Win32_OperatingSystem | ForEach-Object { $_.Caption + ' ' + $_.Version }) + ', ' + (Get-Culture).Name + ', ' + "
                               "((Get-CimInstance Win32_VideoController).Name -join '; ') + ', sound: ' + ((Get-CimInstance Win32_SoundDevice).Name -join '; ')"))
    told("Defender", shell("Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled, SmartAppControlState, AntivirusSignatureLastUpdated | ConvertTo-Json -Compress"))
    # As a home computer has them: the check of what is downloaded, and a firewall that asks.
    shell("Set-ItemProperty 'HKLM:\\SOFTWARE\\Microsoft\\Windows\\CurrentVersion\\Explorer' SmartScreenEnabled 'Warn'")
    shell("Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True -NotifyOnListen True -DefaultInboundAction Block")
    told("the firewall", shell("Get-NetFirewallProfile | Select-Object Name, Enabled, NotifyOnListen, DefaultInboundAction | ConvertTo-Json -Compress"))


def unpack(zipped: Path, home: Path) -> Path:
    """The zip as the browser leaves it, taken out by Explorer's "Extract all"."""
    home.mkdir(parents=True)
    saved = home / zipped.name
    shutil.copy(zipped, saved)
    with open(f"{saved}:Zone.Identifier", "w", encoding="ascii") as mark:
        mark.write("[ZoneTransfer]\r\nZoneId=3\r\nHostUrl=https://example.com/\r\n")
    into = home / zipped.stem
    into.mkdir()
    shell(f"$s = New-Object -ComObject Shell.Application; $s.NameSpace({quoted(into)}).CopyHere($s.NameSpace({quoted(saved)}).Items(), 0x614)", 300)
    names = sorted(path.relative_to(into).as_posix() for path in into.rglob("*") if path.is_file())
    told("in the folder", ", ".join(names))
    programs = [path for path in into.rglob("*.exe")]
    if len(programs) != 1:
        raise SystemExit(f"FAIL the folder holds {len(programs)} programs")
    marked = Path(f"{programs[0]}:Zone.Identifier")
    told("the program is marked as downloaded", "yes" if os.path.exists(marked) else "no")
    for text in into.rglob("*.txt"):
        body = text.read_bytes()
        Tell.ask(body.startswith(b"\xef\xbb\xbf") and b"\r\n" in body, f"{text.name} reads well in Notepad")
    return programs[0]


def seen_from_outside(program: Path, desk: Desk) -> None:
    said = shell(f"(Get-Item {quoted(program)}).VersionInfo | Select-Object ProductName, FileDescription, CompanyName, FileVersion, ProductVersion, LegalCopyright | ConvertTo-Json -Compress")
    told("its properties", said)
    Tell.ask("90 Millas" in said and "Godot" not in said, "the properties name the game")
    told("its signature", shell(f"(Get-AuthenticodeSignature {quoted(program)}).Status"))
    icon = desk.logs / "icon.png"
    shell(f"Add-Type -AssemblyName System.Drawing; [System.Drawing.Icon]::ExtractAssociatedIcon({quoted(program)}).ToBitmap().Save({quoted(icon)})")
    # Windows gives a program without one its own, so whether it is the game's is for a person.
    told("its icon", "icon.png" if icon.is_file() else "it could not be read")
    shell(f"explorer.exe {quoted(program.parent)}")
    time.sleep(5)
    desk.picture("the-folder")
    shell("(New-Object -ComObject Shell.Application).Windows() | ForEach-Object { $_.Quit() }")
    for text in ("LEAME.txt", "GUIDE.txt"):
        subprocess.Popen(["notepad.exe", str(program.with_name(text))])
        time.sleep(5)
        desk.picture(f"reading-{text.removesuffix('.txt')}")
        # Windows 11's own hands the text over to another process, so it is closed by name.
        native("taskkill", "/f", "/im", "notepad.exe")


def virus(program: Path) -> None:
    scanner = "\"$env:ProgramFiles\\Windows Defender\\MpCmdRun.exe\""
    shell(f"& {scanner} -SignatureUpdate", 300)
    said = shell(f"& {scanner} -Scan -ScanType 3 -File {quoted(program.parent)} -DisableRemediation; 'exit ' + $LASTEXITCODE", 600)
    Tell.ask("exit 0" in said, "Defender finds nothing in it: " + re.sub(r"\s+", " ", said)[-300:])


def warned(game: Game) -> None:
    """The first two clicks: what Windows says of a program nobody signed, and the way through that LEAME.txt gives."""
    desk = game.desk
    opened = game.start(45)
    desk.picture("first-two-clicks")
    told("the first two clicks", f"the game opened after {game.opened_s:.1f} s, with no warning" if opened else
         "it did not open; on the screen: " + "; ".join(sorted({f"{w[1]} ({w[2]})" for w in desk.windows() if w[1]})))
    if not opened:
        more = desk.click("More info")
        desk.picture("more-info")
        began = time.monotonic()
        opened = Tell.ask(more and desk.click("Run anyway") and game.appears(set(), began, 90), '"More info" and "Run anyway" open it')
        desk.picture("run-anyway")
    if opened:
        game.close()
        shutil.rmtree(game.data, ignore_errors=True)
        return
    # The rest is still worth seeing: the mark taken off by hand, as "Unblock" in its properties does.
    desk.press("esc")
    shell(f"Unblock-File {quoted(game.program)}")


def on_every_screen(game: Game) -> None:
    """A first start on each screen: is the whole window there, its X too?"""
    desk = game.desk
    for wide, high in SCREENS:
        shell(f"Set-DisplayResolution -Width {wide} -Height {high} -Force")
        time.sleep(2)
        if desk.size() == (wide, high):
            first_start(game, f"{wide}x{high}")
        else:
            told(f"a screen of {wide}x{high}", f"this computer has none, it stays at {desk.size()}")
    # With the taskbar out of the way a larger window fits, but not its title bar.
    desk.hide_taskbar(True)
    first_start(game, "{}x{}".format(*desk.size()) + "-no-taskbar")
    desk.hide_taskbar(False)


def first_start(game: Game, screen: str) -> None:
    desk = game.desk
    shutil.rmtree(game.data, ignore_errors=True)
    if not Tell.ask(game.start(), f"it opens on {screen}"):
        desk.picture(f"no-window-{screen}")
        return
    Tell.ask(game.until("screen TITLE"), f"the title comes on {screen}")
    time.sleep(2)
    (frame, inner), free = desk.frame(game.window), desk.free()
    # The engine's whole screen is 2 px larger than the glass, and a window's edge stands 1 px outside its picture.
    whole = all(abs(a - b) <= 2 for a, b in zip(inner, (0, 0, *desk.size()))) or (
        frame[0] >= free[0] - 1 and frame[1] >= free[1] and frame[2] <= free[2] + 1 and frame[3] <= free[3] + 1
        and inner[2] - inner[0] >= 640 and inner[3] - inner[1] >= 360)
    Tell.ask(whole, f"on {screen} the whole window can be seen: {frame}, its picture {inner}, free {free}")
    desk.picture(f"first-start-{screen}")
    Tell.ask(game.close(), f"{game.left_by} closes it")


def first_evening(game: Game) -> None:
    """A person alone: a name, a run, the X in the middle of it, and the day after."""
    desk = game.desk
    shutil.rmtree(game.data, ignore_errors=True)
    if not game.start():
        return Tell.say("FAIL", "it opens for the evening")
    told("until the title", f"{game.opened_s:.1f} s to the window, " + ("the title came" if game.until("screen TITLE") else "no title"))
    told("the engine's first lines", " | ".join(line for line in game.log().splitlines()[:14] if line.strip()))
    time.sleep(1.5)
    desk.front(game.window)
    # The other language, and then back to the name.
    desk.press(*WAY["english"])
    desk.picture("in-english")
    Tell.ask('language="en"' in saved(game), "one press gives English")
    desk.write(NAME)
    desk.press("enter")
    Tell.ask(f'name="{NAME}"' in saved(game), "a name with an accent is kept")
    time.sleep(1)
    desk.picture("the-title")
    for key in WAY["alone"]:
        desk.press(key)
        time.sleep(0.7)
    if not Tell.ask(game.until("screen RUN"), "a run starts"):
        desk.picture("no-run")
        return None
    time.sleep(3)
    desk.press("d", hold_s=1.0)
    desk.picture("the-first-island")
    every = native("netstat", "-ano")
    talks = network(game.process, every)
    Tell.ask("UDP" in every and not talks, f"alone, the game talks to nobody (connections and ports: {', '.join(talks) or 'none'})")
    desk.front(game.window)
    desk.press("f11")
    time.sleep(1.5)
    desk.picture("the-whole-screen")
    desk.press("f11")
    time.sleep(1)
    Tell.ask(game.close(), f"{game.left_by} closes it in the middle of a run")
    Tell.ask("[90] closed" in game.log(), "and it says goodbye in its log")
    trip = trip_of(game.log())
    if not Tell.ask(game.start(), "it opens the day after"):
        return None
    opens_as_it_was(game, "the-day-after")
    goes_on(game, trip)
    desk.front(game.window)
    desk.press("f11")
    time.sleep(1.5)
    game.close()
    if Tell.ask(game.start(), "left on the whole screen, it opens again"):
        opens_as_it_was(game, "the-whole-screen-again")
        desk.front(game.window)
        desk.press("f11")
        time.sleep(1)
        game.close()
    return None


def goes_on(game: Game, trip: str) -> None:
    """The run of the evening before, gone on with from the title and then left with the menu's own button."""
    desk = game.desk
    desk.front(game.window)
    desk.press(*WAY["go on"])
    if not Tell.ask(game.until("screen RUN") and game.until("run: solo, seed"), '"Continue the run" opens it'):
        desk.picture("no-run-to-go-on-with")
        return
    Tell.ask(trip != "" and trip_of(game.log()) == trip, f"and it is the same run ({trip or 'the first one told of none'})")
    time.sleep(3)
    desk.picture("the-run-goes-on")
    for key in WAY["leave for later"]:
        desk.press(key)
        time.sleep(0.5)
        if key == "tab":
            desk.picture("save-and-quit")
    Tell.ask(game.until("screen TITLE", times=2), '"Save and quit" goes back to the title')
    time.sleep(2)
    desk.picture("saved-for-later")


def opens_as_it_was(game: Game, name: str) -> None:
    """abre-como-se-cerro: the window that waits is already the title's, so nothing jumps."""
    desk = game.desk
    waiting = desk.frame(game.window)[1]
    desk.picture(f"{name}-waiting")
    game.until("screen TITLE")
    time.sleep(4)
    title = desk.frame(game.window)[1]
    Tell.ask(waiting == title, f"the window waits where the title comes: {waiting}, then {title}")
    desk.picture(name)


def saved(game: Game) -> str:
    time.sleep(0.5)
    path = game.data / "settings.cfg"
    return path.read_text(encoding="utf-8") if path.is_file() else ""


def with_a_friend(game: Game, friend: Game) -> None:
    """Hosting: what Windows asks, the invitation, and a friend who pastes it into a copy of their own."""
    desk = game.desk
    if not game.start():
        return Tell.say("FAIL", "it opens to host")
    game.until("screen TITLE")
    time.sleep(4)
    desk.front(game.window)
    # From "Seguir el viaje", which has the focus the day after.
    desk.press(*WAY["host"])
    time.sleep(4)
    desk.picture("hosting")
    Tell.ask("screen LOBBY" in game.log(), "it hosts")
    told("on the screen as it hosts", "; ".join(sorted({f"{w[1]} ({w[2]})" for w in desk.windows() if w[1]})))
    told("ports", ", ".join(network(game.process, native("netstat", "-ano"))))
    if any(w[2] == ASKS for w in desk.windows()):
        # Windows hides the inside of this window from other programs, so the mouse goes where the picture has "Allow".
        left, top, right, bottom = desk.free()
        desk.mouse((left + right) // 2 + ALLOW[0], (top + bottom) // 2 + ALLOW[1])
        gone = time.monotonic() + 30
        while time.monotonic() < gone and any(w[2] == ASKS for w in desk.windows()):
            time.sleep(1)
        desk.picture("allowed")
        # Windows names its rules after the program's file, or after its own name.
        rules = "".join(native("netsh", "advfirewall", "firewall", "show", "rule", f"name={name}") for name in (game.program.name.lower(), "90 Millas"))
        told("the firewall's rules for it", " ".join(rules.split()))
        # "Cancel" writes rules too, that block.
        Tell.ask("Allow" in rules and "Block" not in rules, '"Allow" answers what Windows asks about the network')
        desk.front(game.window)
    desk.press(*WAY["copy the invitation"])
    time.sleep(1)
    invitation = desk.clipboard()
    told("the invitation", invitation.replace("\r", "").replace("\n", " / "))
    Tell.ask(re.search(r"\d+\.\d+\.\d+\.\d+", invitation) is not None, "one press copies an invitation with the address")
    if Tell.ask(friend.start(alone=False), "the friend opens theirs"):
        friend.until("[90] ")
        time.sleep(2)
        desk.front(friend.window)
        desk.write("Dayana")
        desk.press("enter")
        friend.until("screen TITLE")
        time.sleep(1.5)
        desk.press(*WAY["join"])
        time.sleep(1)
        desk.press(*WAY["paste"])
        desk.picture("the-invitation-pasted")
        desk.press(*WAY["connect"])
        Tell.ask(friend.until("screen LOBBY", 20), "the friend comes in with the invitation")
        time.sleep(1.5)
        desk.picture("the-friend-is-in")
        desk.front(game.window)
        # From the invitation, by Tab, one button after another: "down" jumps to whichever is nearest the middle.
        desk.press(*WAY["start together"])
        Tell.ask(game.until("screen RUN", 60) and friend.until("screen RUN", 60), "both start the trip")
        time.sleep(4)
        desk.picture("two-on-the-island")
        Tell.ask(friend.close() and "[90] closed" in friend.log(), f"{friend.left_by} closes the friend's")
        time.sleep(3)
        desk.front(game.window)
        desk.picture("the-friend-left")
    game.close()
    return None


def left_behind(game: Game, before: set[str]) -> None:
    """What stays after the folder is thrown away."""
    began = time.monotonic()
    while game.program.exists() and time.monotonic() < began + 60:
        # A slow computer lets go of a program some seconds after it closes.
        shutil.rmtree(game.program.parents[1], ignore_errors=True)
        time.sleep(1)
    Tell.ask(not game.program.exists(), f"the folder goes to the bin with nothing holding it (after {time.monotonic() - began:.0f} s)")
    here = [(path.relative_to(game.data).as_posix(), path.stat().st_size) for path in game.data.rglob("*") if path.is_file()]
    told("what stays in " + str(game.data), f"{sum(size for _name, size in here) / 1e6:.1f} MB: " + ", ".join(f"{name} {size}" for name, size in sorted(here)))
    told("new folders elsewhere", ", ".join(sorted(folders() - before)))


def folders() -> set[str]:
    found = set()
    for place in ("APPDATA", "LOCALAPPDATA"):
        root = Path(os.environ[place])
        found |= {str(one) for pattern in ("*", "*/*") for one in root.glob(pattern) if one.is_dir()}
    documents = Path(os.environ["USERPROFILE"])
    return found | {str(one) for one in documents.glob("*") if one.is_dir()}


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Open the Windows zip as a stranger would.")
    parser.add_argument("zip", type=Path)
    parser.add_argument("--logs", type=Path, default=Path(__file__).resolve().parents[2] / "build/stranger")
    asked = parser.parse_args(argv)
    if sys.platform != "win32":
        parser.error("this one is for Windows")
    # What Windows says has letters that its own console page has not.
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
    asked.logs.mkdir(parents=True, exist_ok=True)
    desk = Desk(asked.logs)
    data = Path(os.environ["APPDATA"]) / SAVES
    before = folders()
    cleared(desk)
    computer()
    program = unpack(asked.zip.resolve(), Path(os.environ["USERPROFILE"]) / "Downloads" / PERSON)
    game = Game(program, desk, data)
    seen_from_outside(program, desk)
    virus(program)
    warned(game)
    on_every_screen(game)
    first_evening(game)
    elsewhere = asked.logs.resolve() / "friend"
    elsewhere.mkdir(exist_ok=True)
    with_a_friend(game, Game(program, desk, elsewhere / SAVES))
    shutil.copy(data / "logs/godot.log", asked.logs / "last.log")
    left_behind(game, before)
    print(json.dumps({"fails": Tell.fails, "pictures": desk.count}))
    return 1 if Tell.fails else 0


if __name__ == "__main__":
    sys.exit(main())
