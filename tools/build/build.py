"""Makes the copy of the game to hand to a friend (OpenSpec change el-paquete).

    python3 -I tools/build/build.py --godot godot

writes build/90-millas-<version>-windows.zip: one folder with the program (nothing to install, no
Godot needed), LEAME.txt and the licences. It builds the last commit, never the files being edited,
from a copy of it, so the checkout is left alone.

The version is the project's own number and how many commits led to the one built, "0.1.863": the same
commit gives the same version on any machine and nobody raises it by hand. A commit that is not on
main also names itself, "0.1.863-1a2b3c4".

Two builds play together only when they are the same one, unless the newer names the older (OpenSpec
change nos-entendemos): --meets 0.1.863 lets this build play with that release. Name only a release that
was played with this build, each hosting once: check.py new.zip --with old.zip.

Needs git with the whole history and Godot's export templates of the same version, where
the editor installs them (Editor > Manage Export Templates).
"""
import argparse
import io
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
NAME = "90 Millas"
PROGRAMS = {"windows": ("Windows", f"{NAME}.exe"), "linux": ("Linux", "90-millas.x86_64")}
VERSION_LINE = re.compile(r'^config/version="([^"]*)"$', re.M)
BUILD_VERSION = re.compile(r"\d+\.\d+\.\d+(-[0-9a-f]{7})?")
# NetVersion.MAX_MEETS: the most releases a copy tells the other.
MAX_MEETS = 64
ERROR_LINE = re.compile(r"^(ERROR|SCRIPT ERROR):", re.M)
COLOUR = re.compile(r"\x1b\[[0-9;]*m")
FIXED_TIME = (2026, 1, 1, 0, 0, 0)


class BuildError(Exception):
    pass


def git(*args: str, root: Path = ROOT, binary: bool = False):
    done = subprocess.run(["git", *args], cwd=root, capture_output=True, check=False)
    if done.returncode != 0:
        raise BuildError(f"git {args[0]}: {done.stderr.decode(errors='replace').strip()}")
    return done.stdout if binary else done.stdout.decode().strip()


def version_of(base: str, commits: int, on_main: bool, commit: str) -> str:
    """The version a build shows: the project's number, the commit count, and the commit off main."""
    return f"{base}.{commits}" + ("" if on_main else f"-{commit[:7]}")


def windows_version(version: str) -> str:
    """The four numbers Windows shows in the file's properties."""
    numbers = [str(int(n)) for n in re.findall(r"\d+", version.split("-")[0])][:4]
    return ".".join(numbers + ["0"] * (4 - len(numbers)))


def base_version(project: str) -> str:
    found = VERSION_LINE.search(project)
    if found is None:
        raise BuildError("game/project.godot has no config/version")
    return found.group(1)


def with_version(project: str, version: str) -> str:
    base_version(project)
    return VERSION_LINE.sub(lambda _line: f'config/version="{version}"', project)


def with_meets(project: str, releases: list[str]) -> str:
    """The project with the older releases this build may meet (NetVersion.MEETS_SETTING), newest first."""
    wrong = [name for name in releases if not BUILD_VERSION.fullmatch(name)]
    if wrong or len(releases) > MAX_MEETS:
        raise BuildError(f"--meets takes the versions of at most {MAX_MEETS} builds, like 0.1.863: {', '.join(wrong) or len(releases)}")
    if not releases:
        return project
    base_version(project)
    named = ", ".join(f'"{name}"' for name in releases)
    return VERSION_LINE.sub(lambda line: f"{line.group(0)}\nconfig/meets=PackedStringArray({named})", project)


def presets_with_version(presets: str, version: str) -> str:
    numbers = windows_version(version)
    done, times = re.subn(r'^(application/(?:file|product)_version)="[^"]*"$', rf'\1="{numbers}"', presets, flags=re.M)
    if times != 2:
        raise BuildError("game/export_presets.cfg has no file_version and product_version")
    return done


def commit_version(ref: str, root: Path = ROOT) -> tuple[str, str]:
    """(version, commit) of `ref`."""
    if git("rev-parse", "--is-shallow-repository", root=root) == "true":
        raise BuildError("this checkout has only part of the history, so its commits cannot be counted: git fetch --unshallow")
    commit = git("rev-parse", "--verify", f"{ref}^{{commit}}", root=root)
    commits = int(git("rev-list", "--count", commit, root=root))
    mains = [name for name in ("origin/main", "main") if subprocess.run(
        ["git", "merge-base", "--is-ancestor", commit, name], cwd=root, capture_output=True, check=False).returncode == 0]
    project = git("show", f"{commit}:game/project.godot", root=root)
    return version_of(base_version(project), commits, bool(mains), commit), commit


def readme(version: str, commit: str) -> str:
    text = (Path(__file__).parent / "LEAME.txt").read_text(encoding="utf-8")
    return text.replace("{version}", version).replace("{commit}", commit[:10])


