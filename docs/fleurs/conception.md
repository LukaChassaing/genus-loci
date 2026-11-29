# Arc « fleurs, arbustes, arbrisseaux, buissons » : conception

Date : 2026-11-29. Demande du propriétaire du même jour : ouvrir l'arc des fleurs et des arbustes par la flore d'Europe, en commençant par **les roses (*Rosa*) et les sauges (*Salvia*, romarin compris)**, avec beaucoup d'espèces. L'arc a deux buts : **éprouver la généralité du moteur** et offrir un **contenu très graphique**. Les exotiques viendront plus tard, dans une serre.

Documents liés :
- `docs/fleurs/especes.md` : 14 roses et 13 sauges, fiches sourcées ;
- `data/validation/rosa_*.ron`, `salvia_*.ron` : 27 fichiers, 641 entrées ;
- `data/validation/FORMAT.md` : observables et unités nouveaux.

Ce document ne modifie aucun code. Il dit ce que le moteur sait faire, ce qui lui manque, et dans quel ordre l'ajouter sans changer un seul des 22 arbres.

**Statut des références.** Chaque référence porte son niveau de lecture, comme dans `docs/sources.md` :
- **lu** : le texte a été lu ;
- **résumé lu** : seul le résumé a été lu ;
- **cité, non lu** : référence classique que je n'ai pas pu ouvrir ; je la donne pour le vocabulaire, sans chiffre.

Les chiffres botaniques de ce document renvoient aux entrées des fichiers de validation, citées sous la forme `[fichier:id]`.

---

## 1. Ce que le moteur fait aujourd'hui, vu depuis un rosier ou une sauge

Lecture du code (`genome.rs`, `growth.rs`, `phenology.rs`, `sim.rs`, `vitality.rs`, `pruning.rs`, `save.rs`, `crates/dendro-validate`) :

