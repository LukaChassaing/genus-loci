# Quercus alba (chêne blanc d'Amérique) — fiche de traits

Jeu de référence : `data/validation/quercus_alba.ron` (238 entrées, dont 4 entrées d'absence). Génome : `data/species/quercus_alba.ron` (parti de `quercus_robur.ron`, le chêne pilote : même section des chênes blancs, même très longue vie, même port d'arbre isolé au fût court et au houppier très large ; les deux espèces s'hybrident). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_alba.md`.

Le plus répandu des chênes de l'est de l'Amérique du Nord, du sud du Québec et du Maine au Minnesota, à l'est du Texas et au nord de la Floride ; climax des forêts de chênes et de caryers du centre et du sud de son aire. Chêne blanc (section *Quercus*) : gland mûr en une saison, bois à thylles (tonnellerie étanche, d'où le nom de « stave oak »). Croissance lente, très longue vie (âges interdatés jusqu'à 464 ans, records de 600 ans), tolérance intermédiaire à l'ombre, sensible à l'engorgement. Nom français « chêne blanc d'Amérique » (Larousse, OEPP ; « chêne blanc » au Canada). La biologie vient de la sylviculture américaine (Rogers 1990, *Silvics of North America* ; Tirmenstein 1991, FEIS ; Bonner 2008, *Woody Plant Seed Manual*) ; le bois du *Wood Handbook* (2010) et de la Wood Database ; les âges de l'Eastern OLDLIST ; la phénologie de Harvard Forest (O'Keefe & VanScoy, HF003, 1990-2023) ; les arbres britanniques datés de Trees and Shrubs Online (Bean) ; les tailles de culture de NC State, du Morton Arboretum, de Van den Berk et de la RHS ; les notes de tolérance de Niinemets & Valladares (2006).

