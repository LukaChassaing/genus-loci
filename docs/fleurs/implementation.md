# Arc « fleurs » : ce qui est implémenté

Date : 2026-11-29. Compagnon de `docs/fleurs/conception.md` (la spécification) : ce document dit ce qui a été fait, lot par lot, ce qui s'écarte de la conception, et où se branchent le cœur et le rendu. Les écarts au banc sont dans `docs/sources.md`, section « Écarts connus ».

## Principe tenu : les 22 arbres ne bougent pas

- Tous les traits nouveaux ont une valeur neutre par défaut (`#[serde(default)]`) et ne sont pas sérialisés quand ils sont neutres : le RON d'un arbre relu puis réécrit est le même qu'avant (`tests/flora.rs::f1_*`).
- Le code nouveau ne tourne que si un trait est actif (`habit.stems_active()`, `perennation.active()`, `floral.architectural()`, `vernalisation.is_some()`, `!habit.secondary_growth`).
- L'état nouveau vit à part : `Simulation::stool` (`Option<StoolState>`), `Simulation::peren` (`Option<PerennationState>`), hachés seulement quand ils existent ; `ShootSystem::rosette_mode` et `ground_ids` (vides pour un arbre) ; l'état floral est dans `Reproduction`, hors du hachage comme avant.
- Flux aléatoires nouveaux : `S_FLORAL` 50, `S_COLOR` 51, `S_STEMS` 52, `S_SUCKER` 53, `S_LAYER` 54 (40 était déjà `pruning::S_PRUNE`).
- Preuve : `crates/dendro-core/tests/tree_hashes.rs` compare, pour les 22 arbres, les deux hachages de `examples/state_hash.rs` (sortie publique et état interne) à 100 ans, graine 42, avec les valeurs prises sur `main` avant le premier changement. Il passe à chaque lot.

## Traits du génome (`crates/dendro-core/src/form.rs`, ré-exportés par `genome.rs`)

| Bloc | Champs | Écart à la conception §4.2 |
|---|---|---|
| `habit` (`HabitTraits`) | `max_stems`, `basal_shoot_rate`, `basal_shoot_vigour`, `basal_renewal_light`, `sucker_rate`, `sucker_distance_m`, `layering`, `self_support`, `secondary_growth`, `stem_section`, `leaves_per_node` | `life_cycle`, la rosette et la hauteur des bourgeons sont passés dans `perennation` |
| `perennation` (`PerennationTraits`) | `life_cycle` (`Polycarpic`, `Monocarpic { min_age_years }`, `Annual`), `perennating_bud_height_m`, `rosette_internode_factor`, `stem_lifespan_years`, `stems_die_after_fruiting` | bloc séparé de `habit` (le potager en a besoin seul : fraisier, framboisier, annuelles) ; `bolting_chill_days` est **remplacé** par le bloc `vernalisation` |
| `vernalisation` (`Option<VernalisationTraits>`) | `tfroid_c`, `ampfroid_c`, `jvc_days`, `jvcmini_days` (STICS Eq. 3.4) | décision commune avec l'arc potager (`docs/potager/conception.md` §3.3, §9) |
| `growth_form` (`Option<GrowthForm>`) | `BasitonicShrub` (A), `SubShrub` (B), `HerbaceousPerennial` (C), `MonocarpicHerb` (D), `Scrambler` (E) | étiquette seulement ; énumération `#[non_exhaustive]` : le potager ajoutera F à I |
| `floral` (`FloralTraits`) | ceux de la conception, plus `flowers_per_node_spread`, `sequence_span`, `calyx_color`, `pedicel_cm`, `fruit_size_cm`, `fruit_elongation`, `sepals_on_fruit` | défaut de `flowering_sequence` : `Simultaneous` (= l'ancien rendu) |
| `reproduction` | `bloom_window_doy`, `bloom_flushes_max`, `rebloom_gap_days`, `rebloom_after_cut`, `fruit_overwinter`, `ploidy`, `meiosis_kind` ; `FruitKind::Hip`, `FruitKind::Nutlets` | `rebloom_gap_days` ajouté (délai entre deux floraisons) |
| `SpeciesCategory` | `Shrub` (« Arbustes et arbrisseaux »), `Herb` (« Fleurs et herbacées ») | rangées après les résineux : les indices des 22 arbres ne changent pas |

## Modules

- **`floral.rs`** (F3) : `Simulation::flower_instances()` (position, orientation, stade, taille, deux couleurs par fleur, bouton ou fruit) ; inflorescences placées par l'architecture ; couleurs OKLCH par pied. `flower_mesh()` (les cartes) est vide pour ces espèces et inchangé pour les arbres.
- **`phenology.rs`** : fenêtre de floraison lue dans le génome ; floraisons successives ; remontance demandée par une coupe d'été (`pruning.rs::execute`) ; fruits gardés après le 31 décembre (jusqu'à fin avril, estimé).
- **`growth.rs`** (F2, F5, F6, F7) : bourgeons opposés décussés (`axis_rank`, rang le long de l'axe, insensible à l'extension sur place) ; les pousses du collet d'un genet multicaule sont des tiges d'ordre 0 ; feuilles de rosette ; axes non autoporteurs (`unsupported_dir` : longueur critique de Greenhill `0,792 (E/ρg)^(1/3) D^(2/3)` x `self_support`, puis course au sol).
- **`stems.rs`** (F5, F7) : rénovation basitone après la phase juvénile, mort des tiges (âge, ombre, après fructification), drageons sur stolon souterrain, marcottage (un nœud enraciné qui envoie une tige au printemps suivant) ; `stem_report()`.
- **`perennation.rs`** (F6) : partie aérienne annuelle des hémicryptophytes, rabattage des pousses fleuries des chaméphytes, rosette et montaison, vernalisation, mort du genet monocarpique ou annuel (`DeathCause::Monocarpic`, sans rejet).
- **`sim.rs`, `mesh.rs`** : pas d'épaississement ni de cerne si `secondary_growth = false` ; tige carrée (4 côtés) sous 6 mm de rayon.
- **`dendro-validate`** : `measure::arc_species`, durée du banc 1,4 x `typical_lifespan_years` arrondie à 5 ans, bornée à 5-100 ans (les arbres gardent leur règle) ; `flora.rs` lit d'abord les entrées de ces espèces (hauteur maximale de l'année, organes en paramètres, catégories en règles) ; les arbres ne passent jamais par là.

