# Sassafras albidum (sassafras) — fiche de traits

Jeu de référence : `data/validation/sassafras_albidum.ron` (133 entrées, dont 6 entrées d'absence). Génome : `data/species/sassafras_albidum.ron` (parti de `prunus_serotina.ron`, le cerisier noir : pionnier nord-américain des vieux champs, héliophile, drageonnant, à drupes sombres mangées par les oiseaux). Faits détaillés, sources et photos libres : `docs/species/candidats/sassafras_albidum.md`.

Arbre caduc de l'est de l'Amérique du Nord, cultivé en Europe depuis les années 1630 ; il réussit mieux en Europe continentale du nord qu'au climat océanique britannique (Trees and Shrubs Online). Famille des Lauracées, nouvelle dans le jeu avec le genre *Sassafras* (même famille chez Cronquist). La source principale est le chapitre de Griggs (1990) dans *Silvics of North America*, qui décrit des arbres de forêt de l'aire naturelle ; les tailles de culture viennent des fiches d'universités américaines et de la RHS.

## Port et architecture
- Port d'abord dressé, puis qui s'étale ; houppier arrondi, plus haut que large (Larousse) ; branches courtes et fortes à angle droit, couronne étroite à sommet plat (Griggs) ; pyramidal jeune, ovale et irrégulier adulte (Cornell, Kentucky) ; ramification sympodiale (Illinois).
- Le moteur garde une tige unique jusqu'à 10 ans (dominance apicale 0,70), puis 0,52 à partir de 35 ans, avec des relais de flèche fréquents (0,10 par an) pour la ramification sympodiale. Charpentières basses visées à 80° de la verticale, hautes à 45°. Largeur / hauteur 0,50 à 20 ans, 0,51 à 40 ans, 0,61 à 60 ans, 0,73 à 100 ans (graine 1, `species_probe`).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 9-20 m, parfois 30 m ; 9-18 m (arbre de paysage) ; plus de 12 m en 20-50 ans ; 30 m au plus sur les meilleures stations ; plus de 15 m (classe « grande taille ») | Trees and Shrubs Online, NRCS, NC State, Cornell, Kentucky, RHS, Griggs, Larousse (calibré : 17,9 m à 60 ans, 20,3 m au plus en 150 ans) |
| arbres en Europe | un peu moins de 20 m (Savill Garden, 2021) ; 13 m (Weston Park, 2019), âges non donnés | Trees and Shrubs Online (lus à l'âge adulte du banc, 60 ans) |
| diamètre | 15-20 cm en moyenne, 38 cm au plus (arbres de forêt) ; jusqu'à 60 cm ; 0,6-1 m | Griggs, Wikipédia, The Wood Database (calibré : 38,5 cm à 60 ans, 59 cm au plus ; divergence gardée) |
| croissance | jusqu'à ~65 cm par an ; modérément rapide, rapide ou lente à modérée selon les sources ; drageons de 3,7 m en 3 ans | Trees and Shrubs Online, Griggs, NC State, Illinois (pousse maximale 0,65 m) |
| houppier | 7,5-12 m ; 6-8 m ; plus de 8 m en 20-50 ans ; jusqu'à 12 m | NC State, Cornell, Kentucky, NRCS, RHS, Wikipédia (calibré : 10,7 m à 60 ans) |
| longévité | non trouvée | estimé : `typical_lifespan_years` 100 ; mort médiane du tronc à 110 ans (103-123 sur 5 graines) |
| feuille | 8-18 × 5-12 cm ; trois formes sur un même rameau (entière, en moufle, trilobée) ; bord entier, aromatique, dessous blanchâtre | Trees and Shrubs Online, Virginia Tech, NC State, UConn, Kentucky, Griggs (12 × 8 cm, forme trilobée seule) |
| couleurs | vert foncé luisant ; automne jaune, orange, rouge à pourpre | Larousse, RHS, NRCS, Kentucky (pigments à l'œil) |
| fleurs | petites grappes pendantes vert jaunâtre de ~5 cm, sans pétales, avec ou juste avant les feuilles ; dioïque | Griggs, Virginia Tech, NC State, NRCS, Larousse (pleine floraison au jour 119 à Rennes ; dioécie non modélisée) |
| fruits | drupe bleu foncé de 8-13 mm sur un pédicelle rouge, mûre en août-septembre ; bonnes récoltes tous les 1-2 ans ; premières graines vers 10 ans | Griggs, NC State, UConn, Kentucky (maturité au jour 246 ; premières fleurs à 10 ans) |
| phénologie | feuilles naissantes le 26 avril à Weston Park (photo datée) ; chute des feuilles non trouvée | Trees and Shrubs Online (débourrement au jour 116 à Rennes) |
| racines | latérales presque toutes entre 15 et 50 cm de profondeur, +74 cm par an ; « pivot profond » selon une fiche | Griggs (Duncan 1935), NRCS (latérales à 0,33 m, extension 0,74 m/an) |
| drageons et rejets | drageons prolifiques, fourrés clonaux ; rejets de souche abondants chez le jeune | Griggs, UConn, Kentucky, NC State (`root_suckering` 0,95, `stump_sprouting` 0,8 estimés) |
| lumière | intolérante à l'ombre à tout âge ; plein soleil à mi-ombre en culture | Griggs, RHS, NC State, Cornell (estimé : `shade` 0,18) |
| sol | pH optimal 6,0-7,0, toléré 5,0-7,4 ; sol acide (Larousse) ; chlorose en sol alcalin (cinq sources) ; du sable des dunes aux limons argileux | Griggs, Cornell, Larousse, Trees and Shrubs Online, NC State, UConn, Illinois, Kentucky (réponse au pH : plateau 5,0-7,0, nulle sous 3,5 et au-dessus de 9,0) |
| eau | sol frais bien drainé ; sécheresses passagères et sol parfois saturé tolérés ; pourriture des racines en argile humide | Cornell, RHS, NRCS (estimé : `drought` 0,5, engorgement 0,25) |
| rusticité | −15 °C (trois flocons) ; RHS H5 ; H6, zones USDA 4-9 | Larousse p. 8, RHS, Trees and Shrubs Online, NC State, UConn, Cornell, Kentucky (non modélisé) |
| bois | densité relative 0,42 ; MOR 62,1 MPa et MOE 7,72 GPa à 12 % ; durable à très durable ; tendre, cassant, léger | The Wood Database, Griggs (densité 420 kg/m³ ; bois vert estimé) |

## Particularités
- **Trois formes de feuilles** sur le même rameau : le moteur n'a qu'une forme par espèce ; la feuille trilobée est dessinée.
- **Sol acide** : le génome porte une réponse au pH (comme le chêne des marais). Sur le sol brun de référence (pH 5,5-6,0) elle ne change rien ; sur la rendzine (pH 7,5-8,3), l'arbre de 60 ans fait 6,9 m et 5,8 cm de DBH au lieu de 15,6 m et 21,2 cm sans réponse au pH (graine 1) : la chlorose calcaire est rendue par la croissance, sans feuilles jaunes à l'écran.
- **Drageons** : l'arbre simulé n'a qu'un tronc ; les drageons ne poussent qu'après la mort du tronc ou une coupe. Le fourré clonal d'un arbre vivant n'est pas représenté.
- **Dioécie** : chaque arbre simulé fleurit et porte des fruits, comme un pied femelle.

## Non trouvé
Longévité chiffrée ; date de chute des feuilles ; date de débourrement mesurée en Europe (seulement une photo datée) ; masse d'un fruit ; type de mycorhize (arbusculaire estimé, [à sourcer]) ; porosité des cernes (zone poreuse estimée, [à sourcer]) ; densité du bois vert ; profondeur racinaire maximale ; seuil de gel des jeunes feuilles. Sources non lues : FEIS (Sullivan 1993), Flora of North America, Woody Plant Seed Manual, monumentaltrees.com (403), Missouri Botanical Garden (certificat).
