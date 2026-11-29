# Roses et sauges d'Europe : liste des espèces de l'arc « fleurs »

Date : 2026-11-29. Compagnon de `docs/fleurs/conception.md`. **14 roses** (*Rosa*) et **13 sauges** (*Salvia*, romarin compris), toutes natives d'Europe ou anciennement naturalisées.

Chaque nombre de ce document est une entrée de `data/validation/<espèce>.ron`, citée par son identifiant entre crochets. Les mois de floraison y sont convertis en jours de l'année (1er janvier = 1). Aucune valeur n'est inventée. Quand une case dit « non trouvé », c'est qu'aucune source lue ne la donne.

## Sources et niveau de lecture

| Source | Ce qu'elle apporte | Lecture |
|---|---|---|
| **Info Flora** (Suisse), fiches espèces : description, floraison, milieux et étages © *Flora Helvetica* 2018, type écologique, valeurs de Landolt et al. 2010 | 20 espèces | page entière (HTML brut) |
| **Pladias**, base de la flore tchèque (Chytrý et al. 2021, *Preslia* 93) : hauteur, forme de vie, floraison, inflorescence, couleur, pollinisation, fruit, caryologie, valeurs de type Ellenberg | 22 espèces | fiche PDF entière ; 11 exports en tchèque, traduits par nous et signalés |
| **Wikipédia** de, en, fr, es, it | toutes les espèces | texte source (wikitext) lu en entier, révision datée |
| Herklotz et al. 2025, *Nature* 643 : méiose des églantiers | section *Caninae* | résumé PubMed |
| **GBIF** (backbone) et **WFO Plant List** (classification 2026-06) : noms acceptés | toutes | réponses de l'API lues |

**Inaccessibles** à l'outil de lecture (refus 403 ou « Access denied ») : Plants of the World Online, Euro+Med Plantbase, Flora iberica (le texte de référence pour les espèces ibériques), Tela Botanica et Baseflor (Julve), Acta Plantarum. **Non consultées** : *Flora Gallica*, *Flora Europaea*, *Flora of Great Britain and Ireland*, TRY, BiolFlor, LEDA, Ecoflora. Ce sont des livres ou des bases à accès restreint. La consigne demandait le nom POWO et Euro+Med : ils restent à vérifier à la main (voir « Décisions de nom »).

## Décisions de nom (à trancher par le propriétaire)

| Fichier | Nom retenu | Ce que disent les sources lues |
|---|---|---|
| `rosa_spinosissima` | *Rosa spinosissima* L. | WFO et GBIF l'acceptent ; *R. pimpinellifolia* L. est un synonyme pour WFO. Les Wikipédia en et fr gardent *pimpinellifolia*. |
| `rosa_villosa` | *Rosa villosa* L. (= *R. pomifera* Herrm.) | WFO accepte *R. villosa* L. GBIF attache le binôme à « (Nyár.) Ciocârlan ». Info Flora et Pladias utilisent *R. villosa*. *R. mollis* Sm. est une autre espèce. |
| `rosa_majalis` | *Rosa majalis* Herrm. | WFO (2026-06) la range sous *R. cinnamomea* L. ; Info Flora, Pladias et GBIF acceptent *R. majalis*. |
| `rosa_corymbifera` | *Rosa corymbifera* Borkh. | WFO et GBIF l'acceptent. Pladias ne la distingue pas de *R. canina* (pas de fiche). |
| `salvia_lavandulifolia` | *Salvia lavandulifolia* Vahl | WFO la traite comme *S. officinalis* subsp. *lavandulifolia* (Vahl) Gams ; GBIF garde l'espèce. Si la sous-espèce est retenue, il faut un autre nom de fichier, par exemple `salvia_officinalis_lavandulifolia`. |
| `salvia_rosmarinus` | *Salvia rosmarinus* Spenn. | GBIF et WFO l'acceptent. Info Flora l'a encore sous *Rosmarinus officinalis* L. |

