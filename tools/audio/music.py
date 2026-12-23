"""Build the game's music (openspec changes la-musica and la-banda) from its score.

The score is tools/audio/score/<id>.json, a piece a file, written for this game in the styles of the
island (son, guajira, danzón, cha-cha-chá, conga, rumba, mambo, bolero, habanera), never a real song. The
band that plays it is band.py: every instrument is synthesised there, so there is nothing to license. A
render writes game/assets/audio/loops/<id>.ogg (or sfx/<id>.ogg for a piece that plays once) and its line in
tools/audio/music_lock.json: the score and the file it was made from, how long it is and how loud. CI has no
synthesiser: `--check` and test_music.py read the scores and the lock, with the standard library only, and
fail when a score was changed and not rendered, or a file is not the one the lock names.

A piece:
  {id, about, bpm, [meter] (beats a bar, 4), [clave] ("2-3" or "3-2"), [seed], [room] (patio, sala, mar,
   teatro), [wet], [loud_db], [swing] (0 to 0.33: how late the second and fourth sixteenths come), [once]
   (it plays once and rings out), [speaker] (through a small radio), band, sections, form}

- band: who can play: {name: {voice, [play] (a pattern of PATTERNS), [db], [pan], [center] (midi of the middle of its
  chords), [count] (notes of a chord it holds), [octave] (its line that many octaves up), [double] (each note
  with its octave), [gate] (how much of a note's length sounds)}}. `voice` defaults to the name.
- sections: {name: {chords, [who] (the members who play their pattern here), [lines] ({member: notes}),
  [db], [fill] (false: no fill in its last bar)}}.
- form: the sections in the order they are played.

A text of chords or notes may be a list of texts, a phrase each, read one after the other.

Chords: bars parted by `|`, the chords of a bar sharing it evenly, `%` the bar before again. A chord is a root,
a quality of QUALITIES and maybe `/` and a bass note: `C`, `Am7`, `D7/F#`.

Notes: bars parted by `|`, each exactly `meter` beats long. A token is a note (`C5`), several (`C5+E5`) or a rest
(`r`), then its length: w h q e s (4, 2, 1, 1/2, 1/4 beats) and `.` (half as long again) or `t` (a third
shorter, for triplets), then maybe `*` and how hard (0 to 1, 0.8 unless said): `G5e`, `Bb4q.`, `A4et*0.5`.

A pattern is written on a grid, a string a bar, each character an equal part of it. For drums a character is a
stroke of the pattern's own `strokes`. For chords: `0` to `3` the notes of the chord from the lowest, `a` all of
them, `l` the two lowest, `h` the two highest, `o` the lowest and the highest. For a bass: `r` root, `f` fifth, `t`
third, `e` the root above, `R` and `F` the root and fifth of the chord that comes next, `n` a step below the next
root. `-` holds the note before, `.` is a rest. A capital drum stroke or a `'` never adds a line: loud and soft
strokes are strokes of their own.

A new piece that goes round also needs its `key_step` in the bank (key_step below; test_music.py names the number).

Usage: python tools/audio/music.py [--only id,id | --all] [--out game/assets/audio] [--wav DIR] [--jobs N] [--check]
"""
import argparse
import hashlib
import json
import pathlib
import re
import struct
import subprocess
import sys
import tempfile
import wave

ROOT = pathlib.Path(__file__).resolve().parents[2]
SCORE = ROOT / "tools" / "audio" / "score"
LOCK = ROOT / "tools" / "audio" / "music_lock.json"
DEFAULT_OUT = ROOT / "game" / "assets" / "audio"
STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
LENGTHS = {"w": 4.0, "h": 2.0, "q": 1.0, "e": 0.5, "s": 0.25}
QUALITIES = {
    "": (0, 4, 7), "m": (0, 3, 7), "7": (0, 4, 7, 10), "m7": (0, 3, 7, 10), "maj7": (0, 4, 7, 11), "6": (0, 4, 7, 9),
    "m6": (0, 3, 7, 9), "9": (0, 4, 7, 10, 14), "m9": (0, 3, 7, 10, 14), "dim": (0, 3, 6), "dim7": (0, 3, 6, 9),
    "m7b5": (0, 3, 6, 10), "7b9": (0, 4, 7, 10, 13), "sus": (0, 5, 7), "+": (0, 4, 8), "69": (0, 4, 7, 9, 14), "5": (0, 7),
}
NOTE = re.compile(r"^((?:[A-G][#b]?-?\d)(?:\+[A-G][#b]?-?\d)*|r)([whqes])([.t]?)(?:\*([01](?:\.\d+)?|\.\d+))?$")
CHORD = re.compile(r"^([A-G][#b]?)(maj7|m7b5|dim7|7b9|dim|sus|69|m7|m6|m9|m|6|7|9|\+|5|)(?:/([A-G][#b]?))?$")
DEFAULT_VELOCITY = 0.8
# Voices band.py plays with no pitch, and those it plays with one (test_music.py holds the two lists together).
DRUMS = {
    "clave", "maracas", "guiro", "guiro_short", "guayo", "conga", "tumba", "quinto", "conga_slap", "conga_heel", "conga_toe",
    "bongo_hi", "bongo_lo", "bongo_finger", "timbal_hi", "timbal_lo", "cascara", "campana", "campana_neck", "sarten", "shekere",
    "snare", "bombo", "cymbal", "clap", "wood_block"}
