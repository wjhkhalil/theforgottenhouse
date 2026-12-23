"""Makes every sound of House Four from nothing: no recordings, no licences, only Python.
Run from the project folder: python3 -B tools/make_house_four_sounds.py [name ...]
Without names it makes them all, several at a time. The files go to assets/audio/house_four/.
The same seed is used each time, so the sounds come out the same again."""
import array
import math
import multiprocessing
import os
import random
import sys
import wave

OUT = "assets/audio/house_four/"
RATE = 22050
LOOP = 24  # seconds of a room's background; it then starts again without a gap
TAU = math.tau


# ---- Building blocks. A sound is a plain list of numbers. ----

def silence(seconds):
    return [0.0] * int(seconds * RATE)


def noise(count, rng, low=0.0, high=0.0):
    """Hiss between two pitches: `low` takes away the rumble, `high` takes away the brightness."""
    a = 1 - math.exp(-TAU * high / RATE) if high else 1.0
    b = 1 - math.exp(-TAU * low / RATE) if low else 0.0
    x = y = z = 0.0
    out = []
    draw = rng.random
    for _ in range(count):
        x += a * (draw() * 2 - 1 - x)
        y += a * (x - y)
        z += b * (y - z)
        out.append(y - z)
    return out


def level(sound, rms):
    size = math.sqrt(sum(v * v for v in sound) / len(sound)) or 1.0
    k = rms / size
    return [v * k for v in sound]


def bed(rng, low, high, rms):
    """Hiss for a whole loop, with its end melted into its beginning."""
    n, f = LOOP * RATE, int(1.5 * RATE)
    raw = noise(n + f, rng, low, high)
    for i in range(f):
        k = i / f * math.pi / 2
        raw[i] = raw[i] * math.sin(k) + raw[n + i] * math.cos(k)
    return level(raw[:n], rms)


def swell(sound, rng, depth, cycles=(1, 2, 3, 5)):
    """Slow rising and falling that also fits the loop."""
    n = len(sound)
    waves = [(c, rng.random() * TAU) for c in cycles]
    return [v * (1 + depth * sum(math.sin(TAU * c * i / n + p) for c, p in waves) / len(waves) * 1.6) for i, v in enumerate(sound)]


def add(target, sound, at, gain=1.0, wrap=False):
    start, n = int(at * RATE), len(target)
    for i, v in enumerate(sound):
        j = start + i
        if j >= n:
            if not wrap:
                break
            j %= n
        target[j] += v * gain


def tone(freq, seconds, decay, end=None, attack=0.003):
    """One pitch dying away. `end`: the pitch it slides to."""
    out, phase = [], 0.0
    n = int(seconds * RATE)
    for i in range(n):
        t = i / RATE
        phase += TAU * (freq + ((end or freq) - freq) * i / n) / RATE
        out.append(math.sin(phase) * math.exp(-t / decay) * min(t / attack, 1.0) * min((n - i) / 200, 1.0))
    return out


def burst(rng, seconds, decay, low, high, attack=0.001):
    n = int(seconds * RATE)
    return [v * math.exp(-i / RATE / decay) * min(i / RATE / attack, 1.0) * min((n - i) / 100, 1.0) for i, v in enumerate(level(noise(n, rng, low, high), 0.3))]


def struck(freq, seconds, partials):
    """Something that rings: (times the pitch, loudness, seconds to die away)."""
    out = silence(seconds)
    for times, loud, decay in partials:
        if freq * times < RATE * 0.45:
            add(out, tone(freq * times, seconds, decay), 0, loud)
    return out


def resonate(sound, freq, width):
    r = math.exp(-math.pi * width / RATE)
    a, b = 2 * r * math.cos(TAU * freq / RATE), -r * r
    y1 = y2 = 0.0
    out = []
    for v in sound:
        y = v * (1 - r) + a * y1 + b * y2
        out.append(y)
        y2, y1 = y1, y
    return out


def echo(sound, seconds=1.6, wrap=False):
    """The ring of a big stone or wooden room."""
    n, warm = len(sound), min(len(sound), 3 * RATE) if wrap else 0
    source = (sound[-warm:] if warm else []) + sound
    total = [0.0] * len(source)
    for delay in (0.0297, 0.0371, 0.0411, 0.0437):
        d = int(delay * RATE)
        back = 10 ** (-3 * delay / seconds)
        ring, soft = [0.0] * d, 0.0
        for i, v in enumerate(source):
            old = ring[i % d]
            soft += 0.45 * (old - soft)
            ring[i % d] = v + soft * back
            total[i] += old * 0.25
    for delay in (0.005, 0.0017):
        d = int(delay * RATE)
        ring = [0.0] * d
        for i, v in enumerate(total):
            old = ring[i % d]
            ring[i % d] = v + old * 0.7
            total[i] = old - 0.7 * ring[i % d]
    return total[warm:warm + n]