Walker & Sytsma 2007 (*Ann. Bot.* 100 : 375-391, résumé lu) montrent qu'un clade monophylétique réunit *Salvia* et plusieurs genres, dont *Rosmarinus*. Ils montrent aussi que *Salvia* au sens ancien est polyphylétique. C'est l'argument du rattachement du romarin à *Salvia*.

## Les roses

Les sections font partie du jeu, car elles gouvernent la biologie. Les **Caninae** sont surtout pentaploïdes (2n = 35). Leur méiose est asymétrique : 14 chromosomes forment 7 bivalents et passent par les deux parents ; les 21 autres sont transmis par la mère seule [`rosa_canina:herklotz_canina_meiosis`]. Les **Synstylae** ont les styles soudés en colonne. Les **Cinnamomeae** sont souvent diploïdes. Toutes les roses ont une fleur **actinomorphe** à 5 pétales et de nombreuses étamines. Leur faux-fruit, le **cynorrhodon**, est un réceptacle charnu qui contient des akènes (des « nucules » selon la flore allemande).

### *Rosa canina* L. : églantier, rosier des chiens (sect. *Caninae*)
- **Forme** : nanophanérophyte [`if_life_form`] ; arbuste aux tiges arquées de 2-3 m, rarement 4 m [`dewiki_height`]. Il dépasse 5 m quand il grimpe dans la végétation, à l'ombre [`dewiki_height_climber`]. La première année, les pousses de la base dépassent 2 m [`dewiki_shoot_first_year`] : c'est le type même de l'arbuste **basitone**.
- **Aire, habitat** : eurasiatique. Haies, lisières, amas de pierres, du collinéen au montagnard [`if_habitat`] ; jusqu'à 1680 m dans les Alpes [`dewiki_altitude`].
- **Floraison** : juin (Suisse, Allemagne) [`if_flowering`, `dewiki_flowering`] ; juin-juillet (Tchéquie) [`pladias_flowering`] ; mai-juillet (France) [`frwiki_flowering`]. **Une seule floraison** par an [`dewiki_flushes`]. Fleurs de 3,5-4,5 cm [`dewiki_flower_diameter`] (4-5 cm [`frwiki_flower_diameter`]), rose pâle [`if_flower_colour`], en corymbe [`pladias_inflorescence`].
- **Fruit** : cynorrhodon ovale de 1,5-2 cm [`enwiki_hip_length`], mûr en septembre-octobre [`enwiki_hip_maturity`]. Il reste souvent sur l'arbuste jusqu'au printemps [`dewiki_fruit_winter`].
- **Longévité** : la souche vit jusqu'à 300 ans [`dewiki_longevity`]. La durée de vie d'une tige n'a pas été trouvée.
- **Pour le joueur** : la méiose canina, une « hérédité maternelle aux trois cinquièmes » ; des drageons et des stolons souterrains [`dewiki_clonal`] ; une mycorhize arbusculaire [`dewiki_mycorrhiza`].
- **Sol** : pH 4,5-7,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.