PITCHED = {
    "tres", "guitar", "bass", "piano", "marimba", "music_box", "vibes", "marimbula", "trumpet", "trumpet_mute", "trombone",
    "trombone_wah", "corneta", "clarinet", "flute", "whistle", "violins", "tuba", "piccolo"}


# --- what each player knows by heart ----------------------------------------------------------------

def _drum(bars, fill=None, **strokes):
    return {"kind": "drum", "bars": bars, "fill": fill, "strokes": strokes}


def _chords(bars, **more):
    return dict({"kind": "chords", "bars": bars}, **more)


def _bass(bars):
    return {"kind": "bass", "bars": bars}


_CONGA = dict(h=("conga_heel", 0.6), t=("conga_toe", 0.5), S=("conga_slap", 0.75), o=("conga", 0.8), O=("conga", 0.6), u=("tumba", 0.8), s=("conga_slap", 0.45), q=("quinto", 0.8), Q=("quinto", 0.6))
_BONGO = dict(M=("bongo_hi", 0.8), m=("bongo_hi", 0.45), f=("bongo_finger", 0.6), L=("bongo_lo", 0.8), l=("bongo_lo", 0.5))
_TIMBAL = dict(H=("timbal_hi", 0.85), h=("timbal_hi", 0.5), L=("timbal_lo", 0.85), l=("timbal_lo", 0.5), c=("cascara", 0.8), k=("cascara", 0.5), C=("cymbal", 0.8), b=("campana", 0.75), n=("campana_neck", 0.6))
_GUIRO = dict(G=("guiro", 0.8), g=("guiro", 0.5), i=("guiro_short", 0.7), j=("guiro_short", 0.45))

