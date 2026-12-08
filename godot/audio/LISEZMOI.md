# Audio de Genus Loci : Seed Master

## Arborescence

- `musique/` : musiques de fond, jouées en boucle par `scripts/audio/music.gd` (classe `Music`).
  - `menu.ogg` : musique de l'écran titre, « Clairsève, matin de printemps ».
- `outils/` : de quoi refaire les musiques.
  - `compose_menu.py` : la partition du thème du menu et l'échantillonneur qui la joue.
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
