"""The band that plays the game's music (openspec change la-banda): every instrument, made from
scratch, and the room and the mixing desk they play through.

music.py reads the score and hands this module notes; this module gives back sound. It needs numpy and
scipy, which only the machine that renders needs: the checks in CI read the score and its lock file
(music.py), never this module.

Every voice is synthesised here from its physics, roughly: a string is a burst of noise going round a
delay line, a drum is a handful of dying modes and a slap, a trumpet is a set of harmonics that open up
as it is blown harder. So there is nothing to license and no recording is used. Nothing here sings or
speaks. All chance comes from generators seeded by the piece, so a render can be repeated.

A voice function takes (hz, seconds, velocity 0 to 1, rng) and returns mono samples at RATE. What a voice
is worth in the mix (LEVEL_DB, PAN, ROOM) sits in VOICES beside it, and `voice()` brings each one to the
same heard loudness first, so a part's volume in the score means the same on every instrument.
"""
import functools
import math
import zlib

import numpy as np
from scipy import signal

RATE = 44100
TAU = 2.0 * math.pi


# --- small tools -------------------------------------------------------------------------------------

def _time(seconds):
    return np.arange(max(int(round(seconds * RATE)), 1)) / RATE


def _decay(t, tau):
    return np.exp(-t / tau)


def _fade_out(x, seconds):
    n = min(int(seconds * RATE), len(x))
    if n > 0:
        x = x.copy()
        x[-n:] *= np.linspace(1.0, 0.0, n) ** 1.5
    return x


def _fade_in(x, seconds):
    n = min(int(seconds * RATE), len(x))
    if n > 0:
        x = x.copy()
        x[:n] *= np.linspace(0.0, 1.0, n)
    return x


def _band(x, low, high, order=2):
    nyquist = RATE / 2.0
    if low is None:
        sos = signal.butter(order, min(high, nyquist * 0.98), "low", fs=RATE, output="sos")
    elif high is None:
        sos = signal.butter(order, low, "high", fs=RATE, output="sos")
    else:
        sos = signal.butter(order, [low, min(high, nyquist * 0.98)], "band", fs=RATE, output="sos")
    return signal.sosfilt(sos, x)


def _bell(x, hz, gain_db, q=1.0):
    """A peaking equaliser."""
    a = 10.0 ** (gain_db / 40.0)
    w = TAU * hz / RATE
    alpha = math.sin(w) / (2.0 * q)
    b = np.array([1 + alpha * a, -2 * math.cos(w), 1 - alpha * a])
    c = np.array([1 + alpha / a, -2 * math.cos(w), 1 - alpha / a])
    return signal.lfilter(b / c[0], c / c[0], x)


def _modes(t, modes, rng=None, spread=0.0):
    """A struck thing: modes are (Hz, loudness, seconds to die)."""
    out = np.zeros_like(t)
    for hz, loud, tau in modes:
        if hz >= RATE * 0.45:
            continue
        wobble = 1.0 + (rng.uniform(-spread, spread) if rng is not None and spread else 0.0)
        phase = rng.uniform(0.0, 0.6) if rng is not None else 0.0
        out += loud * _decay(t, tau) * np.sin(TAU * hz * wobble * t + phase)
    return out


def _noise(n, rng):
    return rng.standard_normal(n)


# --- strings -----------------------------------------------------------------------------------------

def _string(hz, seconds, rng, bright, t60, damp, pick, soft=1.0):
    """One plucked string. `bright` (0 to 1): how much top the pluck has; `t60`: seconds to die at the
    fundamental; `damp` (0 to 0.5): how much faster the top dies; `pick`: where it is plucked (0 to 0.5)."""
    n = max(int(round(seconds * RATE)), 1)
    period = RATE / hz
    whole = int(math.floor(period - 1.0))
    frac = period - 1.0 - whole
    # The pluck: noise a period long, softened, with a notch where the finger is.
    burst = rng.uniform(-1.0, 1.0, int(math.ceil(period)))
    burst = signal.lfilter([bright], [1.0, bright - 1.0], burst)
    burst -= burst.mean()
    x = np.zeros(n)
    m = min(len(burst), n)
    x[:m] = burst[:m]
    back = int(round(pick * period))
    if back > 0:
        combed = x.copy()
        combed[back:] -= 0.85 * x[:-back]
        x = combed
    if soft < 1.0:
        x = signal.lfilter([soft], [1.0, soft - 1.0], x)
    # Once round the string: tuned to a fraction of a sample, losing a little top each time.
    gain = 10.0 ** (-3.0 * period / RATE / t60)
    lagrange = np.array([
        -frac * (frac - 1) * (frac - 2) / 6.0, (frac + 1) * (frac - 1) * (frac - 2) / 2.0,
        -(frac + 1) * frac * (frac - 2) / 2.0, (frac + 1) * frac * (frac - 1) / 6.0])
    loss = np.array([damp / 2.0, 1.0 - damp, damp / 2.0])
    taps = gain * np.convolve(lagrange, loss)
    start = whole - 1
    a = np.zeros(start + len(taps) + 1)
    a[0] = 1.0
    a[start:start + len(taps)] -= taps
    return signal.lfilter([1.0], a, x)


