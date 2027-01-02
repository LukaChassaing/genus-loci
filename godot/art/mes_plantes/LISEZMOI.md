# Planche « Mes plantes »

`jardin.jpg` (1536×1024) : le fond de la page « Mes plantes » (scripts/my_plants_screen.gd). Générée le 2026-12-29 avec
le module d'images de ChatGPT (compte du propriétaire), en joignant `art/atelier/atelier_serres.jpg` et
`art/atelier/grainotheque.jpg` comme modèles de style (huile empâtée, couteau, lumière dorée). Retouchée le même jour
par ChatGPT : la verrière, incohérente, a été retirée ; c'est un jardin clos à ciel ouvert.

Le carré de terre vide en bas à droite (pot vide, plantoir, sachet, transplantoir) reçoit le bouton « Ajouter une plante » (une `etiquette.png` au sceau « + ») :
`MyPlantsScreen.BUTTON_AT` donne son centre en fraction de l'image.

`sceau_graine.png`, `sceau_plant.png`, `sceau_croiser.png`, `sceau_ogm.png` (256×256 chacun, fond transparent) : sceaux ronds verts à motif crème (sachet de graines, plant en pot, deux fleurs aux tiges croisées, double hélice de perles), découpés d'une seule image. Peints par ChatGPT le 2026-12-31 avec `jardin.jpg` et l'ancien cartouche du bouton comme modèles de style.

`papier.png` (870×1167, fond transparent) : feuille de papier chiffon crème aux bords ébarbés, sans cadre ni ombre, intérieur uni pour du texte sombre, pour un NinePatchRect. Peinte par ChatGPT le 2027-01-02 avec `jardin.jpg` et `sceau_graine.png` comme modèles de style (original 1083×1453, réduit sans déformation). Boîte opaque (alpha > 40) : (6, 6)-(862, 1157). Bord ébarbé mesuré hors coins : la silhouette commence entre 6 et 35 px du bord de l'image (médiane 18-22 px), le papier est plein à 20-24 px (médiane) et au plus 36 px ; le bourrelet peint du bord déborde vers l'intérieur jusqu'à 45-55 px environ. Les coins arrondis s'étendent sur environ 60 px (diagonale transparente 31-39 px). Régler les marges du 9-slice à 64 px.

`etiquette.png` (1200×400, fond transparent) : étiquette de pépinière en terre cuite claire, extrémités arrondies, un creux rond vide à gauche pour un sceau, le reste lisse pour du texte brun foncé (contraste 7,3:1 avec #3b2416). Peinte par ChatGPT le 2027-01-02 avec `jardin.jpg` et `sceau_graine.png` comme modèles de style (original 2172×724, rogné à l'étiquette puis réduit à 1200 px de large, centré verticalement). Boîte opaque (alpha > 40) : (2, 53)-(1198, 347), soit 0,2 %-99,8 % de la largeur et 13 %-87 % de la hauteur. Creux : centre (188, 201) px, soit 15,7 % de la largeur et 50,3 % de la hauteur ; diamètre au bord de la lèvre 226 px (18,8 % de la largeur, 56,5 % de la hauteur). Un sceau de 204 px (17 % de la largeur) centré sur ce point tombe dans le creux. Texte : à partir de 30 % de la largeur environ.

`sceau_plus.png` (256×256, fond transparent) : sceau rond vert à motif crème, un « + » épais, même style que `sceau_graine.png`. Peint par ChatGPT le 2027-01-02 avec `sceau_graine.png` et `jardin.jpg` comme modèles de style (original 1254×1254), cadré comme les autres sceaux : boîte opaque (6, 5)-(250, 251).

Les PNG de ChatGPT ont un intérieur opaque à 98 % seulement (alpha 247-253) ; pour ces trois images l'alpha a été rehaussé (× 255/247) pour que l'intérieur soit plein.


Le 2027-01-02, l'ancien cadre brun-orangé (parchemin bordé de terre cuite, cartouches à bordure peinte, bouton au
« + » peint) a été remplacé par `papier.png`, `etiquette.png` et `sceau_plus.png` : le cadre ne représentait rien.
Ces images sont celles du kit papier (scripts/paper_kit.gd, paper_sheet.gd, tag_button.gd) : toute page de papier
s'en sert, avec les mesures ci-dessus (TagButton, PaperSheet).
