# ぶつかった音（ノックバックの壁・傭兵への激突）を作る。強さ 1〜3 で、重く・長く・大きくなる
#   python3 tools/make_slam_sounds.py  → sounds/fx_slam_wall_{1,2,3}.wav・fx_slam_merc_{1,2,3}.wav
import wave, numpy as np
RATE = 44100
rng = np.random.default_rng(7)

def env(t, attack, decay):
    return np.minimum(t / attack, 1.0) * np.exp(-t / decay)

def lowpass(x, a):
    y = np.zeros_like(x); acc = 0.0
    for i, v in enumerate(x):
        acc += a * (v - acc); y[i] = acc
    return y

def thump(t, f0, f1, decay):
    freq = f1 + (f0 - f1) * np.exp(-t / 0.05)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    return np.sin(phase) * env(t, 0.002, decay)

def crunch(n, a, decay):
    t = np.arange(n) / RATE
    return lowpass(rng.standard_normal(n), a) * env(t, 0.001, decay)

def debris(n, count, start, spread):
    out = np.zeros(n)
    for _ in range(count):
        at = int((start + rng.random() * spread) * RATE)
        ln = int(0.03 * RATE)
        if at + ln >= n: continue
        tt = np.arange(ln) / RATE
        out[at:at+ln] += lowpass(rng.standard_normal(ln), 0.35) * np.exp(-tt / 0.008) * (0.25 + 0.3 * rng.random())
    return out

def clank(t, base, decay):
    parts = [(1.0, 1.0), (2.76, 0.6), (5.40, 0.35), (8.93, 0.2)]
    return sum(a * np.sin(2 * np.pi * base * m * t) * np.exp(-t / (decay / m ** 0.5)) for m, a in parts)

def save(name, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.92
    data = (x * 32767).astype(np.int16)
    with wave.open("sounds/%s.wav" % name, "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(data.tobytes())

for level in (1, 2, 3):
    k = level - 1
    # 壁：低いドンッ＋砕ける音。強いほど低く長く、破片が散る
    dur = [0.35, 0.5, 0.75][k]
    n = int(dur * RATE); t = np.arange(n) / RATE
    x = thump(t, [150, 120, 95][k], [70, 55, 42][k], [0.08, 0.12, 0.18][k]) * [0.8, 1.0, 1.0][k]
    x += crunch(n, [0.25, 0.18, 0.14][k], [0.03, 0.05, 0.08][k]) * [0.5, 0.65, 0.8][k]
    x += debris(n, [2, 6, 12][k], 0.04, [0.1, 0.2, 0.35][k])
    save("fx_slam_wall_%d" % level, x)
    # 傭兵：ドスッ＋盾や鎧のガシャン。強いほど重く、金属が長く鳴る
    dur = [0.4, 0.55, 0.8][k]
    n = int(dur * RATE); t = np.arange(n) / RATE
    x = thump(t, [180, 140, 110][k], [85, 65, 50][k], [0.07, 0.1, 0.15][k]) * 0.9
    x += crunch(n, [0.3, 0.22, 0.16][k], [0.02, 0.035, 0.05][k]) * 0.45
    x += clank(t, [430, 360, 300][k], [0.12, 0.2, 0.32][k]) * [0.22, 0.3, 0.38][k]
    if level == 3:
        x += debris(n, 6, 0.05, 0.25) * 0.7
    save("fx_slam_merc_%d" % level, x)
print("made slam sounds")
