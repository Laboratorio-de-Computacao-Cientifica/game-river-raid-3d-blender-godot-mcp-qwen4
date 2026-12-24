# River Raiders 3D - Procedural original audio (no external samples).
# Run: python3 tools/gen_audio.py   (Python stdlib + ffmpeg with libvorbis)
# SFX: 44.1 kHz mono WAV. Music and ambience: stereo OGG, seamless loops.
import math
import os
import random
import subprocess
import tempfile
import wave
from array import array
from functools import lru_cache
from multiprocessing import Pool

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio"))
SR = 44100
TAU = math.tau


# ---------------------------------------------------------------- output
def _pcm(path, channels, peak):
    top = max(1e-9, max(max(map(abs, c)) for c in channels))
    g = peak / top * 32767
    data = array("h", bytes(2 * len(channels) * len(channels[0])))
    for ci, ch in enumerate(channels):
        data[ci::len(channels)] = array("h", (int(v * g) for v in ch))
    with wave.open(path, "wb") as w:
        w.setnchannels(len(channels))
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data.tobytes())


def save_sfx(name, samples, peak=0.9):
    # 3 ms fade-out avoids end clicks (the engine is a loop, so it keeps its edges).
    if name != "engine_loop":
        n = min(len(samples), int(SR * 0.003))
        for i in range(n):
            samples[-1 - i] *= i / n
    _pcm(os.path.join(ROOT, "sfx", name + ".wav"), [samples], peak)
    print("[audio] sfx/%s.wav (%.2fs)" % (name, len(samples) / SR))


def save_ogg(rel, left, right, peak=0.82):
    path = os.path.join(ROOT, rel + ".ogg")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, "a.wav")
        _pcm(wav, [left, right], peak)
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", wav, "-c:a", "libvorbis",
                        "-q:a", "4", "-fflags", "+bitexact", "-flags", "+bitexact", path], check=True)
    print("[audio] %s.ogg (%.1fs)" % (rel, len(left) / SR))


# ---------------------------------------------------------------- dsp
def zeros(sec):
    return [0.0] * int(SR * sec)


def mix(dst, src, at=0.0, gain=1.0, wrap=False):
    """Add src into dst at `at` seconds; wrap=True folds tails for seamless loops."""
    n = len(dst)
    i = int(at * SR)
    if wrap:
        i %= n
    for v in src:
        if i >= n:
            if not wrap:
                break
            i -= n
        dst[i] += v * gain
        i += 1
    return dst


def _blep(p, dt):
    if p < dt:
        p /= dt
        return p + p - p * p - 1.0
    if p > 1.0 - dt:
        p = (p - 1.0) / dt
        return p * p + p + p + 1.0
    return 0.0


def osc(dur, freq, shape="sine", phase=0.0):
    """Oscillator with constant or time-varying (callable) frequency, anti-aliased."""
    fn = freq if callable(freq) else None
    f = 0.0 if fn else freq
    p = phase % 1.0
    out = [0.0] * int(SR * dur)
    for i in range(len(out)):
        if fn:
            f = fn(i / SR)
        dt = f / SR
        if shape == "sine":
            out[i] = math.sin(TAU * p)
        elif shape == "saw":
            out[i] = 2.0 * p - 1.0 - _blep(p, dt)
        elif shape == "square":
            out[i] = (1.0 if p < 0.5 else -1.0) + _blep(p, dt) - _blep((p + 0.5) % 1.0, dt)
        else:  # triangle
            out[i] = 4.0 * abs(p - 0.5) - 1.0
        p = (p + dt) % 1.0
    return out


def noise(dur, seed):
    rng = random.Random(seed)
    return [rng.random() * 2.0 - 1.0 for _ in range(int(SR * dur))]


def svf(x, cutoff, q=0.707, mode="low"):
    """TPT state-variable filter; cutoff may be a function of time."""
    fn = cutoff if callable(cutoff) else None
    k = 1.0 / q
    ic1 = ic2 = a1 = a2 = a3 = 0.0
    out = [0.0] * len(x)
    for i, v0 in enumerate(x):
        if i == 0 or (fn and i % 32 == 0):
            fc = fn(i / SR) if fn else cutoff
            g = math.tan(math.pi * max(20.0, min(fc, SR * 0.45)) / SR)
            a1 = 1.0 / (1.0 + g * (g + k))
            a2 = g * a1
            a3 = g * a2
        v3 = v0 - ic2
        v1 = a1 * ic1 + a2 * v3
        v2 = ic2 + a2 * ic1 + a3 * v3
        ic1 = 2.0 * v1 - ic1
        ic2 = 2.0 * v2 - ic2
        out[i] = v2 if mode == "low" else (v1 if mode == "band" else v0 - k * v1 - v2)
    return out