# Two-bar patterns are written for the clave 2-3; a piece in 3-2 turns their bars round.
PATTERNS = {
    # the key
    "clave_son": _drum(["..x.x...", "x..x..x."], x=("clave", 0.8)),
    "clave_rumba": _drum(["..x.x...", "x..x...x"], x=("clave", 0.8)),
    "clave_68": _drum(["x.x..x.x.x.."], x=("clave", 0.75)),
    # shakers and scrapers
    "maracas": _drum(["XxyxXxyx"], X=("maracas", 0.85), x=("maracas", 0.40), y=("maracas", 0.62)),
    "maracas_soft": _drum(["X.yxX.yx"], X=("maracas", 0.7), x=("maracas", 0.35), y=("maracas", 0.45)),
    "maracas_habanera": _drum(["X.xyX.X."], X=("maracas", 0.75), x=("maracas", 0.35), y=("maracas", 0.5)),
    "guiro_cha": _drum(["G-ijG-ij"], **_GUIRO),
    "guiro_danzon": _drum(["G-ijijG-", "G-G-G-G-"], **_GUIRO),
    "guiro_guaracha": _drum(["G-ijG-ij", "G-ijGiGi"], **_GUIRO),
    "guayo": _drum(["xyyxyyxyyxyyxyyx"], x=("guayo", 0.75), y=("guayo", 0.35)),
    "guayo_changui": _drum(["x.yyx.yyx.yyx.yy"], x=("guayo", 0.8), y=("guayo", 0.45)),
    "shekere_68": _drum(["x..x..x..x.."], x=("shekere", 0.75)),
    "shekere": _drum(["x...y...x...y..."], x=("shekere", 0.75), y=("shekere", 0.5)),
    # hands on skins
    "conga_marcha": _drum(["htSthtoo", "htSuutoo"], "h.SSqqoo", **_CONGA),
    "conga_cha": _drum(["htSthtoo"], "htSShSoo", **_CONGA),
    "conga_bolero": _drum(["h.t.S.t.h.o.o.t."], **_CONGA),
    "conga_guaguanco": _drum(["t.s.o...t.s.u.u.", "t.s.o..ot.s.u..."], **_CONGA),
    "quinto_talk": _drum(["....q.Q.....s...", "q..q....Qs..q..."], **_CONGA),
    "conga_68": _drum(["h.sh.oh.su.o"], **_CONGA),
    "conga_comparsa": _drum(["o.OOo.sOo.OOu.u."], "o.o.ssssooooSSSS", **_CONGA),
    "bongo_martillo": _drum(["MfmfMfLf"], "MmMmLLll", **_BONGO),
    "bongo_bolero": _drum(["..mm..mmM.mmL.mm"], "..mm..mmMmMmL.L.", **_BONGO),
    "bongo_monte": _drum(["M.fM.fL.fMf.L.L.", "..M.fLf.M.L..LfM"], **_BONGO),
    "bombo_conga": _drum(["x...x...x..X...."], x=("bombo", 0.6), X=("bombo", 1.0)),
    "bombo_march": _drum(["x...x..."], x=("bombo", 0.7)),
    "bombo_68": _drum(["x....x..x..."], x=("bombo", 0.8)),
    # sticks, bells and pans
    "cascara": _drum(["c.c.cc.cc.cc.c.c"], "c.c.H.H.L.L.HHLL", **_TIMBAL),
    "timbal_danzon": _drum(["H.hhL.hhL.hhl.h.", "H...h.h.L...l.l."], "H.HHL.LLHHHHL.C.", **_TIMBAL),
    "campana_mambo": _drum(["b.nnb.nnb.nnbnnn", "b.b.nnb.nnb.nnb."], **_TIMBAL),
    "campana_son": _drum(["b.nnb.nn"], **_TIMBAL),
    "campana_cha": _drum(["b.b.b.b."], b=("campana_neck", 0.75)),
    "campana_68": _drum(["b.b.bb.b.b.b"], b=("campana", 0.7)),
    "sartenes": _drum(["x.yxx.yxx.yxxyxy"], x=("sarten", 0.75), y=("sarten", 0.4)),
    "redoblante": _drum(["x.yyx.yyx.yyxyyy"], "x.xxx.xxxxxxxxxx", x=("snare", 0.75), y=("snare", 0.3)),
    "snare_march": _drum(["x..yx.x.x..yxxxx"], x=("snare", 0.7), y=("snare", 0.4)),
    "claps": _drum(["....x.......x..."], x=("clap", 0.75)),
    "claps_clave": _drum(["....x...x.......", "x.....x.....x..."], x=("clap", 0.75)),
    "wood_tick": _drum(["x.y.x.y."], x=("wood_block", 0.75), y=("wood_block", 0.45)),
    "timbal_hits": _drum(["........", "......HH", "........", "....H.LL"], "H.HHLLHL", **_TIMBAL),
    "timbal_fanfare": _drum(["L.h.H.hhHHHHHHHH", "C.....C.C......."], **_TIMBAL),
    "cha_stop": _drum(["........", "........", "xxx....."], x=("guiro_short", 0.85)),
    "cha_stop_conga": _drum(["o---o---", "u-------", "ooo-...."], **_CONGA),
    "maracas_68": _drum(["X.xyx."], X=("maracas", 0.7), x=("maracas", 0.35), y=("maracas", 0.5)),
    "wood_march": _drum(["x...y...x...y..."], x=("wood_block", 0.7), y=("wood_block", 0.4)),
    # the bass
    "bass_tumbao": _bass(["---f--R-"]),
    "bass_son": _bass(["r--f--R-", "---f--R-"]),
    "bass_cha": _bass(["r--fr.R-", "---fr.R-"]),
    "bass_guajira": _bass(["r--fe-f-"]),
    "bass_bolero": _bass(["r---f-e-"]),
    "bass_habanera": _bass(["r--fe-f-"]),
    "bass_danzon": _bass(["r---f---", "r-f-e-n-"]),
    "bass_mambo": _bass(["r..f..R-", "..rfr.R-"]),
    "bass_march": _bass(["r.f."]),
    "bass_waltz68": _bass(["r--f--"]),
    "bass_68": _bass(["r-----f--e--"]),
    "bass_conga": _bass(["r...f...e..f...."]),
    "bass_marimbula": _bass(["r..f..e.", "..ff..R-"]),
    "bass_long": _bass(["r-------"]),
    "bass_two": _bass(["r---f---"]),
    # chords
    "tres_guajeo": _chords(["0.12.132", ".21.3.21"]),
    "tres_changui": _chords(["01.21.31", ".12.13.2"]),
    "tres_guajira": _chords(["0.123.21", "0.1232.1"]),
    "piano_montuno": _chords(["a.0a.1.a", ".1.a.1.a"]),
    "piano_cha": _chords([".a.a.a.a"]),
    "piano_danzon": _chords(["a.aa.aa.", "a.a.a.a."]),
    "piano_soft": _chords(["a---..a-"]),
    "guitar_arpeggio": _chords(["01232123"], count=4),
    "guitar_bolero": _chords(["0.123.21"], count=4),
    "guitar_strum": _chords(["a.a.aa.a"]),
    "guitar_habanera": _chords(["0--hh-h-"], count=3),
    "guitar_68": _chords(["012321"], count=4),
    "guitar_68_wide": _chords(["0.12.31.23.1"], count=4),
    "guitar_waltz": _chords(["0.a.a."], count=4),
    "vibes_pad": _chords(["a-------"]),
    "marimba_roll": _chords(["0.2.1.3.0.2.1.2."], count=4),
    "violins_guajeo": _chords([".0.1.2.1", "0.12.1.2"]),
    "violins_pad": _chords(["h-------"]),
    "brass_stab": _chords(["......aa", "..a....."]),
    "march_off": _chords([".a.a"]),
    "horn_chug": _chords([".h.h.h.h"]),
}


