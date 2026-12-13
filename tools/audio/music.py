"""Build the game's music (openspec change la-musica): a small band in the standard library.

From the score tools/audio/music.json it renders each piece and writes it as a 16-bit mono WAV at
22 050 Hz to <--out>/loops/<its id>.wav, --out being game/assets/audio. Every piece is written for
this game in the score (son, guaguancó and bolero styles, never a real song), and every voice is
synthesised here, so there is nothing to license. Noise comes from a seeded random.Random per
piece, so two runs give the same files byte for byte.

A piece: {id, bpm, beats, parts, [peak]}. It is exactly `beats` long and loops: a note that rings
past the end wraps round onto the start, so the seam is as smooth as any other moment.

A part: {instrument, notes, [volume], [at] (beats into the piece it starts, default 0)}. `notes` is
one string of tokens, read left to right, each starting where the one before ended:
- `PITCH/BEATS`, where PITCH is a note (C4, F#3, Bb2), several notes joined by `+` (a chord, or a
  double stop), `x` (a hit for the unpitched percussion) or `r` (a rest);
- an optional `*VELOCITY` after the pitch (0 to 1, default 1): `G4*0.5/1`;
- `|` is a bar line, for the reader; it is skipped.

The instruments: tres (two plucked courses an octave apart), guitar (one softer pluck), bass,
flute (the singer's line), clave, maracas, bongo, conga, cata (the palitos on the drum's side).

Usage: python -I tools/audio/music.py [--score tools/audio/music.json] [--out game/assets/audio]
       [--only id,id] [--check]
"""
import argparse
import json
import math
import pathlib
import random
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import sfx  # noqa: E402  (the WAV writer and reader, shared with the sound effects)

RATE = sfx.RATE
ROOT = pathlib.Path(__file__).resolve().parents[2]
DEFAULT_SCORE = ROOT / "tools" / "audio" / "music.json"
DEFAULT_OUT = ROOT / "game" / "assets" / "audio"
FOLDER = "loops"
NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
UNPITCHED = {"clave", "maracas", "cata"}
INSTRUMENTS = ("tres", "guitar", "bass", "flute", "clave", "maracas", "bongo", "conga", "cata")
# The longest any note rings, in seconds (a pluck's tail).
MAX_RING_S = 2.5
# Every note sounds this late, so the loop's seam never lands on a downbeat's attack.
LEAD_S = 0.01


# --- the score -----------------------------------------------------------------------------------

def load_score(path=DEFAULT_SCORE):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def frequency(name):
    """Hz of a note name such as A4, C#3 or Bb2 (A4 = 440)."""
    letter = name[0].upper()
    if letter not in NAMES:
        raise ValueError(f"not a note: {name}")
    rest = name[1:]
    shift = 0
    while rest and rest[0] in "#b":
        shift += 1 if rest[0] == "#" else -1
        rest = rest[1:]
    if not rest or not rest.lstrip("-").isdigit():
        raise ValueError(f"not a note: {name}")
    midi = 12 * (int(rest) + 1) + NAMES[letter] + shift
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


def parse(notes):
    """[(start_beat, beats, [Hz, ...] or [] for a hit, velocity)] of a notes string; rests leave
    a gap. A hit has no pitch: its list is empty."""
    events = []
    beat = 0.0
    for token in notes.split():
        if token == "|":
            continue
        if "/" not in token:
            raise ValueError(f"no length: {token}")
        head, length = token.rsplit("/", 1)
        beats = float(length)
        if beats <= 0.0:
            raise ValueError(f"length must be positive: {token}")
        velocity = 1.0
        if "*" in head:
            head, vel = head.split("*", 1)
            velocity = float(vel)
            if not 0.0 <= velocity <= 1.0:
                raise ValueError(f"velocity must be 0 to 1: {token}")
        if head != "r":
            pitches = [] if head == "x" else [frequency(p) for p in head.split("+")]
            events.append((beat, beats, pitches, velocity))
        beat += beats
    return events


def length_in_beats(notes):
    return sum(float(t.rsplit("/", 1)[1]) for t in notes.split() if t != "|")


# --- the voices ----------------------------------------------------------------------------------

