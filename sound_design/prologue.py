"""Render synchronized 32-second stems for the opening. No external samples."""

from render import (
    S,
    tau,
    sf,
    np,
    timeline,
    env,
    add,
    verb,
    strings,

    low,
    noise,
    root,
)

duration = 32
time = timeline(duration)
score = np.zeros((len(time), 2))
world = np.zeros_like(score)
out = root / "music"
out.mkdir(parents=True, exist_ok=True)


# The two children share three pitches, with different breath and intonation.
def call(at, side, strength, notes=3):
    for delay, pitch, length in [
        (0, 587.33, 0.39),
        (0.46, 698.46, 0.32),
        (0.83, 880.0, 0.93),
    ][:notes]:
        t = timeline(length)
        f = pitch * (1.0 + 0.006 * side)
        phase = (
            tau
            * f
            * (
                t
                + 0.0019 * np.exp(-t * 29)
                + 0.00009 * np.sin(t * 30) * np.minimum(1, 4 * t)
            )
        )
        breath = noise(t, 820, 2870)
        note = (
            np.sin(phase)
            + 0.052 * np.sin(2 * phase)
            + (0.04 + 0.065 * np.exp(-32 * t)) * breath
        )
        add(world, at + delay, note * env(t, 0.071, 0.14) * strength, side)


call(1.18, -0.38, 0.122)
call(3.84, 0.43, 0.119)
call(14.4, 0.66, 0.064, 2)
call(22.83, -0.46, 0.14)
for at, notes, gain in [
    (0, [38, 45, 53, 64], 0.025),
    (3.3, [34, 41, 50, 57], 0.023),
    (6.3, [31, 38, 50, 58], 0.028),
    (9.6, [33, 40, 48, 55], 0.021),
    (12.4, [38, 45, 52], 0.018),
    (19.5, [38, 45, 53], 0.013),
    (23.7, [34, 41, 50, 57], 0.018),
    (26.7, [36, 43, 52, 55, 62], 0.023),
    (29.0, [38, 45, 53, 57, 64], 0.022),
]:
    for n, pitch in enumerate(notes):
        add(
            score,
            at + n * 0.09,
            strings(pitch, 4.85, 6 < at < 24) * gain,
            0.63 * (-1) ** n,
        )
for side in [-1, 1]:
    rain = np.minimum(1, np.maximum(0, (time - 5.8) * 0.57)) * np.minimum(
        1, np.maximum(0, (18.6 - time) * 0.34)
    )
    wind = 0.004 + rain * (0.017 + 0.004 * np.sin(2.8 * time))
    add(
        world,
        0,
        wind * noise(time, 71, 430) + rain * 0.009 * noise(time, 980, 6100),
        side,
    )
for at, pitch, pan in [
    (8.15, 196, -0.38),
    (10.25, 293.66, 0.45),
    (12.4, 146.83, 0.29),
    (27.55, 196, -0.14),
]:
    add(world, at, low(4.8, pitch*1.2, pitch*.5, 1.5) * 0.092, pan)
add(world, 6.12, low(3.7, 109, 45, 1.08) * 0.16)
add(world, 17.52, low(1.9, 173, 69, 3) * 0.064)
for name, signal, decay, wet in [
    ("prologue", score, 4.25, 0.66),
    ("whistles", world, 2.7, 0.54),
]:
    y = verb(signal, decay, wet) * env(time, 0.45, 1.9)[:, None]
    print(name, np.max(abs(y)), np.std(y))
    assert np.max(abs(y)) < 0.95
    sf.write(out / (name + ".ogg"), y, S, subtype="VORBIS")

# Reuse the address in play. Three pulses in the HUD follow the same onsets.
(root / "sfx").mkdir(exist_ok=True)
for name, side in [("whistle", -.26), ("reply", .28), ("homeward", .35)]:
    world = np.zeros((round((5.6 if name == "homeward" else 2.4) * S), 2))
    call(.02, side, .2)
    if name == "homeward":
        call(2.28, -side, .14)
    y = verb(world, 1.9, .44).mean(axis=1)
    y *= env(timeline(len(y) / S), .006, .46)
    sf.write(root / "sfx" / (name + ".wav"), y * .91 / np.max(abs(y)), S, subtype="PCM_16")