# --- reading the score ----------------------------------------------------------------------------------

def load_score(folder=SCORE):
    """Every piece, by its file's name."""
    pieces = []
    for path in sorted(pathlib.Path(folder).glob("*.json")):
        with open(path, encoding="utf-8") as handle:
            piece = json.load(handle)
        if piece.get("id") != path.stem:
            raise ValueError(f"{path.name} holds the piece {piece.get('id')!r}")
        pieces.append(piece)
    return pieces


def midi(name):
    """A4 is 69."""
    step = STEPS.get(name[:1])
    rest = name[1:]
    if step is None:
        raise ValueError(f"not a note: {name}")
    if rest[:1] in ("#", "b"):
        step += 1 if rest[0] == "#" else -1
        rest = rest[1:]
    if not rest.lstrip("-").isdigit():
        raise ValueError(f"not a note: {name}")
    return 12 * (int(rest) + 1) + step


def pitch_class(name):
    return midi(name + "4") % 12


def chord(text):
    """(root, the notes above it, bass), as pitch classes and steps."""
    found = CHORD.match(text)
    if not found:
        raise ValueError(f"not a chord: {text}")
    root = pitch_class(found.group(1))
    return root, QUALITIES[found.group(2)], pitch_class(found.group(3)) if found.group(3) else root


def bars_of(text):
    if isinstance(text, list):
        text = "|".join(phrase.strip().strip("|") for phrase in text)
    return [bar.split() for bar in text.strip().strip("|").split("|")]


def chord_bars(text):
    """[[chord, ...] a bar]: the chords of each bar, evenly apart."""
    bars = []
    for tokens in bars_of(text):
        if tokens == ["%"]:
            if not bars:
                raise ValueError("% with no bar before it")
            bars.append(bars[-1])
            continue
        if not tokens:
            raise ValueError("a bar with no chord")
        bars.append([chord(t) for t in tokens])
    return bars


def read_line(text, meter):
    """[(beat, beats, [midi, ...], velocity)] of a line, each bar checked to fill its meter; and its bars."""
    notes = []
    bars = bars_of(text)
    for index, tokens in enumerate(bars):
        beat = 0.0
        for token in tokens:
            found = NOTE.match(token)
            if not found:
                raise ValueError(f"bar {index + 1}: not a note: {token}")
            beats = LENGTHS[found.group(2)] * {"": 1.0, ".": 1.5, "t": 2.0 / 3.0}[found.group(3)]
            if found.group(1) != "r":
                velocity = float(found.group(4)) if found.group(4) else DEFAULT_VELOCITY
                notes.append((index * meter + beat, beats, [midi(n) for n in found.group(1).split("+")], velocity))
            beat += beats
        if abs(beat - meter) > 1e-6:
            raise ValueError(f"bar {index + 1} is {beat:g} beats long, not {meter:g}")
    return notes, len(bars)


