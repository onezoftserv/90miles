"""The mix check (openspec change el-ambiente): how loud each sound of the sound bank plays, against
the tier tools/audio/mix.json puts it in.

A sound's loudness is its file's loudest `window_s` window (RMS, dBFS) plus its bank volume_db. A
sound out of its tier's tolerance fails --check; --apply rewrites its volume_db in the bank so it
sits on the target (rounded to 0.5 dB). Every bank id must be in exactly one tier. Standard library
only; reads WAVs as 16-bit PCM. The music is Ogg Vorbis (la-banda), which the standard library cannot
read: its loudness was measured when music.py rendered it and is in music_lock.json, which names the very file.

el-volumen: the peak alone lets a long sound outshout a short one of the same tier (a two-second
wash and a 0.2 s click can share a peak, but the ear hears the wash as far louder). So a sound's
sustain is also measured: its loudest `sustain_window_s` window (RMS over the whole window, the
file padded with silence when shorter) plus its volume_db. A tier with a `sustain_max_db` fails
--check for a sound whose sustain is above it, and --apply lowers that sound until it is not.

en-cualquier-bocina: a laptop's or a phone's speaker plays next to nothing under about 250 Hz, so a
sound made only of lows measures right and is not there. Each WAV is measured again with its lows taken
away (`small_speaker` in mix.json): what is left may fall at most `max_loss_db` under the tier's target.
--apply cannot mend that: the recipe needs a part higher up.

que-no-canse: what is heard hundreds of times a run (`all_the_time` in mix.json: the sounds it names, and
every sound with `takes` takes or more in the bank) may have at most `max_share` of its energy over `over_hz`, in
every take: hiss is what tires an ear first. A sound that climbs a scale (`raised`, in semitones) is measured at the
top of it; the bank's small spread, as often down as up, is not counted. --apply cannot mend that either: the recipe
needs a darker noise.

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
MUSIC_LOCK = HERE / "music_lock.json"


def load_mix(path=MIX):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def bank_entries(text):
    """{id: {"path": res path, "takes": [res paths of its other takes], "volume_db": float}} from the bank's text."""
    found = {}
    for block in text.split("[sub_resource")[1:]:
        sid = re.search(r'^id = &"([^"]+)"', block, re.M)
        file = re.search(r'^file = "res://([^"]+)"', block, re.M)
        vol = re.search(r"^volume_db = (-?[0-9.]+)", block, re.M)
        takes = re.search(r"^take_files = (.*)$", block, re.M)
        if sid and file and vol:
            others = re.findall(r'"res://([^"]+)"', takes.group(1)) if takes else []
            found[sid.group(1)] = {"path": file.group(1), "takes": others, "volume_db": float(vol.group(1))}
    return found


def _locked(path, key):
    """What music.py measured of an Ogg file when it rendered it."""
    with open(MUSIC_LOCK, encoding="utf-8") as handle:
        entry = json.load(handle)["pieces"].get(pathlib.Path(path).stem)
    if entry is None:
        raise ValueError(f"{path} is not in {MUSIC_LOCK.name}: run python tools/audio/music.py")
    return entry[key]


def loudest_window_db(path, window_s):
    if str(path).endswith(".ogg"):
        return _locked(path, "loudest_db")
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


