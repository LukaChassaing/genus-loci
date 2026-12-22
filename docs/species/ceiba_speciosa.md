# Ceiba speciosa (faux kapokier) — fiche de traits

Jeu de référence : `data/validation/ceiba_speciosa.ron` (201 entrées, dont 9 entrées d'absence). Génome : `data/species/ceiba_speciosa.ron` (parti de `firmiana_simplex.ron`, le parasol chinois : seule autre Malvacée « sterculienne » du jeu, arbre à croissance rapide, rameaux et écorce verts, bois léger, débourrement tardif ; feuille dessinée comme celle du marronnier, `aesculus_hippocastanum.ron`, folioles en lobes ; changé : jeunesse monopodiale puis couronne étalée aussi large que haute, branches horizontales, chute des feuilles précoce avant la floraison, grandes fleurs roses, grosses capsules piriformes, bois de 250 kg/m³, racines de surface sur un pivot qui décline). Faits détaillés, sources et photos libres : `docs/species/candidats/ceiba_speciosa.md`.

Arbre caduc des forêts saisonnières sèches et humides d'Amérique du Sud (Brésil, nord de l'Argentine, Paraguay, Bolivie, Pérou), planté en arbre d'ornement en climat subtropical (Californie, Floride, Espagne, Afrique du Sud, Australie) ; en France, dehors seulement sur la Côte d'Azur et les côtes atlantiques les plus douces. *Chorisia speciosa* A.St.-Hil. dans le Larousse et beaucoup de livres ; nom accepté *Ceiba speciosa* (A.St.-Hil.) Ravenna (Ravenna 1998, Gibbs & Semir 2003). Famille des Malvacées (APG), des Bombacacées chez Cronquist (Carvalho 2003, UF/IFAS ST164). Nom français : « faux kapokier » (Promesse de fleurs ; jardin botanique de Menton, vu en extrait), aussi « arbre bouteille » (nom partagé avec les *Brachychiton*).

## Température minimale (plante non rustique)
- **Arbre adulte bien établi** : environ −5 °C pour une courte durée (−4 à −6 °C, Monaco Nature Encyclopedia ; « bas des 20 °F », −5 à −7 °C, Brigham 2004 ; −6 °C, Rayon de serre ; −5 °C si bien enraciné, Promesse de fleurs ; −2,8 °C pour les arbres établis selon le zoo de San Diego).
- **Jeunes plants** : environ −1 à −4 °C (feuillage atteint dès −1 °C, Promesse de fleurs ; dégâts à 27 °F, −2,8 °C, Brigham ; sous 25 °F, −3,9 °C, Arizona State University) ; souffre beaucoup des gelées les premières années (Carvalho 2003).
- **Zones** : USDA 10A-11 (ST162) ou 9B-11 (ST164) ; le Larousse demande un minimum de 15 °C.
- **Dans le jeu** : à cultiver dans la serre chauffée du mode libre (`dendro_core::Greenhouse`, consigne `heat_min_c` d'au moins 0 °C pour un jeune plant, d'environ −4 °C au plus bas pour un adulte). En plein air à Rennes, les rameaux gèlent l'hiver sous la rusticité retenue (`tolerances.cold_min_c` −5 °C, celle de l'adulte, `crate::hardiness`) ; le moteur ne simule pas l'endurcissement ni la plus grande fragilité des jeunes plants : écart noté dans `docs/sources.md`.

