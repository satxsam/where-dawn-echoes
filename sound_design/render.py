import numpy as np
import soundfile as sf
from pathlib import Path

rng = np.random.default_rng(1114)
S = 32000
tau = np.pi * 2
bars = 16
dur = bars * 4 + 10
frames = S * dur


def timeline(d):
    return np.arange(round(S * d)) / S


def hz(n):
    return 440 * 2 ** ((n - 69) / 12)


def env(t, a, r):
    return (
        np.sin(np.clip(t / a, 0, 1) * np.pi / 2) ** 2
        * np.sin(np.clip((t[-1] - t) / r, 0, 1) * np.pi / 2) ** 2
    )


def norm(x):
    return x / (np.sqrt(np.mean(x * x)) + 1e-10)


def noise(t, lo, hi):
    n = len(t)
    q = np.fft.rfftfreq(n, 1 / S)
    w = np.exp(-((q / hi) ** 2)) * (1 - np.exp(-((q / lo) ** 2)))
    return norm(np.fft.irfft(np.fft.rfft(rng.standard_normal(n)) * w, n))


def add(dst, at, s, pan=0):
    i = round(at * S)
    if i < 0:
        s = s[-i:]
        i = 0
    n = min(len(s), len(dst) - i)
    if n > 0:
        dst[i : i + n] += s[:n, None] * np.sqrt([1 - pan, 1 + pan])


def track():
    return np.zeros((frames, 2))


def verb(x, tail, wet):
    # Diffuse stereo tail and stone-wall reflections
    y = x.copy()
    t = timeline(tail)
    for c in range(2):
        ir = noise(t, 130, 2900) + 0.43 * noise(t, 380, 6600) * np.exp(-6 * t / tail)
        ir *= np.exp(-6.3 * t / tail) * np.clip((t - 0.028) / 0.048, 0, 1)
        ir /= np.linalg.norm(ir) * 2.95
        for j, a in [(0.034, 0.38), (0.065, 0.28), (0.094, -0.19), (0.176, 0.12)]:
            ir[round((j + c * 0.006) * S)] += a
        n = 1 << (len(x) + len(ir) - 1).bit_length()
        source = 0.72 * x[:, c] + 0.28 * x[:, 1 - c]
        y[:, c] += (
            wet * np.fft.irfft(np.fft.rfft(source, n) * np.fft.rfft(ir, n), n)[: len(x)]
        )
    return y


def strings(n, d, shade):
    # Independently bowed players, softened high harmonics and slow vibrato.
    t = timeline(d)
    f = hz(n)
    phase = (
        tau * f * t
        + f * 0.00042 * np.sin(t * tau * rng.uniform(4.3, 5.1))
        + f * 0.0031 * np.sin(5.4 * t + rng.uniform(0, 6.28))
    )
    y = np.zeros(len(t))
    for k in range(1, min(17, int(3400 / f))):
        gain = np.exp(-k * f / 1850) / (k**1.17)
        gain *= (
            0.68
            + 1.2 * np.exp(-(((k * f - 390) / 118) ** 2))
            + 0.8 * np.exp(-(((k * f - 810) / 170) ** 2))
        )
        if shade:
            gain *= (
                0.22
                + 1.1 * np.exp(-(((k * f - 485) / 125) ** 2))
                + 0.8 * np.exp(-(((k * f - 975) / 150) ** 2))
            )
        y += gain * np.sin(k * phase + rng.uniform(0, tau))
    y = norm(y) + noise(t, 510, 2900) * 0.026
    return (
        y * env(t, 0.95, 1.55) * (0.83 + 0.17 * np.sin(t * 1.7 + rng.uniform(0, tau)))
    )


def flute(n, d):
    t = timeline(d)
    f = hz(n)
    ph = (
        tau * f * t
        + 0.17 * np.sin(tau * 4.68 * t) * np.minimum(1, t * 2)
        + f * 0.0011 * np.sin(6 * t)
        + f * 0.0045 * np.exp(-t * 18)
    )
    air = noise(t, 670, 2650)
    return (
        (
            0.93 * np.sin(ph)
            + 0.19 * np.sin(ph * 2)
            + 0.055 * np.sin(ph * 3)
            + 0.042 * air
            + 0.10 * air * np.exp(-t * 19)
        )
        * env(t, 0.19, 0.36)
        * (0.74 + 0.15 * np.sin(t * 3.4) + 0.06 * np.sin(t * 14))
    )


