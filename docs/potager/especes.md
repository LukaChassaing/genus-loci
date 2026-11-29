# Fruits et légumes d'Europe : liste des espèces de l'arc « potager »

Date : 2026-11-29. Compagnon de `docs/potager/conception.md`. **34 espèces** cultivées couramment en France : 9 petits fruits, 7 légumes-fruits, 4 légumineuses, 6 racines et tubercules, 6 légumes-feuilles et bulbes, 2 aromatiques. **566 entrées** dans `data/validation/<espèce>.ron`.

Chaque nombre de ce document renvoie à une entrée de `data/validation/<espèce>.ron`, citée entre crochets par son identifiant. Aucune valeur n'est inventée. « Non trouvé » veut dire qu'aucune source lue ne donne la valeur. Les dates publiées en mois sont converties en jours de l'année (DOY, 1er janvier = 1, année non bissextile), comme dans l'arc fleurs.

## Sources et niveau de lecture

| Source | Ce qu'elle apporte | Lecture | `source_kind` |
|---|---|---|---|
| **FAO-56** : Allen, Pereira, Raes & Smith 1998, *Crop evapotranspiration*, FAO Irrigation and Drainage Paper 56, tables 11, 12 et 22 | coefficients culturaux Kc ini, mid et end ; hauteur maximale ; profondeur racinaire Zr ; fraction p ; durée des stades | tables lues en entier (pages HTML de la FAO) | `handbook` |
| **Harrington**, *Soil temperature conditions for vegetable seed germination* (UC Davis), reproduit par OSU Extension (2013, revu 2024) | températures minimale, optimale, maximale de germination ; jours jusqu'à la levée à 10 et 20 °C | table lue ; valeurs en °F converties par nous | `secondary` |
| **STICS v10**, fichiers de paramètres plante (distribution JavaSTICS reprise par le dépôt pySTICS, licence MIT) et le livre *STICS soil-crop model* (Beaudoin et al. 2023, Quae, accès libre) | seuils de développement, sommes de températures entre stades, photopériode, vernalisation, gel, indice de récolte, fixation de N2 | fichiers XML lus en entier ; chapitres 3, 4.4.4, 6.2 et 8 du livre lus | `secondary` (paramètres calés, jamais des mesures) |
| **BBCH**, Meier (éd.) 2001, 2e éd. | stades phénologiques de la pomme de terre, du fraisier, etc. | sections lues | `handbook` |
| **Agreste**, Draaf Bretagne, *Mémento 2024* (SAA 2023 provisoire) | surfaces et productions bretonnes (tomate, chou-fleur) | page lue | `primary` |
| **CIVAM / Draaf et ARS Auvergne-Rhône-Alpes**, *Calendrier des semis, plantations et récoltes* (2017) | mois de semis, de plantation et de récolte | barres lues sur l'image : ± un demi-mois | `secondary` |
| **Wikipédia** fr, en, de | biologie, cultures, rendements français 2017 (FranceAgriMer cité) | phrases lues dans le wikitexte d'une révision datée (`read: "snippet"`) | `wikipedia` |
| **GBIF** (backbone) et **WFO** (API GraphQL) | noms acceptés | réponses lues | (noms seulement) |

**Inaccessibles ou abandonnées.** FAOSTAT (API en erreur 521), l'Agreste national (pages des séries longues renvoyées en HTML), POWO (refus déjà constaté par l'arc fleurs). Le CTIFL et le GNIS (SEMAE) n'ont pas été essayés faute de temps : ce sont les prochaines sources à lire pour les rendements et les calendriers variétaux. La réédition 2018 du BBCH (JKI) a une couche de texte illisible : c'est l'édition 2001 qui est citée.

**Prudence.**
- Les valeurs FAO-56 valent pour une **culture irriguée et non stressée** sous climat subhumide ; les durées de cycle dépendent du lieu et de la date de semis indiqués dans chaque entrée (la plupart méditerranéens).
- La catégorie FAO « Berries (bushes) » est **générique** : elle sert pour le framboisier, la ronce, les trois *Ribes* et la myrtille arbustive, avec une note.
- Les paramètres STICS sont des **calibrations de modèle**, et ceux marqués « prototype » (tomate, laitue, pomme de terre, fraisier) ont, selon le livre STICS (§2.5.1), une performance incertaine. Les fichiers radis et sucrière décrivent un radis d'interculture et une betterave sucrière : seuls les seuils de la sucrière sont repris, avec une note.
- Les températures de Harrington sont des **températures du sol**. Le moteur n'a pas encore de température du sol (voir la conception).

## Décisions de nom (à trancher par le propriétaire)

`subject` deviendra l'identifiant du génome. J'ai suivi la règle de l'arc fleurs : le **nom accepté par WFO et GBIF** (comme `salvia_rosmarinus`).

