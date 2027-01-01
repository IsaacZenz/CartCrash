"""Generates the placeholder sounds. Run from the project folder: python3 tools/make_sounds.py"""
import wave
import numpy as np

RATE = 44100
rng = np.random.default_rng(3)


def save(name, sound, peak=0.85):
    sound = sound / np.max(np.abs(sound)) * peak
    with wave.open(f"sounds/{name}.wav", "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes((sound * 32767).astype("<i2").tobytes())


def times(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def lowpass(sound, hz):
    spectrum = np.fft.rfft(sound)
    freqs = np.fft.rfftfreq(len(sound), 1 / RATE)
    return np.fft.irfft(spectrum / (1 + (freqs / hz) ** 2), len(sound))


for i, pitch in enumerate([210, 280, 360]):
    t = times(0.35)
    sound = rng.normal(size=len(t)) * np.exp(-t * 45)
    for start in rng.uniform(0, 0.12, 5):
        late = np.clip(t - start, 0, None)
        sound += (t > start) * np.exp(-late * 70) * (np.sin(late * 6.283 * pitch * rng.uniform(1, 3)) + rng.normal(size=len(t)) * 0.6)
    save(f"crack{i + 1}", lowpass(sound, 5000))

t = times(1.1)
boom = np.sin(6.283 * (45 * t + 5.5 * (1 - np.exp(-t * 16)))) * np.exp(-t * 6)
save("boom", boom * 1.6 + lowpass(rng.normal(size=len(t)), 1300) * np.exp(-t * 7) * 2.2, 0.95)

# Noise repeats cleanly because the filter works on the whole loop at once.
t = times(1.5)
save("rumble", lowpass(rng.normal(size=len(t)), 160) * (1 + 0.35 * np.sin(t * 6.283 * 14)), 0.6)

t = times(0.7)
save("yelp", np.sign(np.sin(6.283 * np.cumsum(520 + 480 * np.sin(t * 4.2) + 40 * np.sin(t * 60)) / RATE)) * 0.3 * np.exp(-t * 2.5)
     + np.sin(6.283 * np.cumsum(520 + 480 * np.sin(t * 4.2) + 40 * np.sin(t * 60)) / RATE) * np.exp(-t * 2.5), 0.5)

t = times(0.22)
save("pop", np.sin(6.283 * np.cumsum(260 + 900 * np.exp(-((t - 0.05) / 0.03) ** 2)) / RATE) * np.exp(-t * 22), 0.8)


def tune(name, notes, length):
    t = times(length * len(notes) + 0.4)
    sound = np.zeros(len(t))
    for i, hz in enumerate(notes):
        late = np.clip(t - i * length, 0, None)
        sound += (t >= i * length) * np.sin(late * 6.283 * hz) * np.exp(-late * 6)
    save(name, sound, 0.5)


tune("win", [523, 659, 784, 1047], 0.12)
tune("lose", [392, 330, 262, 196], 0.18)

t = times(0.3)
save("swish", lowpass(rng.normal(size=len(t)), 1800) * np.sin(np.pi * t / 0.3) ** 2, 0.5)

t = times(0.35)
save("bonk", np.sin(6.283 * np.cumsum(190 + 260 * np.exp(-t * 40)) / RATE) * np.exp(-t * 13)
     + lowpass(rng.normal(size=len(t)), 2500) * np.exp(-t * 60) * 1.5, 0.9)

t = times(0.12)
save("grab", np.sin(6.283 * np.cumsum(420 + 2600 * t) / RATE) * np.exp(-t * 28), 0.6)

t = times(0.8)
clang = sum(np.sin(6.283 * hz * t) * np.exp(-t * fade) for hz, fade in [(180, 6), (437, 9), (713, 12), (1129, 18)])
save("bank", clang + lowpass(rng.normal(size=len(t)), 3000) * np.exp(-t * 35) * 2, 0.7)

t = times(1.6)
save("whoosh", (lowpass(rng.normal(size=len(t)), 700) * 2 + lowpass(rng.normal(size=len(t)), 4000) * 0.6)
     * np.minimum(t * 25, 1) * np.exp(-t * 2.2) * (1 + 0.3 * np.sin(t * 6.283 * 23)), 0.8)

t = times(0.55)
cluck = np.zeros(len(t))
for start, hz, length in [(0.0, 620, 0.05), (0.13, 640, 0.05), (0.27, 900, 0.16)]:
    late = np.clip(t - start, 0, None)
    pitch = hz * (1 + 0.5 * np.exp(-((late - length * 0.4) / (length * 0.4)) ** 2))
    cluck += (t > start) * np.sin(np.pi * np.clip(late / length, 0, 1)) * np.tanh(3 * np.sin(6.283 * np.cumsum(pitch) / RATE))
save("cluck", lowpass(cluck, 3500), 0.6)

t = times(0.7)
shatter = lowpass(rng.normal(size=len(t)), 9000) * np.exp(-t * 40) * 1.5
for start in rng.uniform(0, 0.3, 14):
    late = np.clip(t - start, 0, None)
    shatter += (t > start) * np.exp(-late * 38) * np.sin(late * 6.283 * rng.uniform(2300, 6200)) * 0.6
save("shatter", shatter, 0.7)

# A saw biting: a rough buzz with teeth in it.
t = times(0.22)
buzz = sum(np.sin(6.283 * hz * t + 2 * np.sin(6.283 * 70 * t)) / n for n, hz in enumerate([940, 1870, 2830, 4100], 1))
save("saw", (buzz + lowpass(rng.normal(size=len(t)), 6000) * 0.8) * np.minimum(t * 80, 1) * np.exp(-t * 11), 0.6)

# An air horn: two buzzing notes that don't quite agree.
t = times(1.0)
horn = sum(np.tanh(3 * np.sin(6.283 * hz * t * (1 + 0.004 * np.sin(t * 40)))) for hz in [415, 523, 527])
save("honk", lowpass(horn, 3200) * np.minimum(t * 60, 1) * np.clip((0.95 - t) * 9, 0, 1), 0.8)

# A crossbow string, and the click of it being ready.
t = times(0.4)
save("twang", np.sin(6.283 * np.cumsum(150 + 60 * np.exp(-t * 20) + 9 * np.sin(t * 190)) / RATE) * np.exp(-t * 14)
     + lowpass(rng.normal(size=len(t)), 5000) * np.exp(-t * 90) * 1.6, 0.8)
t = times(0.12)
save("click", lowpass(rng.normal(size=len(t)), 6000) * np.exp(-t * 130) + np.sin(6.283 * 1900 * t) * np.exp(-t * 90), 0.6)

t = times(1.3)
voice = 6.283 * np.cumsum(128 + 34 * np.sin(np.minimum(t * 3.2, 2.6)) + 3 * np.sin(t * 40)) / RATE
save("moo", lowpass(sum(np.sin(voice * k) / k ** 0.8 for k in range(1, 9)), 620) * np.minimum(t * 9, 1) * np.clip((1.3 - t) * 4, 0, 1), 0.6)

t = times(0.9)
voice = 6.283 * np.cumsum(82 + 26 * np.sin(t * 3.5)) / RATE
save("growl", lowpass(np.sign(np.sin(voice)) * (1 + 0.8 * np.sin(t * 6.283 * 27)) + rng.normal(size=len(t)) * 0.8, 900)
     * np.minimum(t * 12, 1) * np.clip((0.9 - t) * 4, 0, 1), 0.7)

t = times(0.4)
save("thud", np.sin(6.283 * np.cumsum(70 + 90 * np.exp(-t * 30)) / RATE) * np.exp(-t * 14)
     + lowpass(rng.normal(size=len(t)), 700) * np.exp(-t * 25) * 2, 0.9)

t = times(0.45)
save("beep", np.sin(6.283 * np.cumsum(np.where(t < 0.12, 880, np.where(t < 0.22, 1320, 700 - 900 * (t - 0.22)))) / RATE)
     * np.exp(-t * 4), 0.4)

# The fortune teller: a robot mumbling to itself over a wobbly hum.
t = times(2.5)
mumble = np.zeros(len(t))
for i, start in enumerate(np.arange(0.1, 2.3, 0.155)):
    late = np.clip(t - start, 0, None)
    hz = [180, 240, 205, 300, 160, 270, 220][i % 7]
    mumble += (t > start) * (late < 0.12) * np.sin(np.pi * np.clip(late / 0.12, 0, 1)) * np.sign(np.sin(late * 6.283 * hz)) * 0.5
hum = np.sin(6.283 * np.cumsum(330 + 60 * np.sin(t * 7) + t * 110) / RATE) * 0.45
save("fortune", lowpass(mumble, 1500) + hum * np.minimum(t * 4, 1) * np.minimum((2.5 - t) * 6, 1), 0.45)

# A toaster: the spring, and then its bell.
t = times(1.2)
late = np.clip(t - 0.09, 0, None)
save("toast", lowpass(rng.normal(size=len(t)), 2500) * np.exp(-t * 55) * 1.6
     + (t > 0.09) * sum(np.sin(6.283 * hz * late) * np.exp(-late * fade) for hz, fade in [(1568, 5), (3140, 8), (4710, 14)]) * 0.5, 0.6)

# The shops: a cash register, coins on the counter, and shopkeepers who are pleased or think about it.
t = times(0.9)
late = np.clip(t - 0.13, 0, None)
save("register", lowpass(rng.normal(size=len(t)), 4000) * (np.exp(-t * 70) + (t > 0.09) * np.exp(-np.clip(t - 0.09, 0, None) * 60)) * 1.3
     + (t > 0.13) * sum(np.sin(6.283 * hz * late) * np.exp(-late * fade) for hz, fade in [(2093, 5), (2640, 6), (5280, 11)]) * 0.6, 0.55)
t = times(0.7)
clinks = np.zeros(len(t))
for start, hz in [(0, 3300), (0.09, 4100), (0.16, 3650), (0.3, 4400), (0.37, 3900)]:
    late = np.clip(t - start, 0, None)
    clinks += (t >= start) * (np.sin(6.283 * hz * late) + 0.6 * np.sin(6.283 * hz * 1.53 * late)) * np.exp(-late * 26)
save("coins", clinks, 0.45)


def say(name, seconds, pitch, loud, mouth, peak):
    """A voice: a buzz, through a mouth that is open for the sounds at these heights."""
    t = times(seconds)
    turn = np.cumsum(pitch(t)) / RATE
    buzz = sum(np.sin(6.283 * k * turn) / k * sum(np.exp(-((k * pitch(t) - f(t)) / w) ** 2) * g for f, w, g in mouth)
               for k in range(1, 26))
    save(name, (buzz + lowpass(rng.normal(size=len(t)), 2500) * 0.01) * loud(t), peak)


def bump(t, start, end):
    return np.clip((t - start) * 22, 0, 1) * np.clip((end - t) * 12, 0, 1)


# "Hey-hey!", with the mouth closing from e to i, and "hmmm" with the mouth shut.
say("hey", 0.75, lambda t: 165 + 75 * np.sin(np.pi * np.clip((t % 0.3) / 0.3, 0, 1)) + 50 * (t > 0.3),
    lambda t: bump(t, 0.02, 0.26) + bump(t, 0.3, 0.72) * 1.2,
    [(lambda t: 560 - 230 * np.clip((t % 0.3) / 0.25, 0, 1), 170, 1.0),
     (lambda t: 1750 + 450 * np.clip((t % 0.3) / 0.25, 0, 1), 260, 1.3), (lambda t: 2700 + 0 * t, 350, 0.6)], 0.6)
say("hmm", 0.8, lambda t: 135 - 25 * np.sin(np.minimum(t / 0.45, 1) * np.pi) + 45 * np.clip((t - 0.4) / 0.35, 0, 1),
    lambda t: bump(t, 0.02, 0.78), [(lambda t: 260 + 0 * t, 150, 1.0), (lambda t: 1100 + 0 * t, 200, 0.12)], 0.6)
# "Woo-hoo!" jumps up and slides down. "Ha-ha-ha!" is open and short.
say("woohoo", 0.95, lambda t: 190 + 60 * np.clip(t / 0.25, 0, 1) + (t > 0.33) * (130 - 190 * np.clip((t - 0.45) / 0.45, 0, 1)),
    lambda t: bump(t, 0.02, 0.3) + bump(t, 0.35, 0.92) * 1.2,
    [(lambda t: 370 + 0 * t, 170, 1.0), (lambda t: 850 + 150 * np.sin(t * 9), 220, 0.5)], 0.6)
say("haha", 0.85, lambda t: 215 - 45 * t / 0.85 + 30 * np.exp(-(t % 0.2) * 20),
    lambda t: sum(bump(t, 0.03 + i * 0.2, 0.17 + i * 0.2) * (1 - i * 0.12) for i in range(4)),
    [(lambda t: 760 + 0 * t, 200, 1.0), (lambda t: 1250 + 0 * t, 220, 0.8), (lambda t: 2600 + 0 * t, 350, 0.3)], 0.6)
# "Hrmph" drops and rattles. "Mm-mm-mm" shakes its head.
say("hrmph", 0.6, lambda t: 150 - 70 * np.clip(t / 0.5, 0, 1),
    lambda t: bump(t, 0.02, 0.5) * (1 + 0.6 * np.sin(6.283 * 27 * t)),
    [(lambda t: 420 - 200 * np.clip(t / 0.4, 0, 1), 170, 1.0), (lambda t: 1000 + 0 * t, 250, 0.35)], 0.6)
say("tuttut", 0.95, lambda t: 165 - 22 * np.floor(t / 0.28) + 12 * np.sin((t % 0.28) * 22),
    lambda t: sum(bump(t, 0.03 + i * 0.28, 0.24 + i * 0.28) for i in range(3)),
    [(lambda t: 280 + 0 * t, 150, 1.0), (lambda t: 1050 + 0 * t, 200, 0.15)], 0.6)

# A cartoon laser: a buzzy tone that slides down.
t = times(0.4)
slide = 6.283 * np.cumsum(260 + 1500 * np.exp(-t * 9)) / RATE
save("zap", (np.sin(slide) + 0.35 * np.sign(np.sin(slide))) * np.exp(-t * 8), 0.6)

# A parked car: sheet metal, glass, and a hubcap that rolls away.
t = times(1.5)
metal = sum(np.sin(6.283 * hz * t + hz) * np.exp(-t * (5 + hz / 260)) for hz in [143, 231, 389, 617, 942, 1510])
glass = sum(np.roll(rng.normal(size=len(t)) * np.exp(-t * 55), int(RATE * wait)) * loud
            for wait, loud in [(0.05, 0.8), (0.14, 0.5), (0.22, 0.6), (0.37, 0.3)])
hubcap = np.sin(6.283 * 1180 * t) * np.abs(np.sin(6.283 * (4 + 5 * t) * t)) ** 6 * np.clip(t - 0.3, 0, 1) * np.exp(-t * 2)
save("smash", lowpass(rng.normal(size=len(t)), 900) * np.exp(-t * 11) * 9 + metal * 0.7 + glass * 0.6 + hubcap * 0.9, 0.9)

# An old cannon: a crack, a deep thump, and smoke rolling away over the hills.
t = times(1.8)
save("cannon", lowpass(rng.normal(size=len(t)), 6000) * np.exp(-t * 45) * 1.5
     + np.sin(6.283 * (38 * t + 6.5 * (1 - np.exp(-t * 14)))) * np.exp(-t * 4.5) * 1.8
     + lowpass(rng.normal(size=len(t)), 420) * np.exp(-t * 3) * 3.5, 0.95)

# The award ceremony: trumpets that go up, and a crowd that cheers.
t = times(3.2)
brass = np.zeros(len(t))
for start, length, chord in [(0, .16, [392, 523]), (.2, .16, [392, 523]), (.4, .16, [392, 523]), (.6, .5, [523, 659, 784]),
                             (1.15, .25, [440, 587, 698]), (1.45, 1.5, [523, 659, 784, 1047])]:
    late = np.clip(t - start, 0, None)
    loud = (t >= start) * np.minimum(late * 40, 1) * np.exp(-np.clip(late - length, 0, None) * 12)
    for hz in chord:
        turn = 6.283 * hz * late + 0.02 * hz / 100 * np.sin(late * 33)
        brass += loud * sum(np.sin(turn * k) / k ** 1.1 * np.exp(-k * 0.16 / np.minimum(late * 9 + 0.15, 1)) for k in range(1, 10))
save("fanfare", brass, 0.5)
t = times(4.5)
crowd = lowpass(rng.normal(size=len(t)), 1400) * 1.6
for i in range(46):
    start, hz = rng.uniform(0, 3.3), rng.uniform(190, 480)
    late = np.clip(t - start, 0, None)
    loud = (t >= start) * np.clip(late * 9, 0, 1) * np.exp(-np.clip(late - 0.4, 0, None) * 5)
    turn = 6.283 * np.cumsum(hz * (1 + 0.28 * np.sin(np.clip(late * 4, 0, 3)))) / RATE
    crowd += loud * sum(np.sin(turn * k) / k * np.exp(-((k * hz - 800) / 700) ** 2) for k in range(1, 9)) * 0.55
save("crowd", crowd * np.clip(t * 4, 0, 1) * np.clip((4.5 - t) * 0.8, 0, 1), 0.45)
