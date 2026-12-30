"""Makes the copy of the game to hand to a friend (OpenSpec change el-paquete).

    python3 -I tools/build/build.py --godot godot
    python3 -I tools/build/build.py --for android

writes build/90-millas-<version>-windows.zip: one folder with the program (nothing to install, no
Godot needed), LEAME.txt, the player's guide in each language, LICENCIA.txt (what a player may do with it) and other people's licences. It builds the last commit, never the files being edited,
from a copy of it, so the checkout is left alone.

The version is the project's own number and how many commits led to the one built, "0.1.863": the same
commit gives the same version on any machine and nobody raises it by hand. A commit that is not on
main also names itself, "0.1.863-1a2b3c4". A fix to v1 is made on a branch named v1 that leaves from the
commit players have (el-remiendo), and its builds are named like main's.

Two builds play together only when they are the same one, unless the newer names the older (OpenSpec
change nos-entendemos): --meets 0.1.863 lets this build play with that release. Name only a release that
was played with this build, each hosting once: check.py new.zip --with old.zip. A release of another series
(la-serie: it deals other islands for the same number) is refused.

Beside the zip it leaves build/90-millas-<version>-serie.txt, the card of what the commit deals (serie.py), and says
how it compares with the card of the last release.

--ref takes a version too, so --ref 0.1.863 makes that release again, and --which 0.1.863 only says which
commit it was made of: what to look for when a player's report names its version.

--for android writes build/90-millas-<version>-android.apk instead, for a phone (con-los-dedos). It
asks for more: ANDROID_HOME with platform-tools and build-tools, JAVA_HOME, and the key that signs it in
GODOT_ANDROID_KEYSTORE_RELEASE_PATH, _USER and _PASSWORD. A phone takes a new copy over the old one only
when the same key signed both and the new one is of a later commit of main, so keep the key, and keep it out of the repository. --trial makes a copy
that says how fast it goes at the top of the screen; a tap there changes between 60 and 30 pictures a
second. --debug makes a slower one that also writes the game's own errors: a release copy goes on in
silence after one, or just closes. --for android-32 is the same copy for a phone whose Android is of 32
bits, as many cheap and old ones are: those refuse the other one. --for android-emulator is that debug copy for the emulator of a
computer (tools/build/check_android.py), and --for android-measure the one that runs as fast as a player's
(tools/build/measure_android.py).

--for android-store writes the App Bundle Google Play asks for, build/90-millas-<version>-android-store.aab
(OpenSpec change para-la-tienda): both kinds of phone in one file, of which Google gives each phone its
part. No phone opens it by itself. Godot makes it with Gradle, which fetches about 1 GB of Google's tools the
first time, and with android_source.zip among the export templates; the key it is signed with is the
upload key (docs/release/android.md). GitHub makes it too: Actions > "Android for the store".

Needs git with the whole history and Godot's export templates of the same version, where
the editor installs them (Editor > Manage Export Templates).
"""
import argparse
import bisect
import io
import os
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile
import textwrap
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bundle  # noqa: E402
import opening  # noqa: E402
import serie  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
NAME = "90 Millas"
# Where the copies for players are made: main, and the branch where the released v1 is mended (el-remiendo).
# v1 comes first: main may keep commits from before its number went up that say what a fix of v1 says.
LINES = ("v1", "main")
PROGRAMS = {
    "windows": ("Windows", f"{NAME}.exe"),
    "linux": ("Linux", "90-millas.x86_64"),
    "android": ("Android", "90-millas.apk"),
    "android-32": ("Android", "90-millas.apk"),
    "android-emulator": ("Android", "90-millas.apk"),
    "android-measure": ("Android", "90-millas.apk"),
    "android-store": ("Android", "90-millas.aab"),
}
# What each Android copy runs on; the preset itself is for a phone.
ANDROID_MACHINES = {
    "android": ("arm64-v8a",),
    "android-32": ("armeabi-v7a",),
    "android-emulator": ("x86_64",),
    "android-measure": ("x86_64",),
    "android-store": ("arm64-v8a", "armeabi-v7a"),
}
# PhoneFrame.TRIAL_FEATURE.
TRIAL_FEATURE = "phone_trial"
ANDROID_NEEDS = ["ANDROID_HOME", "JAVA_HOME", *(f"GODOT_ANDROID_KEYSTORE_RELEASE_{part}" for part in ("PATH", "USER", "PASSWORD"))]
VERSION_LINE = re.compile(r'^config/version="([^"]*)"$', re.M)
BUILD_VERSION = re.compile(r"\d+\.\d+\.\d+(-[0-9a-f]{7})?")
# NetVersion.MAX_MEETS: the most releases a copy tells the other.
MAX_MEETS = 64
ERROR_LINE = re.compile(r"^(ERROR|SCRIPT ERROR):", re.M)
COLOUR = re.compile(r"\x1b\[[0-9;]*m")
FIXED_TIME = (2026, 1, 1, 0, 0, 0)
# The player's guide in each language: its name in the zip and its source in docs/release.
GUIDES = {"GUIA.txt": "guide.es.md", "GUIDE.txt": "guide.en.md"}
GUIDE_COLUMNS = 92
# What only the engine can write: the script that writes it and the name it gets in the zip.
WRITTEN_BY_THE_GAME = {"credits_text.gd": "CREDITOS.txt", "engine_licence.gd": "Godot Engine.txt"}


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


