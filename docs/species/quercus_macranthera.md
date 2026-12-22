# Quercus macranthera (chêne du Caucase) — fiche de traits

Jeu de référence : `data/validation/quercus_macranthera.ron` (129 entrées, dont 11 entrées d'absence). Génome : `data/species/quercus_macranthera.ron` (parti de `quercus_frainetto.ron` : chêne blanc aux grandes feuilles très lobées et feutrées dessous, à pousses épaisses et velues, de lumière, résistant à la sécheresse, exploité en taillis). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_macranthera.md`. Le Larousse l'appelle « chêne macranthera ».

Chêne du groupe des chênes blancs (section *Quercus*), du Caucase, de Transcaucasie (Géorgie, Arménie, Azerbaïdjan) et du nord de l'Iran, où il domine la limite supérieure de la forêt hyrcanienne (jusqu'à 2400 m, parfois 2850 m). Une sous-espèce turque, *syspirensis*, est un petit arbre de 7-10 m ; les arbres plantés en Europe de l'Ouest sont de la sous-espèce type, et le génome suit celle-ci. Il n'existe ni fiche de l'atlas européen ni guide EUFORGEN : la croissance vient des arbres de parc britanniques mesurés par Bean (Trees and Shrubs Online), les tailles de culture des pépinières et de la RHS.

## Port et architecture
- Couronne ronde, sombre et dense, branches partant bas sur le tronc (Van den Berk, Ebben) ; port étalé, très branchu (Larousse).
- Le moteur garde une jeunesse à tige unique (dominance apicale 0,75 jusqu'à 15 ans) puis rend l'adulte décurrent (0,44) ; pousse annuelle plafonnée à 0,5 m (croissance lente) et distance hydraulique de 28 m : 18,9 m à 64 ans, 22,2 m à 101 ans, 24,6 m à 150 ans. Largeur / hauteur 0,50 à 60 ans, 0,79 à 100 ans, 0,90 à 150 ans ; fût sans branche de 2,6 m (exemple `species_probe`, graine 1). À 40 ans l'arbre est encore étroit (largeur / hauteur 0,4) : le port étalé du Larousse vient avec l'âge.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à 60 pieds (18 m, texte ancien) ; 15-20 m ; 20-25 m, parfois 30 m ; 25 m ; 25-30 m ; 30 m ; jusqu'à 30 m ; plus de 15 m (classe « grande taille ») | Bean, Ebben, Van den Berk, RHS, Oaks of the World, Wikipédia (d'après Mitchell & Wilkinson), World Land Trust, Larousse (calibré : 24,6 m à 150 ans, âge adulte du banc ; 26,8 m au plus) |
| arbres datés | Kew : 14,3 m et 32 cm à 70 ans, 18,9 m et 41 cm à 64 ans ; Westonbirt : 24,4 m et 66 cm à 94 ans, 29,0 m et 73 cm vers 101 ans | Bean (pieds et circonférences convertis par nous ; simulé : 19,5 m et 45 cm à 70 ans, 18,9 m et 42 cm à 64 ans, 21,7 m et 57 cm à 94 ans, 22,2 m et 60 cm à 101 ans) |
| diamètre | 97 cm à Melbury (plus forte circonférence de la liste, âge inconnu) ; champion de Clandon Park « 138 cm d'épaisseur » (diamètre ou circonférence, non dit) | Bean, *New Trees* (calibré : 79 cm à 150 ans, 120 cm au plus) |
| houppier | 10-15 m ; 6-10 m ; plus de 8 m | Van den Berk, Ebben, RHS (simulé : 21,8 m à 150 ans, écart noté) |
| longévité | non trouvée | (morts du tronc simulées à 36, 261, 281, 289 et 313 ans : ne valident rien) |
| feuille | 7,5-15 × 5-10 cm, 7 à 11 lobes arrondis par côté ; 10-20 × 7-13 cm, 8-12 paires de lobes ; 12-22 × 5-14 cm, obovale, coriace ; pétiole de 13-16 mm ou 1-2 cm ; vert foncé dessus, gris et feutré dessous | Bean, Oaks of the World, Van den Berk, RHS, Larousse (mesuré : 15 × 9 cm, 18 lobes, pétiole 0,1 du limbe) |
| couleurs | automne jaune-brun foncé | RHS, Ebben (à l'œil : caroténoïdes forts, tanins, peu d'anthocyanes) |
| floraison | chatons dorés de 5-8 cm en mai ; mai-juin ; chatons sortants le 22 avril 2010 à Meise (légende de photo) | Van den Berk, Ebben, Oaks of the World, Commons (proxy chêne sessile : pleine floraison au jour 121) |
| glands | environ 2,5 cm, par 1 à 4, enfermés de moitié ; mûrs la première année ; fertiles « parfois » en Grande-Bretagne | Bean, Oaks of the World, Van den Berk, World Land Trust (proxy chêne de Hongrie : mûrs au jour 279 ; mois non publié) |
| lumière | plein soleil ; jeunes plants supportant un ombrage latéral | RHS, Ebben, TPD (d'après Huxley), Larousse (estimé : 0,42) |
| sécheresse | supporte la sécheresse une fois installé ; préfère les stations sèches ; sols secs ou humides | TPD (d'après la *Flora of the USSR*), World Land Trust, Van den Berk (estimé : 0,75) |
| sol | frais mais bien drainé, tous pH, calcaire compris ; loam profond, plutôt lourd | RHS, World Land Trust, TPD (d'après Chittenden), Larousse (engorgement estimé 0,3) |
| gel | −15 °C (trois flocons) ; jusqu'à −25 °C en repos ; RHS H6 ; zones 6a ou 7A | Larousse p. 8, TPD (d'après Bean), RHS, Van den Berk, Ebben (endurcissement hivernal non modélisé ; jeunes feuilles : proxy −3 °C) |
| racines | les semis font vite un pivot profond | TPD (d'après Bean) (mesuré : pivot fort ; profondeur proxy 5 m) |
| rejets | forme des taillis en Arasbaran (61 % des tiges) | Ghanbari & Esmaili 2022, résumé (estimé : rejets de souche 0,9 ; le rejet est déduit) |
| écorce | argentée jeune, puis brun-gris foncé, profondément sillonnée, s'écaillant | Van den Berk, Ebben (à l'œil) |
| bois | employé comme les autres chênes | TPD (proxy chêne sessile : densité 650 kg/m³, zone poreuse) |

## Particularités
- **Grande feuille à nombreux lobes** : 18 lobes arrondis peu profonds (des deux côtés), plus que tous les autres chênes du jeu ; le revers gris et feutré n'est pas dessiné (aucun trait de couleur du revers).
- **Deux parcs, deux vitesses** : à Kew les arbres poussent lentement (14 m à 70 ans), à Westonbirt vite (29 m vers 101 ans) ; l'arbre simulé passe entre les deux. Le joueur ou la joueuse voit un arbre étroit jusqu'à 40 ans, qui s'élargit ensuite sur des branches basses (2,6 m de fût) jusqu'à un houppier presque aussi large que haut à 150 ans.
- **Sous-espèce *syspirensis*** : notée dans la classification (touche N), pas simulée.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu.

## Non trouvé
Dates de débourrement, de floraison et de chute des feuilles ; âge des premiers glands, masse du gland, mois de maturité ; densité et mécanique du bois ; profondeur d'enracinement ; seuils de gel des jeunes feuilles et des fleurs ; longévité ; largeur de couronne d'un vieil arbre isolé ; notes chiffrées d'ombre, de sécheresse et d'engorgement (absent de Niinemets & Valladares 2006).
