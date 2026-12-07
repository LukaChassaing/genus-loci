#!/usr/bin/env python3
"""Thème du menu de « Genus Loci : Seed Master » : partition écrite ici, jouée par de vrais instruments échantillonnés.

La partition (ré majeur, 92 BPM, 76 mesures en boucle, ~3 min 18) est écrite plus bas, mesure par mesure. Les notes sont jouées
par un petit échantillonneur (choix de l'échantillon le plus proche en hauteur et en nuance, transposition par
rééchantillonnage, enveloppe de relâchement) à partir de deux banques libres :

- Salamander Grand Piano V3 (Alexander Holm, CC-BY 3.0) : le piano ;
- VSCO 2 Community Edition (Versilian Studios, CC0) : cordes en section, contrebasse, flûte, hautbois, clarinette, harpe,
  marimba, glockenspiel.

Le rendu est circulaire : la queue de la fin retombe sur le début, la boucle n'a pas de raccord.
Les banques ne sont pas dans le dépôt : `telecharger_echantillons.sh` les récupère (environ 1 Go).

Usage (numpy et soundfile, dans un environnement à part) :
    python compose_menu.py sortie.ogg [--wav sortie.wav] [--echantillons DOSSIER]
"""
import os
import re
import sys
from pathlib import Path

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

# Une mesure = [(accord, temps)]. Forme (76 mesures, ~3 min 18) : intro 4, A 8, A' 8, B 8, A'' 8, pont 4, C 8, C' 8,
# B' 8, A''' 8, coda 4.
INTRO = [[("Dmaj9", 4)], [("Gmaj7", 4)], [("Dmaj9", 4)], [("Asus4", 2), ("A", 2)]]
SEC_A = [[("D", 4)], [("A/C#", 4)], [("Bm", 4)], [("G", 4)], [("D/F#", 4)], [("G", 4)], [("Em7", 4)], [("A7", 4)]]
SEC_A2 = [[("D", 4)], [("A/C#", 4)], [("Bm", 4)], [("G", 4)], [("D/F#", 4)], [("G", 4)], [("Em7", 2), ("A7", 2)], [("D", 4)]]
SEC_B = [[("Bm", 4)], [("G", 4)], [("D", 4)], [("A", 4)], [("Bm", 4)], [("G", 4)], [("Em", 4)], [("Asus4", 2), ("A", 2)]]
SEC_A3 = [[("G", 4)], [("A", 4)], [("F#m", 4)], [("Bm", 4)], [("G", 4)], [("A", 4)], [("D/F#", 2), ("G", 2)], [("A", 4)]]
CODA = [[("Gmaj7", 4)], [("D/F#", 4)], [("Em7", 4)], [("Asus4", 2), ("A", 2)]]
PONT = [[("Dmaj9", 4)], [("Gmaj7", 4)], [("Em7", 4)], [("Asus4", 2), ("A", 2)]]
SEC_C = [[("D", 4)], [("G", 4)], [("D/F#", 4)], [("A", 4)], [("Bm", 4)], [("G", 4)], [("Em7", 4)], [("Asus4", 2), ("A", 2)]]
SECTIONS = [("intro", INTRO), ("A", SEC_A), ("A2", SEC_A2), ("B", SEC_B), ("A3", SEC_A3), ("pont", PONT),
            ("C", SEC_C), ("C2", SEC_C), ("B2", SEC_B), ("A4", SEC_A2), ("coda", CODA)]
BARS = [b for _, sec in SECTIONS for b in sec]
N_BARS = len(BARS)
START = {}  # première mesure de chaque section
_n = 0
for _name, _sec in SECTIONS:
    START[_name] = _n
    _n += len(_sec)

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
# Hautbois : contrechant qui entre dès la seconde moitié de A, avant le thème à la flûte.
MEL_OB_A = [[(None, 2), (69, 2)], [(71, 3), (74, 1)], [(71, 2), (67, 2)], [(67, 2), (64, 2)]]
# C : chant pastoral aux violoncelles (la3-si4) ; C' : la flûte répond, puis le double à l'octave.
MEL_C = [
    [(57, 2), (62, 1), (64, 1)],
    [(66, 2), (64, 1), (62, 1)],
    [(64, 1), (62, 1), (57, 2)],
    [(61, 3), (None, 1)],
    [(62, 2), (66, 1), (69, 1)],
    [(71, 2), (69, 1), (67, 1)],
    [(66, 1.5), (64, 0.5), (62, 1), (59, 1)],
    [(62, 2), (61, 2)],
]
MEL_C2_FLUTE = [[(None, 4)], [(None, 2), (78, 1), (81, 1)], [(None, 4)], [(None, 2), (76, 1), (78, 1)]] + \
    [[(p + 12 if p else None, d) for p, d in bar] for bar in MEL_C[4:]]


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


