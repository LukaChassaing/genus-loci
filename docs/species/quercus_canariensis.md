# Quercus canariensis (chêne zéen) — fiche de traits

Jeu de référence : `data/validation/quercus_canariensis.ron` (123 entrées). Génome : `data/species/quercus_canariensis.ron` (parti de `quercus_robur.ron`, même genre, déjà calé ; bloc de fruits d'après `quercus_petraea.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/quercus_canariensis.md`.

Chêne du sud de la péninsule Ibérique et des montagnes du Maghreb (Maroc, Algérie, Tunisie), planté dans les parcs britanniques depuis le XIXe siècle. Ni l'atlas européen des essences forestières ni EUFORGEN n'ont de fiche : la hauteur et le diamètre par âge viennent des arbres plantés et datés de Trees and Shrubs Online (d'après Bean) et de l'International Oak Society ; l'écologie, des sources espagnoles (MITECO, Marañón et al. 2004, Pérez-Ramos et al. 2014) et tunisiennes (Mhamdi et al. 2017).

## Port et architecture
- Arbre étroit qui s'élargit avec l'âge (Larousse) ; couronne largement étalée, large et dense (Oaks of the World, Wikipédia en).
- Le moteur garde la tige dominante du chêne pédonculé jusqu'à 15 ans (dominance apicale 0,75), puis la laisse se diviser en charpentières (0,42 adulte) : largeur / hauteur 0,5 à 20 ans, 0,75 à 60 ans, 1,04 à 100 ans.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 20-30 m ; couramment 30 m ; plus de 36 m en Algérie ; jusqu'à 36,6 m ; 18,3-27,4 m en Grande-Bretagne ; plus de 15 m (classe « grande taille ») | Oaks of the World, Wikipédia en (*Flora Europaea*), International Oak Society, Trees and Shrubs Online, Larousse (calibré : 29,3 m à 180 ans, 33 m au plus) |
| arbres plantés datés | 14,9 m et 44 cm à 43 ans ; 20,1 m et 61 cm à 70 ans ; 18,3-27,4 m et 68-109 cm à 99-109 ans (5 arbres) ; 29,5 m et 114 cm à 138 ans | Trees and Shrubs Online, International Oak Society (diamètres tirés des circonférences) (calibré : 17,1 m et 39 cm ; 19,7 m et 64 cm ; 23,1 m et 93 cm à 105 ans ; 26,7 m et 113 cm) |
| records | 30,5 m (Melbury Park, 1980) ; champion de Nouvelle-Zélande 27,2 m et 209 cm ; champion britannique greffé, tronc large de 1,88 m | Trees and Shrubs Online, International Oak Society (simulé : 33 m et 216 cm au plus sur 400 ans) |
| diamètre | jusqu'à 1 m ; jusqu'à 1,5 m ; plus de 90 cm pour la moitié des arbres britanniques | Oaks of the World, Wikipédia en, International Oak Society (simulé : 132 cm à 180 ans) |
| vieil arbre isolé | Chirivel (Almería) : 14 m, 127 cm, couronne de 26,8 m, environ 800 ans | Junta de Andalucía (indicatif : âge hors de la durée simulée) |
| longévité | plus de 300 ans ; un arbre estimé à 800 ans | Oaks of the World, Junta de Andalucía (calibré : aucune mort avant 400 ans sur 5 graines) |
| feuille | 6-18 × 4-9 cm ; 10-15 × 6-8 cm ; 6-14 paires de lobes peu profonds et dentés ; pétiole 1,3-2,5 cm | Oaks of the World, International Oak Society, Wikipédia en, Trees and Shrubs Online (mesuré : 12 × 7 cm, 14 lobes dessinés, pétiole 0,17 du limbe) |
| feuilles en hiver | gardées jusqu'à Noël environ, parfois un ou deux mois de plus ; tard dans l'hiver ; semi-persistant ; arbres de forêt de Tunisie : 80 % tombées au début de l'hiver | Trees and Shrubs Online, RHS, Larousse, Oaks of the World, Mhamdi et al. 2017 (calibré : chute finie vers le jour 349, feuilles mortes gardées l'hiver toute la vie) |
| couleur d'automne | brun jaunâtre | Larousse (à l'œil) |
| floraison | avril-mai ; chatons mâles de 4-8 cm | Oaks of the World, International Oak Society, Pérez-Ramos et al. 2014 (proxy chêne pédonculé : pleine floraison au jour 117) |
| glands | 2,5-3,5 cm par 2-3, cupule sur un tiers ; mûrs la première année ; développés de juin à septembre, tombés d'octobre à février ; les plus légers de quatre chênes | Oaks of the World, International Oak Society, Trees and Shrubs Online, Pérez-Ramos et al. 2014, Marañón et al. 2004 (calibré : mûrs au jour 284 ; carte de 3,5 cm) |
| glandée | coefficient de variation interannuel 1,4 ; synchronie 0,57 ; plus forte et plus irrégulière sur sol humide | Pérez-Ramos et al. 2014 (estimé : `crop_interval_years` 3) |
| station | ravins, versants à l'ombre et bords de cours d'eau ; 600 à plus de 1000 mm/an ; sol frais bien drainé, pH 4,5-7,5 ; grès acides et schistes en Espagne, sols calcaires selon Oaks of the World | MITECO, International Oak Society, RHS, Larousse, Oaks of the World (estimé : sécheresse 0,5, engorgement 0,35) |
| lumière | plein soleil ou mi-ombre ; soleil | RHS, Larousse (estimé : ombre 0,35) |
| rusticité | −15 °C (trois flocons) ; RHS H5 (−15 à −10 °C) ; entièrement rustique | Larousse p. 8, RHS, Trees and Shrubs Online (endurcissement hivernal non modélisé) |
| bois | 1015 kg/m³, rupture en flexion 195 MPa, module 12,1 GPa, humidité non précisée (4 arbres d'Algérie) | Derbal et al. 2013 (non comparables : pas du bois vert ; génome : chêne pédonculé) |
| écorce | noirâtre, épaisse, fissurée et rugueuse ; jeunes rameaux gris-vert puis bruns | Oaks of the World, Trees and Shrubs Online (à l'œil) |

## Particularités
- Feuilles semi-persistantes : le moteur n'a que des feuilles vivantes qui tombent en automne et des feuilles mortes gardées l'hiver (marcescence). Le génome retarde la chute vers la fin décembre et garde ensuite les feuilles mortes jusqu'au printemps, sur l'arbre adulte comme sur le jeune.
- Le chêne zéen s'hybride facilement avec le chêne pédonculé en culture (Trees and Shrubs Online) et avec le chêne-liège dans son aire (*Q. afares*) : non modélisé.
- Les glands sont dessinés comme des fruits ronds et ne sont pas affichés, comme chez les autres chênes du jeu.

## Non trouvé
Dates de débourrement et de chute des feuilles en jour de l'année ; âge de la première floraison ; masse du gland en grammes ; densité basale et valeurs de bois vert ; profondeur d'enracinement ; tolérance mesurée à l'engorgement ; seuil de gel des jeunes feuilles ; longueur des pousses annuelles d'un adulte.
