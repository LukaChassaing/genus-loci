#!/usr/bin/env python3
"""L'échantillonneur des musiques du jeu (repris de `compose_menu.py`, qui garde sa propre copie pour que le rendu
du menu reste reproductible) : un instrument = des échantillons nommés par note et nuance, joués transposés au plus
proche (rééchantillonnage), avec enveloppes d'attaque et de relâchement. Les instruments sont créés à la demande
(`inst("FLUTE")`) : charger une banque lit toutes ses crêtes.

Banques : Salamander Grand Piano V3 (Alexander Holm, CC-BY 3.0), VSCO 2 Community Edition (Versilian Studios, CC0) ;
`telecharger_echantillons.sh` les récupère.
"""
import os
import re
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

SR = 44100
RNG = np.random.default_rng(20261208)


def mtof(m: float) -> float:
    return 440.0 * 2.0 ** ((m - 69) / 12.0)


def voicing(pcs, lo, hi, n):
    """Les notes de l'accord entre lo et hi, au plus n, réparties autour du centre."""
    notes = [m for m in range(lo, hi + 1) if m % 12 in pcs]
    if len(notes) <= n:
        return notes
    idx = np.linspace(0, len(notes) - 1, n).round().astype(int)
    return [notes[i] for i in idx]



# ------------------------------------------------------------------ échantillonneur ---------------------------------

def _samples_dir() -> Path:
    if "--echantillons" in sys.argv:
        return Path(sys.argv[sys.argv.index("--echantillons") + 1])
    return Path(os.environ.get("DENDRO_ECHANTILLONS", Path.home() / ".cache/dendrologia/samples"))


SAMPLES = _samples_dir()
VSCO = SAMPLES / "VSCO-2-CE"
SALAMANDER = SAMPLES / "SalamanderGrandPiano" / "Samples"

NOTE_NAMES = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
NOTE_RE = re.compile(r"(?:^|_)([A-G])(#?)(\d)(?=v\d|_|\.)")
DYNAMICS = {"pp": 1, "p": 2, "mp": 3, "mf": 4, "f": 5, "ff": 6, "soft": 2, "loud": 5}


