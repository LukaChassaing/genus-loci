#!/usr/bin/env python3
"""Thème du menu de « Genus Loci : Seed Master », composé et rendu ici, sans échantillon ni banque de sons.

La partition (ré majeur, 92 BPM, 40 mesures en boucle) est écrite plus bas, mesure par mesure ; les instruments
sont de petites synthèses additives (piano, cordes, violoncelle, flûte, clarinette, harpe, marimba) et la salle est
une réverbération à convolution. Le rendu est circulaire : la queue de la fin retombe sur le début, la boucle n'a
pas de raccord. Tout est à nous : pas de licence tierce.

Usage (numpy et soundfile, dans un environnement à part) :
    python compose_menu.py sortie.ogg [--wav sortie.wav]
"""
import sys

import numpy as np
import soundfile as sf

SR = 44100
BPM = 92.0
BEAT = 60.0 / BPM
BAR = 4 * BEAT
RNG = np.random.default_rng(20261207)

# ------------------------------------------------------------------ harmonie ----------------------------------------
# Classes de hauteur : do=0 … si=11.  D=2 E=4 F#=6 G=7 A=9 B=11 C#=1.
CHORDS = {
    "Dmaj9": (38, [2, 6, 9, 1, 4]),
    "D": (38, [2, 6, 9]),
    "D/F#": (42, [2, 6, 9]),
    "A/C#": (37, [9, 1, 4]),
    "A": (45, [9, 1, 4]),
    "A7": (45, [9, 1, 4, 7]),
    "Asus4": (45, [9, 2, 4]),
    "Bm": (47, [11, 2, 6]),
    "G": (43, [7, 11, 2]),
    "Gmaj7": (43, [7, 11, 2, 6]),
    "Em": (40, [4, 7, 11]),
    "Em7": (40, [4, 7, 11, 2]),
    "F#m": (42, [6, 9, 1]),
}

# Une mesure = [(accord, temps)] ; sections : intro 4, A 8, A' 8, B 8, A'' 8, coda 4 = 40 mesures.
INTRO = [[("Dmaj9", 4)], [("Gmaj7", 4)], [("Dmaj9", 4)], [("Asus4", 2), ("A", 2)]]
SEC_A = [[("D", 4)], [("A/C#", 4)], [("Bm", 4)], [("G", 4)], [("D/F#", 4)], [("G", 4)], [("Em7", 4)], [("A7", 4)]]
SEC_A2 = [[("D", 4)], [("A/C#", 4)], [("Bm", 4)], [("G", 4)], [("D/F#", 4)], [("G", 4)], [("Em7", 2), ("A7", 2)], [("D", 4)]]
SEC_B = [[("Bm", 4)], [("G", 4)], [("D", 4)], [("A", 4)], [("Bm", 4)], [("G", 4)], [("Em", 4)], [("Asus4", 2), ("A", 2)]]
SEC_A3 = [[("G", 4)], [("A", 4)], [("F#m", 4)], [("Bm", 4)], [("G", 4)], [("A", 4)], [("D/F#", 2), ("G", 2)], [("A", 4)]]
CODA = [[("Gmaj7", 4)], [("D/F#", 4)], [("Em7", 4)], [("Asus4", 2), ("A", 2)]]
BARS = INTRO + SEC_A + SEC_A2 + SEC_B + SEC_A3 + CODA
N_BARS = len(BARS)