def _pluck(freq, seconds, rng, brightness=0.6, decay=0.996):
    """A Karplus-Strong string: a burst of noise in a delay line one period long, averaged as it
    goes round. `brightness` (0 to 1) is how much of the burst's top is kept."""
    period = max(2, int(round(RATE / freq)))
    line = []
    smooth = 0.0
    for _ in range(period):
        smooth = smooth * (1.0 - brightness) + rng.uniform(-1.0, 1.0) * brightness
        line.append(smooth)
    total = int(seconds * RATE)
    out = [0.0] * total
    index = 0
    for i in range(total):
        current = line[index]
        following = line[(index + 1) % period]
        line[index] = decay * 0.5 * (current + following)
        out[i] = current
        index = (index + 1) % period
    return out


def _release(samples, held_s, release_s=0.08):
    """Fades `samples` out over release_s after held_s (a damped string or a lifted finger)."""
    start = int(held_s * RATE)
    fade = max(1, int(release_s * RATE))
    for i in range(start, len(samples)):
        k = i - start
        samples[i] *= max(0.0, 1.0 - k / fade)
    return samples[: start + fade]


def voice(instrument, freq, held_s, velocity, rng):
    """The samples of one note (or hit) of `instrument`, at `velocity`."""
    if instrument == "tres":
        ring = min(held_s + 0.25, MAX_RING_S)
        low = _pluck(freq, ring, rng, 0.7, 0.995)
        high = _pluck(freq * 2.0 * 1.003, ring, rng, 0.7, 0.994)
        mixed = [0.6 * a + 0.4 * b for a, b in zip(low, high)]
        return [s * velocity for s in _release(mixed, held_s + 0.15)]
    if instrument == "guitar":
        ring = min(held_s + 0.6, MAX_RING_S)
        string = _pluck(freq, ring, rng, 0.35, 0.997)
        return [s * velocity for s in _release(string, held_s + 0.5, 0.15)]
    if instrument == "bass":
        n = int((held_s + 0.06) * RATE)
        out = []
        for i in range(n):
            t = i / RATE
            env = min(1.0, t / 0.006) * math.exp(-t / 0.55)
            out.append(env * (math.sin(2 * math.pi * freq * t) + 0.3 * math.sin(4 * math.pi * freq * t)))
        return [s * velocity for s in _release(out, held_s, 0.05)]
    if instrument == "flute":
        n = int((held_s + 0.1) * RATE)
        out = []
        phase = 0.0
        for i in range(n):
            t = i / RATE
            vib = 1.0 + (0.006 * math.sin(2 * math.pi * 5.0 * t) if t > 0.15 else 0.0)
            phase += 2 * math.pi * freq * vib / RATE
            env = min(1.0, t / 0.04)
            breath = rng.uniform(-1.0, 1.0) * 0.04
            out.append(env * (math.sin(phase) + 0.15 * math.sin(3 * phase) + breath))
        return [s * velocity for s in _release(out, held_s, 0.09)]
    if instrument == "clave":
        n = int(0.12 * RATE)
        return [velocity * math.exp(-(i / RATE) / 0.022) * math.sin(2 * math.pi * 2500.0 * i / RATE) for i in range(n)]
    if instrument == "maracas":
        n = int(0.07 * RATE)
        out = []
        last = 0.0
        for i in range(n):
            t = i / RATE
            raw = rng.uniform(-1.0, 1.0)
            high = raw - last  # a first difference: the shaker's hiss, no low end
            last = raw
            out.append(velocity * 0.5 * high * min(1.0, t / 0.006) * math.exp(-t / 0.03))
        return out
    if instrument == "cata":
        n = int(0.06 * RATE)
        return [velocity * math.exp(-(i / RATE) / 0.012) * (math.sin(2 * math.pi * 1250.0 * i / RATE) + 0.3 * rng.uniform(-1.0, 1.0)) for i in range(n)]
    if instrument in ("bongo", "conga"):
        tail = 0.13 if instrument == "bongo" else 0.24
        n = int(min(held_s + tail, tail * 3.0) * RATE)
        out = []
        phase = 0.0
        for i in range(n):
            t = i / RATE
            sweep = freq * (1.0 + 0.5 * math.exp(-t / 0.012))
            phase += 2 * math.pi * sweep / RATE
            slap = rng.uniform(-1.0, 1.0) * math.exp(-t / 0.004) * 0.4
            out.append(velocity * (math.exp(-t / tail) * math.sin(phase) + slap))
        return out
    raise ValueError(f"unknown instrument: {instrument}")