class Sampler:
    """Un instrument : des échantillons nommés par note (et nuance), joués transposés au plus proche.

    `octave` : décalage de nommage (VSCO nomme do central « C3 » : +12 ; la harpe VSCO et Salamander « C4 » : 0),
    vérifié sur la hauteur mesurée des échantillons. `sustained` : instrument tenu (bouclé si la note dépasse
    l'échantillon, coupé au relâchement) ; sinon il résonne librement (harpe, marimba) ou s'étouffe (piano).
    """

    def __init__(self, folder: Path, octave: int, sustained: bool, release: float, attack: float = 0.0,
                 even_layers: bool = False):
        self.sustained = sustained
        self.release = release
        self.attack = attack
        self.zones = []
        for p in sorted(folder.iterdir()):
            if p.suffix.lower() not in (".wav", ".flac"):
                continue
            m = NOTE_RE.search(p.name)
            if not m:
                continue
            root = 12 * (int(m.group(3)) + 1) + NOTE_NAMES[m.group(1)] + (1 if m.group(2) else 0) + octave
            rest = p.name[m.end():]
            vm = re.search(r"v(\d+)", rest)
            dm = re.search(r"_(pp|mp|mf|ff|p|f|soft|loud)(?=[_.])", p.name)
            layer = int(vm.group(1)) if vm else (DYNAMICS[dm.group(1)] if dm else 1)
            self.zones.append((root, layer, p))
        if not self.zones:
            raise SystemExit(f"aucun échantillon dans {folder} : lancer telecharger_echantillons.sh")
        self.cache = {}
        peak = {p: float(np.max(np.abs(sf.read(p, dtype="float32")[0]))) for _, _, p in self.zones}
        top = max(peak.values())
        # `even_layers` : chaque couche de nuance ramenée à la même crête (la nuance passe alors par le gain, la couche
        # ne change que le timbre) ; sinon les couches gardent leur écart naturel.
        self.norm = {}
        for layer in {z[1] for z in self.zones}:
            lt = max(peak[p] for _, l, p in self.zones if l == layer)
            self.norm[layer] = 1.0 / (lt if even_layers else top)

    def _load(self, p: Path):
        if p not in self.cache:
            x, sr = sf.read(p, dtype="float32", always_2d=True)
            if x.shape[1] == 1:
                x = np.repeat(x, 2, axis=1)
            x = x[:, :2]
            env = np.max(np.abs(x), axis=1)
            start = int(np.argmax(env > np.max(env) * 0.004))  # le silence avant l'attaque (-48 dB)
            self.cache[p] = (x[max(start - 32, 0):], sr)
        return self.cache[p]

    def _pick(self, midi: int, vel: float):
        best = min(abs(r - midi) for r, _, _ in self.zones)
        near = [z for z in self.zones if abs(z[0] - midi) == best]
        root = min({z[0] for z in near}, key=lambda r: (abs(r - midi), r < midi))
        near = [z for z in near if z[0] == root]
        layers = sorted({z[1] for z in near})
        want = layers[int(round(np.clip(vel, 0.0, 1.0) * (len(layers) - 1)))]
        choices = [z for z in near if z[1] == want]
        return choices[RNG.integers(len(choices))]

    @staticmethod
    def _extend(x: np.ndarray, need: int) -> np.ndarray:
        """Note plus longue que l'échantillon : on reboucle le corps du son en fondu enchaîné."""
        a, b = int(len(x) * 0.35), int(len(x) * 0.85)
        xf = min(int(0.25 * SR), (b - a) // 3)
        out = x[:b]
        seg = x[a:b]
        w = np.linspace(0.0, 1.0, xf)[:, None]
        while len(out) < need:
            head = out[:-xf]
            blend = out[-xf:] * np.sqrt(1 - w) + seg[:xf] * np.sqrt(w)
            out = np.concatenate([head, blend, seg[xf:]])
        return out

    def note(self, midi: float, dur: float, vel: float, ring: float = 0.0, attack: float | None = None):
        root, layer, path = self._pick(int(round(midi)), vel)
        x, sr = self._load(path)
        ratio = 2.0 ** ((midi - root) / 12.0) * sr / SR
        tail = ring if ring > 0 else 5.0 * self.release
        n = int((dur + tail) * SR)
        if self.sustained and n * ratio > len(x) - 2:
            x = self._extend(x, int(n * ratio) + 2)
        n = min(n, int((len(x) - 2) / ratio))
        pos = np.arange(n) * ratio
        out = np.empty((n, 2), dtype=np.float32)
        for c in range(2):
            out[:, c] = np.interp(pos, np.arange(len(x)), x[:, c])
        t = np.arange(n) / SR
        env = np.ones(n, dtype=np.float32)
        att = self.attack if attack is None else attack
        if att > 0:
            env *= np.where(t < att, 0.5 - 0.5 * np.cos(np.pi * np.minimum(t / att, 1.0)), 1.0)
        if ring <= 0:
            off = t > dur
            env[off] *= np.exp(-(t[off] - dur) / self.release)
        fade = min(int(0.02 * SR), n)
        env[n - fade:] *= np.linspace(1.0, 0.0, fade)
        return out * env[:, None] * self.norm[layer] * (0.75 + 0.25 * vel)


def vsco(path, **kw):
    return Sampler(VSCO / path, octave=12, **kw)


_DEFS = {
    "PIANO": lambda: Sampler(SALAMANDER, octave=0, sustained=False, release=0.28),
    "VIOLINS": lambda: vsco("Strings/Violin Section/susVib", sustained=True, release=0.55, attack=0.22, even_layers=True),
    "VIOLAS": lambda: vsco("Strings/Viola Section/susvib", sustained=True, release=0.55, attack=0.22, even_layers=True),
    "CELLOS": lambda: vsco("Strings/Cello Section/susvib", sustained=True, release=0.5, attack=0.15, even_layers=True),
    "BASS": lambda: vsco("Strings/Solo Contrabass/SusNV", sustained=True, release=0.5, attack=0.15, even_layers=True),
    "FLUTE": lambda: vsco("Woodwinds/Flute/susvib", sustained=True, release=0.18, attack=0.02),
    "OBOE": lambda: vsco("Woodwinds/Oboe/Vib", sustained=True, release=0.16, attack=0.03),
    "CELLO_SOLO": lambda: vsco("Strings/Cello Section/susvib", sustained=True, release=0.35, attack=0.08),
    "CLARINET": lambda: vsco("Woodwinds/Clarinet/susLong", sustained=True, release=0.16, attack=0.02),
    "HARP": lambda: Sampler(VSCO / "Strings/Harp", octave=0, sustained=False, release=0.5),
    "MARIMBA": lambda: vsco("Percussion/Marimba", sustained=False, release=0.4),
    "GLOCK": lambda: vsco("Percussion/Glock", sustained=False, release=0.6),
}
_LOADED = {}


def inst(name: str) -> "Sampler":
    """L'instrument `name` (PIANO, VIOLINS, VIOLAS, CELLOS, BASS, FLUTE, OBOE, CELLO_SOLO, CLARINET, HARP, MARIMBA,
    GLOCK), chargé une fois."""
    if name not in _LOADED:
        _LOADED[name] = _DEFS[name]()
    return _LOADED[name]