# ------------------------------------------------------------------ mélodies ----------------------------------------
# Notes MIDI : D4=62 E4=64 F#4=66 G4=67 A4=69 B4=71 C#5=73 D5=74 E5=76 F#5=78 G5=79 A5=81 B5=83.
# Une mesure = [(hauteur ou None pour un silence, durée en temps)].
MEL_INTRO = [[(81, 2), (78, 2)], [(83, 2), (79, 2)], [(81, 2), (76, 1), (78, 1)], [(76, 3), (None, 1)]]
MEL_A = [
    [(78, 2), (76, 1), (74, 1)],
    [(76, 3), (69, 1)],
    [(74, 1.5), (73, 0.5), (71, 1), (74, 1)],
    [(71, 2), (69, 1), (67, 1)],
    [(69, 1.5), (74, 0.5), (78, 2)],
    [(79, 1.5), (78, 0.5), (76, 1), (74, 1)],
    [(76, 2), (74, 1), (71, 1)],
    [(73, 3), (69, 1)],
]
MEL_A2 = [
    [(78, 2), (76, 1), (74, 1)],
    [(76, 2), (78, 1), (76, 1)],
    [(74, 1.5), (73, 0.5), (71, 1), (78, 1)],
    [(79, 2), (78, 1), (76, 1)],
    [(78, 1.5), (81, 0.5), (81, 1), (78, 1)],
    [(79, 1), (83, 1), (81, 1), (79, 1)],
    [(78, 1), (76, 1), (76, 1), (73, 1)],
    [(74, 4)],
]
MEL_B = [
    [(66, 1), (71, 1), (73, 1), (74, 1)],
    [(76, 2), (74, 1), (71, 1)],
    [(69, 2), (66, 1), (69, 1)],
    [(73, 2), (71, 1), (69, 1)],
    [(71, 1), (74, 1), (78, 1), (76, 1)],
    [(74, 2), (71, 1), (67, 1)],
    [(67, 1), (71, 1), (76, 1), (74, 1)],
    [(73, 3), (None, 1)],
]
MEL_A3 = [
    [(74, 1), (79, 1), (83, 1), (81, 1)],
    [(81, 2), (76, 1), (73, 1)],
    [(78, 1.5), (76, 0.5), (73, 1), (69, 1)],
    [(71, 2), (74, 1), (78, 1)],
    [(79, 1.5), (78, 0.5), (76, 1), (74, 1)],
    [(76, 2), (81, 1), (79, 1)],
    [(78, 2), (74, 1), (71, 1)],
    [(69, 2), (73, 1), (76, 1)],
]
MEL_CODA = [[(78, 4)], [(81, 2), (78, 2)], [(79, 2), (76, 2)], [(74, 2), (73, 2)]]


def mtof(m: float) -> float:
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


def voicing(pcs, lo, hi, n):
    """Les notes de l'accord entre lo et hi, au plus n, réparties autour du centre."""
    notes = [m for m in range(lo, hi + 1) if m % 12 in pcs]
    if len(notes) <= n:
        return notes
    idx = np.linspace(0, len(notes) - 1, n).round().astype(int)
    return [notes[i] for i in idx]


# ------------------------------------------------------------------ instruments -------------------------------------

def _t(n):
    return np.arange(n) / SR


def _adsr(n, dur, att, rel):
    t = _t(n)
    env = np.minimum(1.0, t / max(att, 1e-4))
    off = t > dur
    env[off] *= np.exp(-(t[off] - dur) / max(rel, 1e-4))
    return env


def _vib(t, rate, depth, delay=0.0):
    ramp = np.clip((t - delay) / 0.4, 0.0, 1.0)
    return depth * ramp * np.sin(2 * np.pi * rate * t + RNG.uniform(0, 6.28))


def _osc(f, t, partials, vib=None):
    """Somme de partiels (rapport, amplitude) ; `vib` : écart de fréquence relatif dans le temps."""
    phase_base = 2 * np.pi * f * (t if vib is None else np.cumsum(1.0 + vib) / SR)
    out = np.zeros_like(t)
    for r, a in partials:
        if f * r < SR * 0.45:
            out += a * np.sin(phase_base * r + RNG.uniform(0, 6.28))
    return out


def piano(f, dur, vel):
    n = int((dur + 1.6) * SR)
    t = _t(n)
    out = np.zeros(n)
    B = 0.00035
    for k in range(1, 11):
        fk = k * f * np.sqrt(1 + B * k * k)
        if fk > SR * 0.45:
            break
        tau = (2.6 if f < 300 else 1.8) / (1 + 0.45 * k)
        out += (1.0 / k ** 1.4) * np.exp(-t / tau) * np.sin(2 * np.pi * fk * t + RNG.uniform(0, 6.28))
    hammer = RNG.normal(0, 1, n) * np.exp(-t / 0.004) * 0.05
    out += np.convolve(hammer, np.ones(8) / 8, mode="same")
    return vel * out * _adsr(n, dur, 0.003, 0.35)


