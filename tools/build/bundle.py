"""What is inside an App Bundle for Google Play (OpenSpec change para-la-tienda).

    python3 -I tools/build/bundle.py build/90-millas-<version>-android-store.aab

No phone opens a bundle, so nothing here can play it. This reads what Google will read, and build.py refuses a
bundle with something wrong in it: Gradle joins the manifests of the libraries it adds, and one of them may ask
for a permission that the game does not need and the listing says it does not ask.
"""
import struct
import sys
import zipfile
from pathlib import Path

LIBRARY = "libgodot_android.so"
PERMISSIONS = {"android.permission.INTERNET", "android.permission.VIBRATE"}
# Google Play takes no program whose libraries cannot live in memory pages of 16 KB.
PAGE = 16384
# Google Play's limit for what a phone downloads; the bundle holds more than that, both machines.
MOST_MB = 200
# Primitive.boolean_value.
BOOLEAN = 8
# Primitive.color_argb8_value and color_rgb8_value.
COLOUR_ARGB, COLOUR_RGB = 9, 10


def fields(data: bytes):
    """(number, value) of each field of a protobuf message: an int, or the bytes of what is inside."""
    at = 0

    def number() -> int:
        nonlocal at
        value = shift = 0
        while True:
            byte = data[at]
            at += 1
            value |= (byte & 127) << shift
            shift += 7
            if byte < 128:
                return value

    while at < len(data):
        key = number()
        kind = key & 7
        if kind == 0:
            yield key >> 3, number()
            continue
        size = {1: 8, 5: 4}.get(kind) or number()
        yield key >> 3, data[at:at + size]
        at += size


def _written(attribute: dict[int, bytes | int]) -> str:
    """An attribute's words, or the number or yes-or-no that aapt2 made of them (Item.prim, Primitive)."""
    if attribute.get(3):
        return attribute[3].decode()
    primitive = dict(fields(dict(fields(attribute.get(6, b""))).get(7, b"")))
    for number, value in primitive.items():
        return str(bool(value)).lower() if number == BOOLEAN else str(value)
    return ""


def manifest(data: bytes) -> list[tuple[str, dict[str, str]]]:
    """Every element of a bundle's AndroidManifest.xml, in order, with its attributes (aapt2's Resources.proto: XmlNode)."""
    found = []
    for number, element in fields(data):
        if number != 1:
            continue
        name, attributes, children = "", {}, []
        for part, value in fields(element):
            if part == 3:
                name = value.decode()
            elif part == 4:
                said = dict(fields(value))
                attributes[said.get(2, b"").decode()] = _written(said)
            elif part == 5:
                children += manifest(value)
        found += [(name, attributes), *children]
    return found


def _inside(data: bytes | int, *way: int) -> list[bytes | int]:
    """What stands at the end of `way`, a field's number inside another's, however many times each is there."""
    found = [data]
    for wanted in way:
        found = [value for held in found if isinstance(held, bytes) for number, value in fields(held) if number == wanted]
    return found


def grounds(resources: bytes) -> list[str]:
    """What each style says a phone shows from the tap on the icon until the game draws (sin-un-salto): a colour as
    "#ff081f3d", or the name of somebody else's (aapt2's Resources.proto: ResourceTable, Style.Entry, Item)."""
    said = []
    # package, type, entry, config_value, value, compound_value, style, entry
    for entry in _inside(resources, 2, 3, 3, 6, 2, 5, 2, 3):
        if not any(isinstance(name, bytes) and name.endswith(b"windowSplashScreenBackground") for name in _inside(entry, 3, 3)):
            continue
        colours = [f"#{value | (0xFF000000 if number == COLOUR_RGB else 0):08x}" for prim in _inside(entry, 4, 7)
                   for number, value in fields(prim) if number in (COLOUR_ARGB, COLOUR_RGB)]
        said += colours or [name.decode() for name in _inside(entry, 4, 1, 3)] or ["nothing"]
    return said


def page_of(library: bytes) -> int:
    """The smallest page the parts of an ELF library are laid out for."""
    wide = library[4] == 2
    start, size, count = (struct.unpack_from("<Q", library, 32)[0], *struct.unpack_from("<HH", library, 54)) if wide else (
        struct.unpack_from("<I", library, 28)[0], *struct.unpack_from("<HH", library, 42))
    parts = [start + i * size for i in range(count)]
    return min(struct.unpack_from("<Q", library, at + 48)[0] if wide else struct.unpack_from("<I", library, at + 28)[0]
               for at in parts if struct.unpack_from("<I", library, at)[0] == 1)


def faults(path: Path, package: str, version: str, code: int, machines: tuple[str, ...]) -> list[str]:
    """What Google Play would refuse, or the listing would say wrong."""
    with zipfile.ZipFile(path) as bundle:
        names = set(bundle.namelist())
        missing = [name for name in ("BundleConfig.pb", "base/manifest/AndroidManifest.xml", "base/dex/classes.dex") if name not in names]
        missing += [f"base/lib/{machine}/{LIBRARY}" for machine in machines if f"base/lib/{machine}/{LIBRARY}" not in names]
        if missing:
            return [f"it has no {name}" for name in missing]
        found = []
        inside = {name.split("/")[2] for name in names if name.startswith("base/lib/")}
        if inside != set(machines):
            found.append(f"it is for {', '.join(sorted(inside))} and not for {', '.join(sorted(machines))}")
        for name in sorted(names):
            # Only phones of 64 bits have pages of 16 KB.
            if name.startswith("base/lib/arm64-v8a/") and page_of(bundle.read(name)) < PAGE:
                found.append(f"{name} does not fit pages of 16 KB")
        if not any(name.startswith("META-INF/") and name.endswith((".RSA", ".EC", ".DSA")) for name in names):
            found.append("nobody signed it")
        elements = manifest(bundle.read("base/manifest/AndroidManifest.xml"))
    said = next(attributes for name, attributes in elements if name == "manifest")
    for name, wanted in (("package", package), ("versionName", version), ("versionCode", str(code))):
        if said.get(name) != wanted:
            found.append(f"its {name} is {said.get(name)} and not {wanted}")
    asked = {attributes.get("name", "") for name, attributes in elements if name.startswith("uses-permission")}
    # A library's own mark, that nobody else can use, is named after the package and asks a player for nothing.
    asked = {name for name in asked if not name.startswith(f"{package}.")}
    if asked != PERMISSIONS:
        found.append(f"it asks for {', '.join(sorted(asked)) or 'no permission'}")
    if any(attributes.get("debuggable") == "true" for name, attributes in elements if name == "application"):
        found.append("it is a debug copy")
    if path.stat().st_size > MOST_MB * 1e6:
        found.append(f"it weighs {path.stat().st_size / 1e6:.0f} MB, and Google takes {MOST_MB}")
    return found


def main() -> int:
    with zipfile.ZipFile(sys.argv[1]) as bundle:
        for name, attributes in manifest(bundle.read("base/manifest/AndroidManifest.xml")):
            print(name, " ".join(f"{key}={value}" for key, value in attributes.items()))
        print("it opens on", ", ".join(grounds(bundle.read("base/resources.pb"))) or "the phone's own ground")
        for entry in sorted(bundle.infolist(), key=lambda entry: -entry.compress_size)[:12]:
            print(f"{entry.compress_size / 1e6:7.2f} MB  {entry.filename}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