| Fichier | Nom retenu | Ce que disent les sources lues | Alternative |
|---|---|---|---|
| `lathyrus_oleraceus` | *Lathyrus oleraceus* Lam. | WFO : *Pisum sativum* L. est un synonyme de *L. oleraceus* ; GBIF aussi | `pisum_sativum`, le nom d'usage partout (FAO, STICS, BBCH, Wikipédia) |
| `vicia_lens` | *Vicia lens* (L.) Coss. & Germ. | WFO et GBIF : *Lens culinaris* Medik. est un synonyme | `lens_culinaris` |
| `allium_ampeloprasum` | *Allium ampeloprasum* L. (groupe Porrum) | WFO : *A. porrum* L. est un synonyme ; GBIF ne connaît pas *A. porrum* | `allium_porrum` ; ou un identifiant de cultivar |
| `fragaria_ananassa` | *Fragaria × ananassa* (Weston) Rozier (GBIF) | WFO ne trouve pas le binôme hybride par son API | garder le signe × dans `species`, pas dans le nom de fichier |
| `rubus_fruticosus` | *Rubus fruticosus* L. (agrégat) | WFO accepte *R. fruticosus* L. ; c'est un agrégat de centaines de microespèces apomictiques | une microespèce (par exemple *R. ulmifolius* Schott, acceptée par WFO) |
| `daucus_carota` | *Daucus carota* L. | la carotte cultivée est la sous-espèce *sativus* | `daucus_carota_sativus` |
| `beta_vulgaris`, `brassica_oleracea` | espèce | un même binôme couvre betterave potagère, sucrière et blette ; chou cabus, chou-fleur, brocoli | un génome par **groupe de cultivars** (`brassica_oleracea_capitata`…) : à décider avant les génomes |
| `cucurbita_maxima` | *C. maxima* Duchesne | la ligne FAO « Pumpkin, Winter squash » couvre plusieurs *Cucurbita* | — |

## Les petits fruits