# ---- Things that make a noise. ----

def creak(rng, seconds, start=28, end=60, pitch=1.0):
    """Wood or a dry hinge: many small slips, one after another."""
    slips, t = silence(seconds), 0.0
    while t < seconds - 0.03:
        k = t / seconds
        add(slips, burst(rng, 0.004, 0.001, 200, 6000), t, math.sin(math.pi * k) ** 0.7 * rng.uniform(0.5, 1))
        t += 1 / ((start + (end - start) * k) * rng.uniform(0.85, 1.15))
    out = [0.0] * len(slips)
    for f, w, g in ((430, 60, 1), (910, 90, 0.8), (1480, 130, 0.5), (2300, 200, 0.25)):
        add(out, resonate(slips, f * pitch, w), 0, g)
    return level(out, 0.1)


def thump(rng, freq=90, decay=0.05):
    out = tone(freq * 1.6, 0.3, decay, end=freq * 0.7)
    add(out, burst(rng, 0.05, 0.012, 100, 1800), 0, 0.7)
    return out


def tick(rng, freq):
    out = struck(freq, 0.09, ((1, 0.6, 0.012), (1.73, 0.4, 0.008), (0.37, 0.5, 0.015)))
    add(out, burst(rng, 0.01, 0.002, 1500, 9000), 0, 0.6)
    return out


def drip(rng):
    f = rng.uniform(700, 1300)
    out = tone(f, 0.12, 0.028, end=f * 1.7)
    add(out, tone(f * 1.9, 0.05, 0.01, end=f * 2.4), 0.012, 0.4)
    return out


def bell(freq, seconds=2.5):
    return struck(freq, seconds, ((0.5, 0.25, 0.9), (1, 0.6, 0.7), (1.19, 0.3, 0.5), (2.0, 0.45, 0.4), (2.74, 0.25, 0.25), (3.76, 0.15, 0.12)))


def music_box(freq, seconds=2.4):
    return struck(freq, seconds, ((1, 0.7, 0.7), (2.0, 0.12, 0.35), (3.01, 0.1, 0.2), (6.2, 0.12, 0.04)))


def step(rng, stone=True):
    out = thump(rng, 75 if stone else 60, 0.035)
    add(out, burst(rng, 0.09, 0.022, 300, 4500 if stone else 1800), 0.012, 0.6)
    return out


def note(name):
    """'A3' to its pitch."""
    names = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    half = names[name[0]] + name.count("#") - name.count("b") + (int(name[-1]) - 4) * 12
    return 440 * 2 ** (half / 12)


# ---- Layers for the rooms. All of them fit the loop. ----

def pad(chords, loud):
    """Very quiet long chords underneath, like a far-away organ."""
    n = LOOP * RATE
    out, part = [0.0] * n, n // len(chords)
    for c, chord in enumerate(chords):
        length = int(part * 1.7)
        for k, name in enumerate(chord.split()):
            f = note(name)
            w1, w2, w3 = TAU * f / RATE, TAU * f * 1.0035 / RATE, TAU * f * 2 / RATE
            for i in range(length):
                shape = math.sin(math.pi * i / length) ** 2
                out[(c * part + i) % n] += shape * (math.sin(w1 * i) + math.sin(w2 * i + k) + 0.18 * math.sin(w3 * i))
    return level(out, loud)


def rain(rng, low, high, loud, drops, bright):
    out = swell(bed(rng, low, high, loud), rng, 0.25)
    for _ in range(int(drops * LOOP)):
        f = rng.uniform(0.6, 1.4) * bright
        add(out, tone(f, 0.02, 0.004, attack=0.0005), rng.random() * LOOP, loud * rng.uniform(0.3, 1.6), True)
    return out


def fire(rng, loud):
    out = swell(bed(rng, 40, 260, loud), rng, 0.5, (3, 5, 8, 13))
    t = 0.0
    while t < LOOP:
        t += rng.expovariate(5.5)
        size = rng.random() ** 3
        add(out, burst(rng, 0.03, 0.002 + 0.006 * size, 700, rng.uniform(2500, 8000)), t % LOOP, loud * (1.0 + 9 * size), True)
    return out


