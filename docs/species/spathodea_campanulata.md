# Spathodea campanulata (tulipier du Gabon) — fiche de traits

Jeu de référence : `data/validation/spathodea_campanulata.ron` (204 entrées, dont 11 entrées d'absence). Génome : `data/species/spathodea_campanulata.ron` (parti de `ceiba_speciosa.ron`, le faux kapokier : l'autre arbre à fleurs tropical non rustique du jeu, croissance rapide, héliophile, bois léger qui pourrit vite, vie courte ; feuille et ramification du frêne, `fraxinus_excelsior.ron` : feuille opposée imparipennée en un seul limbe long, phyllotaxie décussée ; changé : feuillage persistant, tronc à contreforts, longue floraison de fin d'hiver et de printemps de grandes fleurs écarlates, gousses dressées, drageons abondants). Faits détaillés, sources et photos libres : `docs/species/candidats/spathodea_campanulata.md`.

Arbre des forêts secondaires et des savanes de l'Afrique tropicale (du Ghana à l'Angola, jusqu'au sud du Soudan et à l'Ouganda, de 12° N à 12° S), planté dans toute la zone tropicale humide pour ses fleurs ; envahissant dans le Pacifique (Hawaï, Fidji, Samoa, Tahiti), aux Caraïbes et dans le Queensland, parmi les 100 espèces exotiques envahissantes les plus néfastes du monde (GISD). Famille des Bignoniacées, dans l'APG (ordre des Lamiales) comme chez Cronquist (Scrophulariales) ; genre à une seule espèce. Nom français : « tulipier du Gabon » (EPPO, GISD, PIER, Monaco, Wikipédia), aussi « tulipier d'Afrique », « bâton du sorcier », « pisse-pisse ».