## Port et architecture
- Jeune colonnaire ou dressé, puis la flèche faiblit à l'âge moyen et les branches latérales forment une couronne étalée, aussi large que haute ou plus ; un seul tronc en général ; branches surtout horizontales (UF/IFAS, Wikipédia). Croissance monopodiale à branches en pseudo-verticilles, aucun élagage naturel (Carvalho 2003). Tronc renflé en bouteille dans son tiers inférieur, plus ou moins selon les individus (Gibbs & Semir 2003), hérissé d'aiguillons coniques de 8-15 mm.
- Le moteur garde une jeunesse à tige dominante (0,74, piège de la fourche sous 1,3 m) puis une couronne décurrente (0,46), des charpentières presque horizontales (consignes 85° et 55°), un élagage faible ; largeur / hauteur 0,43 à 20 ans, 0,69 à 60 ans, 0,73 à 100 ans. Les branches ne sont pas posées en vrais verticilles (`whorled` non essayé : pseudo-verticilles d'un feuillu).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 10-15 m, jusqu'à 30 m ; 10-30 m ; 10-20 m ; 25 m ; 10,7-15,2 m ; 18,3 m ; 12,2-18,3 m ; 9,1-18,3 m ; jusqu'à 25 m ; plus de 15 m | Carvalho 2003, IPÊ, Gibbs & Semir, Ravenna (cité), UF/IFAS, San Diego Zoo, Brigham, ASU, ICRAF, Larousse (calibré : 12,3 m à 20 ans, 14,8 m à 60 ans, âge adulte du banc, 17,0 m au plus en 150 ans) |
| arbre daté | hôtel Bel-Air (Los Angeles) : plus de 27,4 m et 396 cm de tour vers 90 ans (2004) | Brigham 2004 (non atteint : 17,0 m et 73,5 cm au plus) |
| diamètre | DAP 30-60 cm, jusqu'à 120 cm et plus ; 30-120 cm ; partie renflée de 1-2 m | Carvalho 2003, IPÊ, Monaco, Promesse de fleurs (calibré : 39,6 cm à 60 ans, 73,5 cm au plus) |
| houppier | 12,2-16,8 m ; 9 m ; 8-20 m | UF/IFAS, San Diego Zoo, IPÊ (calibré : 11,6 m à 60 ans) |
| croissance | jusqu'à 1 m par an chez le jeune ; 9 m en quelques années depuis le semis, puis ralentissement | San Diego Zoo, Brigham, UF/IFAS (simulé : 92 cm par an au plus) |
| longévité | « arbre peu longévif » ; arbre de Bel-Air vivant vers 90 ans | Carvalho 2003, Brigham (calibré : morts du tronc à 115, 152, 161, 195 et 265 ans, médiane 161, exemple `ageing`) |
| débourrement | non trouvé | (estimé : valeur du *Firmiana*, jour 123,6 à Rennes) |
| chute des feuilles | juste avant la floraison de septembre-octobre ; presque nu en octobre ; semi-persistant en hiver doux | Brigham, San Diego Zoo, UF/IFAS, Promesse de fleurs (calibré : début de chute au jour 271, nu aux jours 283-285 à Rennes) |
| floraison | septembre (San Diego, Stanford) ; octobre, en automne et en hiver (Floride) ; fin d'été et automne (Phoenix) ; à la chute des feuilles ; janvier-mai dans l'hémisphère sud | San Diego Zoo, Stanford, UF/IFAS, ASU, Promesse de fleurs, Larousse, Gibbs & Semir, Carvalho (fenêtre des arbres : début forcé au jour 170, pleine floraison au jour 178 ; écart) |
| premières fleurs | 5-8 ans en plantation ; 8-10 ans ; 7-10 ans | Carvalho 2003, San Diego Zoo, Brigham (mesuré : 7 ± 1 ans, première floraison simulée à 8 ans) |
| fleurs | cinq pétales de 70-105 mm, rose-magenta au bout, base blanche à jaune ; 10-15 cm de diamètre ; en petits bouquets | Gibbs & Semir, Wikipédia, Promesse de fleurs, Monaco, UF/IFAS (mesuré : carte de 18 cm, rose à l'œil) |
| fruits | capsule ligneuse piriforme de 12-18 × 9-12 cm ; 12-22 cm ; 20 cm ; verte puis brune, pendante l'hiver, s'ouvre au printemps ; 300-700 par arbre, 120 graines chacune | Gibbs & Semir, Carvalho, UF/IFAS, San Diego Zoo (dessinée comme un gros fruit charnu ; effacée le 31 décembre) |
| feuille | composée palmée, 5-7 folioles lancéolées dentées de 10-15 × 4-5 cm ; 7,6-12,7 cm ; pétiole 5-17 cm ; pas de couleur d'automne | Carvalho, UF/IFAS, Monaco, ICRAF, Stanford (mesuré : un limbe de 12,5 cm à 7 lobes dentés) |
| écorce | verte chez le jeune, gris clair à stries vertes chez l'adulte, lisse ; photosynthèse de l'écorce verte ; aiguillons coniques, souvent perdus avec l'âge | Carvalho, UF/IFAS, San Diego Zoo, Stanford, ICRAF (à l'œil ; aiguillons non dessinés) |
| bois | léger, 0,22-0,34 g/cm³ à 15 % d'humidité ; semblable au balsa ; pourrit vite | Carvalho 2003 (proxy : 250 kg/m³ de densité basale ; résistances estimées) |
| racines | fort pivot chez le semis ; grosses racines de surface, agressives et superficielles | Carvalho, IPÊ, UF/IFAS, Monaco (estimé : pivot 0,45 qui décline en 10 ans, 1,8 m au plus) |
| mycorhize | arbusculaire, incidence faible | IPÊ, d'après Carneiro et al. 1998 et Zangaro et al. 2002 (mesuré) |
| rejets | rejette de la souche | Carvalho 2003 (mesuré : 0,6) |
| tolérances | plein soleil, jeune tolérant à l'ombre ; forte tolérance à la sécheresse ; ne supporte ni nappe superficielle ni inondation | Carvalho, IPÊ, UF/IFAS, ASU (estimé : ombre 0,2, jeune 0,45, sécheresse 0,75 ; engorgement 0,1, calibré sur la règle du sol à gley) |

## Particularités
- **Non rustique** : voir la température minimale plus haut ; à cultiver sous serre chauffée.
- **Floraison d'automne sur bois nu** : la fenêtre de floraison des arbres (`bloom_window_doy` par défaut, gardée pour tous les arbres, test `flora::f1`) force le début au jour 170 (0-based) au plus tard ; le faux kapokier fleurit dans le jeu fin juin, au milieu des feuilles, deux à quatre mois trop tôt.
- **Capsules d'hiver** : elles pendent l'hiver et s'ouvrent au printemps ; le cycle du moteur les efface le 31 décembre, et la capsule est dessinée comme un gros fruit charnu.
- **Tronc en bouteille et aiguillons** : seul l'évasement du collet (`root_flare` 0,7 sur 4 rayons) renfle la base ; les aiguillons coniques ne sont pas dessinés.
- **Feuille composée** : dessinée comme un seul limbe lobé.
- **Longévité** : réponse très raide et bimodale au coût d'entretien (morts vers 30-60 ans ou au-delà de 130 ans selon la graine).
- Aucune capture Godot faite pour cette espèce.

## Non trouvé
Dates de débourrement et de chute en Europe ; courbe hauteur-âge et DBH-âge d'arbres isolés datés (tableau 69 de Carvalho absent du PDF lu) ; densité basale, porosité et résistances du bois (pas de fiche dans la Wood Database) ; profondeur racinaire ; seuil de gel des fleurs ; masse surfacique foliaire ; masse des capsules ; longévité chiffrée ; Trees and Shrubs Online (pas de fiche), Missouri Botanical Garden et POWO (non lisibles).