def pad(f, dur, vel):
    """Cordes : trois scies désaccordées, attaque lente."""
    n = int((dur + 1.2) * SR)
    t = _t(n)
    out = np.zeros(n)
    nh = 14
    parts = [(k, (1.0 / k) * np.exp(-k / 5.0)) for k in range(1, nh + 1)]
    for cents in (-7.0, 0.0, 7.0):
        fc = f * 2 ** (cents / 1200)
        out += _osc(fc, t, parts, _vib(t, 4.6 + RNG.uniform(-0.3, 0.3), 0.0018, 0.2))
    return vel * out / 3.0 * _adsr(n, dur, 0.55, 0.9)


def cello(f, dur, vel):
    n = int((dur + 0.8) * SR)
    t = _t(n)
    parts = [(k, (1.0 / k) * np.exp(-k / 3.0)) for k in range(1, 10)]
    return vel * _osc(f, t, parts, _vib(t, 4.8, 0.0025, 0.25)) * _adsr(n, dur, 0.18, 0.4)


def flute(f, dur, vel):
    n = int((dur + 0.5) * SR)
    t = _t(n)
    out = _osc(f, t, [(1, 1.0), (2, 0.22), (3, 0.07), (4, 0.025)], _vib(t, 5.0, 0.004, 0.25))
    breath = np.convolve(RNG.normal(0, 1, n), np.ones(12) / 12, mode="same") * 0.05
    env = _adsr(n, dur, 0.07, 0.16)
    return vel * (out + breath) * env


def clarinet(f, dur, vel):
    n = int((dur + 0.5) * SR)
    t = _t(n)
    parts = [(1, 1.0), (3, 0.42), (5, 0.22), (7, 0.11), (9, 0.05), (2, 0.04), (4, 0.03)]
    return vel * _osc(f, t, parts, _vib(t, 4.8, 0.0025, 0.35)) * _adsr(n, dur, 0.05, 0.14)


def harp(f, vel):
    n = int(3.0 * SR)
    t = _t(n)
    out = np.zeros(n)
    for k in range(1, 7):
        tau = 1.7 * (220.0 / f) ** 0.35 / k ** 0.6
        out += (1.0 / k ** 2) * np.exp(-t / tau) * np.sin(2 * np.pi * k * f * t + RNG.uniform(0, 6.28))
    return vel * out * np.minimum(1.0, t / 0.002)


def marimba(f, vel):
    n = int(1.6 * SR)
    t = _t(n)
    s = (400.0 / f) ** 0.3
    parts = [(1.0, 1.0, 0.75), (3.93, 0.3, 0.18), (9.2, 0.1, 0.05)]
    out = np.zeros(n)
    for r, a, tau in parts:
        if f * r < SR * 0.45:
            out += a * np.exp(-t / (tau * s)) * np.sin(2 * np.pi * f * r * t)
    return vel * out * np.minimum(1.0, t / 0.001)


# ------------------------------------------------------------------ arrangement -------------------------------------

L = int(round(N_BARS * BAR * SR))
TAIL = int(4.0 * SR)
mix = np.zeros((L + TAIL, 2))


def put(sig, t0, pan, gain):
    """Pose un son à t0 (s), panoramique -1..1, avec un léger flottement humain."""
    i = int(round((t0 + RNG.normal(0, 0.006)) * SR))
    i = max(i, 0)
    j = min(i + len(sig), len(mix))
    sig = sig[: j - i] * gain
    lg = np.sqrt(0.5 * (1 - pan))
    rg = np.sqrt(0.5 * (1 + pan))
    mix[i:j, 0] += sig * lg
    mix[i:j, 1] += sig * rg


def section_of(bar):
    if bar < 4:
        return "intro"
    if bar < 12:
        return "A"
    if bar < 20:
        return "A2"
    if bar < 28:
        return "B"
    if bar < 36:
        return "A3"
    return "coda"


def melody(lines, start_bar, synth, pan, gain, transpose=0):
    for b, line in enumerate(lines):
        t = (start_bar + b) * BAR
        for pitch, beats in line:
            if pitch is not None:
                d = beats * BEAT
                v = RNG.uniform(0.85, 1.0)
                put(synth(mtof(pitch + transpose), d * 0.95, v), t, pan, gain)
            t += beats * BEAT


# Mélodies : piano (intro, A, coda), flûte (A'), clarinette (B), flûte + piano à l'octave (A'').
melody(MEL_INTRO, 0, piano, 0.15, 0.32)
melody(MEL_A, 4, piano, 0.1, 0.42)
melody(MEL_A2, 12, flute, -0.15, 0.30)
melody(MEL_B, 20, clarinet, -0.2, 0.30)
melody(MEL_A3, 28, flute, -0.15, 0.30)
melody(MEL_A3, 28, piano, 0.15, 0.22, -12)
melody(MEL_CODA, 36, piano, 0.1, 0.36)