def _body(x, modes, dry=0.6):
    """The wooden box behind a string."""
    t = _time(0.12)
    box = np.zeros_like(t)
    for hz, loud, tau in modes:
        box += loud * _decay(t, tau) * np.sin(TAU * hz * t)
    box *= 1.0 / max(np.sqrt(np.sum(box ** 2)), 1e-9)
    return dry * x + (1.0 - dry) * signal.fftconvolve(x, box)[: len(x)]


GUITAR_BOX = [(98, 1.0, 0.03), (196, 0.9, 0.025), (244, 0.5, 0.02), (392, 0.5, 0.014), (560, 0.35, 0.01), (820, 0.25, 0.007)]
TRES_BOX = [(130, 0.8, 0.02), (235, 0.9, 0.018), (410, 0.8, 0.013), (690, 0.6, 0.009), (1150, 0.5, 0.006), (2100, 0.35, 0.004)]
BASS_BOX = [(62, 1.0, 0.05), (105, 0.9, 0.04), (180, 0.6, 0.025), (320, 0.4, 0.015), (640, 0.2, 0.008)]


def tres(hz, seconds, velocity, rng):
    """The tres: three double courses of steel, plucked hard. The two strings of a course are never quite
    together, and the lowest course has one of them an octave up."""
    ring = min(seconds + 0.18, 2.2)
    bright = 0.26 + 0.34 * velocity
    first = _string(hz, ring, rng, bright, 1.5, 0.12, 0.13)
    second = _string(hz * (2.0 if hz < 220.0 else 1.0) * 2.0 ** (rng.uniform(3, 7) / 1200.0), ring, rng, bright, 1.3, 0.14, 0.11)
    gap = int(rng.uniform(0.003, 0.008) * RATE)
    x = first
    x[gap:] += 0.8 * second[: len(x) - gap]
    x = _body(x, TRES_BOX, 0.55)
    x += 0.05 * velocity * _band(_noise(len(x), rng), 2500, 7000) * _decay(_time(ring)[: len(x)], 0.006)
    return _damp(_bell(x, 2600, 3.0, 0.9), seconds, 0.09)


def guitar(hz, seconds, velocity, rng):
    """A nylon guitar, thumb and fingers."""
    ring = min(seconds + 0.5, 3.2)
    x = _string(hz, ring, rng, 0.18 + 0.35 * velocity, 2.4 if hz < 200 else 1.7, 0.22, 0.24, 0.8)
    return _damp(_body(x, GUITAR_BOX, 0.5), seconds + 0.25, 0.22)


def bass(hz, seconds, velocity, rng):
    """The double bass, plucked: a round low string and the finger leaving it."""
    ring = min(seconds + 0.12, 2.6)
    t = _time(ring)
    x = _string(hz, ring, rng, 0.10 + 0.14 * velocity, 1.7, 0.42, 0.18, 0.5)
    x = _body(x, BASS_BOX, 0.55)
    x /= max(np.max(np.abs(x)), 1e-9)
    # What the string itself loses so low: its fundamental and its octave.
    x += 0.55 * _decay(t, 0.55)[: len(x)] * np.sin(TAU * hz * t[: len(x)]) * np.minimum(1.0, t[: len(x)] / 0.008)
    x += 0.20 * _decay(t, 0.35)[: len(x)] * np.sin(TAU * 2 * hz * t[: len(x)])
    x += 0.10 * velocity * _band(_noise(len(x), rng), 300, 1800) * _decay(t, 0.012)[: len(x)]
    return _damp(x, seconds, 0.07)


def _damp(x, held, release):
    """The note let go after `held` seconds."""
    start = int(held * RATE)
    fade = int(release * RATE)
    if start + fade < len(x):
        x = x[: start + fade].copy()
        x[start:] *= np.linspace(1.0, 0.0, fade) ** 2
        return x
    return _fade_out(x, min(release, len(x) / RATE))


# --- keys and bars -------------------------------------------------------------------------------------

def piano(hz, seconds, velocity, rng):
    """An upright that has stood by the sea: a little out of tune with itself."""
    ring = min(seconds + 0.15, 4.0)
    t = _time(ring)
    stiff = 0.0004 * (hz / 262.0) ** 1.2
    out = np.zeros_like(t)
    top = min(int(9000 / hz), 40)
    tilt = 1.35 - 0.45 * velocity
    for cents in (-3.2, 3.6):
        base = hz * 2.0 ** (cents / 1200.0)
        for k in range(1, top + 1):
            f = base * k * math.sqrt(1.0 + stiff * k * k)
            if f > RATE * 0.45:
                break
            strike = abs(math.sin(math.pi * k * 0.12)) + 0.05
            loud = strike / k ** tilt * math.exp(-f / (3200.0 + 5200.0 * velocity))
            tau = 1.6 / (1.0 + 0.0011 * f) * (262.0 / hz) ** 0.35
            env = 0.7 * _decay(t, tau * 0.35) + 0.3 * _decay(t, tau * 1.6)
            out += loud * env * np.sin(TAU * f * t + rng.uniform(0, TAU))
    knock = _band(_noise(len(t), rng), 200, 2400) * _decay(t, 0.008)
    out = _fade_in(out, 0.0015) + 0.06 * velocity * knock
    return _damp(out, seconds, 0.10)


