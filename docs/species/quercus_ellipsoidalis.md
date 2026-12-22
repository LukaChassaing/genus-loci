# Quercus ellipsoidalis (chêne ellipsoïdal) — fiche de traits

Jeu de référence : `data/validation/quercus_ellipsoidalis.ron` (239 entrées, dont 11 entrées d'absence). Génome : `data/species/quercus_ellipsoidalis.ron` (parti de `quercus_coccinea.ron`, espèce sœur ; branches basses retombantes et chicots gardés à mi-chemin de `quercus_palustris.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_ellipsoidalis.md`.

Chêne du groupe des chênes rouges, endémique des Grands Lacs (landes et savanes à chênes sur sable, falaises de grès, jusqu'aux forêts mi-sèches sur argile), connu aussi sous les noms de *northern pin oak* et *Hill's oak* ; nom français « chêne ellipsoïdal » (gouvernement de l'Ontario, Ville de Québec), le Larousse écrit « chêne ellipsoïdalis ». Petit à moyen, très intolérant à l'ombre, le plus tolérant à la sécheresse des chênes rouges, très rustique (zone USDA 3). L'espèce a peu de littérature propre : pas de chapitre dans *Silvics of North America*, pas de ligne dans le *Wood Handbook* ni chez Niinemets & Valladares (2006) ; la biologie vient de la fiche FEIS (Coladonato 1993), les tailles et les records de Trees and Shrubs Online, des arboretums (Morton, Purdue, Guelph), de musées et jardins botaniques (Illinois State Museum, Eloise Butler, Lady Bird Johnson, Lurie Garden) et de la RHS ; la masse surfacique des feuilles de Reich et al. 1991 (via BioNumbers).

## Port et architecture
- Couronne étroite, oblongue, aux nombreuses branches fourchues (Trees and Shrubs Online, Oaks of the World), pyramidale dans la jeunesse (Sternberg, via Trees and Shrubs Online), arrondie à l'âge adulte si l'arbre a de la place (Eloise Butler) ; couronne irrégulière (FEIS, Virginia Tech).
- Branches basses retombant jusqu'au sol (Illinois State Museum, RHS), ramification horizontale à retombante (Purdue), mais moins que chez le chêne des marais (Dirr & Warren, via Trees and Shrubs Online). Branches basses longtemps gardées en chicots morts, tronc d'aspect hirsute (FEIS, Trees and Shrubs Online, Oaks of the World, Illinois State Museum).
- Le moteur garde la jeunesse excurrente du chêne écarlate (dominance apicale 0,75 jusqu'à 20 ans, 0,52 adulte) ; consignes des charpentières à mi-chemin entre le chêne écarlate et le chêne des marais (85° et 35°, rameaux 80°), affaissement intermédiaire ; fût très court (élagage du chêne des marais) et bois mort persistant (450 ans par mètre). Simulé (graine 42 de `species_probe`) : 12,8 m et 16,8 cm à 20 ans (largeur / hauteur 0,46), 18,8 m et 44,3 cm à 60 ans (0,60), 19,5 m et 62,4 cm à 100 ans (0,87) ; fût de 0,8 m ; rafale critique plus forte sans feuilles qu'en feuilles à tous les âges.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à 21 m ; 20 m ; 18 m ; 18,3-22,9 m ; 15-20 m ; 15,2-18,3 m ; 12,2-22,9 m ; ~15 m au Minnesota ; 8-15 m en culture, ~25 m dans l'aire ; jusqu'à 30 m ; plus de 15 m | FEIS, Ontario, Virginia Tech, Trees and Shrubs Online, Wikipédia, Oaks of the World, Illinois State Museum, Lurie Garden, Purdue, Morton, Eloise Butler, Van den Berk, RHS, Larousse (calibré : 19,3 m à 90 ans, âge adulte du banc ; 20,3 m au plus) |
| records | 28,7 m × 140 cm (Stevens Point, mort à ~123 ans) ; 29,6 m × ~116 cm (Minnesota) ; 24,7 m et 63 cm (Royaume-Uni) ; 39,6 m et 40 m sans arbre nommé | Trees and Shrubs Online, Eloise Butler, Lady Bird Johnson, Temperate Plants Database (simulé : 20,3 m et 78 cm au plus) |
| diamètre | jusqu'à 60-61 cm ; jusqu'à 1,5 m | Illinois State Museum, Eloise Butler, Ontario, Trees and Shrubs Online (calibré : ~61 cm à 90 ans) |
| houppier | 12,2-15,2 m ; 12-18 m ; 12,2-22,9 m ; 8-15 m ; plus de 8 m ; 24,4 m ; 10 m en ville | Purdue, Lurie Garden, Morton, Van den Berk, RHS, Nebraska, Ville de Québec (calibré : 15,8 m à 90 ans) |
| longévité | aucun âge maximal publié ; 123 ans estimés pour un champion mort du flétrissement du chêne ; « longévive » | Trees and Shrubs Online, Lady Bird Johnson (calibré : morts du tronc de 40 à 189 ans, médiane 146 ans) |
| feuille | 7-13 × 5-10 cm, 5 à 7 lobes profonds à soies, pétiole 2-5 cm ; vert brillant | Trees and Shrubs Online, Oaks of the World, RHS, Lady Bird Johnson, Wikipédia, Ontario, Eloise Butler, Larousse (mesuré : 10 × 8 cm, 7 lobes, pétiole 0,35 du limbe) |
| masse surfacique | 115 g/m² (maximum annuel, Wisconsin) | Reich et al. 1991 via BioNumbers (mesuré) |
| couleurs | rouge pourpre sombre ; cramoisi-pourpre profond ; pourpre profond ; souvent roux sur le terrain | Larousse, RHS, Van den Berk, Purdue, Eloise Butler (à l'œil : rouge plus sombre et moins durable que le chêne écarlate, plus de tanins) |
| marcescence | feuilles sèches gardées l'hiver ; ou tombées à l'automne | Morton, RHS, Illinois State Museum (estimé : 0,5 jusqu'à 15 ans, valeur du chêne rouge ; divergence gardée) |
| floraison | mars à mai ; avril-mai ; mai ; avec les feuilles ; chatons de 4-10 cm | FEIS, Lady Bird Johnson, Iowa State, Purdue, Trees and Shrubs Online, Oaks of the World, Van den Berk, Ontario (calibré : pleine floraison au jour 121) |
| glands | 1-2 cm, ellipsoïdes, enfermés du 1/3 à la 1/2 ; mûrs en **deux** saisons, d'août à octobre, dispersés de fin août à début décembre | Trees and Shrubs Online, Oaks of the World, Van den Berk, Morton, FEIS, Illinois State Museum, Iowa State (calibré : mûrs au jour 263 de l'année de floraison ; carte de 1,6 cm, non affichée) |
| première fructification | vers 20 ans | FEIS, Iowa State, Eloise Butler (mesuré : 20 ans ± 1) |
| glandées | abondantes tous les 2-3 ans ; une année forte puis 2-3 faibles ; charançons les années creuses | Iowa State, Temperate Plants Database, FEIS (mesuré : intervalle 3 ans ; année creuse 0,15 estimée) |
| racines | pivot profond et latérales profondes et étalées | FEIS, Eloise Butler (pivot du chêne écarlate, 8 latérales du chêne rouge ; profondeur non trouvée, 4 m estimé) |
| sol | sec, acide, sableux (FEIS) ; jusqu'aux sables humides et aux argiles (Trees and Shrubs Online, Hipp) ; « convient aux sols humides » (Van den Berk) | divergence gardée ; engorgement 0,20 en proxy du chêne écarlate |
| pH du sol | supporte un pH élevé sans chlorose (Morton, Dirr & Warren) ; chlorose sur sols alcalins (Purdue, Missouri Botanical Garden) ; calcifuge (Hillier) | divergence gardée ; pas de réponse au pH |
| lumière | très intolérant, ne se régénère pas sous son couvert ; plein soleil ; jeunes plants tolérant un ombrage latéral | FEIS, RHS, Morton, Temperate Plants Database (estimé : 0,38 ; jeune 0,50 ; aucune note publiée) |
| sécheresse | le plus tolérant des chênes rouges | FEIS d'après Abrams 1988 et 1990 (estimé : 0,85 ; aucune note publiée) |
| rusticité | −15 °C (trois flocons) ; RHS H6 ; zone USDA 3 ou 4 ; environ −30 °C | Larousse p. 8, RHS, Trees and Shrubs Online, Van den Berk, Morton, Temperate Plants Database (endurcissement hivernal non modélisé) |
| bois | aucune mesure de l'espèce | proxy du chêne écarlate, ligne « Scarlet » du *Wood Handbook* : densité basale 0,60, bois vert MOR 72 MPa et MOE 10,2 GPa |
| rejets | rejette du collet ou de la souche, vigoureusement après un feu | FEIS, Eloise Butler (proxy du chêne rouge : 0,95, vigueur 2,4) |
| écorce | mince, gris-brun, plaques minces entre des fissures peu profondes ; écorce interne jaune pâle à orangée ; isolante chez l'adulte (supporte des feux annuels) | Trees and Shrubs Online, Morton, Ontario, Eloise Butler, Illinois State Museum, FEIS (à l'œil) |

## Particularités
- **Arbre plus petit que les autres chênes rouges** : sans doute à cause des sols pauvres de l'aire ; plus grand en culture sur bon sol (Trees and Shrubs Online). Le moteur simule un arbre isolé sur sol profond, calé sur la taille de l'aire (19-20 m) : les arbres de culture plus petits (Van den Berk, Purdue) et le champion trapu de Kew (13 m pour 63 cm à ~48 ans) restent hors bande.
- **Branches basses gardées** : en chicots morts ou vivantes et retombantes ; le moteur n'a qu'un élagage naturel faible et un bois mort persistant pour l'approcher.
- **Gland en deux ans** : comme chez les autres chênes rouges du jeu, le gland simulé mûrit l'automne de sa floraison, à la bonne saison mais un an trop tôt.
- **Climat maritime** : selon Bean (via la Temperate Plants Database), l'arbre aoûte mal son bois et gèle l'hiver dans les étés frais ; ni l'aoûtement ni les dégâts de gel du bois ne sont modélisés.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu. Aucune capture Godot n'a été faite pour cette espèce.

## Non trouvé
Dates de débourrement et de chute des feuilles ; masse du gland ; profondeur d'enracinement ; seuils de gel des jeunes feuilles et des fleurs ; propriétés du bois ; notes chiffrées d'ombre, de sécheresse et d'engorgement ; âge maximal ; courbe hauteur-âge. Sources non lues (accès refusé) : chapitre *Quercus* du *Woody Plant Seed Manual*, Abrams 1988 (*Tree Physiology*), fiche de l'Université du Minnesota ; vues en extrait seulement : Ziegler et al. 2008 et Margoles 2009 (savanes à chênes du Minnesota).
