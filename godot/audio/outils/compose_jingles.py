#!/usr/bin/env python3
"""Petits motifs musicaux du jeu (« jingles »), joués par l'échantillonneur des musiques (mêmes banques libres :
Salamander Grand Piano, VSCO 2 CE). Chaque motif est une courte liste de notes (instrument, hauteur MIDI, départ et
durée en secondes, nuance, placement), passée dans une petite salle (queue ~1,4 s), crête à −10 dBFS.

- carte_tiree : la carte du concours qui se retourne (glockenspiel et harpe en arpège montant) ;
- medaille : une première place (flûte et violons en arpège, puis l'accord tenu, glockenspiel) ;
- deuxieme : une deuxième place (clarinette qui descend doucement sur l'accord de la harpe) ;
- objectif : une demande ou un objectif accompli (deux notes de marimba) ;
- trait : un trait trouvé, un gène qui s'ouvre (grappe de glockenspiel sur la harpe) ;
- labo : l'arrivée dans un nouveau labo (glissando de harpe, accord des violoncelles, glockenspiel) ;
- semaine : la semaine qui se termine (deux notes de glockenspiel, très douces).

Usage : python compose_jingles.py <dossier de sortie> [nom ...]   (par défaut : tous)
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

import echantillonneur as E

SR = E.SR


def _arp(inst, notes, t0, step, dur, vel, pan):
    return [(inst, m, t0 + k * step, dur, vel, pan) for k, m in enumerate(notes)]


JINGLES = {
    "carte_tiree": _arp("GLOCK", [74, 78, 81, 86], 0.0, 0.085, 0.9, 0.55, 0.15)
    + _arp("HARP", [62, 66, 69, 74], 0.0, 0.085, 1.2, 0.6, -0.15),
    "medaille": _arp("FLUTE", [74, 78, 81], 0.0, 0.16, 0.3, 0.7, 0.2)
    + _arp("VIOLINS", [62, 66, 69], 0.0, 0.16, 0.3, 0.6, -0.2)
    + [("FLUTE", 86, 0.5, 1.6, 0.75, 0.2), ("VIOLINS", 74, 0.5, 1.8, 0.7, -0.2), ("VIOLINS", 78, 0.5, 1.8, 0.6, -0.1),
       ("VIOLAS", 69, 0.5, 1.8, 0.6, 0.0), ("CELLOS", 50, 0.5, 1.9, 0.7, 0.05), ("GLOCK", 86, 0.5, 1.4, 0.6, 0.3)]
    + _arp("HARP", [50, 54, 57, 62, 66, 69, 74], 0.5, 0.05, 1.5, 0.55, -0.3),
    "deuxieme": [("HARP", 55, 0.0, 1.8, 0.5, -0.2), ("HARP", 59, 0.0, 1.8, 0.45, -0.15), ("HARP", 62, 0.0, 1.8, 0.45, -0.1),
                 ("CLARINET", 71, 0.05, 0.45, 0.55, 0.15), ("CLARINET", 67, 0.5, 0.45, 0.5, 0.15),
                 ("CLARINET", 62, 0.95, 1.0, 0.45, 0.15)],
    "objectif": [("MARIMBA", 79, 0.0, 0.5, 0.65, -0.1), ("MARIMBA", 86, 0.12, 0.8, 0.7, 0.1)],
    "trait": _arp("GLOCK", [84, 88, 91, 96], 0.0, 0.06, 0.8, 0.5, 0.2)
    + [("HARP", 60, 0.0, 1.2, 0.5, -0.2), ("HARP", 64, 0.02, 1.2, 0.45, -0.2), ("HARP", 67, 0.04, 1.2, 0.45, -0.2)],
    "labo": _arp("HARP", [48, 52, 55, 60, 64, 67, 72, 76, 79, 84], 0.0, 0.045, 1.6, 0.55, -0.2)
    + [("CELLOS", 48, 0.4, 2.2, 0.6, 0.0), ("VIOLAS", 55, 0.4, 2.2, 0.55, 0.1), ("VIOLINS", 64, 0.4, 2.2, 0.5, 0.15),
       ("GLOCK", 84, 0.45, 1.6, 0.5, 0.3), ("GLOCK", 91, 0.6, 1.4, 0.4, 0.35)],
    "semaine": [("GLOCK", 79, 0.0, 0.9, 0.35, -0.1), ("GLOCK", 84, 0.22, 1.1, 0.35, 0.1)],
}


def room(x: np.ndarray, seed: int = 7) -> np.ndarray:
    """Petite salle : queue diffuse ~1,4 s, ajoutée à 30 %."""
    n = int(1.6 * SR)
    t = np.arange(n) / SR
    out = x.copy()
    rng = np.random.default_rng(seed)
    for ch in range(2):
        ir = rng.normal(0, 1, n) * np.exp(-t / 0.2)
        ir[: int(0.01 * SR)] = 0.0
        ir /= np.sqrt(np.sum(ir ** 2))
        out[:, ch] += 0.3 * np.convolve(x[:, ch], ir)[: len(x)]
    return out


def render(notes) -> np.ndarray:
    end = max(t + d for _, _, t, d, _, _ in notes) + 1.8
    mix = np.zeros((int(end * SR), 2))
    for name, m, t, d, v, pan in notes:
        sig = E.inst(name).note(m, d, v)
        if sig.ndim == 2:
            sig = sig.mean(axis=1)
        i = int(t * SR)
        e = min(i + len(sig), len(mix))
        mix[i:e, 0] += sig[: e - i] * np.sqrt(0.5 * (1 - pan))
        mix[i:e, 1] += sig[: e - i] * np.sqrt(0.5 * (1 + pan))
    mix = room(mix)
    # Fin en fondu, crête à −10 dBFS.
    fade = int(0.4 * SR)
    mix[-fade:] *= np.linspace(1, 0, fade)[:, None]
    mix /= np.max(np.abs(mix)) / 10 ** (-10 / 20)
    return mix.astype(np.float32)


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    names = [a for a in sys.argv[2:] if not a.startswith("--")] or list(JINGLES)
    dst.mkdir(parents=True, exist_ok=True)
    for n in names:
        out = render(JINGLES[n])
        sf.write(dst / f"{n}.ogg", out, SR, format="OGG", subtype="VORBIS")
        print(f"{n}.ogg : {len(out) / SR:.2f} s", flush=True)
