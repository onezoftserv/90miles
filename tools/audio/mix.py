"""The mix check (openspec change el-ambiente): how loud each sound of the sound bank plays, against
the tier tools/audio/mix.json puts it in.

A sound's loudness is its file's loudest `window_s` window (RMS, dBFS) plus its bank volume_db. A
sound out of its tier's tolerance fails --check; --apply rewrites its volume_db in the bank so it
sits on the target (rounded to 0.5 dB). Every bank id must be in exactly one tier. Standard library
only; reads WAVs as 16-bit PCM.

Usage: python -I tools/audio/mix.py [--report] [--check] [--apply]
"""
import argparse
import array
import json
import math
import pathlib
import re
import sys
import wave

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
GAME = ROOT / "game"
BANK = GAME / "resources" / "sound_bank.tres"
MIX = HERE / "mix.json"


def load_mix(path=MIX):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def bank_entries(text):
    """{id: {"path": res path, "volume_db": float}} from the bank's text."""
    ext = {m.group(2): m.group(1) for m in re.finditer(r'path="res://([^"]+)" id="([^"]+)"', text)}
    found = {}
    for block in text.split("[sub_resource")[1:]:
        sid = re.search(r'^id = &"([^"]+)"', block, re.M)
        stream = re.search(r'^stream = ExtResource\("([^"]+)"\)', block, re.M)
        vol = re.search(r"^volume_db = (-?[0-9.]+)", block, re.M)
        if sid and stream and vol:
            found[sid.group(1)] = {"path": ext[stream.group(1)], "volume_db": float(vol.group(1))}
    return found


def loudest_window_db(path, window_s):
    with wave.open(str(path)) as handle:
        rate = handle.getframerate()
        channels = handle.getnchannels()
        samples = array.array("h", handle.readframes(handle.getnframes()))
    size = max(int(rate * window_s) * channels, 1)
    best = 0.0
    for start in range(0, len(samples), size):
        chunk = samples[start:start + size]
        if chunk:
            best = max(best, sum(x * x for x in chunk) / len(chunk))
    return 20.0 * math.log10(max(math.sqrt(best) / 32768.0, 1e-9))


def tier_of(mix):
    owner = {}
    for name, tier in mix["tiers"].items():
        for sid in tier["ids"]:
            if sid in owner:
                raise ValueError(f"{sid} is in two tiers: {owner[sid]} and {name}")
            owner[sid] = name
    return owner


def measure(mix, text, game=GAME):
    """[(id, tier, loudness, target, tolerance, file_db)] for every bank id, and the problems."""
    owner = tier_of(mix)
    rows, problems = [], []
    for sid, entry in bank_entries(text).items():
        if sid not in owner:
            problems.append(f"{sid} is in no tier")
            continue
        tier = mix["tiers"][owner[sid]]
        file_db = loudest_window_db(game / entry["path"], mix["window_s"])
        rows.append((sid, owner[sid], file_db + entry["volume_db"], tier["target_db"], tier["tolerance_db"], file_db))
    for sid in owner:
        if sid not in bank_entries(text):
            problems.append(f"{sid} is in a tier but not in the bank")
    for sid, tier, loud, target, tol, _ in rows:
        if abs(loud - target) > tol + 1e-6:
            problems.append(f"{sid} ({tier}) plays at {loud:.1f} dB, target {target:.1f} +/- {tol:.1f}")
    return rows, problems


def apply(mix, text, game=GAME):
    """The bank's text with every out-of-tolerance sound moved to its tier's target."""
    rows, _ = measure(mix, text, game)
    for sid, _, loud, target, tol, file_db in rows:
        if abs(loud - target) <= tol:
            continue
        new_db = round((target - file_db) * 2.0) / 2.0
        pattern = re.compile(r'(id = &"' + re.escape(sid) + r'"\n(?:[^\[]*?\n)?volume_db = )(-?[0-9.]+)')
        text, count = pattern.subn(lambda m: m.group(1) + f"{new_db:.1f}", text, count=1)
        if count != 1:
            raise ValueError(f"could not set {sid}'s volume_db")
    return text


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--report", action="store_true")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args(argv)
    mix = load_mix()
    text = BANK.read_text(encoding="utf-8")
    if args.apply:
        text = apply(mix, text)
        BANK.write_text(text, encoding="utf-8")
    rows, problems = measure(mix, text)
    if args.report or not (args.check or args.apply):
        for sid, tier, loud, target, tol, _ in sorted(rows, key=lambda r: (r[1], r[0])):
            print(f"{tier:10} {sid:16} {loud:6.1f} (target {target:.1f})")
    for line in problems:
        print(line, file=sys.stderr)
    return 1 if problems and (args.check or args.apply) else 0


if __name__ == "__main__":
    sys.exit(main())
