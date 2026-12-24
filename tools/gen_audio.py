# River Raiders 3D - Procedural original audio (no external samples).
# Run: python3 tools/gen_audio.py   (stdlib only, 22050 Hz mono 16-bit WAV)
import math
import os
import random
import struct
import wave

HERE = os.path.dirname(os.path.abspath(__file__))
SFX_DIR = os.path.abspath(os.path.join(HERE, "..", "assets", "audio", "sfx"))
MUS_DIR = os.path.abspath(os.path.join(HERE, "..", "assets", "audio", "music"))
SR = 22050
TAU = math.tau


def write_wav(path, samples):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    peak = max(1e-6, max(abs(s) for s in samples))
    gain = 0.85 / peak if peak > 0.85 else 1.0
    data = b"".join(
        struct.pack("<h", int(max(-1.0, min(1.0, s * gain)) * 32767)) for s in samples
    )
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(data)
    print("[audio] %s (%.1fs)" % (os.path.basename(path), len(samples) / SR))


def t_range(dur):
    return [i / SR for i in range(int(SR * dur))]


def sine(t, f):
    return math.sin(TAU * f * t)


def env_ad(t, a, d):
    """Attack/decay envelope."""
    if t < a:
        return t / max(a, 1e-6)
    return math.exp(-(t - a) / max(d, 1e-6))


def noise_periodic(t, seed, harmonics=48):
    """Seamlessly loopable noise: sum of harmonics with random phases."""
    rng = random.Random(seed)
    out = 0.0
    for k in range(1, harmonics + 1):
        out += rng.uniform(0.4, 1.0) / k * math.sin(TAU * k * (110.0) * t + rng.uniform(0, TAU))
    return out / math.sqrt(harmonics)


def lowpass_onepole(prev, x, fc):
    rc = 1.0 / (TAU * fc)
    dt = 1.0 / SR
    a = dt / (rc + dt)
    return prev + a * (x - prev)


def render(fn, dur):
    return [fn(t) for t in t_range(dur)]


# ---------------------------------------------------------------- sfx
def sfx_laser():
    def f(t):
        d = 0.14
        if t > d:
            return 0.0
        fr = 900 * (1 - 0.7 * t / d)
        sq = 1.0 if math.sin(TAU * fr * t) > 0 else -1.0
        return 0.5 * sq * env_ad(t, 0.002, 0.05)
    return render(f, 0.15)


def sfx_enemy_laser():
    def f(t):
        d = 0.18
        if t > d:
            return 0.0
        fr = 500 * (1 - 0.6 * t / d)
        sq = 1.0 if math.sin(TAU * fr * t) > 0 else -1.0
        return 0.45 * sq * env_ad(t, 0.002, 0.07)
    return render(f, 0.19)


def sfx_missile():
    rng = random.Random(5)
    prev = [0.0]
    def f(t):
        d = 0.45
        if t > d:
            return 0.0
        n = rng.uniform(-1, 1)
        prev[0] = lowpass_onepole(prev[0], n, 250 + 2500 * (1 - t / d))
        return 0.8 * prev[0] * env_ad(t, 0.01, 0.18)
    return render(f, 0.46)


def _explosion(dur, cutoff, sub, seed):
    rng = random.Random(seed)
    prev = [0.0]
    def f(t):
        n = rng.uniform(-1, 1)
        prev[0] = lowpass_onepole(prev[0], n, cutoff * (1 - 0.7 * t / dur))
        body = prev[0] * math.exp(-t / (dur * 0.35))
        rumble = sub * 0.6 * math.sin(TAU * (58 - 20 * t / dur) * t) * math.exp(-t / (dur * 0.5))
        crack = n * math.exp(-t / 0.02) * 0.5
        return body + rumble + crack
    return render(f, dur)


def sfx_pickup_fuel():
    def f(t):
        d = 0.22
        if t > d:
            return 0.0
        fr = 523 if t < d / 2 else 784
        return 0.6 * sine(t, fr) * env_ad(t, 0.004, 0.09)
    return render(f, 0.23)


