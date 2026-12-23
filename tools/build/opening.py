"""The colour an Android copy opens on (OpenSpec change sin-un-salto).

From the tap on the icon to the game's first picture Android shows the icon on a ground of one colour, and it is
the copy that says which. Godot writes the preset's splash_screen/background_color only where Gradle makes the
copy, as the store's bundle is made. Its ready-made template asks for the phone's own ground: a phone in its light
colours shows a white sheet for the seconds the game takes, and then the night of the title.

So build.py exports from a copy of the template in which every style that names that ground names the colour of the
preset. Only the colour is written over what was there, in the same place and as long, so nothing else of the
template moves.

Standard library only.
"""
import os
import re
import struct
import sys
import zipfile
from pathlib import Path

TABLE = "resources.arsc"
# android:windowSplashScreenBackground, Android 12's own, and the name the library for the older ones gives it.
OF_ANDROID = 0x0101062C
OF_THE_LIBRARY = "windowSplashScreenBackground"
STRINGS, PACKAGE, TYPE = 0x0001, 0x0200, 0x0201
NO_ENTRY = 0xFFFFFFFF
COLOUR = 0x1C
PRESET_COLOUR = re.compile(r"^splash_screen/background_color=Color\(([\d., ]+)\)$", re.M)


class OpeningError(Exception):
    pass


def colour_of(presets: str) -> int:
    """The preset's ground as Android writes a colour: 0xAARRGGBB."""
    found = PRESET_COLOUR.search(presets)
    if found is None:
        raise OpeningError("game/export_presets.cfg has no splash_screen/background_color")
    red, green, blue, alpha = (round(float(part) * 255) for part in found.group(1).split(","))
    return alpha << 24 | red << 16 | green << 8 | blue


def templates(version: str) -> Path:
    """Where the editor keeps the templates of `godot --version`."""
    if sys.platform == "win32":
        kept = Path(os.environ["APPDATA"]) / "Godot"
    elif sys.platform == "darwin":
        kept = Path.home() / "Library/Application Support/Godot"
    else:
        kept = Path(os.environ.get("XDG_DATA_HOME") or Path.home() / ".local/share") / "godot"
    # 4.7.2.stable.official.ed1daf0bf
    return kept / "export_templates" / re.split(r"\.(?:official|custom_build)", version.strip())[0]


def _length(table: bytes, at: int, wide: bool) -> tuple[int, int]:
    """(a string's length, where what follows it starts)."""
    size = 2 if wide else 1
    first = int.from_bytes(table[at:at + size], "little")
    top = 1 << (8 * size - 1)
    if first & top == 0:
        return first, at + size
    return (first & (top - 1)) << (8 * size) | int.from_bytes(table[at + size:at + 2 * size], "little"), at + 2 * size


def _strings(table: bytes, at: int) -> list[str]:
    _kind, header, _size, count, _styles, flags, start, _more = struct.unpack_from("<HHIIIIII", table, at)
    found = []
    for index in range(count):
        here = at + start + struct.unpack_from("<I", table, at + header + 4 * index)[0]
        if flags & 0x100:
            _letters, here = _length(table, here, False)
            long, here = _length(table, here, False)
            found.append(table[here:here + long].decode("utf-8", "replace"))
        else:
            long, here = _length(table, here, True)
            found.append(table[here:here + 2 * long].decode("utf-16-le", "replace"))
    return found


def _chunks(table: bytes, at: int, end: int) -> list[tuple[int, int, int, int]]:
    """(kind, where it starts, how long its header is, where it ends) of each part of the table."""
    found = []
    while at < end:
        kind, header, size = struct.unpack_from("<HHI", table, at)
        if size < 8 or at + size > end:
            raise OpeningError("the template's table of resources is not one this knows")
        found.append((kind, at, header, at + size))
        at += size
    return found


def _entries(table: bytes, at: int, header: int) -> list[tuple[int, int]]:
    """(number, where it is) of each thing a type of resource holds."""
    flags = table[at + 9]
    count, start = struct.unpack_from("<II", table, at + 12)
    found = []
    for place in range(count):
        if flags & 1:
            number, short = struct.unpack_from("<HH", table, at + header + 4 * place)
            offset = short * 4
        elif flags & 2:
            short = struct.unpack_from("<H", table, at + header + 2 * place)[0]
            number, offset = place, NO_ENTRY if short == 0xFFFF else short * 4
        else:
            number, offset = place, struct.unpack_from("<I", table, at + header + 4 * place)[0]
        if offset != NO_ENTRY:
            found.append((number, at + start + offset))
    return found


def grounds(table: bytes) -> list[int]:
    """Where each style of the table says what the ground is."""
    found = []
    for kind, at, header, end in _chunks(table, struct.unpack_from("<H", table, 2)[0], len(table)):
        if kind != PACKAGE:
            continue
        package = struct.unpack_from("<I", table, at + 8)[0]
        type_names, _last, key_names = struct.unpack_from("<III", table, at + 268)
        types = _strings(table, at + type_names)
        keys = _strings(table, at + key_names)
        names = {OF_ANDROID}
        parts = [part for part in _chunks(table, at + header, end) if part[0] == TYPE]
        for _kind, start, long, _end in parts:
            number = table[start + 8]
            if types[number - 1] == "attr":
                names |= {package << 24 | number << 16 | entry for entry, here in _entries(table, start, long)
                        if keys[struct.unpack_from("<I", table, here + 4)[0]] == OF_THE_LIBRARY}
        for _kind, start, long, _end in parts:
            if types[table[start + 8] - 1] != "style":
                continue
            for _entry, here in _entries(table, start, long):
                size, flags = struct.unpack_from("<HH", table, here)
                if flags & 1:
                    first = here + size
                    items = struct.unpack_from("<I", table, here + 12)[0]
                    found += [item for item in range(first, first + 12 * items, 12) if struct.unpack_from("<I", table, item)[0] in names]
    return found


def with_ground(table: bytes, colour: int) -> bytes:
    """The table with `colour` wherever a style names the ground, but where it only passes on another's."""
    made = bytearray(table)
    written = 0
    for item in grounds(table):
        _name, _size, _zero, kind, value = struct.unpack_from("<IHBBI", table, item)
        # ?attr of its own package: the library's style hands Android what the other one says.
        if kind == 2 and value >> 24 != 1:
            continue
        struct.pack_into("<BI", made, item + 7, COLOUR, colour)
        written += 1
    if written == 0:
        raise OpeningError("no style of the template names the ground it opens on")
    return bytes(made)


def template_with_ground(template: Path, made: Path, colour: int) -> Path:
    """A copy of Godot's `template` that opens on `colour`. Godot packs and signs what it exports from it."""
    if not template.is_file():
        raise OpeningError(f"there is no {template}: install Godot's export templates of this version")
    with zipfile.ZipFile(template) as held, zipfile.ZipFile(made, "w") as copy:
        for entry in held.infolist():
            data = held.read(entry)
            copy.writestr(entry, with_ground(data, colour) if entry.filename == TABLE else data, compress_type=entry.compress_type)
    return made
