# Audio de Bloomery

## Arborescence

- `musique/` : musiques de fond, jouées en boucle par `scripts/audio/music.gd` (classe `Music`).
  - `menu.ogg` : musique de l'écran titre, « Clairsève, matin de printemps ».
  - `atelier.ogg`, `line.ogg`, `carl.ogg`, `laboratoire.ogg`, `grainotheque.ogg`, `simulateur.ogg`, `carnet.ogg`,
    `carte.ogg`, `marche.ogg`, `parc.ogg`, `arene_pres.ogg`, `arene_sablerive.ogg`, `arene_montcimes.ogg`,
    `labo_cooperative.ogg`, `labo_conservatoire.ogg`, `labo_hesperides.ogg` : les ambiances des planches (le carnet sert
    aux demandes, au journal et au bilan ; une par arène et une par labo).
  - `plante.ogg` : l'ambiance de la vue 3D d'une plante (le simu, `scripts/main.gd`).
- `bruitages/` : sons ponctuels, joués par `scripts/audio/sfx.gd` (classe `Sfx`).
  - `page_01.ogg` … `page_08.ogg` : le passage d'une planche à l'autre, une page qui se tourne ; une variante tirée
    au hasard à chaque passage, jamais deux fois de suite la même, hauteur ±5 %.
  - `plume_01.ogg` … `plume_04.ogg` : un objectif coché au carnet, une plume qui trace une coche.
  - les gestes et les cartes (`<nom>_01.ogg` … : `eventail`, `carte`, `arroser`, `tailler`, `semer`, `recolter`,
    `pailler`, `arracher`, `tampon`, `pieces`, `clic`) et les petits motifs (`carte_tiree`, `medaille`, `deuxieme`,
    `objectif`, `trait`, `labo`, `semaine`), joués par `Sfx.cue(nœud, nom)` d'après la table `Sfx.CUES`.
- `outils/` : de quoi refaire les musiques et les bruitages.
  - `compose_menu.py` : la partition du thème du menu et l'échantillonneur qui la joue.
  - `echantillonneur.py` : le même échantillonneur, en module, pour les ambiances (instruments chargés à la demande).
  - `compose_ambiances.py` : les ambiances des planches, une fiche par lieu.
  - `synth_page.py` : les bruitages de passage, synthétisés à partir de bruit.
  - `synth_plume.py` : la coche du carnet, synthétisée à partir de bruit.
  - `synth_bruitages.py` : les bruitages des gestes et des cartes, synthétisés à partir de bruit et de sinusoïdes.
  - `compose_jingles.py` : les petits motifs, joués par l'échantillonneur.
  - `telecharger_echantillons.sh` : récupère les banques d'instruments libres (hors du dépôt).
- `LICENCES.md` : origines et licences des sons.

Le lecteur `Music` joue sur le bus « Musique » s'il existe, sinon sur « Master ». La musique du menu démarre avec
l'ouverture (`IntroScreen`) : fondu d'entrée de −28 dB à −8 dB en 2 s, audible juste avant que le titre paraisse ;
l'écran titre reprend ensuite le même lecteur sans l'interrompre. Il ne joue jamais dans les passes automatiques (`Game.is_automation()`) ni en
headless. Si le fichier manque, il se tait, avec un simple avertissement.

## Musique du menu (`musique/menu.ogg`)

**Partition écrite dans le projet, jouée par de vrais instruments échantillonnés (2026-12-07).** Origines et
licences des sons : `LICENCES.md` (piano Salamander en CC-BY 3.0, à créditer ; orchestre VSCO 2 CE en CC0).

Le morceau dure 3 min 18 (198 s), assez pour tourner longtemps en fond sans lasser. Il est en ré majeur, à 92 BPM,
sur 76 mesures, et se joue en boucle sans raccord.