PIANO = Sampler(SALAMANDER, octave=0, sustained=False, release=0.28)
VIOLINS = vsco("Strings/Violin Section/susVib", sustained=True, release=0.55, attack=0.22, even_layers=True)
VIOLAS = vsco("Strings/Viola Section/susvib", sustained=True, release=0.55, attack=0.22, even_layers=True)
CELLOS = vsco("Strings/Cello Section/susvib", sustained=True, release=0.5, attack=0.15, even_layers=True)
BASS = vsco("Strings/Solo Contrabass/SusNV", sustained=True, release=0.5, attack=0.15, even_layers=True)
FLUTE = vsco("Woodwinds/Flute/susvib", sustained=True, release=0.18, attack=0.02)
OBOE = vsco("Woodwinds/Oboe/Vib", sustained=True, release=0.16, attack=0.03)
CELLO_SOLO = vsco("Strings/Cello Section/susvib", sustained=True, release=0.35, attack=0.08)  # violoncelles au chant
CLARINET = vsco("Woodwinds/Clarinet/susLong", sustained=True, release=0.16, attack=0.02)
HARP = Sampler(VSCO / "Strings/Harp", octave=0, sustained=False, release=0.5)
MARIMBA = vsco("Percussion/Marimba", sustained=False, release=0.4)
GLOCK = vsco("Percussion/Glock", sustained=False, release=0.6)

# ------------------------------------------------------------------ arrangement -------------------------------------

L = int(round(N_BARS * BAR * SR))
TAIL = int(8.0 * SR)
mix = np.zeros((L + TAIL, 2))


def swell(t0):
    """Entrée douce : dans l'intro, les notes qui commencent montent de 30 % à 100 % de leur niveau (crescendo sur
    les quatre mesures), pour que le morceau ne démarre pas d'un coup, au lancement comme au retour de la boucle."""
    x = min(max(t0 / (len(INTRO) * BAR), 0.0), 1.0)
    return 0.3 + 0.7 * (x * x * (3 - 2 * x))


def put(sig, t0, pan, gain, jitter=0.008, soft_start=True):
    """Pose un son stéréo à t0 (s), balance -1..1, avec un léger flottement humain."""
    if soft_start:
        gain *= swell(t0)
    i = max(int(round((t0 + RNG.normal(0, jitter)) * SR)), 0)
    j = min(i + len(sig), len(mix))
    lg = min(1.0, 1.0 - pan)
    rg = min(1.0, 1.0 + pan)
    mix[i:j, 0] += sig[: j - i, 0] * gain * lg
    mix[i:j, 1] += sig[: j - i, 1] * gain * rg


def section_of(bar):
    name = SECTIONS[0][0]
    for n, first in START.items():
        if bar >= first:
            name = n
    return name


def melody(lines, start_bar, inst, pan, gain, transpose=0, vel=(0.55, 0.75), ring=0.0, legato=1.02):
    """Une ligne mélodique ; les notes tenues se chevauchent un peu (legato), le piano garde la pédale (ring)."""
    for b, line in enumerate(lines):
        t = (start_bar + b) * BAR
        for k, (pitch, beats) in enumerate(line):
            if pitch is not None:
                d = beats * BEAT
                v = RNG.uniform(*vel) + (0.08 if k == 0 else 0.0)  # appui sur le premier temps
                put(inst.note(pitch + transpose, d * legato, v, ring=ring), t, pan, gain)
            t += beats * BEAT


def held(segments, inst, pan, gain, level):
    """Notes tenues d'accord en accord : une note commune à deux accords n'est pas rejouée, elle est liée."""
    active = {}
    out = []
    for t0, d, notes in segments:
        for m in list(active):
            if m not in notes:
                out.append((m, active.pop(m), t0))
        for m in notes:
            active.setdefault(m, t0)
    end = segments[-1][0] + segments[-1][1]
    out += [(m, s, end) for m, s in active.items()]
    for m, s, e in out:
        v, g = level(s)
        put(inst.note(m, e - s, v), s, pan, gain * g, jitter=0.02, soft_start=False)


# Les accords, temps par temps.
segs = []
for bar, bar_segs in enumerate(BARS):
    t = bar * BAR
    for name, beats in bar_segs:
        segs.append((bar, t, beats * BEAT, name))
        t += beats * BEAT

