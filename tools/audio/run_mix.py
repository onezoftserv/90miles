"""How a whole run sounds: plays what a bot's run asked of the AudioManager into one stereo file, mixed as the game
mixes it, and says what gets lost in it (openspec change los-rincones).

First write the run down (game/tests/manual/sound_log.gd):
    godot --headless --path game --fixed-fps 30 res://tests/manual/sound_log.tscn -- --seed=2 --every=0.2 --log=/tmp/run.jsonl
Then, from the repository root:
    python3 tools/audio/run_mix.py /tmp/run.jsonl /tmp/run        # writes /tmp/run.mp3 and prints the report
    python3 tools/audio/run_mix.py /tmp/run.jsonl /tmp/run --from 600 --to 900

It reads the sound bank: files, takes, levels, fades, turns, buses, and lowers the beds and the music under the effects
as AudioBuses' compressor does. The report has the loudness of the run and of each bus (K-weighted, as LUFS), how long
each loop is heard, and for every one-shot how far its clearest band of hearing stands over everything else in its
loudest moment: under about 3 dB nobody hears it. mix.py says how loud a sound is alone; this says whether it is heard.

Last it says what tires (que-no-canse): how many times a minute each one-shot was heard, how sharp it is, and the ten
with the most of the two and of loudness together. Sharpness is Zwicker's (DIN 45692), in acum: where along the bands of
hearing a sound's weight lies. A narrow band at 1 kHz is 1, by definition, and white noise about 3. It is worked out here
from the energy in each band alone, without what one band hides of the next, so it is good for comparing two of our
sounds and not for quoting. The list is an order to look at things in. It is not a measure of what people dislike: no ear
was asked, and it does not know that an alarm is meant to be sharp.

A tool for whoever changes sounds, not for CI: it needs numpy, scipy and ffmpeg, and two minutes for a run of 35.
"""
from __future__ import annotations

import argparse
import collections
import json
import math
import pathlib
import random
import re
import subprocess

import numpy as np
from scipy.signal import lfilter

GAME = pathlib.Path(__file__).resolve().parent.parent.parent / "game"
RATE = 32000
BUSES = ("Efectos", "Ambiente", "Música", "Voces")
EFFECTS, AMBIENCE, MUSIC = 0, 1, 2
CHUNK_S = 60
TAIL = 10 * RATE  # the longest a one-shot rings into the next chunk
LEVELS_HZ = 50
TURN_LEVEL = 0.06  # SoundBank.turn_level
# AudioBuses: the compressor of Ambiente and Música, keyed to Efectos.
DUCK_THRESHOLD_DB, DUCK_RATIO, DUCK_ATTACK_S, DUCK_RELEASE_S, DUCK_BLOCK = -22.0, 3.0, 0.008, 0.35, 256
# The bands of hearing (Bark), and the window a one-shot is looked at in.
BANDS_HZ = [100, 200, 300, 400, 510, 630, 770, 920, 1080, 1270, 1480, 1720, 2000, 2320, 2700, 3150, 3700, 4400, 5300,
            6400, 7700, 9500, 12000, 15500]
LOOK = 1024
LOST_DB = 3.0
SHARP_LOOK = 2048
TIRING = 10


def read_bank() -> dict[str, dict]:
    """{id: files (its own and its takes), bus, db, loop, spread, fade, turn}."""
    text = (GAME / "resources/sound_bank.tres").read_text(encoding="utf-8")
    bank = {}
    for block in text.split("\n[sub_resource ")[1:]:
        def field(key: str, default: str) -> str:
            found = re.search(rf"\n{key} = ([^\n]+)", block)
            return found[1] if found else default
        sound_id = re.search(r'\nid = &"(\w+)"', block)
        files = re.findall(r'"res://([^"]+)"', field("file", "") + field("take_files", ""))
        if sound_id and files:
            bank[sound_id[1]] = {
                "files": files, "bus": int(field("bus", "0")),
                "db": float(field("volume_db", "0")), "loop": field("loop", "false") == "true",
                "spread": float(field("pitch_spread", "0")), "fade": float(field("fade_s", "1")), "turn": int(field("turn", "0")),
            }
    return bank