def env(x, attack=0.002, decay=0.2, hold=0.0):
    """Linear attack, optional hold, exponential decay."""
    a = max(1, int(attack * SR))
    h = a + int(hold * SR)
    step = math.exp(-1.0 / (decay * SR))
    g = 1.0
    out = [0.0] * len(x)
    for i, v in enumerate(x):
        if i < a:
            out[i] = v * i / a
        elif i < h:
            out[i] = v
        else:
            out[i] = v * g
            g *= step
    return out


def adsr(x, attack, release):
    """Linear attack and release for sustained notes."""
    n = len(x)
    a, r = max(1, int(attack * SR)), max(1, int(release * SR))
    return [v * min(1.0, i / a, (n - i) / r) for i, v in enumerate(x)]


def add_layers(*layers):
    """Sum (gain, signal) pairs of possibly different lengths."""
    out = [0.0] * max(len(s) for _, s in layers)
    for g, s in layers:
        for i, v in enumerate(s):
            out[i] += v * g
    return out


def drive(x, amount):
    return [math.tanh(v * amount) for v in x]


def reverb(x, wet=0.25, size=1.0, damp=0.35, offset=0):
    """Small Schroeder reverb (4 damped combs + 2 all-pass)."""
    acc = [0.0] * len(x)
    for d in (1557, 1617, 1491, 1422):
        d = int(d * size) + offset
        buf, idx, lp = [0.0] * d, 0, 0.0
        for i, v in enumerate(x):
            y = buf[idx]
            lp = y * (1.0 - damp) + lp * damp
            buf[idx] = v + lp * 0.8
            acc[i] += y * 0.25
            idx = (idx + 1) % d
    for d in (225, 556):
        buf, idx = [0.0] * (d + offset), 0
        for i, v in enumerate(acc):
            y = buf[idx]
            buf[idx] = v + y * 0.5
            acc[i] = y - v * 0.5
            idx = (idx + 1) % len(buf)
    return [a + b * wet for a, b in zip(x, acc)]


def tail(x, sec, **kw):
    return reverb(x + zeros(sec), **kw)


def hz(midi):
    return 440.0 * 2.0 ** ((midi - 69) / 12.0)


def loop_fold(x, fade):
    """Equal-power crossfade of the last `fade` seconds into the start (seamless loop)."""
    n = int(fade * SR)
    body = x[:-n]
    for i in range(n):
        t = i / n * math.pi / 2
        body[i] = body[i] * math.sin(t) + x[len(x) - n + i] * math.cos(t)
    return body


# ---------------------------------------------------------------- sfx
def bell(f, dur, decay, seed=0):
    return env(add_layers((1.0, osc(dur, f)), (0.45, osc(dur, f * 2.76, phase=seed * 0.1)),
                          (0.2, osc(dur, f * 5.4))), 0.002, decay)


def sfx_laser():
    d = 0.22
    sweep = lambda t: 260 + 1900 * math.exp(-t / 0.045)
    body = add_layers((0.5, osc(d, sweep, "saw")), (0.4, osc(d, lambda t: sweep(t) * 1.012, "square")),
                      (0.6, osc(d, lambda t: 90 + 500 * math.exp(-t / 0.03))))
    body = env(svf(body, lambda t: 900 + 7000 * math.exp(-t / 0.05), 2.2), 0.001, 0.055)
    zap = env(svf(noise(0.05, 3), 4000, mode="high"), 0.0005, 0.008)
    return tail(add_layers((1.0, body), (0.6, zap)), 0.12, wet=0.18, size=0.6)


def sfx_enemy_laser():
    d = 0.3
    sweep = lambda t: 150 + 650 * math.exp(-t / 0.08)
    ring = [a * b for a, b in zip(osc(d, sweep, "square"), osc(d, lambda t: sweep(t) * 1.53))]
    body = add_layers((0.8, ring), (0.5, osc(d, sweep, "saw")))
    return tail(env(svf(body, 2400, 3.0), 0.002, 0.09), 0.15, wet=0.2, size=0.8)


def sfx_missile():
    d = 1.1
    whoosh = svf(noise(d, 5), lambda t: 350 + 2600 * math.sin(math.pi * min(t / d, 1.0)) ** 2, 1.6, "band")
    roar = svf(noise(d, 6), lambda t: 900 - 500 * t, 0.9)
    thump = env(osc(0.3, lambda t: 45 + 120 * math.exp(-t / 0.05)), 0.001, 0.09)
    out = add_layers((1.3, env(whoosh, 0.05, 0.28, 0.2)), (0.8, env(roar, 0.02, 0.3, 0.1)), (1.0, thump))
    return tail(drive(out, 1.4), 0.2, wet=0.15)


