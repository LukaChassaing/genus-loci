# Audio de Genus Loci : Seed Master

## Arborescence

- `musique/` : musiques de fond, jouées en boucle par `scripts/audio/music.gd` (classe `Music`).
  - `menu.ogg` : musique de l'écran titre, « Clairsève, matin de printemps ».
- `outils/` : de quoi refaire les musiques.
  - `compose_menu.py` : la partition et les instruments du thème du menu.

Le lecteur `Music` joue sur le bus « Musique » s'il existe, sinon sur « Master ». Il démarre avec un fondu
d'entrée de 2,5 s jusqu'à −8 dB. Il ne joue jamais dans les passes automatiques (`Game.is_automation()`) ni en
headless. Si le fichier manque, il se tait, avec un simple avertissement.

## Musique du menu (`musique/menu.ogg`)

**Composée et rendue dans le projet (2026-12-07), sans échantillon ni banque de sons : elle nous appartient
entièrement.**

Le morceau dure 104 s. Il est en ré majeur, à 92 BPM, sur 40 mesures, et se joue en boucle sans raccord.

| Section | Mesures | Mélodie |
|---|---|---|
| Intro | 4 | notes isolées au piano, harpe |
| A | 8 | thème au piano |
| A' | 8 | thème à la flûte |
| B | 8 | clarinette en si mineur, marimba en arpèges |
| A'' | 8 | flûte et piano à l'octave, cordes pleines |
| Coda | 4 | piano, retour vers l'intro |

- **Accompagnement** : cordes tenues, violoncelle en blanches, harpe en croches.
- **Instruments** : de petites synthèses additives (piano à partiels inharmoniques et marteau, trois scies
  désaccordées pour les cordes, flûte avec souffle, clarinette en harmoniques impairs, harpe et marimba à
  partiels amortis).
- **Salle** : une réverbération à convolution (RT60 ~2 s).
- **Boucle** : le rendu est circulaire, la queue de la fin retombe sur le début.
- **Refaire le morceau** : dans un environnement Python à part avec numpy et soundfile, lancer
  `python compose_menu.py musique/menu.ogg`. Le tirage est déterministe, avec une graine fixe.
- **Retoucher** : la partition est en clair dans le script (`MEL_A`, `SEC_B`, etc.), mesure par mesure.

### Essai Suno, abandonné

Le même jour, deux variantes ont été générées sur Suno avec le compte du propriétaire. Suno a d'abord été
bloqué par des vérifications Cloudflare dans le navigateur intégré ; la génération a ensuite abouti depuis
Chrome.

Le compte est sur l'offre gratuite : 0 téléchargement possible, et pas de droit d'usage commercial. Les
pistes sont restées sur Suno, et nous avons composé notre propre thème.
