# Populus alba (peuplier blanc) — fiche de traits

Jeu de référence : `data/validation/populus_alba.ron` (119 entrées). Génome : `data/species/populus_alba.ron` (parti de `populus_canescens.ron`, le peuplier grisard, hybride naturel de *P. alba* et du tremble). Faits détaillés, sources et photos libres : `docs/species/candidats/populus_alba.md`.

Espèce indigène d'Europe centrale et méridionale, d'Afrique du Nord et d'Asie centrale (jusqu'à environ 62° N) : arbre pionnier des forêts riveraines et des dunes, qui se multiplie surtout par drageons. Les meilleures données viennent de l'atlas européen JRC (Caudullo & de Rigo 2016) et des lignes directrices EUFORGEN (Palancean et al. 2018) ; les fiches urbaines (Paris, Cadix) et américaines (arbres plantés, Dakota du Nord, Connecticut) décrivent des arbres de ville ou introduits, plus petits.

## Port et architecture
- Port étalé (Larousse) ; tronc jamais droit, d'ordinaire penché, houppier large et arrondi à grosses branches irrégulières, souvent fourchues (atlas) ; tige droite au nord continental, courbe en Méditerranée (EUFORGEN) ; houppier ovale, ouvert, irrégulier (UConn) ; à l'inverse, tronc droit et houppier étroit aux États-Unis (Virginia Tech).
- Le moteur donne une tige dominante jeune (dominance apicale 0,7 jusqu'à 8 ans) puis un houppier plus large (0,54 adulte) : L/H 0,37 à 20 ans, 0,41 à 35 ans, 0,58 à 100 ans ; 22,5 m de large à 180 ans. Le houppier d'âge moyen reste plus étroit que le port étalé du Larousse. Le tronc penché et sinueux des provenances méditerranéennes n'est pas dessiné.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; 30 m à maturité, rarement 40 m ; 15-30 m ; 15-25 m ; 30 m (Paris) | Larousse p. 59-60, atlas JRC, Wikipédia en (Rushforth), Wood Database, Ville de Paris (calibré : 32,3 m à 180 ans, 37,6 m au plus) |
| croissance | 20-25 m et 50 cm de diamètre à 30-40 ans | EUFORGEN (calibré : 21,6 m et 47 cm à 35 ans) |
| diamètre adulte | 1 m à maturité ; jusqu'à 2 m ; 0,6-1 m | atlas (peuplements), Wikipédia en, Wood Database (simulé : 1,61 m à 180 ans, 2,23 m au plus) |
| arbres plantés ou urbains | 18-30 m (Connecticut), 12-18 m et record de l'État 19,8 m (Dakota du Nord), 10-20 m (Cadix) | UConn, NDSU, Cadix (non calés : climat, ville) |
| largeur du houppier | 12-18 m ; 11-15 m ; 10 m (Paris) ; 6-8 m (Cadix) ; étalement dessiné sur une échelle de 0 à 22,5 m | UConn, NDSU, Paris, Cadix, Larousse (simulé : 22,5 m à 180 ans) |
| longévité | 300-400 ans ; jusqu'à 400 ans ; « petite » (< 100 ans) pour un arbre de ville | atlas, EUFORGEN (page d'espèce), Paris (calibré : médiane 352 ans, 4 graines sur 5 mortes en 400 ans) |
| première floraison | 8-10 ans ; graines viables en abondance dès 10 ans | EUFORGEN, MITECO (mesuré : 9 ans ± 1) |
| floraison | février-avril, avant les feuilles ; chatons en mars à Paris ; début avril-début mai à New York | EUFORGEN, MITECO, Cadix, Paris, NYMF (estimé : jour 70 à Rennes) |
| graines | environ un mois après la pollinisation, récolte avril-juin ; début de l'été ; 1,6-1,8 million de graines par kg | MITECO, atlas (mesuré : maturation 30 jours, jour 108 ; graine 0,6 mg) |
| débourrement, chute | non datés | (estimé, comme le peuplier grisard) |
| feuille | 6-12 cm, 3-5 lobes grossièrement dentés, plus longue que large ; limbe 3-12 × 3-11 cm, pétiole 1-6 cm ; palmée sur les pousses longues, ovale sur les rameaux courts ; vert foncé dessus, blanche et feutrée dessous ; jaune en automne | atlas, NYMF, VicFlora, Larousse, Paris (mesuré : 8,5 × 7 cm, 5 lobes) |
| chatons | mâles gris à étamines rouges 5-8 cm ; femelles gris-vert 10-15 cm | atlas, VicFlora, NYMF (mesuré : 6,5 et 10 cm) |
| bois | densité basale 0,36 ; 440 kg/m³ à 12 % ; MOR 65 MPa et MOE 8,9 GPa à 12 % ; très léger, tendre, non durable | Wood Database, atlas (mesuré : 360 kg/m³ ; bois vert estimé) |
| écorce | blanc crème piqueté de losanges noirs, noire et crevassée à la base des vieux arbres | atlas, Virginia Tech (à l'œil) |
| racines | latérales, proches de la surface ; « profondes et fibreuses » (Dakota du Nord) ; 1,5-2,5 m (arbre urbain, Cadix) | EUFORGEN, Paris, NDSU, Cadix (2,5 m) |
| tolérances | héliophile ; supporte les inondations longues et un peu de sel ; résistant à la sécheresse (Paris, UConn), branches qui meurent en longue sécheresse (NDSU) | EUFORGEN, atlas, Paris, UConn, NDSU (estimé : ombre 0,25, sécheresse 0,4, engorgement 0,6) |
| rusticité | −15 °C (trois flocons) ; zone USDA 3 ; −5 °C (Cadix) | Larousse p. 8 et 60, NDSU, UConn, Paris, Cadix |
| drageons | drageons jusqu'à 30-50 m de l'arbre, un quart d'hectare pour un arbre ; rejette de souche et de racine | atlas, EUFORGEN, MITECO (estimé : drageons 0,9, rejets de souche 0,8) |

## Particularités
- Espèce dioïque : le moteur ne distingue pas les sexes ; il dessine des chatons gris-rouge au printemps et des chatons fructifères (texture de samare générique).
- Revers blanc des feuilles : aucun trait de feuille bicolore, une seule couleur de feuillage.
- Feuilles différentes des pousses longues (palmées) et des rameaux courts (ovales) : une seule feuille dessinée, à 5 lobes.
- Le drageonnement à distance de l'arbre n'est pas simulé (seule la souche rejette après la mort du tronc).

## Non trouvé
Dates moyennes de débourrement et de chute des feuilles ; seuils de gel des jeunes feuilles et des fleurs ; pousse annuelle maximale ; angle d'insertion des branches ; profondeur d'enracinement d'un arbre sauvage ; type de mycorhize ; tolérances chiffrées à l'ombre, à la sécheresse et à l'engorgement ; mécanique du bois vert.