| Section | Mesures | Mélodie |
|---|---|---|
| Intro | 4 | piano, doublé au glockenspiel, harpe |
| A | 8 | thème au piano ; le hautbois entre en contrechant à mi-section |
| A' | 8 | thème à la flûte |
| B | 8 | clarinette en si mineur, marimba en arpèges |
| A'' | 8 | flûte et piano à l'octave, cordes en nuance forte |
| Pont | 4 | piano seul dans le grave, harpe |
| C | 8 | chant pastoral des violoncelles (nouveau thème) |
| C' | 8 | violoncelles ; la flûte répond, puis les double à l'octave |
| B' | 8 | hautbois sur B, violoncelles en contrechant |
| A''' | 8 | flûte et violoncelles à deux octaves, cordes en nuance forte |
| Coda | 4 | piano, retour vers l'intro |

- **Entrée douce** : dans l'intro, les notes montent de 30 % à 100 % de leur niveau en quatre mesures (`swell`), au
  lancement comme au retour de la boucle.
- **Accompagnement** : cordes en section tenues (altos, violons, violoncelles ; une note commune à deux accords est
  liée, pas rejouée), contrebasse à l'octave grave sauf dans l'intro et le pont, harpe en croches.
- **Échantillonneur** (`Sampler` dans le script) : échantillon le plus proche en hauteur et en nuance, transposé par
  rééchantillonnage (±1,5 demi-ton pour le piano, quelques demi-tons ailleurs), bouclé en fondu si la note dépasse
  l'échantillon, puis relâché. L'octave de nommage de chaque banque a été vérifiée sur la hauteur mesurée.
- **Salle** : une grande salle (RT60 ~3,2 s, premières réflexions puis queue diffuse), et +3 dB sous 150 Hz pour le
  coffre ; les deux sont appliqués sur le signal circulaire, la boucle reste sans raccord.
- **Boucle** : le rendu est circulaire, la queue de la fin retombe sur le début.
- **Refaire le morceau** :
  1. `outils/telecharger_echantillons.sh` (≈1 Go, dans `~/.cache/dendrologia/samples`, hors du dépôt) ;
  2. dans un environnement Python à part avec numpy et soundfile : `python compose_menu.py musique/menu.ogg`.
  Le tirage est déterministe (graine fixe).
- **Retoucher** : la partition est en clair dans le script (`MEL_A`, `SEC_B`, etc.), l'équilibre dans `PAD_LEVEL`
  et les gains des appels `melody`/`held`.

### Première version, abandonnée

Une première version jouait la même partition avec des synthèses additives maison : jugée trop « synthé de jeu
PS1 » à l'écoute. L'échantillonneur l'a remplacée le même jour.

### Essai Suno, abandonné

Le même jour, deux variantes ont été générées sur Suno avec le compte du propriétaire. Suno a d'abord été
bloqué par des vérifications Cloudflare dans le navigateur intégré ; la génération a ensuite abouti depuis
Chrome.

Le compte est sur l'offre gratuite : 0 téléchargement possible, et pas de droit d'usage commercial. Les
pistes sont restées sur Suno, et nous avons composé notre propre thème.


## Ambiances des planches (`musique/<lieu>.ogg`, 2026-12-08)

Une boucle calme par lieu de l'atelier, entre 1 min 31 et 1 min 56. Elles sont jouées par le même échantillonneur et
les mêmes banques que le menu, et composées par `outils/compose_ambiances.py`. Chaque lieu a sa fiche : tonalité,
mode, tempo, deux grilles d'accords A et B, instruments du chant et de l'accompagnement.

| Lieu | Tonalité, tempo | Chant (A, B, A') | Accompagnement |
|---|---|---|---|
| L'atelier | sol majeur, 74 | piano, flûte, clarinette | harpe, altos et violoncelles, contrebasse, glockenspiel |
| Les jardins de Line | ré majeur, 84 | flûte, hautbois, flûte | harpe (marimba dans B), violons et violoncelles |
| Le domaine de Carl | ré dorien, 70 | violoncelles, clarinette, violoncelles | harpe lente, altos et violoncelles, contrebasse |
| Le laboratoire | fa lydien, 80 | marimba, clarinette, flûte | harpe, violons et altos, glockenspiel |
| La grainothèque | si bémol majeur, 72 | clarinette, piano, clarinette | harpe, violoncelles, contrebasse |
| Le simulateur | do lydien, 66 | violons, flûte, piano | harpe lente, altos et violoncelles, glockenspiel |
| Le carnet | mi bémol majeur, 68 | piano | main gauche du piano, violoncelles |
| La carte de Clairsève | la majeur, 88 | hautbois, flûte, clarinette | harpe, violons et violoncelles, contrebasse, glockenspiel |
| Le Marché | sol majeur, 98 | clarinette, hautbois, flûte | marimba, altos et violoncelles, contrebasse |
| Le Parc des Vieux Arbres | mi éolien, 60 | violoncelles, clarinette, violoncelles | harpe lente, altos et violoncelles, contrebasse |
| L'Arène des Prés | ré majeur, 104 | flûte, violons, flûte | marimba, altos et violoncelles, contrebasse, glockenspiel |
| L'Arène de Sablerive | la mixolydien, 92 | hautbois, clarinette, hautbois | harpe (marimba dans B), altos et violoncelles, contrebasse |
| L'Arène de Montcimes | mi éolien, 64 | flûte, violons, flûte | harpe lente, violons et violoncelles, glockenspiel |
| Le labo de la Coopérative | si bémol majeur, 86 | marimba, clarinette, piano | harpe, altos et violoncelles, contrebasse |
| Le labo du Conservatoire | sol dorien, 66 | violoncelles, hautbois, violoncelles | harpe lente, altos et violoncelles, contrebasse |
| Le Jardin des Hespérides | ré lydien, 72 | violons, flûte, piano | harpe, altos et violoncelles, contrebasse, glockenspiel |
| La vue 3D d'une plante | la bémol majeur, 62 | piano, flûte, piano | harpe lente, altos et violoncelles, contrebasse, glockenspiel |

- **Forme** : introduction (4 mesures, sans chant), A (8), B (8), A' (8), coda (4), soit 32 mesures en boucle.
- **Pas de frottement** : une note d'accompagnement qui sonnerait à un ou deux demi-tons d'une note du chant, dans
  la même octave et en même temps, est déplacée d'une octave (nappes) ou retirée (arpèges, basse). Dans la première
  version, ces frottements occupaient un quart du chant du domaine de Carl, qui « sonnait faux ». Le chant des
  violoncelles y est aussi remonté au-dessus de la nappe.
- **Chant** : écrit par phrases de 8 mesures. Un motif de 2 mesures, sa reprise ajustée aux accords suivants, une
  variation, puis une cadence en notes longues. Les notes appuyées tombent sur une note de l'accord. Graine fixe par
  lieu : le rendu est reproductible.
- **Salle, boucle et niveau** : comme le menu (convolution circulaire, pas de raccord). Crête à −1,5 dBFS environ.
  Le jeu les joue à −13 dB (`Music.AMBIANCE_DB`), plus bas que le menu.
- **Dans le jeu** : changer de planche fait un fondu enchaîné de 2,5 s vers l'ambiance du lieu d'arrivée. L'ancienne
  s'efface pendant que la nouvelle monte, puis disparaît. Rester sur un même lieu ne relance rien.
- **Refaire** : `python compose_ambiances.py musique [lieu …]` (même environnement que le menu, environ 20 s par
  morceau).

## Bruitages de passage (`bruitages/page_*.ogg`, 2026-12-08)

Une page qui se tourne, synthétisée par `outils/synth_page.py` sans enregistrement extérieur. Chaque variante dure de
0,55 à 0,85 s :
- le décollement : quelques craquements secs du bord du papier ;
- le glissement : un souffle de papier filtré dont la hauteur monte puis redescend, avec le léger battement d'une
  feuille qui fléchit ; il traverse de gauche à droite ;
- la retombée : un « flap » mat et bref.

Crête à −12 dBFS ; le jeu les joue à −4 dB (`Sfx.PAGE_DB`). Le premier affichage de l'atelier n'en joue pas. Une
première version (un souffle de vent et des feuilles, 2,4 à 3,6 s) a été jugée trop violente et remplacée le même jour.

## La coche du carnet (`bruitages/plume_*.ogg`, 2026-12-08)

Une plume qui trace une coche, synthétisée par `outils/synth_plume.py` sans enregistrement extérieur : un petit trait
qui descend, la plume à peine levée, puis un grand trait qui remonte. Chaque trait est un grattement aigu filtré,
avec les accrocs irréguliers de la pointe sur le grain du papier. Quatre variantes de 0,33 à 0,37 s, crête −14 dBFS.
Le jeu en joue une quand un objectif du carnet se coche.

## Gestes, cartes et petits motifs (2026-12-10)

**Bruitages des gestes** (`outils/synth_bruitages.py`, sans enregistrement extérieur, 3 ou 4 variantes chacun, crête
−12 dBFS) : l'éventail de cartes qui s'ouvre (rafale de petits claquements de carton qui traverse de gauche à droite),
la carte retournée (souffle bref puis claquement), l'arrosoir (ruissellement et petites bulles), le sécateur (deux
claquements métalliques), les graines semées (pluie de petits grains), la cueillette (« pop » et froissement), la
paille (craquements), l'arrachage (déchirement grave et terre qui retombe), le tampon d'inscription (choc mat), les
pièces (tintements inharmoniques), le clic des boutons (bois, très doux). Volumes de jeu dans `Sfx.CUES`.

**Petits motifs** (`outils/compose_jingles.py`, mêmes banques que les musiques, petite salle, crête −10 dBFS) : la
carte tirée (glockenspiel et harpe en arpège), la médaille (flûte et violons, accord tenu), la deuxième place
(clarinette qui descend), l'objectif accompli (deux notes de marimba), le trait trouvé (grappe de glockenspiel), le
nouveau labo (glissando de harpe et accord), la fin de semaine (deux notes de glockenspiel très douces).

**Dans le jeu** : semer, arroser, pailler, récolter, tailler, équilibrer, arracher ; inscrire une plante (tampon) ;
vendre ou livrer au Marché (pièces) ; croiser, modifier un génome, ouvrir un trait (trait) ; finir la semaine
(semaine, et objectif si une demande est accomplie) ; arriver dans un labo (labo) ; le tirage (éventail à chaque
paquet, carte à chaque retournement, carte tirée à la fin) ; le résultat du jury (médaille ou deuxième place) ; chaque
bouton (clic). L'auto-test vérifie que chaque son et chaque ambiance existe.

**Contrôlé sans écoute** : durée, crête, niveau moyen et centroïde spectral de chaque fichier (le tampon et
l'arrachage, d'abord trop aigus, ont été rééquilibrés vers le grave). À écouter en jeu.

## L'éditeur de génome (`bruitages/genome_*.ogg`, 2026-12-10)

Synthétisés par `outils/synth_genome.py`, sans enregistrement extérieur (bruit et sinusoïdes, comme les gestes), crête −12 dB :
- `genome_perle` : une perle de l'hélice choisie, un tintement de verre (0,5 s) ;
- `genome_charge` : le faisceau qui descend, un souffle filtré qui monte et une note qui glisse vers l'aigu (1,2 s) ;
- `genome_eclat` : la perle frappée, un accord de ré majeur en cloches de verre, un coup grave, une traîne scintillante (3,2 s) ;
- `genome_pousse` : la plante modifiée qui repousse, des tintements montants en ré pentatonique sur une nappe (5,5 s) ;
- `genome_chambre` : l'ambiance de la chambre, une boucle de 24 s (nappe grave qui respire, air) ; chaque fréquence fait un nombre entier de périodes sur la boucle, l'air est raccordé par un fondu enchaîné. Jouée à −15 dB sur le bus Musique ; la musique du lieu s'efface pendant ce temps.
- **Refaire** : `python synth_genome.py ../bruitages [nom …]` (environnement numpy + soundfile).
