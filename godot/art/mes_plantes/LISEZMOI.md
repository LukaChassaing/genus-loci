# Planche « Mes plantes »

`jardin.jpg` (1536×1024) : le fond de la page « Mes plantes » (scripts/my_plants_screen.gd). Générée le 2026-12-29 avec
le module d'images de ChatGPT (compte du propriétaire), en joignant `art/atelier/atelier_serres.jpg` et
`art/atelier/grainotheque.jpg` comme modèles de style (huile empâtée, couteau, lumière dorée). Retouchée le même jour
par ChatGPT : la verrière, incohérente, a été retirée ; c'est un jardin clos à ciel ouvert.

Le carré de terre vide en bas à droite (pot vide, plantoir, sachet, transplantoir) reçoit le bouton « Ajouter une plante » :
`MyPlantsScreen.BUTTON_AT` donne son centre en fraction de l'image.

`bouton_ajouter.png` (1200×400, fond transparent) : le cartouche du bouton « Ajouter une plante », peint par ChatGPT le
2026-12-29 avec `jardin.jpg` comme modèle de style. Le « + » est peint ; le texte est posé par le jeu sur la partie lisse
(de 34 % à 95 % de la largeur, centrée à 55 % de la hauteur).

`cartouche_vierge.png` (1200×400, fond transparent) : le même cartouche sans le sceau « + » ; à gauche un creux rond vide pour y poser un sceau, un peu de lierre sur le bord gauche. Peint par ChatGPT le 2026-12-31 avec `bouton_ajouter.png` et `jardin.jpg` comme modèles de style. Le cartouche rogné (1152×277) est centré verticalement.

`sceau_graine.png`, `sceau_plant.png`, `sceau_croiser.png`, `sceau_ogm.png` (256×256 chacun, fond transparent) : sceaux ronds verts à motif crème (sachet de graines, plant en pot, deux fleurs aux tiges croisées, double hélice de perles), découpés d'une seule image. Peints par ChatGPT le 2026-12-31 avec `bouton_ajouter.png` et `jardin.jpg` comme modèles de style.

`parchemin.png` (870×1167, fond transparent) : panneau de parchemin crème bordé de terre cuite, intérieur uni, pour un NinePatchRect. Peint par ChatGPT le 2026-12-31 avec `bouton_ajouter.png` et `jardin.jpg` comme modèles de style. Bord terre cuite mesuré : 29-30 px à gauche et à droite, 33-37 px en haut, 26-36 px en bas (environ 30 px). Les coins arrondis s'étendent sur environ 120 px : régler les marges du 9-slice à 128 px au moins pour ne pas étirer les coins.