## Rendu (lot F4)

- `crates/dendro-godot/src/flora_api.rs` : `get_flower_instances()` (18 flottants par instance), `get_floral_traits()`, `get_stem_report()`, `get_life_info()`, `get_floral_architectural()`.
- `godot/scripts/flower_mesh.gd` (`FlowerView`) : gabarits construits une fois par espèce à partir des traits (fleur actinomorphe à `petal_count` pétales en grille 5 x 3 avec échancrure et creux, étamines, sépales ; corolle bilabiée avec calice, tube, casque en faucille et lèvre inférieure lobée ; cynorrhodon avec couronne de sépales et pédicelle ; calice persistant des nucules) ; une `MultiMeshInstance3D` par gabarit ; le shader ouvre la fleur selon son stade (bouton conique, ouverture autour de la charnière, flétrissure) et la balance avec `WindSway`. Deux niveaux de détail par la plage de visibilité de Godot, qui s'applique au nœud entier : gabarits complets à moins de 9 m, gabarits simplifiés au-delà. L'imposteur pré-rendu (LOD1) de la conception n'est pas fait (voir la mesure de performance).
- `godot/scripts/plate_view.gd` : illustration facultative `res://art/fleurs/planche_<id>.webp` quand l'espèce n'a pas de planche dessinée par le code (le bouton « Planche de l'espèce » du menu pause s'active alors).
- `godot/scripts/flora_selftest.gd` (appelé par `ui_selftest.gd`) : catégories, rose en juin, cynorrhodons en janvier, sauge en fleur, illustration, croissance de chaque espèce de l'arc, chêne sans instance.

### Points d'accroche dans `main.gd` et le HUD

Deux modifications de `main.gd`, rien dans `hud.gd` (le menu des espèces lit déjà les catégories du cœur) :

