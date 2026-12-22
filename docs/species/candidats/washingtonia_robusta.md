---
espece: Washingtonia robusta
id: washingtonia_robusta
nom_fr: palmier du Mexique
synonymes: washingtonia du Mexique
categorie: Palmiers  # aucune catégorie d'arbre du jeu ne convient (voir Implémentation)
recherche_avancee: à faire  # à faire | faite (date, nombre de sources)
implementation: à faire  # à faire | faite (commit) | écartée (raison)
---

# Palmier du Mexique (*Washingtonia robusta*)

## Larousse des plantes & fleurs de jardin, rubrique « Arbres grande taille, intérêt hivernal / toute l'année » (photos du propriétaire, 2026-12-22)

Faits relevés avec nos mots, jamais le texte du livre. Page 69 [page à vérifier].

- Rubrique : arbres de grande taille (plus de 15 m, classes de la p. 59), intérêt hivernal ou toute l'année, couleur verte.
- Le livre ne donne pas de nom français ; « palmier du Mexique » ou « washingtonia du Mexique » [à sourcer].
- Palmier qui pousse vite ; palmes persistantes larges, ouvertes en éventail.
- Floraison d'été : fleurs minuscules, blanc crème, portées par de longs pédoncules.
- Fruits noirs (drupes) en hiver et au printemps.
- Le livre donne un minimum de 10 °C et aucun flocon : non rustique selon le livre.
- Silhouette : dessinée sur une échelle de 0 à 30 m (hauteur) et 22,5 m (étalement) ; lue à l'œil sur la photo, environ 15 m de haut, silhouette de palmier : stipe fin et touffe de palmes au sommet (lecture approximative, pas une valeur publiée).
- Pictogrammes (légende p. 8) : aime le soleil ; sol bien drainé.

## Recherche avancée

À faire.

## Implémentation

À faire.

- Moteur actuel : **le modèle d'arbre du jeu (catégories `Broadleaf`, `FruitTree`, `Conifer`) ne peut pas le représenter**. Ce modèle fait pousser un arbre ramifié : bourgeons latéraux, branches, cernes annuels. Un palmier est une monocotylédone à tige unique (stipe) sans ramification ni épaississement secondaire, avec une couronne de grandes palmes au sommet [à sourcer]. Le livre lui-même le dessine avec une silhouette de palmier, différente de celle des arbres. Il faudrait un autre modèle de plante dans le code, pas un génome de plus. Non rustique en plus : serre chauffée du mode libre, minimum 10 °C selon le livre.