def explosion(dur, sub_hz, seed, boom2=0.0):
    rng = random.Random(seed)
    crack = env(svf(noise(0.12, seed), 1800, mode="high"), 0.0005, 0.02)
    body = env(svf(noise(dur, seed + 1), lambda t: 140 + 3800 * math.exp(-t / (dur * 0.12)), 0.9),
               0.004, dur * 0.24)
    sub = env(osc(dur, lambda t: sub_hz * (0.55 + 0.9 * math.exp(-t / 0.12))), 0.003, dur * 0.26)
    out = add_layers((0.7, crack), (2.2, body), (1.1, sub))
    for _ in range(int(dur * 26)):  # falling debris
        at = rng.uniform(0.08, dur * 0.8)
        grain = env(svf(noise(0.03, rng.randrange(1 << 30)), rng.uniform(900, 5000), 4.0, "band"),
                    0.001, 0.006)
        mix(out, grain, at, rng.uniform(0.25, 0.9) * (1.0 - at / dur))
    if boom2:
        second = env(svf(noise(dur * 0.6, seed + 2), 500), 0.01, dur * 0.18)
        mix(out, second, boom2, 1.8)
    return tail(drive(out, 1.7), 0.7, wet=0.35, size=1.3, damp=0.55)


def sfx_hit_player():
    d = 0.5
    metal = add_layers(*[(1.0 / (i + 1), env(osc(d, f), 0.001, 0.12 - i * 0.018))
                         for i, f in enumerate((217.0, 367.0, 541.0, 893.0, 1433.0))])
    crunch = env(svf(noise(d, 21), lambda t: 500 + 3000 * math.exp(-t / 0.05), 1.2), 0.001, 0.07)
    sub = env(osc(d, lambda t: 50 + 90 * math.exp(-t / 0.04)), 0.001, 0.13)
    return tail(drive(add_layers((0.9, metal), (1.2, crunch), (1.1, sub)), 1.8), 0.2, wet=0.2)


def sfx_hit_enemy():
    return add_layers((0.8, env(osc(0.12, 1870.0), 0.0005, 0.02)),
                      (0.5, env(osc(0.12, 2930.0), 0.0005, 0.012)),
                      (0.7, env(svf(noise(0.1, 8), 2500, 1.0, "band"), 0.0005, 0.018)))


def sfx_pickup_fuel():
    out = zeros(0.6)
    for i, n in enumerate((72, 76, 79, 84)):
        mix(out, bell(hz(n), 0.3, 0.09, i), i * 0.065, 0.7)
    gulp = env(osc(0.3, lambda t: 180 + 700 * t + 60 * math.sin(TAU * 24 * t)), 0.02, 0.12)
    mix(out, gulp, 0.0, 0.5)
    return tail(out, 0.25, wet=0.25, size=0.9)


def sfx_pickup_energy():
    out = zeros(0.65)
    for i, n in enumerate((76, 83, 88, 92, 95, 100)):
        mix(out, bell(hz(n), 0.25, 0.07, i), i * 0.045, 0.6)
    shimmer = env(svf(noise(0.5, 31), lambda t: 3000 + 12000 * t, 6.0, "band"), 0.05, 0.14)
    mix(out, shimmer, 0.05, 0.5)
    return tail(out, 0.35, wet=0.35, size=1.1)


def sfx_alarm():
    out = zeros(0.85)
    for i in range(3):
        beep = add_layers((0.7, osc(0.13, 988.0, "square")), (0.6, osc(0.13, 1482.0)))
        mix(out, adsr(svf(beep, 2600), 0.005, 0.03), i * 0.22)
    mix(out, adsr(osc(0.6, 247.0, "triangle"), 0.01, 0.2), 0.0, 0.35)
    return tail(out, 0.15, wet=0.15, size=0.7)


def sfx_boss_alarm():
    out = zeros(2.1)
    sweep = lambda t: 150 + 170 * min(t / 0.45, 1.0)
    horn = add_layers((0.5, osc(0.55, sweep, "saw")), (0.5, osc(0.55, lambda t: sweep(t) * 1.009, "saw")),
                      (0.5, osc(0.55, lambda t: sweep(t) * 0.5, "square")))
    horn = adsr(svf(horn, lambda t: 500 + 3000 * t, 1.8), 0.03, 0.08)
    for i in range(3):
        mix(out, horn, i * 0.65)
    mix(out, env(osc(1.2, 41.0), 0.01, 0.5), 0.0, 0.9)
    return tail(drive(out, 1.5), 0.6, wet=0.3, size=1.4)