def _bar(ratios, taus, louds, click_hz, wood):
    def play(hz, seconds, velocity, rng):
        t = _time(min(max(taus) * 5.0 * max((262.0 / hz) ** 0.5, 0.4), 4.0))
        slow = max((262.0 / hz) ** 0.5, 0.4)
        x = _modes(t, [(hz * r, l * (velocity ** (0.3 * i)), tau * slow) for i, (r, l, tau) in enumerate(zip(ratios, louds, taus))], rng)
        x += wood * velocity * _band(_noise(len(t), rng), click_hz * 0.6, click_hz * 1.6) * _decay(t, 0.004)
        return _fade_out(_fade_in(x, 0.0008), 0.05)
    return play


marimba = _bar((1.0, 3.93, 9.6), (0.42, 0.12, 0.04), (1.0, 0.32, 0.10), 2400, 0.10)
music_box = _bar((1.0, 2.0, 5.4, 8.9), (1.1, 0.7, 0.25, 0.10), (1.0, 0.25, 0.22, 0.08), 5200, 0.05)


def vibes(hz, seconds, velocity, rng):
    """A vibraphone with its fans turning slowly."""
    t = _time(min(seconds + 0.9, 4.5))
    x = _modes(t, [(hz, 1.0, 1.5), (hz * 4.0, 0.22 * velocity, 0.5), (hz * 10.0, 0.05 * velocity, 0.12)], rng)
    x *= 1.0 - 0.32 * (0.5 - 0.5 * np.cos(TAU * 4.6 * t))
    return _damp(_fade_in(x, 0.002), seconds + 0.3, 0.5)


def marimbula(hz, seconds, velocity, rng):
    """The marímbula: steel tongues on a wooden box one sits on, the changüí's bass."""
    t = _time(min(seconds + 0.25, 1.4))
    x = _modes(t, [(hz, 1.0, 0.34), (hz * 2.02, 0.22, 0.16), (hz * 5.9, 0.16 * velocity, 0.05), (hz * 11.3, 0.06 * velocity, 0.02)], rng)
    x += 0.16 * _band(_noise(len(t), rng), 120, 900) * _decay(t, 0.018)
    # The tongue buzzes a little against its bridge.
    x += 0.10 * velocity * _band(np.tanh(6.0 * x), 500, 2600) * _decay(t, 0.10)
    return _damp(_body(_fade_in(x, 0.001), BASS_BOX, 0.6), seconds + 0.05, 0.12)


# --- wind ------------------------------------------------------------------------------------------------

