# Tilia tomentosa (tilleul argenté) — fiche de traits

Jeu de référence : `data/validation/tilia_tomentosa.ron` (106 entrées, dont 5 entrées d'absence). Génome : `data/species/tilia_tomentosa.ron` (parti de `tilia_cordata.ron`, même genre : feuille en cœur, grappes de fleurs sous une bractée, petite noix, rejets et gourmands abondants, ectomycorhize). Faits détaillés, sources et photos libres : `docs/species/candidats/tilia_tomentosa.md`.

Tilleul du sud-est de l'Europe et de l'ouest de l'Asie (Balkans, Hongrie du Sud, Roumanie, Bulgarie, Grèce, Turquie, ouest de l'Ukraine), surtout entre 150 et 500 m d'altitude, introduit en Grande-Bretagne vers 1767 et planté en ville et dans les parcs. Grand arbre à couronne en dôme régulier ou en large pyramide, port dressé, feuilles vert sombre dessus et feutrées de blanc argenté dessous, le dernier des tilleuls à fleurir. Synonyme : *T. argentea*. Le Larousse décrit le cultivar ‘Petiolaris’, le tilleul argenté pleureur (*T. petiolaris* est l'ancien nom de ce groupe) : branches pendantes, pétioles longs, sans doute un seul clone, apparemment stérile ; il est noté dans `data/taxonomy.ron` (`rangs`) et partage ce génome, celui de l'espèce sauvage dressée. La biologie vient de Trees and Shrubs Online (arbres mesurés, feuille, fleurs, fruit), de la revue de Radoglou et al. (peuplements roumains et bulgares), de Šapić et al. (limite ouest de l'aire), des notes de Niinemets & Valladares (tolérances), de Koch & Stevenson (floraison, bourdons) et de Buican Stanciu et al. (phénologie en Roumanie).