### *Rosa arvensis* Huds. : rosier des champs (sect. *Synstylae*)
- **Forme** : nanophanérophyte et liane [`if_life_form`] ; port **rampant ou grimpant**, 1 m de haut au plus [`if_height`]. Les rameaux couchés courent sur plusieurs mètres et s'enracinent [`dewiki_habit`]. L'article anglais donne 3-3,7 m [`enwiki_height`] : c'est la longueur des tiges grimpantes, pas la hauteur d'un pied libre.
- **Aire, habitat** : Europe ; forêts, lisières, haies [`if_habitat`] ; jusqu'à 1400 m [`dewiki_altitude`]. Espèce de demi-ombre : Landolt L 3 [`if_light_landolt`], Ellenberg L 5 [`pladias_light_ellenberg`].
- **Floraison** : juin-juillet [`if_flowering`], juillet en Angleterre et mai-juin en Bulgarie [`enwiki_flowering_*`]. Non remontant [`frwiki_flushes`]. Fleurs blanches de 2,5-5 cm [`dewiki_flower_diameter`], en corymbe [`pladias_inflorescence`]. **Styles soudés en colonne** [`if_styles`].
- **Caryologie** : diploïde, 2n = 14 [`if_2n`].
- **Pour le joueur** : c'est la rose « liane » du jeu. Elle exige un port couché qui marcotte (voir la conception, forme L).
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa rubiginosa* L. : rosier rouillé, églantier odorant (sect. *Caninae*)
- **Forme** : arbuste dense de 1-3 m, rarement 5 m [`dewiki_height`, `dewiki_height_max`] ; 2-3 m de haut et de large [`enwiki_height`]. Enracinement profond [`dewiki_root`].
- **Habitat** : buissons, prés secs [`if_habitat`] ; plein soleil (Ellenberg L 7 [`pladias_light_ellenberg`]).
- **Floraison** : juin [`dewiki_flowering`], juin-juillet [`if_flowering`]. Fleurs rose vif [`if_flower_colour`] de 3-5 cm [`dewiki_flower_diameter`] ou de 1,8-3 cm [`enwiki_flower_diameter`], par 2 à 7 [`enwiki_flowers_per_cluster`].
- **Fruit** : 1,5-2 cm, vert puis jaune puis écarlate [`dewiki_hip_length`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa spinosissima* L. (*R. pimpinellifolia*) : rosier pimprenelle (sect. *Pimpinellifoliae*)
- **Forme** : nanophanérophyte et chaméphyte ligneux [`if_life_form`] ; 10-80 cm [`if_height`] ou 30-180 cm [`dewiki_height`]. Il forme des **colonies** par des stolons souterrains de plusieurs mètres [`dewiki_clonal`] : c'est un pionnier des dunes.
- **Habitat** : rocailles et prés secs sur calcaire, du collinéen au subalpin [`if_habitat`] ; dunes ; jusqu'à 2000 m [`dewiki_altitude`].
- **Floraison** : mai [`if_flowering`], mai-juin [`dewiki_flowering`] : la plus précoce des roses de la liste. Fleurs blanches, solitaires, d'environ 4 cm [`if_flower_diameter`].
- **Fruit** : **noirâtre**, sphérique [`if_fruit`]. Tétraploïde, 2n = 28 [`if_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa gallica* L. : rosier de France, rose de Provins (sect. *Gallicanae*)
- **Forme** : 0,2-1 m, en colonies [`if_height`], par des stolons souterrains [`dewiki_clonal`].
- **Habitat** : haies, forêts claires de feuillus ; Europe du Sud [`if_habitat`].
- **Floraison** : juin [`if_flowering`]. **Grandes** fleurs roses ou pourpres de 5-7 cm, solitaires [`if_flower_diameter`]. Floraison unique dans tout le groupe Gallica [`frwiki_flushes`].
- **Fruit** : environ 1,5 cm, brun rouge [`dewiki_hip_length`] ; 10-13 mm de diamètre [`enwiki_hip_diameter`]. 2n = 21 ou 28 [`if_2n`].
- **Pour le joueur** : c'est l'ancêtre des roses anciennes de jardin, peut-être un parent des Caninae (article allemand, non chiffré).
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa tomentosa* Sm. : rosier tomenteux (sect. *Caninae*)
- **Forme** : 1-3 m [`dewiki_height`], environ 3 m [`enwiki_height`].
- **Habitat** : buissons, forêts de feuillus, sols secs [`if_habitat`] ; jusqu'à 1400 m [`dewiki_altitude`].
- **Floraison** : juin-juillet [`if_flowering`, `enwiki_flowering_british`], mai en Bulgarie [`enwiki_flowering_bulgaria`]. Fleurs de 4 cm, rose clair à blanches [`frwiki_flower_diameter`].
- **Reproduction** : graines formées aussi sans pollinisation [`dewiki_reproduction`]. 2n = 35 [`if_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa agrestis* Savi : rosier des haies (sect. *Caninae*)
- **Forme** : plus de 2 m [`dewiki_height`], jusqu'à 3 m [`eswiki_height`] ; 1-1,5 m en Tchéquie [`pladias_height`].
- **Habitat** : buissons, lisières, sur calcaire [`if_habitat`].
- **Floraison** : juin-juillet [`if_flowering`], mai-juin en Espagne [`eswiki_flowering`]. Fleurs blanc rosé [`if_flower_colour`] de 2-4 cm [`frwiki_flower_diameter`].
- **Fruit** : 10-15 mm, rouge [`eswiki_hip_length`]. **Hexaploïde**, 2n = 42 [`pladias_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa sempervirens* L. : rosier toujours vert (sect. *Synstylae*)
- **Forme** : buisson jusqu'à 1,5 m [`enwiki_height_bush`] ; formes grimpantes jusqu'à 3,5 m [`enwiki_height_climbing`], ou 5 m selon l'article espagnol [`eswiki_height`]. Feuillage **persistant** une grande partie de l'hiver [`enwiki_leaf_habit`].
- **Aire** : Méditerranée ; jusqu'à 700 m dans les Alpes-Maritimes [`enwiki_altitude`].
- **Floraison** : au printemps [`eswiki_phenology`]. Fleurs blanches de 3-5 cm [`frwiki_flower_diameter`], seules ou par 2 à 9 [`eswiki_flowers_per_cluster`], aux pétales de 10-30 mm [`eswiki_petal_length`].
- **Fruit** : environ 1 cm, rouge orangé [`enwiki_hip_length`].
- **Limite** : seule une Wikipédia a été lue. Flora iberica n'était pas accessible.
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa micrantha* Borrer ex Sm. : rosier à petites fleurs (sect. *Caninae*)
- **Forme** : 1-2,5 m [`pladias_height`], jusqu'à 1,5 m en Espagne [`eswiki_height`].
- **Habitat** : pinèdes, rocailles [`if_habitat`].
- **Floraison** : juin [`if_flowering`]. Fleurs jusqu'à 3 cm [`eswiki_flower_diameter`] (1-4 cm [`frwiki_flower_diameter`]), par 2 à 4 [`eswiki_flowers_per_cluster`].
- **Fruit** : 1-2 cm, écarlate [`eswiki_hip_length`].
- **Caryologie divergente** : 2n = 28, 35 ou 42 [`if_2n`], 35 [`pladias_2n`], « hexaploïde à reproduction pleinement sexuée » [`enwiki_ploidy`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa pendulina* L. : rosier des Alpes (sect. *Cinnamomeae*)
- **Forme** : 0,5-2 m [`if_height`], rarement 3 m ; peu d'aiguillons dans le haut [`enwiki_height`].
- **Habitat** : mégaphorbiaies, forêts de montagne, rocailles, du montagnard au subalpin et jusqu'à l'alpin [`if_habitat`] ; observé à 2175 m [`dewiki_altitude_record`].
- **Floraison** : juin-juillet [`if_flowering`], mai-juillet [`dewiki_flowering`], juin-août [`frwiki_flowering`]. Fleurs **rouge carmin** d'environ 4 cm [`if_flower_diameter`].
- **Fruit** : ovoïde, **pendant** [`if_fruit`], jusqu'à 2,5 cm [`dewiki_hip_length`]. 2n = 28 [`if_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa glauca* Pourr. : rosier glauque, rosier à feuilles rouges (sect. *Caninae*)
- **Forme** : 1-3 m [`if_height`]. **Feuillage glauque lavé de pourpre**, rameaux pourpres [`if_leaf_colour`].
- **Habitat** : buissons, amas de pierres, montagnard à subalpin [`if_habitat`].
- **Floraison** : juin-juillet [`if_flowering`]. Fleurs rose vif de 2-4 cm, généralement par 3 [`if_flower_diameter`], ou de 1 à 5 [`dewiki_flowers_per_cluster`].
- **Fruit** : environ 1,5 cm, orange à écarlate [`dewiki_hip_diameter`]. Tétraploïde, 2n = 28 [`if_2n`].
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa villosa* L. : rosier velu, rosier pomme (sect. *Caninae*)
- **Forme** : 1,5-2 m, souvent à stolons [`dewiki_height`, `dewiki_clonal`].
- **Habitat** : pentes rocheuses, fentes de rochers, montagnard à subalpin [`if_habitat`] ; espèce de sol sec (Landolt F 1,5 [`if_moisture_landolt`]).
- **Floraison** : juin [`if_flowering`], juin-juillet [`dewiki_flowering`]. Fleurs jusqu'à 5 cm [`dewiki_flower_diameter`].
- **Fruit** : gros, jusqu'à 2,5 cm, comestible [`dewiki_hip_length`, `frwiki_hip_diameter`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa corymbifera* Borkh. : rosier des buissons (sect. *Caninae*)
- **Forme** : 2-3 m [`dewiki_height`]. Elle se distingue de *R. canina* par ses folioles pubescentes dessous [`if_leaf`].
- **Floraison** : juin [`if_flowering`, `dewiki_flowering`]. Fleurs de 4-5 cm [`dewiki_flower_diameter`].
- **Fruit** : 1,5-2 cm, orange-rouge [`dewiki_hip_length`]. 2n = 35 [`if_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Rosa majalis* Herrm. : rosier de mai, rosier cannelle (sect. *Cinnamomeae*)
- **Forme** : 1-1,5 m, jusqu'à 2 m [`if_height`] ; écorce brun cannelle. Elle forme des **colonies denses** par stolons [`dewiki_clonal`].
- **Habitat** : buissons, rocailles, vires rocheuses ; eurosibérienne [`if_habitat`].
- **Floraison** : précoce, surtout en mai [`dewiki_flowering`] ; mai-juillet [`if_flowering`]. Fleurs solitaires rose vif de 3-4 cm [`if_flower_diameter`] (environ 5 cm [`dewiki_flower_diameter`]). Elles n'offrent que du pollen, sans nectar ; la plante est **auto-incompatible** [`dewiki_self_incompatibility`].
- **Fruit** : 1-1,5 cm [`dewiki_hip_diameter`]. **Diploïde**, 2n = 14 [`if_2n`].
- **Sol** : pH 4,5-7,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

## Les sauges

Elles partagent des traits communs. La tige est **carrée**, les feuilles **opposées décussées** [`salvia_pratensis:pladias_phyllotaxis`]. Les fleurs sont en **verticillastres**, de faux verticilles groupés en pseudo-épis [`salvia_pratensis:pladias_inflorescence`]. La corolle est **zygomorphe bilabiée**. Il n'y a que **2 étamines**, chez toutes les espèces de *Salvia* [`salvia_pratensis:if_stamens`]. Le fruit est un **tétrakène** : 4 nucules au fond du calice.

Le **levier staminal** est l'emblème du genre. Chaque étamine porte un connectif allongé en bascule ; l'insecte qui pousse la branche inférieure fait s'abattre l'anthère fertile sur son dos [`salvia_pratensis:dewiki_lever`]. Ce mécanisme est **réversible** : il favorise la dispersion du pollen (Zhang, Claßen-Bockhoff et al. 2011, *Ann. Bot.* 107 : 621-628, résumé lu, sur une espèce asiatique). Il est apparu **au moins trois fois** dans le genre (Walker & Sytsma 2007, résumé lu). Il n'est **confirmé pour une espèce que là où une source le dit** : *S. pratensis*, *S. glutinosa*, *S. sclarea*, *S. nemorosa*. Pour le romarin, aucune source lue ne le décrit : ne pas le supposer.

### *Salvia pratensis* L. : sauge des prés
- **Forme** : hémicryptophyte vivace [`if_life_form`], herbe polycarpique non clonale [`pladias_growth_form`]. Rosette, puis hampe florale de 30-60 cm [`if_height`]. Sa racine pivotante ligneuse fait 0,5-0,8 m [`dewiki_taproot`] ou dépasse 1 m [`dewiki_taproot_deep`] : deux phrases du même article se contredisent. Les pousses fleurissent et meurent dans l'année [`pladias_shoot_cyclicity`].
- **Habitat** : prairies sèches, talus, sur calcaire [`if_habitat`] ; jusqu'à 1920 m [`dewiki_altitude`].
- **Floraison** : mai-août [`if_flowering`]. Corolle **bleu violacé**, rarement rose, de 2-2,5 cm, à lèvre supérieure en faucille [`if_corolla`]. Elle compte 6 à 12 verticillastres [`dewiki_verticillasters`] de 4 à 6 fleurs [`enwiki_flowers_per_cluster`] sur 10-30 cm [`dewiki_inflorescence_length`].
- **Fruit** : nucules d'environ 2 mm [`dewiki_nutlet`]. 2n = 18 [`if_2n`].
- **Pour le joueur** : c'est le **levier de référence**, actionné surtout par les bourdons [`dewiki_lever`]. Certains pieds portent des fleurs femelles, aux étamines réduites.
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia officinalis* L. : sauge officinale
- **Forme** : **chaméphyte**, sous-arbrisseau [`if_life_form`, `pladias_growth_form`]. Seule *Salvia* suisse à tige ligneuse à la base [`if_woody_base`]. Les pousses herbacées sèchent chaque année [`itwiki_life_form`]. Persistante [`enwiki_leaf_habit`]. Hauteur 50-100 cm [`if_height`], jusqu'à 80 cm [`dewiki_height`].
- **Habitat** : prés secs, rocailles ; Europe du Sud [`if_habitat`] ; jusqu'à 2000 m à Grenade [`dewiki_altitude`].
- **Floraison** : mai-juillet [`if_flowering`, `dewiki_flowering`], mars-mai en Italie [`itwiki_flowering`]. 2 à 10 fleurs par verticillastre [`if_flowers_per_cluster`] ; corolle bleu violacé de 17-25 mm [`if_corolla`].
- **Fruit** : nucules noires de 2-3 mm [`dewiki_nutlet`]. 2n = 14 [`if_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia sclarea* L. : sauge sclarée, orvale
- **Forme** : hémicryptophyte **monocarpique** [`if_life_form`] ; **bisannuelle** à vivace courte [`dewiki_life_cycle`, `itwiki_life_form`]. Rosette de grandes feuilles, jusqu'à 15 cm de limbe [`if_leaf_length`]. La hampe fait 40-80 cm [`if_height`], 50-110 cm [`dewiki_height`]. La racine pivotante descend à 0,9-1,2 m la 1re année, à 1,3-1,5 m la 2e, en culture [`dewiki_taproot_y1`, `dewiki_taproot_y2`].
- **Habitat** : vignes, chemins, décombres ; méditerranéenne [`if_habitat`].
- **Floraison** : juin-juillet [`if_flowering`]. Verticillastres de 4-6 fleurs, avec de **grandes bractées lavées de violet rose** [`if_flowers_per_cluster`] ; lèvre supérieure lilas, lèvre inférieure jaune blanchâtre [`if_corolla`].
- **Pour le joueur** : ses pollinisateurs efficaces sont les **xylocopes** [`dewiki_pollination`]. La plante est autocompatible, et environ la moitié des graines vient de l'autofécondation.
- **Sol** : pH 4,5-7,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia glutinosa* L. : sauge glutineuse
- **Forme** : hémicryptophyte vivace [`if_life_form`] de 40-100 cm [`if_height`]. Plante d'**ombre** : Landolt L 2 [`if_light_landolt`], Ellenberg L 4 [`pladias_light_ellenberg`].
- **Habitat** : forêts, buissons, mégaphorbiaies [`if_habitat`].
- **Floraison** : **juillet-septembre** [`if_flowering`, `dewiki_flowering`]. Grande corolle **jaune** de 3-4,5 cm [`if_corolla`], ponctuée de brun rouge.
- **Pour le joueur** : la plante est collante. Les bourdons la pollinisent par le levier ; certaines abeilles volent le nectar par le côté [`dewiki_lever`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia verbenaca* L. : sauge fausse-verveine
- **Forme** : hémicryptophyte vivace [`if_life_form`] de 20-60 cm [`if_height`], à rosette.
- **Floraison** : mai-août [`if_flowering`], mai-septembre [`dewiki_flowering`]. Petite corolle lilas de 6-10 mm [`if_corolla`]. À l'automne, elle forme des fleurs plus petites qui s'**autopollinisent** (cléistogamie) [`dewiki_cleistogamy`]. Graines mûres de juillet à octobre [`enwiki_seed_ripening`].
- **Caryologie** : 2n = 42 [`if_2n`], jusqu'à 64 selon les cytotypes [`dewiki_2n`].
- **Sol** : pH 4,5-7,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia nemorosa* L. : sauge des bois
- **Forme** : hémicryptophyte vivace, 30-50 cm [`dewiki_height`].
- **Floraison** : juin-juillet [`pladias_flowering`], juin-septembre en Autriche [`dewiki_flowering_at`]. Corolle lilas-bleu de 10-15 mm [`dewiki_corolla`]. Levier présent [`dewiki_lever`].
- **Pour le joueur** : elle **refleurit si l'on coupe les hampes fanées** [`frwiki_rebloom`]. C'est un cas de remontance provoquée par la taille.
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia verticillata* L. : sauge verticillée
- **Forme** : hémicryptophyte vivace [`if_life_form`] de 30-60 cm [`if_height`]. Les feuilles basales sont sèches à la floraison [`if_basal_leaves`].
- **Floraison** : juin-septembre [`if_flowering`]. Les verticillastres sont **très fournis**, 15-30 fleurs [`if_flowers_per_cluster`] ; corolle violet clair de 10-15 mm [`if_corolla`].
- **Habitat** : prés secs, talus, voies ferrées ; jusqu'à 2380 m au Caucase [`dewiki_altitude`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia rosmarinus* Spenn. : romarin
- **Forme** : nanophanérophyte [`if_life_form`] **persistant**, de 50-150 cm [`if_height`], 0,5-2 m [`dewiki_height`] ou 50-300 cm [`itwiki_height`]. Feuilles linéaires, révolutées [`if_leaf_length`]. Un pied peut vivre 35 ans [`enwiki_longevity`].
- **Habitat** : garrigues, broussailles sèches ; du littoral à 1500 m en Espagne [`eswiki_altitude`].
- **Floraison** : mars-octobre [`if_flowering`, `itwiki_flowering`], surtout mars-avril [`dewiki_flowering_main`]. En Espagne, **deux floraisons**, au printemps et à l'automne [`eswiki_flushes`] ; fleurs possibles de février à décembre [`enwiki_out_of_season`]. Grappes axillaires de 5-10 fleurs [`if_flowers_per_cluster`], corolle bleu clair d'environ 1 cm [`if_corolla`].
- **Fruit** : nucules de 1,5-2 mm, dispersées par les fourmis [`dewiki_nutlet`]. 2n = 24 [`if_2n`].
- **Sol** : pH 5,5-8,5, classe de réaction de Landolt [`if_soil_ph`]. C'est la plage de la classe, pas une mesure.

### *Salvia aethiopis* L. : sauge d'Éthiopie
- **Forme** : les sources divergent. Pladias en fait une vivace **monocarpique** [`pladias_growth_form`] ; Wikipédia allemand, une bisannuelle ou pluriannuelle **polycarpique** (« pollakanth ») [`dewiki_life_cycle`]. Grande rosette laineuse aux feuilles de 10-25 cm [`dewiki_leaf_length`]. Hampe de 25-60 cm [`dewiki_height`] ; inflorescence en candélabre jusqu'à 45 cm [`dewiki_inflorescence_length`].
- **Floraison** : mai-juin [`pladias_flowering`, `itwiki_flowering`]. Fleurs **blanches** [`pladias_flower_colour`] de 14-20 mm [`dewiki_flower_length`]. Plein soleil (Ellenberg L 9 [`pladias_light_ellenberg`]).
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia argentea* L. : sauge argentée
- **Forme** : bisannuelle ou vivace [`dewiki_life_cycle`] : une rosette la 1re année, la floraison la 2e [`frwiki_life_cycle`]. Rosette **argentée** d'environ 1 m de large [`enwiki_rosette`], feuilles de 20-30 cm [`enwiki_leaf_length`]. Hampes de 35-100 cm [`dewiki_height`].
- **Floraison** : juin-juillet [`dewiki_flowering`] ; verticilles de 6-10 fleurs [`dewiki_flowers_per_cluster`], corolle de 17-26 mm [`dewiki_corolla`], blanche teintée de jaune ou de rose [`enwiki_stalk_height`].
- **Limite** : Wikipédia seule.
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia lavandulifolia* Vahl : sauge d'Espagne
- **Forme** : sous-arbrisseau [`dewiki_growth_form`] de 30-100 cm [`dewiki_height`] ou de 30-50 cm [`eswiki_height`] ; persistant, gris blanchâtre [`enwiki_leaf_habit`].
- **Habitat** : rocailles montagnardes du centre et de l'est de l'Espagne et du sud de la France [`dewiki_habitat`].
- **Floraison** : environ un mois, de la fin du printemps au début de l'été [`enwiki_flowering_duration`]. Verticillastres de 6-8 fleurs [`dewiki_flowers_per_cluster`], corolle bleu violet clair de 20-25 mm [`dewiki_corolla`].
- **Limite** : Wikipédia seule, 8 entrées.
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia fruticosa* Mill. : sauge de Grèce, sauge trilobée
- **Forme** : arbrisseau persistant de 0,6 m [`enwiki_height`], jusqu'à 2 m [`frwiki_height`].
- **Aire** : Méditerranée orientale ; jusqu'à 1350 m [`frwiki_altitude`].
- **Floraison** : mars-juin [`dewiki_flowering`]. Verticillastres de 2-6 fleurs [`dewiki_flowers_per_cluster`] ; corolle bleu violet à rose de 16-25 mm [`dewiki_corolla`], ou d'environ 1,3 cm [`enwiki_corolla`].
- **Pour le joueur** : des **galles laineuses** d'environ 2,5 cm, les « pommes de sauge » [`dewiki_galls`].
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

### *Salvia austriaca* Jacq. : sauge d'Autriche
- **Forme** : hémicryptophyte vivace [`pladias_life_form`] à **rosette plaquée au sol** [`dewiki_rosette`], hampe de 60-80 cm [`dewiki_height`].
- **Floraison** : mai-juin [`pladias_flowering`], mai-septembre [`dewiki_flowering`]. Corolle **blanc jaunâtre** de 15-20 mm [`dewiki_corolla`]. Steppes : plein soleil, sol très sec (Ellenberg L 9, F 2 [`pladias_light_ellenberg`, `pladias_moisture_ellenberg`]).
- **Sol** : aucune valeur de réaction lue ; voir l'habitat.
- **Longévité** : non trouvée, ni pour le pied ni pour une tige.

## Ce qui manque partout (à chercher ensuite)

- **Durée de vie d'une tige de rosier** et nombre de tiges d'une souche : aucune source lue. Les monographies d'écologie (Biological Flora of the British Isles) ou les études de démographie des haies sont les pistes.
- **Biomasse, diamètre des tiges, nombre de fleurs par pied** : non trouvés.
- **Phénologie mesurée** (séries datées, sommes de températures) : seules des périodes en mois. Pistes : PEP725, Observatoire des saisons, le réseau phénologique allemand (DWD).
- **Flora iberica** pour *R. sempervirens*, *S. lavandulifolia*, *S. argentea* et le romarin ; **Flora of Great Britain and Ireland** pour les roses britanniques (*R. agrestis*, *R. micrantha*, *R. sherardii*).
