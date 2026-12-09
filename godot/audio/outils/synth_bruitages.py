#!/usr/bin/env python3
"""Bruitages des gestes du jeu, synthétisés à partir de bruit et de sinusoïdes amorties (aucun enregistrement
extérieur), comme la page et la plume. Plusieurs variantes par son (graine propre) ; le jeu en tire une au hasard.

- eventail : un éventail de cartes qui s'ouvre (une rafale de petits claquements de carton qui traverse l'espace) ;
- carte : une carte retournée (souffle bref qui monte, puis un claquement sec) ;
- arroser : un arrosoir (ruissellement filtré et petites bulles) ;
- tailler : un coup de sécateur (deux claquements métalliques et un frottement) ;
- semer : des graines jetées sur la terre (une pluie de petits grains, quelques chocs mats) ;
- recolter : une cueillette (un « pop » grave et un froissement de feuilles) ;
- pailler : de la paille qu'on étale (craquements secs et froissements) ;
- arracher : une plante arrachée (déchirement grave de racines, terre qui retombe) ;
- tampon : une inscription tamponnée (choc mat et claquement du papier) ;
- pieces : des pièces qui tintent (partiels inharmoniques amortis) ;
- clic : un clic de bois, pour les boutons.

Usage : python synth_bruitages.py <dossier de sortie> [nom ...]   (par défaut : tous)
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

from synth_page import SR, colored_noise, svf_bandpass, place

PEAK_DB = -12.0


def env_ad(n, a, d):
    """Enveloppe attaque (s) puis déclin exponentiel (constante de temps d, s)."""
    t = np.arange(n) / SR
    return np.minimum(t / max(a, 1e-4), 1.0) * np.exp(-np.maximum(t - a, 0) / max(d, 1e-4))


def bp_noise(rng, dur, f0, f1, q, slope=0.0):
    n = int(round(dur * SR))
    return svf_bandpass(colored_noise(rng, n, slope), np.linspace(f0, f1, n), q)


def click(rng, ms, fc, q=2.0):
    n = max(int(ms / 1000 * SR), 8)
    return bp_noise(rng, n / SR, fc, fc, q) * np.hanning(n)


def damped(freqs, decays, dur, amps=None, rng=None):
    n = int(round(dur * SR))
    t = np.arange(n) / SR
    out = np.zeros(n)
    for k, (f, d) in enumerate(zip(freqs, decays)):
        ph = rng.uniform(0, 2 * np.pi) if rng is not None else 0.0
        out += (amps[k] if amps else 1.0) * np.sin(2 * np.pi * f * t + ph) * np.exp(-t / d)
    return out


def canvas(dur):
    return np.zeros((int(round(dur * SR)), 2))


def at(out, sig, t, pan, gain=1.0):
    place(out, sig * gain, int(t * SR), pan)


# ------------------------------------------------------------------ les sons --------------------------------------

def eventail(rng):
    out = canvas(0.8)
    k = rng.integers(9, 13)
    for i in range(k):
        t = 0.03 + i * rng.uniform(0.032, 0.045)
        g = click(rng, rng.uniform(14, 24), rng.uniform(2200, 4200), 1.6) * (0.6 + 0.4 * rng.random())
        at(out, g, t, -0.6 + 1.2 * i / max(k - 1, 1), 1.0)
        at(out, bp_noise(rng, 0.03, 900, 1400, 1.2) * np.hanning(int(round(0.03 * SR))), t, -0.6 + 1.2 * i / max(k - 1, 1), 0.25)
    return out


def carte(rng):
    out = canvas(0.45)
    n = int(round(0.14 * SR))
    whoosh = bp_noise(rng, 0.14, 500, 2600, 1.4, -0.5) * np.sin(np.linspace(0, np.pi, n)) ** 2
    at(out, whoosh, 0.0, -0.2, 0.6)
    at(out, click(rng, 6, 3200, 1.2), 0.14, 0.1, 1.0)
    at(out, bp_noise(rng, 0.05, 300, 200, 1.0) * env_ad(int(round(0.05 * SR)), 0.002, 0.012), 0.142, 0.0, 0.5)
    return out


def arroser(rng):
    dur = rng.uniform(1.1, 1.4)
    out = canvas(dur + 0.2)
    n = int(round(dur * SR))
    t = np.arange(n) / SR
    body = bp_noise(rng, dur, 1400, 1100, 0.9, -0.3) * np.minimum(t / 0.12, 1) * np.minimum((dur - t) / 0.25, 1)
    body *= 1 + 0.35 * np.sin(2 * np.pi * rng.uniform(5, 8) * t)
    at(out, body, 0.0, -0.1, 0.5)
    for _ in range(rng.integers(14, 22)):
        f0 = rng.uniform(350, 900)
        d = rng.uniform(0.02, 0.05)
        m = int(d * SR)
        tt = np.arange(m) / SR
        bub = np.sin(2 * np.pi * (f0 * tt + 0.5 * f0 * 3 * tt ** 2 / d)) * np.exp(-tt / (d / 3))
        at(out, bub, rng.uniform(0.08, dur - 0.05), rng.uniform(-0.5, 0.5), 0.18)
    return out


def tailler(rng):
    out = canvas(0.35)
    for k, t in enumerate([0.0, rng.uniform(0.05, 0.08)]):
        f = rng.uniform(1900, 2400) * (1 if k == 0 else 1.12)
        ring = damped([f, f * 1.73, f * 2.61, f * 3.9], [0.03, 0.02, 0.014, 0.01], 0.12, [1, 0.6, 0.45, 0.3], rng)
        at(out, ring, t, 0.1, 0.7 if k == 0 else 0.45)
        at(out, click(rng, 3, 5000, 1.5), t, 0.1, 0.8)
    scrape = bp_noise(rng, 0.05, 3000, 5000, 2.0) * np.hanning(int(round(0.05 * SR)))
    at(out, scrape, 0.02, 0.0, 0.3)
    return out


def semer(rng):
    out = canvas(0.9)
    for _ in range(rng.integers(28, 40)):
        t = 0.05 + rng.beta(1.3, 3.0) * 0.7
        at(out, click(rng, rng.uniform(1.5, 3.5), rng.uniform(3000, 6500), 2.5), t, rng.uniform(-0.6, 0.6), rng.uniform(0.25, 0.7))
    for _ in range(4):
        thump = bp_noise(rng, 0.04, 220, 160, 1.0) * env_ad(int(round(0.04 * SR)), 0.002, 0.01)
        at(out, thump, rng.uniform(0.1, 0.6), rng.uniform(-0.3, 0.3), 0.35)
    return out


def recolter(rng):
    out = canvas(0.6)
    pop = bp_noise(rng, 0.06, 420, 260, 1.5) * env_ad(int(round(0.06 * SR)), 0.001, 0.012)
    at(out, pop, 0.0, 0.0, 1.0)
    at(out, click(rng, 4, 2400), 0.0, 0.0, 0.15)
    n = int(round(0.35 * SR))
    rustle = bp_noise(rng, 0.35, 2500, 4500, 1.0) * np.sin(np.linspace(0, np.pi, n)) ** 2
    rustle *= 0.6 + 0.4 * (rng.random(n) > 0.97).astype(float).cumsum() % 2
    at(out, rustle, 0.06, rng.uniform(-0.3, 0.3), 0.15)
    return out


def pailler(rng):
    dur = rng.uniform(0.6, 0.8)
    out = canvas(dur + 0.1)
    n = int(round(dur * SR))
    bed = bp_noise(rng, dur, 1800, 2600, 0.8) * np.sin(np.linspace(0, np.pi, n))
    at(out, bed, 0.0, 0.0, 0.3)
    for _ in range(rng.integers(30, 45)):
        at(out, click(rng, rng.uniform(2, 6), rng.uniform(1500, 4000), 1.2), rng.uniform(0, dur), rng.uniform(-0.5, 0.5), rng.uniform(0.2, 0.55))
    return out


def arracher(rng):
    out = canvas(0.9)
    n = int(round(0.35 * SR))
    tear = bp_noise(rng, 0.35, 180, 420, 1.2, -0.6) * env_ad(n, 0.05, 0.12)
    crack = (rng.random(n) > 0.985) * rng.normal(0, 1, n)
    tear += svf_bandpass(crack, np.full(n, 900.0), 1.5) * 0.6
    at(out, tear, 0.0, 0.0, 1.0)
    for _ in range(rng.integers(16, 24)):
        at(out, click(rng, rng.uniform(2, 4), rng.uniform(800, 2000), 1.5), rng.uniform(0.3, 0.8), rng.uniform(-0.4, 0.4), rng.uniform(0.05, 0.15))
    return out


def tampon(rng):
    out = canvas(0.4)
    n = int(round(0.12 * SR))
    t = np.arange(n) / SR
    thump = np.sin(2 * np.pi * (rng.uniform(95, 120) * t)) * np.exp(-t / 0.035)
    at(out, thump, 0.0, 0.0, 1.0)
    at(out, bp_noise(rng, 0.03, 1600, 900, 1.0) * env_ad(int(round(0.03 * SR)), 0.001, 0.008), 0.0, 0.0, 0.2)
    return out


def pieces(rng):
    out = canvas(0.8)
    for k in range(rng.integers(3, 6)):
        f = rng.uniform(3000, 4200)
        ring = damped([f, f * 1.47, f * 2.09, f * 2.76], [0.12, 0.08, 0.05, 0.03], 0.3, [1, 0.7, 0.5, 0.3], rng)
        at(out, ring, k * rng.uniform(0.05, 0.09) + rng.uniform(0, 0.02), rng.uniform(-0.4, 0.4), rng.uniform(0.35, 0.6))
    return out


def clic(rng):
    out = canvas(0.12)
    f = rng.uniform(1500, 2000)
    at(out, damped([f, f * 2.3], [0.008, 0.004], 0.05, [1, 0.4], rng), 0.0, 0.0, 0.8)
    at(out, click(rng, 2, 4000), 0.0, 0.0, 0.4)
    return out


SOUNDS = {"eventail": (eventail, 4), "carte": (carte, 4), "arroser": (arroser, 3), "tailler": (tailler, 4),
          "semer": (semer, 3), "recolter": (recolter, 3), "pailler": (pailler, 3), "arracher": (arracher, 3),
          "tampon": (tampon, 3), "pieces": (pieces, 3), "clic": (clic, 4)}


def finish(out: np.ndarray) -> np.ndarray:
    fade = min(int(round(0.02 * SR)), len(out))
    out[-fade:] *= np.linspace(1, 0, fade)[:, None]
    out /= np.max(np.abs(out)) / 10 ** (PEAK_DB / 20)
    return out.astype(np.float32)


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    names = sys.argv[2:] or list(SOUNDS)
    dst.mkdir(parents=True, exist_ok=True)
    for name in names:
        fn, k = SOUNDS[name]
        for v in range(1, k + 1):
            rng = np.random.default_rng(20261210 * 1000 + sum(map(ord, name)) * 10 + v)
            out = finish(fn(rng))
            sf.write(dst / f"{name}_{v:02d}.ogg", out, SR, format="OGG", subtype="VORBIS")
        print(f"{name} : {k} variantes", flush=True)
