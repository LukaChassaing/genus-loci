# Alnus incana (aulne blanc) — fiche de traits

Jeu de référence : `data/validation/alnus_incana.ron` (83 entrées). Génome : `data/species/alnus_incana.ron` (parti de `alnus_cordata.ron`, même genre, pionnier de lumière à vie courte). Faits détaillés, sources et photos libres : `docs/species/candidats/alnus_incana.md`.

Bétulacée d'Europe du Nord et des montagnes d'Europe centrale, jusqu'à la limite nord de la forêt en Scandinavie et en Russie. Le génome se cale sur l'*European Atlas of Forest Tree Species* (Houston Durrant et al. 2016), Trees and Shrubs Online (arbres records datés), la RHS, Wikipédia et le Larousse. Les seules mesures d'arbres en nombre (Liepiņš et al. 2023, Lettonie ; Uri et al. 2003, Estonie) viennent de peuplements : elles bornent l'arbre sans le caler.

## Port et architecture
- Arbre conique (Larousse), puis houppier ouvert, arrondi ou ovale ; souvent buisson à plusieurs tiges à l'état sauvage (atlas, Trees and Shrubs Online).
- Le moteur garde une tige dominante (dominance apicale 0,8 jusqu'à 10 ans, 0,55 adulte) : houppier étroit, 6,9 m de large à 40 ans pour 19,3 m de haut (plus de 8 m selon la RHS).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à environ 24 m ; jusqu'à 25 m ; jusqu'à 20 m ; 15-20 m ; 7-15 m ; plus de 15 m (classe « grande taille ») | atlas, Trees and Shrubs Online, RHS, Wikipédia en et fr, Larousse (calibré : 19,3 m à 40 ans, 22,3 m au plus) |
| records | 25,5 m et 172 cm de tour (Leigh Woods) ; 28 m (Castlemilk, 1984) ; 23,3 m et 120 cm de tour (Hare Hill) | Trees and Shrubs Online (simulé : 22,3 m, tour d'environ 157 cm en fin de vie) |
| croissance jeune | 4,6 ± 0,9 m à 4 ans en plantation dense (15 750 plants/ha) | Uri et al. 2003 (simulé : 2,9 m à 4 ans pour l'arbre isolé) |
| peuplements de Lettonie | 81 arbres de 4 à 64 ans : hauteur moyenne 15,1 m (3,9-25,6), DBH moyen 13,5 cm (2,2-30,6) | Liepiņš et al. 2023 (non comparable : peuplement) |
| diamètre | records de 38-55 cm (tour de 120-172 cm) | Trees and Shrubs Online (calibré : 33 cm à 40 ans, environ 50 cm au plus) |
| longévité | environ 60 ans ; 60-100 ans au plus ; espèce de courte vie | atlas (d'après Hytteborn et al. 2005), Wikipédia en et fr, EUFORGEN (calibré : médiane 68 ans, morts entre 52 et 92 ans) |
| floraison | fin février à mai, avant les feuilles, une semaine avant l'aulne glutineux ; avec le noisetier en Lituanie-Lettonie (23-28 mars) ; avant le noisetier en Norvège | atlas, Romanovskaja et al. 2009, NIBIO (calibré : pleine floraison au jour 60 à Rennes) |
| saison feuillée | aucune date trouvée ; feuilles un peu après la floraison | NIBIO (estimé : débourrement vers le jour 105, chute finie vers le jour 340) |
| fruits | cône ligneux de 1-2 cm par 2 à 6 ; samares mûres et dispersées de septembre à novembre | atlas, Trees and Shrubs Online (calibré : maturité au jour 263) |
| chatons | mâles jaunes de 5-10 cm par 3 ou 4 ; 3-10 cm à la floraison | atlas, Trees and Shrubs Online (carte de 7 cm) |
| feuille | 3-11 × 2-9 cm, pétiole 8-17 mm ; 5-11 × 4-8 cm ; ovale, doublement dentée, vert mat dessus, grise et duveteuse dessous | Trees and Shrubs Online, Wikipédia en, atlas, RHS, Larousse (mesuré : 7 × 5 cm, pétiole 0,18 du limbe) |
| bois | densité basale 383 ± 2 kg/m³ (Lettonie) ; 359 kg/m³ (Suède) | Liepiņš et al. 2023 (mesuré : 383 kg/m³) |
| écorce | lisse, gris clair à gris foncé, se fissurant avec l'âge | atlas, Trees and Shrubs Online (à l'œil) |
| tolérances | ombre 2,3/5, sécheresse 1,89/5, engorgement 2,84/5 ; pionnier de lumière ; supporte mal la forte sécheresse | Niinemets & Valladares 2006, Forest Research (mesuré : 0,46, 0,38, 0,57 = note / 5) |
| rusticité | −15 °C (trois flocons) ; RHS H7 (sous −20 °C) ; zone USDA 2 ; jusqu'à la limite nord de la forêt | Larousse p. 8, RHS, Trees and Shrubs Online, atlas (endurcissement hivernal non modélisé) |
| racines | superficielles, couche dense vers 0,2-0,3 m au bord des rivières ; nodosités à *Frankia alni* ; profondeur maximale non trouvée | Stamer et al. 2024 (résumé), Wikipédia en, atlas (mesuré : `lateral_depth_m` 0,3 ; estimé : 1,8 m) |
| rejets | drageonne librement, surtout après blessure ; rejets et drageons dès 3-5 ans ; recépage facile | Trees and Shrubs Online, Forest Research, atlas (estimé : rejets de souche 0,75) |

## Particularités
- L'aulne fixe l'azote de l'air grâce aux nodosités de ses racines (*Frankia alni*) : le moteur n'a pas cette symbiose, le génome porte une ectomycorhize comme les autres Bétulacées.
- L'aulne blanc drageonne : de nouvelles tiges sortent des racines loin du tronc. Le moteur ne simule qu'une tige ; `root_suckering` ne sert qu'à faire repartir la souche après la mort du tronc ou un recépage.
- Les chatons mâles se forment la saison précédente : seule leur ouverture, en février-mars à Rennes, est dessinée.

## Non trouvé
Dates de débourrement et de chute des feuilles ; âge de la première floraison ; masse des graines et des cônes ; profondeur d'enracinement maximale ; seuils de gel des jeunes feuilles et des fleurs ; courbe hauteur-âge d'arbre isolé ; propriétés mécaniques du bois.
