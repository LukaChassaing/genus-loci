---
espece: Eucalyptus gunnii
id: eucalyptus_gunnii
nom_fr: gommier cidre
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Gommier cidre (*Eucalyptus gunnii*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 68 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année. Couleur non lue : le carré « vert » ne commence qu'à la colonne de *Ficus benghalensis*, et le haut des deux premières colonnes de la page n'est pas visible sur les photos [à vérifier].
- Le livre ne donne pas de nom français ; « gommier cidre » [à sourcer].
- Arbre conique, feuillage persistant.
- Écorce qui s'exfolie, crème, rosée et brune.
- Le feuillage change avec l'âge des feuilles : bleu argenté quand elles sont jeunes, bleu-vert ensuite.
- Au cœur de l'été, fleurs blanches garnies de nombreuses étamines.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 23 m de haut et 8 m d'étalement, port conique (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; rustique (deux flocons, jusqu'à −5 °C) ; Award of Garden Merit.

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en partie : feuillu persistant : le mécanisme existe (`deciduous: false` avec `leaf_longevity_years` supérieur à 1, `ADDING_A_SPECIES.md` § 3), mais aucun arbre `Broadleaf` du jeu ne s'en sert encore (seulement des arbustes, comme `rosa_sempervirens` et les sauges) : ce serait l'un des premiers feuillus persistants.
- Feuilles jeunes et adultes de couleurs différentes : le guide ne décrit aucun trait de feuillage juvénile distinct [à vérifier dans le code].
- L'écorce qui s'exfolie ne se rend que par les couleurs de `bark` (rendu seul).
- Rusticité : deux flocons (jusqu'à −5 °C) : l'endurcissement au froid et le gel du bois ne sont pas modélisés (`ADDING_A_SPECIES.md` § 6), la limite de rusticité du livre ne serait donc pas simulée.