for bar, segs in enumerate(BARS):
    sec = section_of(bar)
    t = bar * BAR
    for name, beats in segs:
        bass, pcs = CHORDS[name]
        d = beats * BEAT
        # Cordes tenues (douces dans l'intro et la coda, pleines dans A'').
        pad_gain = {"intro": 0.10, "A": 0.13, "A2": 0.14, "B": 0.15, "A3": 0.19, "coda": 0.11}[sec]
        for m in voicing(pcs, 55, 72, 4):
            put(pad(mtof(m), d, 1.0), t, RNG.uniform(-0.6, 0.6), pad_gain / 2)
        # Basse au violoncelle, en blanches (pas dans l'intro).
        if sec != "intro":
            for k in range(int(beats // 2)):
                put(cello(mtof(bass), 2 * BEAT * 0.95, 1.0), t + k * 2 * BEAT, -0.05, 0.16)
        # Harpe en croches ; plus légère dans B, où le marimba arpège.
        tones = voicing(pcs, 50, 76, 6)
        pattern = [tones[0], tones[min(2, len(tones) - 1)], tones[min(3, len(tones) - 1)], tones[-1],
                   tones[min(3, len(tones) - 1)], tones[min(2, len(tones) - 1)], tones[1], tones[min(2, len(tones) - 1)]]
        harp_gain = {"intro": 0.20, "A": 0.17, "A2": 0.17, "B": 0.09, "A3": 0.16, "coda": 0.18}[sec]
        for e in range(int(beats * 2)):
            put(harp(mtof(pattern[e % 8]), RNG.uniform(0.75, 1.0)), t + e * BEAT / 2, 0.45, harp_gain)
        if sec == "B" or (sec == "A3" and bar % 2 == 1):
            mtones = voicing(pcs, 62, 86, 5)
            for e in range(int(beats * 2)):
                if e % 2 == 0 or RNG.random() < 0.5:
                    put(marimba(mtof(mtones[(e * 2) % len(mtones)]), RNG.uniform(0.6, 0.9)), t + e * BEAT / 2, -0.45, 0.13)
        t += d

# Boucle sans raccord : ce qui dépasse la fin retombe au début.
dry = mix[:L].copy()
dry[:TAIL] += mix[L:L + TAIL]

# ------------------------------------------------------------------ salle -------------------------------------------
# Réverbération : bruit décroissant (RT60 ~ 2 s), un peu adouci dans les aigus, différent à gauche et à droite ;
# convolution circulaire (la queue de la fin retombe aussi sur le début).
ir_n = int(2.6 * SR)
ti = _t(ir_n)
wet = np.zeros_like(dry)
for ch in range(2):
    ir = RNG.normal(0, 1, ir_n) * np.exp(-ti / 0.32)
    ir = np.convolve(ir, np.ones(6) / 6, mode="same")
    ir[: int(0.012 * SR)] = 0.0  # pré-délai
    ir /= np.sqrt(np.sum(ir ** 2))
    H = np.fft.rfft(np.pad(ir, (0, L - ir_n)))
    wet[:, ch] = np.fft.irfft(np.fft.rfft(dry[:, ch]) * H, n=L)
out = 0.78 * dry + 0.42 * wet

# Niveau : crête à -1 dBFS, compression douce des pointes.
out /= np.max(np.abs(out)) / 0.89
out = np.tanh(out * 1.1) / np.tanh(1.1)

if __name__ == "__main__":
    dst = sys.argv[1] if len(sys.argv) > 1 else "menu.ogg"
    data = out.astype(np.float32)
    if "--wav" in sys.argv:
        sf.write(sys.argv[sys.argv.index("--wav") + 1], data, SR)
    # Par blocs : l'encodeur Vorbis de libsndfile plante sur une seule grosse écriture.
    with sf.SoundFile(dst, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(data), 32768):
            f.write(data[i:i + 32768])
    print(f"{dst} : {L / SR:.1f} s, {N_BARS} mesures à {BPM:g} BPM, crête {np.max(np.abs(out)):.3f}, "
          f"raccord de boucle {np.max(np.abs(out[0] - out[-1])):.4f}")
