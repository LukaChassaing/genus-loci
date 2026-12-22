# Tilia oliveri (tilleul d'Oliver) — fiche de traits

Jeu de référence : `data/validation/tilia_oliveri.ron` (69 entrées, dont 8 entrées d'absence). Génome : `data/species/tilia_oliveri.ron` (parti de `tilia_tomentosa.ron`, même genre et espèce la plus proche du jeu : feuille en cœur feutrée de blanc dessous, fleurs parfumées en été sous une bractée, petite noix, ectomycorhize). Faits détaillés, sources et photos libres : `docs/species/candidats/tilia_oliveri.md`.

Tilleul endémique de Chine centrale (Gansu, Hubei, Hunan, Shaanxi, Sichuan), dans les forêts sempervirentes ou mixtes de 1 300 à 2 300 m d'altitude, planté en Europe dans les arboretums et les parcs. Grand arbre qui forme vite un dôme régulier, au port étalé et ouvert, feuilles vert moyen dessus et blanches dessous, fleurs jaune pâle parfumées en été. Seulement 7 sources ont été trouvées : Trees and Shrubs Online (arbres mesurés au Royaume-Uni, botanique), la *Flora of China* (lue dans une reprise), la RHS, la pépinière Hillier (extraits du moteur de recherche, à vérifier), Plants For A Future, Richter & Dallwitz (bois du genre) et Wikipédia ; beaucoup de valeurs du génome restent celles du tilleul argenté.

## Port et architecture
- Dôme régulier formé tôt (Trees and Shrubs Online) ; port étalé et ramifié (RHS) ; étalé et ouvert (Larousse).
- Le moteur garde une tige dominante dans la jeunesse (dominance apicale 0,72 jusqu'à 15 ans), puis un dôme sur plusieurs charpentières (0,45 à 50 ans, un peu plus ouvert que le tilleul argenté) ; charpentières basses à 58°, hautes à 32°. Largeur / hauteur 0,35 à 20 ans, 0,48 à 60 ans, 0,73 à 120 ans (graine 1, `species_probe`).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 6-26 m dans l'aire d'origine ; jusqu'à 26 m ; plus de 12 m (environ 15 m) ; 15-20 m à maturité ; plus de 15 m (classe « grande taille ») | *Flora of China*, Trees and Shrubs Online, RHS, Hillier (à vérifier), Larousse (calibré : 25,0 m à 120 ans, âge adulte du banc ; 27,0 m au plus) |
| arbres mesurés | Westonbirt : 25 m et 70 cm de diamètre en 2014, plantés en 1943 (environ 71 ans) ; Peasholm Park 12 m et 66 cm ; Thenford House 8 m et 22 cm (greffé, 2009) | Trees and Shrubs Online (calibré : 23,3 m et 69 cm à 70 ans) |
| croissance | moyenne ; plus de 12 m en 20-50 ans ; environ 10 m en 25 ans | Plants For A Future, RHS, Hillier (à vérifier) (calibré : 15,7 m à 25 ans, 22,2 m à 50 ans) |
| houppier | plus de 8 m ; environ 4 m à 25 ans | RHS, Hillier (calibré : 5,5 m à 25 ans, 17,8 m à 120 ans) |
| longévité | non trouvée ; fissures de l'écorce vers 100 ans | Trees and Shrubs Online (calibré sans cible : morts du tronc entre 217 et 252 ans sur 4 graines, la cinquième vivante à 400 ans) |
| feuille | largement elliptique à ovale, base en cœur peu marqué à tronquée de biais, 5-11 × 5-10 cm ou 6-14 × 4,5-10 cm, dents aristées, pétiole de 1,5-5 cm ; vert moyen dessus, blanc feutré dessous ; jaune à or en automne | Trees and Shrubs Online, *Flora of China*, RHS, Larousse (mesuré : 9 × 7,5 cm ; revers blanc non dessiné) |
| floraison | juin-août en Chine ; en été (RHS) ; milieu de l'été (Hillier) | *Flora of China*, RHS, Hillier (calibré au plus tard permis aux arbres : jour 175) |
| fleurs | cyme pendante de 7-20 fleurs ; 6-10 fleurs jaune pâle parfumées (RHS) ; blanches selon Hillier ; jaune verdâtre au Larousse ; bractée de 5-11 cm | Trees and Shrubs Online, *Flora of China*, RHS, Hillier, Larousse (jaune pâle ; grappe de 8 cm) |
| fruit | noix ellipsoïde à globuleuse de 7-14 mm, verruqueuse, feutrée, paroi dure ; mûre en août-septembre en Chine | Trees and Shrubs Online, *Flora of China* (mûr au jour 245 ; dessiné comme un fruit rond) |
| première floraison | non trouvée | proxy du tilleul argenté : 28 ans ± 1 |
| phénologie | feuilles ouvertes tout à la fin du printemps au Royaume-Uni, après les tilleuls indigènes ; aucune date de chute des feuilles | Trees and Shrubs Online (estimé : débourrement au jour 122, contre 115 pour le tilleul à petites feuilles) |
| lumière | plein soleil ou mi-ombre ; aime le soleil | RHS, Larousse (estimé : 0,6) |
| sécheresse, engorgement | sol frais mais bien drainé (RHS) ; bonne tolérance aux sols secs, faible à l'engorgement (Hillier) | RHS, Hillier, Larousse (estimé : 0,56 et 0,30) |
| sol | craie, argile, limon ou sable, tous les pH ; tolérance moyenne au calcaire | RHS, Hillier (pas de réponse au pH dans le génome) |
| rusticité | −15 °C (trois flocons) ; RHS H6 (−20 à −15 °C) ; H5 et USDA 6 selon Trees and Shrubs Online | Larousse p. 8, RHS, Trees and Shrubs Online (endurcissement hivernal non modélisé) |
| bois | aucune valeur pour l'espèce ; densité basale du genre 0,32-0,56 g/cm³, moyenne 0,49 | Richter & Dallwitz (proxy du genre : 490 kg/m³) |
| écorce | gris clair, fissures peu profondes vers 100 ans (Trees and Shrubs Online) ; gris foncé, lisse, sillons peu profonds (*Flora of China*) | à l'œil, entre les deux |

## Particularités
- **Floraison trop tôt** : le moteur ouvre de force la floraison d'un arbre au plus tard au jour 170, pour tous les arbres ; le tilleul d'Oliver, qui fleurit au milieu de l'été au Royaume-Uni, fleurit fin juin dans le jeu.
- **Revers blanc** : aucun trait ne colore le revers des feuilles ; le feuillage est dessiné vert des deux côtés.
- **Chiffres de Hillier** : 10 m sur 4 m à 25 ans et 15-20 m à maturité viennent d'extraits du moteur de recherche (page en 403), à vérifier dans un navigateur ; le génome suit plutôt les arbres mesurés de Westonbirt.
- Sans pucerons en général, donc sans miellat (RHS) ; arbres semi-adultes de 5 m transplantés avec succès ; germination lente (jusqu'à 8 ans pour une graine stockée) : non simulés.

## Non trouvé
Longévité ; âge des premières fleurs ; dates de débourrement et de chute des feuilles en Europe ; profondeur d'enracinement ; seuils de gel des jeunes pousses et des fleurs ; densité et mécanique du bois de l'espèce ; masse du fruit ; angle des branches ; photo libre du port en hiver, de la fleur, du fruit et de l'écorce. Non consulté : Pigott 2012, *Lime-trees and Basswoods* (Cambridge University Press), qui pourrait combler plusieurs de ces manques.