def android_presets(presets: str, version: str, code: int, target: str, trial: bool, template: Path | None = None) -> str:
    """The presets with the Android one's version, the machines of `target`, whether it is a copy to try and the
    `template` that Godot makes it from when it is not its own."""
    head, found, mine = presets.partition('name="Android"')
    if not found:
        raise BuildError("game/export_presets.cfg has no Android preset")
    changes = {"version/code": str(code), "version/name": f'"{version}"'}
    changes |= {f"architectures/{name}": str(name in ANDROID_MACHINES[target]).lower() for name in ("armeabi-v7a", "arm64-v8a", "x86", "x86_64")}
    # Godot makes a bundle only with Gradle; an APK does not need it.
    store = target == "android-store"
    changes |= {"gradle_build/use_gradle_build": str(store).lower(), "gradle_build/export_format": str(int(store))}
    if template is not None:
        changes |= {f"custom_template/{kind}": f'"{template.as_posix()}"' for kind in ("debug", "release")}
    if trial:
        changes["custom_features"] = f'"{TRIAL_FEATURE}"'
    for key, value in changes.items():
        mine, times = re.subn(rf"^{re.escape(key)}=.*$", lambda _line: f"{key}={value}", mine, flags=re.M)
        if times != 1:
            raise BuildError(f"the Android preset has no {key}")
    return head + found + mine


def package_of(presets: str) -> str:
    """The name Android knows the game by."""
    return re.search(r'^package/unique_name="(.+)"$', presets, re.M).group(1)


def with_phone_textures(project: str) -> str:
    """Godot exports for Android only a project that imports a phone's textures. Only the copy does: the
    game has none, and in the checkout the setting would make every import slower."""
    line = "textures/vram_compression/import_etc2_astc=true"
    if "\n[rendering]\n" in project:
        return project.replace("\n[rendering]\n", f"\n[rendering]\n\n{line}\n", 1)
    return f"{project.rstrip()}\n\n[rendering]\n\n{line}\n"


def without_editor_plugins(project: str) -> str:
    """No copy carries the test plugin, so none names it. It also asks GitHub for its newest version when an editor
    stays open, and Gradle keeps it open for minutes: a refused answer is an error, and an error stops the build."""
    return re.sub(r"^\[editor_plugins\]\n.*?(?=^\[|\Z)", "", project, flags=re.M | re.S)