def sfx_ui_hover():
    return env(osc(0.06, lambda t: 1500 + 6000 * t), 0.002, 0.014)


def sfx_ui_click():
    return add_layers((0.8, env(osc(0.09, lambda t: 1200 * math.exp(-t * 8)), 0.0005, 0.018)),
                      (0.3, env(svf(noise(0.03, 4), 3500, mode="high"), 0.0005, 0.004)))


def sfx_ui_confirm():
    out = zeros(0.45)
    mix(out, bell(hz(76), 0.35, 0.1), 0.0, 0.8)
    mix(out, bell(hz(83), 0.35, 0.13), 0.08, 0.8)
    return tail(out, 0.25, wet=0.25, size=0.8)


def sfx_splash():
    rng = random.Random(9)
    wash = env(svf(noise(0.7, 9), lambda t: 700 + 3500 * math.exp(-t / 0.09), 0.8, "band"), 0.004, 0.13)
    out = add_layers((1.6, wash), (0.8, env(osc(0.2, lambda t: 70 + 130 * math.exp(-t / 0.03)), 0.001, 0.05)))
    for _ in range(18):  # droplets
        f = rng.uniform(700, 2600)
        drop = env(osc(0.05, lambda t: f * (1 + 9 * t)), 0.002, 0.012)
        mix(out, drop, rng.uniform(0.06, 0.5), rng.uniform(0.08, 0.28))
    return out


def brass(midi, dur):
    f = hz(midi)
    x = add_layers((0.5, osc(dur, f, "saw")), (0.5, osc(dur, f * 1.006, "saw")),
                   (0.3, osc(dur, f * 0.5, "square")))
    return adsr(svf(x, lambda t: 600 + 3200 * math.exp(-t / 0.25), 1.1), 0.025, min(0.2, dur * 0.4))


def kettle(midi):
    f = hz(midi)
    return add_layers((1.0, env(osc(0.9, lambda t: f * (1 + 0.3 * math.exp(-t / 0.03))), 0.002, 0.28)),
                      (0.4, env(svf(noise(0.15, 12), 600), 0.001, 0.03)))


def sfx_victory():
    out = zeros(3.0)
    for at, notes, dur in ((0.0, (60, 64, 67), 0.22), (0.25, (60, 64, 67), 0.22), (0.5, (65, 69, 72), 0.4),
                           (0.95, (67, 71, 74), 0.4), (1.4, (72, 76, 79, 84), 1.5)):
        for n in notes:
            mix(out, brass(n, dur), at, 0.35)
    for at in (0.0, 0.5, 1.4):
        mix(out, kettle(36), at, 0.9)
    for i, n in enumerate((84, 88, 91, 96)):
        mix(out, bell(hz(n), 0.8, 0.3, i), 1.5 + i * 0.1, 0.25)
    return tail(out, 0.8, wet=0.35, size=1.5)


def sfx_defeat():
    out = zeros(2.8)
    for at, n, dur in ((0.0, 67, 0.45), (0.45, 63, 0.45), (0.9, 60, 0.45), (1.35, 55, 1.4)):
        mix(out, brass(n, dur), at, 0.6)
        mix(out, brass(n - 12, dur), at, 0.4)
    mix(out, kettle(31), 1.35)
    return tail(out, 0.9, wet=0.4, size=1.6, damp=0.55)


def sfx_engine_loop():
    """3 s jet loop: low roar, turbine whine and body hum."""
    d = 3.4
    roar = svf(noise(d, 11), 620, 0.8)
    air = svf(noise(d, 12), 2400, 1.4, "band")
    hum = add_layers((0.5, osc(d, 55.0)), (0.3, osc(d, 110.0, "triangle")), (0.12, osc(d, 165.0)))
    whine = add_layers((1.0, osc(d, 1320.0)), (0.6, osc(d, 1980.0)))
    out = [1.9 * r * (1.0 + 0.12 * math.sin(TAU * i / SR * 4 / 3)) + 0.22 * a + 0.6 * h + 0.018 * w
           for i, (r, a, h, w) in enumerate(zip(roar, air, hum, whine))]
    return loop_fold(out, 0.4)


# ---------------------------------------------------------------- instruments
@lru_cache(maxsize=None)
def pad_note(midi, dur, detune, cutoff):
    f = hz(midi)
    x = add_layers((0.5, osc(dur, f * (1 - detune), "saw")), (0.5, osc(dur, f * (1 + detune), "saw", 0.37)),
                   (0.4, osc(dur, f * 0.5, "triangle")))
    return tuple(adsr(svf(x, cutoff, 0.8), dur * 0.25, dur * 0.3))