def bell(f, d):
    t = timeline(d)
    y = t * 0
    for k, v, fall in [
        (0.5, 0.45, 4.1),
        (1, 0.78, 3.2),
        (1.191, 0.27, 2.55),
        (1.501, 0.27, 2.2),
        (2.001, 0.41, 1.85),
        (2.52, 0.13, 1.1),
        (2.99, 0.19, 0.87),
        (4.173, 0.13, 0.62),
        (5.41, 0.09, 0.39),
        (6.84, 0.06, 0.35),
        (8.71, 0.05, 0.21),
    ]:
        y += (
            v
            * np.exp(-t / fall)
            * np.sin(tau * f * k * t + 0.1)
            * (0.75 + 0.25 * np.cos(tau * k * 0.38 * t))
        )
    return y * env(t, 0.008, 0.65)


def sweep(d, lo, hi):
    t = timeline(d)
    a = t / d
    # A moving band of noise from 5 partially overlapping resonances.
    wave = t * 0
    for j in range(5):
        f = lo * (hi / lo) ** (j / 4)
        wave += noise(t, f * 0.64, f * 1.45) * np.exp(-(((a - j / 4) / 0.21) ** 2))
    return wave * env(t, d * 0.34, d * 0.57)


def low(d, f, end, decay):
    t = timeline(d)
    ph = tau * (end * t + (f - end) * (1 - np.exp(-t * 31)) / 31)
    return (
        (np.sin(ph) + 0.36 * np.sin(1.98 * ph))
        * env(t, 0.003, d * 0.34)
        * np.exp(-t * decay)
    )


def hit(kind):
    if kind == "lift":
        y = 0.27 * sweep(0.35, 260, 1620) + 0.24 * low(0.35, 190, 72, 22)
        for at in [0, 0.036, 0.093]:
            a = round(at * S)
            w = sweep(0.104, 2650, 770)
            y[a : a + len(w)] += 0.112 * w
    elif kind == "wingbeat":
        # A short intake, then air pushed down by the fan of primaries.
        y = .15*sweep(.49, 500, 1750)
        y[:round(.108*S)] += .16*sweep(.108, 1300, 4200)
        y[round(.07*S):] += .33*sweep(.42, 1700, 82) + .48*low(.42, 146, 67, 9)
        for j in range(6):
            a = round((.09+j*.019)*S)
            w = sweep(.125, 4500-j*520, 720)
            y[a:a+len(w)] += .072*w
    elif kind == "land":
        t = timeline(0.39)
        y = 0.85 * low(0.39, 180, 69, 14) + (
            0.42 * noise(t, 115, 450) + 0.18 * noise(t, 550, 4100)
        ) * np.exp(-t * 32) * env(t, 0.002, 0.05)
        for at in [0.034, 0.071, 0.095, 0.148]:
            a = round(at * S)
            y[a : a + 1500] += rng.uniform(0.03, 0.1) * sweep(1500 / S, 2400, 1200)
    elif kind == "dash":
        y = 0.27 * sweep(0.39, 3350, 94) + 0.31 * sweep(0.39, 730, 80)
    elif kind in ["blade", "heavy"]:
        deep = kind == "heavy"
        d = 0.42 if deep else 0.27
        t = timeline(d)
        y = 0.27 * sweep(d, 4400 if not deep else 1950, 145) + 0.20 * sweep(d, 780, 80)
        y += (
            0.13
            * np.sin(tau * (160 * t + 1950 * (1 - np.exp(-t * 11)) / 11))
            * env(t, 0.075, 0.18)
            * np.exp(-t * 6)
        )
        if deep:
            y += 0.39 * low(d, 270, 49, 9)
    elif kind in ["hit", "parry"]:
        hard = kind == "parry"
        t = timeline(0.97 if hard else 0.58)
        y = 0.94 * low(
            t[-1] + 1 / S, 238 if not hard else 360, 76 if not hard else 110, 16
        )
        y += env(t, 0.001, 0.2) * (
            0.65 * noise(t, 115, 690) * np.exp(-t * 24)
            + 0.42 * noise(t, 1280, 5500) * np.exp(-t * 82)
        )
        for f in [435, 702, 1195, 1701, 2917, 3460]:
            y += (
                (0.21 if hard else 0.12)
                * np.sin(tau * f * t)
                * np.exp(-t * ((3 if hard else 14) + f * 0.002))
                * env(t, 0.001, 0.2)
            )
    elif kind == "shift":
        t = timeline(2.55)
        y = 0.24 * low(2.55, 163, 55, 3)
        y += 0.085 * sweep(2.55, 1850, 65)
        for f in [73.416, 110, 220, 329.63]:
            y += (
                0.12
                * np.cos(tau * f * (t - 0.036 * np.exp(-t * 5)))
                * env(t, 0.04, 1.7)
                * np.exp(-t * 1.1)
            )
    elif kind == "call":
        y = bell(196, 6.5) + 0.41 * low(6.5, 166, 57, 6)
    elif kind in ["dawn", "reprise", "shelter", "duet", "free", "feather"]:
        # Brief answers to the score's rising D-F-A call.
        notes = {
            "dawn": [50, 57, 62],
            "reprise": [57, 53, 50],
            "shelter": [50, 53, 57],
            "duet": [50, 57, 62, 65],
            "free": [53, 57],
            "feather": [62, 69],
        }[kind]
        d = 2.4 if kind in ["duet", "dawn"] else 1.6
        y = 0.09 * sweep(d, 100, 2200)
        for i, n in enumerate(notes):
            at = round(S * 0.143 * i)
            phrase = flute(n, d - 0.16 * i)
            if kind == "reprise":
                phrase = phrase[::-1]
            y[at : at + len(phrase)] += 0.37 * phrase
        if kind == "dawn":
            y += 0.20 * low(d, 160, 73, 4)
    elif kind in ["quake", "slam", "hurt", "nightfall", "seal"]:
        d, pitch = {
            "quake": (1.6, 54),
            "slam": (0.74, 68),
            "hurt": (0.6, 80),
            "nightfall": (1.4, 49),
            "seal": (2.3, 73),
        }[kind]
        t = timeline(d)
        y = 0.82 * low(d, pitch * 3, pitch, 4 / d) + 0.27 * noise(t, 84, 550) * np.exp(
            -t * 6 / d
        ) * env(t, 0.004, 0.24)
        y += 0.18 * sweep(d, 1450, 55)
        if kind == "hurt":
            y += 0.36 * sweep(d, 5500, 620)
        if kind == "seal":
            y += 0.45 * bell(146.83, d)
        if kind == "nightfall":
            y += 0.18 * sweep(d, 87, 2100)
    elif kind == "rush":
        y = 0.30 * sweep(0.46, 2000, 95) + 0.25 * low(0.46, 150, 52, 7)
    elif kind == "shot":
        t = timeline(0.53)
        y = 0.20 * sweep(0.53, 2600, 470) + 0.32 * np.sin(
            tau * (710 * t - 480 * t * t)
        ) * env(t, 0.043, 0.41)
    else:
        raise ValueError(kind)
    return y


