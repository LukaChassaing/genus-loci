# Acer platanoides (érable plane) — fiche de traits

Jeu de référence : `data/validation/acer_platanoides.ron` (66 entrées). Génome : `data/species/acer_platanoides.ron` (parti de `acer_macrophyllum.ron`, même genre). Faits détaillés, sources et photos libres : `docs/species/candidats/acer_platanoides.md`.

Espèce d'Europe, du nord de l'Espagne à l'Oural et à la Scandinavie : les données viennent surtout de fiches forestières allemandes et suisses (FVA, NW-FVA, ETH/GWP), de l'atlas européen du JRC et de Trees and Shrubs Online. Le génome représente le type sauvage à feuilles vertes ; le cultivar pourpre ‘Crimson King’ de la fiche du Larousse n'est pas représenté.

## Port et architecture
- Grand arbre à tronc droit et court, rameaux presque perpendiculaires, houppier en dôme dense, parfois très large (atlas) ; port étalé (Larousse).
- Feuilles et rameaux opposés (atlas) : le moteur les approche par une divergence de 90°, comme les deux autres érables du jeu.
- Pousses de la Saint-Jean possibles (FVA) : le moteur fait une seule pousse par an.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; 25-30 m ; 20-30 m ; hauteur dominante usuelle > 30 m en Suisse | Larousse p. 59 et 61, atlas, FVA, NW-FVA, SDW, Wood Database, WSL (calibré : 25,2 m à 110 ans, 27,5 m au plus) |
| records | 36,1 m (Bath, 2012) ; 37,9 m (Russie) et 37,2 m (Pologne) ; 35 m en Suisse | TSO, WSL |
| croissance | ~1 m/an pendant 10 à 25 ans, deux tiers de la hauteur finale vers 25 ans ; peuplements de 10-14 ans à 10,6-13,8 m | atlas, FVA, NW-FVA (pousse plafonnée à 1 m : mesuré ; 18,5 m à 25 ans, 9,6 m à 12 ans) |
| diamètre | 60-80 cm, exceptionnellement plus de 150 cm ; 60-100 cm ; 1-1,5 m ; 50 cm en 40 ans sur bonne station (forêt) ; plus de 60 cm vers 120 ans | atlas, FVA, Wood Database, NW-FVA (calibré : 69 cm à 110 ans, ~95 cm au plus) |
| longévité | plus de 250 ans en conditions optimales ; jusqu'à 180 ans ; 120-180 ans ; 150-200 ans ; 380 ans au plus en Suisse | atlas (Mitchell 1974), FVA, NW-FVA, SDW, WSL (calibré : médiane 171 ans) |
| première floraison | 25-30 ans (forêt) ; 30-50 ans en Suisse | atlas, NW-FVA, WSL (mesuré : 25 ans) |
| floraison | avril, avant les feuilles ; avril-mai en Suisse | TSO, SDW, atlas, WSL (calibré : jour 102) |
| débourrement | « relativement tardif », sans date | Coello et al. 2013 cité par FVA (estimé : jour 107 à Rennes) |
| fruits | double samare à ailes presque horizontales, 3-5 cm chacune ; mûre en octobre-novembre, souvent gardée jusque dans l'hiver | atlas, TSO, WSL, NW-FVA (jour 285) |
| chute des feuilles | arbre nu au jour 312 ± 8 (Poznań, 30 ans) | Sparks et al. 2011 (calibré : arbre nu au jour 314) |
| feuille | 5 (à 7) lobes à longues dents acuminées, 10-15 cm (jusqu'à 25 cm), aussi large que longue, pétiole de 6-20 cm à latex laiteux | atlas, TSO, SDW (mesuré : 13 × 15 cm) |
| couleur d'automne | jaune, parfois jusqu'au pourpre ; la coloration descend de la pointe vers la base du houppier | atlas, SDW, TSO (pigments à l'œil) |
| graines | 1000 graines = 90-140 g ; fructification presque annuelle (une pleine récolte en 10 ans en Suisse) | NW-FVA, WSL (mesuré : 0,115 g, récolte chaque année) |
| bois | diffus-poreux ; densité basale 0,50 ; 645 kg/m³ à 12 % ; 480-750 kg/m³ à 12-15 % ; MOR 115 MPa et MOE 10,6 GPa (bois sec) | NW-FVA, Wood Database, FVA (MOR et MOE verts : proxy, rapport vert/sec de l'érable sycomore) |
| racines | pas de pivot ; système cœur-pivotant profond, jusqu'à 5-6 m ; résistant aux tempêtes | NW-FVA, WSL, FVA (mesuré : 5 m) |
| mycorhize | arbusculaire selon le guide du projet ; « pas de mycorhize » selon le dépliant SDW | Wang & Qiu 2006 (non relu), SDW (divergence ; génome arbusculaire) |
| tolérances | ombre 4,2/5, semis très tolérants, adulte plus exigeant ; sécheresse 2,73/5 ; engorgement 1,46/5 | Niinemets & Valladares 2006, atlas, NW-FVA, FVA |
| rusticité | −15 °C (trois flocons) ; −27 °C ; −30 °C ; H7 pour les cultivars | Larousse p. 8 et 61, NW-FVA, FVA, TSO |
| rejets | forte capacité de rejet de souche, pas ou peu de drageons ; rejette après la taille | WSL, atlas, FVA (estimé : `stump_sprouting` 0,8) |

## Particularités
- Gelées tardives dangereuses pour les jeunes plants malgré un débourrement assez tardif (FVA, NW-FVA) ; aucun seuil en °C.
- Sexualité discutée : monoïque (atlas, WSL) ou « usually dioecious » (TSO) ; le moteur ne distingue pas les sexes.
- Dispersion par le vent jusqu'à 120 m (NW-FVA), 60-200 m (WSL), 4 km (Sachse 1989 cité par FVA) : non simulée.

## Non trouvé
Date de débourrement chiffrée ; seuils de gel des jeunes feuilles et des fleurs ; largeur de houppier mesurée ; courbes hauteur-âge et DBH-âge d'arbre isolé ; angle des branches ; masse surfacique des feuilles ; densité et mécanique du bois vert ; type de mycorhize vérifié pour l'espèce.