@lru_cache(maxsize=None)
def bass_note(midi, dur, grit):
    f = hz(midi)
    x = add_layers((0.55, osc(dur, f, "saw")), (0.7, osc(dur, f)))
    x = svf(x, lambda t: 180 + 1300 * math.exp(-t / 0.07), 1.4)
    if grit > 1.0:
        x = drive(x, grit)
    return tuple(adsr(env(x, 0.004, dur * 0.9), 0.004, 0.02))


@lru_cache(maxsize=None)
def pluck_note(midi, dur, kind):
    f = hz(midi)
    if kind == "marimba":
        x = add_layers((1.0, env(osc(dur, f), 0.002, 0.14)), (0.35, env(osc(dur, f * 4.0), 0.001, 0.025)))
    elif kind == "bell":
        x = bell(f, dur, 0.45)
    elif kind == "string":  # Karplus-Strong
        rng = random.Random(midi)
        ring = [rng.uniform(-1, 1) for _ in range(int(SR / f))]
        x = []
        for i in range(int(SR * dur)):
            j = i % len(ring)
            x.append(ring[j])
            ring[j] = 0.497 * (ring[j] + ring[(j + 1) % len(ring)])
    else:  # synth
        x = add_layers((0.6, osc(dur, f, "square")), (0.4, osc(dur, f * 1.007, "saw")))
        x = env(svf(x, lambda t: 500 + 4200 * math.exp(-t / 0.08), 1.8), 0.003, 0.13)
    return tuple(adsr(x, 0.002, 0.03))


@lru_cache(maxsize=None)
def lead_note(midi, dur, kind):
    f = hz(midi)
    vib = lambda t: f * (1 + 0.006 * math.sin(TAU * 5.5 * t) * min(1.0, t / 0.3))
    if kind == "flute":
        x = add_layers((1.0, osc(dur, vib)), (0.18, osc(dur, lambda t: vib(t) * 2)),
                       (0.12, svf(noise(dur, midi), f * 2, 3.0, "band")))
    elif kind == "saw":
        x = svf(add_layers((0.5, osc(dur, vib, "saw")), (0.5, osc(dur, lambda t: vib(t) * 1.008, "saw"))),
                2800, 1.2)
    else:  # soft
        x = add_layers((1.0, osc(dur, vib, "triangle")), (0.25, osc(dur, lambda t: vib(t) * 2)))
    return tuple(adsr(x, 0.04, min(0.15, dur * 0.4)))


@lru_cache(maxsize=None)
def drum(kind):
    if kind == "kick":
        x = add_layers((1.0, env(osc(0.35, lambda t: 46 + 120 * math.exp(-t / 0.025)), 0.001, 0.09)),
                       (0.25, env(noise(0.01, 1), 0.0005, 0.002)))
    elif kind == "snare":
        x = add_layers((1.0, env(svf(noise(0.3, 2), 2200, 0.7, "band"), 0.001, 0.07)),
                       (0.6, env(osc(0.2, lambda t: 170 + 80 * math.exp(-t / 0.02)), 0.001, 0.05)))
    elif kind == "hat":
        x = env(svf(noise(0.08, 3), 8000, 0.9, "high"), 0.001, 0.014)
    elif kind == "shaker":
        x = env(svf(noise(0.1, 4), 5500, 2.0, "band"), 0.02, 0.025)
    elif kind in ("tom_lo", "tom_hi"):
        f = 90 if kind == "tom_lo" else 150
        x = add_layers((1.0, env(osc(0.4, lambda t: f * (1 + 0.5 * math.exp(-t / 0.04))), 0.001, 0.11)),
                       (0.2, env(svf(noise(0.05, 5), 1200), 0.001, 0.01)))
    else:  # clank
        x = add_layers(*[(0.4, env(osc(0.35, f), 0.001, 0.06)) for f in (587.0, 843.0, 1319.0, 2090.0)])
    return tuple(x)


