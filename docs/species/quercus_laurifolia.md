# Quercus laurifolia (chêne laurier) — fiche de traits

Jeu de référence : `data/validation/quercus_laurifolia.ron` (130 entrées, dont 8 entrées d'absence). Génome : `data/species/quercus_laurifolia.ron` (parti de `quercus_nigra.ron`, même section *Lobatae*, même aire et mêmes sources ; chute tardive des feuilles reprise du chêne d'eau, sans la marcescence de `quercus_canariensis.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_laurifolia.md`.

Chêne du groupe des chênes rouges, des plaines côtières du sud-est des États-Unis (plaines alluviales, sables près des rivières, bords de marais). Arbre de taille moyenne, à croissance rapide et à vie courte (maturité vers 50 ans), tolérant à l'ombre, aux feuilles entières et étroites gardées vertes jusqu'au printemps en climat doux. Nom français : « chêne laurier » (base EPPO, seul nom français trouvé) ; le Larousse dit « chêne laurifolia » ; « chêne à feuilles de laurier » n'apparaît dans aucune source. La biologie vient de la sylviculture américaine (McReynolds & Hebb 1990, *Silvics of North America*) ; les tailles et les arbres datés d'Europe de Trees and Shrubs Online ; les fiches de Virginia Tech, NC State, de la Florida Native Plant Society, de la RHS, d'Oaks of the World et de l'arboretum de Franklin & Marshall ; le bois de The Wood Database (compilation secondaire) ; les notes de tolérance de Niinemets & Valladares (2006).

**Taxonomie.** Le *Silvics* (1990) traite ensemble le chêne laurier des berges et *Q. hemisphaerica* (terrains hauts et secs), séparée depuis (Trees and Shrubs Online). Le pivot observé sur sables hauts et une partie des arbres cultivés au nord de l'aire ou en Europe peuvent relever de *Q. hemisphaerica* : c'est signalé dans les entrées concernées.

## Port et architecture
- Houppier dense et arrondi (Trees and Shrubs Online, Virginia Tech, Larousse) ; aussi large que haut chez le champion isolé des États-Unis (26,2 m de haut, 25,7 m de couronne) et à l'arboretum de Lancaster ; élagage naturel médiocre, les grosses branches restent longtemps sur le fût même sous couvert dense (Silvics).
- Le moteur garde une tige dominante jusqu'à 12 ans (dominance apicale 0,78), puis la laisse se diviser (0,50, à 30 ans) ; charpentières basses un peu plus ouvertes que chez le chêne d'eau (75°) ; seuil d'élagage du hêtre (0,06) et branches ombragées vivant 4 ans. Largeur / hauteur 0,44 à 20 ans, 0,78 à 60 ans, 1,03 à 100 ans (graine 1, `species_probe`) ; fût sans branche de 1,8 m.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à 40 m ; 18-24 m ; jusqu'à 18 m ; 12-18 m, rarement 30 m ; 18-30 m ; 20-25 m ; plus de 12 m en 20-50 ans ; plus de 15 m (classe « grande taille ») ; 18-21 m en forêt | Trees and Shrubs Online, Oaks of the World, Virginia Tech, NC State, Florida Native Plant Society, Franklin & Marshall, Wood Database, RHS, Larousse, Silvics (calibré : 18,3 m à 60 ans, âge adulte du banc, 19,4 m au plus) |
| arbres datés en Europe | Kew : 16 m × 63 cm et 13,5 m × 42 cm, environ 50 ans après l'accession ; Hillier Gardens 20 m × 79 cm (le plus haut du Royaume-Uni) ; Oldbury Court 17 m × 95 cm (champion de circonférence) | Trees and Shrubs Online (simulé : 17,7-18,0 m et 47-49 cm à 50-53 ans ; 79,8 cm au plus) |
| records des États-Unis | champion 26,2 m × 280 cm, couronne 25,7 m ; le plus haut 38,7 m | Trees and Shrubs Online |
| croissance | estimation prudente de 6,4 cm de DBH tous les 10 ans ; « rapide », « très rapide » | Silvics (Knight 1982), NC State, Virginia Tech (simulé : accroissement maximal ~16 mm/an) |
| houppier | 12-24 m ; 12-18 m, aussi large que haut ; plus de 8 m | Florida Native Plant Society, Franklin & Marshall, RHS (calibré : 15,2 m à 60 ans) |
| longévité | vie courte, maturité vers 50 ans ; aucun âge maximal chiffré | Silvics (Fowells 1965), Virginia Tech, Florida Native Plant Society (calibré : morts du tronc de 94 à 129 ans, médiane 101 ans) |
| feuille | 3-12 × 1,5-4,5 cm, en losange à elliptique, apex arrondi, bord entier ; pétiole 0,1-0,5 cm ; 7,5-12,5 × 2,5-4 cm, luisante dessus | Trees and Shrubs Online, Virginia Tech, Oaks of the World, NC State, Wikipédia (mesuré : 8 × 2,5 cm, dessinée entière, pétiole 0,04 du limbe) |
| couleurs | feuilles étroites, lustrées, vert vif ; pas de couleur d'automne relevée | Larousse, Virginia Tech (à l'œil) |
| feuillage d'hiver | semi-persistant, feuilles tombant au printemps quand sortent les nouvelles (climat doux) ; caduc plus au nord (Pennsylvanie) et selon d'autres fiches | Trees and Shrubs Online, RHS, NC State, Silvics ; Franklin & Marshall, Florida Native Plant Society, Oaks of the World, Larousse (calibré : coloration au jour 300, chute jusqu'au 31 décembre ; pas de marcescence) |
| floraison | février-mars dans l'aire naturelle, quand tombent les dernières feuilles de l'année précédente ; chatons jaune verdâtre de 4-7,5 cm | Silvics, Virginia Tech (proxy chêne d'eau : pleine floraison au jour 118, avec le débourrement) |
| glands | ~13 mm, brun à presque noir, cupule en soucoupe ; 1 235 glands/kg ; mûrs et tombés fin septembre-octobre de la **deuxième** année | Silvics, Virginia Tech, Oaks of the World, Trees and Shrubs Online (calibré : mûrs au jour 271 de l'année de floraison ; carte de 1,4 cm, non affichée ; 0,81 g) |
| première fructification, glandées | 15-20 ans ; dès 15 ans ; grosses récoltes presque chaque année | Silvics, NC State, Virginia Tech (mesuré : 17 ans ± 1 ; intervalle 1 an) |
| racines | grosse racine pivotante sur des arbres déracinés de sables hauts (station de *Q. hemisphaerica*) ; aucune autre donnée | Silvics (estimé : pivot 0,5, 2,5 m de profondeur au plus) |
| lumière | tolérant du semis à l'adulte ; note 3,34 sur 5 ; soleil à mi-ombre selon les fiches de jardin | Silvics, Niinemets & Valladares, NC State, Florida Native Plant Society (mesuré : 0,67) |
| sécheresse | note 3 sur 5 | Niinemets & Valladares (mesuré : 0,60) |
| engorgement | note 2,59 sur 5 ; stations les plus humides parmi les chênes associés, mais pas d'inondation prolongée ; ni eau salée ni embruns | Niinemets & Valladares, Silvics, Florida Native Plant Society (mesuré : 0,52) |
| pH du sol | acide, sous 6,0 ; acide ou neutre ; « adaptable » | NC State, RHS, Florida Native Plant Society (pas de réponse au pH) |
| rusticité | −15 °C (trois flocons) ; RHS H6 (−20 à −15 °C) ; zone USDA 6 ; zones 7a-9b ; 8A-10B ; minimums extrêmes de l'aire de −1 à −18 °C ; −28 °C (Wikipédia, douteux) | Larousse p. 8, RHS, Trees and Shrubs Online, NC State, Florida Native Plant Society, Silvics, Wikipédia (endurcissement hivernal non modélisé) |
| bois | densité basale 0,56 ; 740 kg/m³ à 12 % ; le plus faible des chênes rouges pour le sciage | Wood Database, Silvics (mesuré : 560 kg/m³ ; bois vert du chêne d'eau en proxy) |
| rejets, feu | les jeunes souches rejettent abondamment, les vieilles peu ; tué même par un feu courant léger, pourritures du cœur après les feux | Silvics (estimé : 0,6 ; le feu n'est pas simulé) |
| écorce | lisse et brune jeune, puis sombre à crêtes plates (photo Commons, Orlando) | à l'œil |

## Particularités
- **Feuilles vertes jusqu'au printemps** : le moteur fait tomber toute feuille caduque avant le 31 décembre (coloration commencée au plus tard au jour 300, couleur complète au jour 335, branches nues au jour 364). Le génome retarde la sénescence au maximum que permet le moteur ; les feuilles vertes de janvier à avril ne sont pas représentées. La marcescence (feuilles mortes gardées, comme chez le chêne zéen) n'est pas utilisée : ce n'est pas ce que décrivent les sources.
- **Floraison de février-mars** : observée dans un climat bien plus doux que celui du jeu ; en Bretagne simulée, les chatons sortent avec le débourrement (jour 118). Une floraison plus précoce exposerait les fleurs aux gelées presque chaque année.
- **Gland en deux ans** : comme chez les autres chênes rouges du jeu, le gland simulé mûrit l'automne de sa floraison, à la bonne saison mais un an trop tôt.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu.

## Non trouvé
Dates de débourrement et de chute des feuilles ; seuils de gel des jeunes feuilles et des fleurs ; profondeur d'enracinement ; longueur de pousse annuelle ; âge maximal ; bois vert (MOR, MOE, humidité) ; masse surfacique et indice foliaire ; type de mycorhize. Sources non lues (accès refusé) : *Flora of North America* (Nixon 1997) et fiche FEIS du US Forest Service.