| Mécanisme existant | Où | Utile pour l'arc | Limite pour l'arc |
|---|---|---|---|
| Croissance par bourgeons et lumière (Palubicki et al. 2009), dominance apicale jeune puis adulte, consignes d'angle | `growth.rs` | Port arqué, buisson décurrent, plagiotropie | **Un seul axe d'ordre 0** (le tronc) ; aucune tige née de la base hors taille |
| Rejets de souche à la mort du tronc (`stump_sprouting`, `root_suckering`) | `vitality.rs::trunk_dies`, `pruning.rs` | Renouvellement d'une tige morte | Seulement **après** la mort du tronc ou un recépage ; les drageons ne sont pas placés à distance (`pruning.rs`, commentaire « not placed away from the stump ») |
| Vieillissement émergent (coût d'entretien ρ, réserves, descente de cime) | `vitality.rs` | Mort d'une tige âgée de rosier | Bilan de **tout l'arbre** : pas de démographie de tiges, pas de genet distinct de la tige |
| Phénologie froid-chaleur (Cannell & Smith 1983), floraison par somme de températures (`bloom_gdd`), gel des fleurs | `phenology.rs` | Date de floraison des roses (mai-juillet) | La floraison ne peut **commencer qu'entre les jours 40 et 200** et elle est forcée au jour 170. Elle a lieu **une fois par an**, avec une remise à zéro au jour 0. Les sauges d'été et d'automne sont donc impossibles : *S. glutinosa* fleurit en juillet-septembre [`salvia_glutinosa:if_flowering`], le romarin de mars à octobre [`salvia_rosmarinus:if_flowering`]. |
| Fruits : stades, couleur, persistance, masting (`crop_interval_years`) | `phenology.rs::Reproduction` | Cynorrhodons rouges en automne | **Tout est effacé le 31 décembre** : impossible de garder sur l'arbuste en hiver un cynorrhodon qui y reste jusqu'au printemps [`rosa_canina:dewiki_fruit_winter`]. `FruitKind` n'a ni cynorrhodon ni tétrakène. |
| Dessin des fleurs : cartes de 3 plans par bouquet, une texture générique de fleurs à 5 pétales teintée par la couleur des sommets, budget de 30 000 triangles | `sim.rs::flower_mesh`, `godot/scripts/proc_textures.gd` | Fleurs d'églantier vues de loin | Aucune forme de fleur par espèce : pas de zygomorphie, d'inflorescence ni d'ouverture fleur par fleur. Les fleurs sont exclues de l'axe d'ordre 0 (`n.order == 0`), donc **une hampe de sauge ne peut pas fleurir**. |
| Feuilles : phyllotaxie par angle de divergence, une feuille par nœud | `growth.rs` (`phyllotaxis_deg`) | Feuilles alternes des roses | Pas de feuilles **opposées décussées** : l'érable et le frêne sont approchés par une divergence de 90° |
| Cernes, croissance secondaire (loi de Pressler) | `growth.rs`, `rings.rs` | Tiges ligneuses (roses, romarin, sauge officinale) | Toujours présents : une herbacée n'a pas de cernes |
| Taille : coupes, plaies, CODIT, recépage, mesures | `pruning.rs` | Taille des rosiers, rabattage des sauges | Aucune réponse « refleurir après coupe » [`salvia_nemorosa:frwiki_rebloom`] |
| Banc : durée = 1,4 × `typical_lifespan_years`, arrondie à 50 ans, bornée à 100-400 ans | `dendro-validate/src/main.rs` | | Durée absurde pour une bisannuelle ou une tige de 10 ans |
| Catégories du menu : `Broadleaf`, `FruitTree`, `Conifer` | `genome.rs` | | Pas d'« Arbustes » ni de « Fleurs » |
| Hachage d'état : `Debug` de `shoots.nodes`, `roots`, `rings`, `prune`, `phen`, `vit`, `wind` | `save.rs::hash_settled` | | **Tout champ ajouté à `Node` ou à ces structures change le hachage des 22 arbres**, même s'il est neutre (voir §4.4) |

Conclusion : l'architecture par bourgeons et la phénologie sont génériques et serviront telles quelles. Il manque trois choses :
1. **plusieurs tiges** par individu ;
2. une **pérennation** autre que celle d'un arbre (parties aériennes qui meurent, rosette, monocarpie) ;
3. une **floraison décrite par l'architecture** : inflorescence, position, ouverture fleur par fleur, fenêtre saisonnière libre, remontance.

---

## 2. Formes de croissance

### 2.1 Vocabulaire et sources

- **Raunkiær, C. 1934.** *The life forms of plants and statistical plant geography.* Clarendon Press, Oxford (**cité, non lu**). La classification repose sur la **position des bourgeons de rénovation pendant la mauvaise saison**. Je l'emploie telle que la reprennent Info Flora (« Type écologique ») et Pladias (« Life form »), deux bases lues, ainsi que Pignatti via Wikipédia italien. Les catégories de l'arc :
  - **nanophanérophyte** : bourgeons à 0,3-2 m (définition de Pignatti reprise par `it.wikipedia`, lue : « gemme svernanti poste tra i 30 cm e i 2 metri ») ;
  - **chaméphyte** : bourgeons à 2-30 cm du sol ; les parties herbacées sèchent chaque année [`salvia_officinalis:itwiki_life_form`] ;
  - **hémicryptophyte** : bourgeons au ras du sol ;
  - **thérophyte** : passe la mauvaise saison en graine (annuelle).
- **Hallé F., Oldeman R.A.A. & Tomlinson P.B. 1978.** *Tropical trees and forests: an architectural analysis.* Springer (**cité, non lu**, déjà cité dans `growth.rs`) : modèles architecturaux et réitération.
- **Barthélémy D. & Caraglio Y. 2007.** Plant architecture: a dynamic, multilevel and comprehensive approach to plant form, structure and ontogeny. *Annals of Botany* 99 : 375-407, doi:10.1093/aob/mcl260 (**lu en partie**, texte PMC : ramification acrotone, mésotone et basitone, monopode et sympode, modèles). Trois notions servent ici :
  - la **basitonie** : « privileged development of lateral axes in the basal part of a vertical stem », valable au niveau de la plante entière, avec l'exemple d'un arbuste, comme à celui de l'unité de croissance ;
  - la ramification **sympodiale** : des axes relaient un apex mort, avorté ou transformé (en inflorescence, par exemple) ;
  - les **23 modèles architecturaux**, qui s'appliquent aux arbres comme aux herbacées.
- **Walker J.B. & Sytsma K.J. 2007.** Staminal evolution in the genus *Salvia*. *Ann. Bot.* 100 : 375-391 (**résumé lu**).

### 2.2 Le grain des quantités

Un arbre se décrit par une tige : hauteur, DBH, longévité. Un arbuste se décrit par une **population de tiges** portée par un **genet** (l'individu génétique). Les quantités à simuler et à valider :

| Quantité | Unité | Échelle | Exemple publié | Ce que le moteur a |
|---|---|---|---|---|
| Hauteur du pied | m | genet | 2-3 m, rarement 4 m [`rosa_canina:dewiki_height`] | `height_m` (plus haut nœud) |
| Hauteur de la hampe florale | m | pousse annuelle | 30-60 cm [`salvia_pratensis:if_height`] | idem, à condition que la hampe soit un axe |
| Nombre de tiges vivantes | – | genet | **non trouvé** pour les roses (`stems_per_stool` existe pour le noisetier) | 1 |
| Longueur de la pousse basale de l'année | cm | tige | plus de 2 m la première année [`rosa_canina:dewiki_shoot_first_year`] | `max_shoot_length_m` (plafond par pousse) |
| Diamètre basal d'une tige | mm | tige | **non trouvé** | DBH à 1,3 m : faux pour un arbuste. Observable à créer : `stem_basal_diameter_mm` à 10 cm du sol |
| Durée de vie d'une tige | ans | tige | **non trouvé** pour les roses ; noisetier : 60-90 ans pour un brin (`corylus_avellana.ron`) | âge de mort du tronc |
| Durée de vie du genet | ans | genet | jusqu'à 300 ans [`rosa_canina:dewiki_longevity`] ; 35 ans pour un romarin [`salvia_rosmarinus:enwiki_longevity`] | idem (confusion des deux) |
| Biomasse aérienne | kg | genet | **non trouvé** | volume de bois × densité (`wood_volume`) |
| Extension clonale | m | genet | stolons de plusieurs mètres [`rosa_spinosissima:dewiki_clonal`] | aucune |
| Profondeur racinaire | m | genet | pivot de 0,5-0,8 m ou de plus de 1 m [`salvia_pratensis:dewiki_taproot`, `dewiki_taproot_deep`] ; 1,3-1,5 m la 2e année [`salvia_sclarea:dewiki_taproot_y2`] | `root_depth_m` (validé pour les arbres) |

### 2.3 Les cinq formes, une par une

#### A. Arbuste multicaule basitone : *R. canina*, *R. rubiginosa*, *R. corymbifera*, *R. tomentosa*, *R. agrestis*, *R. glauca*
- **Biologie.** De longues pousses partent chaque année de la base (basitonie, Barthélémy & Caraglio 2007). Elles sont simples la première année ; elles se ramifient et fleurissent les années suivantes, puis s'arquent. Les vieilles tiges meurent et sont remplacées. Des drageons et des stolons étendent la touffe [`rosa_canina:dewiki_clonal`]. **La durée de vie d'une tige n'a pas de source lue : c'est le premier manque à combler.**
- **Ce que le moteur sait faire.**
  - Une tige arquée, par une dominance apicale faible et des consignes d'angle.
  - La pousse vigoureuse d'un bourgeon latent après coupe (`sprout_vigour`).
  - Le recépage, la mort d'une tige par le bilan ρ, puis le rejet de la souche.
- **Ce qui manque.**
  1. Un **genet à N tiges** : plusieurs axes d'ordre 0 sur un même collet, en compétition pour la lumière dans la même grille de voxels. C'est l'équivalent d'une parcelle de M5, mais sur un seul système racinaire.
  2. Une **rénovation basitone** : chaque année, des bourgeons du collet débourrent sans coupe, avec une probabilité qui monte quand les tiges en place vieillissent ou s'ombragent.
  3. Une **vitalité par tige** : le bilan ρ de `vitality.rs` calculé par sous-arbre d'ordre 0, avec des réserves partagées par le genet. La tige meurt quand son bilan est négatif ; le genet meurt quand toutes ses tiges et ses bourgeons de collet sont épuisés.
  4. Des **drageons placés à distance** (`sucker_distance_m`, déjà un observable du merisier), dans un flux aléatoire propre.

#### B. Sous-arbrisseau (chaméphyte) : *S. officinalis*, *S. lavandulifolia*, *R. spinosissima* (en partie, [`rosa_spinosissima:if_life_form`])
- **Biologie.** La base est ligneuse et pérenne. Les pousses herbacées de l'année meurent en hiver au-dessus des bourgeons de rénovation, qui restent à 2-30 cm du sol [`salvia_officinalis:itwiki_life_form`].
- **Ce que le moteur sait faire.** La base ligneuse, les cernes et la persistance des feuilles (`deciduous: false`, `leaf_longevity_years`).
- **Ce qui manque.**
  - Une **mort hivernale des pousses** au-dessus d'une hauteur de bourgeons, ou des pousses d'ordre ≥ k nées dans l'année. Elle se déclencherait sur un seuil de gel ou sur la phénologie, et laisserait du bois mort à rabattre au printemps (lien avec la taille).
  - Une **lignification partielle** : seule la base forme des cernes.

#### C. Vivace herbacée (hémicryptophyte) : *S. pratensis*, *S. nemorosa*, *S. verticillata*, *S. glutinosa*, *S. verbenaca*, *S. austriaca*
- **Biologie.** Une rosette de feuilles basales opposées (« opposite, rosulate » [`salvia_pratensis:pladias_phyllotaxis`]) et une souche pérenne : un **pléiocorme** à pivot [`salvia_pratensis:pladias_clonal`]. Chaque année, une **hampe florale** monte, fleurit et meurt : les pousses sont monocycliques [`salvia_pratensis:pladias_shoot_cyclicity`]. Il n'y a pas de croissance secondaire mesurable dans la hampe.
- **Ce que le moteur sait faire.** La phénologie et le sol (bilan BILJOU, racines). L'axe d'ordre 0 peut tenir lieu de hampe.
- **Ce qui manque.**
  - La **rosette** : entre-nœuds quasi nuls, feuilles plaquées au sol [`salvia_austriaca:dewiki_rosette`].
  - La **montaison** (« bolting ») : allongement rapide de la hampe à une date phénologique.
  - La **mort annuelle de la partie aérienne** : la souche reste, avec ses réserves, et rejette au printemps par les bourgeons du collet. C'est la rénovation basitone de la forme A, au pas d'un an.
  - Un **bloc de croissance secondaire facultatif** (`secondary_growth: false`), qui supprime les cernes et la mécanique du bois.
  - **Des fleurs sur l'axe d'ordre 0**.
  - Il faut aussi des **feuilles opposées décussées** et une **tige carrée** pour toutes les Lamiacées.

#### D. Bisannuelle, monocarpique et annuelle : *S. sclarea*, *S. aethiopis*, *S. argentea*
- **Biologie.**
  - *S. sclarea* est notée hémicryptophyte monocarpique [`salvia_sclarea:if_life_form`], bisannuelle à vivace [`salvia_sclarea:dewiki_life_cycle`].
  - *S. argentea* forme une rosette la 1re année et fleurit la 2e [`salvia_argentea:frwiki_life_cycle`].
  - *S. aethiopis* est une vivace monocarpique pour Pladias [`salvia_aethiopis:pladias_growth_form`], mais une bisannuelle ou pluriannuelle polycarpique pour Wikipédia allemand [`salvia_aethiopis:dewiki_life_cycle`] : les sources divergent.
  - Le pied **meurt après avoir fructifié**. Aucune espèce de la liste n'est une vraie annuelle (thérophyte) ; une annuelle est le cas limite à âge de floraison 0.
- **Ce qui manque.**
  - Un **cycle de vie** : polycarpique (défaut), monocarpique (mort après la première fructification) ou annuel.
  - Une **condition de montaison** : âge minimal, taille minimale de la rosette ou besoin de froid (vernalisation). On peut réutiliser le compteur de jours froids de `phenology.rs`, mais aucune valeur de vernalisation n'a été lue.
  - Une **durée du banc** propre aux plantes courtes (quelques années, beaucoup de graines).

#### E. Liane ou sarmenteux sans support : *R. arvensis*, *R. sempervirens*, *R. pendulina* (en partie)
- **Biologie.**
  - *R. arvensis* est nanophanérophyte et liane [`rosa_arvensis:if_life_form`]. Elle rampe ou grimpe, atteint 1 m sans appui [`rosa_arvensis:if_height`], court sur plusieurs mètres et ses rameaux au sol s'enracinent [`rosa_arvensis:dewiki_habit`].
  - *R. sempervirens* forme un buisson de 1,5 m ou grimpe jusqu'à 3,5-5 m [`rosa_sempervirens:enwiki_height_climbing`, `eswiki_height`].
- **Ce que le moteur sait faire.** Une gravitropie faible et un affaissement des branches lourdes (`sag_*`), plafonnés aujourd'hui à 8° au total. La mécanique (`mechanics.rs`) calcule déjà un flambement de type Greenhill.
- **Ce qui manque.**
  - Un **port non autoporteur** : au-delà d'une longueur critique, que la mécanique sait calculer à partir de la rigidité de la tige, l'axe s'incline jusqu'au sol puis continue en rampant.
  - Le **marcottage** (rameau au sol → racines → nouvelle tige du même genet).
  - Le **support** (haie, arbre) est hors périmètre pour l'instant, faute d'un monde à plusieurs plantes (M5). En attendant, une « grimpante » sans support est une plante rampante. Le port grimpant des articles (3,5-5 m) n'est pas comparable et doit être marqué ainsi au banc.

---

## 3. Floraison et organes reproducteurs

C'est le cœur visuel de l'arc. Tout est décrit par des **traits génériques** : aucune ligne de code ne dit « rose » ou « sauge ».

### 3.1 Les traits, leur unité et leur usage par le moteur

| Trait | Définition | Unité ou type | Consommé par | Rose / sauge (exemples sourcés) |
|---|---|---|---|---|
| `inflorescence` | Arrangement des fleurs sur l'axe florifère | énum. `Cluster` (défaut, l'actuel), `Solitary`, `Corymb`, `Raceme`, `Spike`, `Verticillaster`, `Panicle` | `floral.rs` (placement) ; rendu | fleur solitaire [`rosa_gallica:if_flower_diameter`], corymbe [`rosa_agrestis:pladias_inflorescence`] ; pseudo-épi de verticillastres [`salvia_pratensis:pladias_inflorescence`] |
| `flowers_per_node` | Fleurs par nœud (verticillastre = 2 cymes opposées) ou par corymbe | nombre (moyenne, écart) | `floral.rs` | 2 à 7 [`rosa_rubiginosa:enwiki_flowers_per_cluster`] ; 4-6 [`salvia_pratensis:enwiki_flowers_per_cluster`], 15-30 [`salvia_verticillata:if_flowers_per_cluster`] |
| `flowering_nodes` | Nombre de nœuds florifères d'une inflorescence | nombre | `floral.rs` | 6-12 verticillastres [`salvia_pratensis:dewiki_verticillasters`] |
| `inflorescence_length_cm` | Longueur de la partie florifère | cm | `floral.rs` (entre-nœuds floraux) | 10-30 cm [`salvia_pratensis:dewiki_inflorescence_length`] |
| `flower_position` | Fleurs terminales sur les pousses de l'année, ou latérales sur le bois de N ans | énum. `LateralOnOldWood` (défaut, l'actuel : `min_wood_age_years`), `TerminalOnCurrentShoot` | `floral.rs` ; autorise l'ordre 0 | sauges : terminal ; roses : latéral (**à sourcer**, aucune source lue ne le chiffre) |
| `flowering_sequence` | Ordre d'ouverture le long de l'inflorescence | énum. `Acropetal` (défaut), `Basipetal`, `Simultaneous` | `floral.rs` (stade par fleur) | ABOP §3.3 : « always acropetal » pour la grappe ouverte (**lu**) |
| `phyllotaxis_kind` | Feuilles et bourgeons par nœud et décussation | `leaves_per_node : u8` (défaut 1) ; avec 2 et `phyllotaxis_deg` = 90 : opposées décussées | `growth.rs` (bourgeons latéraux) ; rendu | alternes (roses, Pladias) ; opposées (toutes les sauges, Pladias) |
| `stem_section` | Section de la tige | énum. `Round` (défaut), `Square` | `mesh.rs` (rendu seul) | tige carrée des Lamiacées (**connaissance générale, à sourcer**) |
| `petal_count` | Nombre de pièces de la corolle | entier (défaut 5) | rendu | 5 chez *Rosa* [`rosa_canina:frwiki_flower_diameter`, note] |
| `symmetry` | Symétrie florale | énum. `Actinomorphic` (défaut), `Zygomorphic` | rendu (gabarit de fleur) | actinomorphe [`rosa_agrestis:pladias_*`] ; zygomorphe [`salvia_pratensis:pladias_*`] |
| `flower_size_cm` | Diamètre d'une fleur actinomorphe ou longueur de corolle d'une zygomorphe | cm | rendu ; banc (`flower_diameter_cm`, `corolla_length_mm`) | 5-7 cm [`rosa_gallica:if_flower_diameter`] ; 3-4,5 cm [`salvia_glutinosa:if_corolla`] |
| `lip_ratio`, `upper_lip_falcate` | Longueur de la lèvre supérieure sur la lèvre inférieure ; courbure en faucille 0-1 | rapport ; 0-1 | rendu | lèvre supérieure « courbée en faucille » [`salvia_pratensis:if_corolla`] ; lèvres de couleurs différentes [`salvia_sclarea:if_corolla`] |
| `staminal_lever` | Présence du levier staminal | booléen | rendu (animation de visite) ; texte pédagogique | confirmé pour 4 sauges (`staminal_lever` dans les fichiers) |
| `stamen_display` | Étamines visibles : couronne jaune des roses | 0-1 | rendu | « zahlreiche Staubblätter » : qualitatif |
| `flower_color`, `flower_color_secondary`, `color_jitter` | Couleur principale, couleur de la lèvre inférieure ou du centre, variation entre pieds | sRGB 0-1 ; écart en OKLCH (ΔL, ΔC, Δh en degrés) | rendu ; test de catégorie | lèvre supérieure lilas, lèvre inférieure jaune blanchâtre [`salvia_sclarea:if_corolla`] |
| `bract_display`, `bract_color` | Bractées colorées | 0-1 ; sRGB | rendu | bractées lavées de violet rose, 3-4 fois le calice [`salvia_sclarea:if_flowers_per_cluster`] |
| `bloom_gdd`, `bloom_duration_gdd` | existants | °C·jour | `phenology.rs` | à caler sur `flowering_doy` |
| `bloom_window_doy` | Fenêtre de début de floraison : aujourd'hui **codée en dur** 40..200, forcée au jour 170 | (début, fin, jour forcé) ; défaut (40, 200, 170) | `phenology.rs` | juillet-septembre [`salvia_glutinosa:if_flowering`] |
| `rebloom` | Nouvelles floraisons dans l'année : sur les pousses de reprise, ou après coupe des hampes | `bloom_flushes_max : u8` (défaut 1), `rebloom_after_cut : f32` (défaut 0) | `phenology.rs`, `pruning.rs` | 2 floraisons [`salvia_rosmarinus:eswiki_flushes`] ; reprise après rabattage [`salvia_nemorosa:frwiki_rebloom`] ; non remontant [`rosa_canina:dewiki_flushes`] |
| `fruit_kind` | existant ; ajouter `Hip` (cynorrhodon : hypanthe charnu, akènes) et `Nutlets` (tétrakène dans le calice persistant) | énum. | rendu | cynorrhodon de 1,5-2 cm [`rosa_canina:enwiki_hip_length`] ; nucules d'environ 2 mm [`salvia_pratensis:dewiki_nutlet`] |
| `fruit_overwinter` | Part des fruits gardés après le 31 décembre | 0-1 (défaut 0) | `phenology.rs` (le report remplace l'effacement) | jusqu'au printemps [`rosa_canina:dewiki_fruit_winter`] |
| `fruit_pendent` | Fruit pendant | 0-1 | rendu | [`rosa_pendulina:if_fruit`] |

**Remontance des roses.** La floraison continue des roses de jardin vient d'un rétrotransposon inséré dans **KSN**, un homologue de TFL1 qui réprime la floraison. Les roses sauvages, elles, ne fleurissent qu'au printemps (Iwata H. et al. 2012, *Plant J.* 69 : 116-125, doi:10.1111/j.1365-313X.2011.04776.x, **résumé lu**). Toutes les roses de la liste sont sauvages et non remontantes : `bloom_flushes_max = 1`. La remontance deviendra un **allèle** du futur laboratoire (M6), pas une espèce.

**Méiose canina.** Chez les *Caninae* pentaploïdes, 14 chromosomes forment des bivalents ; les 21 autres sont transmis par la mère [`rosa_canina:herklotz_canina_meiosis`]. Pour la croissance, ce n'est pas un trait du génome. C'est une **règle d'hérédité** du laboratoire (M6) : un croisement entre deux églantiers donnerait une descendance très proche de la mère. Je la note ici pour que le format du génome garde la ploïdie et la section (`ploidy`, `meiosis_kind : Regular | Canina`, défaut `Regular`, lus seulement par le laboratoire).

### 3.2 Couleur : espace et variation

- **Stockage** : triplet sRGB 0-1, comme `flower_color` aujourd'hui. Pas de nouvelle convention pour les 22 arbres.
- **Variation** : un tirage par pied, dans son propre flux aléatoire, en **OKLCH**, un espace perceptivement uniforme : de petits écarts de teinte et de chroma y restent naturels, là où une variation en RVB vire au gris. Valeurs de départ estimées (aucune source) : Δh ± 6°, ΔC ± 10 %, ΔL ± 5 %.
- **Validation** : les sources donnent des catégories (« rose pâle », « bleu violacé », « white, pink, violet » chez Pladias), jamais de spectre. Un test vérifie que la teinte de la couleur choisie tombe dans la catégorie de l'entrée `flower_colour`. Il ne vérifie pas une valeur.
- **Accessibilité** (roadmap §M7) : la couleur ne porte jamais seule une information. La catégorie de couleur figure en texte dans la fiche.

### 3.3 Phénologie de la floraison

- Le modèle existant (somme de températures, pénalité de froid) vaut pour une floraison de printemps et d'été. Les sources ne donnent que des **mois**, que nous avons convertis en jours (`flowering_doy`). Aucune somme de températures ni série datée n'a été lue. Le calage de `bloom_gdd` se fera sur ces plages, à Rennes, avec la mention `calibrated`.
- Durée : seule *S. lavandulifolia* a une durée publiée (environ un mois [`salvia_lavandulifolia:enwiki_flowering_duration`]). Pour les autres, la durée se lit dans la plage des mois.
- **Ouverture fleur par fleur** : chaque fleur a son propre stade (bouton, ouverte, fanée, fruit). Il est décalé le long de l'inflorescence selon `flowering_sequence`, comme dans les grappes de l'ABOP (§3.3, signal acropète). La densité globale actuelle (`flower_amount`) devient la moyenne de ces stades.

---

## 4. Traits de génome à ajouter

### 4.1 Règles

1. **Une espèce = un fichier RON.** Les traits sont des champs, jamais des noms d'espèce. Le motif grep de la CI (`.github/workflows`) reste vide.
2. **Chaque bloc nouveau porte `#[serde(default)]`** et une valeur par défaut qui **reproduit exactement** le comportement actuel. Les 22 fichiers RON ne changent pas.
3. **Chaque code nouveau ne tourne que si son trait n'est pas neutre** (`if habit.max_stems > 1 { … }`). Aucun calcul flottant d'un arbre ne change d'ordre.
4. **Aucun tirage aléatoire nouveau dans les flux existants.** Les nouveaux flux (`S_STEMS`, `S_SUCKER`, `S_FLORAL`, `S_COLOR`) ne sont consommés que si le trait est actif. C'est la méthode déjà employée pour `S_CROP`.
5. **Le hachage d'état** (`save.rs::hash_settled`) écrit le `Debug` de `shoots.nodes`, `roots`, `rings`, `prune`, `phen`, `vit` et `wind`. Ajouter un champ à `Node`, à `Phenology` ou à `Vitality` **change le hachage des 22 arbres**, même s'il vaut zéro. D'où deux règles :
   - le nouvel état vit dans des structures à part, `Option<StoolState>`, `Option<PerennationState>` et `FloralState`, hachées seulement quand elles sont `Some`, ou bien hors du hachage comme `repro` aujourd'hui ;
   - un champ ne peut être ajouté à `Node` que si son `Debug` est fait à la main, en sautant les valeurs neutres. C'est plus fragile ; à éviter.

### 4.2 Liste précise

**Bloc `habit` (nouveau, `HabitTraits`, `#[serde(default)]`)**

| Champ | Type | Unité | Défaut neutre (22 arbres) | Effet |
|---|---|---|---|---|
| `max_stems` | `u8` | tiges | 1 | tiges vivantes au plus sur le genet |
| `basal_shoot_rate` | `f32` | /an par place libre | 0 | probabilité de débourrement d'un bourgeon du collet sans coupe |
| `basal_shoot_vigour` | `f32` | × vigueur d'une pousse | 1 | vigueur d'une pousse basale (pousse de 2 m la première année) |
| `basal_renewal_light` | `f32` | lumière 0-1 | 0 | sous ce seuil de lumière moyenne d'une tige, la rénovation est favorisée |
| `sucker_rate`, `sucker_distance_m` | `f32` | /an ; m | 0 ; 0 | drageons sur racines traçantes, à distance |
| `layering` | `f32` | /an par m de rameau au sol | 0 | marcottage |
| `self_support` | `f32` | 0-1 | 1 | 1 = autoporteur ; < 1 : l'axe s'arque au-delà de la longueur critique de flambement × `self_support` |
| `life_cycle` | énum. | – | `Polycarpic` | `Monocarpic { min_age_years }`, `Annual` |
| `bolting_chill_days` | `f32` | jours ≤ 5 °C | 0 | besoin de froid avant la montaison |
| `rosette_internode_factor` | `f32` | × `internode_length_m` | 1 | entre-nœuds de la rosette avant montaison |
| `perennating_bud_height_m` | `Option<f32>` | m | `None` | au-dessus : pousses de l'année tuées en hiver (chaméphyte) ; 0 : toute la partie aérienne (hémicryptophyte) |
| `secondary_growth` | `bool` | – | `true` | `false` : ni cernes ni épaississement (herbacées) |
| `stem_section` | énum. | – | `Round` | `Square` (rendu) |
| `leaves_per_node` | `u8` | – | 1 | 2 : opposées (décussées si `phyllotaxis_deg` = 90) |

**Bloc `reproduction` (existant), champs ajoutés avec `#[serde(default)]`**

| Champ | Type | Unité | Défaut neutre | Effet |
|---|---|---|---|---|
| `bloom_window_doy` | `(u32, u32, u32)` | jours (0-based, comme le code) | `(40, 200, 170)` | fenêtre de début et jour forcé, aujourd'hui en dur |
| `bloom_flushes_max` | `u8` | – | 1 | floraisons par an |
| `rebloom_after_cut` | `f32` | 0-1 | 0 | une coupe de hampes fanées relance une floraison |
| `fruit_overwinter` | `f32` | 0-1 | 0 | fruits gardés après le 31 décembre |
| `fruit_kind` | énum. | – | inchangé | + `Hip`, `Nutlets` |
| `ploidy` | `u8` | x | 2 | informatif ; laboratoire |
| `meiosis_kind` | énum. | – | `Regular` | `Canina` (laboratoire seulement) |

**Bloc `floral` (nouveau, `FloralTraits`, `#[serde(default)]`)**

| Champ | Type | Unité | Défaut neutre | Effet |
|---|---|---|---|---|
| `inflorescence` | énum. | – | `Cluster` (= cartes actuelles) | voir §3.1 |
| `flowers_per_node` | `f32` | fleurs | 1 | |
| `flowering_nodes` | `f32` | nœuds | 1 | |
| `inflorescence_length_cm` | `f32` | cm | 0 | |
| `flower_position` | énum. | – | `LateralOnOldWood` | |
| `flowering_sequence` | énum. | – | `Simultaneous` (= aujourd'hui) | |
| `petal_count` | `u8` | – | 5 | |
| `symmetry` | énum. | – | `Actinomorphic` | |
| `flower_size_cm` | `f32` | cm | `flower_cluster_cm` / 3 (lu seulement si `inflorescence ≠ Cluster`) | |
| `petal_width_ratio`, `petal_notch`, `petal_cup` | `f32` | rapports, 0-1 | 1 ; 0 ; 0,3 | forme du pétale |
| `lip_ratio`, `upper_lip_falcate`, `lower_lip_lobes` | `f32`, `f32`, `u8` | – | 1 ; 0 ; 3 | gabarit zygomorphe |
| `stamen_display` | `f32` | 0-1 | 0 | |
| `staminal_lever` | `bool` | – | `false` | |
| `flower_color_secondary` | `[f32; 3]` | sRGB | = `flower_color` | |
| `color_jitter` | `[f32; 3]` | ΔL, ΔC, Δh(°) | `[0, 0, 0]` | |
| `bract_display`, `bract_color` | `f32`, `[f32; 3]` | | 0 ; vert | |
| `fruit_pendent` | `f32` | 0-1 | 0 | |

**`SpeciesCategory`** : + `Shrub` (« Arbustes et arbrisseaux ») et `Herb` (« Fleurs et herbacées »). Plus tard, `Greenhouse` (« Serre »). Le menu seul est touché.

### 4.3 Modules touchés et modules nouveaux

| Module | Changement | Actif seulement si… |
|---|---|---|
| `genome.rs` | blocs `habit`, `floral`, champs de `reproduction`, catégories | toujours (désérialisation) ; défauts neutres |
| `phenology.rs` | fenêtre de floraison lue dans le génome ; floraisons multiples ; report des fruits ; montaison | traits ≠ défaut |
| `growth.rs` | `leaves_per_node` ; axes d'ordre 0 multiples (index de racine par tige) ; rosette | `leaves_per_node > 1`, `max_stems > 1`, `rosette_internode_factor ≠ 1` |
| `vitality.rs` | ρ et mort par tige ; mort du genet ; mort monocarpique | `max_stems > 1`, `life_cycle ≠ Polycarpic` |
| `pruning.rs` | coupe d'une tige entière à la base ; rabattage des hampes et remontance ; drageons à distance (ferme l'écart connu du merisier) | traits ≠ défaut |
| `rings.rs`, `mechanics.rs` | sans objet si `secondary_growth = false` | idem |
| `mesh.rs` | section carrée ; fleurs en instances | `stem_section`, `inflorescence ≠ Cluster` |
| `save.rs` | hachage des nouveaux états seulement s'ils sont `Some` | |
| **`stems.rs`** (nouveau) | genet : registre des tiges, rénovation basitone, drageons, marcottage, port non autoporteur | `max_stems > 1` ou `layering`, `sucker_rate`, `self_support < 1` |
| **`perennation.rs`** (nouveau) | forme de vie : mort hivernale au-dessus des bourgeons, partie aérienne annuelle, rosette et montaison, cycle de vie | `perennating_bud_height_m`, `life_cycle` |
| **`floral.rs`** (nouveau) | inflorescences : position des fleurs sur les axes, stades fleur par fleur, instances pour le rendu | `inflorescence ≠ Cluster` |
| `dendro-validate` | durée du banc pour les plantes courtes (par exemple `typical_lifespan_years` < 20 → 5 × la durée de vie, au moins 5 ans) ; observables `stems_per_stool`, `stem_basal_diameter_mm`, `flowering_doy`, `flower_diameter_cm`, `corolla_length_mm`, `life_form_raunkiaer` (lecture du génome) | espèces nouvelles seulement |

### 4.4 Ce qui reste inchangé pour les arbres, et comment le prouver

- **Hachages identiques** : `cargo run -p dendro-core --release --example state_hash -- --years 100 --seed 42` avant et après chaque lot. Il donne deux hachages par espèce (sortie publique et état interne). Les 22 lignes doivent être **identiques au bit près**. Le résultat se garde dans la description du lot, comme pour la correction des flèches de résineux (« 16 espèces non verticillées : hachages identiques »).
- `cargo test` (tous les tests, dont `pilots`, `ageing`, `species_registry`, `determinism`), `cargo test --release -- --ignored` (performance : `performance_200_years` sans régression de plus de 20 %).
- Banc complet : `docs/validation/report.md` régénéré sans différence pour les 22 arbres.
- CI : motif grep anti-espèce.
- **Exception à décider** : *Acer pseudoplatanus* et *Fraxinus excelsior* ont des feuilles opposées, approchées par `phyllotaxis_deg: 90`. Leur passer `leaves_per_node: 2` serait plus juste, mais **changerait leurs hachages**. C'est une décision du propriétaire, dans un lot à part. Même question pour le noisetier en cépée (`corylus_avellana`), qui gagnerait au genet multicaule.

---

## 5. Rendu (Godot 4, machine cible Radeon HD 7950)

La carte cible est une HD 7950 : GCN 1.0, 3 Go, Vulkan par RADV. Le budget de la roadmap demande 60 images par seconde en vue libre. Le budget actuel des fleurs est de 30 000 triangles (`FLOWER_TRI_BUDGET`).

### 5.1 Principes

1. **Le cœur exporte des instances, pas des maillages.** Une nouvelle fonction `flower_instances()` renvoie, pour chaque fleur ou bouton : position, orientation (normale de l'axe, azimut de la phyllotaxie), stade 0-1, taille, variation de couleur et dégât de gel. `flower_mesh()` reste pour `inflorescence = Cluster` : les 22 arbres sont inchangés.
2. **Godot dessine une `MultiMeshInstance3D` par gabarit de fleur et par niveau de détail.** Les données par instance (`INSTANCE_CUSTOM`) portent le stade et la couleur. Le **shader** ouvre la fleur : il déplie les pétales autour de leur base en fonction du stade, puis les fait tomber. Rien n'est reconstruit sur le processeur d'un jour à l'autre ; seul le tampon d'instances change.
3. **La géométrie de la fleur est construite une fois par espèce**, à partir des traits (§3.1), à l'image des surfaces de pétales de l'ABOP (§5, pétales en carreaux bicubiques ou de Bézier, **lu**) :
   - **actinomorphe** (*Rosa*) : `petal_count` pétales disposés en cercle. Chaque pétale est une grille de 4 × 3 sommets, déformée par `petal_width_ratio`, `petal_notch` (échancrure) et `petal_cup` (creux). Au centre, un disque d'étamines (cylindres fins instanciés ou disque texturé, selon `stamen_display`) et un réceptacle qui deviendra le cynorrhodon ;
   - **zygomorphe bilabiée** (*Salvia*) : un tube, une lèvre supérieure en casque dont la courbure en faucille vient de `upper_lip_falcate`, une lèvre inférieure à `lower_lip_lobes` lobes, et un calice. Le levier se voit au survol : une animation de bascule de l'anthère sur une abeille de passage, en option pédagogique ;
   - **verticillastre** : les fleurs sont réparties par paires opposées de cymes à chaque nœud floral, l'âge croissant de haut en bas (séquence acropète) ; les bractées colorées sont dessinées si `bract_display > 0`.
4. **Niveaux de détail**, avec les plages de visibilité de Godot (`visibility_range_begin/end`, fondu) :
   - **LOD0** à moins de 4 m : fleur complète, 60 à 150 triangles (5 pétales de 12 triangles, cœur, calice) ;
   - **LOD1** de 4 à 15 m : imposteur en croix (2 quads), texture pré-rendue au chargement dans un `SubViewport` à partir du LOD0 de l'espèce ;
   - **LOD2** au-delà de 15 m : les cartes actuelles de bouquets ;
   - **LOD3** au-delà de 40 m : une simple teinte florale sur les cartes de feuillage, par la couleur des sommets.
5. **Budget** (estimé, à mesurer avec `DENDRO_BENCH`) : un églantier en pleine floraison peut porter des centaines de fleurs. Leur nombre réel n'a pas été trouvé ; il faut le chercher. Avec un plafond de 400 instances en LOD0 à 100 triangles, on obtient 40 000 triangles, à quoi s'ajoutent les imposteurs. Le **remplissage** coûte plus que les triangles sur GCN 1. Il faut donc :
   - des pétales **opaques**, sans tri de transparence ;
   - de l'`alpha scissor` seulement sur les bords échancrés ;
   - un éclairage de translucidité bon marché (« wrap lighting » plus une transmission arrière constante), pas une vraie diffusion sous la surface.
6. **Palettes** : les couleurs en sRGB et la variation en OKLCH sont calculées dans le cœur, pour rester déterministes. Le gel brunit les fleurs, comme aujourd'hui (`flower_color()`). Le brunissement des fleurs fanées et des fruits mûrs va du rouge vif au brun ; les valeurs sont estimées.
7. **Tige carrée** : il suffit de 4 côtés au lieu de 6 à 8 dans le générateur de tubes de `mesh.rs`, quand `stem_section = Square`. C'est moins cher que l'existant.

### 5.2 Références de modélisation procédurale

- **Prusinkiewicz P. & Lindenmayer A. 1990.** *The Algorithmic Beauty of Plants.* Springer (**lu en partie**, PDF d'algorithmicbotany.org). Le §3.3 décrit les inflorescences monopodiales, sympodiales et polypodiales, et la séquence de floraison acropète ou basipète d'une grappe ; la Figure 3.11 montre une Lamiacée à séquence basipète. Le chapitre 5 traite des pétales comme surfaces prédéfinies (carreaux bicubiques) et comme surfaces de développement.
- **Ijiri T., Owada S., Okabe M. & Igarashi T. 2005.** Floral diagrams and inflorescences: interactive flower modeling using botanical structural constraints. *ACM SIGGRAPH 2005 Papers*, p. 720-726, doi:10.1145/1186822.1073253 (**cité, non lu** ; métadonnées vérifiées sur Crossref). La fleur y est décrite par son **diagramme floral** (nombre et position des pièces) et l'inflorescence par des règles botaniques : c'est exactement le découpage des traits du §3.1.
- **Lintermann B. & Deussen O. 1999.** Interactive modeling of plants. *IEEE Computer Graphics and Applications* 19(1) : 56-65, doi:10.1109/38.736469 (**cité, non lu** ; métadonnées vérifiées sur Crossref). Modélisation par composants, l'approche du logiciel Xfrog.
- **Palubicki W. et al. 2009**, déjà au cœur de `growth.rs` : l'architecture par bourgeons s'applique aux arbustes sans changement de principe.

---

## 6. Planches et illustrations (Midjourney)

**Contradiction à trancher.** `docs/prompts-images.md` dit : « Les planches botaniques ne sont pas concernées : elles sont dessinées par le code ». La demande du propriétaire veut des planches Midjourney par espèce. Deux options :
- (a) les planches Midjourney sont des **illustrations de fiche**, à côté de la planche dessinée par le code, qui reste la référence ;
- (b) elles **remplacent** la planche par code pour ces espèces.

Je recommande (a) : la planche par code se dessine à partir des traits simulés, ce qui garantit l'accord entre le jeu et l'image.

**Existant.** Quatre fonds sont déjà déposés, non suivis par git, dans `godot/art/fleurs/` : `fleurs_haie_eglantiers`, `fleurs_garrigue_sauges`, `fleurs_prairie_calcaire` et `fleurs_serre` (`.webp`). Les prompts ci-dessous servent à les régénérer de façon homogène et à compléter la série.

**Règles reprises de la bible (`docs/jeu/conception.md` §5.2)** :
- jamais de texte ;
- **jamais le nom d'un artiste**, d'un studio ou d'une œuvre ;
- justesse botanique avant le spectaculaire : générer 3 ou 4 variantes et garder la plus juste.

Suffixes **NO** et **P16** de la bible.

### 6.1 Planches botaniques par espèce (format 2:3)

**Bloc B-PLANCHE** (à mettre en tête de chaque prompt) : `Scientific botanical plate, fine ink line and transparent watercolour washes on warm cream laid paper, a single specimen shown life-size and centred with generous margins, flowering shoot with leaves, a separate flower seen from the front and in side view, a fruit and a small longitudinal section, accurate proportions and venation, natural colours, soft even daylight, no shadows on the paper, no text, no labels, no numbers`, puis `--ar 2:3 --v 7 --style raw --stylize 60` et le suffixe **NO**.

Description propre à chaque espèce, tirée des fiches et des pages lues (`docs/fleurs/especes.md`, `data/validation/`). Les tailles, couleurs, nombres de fleurs et formes de fruit viennent des fichiers de validation. Les détails de forme (aiguillons, feuilles) viennent des descriptions lues, mais ne sont pas tous chiffrés en entrées :

| Espèce | Description botanique à coller après le bloc |
|---|---|
| *R. canina* | `arching thorny stem with hooked prickles, pinnate leaves of 5-7 glabrous toothed leaflets, single five-petalled pale pink flowers about 4 cm across with a ring of many yellow stamens, sepals pinnatifid and reflexed, a separate oval smooth bright red hip with fallen sepals` |
| *R. arvensis* | `long trailing green stems lying on the ground, small pinnate leaves, white five-petalled flowers 3-5 cm with styles fused into a protruding column, small dark red rounded hips` |
| *R. rubiginosa* | `dense stem with hooked prickles, small rounded leaflets covered with glands, bright pink flowers 2-3 cm in small clusters, scarlet oval hips crowned by erect sepals` |
| *R. spinosissima* | `low stem densely covered with straight unequal prickles and bristles, small leaves of 7-9 tiny leaflets, solitary creamy white flowers about 4 cm, globose glossy purple-black hip with persistent sepals` |
| *R. gallica* | `low suckering stem with mixed prickles and glandular bristles, leathery leaflets, a large solitary deep pink to crimson flower 5-7 cm on a long glandular stalk, a small globose brownish-red hip` |
| *R. tomentosa* | `flexuous stem with slightly curved prickles, soft grey-green downy leaflets, pale pink flowers about 4 cm, glandular pedicels longer than the hip` |
| *R. agrestis* | `loose arching stem, narrow wedge-based leaflets, white to pale pink flowers 2-4 cm on long glabrous pedicels, oblong red hips 1-1.5 cm` |
| *R. sempervirens* | `slender climbing stem, glossy dark evergreen leaflets, loose corymb of white flowers 3-5 cm with fused styles, small orange-red hips about 1 cm` |
| *R. micrantha* | `arching stem with hooked prickles, glandular rounded leaflets, small pale pink flowers up to 3 cm in clusters of 2-4, oval scarlet hips that soon lose their sepals` |
| *R. pendulina* | `almost thornless upper stem, leaves of 7-11 leaflets, solitary vivid carmine flowers about 4 cm, a separate elongated bottle-shaped red hip hanging downwards` |
| *R. glauca* | `purple stems, blue-grey leaflets flushed with purple and covered with bloom, vivid pink flowers 2-4 cm usually in threes, sepals longer than petals, small globose red hips` |
| *R. villosa* | `stiff straight stem, soft silky grey leaflets doubly toothed, pink flowers up to 5 cm, a large globose bright red hip up to 2.5 cm covered with soft glandular bristles and crowned by erect sepals` |
| *R. corymbifera* | `arching stem with hooked prickles, leaflets downy beneath, pale pink flowers 4-5 cm, oval orange-red hips 1.5-2 cm` |
| *R. majalis* | `slender cinnamon-brown stems with paired curved prickles, leaflets grey beneath, a solitary vivid pink flower 3-5 cm, a small globose red hip with persistent erect sepals` |
| *S. pratensis* | `square stem, basal rosette of wrinkled heart-shaped leaves with long petioles, a lax spike of whorls of 4-6 deep violet-blue two-lipped flowers 2-2.5 cm with a sickle-shaped hood and protruding forked style, a flower in side view showing the two lever stamens, four small dark nutlets in the calyx` |
| *S. officinalis* | `woody base, grey felted oblong wrinkled leaves in opposite pairs, short spike of violet-blue two-lipped flowers 2-2.5 cm with a nearly straight upper lip, purple-tinged calyx, four black nutlets` |
| *S. sclarea* | `large wrinkled hairy heart-shaped rosette leaves, tall glandular square stem, branched inflorescence of whorls with large pink-violet papery bracts longer than the calyx, flowers with lilac sickle-shaped upper lip and pale yellowish lower lip` |
| *S. glutinosa* | `sticky glandular square stem, opposite arrow-shaped pointed leaves with long petioles, few-flowered whorls of large pale yellow two-lipped flowers 3-4.5 cm with a sickle hood and reddish-brown spots on the lower lip` |
| *S. verbenaca* | `basal rosette of deeply lobed toothed wrinkled leaves, square stem, whorls of 6-10 small lilac two-lipped flowers 6-10 mm, white-hairy calyx` |
| *S. nemorosa* | `opposite narrow wrinkled crenate leaves, upright spikes of small lilac-blue flowers 10-15 mm` |
| *S. verticillata* | `opposite triangular heart-shaped leaves, widely spaced dense whorls of 15-30 small pale violet flowers 1-1.5 cm, violet calyces, flowers nodding after flowering` |
| *S. rosmarinus* | `woody evergreen shoot densely set with narrow linear leathery leaves rolled under at the margins, dark green above and white-felted beneath, short axillary clusters of pale blue two-lipped flowers about 1 cm with two long protruding stamens` |
| *S. aethiopis* | `large white-woolly basal rosette, a broad pyramidal candelabra-like branched inflorescence, whorls of white two-lipped flowers 1.4-2 cm, spiny-tipped bracts and woolly calyces` |
| *S. argentea* | `rosette of very large silvery-white silky woolly leaves, a separate branched candelabra flower stalk with whorls of white flowers tinged with pink or yellow` |
| *S. lavandulifolia* | `low woody sub-shrub, narrow grey-white lanceolate evergreen leaves, widely spaced whorls of 6-8 pale blue-violet flowers 2-2.5 cm, purple-tinged calyx` |
| *S. fruticosa* | `evergreen shrubby shoot with grey felted leaves, an upright spike of whorls of pink-lavender to blue-violet flowers in reddish hairy calyces, a woolly round gall about 2.5 cm on a twig` |
| *S. austriaca* | `rosette of broad wrinkled leaves pressed flat to the ground, a tall stalk with whorls of pale yellowish-white two-lipped flowers 1.5-2 cm` |

Contrôle à la réception : comparer chaque planche à sa fiche. Points à vérifier :
- 5 pétales et nombreuses étamines chez *Rosa* ;
- 2 étamines, lèvres, tige carrée et feuilles opposées chez *Salvia* ;
- couleur dans la catégorie publiée ;
- forme du fruit.

Une planche fausse est refusée, même belle.

### 6.2 Décors (16:9, bloc B-PAYSAGE de la bible, suffixes NO et P16)

Chaque décor garde une **zone vide**, au tiers central bas, où la plante simulée est incrustée (bible §5.2, règle 3).

| Fichier | Prompt (après B-PAYSAGE) |
|---|---|
| `fleurs_haie_eglantiers` (existe) | `An old bocage hedge bank in early June in western France, tangled wild dog roses in pale pink bloom arching over hawthorn and blackthorn, meadow grasses and ox-eye daisies at the foot, soft morning light, the centre-bottom third of the image left as an open grassy verge` |
| `fleurs_roseraie_sauvage` | `A botanical garden collection of wild European roses in early summer, low informal beds separated by mown grass paths, arching shrubs with single five-petalled flowers in white, pale pink, carmine and crimson, a weathered stone wall, calm light, the centre-bottom third left as an empty bed of bare soil` |
| `fleurs_garrigue_sauges` (existe) | `A Mediterranean garrigue on limestone in spring, low grey-green aromatic shrubs of rosemary in pale blue flower and woolly sage, scattered white rocks, a distant blue hill, warm dry light, the centre-bottom third left as open stony ground` |
| `fleurs_prairie_calcaire` (existe) | `A dry calcareous meadow on a chalk slope in late May, meadow clary with spikes of deep violet-blue flowers among grasses, sainfoin and orchids, bumblebees, high pale sky, the centre-bottom third left as short open turf` |
| `fleurs_eboulis_alpin` | `A subalpine scree and rocky slope above the tree line in July, low shrubs of alpine rose with carmine flowers and blue-leaved rose with purple stems, larch at the edge, crisp mountain light, the centre-bottom third left as an open patch of stony ground` |
| `fleurs_dune_pimprenelle` | `A grey coastal dune in May on the Atlantic, low mats of burnet rose with creamy white flowers spreading through marram grass, a pale sea horizon, wind-swept sky, the centre-bottom third left as open sand` |
| `fleurs_sous_bois_sauge_glutineuse` | `A beech and fir woodland edge in August in the mountains, dappled shade, tall sticky sage with pale yellow hooded flowers among ferns and tall herbs, a single warm shaft of light, the centre-bottom third left as open leaf litter` |
| `fleurs_serre` (existe, plus tard) | `The interior of an old iron and glass greenhouse, humid light through misted panes, empty raised beds and terracotta pots waiting for exotic plants, the centre-bottom third left as an empty planting bed` |

---

## 7. Plan d'implémentation en lots

Chaque lot se termine par la même preuve : **`state_hash` identique pour les 22 arbres**, `cargo test` vert (lots de cœur), CI grep vide, et `docs/sources.md` mis à jour (sources, écarts connus).

| Lot | Contenu | Critères de fin | Tests |
|---|---|---|---|
| **F0. Données** (ce travail) | Liste des espèces, 27 fichiers de validation, conception ; `KNOWN_UNITS` : + `Landolt L (1-5)`, `Landolt F (1-5)`, `Ellenberg F (1-12)` (autre agent) ; plus tard, relier `light_indicator` et `moisture_indicator` au banc ou les déclarer non modélisés ; décisions du propriétaire (§8) | `dendro-validate --check` sans erreur ; `cargo test -p dendro-validate` vert | `reference_files_load_and_are_consistent` |
| **F1. Plomberie neutre** | Blocs `habit` et `floral`, champs de `reproduction`, catégories `Shrub` et `Herb`, fenêtre de floraison lue dans le génome (défaut 40/200/170) | aucun RON modifié ; 22 hachages identiques | test de désérialisation : les défauts égalent l'ancien comportement ; `species_registry` ; `state_hash` avant/après |
| **F2. Phyllotaxie opposée et tige carrée** | `leaves_per_node`, décussation, `stem_section` | une pousse test a ses paires à 90° d'un nœud à l'autre ; arbres inchangés | test géométrique dans `tests/` ; capture `DENDRO_SHOT` |
| **F3. Floraison par l'architecture** | `floral.rs` : inflorescences, position terminale (ordre 0 permis), stades fleur par fleur, séquence acropète ; floraisons multiples ; `Hip`, `Nutlets` ; fruits gardés l'hiver | une sauge test fleurit en juillet-septembre ; une rose test garde ses cynorrhodons en janvier ; arbres inchangés (l'état nouveau est hors hachage ou `None`) | tests unitaires de `phenology.rs` et `floral.rs` ; banc `flowering_doy` des espèces de test |
| **F4. Rendu des fleurs** | `flower_instances()`, gabarits procéduraux (actinomorphe, bilabié, verticillastre), MultiMesh, 4 niveaux de détail, OKLCH, shader d'ouverture | 60 FPS en vue libre sur la HD 7950 avec un églantier et un massif de sauges en fleurs ; arbres : rendu identique (`flower_mesh` inchangé) | `DENDRO_BENCH`, `DENDRO_SHOT` (`DENDRO_CAM=flowers`), auto-test Godot `DENDRO_SELFTEST` |
| **F5. Arbuste multicaule** (`stems.rs`) | genet à N tiges, rénovation basitone, ρ par tige, drageons à distance, observables `stems_per_stool` et `stem_basal_diameter_mm` | *R. canina* : hauteur dans 2-3 m (au plus 5 m), pousse basale de l'année au-delà de 2 m, souche vivante à 100 ans ; arbres inchangés | `tests/shrubs.rs` (médiane de 5 graines) ; banc |
| **F6. Pérennation** (`perennation.rs`) | mort hivernale au-dessus des bourgeons ; partie aérienne annuelle ; rosette et montaison ; cycle de vie monocarpique ; `secondary_growth = false` ; durée du banc pour les plantes courtes | *S. pratensis* : hampe de 0,3-0,6 m chaque année, souche pérenne ; *S. sclarea* : rosette la 1re année, floraison puis mort la 2e ; *S. officinalis* : base ligneuse, pousses rabattues par l'hiver | tests unitaires ; banc |
| **F7. Sarmenteux sans support** | `self_support`, longueur critique tirée de `mechanics.rs`, port couché, marcottage | *R. arvensis* : au plus 1 m de haut, plusieurs mètres de long au sol, nouvelles tiges marcottées | test de forme (hauteur / étalement) |
| **F8. Contenu** | 27 génomes RON (statut `measured`, `proxy`, `estimated` ou `calibrated` par valeur), fiches `docs/species/`, planches, tests par espèce | chaque espèce : RON, banc, planche, test de forme | `species_registry`, banc, tests par espèce |
| **F9. Laboratoire** (M6, plus tard) | ploïdie, méiose canina, allèle de remontance (KSN) | croisement de deux *Caninae* : descendance surtout maternelle | test statistique |

Ordre recommandé : F1 → F2 → F3 → F4 (on voit des fleurs) → F6 (sauges : contenu rapide) → F5 → F7 → F8 au fil des lots, F9 avec M6.

---

## 8. Décisions qui reviennent au propriétaire

1. **Noms acceptés** (`docs/fleurs/especes.md`, « Décisions de nom ») :
   - *R. spinosissima* ou *R. pimpinellifolia* ;
   - *R. villosa* L. (ambiguïté GBIF) ;
   - *R. majalis* ou *R. cinnamomea* ;
   - *S. lavandulifolia* espèce ou sous-espèce de *S. officinalis*.

   POWO et Euro+Med n'ont pas pu être lus : une vérification à la main est conseillée avant de créer les génomes.
2. **Planches Midjourney ou planches par code** (§6) : contradiction avec `docs/prompts-images.md`.
3. **Longévité : genet ou tige.** Faut-il juger au banc la mort du genet (300 ans pour l'églantier) ou celle des tiges (aucune source) ? Je recommande les deux observables séparés et de chercher une source sur la durée de vie des tiges.
4. **Durée du banc pour les plantes courtes** (bisannuelles, hampes annuelles) : la formule actuelle impose au moins 100 ans.
5. **Érable, frêne et noisetier** : passer aux feuilles opposées et au genet multicaule changerait leurs hachages. Lot à part, ou on n'y touche pas.
6. **Sources payantes ou inaccessibles** : *Flora Gallica*, *Flora of Great Britain and Ireland*, Flora iberica, TRY, BiolFlor. Faut-il un accès (bibliothèque, export de données) pour combler les manques (tiges, biomasse, nombre de fleurs) ?
7. **Unités nouvelles** : accepter les trois échelles d'indicateurs (Landolt L, Landolt F, Ellenberg F) dans `KNOWN_UNITS`, ou ne garder que la lumière d'Ellenberg et retirer les autres entrées.

## Décisions prises (2026-11-29) et mise en œuvre

Le propriétaire a tranché les points du §8 : noms d'espèces de `especes.md` gardés (synonymes notés dans les RON) ; planches Midjourney en illustrations de fiche à côté des planches par code ; deux longévités, du genet et de la tige ; unités de Landolt et d'Ellenberg acceptées ; érable, frêne et noisetier inchangés ; durée du banc adaptée à la longévité. Avec l'arc potager : bloc commun `vernalisation` (STICS) à la place de `bolting_chill_days`, et nomenclature des formes extensible (A-E ici, F-I au potager). Les lots F1 à F8 sont faits : voir `docs/fleurs/implementation.md` ; écarts au banc dans `docs/sources.md`, « Écarts connus ».