# ---------------------------------------------------------------- music
# One chord per bar; every track plays its progression twice (lead enters on the repeat).
TRACKS = {
    "menu_theme": dict(bpm=88, chords=["Dm", "Bb", "F", "C", "Dm", "Bb", "Gm", "A"],
                       arp="synth", lead="soft", bass="pulse", drums="march"),
    "biome_jungle": dict(bpm=104, chords=["C", "Am", "F", "G", "C", "Em", "F", "G"],
                         arp="marimba", lead="flute", bass="bounce", drums="tribal"),
    "biome_desert": dict(bpm=96, chords=["D", "Eb", "D", "Cm", "Gm", "Cm", "Eb", "D"],
                         arp="string", lead="flute", bass="pulse", drums="desert"),
    "biome_ice": dict(bpm=76, chords=["Am", "F", "C", "Em", "Am", "F", "Dm", "E"],
                      arp="bell", lead="soft", bass="long", drums="sparse"),
    "biome_industrial": dict(bpm=112, chords=["Em", "Em", "C", "D", "Em", "Em", "Am", "B"],
                             arp="synth", lead="saw", bass="drive", drums="factory"),
    "biome_neon": dict(bpm=118, chords=["Am", "F", "C", "G", "Am", "F", "Dm", "E"],
                       arp="synth", lead="saw", bass="octave", drums="synthwave"),
    "boss_theme": dict(bpm=144, chords=["Cm", "Cm", "Ab", "Bb", "Cm", "Cm", "Fm", "G"],
                       arp="synth", lead="saw", bass="drive", drums="boss"),
}

ROOTS = {"C": 48, "D": 50, "Eb": 51, "E": 52, "F": 53, "G": 55, "Ab": 44, "A": 45, "Bb": 46, "B": 47}

# One bar = 16 steps; "x" marks a hit.
KITS = {
    "march": {"kick": "x.......x.......", "snare": "....x.......x.xx", "hat": "..x...x...x...x."},
    "tribal": {"kick": "x.....x...x.....", "tom_lo": "....x.......x..x", "tom_hi": "..x....x..x...x.",
               "shaker": "x.xxx.xxx.xxx.xx"},
    "desert": {"tom_lo": "x.....x.x.......", "tom_hi": "...x..x....x.x..", "shaker": "..x...x...x...xx"},
    "sparse": {"kick": "x.......x.......", "shaker": "....x.......x..."},
    "factory": {"kick": "x...x...x...x...", "snare": "....x.......x...", "clank": "..x.......x..x..",
                "hat": "x.x.x.x.x.x.x.x."},
    "synthwave": {"kick": "x...x...x...x...", "snare": "....x.......x...", "hat": "..x...x...x...xx"},
    "boss": {"kick": "x..x..x.x..x..x.", "snare": "....x.......x..x", "tom_lo": "..........x.x.x.",
             "hat": "xxxxxxxxxxxxxxxx"},
}
DRUM_GAIN = {"kick": 0.6, "snare": 0.3, "hat": 0.11, "shaker": 0.14, "tom_lo": 0.38, "tom_hi": 0.28,
             "clank": 0.11}
# (step, semitones above the root, length in steps)
BASS = {"pulse": [(0, 0, 3), (6, 0, 2), (8, 0, 3), (14, 7, 2)],
        "bounce": [(0, 0, 3), (3, 0, 2), (6, 7, 2), (10, 12, 2), (12, 7, 3)],
        "long": [(0, 0, 14)],
        "drive": [(s, 12 if s % 8 == 6 else 0, 2) for s in range(0, 16, 2)],
        "octave": [(s, 12 if s % 4 == 2 else 0, 2) for s in range(0, 16, 2)]}
# Lead motifs as (step, scale index, length in steps).
MOTIFS = [[(0, 2, 6), (6, 1, 2), (8, 0, 8)], [(0, 0, 4), (4, 1, 4), (8, 2, 6), (14, 3, 2)],
          [(0, 3, 8), (8, 2, 4), (12, 1, 4)], [(2, 2, 2), (4, 3, 4), (8, 4, 8)]]