## Température minimale (plante non rustique)
- **Plante** : ne supporte pas les températures autour de 0 °C ; parties aériennes tuées vers −1/−2 °C, repousse souvent de la base (Monaco Nature Encyclopedia).
- **Zones** : USDA 10B-11 (minimum moyen de 1,7 à 4,4 °C), à planter seulement en zone sans gel (UF/IFAS ENH-758) ; sensible au gel, aire d'origine à environ 27 °C de moyenne au mois le plus froid (Connor & Francis 2002) ; à Tahiti, jusqu'à 1 240 m, où les minimums de saison fraîche descendaient à 9,2 °C (Larrue et al. 2016).
- **Livre** : minimum de 16 à 18 °C, aucun flocon (Larousse).
- **Retenue** : environ 0 °C, jamais de gel.
- **Dans le jeu** : à cultiver dans la serre chauffée du mode libre (`dendro_core::Greenhouse`, consigne `heat_min_c` d'au moins 1-2 °C, plus pour le confort du Larousse). En plein air à Rennes, les rameaux gèlent sous la rusticité retenue (`tolerances.cold_min_c` 0 °C, `crate::hardiness`) et l'arbre repart de la base ; le moteur ne simule pas l'endurcissement, et la courbe de dégâts est une règle de jeu : écart noté dans `docs/sources.md`.

## Port et architecture
- Grand arbre dressé à couronne dense, ronde et étalée, irrégulière, branches retombantes, un seul tronc (UF/IFAS) ; couronne ronde et lourde, parfois aplatie (Agroforestree) ; tronc trapu, effilé, souvent un peu à contreforts (Fosberg et al. 1993) ; contreforts et bas du tronc cannelé des vieux arbres, tiges souvent courbées ou tordues en peuplement (Francis). Feuilles opposées.
- Le moteur garde une jeunesse à tige dominante (0,74, piège de la fourche sous 1,3 m) puis une couronne plus étalée (0,50), une phyllotaxie décussée (90°), des rameaux retombants (consigne 85°), quatre lobes de contreforts au pied ; largeur / hauteur 0,52 à 20 ans, 0,69 à 40 ans.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 15,2-18,3 m ; 21 m en général, 30 m en Afrique de l'Ouest ; 15-24 m (Hawaï) ; 10-35 m ; 10-15 m (Kenya) ; jusqu'à 22,9 m ; 25 m ; 7-25 m ; environ 35 m ; plus de 30 m ; environ 20 m ; 15-25 m ; plus de 15 m | UF/IFAS, Francis, Connor & Francis, Agroforestree, ICRAF Kenya, Motooka et al., GISD, PIER (Weber), Pacific Pests, Larrue et al., Monaco, NParks, Larousse (calibré : 13,3 m à 20 ans, 17,4 m à 40 ans, âge adulte du banc, 21,0 m au plus en 100 ans) |
| arbre record | 35 m et 1,75 m de d.a.p., environ 35 ans (Porto Rico) | Francis (non atteint) |
| peuplements datés | 20-25 ans : 18,1-26,5 m, 33,7-45,8 cm (Porto Rico, recrû naturel) | Francis (14,3 m et 28,6 cm à 23 ans : climat tropical, peuplement) |
| croissance juvénile | 8 m à 3 ans, 12 m à 5 ans (un arbre de Porto Rico) ; 1 m en 6 mois ; diamètre jusqu'à 5 cm par an | Francis, Connor & Francis (Rennes : 2,4 m à 3 ans, 4,1 m à 5 ans ; 20 mm de DBH par an au plus) |
| diamètre | 30-50 cm (Hawaï) ; troncs de 0,50-1,75 m ; jusqu'à 60 cm | Connor & Francis, Larrue et al., Wikipédia (calibré : 49,1 cm à 40 ans, 84,8 cm au plus) |
| houppier | 10,7-15,2 m ; 10-15 m | UF/IFAS, NParks (calibré : 12,4 m à 40 ans) |
| longévité | « vie plus courte » que d'autres arbres d'ornement ; pourriture des arbres blessés après 20-25 ans | Francis, Connor & Francis (calibré : morts du tronc à 49, 94, 96, 124 et 261 ans, médiane 96, exemple `ageing`) |
| feuillage | persistant (Floride, Singapour, Tahiti, Larousse) ; caduc, nu plusieurs mois en saison sèche (Kenya, Zambie) ; chute bimodale à Porto Rico | UF/IFAS, NParks, GISD, Larrue et al., Monaco, Larousse ; ICRAF, Agroforestree, Abelleira (persistant, cohortes de 1,5 an estimées) |
| feuille | opposée, imparipennée, 31-61 cm ; 45,7 cm ; 9-19 folioles (3-19 selon les sources) entières de 7,5-15 cm ; vert foncé luisant | Connor & Francis, UF/IFAS, PIER, Larousse (mesuré : un limbe de 32 cm, entier) |
| débourrement, chute | non trouvés hors des tropiques | (estimé : nouvelles feuilles au jour 123 à Rennes, plus vieille cohorte tombée vers le jour 330) |
| floraison | fin d'hiver au printemps, aussi toute l'année (Floride) ; fin d'hiver au début de l'été (Caraïbes) ; janvier-mars (Inde) ; étalée sur 5-6 mois ; par vagues | UF/IFAS, Francis, Connor & Francis, Agroforestree, Larousse (calibré : ouverture au jour 86, pleine floraison au jour 156, 162 jours) |
| premières fleurs | 3-4 ans ; vers 5 m de haut | Francis, Connor & Francis (mesuré : 3 ± 1 ans, première floraison simulée à 4 ans) |
| fleurs | corolle en tulipe de 10-12 cm, écarlate ou rouge orangé à bord jaune ; grappes terminales ; une fleur dure 3 jours | PIER (Fosberg), UF/IFAS, Monaco, NParks (mesuré : carte de 22 cm, écarlate à l'œil) |
| fruits | gousses ligneuses dressées de 15-25 cm, vertes puis brunes ; mûres 5 mois après la floraison ; environ 500 graines | Francis, Connor & Francis, PIER, Agroforestree, GISD (cônes dressés de 20 cm ; effacés le 31 décembre avant maturité) |
| graines | 125 000-290 000 par kg, ailées, dispersées par le vent | Connor & Francis, Agroforestree, ICRAF |
| écorce | fauve et lisse, puis grise, écailleuse, peu sillonnée ; lenticelles blanches | UF/IFAS, Agroforestree, PIER (à l'œil) |
| bois | anhydre 0,24-0,45 g/cm³ ; tendre, léger, cassant, pourrit vite | Francis, UF/IFAS (proxy : 280 kg/m³ de densité basale ; résistances estimées) |
| racines | pivot charnu du jeune, latérales massives des vieux arbres ; systèmes superficiels ; grosses racines de surface | Francis, Connor & Francis, UF/IFAS (estimé : pivot 0,45 qui décline en 10 ans, 1,6 m au plus) |
| mycorhize | non trouvée | (estimé : arbusculaire) |
| rejets, drageons | rejette de souche jusqu'au stade de la perche ; drageonne abondamment | Francis, Agroforestree, Connor & Francis, Pacific Pests (mesuré : 0,6 et 0,6) |
| tolérances | plein soleil, jeune survit quelques années à l'ombre ; sécheresse moyenne, saison sèche de 1-6 mois ; drainage d'un peu médiocre à excessif, pH 4,5-8 | UF/IFAS, Francis, Larrue et al., Pacific Pests (estimé : ombre 0,15, jeune 0,35, sécheresse 0,5, engorgement 0,5) |

## Particularités
- **Premier feuillu persistant arborescent du jeu** : `deciduous: false` avec des cohortes de feuilles de 1,5 an (estimé, aucune durée de vie de feuille publiée) ; la moitié du feuillage est encore là en janvier (0,50, `examples/species_probe`). Les sources divergent : persistant là où il pleut toute l'année, caduc en saison sèche ; la chute de sécheresse n'est pas modélisée.
- **Non rustique** : voir la température minimale plus haut ; à cultiver sous serre chauffée.
- **Floraison longue** : 5-6 mois par vagues dans les tropiques ; une seule floraison par an dans le moteur, de fin mars à début septembre à Rennes. Les gousses nouées en fin de floraison ne mûrissent pas avant le 31 décembre (5 mois de maturation), date où le cycle annuel les efface.
- **Feuille composée** : dessinée comme un seul limbe long, entier.
- **Gousses** : ligneuses, dressées, dessinées comme des cônes dressés (`ConeErect`).
- **Bois cassant** : la casse au vent est connue (UF/IFAS, GISD, Pacific Pests) ; avec le coefficient de croissance du faux kapokier, la première rafale critique en feuilles est de 17,6 m/s à 20 ans et 29,1 m/s à 40 ans (`examples/species_probe`).
- **Longévité** : réponse raide et non monotone au coût d'entretien (morts de 49 à 261 ans selon la graine).
- Aucune capture Godot faite pour cette espèce.

## Non trouvé
Durée de vie d'une feuille ; dates de débourrement et de chute hors des tropiques ; courbe hauteur-âge et DBH-âge d'arbres isolés datés (seul un arbre de Porto Rico à 3 et 5 ans) ; densité basale, porosité et résistances du bois (pas de fiche dans la Wood Database) ; profondeur racinaire ; seuil de gel des fleurs ; masse surfacique foliaire ; masse des gousses ; longévité chiffrée ; type de mycorhize ; CABI et PROTA4U (non lisibles).
