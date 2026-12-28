# Méthode : rapprocher un rendu de Pl@ntNet avec des photos de référence

Pl@ntNet juge l'espèce (`scripts/banc_plantnet.py`), mais une requête coûte du quota (500 par jour), et le verdict
« échec » ne dit pas ce qui manque. Avant de corriger un organe, on compare le rendu à de vraies photos, localement et
sans requête. On n'envoie au juge que les variantes qui se rapprochent des photos.

## 1. Références : de vraies photos, étalonnées

    scripts/refs_commons.py <id> <organe> [--n 6]
    scripts/banc_plantnet.py --ici target/plantnet/refs/<id>/<organe> target/plantnet/refs/<id>/<organe>

Le premier script télécharge des photos de Commons sous licence CC0 ou CC BY seulement. Le second les fait juger une
fois : c'est l'étalonnage, qui coûte une requête par photo et se fait une seule fois. Une photo que Pl@ntNet ne
reconnaît pas n'est pas une référence ; `banc_reference.py` l'écarte.

Leurs scores donnent la cible. Pommier, fleur, le 2026-12-28 : 6 photos sur 6 reconnues, le score du genre entre
0,44 et 0,65.

## 2. Mesures locales et planche, sans requête

    scripts/banc_reference.py <dossier des vues> <id> <organe>

Le script compare chaque vue aux références sur plusieurs mesures :

- la part et la teinte du feuillage vert ;
- la part de l'organe dans l'image ;
- le contraste, la saturation et les contours.

Il signale les écarts de plus de 2 écarts types et produit une planche, avec les références en haut et les vues en
bas.

On corrige d'abord ce qui est signalé, en relançant seulement la capture et ce script. On n'envoie au juge que
lorsque les écarts marqués ont disparu ou nettement diminué.

Exemple, pommier, fleur (rendu `fp5`, 2026-12-28) :

| Mesure | Références | Rendu |
|---|---|---|
| Part des fleurs dans l'image | 26 % | 4 à 6 % |
| Contraste | 0,20 | 0,13 |
| Clarté des feuilles | 0,24 | 0,42 à 0,48 |
| Teinte des feuilles | 90° | 75 à 79° |

Cadrage trop large, image terne, feuilles trop claires et trop jaunes : vingt variantes de pétales envoyées au juge
n'y avaient rien changé, puisqu'elles ne touchaient à rien de tout cela.

## 3. Le juge, avec un score continu

`banc_plantnet.py` note, en plus du verdict, les scores du genre et de la famille attendus parmi les 20 réponses.
Il garde aussi la réponse brute (`reponses/`, sans la clé), pour la relire sans nouvelle requête.

Une variante se compare à une autre par son score de genre, qui bouge même quand le verdict ne bouge pas. Deux
précautions :

- **Témoins.** Garder dans chaque passe une espèce déjà reconnue (marronnier, poirier) ; si son score baisse, la
  modification a un effet général.
- **Même arbre.** Une copie temporaire d'une espèce (`data/species/<id>_x*.ron`) change le registre et parfois la
  vue choisie. Deux variantes ne se comparent qu'à vue identique ; à défaut, sur plusieurs vues.

## 4. Montages de diagnostic, quand la cause est floue

Recoller un organe photographié (une découpe CC0) sur le fond du rendu, puis sur un fond de photo flouté, sépare
l'organe de son contexte. Pommier, 2026-12-28 :

| Montage | Résultat |
|---|---|
| Fleur photo sur fond réel | *Malus*, rang 2 |
| La même fleur sur notre scène | rang 17, *Rhododendron* |

C'était donc le contexte, feuillage et cadrage, qui égarait le juge, et non la fleur.

## 5. Juger le modèle, pas une vue

    scripts/banc_modele.sh <dossier> <id1,id2> [organe] [graines] [vues] [--local]

Le banc fait pousser plusieurs arbres de graines différentes (`DENDRO_PLANTNET_GRAINE`). Pour chaque arbre, il tire
des vues au hasard (`DENDRO_PLANTNET_ALEA`) :

- l'angle, dans ±60° du côté éclairé ;
- la hauteur de la caméra ;
- un cadre de 0,8 à 1,4 fois celui de l'organe.

Les tirages sont reproductibles. Le banc compare ensuite chaque vue aux références, la fait juger, puis donne un
bilan par espèce : la part des vues reconnues au genre au moins, la part à l'espèce dans les cinq premières, et le
score moyen du genre.

Les règles de prise de vue valent pour toutes les espèces et ne se retouchent jamais pour en faire passer une :

- le bouquet ou le corymbe cadré à 1,6 fois son étendue ;
- l'éclairage (`AMBIANT`, `EXPOSITION`) ;
- le jour de la plus belle floraison, cherché sur les trois dernières années (`ANNEES_FLEUR`).

Une correction va dans le modèle (géométrie, caractères, shaders, textures), jamais dans la caméra.

**Ce qu'on peut attendre** (étalonnage du 2026-12-28, vraies photos de fleurs) :

| Espèce | Vraies photos de fleurs |
|---|---|
| Pommier | espèce, 6 photos sur 6 (5 au rang 1, 1 au rang 2) |
| Poirier | espèce, 4 photos sur 5 |
| Pêcher | espèce, 4 photos sur 5 (la 5e au rang 2) |
| Merisier | genre seulement, 5 photos sur 5 |
| Églantier | genre, espèce dans les 5 premières sur 4 photos sur 5 |

Pour les rosiers sauvages, la cible réaliste est donc le genre, avec l'espèce dans les cinq premières.

**Où en est le modèle** (fleurs, 2 arbres × 3 vues par espèce, part des vues reconnues au moins au genre) :

| Espèce | m0 (base) | m3 (2026-12-28) |
|---|---|---|
| Pommier | 0 % | 0 % |
| Poirier | 0 % | 0 % |
| Pêcher | 67 % | 50 % |
| Merisier | 0 % | 0 % (l'espèce apparaît du rang 4 au rang 20) |
| Églantier | 0 % | 17 % (83 % quand il était cadré sur ses feuilles) |