def render_track(name):
    spec = TRACKS[name]
    step = round(60.0 / spec["bpm"] / 4.0 * SR) / SR
    bar = step * 16
    chords = spec["chords"] * 2
    total = bar * len(chords)
    left, right, send, drums = zeros(total), zeros(total), zeros(total), zeros(total)
    rng = random.Random(sum(map(ord, name)))
    dark = 900 if spec["drums"] in ("factory", "sparse", "boss") else 1600
    grit = 2.5 if spec["drums"] in ("factory", "boss") else 1.0

    def stereo(note, at, gain, pan=0.5):
        mix(left, note, at, gain * (1.0 - pan) * 2.0, True)
        mix(right, note, at, gain * pan * 2.0, True)

    for b, chord in enumerate(chords):
        at = b * bar
        minor = chord.endswith("m")
        root = ROOTS[chord[:-1] if minor else chord]
        tones = (root + 12, root + (15 if minor else 16), root + 19)
        for n in tones:
            mix(left, pad_note(n, bar * 1.15, 0.0035, dark), at, 0.07, True)
            mix(right, pad_note(n, bar * 1.15, 0.0055, dark), at, 0.07, True)
            mix(send, pad_note(n, bar * 1.15, 0.0035, dark), at, 0.04, True)
        for s, semi, length in BASS[spec["bass"]]:
            stereo(bass_note(root - 12 + semi, length * step, grit), at + s * step, 0.24)
        order = (tones[0], tones[1], tones[2], tones[0] + 12, tones[2], tones[1])
        arp_gain = 0.16 if spec["arp"] == "string" else 0.09
        for i, s in enumerate(range(0, 16, 4 if spec["arp"] == "bell" else 2)):
            n = order[(i + b % 2 * 2) % len(order)] + (0 if spec["arp"] == "string" else 12)
            note = pluck_note(n, 1.2 if spec["arp"] == "bell" else 0.5, spec["arp"])
            stereo(note, at + s * step, arp_gain, 0.25 + 0.5 * (i % 2))
            mix(send, note, at + (s + 3) * step, arp_gain * 0.7, True)
        if b >= len(chords) // 2:
            scale = (tones[0] + 12, tones[1] + 12, tones[2] + 12, tones[0] + 24, tones[1] + 24)
            gain = 0.065 if spec["lead"] == "saw" else 0.11
            for s, idx, length in MOTIFS[(b + rng.randrange(2)) % len(MOTIFS)]:
                note = lead_note(scale[idx], length * step * 0.95, spec["lead"])
                stereo(note, at + s * step, gain, 0.45)
                mix(send, note, at + (s + 2) * step, gain * 0.9, True)
        for kind, pattern in KITS[spec["drums"]].items():
            for s, hit in enumerate(pattern):
                if hit == "x":
                    swing = 0.3 * step if kind == "shaker" and s % 2 else 0.0
                    mix(drums, drum(kind), at + s * step + swing,
                        DRUM_GAIN[kind] * rng.uniform(0.85, 1.0), True)
    # Reverb two copies and keep the second, so tails cross the loop point.
    n = len(send)
    for out, offset in ((left, 0), (right, 23)):
        wet = reverb(send * 2, wet=1.0, size=1.5, damp=0.4, offset=offset)
        for i in range(n):
            out[i] = math.tanh(out[i] + drums[i] + (wet[n + i] - send[i]) * 0.5)
    save_ogg("music/" + name, left, right)


# ---------------------------------------------------------------- ambience
AMB_LEN = 18.0


def water_bed(dur, seed, level):
    rng = random.Random(seed)
    p1, p2 = rng.uniform(0, TAU), rng.uniform(0, TAU)
    lap = svf(noise(dur, seed), lambda t: 650 + 260 * math.sin(TAU * 0.33 * t + p1), 1.1, "band")
    return [v * level * (0.75 + 0.25 * math.sin(TAU * 0.21 * i / SR + p2)) for i, v in enumerate(lap)]


def wind(dur, seed, base, spread, q):
    rng = random.Random(seed)
    p = [rng.uniform(0, TAU) for _ in range(3)]
    cut = lambda t: base + spread * (math.sin(TAU * 0.11 * t + p[0]) + 0.5 * math.sin(TAU * 0.29 * t + p[1]))
    x = svf(noise(dur, seed + 1), cut, q, "band")
    return [v * (0.65 + 0.35 * math.sin(TAU * 0.13 * i / SR + p[2])) for i, v in enumerate(x)]


def chirp(rng):
    f = rng.uniform(2200, 4200)
    out = zeros(0.5)
    for i in range(rng.randint(2, 5)):
        bend = rng.uniform(-6, 9)
        mix(out, adsr(osc(0.07, lambda t: f * (1 + bend * t)), 0.012, 0.03), i * 0.085)
    return out


def hawk(rng):
    f = rng.uniform(1700, 2100)
    x = osc(0.9, lambda t: f * (1 - 0.3 * t) * (1 + 0.02 * math.sin(TAU * 31 * t)), "triangle")
    return env(svf(x, f, 2.0, "band"), 0.08, 0.3)


def creak(rng):
    x = noise(0.25, rng.randrange(1 << 30))
    return env(svf(x, rng.uniform(1400, 3600), 14.0, "band"), 0.001, 0.035)


def clank(rng):
    f = rng.uniform(260, 620)
    return add_layers((1.0, env(osc(0.8, f), 0.001, 0.14)), (0.6, env(osc(0.8, f * 2.41), 0.001, 0.08)),
                      (0.3, env(osc(0.8, f * 3.9), 0.001, 0.05)))


def steam(rng):
    return env(svf(noise(1.4, rng.randrange(1 << 30)), 4200, 0.8, "high"), 0.15, 0.3)