_files: dict[str, np.ndarray] = {}


def samples(path: str) -> np.ndarray:
    if path not in _files:
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(GAME / path), "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-"],
                             capture_output=True, check=True).stdout
        _files[path] = np.frombuffer(raw, "<f4").reshape(-1, 2)
    return _files[path]


def _k_filters() -> list[tuple[list[float], list[float]]]:
    """ITU-R BS.1770's two filters, at RATE."""
    q, k = 0.7071752369554196, math.tan(math.pi * 1681.974450955533 / RATE)
    high = 10 ** (3.999843853973347 / 20)
    band, a0 = high ** 0.4996667741545416, 1 + k / q + k * k
    shelf = ([(high + band * k / q + k * k) / a0, 2 * (k * k - high) / a0, (high - band * k / q + k * k) / a0],
             [1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0])
    q, k = 0.5003270373238773, math.tan(math.pi * 38.13547087602444 / RATE)
    a0 = 1 + k / q + k * k
    return [shelf, ([1, -2, 1], [1, 2 * (k * k - 1) / a0, (1 - k / q + k * k) / a0])]


K_FILTERS = _k_filters()
_FREQUENCIES = np.fft.rfftfreq(LOOK, 1 / RATE)
_BANDS = [np.flatnonzero((_FREQUENCIES >= low) & (_FREQUENCIES < high)) for low, high in zip(BANDS_HZ, BANDS_HZ[1:])]
_WINDOW = np.hanning(LOOK)[:, None]


def as_heard(sound: np.ndarray) -> np.ndarray:
    for b, a in K_FILTERS:
        sound = lfilter(b, a, sound, axis=0)
    return sound


def loudness(heard: np.ndarray) -> float:
    return 10 * math.log10(float((heard ** 2).sum(1).mean()) + 1e-12)


def _barks(frequencies: np.ndarray) -> np.ndarray:
    """Where a frequency lies along the 24 bands of hearing (Zwicker and Terhardt)."""
    return 13 * np.arctan(0.00076 * frequencies) + 3.5 * np.arctan((frequencies / 7500) ** 2)


_BARK_OF = np.clip(_barks(np.fft.rfftfreq(SHARP_LOOK, 1 / RATE)).astype(int), 0, 23)
_BARKS = np.arange(24) + 0.5
# DIN 45692: from 15.8 Bark (about 3 kHz) up, each band weighs more than the one under it.
_SHARP_WEIGHT = np.where(_BARKS < 15.8, 1.0, 0.15 * np.exp(0.42 * (_BARKS - 15.8)) + 0.85)


