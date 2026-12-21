# Quercus castaneifolia (chêne à feuilles de châtaignier) — fiche de traits

Jeu de référence : `data/validation/quercus_castaneifolia.ron` (118 entrées, dont 8 entrées d'absence). Génome : `data/species/quercus_castaneifolia.ron` (parti de `quercus_robur.ron` : grand chêne de lumière, longévif, à cime étalée en isolé ; feuille dessinée comme celle de `castanea_sativa.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_castaneifolia.md`.

Chêne de la section *Cerris*, du Caucase et des forêts hyrcaniennes du nord de l'Iran, où il forme des géants de 50 à 63 m. Introduit en Europe de l'Ouest au XIXe siècle (arbre de Kew planté en 1846). La biologie de l'aire vient de l'International Oak Society (2025) et d'une communication de Fatehi & Namiranian (FAO) ; les arbres de parc datés et les records de Trees and Shrubs Online ; le bois d'Ayobi et al. 2011 ; les tailles de culture de la RHS, de Van den Berk, du jardin botanique de Cambridge et de la *Temperate Plants Database* (d'après Bean).

## Port et architecture
- Grand arbre étalé et ramifié (RHS), port étalé (Larousse), couronne ovoïde et dense en pépinière (Van den Berk) ; en forêt, fût long et net (60 % des troncs sans branche sur 10 m à Nowshahr, Fatehi). L'arbre de Longwood (États-Unis) est plus large que haut : 15,5 m pour 21,9 m.
- Le moteur garde la dominance apicale du chêne pédonculé (0,75 puis 0,42), une pousse annuelle plafonnée à 0,85 m et une distance hydraulique de 40 m : 15,4 m à 21 ans, 25,1 m à 43 ans, 27 m à 60 ans, 33,7 m à 171 ans, 37,4 m à 300 ans, 38,3 m au plus. Largeur / hauteur 0,35 à 20 ans, 0,48 à 60 ans, 0,78 à 100 ans, 1,2 à 300 ans ; fût sans branche de 4,7 m.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 25-30 m en culture ; environ 30 m ; jusqu'à 35 m ; 40-50 m en forêt hyrcanienne ; plus de 15 m (classe « grande taille ») | Trees and Shrubs Online, Cambridge, Van den Berk, Temperate Plants (Bean), International Oak Society, Fatehi, Larousse (calibré : 37,4 m à 300 ans, âge adulte du banc) |
| arbres datés | 15,2 m à 21 ans (Argentine) ; 25 m et 53 cm à ~43 ans (Hillier) ; 15,5 m, 112 cm et 21,9 m de large à ~59 ans (Longwood) ; 31 cm à 54 ans (Rendeux, tour à 1,50 m) ; 36,6 m et 2,52 m à ~171 ans (Kew) | Trees and Shrubs Online, légende Wikimedia Commons (calibré : 15,4 m à 21 ans, 25,1 m et 53 cm à 43 ans, 33,7 m et 180 cm à 171 ans) |
| records | 63,3 m et 4,20 m (Lirasara) ; 60,4 m et 4,9 m ; 53,4 m et 2,92 m (Gavzan Mahalleh) ; « diamètre jusqu'à 2 m » | International Oak Society, Trees and Shrubs Online (simulé : 38,3 m et 298 cm au plus) |
| houppier | 20-30 m de large pour 30 m de haut ; plus de 8 m | Van den Berk, RHS (calibré : `crown_spread_ratio` 1,0 ; 45 m à 300 ans) |
| longévité | 450-500 et 550-600 ans pour deux géants iraniens, environ 500 ans pour les vieux sujets (datation non dite) | International Oak Society (calibré : 3 graines sur 5 vivantes à 400 ans, morts à 164 et 367 ans ; médiane censurée > 400 ans) |
| feuille | 7-20 × 2,5-7 cm ; 8-12 grandes dents par bord (7-15) ; pétiole 1-2,5 cm ; luisante, vert sombre dessus, gris-blanc dessous | Trees and Shrubs Online, International Oak Society, Van den Berk, RHS, Larousse (mesuré : 14 × 4,5 cm, dentée sans lobes comme le châtaignier, pétiole 0,12 du limbe) |
| couleurs | un peu cuivrée au débourrement, vert brillant, jaune-brun à l'automne ; feuilles sèches gardées en partie l'hiver | RHS, International Oak Society (à l'œil ; marcescence 0,5 du chêne pédonculé) |
| floraison | chatons mâles de 3,5-10 cm, avec les feuilles ; en mai aux Pays-Bas | International Oak Society, Cambridge, Van den Berk (`bloom_gdd` 310, juste après le débourrement ; aucune date publiée) |
| glands | 2,8-4 × 1,5-2 cm, mûrs la deuxième année ; chute de début septembre à début décembre en Iran | Trees and Shrubs Online, Temperate Plants (Bean), International Oak Society (calibré : mûrs au jour 280 de l'année de floraison ; non affichés) |
| glandées | 378 glands par arbre en 2009 contre 4 549 en 2011 | International Oak Society (estimé : intervalle 2,5 ans, années faibles à 0,1) |
| lumière | essence de lumière, stations claires et chaudes, plein soleil | International Oak Society, Fatehi, RHS, Larousse (estimé : 0,3 comme le chêne pédonculé) |
| sol | sols bruns sur calcaire, pH 5,1-7,3 en Iran ; craie, argile, limon ou sable, neutre à alcalin, drainé ; difficile sur craie lourde | International Oak Society, Fatehi, RHS, Van den Berk, Larousse (estimé : engorgement 0,30) |
| gel | −15 °C (trois flocons) ; RHS H7 (moins de −20 °C) ; zone USDA 6 ; zone 7a | Larousse p. 8, RHS, Trees and Shrubs Online, Van den Berk (proxy chêne pédonculé : jeunes feuilles à −3 °C ; endurcissement hivernal non modélisé) |
| bois | zone poreuse ; densité basale du cœur 0,65, anhydre 0,80 ; module de rupture 88,7 MPa | Ayobi et al. 2011 (mesuré : 650 kg/m³) |
| écorce | lisse, puis écailles gris foncé à noir-gris (« chêne noir » en persan) ; gris-brun profondément sillonnée | International Oak Society, Van den Berk (à l'œil) |

## Particularités
- **Feuille de châtaignier sur un chêne** : dessinée comme celle du châtaignier (`lobes` 0, `serration` 0,85), pas avec les lobes des autres chênes du jeu.
- **Glands de deux ans** : ils mûrissent la deuxième année ; le cycle de fruits du moteur est annuel (tout disparaît le 31 décembre), le gland simulé mûrit donc à l'automne de sa floraison.
- **Géants de forêt et arbres de parc** : les 50-63 m des forêts hyrcaniennes sont des arbres de forêt dense ; l'arbre simulé, isolé, s'arrête vers 38 m, comme les plus grands arbres de parc d'Europe (Kew, Tervuren, Groenendaal : 34,6-36,6 m).
- Variétés réelles relevées (non simulées) : ‘Green Spire’ (port étroit, Hillier vers 1948 ; 21 m vers 69 ans, 18 m à 31 ans) et ‘Zuiderpark’ (La Haye, vers 1926, grandes feuilles).
- **Capture d'été à 40 ans** : cime ovoïde et étroite sur un axe net (couronne ovoïde en pépinière, Van den Berk) ; la cime s'étale ensuite (largeur / hauteur 0,78 à 100 ans, 1,2 à 300 ans).
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu.

## Non trouvé
Dates de débourrement, de floraison et de chute des feuilles ; âge des premières fleurs ; masse des glands ; profondeur d'enracinement ; notes chiffrées d'ombre, de sécheresse et d'engorgement ; seuils de gel des jeunes feuilles et des fleurs ; angles des branches ; rejets de souche et drageons ; type de mycorhize. Sources non lues : étude d'un peuplement planté à Neyrang (Iran, 2013) et fiche POWO (erreur 403).
