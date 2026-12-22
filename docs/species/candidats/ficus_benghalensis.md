---
espece: Ficus benghalensis
id: ficus_benghalensis
nom_fr: figuier des banians
synonymes: figuier des Banyans
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Figuier des banians (*Ficus benghalensis*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 68 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année, couleur verte.
- Le livre l'appelle « figuier des Banyans ».
- Feuillage persistant, port très étalé.
- Des racines adventives descendent des branches et finissent par ressembler à des troncs (le dessin de la silhouette les montre).
- Feuilles ovales qui atteignent 20 cm, épaisses comme du cuir, d'un vert soutenu traversé de nervures claires.
- Le livre donne un minimum de 15 à 18 °C et aucun flocon : non rustique selon le livre.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 15 m de haut et tout l'étalement de l'échelle (22,5 m), cime large portée par plusieurs racines-troncs (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; plante toxique (point d'exclamation cerclé).

## Recherche avancée

À faire.

## Implémentation

À faire.

- **Ne peut pas être représenté fidèlement** : le jeu ne simule qu'un seul tronc (`ADDING_A_SPECIES.md` § 6, port multicaule impossible), donc les racines aériennes qui deviennent des troncs, ce qui fait le banian, n'ont pas de mécanisme. Un génome donnerait seulement un grand figuier étalé à un tronc.
- Le reste serait un feuillu persistant : le mécanisme existe (`deciduous: false` avec `leaf_longevity_years` supérieur à 1, `ADDING_A_SPECIES.md` § 3), mais aucun arbre `Broadleaf` du jeu ne s'en sert encore (seulement des arbustes, comme `rosa_sempervirens` et les sauges) : ce serait l'un des premiers feuillus persistants.
- Non rustique : il lui faudrait la serre chauffée prévue pour le mode libre, minimum 15 à 18 °C selon le livre.
