---
espece: Ficus elastica
id: ficus_elastica
nom_fr: caoutchouc
synonymes: figuier caoutchouc
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Caoutchouc (*Ficus elastica*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 68 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année. Couleur non lue : le carré « vert » ne commence qu'à la colonne de *Ficus benghalensis*, et le haut des deux premières colonnes de la page n'est pas visible sur les photos [à vérifier].
- Fiche du cultivar ‘Doescheri’ (« caoutchouc ‘Doescheri’ » dans le livre) ; l'espèce n'a pas de fiche à part. « Figuier caoutchouc » [à sourcer].
- Pousse vite ; d'abord dressé, il s'étale ensuite.
- Grandes feuilles persistantes, entre l'oblong et l'ovale, épaisses et luisantes ; fond vert foncé taché de vert-gris, de jaune et de blanc (‘Doescheri’).
- Le livre donne un minimum de 10 °C et aucun flocon : non rustique selon le livre.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 18 m de haut et 12 m d'étalement, cime arrondie (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; plante toxique (point d'exclamation cerclé) ; Award of Garden Merit.
- Le cultivar ‘Doescheri’ est noté dans le tableau des variétés réelles de `docs/species/candidats.md`.

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en partie : feuillu persistant : le mécanisme existe (`deciduous: false` avec `leaf_longevity_years` supérieur à 1, `ADDING_A_SPECIES.md` § 3), mais aucun arbre `Broadleaf` du jeu ne s'en sert encore (seulement des arbustes, comme `rosa_sempervirens` et les sauges) : ce serait l'un des premiers feuillus persistants.
- Panachure de ‘Doescheri’ : à vérifier si le rendu des feuilles sait la dessiner.
- Non rustique : il lui faudrait la serre chauffée prévue pour le mode libre, minimum 10 °C selon le livre.