def android_settings(folder: Path) -> dict[str, str]:
    """An environment where the editor knows this machine's Android tools; its own settings are left alone."""
    missing = [name for name in ANDROID_NEEDS if not os.environ.get(name)]
    if missing:
        raise BuildError(f"an Android copy needs {', '.join(missing)} set (see tools/build/build.py)")
    kept = folder / "config/godot"
    kept.mkdir(parents=True, exist_ok=True)
    (kept / "editor_settings-4.7.tres").write_text(
        '[gd_resource type="EditorSettings" format=3]\n\n[resource]\n'
        f'export/android/android_sdk_path = "{Path(os.environ["ANDROID_HOME"]).as_posix()}"\n'
        f'export/android/java_sdk_path = "{Path(os.environ["JAVA_HOME"]).as_posix()}"\n', encoding="utf-8")
    # The same key for a debug copy: a phone takes either over the other and keeps its run.
    debug = {name.replace("RELEASE", "DEBUG"): os.environ[name] for name in ANDROID_NEEDS if "KEYSTORE" in name}
    return os.environ | debug | {"XDG_CONFIG_HOME": str(folder / "config")}


def export_mode(target: str, debug: bool) -> list[str]:
    """How Godot exports `target`: only a debug copy writes a script's errors, and the emulator's is there to find them."""
    if target == "android-store":
        return ["--install-android-build-template", "--export-release"]
    return ["--export-debug" if target == "android-emulator" or debug and target in ANDROID_MACHINES else "--export-release"]


def own_template(godot: str, presets: str, folder: Path, target: str, debug: bool) -> Path:
    """Godot's template of this version with the first ground a phone shows in the game's colour (opening.py)."""
    version = subprocess.run([godot, "--version"], capture_output=True, check=True).stdout.decode().strip().splitlines()[-1]
    name = f"android_{export_mode(target, debug)[-1].removeprefix('--export-')}.apk"
    try:
        return opening.template_with_ground(opening.templates(version) / name, folder / f"{target}-{name}", opening.colour_of(presets))
    except opening.OpeningError as error:
        raise BuildError(str(error)) from error


def is_in(commit: str, name: str, root: Path = ROOT) -> bool:
    return subprocess.run(["git", "merge-base", "--is-ancestor", commit, name], cwd=root, capture_output=True, check=False).returncode == 0


def lines_there(root: Path = ROOT) -> dict[str, list[str]]:
    """Each of LINES this checkout knows, with the names git has for it."""
    known = {line: [name for name in (f"origin/{line}", line) if subprocess.run(
        ["git", "rev-parse", "--verify", "--quiet", f"{name}^{{commit}}"], cwd=root, capture_output=True, check=False).returncode == 0] for line in LINES}
    return {line: names for line, names in known.items() if names}


def base_at(commit: str, root: Path = ROOT) -> str:
    return base_version(git("show", f"{commit}:game/project.godot", root=root))


def commit_version(ref: str, root: Path = ROOT) -> tuple[str, str]:
    """(version, commit) of `ref`, which may be a version."""
    if git("rev-parse", "--is-shallow-repository", root=root) == "true":
        raise BuildError("this checkout has only part of the history, so its commits cannot be counted: git fetch --unshallow")
    if BUILD_VERSION.fullmatch(ref):
        return ref, commit_of(ref, root)
    commit = git("rev-parse", "--verify", f"{ref}^{{commit}}", root=root)
    base, lines = base_at(commit, root), lines_there(root)
    mine = [line for line, names in lines.items() if any(is_in(commit, name, root) for name in names)]
    # Two lines that say the same number would give it to two different copies.
    same = [line for line, names in lines.items() if mine and line not in mine and base_at(names[0], root) == base]
    if same:
        raise BuildError(f"{same[0]} says {base} too, so two different copies could get the same number: raise config/version in game/project.godot on main")
    return version_of(base, int(git("rev-list", "--count", commit, root=root)), bool(mine), commit), commit


