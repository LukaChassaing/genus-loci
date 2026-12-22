---
espece: Quercus suber
id: quercus_suber
nom_fr: chêne-liège
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Chêne-liège (*Quercus suber*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 69 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année, couleur verte.
- Feuillage persistant, cime arrondie.
- Écorce épaisse, faite de liège.
- Feuilles ovales au limbe épais : dessous grisâtre, dessus vert sombre et luisant.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 17 m de haut et 15 m d'étalement, cime ronde sur un tronc court (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; rustique (deux flocons, jusqu'à −5 °C).
- Parent cité de *Quercus* × *hispanica* (voir `quercus_hispanica.md`) [à sourcer].

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en partie : feuillu persistant : le mécanisme existe (`deciduous: false` avec `leaf_longevity_years` supérieur à 1, `ADDING_A_SPECIES.md` § 3), mais aucun arbre `Broadleaf` du jeu ne s'en sert encore (seulement des arbustes, comme `rosa_sempervirens` et les sauges) : ce serait l'un des premiers feuillus persistants.
- Écorce de liège : le guide n'a que le rendu de `bark` (couleurs, `fissures`) ; aucun trait pour l'épaisseur du liège.
- Rusticité : deux flocons (jusqu'à −5 °C) : l'endurcissement au froid et le gel du bois ne sont pas modélisés (`ADDING_A_SPECIES.md` § 6), la limite de rusticité du livre ne serait donc pas simulée.
