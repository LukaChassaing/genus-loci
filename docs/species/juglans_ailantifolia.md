# Juglans ailantifolia (noyer du Japon) — fiche de traits

Jeu de référence : `data/validation/juglans_ailantifolia.ron` (101 entrées, dont 5 entrées d'absence). Génome : `data/species/juglans_ailantifolia.ron` (parti de `juglans_regia.ron`, même genre : feuille composée dessinée comme une seule lame, noix, juglone, mycorhize arbusculaire). Faits détaillés, sources et photos libres : `docs/species/candidats/juglans_ailantifolia.md`.

Noyer du Japon, de Sakhaline et des Kouriles, arbre des sols frais des vallées et des bords de rivière, planté en Europe dans les parcs et les arboretums. Arbre étalé à couronne large et ronde, croissance rapide, très grandes feuilles composées, longs chatons mâles verts. Synonymes : *J. sieboldiana*, *J. mandshurica* var. *sachalinensis* (rang retenu par Trees and Shrubs Online d'après la *Flora of Japan*), orthographe *J. ailanthifolia*. Le Larousse décrit la var. *cordiformis*, le « heartnut » : forme de culture connue seulement du Japon, qui ne diffère du type que par sa noix aplatie en cœur à coque mince ; elle est notée dans `data/taxonomy.ron` (`rangs`) et partage ce génome. La biologie vient de l'institut forestier de Hokkaido (bois, écorce, taille), de Trees and Shrubs Online (arbres plantés en Europe), de la *Flora of New Zealand* et d'Oregon State (description), des notes de Niinemets & Valladares (tolérances) et des fiches de culture du heartnut (Perennia, Society of Ontario Nut Growers : fruits, rusticité, sol).

## Port et architecture
- Arbre étalé à couronne large et ronde (Oregon State, *Flora of New Zealand*, Larousse) ; rameaux étalés, pousse de l'année épaisse (1-1,5 cm) et très velue (Hokkaido) ; fait volontiers plusieurs flèches (Perennia).
- Le moteur garde une tige dominante dans la jeunesse (dominance apicale 0,66 jusqu'à 10 ans), puis la laisse se diviser (0,40 à 35 ans) ; charpentières basses à 75°, hautes à 50° ; perte du bourgeon terminal 8 % par an. Largeur / hauteur 0,36 à 20 ans, 0,96 à 60 ans, 0,97 à 90 ans (graine 1, `species_probe`).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | jusqu'à 30 m ; 20 m et plus ; 15-20 m ; ~15 m (naturalisé) ; 20 m, rarement 30 m ; jusqu'à 25 m (espèce au sens large) ; plus de 15 m (classe « grande taille ») | Hokkaido, Sumitomo Forestry, Oregon State, *Flora of New Zealand*, Wikipédia, Trees and Shrubs Online, Larousse (calibré : 20,2 m à 90 ans, âge adulte du banc ; 23,6 m au plus) |
| arbres plantés en Europe | Belgrove (Irlande) 15 m et 54 cm en 2010, 7 m en 1903 ; Oxford 21 m et 35 cm (identification douteuse) ; Potsdam 16,5 m ; Althorp 13 m (var. *cordiformis*) ; âges inconnus | Trees and Shrubs Online, d'après The Tree Register (indicatif : 20,2 m et 65 cm à 90 ans) |
| diamètre | 40-80 cm ; près de 1 m | Wikipédia, Hokkaido (calibré : 65 cm à 90 ans, 99 cm au plus) |
| croissance | rapide ; pousses de 50 à 100 cm et plus par an | Trees and Shrubs Online, Society of Ontario Nut Growers (mesuré : pousse maximale 0,9 m) |
| houppier | large et rond ; port étalé ; 20-30 m d'étalement pour 15 m de haut en verger | Oregon State, Larousse, Society of Ontario Nut Growers (verger : pas une cible ; calibré : `crown_spread_ratio` 1,6) |
| longévité | environ 30 ans (sans source) ; « long lived » | FAO Ecocrop, Society of Ontario Nut Growers (calibré sans cible fiable : morts du tronc de 75 à 223 ans, une graine vivante à 300 ans, médiane 211 ans) |
| feuille | composée imparipennée, 50-90 cm, 11-17 folioles ; 70-80 cm ; jusqu'à 60 cm ; luisante, vert vif | Wikipédia, Hokkaido, *Flora of New Zealand*, Oregon State, Larousse (mesuré : une seule lame de 60 × 20 cm, feuille composée non dessinée) |
| floraison | avril-mai, avec les jeunes feuilles ; chatons mâles de 15-30 cm, vert-jaune ; fleurs femelles rouges, 10-20 en épi dressé ; arbres en fleurs les 3 et 14 mai à Wrocław | Trees and Shrubs Online, Wikipédia, Oregon State, Hokkaido, Larousse, photos de Commons (calibré : pleine floraison au jour 134 ; chatons de 20 cm) |
| noix | 2,5-4 cm, brou visqueux à poils roux, 4-13 par grappe ; mûre mi-septembre à fin septembre (Canada) ; août-octobre (Chine, espèce au sens large) | *Flora of New Zealand*, Hokkaido, Oregon State, Trees and Shrubs Online, Perennia, Society of Ontario Nut Growers (calibré : mûre au jour 267 ; masse estimée 10 g) |
| première fructification | semis 3-5 ans après la plantation, récolte utile après 6-8 ans ; greffés 1-3 ans | Perennia, Society of Ontario Nut Growers (verger : pas une cible ; estimé : 7 ans ± 1) |
| lumière | note 2,75 sur 5 (noyer commun 2,27) ; plein soleil en culture ; pas d'ombre | Niinemets & Valladares, Oregon State, Plants For A Future, Larousse (mesuré : 0,55) |
| sécheresse | note 2 sur 5 (noyer commun 2,98) | Niinemets & Valladares (mesuré : 0,4) |
| engorgement | note 2 sur 5 (noyer commun 1,42) ; bords de rivière ; sol bien drainé en culture | Niinemets & Valladares, Goto & Hayashida, Sumitomo Forestry, Perennia, Larousse (mesuré : 0,4) |
| sol | pH 6-7, sable à limon argileux fertile et bien drainé ; sols légers à lourds | Society of Ontario Nut Growers, Plants For A Future (pas de réponse au pH dans le génome) |
| rusticité | −15 °C (trois flocons) ; zones USDA 4b à 6 selon les sources, RHS H6 ; jeunes pousses et fleurs sensibles aux gelées tardives | Larousse p. 8, Oregon State, Trees and Shrubs Online, Perennia, Society of Ontario Nut Growers (endurcissement hivernal non modélisé ; gel des jeunes feuilles et des fleurs −2 °C, noyer commun) |
| bois | densité à l'air sec 0,53 ; pores diffus presque semi-poreux ; module d'élasticité 9,3 GPa et flexion 78 MPa (bois sec) ; durabilité faible | Hokkaido (densité estimée 530 kg/m³ ; module mesuré ; bois vert estimé) |
| écorce | gris-blanc et assez lisse jeune ; brun sombre, taché de blanc, profondément fendue en long sur les gros arbres | Hokkaido, Trees and Shrubs Online (à l'œil) |
| taille | saigne beaucoup aux plaies, sans grand dommage ; tailler en fin d'hiver | Perennia (mesuré, qualitatif : `sap_bleeding` 0,9) |

## Particularités
- **Feuille composée** : comme le noyer commun, la feuille de 11-17 folioles est dessinée comme une seule lame longue (60 cm), la plus grande du jeu.
- **Var. *cordiformis*** : même arbre ; seule la noix (en cœur, à coque mince) change, et le moteur dessine toutes les noix comme des fruits ronds.
- **Fleurs sans gel à Rennes** : la Society of Ontario Nut Growers signale des fleurs gelées certaines années en Ontario ; sous le climat de Rennes, plus doux au printemps, l'arbre simulé ne perd ses fleurs aucune année.
- Juglone (pas de végétation sous la couronne), arbres protandres ou protogynes qui demandent un partenaire, dispersion des noix par les mulots et les écureuils : non simulés.

## Non trouvé
Dates de débourrement et de chute des feuilles ; seuils de gel des jeunes pousses et des fleurs en °C ; profondeur d'enracinement ; longévité sérieuse (seule valeur : 30 ans dans FAO Ecocrop, sans source) ; masse de la noix ; densité basale et bois vert ; courbe hauteur-âge d'un arbre isolé ; photo libre du port en hiver. Sources non lues : fiche OMAFRA (erreur 502), POWO (403), *Flora of Japan* (Iwatsuki 1993).
