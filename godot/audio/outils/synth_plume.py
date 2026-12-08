#!/usr/bin/env python3
"""Bruitage d'un objectif coché au carnet : une plume qui trace une coche sur le papier.

Synthèse à partir de bruit (aucun enregistrement extérieur), en deux traits :
- le petit trait qui descend (60 à 90 ms), puis une pause de plume levée à peine (15 à 30 ms) ;
- le grand trait qui remonte (130 à 200 ms), plus appuyé au départ et qui s'allège.

Chaque trait est un grattement : bruit filtré en passe-bande aigu (3 à 6 kHz), modulé par des accrocs secs de la
pointe sur le grain du papier (adhérence et glissement, 120 à 260 accrocs par seconde, irréguliers). Crête -14 dBFS.

Usage : python synth_plume.py <dossier de sortie> [nombre de variantes, 4 par défaut]
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

from synth_page import SR, colored_noise, svf_bandpass


def stroke(rng, dur, f0, f1, weight):
    n = int(dur * SR)
    t = np.arange(n) / n
    env = np.minimum(1.0, t * 12.0) * (1.0 - t) ** weight
    fc = f0 + (f1 - f0) * t
    hiss = svf_bandpass(colored_noise(rng, n, 0.2), fc, 2.5)
    # Les accrocs de la pointe : impulsions irrégulières, lissées sur 1 ms.
    rate = rng.uniform(120, 260)
    picks = (rng.random(n) < rate / SR).astype(float) * rng.uniform(0.4, 1.0, n)
    picks = np.convolve(picks, np.hanning(int(0.001 * SR)), mode="same")
    return (hiss * (0.55 + 0.9 * picks)) * env


def variant(seed):
    rng = np.random.default_rng(20261208 + seed)
    a = stroke(rng, rng.uniform(0.06, 0.09), rng.uniform(4200, 5200), rng.uniform(3400, 4000), 0.8)
    gap = np.zeros(int(rng.uniform(0.015, 0.03) * SR))
    b = stroke(rng, rng.uniform(0.13, 0.20), rng.uniform(3200, 3800), rng.uniform(5200, 6200), 1.6)
    mono = np.concatenate([np.zeros(int(0.01 * SR)), a, gap, b, np.zeros(int(0.06 * SR))])
    pan = np.concatenate([np.full(int(0.01 * SR) + len(a) + len(gap), -0.15), np.linspace(-0.15, 0.25, len(b)), np.full(int(0.06 * SR), 0.25)])
    out = np.stack([mono * np.sqrt(0.5 * (1 - pan)), mono * np.sqrt(0.5 * (1 + pan))], axis=1)
    out *= 10 ** (-14.0 / 20.0) / np.max(np.abs(out))
    return out.astype(np.float32), len(out) / SR


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    count = int(sys.argv[2]) if len(sys.argv) > 2 else 4
    dst.mkdir(parents=True, exist_ok=True)
    for k in range(count):
        x, dur = variant(k)
        p = dst / f"plume_{k + 1:02d}.ogg"
        with sf.SoundFile(p, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
            f.write(x)
        print(f"{p.name} : {dur:.2f} s")
