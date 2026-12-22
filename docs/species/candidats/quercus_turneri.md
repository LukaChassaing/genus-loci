---
espece: Quercus × turneri
id: quercus_turneri
nom_fr: chêne × turneri
synonymes: chêne turneri, chêne de Turner
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Chêne × turneri (*Quercus* × *turneri*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 69 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année, couleur verte.
- Hybride ; le livre ne donne pas ses parents. Ceux qu'on cite d'ordinaire sont le chêne vert (*Quercus ilex*) et le chêne pédonculé (*Quercus robur*, `quercus_robur` dans le jeu) [à sourcer].
- Nom du livre, calqué sur le latin ; « chêne de Turner » [à sourcer].
- Arbre dense, feuillage semi-persistant, cime arrondie.
- Ses feuilles lobées, épaisses et vert sombre, restent sur l'arbre jusqu'à ce que les nouvelles soient sur le point de sortir.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 17 m de haut et 13 m d'étalement, cime arrondie (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; très rustique (trois flocons, jusqu'à −15 °C).

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en approximation : chêne du même genre que `quercus_robur` ; feuillage semi-persistant gardé jusqu'à la sortie des nouvelles feuilles : deux approximations existent, `quercus_laurifolia` (caduc, feuilles tombées au 31 décembre) et `rosa_sempervirens` (`deciduous: false`, `leaf_longevity_years` 1,3) ; aucune ne garde les feuilles jusqu'au débourrement comme le dit le livre.
- Hybride : `data/taxonomy.ron` devra inscrire ses deux parents avec leur source.
