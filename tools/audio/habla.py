"""Build what the game's people talk with (openspec change la-habladera) from its recipe, habla.json.

Nobody in the game has a voice yet: each person talks with an instrument, a syllable a note, and the line
is on the screen. A voice here is that instrument saying the five vowels, one short file each, so the game
can say any line in any language with them. Every one is synthesised from the numbers in the recipe:
overtones over a note, the instrument's own resonances, and a mouth (a plunger, a hand, a cheek) that
opens on the vowel. No recording is used and nothing in it is a human voice.

    python3 tools/audio/habla.py            renders the voices that changed since their render
    python3 -I tools/audio/habla.py --check  writes nothing; fails if a file is not the recipe's render

Rendering needs numpy and scipy. The check needs neither: habla_lock.json keeps, for each voice, the hash
of its recipe, of this file and of each file it made, as music.py's lock does.
"""
import argparse
import hashlib
import json
import math
import pathlib
import sys
import wave

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parent.parent
RECIPE = HERE / "habla.json"
LOCK = HERE / "habla_lock.json"
OUT = ROOT / "game" / "assets" / "audio" / "habla"
RATE = 22050
# Rendered at twice the rate and halved, so a rasped note does not fold back down.
OVER = 2
PEAK = 0.89
# How loud every syllable is heard: its loudest 50 ms (dBFS), so no vowel is left behind.
LEVEL_DB = -14.0
VOWELS = ("a", "e", "i", "o", "u")
FIELDS = {"id", "about", "hz", "partials", "odd", "body", "mouth", "breath", "drive", "reeds", "shake", "scoop", "attack_s", "long_s"}


def load(path=RECIPE):
    return json.loads(pathlib.Path(path).read_text(encoding="utf-8"))


def file_name(voice_id, vowel):
    return f"{voice_id}_{vowel}.wav"


def problems(recipe):
    """What is wrong with the recipe, a line each."""
    wrong = []
    if tuple(recipe["vowels"]) != VOWELS:
        wrong.append("the vowels are a, e, i, o, u, in that order")
    seen = set()
    for voice in recipe["voices"]:
        vid = voice.get("id", "?")
        if set(voice) != FIELDS:
            wrong.append(f"{vid}: {sorted(set(voice) ^ FIELDS)} missing or unknown")
            continue
        if vid in seen or not vid.startswith("habla_"):
            wrong.append(f"{vid}: a voice's id is its own and starts with habla_")
        seen.add(vid)
        if not 60.0 <= voice["hz"] <= 1200.0:
            wrong.append(f"{vid}: {voice['hz']} Hz is no speaking note")
        if not 0.08 <= voice["long_s"] <= 0.22:
            wrong.append(f"{vid}: a syllable lasts 0.08 to 0.22 s, not {voice['long_s']}")
        if not 0.0 <= voice["mouth"] <= 1.0:
            wrong.append(f"{vid}: mouth is 0 to 1")
    return wrong


# --- the render (numpy) ----------------------------------------------------------------------------