def _line(hz, seconds, rng, scoop_cents, scoop_s, vibrato_hz, vibrato_cents, vibrato_after):
    """The phase of a blown note: it slides up into its pitch and starts to shake once it is held."""
    t = _time(seconds)
    cents = -scoop_cents * _decay(t, scoop_s)
    depth = np.clip((t - vibrato_after) / 0.25, 0.0, 1.0)
    cents = cents + depth * vibrato_cents * np.sin(TAU * vibrato_hz * rng.uniform(0.95, 1.05) * t + rng.uniform(0, 0.5))
    drift = np.cumsum(rng.standard_normal(len(t) // 256 + 2)) * 0.35
    cents = cents + np.interp(np.arange(len(t)), np.arange(len(drift)) * 256, drift)
    return t, TAU * np.cumsum(hz * 2.0 ** (cents / 1200.0)) / RATE


def _blown(t, seconds, attack, release, sag=0.12):
    env = np.minimum(1.0, t / attack) ** 1.4
    env *= 1.0 - sag * np.clip((t - attack) / 0.35, 0.0, 1.0)
    tail = np.clip((seconds - t) / release, 0.0, 1.0)
    return env * tail ** 0.8


def _formant(f, peaks):
    return sum(g * math.exp(-0.5 * ((f - c) / w) ** 2) for c, w, g in peaks)


def _brass(hz, seconds, velocity, rng, peaks, soft, attack, scoop, vibrato, breath, count=28):
    held = seconds + 0.05
    t, phase = _line(hz, held, rng, scoop, 0.025, 5.4, vibrato, 0.22)
    env = _blown(t, held, attack, 0.05)
    out = np.zeros_like(t)
    for k in range(1, count + 1):
        f = hz * k
        if f > 15000:
            break
        # The louder it is blown the more its top opens: each harmonic follows the breath more steeply.
        steep = 1.0 + soft * (k - 1) / (0.45 + 0.9 * velocity)
        loud = _formant(f, peaks) / k ** 0.35
        out += loud * env ** steep * np.sin(k * phase + k * 0.37)
    out += breath * _band(_noise(len(t), rng), 1200, 5200) * env
    return out


def trumpet(hz, seconds, velocity, rng):
    return _brass(hz, seconds, velocity, rng, [(1250, 700, 1.0), (2700, 900, 0.42), (500, 420, 0.8)], 0.20, 0.028, 45, 14, 0.010)


def trumpet_mute(hz, seconds, velocity, rng):
    """With the plunger in: small, nasal and a bit of a joker."""
    x = _brass(hz, seconds, velocity, rng, [(1650, 380, 1.0), (3300, 700, 0.55), (700, 260, 0.35)], 0.14, 0.022, 55, 18, 0.014)
    return _bell(_band(x, 420, 7500), 1700, 5.0, 1.6)


def trombone(hz, seconds, velocity, rng):
    return _brass(hz, seconds, velocity, rng, [(520, 330, 1.0), (1150, 480, 0.55), (2100, 800, 0.22)], 0.24, 0.04, 90, 12, 0.008, 34)


def trombone_wah(hz, seconds, velocity, rng):
    """A trombone talking through its hat: it opens and shuts on every note."""
    x = trombone(hz, seconds, velocity, rng)
    t = _time(len(x) / RATE)[: len(x)]
    k = np.clip(np.sin(math.pi * np.clip(t / max(seconds, 0.05), 0.0, 1.0)), 0.0, 1.0) ** 0.8
    shut = _band(x, 180, 520)
    opened = _bell(_band(x, 180, 4200), 1100, 7.0, 1.4)
    return (1.0 - k) * shut + k * opened


def corneta_china(hz, seconds, velocity, rng):
    """The corneta china of the Santiago comparsas: a reed that comes round the corner before you do."""
    held = seconds + 0.04
    t, phase = _line(hz, held, rng, 120, 0.03, 6.2, 28, 0.12)
    env = _blown(t, held, 0.018, 0.035, 0.05)
    out = np.zeros_like(t)
    for k in range(1, 26):
        f = hz * k
        if f > 13000:
            break
        out += _formant(f, [(1100, 420, 0.8), (1900, 520, 1.0), (3400, 900, 0.5), (500, 350, 0.25)]) * env ** (1 + 0.05 * k) * np.sin(k * phase + 0.2 * k * k)
    out = np.tanh(1.2 * out / max(np.max(np.abs(out)), 1e-9))
    return out + 0.012 * _band(_noise(len(t), rng), 2500, 7000) * env


def clarinet(hz, seconds, velocity, rng):
    held = seconds + 0.05
    t, phase = _line(hz, held, rng, 12, 0.03, 4.8, 7, 0.35)
    env = _blown(t, held, 0.035, 0.05, 0.05)
    out = np.zeros_like(t)
    for k in range(1, 20):
        if hz * k > 11000:
            break
        loud = (1.0 if k % 2 else 0.13 + 0.03 * k) / k ** (1.30 - 0.25 * velocity)
        out += loud * env ** (1 + 0.10 * k) * np.sin(k * phase)
    return out + 0.010 * _band(_noise(len(t), rng), 1500, 5000) * env


def flute(hz, seconds, velocity, rng):
    """The wooden five-key flute of the charangas: breath first, then the note."""
    held = seconds + 0.05
    t, phase = _line(hz, held, rng, 22, 0.02, 5.2, 11, 0.20)
    env = _blown(t, held, 0.035, 0.05, 0.05)
    shake = 1.0 + 0.10 * np.clip((t - 0.2) / 0.3, 0, 1) * np.sin(TAU * 5.2 * t)
    out = np.sin(phase) + (0.22 + 0.25 * velocity) * env * np.sin(2 * phase + 0.4) + 0.10 * np.sin(3 * phase + 1.1) + 0.03 * np.sin(4 * phase)
    air = _band(_noise(len(t), rng), max(hz * 0.8, 500), min(hz * 3.5, 9000), 1)
    chiff = _band(_noise(len(t), rng), 1500, 6500) * _decay(t, 0.018)
    return out * env * shake + 0.045 * air * env + 0.16 * velocity * chiff


def whistle(hz, seconds, velocity, rng):
    """Somebody whistling with their hands in their pockets."""
    held = seconds + 0.05
    t, phase = _line(hz, held, rng, 60, 0.03, 5.6, 24, 0.16)
    env = _blown(t, held, 0.03, 0.06, 0.05)
    out = np.sin(phase) + 0.035 * np.sin(2 * phase) + 0.012 * np.sin(3 * phase)
    air = _band(_noise(len(t), rng), hz * 0.85, min(hz * 1.2, 12000), 1)
    return out * env + 0.10 * air * env


def violins(hz, seconds, velocity, rng):
    """Three violins of a charanga on short bows, each with its own hand."""
    held = seconds + 0.07
    total = np.zeros(len(_time(held)))
    for _ in range(3):
        t, phase = _line(hz * 2.0 ** (rng.uniform(-6, 6) / 1200.0), held, rng, 18, 0.03, rng.uniform(5.2, 6.4), 13, 0.18)
        late = rng.uniform(0.0, 0.012)
        env = _blown(np.maximum(t - late, 0.0), held, 0.045, 0.06, 0.05)
        x = np.zeros_like(t)
        for k in range(1, 34):
            f = hz * k
            if f > 12000:
                break
            x += (0.35 + _formant(f, [(300, 90, 1.0), (470, 110, 0.9), (1000, 300, 0.8), (2700, 700, 0.75)])) / k * np.sin(k * phase + k * k * 0.9)
        total += x * env
    return total + 0.02 * _band(_noise(len(total), rng), 2000, 8000) * _blown(_time(held), held, 0.02, 0.05)


def tuba(hz, seconds, velocity, rng):
    return _brass(hz, seconds, velocity, rng, [(180, 160, 1.0), (420, 260, 0.5), (900, 400, 0.12)], 0.30, 0.035, 40, 0, 0.006, 20)


def piccolo(hz, seconds, velocity, rng):
    return flute(hz, seconds, min(velocity * 0.7, 1.0), rng)


# --- skins, wood and iron ------------------------------------------------------------------------------------

def _skin(hz, tau, slap, slap_band, slap_tau, bend=0.10, head=0.35):
    """An open drum: the head's modes, bending down a little, and the hand on it."""
    def play(_hz, _seconds, velocity, rng):
        t = _time(tau * 6.0 + 0.05)
        base = hz * rng.uniform(0.992, 1.008)
        out = np.zeros_like(t)
        for ratio, loud, life in ((1.0, 1.0, 1.0), (1.52, head, 0.42), (2.03, head * 0.55, 0.30), (2.62, head * 0.35, 0.20), (3.35, head * 0.2, 0.14)):
            f = base * ratio * (1.0 + bend * velocity * _decay(t, 0.012))
            out += loud * _decay(t, tau * life) * np.sin(TAU * np.cumsum(f) / RATE + rng.uniform(0, 0.4))
        hand = _band(_noise(len(t), rng), *slap_band) * _decay(t, slap_tau)
        return _fade_out(_fade_in(out, 0.0006) + slap * (0.4 + 0.6 * velocity) * hand, 0.03)
    return play


def _slap(hz, ring, crack_band):
    def play(_hz, _seconds, velocity, rng):
        t = _time(0.22)
        x = _modes(t, [(hz, 0.5, 0.030), (hz * 2.4, 0.6, ring), (hz * 3.7, 0.45, ring * 0.7), (hz * 5.3, 0.3, ring * 0.5)], rng, 0.01)
        return _fade_out(x + 0.9 * _band(_noise(len(t), rng), *crack_band) * _decay(t, 0.010), 0.03)
    return play


def _tap(hz, tau, noise, band):
    def play(_hz, _seconds, velocity, rng):
        t = _time(0.14)
        x = _modes(t, [(hz, 1.0, tau), (hz * 1.9, 0.3, tau * 0.5)], rng, 0.02)
        return _fade_out(x + noise * _band(_noise(len(t), rng), *band) * _decay(t, 0.007), 0.02)
    return play


def _metal(modes, clang, clang_band, clang_tau):
    def play(_hz, _seconds, velocity, rng):
        longest = max(m[2] for m in modes)
        t = _time(min(longest * 6.0, 2.5))
        x = _modes(t, [(f, l * velocity ** (0.25 * i), tau) for i, (f, l, tau) in enumerate(modes)], rng, 0.002)
        return _fade_out(x + clang * velocity * _band(_noise(len(t), rng), *clang_band) * _decay(t, clang_tau), 0.03)
    return play


def clave(_hz, _seconds, velocity, rng):
    t = _time(0.16)
    x = _modes(t, [(2480, 1.0, 0.030), (2540, 0.35, 0.022), (5150, 0.18, 0.010), (7300, 0.08, 0.005)], rng, 0.001)
    return _fade_out(x + 0.10 * _band(_noise(len(t), rng), 1800, 7000) * _decay(t, 0.002), 0.02)


def maracas(_hz, _seconds, velocity, rng):
    """The seeds go up, and then land together."""
    t = _time(0.13)
    x = _band(_noise(len(t), rng), 3800, 12500)
    seeds = np.zeros(len(t))
    seeds[rng.integers(0, len(t), 70)] = rng.uniform(0.3, 1.0, 70)
    grain = _band(seeds, 4200, 11000)
    grain /= max(np.max(np.abs(grain)), 1e-9)
    land = 0.018
    env = 0.22 * np.clip(t / land, 0, 1) * (t < land) + (t >= land) * _decay(np.maximum(t - land, 0), 0.016 + 0.014 * velocity)
    return _fade_out((x * 0.30 + grain * 1.2) * env, 0.02)


def _scrape(length, teeth, hz):
    def play(_hz, _seconds, velocity, rng):
        n = int((length + 0.06) * RATE)
        x = np.zeros(n)
        where = np.linspace(0.0, 1.0, teeth) ** 0.85 * length
        for i, at in enumerate(where):
            k = int((at + rng.uniform(-0.0006, 0.0006)) * RATE)
            if 0 <= k < n:
                x[k] = (0.45 + 0.55 * i / teeth) * rng.uniform(0.7, 1.0) * (1 if i % 2 else -1)
        t = _time(0.02)
        tooth = _modes(t, [(hz, 1.0, 0.0035), (hz * 1.63, 0.7, 0.0025), (hz * 2.6, 0.45, 0.0016), (hz * 0.55, 0.4, 0.004)])
        x = signal.fftconvolve(x, tooth)[:n]
        return _fade_out(x + 0.01 * _band(_noise(n, rng), 2500, 8000), 0.03)
    return play


def shekere(_hz, _seconds, velocity, rng):
    t = _time(0.22)
    beads = _band(_noise(len(t), rng), 2600, 9500) * (_decay(t, 0.035) + 0.5 * _decay(np.maximum(t - 0.03, 0), 0.02) * (t > 0.03))
    return _fade_out(0.4 * beads + 0.7 * velocity * _modes(t, [(175, 1.0, 0.05), (330, 0.3, 0.03)], rng), 0.03)


def snare(_hz, _seconds, velocity, rng):
    t = _time(0.22)
    x = _modes(t, [(205, 0.8, 0.035), (330, 0.5, 0.025)], rng, 0.01)
    return _fade_out(x + 0.75 * _band(_noise(len(t), rng), 1400, 9500) * _decay(t, 0.045 + 0.03 * velocity), 0.03)


def bombo(_hz, _seconds, velocity, rng):
    """The big drum of the comparsa, worn on the belly."""
    t = _time(0.55)
    f = 66.0 * (1.0 + 0.7 * _decay(t, 0.018))
    x = np.sin(TAU * np.cumsum(f) / RATE) * _decay(t, 0.15) + 0.25 * np.sin(TAU * 1.6 * np.cumsum(f) / RATE) * _decay(t, 0.06)
    return _fade_out(x + 0.16 * _band(_noise(len(t), rng), 120, 1500) * _decay(t, 0.014), 0.05)


def cymbal(_hz, _seconds, velocity, rng):
    t = _time(1.3)
    x = _band(_noise(len(t), rng), 3500, 14000) * (0.6 * _decay(t, 0.22) + 0.4 * _decay(t, 0.05))
    ring = _modes(t, [(f, 0.10, 0.35) for f in (412, 587, 1033, 1481, 2210, 3127, 4099, 5273)], rng, 0.01)
    return _fade_out(x + ring, 0.2)


def clap(_hz, _seconds, velocity, rng):
    """Three or four people, not quite together."""
    t = _time(0.2)
    x = np.zeros_like(t)
    for _ in range(4):
        late = rng.uniform(0.0, 0.022)
        hands = _band(_noise(len(t), rng), rng.uniform(800, 1200), rng.uniform(2400, 3600))
        x += hands * _decay(np.maximum(t - late, 0), 0.010) * (t >= late)
    return _fade_out(x, 0.03)


def wood_block(_hz, _seconds, velocity, rng):
    t = _time(0.12)
    return _fade_out(_modes(t, [(980, 1.0, 0.018), (1630, 0.5, 0.012), (2900, 0.25, 0.006)], rng, 0.004) + 0.12 * _band(_noise(len(t), rng), 900, 5000) * _decay(t, 0.003), 0.02)


# --- the band -----------------------------------------------------------------------------------------------

# name: (function, level in dB beside the others at the same volume, pan -1 left to 1 right, how much room)
VOICES = {
    "tres": (tres, 0.0, -0.32, 0.30),
    "guitar": (guitar, 0.0, 0.20, 0.32),
    "bass": (bass, 0.0, 0.0, 0.08),
    "piano": (piano, 0.0, 0.34, 0.26),
    "marimba": (marimba, 0.0, 0.30, 0.34),
    "music_box": (music_box, 0.0, 0.10, 0.45),
    "vibes": (vibes, 0.0, 0.28, 0.40),
    "marimbula": (marimbula, 0.0, 0.05, 0.14),
    "trumpet": (trumpet, 0.0, 0.18, 0.36),
    "trumpet_mute": (trumpet_mute, 0.0, 0.18, 0.34),
    "trombone": (trombone, 0.0, -0.22, 0.34),
    "trombone_wah": (trombone_wah, 0.0, -0.20, 0.32),
    "corneta": (corneta_china, 0.0, 0.10, 0.34),
    "clarinet": (clarinet, 0.0, -0.14, 0.36),
    "flute": (flute, 0.0, 0.14, 0.40),
    "whistle": (whistle, 0.0, 0.06, 0.42),
    "violins": (violins, 0.0, -0.30, 0.42),
    "tuba": (tuba, 0.0, 0.0, 0.14),
    "piccolo": (piccolo, 0.0, 0.22, 0.36),
    "clave": (clave, -3.0, 0.42, 0.34),
    "maracas": (maracas, -3.0, 0.50, 0.18),
    "guiro": (_scrape(0.26, 26, 2300), -3.0, -0.48, 0.22),
    "guiro_short": (_scrape(0.055, 8, 2600), -3.0, -0.48, 0.22),
    "guayo": (_scrape(0.09, 11, 3900), -3.0, -0.44, 0.20),
    "conga": (_skin(228, 0.130, 0.30, (700, 4200), 0.006), 0.0, -0.22, 0.24),
    "tumba": (_skin(158, 0.170, 0.26, (500, 3200), 0.007), 0.0, -0.12, 0.24),
    "quinto": (_skin(312, 0.100, 0.36, (900, 5200), 0.005), 0.0, 0.16, 0.26),
    "conga_slap": (_slap(330, 0.012, (1400, 7500)), 0.0, -0.22, 0.26),
    "conga_heel": (_tap(118, 0.028, 0.25, (200, 1400)), -4.0, -0.22, 0.14),
    "conga_toe": (_tap(300, 0.012, 0.6, (700, 3800)), -6.0, -0.22, 0.14),
    "bongo_hi": (_skin(415, 0.060, 0.42, (1300, 7000), 0.004, 0.06, 0.45), 0.0, 0.30, 0.24),
    "bongo_lo": (_skin(292, 0.085, 0.34, (900, 5200), 0.005, 0.07, 0.40), 0.0, 0.22, 0.24),
    "bongo_finger": (_tap(640, 0.008, 0.8, (1500, 7000)), -7.0, 0.30, 0.16),
    "timbal_hi": (_skin(395, 0.110, 0.40, (1800, 9000), 0.006, 0.03, 0.75), 0.0, 0.26, 0.30),
    "timbal_lo": (_skin(262, 0.150, 0.36, (1500, 8000), 0.007, 0.03, 0.70), 0.0, 0.14, 0.30),
    "cascara": (_metal([(1870, 1.0, 0.030), (2960, 0.8, 0.022), (4730, 0.6, 0.014), (6900, 0.4, 0.008)], 0.5, (2500, 9500), 0.005), -4.0, 0.26, 0.24),
    "campana": (_metal([(562, 1.0, 0.150), (847, 0.9, 0.110), (1395, 0.6, 0.070), (2120, 0.5, 0.045), (3270, 0.35, 0.025), (4600, 0.2, 0.015)], 0.3, (2000, 9000), 0.004), -2.0, 0.36, 0.24),
    "campana_neck": (_metal([(852, 0.7, 0.045), (1410, 1.0, 0.035), (2140, 0.8, 0.026), (3290, 0.5, 0.015)], 0.3, (2500, 9000), 0.003), -5.0, 0.36, 0.22),
    "sarten": (_metal([(1190, 1.0, 0.120), (1905, 0.8, 0.090), (2840, 0.7, 0.070), (4310, 0.5, 0.045), (6120, 0.3, 0.025)], 0.4, (3000, 11000), 0.004), -5.0, -0.44, 0.26),
    "shekere": (shekere, -3.0, -0.38, 0.24),
    "snare": (snare, -2.0, 0.08, 0.26),
    "bombo": (bombo, 0.0, 0.0, 0.16),
    "cymbal": (cymbal, -5.0, 0.30, 0.34),
    "clap": (clap, -3.0, -0.10, 0.36),
    "wood_block": (wood_block, -3.0, 0.36, 0.26),
}
UNPITCHED = {name for name in VOICES if name in {
    "clave", "maracas", "guiro", "guiro_short", "guayo", "conga", "tumba", "quinto", "conga_slap", "conga_heel", "conga_toe",
    "bongo_hi", "bongo_lo", "bongo_finger", "timbal_hi", "timbal_lo", "cascara", "campana", "campana_neck", "sarten", "shekere",
    "snare", "bombo", "cymbal", "clap", "wood_block"}}
# Voices played again and again on the same note get this many different takes of it.
TAKES = 4
REFERENCE_HZ = {"bass": 73.4, "marimbula": 98.0, "tuba": 65.4, "trombone": 233.1, "trombone_wah": 233.1, "guitar": 220.0,
                "whistle": 1046.5, "piccolo": 1046.5, "music_box": 1046.5, "corneta": 587.3, "flute": 784.0, "trumpet": 523.3,
                "trumpet_mute": 523.3, "violins": 587.3, "clarinet": 392.0}


def _heard(x):
    """How loud `x` is heard: its loudest 60 ms after an ear-shaped filter (K-weighting's two stages)."""
    y = _bell(x, 2600, 3.0, 0.5)
    y = signal.sosfilt(signal.butter(2, 60, "high", fs=RATE, output="sos"), y)
    size = int(0.060 * RATE)
    power = np.convolve(np.pad(y, (0, size)) ** 2, np.ones(size) / size, "valid")
    return math.sqrt(max(float(np.max(power)), 1e-12))


@functools.lru_cache(maxsize=None)
def _level(name):
    """What brings `name` at its usual note to one heard loudness (0.1), times its own level."""
    make, level_db, _, _ = VOICES[name]
    rng = np.random.default_rng(99)
    x = make(REFERENCE_HZ.get(name, 330.0), 0.35, 0.8, rng)
    return 0.1 / _heard(x) * 10.0 ** (level_db / 20.0)


@functools.lru_cache(maxsize=20000)
def voice(name, midi, ticks, loud, take):
    """One note of `name`, cached: midi number (0 unpitched), length in 1/200 s, velocity in 1/10, take."""
    seed = zlib.crc32(f"{name}|{midi}|{ticks}|{loud}|{take}".encode())
    rng = np.random.default_rng(seed)
    hz = 440.0 * 2.0 ** ((midi - 69) / 12.0) if midi else 0.0
    velocity = max(loud / 10.0, 0.05)
    x = VOICES[name][0](hz, max(ticks / 200.0, 0.02), velocity, rng) * _level(name)
    # A player half as strong is heard about 9 dB down, not 6: the instrument itself closes.
    return (x * velocity ** 1.35).astype(np.float64)


# --- the room and the desk --------------------------------------------------------------------------------------

def room(kind, rng):
    """A stereo room: a few early walls and a tail whose top dies first."""
    seconds, dark, first = {"patio": (0.9, 5200, 0.011), "sala": (0.55, 6500, 0.006), "mar": (2.2, 3800, 0.024), "teatro": (1.5, 4800, 0.018)}[kind]
    t = _time(seconds * 1.4)
    sides = []
    for _ in range(2):
        tail = _noise(len(t), rng) * np.exp(-6.9 * t / seconds)
        low = _band(tail, None, dark * 0.35, 1)
        tail = low + _band(tail, None, dark, 1) * np.exp(-6.0 * t / seconds)
        tail[: int(first * RATE)] = 0.0
        tail = _band(tail, 180, None, 1)
        for i in range(6):
            at = int((first + i * first * rng.uniform(0.5, 1.1)) * RATE)
            tail[at] += rng.choice([-1, 1]) * 2.2 * 0.75 ** i
        sides.append(tail / math.sqrt(np.sum(tail ** 2)))
    return np.stack(sides)


def _around(x, impulse, total):
    """`x` played in the room, its tail going round to the start (a loop has no end)."""
    n = 1
    while n < total + len(impulse):
        n *= 2
    wet = np.fft.irfft(np.fft.rfft(x, n) * np.fft.rfft(impulse, n), n)[: total + len(impulse) - 1]
    out = wet[:total].copy()
    rest = wet[total:]
    while len(rest):
        part = rest[:total]
        out[: len(part)] += part
        rest = rest[total:]
    return out


def play(notes, seconds, seed, room_kind="patio", wet=1.0, human=1.0):
    """The stereo mix (2, n) of `notes`, exactly `seconds` long, going round: each note is
    (start s, length s, voice name, midi or 0, velocity, volume dB, pan or None)."""
    total = int(round(seconds * RATE))
    rng = np.random.default_rng(seed)
    dry = np.zeros((2, total))
    send = np.zeros((2, total))
    last = {}
    for start, length, name, midi, velocity, volume_db, pan in notes:
        make_pan = VOICES[name][2] if pan is None else pan
        wetness = VOICES[name][3] * wet
        # Nobody plays like a clock: a few thousandths early or late, a shade louder or softer.
        late = float(np.clip(rng.normal(0.0, 0.0035), -0.008, 0.009)) * human
        loud = float(np.clip(velocity * (1.0 + rng.normal(0.0, 0.055) * human), 0.05, 1.0))
        take = int(rng.integers(0, TAKES))
        key = (name, midi)
        if last.get(key) == take:
            take = (take + 1) % TAKES
        last[key] = take
        x = voice(name, midi, int(round(length * 200)), int(round(loud * 10)), take) * 10.0 ** (volume_db / 20.0)
        at = int(round((start + 0.012 + late) * RATE)) % total
        left = math.cos((make_pan + 1.0) * math.pi / 4.0)
        right = math.sin((make_pan + 1.0) * math.pi / 4.0)
        while len(x):
            part = x[: total - at]
            for side, gain in enumerate((left, right)):
                dry[side, at:at + len(part)] += part * gain
                send[side, at:at + len(part)] += part * (0.6 * gain + 0.4 * 0.707) * wetness
            x = x[len(part):]
            at = 0
    walls = room(room_kind, np.random.default_rng(seed + 1))
    out = np.stack([dry[i] + _around(send[i], walls[i], total) for i in range(2)])
    return out


def _steady(x, make):
    """A filter run over a loop as if it had always been running: a second time round."""
    twice = np.concatenate([x[..., -RATE:], x], axis=-1)
    return make(twice)[..., RATE:]


def desk(mix, target_db=-19.0, ceiling=0.89, small_speaker=False):
    """The mixing desk: no rumble, a touch of tape, a soft limiter, and one loudness for every piece
    (target_db: the ear-weighted level of its loudest 3 s)."""
    if small_speaker:
        mono = np.mean(mix, axis=0)
        mono = _steady(mono, lambda s: _band(_band(s, 420, 3600, 3), 420, 3600, 1))
        mono = np.tanh(2.2 * mono / max(np.max(np.abs(mono)), 1e-9) * 1.6)
        mix = np.stack([mono, mono])
    else:
        mix = _steady(mix, lambda s: signal.sosfilt(signal.butter(2, 38, "high", fs=RATE, output="sos"), s, axis=-1))
    for _ in range(3):
        mix = mix * 10.0 ** ((target_db - loudness_db(mix)) / 20.0)
        peak = np.max(np.abs(mix))
        if peak <= ceiling:
            break
        knee = 0.55 * ceiling
        size = np.abs(mix)
        squeezed = knee + (ceiling - knee) * np.tanh((size - knee) / (ceiling - knee))
        mix = np.where(size > knee, np.sign(mix) * squeezed, mix)
    return np.clip(mix, -ceiling, ceiling)


def loudness_db(mix, window_s=3.0):
    """The ear-weighted level (dB below full scale) of the loudest `window_s` of a stereo loop."""
    power = 0.0
    for side in np.atleast_2d(mix):
        y = signal.sosfilt(signal.butter(2, 60, "high", fs=RATE, output="sos"), side)
        y = _bell(y, 2600, 3.0, 0.5)
        size = min(int(window_s * RATE), len(y))
        csum = np.concatenate([[0.0], np.cumsum(y ** 2)])
        hop = max(size // 8, 1)
        starts = np.arange(0, len(y) - size + 1, hop)
        power = power + (csum[starts + size] - csum[starts]) / size
    return 10.0 * math.log10(max(float(np.max(power)), 1e-12))
