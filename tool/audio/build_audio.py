"""Synthesizes all sounds: soft marimba/music-box tones and gentle noises."""
import os, subprocess, wave
from concurrent.futures import ThreadPoolExecutor
import numpy as np
SR = 32000
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/audio")
rng = np.random.default_rng(4)
hz = lambda m: 440 * 2 ** ((m - 69) / 12)
T = lambda d: np.arange(int(SR * d)) / SR


def bell(m, d=.5, v=.5, kind="marimba"):
    t = T(d); f = hz(m)
    if kind == "marimba": x = np.sin(2 * np.pi * f * t) * np.exp(-t * 7) + .28 * np.sin(2 * np.pi * f * 4 * t) * np.exp(-t * 22)
    elif kind == "box": x = np.sin(2 * np.pi * f * t) * np.exp(-t * 4) + .25 * np.sin(2 * np.pi * f * 3 * t) * np.exp(-t * 9) + .1 * np.sin(2 * np.pi * f * 5.4 * t) * np.exp(-t * 18)
    elif kind == "uke": x = sum(np.sin(2 * np.pi * f * k * t) * np.exp(-t * (3.2 + 2.2 * k)) / k ** 1.3 for k in range(1, 6))
    else: x = np.sin(2 * np.pi * f * t) * np.exp(-t * 2.2) * .8 + .15 * np.sin(4 * np.pi * f * t) * np.exp(-t * 4)
    return x * np.minimum(1, t / .004) * np.minimum(1, (d - t) / .02) * v
def noise(d, lo, hi, v=.3):
    n = int(SR * d); s = np.fft.rfft(rng.normal(size=n)); f = np.fft.rfftfreq(n, 1 / SR); s[(f < lo) | (f > hi)] = 0; x = np.fft.irfft(s, n); return x / (abs(x).max() + 1e-9) * v
def put(buf, x, at):
    i = int(at * SR); e = min(len(buf), i + len(x)); buf[i:e] += x[:e - i]
def seq(d, notes, kind="marimba", v=.45):
    b = np.zeros(int(SR * d)); [put(b, bell(m, min(.7, d - a), v, kind), a) for m, a in notes]; return b
def env(x, a, r): t = np.linspace(0, 1, len(x)); return x * np.minimum(1, t / a) * np.minimum(1, (1 - t) / r)
def sweep(a, b, d, v=.4): t = T(d); f = np.linspace(a, b, len(t)); return env(np.sin(2 * np.pi * np.cumsum(f) / SR), .1, .4) * v
def mixd(d, *xs): b = np.zeros(int(SR * d)); [put(b, x, a) for x, a in xs]; return b


SFX = {
 "tap": lambda: seq(.14, [(79, 0)], v=.4), "pickup": lambda: sweep(420, 760, .12, .35), "place": lambda: mixd(.2, (bell(55, .2, .6), 0), (env(noise(.05, 200, 1500, .25), .1, .5), 0)),
 "cart": lambda: mixd(.45, *[(env(noise(.05, 1800, 5200, .18), .1, .6), i * .07) for i in range(6)]), "scan": lambda: mixd(.18, (bell(88, .17, .45, "box"), 0), (bell(95, .12, .2, "box"), 0)),
 "register": lambda: mixd(.8, (env(noise(.1, 900, 4000, .25), .1, .6), 0), (bell(91, .6, .35, "box"), .1), (bell(96, .6, .3, "box"), .17)), "coin": lambda: seq(.4, [(93, 0), (98, .06)], "box", .35),
 "oops": lambda: seq(.4, [(62, 0), (59, .13)], v=.4), "correct": lambda: seq(.4, [(76, 0), (81, .08)]), "success": lambda: seq(.9, [(72, 0), (76, .1), (79, .2), (84, .32)]),
 "reward": lambda: seq(1.3, [(72, 0), (76, .09), (79, .18), (84, .27), (88, .4), (91, .52)], "box", .4), "unlock": lambda: seq(1.6, [(67, 0), (72, .14), (76, .28), (79, .42), (84, .6), (88, .6), (91, .6)], "box", .33),
 "complete": lambda: seq(2, [(72, 0), (72, .14), (72, .28), (77, .42), (76, .7), (79, .85), (84, 1.05), (76, 1.05), (72, 1.05)], "marimba", .36), "box_open": lambda: mixd(.35, (env(noise(.3, 300, 2600, .3), .2, .5), 0), (sweep(180, 320, .2, .25), .05)),
 "truck": lambda: mixd(.8, (bell(60, .28, .4, "pad"), 0), (bell(64, .28, .3, "pad"), 0), (bell(60, .4, .4, "pad"), .34), (bell(64, .4, .3, "pad"), .34)), "rustle": lambda: mixd(.4, *[(env(noise(.12, 2500, 8000, .22), .3, .5), i * .1) for i in range(3)]),
 "wipe": lambda: env(noise(.28, 700, 3200, .28), .4, .5), "sparkle": lambda: seq(.7, [(96, 0), (100, .06), (103, .12), (108, .2)], "box", .25), "ding": lambda: seq(.7, [(86, 0)], "box", .5), "print": lambda: mixd(.6, *[(env(noise(.04, 1200, 3000, .22), .1, .3), i * .07) for i in range(8)]),
 "hello": lambda: seq(.5, [(69, 0), (74, .14)], "uke", .35), "happy": lambda: seq(.6, [(74, 0), (78, .1), (81, .2)], "uke", .35), "hmm": lambda: seq(.6, [(66, 0), (70, .2)], "uke", .3), "snip": lambda: mixd(.25, (env(noise(.05, 3000, 9000, .3), .1, .5), 0), (env(noise(.05, 3000, 9000, .3), .1, .5), .12)), "door": lambda: seq(.8, [(88, 0), (84, .18)], "box", .35),
}