## Port et architecture
- Isolé : fût court et trapu, houppier très étalé et noueux ; en forêt : tronc haut et droit, houppier compact (Silvics) ; pyramidal jeune, puis rond et large (NC State, RHS), grosses branches horizontales (Morton).
- Le moteur garde l'architecture du chêne pédonculé (jeunesse excurrente, adulte décurrent, consignes de charpentières, élagage naturel). Simulé (graine 1 de `species_probe`) : 10,6 m et 13,7 cm à 20 ans (largeur / hauteur 0,42), 20,0 m et 43,3 cm à 60 ans (0,70), 22,0 m et 69,8 cm à 100 ans (0,97), 28,4 m et 126 cm à 240 ans (1,05) ; fût de 3,6-4,1 m ; rafale critique plus forte sans feuilles qu'en feuilles à tous les âges.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | souvent 24-30 m ; 18-24 m, plus de 30 m sur bonne station ; 30 m ; 20-30 m ; 24,4-30,5 m ; 15,2-24,4 m ; 20-25 m ; plus de 15 m | Silvics, FEIS, Woody Plant Seed Manual, Van den Berk, NC State, Morton, Wood Database, Wikipedia, Larousse (calibré : 28,4 m à 240 ans, âge adulte du banc ; 29,2 m au plus) |
| arbre de Virginie | 21 m, 63,5 cm et 145 m² de houppier à 69 ans | Silvics (simulé : 20,6 m, 50,7 cm, 15,9 m de houppier) |
| arbres britanniques | Kew 13,4 m et 38,8 cm à 63 ans, 16,8 m et 50,9 cm à 82 ans ; Westonbirt 15,2 m et 34 cm à 95 ans ; « un échec » (étés frais) | Trees and Shrubs Online, Bean (simulé : 20,2 m et 46,5 cm à 63 ans, 21,9 m et 67,4 cm à 95 ans ; divergence gardée) |
| records | 46 m ; 244 cm ; Mingo Oak 44,2 m ; Wye Oak 29 m, circonférence 9,70 m, couronne 36 m à ~460 ans | Silvics, Wikipedia (simulé : 29,2 m et 166 cm au plus en 400 ans) |
| diamètre | souvent 91-122 cm ; plus de 1,5 m sur bonne station ; tronc de 1-1,2 m ; 0,91-1,83 m | Silvics, FEIS, Wood Database, Trees and Shrubs Online (calibré : 122,8 cm à 240 ans) |
| houppier | 20-30 m ; ~30,5 m ; 15,2-24,4 m ; 4-8 m en 20-50 ans au jardin ; 36-38 m pour les arbres remarquables | Van den Berk, Morton, NC State, RHS, Wikipedia (calibré : 29,7 m à 240 ans) |
| longévité | âges interdatés 464, 407 ans, comptés 440 ans ; une vingtaine d'arbres de plus de 340 ans au Murphy Tract ; records de 600 ans ; 200-300 ans « courants » | Eastern OLDLIST, Silvics, FEIS, Wikipedia (calibré : 4 troncs sur 5 vivants à 400 ans, verdict censuré) |
| feuille | 12,7-22,9 cm, 5-9 lobes, pétiole 1,3-2,5 cm ; 10-20 cm ; 12,5-21,5 × 7-11,5 cm | Trees and Shrubs Online, Van den Berk, NC State, Wikipedia (mesuré : 17 × 8,5 cm, 7 lobes, pétiole 0,11 du limbe) |
| couleurs | jeunes feuilles roses ; automne rouge pourpré à violet pourpré, rouge vin, brun rougeâtre ; marcescence | Silvics, Morton, Van den Berk, NC State, RHS, Wikipedia, FEIS, Larousse (à l'œil : anthocyanes fortes à teinte pourprée ; marcescence du chêne pédonculé) |
| débourrement, chute | Harvard Forest : 50 % de débourrement au jour 133,9 ± 5,7 et de chute au jour 294,2 ± 4,6, 6 jours après et 10 jours avant le chêne rouge du même site | O'Keefe & VanScoy (HF003) (calibré à Rennes par rapport au chêne rouge du jeu : débourrement au jour 117,6 contre 111,5, fin de chute 321,7 contre 330,9) |
| floraison | avec les feuilles, de fin mars à fin mai ; 5-19 mai en Pennsylvanie ; 21 mai-3 juin en Nouvelle-Angleterre ; avril dans les Carolines ; chatons de 5-8 cm | Silvics, FEIS, NC State, Van den Berk, Wikipedia (calibré : floraison ouverte deux jours après le débourrement, pleine floraison au jour 128 au banc) |
| glands | mûrs ~120 jours après la pollinisation, tombés 25 jours plus tard ; septembre-novembre ; 1,5-2,5 cm ; 215 par kg (4,65 g) | Silvics, FEIS, NC State, Trees and Shrubs Online, Woody Plant Seed Manual (mesuré : 120 jours, 25 jours, 4,65 g ; glands mûrs au jour 254) |
| fructification | dès 20 ans isolé, 50-200 ans en forêt ; glandées tous les 4-10 ans, 3-5 ans, tous les 3 ans au Missouri | Silvics, FEIS, Woody Plant Seed Manual, Wikipedia (mesuré : 20 ans ; intervalle 4 ans estimé dans ces plages) |
| racines | pivot net des semis remplacé par un système fibreux ; point le plus profond ~1,2 m, grosses racines à moins de 53 cm ; surface racinaire 3,4-5,8 fois le houppier | Silvics, NC State, Morton (extension 2,1 rayons de houppier mesurée ; profondeur 2,5 m estimée) |
| tolérances | ombre 2,85, sécheresse 3,56, engorgement 1,43 sur 5 ; intermédiaire à l'ombre ; sensible à l'inondation | Niinemets & Valladares, Silvics, FEIS (mesuré : 0,57, 0,71 et 0,29) |
| rusticité | −15 °C ; H7 (< −20 °C) ; zone 5 ; zones USDA 3-9 ; −46 °C dans l'aire | Larousse p. 8, RHS, Van den Berk, NC State, Morton, Silvics (endurcissement hivernal non modélisé) |
| bois | densité basale 0,60 ; bois vert MOR 57 MPa, MOE 8,6 GPa ; humidité verte 64-78 % ; thylles ; durable | *Wood Handbook*, Wood Database (mesuré ; densité verte 1 026 kg/m³ calculée) |
| rejets | souches de 5-14 cm : 80 % ; 14-29 cm : 50 % ; 29-42 cm : 15 % ; plus de 42 cm : 0 % | Silvics (une seule valeur au moteur : 0,5 estimé) |
| écorce | gris cendré clair à blanchâtre, écailleuse, en plaques plates, peu sillonnée | NC State, Van den Berk, Trees and Shrubs Online, Morton, RHS (à l'œil) |

## Particularités
- **Phénologie calée en relatif** : Harvard Forest est bien plus froid que Rennes ; les dates sont calées sur l'écart au chêne rouge du jeu mesuré sur le même site (débourrement plus tardif, chute plus précoce), pas sur les jours bruts.
- **Arbres britanniques** : l'espèce pousse mal en Grande-Bretagne (étés frais) ; l'arbre simulé, calé sur la taille de l'aire d'origine, est 5-7 m plus haut et 8-33 cm plus gros que les arbres de Kew et de Westonbirt au même âge.
- **Engorgement** : la note de 1,43 sur 5 met l'espèce sous le seuil de la règle du banc ; sur l'argile à gley le DBH à 30 ans tombe à 0,73 de celui du sol de référence, au-dessus du critère de 0,7 (écart noté).
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu. Aucune capture Godot n'a été faite pour cette espèce.

## Non trouvé
Seuils de gel des jeunes feuilles et des fleurs ; masse surfacique foliaire ; type de mycorhize (ecto supposé) ; courbe hauteur-âge d'arbres isolés datés (hors arbres remarquables) ; dates phénologiques européennes (les séries photographiques datées de Kassel, Baum 221 et 492, pourraient en donner). Sources non lues : fiche UF/IFAS (redirections en boucle), Purdue Landscape Report (connexion refusée).
