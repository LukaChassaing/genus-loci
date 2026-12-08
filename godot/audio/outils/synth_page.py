#!/usr/bin/env python3
"""Bruitages de passage d'une planche à l'autre : une page qui se tourne.

Synthèse à partir de bruit (aucun enregistrement extérieur), en trois temps :
- le décollement : quelques craquements secs du bord du papier (grains de bruit aigu de 2 à 8 ms) ;
- le glissement : un souffle de papier, bruit filtré en passe-bande dont la fréquence monte puis redescend, modulé par
  un léger battement (la feuille qui fléchit, 14 à 30 Hz), qui traverse l'espace de gauche à droite ;
- la retombée : un « flap » mat et bref (bruit grave filtré, 30 à 60 ms) et deux ou trois froissements.

Chaque variante a sa graine, sa durée (0,55 à 0,85 s) et sa couleur : le jeu en tire une au hasard à chaque passage.

Usage : python synth_page.py <dossier de sortie> [nombre de variantes, 8 par défaut]
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

SR = 44100


def colored_noise(rng, n, slope):
    f = np.fft.rfftfreq(n, 1.0 / SR)
    spec = (rng.normal(size=f.size) + 1j * rng.normal(size=f.size)) * np.power(np.maximum(f, 20.0), slope / 2.0)
    x = np.fft.irfft(spec, n=n)
    return x / (np.std(x) + 1e-12)


def svf_bandpass(x, fc, q):
    out = np.empty_like(x)
    low = band = 0.0
    damp = 1.0 / q
    f = 2.0 * np.sin(np.pi * np.clip(fc, 20.0, SR / 6.0) / SR)
    for i in range(len(x)):
        high = x[i] - low - damp * band
        band += f[i] * high
        low += f[i] * band
        out[i] = band
    return out


def place(out, sig, s, pan):
    e = min(s + len(sig), len(out))
    if e <= s:
        return
    out[s:e, 0] += sig[: e - s] * np.sqrt(0.5 * (1 - pan))
    out[s:e, 1] += sig[: e - s] * np.sqrt(0.5 * (1 + pan))


def grain(rng, ms_lo, ms_hi):
    ln = int(rng.uniform(ms_lo, ms_hi) / 1000.0 * SR)
    g = colored_noise(rng, ln, 0.3) * np.hanning(ln)
    return g - np.concatenate([[0.0], g[:-1]])  # sec, sans grave


def variant(seed):
    rng = np.random.default_rng(20261209 + seed)
    dur = rng.uniform(0.55, 0.85)
    n = int(dur * SR)
    out = np.zeros((n + int(0.1 * SR), 2))
    t = np.arange(n) / SR
    # Le glissement.
    s0, s1 = rng.uniform(0.04, 0.09), dur - rng.uniform(0.10, 0.16)
    u = np.clip((t - s0) / (s1 - s0), 0.0, 1.0)
    env = np.sin(np.pi * u) ** 1.5 * (t >= s0) * (t <= s1)
    peak = rng.uniform(2600, 4200)
    fc = 1100 + (peak - 1100) * np.sin(np.pi * u) ** 0.8
    flutter_hz = rng.uniform(14, 30)
    flutter = 1.0 - 0.35 * (0.5 + 0.5 * np.sin(2 * np.pi * flutter_hz * t + rng.uniform(0, 6))) * np.sin(np.pi * u)
    x = colored_noise(rng, n, -0.4)
    swish = svf_bandpass(x, fc, 0.8) * env * flutter
    swish += 0.25 * svf_bandpass(colored_noise(rng, n, 0.0), np.full(n, 6500.0), 1.2) * env ** 2  # le fil du bord
    pan = -0.5 + 1.0 * u  # la page passe de gauche à droite
    out[:n, 0] += swish * np.sqrt(0.5 * (1 - pan))
    out[:n, 1] += swish * np.sqrt(0.5 * (1 + pan))
    # Le décollement : craquements au début.
    for _ in range(rng.integers(3, 7)):
        place(out[:n], grain(rng, 2, 8) * rng.uniform(0.25, 0.6), int(rng.uniform(0.0, s0 + 0.06) * SR), rng.uniform(-0.7, -0.2))
    # Quelques froissements pendant le passage.
    for _ in range(rng.integers(2, 5)):
        place(out[:n], grain(rng, 3, 10) * rng.uniform(0.1, 0.3), int(rng.uniform(s0, s1) * SR), rng.uniform(-0.4, 0.4))
    # La retombée : un flap mat, et un dernier craquement.
    fl = int(rng.uniform(0.03, 0.06) * SR)
    flap = colored_noise(rng, fl, -1.8)
    flap = np.convolve(flap, np.ones(24) / 24, mode="same") * np.exp(-np.linspace(0, 5, fl))
    flap *= np.minimum(1.0, np.linspace(0, 8, fl))
    place(out, flap / (np.max(np.abs(flap)) + 1e-9) * rng.uniform(0.35, 0.55), int(s1 * SR), rng.uniform(0.2, 0.6))
    place(out, grain(rng, 2, 6) * 0.3, int((s1 + 0.01) * SR), rng.uniform(0.3, 0.7))
    fade = int(0.01 * SR)
    out[:fade] *= np.linspace(0, 1, fade)[:, None]
    out[-fade:] *= np.linspace(1, 0, fade)[:, None]
    out *= 10 ** (-12.0 / 20.0) / np.max(np.abs(out))  # crête -12 dBFS : un geste discret
    return out.astype(np.float32), len(out) / SR


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    count = int(sys.argv[2]) if len(sys.argv) > 2 else 8
    dst.mkdir(parents=True, exist_ok=True)
    for k in range(count):
        x, dur = variant(k)
        p = dst / f"page_{k + 1:02d}.ogg"
        with sf.SoundFile(p, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
            f.write(x)
        rms = 20 * np.log10(np.sqrt(np.mean(x.astype(np.float64) ** 2)))
        print(f"{p.name} : {dur:.2f} s, RMS {rms:.1f} dBFS")