def flyby(rng):
    f0 = rng.uniform(500, 900)
    x = svf(noise(2.2, rng.randrange(1 << 30)), lambda t: f0 * (1.6 - 0.45 * t), 3.0, "band")
    return [v * math.sin(math.pi * i / len(x)) ** 2 for i, v in enumerate(x)]


def blip(rng):
    return env(osc(0.3, hz(rng.choice((81, 84, 88, 93)))), 0.005, 0.06)


# biome: list of (one-shot maker, count, gain)
AMB_EVENTS = {
    "jungle": [(chirp, 22, 0.4)],
    "desert": [(hawk, 3, 0.22)],
    "ice": [(creak, 16, 0.7)],
    "industrial": [(clank, 9, 0.16), (steam, 4, 0.12)],
    "neon": [(flyby, 5, 0.4), (blip, 10, 0.1)],
}


def render_ambience(biome):
    fade = 2.0
    d = AMB_LEN + fade
    pair = []
    for side in (0, 1):
        s = 100 + side * 7
        if biome == "jungle":
            insects = svf(noise(d, s + 3), 5600, 9.0, "band")
            bed = add_layers((1.0, water_bed(d, s, 0.5)),
                             (0.09, [v * (0.5 + 0.5 * math.sin(TAU * 23 * i / SR)) for i, v in enumerate(insects)]))
        elif biome == "desert":
            bed = add_layers((0.5, wind(d, s, 520, 220, 1.2)), (0.6, water_bed(d, s + 2, 0.4)))
        elif biome == "ice":
            bed = add_layers((0.8, wind(d, s, 760, 330, 5.0)), (0.4, wind(d, s + 5, 300, 90, 1.0)))
        elif biome == "industrial":
            bed = add_layers((0.16, osc(d, 50.0)), (0.08, osc(d, 100.5, "triangle")),
                             (0.5, svf(noise(d, s), 240, 0.8)), (0.2, water_bed(d, s + 2, 0.5)))
        else:  # neon
            bed = add_layers((0.09, svf(osc(d, 60.0, "saw"), 420)), (0.05, osc(d, 180.3)),
                             (0.35, water_bed(d, s + 2, 0.5)), (0.3, wind(d, s, 320, 110, 0.9)))
        pair.append(loop_fold(bed, fade))
    rng = random.Random(sum(map(ord, biome)))
    for make, count, gain in AMB_EVENTS[biome]:
        for _ in range(count):
            event, at, pan = make(rng), rng.uniform(0, AMB_LEN), rng.uniform(0.1, 0.9)
            g = gain * rng.uniform(0.4, 1.0)
            mix(pair[0], event, at, g * (1 - pan), True)
            mix(pair[1], event, at, g * pan, True)
    save_ogg("ambience/ambient_" + biome, pair[0], pair[1], 0.7)


# ---------------------------------------------------------------- main
def render_sfx(_):
    save_sfx("laser", sfx_laser(), 0.8)
    save_sfx("enemy_laser", sfx_enemy_laser(), 0.75)
    save_sfx("missile", sfx_missile())
    save_sfx("explosion_small", explosion(0.8, 78, 1))
    save_sfx("explosion_big", explosion(1.8, 56, 2, boom2=0.17), 0.95)
    save_sfx("hit_player", sfx_hit_player())
    save_sfx("hit_enemy", sfx_hit_enemy(), 0.7)
    save_sfx("pickup_fuel", sfx_pickup_fuel(), 0.8)
    save_sfx("pickup_energy", sfx_pickup_energy(), 0.8)
    save_sfx("alarm_low_fuel", sfx_alarm(), 0.7)
    save_sfx("boss_alarm", sfx_boss_alarm(), 0.85)
    save_sfx("ui_hover", sfx_ui_hover(), 0.4)
    save_sfx("ui_click", sfx_ui_click(), 0.65)
    save_sfx("ui_confirm", sfx_ui_confirm(), 0.7)
    save_sfx("splash", sfx_splash(), 0.85)
    save_sfx("victory", sfx_victory(), 0.85)
    save_sfx("defeat", sfx_defeat(), 0.85)
    save_sfx("engine_loop", sfx_engine_loop(), 0.7)


def _run(job):
    job[0](job[1])


def main():
    os.makedirs(os.path.join(ROOT, "sfx"), exist_ok=True)
    jobs = [(render_sfx, None)]
    jobs += [(render_track, name) for name in TRACKS]
    jobs += [(render_ambience, biome) for biome in AMB_EVENTS]
    with Pool() as pool:
        pool.map(_run, jobs)


if __name__ == "__main__":
    main()