root = Path(__file__).resolve().parents[1] / "audio"


def effects():
    folder = root / "sfx"
    folder.mkdir(exist_ok=True, parents=True)
    for (
        kind
    ) in "lift land dash blade heavy hit parry shift call dawn reprise shelter duet free feather quake slam hurt nightfall seal rush shot wingbeat".split():
        x = hit(kind)
        long = kind in ["call", "duet", "seal", "shift", "dawn", "nightfall"]
        tail = 2.8 if long else 0.82
        # Bake room reflections into mono samples so even overlapping hits are cheap.
        mix = np.zeros((len(x) + round(S * tail * 0.62), 2))
        add(mix, 0, x)
        y = verb(mix, tail, 0.62 if long else 0.28).mean(axis=1)
        y *= env(timeline(len(y) / S), 0.001, 0.09)
        sf.write(
            folder / (kind + ".wav"), y * 0.94 / np.max(abs(y)), S, subtype="PCM_16"
        )


def loop(name, mix, tail, wet):
    # Wrap releases and the entire reverb tail onto the opening bar.
    y = verb(mix, tail, wet)
    n = bars * 4 * S
    y[: len(y) - n] += y[n:]
    y = y[:n]
    print(name, round(np.max(abs(y)), 3), round(np.std(y), 3), flush=True)
    assert np.max(abs(y)) < 0.98
    folder = root / "music"
    folder.mkdir(exist_ok=True, parents=True)
    sf.write(folder / (name + ".ogg"), y, S, subtype="VORBIS")


chords = [
    [38, 45, 53, 57, 64],
    [34, 41, 50, 53, 57],
    [36, 43, 52, 55, 62],
    [38, 45, 53, 57, 64],
    [38, 45, 50, 53, 60],
    [31, 38, 46, 50, 57],
    [34, 41, 50, 53, 57],
    [33, 40, 48, 52, 55],
    [38, 45, 50, 53, 64],
    [41, 48, 53, 57, 60],
    [36, 43, 52, 55, 62],
    [31, 38, 46, 50, 57],
    [34, 41, 50, 53, 60],
    [36, 43, 48, 52, 55],
    [33, 40, 48, 52, 55],
    [33, 40, 50, 52, 57],
]
phrase = [
    (1.16, 62, 1.13),
    (2.37, 65, 0.69),
    (3.06, 69, 2.53),
    (5.87, 67, 1.75),
    (7.85, 62, 2.97),
    (11.06, 64, 0.94),
    (12, 65, 1.24),
    (13.24, 64, 1.49),
    (15, 62, 0.99),
    (17.12, 50, 1.15),
    (18.3, 53, 0.81),
    (19.12, 57, 2.32),
    (21.6, 55, 1.32),
    (23.04, 50, 2.42),
    (25.51, 65, 1.41),
    (27.03, 64, 1.08),
    (28.16, 60, 1.8),
    (30.22, 57, 1.89),
    (32.25, 62, 3.26),
    (40.45, 67, 1.65),
    (42.43, 64, 1.3),
    (44.02, 62, 2.54),
    (46.7, 57, 1.25),
    (51.2, 60, 1.5),
    (52.94, 62, 1.1),
    (54.21, 64, 1.8),
    (56.37, 60, 2.44),
    (59.07, 57, 2.95),
]


