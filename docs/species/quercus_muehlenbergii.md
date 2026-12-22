# Quercus muehlenbergii (chêne de Muhlenberg) — fiche de traits

Jeu de référence : `data/validation/quercus_muehlenbergii.ron` (110 entrées, dont 10 entrées d'absence). Génome : `data/species/quercus_muehlenbergii.ron` (parti de `quercus_frainetto.ron` : chêne blanc du jeu, même durée de vie d'environ 250 ans, espèce de lumière résistante à la sécheresse ; feuille dessinée comme celle de `quercus_castaneifolia.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_muehlenbergii.md`.

Chêne du groupe des chênes blancs (section *Quercus*), d'Amérique du Nord orientale, du Vermont et du sud de l'Ontario au Texas et au nord-ouest de la Floride. Arbre des sols calcaires secs et des affleurements de calcaire, rare et mal connu en Europe. La biologie vient du *Silvics of North America* (Sander 1990) ; les tailles de culture, les feuilles et les glands des fiches universitaires américaines (Virginia Tech, NC State, Missouri, Utah, Kentucky, Morton Arboretum) ; les arbres d'Europe de Trees and Shrubs Online.

## Port et architecture
- En forêt, fût droit et colonnaire sous une cime dense et arrondie ; à découvert, fût court et cime large et étalée (Silvics) ; cime arrondie (Virginia Tech, Larousse), parfois presque en vase (Kentucky).
- Le moteur garde une jeunesse à tige unique (dominance apicale 0,75 jusqu'à 15 ans) puis rend l'adulte décurrent (0,44) ; pousse annuelle plafonnée à 0,6 m et distance hydraulique de 23 m : 2,4 m à 5 ans, 10,4 m à 20 ans, 18,4 m à 60 ans, 21,3 m à 150 ans. Largeur / hauteur 0,40 à 20 ans, 0,56 à 60 ans, 0,95 à 150 ans (exemple `species_probe`) ; fût sans branche de 2,4 m.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 18-24 m à maturité ; jusqu'à 30 m, parfois 45 m ; environ 18 m ; 12-18 m en jardin ; 18-30 m ; 15-24 m ; 10,7-24 m ; plus de 15 m (classe « grande taille ») | Silvics, Trees and Shrubs Online, Virginia Tech, NC State, Missouri, Morton, Kentucky, Larousse (calibré : 21,3 m à 150 ans, âge adulte du banc ; 22,5 m au plus) |
| arbres remarquables | champion des États-Unis de 33,5 m et 28 m d'étalement (Kentucky) ; 20 m à Kensington Gardens en 1981 ; 2,4 m en cinq ans à Ettelbruck | Kentucky, Trees and Shrubs Online (simulé : 2,4 m à 5 ans) |
| diamètre | 61-91 cm à maturité ; jusqu'à 2,1 m | Silvics, Trees and Shrubs Online (calibré : 77 cm à 150 ans, 114 cm au plus) |
| houppier | 15-21 m | NC State, Morton (calibré : 20,2 m à 150 ans) |
| longévité | environ 250 ans (fiche sans source) | Buffalo State (calibré : morts du tronc entre 221 et 289 ans, médiane 275 ans) |
| feuille | 10-20 × 2,5-9 cm, obovale, sans lobes, 8 à 13 grosses dents par côté, pétiole de 1-3,2 cm ; vert foncé brillant dessus, pâle dessous | Virginia Tech, Missouri, Morton, Utah, Trees and Shrubs Online, Larousse (mesuré : 13 × 5,5 cm, dentée, pétiole 0,15 du limbe) |
| couleurs | automne jaune, orange-brun à brun | Kentucky, Utah, Morton (à l'œil : caroténoïdes forts, tanins moyens, peu d'anthocyanes) |
| floraison | avril à fin mai ou début juin, avec les feuilles ; chatons jaune-vert de 7,5-10 cm | Silvics, Trees and Shrubs Online, Missouri, Virginia Tech (proxy chêne de Hongrie : jour 121) |
| glands | mûrs en une saison, septembre-octobre ; 1,3-3 cm, seuls ou par deux, brun châtaigne à presque noir ; bonnes glandées irrégulières | Silvics, Trees and Shrubs Online, Virginia Tech, NC State, Missouri (calibré : mûrs au jour 278 ; estimé : intervalle de 3 ans) |
| lumière | intolérant ; supporte un ombrage modéré jeune ; plein soleil | Silvics, NC State, Kentucky, Larousse (estimé : 0,42 adulte, 0,55 jeune) |
| sécheresse | climax des sols secs, surtout calcaires ; tolérant | Silvics, NC State, Morton, Utah (estimé : 0,8) |
| sol | calcaire bien drainé, pH 6,5 à plus de 7 ; pH 6,5-8 ; sols alcalins sans chlorose ; aussi plaines inondables au Missouri | Silvics, NC State, Kentucky, Missouri, Larousse (réponse au pH : optimum 5,5-8 ; engorgement estimé 0,3) |
| gel | zones USDA 3a à 5 selon les sources ; −15 °C (trois flocons) | NC State, Trees and Shrubs Online, Utah, Kentucky, Morton, Buffalo State, Larousse p. 8 (endurcissement hivernal non modélisé) |
| racines | long pivot, transplantation difficile | NC State, Kentucky (mesuré : pivot fort ; profondeur proxy 5 m) |
| rejets | rejette facilement de souche ; racines de semis jusqu'à 48 ans sous des tiges rejetées après feu | Silvics, Dee et al. 2022 (estimé : 0,9) |
| écorce | mince, gris clair à blanc crème, écailleuse, sillons peu profonds | Virginia Tech, Trees and Shrubs Online, Missouri, Kentucky (à l'œil) |
| bois | lourd, excellent combustible ; piquets, traverses | Silvics, Kentucky (proxy chêne de Hongrie : densité 650 kg/m³, zone poreuse) |

## Particularités
- **Feuille de châtaignier** : feuille sans lobes à grosses dents, dessinée comme celle du chêne à feuilles de châtaignier (`lobes` 0, `serration` 0,85).
- **Sol calcaire** : la réponse au pH ne pénalise ni le sol brun par défaut ni la rendzine calcaire (17,3 m à 60 ans sur rendzine, comme sans la réponse) ; sur le podzol sableux acide l'arbre fait 14,5 m et 17 cm à 60 ans au lieu de 17,8 m et 31 cm (graine 1). Le joueur ou la joueuse peut donc le planter sur sol calcaire sans perte de croissance due au pH.
- **Hauteur de jardin et hauteur de forêt** : les fiches de jardin (12-18 m) sont plus basses que les 18-24 m du Silvics ; l'arbre simulé suit le Silvics.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu.

## Non trouvé
Dates de débourrement, de floraison et de chute des feuilles (aucune donnée européenne) ; âge des premiers glands et masse du gland ; densité et mécanique du bois ; profondeur d'enracinement ; seuils de gel des jeunes feuilles et des fleurs ; courbes hauteur-âge et diamètre-âge ; longévité sourcée ; notes chiffrées d'ombre, de sécheresse et d'engorgement (absent de Niinemets & Valladares 2006).