def voicing(harmony, center, count):
    """`count` notes of the chord, one above the other, whose middle is nearest `center`."""
    root, tones, _ = harmony
    classes = sorted({(root + t) % 12 for t in tones})
    ladder = [12 * octave + c for octave in range(1, 9) for c in classes]
    best = min(range(len(ladder) - count + 1), key=lambda i: (abs(sum(ladder[i:i + count]) / count - center), i))
    return ladder[best:best + count]


def bass_note(harmony, role, low, following):
    root, tones, floor = harmony
    if role in "RFn":
        root, tones, floor = following
    base = low + (floor - low) % 12
    if role in "rR":
        return base
    if role == "e":
        return base + 12
    if role == "n":
        return base - 1 if base - 1 >= low - 2 else base + 11
    fifth = next((t for t in tones if t in (6, 7, 8)), 7)
    third = next((t for t in tones if t in (3, 4, 5)), 4)
    step = (root + (fifth if role in "fF" else third) - low) % 12 + low
    return step


# --- the arrangement --------------------------------------------------------------------------------------

def beats_of(piece):
    meter = float(piece.get("meter", 4))
    return meter * sum(len(chord_bars(piece["sections"][name]["chords"])) for name in piece["form"])


def seconds_of(piece):
    return beats_of(piece) * 60.0 / float(piece["bpm"]) + float(piece.get("ring_s", 0.0) if piece.get("once") else 0.0)


def arrange(piece):
    """Every note of the piece: [(start beat, beats, voice, midi or 0, velocity, dB, pan or None)]."""
    meter = float(piece.get("meter", 4))
    harmony = []  # (section name, bar in the section, bars in it, [chords])
    for name in piece["form"]:
        bars = chord_bars(piece["sections"][name]["chords"])
        harmony += [(name, i, len(bars), bar) for i, bar in enumerate(bars)]
    notes = []
    for member, seat in piece["band"].items():
        notes += _play_part(piece, member, seat, harmony, meter)
    return sorted(notes, key=lambda n: (n[0], n[2], n[3]))


def _play_part(piece, member, seat, harmony, meter):
    voice_name = seat.get("voice", member)
    volume = float(seat.get("db", 0.0))
    pan = seat.get("pan")
    lift = 12 * int(seat.get("octave", 0))
    notes = []
    first_bar = 0
    for name in piece["form"]:
        section = piece["sections"][name]
        count = len(chord_bars(section["chords"]))
        louder = volume + float(section.get("db", 0.0)) + float(section.get("levels", {}).get(member, 0.0))
        line = section.get("lines", {}).get(member)
        if line is not None:
            gate = float(seat.get("gate", 0.94))
            for beat, beats, pitches, velocity in read_line(line, meter)[0]:
                for p in pitches:
                    for up in ((0, 12) if seat.get("double") else (0,)):
                        notes.append((first_bar * meter + beat, beats * gate, voice_name, p + lift + up, velocity, louder, pan))
        elif "play" in seat and member in section.get("who", []):
            notes += _play_pattern(piece, seat, voice_name, harmony, first_bar, count, meter, louder, pan, section.get("fill", True))
        first_bar += count
    return notes