# --- a piece -------------------------------------------------------------------------------------

def render_piece(piece, normalise=True):
    """The samples of `piece`, exactly its `beats` long, its tails wrapped onto its start."""
    beat_s = 60.0 / float(piece["bpm"])
    total = int(round(float(piece["beats"]) * beat_s * RATE))
    mix = [0.0] * total
    rng = random.Random(piece.get("seed", 7))
    for part in piece["parts"]:
        instrument = part["instrument"]
        if instrument not in INSTRUMENTS:
            raise ValueError(f"{piece['id']}: unknown instrument {instrument}")
        volume = float(part.get("volume", 1.0))
        offset = float(part.get("at", 0.0))
        for start, beats, pitches, velocity in parse(part["notes"]):
            held_s = beats * beat_s
            begin = int(round(((offset + start) * beat_s + LEAD_S) * RATE))
            sounds = [voice(instrument, f, held_s, velocity, rng) for f in pitches] if pitches else [voice(instrument, 0.0, held_s, velocity, rng)]
            scale = volume / math.sqrt(len(sounds))
            for samples in sounds:
                for i, s in enumerate(samples):
                    mix[(begin + i) % total] += s * scale
    mix = _dc_block_loop(mix)
    if normalise:
        peak = max(1e-9, max(abs(s) for s in mix))
        target = float(piece.get("peak", 0.89))
        mix = [s * target / peak for s in mix]
    return mix


def _dc_block_loop(samples):
    mean = sum(samples) / max(1, len(samples))
    return [s - mean for s in samples]


def check_piece(piece):
    """Problems with a piece's score, as strings: every part must fill no more than the piece."""
    problems = []
    for part in piece["parts"]:
        end = float(part.get("at", 0.0)) + length_in_beats(part["notes"])
        if end > float(piece["beats"]) + 1e-6:
            problems.append(f"{piece['id']}: a {part['instrument']} part runs {end} beats, past {piece['beats']}")
        if part["instrument"] in UNPITCHED:
            for _, _, pitches, _ in parse(part["notes"]):
                if pitches:
                    problems.append(f"{piece['id']}: {part['instrument']} takes only x hits")
                    break
    return problems


def build(score, out_root=DEFAULT_OUT, only=None):
    written = []
    for piece in score["pieces"]:
        if only is not None and piece["id"] not in only:
            continue
        problems = check_piece(piece)
        if problems:
            raise ValueError("; ".join(problems))
        path = pathlib.Path(out_root) / FOLDER / f"{piece['id']}.wav"
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(sfx.wav_bytes(render_piece(piece), RATE))
        written.append(path)
    return written


def check(score, out_root=DEFAULT_OUT):
    """The ids whose tracked file is missing or differs from a fresh render by more than one step."""
    stale = []
    for piece in score["pieces"]:
        path = pathlib.Path(out_root) / FOLDER / f"{piece['id']}.wav"
        if not path.exists():
            stale.append(piece["id"])
            continue
        fresh = sfx.read_wav(sfx.wav_bytes(render_piece(piece), RATE))[1]
        _, tracked = sfx.read_wav(path.read_bytes())
        if len(fresh) != len(tracked) or any(abs(a - b) > 1 for a, b in zip(fresh, tracked)):
            stale.append(piece["id"])
    return stale


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--score", default=str(DEFAULT_SCORE))
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    parser.add_argument("--only", default="")
    parser.add_argument("--check", action="store_true", help="write nothing; fail if a tracked file is stale")
    args = parser.parse_args(argv)
    score = load_score(args.score)
    only = {s for s in args.only.split(",") if s} or None
    if args.check:
        stale = [s for s in check(score, args.out) if only is None or s in only]
        for sid in stale:
            print(f"stale: {sid}")
        return 1 if stale else 0
    for path in build(score, args.out, only):
        print(path.relative_to(pathlib.Path(args.out)).as_posix())
    return 0


if __name__ == "__main__":
    sys.exit(main())