# Nuance des cordes par section : (vélocité, gain). Les banques n'ont que deux ou trois couches de nuance, ramenées à
# la même crête : la couche douce (plus ronde) sert jusqu'à B, la forte (plus brillante) dans A'' ; le volume suit le gain.
PAD_LEVEL = {"intro": (0.2, 0.8), "A": (0.3, 1.0), "A2": (0.3, 1.1), "B": (0.35, 1.3), "A3": (0.8, 1.15),
             "pont": (0.2, 0.75), "C": (0.2, 0.8), "C2": (0.3, 1.0), "B2": (0.35, 1.3), "A4": (0.8, 1.25),
             "coda": (0.2, 0.85)}


def pad_level(t):
    return PAD_LEVEL[section_of(int(t // BAR))]


# Cordes tenues : altos dans le grave de l'accord, violons au-dessus ; violoncelles à la basse, contrebasse à l'octave
# en dessous pour le coffre (sauf dans l'intro et le pont, plus nus).
upper = [(t, d, voicing(CHORDS[n][1], 55, 74, 4)) for _, t, d, n in segs]
held([(t, d, [m for m in ns if m < 62]) for t, d, ns in upper], VIOLAS, 0.25, 0.28, pad_level)
held([(t, d, [m for m in ns if m >= 62]) for t, d, ns in upper], VIOLINS, -0.3, 0.15, pad_level)
BARE = ("intro", "pont")
held([(t, d, [CHORDS[n][0]] if section_of(b) not in BARE else []) for b, t, d, n in segs], CELLOS, 0.3, 0.20, pad_level)
held([(t, d, [CHORDS[n][0] - 12] if section_of(b) not in BARE else []) for b, t, d, n in segs], BASS, 0.15, 0.30,
     pad_level)

# Mélodies. Première moitié : piano (intro, A) avec le hautbois qui entre en contrechant, flûte (A'), clarinette (B),
# flûte + piano à l'octave (A''). Seconde moitié : pont au piano, chant des violoncelles (C), la flûte les rejoint (C'),
# hautbois sur B avec les violoncelles en contrechant (B'), violoncelles + flûte à deux octaves (A'''), coda au piano.
S = START
melody(MEL_INTRO, S["intro"], PIANO, 0.0, 0.55, vel=(0.45, 0.6), ring=1.2)
melody(MEL_INTRO, S["intro"], GLOCK, -0.2, 0.10, vel=(0.4, 0.5), ring=2.0)
melody(MEL_A, S["A"], PIANO, 0.0, 0.62, vel=(0.5, 0.7), ring=1.0)
melody(MEL_OB_A, S["A"] + 4, OBOE, 0.2, 0.22, vel=(0.4, 0.55))
melody(MEL_A2, S["A2"], FLUTE, -0.15, 0.62)
melody(MEL_B, S["B"], CLARINET, 0.15, 0.62)
melody(MEL_A3, S["A3"], FLUTE, -0.15, 0.62, vel=(0.65, 0.85))
melody(MEL_A3, S["A3"], PIANO, 0.05, 0.38, -12, vel=(0.5, 0.65), ring=1.0)
melody(MEL_INTRO, S["pont"], PIANO, 0.0, 0.45, -12, vel=(0.35, 0.5), ring=1.8)
melody(MEL_C, S["C"], CELLO_SOLO, 0.1, 0.42, vel=(0.45, 0.6), legato=1.06)
melody(MEL_C, S["C2"], CELLO_SOLO, 0.1, 0.40, vel=(0.5, 0.65), legato=1.06)
melody(MEL_C2_FLUTE, S["C2"], FLUTE, -0.2, 0.62, vel=(0.4, 0.55))
melody(MEL_B, S["B2"], OBOE, 0.2, 0.28, vel=(0.55, 0.7))
melody(MEL_A2, S["A4"], FLUTE, -0.2, 0.70, vel=(0.65, 0.85))
melody(MEL_A2, S["A4"], CELLO_SOLO, 0.1, 0.38, -24, vel=(0.6, 0.8), legato=1.06)
melody(MEL_CODA, S["coda"], PIANO, 0.0, 0.55, vel=(0.4, 0.55), ring=1.6)

# Contrechant des violoncelles dans B' : une note de l'accord par accord, au plus près de la précédente (ré3-ré4).
prev = 57
for bar, t, d, name in segs:
    if section_of(bar) != "B2":
        continue
    cands = [m for m in range(50, 63) if m % 12 in CHORDS[name][1]]
    prev = min(cands, key=lambda m: (abs(m - prev), m))
    put(CELLO_SOLO.note(prev, d * 1.04, RNG.uniform(0.4, 0.55)), t, 0.1, 0.38, jitter=0.015)

# Harpe en croches (plus légère dans B et B', où le marimba arpège) ; marimba une mesure sur deux dans A'' et A'''.
for bar, t, d, name in segs:
    sec = section_of(bar)
    pcs = CHORDS[name][1]
    tones = voicing(pcs, 50, 76, 6)
    pick = lambda i: tones[min(i, len(tones) - 1)]
    pattern = [pick(0), pick(2), pick(3), pick(5), pick(3), pick(2), pick(1), pick(2)]
    harp_gain = {"intro": 0.24, "A": 0.19, "A2": 0.19, "B": 0.11, "A3": 0.18, "pont": 0.22, "C": 0.17, "C2": 0.17,
                 "B2": 0.11, "A4": 0.17, "coda": 0.22}[sec]
    for e in range(int(round(d / (BEAT / 2)))):
        v = RNG.uniform(0.5, 0.7) + (0.15 if e % 4 == 0 else 0.0)
        put(HARP.note(pattern[e % 8], BEAT / 2, v, ring=2.5), t + e * BEAT / 2, 0.45, harp_gain, jitter=0.006)
    if sec in ("B", "B2") or (sec in ("A3", "A4") and bar % 2 == 1):
        mtones = voicing(pcs, 62, 86, 5)
        for e in range(int(round(d / (BEAT / 2)))):
            if e % 2 == 0 or RNG.random() < 0.5:
                v = RNG.uniform(0.5, 0.8)
                put(MARIMBA.note(mtones[(e * 2) % len(mtones)], BEAT / 2, v, ring=1.2), t + e * BEAT / 2, -0.45, 0.16,
                    jitter=0.006)

# Boucle sans raccord : ce qui dépasse la fin retombe au début.
dry = mix[:L].copy()
dry[:TAIL] += mix[L:L + TAIL]

# ------------------------------------------------------------------ salle -------------------------------------------
# Une grande salle (RT60 ~ 3,2 s) : premières réflexions éparses puis queue diffuse assombrie, décorrélée gauche/droite,
# en convolution circulaire (la queue de la fin retombe aussi sur le début).
ir_n = int(4.5 * SR)
ti = np.arange(ir_n) / SR
wet = np.zeros_like(dry)
for ch in range(2):
    ir = RNG.normal(0, 1, ir_n) * np.exp(-ti / 0.46)
    ir[: int(0.08 * SR)] *= 0.25
    for _ in range(9):  # premières réflexions (8-80 ms)
        k = int(RNG.uniform(0.008, 0.08) * SR)
        ir[k] += RNG.uniform(1.5, 4.0) * RNG.choice([-1, 1])
    for _ in range(3):  # les aigus s'éteignent plus vite
        ir = np.convolve(ir, np.ones(5) / 5, mode="same")
    ir[: int(0.006 * SR)] = 0.0  # pré-délai
    ir /= np.sqrt(np.sum(ir ** 2))
    H = np.fft.rfft(np.pad(ir, (0, L - ir_n)))
    wet[:, ch] = np.fft.irfft(np.fft.rfft(dry[:, ch]) * H, n=L)
out = 0.80 * dry + 0.52 * wet

# Coffre : +3 dB sous ~150 Hz (étagère douce, appliquée en fréquence sur le signal circulaire : la boucle reste
# sans raccord).
fq = np.fft.rfftfreq(L, 1.0 / SR)
shelf = 1.0 + (10 ** (3.0 / 20.0) - 1.0) / (1.0 + (fq / 150.0) ** 4)
for ch in range(2):
    out[:, ch] = np.fft.irfft(np.fft.rfft(out[:, ch]) * shelf, n=L)

# Niveau : crête à -1 dBFS, compression douce des pointes.
out /= np.max(np.abs(out)) / 0.89
out = np.tanh(out * 1.1) / np.tanh(1.1)

if __name__ == "__main__":
    dst = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("--") else "menu.ogg"
    data = out.astype(np.float32)
    if "--wav" in sys.argv:
        sf.write(sys.argv[sys.argv.index("--wav") + 1], data, SR)
    # Par blocs : l'encodeur Vorbis de libsndfile plante sur une seule grosse écriture.
    with sf.SoundFile(dst, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(data), 32768):
            f.write(data[i:i + 32768])
    rms = 20 * np.log10(np.sqrt(np.mean(out ** 2)))
    print(f"{dst} : {L / SR:.1f} s, {N_BARS} mesures à {BPM:g} BPM, crête {np.max(np.abs(out)):.3f}, "
          f"RMS {rms:.1f} dBFS, raccord de boucle {np.max(np.abs(out[0] - out[-1])):.4f}")