## Port et architecture
- Couronne en dôme régulier (Trees and Shrubs Online) ; large pyramide, port dressé, extrémités des rameaux souvent pendantes (RHS) ; pyramidal (Cornell). Port étalé et branches pendantes au Larousse : c'est le cultivar ‘Petiolaris’, pas l'espèce.
- Le moteur garde une tige dominante dans la jeunesse (dominance apicale 0,72 jusqu'à 15 ans), puis un dôme sur plusieurs charpentières (0,48 à 50 ans, plus dressé que le tilleul à petites feuilles) ; charpentières basses à 52°, hautes à 28°, rameaux un peu retombants. Largeur / hauteur 0,36 à 20 ans, 0,43 à 60 ans, 0,56 à 120 ans (graine 1, `species_probe`).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à 40 m ; environ 30 m ; 18-24 m et 15-21 m (arbre de ville américain) ; peuplements roumains 17,6-30,5 m (moyenne), 19,9-31,8 m (dominante) ; plus de 15 m (classe « grande taille ») | Trees and Shrubs Online, RHS, Cornell, NC State, Radoglou (Haralamb 1967), Larousse (calibré : 28,1 m à 120 ans, âge adulte du banc ; 33,2 m au plus) |
| arbres mesurés | 37 m à Tervuren (2011) et à Sarrot (2018) ; Tortworth 34 m et 1,73 m de diamètre (2015) ; Highclere 2,05 m de diamètre pour 19 m (2012) ; Bogát (Hongrie) 2,04 m (2001) ; âges inconnus | Trees and Shrubs Online (indicatif) |
| croissance | rapide dans la jeunesse ; 4,3-7,8 m à 10 ans en rejet ; plus de 12 m en 20-50 ans ; accroissement en hauteur maximal avant 10-15 ans | Radoglou, NC State, RHS (calibré : 5,9 m à 10 ans, 22,1 m à 50 ans) |
| diamètre | environ 2 m au plus | Trees and Shrubs Online (calibré : 79 cm à 120 ans, 140 cm au plus en 300 ans) |
| houppier | 9-15 m de large ; plus de 8 m ; ‘Varsaviensis’ environ 10 m pour 25 m | NC State, RHS, Trees and Shrubs Online (calibré : 15,8 m à 120 ans) |
| fût | 11-13 m sans branche en peuplement après 45 ans | Radoglou (Kalmukov 1987) (peuplement : pas une cible ; 3,9 m pour l'arbre isolé) |
| longévité | peuplements mûrs à 150-200 ans (Roumanie) ; aucun âge de mort d'arbre isolé publié | Radoglou (calibré sans cible : une mort du tronc en 400 ans sur 5 graines, à 341 ans) |
| feuille | arrondie, en cœur, 6-11 × 6-11 cm, dents à petite pointe, dessous feutré de poils étoilés ; vert sombre dessus, argentée dessous ; jaune en automne | Trees and Shrubs Online, RHS, NC State, Larousse (mesuré : 9 × 8,5 cm ; revers argenté non dessiné) |
| floraison | mi-juillet à début août, après les autres tilleuls, 11 jours ; fin juillet au Royaume-Uni ; juin-juillet en Caroline du Nord ; fin mai à fin juin dans le sud de la Roumanie (divergence) | Koch & Stevenson, Trees and Shrubs Online, NC State, Buican Stanciu et al. (calibré au plus tard permis aux arbres : jour 175, fin juin) |
| fleurs | 4-10 par grappe pendante, blanc crème, odeur de miel, riches en nectar ; bractée de 5-11,5 cm | Trees and Shrubs Online, RHS, NC State, Larousse (couleur à l'œil ; grappe de 8 cm) |
| fruit | noix ellipsoïde de 9-10 × 7-8 mm, ligneuse, gris-beige, mûre en fin d'été ; ‘Petiolaris’ apparemment stérile | Trees and Shrubs Online, NC State (mûr au jour 245 ; dessiné comme un fruit rond) |
| première floraison | 25-30 ans pour les tilleuls en peuplement ; 10-15 ans plus tôt en rejet | Radoglou (proxy du genre : 28 ans ± 1) |
| phénologie | bourgeons verts vers le 23 mars, premières feuilles entières vers le 23 avril, chute des feuilles du 14 au 31 octobre (sud de la Roumanie) | Buican Stanciu et al., conversion de notre part (calibré : débourrement au jour 111, début de chute au jour 308) |
| lumière | note 3,34 sur 5 (tilleul à petites feuilles 4,18) ; « moyennement tolérant » et « moyennement intolérant » dans la même revue ; plein soleil ou mi-ombre | Niinemets & Valladares, Radoglou, RHS, NC State, Larousse (mesuré : 0,67) |
| sécheresse | note 2,81 sur 5 ; supporte sécheresse et chaleur mieux que le tilleul à petites feuilles ; thermophile | Niinemets & Valladares, Cornell, Šapić et al. (mesuré : 0,56) |
| engorgement | note 1,52 sur 5 ; évite les argiles à pseudogley et les zones inondables | Niinemets & Valladares, Radoglou, Šapić et al., Larousse (sol bien drainé) (mesuré : 0,30) |
| sol | pH 6,2-7,2 d'optimum ; 5,8-8,2 ; tolère 5,0-8,0 ; craie, argile, limon ou sable | Radoglou (Kalmukov 1984), Šapić et al. (Bartha 1996), Cornell, RHS (pas de réponse au pH dans le génome) |
| rusticité | −15 °C (trois flocons) ; RHS H6 (−20 à −15 °C) ; zones USDA 4-7 ; arbres vivants dans le sud de la Finlande | Larousse p. 8, RHS, Trees and Shrubs Online, NC State, Cornell (endurcissement hivernal non modélisé) |
| bois | densité à l'air 489,5 kg/m³ ; module d'élasticité 8,6 GPa et flexion 83 MPa (bois sec) | Çavuş et al. (densité estimée 490 kg/m³ ; module mesuré ; bois vert estimé) |
| écorce | lisse, gris clair à argenté jeune ; côtes plates entrecroisées dès 30 ans environ | NC State, Trees and Shrubs Online (à l'œil) |
| rejets | rejette abondamment de souche et drageonne ; un tronc mis brusquement en lumière se couvre de gourmands | Radoglou (estimé, qualitatif) |

## Particularités
- **Floraison trop tôt** : le moteur ouvre de force la floraison d'un arbre au plus tard au jour 170, pour tous les arbres ; le tilleul argenté, le dernier tilleul à fleurir (mi-juillet à début août), fleurit donc fin juin dans le jeu, en même temps que le tilleul à petites feuilles.
- **Revers argenté** : aucun trait ne colore le revers des feuilles ; le feuillage est dessiné vert sombre des deux côtés.
- **‘Petiolaris’** : le cultivar pleureur du Larousse est dans la taxonomie (trait « pleureur ») ; le joueur ou la joueuse fait pousser l'espèce sauvage, au port dressé.
- **Bourdons** : des bourdons meurent sous les arbres en fin de floraison ; la revue de Koch & Stevenson écarte un nectar toxique et retient la faim. Non simulé. Le pictogramme « toxique » du Larousse n'est confirmé par aucune source lue [à sourcer].
- Sans pucerons en général, donc sans miellat (RHS) ; reprise lente à la transplantation (Cornell) : non simulés.

## Non trouvé
Profondeur d'enracinement ; seuils de gel des jeunes pousses et des fleurs ; angle des branches ; masse du fruit ; âge des premières fleurs propre à l'espèce ; longévité d'un arbre isolé ; courbe hauteur-âge d'un arbre isolé ; photo libre du port en hiver. Sources non lues : fiche UF/IFAS (redirections sans fin), Bartha 1996 en entier et Đorđević et al. 2021 (HTTP 403), hortflora du jardin botanique de Melbourne (connexion refusée) ; fiche RHS de ‘Petiolaris’ lue par l'extrait du moteur de recherche seulement.
