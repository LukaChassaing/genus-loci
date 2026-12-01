# Essai caméra A' (2050 et 2100), en pause

Date : 2026-11-30. Ce dossier garde ce que l'agent `controle-planches` a préparé pour reprendre la paire 2050 / 2100 en caméra A' (`docs/jeu/canon_visuel.md` §3). Il est en pause parce que les heures Fast de Midjourney sont épuisées. Le propriétaire choisit un abonnement avant de reprendre.

## Où en est l'essai

1. **Caméra A (lots v11 à v13)** : 48 candidates, toutes refusées. Au cadrage de 1950, le petit dôme ne tient pas dans le cadre. Le propriétaire a donc choisi de reculer la caméra (A').
2. **Caméra A' (lots v14 à v18)** : une paire conforme au canon. La géométrie est cohérente d'une planche à l'autre : même dôme, même place de l'Arbre, même labo.
   - `retenues/2050_v17e3_retouche_anneau.webp` : la 2050. Elle a été retouchée à la main en PIL : un pan d'anneau est recopié devant le pied du tronc.
   - `retenues/2100_v18c2.webp` : la 2100, faite par `--edit` d'une composition posée sur cette 2050.
   - Le propriétaire a demandé deux corrections :
     - **le style**, revenu vers `ref_ferme_1950` (l'ancienne, aujourd'hui `ref_ferme_1950_v1_maison_blanche`) : moins de nuages orangés, pas de champ en aplat ;
     - **un Arbre plus massif** : 0,55 à 0,6 de la hauteur du dôme, une couronne large et basse, un tronc épais.
3. **Lot v19 (2050), prêt mais non généré** :
   - les compositions sont `maquettes/compo_v19_d2.png` (Arbre / dôme 0,58, déjà téléversée sur `https://s.mj.run/v52Fyhb9uo8`) et `maquettes/compo_v19_d2_b.png` (0,61, à téléverser) ;
   - elles sont faites par `scripts/arbre_massif.py` à partir de `retenues/2050_base_v15d2.webp`, la base aux nuages crème ;
   - les prompts sont dans `prompts/prompts_v19.json`.

     | Job | Composition | `--sw` |
     |---|---|---|
     | a | `compo_v19_d2` | 200 |
     | b | `compo_v19_d2` | 150 |
     | c | `compo_v19_d2_b` | 200 |
     | d | `compo_v19_d2` | 250 |

   - Tous les jobs sont en `--edit`, avec `--sref` style + `ref_ferme_1950`.
   - En mode Relax, ajouter `--relax` à chaque prompt.
4. **Ensuite, 2100** : partir de la 2050 retenue. **Revu le 2026-12-01** : l'Arbre est désormais au cœur de la Flèche (`canon_visuel.md` §2). Plus de Flèche à 0,87 de la largeur : la 2100 montre le socle de la Flèche qui commence à se refermer autour du petit dôme [proposition]. `retenues/2100_v18c2.webp` et `scripts/compo_v18.py` ne sont donc plus conformes au canon, sauf pour la résille ténue (opacité autour de 26).

## Contenu

- `scripts/` contient :
  - `maquette_ap.py`, la maquette d'échelle A' ;
  - `arbre_massif.py`, qui agrandit l'Arbre sur une base peinte ;
  - `compo_*.py`, pour la Flèche et la résille ;
  - `prompts_v*.py`, qui génèrent les JSON.

  Tous prennent leurs chemins en arguments.
- `prompts/` : les prompts soumis (`prompts_v*.json`) et les prompts réellement exécutés par Midjourney (`executed_*.json`). Midjourney réécrit les prompts dont le texte descriptif dépasse environ 750 caractères.
- `maquettes/` : les maquettes A' et les compositions v19.
- `retenues/` : la paire, la 2050 brute avant retouche, la base v15 et la vignette `v15_2050a_0`. Cette dernière est conforme au canon, mais elle ne forme pas de série avec la 2100.

Les outils du navigateur (`recv.py`, `mj_helpers.js`, `planche_contact.py`) sont dans `../outils/`.
