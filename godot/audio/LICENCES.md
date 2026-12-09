# Sons embarqués : origines et licences

`musique/menu.ogg` et les ambiances des planches (`musique/atelier.ogg`, `line.ogg`, `carl.ogg`, `laboratoire.ogg`,
`grainotheque.ogg`, `simulateur.ogg`, `carnet.ogg`, `carte.ogg`, `marche.ogg`, `parc.ogg`, `arene_*.ogg`, `labo_*.ogg`) et les petits motifs `bruitages/{carte_tiree,medaille,deuxieme,objectif,trait,labo,semaine}.ogg` (`outils/compose_jingles.py`) sont des œuvres du projet : partitions écrites dans `outils/compose_menu.py` et
`outils/compose_ambiances.py`, jouées par un échantillonneur du projet. Les sons d'instruments viennent de deux banques libres, téléchargées le 2026-12-07
(licence vérifiée dans le fichier de licence de chaque dépôt). Elles ne sont pas dans le dépôt, seul le rendu l'est.

| Banque | Instruments utilisés | Auteur | Licence | Source |
|---|---|---|---|---|
| Salamander Grand Piano V3 (Yamaha C5) | piano | Alexander Holm | **CC-BY 3.0** (attribution obligatoire) | `github.com/sfzinstruments/SalamanderGrandPiano` (commit `3382bf9`), d'après `archive.org/details/SalamanderGrandPianoV3` |
| VSCO 2 Community Edition | violons, altos, violoncelles (sections), contrebasse, flûte, hautbois, clarinette, harpe, marimba, glockenspiel | Versilian Studios | **CC0 1.0** (domaine public) | `github.com/sgossner/VSCO-2-CE` (commit `4403009`) |

## Mention à reprendre dans les crédits du jeu

> Piano : « Salamander Grand Piano V3 » par Alexander Holm, sous licence Creative Commons Attribution 3.0
> (https://creativecommons.org/licenses/by/3.0/). Autres instruments : « VSCO 2 Community Edition » par
> Versilian Studios, CC0.

Le jeu n'a pas encore d'écran de crédits : cette mention devra y figurer dès qu'il existera (CC-BY l'exige pour
une diffusion). La CC0 n'exige rien ; on cite VSCO par correction.


## Bruitages

`bruitages/page_*.ogg`, `bruitages/plume_*.ogg` et les bruitages des gestes (`eventail`, `carte`, `arroser`, `tailler`, `semer`, `recolter`, `pailler`, `arracher`, `tampon`, `pieces`, `clic` ; `outils/synth_bruitages.py`) sont synthétisés par le projet à partir de bruit et de sinusoïdes amorties (`outils/synth_page.py`, `outils/synth_plume.py`, `outils/synth_bruitages.py`), sans aucun
enregistrement extérieur : œuvre du projet, aucune mention requise.