def sfx_pickup_energy():
    def f(t):
        d = 0.3
        if t > d:
            return 0.0
        notes = (660, 990, 1320)
        fr = notes[min(int(t / (d / 3)), 2)]
        return 0.5 * (sine(t, fr) + 0.3 * sine(t, fr * 2)) * env_ad(t, 0.004, 0.1)
    return render(f, 0.31)


def sfx_alarm():
    def f(t):
        d = 0.9
        if t > d:
            return 0.0
        fr = 880 if int(t / 0.15) % 2 == 0 else 620
        sq = 1.0 if math.sin(TAU * fr * t) > 0 else -1.0
        return 0.4 * sq * (1 - t / d)
    return render(f, 0.91)


def sfx_boss_alarm():
    def f(t):
        d = 1.4
        if t > d:
            return 0.0
        fr = 300 + 250 * math.sin(TAU * 3 * t)
        sq = 1.0 if math.sin(TAU * fr * t) > 0 else -1.0
        return 0.45 * sq * math.sin(math.pi * t / d)
    return render(f, 1.41)


def sfx_ui_click():
    def f(t):
        d = 0.07
        if t > d:
            return 0.0
        return 0.5 * sine(t, 1400) * env_ad(t, 0.001, 0.02) + 0.2 * (random.Random(int(t * SR)).uniform(-1, 1)) * math.exp(-t / 0.008)
    return render(f, 0.08)


def sfx_ui_confirm():
    def f(t):
        d = 0.35
        if t > d:
            return 0.0
        fr = 660 if t < d / 2 else 880
        return 0.55 * sine(t, fr) * env_ad(t, 0.005, 0.12)
    return render(f, 0.36)


def sfx_splash():
    rng = random.Random(9)
    prev = [0.0]
    def f(t):
        d = 0.35
        if t > d:
            return 0.0
        n = rng.uniform(-1, 1)
        prev[0] = lowpass_onepole(prev[0], n, 3000)
        hp = n - prev[0]
        return 0.6 * hp * math.exp(-t / 0.1)
    return render(f, 0.36)


def sfx_hit_player():
    def f(t):
        d = 0.25
        if t > d:
            return 0.0
        sq = 1.0 if math.sin(TAU * 180 * t) > 0 else -1.0
        return 0.6 * sq * env_ad(t, 0.001, 0.08) + 0.3 * sine(t, 90) * env_ad(t, 0.001, 0.12)
    return render(f, 0.26)


def sfx_engine_loop():
    """2 s seamless engine loop: periodic hum + modulated noise."""
    def f(t):
        mod = 0.75 + 0.25 * math.sin(TAU * 2 * t)
        hum = 0.35 * sine(t, 82) * mod + 0.18 * sine(t, 164) * (1.6 - mod)
        air = 0.22 * noise_periodic(t, 11, 40) * mod
        return hum + air
    return render(f, 2.0)


# ---------------------------------------------------------------- music
NOTE = lambda n: 440.0 * (2 ** ((n - 69) / 12))  # midi -> hz


def _voice_pad(t, freqs, dur, level=0.22):
    out = 0.0
    for i, fr in enumerate(freqs):
        det = 1 + 0.003 * math.sin(TAU * 0.7 * t + i)
        out += sine(t, fr * det) + 0.5 * sine(t, fr * 2 * det)
    att = min(0.8, dur * 0.2)
    env = min(t / att, 1.0) * min((dur - t) / att, 1.0) if dur > 0 else 0
    return level * out * max(env, 0.0) / len(freqs)