def sustain_db(path, window_s):
    """The loudest `window_s` window's RMS in dBFS, every window `window_s` long (silence past the
    end), stepped a quarter window at a time."""
    if str(path).endswith(".ogg"):
        return _locked(path, "held_db")
    with wave.open(str(path)) as handle:
        rate = handle.getframerate()
        channels = handle.getnchannels()
        samples = array.array("h", handle.readframes(handle.getnframes()))
    size = max(int(rate * window_s) * channels, 1)
    hop = max(size // 4, channels)
    sums = [0]
    for x in samples:
        sums.append(sums[-1] + x * x)
    best = 0
    for start in range(0, max(len(samples) - size, 0) + 1, hop):
        end = min(start + size, len(samples))
        best = max(best, sums[end] - sums[start])
    return 20.0 * math.log10(max(math.sqrt(best / size) / 32768.0, 1e-9))


def high_passed(samples, highpass_hz, rate):
    """The samples through a second-order high-pass (12 dB an octave), one by one."""
    turn = 2.0 * math.pi * highpass_hz / rate
    alpha = math.sin(turn) / math.sqrt(2.0)
    cos = math.cos(turn)
    b0 = (1.0 + cos) / 2.0 / (1.0 + alpha)
    a1, a2 = -2.0 * cos / (1.0 + alpha), (1.0 - alpha) / (1.0 + alpha)
    x1 = x2 = y1 = y2 = 0.0
    for x in samples:
        y = b0 * (x - 2.0 * x1 + x2) - a1 * y1 - a2 * y2
        x2, x1, y2, y1 = x1, x, y1, y
        yield y


def small_speaker_db(path, window_s, highpass_hz):
    """The loudest `window_s` window's RMS in dBFS of what a small speaker plays: the file through a
    second-order high-pass (12 dB an octave). None for an Ogg: the music is played by a whole band."""
    if str(path).endswith(".ogg"):
        return None
    with wave.open(str(path)) as handle:
        rate = handle.getframerate()
        channels = handle.getnchannels()
        samples = array.array("h", handle.readframes(handle.getnframes()))
    frames = len(samples) // channels
    squares = [0.0] * frames
    for channel in range(channels):
        for i, y in enumerate(high_passed(samples[channel::channels], highpass_hz, rate)):
            squares[i] += y * y
    size = max(int(rate * window_s), 1)
    hop = max(size // 4, 1)
    sums = [0.0]
    for square in squares:
        sums.append(sums[-1] + square)
    best = max(sums[min(start + size, frames)] - sums[start] for start in range(0, max(frames - size, 0) + 1, hop))
    return 20.0 * math.log10(max(math.sqrt(best / size / channels) / 32768.0, 1e-9))


def lost_on_a_small_speaker(mix, text, game=GAME):
    """[(id, tier, level on a small speaker, the least it may be)] for every sound a small speaker loses."""
    small = mix.get("small_speaker")
    if small is None:
        return []
    owner = tier_of(mix)
    lost = []
    for sid, entry in bank_entries(text).items():
        if sid not in owner:
            continue
        file_db = small_speaker_db(game / entry["path"], mix["window_s"], small["highpass_hz"])
        least = mix["tiers"][owner[sid]]["target_db"] - small["max_loss_db"]
        if file_db is not None and file_db + entry["volume_db"] < least:
            lost.append((sid, owner[sid], file_db + entry["volume_db"], least))
    return lost


def share_over(path, over_hz):
    """How much of a WAV's energy is over `over_hz`, 0 to 1."""
    with wave.open(str(path)) as handle:
        rate = handle.getframerate()
        samples = array.array("h", handle.readframes(handle.getnframes()))[::handle.getnchannels()]
    return sum(y * y for y in high_passed(samples, over_hz, rate)) / max(sum(x * x for x in samples), 1)


def too_sharp(mix, text, game=GAME):
    """[(id, file name, its share over `over_hz`)] of the sharpest take of every sound that is heard all the time
    and is over the limit."""
    rule = mix.get("all_the_time")
    if rule is None:
        return []
    sharp = []
    for sid, entry in bank_entries(text).items():
        if entry["path"].endswith(".ogg") or "/loops/" in entry["path"]:
            continue
        files = [game / path for path in [entry["path"], *entry["takes"]]]
        if sid in rule["ids"] or len(files) >= rule["takes"]:
            # An octave up, what is over 2 kHz in the file is over 4.
            over_hz = rule["over_hz"] / 2.0 ** (rule.get("raised", {}).get(sid, 0) / 12.0)
            share, name = max((share_over(path, over_hz), path.name) for path in files)
            if share > rule["max_share"]:
                sharp.append((sid, name, share))
    return sharp


def tier_of(mix):
    owner = {}
    for name, tier in mix["tiers"].items():
        for sid in tier["ids"]:
            if sid in owner:
                raise ValueError(f"{sid} is in two tiers: {owner[sid]} and {name}")
            owner[sid] = name
    return owner


def measure(mix, text, game=GAME):
    """[(id, tier, loudness, target, tolerance, file_db, sustain, sustain_file_db, sustain_max)] for
    every bank id (sustain_max None for a tier with no ceiling), and the problems."""
    owner = tier_of(mix)
    rows, problems = [], []
    for sid, entry in bank_entries(text).items():
        if sid not in owner:
            problems.append(f"{sid} is in no tier")
            continue
        tier = mix["tiers"][owner[sid]]
        file_db = loudest_window_db(game / entry["path"], mix["window_s"])
        ceiling = tier.get("sustain_max_db")
        held_db = sustain_db(game / entry["path"], mix.get("sustain_window_s", 0.4))
        rows.append((sid, owner[sid], file_db + entry["volume_db"], tier["target_db"], tier["tolerance_db"], file_db,
                     held_db + entry["volume_db"], held_db, ceiling))
    for sid in owner:
        if sid not in bank_entries(text):
            problems.append(f"{sid} is in a tier but not in the bank")
    for sid, tier, loud, target, tol, _, held, _, ceiling in rows:
        if abs(loud - target) > tol + 1e-6:
            problems.append(f"{sid} ({tier}) plays at {loud:.1f} dB, target {target:.1f} +/- {tol:.1f}")
        if ceiling is not None and held > ceiling + 1e-6:
            problems.append(f"{sid} ({tier}) holds {held:.1f} dB over {mix.get('sustain_window_s', 0.4)} s, above the tier's {ceiling:.1f}")
    return rows, problems


def apply(mix, text, game=GAME):
    """The bank's text with every out-of-tolerance sound moved to its tier's target, and every sound
    held above its tier's sustain ceiling lowered to it (both to 0.5 dB steps)."""
    rows, _ = measure(mix, text, game)
    for sid, _, loud, target, tol, file_db, held, held_file_db, ceiling in rows:
        level = loud - file_db
        new_db = level
        if abs(loud - target) > tol:
            new_db = round((target - file_db) * 2.0) / 2.0
        if ceiling is not None and held_file_db + new_db > ceiling + 1e-6:
            new_db = math.floor((ceiling - held_file_db) * 2.0) / 2.0
        if new_db == level:
            continue
        pattern = re.compile(r'(id = &"' + re.escape(sid) + r'"\n(?:(?!\[)[^\n]*\n)*?volume_db = )(-?[0-9.]+)')
        text, count = pattern.subn(lambda m: m.group(1) + f"{new_db:.1f}", text, count=1)
        if count != 1:
            raise ValueError(f"could not set {sid}'s volume_db")
    return text


def main(argv=None, game=GAME, mix_path=MIX):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--report", action="store_true")
    parser.add_argument("--check", action="store_true")
    parser.add_argument("--apply", action="store_true")
    args = parser.parse_args(argv)
    mix = load_mix(mix_path)
    bank = game / BANK.relative_to(GAME)
    text = bank.read_text(encoding="utf-8")
    if args.apply:
        text = apply(mix, text, game)
        bank.write_text(text, encoding="utf-8")
    rows, problems = measure(mix, text, game)
    for sid, tier, level, least in lost_on_a_small_speaker(mix, text, game):
        problems.append(f"{sid} ({tier}) plays at {level:.1f} dB on a small speaker, under {least:.1f}: its recipe needs a part over 250 Hz")
    for sid, name, share in too_sharp(mix, text, game):
        rule = mix["all_the_time"]
        problems.append(f"{sid} is heard all the time and {name} has {share:.0%} of its energy over {rule['over_hz']} Hz, above {rule['max_share']:.0%}: its recipe needs a darker noise")
    if args.report or not (args.check or args.apply):
        for sid, tier, loud, target, tol, _, held, _, ceiling in sorted(rows, key=lambda r: (r[1], r[0])):
            limit = f", held max {ceiling:.1f}" if ceiling is not None else ""
            print(f"{tier:10} {sid:16} {loud:6.1f} held {held:6.1f} (target {target:.1f}{limit})")
    for line in problems:
        print(line, file=sys.stderr)
    return 1 if problems and (args.check or args.apply) else 0


if __name__ == "__main__":
    sys.exit(main())