def wind(rng, loud, low=220, high=520):
    """Hiss through a pipe whose length changes slowly."""
    source = bed(rng, 60, 3000, 0.3)
    n = len(source)
    waves = [(c, rng.random() * TAU) for c in (1, 2, 5)]
    a = b = 0.0
    out = [0.0] * n
    for turn in range(2):  # the first time round only warms it up
        for i in (range(n - RATE, n) if turn == 0 else range(n)):
            s = sum(math.sin(TAU * c * i / n + p) for c, p in waves) / 3
            g = 2 * math.sin(math.pi * (low + (high - low) * (0.5 + 0.5 * s)) / RATE)
            a += g * b
            b += g * (source[i] - a - 0.16 * b)
            out[i] = b * (0.55 + 0.45 * s)
    return level(out, loud)


def clock(rng, loud, every, freq):
    out = silence(LOOP)
    for i in range(round(LOOP / every)):
        add(out, tick(rng, freq * (1.0 if i % 2 else 0.86)), i * every, loud, True)
    return out


def scatter(rng, make, times, loud, near=0.6):
    out = silence(LOOP)
    for i in range(times):
        add(out, make(), (i + rng.uniform(0.15, 0.85)) * LOOP / times, loud * rng.uniform(near, 1), True)
    return out


def mix(*layers):
    return [sum(values) for values in zip(*layers)]


def wet(sound, amount, seconds=1.6):
    return [d + w * amount for d, w in zip(sound, echo(sound, seconds, True))]


# ---- The eight rooms: (wide layers, middle layers). ----

def room_crane_halt(r):
    def thunder():
        n = 5 * RATE
        roll = noise(n, r, 25, 110)
        return level([v * min(i / RATE / 0.8, 1) * math.exp(-i / RATE / 1.4) for i, v in enumerate(roll)], 0.1)
    return mix(rain(r, 500, 6500, 0.05, 45, 2600), wind(r, 0.022, 160, 380)), \
        mix(scatter(r, thunder, 2, 0.6), wet(scatter(r, lambda: drip(r), 9, 0.05), 0.4), pad(("D3 A3 F3", "Bb2 F3 D3", "G2 D3 Bb3", "A2 E3 A3"), 0.016))


def room_servants_hall(r):
    return mix(fire(r, 0.028), rain(r, 300, 1800, 0.014, 12, 1400)), \
        mix(clock(r, 0.05, 1.0, 1500), wet(scatter(r, lambda: bell(1180, 2), 1, 0.02), 0.8), pad(("G2 D3 Bb3", "Eb3 G3 Bb2", "C3 G3 Eb3", "D3 A3 F#3"), 0.014))


def room_nursery(r):
    tune = "E5 - G5 | B5 - A5 | G5 - F#5 | E5 - - | C5 - E5 | A5 - G5 | F#5 - D#5 | E5 - -".replace("|", " ").split()
    low = "E4 C4 G4 B3 A3 A3 B3 E4".split()
    box = silence(LOOP)
    for i, name in enumerate(tune):
        if name != "-":
            # An old spring: never quite in time.
            add(box, music_box(note(name)), i + r.uniform(0, 0.05), 0.085, True)
    for i, name in enumerate(low):
        add(box, music_box(note(name)), i * 3 + 0.02, 0.05, True)
    return mix(wind(r, 0.022, 200, 480), rain(r, 400, 2500, 0.009, 8, 1800)), mix(wet(box, 0.6, 1.8), pad(("E3 B3", "C3 G3", "A2 E3", "B2 F#3"), 0.01))


def room_long_gallery(r):
    return mix(rain(r, 600, 5000, 0.024, 26, 2300), wind(r, 0.03, 140, 420)), \
        mix(wet(scatter(r, lambda: creak(r, r.uniform(0.5, 1.1), 14, 34, 0.7), 4, 0.16), 0.6), pad(("C3 G3 Eb3", "Ab2 Eb3 C4", "F2 C3 Ab3", "G2 D3 B3"), 0.018))


def room_library(r):
    return mix(fire(r, 0.024), rain(r, 400, 3000, 0.017, 16, 1900)), \
        mix(wet(clock(r, 0.075, 1.0, 780), 0.35, 1.0), pad(("F3 C4 Ab3", "Db3 Ab3 F3", "Bb2 F3 Db4", "C3 G3 E3"), 0.014))


