#!/usr/bin/env python3
"""Synthesizes every sound effect and both music loops into Assets/audio/*.wav.

Project-made, no third-party material. Mono, 22050 Hz, 16-bit. Deterministic (fixed noise seed).
Run from anywhere:  python3 tools/make_sounds.py
"""
import wave
from pathlib import Path

import numpy as np

SR = 22050
OUT = Path(__file__).resolve().parent.parent / "Assets" / "audio"
rng = np.random.default_rng(14)


def t_of(dur):
    return np.arange(int(dur * SR)) / SR


def decay(dur, k=6.0, attack=0.004):
    """Fast attack, exponential fall: the shape of almost every pop and pluck."""
    t = t_of(dur)
    return np.minimum(t / attack, 1.0) * np.exp(-k * t / dur)


def tone(f0, f1, dur, k=6.0, wave="sin"):
    """A pitch sweep f0 -> f1 (Hz) with a pop envelope."""
    t = t_of(dur)
    f = f0 + (f1 - f0) * (t / dur)
    ph = 2 * np.pi * np.cumsum(f) / SR
    w = np.sin(ph) if wave == "sin" else (2 / np.pi) * np.arcsin(np.sin(ph))  # triangle
    return w * decay(dur, k)


def noise(dur, k=6.0, soft=40):
    """Low-passed noise burst (moving average of `soft` samples): thwacks and crumbles, never a harsh hiss."""
    n = rng.uniform(-1, 1, int(dur * SR) + soft)
    n = np.convolve(n, np.ones(soft) / soft, mode="valid")[: int(dur * SR)]
    return n * 3 * decay(dur, k)


def at(*parts):
    """Lays (start_seconds, signal) parts on one buffer."""
    end = max(int(s * SR) + len(x) for s, x in parts)
    out = np.zeros(end)
    for s, x in parts:
        out[int(s * SR): int(s * SR) + len(x)] += x
    return out


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def save(name, x, peak=0.8):
    x = x / max(np.abs(x).max(), 1e-9) * peak
    x[:30] *= np.linspace(0, 1, 30)  # no click at the start
    x[-60:] *= np.linspace(1, 0, 60)  # nor at the end
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((x * 32767).astype("<i2").tobytes())


def pop(f=500):
    return at((0, tone(f * 1.6, f * 0.4, 0.12, 8)), (0, 0.3 * noise(0.03, 8, 30)))


def thunk(f=110, dur=0.2):
    return at((0, tone(f * 1.5, f * 0.6, dur, 7, "tri")), (0, 0.4 * noise(dur * 0.6, 8, 60)))


def rising(f0, f1, dur):
    """Swell: a sweeping tone that grows louder (fuse)."""
    t = t_of(dur)
    ph = 2 * np.pi * np.cumsum(f0 + (f1 - f0) * (t / dur) ** 2) / SR
    return np.sin(ph) * (t / dur) ** 1.5