def licence_files(game: Path) -> dict[str, str]:
    """The third-party licences a copy handed out must carry, by the name they get in the zip."""
    found: dict[str, str] = {}
    for path in sorted((game / "assets").rglob("*.txt")):
        inside = path.relative_to(game / "assets").as_posix()
        if path.name == "License.txt" or path.name.endswith("-OFL.txt"):
            found[inside.replace("/", " - ")] = path.read_text(encoding="utf-8")
    found["CREDITS.md"] = (game / "assets/CREDITS.md").read_text(encoding="utf-8")
    return found


def pack(target: Path, folder: str, program: Path, texts: dict[str, str]) -> None:
    """One folder in one zip. Text gets Windows line ends and a mark Notepad reads as UTF-8."""
    with zipfile.ZipFile(target, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as made:
        entry = zipfile.ZipInfo(f"{folder}/{program.name}", FIXED_TIME)
        entry.external_attr = 0o755 << 16
        entry.compress_type = zipfile.ZIP_DEFLATED
        made.writestr(entry, program.read_bytes())
        for name, text in texts.items():
            entry = zipfile.ZipInfo(f"{folder}/{name}", FIXED_TIME)
            entry.external_attr = 0o644 << 16
            entry.compress_type = zipfile.ZIP_DEFLATED
            made.writestr(entry, text.replace("\r\n", "\n").replace("\n", "\r\n").encode("utf-8-sig"))


def run_godot(godot: str, args: list[str], folder: Path, step: str, strict: bool = True, minutes: int = 10) -> str:
    done = subprocess.run([godot, "--headless", *args], cwd=folder, capture_output=True, check=False, timeout=minutes * 60)
    said = COLOUR.sub("", (done.stdout + done.stderr).decode("utf-8", errors="replace"))
    if strict and (done.returncode != 0 or ERROR_LINE.search(said)):
        errors = "\n".join(line for line in said.splitlines() if "ERROR" in line)[:4000] or said[-2000:]
        raise BuildError(f"{step} failed (exit {done.returncode}):\n{errors}")
    return said


def build(godot: str, ref: str, out: Path, targets: list[str], meets: list[str]) -> list[Path]:
    version, commit = commit_version(ref)
    print(f"{NAME} {version} ({commit[:10]})" + (f", meets {', '.join(meets)}" if meets else ""), flush=True)
    out.mkdir(parents=True, exist_ok=True)
    made: list[Path] = []
    with tempfile.TemporaryDirectory(prefix="90-millas-") as held:
        folder = Path(held)
        with tarfile.open(fileobj=io.BytesIO(git("archive", "--format=tar", commit, "game", binary=True))) as copy:
            copy.extractall(folder, filter="data")
        game = folder / "game"
        project = game / "project.godot"
        named = with_meets(with_version(project.read_text(encoding="utf-8"), version), meets)
        project.write_text(named, encoding="utf-8", newline="\n")
        presets = game / "export_presets.cfg"
        presets.write_text(presets_with_version(presets.read_text(encoding="utf-8"), version), encoding="utf-8", newline="\n")
        # The first import of a fresh copy always prints load errors (CLAUDE.md, Testing); the second is clean.
        run_godot(godot, ["--path", "game", "--import"], folder, "the first import", strict=False)
        run_godot(godot, ["--path", "game", "--import"], folder, "the import")
        shutil.copy(Path(__file__).parent / "engine_licence.gd", folder)
        run_godot(godot, ["--path", "game", "-s", str(folder / "engine_licence.gd"), "--", str(folder / "godot.txt")], folder, "Godot's licence")
        texts = {"LEAME.txt": readme(version, commit), "LICENCIAS/Godot Engine.txt": (folder / "godot.txt").read_text(encoding="utf-8")}
        texts |= {f"LICENCIAS/{name}": text for name, text in licence_files(game).items()}
        for target in targets:
            preset, file = PROGRAMS[target]
            program = folder / target / file
            program.parent.mkdir()
            run_godot(godot, ["--path", "game", "--export-release", preset, str(program)], folder, f"the {preset} export")
            if not program.is_file():
                raise BuildError(f"the {preset} export wrote no program")
            zipped = out / f"90-millas-{version}-{target}.zip"
            pack(zipped, f"{NAME} {version}", program, texts)
            print(f"{zipped} ({zipped.stat().st_size / 1e6:.0f} MB)", flush=True)
            made.append(zipped)
    return made


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Make the copy of the game to hand to a friend.")
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="the Godot editor (default: $GODOT, or godot)")
    parser.add_argument("--ref", default="HEAD", help="the commit to build (default: HEAD)")
    parser.add_argument("--out", type=Path, default=ROOT / "build", help="the folder for the zips (default: build/)")
    parser.add_argument("--for", dest="targets", action="append", choices=sorted(PROGRAMS), help="windows (the default) or linux; may be given twice")
    parser.add_argument("--meets", action="append", default=[], help="an older release this build may play with, newest first; may be given again")
    asked = parser.parse_args(argv)
    try:
        build(asked.godot, asked.ref, asked.out, asked.targets or ["windows"], asked.meets)
    except (BuildError, subprocess.TimeoutExpired) as error:
        print(f"build: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
