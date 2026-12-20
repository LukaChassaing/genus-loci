# Populus × canescens (peuplier grisard) — fiche de traits

Jeu de référence : `data/validation/populus_canescens.ron` (107 entrées). Génome : `data/species/populus_canescens.ron` (parti de `populus_maximowiczii.ron`, seul autre peuplier du jeu). Faits détaillés, sources et photos libres : `docs/species/candidats/populus_canescens.md`.

Hybride naturel du peuplier blanc (*P. alba*) et du tremble (*P. tremula*), indigène des forêts alluviales d'Europe centrale (Tchéquie, Hongrie) et répandu du nord de l'Espagne à la Sibérie occidentale ; rétrocroisé surtout avec *P. alba*. Peu de mesures propres à l'hybride : les meilleures références de taille sont les arbres plantés des îles Britanniques relevés par Bean (Trees and Shrubs Online) ; les peuplements hongrois (Ábri et al. 2024) et la population de Moravie (Pokorná et al. 2024) sont des arbres de forêt, non comparables à l'arbre isolé du moteur.

## Port et architecture
- Port subconique, branches dressées, croissance rapide (Larousse) ; houppier ovale à rond, irrégulier, mi-ouvert (Van den Berk) ; non élagué, fortes branches latérales et fût court (Csiha 2026).
- Angle d'insertion des branches : ~30° chez le clone femelle dominant de Moravie (houppier étroit), 45-60° recherchés chez les arbres d'élite (Pokorná et al. 2024).
- Le moteur donne une tige dominante jeune (dominance apicale 0,8) puis un houppier plus large (0,48) : L/H 0,29 à 20 ans, 0,38 à 40 ans, 0,55 à 70 ans ; 14,9 m de large à 70 ans.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; 15-35 m ; ~30 m ; 20-25 m ; jusqu'à ~40 m | Larousse p. 59 et 61, Pladias, Spencer 1997, Van den Berk, Wikipédia en, Gulbenkian (calibré : 27,3 m à 70 ans, 33 m au plus) |
| arbres remarquables | 29,6-38,1 m pour 1,07-1,77 m de DBH (Windsor, Birr, Castlehill, Abbeyleix, 1964-1985) ; 37 m et 41 m photographiés | Bean (TSO), circonférences / π par nous (calibré : DBH 1,42 m au plus) |
| arbre type | ~30 m pour 12 pieds de tour ou plus (DBH ≈ 1,16 m) | Bean (simulé : 27,3 m et 89 cm à 70 ans, 1,14 m vers 90 ans) |
| peuplements | Hongrie, 14-48 ans : 11,9-26,1 m, DBH 8,2-29,3 cm (moyennes 18,1 m et 19 cm) ; Moravie, arbres d'élite : 23-31 m, DBH 36-70 cm | Ábri et al. 2024, Pokorná et al. 2024 (non comparables : peuplement) |
| longévité | non trouvée ; « relativement courte » pour un grand arbre ; parent *P. alba* 300-400 ans | Gulbenkian, atlas JRC (proxy) (estimé : 120 ans ; calibré : médiane 118 ans) |
| première floraison | 10-15 ans en population naturelle, 4-8 ans en plantation (genre *Populus*) | Pokorná et al. 2024 citant Stanton & Villar 1996 (proxy : 12 ans) |
| floraison | mars-avril ; janvier-mars ; mars ; chatons ouverts le 25 mars 2016 (Hampshire) | Pladias, FloraVeg.EU, Van den Berk, Bean (estimé : jour 72 à Rennes) |
| débourrement | non daté ; feuilles qui s'ouvrent le 5 mai 2013 en Angleterre (une photo, printemps froid) | Commons / geograph (estimé : jour 101) |
| graines | récoltées fin avril (Moravie, 2016), germination 90 % ; capsules brunes, dispersion par le vent | Pokorná et al. 2024, Pladias, FloraVeg.EU (estimé : jour 119) |
| feuille | presque ronde 2,5-5 cm sur rameaux courts, ovale 7,5-10 cm sur pousses longues, grosses dents arrondies, pétiole aplati 1,3-7,5 cm ; 5-12 × 4-9 cm ; dessus vert foncé luisant, dessous gris feutré ; bronzée en s'ouvrant ; automne jaune verdâtre | Bean, Spencer, Van den Berk, RHS, Larousse (mesuré : 7 × 6 cm) |
| chatons | mâles 5-10 cm, rouges (étamines) ; femelles 2-10 cm | Bean, Van den Berk, RHS, Larousse (dessin : chatons rouges, fruits en samare générique) |
| bois | densité anhydre 387-412 kg/m³, 427-439 kg/m³ à 12 % ; faux cœur et roulures fréquents | Csiha 2026 (densité basale estimée à 350 kg/m³) |
| écorce | jaunâtre-grise ou gris-vert clair, presque blanche, à marques horizontales sur les jeunes troncs, sillonnée avec l'âge | Bean, Van den Berk (à l'œil) |
| tolérances | ombre 2,66, sécheresse 2,21, engorgement 1,77 sur 5 ; plus résistant à la sécheresse que *P. alba* ; supporte les inondations (avis horticoles) | Niinemets & Valladares 2006 (mesuré : 0,53 / 0,44 / 0,35), Pokorná, Csiha, Van den Berk, Gulbenkian |
| rusticité | −15 °C (trois flocons) ; H7 (au-dessous de −20 °C) ; zone 5a | Larousse p. 8 et 61, RHS, Van den Berk |
| drageons | drageonne librement ; bourgeons sur les racines jusqu'à 10 cm de profondeur | Bean, Pladias (estimé : drageons 0,7, rejets de souche 0,7) |

## Particularités
- Espèce dioïque : 120 femelles pour 35 mâles en Moravie, femelles très rares en Grande-Bretagne. Le moteur ne distingue pas les sexes ; il dessine des chatons rouges au printemps et de courts chatons fructifères.
- Feuilles différentes sur rameaux courts, pousses longues et drageons (lobées comme celles de *P. alba* sur les drageons) : une seule feuille dessinée.
- Le drageonnement à distance de l'arbre n'est pas simulé (seule la souche rejette après la mort du tronc).

## Non trouvé
Dates moyennes de débourrement et de chute des feuilles ; longévité chiffrée ; profondeur d'enracinement ; densité basale et mécanique du bois vert ; seuils de gel des jeunes feuilles et des fleurs ; masse des graines ; courbe hauteur-âge d'arbre isolé ; type de mycorhize vérifié pour l'hybride.