def music(bpm, beats, melody, bass, lead_wave, name):
    """Seamless loop: notes that ring past the end wrap round to the start. Melody: scale steps per half-beat."""
    beat = 60.0 / bpm
    n = int(beats * beat * SR)
    buf = np.zeros(n)
    pent = [0, 2, 4, 7, 9]

    def note(freq, start, dur, level, w):
        t = np.arange(int((dur + 0.25) * SR)) / SR
        ph = 2 * np.pi * freq * t
        x = np.sin(ph) if w == "sin" else (2 / np.pi) * np.arcsin(np.sin(ph))
        x = x * np.minimum(t / 0.01, 1) * np.exp(-3.5 * t / dur) * level
        i = int(start * SR)
        for j in range(0, len(x), n):  # wrap round the loop end
            seg = x[j:j + n]
            idx = (i + j + np.arange(len(seg))) % n
            np.add.at(buf, idx, seg)

    for i, step in enumerate(melody):  # eighth notes
        if step is not None:
            midi_n = 72 + 12 * (step // 5) + pent[step % 5]
            note(midi(midi_n), i * beat / 2, beat * 0.7, 0.30, lead_wave)
    for i, root in enumerate(bass):  # a bouncy bass: root on the beat, octave up on the off-beat
        note(midi(root), i * beat, beat * 0.35, 0.45, "tri")
        note(midi(root + 12), i * beat + beat / 2, beat * 0.25, 0.25, "tri")
    save(name, buf, 0.5)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    save("buy", at((0, tone(660, 700, 0.07, 7)), (0.06, tone(880, 900, 0.12, 6))), 0.6)
    save("refuse", at((0, tone(230, 170, 0.15, 5, "tri")), (0.14, tone(200, 140, 0.22, 5, "tri"))), 0.6)
    save("train", pop(500))
    save("hit", thunk(160, 0.14), 0.8)
    save("arrow", at((0, noise(0.15, 5, 12) * 0.4), (0.02, tone(900, 520, 0.25, 6))), 0.6)
    save("ab_booster_arrows", at(*[(i * 0.08, tone(f, f, 0.25, 6)) for i, f in enumerate([660, 880, 1320])]), 0.6)
    save("ab_multi_arrows", at(*[(i * 0.07, tone(f, f * 0.6, 0.2, 7)) for i, f in enumerate([800, 950, 1100])]), 0.6)
    t = t_of(0.4)
    save("ab_banana_shot", np.sin(2 * np.pi * np.cumsum(300 + 300 * np.sin(np.pi * t / 0.4)) / SR) * decay(0.4, 4), 0.7)
    save("ab_clone", at((0, pop(400)), (0.1, pop(600)), (0.2, tone(1200, 1500, 0.3, 6) * 0.4)))
    save("ab_poison", at(*[(0.08 * i, pop(rng.uniform(250, 450)) * 0.7) for i in range(7)]), 0.6)
    save("ab_meteor_shower", at((0, noise(0.6, 2.5, 25) * 0.7), (0.5, thunk(90, 0.4))), 0.8)
    t = t_of(0.7)
    fm = np.sin(2 * np.pi * np.cumsum(500 + 60 * np.sin(2 * np.pi * 7 * t)) / SR)
    save("ab_mind_control", fm * np.sin(np.pi * t / 0.7) ** 0.7, 0.6)
    save("ab_build_wall", at((0, thunk(120)), (0.18, thunk(140))), 0.8)
    save("ab_build_tower", at((0, thunk(120)), (0.2, tone(900, 1100, 0.25, 6) * 0.5)), 0.8)
    save("splat", at((0, noise(0.18, 6, 30)), (0, tone(300, 70, 0.25, 6)), (0.05, pop(250) * 0.5)), 0.8)
    save("fuse", at((0, rising(300, 1100, 1.2) * 0.6), (0, noise(1.2, 0, 8) * np.linspace(0, 0.15, int(1.2 * SR)))), 0.5)
    save("boom", at((0, tone(140, 35, 1.0, 4, "tri")), (0, noise(0.7, 4, 50) * 0.8)), 0.9)
    save("coin", at((0, tone(1318, 1318, 0.2, 7)), (0.07, tone(1760, 1760, 0.3, 6))), 0.6)
    save("castle_hit", at((0, tone(100, 55, 0.3, 6, "tri")), (0, noise(0.2, 8, 60) * 0.6)), 0.85)
    crumble = at(*[(0.12 * i + rng.uniform(0, 0.05), noise(0.25, 7, 40) * rng.uniform(0.3, 0.7)) for i in range(10)])
    save("castle_fall", at((0, tone(100, 40, 0.6, 5, "tri")), (0.1, crumble)), 0.9)
    save("heal", at((0, tone(1047, 1047, 0.4, 5)), (0.1, tone(1568, 1568, 0.4, 5) * 0.6)), 0.4)
    save("win", at(*[(0.14 * i, tone(midi(m), midi(m), 0.4, 4, "tri")) for i, m in enumerate([72, 76, 79, 84])]), 0.7)
    save("lose", at(*[(0.25 * i, tone(midi(m), midi(m) * 0.97, 0.45, 4, "tri")) for i, m in enumerate([67, 64, 60])]), 0.6)

    # Menu: 90 bpm, 24 beats = 16 s, gentle sine melody. Battle: 132 bpm, 32 beats = 14.5 s, triangle lead.
    # Melody entries are pentatonic steps (0 = C5) per half-beat; bass is MIDI roots per beat (C, A, F, G).
    menu_mel = [0, None, 2, None, 4, None, 3, None, 2, None, 1, None, 0, None, None, None] * 1
    menu_mel += [2, None, 3, None, 4, 5, 4, None, 3, None, 2, None, 1, None, None, None]
    menu_mel += [0, 1, 2, None, 3, None, 4, None, 5, None, 4, None, 2, None, None, None]
    menu_bass = [48] * 4 + [45] * 4 + [41] * 4 + [43] * 4 + [48] * 4 + [43] * 4
    music(90, 24, menu_mel, menu_bass, "sin", "music_menu")
    bat_mel = [0, 2, 4, 2, 5, 4, 2, 4, 3, 2, 1, 2, 0, None, 2, None] * 1
    bat_mel += [4, 5, 6, 5, 4, 2, 4, None, 3, 4, 3, 2, 1, None, 0, None]
    bat_mel += [2, 4, 5, 4, 6, 5, 4, 2, 3, 5, 4, 3, 2, 1, 2, None]
    bat_mel += [4, 4, 5, 4, 2, 4, 3, 2, 1, 2, 0, 1, 0, None, None, None]
    bat_bass = [48] * 4 + [45] * 4 + [41] * 4 + [43] * 4 + [48] * 4 + [45] * 4 + [43] * 4 + [48] * 4
    music(132, 32, bat_mel, bat_bass, "tri", "music_battle")

    total = sum(f.stat().st_size for f in OUT.glob("*.wav"))
    print(f"{len(list(OUT.glob('*.wav')))} files, {total / 1e6:.2f} MB")


if __name__ == "__main__":
    main()