def _voice_arp(t, freqs, beat, level=0.14):
    step = int(t / (beat / 2))
    fr = freqs[step % len(freqs)] * (2 if (step // len(freqs)) % 4 == 3 else 1)
    ph = t % (beat / 2)
    sq = 1.0 if math.sin(TAU * fr * t) > 0 else -1.0
    return level * sq * math.exp(-ph / (beat * 0.25))


def _voice_bass(t, root, beat, level=0.3):
    step = int(t / beat)
    fr = root if step % 4 != 3 else root * 1.5
    ph = t % beat
    return level * sine(t, fr / 2) * min(ph / 0.02, 1.0) * math.exp(-ph / (beat * 0.8))


def _voice_kick(t, beat, level=0.5):
    ph = t % beat
    if ph > 0.12:
        return 0.0
    return level * sine(t, 110 * (1 - 2.2 * ph)) * math.exp(-ph / 0.05)


def _voice_hat(t, beat, level=0.1, seed=3):
    ph = t % (beat / 2)
    if ph > 0.05:
        return 0.0
    return level * noise_periodic(t + seed * 0.13, seed, 24) * math.exp(-ph / 0.02)


def make_track(name, dur, bpm, chords, style):
    beat = 60.0 / bpm

    def f(t):
        tt = t % dur
        ci = int(tt / (dur / len(chords))) % len(chords)
        ch = chords[ci]
        freqs = [NOTE(n) for n in ch]
        out = _voice_pad(tt, freqs, dur / len(chords), 0.2 if style != "sparse" else 0.16)
        out += _voice_bass(tt, freqs[0], beat)
        if style in ("arp", "synthwave", "tense"):
            out += _voice_arp(tt, freqs, beat, 0.12 if style != "tense" else 0.1)
        if style in ("arp", "synthwave", "industrial", "tense"):
            out += _voice_kick(tt, beat, 0.4 if style != "industrial" else 0.5)
            out += _voice_hat(tt, beat, 0.08, seed=abs(sum(map(ord, name))) % 7)
        return out
    return render(f, dur)


MAJOR = [[60, 64, 67], [57, 60, 64], [53, 57, 60], [55, 59, 62]]
MINOR = [[57, 60, 64], [53, 57, 60], [48, 52, 55], [55, 59, 62]]
DORIAN = [[62, 65, 69], [60, 64, 67], [57, 60, 64], [57, 62, 65]]


def main():
    # --- SFX
    write_wav(os.path.join(SFX_DIR, "laser.wav"), sfx_laser())
    write_wav(os.path.join(SFX_DIR, "enemy_laser.wav"), sfx_enemy_laser())
    write_wav(os.path.join(SFX_DIR, "missile.wav"), sfx_missile())
    write_wav(os.path.join(SFX_DIR, "explosion_small.wav"), _explosion(0.6, 900, 0.5, 1))
    write_wav(os.path.join(SFX_DIR, "explosion_big.wav"), _explosion(1.4, 600, 0.9, 2))
    write_wav(os.path.join(SFX_DIR, "hit_player.wav"), sfx_hit_player())
    write_wav(os.path.join(SFX_DIR, "pickup_fuel.wav"), sfx_pickup_fuel())
    write_wav(os.path.join(SFX_DIR, "pickup_energy.wav"), sfx_pickup_energy())
    write_wav(os.path.join(SFX_DIR, "alarm_low_fuel.wav"), sfx_alarm())
    write_wav(os.path.join(SFX_DIR, "boss_alarm.wav"), sfx_boss_alarm())
    write_wav(os.path.join(SFX_DIR, "ui_click.wav"), sfx_ui_click())
    write_wav(os.path.join(SFX_DIR, "ui_confirm.wav"), sfx_ui_confirm())
    write_wav(os.path.join(SFX_DIR, "splash.wav"), sfx_splash())
    write_wav(os.path.join(SFX_DIR, "engine_loop.wav"), sfx_engine_loop())
    # --- Music
    write_wav(os.path.join(MUS_DIR, "menu_theme.wav"),
              make_track("menu", 24.0, 84, MINOR, "arp"))
    write_wav(os.path.join(MUS_DIR, "biome_jungle.wav"),
              make_track("jungle", 24.0, 100, MAJOR, "arp"))
    write_wav(os.path.join(MUS_DIR, "biome_desert.wav"),
              make_track("desert", 24.0, 96, DORIAN, "arp"))
    write_wav(os.path.join(MUS_DIR, "biome_ice.wav"),
              make_track("ice", 24.0, 72, MINOR, "sparse"))
    write_wav(os.path.join(MUS_DIR, "biome_industrial.wav"),
              make_track("industrial", 24.0, 112, MINOR, "industrial"))
    write_wav(os.path.join(MUS_DIR, "biome_neon.wav"),
              make_track("neon", 24.0, 118, MINOR, "synthwave"))
    write_wav(os.path.join(MUS_DIR, "boss_theme.wav"),
              make_track("boss", 20.0, 140, MINOR, "tense"))


if __name__ == "__main__":
    main()