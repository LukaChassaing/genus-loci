# Quercus nigra (chêne d'eau) — fiche de traits

Jeu de référence : `data/validation/quercus_nigra.ron` (131 entrées, dont 5 entrées d'absence). Génome : `data/species/quercus_nigra.ron` (parti de `quercus_palustris.ron`, même section *Lobatae*, déjà calé ; chute tardive des feuilles d'après l'idée de `quercus_canariensis.ron`, sans sa marcescence). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_nigra.md`.

Chêne du groupe des chênes rouges, des plaines côtières du sud-est des États-Unis (bords de cours d'eau, bas-fonds et plateaux bien drainés), très planté en ville dans le Sud. Arbre de taille moyenne, à croissance rapide et à vie courte, de pleine lumière. Nom français : « chêne d'eau » (Ebben, Wikipédia), traduction de *water oak* ; « chêne noir » désigne aussi *Q. velutina*, et le Larousse l'appelle « chêne nigra ». La biologie vient de la sylviculture américaine (Vozzo 1990, *Silvics of North America*) ; le bois du *Wood Handbook* (2010) ; les tailles et records de Trees and Shrubs Online et des fiches de NC State, Clemson, Virginia Tech, du Lady Bird Johnson Wildflower Center, de la RHS, d'Oaks of the World et de la pépinière Ebben ; les notes de tolérance de Niinemets & Valladares (2006).

## Port et architecture
- S'élague lentement et forme un tronc principal droit et mince (Silvics) ; couronne arrondie, branches dressées en biais (Virginia Tech) ; port étalé (Larousse) ; couronne aussi large que haute (Clemson) ; tronc souvent cannelé (Trees and Shrubs Online, Ebben). Gourmands fréquents sur les arbres dominés (Silvics) ; bois cassant, branches cassées par le vent, la neige et le verglas (NC State, Clemson).
- Le moteur garde une tige dominante jusqu'à 12 ans (dominance apicale 0,78), puis la laisse se diviser (0,50, à 30 ans) ; charpentières dressées (consignes 72° en bas, 35° en haut), sans branches basses retombantes. Largeur / hauteur 0,39 à 20 ans, 0,75 à 60 ans, 1,02 à 100 ans (graine 1, `species_probe`) ; fût sans branche de 1,7 m.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à 38 m en station ; jusqu'à 30 m ; jusqu'à 25 m ; 15-24 m ; 15-30 m ; 15-18 m ; 15-20 m ; plus de 15 m (classe « grande taille ») | Silvics, Trees and Shrubs Online, Oaks of the World, RHS, NC State, Wood Database, Lady Bird Johnson, Clemson, Ebben, Larousse (calibré : 17,8 m à 40 ans, 20,1 m à 70 ans, âge adulte du banc, 21,2 m au plus) |
| croissance | 60 cm/an pendant les 25 premières années en conditions optimales ; ~7,6 m en 10 ans ; 15-30 cm de DBH en 10 ans sur bonne station ; 7,4-7,8 cm en 10 ans pour un arbre de 36-71 cm ; indice de station 18,3-33,5 m à 50 ans | Silvics, Clemson (simulé : 15,5 m à 25 ans, 7,4 m à 10 ans, accroissement maximal de 15 mm/an) |
| arbres datés en Europe | Hillier Gardens, planté en 1983 : 21,4 m × 57 cm à ~40 ans ; Pouyouleix, planté en 2004 à 3,7 m : plus de 12 m en 2023 | Trees and Shrubs Online (simulé : 17,8 m et 38 cm à 40 ans ; 12,9 m à 19 ans) |
| records | Tervuren 23,8 m × 70,4 cm (plus haut d'Europe) ; Pau 22 m × 80,6 cm (« plus gros d'Europe ») ; Syon Park 20 m × 103 cm ; Tennessee 30,2 m × 207 cm ; Sacramento (planté en 1870) 31 m × 140 cm ; Santiago plus de 30 m × 144 cm | Trees and Shrubs Online (simulé : 21,2 m et 87 cm au plus) |
| houppier | 15-21 m ; 15-18 m ; 12-18 m ; plus de 8 m | NC State, Clemson, Ebben, RHS (calibré : 10,6 m à 40 ans, 17,6 m à 70 ans) |
| longévité | 30-50 ans ; troncs pourris vers 50 ans ; 60-80 ans ; jusqu'à 150 ans ; des sujets dépassent largement 200 ans | NC State, Clemson, Wikipédia, Oaks of the World, Trees and Shrubs Online (calibré : morts du tronc de 92 à 122 ans, médiane 106 ans) |
| feuille | limbe surtout de 5-10 × 1,5-6 cm, obovale, le plus large près du bout, entier avec une soie au bout ou à 2-3 lobes peu marqués ; pétiole 2-9 mm ; 4-13 × 2-5 cm ; 3-12 × 2-6 cm | Trees and Shrubs Online, Oaks of the World, Virginia Tech, NC State, Wikipédia, Larousse (mesuré : 7,5 × 3,5 cm, dessinée entière, pétiole 0,07 du limbe) |
| couleurs | vert vif brillant ; vert bleuté ; jeunes feuilles bronze ; automne jaune-orange à brun cuivré | Larousse, NC State, Ebben (à l'œil : caroténoïdes et tanins, peu de rouge) |
| feuillage d'hiver | feuilles **vertes** gardées tard dans l'hiver, tombant pendant l'hiver ou à sa fin, d'autant plus tard que l'hiver est doux ; semi-persistant dans le sud de l'aire ; caduc selon la RHS | Trees and Shrubs Online (d'après Russell), Clemson, NC State, Oaks of the World, Ebben, Lady Bird Johnson, RHS, Larousse (calibré : coloration au jour 300, chute jusqu'au 31 décembre ; pas de marcescence) |
| floraison | un peu avant ou avec les nouvelles feuilles ; mars-mai ; avril ; avril-mai aux Pays-Bas ; chatons jaunes de 5-8 cm | Silvics, Lady Bird Johnson, NC State, Ebben, Oaks of the World (proxy chêne des marais : pleine floraison au jour 117) |
| gel tardif | fleurs facilement tuées par un gel tardif ; l'arbre refait ses feuilles mais ne refleurit pas | Silvics (estimé : −1,5 °C, fleurs gelées 1 % des années à Rennes) |
| glands | noix de 10-14 mm, noire ou presque, cupule en soucoupe ; 880 glands/kg ; mûrs vers septembre de la **deuxième** année | Trees and Shrubs Online, Oaks of the World, NC State, Virginia Tech, Silvics (calibré : mûrs au jour 270 de l'année de floraison ; carte de 1,2 cm, non affichée ; 1,1 g) |
| première fructification, glandées | vers 20 ans ; années fortes et faibles alternées, 9-53 L par arbre en bonne année | Silvics, Wikipédia (mesuré : 20 ans ± 1 ; intervalle 2 ans, année creuse à 0,3) |
| racines | enracinement superficiel et étalé | Silvics, Clemson, Ebben (estimé : pivot faible, latérales à 0,25 m, 2 m de profondeur au plus) |
| lumière | intolérant ; note 2,24 sur 5 ; mi-ombre supportée selon les fiches de jardin | Silvics, Niinemets & Valladares, NC State (mesuré : 0,45) |
| sécheresse | note 3 sur 5 ; tolère la sécheresse ; semis exigeant en eau | Niinemets & Valladares, NC State, Ebben, Silvics (mesuré : 0,60) |
| engorgement | note 2,47 sur 5 ; le semis ne supporte pas une submersion prolongée ; inondations courtes supportées ; « sol bien drainé » (Larousse) contre sols humides mal drainés (Lady Bird Johnson) | Niinemets & Valladares, Silvics, Ebben (mesuré : 0,49 ; divergence gardée) |
| pH du sol | acide, sous 6,0, chlorose sinon ; aucune tolérance au calcaire ; contre : acide à alcalin, crayeux compris | NC State, Lady Bird Johnson ; RHS, Ebben, Clemson (pas de réponse au pH : sources opposées) |
| rusticité | −15 °C (trois flocons) ; zones USDA 6-9, a survécu à −29 °C ; RHS H4 sur la fiche RHS | Larousse p. 8, Trees and Shrubs Online, NC State, RHS (endurcissement hivernal non modélisé) |
| bois | densité basale 0,56 ; humidité verte 81 % ; bois vert : MOR 61 MPa, MOE 10,7 GPa ; retrait tangentiel 9,8 % ; vendu comme chêne rouge ; bois faible | *Wood Handbook*, Silvics, Clemson (mesuré : 560 kg/m³, bois vert 1014 kg/m³, zone poreuse) |
| rejets | les souches rejettent | Silvics (estimé : 0,7) |
| écorce | brun clair puis gris-noir, assez lisse, puis à crêtes et fissures peu profondes ; sombre et serrée | Trees and Shrubs Online, Virginia Tech (à l'œil ; pourritures du cœur et des plaies estimées plus fréquentes que chez le chêne des marais) |

## Particularités
- **Feuilles vertes en hiver** : le moteur fait tomber toute feuille caduque avant le 31 décembre (coloration commencée au plus tard au jour 300, couleur complète au jour 335, branches nues au jour 364). Le génome retarde la sénescence au maximum que permet le moteur ; les feuilles vertes de janvier-février ne sont pas représentées. La marcescence (feuilles mortes gardées) n'est pas utilisée : ce n'est pas ce que décrivent les sources.
- **Gland en deux ans** : comme chez les autres chênes rouges du jeu, le gland simulé mûrit l'automne de sa floraison, à la bonne saison mais un an trop tôt.
- **Deuxième feuillaison après un gel tardif** (sans refloraison) : non représentée.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu ; les feuilles de deuxième pousse ou de jeunes plants, parfois profondément lobées, ne sont pas dessinées.

## Non trouvé
Dates de débourrement et de chute des feuilles (en Europe ou ailleurs) ; seuils de gel des jeunes feuilles et des fleurs ; profondeur d'enracinement ; courbe hauteur-âge d'arbre isolé en Europe (seuls points : Hillier Gardens et Pouyouleix) ; type de mycorhize. Sources non lues (accès refusé) : fiche FEIS (Carey 1992), *Flora of North America*, fiche ST-553 de l'Université de Floride, fiche PlantID de l'USGS.