def commit_of(version: str, root: Path = ROOT) -> str:
    """The commit a build with this version was made of."""
    number, _dash, named = version.partition("-")
    base, _dot, count = number.rpartition(".")
    if named:
        found = [git("rev-parse", "--verify", f"{named}^{{commit}}", root=root)]
    else:
        # Down the first parents the count only falls, so at most one commit of each line has it.
        found = []
        for name in (name for names in lines_there(root).values() for name in names):
            line = git("rev-list", "--first-parent", "--reverse", name, root=root).splitlines()
            at = bisect.bisect_left(line, int(count), key=lambda commit: int(git("rev-list", "--count", commit, root=root)))
            found += line[at:at + 1]
    for commit in found:
        if base_at(commit, root) == base and int(git("rev-list", "--count", commit, root=root)) == int(count):
            return commit
    raise BuildError(f"no commit here gives version {version}: git fetch origin, and look at the number again")


def android_code(commit: str, root: Path = ROOT) -> int:
    """What a phone compares: it takes no lower code over what it has. A branch reaches main as one commit, so
    a copy made off main has the code of the commit of main it left from, and any later copy of main goes over it."""
    left = commit
    for name in ("origin/main", "main"):
        found = subprocess.run(["git", "merge-base", commit, name], cwd=root, capture_output=True, check=False)
        if found.returncode == 0:
            left = found.stdout.decode().strip()
            break
    return int(git("rev-list", "--count", left, root=root))


def android_name(version: str, target: str, trial: bool, debug: bool) -> str:
    """The file's name says which copy it is; the emulator's is always one to try, with the errors."""
    kinds = ["-trial"] * trial + ["-debug"] * debug if target != "android-emulator" else []
    return f"90-millas-{version}-{target}{''.join(kinds)}{Path(PROGRAMS[target][1]).suffix}"


def readme(version: str, commit: str) -> str:
    text = (Path(__file__).parent / "LEAME.txt").read_text(encoding="utf-8")
    return text.replace("{version}", version).replace("{commit}", commit[:10])


def guide(name: str) -> str:
    """The player's guide (la-guia-del-muelle) as plain text: docs/release keeps it in Markdown, Notepad shows none of it."""
    rows: list[str] = []
    for line in (ROOT / "docs/release" / GUIDES[name]).read_text(encoding="utf-8").replace("**", "").splitlines():
        if line.startswith("#"):
            rows.append(line.lstrip("# ").upper())
            continue
        mark = re.match(r"(?:- |\d+\. )?", line).group()
        rows += textwrap.wrap(line, GUIDE_COLUMNS, subsequent_indent=" " * len(mark), break_on_hyphens=False) or [""]
    return "\n".join(rows) + "\n"


def folded(text: str) -> str:
    """The long paragraphs of the credits, as narrow as the guide: Notepad may not fold them. An address stays whole."""
    rows: list[str] = []
    for line in text.splitlines():
        rows += [line] if line.startswith(" ") else textwrap.wrap(line, GUIDE_COLUMNS, break_long_words=False, break_on_hyphens=False) or [""]
    return "\n".join(rows) + "\n"


def terms() -> str:
    """What a player may do with the copy."""
    return (Path(__file__).parent / "LICENCIA.txt").read_text(encoding="utf-8")


def our_texts(version: str, commit: str) -> dict[str, str]:
    """What we wrote for whoever opens the zip, by its name in it."""
    return {"LEAME.txt": readme(version, commit)} | {name: guide(name) for name in GUIDES} | {"LICENCIA.txt": terms()}


def font_licences(game: Path) -> dict[str, str]:
    """The fonts' licences, which must travel word for word, by the name they get in the zip. Everybody else is in
    CREDITOS.txt; the License.txt files beside the art are the repository's own notes."""
    return {path.name: path.read_text(encoding="utf-8") for path in sorted((game / "assets/fonts").glob("*-OFL.txt"))}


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