1. `_build_tree_nodes()`, juste après `add_child(flower_mi)` : `add_child(FlowerView.new(self))`. `FlowerView` lit elle-même `host.sim` (espèce, version des fleurs) à chaque image, suit `host.flower_mi.visible` (modes récit, mécanique) et, pour les captures `DENDRO_CAM=flowers`, vise elle-même une fleur (les cartes de fleurs visées par `main.gd` sont vides pour ces espèces).
2. Auto-test, section 11 (« every species loads, grows 6 years »), boucle sur les espèces : les catégories « Arbustes et arbrisseaux » et « Fleurs et herbacées » sont sautées (une bisannuelle est morte à 6 ans, une herbe n'a pas de partie aérienne en hiver) ; `FloraSelftest` les vérifie selon leur forme de vie.

`ui_selftest.gd` accepte 5 en-têtes de catégorie au lieu de 3 et appelle `FloraSelftest.run`. Variable de banc : `DENDRO_NO_FLORA=1` désactive `FlowerView` (mesure « avant »).

### Performance (banc `DENDRO_BENCH`, 2026-11-29)

Machine de l'utilisateur : Radeon HD 7950 (la cible), i5-3570K ; 1280 x 720, MSAA 2, synchronisation verticale coupée (`DENDRO_VSYNC=0`), vue statique en orbite pendant 8 s (`DENDRO_STATIC=1`) ; « avant » = `DENDRO_NO_FLORA=1` (aucune fleur dessinée pour ces espèces, comme avant le lot F4).

| Scène | Avant | Après |
|---|---|---|
| Chêne pédonculé, 100 ans | 199,5 images/s (5,01 ms ; GPU 4,70 ms) | 200,6 images/s (4,99 ms ; GPU 4,70 ms) |
| Églantier, 9 ans, 7 juin (pleine floraison ; génome final) | 286,8 images/s (3,49 ms ; GPU 2,80 ms) | 201,8 images/s (4,95 ms ; GPU 4,26 ms ; p99 12,5 ms) |
| Sauge des prés, 4 ans, 20 mai (en fleur) | 567,3 images/s (1,76 ms) | 527,7 images/s (1,89 ms) |
| Églantier en accéléré, 10 ans/s depuis 5 ans | — | 207,3 images/s (médiane 4,1 ms, p99 13,7 ms, aucune image > 33 ms) |

Les fleurs coûtent ~1,5 ms de GPU à un églantier en pleine floraison (environ 1 000 fleurs et boutons). La ligne « accéléré » a été mesurée avec la vigueur basale précédente (2,5). Tout reste très au-dessus de 60 images/s : l'imposteur pré-rendu (LOD1) de la conception n'a pas été fait.

### Performance des fleurs et fruits en 3D des espèces à cartes (banc `DENDRO_BENCH`, 2026-12-21)

Même machine et mêmes réglages (1280 x 720, MSAA 2, `DENDRO_VSYNC=0`, `DENDRO_PROFILE=1`), merisier (`DENDRO_SPECIES=prunus_avium`), graine au hasard. Statique : 20 ans, 22 avril (`DENDRO_DOY=112`, pleine floraison, ~4 000 fleurs). Accéléré : depuis 18 ans. « Sans » = `DENDRO_NO_FLORA=1`.

| Scène | Sans fleurs | Remplissage en GDScript | Remplissage en Rust |
|---|---|---|---|
| Statique, pleine floraison | 491,9 images/s (GPU 1,76 ms) | 374,3 images/s (GPU 2,44 ms) | 393,4 images/s (GPU 2,31 ms) |
| Statique, 19 juin (fruits) | — | 377,4 images/s (GPU 2,42 ms) | — |
| Accéléré 10 ans/s | 282,1 images/s, p99 10,8 ms, 0 image > 33 ms | 147,7 images/s, p99 58,0 ms, **57 images > 33 ms** | 258,7 images/s, p99 12,1 ms, 0 image > 33 ms |
| Accéléré 1 an/s | 395,2 images/s, p99 7,3 ms | 312,3 images/s, p99 23,2 ms, 3 images > 33 ms | 362,0 images/s, p99 7,8 ms, 0 image > 33 ms |

Le coût venait de `FlowerView._fill` : une boucle GDScript sur chaque instance (repère, couleurs compactées), 16,5 ms par appel en moyenne et jusqu'à 57 ms, à chaque changement de version des fleurs. En accéléré, ces saccades ralentissaient aussi la reconstruction des maillages (34 au lieu de 75 en 8 s). `TreeSim.get_flower_multimesh` range maintenant les instances dans les deux tampons de MultiMesh côté Rust : ~0,9 ms pour la lecture et ~0,5 ms pour l'envoi par mise à jour. Les fleurs coûtent ~0,55 ms de GPU au merisier en pleine floraison.

**Floraison vue de loin (2026-12-21).** Vu en entier (~29 m), un bouquet de merisier de 6 cm ne couvrait que 2 px : l'arbre en pleine floraison n'était qu'un semis de points blancs, gris à l'ombre. De loin (au-delà de `NEAR_M`), `FlowerView._update_far_grow` grossit maintenant chaque image les fleurs des espèces à cartes pour qu'un bouquet couvre au moins `FAR_MIN_PX` = 5 px à l'écran, au plus `FAR_MAX_GROW` = 3,5 fois (3,45 en vue d'ensemble, 1 à 9 m : la transition avec les gabarits complets reste continue). Le fragment de la fleur lointaine prend la couleur de la corolle (le cœur ne fait qu'une touche) et une normale tournée à moitié vers le regard. Réglage du rendu fait à l'œil sur des captures, pas une donnée botanique. Coût : GPU 2,31 → 3,17 ms au banc statique en pleine floraison (293 images/s).