def loop(chords, mel, bpm, d_beats, k1, k2, vol=.22):
    b = 60 / bpm; n = int(SR * d_beats * b); buf = np.zeros(n + SR * 2)
    for i, c in enumerate(chords):
        for j, o in enumerate((0, 1, 2, 1)): put(buf, bell(c[o], 1.0, vol, k1), (i * 4 + j) * b)
        put(buf, bell(c[0] - 12, 1.8, vol * 1.1, "pad"), i * 4 * b)
    at = 0
    for m, l in mel:
        if m: put(buf, bell(m, max(.6, l * b * 1.3), vol * 1.15, k2), at * b)
        at += l
    buf[:SR * 2] += buf[n:n + SR * 2]; return buf[:n]   # tails wrap so the loop has no click
C, F, G, Am, Dm, Em = (60, 64, 67), (65, 69, 72), (67, 71, 74), (57, 64, 69), (62, 65, 69), (64, 67, 71)
M1 = [(76, 1), (79, 1), (84, 1.5), (83, .5), (81, 1), (79, 1), (76, 2), (77, 1), (81, 1), (79, 1.5), (77, .5), (76, 1), (74, 1), (72, 2)]
M2 = [(72, .5), (74, .5), (76, 1), (79, 2), (77, .5), (76, .5), (74, 1), (77, 2), (76, 1), (74, 1), (72, 1), (69, 1), (71, 1), (74, 1), (72, 2)]
MUSIC = {
 "music/music_main_theme": lambda: loop([C, Am, F, C, C, F, G, C, Am, F, C, G], M1 + M2 + M1, 104, 48, "uke", "marimba"),
 "music/music_shop": lambda: loop([F, C, Dm, G, F, Em, Dm, C], [(0, 2), (81, 1), (79, 1), (76, 2), (0, 2), (77, 1), (76, 1), (74, 2), (0, 2), (74, 1), (76, 1), (77, 2), (79, 2), (76, 2), (0, 2), (72, 1), (74, 1), (76, 2), (74, 2), (72, 2)], 88, 32, "uke", "box", .18),
 "music/music_workshop": lambda: loop([Am, F, C, G, Am, F, G, C], M2 + M1, 96, 32, "marimba", "box", .18),
}
def birds():
    b = noise(16, 100, 700, .035); 
    for i in range(22):
        a = rng.random() * 14.5; f = 2200 + rng.random() * 1600; [put(b, sweep(f, f * 1.25, .09, .06), a + j * .13) for j in range(rng.integers(2, 5))]
    k = SR // 2; b[:k] = b[:k] * np.linspace(0, 1, k) + b[-k:] * np.linspace(1, 0, k); return b[:-k]
def murmur():
    b = noise(14, 180, 900, .06) * (1 + .4 * np.sin(2 * np.pi * T(14) / 3.5)); [put(b, bell(int(rng.choice([84, 88, 91])), .4, .03, "box"), rng.random() * 12.5) for _ in range(9)]
    k = SR // 2; b[:k] = b[:k] * np.linspace(0, 1, k) + b[-k:] * np.linspace(1, 0, k); return b[:-k]


def write(name, x, mp3):
    x = np.clip(x, -1, 1) if abs(x).max() <= .95 else x / abs(x).max() * .9
    p = f"{OUT}/{name}"; os.makedirs(os.path.dirname(p), exist_ok=True)
    with wave.open(p + ".wav", "wb") as w: w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((x * 32767).astype("<i2").tobytes())
    if mp3: subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", p + ".wav", "-b:a", "80k", p + ".mp3"], check=True); os.remove(p + ".wav")


if __name__ == "__main__":
    jobs = [("sfx/sfx_" + k, f(), False) for k, f in SFX.items()] + [(k, f(), True) for k, f in MUSIC.items()] + [("ambience/ambience_district", birds(), True), ("ambience/ambience_shop", murmur(), True)]
    with ThreadPoolExecutor(4) as e: list(e.map(lambda j: write(*j), jobs))
    print(len(jobs), "sounds; peaks ok:", all(abs(j[1]).max() > .02 for j in jobs))