def _play_pattern(piece, seat, voice_name, harmony, first, count, meter, volume, pan, fills):
    pattern = PATTERNS[seat["play"]]
    turned = piece.get("clave", "2-3") == "3-2"
    notes = []
    held = None  # the note a `-` goes on holding: indexes of `notes`
    for i in range(count):
        bars = pattern["bars"]
        grid = bars[(first + i + (1 if turned and len(bars) == 2 else 0)) % len(bars)]
        if pattern["kind"] == "drum" and pattern["fill"] and fills and i == count - 1 and count >= 4 and seat.get("fills", True):
            grid = pattern["fill"]
        here = harmony[first + i][3]
        following = harmony[(first + i + 1) % len(harmony)][3][0]
        step = meter / len(grid)
        for k, char in enumerate(grid):
            beat = (first + i) * meter + k * step
            if char == "-":
                if held:
                    for index in held:
                        n = notes[index]
                        notes[index] = n[:1] + (n[1] + step,) + n[2:]
                continue
            held = None
            if char == ".":
                continue
            which = min(int(k * len(here) / len(grid)), len(here) - 1)
            now = here[which]
            after = here[which + 1] if which + 1 < len(here) else following
            if pattern["kind"] == "drum":
                drum, velocity = pattern["strokes"][char]
                notes.append((beat, step, drum, 0, velocity, volume, pan))
                held = [len(notes) - 1]
                continue
            if pattern["kind"] == "bass":
                pitches = [bass_note(now, char, int(seat.get("low", 28)), after)]
                velocity = 0.85 if char in "rR" else 0.72
                gate = 0.96
            else:
                size = int(seat.get("count", pattern.get("count", 3 if len(now[1]) < 4 else 4)))
                # A chord struck in the last eighth of a bar is already the next one's.
                stack = voicing(after if k == len(grid) - 1 and len(grid) >= 8 and k % 2 else now, float(seat.get("center", 64)), size)
                if char == "a":
                    pitches = stack
                elif char == "l":
                    pitches = stack[:2]
                elif char == "h":
                    pitches = stack[-2:]
                elif char == "o":
                    pitches = [stack[0], stack[-1]]
                else:
                    index = int(char)
                    pitches = [stack[index] if index < len(stack) else stack[index - len(stack)] + 12]
                velocity = 0.82 if k % 2 == 0 else 0.72
                gate = float(seat.get("gate", 0.9))
            held = []
            for p in pitches:
                for up in ((0, 12) if seat.get("double") else (0,)):
                    notes.append((beat, step * gate, voice_name, p + up + 12 * int(seat.get("octave", 0)), velocity, volume, pan))
                    held.append(len(notes) - 1)
    return notes


def _swung(beat, swing):
    """The second and the fourth sixteenth of a beat come `swing` of a sixteenth late."""
    part = beat % 1.0
    if swing and (abs(part - 0.25) < 0.02 or abs(part - 0.75) < 0.02):
        return beat + 0.25 * swing
    return beat


# --- the key ----------------------------------------------------------------------------------------

# How much a note belongs to a key, from its tonic up: the tonic's chord most, the rest of the scale less. A minor key
# has both its sevenths.
MAJOR = (2, 0, 1, 0, 2, 1, 0, 2, 0, 1, 0, 1)
MINOR = (2, 0, 1, 2, 0, 1, 0, 2, 1, 0, 1, 1)
# The furthest a tune is moved: more is another instrument.
FURTHEST_STEP = 3


def _alike(one, other):
    """The correlation of two rows of twelve."""
    a, b = sum(one) / 12.0, sum(other) / 12.0
    spread = sum((x - a) ** 2 for x in one) * sum((y - b) ** 2 for y in other)
    return sum((x - a) * (y - b) for x, y in zip(one, other)) / spread ** 0.5


def key_of(weights):
    """(tonic 0 to 11, minor or not) of the key that twelve weights, C first, are most like."""
    return max((_alike(weights[tonic:] + weights[:tonic], scale), tonic, minor)
               for tonic in range(12) for minor, scale in ((False, MAJOR), (True, MINOR)))[1:]


def key_step(piece):
    """a-tono: how many semitones a short tune written in C moves while `piece` is heard, to be in its key (the bank's
    `key_step`). 0 when the piece's own scale has all of C major's notes but one, which is near enough, and when no one
    answer holds for two thirds of its bars."""
    meter = float(piece.get("meter", 4))
    notes = [n for n in arrange(piece) if n[2] in PITCHED]
    bars = {}  # step -> bars that ask for it
    first = 0
    for name in piece["form"]:
        count = len(chord_bars(piece["sections"][name]["chords"]))
        weights = [0.0] * 12
        for beat, beats, _voice, pitch, *_ in notes:
            if first * meter <= beat < (first + count) * meter:
                weights[pitch % 12] += beats
        first += count
        if not any(weights):
            continue  # drums alone
        tonic, minor = key_of(weights)
        major = (tonic + (3 if minor else 0)) % 12
        sharps = (major * 7 + 5) % 12 - 5  # of its signature, flats below 0
        up = (major + 5) % 12 - 5
        step = 0 if abs(sharps) <= 1 or abs(up) > FURTHEST_STEP else up
        bars[step] = bars.get(step, 0) + count
    step = max(bars, key=lambda s: bars[s], default=0)
    return step if bars and 3 * bars[step] >= 2 * sum(bars.values()) else 0


