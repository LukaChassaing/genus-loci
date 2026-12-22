---
espece: Macadamia integrifolia
id: macadamia_integrifolia
nom_fr: noyer du Queensland
synonymes: macadamia
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Noyer du Queensland (*Macadamia integrifolia*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 69 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année, couleur verte.
- Feuillage persistant, port étalé.
- Ses noix brunes se mangent ; elles mûrissent à l'automne.
- Feuilles coriaces, un peu brillantes, groupées en verticilles.
- Au printemps, petites fleurs jaune crème en panicules.
- Le livre donne un minimum de 10 à 13 °C et aucun flocon : non rustique selon le livre.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 16 m de haut et 15 m d'étalement, cime large et ronde (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol humide.

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en partie : feuillu persistant : le mécanisme existe (`deciduous: false` avec `leaf_longevity_years` supérieur à 1, `ADDING_A_SPECIES.md` § 3), mais aucun arbre `Broadleaf` du jeu ne s'en sert encore (seulement des arbustes, comme `rosa_sempervirens` et les sauges) : ce serait l'un des premiers feuillus persistants.
- Catégorie : noix comestibles ; `juglans_regia` est rangé en `FruitTree`, le noyer du Queensland pourrait l'être aussi. Les noix sont dessinées comme des fruits ronds (`ADDING_A_SPECIES.md` § 6).
- Feuilles en verticilles : le guide n'a que `phyllotaxis_deg` et `whorled` (ce dernier pour les branches latérales) ; à vérifier.
- Non rustique : il lui faudrait la serre chauffée prévue pour le mode libre, minimum 10 à 13 °C selon le livre.
