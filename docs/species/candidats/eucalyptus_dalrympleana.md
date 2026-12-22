---
espece: Eucalyptus dalrympleana
id: eucalyptus_dalrympleana
nom_fr: eucalyptus dalrympleana
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Eucalyptus dalrympleana (*Eucalyptus dalrympleana*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 68 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année. Couleur non lue : le carré « vert » ne commence qu'à la colonne de *Ficus benghalensis*, et le haut des deux premières colonnes de la page n'est pas visible sur les photos [à vérifier].
- Le livre ne donne pas de nom français ; un nom d'usage reste à trouver [à sourcer].
- Arbre vigoureux, feuillage persistant.
- Écorce blanc crème quand elle est jeune, qui passe au gris rosé puis se détache par plaques.
- Feuillage pendant, fait de feuilles longues et étroites.
- Fleurs blanches de la fin de l'été à l'automne.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 19 m de haut et 9 m d'étalement, port conique à ovale (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; rustique (deux flocons, jusqu'à −5 °C) ; Award of Garden Merit.

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en partie : feuillu persistant : le mécanisme existe (`deciduous: false` avec `leaf_longevity_years` supérieur à 1, `ADDING_A_SPECIES.md` § 3), mais aucun arbre `Broadleaf` du jeu ne s'en sert encore (seulement des arbustes, comme `rosa_sempervirens` et les sauges) : ce serait l'un des premiers feuillus persistants.
- L'écorce qui pèle ne se rend que par les couleurs de `bark` (rendu seul).
- Rusticité : deux flocons (jusqu'à −5 °C) : l'endurcissement au froid et le gel du bois ne sont pas modélisés (`ADDING_A_SPECIES.md` § 6), la limite de rusticité du livre ne serait donc pas simulée.