def series_at(commit: str, root: Path = ROOT) -> int | None:
    """Serie.NUMBER in `commit`, or None in one from before there was a series."""
    try:
        return serie.number_in(git("show", f"{commit}:{serie.NUMBER_FILE}", root=root))
    except (BuildError, serie.SerieError):
        return None


def check_series(commit: str, meets: list[str], root: Path = ROOT) -> None:
    """la-serie: a release of another series deals other islands for the same number, so no copy names it. The card
    of the last release can't tell: `serie.py write` has already put the new series on it."""
    mine = series_at(commit, root)
    if mine is None:
        return
    other = [name for name in meets if BUILD_VERSION.fullmatch(name) and series_at(commit_of(name, root), root) != mine]
    if other:
        raise BuildError(f"this copy deals series {mine}, so it cannot name a release of another one, or of none: {', '.join(other)}")


def with_card_autoload(project: str) -> str:
    """The emulator's copy writes its card to the log (serie_card.gd): an APK has no folder to put an override.cfg in.
    Last of the autoloads, after the ones it asks."""
    changed, times = re.subn(r"^(\[autoload\]\n.*?)(?=\n*^\[|\n*\Z)", lambda found: f'{found.group(1).rstrip()}\nSerieCard="*res://serie_card.gd"', project,
                             count=1, flags=re.M | re.S)
    if times != 1:
        raise BuildError("game/project.godot has no [autoload]")
    return changed


def run_godot(godot: str, args: list[str], folder: Path, step: str, strict: bool = True, minutes: int = 10,
              env: dict[str, str] | None = None) -> str:
    done = subprocess.run([godot, "--headless", *args], cwd=folder, capture_output=True, check=False, timeout=minutes * 60, env=env)
    said = COLOUR.sub("", (done.stdout + done.stderr).decode("utf-8", errors="replace"))
    if strict and (done.returncode != 0 or ERROR_LINE.search(said)):
        errors = "\n".join(line for line in said.splitlines() if "ERROR" in line)[:4000] or said[-2000:]
        raise BuildError(f"{step} failed (exit {done.returncode}):\n{errors}")
    return said