def world(dark):
    s = track()
    mel = track()
    for j, ch in enumerate(chords):
        for i, n in enumerate(ch):
            for side in [-1, 1]:
                gain = [0.022, 0.011, 0.012, 0.0085, 0.007][i]
                a = j * 4 + 0.08 + rng.uniform(-0.07, 0.19)
                add(
                    s,
                    a,
                    strings(n + side * rng.uniform(0.024, 0.089), 5.7, dark and i > 1)
                    * gain,
                    side * (0.2 + 0.15 * i),
                )
        if dark:
            for delay, gain in [(0, 0.108), (0.79, 0.05), (2.05, 0.089)]:
                add(s, 4 * j + delay, low(1.45, 109, hz(ch[0]) * 0.74, 4) * gain, -0.15)
            add(s, 4 * j, strings(ch[1] - 12, 6.1, True) * 0.018, 0.1)
    for at, n, d in phrase:
        key = n - 12 if dark and n >= 60 else n
        add(
            mel,
            at,
            flute(key, d) * (0.066 if dark else 0.072),
            -0.16 if at < 16 else 0.17,
        )
        if at < 14 or at > 23:
            add(mel, at + 0.53, flute(n if dark else n - 12, d + 0.34) * 0.016, 0.54)
    loop("dusk" if dark else "dawn", s + verb(mel, 4.1, 0.66), 5.3, 0.5)


def atmosphere():
    air = track()
    t = timeline(bars * 4 + 3)
    for c in [-1, 1]:
        swell = (
            0.59
            + 0.18 * np.sin(t * 1.28 + c * 0.167)
            + 0.09 * np.sin(t * 3 + c * 0.45)
            + 0.1 * np.sin(t * 0.4)
        )
        add(
            air,
            0,
            env(t, 3.0, 3.0)
            * swell
            * (
                0.013 * noise(t, 55, 235)
                + 0.007 * noise(t, 360, 1400)
                + 0.002 * noise(t, 2300, 5400)
            ),
            c,
        )
    for i in range(34):
        d = rng.uniform(1.5, 4.7)
        t = timeline(d)
        add(
            air,
            rng.uniform(0, bars * 4),
            env(t, d * 0.46, d * 0.54)
            * noise(t, 350, 3280)
            * rng.uniform(0.001, 0.0045),
            rng.uniform(-1, 1),
        )
    loop("wind", air, 2.3, 0.39)
    drops = track()
    for i in range(58):
        t = timeline(0.31)
        f = rng.uniform(460, 1150)
        v = (
            np.sin(tau * f * (t + 0.25 * (t - 0.018 * (1 - np.exp(-t / 0.018)))))
            * np.exp(-t * 31)
            * env(t, 0.007, 0.14)
        )
        add(
            drops,
            rng.uniform(0, bars * 4),
            v * rng.uniform(0.014, 0.055),
            rng.uniform(-1, 1),
        )
    loop("water", drops, 4.8, 1.1)


def accents():
    choir = track()
    percussion = track()
    for j, ch in enumerate(chords):
        for i, n in enumerate(ch[2:]):
            # Three vowel-like voices enter in succession, from opposite aisles.
            add(
                choir,
                4 * j + 0.44 * i,
                strings(n + 12, 5.3, True) * 0.021,
                (i - 1) * 0.63,
            )
        for k, at in enumerate([0, 0.75, 1.5, 2, 2.5, 3.25, 3.75]):
            if k == 6 and j % 2 == 0:
                continue
            down = k in [0, 3]
            drum = low(
                0.94, 188 if down else 240, 61 if down else 112, 6 if down else 12
            )
            drum += (
                0.26
                * noise(timeline(0.94), 280, 2100)
                * env(timeline(0.94), 0.003, 0.4)
                * np.exp(-timeline(0.94) * 21)
            )
            add(
                percussion,
                j * 4 + at,
                drum * (0.14 if down else 0.075),
                -0.26 if down else 0.32,
            )
    loop("choir", choir, 5.2, 0.92)
    loop("regents", percussion, 2.8, 0.63)


if __name__ == "__main__":
    effects()
    world(False)
    world(True)
    atmosphere()
    accents()