def problems(piece):
    """What is wrong with a piece, a line each."""
    found = []
    pid = piece.get("id", "?")
    meter = float(piece.get("meter", 4))
    for member, seat in piece["band"].items():
        name = seat.get("voice", member)
        play = seat.get("play")
        if play is not None and play not in PATTERNS:
            found.append(f"{pid}: {member} knows no pattern {play}")
        drums = play in PATTERNS and PATTERNS[play]["kind"] == "drum"
        if not drums and name not in PITCHED:
            found.append(f"{pid}: {member} has no voice {name}")
    for name in piece["form"]:
        if name not in piece["sections"]:
            found.append(f"{pid}: no section {name}")
    for name, section in piece["sections"].items():
        if name not in piece["form"]:
            found.append(f"{pid}: section {name} is never played")
        try:
            count = len(chord_bars(section["chords"]))
        except ValueError as error:
            found.append(f"{pid}: {name}: {error}")
            continue
        for member in section.get("who", []):
            if member not in piece["band"] or "play" not in piece["band"][member]:
                found.append(f"{pid}: {name}: {member} has no pattern to play")
        for member, line in section.get("lines", {}).items():
            if member not in piece["band"]:
                found.append(f"{pid}: {name}: nobody called {member}")
                continue
            try:
                _, long = read_line(line, meter)
            except ValueError as error:
                found.append(f"{pid}: {name}: {member}: {error}")
                continue
            if long != count:
                found.append(f"{pid}: {name}: {member} plays {long} bars of {count}")
    return found


# --- the files ------------------------------------------------------------------------------------------------

def folder_of(piece):
    return "sfx" if piece.get("once") else "loops"


def score_hash(piece):
    """What the piece is made of: its notes, and the patterns its players use."""
    used = sorted({seat["play"] for seat in piece["band"].values() if "play" in seat})
    told = {k: v for k, v in piece.items() if k != "about"}
    text = json.dumps([told, {p: PATTERNS[p] for p in used if p in PATTERNS}], sort_keys=True, ensure_ascii=False)
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def band_hash():
    """The instruments the pieces were played on (band.py, whatever its line ends)."""
    text = (ROOT / "tools" / "audio" / "band.py").read_text(encoding="utf-8")
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:16]


def file_hash(path):
    return hashlib.sha256(pathlib.Path(path).read_bytes()).hexdigest()[:16]


def ogg_frames(path):
    """(sample rate, channels, frames) of an Ogg Vorbis file, from its first and last pages."""
    data = pathlib.Path(path).read_bytes()
    head = data.find(b"\x01vorbis")
    if data[:4] != b"OggS" or head < 0:
        raise ValueError(f"{path} is not Ogg Vorbis")
    channels = data[head + 11]
    rate = struct.unpack_from("<I", data, head + 12)[0]
    last = data.rfind(b"OggS")
    return rate, channels, struct.unpack_from("<q", data, last + 6)[0]


def load_lock(path=LOCK):
    if not pathlib.Path(path).exists():
        return {}
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)["pieces"]


