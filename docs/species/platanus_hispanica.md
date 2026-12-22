# Platanus × hispanica (platane commun) — fiche de traits

Jeu de référence : `data/validation/platanus_hispanica.ron` (160 entrées, dont 10 entrées d'absence). Génome : `data/species/platanus_hispanica.ron` (parti de `acer_pseudoplatanus.ron`, grand feuillu à feuille palmée lobée, bois à pores diffus et écorce en plaques, avec la liste complète des champs de `celtis_australis.ron` ; puis rendu plus rapide, à feuilles alternes, à rameaux en zigzag et à boules de fruits pendantes). Faits détaillés, sources et photos libres : `docs/species/candidats/platanus_hispanica.md`.

Hybride cultivé *P. occidentalis* × *P. orientalis* (Trees and Shrubs Online) : aucun arbre sauvage, seulement des arbres plantés (alignements, places, parcs) et quelques semis spontanés en friche. Synonymes : *P.* × *acerifolia*, *P. hybrida*. Famille des Platanacées (APG IV, déjà chez Cronquist), genre *Platanus* ajouté au jeu avec cette espèce ; l'hybride et ses deux parents sont notés dans `data/taxonomy.ron` (parents absents du jeu, affichés grisés).

## Port et architecture
- Pyramidal jeune, puis ouvert et étalé (NC State, Virginia Tech) ; couronne large et haute en dôme sur un tronc continu (Berlin) ; long tronc droit (Van den Berk) ; rameaux en zigzag (NC State, Berlin). Taille en têtard tous les 3 à 6 ans (Wikipédia).
- Le moteur garde une tige dominante jusqu'à 8 ans (dominance apicale 0,75), puis 0,52 à partir de 25 ans ; feuilles alternes en spirale (137,5°), zigzag de 12°. Largeur / hauteur 0,40 à 20 ans, 0,52 à 40 ans, 0,67 à 100 ans, 0,82 à 240 ans. Capture d'été à 40 ans : houppier ovale haut sur un tronc droit gris clair.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 20-30 (35) m ; 21-30 m ; 20-35 m ; environ 30 m ; environ 35 m ; 20-40 m ; plus de 15 m (classe « grande taille ») | Van den Berk, NC State, Wood Database, Virginia Tech, Berlin, Wikipédia, Larousse (calibré : 29,4 m à 240 ans, âge adulte du banc) |
| records | plus de 52 m (Pau) ; près de 50 m (Bryanston) ; 40 m à Londres ; 55 m annoncés (Pont-Saint-Esprit) | Trees and Shrubs Online, Wikipédia (non atteints : 30-31 m à 400 ans) |
| croissance (arbres de ville, Bayreuth) | 8,9 m et 13,3 cm sous 20 ans ; 15,3 m et 31,8 cm à 20-40 ans ; 19,1 m et 48,2 cm à 40-60 ans ; 21,6 m et 69,6 cm à 60-80 ans ; 27,2 m et 92,9 cm après 80 ans | Cailliau 2016 (calibré : 7,4 m et 9 cm à 10 ans, 17,1 m et 36 cm à 30 ans, 21,2 m et 57 cm à 50 ans, 24,2 m et 73 cm à 70 ans, 25,9 m et 86 cm à 90 ans) |
| diamètre des vieux arbres | 2,2-2,9 m (Royaume-Uni, Irlande), 2,40 m à 208 ans (Magdalen College) ; 1-1,5 m | Trees and Shrubs Online, Wood Database (159 cm à 240 ans, 1,9-2,2 m au plus en 400 ans ; 146 cm à 208 ans) |
| houppier | 18-25 m ; 18-23 m ; 24 m ; 19,8 m (16,3-26,8) après 80 ans en ville | Van den Berk, NC State, Virginia Tech, Cailliau (16,9 m à 90 ans, 23,8 m à 240 ans) |
| longévité | aucune valeur fiable ; arbres plantés en 1668 et vers 1660 encore vivants | Trees and Shrubs Online (un seul tronc mort en 400 ans sur 5 graines : série censurée) |
| feuille | alterne, palmée, 3-5 lobes (parfois 7) ; limbe de 10-20 × 12-25 cm, pétiole de 3-10 cm ; lobes à dents pointues ; coriace | Trees and Shrubs Online, Wikipédia, Berlin, NC State, Van den Berk (16 × 20 cm, 5 lobes, dentée 0,45) |
| indice foliaire | LAI de 2,55 pour des platanes non taillés | Hipps et al. 2014, cité par Cailliau (`crown_lai` 2,55) |
| débourrement | début d'ouverture des bourgeons du 7 mars au 13 avril ; feuilles qui s'ouvrent du 2 avril au 6 mai ; feuilles adultes du 17 avril au 1er juin (Sarajevo) | Memišević Hodžić & Ballian 2022 (jour 102 en moyenne à Rennes, base 0) |
| floraison | avril, avec les feuilles ; mai ; pollen à Poznań à partir du 23 avril-6 mai ; en mars en Andalousie | Utah State, Van den Berk, Berlin, Nowak et al. 2012, Alcázar et al. 2011 (pleine floraison au jour 125) |
| fruits | boules d'akènes de 2-3 cm, environ 30 mm (25-45 mm), 2 par axe le plus souvent (2-4, jusqu'à 6) ; mûres et brunes en octobre, gardées l'hiver | Wikipédia, Berlin, Trees and Shrubs Online, Van den Berk, NC State, Utah State (3 cm, mûres au jour 289) |
| automne | brun-jaune ; jaune-brun, cuivre ou or ; pas de rouge | Van den Berk, Utah State, NC State (à l'œil) |
| ombre, sécheresse, engorgement | 3 ; 3,35 ± 0,35 ; 2,63 ± 0,37 (échelle 0-5) ; supporte une inondation brève et longue | Niinemets & Valladares 2006, Van den Berk (0,60, 0,67 et 0,53) |
| sol | tous sols, pas trop calcaires ; pH 3,7-8,2 ; sol humide à sec ; pavage, sel, pollution et sol tassé supportés ; bien drainé | Van den Berk, Virginia Tech, Cailliau, Larousse (réponse au pH estimée, optimum 5,0-7,8) |
| racines | superficielles, soulèvent le pavé | Van den Berk, Virginia Tech, Cailliau (estimé : pivot faible, 2,5 m) |
| rusticité | −15 °C (trois flocons) ; RHS H6 ; zone USDA 6a ; zones 4-9, 5-8 ou 5 | Larousse p. 8, RHS, Van den Berk, NC State, Utah State, Virginia Tech, Trees and Shrubs Online (non modélisé) |
| bois | 560 kg/m³ sec, densité basale 0,46 ; MOR 74,7 MPa et MOE 8,9 GPa secs | Wood Database, source secondaire (densité 460 kg/m³ en proxy ; bois vert estimé) |
| toxicité | toxique (pictogramme) ; « en général non toxique » | Larousse, Van den Berk (divergence gardée) |

## Particularités
- **Écorce en plaques** : l'écorce se détache en grandes plaques et laisse une mosaïque crème, vert olive et grise. Le moteur n'a ni desquamation ni marbrure : l'écorce est dessinée gris-vert pâle et lisse.
- **Arbres de ville** : la seule courbe de croissance publiée vient d'arbres plantés en ville (rues, places et parcs mélangés) ; le moteur simule un arbre isolé.
- **Fruits d'hiver** : les boules restent sur l'arbre jusqu'au printemps ; dans le jeu elles disparaissent le 31 décembre et sont dessinées comme des fruits ronds.
- **Taille** : supporte la taille sévère et le têtard ; c'est au joueur ou à la joueuse de tailler (forte banque de bourgeons latents, 0,8).

## Non trouvé
Longueur de la pousse annuelle ; angle des branches ; date de chute des feuilles ; porosité des cernes ; profondeur racinaire ; seuil de gel des jeunes feuilles et des fleurs ; âge des premières fleurs ; masse d'une boule de fruits ; type de mycorhize ; longévité maximale fiable ; bois vert et densité basale d'une source primaire.