Formes de croissance : voir `conception.md` §2. Toutes ces espèces sont **pérennes** ; le moteur sait déjà faire pousser un ligneux, mais pas un genet à plusieurs tiges (forme A de l'arc fleurs).

### *Fragaria × ananassa* : fraisier cultivé (Rosaceae)
- **Origine** : Hybride né en Bretagne dans les années 1750 du croisement de F. virginiana (est de l'Amérique du Nord) et de F. chiloensis (rapportée du Chili par Frézier en 1714) [`enwiki_native_range`].
- **Forme** : rosette pérenne qui se multiplie par **stolons** ; le BBCH lui consacre un stade principal (stade 4, « Development of stolons and young plants ») [`bbch_stolons`]. Couvert de 0,2 m [`fao56_height`], 0,4 m dans STICS [`stics_hautmax`] ; racines de 0,2-0,3 m [`fao56_root_depth`], la plus faible réserve en eau du potager (p = 0,20 [`fao56_depletion_p`]).
- **Photopériode et chaleur** : les non-remontants sont des plantes de **jours courts** (induction sous 13 h de jour et à 15 °C au plus) [`frwiki_short_day_induction`] ; les remontants, de jours longs (16-17 h) [`frwiki_long_day_induction`] ; au-delà de 26-30 °C la floraison s'arrête [`frwiki_heat_inhibition`]. STICS le traite comme une plante photopériodique (8-13 h) [`stics_photoperiod`] qui demande **30 jours vernalisants** autour de 3 °C [`stics_jvc`, `stics_tfroid`].
- **Gel** : fleurs 10 % détruites à -2 °C, 90 % à -5 °C ; plante tuée à -15 °C (STICS, prototype) [`stics_tgelflo`, `stics_tletale`].
- **Culture en France** : plants frigo plantés en mai ou juin, récolte 7-8 semaines plus tard [`dewiki_planting_to_harvest`] ; sol pH 5,5-6,5 [`dewiki_soil_ph`]. Calendrier du CIVAM : non trouvé (le fraisier n'y figure pas).
- **Rendement** : plus de 30 t/ha pour 'Elsanta' [`dewiki_yield_elsanta`].
- **Pour le joueur** : les stolons sont des clones ; un fraisier remontant et un non-remontant ne réagissent pas à la même longueur de jour. Le fruit est un faux-fruit (réceptacle charnu, akènes en surface) : ce point de botanique n'a pas d'entrée chiffrée.

### *Rubus idaeus* : framboisier (Rosaceae)
- **Origine** : Europe et Asie tempérée et froide (de la Turquie à la Sibérie, à la Chine et au Japon) [`frwiki_native_range`].
- **Forme** : tiges **bisannuelles** : non remontants, fruits sur les tiges de 2e année (floricanes) ; remontants, fruits d'automne sur les tiges de l'année (primocanes) [`enwiki_fruiting_canes`]. Drageonnant (non chiffré).
- **Besoins** : sol pH 6-7 [`enwiki_soil_ph`] ; catégorie FAO « Berries (bushes) » : Kc 0,30 / 1,05 / 0,50, hauteur 1,5 m, racines 0,6-1,2 m [`fao56_*`].
- **Rendement** : 8,3 t/ha en Allemagne (2024, plein champ et abri) [`dewiki_yield_germany_2024`].
- **Dates en France** : non trouvé.
- **Pour le joueur** : la taille du framboisier est un test de compréhension : on coupe au ras les tiges qui ont fructifié, et c'est tout.

### *Rubus fruticosus* agg. : ronce commune, mûronce (Rosaceae)
- **Origine** : Eurasie [`frwiki_native_range`].
- **Forme** : tiges bisannuelles, plus rarement vivaces [`frwiki_cane_cycle`], de 3-4 m (jusqu'à 10 m), dressées puis arquées [`frwiki_cane_length`] ; drageons, environ 3 par m² [`frwiki_suckers`] ; marcottage des tiges arquées et stolons jusqu'à 6 m [`dewiki_clonal`].
- **Rendement** : environ 13,9 t/ha pour les mûres cultivées en Suisse (2020, calcul par nous) [`dewiki_yield_switzerland_2020`].
- **Pour le joueur** : c'est la plante qui gagne la friche ; la même forme que *Rosa arvensis* dans l'arc fleurs (sarmenteux marcottant, forme E).

### *Ribes rubrum* : groseillier rouge (Grossulariaceae)
- **Origine** : Europe occidentale ; cultivars à gros fruits obtenus en Belgique et dans le nord de la France au XVIIe siècle [`enwiki_native_range`].
- **Forme** : arbuste multicaule (catégorie FAO « Berries (bushes) » seule : Kc 0,30 / 1,05 / 0,50, 1,5 m, racines 0,6-1,2 m, p 0,50) [`fao56_*`].
- **Le reste** : non trouvé dans les sources lues (l'article français n'existe pas sous ce titre ; l'article allemand n'a pas de chiffre de culture repéré). **6 entrées seulement.**

### *Ribes nigrum* : cassissier (Grossulariaceae)
- **Origine** : Parties tempérées de l'Europe centrale et du Nord et de l'Asie du Nord, sols humides et fertiles [`enwiki_native_range`].
- **Forme** : arbuste multicaule (« Berries (bushes) ») [`fao56_*`].
- **Gel** : les fleurs, ouvertes ou en bouton, gèlent sous -1,9 °C [`enwiki_flower_frost`] (-2 °C pour l'article français [`frwiki_flower_frost`]).
- **Sol** : pH d'environ 6 [`enwiki_soil_ph`].

### *Ribes uva-crispa* : groseillier à maquereau (Grossulariaceae)
- **Origine** : non trouvé (l'article anglais dit seulement que la culture est si ancienne qu'on distingue mal les buissons sauvages des échappés de culture) [`absence_native_range`].
- **Forme** : arbuste multicaule épineux (« Berries (bushes) ») [`fao56_*`]. **6 entrées** : le reste n'a pas été trouvé.

### *Vitis vinifera* : vigne (Vitaceae)
- **Origine** : Proche-Orient ; domestiquée il y a 6000 à 8000 ans à partir de vignes sauvages eurasiatiques [`frwiki_native_range`].
- **Forme** : liane ligneuse à vrilles ; conduite taillée (Guyot) : pas de chiffre de taille lu.
- **Phénologie (STICS, quatre cépages)** : base de développement 10 °C, plafond 37 °C [`stics_tdmin`, `stics_tdmax`] ; besoin en froid de dormance de 99 à 106 unités de Bidabe (syrah, chardonnay, pinot noir, merlot) [`stics_jvc_cultivars`] ; 254 à 306 °C·j du débourrement à la floraison [`stics_lev_flo_cultivars`] ; 13 à 20 grappes par cep [`stics_nbinflo`].
- **Gel** : feuillage et fleurs 10 % détruits à -2 °C, 90 % à -5 °C ; souche tuée à -20 °C [`stics_frost_veg`, `stics_tletale`].
- **Eau** : Kc 0,30 / 0,70 / 0,45 en vigne de cuve, 0,85 à mi-saison pour le raisin de table [`fao56_kc_*`] ; racines de 1-2 m pour la FAO [`fao56_root_depth`], 2-5 m (record 12-15 m) pour Wikipédia [`frwiki_root_depth`, `frwiki_root_depth_record`].
- **Cycle** : 180 jours sous haute latitude, 210 jours en latitude moyenne (vigne de cuve) [`fao56_cycle`, `fao56_cycle_wine`].
- **Pour le joueur** : les anthocyanes de la baie se forment mieux entre 16 et 22 °C de la véraison à la vendange [`enwiki_anthocyanin_temp`] : un été trop chaud donne des raisins moins colorés.

### *Vaccinium myrtillus* : myrtille (Ericaceae)
- **Origine** : Holarctique : presque toute l'Europe, Asie du Nord et centrale, Japon, Groenland, ouest du Canada et des États-Unis [`enwiki_native_range`].
- **Forme** : sous-arbrisseau de 10-60 cm [`dewiki_height`], rhizomateux, qui couvre jusqu'à plusieurs milliers de m² [`dewiki_clonal`] ; un pied vit jusqu'à 30 ans [`dewiki_longevity`] ; racines jusqu'à 1 m [`dewiki_root_depth`].
- **Sol** : **très acide** (Landolt R = 3) [`dewiki_landolt_r`] ; mycorhize [`dewiki_mycorrhiza`].
- **Phénologie** : fleurs d'avril-mai [`enwiki_flowering`], baies de juillet-septembre [`dewiki_fruit`], 1 cm au plus [`dewiki_fruit_diameter`] ; jusqu'à 2350 m [`dewiki_altitude`].
- **Pour le joueur** : cueillie, pas cultivée ; elle impose un **sol de lande** : le podzol du jeu.

### *Vaccinium corymbosum* : myrtille arbustive (Ericaceae)
- **Origine** : Est du Canada, est et sud des États-Unis (de l'Ontario à la Nouvelle-Écosse, jusqu'à la Floride et l'est du Texas) [`enwiki_native_range`].
- **Forme** : arbuste multicaule (« Berries (bushes) ») [`fao56_*`] ; rustique jusqu'à -30 °C [`frwiki_winter_hardiness`].
- **Besoins** : plus de **800 heures de froid** pour la plupart des cultivars [`enwiki_chilling`] ; sol pH 4,5-5,5 [`enwiki_soil_ph`].
- **Pour le joueur** : le seul fruitier du potager qui meurt dans un sol calcaire.

## Les légumes-fruits

Les solanacées et les cucurbitacées sont **frileuses** : aucune ne germe sous 10 °C de sol, la plupart sous 15,6 °C (Harrington).

### *Solanum lycopersicum* : tomate (Solanaceae)
- **Origine** : Mexique ; espèces sauvages apparentées surtout andines (de l'Équateur au nord du Chili) [`frwiki_native_range`].
- **Forme** : annuelle cultivée, **sympodiale** ; déterminée ou indéterminée selon la variété (STICS : `codeindetermin = 2`) [`stics_nbinflo`]. Hauteur 0,6 m pour la FAO, davantage sur tuteur [`fao56_height`, `fao56_kc_mid_staked`].
- **Températures** : germination minimale 10 °C, optimale 29,4 °C, maximale 35 °C [`harrington_germ_*`] ; levée en 43 jours à 10 °C, en 8 jours à 20 °C [`harrington_emergence_*`] ; croissance idéale 15 °C la nuit, 25 °C le jour [`frwiki_growth_temp_opt`] ; dégâts sous +2 °C [`frwiki_cold_damage`] ; base de développement STICS 10 °C [`stics_tdmin`].
- **Stades (STICS, prototype)** : 270 °C·j de la plantation à la floraison [`stics_lev_flo`] ; un fruit grandit 655 °C·j [`stics_dureefruit`] ; gel du feuillage dès 0 °C (90 % à -4 °C), plante tuée à -5 °C [`stics_frost_veg`, `stics_tletale`].
- **Eau** : Kc 0,6 / 1,15 / 0,70-0,90 ; racines 0,7-1,5 m ; p 0,40 [`fao56_*`].
- **Dates** : repiquage du 15 avril au 15 mai en pleine terre [`frwiki_transplanting`] ; plantation mai-août, récolte juillet-septembre (CIVAM) [`civam_transplanting`, `civam_harvest`] ; cycle de 145 jours en Méditerranée [`fao56_cycle`].
- **Rendement** : 159 t/ha en France en 2017, serres comprises [`frwiki_yield_france_2017`] ; 277 t/ha en Bretagne en 2023, presque tout sous serre (calcul par nous) [`agreste_bretagne_yield_2023`] ; 50-90 t/ha en Europe du Sud [`frwiki_yield_south_europe`].
- **Pour le joueur** : l'écart de rendement entre la serre et le plein champ est un facteur 3 à 5 ; la taille des gourmands n'a de sens que sur une variété indéterminée.

### *Capsicum annuum* : poivron, piment (Solanaceae)
- **Origine** : De la Colombie au sud des États-Unis [`frwiki_native_range`].
- **Températures** : germination 15,6 / 29,4 / 35 °C [`harrington_germ_*`] ; levée en 12 jours à 20 °C [`harrington_emergence_20c`] ; formation des fleurs optimale à 16-21 °C [`dewiki_flower_formation_temp`] ; nouaison à 16-32 °C [`dewiki_fruit_set_temp`] ; les fleurs tombent quand les nuits dépassent 24 °C [`dewiki_flower_drop_night`].
- **Eau** : Kc 0,6 / 1,05 / 0,90 ; p 0,30 (sensible au manque d'eau) [`fao56_*`].
- **Dates** : plantation juin-juillet, récolte août-septembre (CIVAM) [`civam_*`] ; cycle de 125 jours [`fao56_cycle`].

### *Solanum melongena* : aubergine (Solanaceae)
- **Origine** : Asie, cultivée dès la préhistoire [`frwiki_native_range`].
- **Températures** : croissance entre 10-12 °C et 32-35 °C [`frwiki_growth_temp_range`] ; germination optimale à 20-30 °C [`frwiki_germination_opt`] (29,4 °C pour Harrington [`harrington_germ_opt`]) ; repiquage quand la minimale atteint 10 °C [`frwiki_transplant_min_temp`] ; semis 8 à 10 semaines avant la date sans gel [`enwiki_sowing_lead`].
- **Sol** : pH 5,5-6 [`frwiki_soil_ph`]. **Rendement** : 25 t/ha dans le Midi [`frwiki_yield_france`].
- **Dates** : plantation juin-juillet, récolte août-septembre [`civam_*`]. La durée de cycle FAO est illisible dans la page HTML [`absence_fao56_cycle`].

### *Cucurbita pepo* : courgette (Cucurbitaceae)
- **Origine** : Amériques ; la courgette est une sélection italienne du XVIIIe siècle [`frwiki_native_range`].
- **Forme** : annuelle buissonnante (courgette) ou coureuse (citrouille) : non chiffré.
- **Températures** : germination 15,6 / 35 / 37,8 °C [`harrington_germ_*`]. **Semis** en godet en avril à environ 20 °C [`frwiki_sowing`].
- **Eau et cycle** : Kc 0,5 / 0,95 / 0,75 ; 90 jours en Europe [`fao56_*`].

### *Cucurbita maxima* : potiron (Cucurbitaceae)
- **Origine** : Sud de l'Amérique du Sud (Argentine, Uruguay) [`frwiki_native_range`].
- **Forme** : annuelle **coureuse**. Fruits de moins de 1 kg à plus de 200 kg selon les variétés [`frwiki_fruit_mass`] ; record autrichien de 621 kg [`dewiki_record_fruit`].
- **Besoins** : germination dès 15,6 °C [`harrington_germ_min`] ; sol pH 6,0-6,8 [`enwiki_soil_ph`] ; racines de 1-1,5 m [`fao56_root_depth`] ; 120 jours, semis de juin en Europe [`fao56_cycle`].
- **Pour le joueur** : le concours du plus gros potiron est un jeu dans le jeu ; la masse publiée donne la plage plausible.

### *Cucumis sativus* : concombre (Cucurbitaceae)
- **Origine** : Contreforts de l'Himalaya, nord de l'Inde ; domestiqué en Inde il y a au moins 3000 ans [`frwiki_native_range`].
- **Températures** : germination 15,6 / 35 / 40,6 °C ; levée en 6 jours à 20 °C [`harrington_*`].
- **Rendement** : 228 t/ha en France en 2017, serres surtout [`frwiki_yield_france_2017`] ; 19,5 t/ha aux États-Unis en 2023 [`dewiki_yield_usa_2023`].
- **Dates** : plantation mai-août, récolte juillet-septembre [`civam_*`].

### *Cucumis melo* : melon (Cucurbitaceae)
- **Origine** : Afrique intertropicale (le genre Cucumis est probablement asiatique) [`frwiki_native_range`].
- **Températures** : germination 15,6 / 32,2 / 37,8 °C [`harrington_*`]. **Rendement** : 22,8 t/ha en France en 2024 [`frwiki_yield_france_2024`]. Melons d'hiver de 1,5-3 kg [`dewiki_winter_melon_mass`].
- **Cycle** : 120 jours, semis de mai en Méditerranée [`fao56_cycle`].

## Les légumineuses

Toutes fixent l'azote de l'air dans des **nodosités** racinaires (rhizobiums). Les chiffres de fixation lus sont rares : la part de l'azote du pois venue de la fixation [`lathyrus_oleraceus:frwiki_n_fixation_share`], le reliquat laissé par la féverole [`vicia_faba:dewiki_n_residual`] et la réponse à la température des nodosités [`lathyrus_oleraceus:stics_tempnod`, `phaseolus_vulgaris:frwiki_nodule_temp`].

### *Phaseolus vulgaris* : haricot (Fabaceae)
- **Origine** : Mésoamérique (une domestication double Mésoamérique et Andes a été proposée ; phrase marquée « référence nécessaire ») [`frwiki_native_range`].
- **Forme** : nain ou **volubile** ; une chaleur de 30 °C au stade de la première feuille trifoliolée déclenche toujours le port volubile [`frwiki_twining_trigger`].
- **Températures** : semis quand l'air atteint 15 °C de moyenne, vers la mi-mai [`frwiki_sowing_temp`] ; germination minimale 15,6 °C [`harrington_germ_min`] ; feuillage gelé dès -1 °C [`frwiki_foliage_frost`] ; fleurs et gousses avortent au-delà de 32 °C [`frwiki_heat_abortion`] ; nodosités optimales à 25-30 °C [`frwiki_nodule_temp`].
- **Cycle** : récolte en vert dès 40 jours, en sec à 75-90 jours [`frwiki_harvest_green`, `frwiki_harvest_dry`] ; semis mai-juillet, récolte juin-septembre [`civam_*`].
- **Rendement** : haricot vert 7-8 t/ha (nain), 14-16 t/ha (à rames) [`frwiki_yield_green_*`].

### *Lathyrus oleraceus* (*Pisum sativum*) : pois (Fabaceae)
- **Origine** : Forme sauvage de l'est du bassin méditerranéen jusqu'au Caucase, à l'Iran et au Turkménistan [`frwiki_native_range`].
- **Forme** : annuelle grimpante à **vrilles**.
- **Températures** : germe dès +5 °C [`frwiki_germination_min`] ; semis quand le sol atteint 10 °C [`enwiki_sowing_soil_temp`] ; croissance optimale 15-19 °C [`frwiki_growth_temp_opt`] ; base de développement STICS 0 °C [`stics_tdmin`] ; 684 °C·j de la levée à la floraison [`stics_lev_flo`].
- **Gel** : fleurs détruites dès -3,5 °C, nœuds végétatifs à -6 °C [`frwiki_flower_frost`] ; STICS : fleurs 10 % à -4,5 °C, 90 % à -6,5 °C [`stics_tgelflo`].
- **Azote** : environ 250 kg/ha de besoins, couverts à environ 70 % par la fixation [`frwiki_n_need`, `frwiki_n_fixation_share`] ; fixation optimale entre 15 et 25 °C de sol [`stics_tempnod`].
- **Récolte** : indice de récolte maximal 0,65 [`stics_irmax`] ; pois protéagineux 4,4 t/ha en France en 2006 [`frwiki_yield_france_2006`] ; petits pois 4-7 t/ha [`frwiki_yield_petits_pois`].
- **Dates** : semis mars-juillet, récolte juin-septembre [`civam_*`] ; 90 jours en Europe, semis de mai [`fao56_cycle`].

### *Vicia faba* : fève, féverole (Fabaceae)
- **Origine** : Ancêtre sauvage non identifié, origine inconnue ; légumineuses carbonisées d'un possible progéniteur sur le site natoufien d'el-Wad [`enwiki_native_range`].
- **Températures** : graines qui germent dès 2-3 °C de sol [`dewiki_germination_min`] ; besoin de vernalisation et bonne résistance au gel [`dewiki_vernalisation`] ; croissance optimale vers 20 °C [`frwiki_growth_temp_opt`].
- **Cycle** : semis de printemps, 90 jours ; semis de novembre, 175 jours en vert [`fao56_cycle`, `fao56_cycle_autumn`] ; en Italie, semée traditionnellement le 2 novembre [`enwiki_sowing_italy`].
- **Azote** : jusqu'à 125 kg N/ha laissés dans le sol pour la culture suivante [`dewiki_n_residual`]. **Rendement** grain 1,5-7 t/ha [`dewiki_seed_yield`].

### *Vicia lens* (*Lens culinaris*) : lentille (Fabaceae)
- **Origine** : Régions tempérées chaudes de l'Ancien Monde ; domestication attestée en Iran entre 9500 et 8000 ans avant notre ère [`frwiki_native_range`].
- **Besoins** : sol léger, pH 6-8 [`frwiki_soil_ph`] ; 150 jours, semis d'avril en Europe [`fao56_cycle`].
- **Rendement** : environ 1,4 t/ha, jusqu'à 3,6 t/ha [`frwiki_yield`, `frwiki_yield_record`].

## Les racines et tubercules

### *Daucus carota* : carotte (Apiaceae)
- **Origine** : Époque et régions d'origine non clairement identifiées ; premières carottes domestiquées violettes et jaunes en Asie centrale et en Asie mineure [`frwiki_native_range`].
- **Forme** : **bisannuelle** ; la racine pivotante est l'organe de réserve du premier hiver. Un froid de 1 à 10 °C après la phase juvénile peut la faire monter dès la 1re année [`dewiki_vernalisation`].
- **Températures** : germination 4,4 / 26,7 / 35 °C ; levée en 17 jours à 10 °C, 7 jours à 20 °C [`harrington_*`] ; croissance optimale 16-21 °C [`frwiki_growth_temp_opt`].
- **Sol** : pH 6,3-6,8 [`enwiki_soil_ph`] ou 6,5-7,5 [`dewiki_soil_ph`] ; racines de 0,5-1 m [`fao56_root_depth`].
- **Dates** : semis mars-juin, récolte juin-décembre [`civam_*`]. **Rendement** : 44,7 t/ha en France en 2017 [`frwiki_yield_france_2017`].

### *Beta vulgaris* : betterave potagère (Amaranthaceae)
- **Origine** : Espèce indigène des Açores, de l'Europe de l'Ouest à la Méditerranée et à l'Inde (Wikipédia fr : betterave potagère « originaire du Proche-Orient ») [`enwiki_native_range`].
- **Températures** : germination 4,4 / 29,4 / 35 °C [`harrington_*`] ; base de développement 3 °C pour la betterave **sucrière** de STICS [`stics_tdmin`].
- **Cycle** : 70 jours, semis d'avril-mai en Méditerranée [`fao56_cycle`] ; semis mars-août, récolte mai-décembre [`civam_*`].

### *Raphanus sativus* : radis (Brassicaceae)
- **Origine** : Quatre groupes génétiques domestiqués indépendamment, dont un de l'ouest de l'Eurasie (Méditerranée - mer Noire) [`frwiki_native_range`].
- **Cycle** : le plus court du potager : **35 jours** (5 / 10 / 15 / 5) [`fao56_cycle`] ; levée en 4 jours à 20 °C [`harrington_emergence_20c`].
- **Qualité** : meilleures racines entre 10 et 18 °C et sous des jours de longueur modérée [`enwiki_growth_temp_opt`].
- **Dates** : semis février-avril et août-octobre ; récoltes avril-mai et septembre-novembre [`civam_*`].

### *Solanum tuberosum* : pomme de terre (Solanaceae)
- **Origine** : Zone restreinte du sud du Pérou et du nord-ouest de la Bolivie, il y a environ 8000 ans ; la sous-espèce tuberosum vient de Chiloé et du sud du Chili [`frwiki_native_range`].
- **Forme** : vivace par ses **tubercules**, cultivée en annuelle. Stades BBCH de tubérisation : 40 = initiation (bout du stolon gonflé au double du diamètre) ; 41-48 = 10 à 100 % de la masse finale ; 49 = peau formée [`bbch_tuber_initiation`].
- **Tubérisation** : nuits à 15 °C au plus pour la favoriser [`dewiki_tuber_night_temp`] ; sol à 15-18 °C pour la croissance des tubercules [`dewiki_tuber_soil_temp`] ; croissance presque nulle sous 10 °C et au-delà de 30 °C [`dewiki_growth_limits`] ; STICS : 450 °C·j (base 2 °C) de la levée à la tubérisation, indice de récolte maximal 0,85 [`stics_lev_drp`, `stics_irmax`].
- **Plantation** : sol à 8 °C au moins [`dewiki_planting_soil_temp`] ; plantation février-juillet, récolte avril-décembre [`civam_*`] ; variétés précoces 90-120 jours, mi-précoces 120-150, tardives 150-180 [`dewiki_maturity_groups`] ; 145 jours en Europe pour la FAO [`fao56_cycle`].
- **Racines** : 0,4-0,6 m (FAO) [`fao56_root_depth`], jusqu'à 0,8 m [`frwiki_root_depth`].
- **Rendement** : 39 t/ha en Allemagne (43,8 t/ha en 2023) [`dewiki_yield_germany`] ; 25 t/ha en moyenne européenne en 2024 [`frwiki_yield_europe_2024`].
- **Pour le joueur** : une nuit chaude d'été coupe la tubérisation : la récolte se lit dans la météo de juillet.

### *Pastinaca sativa* : panais (Apiaceae)
- **Origine** : Europe (Eurasie pour l'article anglais) [`frwiki_native_range`].
- **Forme** : bisannuelle, 0,5-1 m en fleur [`frwiki_life_cycle`].
- **Levée lente** : 27 jours à 10 °C, 14 jours à 20 °C [`harrington_emergence_*`] ; 15-20 jours au champ [`dewiki_germination_days`].
- **Dates** : semis de février à juin, récolte 4 mois plus tard [`frwiki_sowing`] ; semis mars-mai, récolte août-décembre [`civam_*`].
- **Rendement** : 35-50 t/ha [`frwiki_yield`], 45 t/ha en moyenne en Allemagne [`dewiki_yield`] ; racines de 0,1-1,2 kg [`dewiki_root_mass`].

### *Brassica rapa* : navet (Brassicaceae)
- **Origine** : Probablement domestiqué indépendamment en Chine et en Europe de l'Est [`frwiki_native_range`].
- **Levée la plus rapide** : 5 jours à 10 °C, 2 jours à 20 °C ; germination jusqu'à 40,6 °C [`harrington_*`].
- **Cycle** : récolte 50 à 100 jours après le semis [`dewiki_sowing_to_harvest`].

## Les légumes-feuilles et bulbes

### *Lactuca sativa* : laitue (Asteraceae)
- **Origine** : D'abord cultivée par les anciens Égyptiens, à partir d'une plante à huile (laitue sauvage L. serriola apparentée) [`enwiki_native_range`].
- **Forme** : annuelle à rosette qui **monte** en été en une hampe de 30-100 cm [`dewiki_bolting_height`].
- **Températures** : germination dès 1,7 °C, optimum 23,9 °C [`harrington_*`] ; levée en 7 jours à 10 °C [`harrington_emergence_10c`] ; base de développement STICS 3,5 °C [`stics_tdmin`] ; feuillage 10 % gelé à -1 °C, 90 % à -4 °C [`stics_frost_juv`].
- **Cycle** : 75 jours (semis d'avril) ou 140 jours (février) en Méditerranée [`fao56_cycle`, `fao56_cycle_feb`] ; semis février-octobre, récolte mars-novembre [`civam_*`].
- **Pour le joueur** : la montée en graine est l'échec typique de l'été ; aucun seuil chiffré de photopériode ou de chaleur pour la montée n'a été lu (manque à combler).

### *Brassica oleracea* : chou (Brassicaceae)
- **Origine** : Probablement domestiqué quelque part en Europe avant 1000 av. J.-C. [`enwiki_native_range`].
- **Forme** : **bisannuelle** en rosette de 30-60 cm [`frwiki_life_cycle`] ; ~90 % des racines dans les 20-30 premiers cm, latérales jusqu'à 2 m [`enwiki_root_top`, `enwiki_root_max`].
- **Températures** : croissance optimale 4-24 °C ; des périodes prolongées hors de cette plage provoquent une **montée prématurée** [`enwiki_growth_temp`] ; levée en 4-6 jours à 20-30 °C [`enwiki_emergence`].
- **Dates** : plantation mars-août, récolte août-décembre (choux frisé, blanc, rouge) [`civam_*`].
- **Rendement** : chou-fleur breton 13,9 t/ha en 2023 (calcul par nous) [`agreste_bretagne_cauliflower_yield_2023`].
- **Pour le joueur** : la vernalisation fait du chou une bisannuelle : semé trop tôt, il fleurit au lieu de pommer. Aucun besoin de vernalisation chiffré n'a été lu pour le chou.

### *Allium ampeloprasum* (poireau) : poireau (Amaryllidaceae)
- **Origine** : Possiblement Europe ou Moyen-Orient, où il aurait été domestiqué [`frwiki_native_range`].
- **Forme** : bisannuelle de 60-80 cm [`dewiki_life_cycle`, `dewiki_height`].
- **Dates** : semis mars-avril, plantation de fin mai à fin juillet (Allemagne) [`dewiki_sowing`, `dewiki_transplanting`] ; semis avril-mai, plantation mai-août, récolte d'août à février (CIVAM) [`civam_*`] ; récolte 5-7 mois après la plantation [`frwiki_planting_to_harvest`].
- **Rendement** : 31,9 t/ha en France en 2017 [`frwiki_yield_france_2017`] ; 25 t/ha pour les poireaux d'hiver [`dewiki_yield_winter`].
- **Manque** : aucune valeur FAO-56 (le poireau n'est pas dans les tables) ; aucun seuil de gel lu.

### *Allium cepa* : oignon (Amaryllidaceae)
- **Origine** : Domestication il y a plusieurs milliers d'années, Baloutchistan ou plus largement de la Palestine à l'Inde [`frwiki_native_range`].
- **Bulbaison photopériodique** : oignons européens « de jours longs », bulbes après **14 h de jour ou plus** ; types intermédiaires 12-13 h ; types de jours courts 11-12 h [`enwiki_long_day`, `enwiki_intermediate_day`, `enwiki_short_day`] ; bulbaison 12 à 18 semaines après le semis [`enwiki_bulbing_weeks`].
- **Montée** : environ 6 °C pendant au moins deux semaines [`dewiki_vernalisation`].
- **Températures** : germination dès 1,7 °C ; levée en 13 jours à 10 °C [`harrington_*`].
- **Dates** : semis mars-début avril (Allemagne) [`dewiki_sowing`] ; semis mars-juin, récolte juin-août [`civam_*`]. **Rendement** : 36,8 t/ha en France en 2017 [`frwiki_yield_france_2017`].
- **Pour le joueur** : un oignon « de jours courts » ne bulbe jamais trop tôt à Rennes, un « de jours longs » ne bulbe pas en Afrique du Nord : la latitude est un paramètre du jeu.

### *Allium sativum* : ail (Amaryllidaceae)
- **Origine** : Asie centrale [`frwiki_native_range`].
- **Forme** : bulbe de 10-20 caïeux [`enwiki_cloves`] ; hampe jusqu'à 1 m [`enwiki_scape`] ; multiplication végétative (caïeux).
- **Dates** : plantation des caïeux en octobre-novembre, récolte avril-juin [`civam_*`].

### *Spinacia oleracea* : épinard (Amaranthaceae)
- **Origine** : Domestication probable en Asie centrale (Afghanistan, Tadjikistan actuels) [`frwiki_native_range`].
- **Forme** : annuelle, rarement bisannuelle, jusqu'à 30 cm [`enwiki_life_cycle`, `enwiki_height`] ; p 0,20 : très sensible au manque d'eau [`fao56_depletion_p`].
- **Dates** : semis février-avril et août-septembre [`civam_sowing`, `civam_sowing_autumn`].

## Les aromatiques

### *Ocimum basilicum* : basilic (Lamiaceae)
- **Origine** : Asie tropicale et subtropicale et Australasie, de l'Inde et du Sri Lanka au sud-est de la Chine et au nord de l'Australie (Wikipédia fr : Asie du Sud ou Afrique centrale) [`enwiki_native_range`].
- **Forme** : annuelle de 12-70 cm [`dewiki_height`, `dewiki_life_cycle`].
- **Chaleur** : pas de croissance sous 12 °C [`dewiki_growth_min`] ; germination optimale à 34,5-39 °C, minimale à 9,8-13,2 °C (phrase sans référence dans l'article) [`enwiki_germination_*`] ; repiquage vers la fin mai [`frwiki_transplanting`].
- **Sol** : pH 6,5-7,2 [`dewiki_soil_ph`].
- **Lien avec l'arc fleurs** : c'est une Lamiacée, comme les sauges : feuilles opposées, tige carrée, verticillastres.

### *Petroselinum crispum* : persil (Apiaceae)
- **Origine** : Grèce, Balkans, Algérie et Maroc [`enwiki_native_range`].
- **Forme** : bisannuelle : rosette et racine de réserve la 1re année, floraison la 2e [`enwiki_life_cycle`] ; 30-90 cm en fleur [`dewiki_height`].
- **Levée lente** : 29 jours à 10 °C, 14 jours à 20 °C [`harrington_emergence_*`]. Sensible aux gelées prolongées sous -6 °C [`frwiki_frost`].

## Ce qui manque partout (à chercher ensuite)

- **Sommes de températures mesurées** jusqu'aux stades BBCH pour les légumes (hors STICS) : la littérature horticole existe, mais aucun article n'a été lu. Pistes : CTIFL, les références de STICS (Brisson et al. 2008, Quae), les données de TOMGRO et de TOMSIM pour la tomate.
- **Masse d'un fruit** : seuls les potirons et les melons d'hiver ont une valeur. Tomate, poivron, fraise, groseille : non trouvé.
- **Montée en graine** de la laitue et de l'épinard (photopériode, chaleur), **vernalisation** du chou et du poireau : non chiffrées.
- **Rendements de jardin** (kg/m²) plutôt qu'agricoles (t/ha) : non trouvés.
- **Fixation d'azote** chiffrée par espèce (kg N/ha/an) : seulement le pois et la féverole.
- **Associations de cultures** : aucune source primaire lue (voir la conception, §4).