def room_orangery(r):
    return mix(rain(r, 900, 9000, 0.042, 85, 3600), wind(r, 0.012, 200, 420)), \
        mix(wet(scatter(r, lambda: drip(r), 22, 0.075, 0.3), 0.9, 1.4), pad(("B2 F#3 D4", "G2 D3 B3", "E3 B3 G3", "F#2 C#3 A#3"), 0.014))


def room_lavinias_rooms(r):
    def breath():
        n = int(3.4 * RATE)
        air = noise(n, r, 250, 900)
        # In, a little rest, and out again, longer.
        shape = [math.sin(math.pi * t / 1.2) ** 2 * 0.6 if t < 1.2 else math.sin(math.pi * (t - 1.5) / 1.9) ** 2 if t > 1.5 else 0 for t in (i / RATE for i in range(n))]
        return level([v * s for v, s in zip(air, shape)], 0.1)
    breaths = silence(LOOP)
    for i in range(5):
        add(breaths, breath(), i * LOOP / 5 + r.uniform(0, 0.2), 0.16, True)
    return mix(fire(r, 0.02), wind(r, 0.014, 180, 360)), \
        mix(clock(r, 0.05, 0.5, 2300), breaths, pad(("A2 E3 C4", "F2 C3 A3", "D3 A3 F3", "E3 B3 G#3"), 0.013))


def room_crane_vault(r):
    torches = swell(bed(r, 60, 700, 0.022), r, 0.7, (17, 29, 41, 67))
    return mix(torches, wind(r, 0.022, 110, 260)), \
        mix(wet(scatter(r, lambda: drip(r), 8, 0.09, 0.4), 1.6, 3.2), pad(("D2 A2 D3", "Bb2 D3 F2", "G2 Bb2 D3", "A2 C#3 E2"), 0.034))


# ---- The effects. ----