def build(godot: str, ref: str, out: Path, targets: list[str], meets: list[str], trial: bool = False, debug: bool = False) -> list[Path]:
    version, commit = commit_version(ref)
    print(f"{NAME} {version} ({commit[:10]})" + (f", meets {', '.join(meets)}" if meets else ""), flush=True)
    check_series(commit, meets)
    out.mkdir(parents=True, exist_ok=True)
    made: list[Path] = []
    with tempfile.TemporaryDirectory(prefix="90-millas-") as held:
        folder = Path(held)
        with tarfile.open(fileobj=io.BytesIO(git("archive", "--format=tar", commit, "game", binary=True))) as copy:
            copy.extractall(folder, filter="data")
        game = folder / "game"
        project = game / "project.godot"
        written = with_meets(with_version(project.read_text(encoding="utf-8"), version), meets)
        phones = [target for target in targets if target in ANDROID_MACHINES]
        env = android_settings(folder) if phones else None
        project.write_text(without_editor_plugins(with_phone_textures(written) if phones else written), encoding="utf-8", newline="\n")
        presets = game / "export_presets.cfg"
        presets.write_text(presets_with_version(presets.read_text(encoding="utf-8"), version), encoding="utf-8", newline="\n")
        # The first import of a fresh copy always prints load errors (CLAUDE.md, Testing); the second is clean.
        run_godot(godot, ["--path", "game", "--import"], folder, "the first import", strict=False)
        run_godot(godot, ["--path", "game", "--import"], folder, "the import")
        card = None
        if series_at(commit) is not None:
            # The commit's own script: it asks the functions that commit has.
            asks = folder / "serie_card.gd"
            asks.write_bytes(git("show", f"{commit}:tools/build/serie_card.gd", binary=True))
            try:
                card = serie.card_of(godot, game, asks)
            except serie.SerieError as error:
                raise BuildError(str(error)) from error
            beside = out / f"90-millas-{version}-serie.txt"
            beside.write_text(card, encoding="utf-8", newline="\n")
            print(beside, flush=True)
        texts = our_texts(version, commit)
        for script, name in WRITTEN_BY_THE_GAME.items():
            shutil.copy(Path(__file__).parent / script, folder)
            run_godot(godot, ["--path", "game", "-s", str(folder / script), "--", str(folder / "written.txt")], folder, name)
            text = (folder / "written.txt").read_text(encoding="utf-8")
            texts[f"LICENCIAS/{name}"] = folded(text) if name == "CREDITOS.txt" else text
        texts |= {f"LICENCIAS/{name}": text for name, text in font_licences(game).items()}
        for target in targets:
            preset, file = PROGRAMS[target]
            program = folder / target / file
            program.parent.mkdir()
            if target in phones:
                asked = presets.read_text(encoding="utf-8")
                own = None if target == "android-store" else own_template(godot, asked, folder, target, debug)
                presets.write_text(android_presets(asked, version, android_code(commit), target, trial, own), encoding="utf-8", newline="\n")
            plain = project.read_text(encoding="utf-8")
            if target == "android-emulator" and card is not None:
                shutil.copy(asks, game / "serie_card.gd")
                project.write_text(with_card_autoload(plain), encoding="utf-8", newline="\n")
            run_godot(godot, ["--path", "game", *export_mode(target, debug), preset, str(program)], folder, f"the {preset} export", minutes=30, env=env)
            project.write_text(plain, encoding="utf-8", newline="\n")
            (game / "serie_card.gd").unlink(missing_ok=True)
            if not program.is_file():
                raise BuildError(f"the {preset} export wrote no program")
            if target in phones:
                # A phone opens the program itself, not a zip.
                if target == "android-store":
                    wrong = bundle.faults(program, package_of(presets.read_text(encoding="utf-8")), version, android_code(commit), ANDROID_MACHINES[target])
                    if wrong:
                        raise BuildError("the bundle is not fit for Google Play: " + "; ".join(wrong))
                kept = out / android_name(version, target, trial, debug)
                shutil.copy(program, kept)
                print(f"{kept} ({kept.stat().st_size / 1e6:.0f} MB)", flush=True)
                made.append(kept)
                continue
            zipped = out / f"90-millas-{version}-{target}.zip"
            pack(zipped, f"{NAME} {version}", program, texts)
            print(f"{zipped} ({zipped.stat().st_size / 1e6:.0f} MB)", flush=True)
            made.append(zipped)
    if card is not None:
        print(serie.verdict(serie.last_card(), card), flush=True)
    return made


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Make the copy of the game to hand to a friend.")
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="the Godot editor (default: $GODOT, or godot)")
    parser.add_argument("--ref", default="HEAD", help="the commit to build, or a version already made (default: HEAD)")
    parser.add_argument("--which", metavar="VERSION", help="only say which commit a version was made of")
    parser.add_argument("--out", type=Path, default=ROOT / "build", help="the folder for the zips (default: build/)")
    parser.add_argument("--for", dest="targets", action="append", choices=sorted(PROGRAMS), help="windows (the default), linux, android, android-32, android-store, android-emulator or android-measure; may be given again")
    parser.add_argument("--meets", action="append", default=[], help="an older release this build may play with, newest first; may be given again")
    parser.add_argument("--trial", action="store_true", help="an Android copy that says how fast it goes")
    parser.add_argument("--debug", action="store_true", help="an Android copy that writes the game's own errors, and is slower")
    asked = parser.parse_args(argv)
    if "android-store" in (asked.targets or []) and (asked.trial or asked.debug):
        parser.error("the store's copy is for players: neither --trial nor --debug")
    try:
        if asked.which:
            print(commit_version(asked.which)[1])
            return 0
        build(asked.godot, asked.ref, asked.out, asked.targets or ["windows"], asked.meets, asked.trial, asked.debug)
    except (BuildError, subprocess.TimeoutExpired) as error:
        print(f"build: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
