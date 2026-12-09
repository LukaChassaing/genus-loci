#!/usr/bin/env python3
"""Musiques d'ambiance des planches de l'atelier : une boucle calme par lieu, jouée par l'échantillonneur du jeu.

Chaque morceau est décrit par une fiche (tonalité, mode, tempo, deux grilles d'accords A et B, les instruments du
chant et de l'accompagnement) ; la forme est fixe : introduction (4 mesures, sans chant), A (8), B (8), A' (8),
coda (4) ; 32 mesures en boucle. Le chant est écrit par phrases de 8 mesures : un motif de 2 mesures, sa reprise
ajustée aux accords suivants, une variation, puis une cadence en notes longues sur la tonique ; les notes appuyées
(premier temps, notes longues) tombent sur une note de l'accord. Graine fixe : le rendu est reproductible.

Accompagnement : nappe tenue (les notes communes à deux accords sont liées), basse, arpège (harpe, marimba ou main
gauche du piano), quelques éclats de glockenspiel. Salle et boucle comme le thème du menu : convolution circulaire
(la queue de la fin retombe sur le début), pas de raccord.

Usage : python compose_ambiances.py <dossier de sortie> [nom ...]   (par défaut : toutes)
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

import echantillonneur as E

SR = E.SR

MODES = {
    "majeur": [0, 2, 4, 5, 7, 9, 11],
    "dorien": [0, 2, 3, 5, 7, 9, 10],
    "lydien": [0, 2, 4, 6, 7, 9, 11],
    "eolien": [0, 2, 3, 5, 7, 8, 10],
    "mixolydien": [0, 2, 4, 5, 7, 9, 10],
}
RANGES = {"PIANO": (67, 86), "FLUTE": (72, 91), "OBOE": (65, 84), "CLARINET": (58, 79), "CELLO_SOLO": (50, 67),
          "MARIMBA": (65, 86), "VIOLINS": (67, 86), "GLOCK": (79, 96)}

# Les fiches. Accords : degré du mode (« 1 ».. « 7 »), « 7 » ajouté pour la septième (« 2_7 ») ; une mesure = une liste
# de (accord, temps). Rythmes du chant : motifs d'une mesure, en temps (une ambiance reste calme : notes longues).
PIECES = {
    # L'atelier des serres : sol majeur, chaleureux ; piano, flûte, clarinette, harpe et cordes.
    "atelier": dict(tonic=55, mode="majeur", bpm=74, seed=1,
                    A=["1", "4", "6", "5", "1", "4", [("2_7", 2), ("5", 2)], "1"],
                    B=["6", "4", "1", "5", "6", "4", "2_7", "5"],
                    lead={"A": "PIANO", "B": "FLUTE", "A2": "CLARINET"},
                    pad=["VIOLAS", "CELLOS"], arp="HARP", bass="BASS", sparkle="GLOCK"),
    # Les jardins de Line : ré majeur, ensoleillé ; flûte et hautbois, harpe, marimba dans B.
    "line": dict(tonic=50, mode="majeur", bpm=84, seed=2,
                 A=["1", "5", "6", "4", "1", "5", "4", "5"],
                 B=["4", "1", "5", "6", "4", "1", "2_7", "5"],
                 lead={"A": "FLUTE", "B": "OBOE", "A2": "FLUTE"},
                 pad=["VIOLINS", "CELLOS"], arp="HARP", arp_b="MARIMBA", bass="BASS", sparkle=None),
    # Le domaine de Carl (verger, forêt) : ré dorien, boisé ; violoncelles au chant, clarinette, harpe lente.
    "carl": dict(tonic=50, mode="dorien", bpm=70, seed=3,
                 A=["1", "4", "1", "7", "1", "4", "3", "7"],
                 B=["3", "7", "4", "1", "3", "7", "4", "5"],
                 lead={"A": "CELLO_SOLO", "B": "CLARINET", "A2": "CELLO_SOLO"},
                 # Le chant des violoncelles au-dessus de la nappe, pas dedans (une première version frottait).
                 lead_range={"CELLO_SOLO": (57, 74)},
                 pad=["VIOLAS", "CELLOS"], arp="HARP", arp_slow=True, bass="BASS", sparkle=None),
    # Le laboratoire : fa lydien, curieux ; marimba et clarinette, glockenspiel, arpèges de harpe.
    "laboratoire": dict(tonic=53, mode="lydien", bpm=80, seed=4,
                        A=["1", "2", "1", "2", "3", "6", "2", "5"],
                        B=["6", "2", "1", "5", "6", "2", "3", "5"],
                        lead={"A": "MARIMBA", "B": "CLARINET", "A2": "FLUTE"},
                        pad=["VIOLINS", "VIOLAS"], arp="HARP", bass="CELLOS", sparkle="GLOCK"),
    # La grainothèque : si bémol majeur, intime ; clarinette, piano, harpe.
    "grainotheque": dict(tonic=58, mode="majeur", bpm=72, seed=5,
                         A=["1", "6", "2_7", "5", "1", "6", "4", "5"],
                         B=["4", "5", "3", "6", "2_7", "5", "1", "5"],
                         lead={"A": "CLARINET", "B": "PIANO", "A2": "CLARINET"},
                         pad=["CELLOS"], arp="HARP", bass="BASS", sparkle=None),
    # Le simulateur : do lydien, le temps qui passe ; cordes au chant, flûte, piano, éclats de glockenspiel.
    "simulateur": dict(tonic=48, mode="lydien", bpm=66, seed=6,
                       A=["1", "2", "6", "5", "1", "2", "3", "5"],
                       B=["6", "2", "1", "5", "6", "2", "3", "5"],
                       lead={"A": "VIOLINS", "B": "FLUTE", "A2": "PIANO"},
                       pad=["VIOLAS", "CELLOS"], arp="HARP", arp_slow=True, bass="BASS", sparkle="GLOCK"),
    # Le carnet (demandes, journal, bilan) : mi bémol majeur, piano seul et une nappe de violoncelles.
    "carnet": dict(tonic=51, mode="majeur", bpm=68, seed=7,
                   A=["1", "5", "6", "3", "4", "1", "2_7", "5"],
                   B=["6", "3", "4", "1", "2_7", "5", "1", "5"],
                   lead={"A": "PIANO", "B": "PIANO", "A2": "PIANO"},
                   pad=["CELLOS"], arp="PIANO", bass=None, sparkle=None),
    # La carte de Clairsève : la majeur, la promenade ; hautbois, flûte, clarinette, harpe, éclats de glockenspiel.
    "carte": dict(tonic=57, mode="majeur", bpm=88, seed=8,
                  A=["1", "4", "1", "5", "6", "4", [("2_7", 2), ("5", 2)], "1"],
                  B=["4", "5", "3", "6", "4", "1", "2_7", "5"],
                  lead={"A": "OBOE", "B": "FLUTE", "A2": "CLARINET"},
                  pad=["VIOLINS", "CELLOS"], arp="HARP", bass="BASS", sparkle="GLOCK"),
    # Le Marché : sol majeur, animé ; clarinette et hautbois, marimba, basse marchante.
    "marche": dict(tonic=55, mode="majeur", bpm=98, seed=9,
                   A=["1", "5", "1", "4", "1", "5", "4", "1"],
                   B=["4", "1", "5", "1", "4", "1", "2_7", "5"],
                   lead={"A": "CLARINET", "B": "OBOE", "A2": "FLUTE"},
                   pad=["VIOLAS", "CELLOS"], arp="MARIMBA", bass="BASS", sparkle=None),
    # La vue 3D d'une plante (le simu) : la bémol majeur, lent ; on regarde pousser ; piano, flûte, harpe lente.
    "plante": dict(tonic=56, mode="majeur", bpm=62, seed=17,
                   A=["1", "4", "6", "5", "1", "4", "2_7", "5"],
                   B=["6", "4", "1", "5", "6", "4", [("2_7", 2), ("5", 2)], "1"],
                   lead={"A": "PIANO", "B": "FLUTE", "A2": "PIANO"},
                   pad=["VIOLAS", "CELLOS"], arp="HARP", arp_slow=True, bass="BASS", sparkle="GLOCK"),
    # Le Parc des Vieux Arbres : mi éolien, grave et lent ; violoncelles, clarinette, harpe lente.
    "parc": dict(tonic=52, mode="eolien", bpm=60, seed=10,
                 A=["1", "6", "3", "7", "1", "6", "4", "5"],
                 B=["6", "3", "7", "1", "6", "4", "7", "5"],
                 lead={"A": "CELLO_SOLO", "B": "CLARINET", "A2": "CELLO_SOLO"},
                 lead_range={"CELLO_SOLO": (57, 74)},
                 pad=["VIOLAS", "CELLOS"], arp="HARP", arp_slow=True, bass="BASS", sparkle=None),
    # L'Arène des Prés : ré majeur, la fête ; flûte et violons, marimba, glockenspiel.
    "arene_pres": dict(tonic=50, mode="majeur", bpm=104, seed=11,
                       A=["1", "4", "5", "1", "6", "4", "5", "1"],
                       B=["4", "5", "6", "3", "4", "1", "2_7", "5"],
                       lead={"A": "FLUTE", "B": "VIOLINS", "A2": "FLUTE"},
                       pad=["VIOLAS", "CELLOS"], arp="MARIMBA", bass="BASS", sparkle="GLOCK"),
    # L'Arène de Sablerive : la mixolydien, chaleur du Sud ; hautbois, clarinette, harpe et marimba.
    "arene_sablerive": dict(tonic=57, mode="mixolydien", bpm=92, seed=12,
                            A=["1", "7", "4", "1", "1", "7", "4", "5"],
                            B=["4", "7", "1", "5", "4", "7", "4", "1"],
                            lead={"A": "OBOE", "B": "CLARINET", "A2": "OBOE"},
                            pad=["VIOLAS", "CELLOS"], arp="HARP", arp_b="MARIMBA", bass="BASS", sparkle=None),
    # L'Arène de Montcimes : mi éolien, l'air froid ; flûte et violons, harpe lente, glockenspiel.
    "arene_montcimes": dict(tonic=52, mode="eolien", bpm=64, seed=13,
                            A=["1", "3", "7", "4", "1", "3", "6", "5"],
                            B=["6", "7", "1", "3", "6", "7", "4", "5"],
                            lead={"A": "FLUTE", "B": "VIOLINS", "A2": "FLUTE"},
                            pad=["VIOLINS", "CELLOS"], arp="HARP", arp_slow=True, bass="CELLOS", sparkle="GLOCK"),
    # Le labo de la Coopérative : si bémol majeur, l'atelier qui tourne ; marimba, clarinette, piano.
    "labo_cooperative": dict(tonic=58, mode="majeur", bpm=86, seed=14,
                             A=["1", "4", "2_7", "5", "1", "6", "4", "5"],
                             B=["6", "4", "1", "5", "6", "4", "2_7", "5"],
                             lead={"A": "MARIMBA", "B": "CLARINET", "A2": "PIANO"},
                             pad=["VIOLAS", "CELLOS"], arp="HARP", bass="BASS", sparkle=None),
    # Le labo du Conservatoire : sol dorien, les variétés anciennes ; violoncelles, hautbois, harpe lente.
    "labo_conservatoire": dict(tonic=55, mode="dorien", bpm=66, seed=15,
                               A=["1", "4", "1", "7", "3", "4", "1", "7"],
                               B=["3", "7", "4", "1", "3", "4", "7", "1"],
                               lead={"A": "CELLO_SOLO", "B": "OBOE", "A2": "CELLO_SOLO"},
                               lead_range={"CELLO_SOLO": (57, 74)},
                               pad=["VIOLAS", "CELLOS"], arp="HARP", arp_slow=True, bass="BASS", sparkle=None),
    # Le Jardin des Hespérides : ré lydien, l'émerveillement ; violons, flûte, piano, glockenspiel.
    "labo_hesperides": dict(tonic=50, mode="lydien", bpm=72, seed=16,
                            A=["1", "2", "1", "5", "6", "2", "3", "5"],
                            B=["6", "2", "5", "1", "6", "2", "3", "5"],
                            lead={"A": "VIOLINS", "B": "FLUTE", "A2": "PIANO"},
                            pad=["VIOLAS", "CELLOS"], arp="HARP", bass="BASS", sparkle="GLOCK"),
}

RHYTHMS = [[2, 2], [3, 1], [1, 1, 2], [2, 1, 1], [4], [1.5, 0.5, 2], [2, 1.5, 0.5]]


class Piece:
    def __init__(self, name: str, spec: dict):
        self.name = name
        self.s = spec
        self.rng = np.random.default_rng(20261208 * 10 + spec["seed"])
        E.RNG = np.random.default_rng(spec["seed"])  # le choix des échantillons, reproductible aussi
        self.beat = 60.0 / spec["bpm"]
        self.bar = 4 * self.beat
        self.scale = [(spec["tonic"] + d) % 12 for d in MODES[spec["mode"]]]
        self.form = [("intro", spec["A"][:4]), ("A", spec["A"]), ("B", spec["B"]), ("A2", spec["A"]), ("coda", spec["A"][-4:-1] + ["1"])]
        self.bars = []  # (section, t0, [(accord, t, durée)])
        t = 0.0
        for sec, prog in self.form:
            for b in prog:
                chords = [(b, 4)] if isinstance(b, str) else b
                segs = []
                tt = t
                for c, beats in chords:
                    segs.append((c, tt, beats * self.beat))
                    tt += beats * self.beat
                self.bars.append((sec, t, segs))
                t += self.bar
        self.L = int(round(t * SR))
        self.mix = np.zeros((self.L + int(10 * SR), 2))
        self.pending = []
        self.dropped = 0

    # ---------------------------------------------------------------- harmonie
    def chord_pcs(self, sym: str) -> list:
        deg = int(sym.split("_")[0]) - 1
        n = 4 if sym.endswith("_7") else 3
        return [self.scale[(deg + 2 * k) % 7] for k in range(n)]

    def root(self, sym: str) -> int:
        return self.scale[int(sym.split("_")[0]) - 1]

    def scale_notes(self, lo: int, hi: int) -> list:
        return [m for m in range(lo, hi + 1) if m % 12 in self.scale]

    def chord_at(self, t: float) -> str:
        for _, t0, segs in self.bars:
            for c, ts, d in segs:
                if ts <= t + 1e-6 < ts + d:
                    return c
        return "1"

    # ---------------------------------------------------------------- pose
    def put(self, sig, t0, pan, gain, jitter=0.01, note=None):
        """Pose un son ; `note` = (rôle, hauteur MIDI, durée s) : il attend la fin de l'écriture, pour que
        l'accompagnement cède la place au chant (voir `settle`)."""
        i = max(int(round((t0 + self.rng.normal(0, jitter)) * SR)), 0)
        self.pending.append((i, sig, pan, gain, note, t0))

    def settle(self):
        """Mixe ce qui a été posé. Une note d'accompagnement qui sonnerait à un ou deux demi-tons d'une note du chant,
        dans la même octave et en même temps, est retirée : ces secondes frottent et sonnent faux (mesuré : jusqu'à un
        quart du chant dans une première version du domaine de Carl, où chant et nappe sont aux violoncelles)."""
        lead = [(n[1], t0, t0 + n[2]) for _, _, _, _, n, t0 in self.pending if n and n[0] == "chant"]
        self.dropped = 0
        self.moved = 0

        def rubs(m0, a, b):
            return any(abs(m - m0) in (1, 2) and min(b, lb) - max(a, la) > 0.05 for m, la, lb in lead)

        for i, sig, pan, gain, n, t0 in self.pending:
            if n and n[0] != "chant" and rubs(n[1], t0, t0 + n[2]):
                if n[0] == "nappe":
                    # Une nappe tenue ne disparaît pas : elle passe à l'octave qui ne frotte pas (plutôt en dessous).
                    alt = [m2 for m2 in (n[1] - 12, n[1] + 12) if m2 >= 36 and not rubs(m2, t0, t0 + n[2])]
                    if not alt:
                        self.dropped += 1
                        continue
                    sig = n[3](alt[0])
                    self.moved += 1
                else:
                    self.dropped += 1
                    continue
            j = min(i + len(sig), len(self.mix))
            self.mix[i:j, 0] += sig[: j - i, 0] * gain * min(1.0, 1.0 - pan)
            self.mix[i:j, 1] += sig[: j - i, 1] * gain * min(1.0, 1.0 + pan)
        self.pending = []

    # ---------------------------------------------------------------- chant
    def phrase(self, sec: str, first_bar: int, inst_name: str):
        """Huit mesures de chant : motif (2), reprise ajustée (2), variation (2), cadence (2)."""
        lo, hi = self.s.get("lead_range", {}).get(inst_name, RANGES[inst_name])
        notes = self.scale_notes(lo, hi)
        mid = len(notes) // 2
        # Le motif : 2 mesures de rythmes, et un contour en pas de gamme.
        # Le premier temps du motif bouge (pas de ronde d'entrée) ; la seconde mesure peut se poser.
        moving = [r for r in RHYTHMS if len(r) > 1]
        rhythm = [list(moving[self.rng.integers(len(moving))]), list(RHYTHMS[self.rng.integers(len(RHYTHMS))])]
        steps = [int(self.rng.choice([-2, -1, -1, 1, 1, 2, 0, 3, -3])) for _ in range(sum(len(r) for r in rhythm))]
        events = []  # (temps depuis le début de la phrase, durée, index de gamme)

        def play(bar0, rh, st, start_idx):
            idx = start_idx
            k = 0
            for b in range(2):
                tb = 0.0
                for d in rh[b]:
                    idx = int(np.clip(idx + st[k % len(st)], 2, len(notes) - 3))
                    t = (bar0 + b) * 4 + tb
                    strong = tb == 0.0 or d >= 2
                    idx = self.snap(notes, idx, (first_bar * 4 + t) * self.beat) if strong else idx
                    events.append((t, d, idx))
                    tb += d
                    k += 1
            return idx

        end = play(0, rhythm, steps, mid)
        end = play(2, rhythm, steps, mid + int(self.rng.choice([-2, 2, 1])))
        var_steps = [s if self.rng.random() < 0.6 else -s for s in steps]
        var_rh = [rhythm[0], list(self.rng.choice(np.array(RHYTHMS, dtype=object)))]
        end = play(4, var_rh, var_steps, end)
        # Cadence : deux notes longues, la dernière sur la tonique proche.
        t6 = (first_bar + 6) * 4 * self.beat
        i6 = self.snap(notes, end + int(self.rng.choice([-1, 1])), t6)
        events.append((24, 4, i6))
        tonics = [i for i, m in enumerate(notes) if m % 12 == self.scale[0]]
        last_chord_root = self.root(self.chord_at((first_bar + 7) * 4 * self.beat))
        targets = [i for i, m in enumerate(notes) if m % 12 == last_chord_root] or tonics
        i7 = min(targets, key=lambda i: abs(i - i6))
        events.append((28, 3, i7))
        inst = E.inst(inst_name)
        pan = {"PIANO": 0.0, "FLUTE": -0.15, "OBOE": 0.2, "CLARINET": 0.15, "CELLO_SOLO": 0.1, "MARIMBA": -0.3, "VIOLINS": -0.2}.get(inst_name, 0.0)
        gain = {"PIANO": 0.55, "MARIMBA": 0.42, "VIOLINS": 0.30, "CELLO_SOLO": 0.40}.get(inst_name, 0.50)
        ring = 1.2 if inst_name == "PIANO" else (1.0 if inst_name == "MARIMBA" else 0.0)
        for t, d, i in events:
            v = self.rng.uniform(0.42, 0.6) + (0.08 if t % 4 == 0 else 0.0)
            self.put(inst.note(notes[i], d * self.beat * 1.04, v, ring=ring), (first_bar * 4 + t) * self.beat, pan, gain,
                     note=("chant", notes[i], d * self.beat))

    def snap(self, notes, idx, t):
        pcs = self.chord_pcs(self.chord_at(t))
        cands = [i for i in range(max(idx - 3, 0), min(idx + 4, len(notes))) if notes[i] % 12 in pcs]
        return min(cands, key=lambda i: abs(i - idx)) if cands else idx

    # ---------------------------------------------------------------- accompagnement
    def level(self, sec: str) -> float:
        return {"intro": 0.7, "A": 0.9, "B": 1.05, "A2": 1.0, "coda": 0.75}[sec]

    def pads(self):
        for k, name in enumerate(self.s["pad"]):
            inst = E.inst(name)
            lo, hi = (60, 76) if name in ("VIOLINS", "VIOLAS") else (45, 62)
            active = {}
            segs = [(c, t, d, sec) for sec, _, ss in self.bars for c, t, d in ss]
            for n, (c, t, d, sec) in enumerate(segs):
                notes = E.voicing(self.chord_pcs(c), lo, hi, 3)
                nxt = E.voicing(self.chord_pcs(segs[(n + 1) % len(segs)][0]), lo, hi, 3)
                for m in notes:
                    if m not in active:
                        active[m] = (t, sec)
                for m in list(active):
                    if m not in nxt or n == len(segs) - 1:
                        t0, s0 = active.pop(m)
                        dur = t + d - t0
                        lv = 0.35 * self.level(s0)
                        self.put(inst.note(m, dur * 1.02, lv), t0, -0.3 if k == 0 else 0.3, 0.13 * self.level(s0),
                                 jitter=0.02, note=("nappe", m, dur, lambda m2, i=inst, d2=dur, v2=lv: i.note(m2, d2 * 1.02, v2)))

    def bass(self):
        if not self.s.get("bass"):
            return
        inst = E.inst(self.s["bass"])
        for sec, _, segs in self.bars:
            for c, t, d in segs:
                m = 36 + (self.root(c) - 36) % 12
                if m < 38:
                    m += 12
                self.put(inst.note(m, d * 1.02, 0.4 * self.level(sec)), t, 0.1, 0.22 * self.level(sec), jitter=0.015,
                         note=("basse", m, d))

    def arps(self):
        slow = self.s.get("arp_slow", False)
        for sec, t0, segs in self.bars:
            name = self.s.get("arp_b") if sec == "B" and self.s.get("arp_b") else self.s["arp"]
            inst = E.inst(name)
            lo, hi = (50, 74) if name != "MARIMBA" else (62, 84)
            if name == "PIANO":
                lo, hi = 43, 67
            for c, t, d in segs:
                tones = E.voicing(self.chord_pcs(c), lo, hi, 6)
                pat = [0, 2, 3, 5, 3, 2, 1, 2]
                step = self.beat if slow else self.beat / 2
                for e in range(int(round(d / step))):
                    m = tones[min(pat[e % 8], len(tones) - 1)]
                    v = self.rng.uniform(0.4, 0.6) + (0.12 if e % 4 == 0 else 0.0)
                    gain = {"HARP": 0.17, "MARIMBA": 0.13, "PIANO": 0.20}[name] * self.level(sec)
                    ring = 2.5 if name == "HARP" else (1.4 if name == "PIANO" else 1.0)
                    self.put(inst.note(m, step, v, ring=ring), t + e * step, 0.4 if name != "MARIMBA" else -0.4, gain,
                             note=("arpege", m, step),
                             jitter=0.006)

    def sparkles(self):
        if not self.s.get("sparkle"):
            return
        inst = E.inst(self.s["sparkle"])
        for sec, t0, segs in self.bars:
            if sec == "intro" or self.rng.random() > 0.35:
                continue
            c = segs[0][0]
            m = int(self.rng.choice(E.voicing(self.chord_pcs(c), 79, 96, 5)))
            t = t0 + self.beat * float(self.rng.choice([1.5, 2.5, 3.0]))
            self.put(inst.note(m, self.beat, self.rng.uniform(0.3, 0.45), ring=2.5), t, -0.35, 0.09, note=("eclat", m, self.beat))

    # ---------------------------------------------------------------- rendu
    def render(self) -> np.ndarray:
        self.pads()
        self.bass()
        self.arps()
        self.sparkles()
        first = {}
        for b, (sec, _, _) in enumerate(self.bars):
            first.setdefault(sec, b)
        for sec in ("A", "B", "A2"):
            self.phrase(sec, first[sec], self.s["lead"][sec])
        self.settle()
        L = self.L
        dry = self.mix[:L].copy()
        tail = self.mix[L:]
        dry[: len(tail)] += tail[: L]
        # Salle (comme le menu) : queue diffuse ~3 s, circulaire.
        ir_n = int(4.0 * SR)
        ti = np.arange(ir_n) / SR
        wet = np.zeros_like(dry)
        rng = np.random.default_rng(99)
        for ch in range(2):
            ir = rng.normal(0, 1, ir_n) * np.exp(-ti / 0.44)
            ir[: int(0.08 * SR)] *= 0.25
            for _ in range(9):
                k = int(rng.uniform(0.008, 0.08) * SR)
                ir[k] += rng.uniform(1.5, 4.0) * rng.choice([-1, 1])
            for _ in range(3):
                ir = np.convolve(ir, np.ones(5) / 5, mode="same")
            ir[: int(0.006 * SR)] = 0.0
            ir /= np.sqrt(np.sum(ir ** 2))
            H = np.fft.rfft(np.pad(ir, (0, L - ir_n)))
            wet[:, ch] = np.fft.irfft(np.fft.rfft(dry[:, ch]) * H, n=L)
        out = 0.78 * dry + 0.55 * wet
        fq = np.fft.rfftfreq(L, 1.0 / SR)
        shelf = 1.0 + (10 ** (2.0 / 20.0) - 1.0) / (1.0 + (fq / 150.0) ** 4)
        for ch in range(2):
            out[:, ch] = np.fft.irfft(np.fft.rfft(out[:, ch]) * shelf, n=L)
        out /= np.max(np.abs(out)) / 0.85
        out = np.tanh(out * 1.1) / np.tanh(1.1)
        return out.astype(np.float32)


def write(path: Path, data: np.ndarray):
    with sf.SoundFile(path, "w", SR, 2, format="OGG", subtype="VORBIS") as f:
        for i in range(0, len(data), 32768):
            f.write(data[i:i + 32768])


if __name__ == "__main__":
    dst = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
    names = sys.argv[2:] or list(PIECES)
    dst.mkdir(parents=True, exist_ok=True)
    for n in names:
        p = Piece(n, PIECES[n])
        out = p.render()
        write(dst / f"{n}.ogg", out)
        rms = 20 * np.log10(np.sqrt(np.mean(out.astype(np.float64) ** 2)))
        print(f"{n}.ogg : {p.L / SR:.1f} s à {p.s['bpm']} BPM, RMS {rms:.1f} dBFS, raccord {np.max(np.abs(out[0] - out[-1])):.4f}, "
              f"frottements évités : {p.moved} nappes déplacées d'une octave, {p.dropped} notes retirées",
              flush=True)
