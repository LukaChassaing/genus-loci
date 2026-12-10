#!/usr/bin/env python3
"""Sons de l'éditeur de génome (labo, onglet Modifier, scène 3D), synthétisés à partir de bruit et de sinusoïdes,
sans enregistrement extérieur, comme les autres bruitages.

- genome_perle : une perle de l'hélice choisie (un tintement de verre, court) ;
- genome_charge : le faisceau qui descend (un souffle filtré qui monte, une note qui glisse vers l'aigu) ;
- genome_eclat : la perle frappée (un accord de cloches de verre, un coup grave, une traîne scintillante) ;
- genome_pousse : la plante modifiée qui repousse (des tintements qui montent sur une gamme pentatonique, une nappe) ;
- genome_chambre : l'ambiance de la chambre, en boucle (une nappe grave qui respire, de l'air) ; ses fréquences font
  un nombre entier de périodes sur la boucle, qui se raccorde sans clic.

Usage : python synth_genome.py <dossier de sortie> [nom ...]   (par défaut : tous)
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

from synth_page import SR, colored_noise, svf_bandpass
from synth_bruitages import env_ad, damped, canvas, at

PEAK_DB = -12.0


def bell(f, dur, rng, decay=1.2):
    """Une cloche de verre : partiels inharmoniques amortis."""
    ratios = [1.0, 2.76, 5.40, 8.93]
    return damped([f * r for r in ratios], [decay, decay * 0.5, decay * 0.25, decay * 0.12], dur, [1.0, 0.45, 0.22, 0.1], rng)


def genome_perle(rng):
    out = canvas(0.5)
    f = rng.uniform(1700, 1900)
    at(out, bell(f, 0.45, rng, 0.18), 0.0, rng.uniform(-0.2, 0.2), 0.8)
    return out


def genome_charge(rng):
    dur = 1.0
    out = canvas(dur + 0.2)
    n = int(dur * SR)
    air = svf_bandpass(colored_noise(rng, n, 0.5), np.geomspace(300, 5000, n), 3.0) * np.linspace(0.1, 1.0, n) ** 2
    t = np.arange(n) / SR
    f = np.geomspace(220, 1320, n)
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = np.sin(ph) * 0.35 * np.linspace(0, 1, n) ** 1.5 + np.sin(ph * 1.5) * 0.12 * np.linspace(0, 1, n) ** 3
    at(out, air * 0.8, 0.0, -0.25)
    at(out, air * 0.8, 0.0, 0.25)
    at(out, tone, 0.0, 0.0)
    return out


def genome_eclat(rng):
    out = canvas(3.2)
    # Un accord de ré majeur, en cloches de verre, légèrement étalé dans le temps et l'espace.
    for k, f in enumerate([587.33, 739.99, 880.0, 1174.66, 1479.98]):
        at(out, bell(f, 3.0, rng, rng.uniform(1.0, 1.6)), k * 0.012, (k - 2) * 0.25, 0.55)
    n = int(1.2 * SR)
    t = np.arange(n) / SR
    boom = np.sin(2 * np.pi * (48 + 30 * np.exp(-t * 12)) * t) * np.exp(-t * 3.5)
    at(out, boom, 0.0, 0.0, 1.0)
    m = int(2.6 * SR)
    shimmer = svf_bandpass(colored_noise(rng, m, 0.0), np.full(m, 7000.0), 1.5) * env_ad(m, 0.02, 0.7)
    at(out, shimmer * 0.5, 0.02, -0.4)
    at(out, shimmer[::-1].copy() * 0.0 + shimmer * 0.5, 0.03, 0.4)
    return out


def genome_pousse(rng):
    out = canvas(5.5)
    scale = [293.66, 329.63, 369.99, 440.0, 493.88]  # ré pentatonique
    t0 = 0.0
    for k in range(26):
        octave = 2 ** (k // 9)
        f = scale[rng.integers(0, len(scale))] * octave * 2
        at(out, bell(f, 1.2, rng, 0.5), t0, rng.uniform(-0.6, 0.6), 0.35 * (0.6 + 0.4 * k / 26))
        t0 += rng.uniform(0.12, 0.22)
    n = int(5.0 * SR)
    t = np.arange(n) / SR
    pad = sum(np.sin(2 * np.pi * f * t) for f in [146.83, 220.0, 293.66]) / 3
    pad *= np.sin(np.pi * np.minimum(t / 5.0, 1.0)) ** 2
    at(out, pad * 0.35, 0.0, 0.0)
    return out


def genome_chambre(rng):
    dur = 24.0
    n = int(dur * SR)
    t = np.arange(n) / SR
    out = np.zeros((n, 2))

    def loop_f(f):
        return round(f * dur) / dur  # un nombre entier de périodes sur la boucle

    for i, (f, a) in enumerate([(73.42, 0.5), (110.0, 0.35), (146.83, 0.3), (220.0, 0.12), (293.66, 0.06)]):
        breath = 0.6 + 0.4 * np.sin(2 * np.pi * t * (1 + i % 3) / dur + rng.uniform(0, 2 * np.pi))
        for side, det in ((0, -0.15), (1, 0.15)):
            out[:, side] += a * breath * np.sin(2 * np.pi * loop_f(f + det) * t + rng.uniform(0, 2 * np.pi))
    # De l'air : un bruit doux, rendu périodique par un fondu enchaîné de la fin sur le début.
    m = n + int(2 * SR)
    for side in (0, 1):
        air = svf_bandpass(colored_noise(rng, m, 1.0), np.full(m, 900.0), 0.8) * 0.08
        x = int(2 * SR)
        body = air[:n].copy()
        body[:x] = body[:x] * np.linspace(0, 1, x) + air[n:n + x] * np.linspace(1, 0, x)
        out[:, side] += body
    return out


SOUNDS = {"genome_perle": genome_perle, "genome_charge": genome_charge, "genome_eclat": genome_eclat,
          "genome_pousse": genome_pousse, "genome_chambre": genome_chambre}


def finish(out: np.ndarray, loop: bool) -> np.ndarray:
    if not loop:
        fade = min(int(round(0.05 * SR)), len(out))
        out[-fade:] *= np.linspace(1, 0, fade)[:, None]
        rise = int(round(0.003 * SR))  # pas de clic à l'attaque
        out[:rise] *= np.linspace(0, 1, rise)[:, None]
    out /= np.max(np.abs(out)) / 10 ** (PEAK_DB / 20)
    return out.astype(np.float32)


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    names = sys.argv[2:] or list(SOUNDS)
    dst.mkdir(parents=True, exist_ok=True)
    for name in names:
        rng = np.random.default_rng(20261210 * 1000 + sum(map(ord, name)))
        out = finish(SOUNDS[name](rng), name == "genome_chambre")
        sf.write(dst / f"{name}.ogg", out, SR, format="OGG", subtype="VORBIS")
        print(name, flush=True)
