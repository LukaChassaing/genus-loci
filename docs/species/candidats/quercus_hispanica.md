---
espece: Quercus × hispanica
id: quercus_hispanica
nom_fr: chêne × hispanica
synonymes: chêne Lucombeana, chêne de Lucombe
categorie: Feuillus
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Chêne × hispanica (*Quercus* × *hispanica*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 69 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année, couleur verte.
- Fiche du cultivar ‘Lucombeana’ (« chêne ‘Lucombeana’ » dans le livre) ; l'hybride n'a pas de fiche à part.
- Hybride ; le livre ne donne pas ses parents. Ceux qu'on cite d'ordinaire sont le chêne chevelu (*Quercus cerris*) et le chêne-liège (*Quercus suber*, candidate de la même page) [à sourcer].
- Nom français de l'espèce calqué sur le latin ; un nom d'usage reste à trouver [à sourcer].
- Feuillage semi-persistant, port étalé.
- Dessous des feuilles gris, dessus vert sombre et luisant ; bord denté.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 21 m de haut et 15 m d'étalement, port ovale large (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé ; très rustique (trois flocons, jusqu'à −15 °C) ; Award of Garden Merit.
- Le cultivar ‘Lucombeana’ est noté dans le tableau des variétés réelles de `docs/species/candidats.md`.

## Recherche avancée

À faire.

## Implémentation

À faire.

- Représentable en approximation : chêne du même genre que `quercus_robur` ; feuillage semi-persistant gardé jusqu'à la sortie des nouvelles feuilles : deux approximations existent, `quercus_laurifolia` (caduc, feuilles tombées au 31 décembre) et `rosa_sempervirens` (`deciduous: false`, `leaf_longevity_years` 1,3) ; aucune ne garde les feuilles jusqu'au débourrement comme le dit le livre.
- Hybride : `data/taxonomy.ron` devra inscrire ses deux parents avec leur source.