def sharpness(wave: np.ndarray) -> float:
    """How sharp a mono sound is, in acum (see the top of this file). How loud it is played makes no difference."""
    power = np.zeros(SHARP_LOOK // 2 + 1)
    for at in range(0, max(1, len(wave) - SHARP_LOOK), SHARP_LOOK // 2):
        piece = wave[at:at + SHARP_LOOK]
        power += np.abs(np.fft.rfft(np.pad(piece, (0, SHARP_LOOK - len(piece))) * np.hanning(SHARP_LOOK))) ** 2
    energy = np.bincount(_BARK_OF, power, 24)
    if energy.max() <= 0:
        return 0.0
    # A band's loudness grows with about the fourth root of its energy; 50 dB under the strongest it counts for nothing.
    loud = np.where(energy < energy.max() * 1e-5, 0.0, (energy / energy.max()) ** 0.23)
    return 0.11 * float((loud * _SHARP_WEIGHT * _BARKS).sum() / loud.sum())


def by_band(sound: np.ndarray) -> np.ndarray:
    power = (np.abs(np.fft.rfft(sound * _WINDOW, axis=0)) ** 2).sum(1)
    return np.array([power[band].sum() for band in _BANDS]) + 1e-9


def sides(pan: float) -> np.ndarray:
    return np.array([min(1.0, 1.0 - pan), min(1.0, 1.0 + pan)], np.float32)


class Loops:
    """The level of every loop over the run, LEVELS_HZ values a second: what was asked, by turns, with its fades."""

    def __init__(self, events: list[dict], bank: dict[str, dict], seconds: float) -> None:
        count = int((seconds + 5) * LEVELS_HZ)
        asked, self.pan = {}, {}
        for event in events:
            target = {"loop": asked, "pan": self.pan}.get(event["kind"])
            if target is not None and event["id"] in bank:
                line = target.setdefault(event["id"], np.zeros(count, np.float32))
                line[int(event["t"] * LEVELS_HZ):] = event["level" if event["kind"] == "loop" else "pan"]
        turn = np.zeros(count)
        for sound_id, line in asked.items():
            turn = np.maximum(turn, np.where(line >= TURN_LEVEL, bank[sound_id]["turn"], 0))
        self.levels = {}
        for sound_id, line in asked.items():
            sound = bank[sound_id]
            wanted = np.where(turn > sound["turn"], 0, line) if sound["turn"] else line
            if wanted.any():
                self.levels[sound_id] = _faded(wanted, 1 / (max(sound["fade"], 0.02) * LEVELS_HZ))


def _faded(wanted: np.ndarray, step: float) -> np.ndarray:
    out, now = np.zeros(len(wanted), np.float32), 0.0
    for at, target in enumerate(wanted.tolist()):
        now = min(target, now + step) if target > now else max(target, now - step)
        out[at] = now
    return out


class Mix:
    def __init__(self, events: list[dict], bank: dict[str, dict]) -> None:
        self.bank = bank
        self.end = max(event["t"] for event in events)
        self.loops = Loops(events, bank, self.end)
        self.shots = sorted((e for e in events if e["kind"] == "sfx" and e["id"] in bank and not bank[e["id"]]["loop"]),
                            key=lambda event: event["t"])
        self.rng = random.Random(1)
        self.last_take: dict[str, int] = {}
        self.at_sample: dict[str, int] = {}
        self.pressed_db = 0.0
        self.clipped = 0
        self.seconds: list[tuple[float, float]] = []  # peak and loudness of each second
        self.buses: list[list[float]] = []
        self.over: dict[str, list[tuple[float, float]]] = collections.defaultdict(list)  # clearest band, own loudness
        self.on: dict[str, list[tuple[float, float]]] = collections.defaultdict(list)  # seconds, mean gain
        self.sharp: dict[str, list[float]] = collections.defaultdict(list)  # each time it was played, as it was played

    def play(self, start: float, stop: float, out) -> None:
        size, carry = CHUNK_S * RATE, np.zeros((len(BUSES), TAIL, 2), np.float32)
        shots = [event for event in self.shots if start <= event["t"] < stop]
        while start < stop:
            bed = np.zeros((len(BUSES), size + TAIL, 2), np.float32)
            bed[:, :TAIL] = carry
            here = [event for event in shots if start <= event["t"] < start + CHUNK_S]
            played = [self._shot(event, int((event["t"] - start) * RATE), bed) for event in here]
            self._loops(start, size, bed)
            self._duck(size, bed)
            length = min(size, int((stop - start) * RATE))
            mix = bed[:, :length].sum(axis=0)
            self._measure(bed, mix, played)
            out.write(np.clip(mix, -1, 1).astype("<f4").tobytes())
            carry = bed[:, size:].copy()
            start += CHUNK_S

    def _shot(self, event: dict, at: int, bed: np.ndarray) -> tuple[str, int, np.ndarray]:
        sound = self.bank[event["id"]]
        others = [take for take in range(len(sound["files"])) if take != self.last_take.get(event["id"])] or [0]
        take = self.last_take[event["id"]] = self.rng.choice(others)
        wave = samples(sound["files"][take])
        pitch = event["pitch"] * (1 + self.rng.uniform(-sound["spread"], sound["spread"]))
        if abs(pitch - 1) > 1e-3:
            places = np.arange(0, len(wave) - 1, pitch)
            wave = np.stack([np.interp(places, np.arange(len(wave)), wave[:, side]) for side in (0, 1)], 1).astype(np.float32)
        self.sharp[event["id"]].append(sharpness(wave[:TAIL].mean(1)))
        wave = wave[:TAIL] * 10 ** ((sound["db"] + event["db"]) / 20) * sides(event["pan"])
        bed[sound["bus"], at:at + len(wave)] += wave
        return event["id"], at, wave

    def _loops(self, start: float, size: int, bed: np.ndarray) -> None:
        first = int(start * LEVELS_HZ)
        places = np.arange(size) / RATE * LEVELS_HZ
        for sound_id, line in self.loops.levels.items():
            levels = line[first:first + CHUNK_S * LEVELS_HZ + 1]
            if not levels.any():
                continue
            sound = self.bank[sound_id]
            wave = samples(sound["files"][0])
            gain = np.interp(places, np.arange(len(levels)), levels).astype(np.float32) * 10 ** (sound["db"] / 20)
            begins = int(np.flatnonzero(gain > 0)[0])
            # A loop that comes up from silence starts from its beginning.
            at = self.at_sample.get(sound_id, 0) if levels[0] > 0 else 0
            part = np.take(wave, np.arange(at, at + size - begins), axis=0, mode="wrap")
            self.at_sample[sound_id] = (at + size - begins) % len(wave)
            pan = self.loops.pan[sound_id][min(first, len(line) - 1)] if sound_id in self.loops.pan else 0.0
            bed[sound["bus"], begins:size] += part * gain[begins:, None] * sides(pan)
            self.on[sound_id].append((float((gain > 0).sum()) / RATE, float((gain ** 2).sum()) / RATE))

    def _duck(self, size: int, bed: np.ndarray) -> None:
        peaks = np.abs(bed[EFFECTS, :size]).max(axis=1)[:size // DUCK_BLOCK * DUCK_BLOCK].reshape(-1, DUCK_BLOCK).max(axis=1)
        attack, release = (1 - math.exp(-DUCK_BLOCK / RATE / s) for s in (DUCK_ATTACK_S, DUCK_RELEASE_S))
        pressed = np.zeros(len(peaks))
        for at, peak in enumerate(peaks.tolist()):
            over = max(0.0, 20 * math.log10(max(peak, 1e-6)) - DUCK_THRESHOLD_DB) * (1 - 1 / DUCK_RATIO)
            self.pressed_db += (over - self.pressed_db) * (attack if over > self.pressed_db else release)
            pressed[at] = self.pressed_db
        gain = 10 ** (-np.interp(np.arange(size) / DUCK_BLOCK, np.arange(len(pressed)), pressed) / 20).astype(np.float32)
        bed[AMBIENCE, :size] *= gain[:, None]
        bed[MUSIC, :size] *= gain[:, None]

    def _measure(self, bed: np.ndarray, mix: np.ndarray, played: list[tuple[str, int, np.ndarray]]) -> None:
        heard, length = as_heard(mix), len(mix)
        parts = [as_heard(bed[bus, :length]) for bus in range(len(BUSES))]
        self.clipped += int((np.abs(mix) > 1).sum())
        for at in range(0, length, RATE):
            self.seconds.append((float(np.abs(mix[at:at + RATE]).max()), loudness(heard[at:at + RATE])))
            self.buses.append([loudness(part[at:at + RATE]) for part in parts])
        for sound_id, at, wave in played:
            own = as_heard(wave[:max(0, length - at)])
            if len(own) < 400 or at + LOOK >= length:
                continue
            size = min(len(own), LOOK)
            power = np.convolve((own ** 2).sum(1), np.ones(size), "valid")
            loudest = int(power.argmax())
            around = heard[at + loudest:at + loudest + LOOK]
            if len(around) < LOOK:
                continue
            alone = np.zeros((LOOK, 2))
            alone[:size] = own[loudest:loudest + size]
            mine, rest = by_band(alone), by_band(around - alone)
            matters = mine > mine.max() * 0.03
            clearest = 10 * math.log10(float((mine / rest)[matters].max()))
            self.over[sound_id].append((clearest, 10 * math.log10(float(power[loudest]) / LOOK + 1e-12)))

    def report(self) -> str:
        seconds, buses = np.array(self.seconds), np.array(self.buses)
        low, middle, high = np.percentile(seconds[:, 1], [5, 50, 95])
        lines = [f"{len(seconds)} s; loudness of a second: {low:.1f}, {middle:.1f}, {high:.1f} (5, 50, 95 of 100); "
                 f"peak {20 * math.log10(seconds[:, 0].max()):.1f} dB, {self.clipped} samples over full scale"]
        for bus, name in enumerate(BUSES):
            line = buses[:, bus][buses[:, bus] > -60]
            if len(line):
                lines.append(f"  {name}: in {len(line)} s, usually {np.median(line):.1f}, at most {line.max():.1f}")
        lines.append("loops: seconds heard, loudness while on")
        for sound_id, spans in sorted(self.on.items(), key=lambda item: -sum(span[0] for span in item[1])):
            on_s = sum(span[0] for span in spans)
            alone = loudness(as_heard(samples(self.bank[sound_id]["files"][0])[:20 * RATE]))
            gain_db = 10 * math.log10(sum(span[1] for span in spans) / max(on_s, 1e-6) + 1e-12)
            lines.append(f"  {on_s:6.0f} {alone + gain_db:6.1f}  {sound_id}")
        lines.append(f"one-shots: clearest band over the rest (dB), own loudness, times, how often lost (under {LOST_DB:.0f} dB), "
                     "times a minute, sharpness (acum)")
        minutes = len(seconds) / 60
        rows = [(np.median([c for c, _ in v]), np.median([o for _, o in v]), len(v), np.mean([c < LOST_DB for c, _ in v]),
                 len(self.sharp[k]) / minutes, np.median(self.sharp[k]), k) for k, v in self.over.items()]
        lines += [f"  {c:6.1f} {o:6.1f} {n:5d} {lost:5.0%} {often:6.2f} {sharp:5.2f}  {sound_id}"
                  for c, o, n, lost, often, sharp, sound_id in sorted(rows)]
        # Ten dB more is twice as loud to an ear.
        weighed = sorted(((often * 2 ** (own / 10) * sharp, often, own, sharp, k) for _, own, _, _, often, sharp, k in rows),
                         reverse=True)[:TIRING]
        lines += [f"what tires most: times a minute x loudness x sharpness, the first being 100 ({len(weighed)} of {len(rows)})",
                  "  an order to look at things in, not what people dislike: no ear was asked, and it does not know what a sound is for"]
        lines += [f"  {100 * weight / weighed[0][0]:6.0f} {often:6.2f} {own:6.1f} {sharp:5.2f}  {k}"
                  for weight, often, own, sharp, k in weighed]
        return "\n".join(lines)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("log", help="the run sound_log.tscn wrote")
    parser.add_argument("out", help="where to write, without the extension")
    parser.add_argument("--from", dest="start", type=float, default=0.0, help="the game's second to begin at")
    parser.add_argument("--to", dest="stop", type=float, default=0.0, help="and to end at (0: the end)")
    given = parser.parse_args()
    with open(given.log, encoding="utf-8") as handle:
        mix = Mix([json.loads(line) for line in handle], read_bank())
    encoder = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "-",
                                "-c:a", "libmp3lame", "-b:a", "128k", given.out + ".mp3"], stdin=subprocess.PIPE)
    mix.play(given.start, given.stop or mix.end + 3, encoder.stdin)
    encoder.stdin.close()
    encoder.wait()
    print(mix.report())


if __name__ == "__main__":
    main()
