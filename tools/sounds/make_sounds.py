"""Makes Afterbell's original sound effects and music loops from scratch (no samples).

Run:  python3 tools/sounds/make_sounds.py            (all)
      python3 tools/sounds/make_sounds.py tap win     (just these)
Needs numpy and ffmpeg (with libvorbis). Writes .ogg files to assets/sounds/.
Everything is synthesized here, so it's all ours. Change notes, tempos and tones freely.
Only remake the sounds you changed: a remade file is a new file, and the upload job uploads it again.
"""
import os
import subprocess
import sys
import tempfile
import wave

import numpy as np

RATE = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "sounds")
rng = np.random.default_rng(7)

# ---------------------------------------------------------------- building blocks


def hz(note):
    """MIDI note number to frequency."""
    return 440.0 * 2 ** ((note - 69) / 12)


def t(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def osc(kind, freq, seconds, duty=0.5):
    """freq may be a number or an array (for glides)."""
    n = int(seconds * RATE)
    f = np.broadcast_to(np.asarray(freq, dtype=float), (n,)) if np.ndim(freq) else np.full(n, float(freq))
    phase = np.cumsum(f) / RATE % 1.0
    if kind == "sine":
        return np.sin(2 * np.pi * phase)
    if kind == "square":
        return np.where(phase < duty, 1.0, -1.0) * 0.6
    if kind == "tri":
        return 4 * np.abs(phase - 0.5) - 1
    if kind == "saw":
        return (2 * phase - 1) * 0.6
    raise ValueError(kind)


def noise(seconds):
    return rng.uniform(-1, 1, int(seconds * RATE))


def env(n, attack=0.005, decay=0.1, sustain=0.6, release=0.05, hold=None):
    """ADSR over n samples. hold = seconds at sustain before release (default: fill)."""
    a, d, r = int(attack * RATE), int(decay * RATE), int(release * RATE)
    s = max(0, n - a - d - r) if hold is None else int(hold * RATE)
    e = np.concatenate(
        [np.linspace(0, 1, max(a, 1)), np.linspace(1, sustain, max(d, 1)), np.full(s, sustain), np.linspace(sustain, 0, max(r, 1))]
    )
    if len(e) < n:
        e = np.concatenate([e, np.zeros(n - len(e))])
    return e[:n]


def pluck(n, speed=12.0):
    return np.exp(-np.arange(n) / RATE * speed)


def lowpass(x, cutoff):
    a = np.exp(-2 * np.pi * cutoff / RATE)
    y = np.empty_like(x)
    acc = 0.0
    for i, v in enumerate(x):
        acc = (1 - a) * v + a * acc
        y[i] = acc
    return y


def mix_at(buf, sound, start_seconds, gain=1.0):
    i = int(start_seconds * RATE)
    end = min(len(buf), i + len(sound))
    if end > i:
        buf[i:end] += sound[: end - i] * gain
    return buf


def tone(note, seconds, kind="square", speed=8.0, duty=0.5, vib=0.0):
    n = int(seconds * RATE)
    f = hz(note)
    if vib:
        f = f * (1 + vib * np.sin(2 * np.pi * 5.5 * t(seconds)))
    return osc(kind, f, seconds, duty) * pluck(n, speed) * env(n, 0.003, 0.02, 1.0, 0.02)


def save(name, x, peak=0.89):
    x = x - np.mean(x)
    m = np.max(np.abs(x)) or 1.0
    x = x / m * peak
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        wav = os.path.join(tmp, name + ".wav")
        with wave.open(wav, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(RATE)
            w.writeframes((x * 32767).astype("<i2").tobytes())
        out = os.path.join(OUT, name + ".ogg")
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-i", wav, "-c:a", "libvorbis", "-q:a", "4", "-map_metadata", "-1", out],
            check=True,
        )
    print("wrote", os.path.relpath(out))


# ---------------------------------------------------------------- sound effects


def sfx_tap():
    return tone(84, 0.06, "square", speed=60, duty=0.25)


def sfx_confirm():
    b = np.zeros(int(0.22 * RATE))
    mix_at(b, tone(76, 0.1, "square", 25, 0.25), 0)
    mix_at(b, tone(83, 0.14, "square", 18, 0.25), 0.07)
    return b


def sfx_back():
    b = np.zeros(int(0.2 * RATE))
    mix_at(b, tone(79, 0.09, "tri", 25), 0)
    mix_at(b, tone(72, 0.12, "tri", 20), 0.06)
    return b


def sfx_hit():
    s = 0.18
    n = int(s * RATE)
    thump = osc("sine", np.linspace(180, 50, n), s) * pluck(n, 22)
    crack = lowpass(noise(s), 3000) * pluck(n, 45)
    return thump + crack * 0.8


def sfx_crit():
    s = 0.45
    n = int(s * RATE)
    b = np.zeros(n)
    mix_at(b, sfx_hit() * 1.2, 0)
    m = int(0.3 * RATE)
    zing = osc("square", np.linspace(hz(84), hz(96), m), 0.3, 0.2) * pluck(m, 9)
    mix_at(b, zing, 0.05, 0.5)
    return b


def sfx_heal():
    b = np.zeros(int(0.7 * RATE))
    for i, note in enumerate([72, 76, 79, 84, 88]):
        mix_at(b, tone(note, 0.35, "tri", 7, vib=0.01), i * 0.07)
    shimmer = lowpass(noise(0.7), 6000) * np.linspace(0, 1, int(0.7 * RATE)) ** 2 * pluck(int(0.7 * RATE), 3) * 0.15
    return b + shimmer


def sfx_guard():
    s = 0.35
    n = int(s * RATE)
    clank = sum(osc("sine", f, s) * pluck(n, 14 + i * 4) for i, f in enumerate([523, 1180, 1710, 2460]))
    return clank * 0.5 + lowpass(noise(s), 5000) * pluck(n, 60) * 0.5


def sfx_level_up():
    b = np.zeros(int(1.3 * RATE))
    for i, note in enumerate([72, 76, 79, 84]):
        mix_at(b, tone(note, 0.18, "square", 12, 0.25), i * 0.09)
    for note in [72, 76, 79, 84, 88]:
        mix_at(b, tone(note, 0.9, "square" if note == 88 else "tri", 3.5, 0.25, vib=0.008), 0.4, 0.7)
    return b


def sfx_rank_up():
    b = np.zeros(int(0.9 * RATE))
    for i, note in enumerate([79, 83, 86, 91]):
        mix_at(b, tone(note, 0.4, "tri", 6, vib=0.01), i * 0.08)
    mix_at(b, tone(91, 0.5, "square", 5, 0.125), 0.32, 0.4)
    return b


def sfx_win():
    b = np.zeros(int(2.4 * RATE))
    melody = [(72, 0, 0.12), (72, 0.13, 0.12), (72, 0.26, 0.12), (72, 0.39, 0.3), (68, 0.72, 0.3), (70, 1.05, 0.3), (72, 1.38, 0.18), (70, 1.57, 0.12), (72, 1.72, 0.65)]
    for note, start, dur in melody:
        mix_at(b, tone(note + 4, dur + 0.05, "square", 3 / dur, 0.25), start)
    for note, start in [(48, 0), (44, 0.72), (46, 1.05), (48, 1.38)]:
        mix_at(b, tone(note, 0.4 if start < 1.3 else 0.9, "tri", 3), start, 0.8)
    return b


def sfx_lose():
    b = np.zeros(int(1.8 * RATE))
    for i, note in enumerate([71, 70, 69]):
        mix_at(b, tone(note, 0.32, "tri", 5, vib=0.015), i * 0.33)
    mix_at(b, tone(68, 0.85, "tri", 2.2, vib=0.03), 0.99)
    mix_at(b, tone(44, 1.0, "tri", 2.5), 0.99, 0.6)
    return b


def sfx_quiz_right():
    b = np.zeros(int(0.5 * RATE))
    mix_at(b, tone(84, 0.25, "sine", 9) + tone(96, 0.25, "sine", 12) * 0.3, 0)
    mix_at(b, tone(88, 0.35, "sine", 7) + tone(100, 0.35, "sine", 10) * 0.3, 0.1)
    return b


def sfx_quiz_wrong():
    b = np.zeros(int(0.45 * RATE))
    mix_at(b, lowpass(tone(55, 0.18, "square", 8, 0.4), 1500), 0)
    mix_at(b, lowpass(tone(52, 0.25, "square", 7, 0.4), 1500), 0.17)
    return b


def sfx_talk():
    """A soft little blip when a talk line starts."""
    return lowpass(tone(77, 0.07, "square", 40, 0.5), 2500)


def sfx_gift():
    b = np.zeros(int(1.0 * RATE))
    pop = lowpass(noise(0.08), 2500) * pluck(int(0.08 * RATE), 40)
    mix_at(b, pop, 0, 0.6)
    for i, note in enumerate([79, 84, 88, 91, 96]):
        mix_at(b, tone(note, 0.4, "tri", 6, vib=0.01), 0.06 + i * 0.06)
    mix_at(b, tone(96, 0.6, "sine", 4) * 0.5, 0.36)
    return b


def sfx_stairs():
    s = 0.9
    n = int(s * RATE)
    sweep = osc("tri", np.linspace(hz(60), hz(84), n), s) * env(n, 0.05, 0.2, 0.7, 0.4)
    air = lowpass(noise(s), 2000) * env(n, 0.3, 0.2, 0.5, 0.4) * 0.4
    return sweep * 0.6 + air


def sfx_rest():
    b = np.zeros(int(1.4 * RATE))
    for i, note in enumerate([72, 79, 76, 84]):
        mix_at(b, tone(note, 0.9, "sine", 2.5) + tone(note + 12, 0.9, "sine", 4) * 0.2, i * 0.18)
    return b


def sfx_echo_join():
    s = 1.2
    n = int(s * RATE)
    b = np.zeros(n)
    swirl = osc("sine", hz(72) * (1 + 0.5 * np.linspace(0, 1, n)) * (1 + 0.03 * np.sin(2 * np.pi * 7 * t(s))), s)
    mix_at(b, swirl * env(n, 0.3, 0.3, 0.6, 0.5) * 0.5, 0)
    for i, note in enumerate([74, 78, 81, 86]):
        mix_at(b, tone(note, 0.5, "tri", 5), 0.45 + i * 0.08, 0.8)
    return b


def sfx_rush():
    s = 0.8
    n = int(s * RATE)
    b = np.zeros(n)
    whoosh = lowpass(noise(s), 1500) * env(n, 0.25, 0.05, 0.6, 0.4)
    mix_at(b, whoosh, 0, 0.8)
    mix_at(b, sfx_hit() * 1.3, 0.3)
    m = int(0.4 * RATE)
    mix_at(b, osc("saw", np.linspace(hz(55), hz(79), m), 0.4) * pluck(m, 5), 0.3, 0.4)
    return b


def bell(note, seconds, bright=1.0):
    """A struck bell: a few inharmonic partials that ring and fade at different speeds."""
    n = int(seconds * RATE)
    f0 = hz(note)
    out = np.zeros(n)
    for ratio, gain, fade in [(0.5, 0.5, 0.6), (1.0, 1.0, 1.0), (1.19, 0.5 * bright, 1.6), (1.5, 0.4 * bright, 2.0),
                              (2.0, 0.35 * bright, 2.6), (2.74, 0.2 * bright, 3.5)]:
        decay = np.exp(-t(seconds) * fade * 3.0 / seconds)
        out += osc("sine", f0 * ratio, seconds) * gain * decay
    strike = int(0.004 * RATE)
    out[:strike] *= np.linspace(0, 1, strike)
    return out


def sfx_bell_school():
    """The normal school bell: bright, quick double ring."""
    b = np.zeros(int(2.4 * RATE))
    for i in range(6):
        mix_at(b, bell(88, 0.5, 1.2), i * 0.11, 0.7)
    mix_at(b, bell(88, 1.8, 1.2), 0.66, 0.9)
    return b


def sfx_bell_after():
    """The Afterbell: deep, slow and a little wrong (the overtones are bent out of tune)."""
    s = 5.0
    n = int(s * RATE)
    b = np.zeros(n)
    for i, start in enumerate([0.0, 1.6]):
        ring = bell(43, s - start, 0.8)
        wobble = 1 + 0.004 * np.sin(2 * np.pi * 0.7 * t(s - start))
        bent = osc("sine", hz(43) * 1.13 * wobble, s - start) * np.exp(-t(s - start) * 0.9) * 0.4
        mix_at(b, ring + bent, start, 1.0 - 0.25 * i)
    hum = osc("sine", hz(31), s) * env(n, 0.8, 0.5, 0.5, 2.0) * 0.25
    return b + hum


def sfx_drop():
    """Falling through the floor: a watery ripple, then a long downward whoosh."""
    s = 2.6
    n = int(s * RATE)
    b = np.zeros(n)
    for i in range(5):
        m = int(0.25 * RATE)
        drip = osc("sine", np.linspace(hz(84 - i * 3), hz(72 - i * 3), m), 0.25) * pluck(m, 14)
        mix_at(b, drip, i * 0.09, 0.4)
    whoosh = lowpass(noise(2.0), 900) * env(int(2.0 * RATE), 0.6, 0.2, 0.7, 1.0)
    mix_at(b, whoosh, 0.5, 0.9)
    m = int(2.0 * RATE)
    mix_at(b, osc("tri", np.linspace(hz(62), hz(30), m), 2.0) * env(m, 0.4, 0.2, 0.6, 1.0), 0.5, 0.35)
    return b


def sfx_echo_burst():
    """Your Echo bursting out for the first time: a rising swell, a big hit and a bright shimmer."""
    s = 2.0
    n = int(s * RATE)
    b = np.zeros(n)
    m = int(0.6 * RATE)
    mix_at(b, lowpass(noise(0.6), 2500) * np.linspace(0, 1, m) ** 2, 0, 0.6)
    mix_at(b, osc("saw", np.linspace(hz(48), hz(72), m), 0.6) * np.linspace(0, 1, m) ** 2, 0, 0.3)
    mix_at(b, sfx_hit() * 1.4, 0.58)
    for i, note in enumerate([79, 83, 86, 91, 95]):
        mix_at(b, tone(note, 0.7, "tri", 4), 0.62 + i * 0.05, 0.45)
    return b


SFX = {
    "tap": sfx_tap,
    "confirm": sfx_confirm,
    "back": sfx_back,
    "hit": sfx_hit,
    "crit": sfx_crit,
    "heal": sfx_heal,
    "guard": sfx_guard,
    "level_up": sfx_level_up,
    "rank_up": sfx_rank_up,
    "win": sfx_win,
    "lose": sfx_lose,
    "quiz_right": sfx_quiz_right,
    "quiz_wrong": sfx_quiz_wrong,
    "talk": sfx_talk,
    "gift": sfx_gift,
    "stairs": sfx_stairs,
    "rest": sfx_rest,
    "echo_join": sfx_echo_join,
    "rush": sfx_rush,
    "bell_school": sfx_bell_school,
    "bell_after": sfx_bell_after,
    "drop": sfx_drop,
    "echo_burst": sfx_echo_burst,
}

# ---------------------------------------------------------------- music loops
# Each loop is a whole number of bars, so it repeats cleanly. Chords are (root, quality) per bar.

MAJOR = [0, 2, 4, 5, 7, 9, 11]
MINOR = [0, 2, 3, 5, 7, 8, 10]


def chord_tones(root, quality):
    third = 4 if quality == "maj" else 3
    return [root, root + third, root + 7]


def kick(s=0.25):
    n = int(s * RATE)
    return osc("sine", np.linspace(120, 40, n), s) * pluck(n, 18)


def snare(s=0.2):
    n = int(s * RATE)
    return lowpass(noise(s), 5000) * pluck(n, 22) * 0.6 + osc("tri", 190, s) * pluck(n, 30) * 0.3


def hat(s=0.05):
    n = int(s * RATE)
    x = noise(s)
    return (x - lowpass(x, 6000)) * pluck(n, 80) * 0.5


def song(bpm, bars, key, scale, chords, lead_kind, seed, drums, arp=False, lead_gain=0.5, bass_style="root"):
    beat = 60 / bpm
    total = bars * 4 * beat
    b = np.zeros(int(total * RATE) + 1)
    r = np.random.default_rng(seed)
    # A short motif that repeats with small changes, so it sounds like a tune and not noodling.
    motif_rhythm = [0, 1, 1.5, 2, 3] if bpm < 120 else [0, 0.5, 1, 1.5, 2, 2.5, 3, 3.5]
    motif = [int(r.integers(0, 5)) for _ in motif_rhythm]
    for bar in range(bars):
        root, quality = chords[bar % len(chords)]
        start = bar * 4 * beat
        tones = chord_tones(key + root, quality)
        # Bass
        if bass_style == "eighths":
            for k in range(8):
                note = tones[0] - 24 + (12 if k % 4 == 3 else 0)
                mix_at(b, tone(note, beat / 2, "tri", 6), start + k * beat / 2, 0.55)
        else:
            for k, off in enumerate([0, 2]):
                note = tones[0] - 24 if k == 0 else tones[2] - 24
                mix_at(b, tone(note, beat * 1.9, "tri", 2.5), start + off * beat, 0.6)
        # Chord pad or arpeggio
        if arp:
            for k in range(8):
                note = tones[k % 3] + (12 if k >= 4 else 0)
                mix_at(b, tone(note, beat / 2, "square", 14, 0.125), start + k * beat / 2, 0.16)
        else:
            for note in tones:
                mix_at(b, lowpass(tone(note, beat * 3.8, "saw", 1.2), 1800), start, 0.08)
        # Lead: the motif, shifted to fit this bar's chord, resting every 4th bar's second half
        if bar % 8 not in (3, 7) or bpm >= 120:
            for k, (pos, step) in enumerate(zip(motif_rhythm, motif)):
                if bar % 4 == 3 and pos >= 2:
                    continue
                degree = (step + (bar % 2) * (k % 2)) % len(scale)
                note = key + 12 + scale[degree]
                # Snap toward the nearest chord tone on strong beats
                if pos in (0, 2):
                    note = min((c + 12 for c in tones), key=lambda c: abs(c - note))
                length = (motif_rhythm[k + 1] if k + 1 < len(motif_rhythm) else 4) - pos
                mix_at(b, tone(note, beat * length * 0.95, lead_kind, 4 / length, 0.25, vib=0.006), start + pos * beat, lead_gain)
        # Drums
        for k in range(8):
            when = start + k * beat / 2
            if drums == "soft":
                if k % 2 == 1:
                    mix_at(b, hat(), when, 0.35)
                if k == 0 or k == 5:
                    mix_at(b, kick(), when, 0.5)
            elif drums == "pulse":
                if k in (0, 4):
                    mix_at(b, kick(), when, 0.35)
                if k % 2 == 1:
                    mix_at(b, hat(), when, 0.2)
            elif drums in ("drive", "heavy"):
                mix_at(b, hat(), when, 0.35)
                if k in (0, 3, 4) or (drums == "heavy" and k == 7):
                    mix_at(b, kick(), when, 0.7)
                if k in (2, 6):
                    mix_at(b, snare(), when, 0.6)
    # Wrap the tail of the last notes back to the start so the loop has no click.
    n = int(total * RATE)
    tail = b[n:]
    b = b[:n]
    b[: len(tail)] += tail
    return b


def music_day():
    return song(108, 16, 60, MAJOR, [(0, "maj"), (9, "min"), (5, "maj"), (7, "maj")], "square", 11, "soft")


def music_underside():
    return song(92, 16, 57, MINOR, [(0, "min"), (8, "maj"), (3, "maj"), (10, "maj")], "tri", 23, "pulse", arp=True, lead_gain=0.4)


def music_battle():
    return song(144, 16, 64, MINOR, [(0, "min"), (10, "maj"), (8, "maj"), (10, "maj")], "square", 5, "drive", arp=True, bass_style="eighths")


def music_boss():
    return song(152, 16, 62, MINOR, [(0, "min"), (8, "maj"), (5, "min"), (7, "maj")], "saw", 41, "heavy", arp=True, lead_gain=0.45, bass_style="eighths")


MUSIC = {
    "music_day": music_day,
    "music_underside": music_underside,
    "music_battle": music_battle,
    "music_boss": music_boss,
}


# ---------------------------------------------------------------- ambience loops (quiet, fade with distance)


def seamless(make, seconds, fade=1.0):
    """Makes `seconds + fade` of sound and crossfades the extra onto the start, so it loops without a seam."""
    x = make(seconds + fade)
    n, f = int(seconds * RATE), int(fade * RATE)
    head = x[:f] * np.linspace(0, 1, f) + x[n : n + f] * np.linspace(1, 0, f)
    return np.concatenate([head, x[f:n]])


def amb_birds_raw(seconds):
    r = np.random.default_rng(3)
    b = np.zeros(int(seconds * RATE) + RATE)
    when = 0.2
    while when < seconds:
        base = r.uniform(2400, 3600)
        for k in range(int(r.integers(2, 5))):
            d = r.uniform(0.05, 0.11)
            m = int(d * RATE)
            up = r.random() < 0.5
            sweep = np.linspace(base * (0.8 if up else 1.25), base * (1.25 if up else 0.8), m)
            mix_at(b, osc("sine", sweep, d) * np.sin(np.linspace(0, np.pi, m)), when + k * (d + 0.03), r.uniform(0.3, 0.7))
        when += r.uniform(0.6, 2.2)
    return b[: int(seconds * RATE)]


def amb_birds():
    return seamless(amb_birds_raw, 12)


def amb_arcade_raw(seconds):
    r = np.random.default_rng(9)
    b = np.zeros(int(seconds * RATE) + RATE)
    when = 0.1
    scale = [72, 74, 76, 79, 81, 84, 86, 88]
    while when < seconds:
        for k in range(int(r.integers(2, 6))):
            note = scale[int(r.integers(0, len(scale)))]
            mix_at(b, tone(note, 0.09, "square", 25, 0.25), when + k * 0.08, 0.5)
        when += r.uniform(0.5, 1.6)
    return b[: int(seconds * RATE)]


def amb_arcade():
    return seamless(amb_arcade_raw, 8)


def amb_wind_raw(seconds):
    n = int(seconds * RATE)
    swell = 0.55 + 0.45 * np.sin(2 * np.pi * t(seconds) / 6.5) * np.sin(2 * np.pi * t(seconds) / 2.9 + 1)
    return lowpass(noise(seconds), 600) * swell[:n]


def amb_wind():
    return seamless(amb_wind_raw, 13)


AMBIENCE = {"amb_birds": amb_birds, "amb_arcade": amb_arcade, "amb_wind": amb_wind}


def main(names):
    global rng
    every = {**SFX, **MUSIC, **AMBIENCE}
    for name in names or every:
        if name not in every:
            sys.exit("Unknown sound " + name)
        # Same noise for the same name every time, however many sounds are made in one go.
        rng = np.random.default_rng(sum(ord(c) * (i + 1) for i, c in enumerate(name)))
        save(name, every[name](), peak=0.7 if name.startswith(("music_", "amb_")) else 0.89)


if __name__ == "__main__":
    main(sys.argv[1:])
