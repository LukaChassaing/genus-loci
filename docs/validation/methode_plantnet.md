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