def save_lock(lock, path=LOCK):
    """Writes the lock whole or not at all."""
    told = {"about": "What each score of tools/audio/score was rendered to by tools/audio/music.py. Never edited by hand.",
            "pieces": {k: lock[k] for k in sorted(lock)}}
    pathlib.Path(path).write_text(json.dumps(told, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")


def check(pieces, lock, out_root=DEFAULT_OUT):
    """What is stale: a score or the band changed since its render, a file that is not the one rendered, one too many."""
    found = []
    band_now = band_hash()
    for piece in pieces:
        pid = piece["id"]
        entry = lock.get(pid)
        path = pathlib.Path(out_root) / folder_of(piece) / f"{pid}.ogg"
        if entry is None or not path.exists():
            found.append(f"{pid} was never rendered")
        elif entry["score"] != score_hash(piece):
            found.append(f"{pid}'s score changed since it was rendered")
        elif entry.get("band") != band_now:
            found.append(f"{pid} was rendered by another band.py")
        elif entry["file"] != file_hash(path):
            found.append(f"{pid}.ogg is not the file that was rendered")
    for pid in lock:
        if pid not in {p["id"] for p in pieces}:
            found.append(f"{pid} has no score any more")
    return found


# --- playing it (numpy and scipy, through band.py) ----------------------------------------------------------------

def render(piece):
    """The stereo samples (2, n) at band.RATE."""
    sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
    import band
    wrong = problems(piece)
    if wrong:
        raise ValueError("; ".join(wrong))
    beat_s = 60.0 / float(piece["bpm"])
    swing = float(piece.get("swing", 0.0))
    notes = [(_swung(b, swing) * beat_s, long * beat_s, v, m, vel, db, pan) for b, long, v, m, vel, db, pan in arrange(piece)]
    mix = band.play(notes, seconds_of(piece), int(piece.get("seed", 7)), piece.get("room", "patio"), float(piece.get("wet", 1.0)))
    return band.desk(mix, float(piece.get("loud_db", -17.0)), small_speaker=bool(piece.get("speaker", False)))


def write_wav(samples, path):
    import band
    import numpy as np
    data = np.clip(np.round(samples.T * 32767.0), -32768, 32767).astype("<i2").tobytes()
    with wave.open(str(path), "wb") as writer:
        writer.setnchannels(samples.shape[0])
        writer.setsampwidth(2)
        writer.setframerate(band.RATE)
        writer.writeframes(data)


def build(piece, out_root=DEFAULT_OUT, wav_dir=None, quality=2.0):
    """Renders one piece to its Ogg file; returns its lock entry."""
    import mix as desk_check
    samples = render(piece)
    path = pathlib.Path(out_root) / folder_of(piece) / f"{piece['id']}.ogg"
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        raw = pathlib.Path(tmp) / "piece.wav"
        write_wav(samples, raw)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(raw), "-c:a", "libvorbis", "-q:a", str(quality), "-map_metadata", "-1",
                        "-fflags", "+bitexact", "-flags:a", "+bitexact", str(path)], check=True)
        if wav_dir:
            pathlib.Path(wav_dir).mkdir(parents=True, exist_ok=True)
            (pathlib.Path(wav_dir) / f"{piece['id']}.wav").write_bytes(raw.read_bytes())
        loud = desk_check.loudest_window_db(raw, 0.05)
        held = desk_check.sustain_db(raw, 0.4)
    return {"score": score_hash(piece), "band": band_hash(), "file": file_hash(path), "seconds": round(samples.shape[1] / 44100.0, 3),
            "frames": int(samples.shape[1]), "loudest_db": round(loud, 2), "held_db": round(held, 2)}


def _build_one(job):
    sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
    piece, out_root, wav_dir = job
    return piece["id"], build(piece, out_root, wav_dir)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--only", default="", help="these pieces, by id, whether they changed or not")
    parser.add_argument("--all", action="store_true", help="every piece, not only those that changed since their render")
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    parser.add_argument("--wav", default=None, help="also write each piece as a WAV here (to listen or measure)")
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--check", action="store_true", help="write nothing; fail if anything is stale")
    args = parser.parse_args(argv)
    pieces = load_score()
    if args.check:
        wrong = [line for piece in pieces for line in problems(piece)] + check(pieces, load_lock())
        for line in wrong:
            print(line)
        return 1 if wrong else 0
    only = {s for s in args.only.split(",") if s}
    lock = load_lock()
    stale = {line.split("'s ")[0].split(".ogg")[0].split(" ")[0] for line in check(pieces, lock, args.out)}
    chosen = [p for p in pieces if p["id"] in only or not only and (args.all or p["id"] in stale)]
    wrong = [line for piece in chosen for line in problems(piece)]
    if wrong:
        print("\n".join(wrong), file=sys.stderr)
        return 1
    here = {p["id"] for p in pieces}
    if not chosen:
        if set(lock) - here:
            save_lock({k: v for k, v in lock.items() if k in here})
        print("every piece is as its score says")
        return 0
    import multiprocessing
    with multiprocessing.Pool(max(1, min(args.jobs, len(chosen)))) as pool:
        for pid, entry in pool.imap_unordered(_build_one, [(p, args.out, args.wav) for p in chosen]):
            lock[pid] = entry
            print(f"{pid} {entry['seconds']} s")
    save_lock({k: v for k, v in lock.items() if k in here})
    return 0


if __name__ == "__main__":
    sys.exit(main())