def ring_out(sound, amount=0.5, seconds=1.2, tail=0.8):
    # Notes still sounding at the end die away softly: cut off, they would click.
    n, soft = len(sound), min(int(0.25 * RATE), len(sound) // 3)
    sound = [v * min((n - i) / soft, 1) for i, v in enumerate(sound)]
    sound = sound + silence(tail)
    return [d + w * amount for d, w in zip(sound, echo(sound, seconds))]


def sfx_collect(r):
    out = silence(1.0)
    for i, name in enumerate(("E5", "G5", "B5")):
        add(out, music_box(note(name), 0.9), i * 0.085, 0.8)
    return ring_out(out, 0.4)


def sfx_hint(r):
    out = silence(1.4)
    add(out, music_box(note("B5"), 1.3), 0, 0.7)
    add(out, music_box(note("F#5"), 1.2), 0.17, 0.7)
    return ring_out(out, 0.5)


def sfx_open(r):
    out = silence(0.95)
    add(out, thump(r, 130, 0.02), 0, 0.5)
    add(out, creak(r, 0.6, 30, 75), 0.07, 2.0)
    add(out, thump(r, 80), 0.66, 0.6)
    return ring_out(out, 0.25, 0.8, 0.3)


def sfx_coffin_open(r):
    out = silence(1.5)
    add(out, thump(r, 90, 0.03), 0, 0.6)
    add(out, creak(r, 1.0, 16, 40, 0.7), 0.08, 2.2)
    add(out, level([v * math.sin(math.pi * i / RATE) for i, v in enumerate(noise(RATE, r, 80, 700))], 0.1), 0.1, 0.9)
    add(out, thump(r, 60, 0.08), 1.1, 0.9)
    return ring_out(out, 0.7, 2.2, 1.4)


def sfx_unlock(r):
    out = silence(0.5)
    for at, f, g in ((0, 1900, 0.5), (0.07, 1500, 0.6), (0.2, 900, 1.0)):
        add(out, tick(r, f), at, g)
    add(out, thump(r, 150, 0.03), 0.2, 0.7)
    return ring_out(out, 0.35, 0.8, 0.4)


def sfx_wrong(r):
    out = silence(0.5)
    for at, g in ((0, 1), (0.09, 0.7), (0.17, 0.85)):  # a handle that will not turn
        add(out, thump(r, 140, 0.02), at, g * 0.7)
        add(out, tick(r, 1100 * r.uniform(0.9, 1.1)), at + 0.01, g * 0.4)
    return ring_out(out, 0.2, 0.6, 0.2)


def sfx_miss(r):
    return thump(r, 100, 0.025)[:int(0.2 * RATE)]


def sfx_click(r):
    return tick(r, 1000)


def sfx_keypress(r):
    out = silence(0.12)
    add(out, tick(r, 2100), 0, 0.7)
    add(out, tick(r, 1300), 0.03, 0.4)
    return out


def sfx_dial_tick(r):
    return struck(2600, 0.07, ((1, 0.6, 0.006), (1.6, 0.4, 0.004), (0.3, 0.4, 0.01)))


def sfx_dial_set(r):
    out = silence(0.3)
    add(out, thump(r, 170, 0.03), 0, 1)
    add(out, tick(r, 700), 0, 0.8)
    return ring_out(out, 0.4, 1.2, 0.6)


def sfx_paper(r):
    out, t = silence(0.6), 0.0
    while t < 0.5:
        add(out, burst(r, 0.05, r.uniform(0.004, 0.018), 1500, 8000, 0.003), t, math.sin(math.pi * (t + 0.05) / 0.6) * r.uniform(0.3, 1))
        t += r.uniform(0.008, 0.035)
    return out


def sfx_complete(r):
    out = silence(4.2)
    for i, name in enumerate(("E4", "B4", "G5", "F#5", "B5", "E6")):
        add(out, music_box(note(name)), i * 0.26, 0.6)
    for name in ("E3", "B3", "G#4"):
        add(out, [v * min(i / RATE / 0.5, 1) for i, v in enumerate(tone(note(name), 2.8, 1.3))], 1.3, 0.22)
    return ring_out(out, 0.6, 2.0, 0.8)


def chuffs(r, seconds, gaps, loud):
    """One puff of steam after another. gaps(t): seconds to the next. loud(t): 0 to 1."""
    out, t, beat = silence(seconds), 0.15, 0
    while t < seconds - 0.2:
        gap = gaps(t)
        long = min(0.32, gap * 0.8)
        puff = noise(int(long * RATE), r, 150, 1500)
        puff = level([v * min(i / RATE / 0.02, 1) * math.exp(-i / RATE / (long * 0.35)) * min((len(puff) - i) / 300, 1) for i, v in enumerate(puff)], 0.14)
        add(out, puff, t, loud(t) * (1.0 if beat % 4 == 0 else 0.75))
        add(out, thump(r, 48, 0.05), t, loud(t) * 0.22)
        t += gap
        beat += 1
    return out


def sfx_train_arrive(r):
    out = chuffs(r, 6.6, lambda t: 0.2 + 0.075 * t, lambda t: min(0.25 + t / 4, 1) * (1 if t < 4.8 else 0.6))
    n = int(2.0 * RATE)
    squeal = [math.sin(TAU * 2150 * i / RATE + 2.5 * math.sin(TAU * 31 * i / RATE)) * math.sin(math.pi * i / n) ** 1.5 for i in range(n)]
    add(out, squeal, 3.9, 0.045)
    hiss = noise(int(1.3 * RATE), r, 1200, 9000)
    add(out, level([v * math.exp(-i / RATE / 0.4) for i, v in enumerate(hiss)], 0.06), 5.3, 1)
    for i in range(3):  # the wagons knock together
        add(out, thump(r, 110, 0.05), 5.7 + i * 0.16, 0.5 - i * 0.1)
    return ring_out(out, 0.3, 1.5, 0.6)


def sfx_train_leave(r):
    out = chuffs(r, 6.4, lambda t: max(0.62 - 0.085 * t, 0.17), lambda t: 1 if t < 3 else max(1 - (t - 3) / 3.6, 0.05))
    for at, long in ((0.0, 0.32), (0.45, 0.6)):
        n = int(long * RATE)
        for f in (587, 740, 880):
            add(out, [math.sin(TAU * f * (1 - 0.02 * math.exp(-i / 900)) * i / RATE) * min(i / 700, 1, (n - i) / 1500) for i in range(n)], at, 0.075)
        add(out, level([v * min(i / 700, 1, (n - i) / 1500) for i, v in enumerate(noise(n, r, 900, 5000))], 0.02), at)
    return ring_out(out, 0.45, 2.0, 0.6)


def sfx_toy_catch(r):
    out = silence(0.8)
    for i in range(16):  # the spring runs on in your hand
        add(out, tick(r, 2400 + 60 * i), i * (0.026 + i * 0.0009), 0.5 - i * 0.02)
    add(out, music_box(note("G6"), 0.5), 0.02, 0.35)
    return out


def sfx_sheet(r):
    n = int(0.9 * RATE)
    cloth = noise(n, r, 300, 3200)
    out = level([v * math.sin(math.pi * (i / n) ** 0.55) ** 2 * (1 + 0.6 * math.sin(TAU * 13 * i / RATE)) for i, v in enumerate(cloth)], 0.13)
    add(out, thump(r, 55, 0.07), 0.6, 0.35)
    return ring_out(out, 0.4, 1.4, 0.7)


def sfx_lamp_roll(r):
    n = int(1.1 * RATE)
    out = level([v * math.sin(math.pi * i / n) ** 0.6 for i, v in enumerate(resonate(noise(n, r, 80, 1500), 340, 120))], 0.05)
    for i in range(8):  # over the joints of the rail
        add(out, tick(r, 620), 0.05 + i * 0.13, 0.22)
    return ring_out(out, 0.3, 1.0, 0.3)


def sfx_clock_strike(r):
    out = silence(7.0)
    for i in range(4):
        add(out, bell(392, 3.4), i * 1.6, 0.8)
        add(out, tick(r, 900), i * 1.6, 0.25)
    return ring_out(out, 0.5, 1.8, 0.3)


def sfx_bed_creak(r):
    out = silence(2.4)
    add(out, creak(r, 0.7, 20, 46, 0.8), 0, 2)
    add(out, creak(r, 0.5, 40, 22, 0.95), 0.8, 1.6)
    add(out, step(r, False), 1.5, 0.8)
    add(out, step(r, False), 2.05, 0.7)
    return ring_out(out, 0.25, 0.8, 0.3)


def sfx_walter_comes(r):
    out = silence(4.8)
    for i in range(6):
        add(out, step(r), 0.1 + i * 0.47, 0.3 + 0.11 * i)
    for name, at in (("B3", 3.0), ("F#4", 3.2), ("D5", 3.4)):
        add(out, music_box(note(name)), at, 0.4)
    return ring_out(out, 0.6, 1.6, 1.0)


def sfx_vault_ending(r):
    out = silence(7.2)
    for i in range(3):  # an old lady with a stick, on wet stone
        add(out, step(r), 0.1 + i * 0.62, 0.5 + 0.1 * i)
        add(out, tick(r, 1250), 0.38 + i * 0.62, 0.7)
    for i, name in enumerate(("D4", "F4", "A4", "D5", "E5", "F5", "A5", "D6")):  # eight lanterns
        add(out, music_box(note(name)), 2.3 + i * 0.42, 0.42)
    for name in ("D3", "A3", "F#4"):
        n = int(4.4 * RATE)
        add(out, [math.sin(TAU * note(name) * i / RATE) * math.sin(math.pi * i / n) ** 2 for i in range(n)], 2.7, 0.13)
    return ring_out(out, 0.8, 2.6, 0.8)


PEAKS = {"miss": 0.22, "click": 0.22, "keypress": 0.25, "dial_tick": 0.2, "paper": 0.28, "wrong": 0.35, "toy_catch": 0.28, "lamp_roll": 0.28}


def save(name, channels):
    data = array.array("h", (round(max(-1, min(1, v)) * 32767) for frame in zip(*channels) for v in frame))
    with wave.open(OUT + name + ".wav", "wb") as file:
        file.setnchannels(len(channels))
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data.tobytes())


def make(name):
    rng = random.Random(name)
    if name.startswith("room_"):
        wide, middle = globals()[name](rng)
        half = len(wide) // 3  # the same rain, but from another moment, in the other ear
        channels = [[w + m for w, m in zip(wide, middle)], [w + m for w, m in zip(wide[half:] + wide[:half], middle)]]
        size = math.sqrt(sum(v * v for c in channels for v in c) / len(wide) / 2)
        gain = min(0.075 / size, 0.7 / max(abs(v) for c in channels for v in c))
        save(name, [[v * gain for v in c] for c in channels])
    else:
        sound = globals()["sfx_" + name](rng)
        gain = PEAKS.get(name, 0.42) / max(abs(v) for v in sound)
        fade = min(400, len(sound))
        save(name, [[v * gain * min((len(sound) - i) / fade, 1) for i, v in enumerate(sound)]])
    return name


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    every = [n for n in globals() if n.startswith("room_")] + [n[4:] for n in globals() if n.startswith("sfx_")]
    with multiprocessing.Pool(max(1, min(4, (os.cpu_count() or 2) - 1))) as pool:
        for done in pool.imap_unordered(make, sys.argv[1:] or every, 1):
            print("made", done, flush=True)