def syllable(voice, vowel, vowel_name):
    """`voice` saying one vowel, as samples at RATE."""
    import numpy as np
    from scipy import signal
    rate = RATE * OVER
    seconds = voice["long_s"] * vowel["long"]
    release = 0.035
    t = np.arange(int((seconds + release) * rate)) / rate
    seed = int.from_bytes(hashlib.sha256(f"{voice['id']}|{vowel_name}".encode()).digest()[:4], "little")
    rng = np.random.default_rng(seed)
    # A spoken note: it slides in, leans up on the vowel and sags as the breath ends.
    cents = vowel["cents"] - voice["scoop"] * np.exp(-t / 0.018) - 70.0 * np.clip((t - 0.55 * seconds) / max(0.45 * seconds, 0.01), 0.0, 1.5)
    shake_hz, shake_deep = voice["shake"]
    hz = voice["hz"] * 2.0 ** (cents / 1200.0)
    phase = 2.0 * math.pi * np.cumsum(hz) / rate
    env = np.clip(t / voice["attack_s"], 0.0, 1.0) ** 0.7 * (1.0 - 0.25 * np.clip(t / seconds, 0.0, 1.0))
    env = env * np.clip((seconds + release - t) / release, 0.0, 1.0) ** 1.3
    env = env * (1.0 + shake_deep * np.sin(2.0 * math.pi * shake_hz * t + 1.0))
    # The mouth: shut on the consonant, open on the vowel, half shut again as it ends.
    opening = np.sin(0.5 * math.pi * np.clip(t / 0.045, 0.0, 1.0)) * (1.0 - 0.45 * np.clip((t - 0.7 * seconds) / (0.3 * seconds + release), 0.0, 1.0))
    centre = 330.0 * (vowel["mouth_hz"] / 330.0) ** opening
    width = 0.8 * vowel["wide_hz"] + 0.2 * vowel["wide_hz"] * opening
    out = np.zeros_like(t)
    for detune in ([0.0] if not voice["reeds"] else [-0.5 * voice["reeds"], 0.5 * voice["reeds"]]):
        line = phase * 2.0 ** (detune / 1200.0)
        for k in range(1, 60):
            f = voice["hz"] * k
            if f > 8500.0:
                break
            if voice["odd"] and k % 2 == 0:
                share = 0.12
            else:
                share = 1.0
            body = sum(g * math.exp(-0.5 * ((f - c) / w) ** 2) for c, w, g in voice["body"]) + 0.06
            mouth = (1.0 - voice["mouth"]) + voice["mouth"] * (0.10 + 1.15 * np.exp(-0.5 * ((f - centre) / width) ** 2))
            out += share * body * mouth * k ** -voice["partials"] * np.sin(k * line + 0.37 * k * k)
    out = out / max(float(np.max(np.abs(out))), 1e-9)
    if voice["drive"]:
        out = np.tanh((1.0 + 2.0 * voice["drive"]) * out) / math.tanh(1.0 + 2.0 * voice["drive"])
        # What a rasp adds goes through the same mouth.
        sos = signal.butter(2, [120.0, min(2.6 * vowel["mouth_hz"] + 900.0, 9000.0)], "band", fs=rate, output="sos")
        out = signal.sosfilt(sos, out)
    air = signal.sosfilt(signal.butter(1, [max(0.7 * vowel["mouth_hz"], 500.0), min(3.0 * vowel["mouth_hz"], 9000.0)], "band", fs=rate, output="sos"), rng.normal(0.0, 1.0, len(t)))
    out = (out + 3.0 * voice["breath"] * air * (0.6 + 1.2 * np.exp(-t / 0.02))) * env
    out = signal.sosfilt(signal.butter(2, 55.0, "high", fs=rate, output="sos"), out)
    out = signal.resample_poly(out, 1, OVER)
    window = int(0.05 * RATE)
    loudest = math.sqrt(float(np.max(np.convolve(out ** 2, np.ones(window) / window, "valid"))))
    out = out * 10.0 ** (LEVEL_DB / 20.0) / max(loudest, 1e-9)
    peak = float(np.max(np.abs(out)))
    out = out if peak <= PEAK else np.tanh(out / PEAK * 1.0) * PEAK
    fade = int(0.003 * RATE)
    out[-fade:] *= np.linspace(1.0, 0.0, fade)
    out[0] = 0.0
    return out


def write_wav(path, samples):
    import numpy as np
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "wb") as out:
        out.setnchannels(1)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes((np.clip(samples, -1.0, 1.0) * 32767.0).astype("<i2").tobytes())


# --- the lock --------------------------------------------------------------------------------------

def _hash(data):
    return hashlib.sha256(data).hexdigest()[:16]


def recipe_hash(voice, vowels):
    said = {k: v for k, v in voice.items() if k != "about"}
    return _hash(json.dumps([said, vowels], sort_keys=True).encode())


def code_hash():
    """The render's own lines: from `syllable` to the lock's."""
    text = pathlib.Path(__file__).read_text(encoding="utf-8")
    return _hash(text[text.index("def syllable("):text.index("# --- the lock")].encode())


def load_lock():
    return json.loads(LOCK.read_text(encoding="utf-8")) if LOCK.exists() else {}


def check(recipe, lock, out=OUT):
    """Every voice whose files are not the render of its recipe: [(id, why)]."""
    stale = []
    for voice in recipe["voices"]:
        kept = lock.get(voice["id"])
        if kept is None:
            stale.append((voice["id"], "was never rendered"))
        elif kept["recipe"] != recipe_hash(voice, recipe["vowels"]) or kept["code"] != code_hash():
            stale.append((voice["id"], "changed since its render"))
        else:
            for vowel in VOWELS:
                path = pathlib.Path(out) / file_name(voice["id"], vowel)
                if not path.exists() or _hash(path.read_bytes()) != kept["files"][vowel]:
                    stale.append((voice["id"], f"{path.name} is not the file that was rendered"))
                    break
    return stale


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--all", action="store_true", help="every voice, not only those that changed")
    parser.add_argument("--check", action="store_true", help="write nothing; fail if anything is stale")
    args = parser.parse_args(argv)
    recipe = load()
    lock = load_lock()
    wrong = problems(recipe)
    if args.check:
        wrong += [f"{vid}: {why}" for vid, why in check(recipe, lock)]
    if wrong:
        print("\n".join(wrong))
        return 1
    if args.check:
        return 0
    stale = {vid for vid, _ in check(recipe, lock)}
    for voice in recipe["voices"]:
        if not args.all and voice["id"] not in stale:
            continue
        files = {}
        for name in VOWELS:
            path = OUT / file_name(voice["id"], name)
            write_wav(path, syllable(voice, recipe["vowels"][name], name))
            files[name] = _hash(path.read_bytes())
        lock[voice["id"]] = {"recipe": recipe_hash(voice, recipe["vowels"]), "code": code_hash(), "files": files}
        print(f"{voice['id']}: five syllables")
    here = {v["id"] for v in recipe["voices"]}
    LOCK.write_text(json.dumps({k: lock[k] for k in sorted(lock) if k in here}, indent=1) + "\n", encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
