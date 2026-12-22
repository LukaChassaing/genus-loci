# Quercus coccinea (chêne écarlate) — fiche de traits

Jeu de référence : `data/validation/quercus_coccinea.ron` (168 entrées, dont 6 entrées d'absence). Génome : `data/species/quercus_coccinea.ron` (parti de `quercus_rubra.ron`, même section *Lobatae*, déjà calé ; courte vie et feuille à 7 lobes d'après `quercus_palustris.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_coccinea.md`.

Chêne du groupe des chênes rouges, de l'est des États-Unis (crêtes et pentes sèches, sols sableux ou caillouteux, acides et pauvres), planté en Europe depuis la fin du XVIIe siècle pour sa couleur d'automne. Croissance rapide, courte vie, pleine lumière, sécheresse bien supportée, engorgement mal. La biologie vient de la sylviculture américaine (Johnson 1990, *Silvics of North America* ; Carey 1992, FEIS) ; les arbres datés d'Europe et les records de Trees and Shrubs Online ; les tailles de culture de la RHS, de Van den Berk, de NC State et du Morton Arboretum ; les notes de tolérance de Niinemets & Valladares (2006) ; le bois du *Wood Handbook* (2010).

## Port et architecture
- Couronne ouverte et arrondie (FEIS, Larousse), étroite mais ouverte et asymétrique, très étalée si l'arbre a de la place, à l'ombre tamisée (Trees and Shrubs Online) ; large, aux branches horizontales, ovoïde puis arrondie (Van den Berk).
- Branches mortes gardées dans la couronne et haut sur le tronc, bas du tronc net (Trees and Shrubs Online, Oaks of the World) ; élagage naturel médiocre (Silvics).
- Le moteur garde la jeunesse excurrente du chêne rouge (dominance apicale 0,75 jusqu'à 20 ans), puis 0,52 à l'âge adulte (50 ans, « mûrit tôt ») ; charpentières plus à plat que le chêne rouge (consignes 68° et 35°, insertion à 50°) ; feuillage moins dense (3,8 au lieu de 4,5) pour la couronne ouverte. Simulé (graine 42 de `species_probe`) : 15,0 m et 18,4 cm à 20 ans (largeur / hauteur 0,41), 23,8 m et 49,6 cm à 60 ans (0,57), 25,0 m et 70,6 cm à 100 ans (0,73) ; fût de 2,8 à 4,6 m ; rafale critique plus forte sans feuilles qu'en feuilles à tous les âges.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | adulte à 18-24 m, 30 m au plus ; 20-25 m ; 24 m ; 15-24 m ; 12-23 m ; 25 m ; 20-30 m ; plus de 15 m | Silvics, FEIS, Van den Berk, RHS, NC State, Morton, Oaks of the World, Wood Database, Wikipédia, Larousse (calibré : 24,8 m à 90 ans, âge adulte du banc ; 25,6 m au plus) |
| arbres datés | Longstock (1948) 24 m à ~75 ans ; Nymans (1902) 28,4 m et 99 cm à ~121 ans | Trees and Shrubs Online (simulé : 24,4 m à 75 ans ; 25,4 m et 80 cm à 121 ans) |
| records | 29 m (Royaume-Uni) ; 34,5 m (Payssas, planté en 1930) ; 39 m × 162 cm (New Jersey) ; 123-124 cm (Longstock, Brooklands) ; 2,1 m (Monza, plus de 200 ans) | Trees and Shrubs Online (simulé : 25,6 m et 83 cm au plus en 200 ans) |
| diamètre | 61-91 cm à maturité, 122 cm au plus ; tronc de 1-1,2 m | Silvics, FEIS, Wood Database (calibré : 64 cm à 90 ans) |
| houppier | 13,7-18,3 m ; 12,2-22,9 m ; 8-15 m ; plus de 8 m | NC State, Morton, Van den Berk, RHS (calibré : 17,2 m à 90 ans) |
| longévité | courte vie ; « longévive » ; plus vieil arbre interdaté 148 ans, 212 ans d'après une plantation (extraits) | FEIS, Temperate Plants Database, NC State, Eastern OLDLIST (calibré : morts à 61, 95, 131 et 134 ans, la 5e graine vivante à 200 ans ; médiane 131 ans) |
| feuille | 7-16 × 8-13 cm, 5-9 lobes profonds à soies, sinus en C ; 9-15 × 6-11 cm ; 7-9 lobes ; pétiole 2,5-6 cm ; vert foncé luisant | Trees and Shrubs Online, Van den Berk, RHS, NC State, Morton, Oaks of the World, Larousse (mesuré : 12 × 10 cm, 7 lobes, pétiole 0,3 du limbe) |
| couleurs | écarlate vif et durable ; vermillon, plus tardif que les autres chênes, six à huit semaines | RHS, Van den Berk, Trees and Shrubs Online, Larousse (à l'œil : anthocyanes les plus fortes et durables des chênes du jeu ; fin de chute au jour 344 en moyenne contre 334 pour le chêne rouge) |
| marcescence | feuilles brunes gardées jusqu'au milieu de l'hiver | Van den Berk (estimé : 0,55, jusqu'à 20 ans) |
| floraison | avril-mai ; fin avril à fin mai (New York) ; mai ; chatons de 6-8 cm | Silvics, New York Metropolitan Flora, Van den Berk, Oaks of the World (proxy chêne rouge : pleine floraison au jour 117) |
| glands | 1,2-2,5 cm, cupule couvrant 1/3 à 1/2 ; mûrs en **deux** saisons, fructification d'août à octobre | Trees and Shrubs Online, Oaks of the World, Van den Berk, UIPLANTS, Silvics, New York Metropolitan Flora (calibré : mûrs au jour 275 de l'année de floraison ; carte de 1,8 cm, non affichée) |
| première fructification | 20 ans ; production maximale après 50 ans | Silvics, NC State, Trees and Shrubs Online (mesuré : 20 ans ± 1) |
| glandées | bonnes récoltes tous les 3-5 ans, irrégulières | Silvics, Trees and Shrubs Online (mesuré : intervalle 4 ans ; année creuse estimée à 0,15) |
| racines | fort pivot, peu de latérales, transplantation difficile | Silvics, FEIS, Morton, NC State (pivot du chêne rouge ; 6 latérales au lieu de 8, estimé ; profondeur non trouvée, 4 m estimé) |
| engorgement | note 1 sur 5 ; crêtes et pentes sèches ; « convient aux sols humides » selon Van den Berk | Niinemets & Valladares, Silvics, FEIS, Van den Berk (mesuré : 0,20 ; divergence gardée) |
| pH du sol | préfère l'acide ; moins de chlorose en sol alcalin que le chêne des marais ; aucun seuil publié | Trees and Shrubs Online, NC State, FEIS (pas de réponse au pH) |
| lumière | très intolérant ; note 2,07 sur 5 ; jeunes plants tolérant un ombrage latéral | Silvics, FEIS, Niinemets & Valladares, Temperate Plants Database (mesuré : 0,41 ; jeune 0,50 estimé) |
| sécheresse | note 4 sur 5 ; dominant sur stations sèches | Niinemets & Valladares, Silvics (mesuré : 0,80) |
| rusticité | −15 °C (trois flocons) ; RHS H6 ou H7 selon la source ; zone 5b ; environ −30 °C | Larousse p. 8, RHS, Trees and Shrubs Online, Van den Berk, Temperate Plants Database (endurcissement hivernal non modélisé) |
| bois | densité basale 0,60 ; bois vert : MOR 72 MPa, MOE 10,2 GPa ; retrait tangentiel 10,8 % ; durabilité minime | *Wood Handbook*, Wood Database (mesuré ; densité verte 1 080 kg/m³ en proxy de l'humidité du chêne rouge du nord) |
| rejets | souches qui rejettent plus âgées et plus grosses que les autres chênes, rejets plus nombreux et plus rapides ; ~100 % jusqu'à 10 cm, 18 % à 61 cm | Silvics, FEIS (estimé : 0,98, vigueur 2,6) |
| écorce | mince ; gris foncé à brun foncé, crêtes écailleuses, écorce interne rose orangé ; pourritures entrant par les chicots | Trees and Shrubs Online, Van den Berk, Morton, Silvics (à l'œil ; compartimentage 0,5 et infection 0,09 estimés) |

## Particularités
- **Couleur d'automne tardive et longue** : réglée par une sénescence un peu plus tardive et une chute plus lente que le chêne rouge (30 jours) ; la variabilité d'un arbre à l'autre et le flétrissement par une gelée précoce (Trees and Shrubs Online) ne sont pas représentés.
- **Gland en deux ans** : comme chez les autres chênes rouges du jeu, le gland simulé mûrit l'automne de sa floraison, à la bonne saison mais un an trop tôt.
- **Climat maritime** : selon Bean (via la Temperate Plants Database), l'arbre aoûte mal son bois et gèle l'hiver dans les étés frais ; ni l'aoûtement ni les dégâts de gel du bois ne sont modélisés.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu. Aucune capture Godot n'a été faite pour cette espèce.

## Non trouvé
Dates de débourrement et de chute des feuilles ; masse du gland ; profondeur d'enracinement maximale ; seuils de gel des jeunes feuilles et des fleurs ; longévité chiffrée lue en entier (OLDLIST refusé, 403) ; courbe hauteur-âge d'arbre isolé. Sources non lues (accès refusé ou introuvable) : chapitre *Quercus* du *Woody Plant Seed Manual*, Bonner & Vozzo 1987, fiche ST-545 de l'Université de Floride, texte intégral de Burnett et al. 2021.
