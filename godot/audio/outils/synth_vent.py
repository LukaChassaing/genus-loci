#!/usr/bin/env python3
"""Bruitages de passage d'une planche à l'autre : un souffle de vent et des feuilles qui bruissent.

Synthèse à partir de bruit (aucun enregistrement extérieur) :
- le vent : un bruit brun-rose passé dans deux filtres passe-bande résonants dont la fréquence et le niveau suivent
  une rafale (montée, sommet, retombée), légèrement décorrélé entre gauche et droite ;
- les feuilles : des milliers de grains très courts (3 à 30 ms) de bruit aigu (1,5 à 9 kHz), plus denses et plus forts
  au sommet de la rafale, chacun placé dans l'espace stéréo ; quelques « froissements » plus longs et plus graves.

Chaque variante a sa graine, sa durée et son mélange vent/feuilles : le jeu en tire une au hasard à chaque passage.

Usage : python synth_vent.py <dossier de sortie> [nombre de variantes, 8 par défaut]
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

SR = 44100


def colored_noise(rng, n, slope):
    """Bruit de pente spectrale `slope` (0 blanc, -1 rose, -2 brun), normalisé."""
    f = np.fft.rfftfreq(n, 1.0 / SR)
    spec = (rng.normal(size=f.size) + 1j * rng.normal(size=f.size)) * np.power(np.maximum(f, 20.0), slope / 2.0)
    x = np.fft.irfft(spec, n=n)
    return x / (np.std(x) + 1e-12)


def svf_bandpass(x, fc, q):
    """Filtre d'état variable (passe-bande), fréquence centrale variable échantillon par échantillon."""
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


def gust(n, rng):
    """Enveloppe d'une rafale : montée douce, sommet bosselé, retombée plus lente."""
    t = np.linspace(0.0, 1.0, n)
    peak = rng.uniform(0.35, 0.55)
    env = np.where(t < peak, np.sin(0.5 * np.pi * t / peak) ** 2, np.clip(np.cos(0.5 * np.pi * np.clip(t - peak, 0.0, None) / (1.0 - peak)), 0.0, 1.0) ** 1.6)
    wob = np.interp(t, np.linspace(0, 1, 9), rng.uniform(0.75, 1.0, 9))
    return env * wob


def lowpass1(x, fc):
    a = np.exp(-2.0 * np.pi * fc / SR)
    y = np.empty_like(x)
    s = 0.0
    for i in range(len(x)):
        s = (1 - a) * x[i] + a * s
        y[i] = s
    return y


def wind(rng, n, env):
    out = np.zeros((n, 2))
    base = rng.uniform(260.0, 420.0)
    for ch in range(2):
        x = colored_noise(rng, n, -1.6)
        fc1 = base * (0.7 + 0.9 * env) * (1.0 + 0.04 * np.sin(np.linspace(0, rng.uniform(6, 14), n)))
        fc2 = base * 2.6 * (0.8 + 0.6 * env)
        y = 0.8 * svf_bandpass(x, fc1, 1.6) + 0.35 * svf_bandpass(x, fc2, 2.4)
        y += 0.25 * lowpass1(x, 120.0)  # le grave du souffle
        out[:, ch] = y * env
    return out


def leaves(rng, n, env, density):
    out = np.zeros((n, 2))
    hi = colored_noise(rng, n, 0.0)
    # Grains : densité proportionnelle à la rafale (au carré : les feuilles ne bruissent qu'au-delà d'un seuil de vent).
    expected = density * (env ** 2) / SR
    starts = np.nonzero(rng.random(n) < expected)[0]
    for s in starts:
        ln = int(rng.uniform(0.003, 0.03) * SR)
        if s + ln >= n:
            continue
        g = hi[s:s + ln] * np.hanning(ln) * rng.uniform(0.2, 1.0) * env[s]
        # Un grain plus sec (aigu) ou plus mat selon la feuille.
        if rng.random() < 0.5:
            g = g - np.concatenate([[0.0], g[:-1]])
        pan = rng.uniform(-0.9, 0.9)
        out[s:s + ln, 0] += g * np.sqrt(0.5 * (1 - pan))
        out[s:s + ln, 1] += g * np.sqrt(0.5 * (1 + pan))
    # Froissements : quelques nappes plus longues de bruit filtré autour de 1,5-3 kHz.
    for _ in range(rng.integers(2, 6)):
        ln = int(rng.uniform(0.15, 0.5) * SR)
        s = int(rng.uniform(0.15, 0.7) * n)
        if s + ln >= n:
            continue
        x = colored_noise(rng, ln, -0.5)
        y = svf_bandpass(x, np.full(ln, rng.uniform(1500, 3200)), 0.9) * np.hanning(ln) * rng.uniform(0.3, 0.6)
        pan = rng.uniform(-0.7, 0.7)
        out[s:s + ln, 0] += y * np.sqrt(0.5 * (1 - pan)) * env[s]
        out[s:s + ln, 1] += y * np.sqrt(0.5 * (1 + pan)) * env[s]
    return out


def variant(seed):
    rng = np.random.default_rng(20261208 + seed)
    dur = rng.uniform(2.4, 3.6)
    n = int(dur * SR)
    env = gust(n, rng)
    w = wind(rng, n, env)
    lv = leaves(rng, n, env, density=rng.uniform(900, 2200))
    w /= np.max(np.abs(w)) + 1e-9
    lv /= np.max(np.abs(lv)) + 1e-9
    mixw = rng.uniform(0.45, 0.8)
    x = mixw * w + (1.0 - mixw) * 0.9 * lv
    fade = int(0.05 * SR)
    x[:fade] *= np.linspace(0, 1, fade)[:, None]
    x[-fade:] *= np.linspace(1, 0, fade)[:, None]
    x *= 10 ** (-6.0 / 20.0) / np.max(np.abs(x))  # crête -6 dBFS : un bruitage discret
    return x.astype(np.float32), dur, mixw


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    count = int(sys.argv[2]) if len(sys.argv) > 2 else 8
    dst.mkdir(parents=True, exist_ok=True)
    for k in range(count):
        x, dur, mixw = variant(k)
        p = dst / f"passage_{k + 1:02d}.ogg"
        with sf.SoundFile(p, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
            for i in range(0, len(x), 32768):
                f.write(x[i:i + 32768])
        rms = 20 * np.log10(np.sqrt(np.mean(x.astype(np.float64) ** 2)))
        print(f"{p.name} : {dur:.2f} s, vent {mixw:.0%}, RMS {rms:.1f} dBFS")
