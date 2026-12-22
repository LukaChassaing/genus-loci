# Juglans nigra (noyer noir) — fiche de traits

Jeu de référence : `data/validation/juglans_nigra.ron` (128 entrées, dont 5 entrées d'absence). Génome : `data/species/juglans_nigra.ron` (parti de `juglans_ailantifolia.ron`, même genre : feuille composée dessinée comme une seule lame, noix, juglone, mycorhize arbusculaire). Faits détaillés, sources et photos libres : `docs/species/candidats/juglans_nigra.md`.

Noyer de l'est de l'Amérique du Nord, arbre des sols profonds, frais et fertiles des fonds de vallée, introduit en Europe au XVIIe siècle et planté pour son bois (moins de 1 000 ha en France). Grand arbre à croissance rapide, au fût droit en forêt et à couronne étalée en pleine lumière, grandes feuilles aromatiques à nombreuses folioles, noix comestibles à brou vert. La biologie vient du *Silvics of North America* (Williams 1990 : forêt, plantations, racines, fleurs, fruits), du *Woody Plant Seed Manual* (noix, récoltes), de la fiche forestière du CNPF et du fichier écologique wallon (comportement en Europe), de Trees and Shrubs Online (description, arbres plantés), des notes de Niinemets & Valladares (tolérances) et du Larousse (p. 62-63).

## Port et architecture
- Fût droit d'arbre de placage en forêt (Silvics), essence plus forestière que le noyer commun (fichier wallon) ; en pleine lumière les branches basses persistent (Silvics) et la couronne s'étale (Larousse) : l'arbre champion de Kalamazoo, isolé, a une couronne de 38 m pour 31,2 m de haut.
- Le moteur garde une tige dominante plus longtemps que chez les autres noyers (dominance apicale 0,72 jusqu'à 12 ans), puis la laisse se diviser (0,44 à 40 ans) ; charpentières basses à 72°, hautes à 50° ; perte du bourgeon terminal 8 % par an (fourches après les gelées tardives). Largeur / hauteur 0,31 à 20 ans, 0,61 à 60 ans, 0,98 à 140 ans (graine 1, `species_probe`).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 30-37 m en forêt sur bonne station ; 46 m (Indiana) ; plus de 40 m (Wisconsin) ; 35-40 m en Europe, 45-50 m dans l'aire d'origine ; jusqu'à 40 (50) m ; plus de 15 m (classe « grande taille ») | Silvics, *Woody Plant Seed Manual*, fichier wallon, Trees and Shrubs Online, Larousse (calibré : 31,1 m à 140 ans, âge adulte du banc ; 34,2 m au plus) |
| arbre isolé champion | Kalamazoo (Michigan), 2020 : 31,2 m, DBH ~196 cm, couronne ~38 m (conversions par nous) | National Champion Tree Program (calibré : hauteur maximale tenue près de ce record) |
| arbres plantés en Europe | Much Hadham (planté en 1820) 25 m et 221 cm ; Battersea Park 32 m et 120 cm ; Albury House 20 m et 130 cm ; Soragna (Italie) 40,5 m | Trees and Shrubs Online, d'après The Tree Register (indicatif : 31,1 m et 123 cm à 140 ans) |
| diamètre | 76-102 cm en forêt sur bonne station ; 183 cm (Indiana) ; plus de 244 cm (Wisconsin) | Silvics (calibré : 116 cm à 140 ans, 170 cm au plus) |
| croissance | rapide ; semis jusqu'à 91 cm la première année ; pousses de 91-122 cm par an sur les meilleures stations ; croissance « précoce, rapide et non soutenue » | Larousse, Silvics, fichier wallon (mesuré : pousse maximale 1,1 m) |
| plantations | meilleur arbre 7,6 m et 11,9 cm à 7 ans, 12 m et 21 cm à 14 ans ; 12-15 m et 15-25 cm à 20 ans sur station moyenne | Silvics (peuplement : 17,6 m et 20 cm à 20 ans pour l'arbre isolé simulé) |
| longévité | 200-300 ans ; graines jusqu'à ~130 ans | fichier wallon, Silvics (calibré : médiane 228 ans, deux graines vivantes à 300 ans) |
| feuille | composée, 20-60 cm, 15-19 folioles de 6-15 cm, terminale petite ou absente ; aromatique, luisante, vert sombre | Trees and Shrubs Online, Larousse (mesuré : une seule lame de 40 × 18 cm, feuille composée non dessinée) |
| débourrement | très précoce, plus que le noyer commun ; feuillé de mi-avril à fin octobre en Wallonie | CNPF, fichier wallon (calibré : débourrement au jour 109, arbre nu au jour 310) |
| floraison | avec les feuilles, avril-juin ; chatons de 5-10 cm ; protogyne le plus souvent, autofertile isolé | Silvics, *Woody Plant Seed Manual*, Trees and Shrubs Online (calibré : pleine floraison au jour 125) |
| noix | fruit de 3,5-8 cm, 1-2 par grappe ; noix de 3-4 cm, ~11 g en moyenne ; brou vert clair puis vert jaunâtre ; mûre en septembre-octobre | Trees and Shrubs Online, *Woody Plant Seed Manual*, Silvics (calibré : mûre au jour 274) |
| première fructification | 4-6 ans en pleine lumière ; 12 ans au minimum ; 15-20 ans | Silvics, *Woody Plant Seed Manual*, fichier wallon (mesuré : 12 ans ± 1) |
| récoltes | bonnes récoltes deux fois en cinq ans ; 2-3 ans entre grosses récoltes | Silvics, *Woody Plant Seed Manual*, fichier wallon (mesuré : intervalle 2,5 ans) |
| lumière | intolérant, doit rester dominant ; note 1,93 sur 5 (noyer commun 2,27) ; « moins exigeant que le noyer commun » | Silvics, Niinemets & Valladares, CNPF (mesuré : 0,39 ; contradiction gardée) |
| sécheresse | supporte mal les sécheresses estivales, au moins 850-900 mm ; note 2,38 sur 5 | CNPF, fichier wallon, Niinemets & Valladares (mesuré : 0,48) |
| engorgement | adultes tués après ~90 jours d'inondation ; 10-15 jours au plus ; note 1,83 sur 5 | Silvics, fichier wallon, Niinemets & Valladares (mesuré : 0,37) |
| racines | pivot vrai dans la jeunesse ; 2,3 m à 9 ans ; plus de 1,2 m la première année | Silvics, fichier wallon (estimé : 3,5 m chez l'adulte) |
| sol | profond, bien drainé, frais, fertile, presque neutre ; pH 5-7,5, chlorose sur calcaire actif | Silvics, CNPF, fichier wallon (pas de réponse au pH dans le génome) |
| rusticité | −15 °C (trois flocons) ; −35 °C (minimum de l'aire) ; −43 °C pour peu de provenances ; zones USDA 4-9 ; très sensible aux gelées tardives | Larousse p. 8, fichier wallon, Silvics, Trees and Shrubs Online, CNPF (endurcissement hivernal non modélisé ; gel des jeunes feuilles et des fleurs −2 °C, noyer commun) |
| bois | densité basale 0,51 ; MOE 11,59 GPa et MOR 100,7 MPa (bois sec) ; durabilité classe 3 | The Wood Database, fichier wallon (mesuré ; bois vert estimé) |
| écorce | gris moyen à foncé ou brunâtre, côtes profondes et étroites | Trees and Shrubs Online (à l'œil) |
| mycorhize | endomycorhizes à arbuscules (*Glomus*) | Silvics (mesuré) |

## Particularités
- **Débourrement précoce** : l'arbre débourre vers le 19 avril sous le climat de Rennes, bien avant le noyer commun (250 °C·j de chaleur au lieu de 430) . Pourtant aucune perte de feuillage par le gel n'apparaît en 40 ans simulés (graine 42), alors que la fiche du CNPF et le fichier wallon le disent très sensible aux gelées tardives : le seuil de −2 °C du noyer commun est gardé faute de valeur publiée.
- **Feuille composée** : comme les autres noyers, la feuille de 15-19 folioles est dessinée comme une seule lame (40 cm).
- **Juglone** : les feuilles, l'écorce, le brou et les racines nuisent aux plantes voisines (Silvics) ; le moteur ne simule pas l'allélopathie.
- Sensibilité au vent en saison, levée de dormance par les redoux de fin d'hiver, maladie des mille chancres : non simulées.

## Non trouvé
Date de débourrement observée en Europe ; seuils de gel des jeunes feuilles et des fleurs en °C ; profondeur d'enracinement de l'arbre adulte ; courbe hauteur-âge d'un arbre isolé en Europe ; propriétés du bois vert. Sources non lues : FEIS (Coladonato 1991), Climate Change Tree Atlas, Arbres du Canada (403/503) ; IDF 1997 et Gonin et al. 2013 non cherchés.
