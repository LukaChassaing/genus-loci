# Jeux de référence pour la validation du moteur

Chaque fichier `data/validation/<sujet>.ron` liste des valeurs publiées, pour les confronter
aux sorties du moteur (`crates/dendro-core`). Le banc de validation lit ces fichiers et
compare chaque observable à ce que produit la simulation.

```ron
(
    subject: "quercus_robur",          // espèce (nom du génome) ou "physics" pour le générique
    entries: [
        (
            id: "oak_height_100y_good_site",      // unique dans le fichier, snake_case
            quantity: "height_m",                  // observable, voir la liste ci-dessous
            conditions: (age_years: Some(100.0), site: Some("open-grown, fertile lowland, W Europe"), extra: None),
            value: Some(30.0),                     // valeur centrale publiée (None si seule une plage existe)
            min: Some(25.0),                       // plage publiée ou dispersion (écart-type, quantiles…)
            max: Some(35.0),
            unit: "m",
            spread_kind: "range",                  // "range" | "sd" | "ci95" | "quantiles" | "single" | "max_record"
            source: "White J. 1998. Estimating the age of large and veteran trees in Britain. Forestry Commission Information Note 12.",
            url: Some("https://…"),
            accessed: "2026-11-17",
            source_kind: "primary",                // "primary" (article, flore, inventaire) | "review" | "handbook" | "wikipedia" | "secondary"
            read: "full",                          // "full" | "abstract" | "table" | "via_wikipedia" | "snippet"
            language: "en",                        // langue de la source consultée
            quote: Some("…courte citation < 15 mots…"),
            note: Some("tout ce qui conditionne la comparaison"),
        ),
    ],
)
```

Règles :

- Aucune valeur inventée, aucune référence fabriquée. Si un chiffre vient de Wikipédia, `source_kind: "wikipedia"`
  et on suit autant que possible la note vers la source primaire (une entrée par source réellement consultée).
- Quand deux sources divergent, on garde les deux entrées : la divergence est une information.
- Les conditions (âge, station, peuplement serré ou arbre isolé, climat) sont indispensables :
  une hauteur sans âge ni station ne valide rien.
- Observables reconnus (étendre au besoin, en le signalant) : `height_m`, `dbh_cm`, `crown_width_m`,
  `crown_ratio`, `ring_width_mm`, `root_depth_m`, `root_spread_m`, `root_shoot_ratio`, `budburst_doy`,
  `flowering_doy`, `leaf_fall_doy`, `fruit_maturity_doy`, `lai`, `lma_g_m2`, `transpiration_mm_yr`,
  `transpiration_l_day`, `wue`, `green_density_kg_m3`, `dry_density_kg_m3`, `mor_mpa`, `moe_gpa`,
  `aboveground_biomass_t`, `natural_frequency_hz`, `damping_ratio`, `critical_wind_ms`, `drag_coefficient`,
  `anchorage_moment_knm`, `longevity_years`, `age_first_flowering_years`, `shade_tolerance`,
  `drought_tolerance`, `waterlogging_tolerance`, `pipe_area_ratio`, `branch_stress_mpa`,
  `wound_closure_mm_yr`, `epicormic_response`, `mycorrhiza_type`.

## Observables ajoutés par les jeux de référence (2026-11-17)

Ajoutés par les recherches documentaires ; ils sont reconnus par le banc (`crates/dendro-validate`), qui les relie
ou les déclare non modélisés dans `docs/validation/report.md`.

- Climat et station (`physics.ron`) : `temp_mean_c`, `temp_max_mean_c`, `temp_min_mean_c`, `diurnal_range_c`,
  `frost_days`, `frost_days_tn_le_m5`, `frost_days_tn_le_m10`, `frost_days_tx_le_0`, `hot_days_tx_ge_25`,
  `hot_days_tx_ge_30`, `record_high_c`, `record_low_c`, `sunshine_h_yr`, `global_radiation_mj_m2_yr`, `etp_mm_yr`,
  `rain_mm_yr`, `rain_mm_month`, `rain_mm_day_record`, `rain_days_ge_1mm`, `rain_days_ge_5mm`, `rain_days_ge_10mm`,
  `snow_days`, `wind_mean_ms`, `gust_days_ge_16ms`, `gust_days_ge_28ms`, `gust_record_ms`.
- Mécanique, tempêtes, thigmomorphogenèse (`physics.ron`) : `f0_vs_d_over_h2`, `f0_debranched_vs_intact`,
  `f0_winter_gain_pct`, `pruning_crown_mass_threshold_pct`, `anchorage_moment_gain_deep_roots_pct`,
  `tilt_at_critical_moment_deg`, `failure_mode`, `leonardo_rule`, `storm_damage_plot_fraction`,
  `storm_damaged_forest_fraction`, `storm_damage_predictors`, `windthrown_volume_m3`, `forest_destroyed_fraction`,
  `leaf_on_damage_effect`, `thigmomorphogenesis_effect`, `radial_growth_mechanical_control`,
  `stem_vs_anchorage_strengthening`, `bending_dose_response`.
- Racines, eau, phénologie, houppier (`physics.ron`) : `root_beta`, `root_fraction_top_10cm`, `root_fraction_top_30cm`,
  `root_fraction_top_40cm`, `rew_stress_threshold`, `budburst_model_form`, `budburst_rmse_d`,
  `crown_diameter_vs_dbh_linear`, `crown_to_stem_ratio`.
- Chêne (`quercus_robur.ron`) : `frost_kill_new_foliage_c`, `frost_kill_acorn_c`, `shoot_flushes_per_year`,
  `mast_interval_years`, `acorn_mass_g`, `leaf_thickness_um`, `basal_area_m2_ha`, `stem_density_per_ha`, `girth_cm`,
  `transpiration_mm_day`, `transpiration_l_day_per_m2_canopy`, `yield_class_m3_ha_yr`, `rotation_years`,
  `storm_damage_fraction`, `dormant_bud_longevity_years`.
- Merisier (`prunus_avium.ron`) : `dbh_increment_mm_yr`, `slenderness_hd`, `mai_m3_ha_yr`, `heart_rot_onset_years`,
  `heart_rot_fraction`, `flowering_duration_days`, `chilling_hours`, `compressive_strength_mpa`,
  `tensile_strength_mpa`, `shrinkage_tangential_pct`, `sapwood_width_cm`, `sapwood_diameter_fraction`,
  `sapwood_rings`, `bark_thickness_mm`, `bark_area_fraction`, `stem_volume_m3`, `stand_volume_m3_ha`,
  `min_soil_depth_cm`, `sucker_distance_m`, `root_suckering_relative`, `root_architecture`, `soil_ph_range`,
  `frost_tolerance`, `max_altitude_m`, `pruning_wound_rot_fraction`, `max_occluded_branch_diameter_mm_4y`,
  `pruning_max_branch_diameter_mm`, `pruning_season`, `dead_branch_persistence`, `gummosis`, `stump_sprouting`,
  `shoot_length_cm`, `ring_width_trend`.

## Observables ajoutés pour les scolytes de l'épicéa (2026-11-20)

`picea_abies.ron` ; entrées du trait `biotic` du génome ou forme de la réponse, non comparées par le banc (voir
`docs/sources.md`, « Scolytes de l'épicéa ») :

- `annual_mortality_pct` (unité `%/yr`) : part des arbres d'un inventaire morts sur pied dans l'année ;
- `annual_removal_pct` (`%/yr`) : part des arbres d'un inventaire exploités comme bois de chablis ou de
  scolytes dans l'année (« Ausfallrate ») ;
- `bark_beetle_crisis_year_fraction` (`fraction`) : part des années d'une série où la mortalité sort du fond ;
- `bark_beetle_predisposition_weight` (`-`) : poids relatif d'une classe dans un indice de prédisposition ;
- `bark_beetle_attacked_stand_pct` (`%`) : part des peuplements attaqués (présence/absence, pas une part d'arbres) ;
- `bark_beetle_successful_attack_fraction` (`fraction`) : part des attaques réussies sur des arbres vivants ;
- `bark_beetle_host_age_years` (`years`) : âges des arbres préférentiellement attaqués ;
- `bark_beetle_risk_qmd_plateau_cm` (`cm`) : diamètre quadratique moyen du peuplement au-delà duquel le risque
  ne croît plus.

## Graines par entrée (`seeds`, 2026-11-20)

Champ facultatif d'une entrée : `seeds: Some(20)` fait lire cette entrée sur les graines 1 à 20 au lieu des
graines du banc (`--seeds`, 5 par défaut) ; les graines manquantes ne sont simulées que pour l'espèce concernée,
avec la même durée. Le champ ne réduit jamais l'échantillon (une valeur inférieure à `--seeds` est ignorée) et ne
change ni la bande ni la règle de verdict (médiane, censure). Utilisé, avec l'accord de l'utilisateur
(2026-11-20), pour la longévité et le DBH maximal de l'épicéa, dont l'âge de mort est mal conditionné sur
5 graines (voir `docs/sources.md`, « Écarts connus »).

## Conventions constatées et vérifiées par le banc

- `spread_kind: "sd"` : `min` et `max` valent valeur ± 1 écart-type (le banc en tire la tolérance ± 2 sd). Quand la
  source donne une erreur-type (Niinemets & Valladares, Cole & Sheldon), la note le dit : le banc applique quand même
  la règle `sd` et l'affiche.
- `max_record` : le record est dans `value`, dans `max` ou, pour une classe « plus de… », dans `min`.
- Entrées d'absence : id commençant par `absence_`, `value`, `min`, `max` à `None` ; ignorées par les verdicts.
- Catégories qualitatives : `value: None`, la catégorie dans `conditions.extra` ou dans `note`.
- Ids : le banc accepte `[A-Za-z0-9_]` (trois ids `cienciala_agb_D30/D40/D50` portent une majuscule ; ils n'ont pas
  été renommés pour ne pas toucher aux fichiers de référence).
- Unités : la liste fermée des unités en usage est dans `crates/dendro-validate/src/data.rs` (`KNOWN_UNITS`) ; une
  unité nouvelle doit y être ajoutée, ce qui attrape les fautes de frappe (test `reference_files_load_and_are_consistent`).

Vérification : `cargo test -p dendro-validate` ; rapport complet :
`cargo run --release -p dendro-validate -- --seeds 5 --out docs/validation/report.md`.

## Observables ajoutés pour l'arc « fleurs, arbustes » (roses et sauges, 2026-11-29)

27 fichiers `rosa_*.ron` et `salvia_*.ron`, écrits avant les génomes ; depuis le lot F8 (2026-11-29) chaque espèce a
son génome `data/species/<id>.ron` et le banc les juge (`crates/dendro-validate/src/flora.rs` : hauteur maximale de
l'année, organes en paramètres, catégories en règles ; valeurs indicatrices, caryologie, étages et pollinisation
déclarés non modélisés). Conception : `docs/fleurs/conception.md` ; fiches : `docs/fleurs/especes.md` ; ce qui est
fait : `docs/fleurs/implementation.md`.

Deux longévités séparées (décision du 2026-11-29) : `longevity_years` est celle du **genet** (mort de la plante) ;
`stem_longevity_years` (`years`) est réservé à la durée de vie d'une **tige** d'un genet multicaule (âges à la mort des
tiges, `Simulation::stem_report`) ; aucune entrée publiée n'existe encore pour lui.

- Forme et cycle : `life_form_raunkiaer` (`category` : phanérophyte, nanophanérophyte, chaméphyte, hémicryptophyte,
  thérophyte), `growth_form` (`category`), `life_cycle` (`category` : annuelle, bisannuelle, vivace monocarpique ou
  polycarpique), `shoot_cyclicity` (`category` : pousses monocycliques, Pladias), `clonal_spread` (`category` : drageons,
  stolons, marcottage), `leaf_habit` (`category` : caduc, persistant), `phyllotaxis` (`category`).
- Fleur et inflorescence : `inflorescence_type` (`category`), `flower_colour` (`category`, jamais une mesure spectrale),
  `flower_structure` (`category`), `pollination_syndrome` (`category`), `staminal_lever` (`category`, mécanisme de levier
  des Salvia), `corolla_length_mm` (`mm`), `petal_length_mm` (`mm`), `inflorescence_length_cm` (`cm`),
  `verticillasters_per_inflorescence` (`-`), `flowering_flushes_per_year` (`-` : 1 = non remontant), `flowering_season`
  (`category`, floraison hors des mois habituels).
- Fruit : `fruit_type` (`category`), `fruit_length_cm` (`cm`, longueur du cynorrhodon ; `fruit_diameter_cm` existe),
  `nutlet_length_mm` (`mm`, nucule des Lamiacées), `fruit_persistence_winter` (`category`).
- Feuille : `leaf_colour`, `leaf_indument` (`category`).
- Caryologie et station : `chromosome_number_2n` (`-`, nombre ; une plage quand plusieurs cytotypes),
  `elevation_belt` (`category` : étages et milieux).
- Indicateurs écologiques, trois **unités nouvelles** (à ajouter à `KNOWN_UNITS` ; d'ici là
  `cargo test -p dendro-validate` échoue sur ces fichiers et `--check` les signale) : `Landolt L (1-5)` et
  `Landolt F (1-5)` (Info Flora, Landolt et al. 2010 ; « 2+ » noté 2,5), `Ellenberg F (1-12)` (Pladias, humidité).
  L'unité `Ellenberg L (1-9)` existait. Ils sont portés par deux observables **nouveaux**, `light_indicator` et
  `moisture_indicator`, et non par `shade_tolerance` / `drought_tolerance` : `eval.rs` relie ces deux-là aux
  paramètres 0-1 du génome (`tolerances.shade`, `tolerances.drought`), ce qui serait faux ici (indice de station, et
  sens inverse pour l'humidité : une valeur basse veut dire une station sèche, donc une espèce tolérante).
- Sol : `soil_ph_range` (unité `pH`, existante) tiré de la valeur de réaction R de Landolt via la légende d'Info Flora
  (R 3 = « pH 4.5-7.5 », R 4 = « pH 5.5-8.5 ») : la plage de la classe, pas une mesure.
- Convention des dates : un mois publié devient la plage de jours de l'année de son premier à son dernier jour
  (année non bissextile, jour 1 = 1er janvier) ; la conversion est écrite dans `conditions.extra`.
- Sources : Info Flora (Flora Helvetica 2018 et Landolt et al. 2010, `primary`, `read: "full"`), Pladias
  (`primary`, `read: "table"`, export PDF ; certains exports sont en tchèque, traduits par nous et signalés),
  Wikipédia de, en, fr, es, it (`wikipedia`, `read: "full"`, révision datée dans `source`), un résumé d'article
  (`read: "abstract"`). Flora iberica, Euro+Med, POWO, Tela Botanica (Baseflor) ont refusé l'accès automatique
  (403 ou « Access denied ») : aucune valeur n'en vient.

## Observables ajoutés pour l'arc « fruits et légumes » (potager, 2026-11-29)

34 fichiers, 566 entrées, écrits **avant** les génomes. Depuis le lot P8 (2026-11-29), chaque espèce a son génome
`data/species/<id>.ron` et le banc les juge (`crates/dendro-validate/src/garden.rs` : cultures de planche lues sur quatre ans de
jardinier par défaut, cycles FAO d'un autre mois et récoltes d'automne re-simulés à la date de la source, levées à température
de sol constante ; petits fruits par `flora.rs` et le tableau générique). Ce qui est fait : `docs/potager/implementation.md`. Conception :
`docs/potager/conception.md` ; fiches : `docs/potager/especes.md`. Les observables de l'arc fleurs sont réutilisés quand ils
conviennent (`life_cycle`, `clonal_spread`, `flowering_doy`, `fruit_maturity_doy`, `fruit_diameter_cm`, `soil_ph_range`,
`height_m`, `root_depth_m`, `chilling_hours`, `longevity_years`, `max_altitude_m`, `mycorrhiza_type`).

- **Eau (FAO-56)** : `crop_kc_ini`, `crop_kc_mid`, `crop_kc_end` (`-`, coefficient cultural unique, tables 11-12) ;
  `depletion_fraction_p` (`fraction` : part de l'eau totale disponible extractible sans stress) ; `crop_cycle_days`
  (`days`, du semis ou de la plantation à la récolte ; région, date et durée des quatre stades dans `conditions`).
- **Température, développement** : `base_temp_development_c`, `max_temp_development_c`, `base_temp_growth_c` (`degC`,
  seuils STICS `tdmin`, `tdmax`, `tcmin`) ; `thermal_time_stage` (**unité nouvelle `degC.day`**, stades et base dans
  `extra`) ; `fruit_growth_thermal_time` (`degC.day`) ; `growth_temp_opt_c`, `growth_temp_range_c`, `fruit_set_temp_c`,
  `flower_formation_temp_opt_c`, `flower_abortion_temp_c`, `flower_inhibition_temp_c`, `cold_damage_temp_c`,
  `twining_trigger_temp_c`, `anthocyanin_opt_temp_c` (`degC`).
- **Germination et levée** : `germination_temp_min_c`, `germination_temp_opt_c` (valeur = optimum, min/max = plage
  optimale), `germination_temp_max_c` (`degC`, **température du sol**) ; `emergence_days` (`days`, température du sol dans
  `extra`) ; `sowing_min_temp_c`, `planting_min_soil_temp_c`, `transplant_min_temp_c` (`degC`).
- **Photopériode, vernalisation, dormance** : `photoperiod_threshold_h`, `flower_induction_photoperiod_h`,
  `bulbing_photoperiod_h` (`hours` ; une borne seule dans `min` ou `max` selon le sens du seuil) ;
  `vernalisation_days_required` (`days`), `vernalisation_opt_temp_c`, `vernalisation_temp_c`,
  `vernalisation_temp_range_c` (`degC`), `vernalisation_need` (`category`) ; `dormancy_chilling_requirement` (`-`, unités
  de Bidabe de STICS, sans unité physique) ; `tuberisation_max_night_temp_c`, `tuber_growth_soil_temp_c` (`degC`).
- **Gel** : `frost_damage_temp_c` (`degC` ; une valeur = début des dégâts ; min/max = 90 % et 10 % de dégâts de STICS ;
  organe dans `extra`), `frost_lethal_c`, `winter_hardiness_c` (`degC`).
- **Rendement et organes récoltés** : `yield_t_ha` (**unité nouvelle `t/ha`**, matière fraîche sauf mention ; un rapport
  production / surface calculé par nous est signalé dans `extra`) ; `harvest_index_max` (`fraction`) ; `fruit_mass_g`,
  `storage_organ_mass_g` (`g`) ; `cloves_per_bulb`, `inflorescences_per_plant` (`-`).
- **Azote** : `n_fixation_share` (`fraction`), `n_fixation_temp_c` (`degC`, plateau de la fonction trapézoïdale ; ses
  bornes dans `extra`), `crop_n_demand` et `n_residual_after_crop` (**unité nouvelle `kg/ha`**, kg d'azote par hectare).
- **Calendrier** (même convention de dates que l'arc fleurs) : `sowing_doy`, `transplanting_doy`, `harvest_doy` (`doy`) ;
  `planting_to_harvest_days`, `sowing_to_harvest_days`, `sowing_to_transplant_days`, `sowing_to_bulbing_days` (`days`).
- **Origine** : `native_range` (`category`, aire d'origine ou de domestication, une entrée par espèce ; une entrée d'absence pour *Ribes uva-crispa*).
- **Forme** : `cane_length_m` (`m`, longueur d'une tige de *Rubus*, pas la hauteur) ; `shoot_lifespan`,
  `fruiting_cane_age`, `soil_reaction_indicator`, `bbch_stage_definition` (`category`) ; `sucker_density_per_m2`
  (`-`, drageons par m²) ; `root_fraction_top_30cm` (`fraction`, existait dans `physics.ron`).
- **Unités nouvelles à ajouter à `KNOWN_UNITS`** : `degC.day`, `t/ha`, `kg/ha`. D'ici là, `--check` signale 35 entrées
  « unknown unit » sur ces fichiers, et aucune autre erreur.
- **Sources et niveaux** : FAO-56 (`handbook`, `read: "table"`) ; Harrington, reproduit par OSU Extension (`secondary`,
  `table`, °F convertis par nous) ; fichiers de paramètres STICS v10 (`secondary`, `full` : **paramètres calés, jamais
  des mesures** ; « prototype » signalé dans `note`) ; BBCH 2001 (`handbook`) ; Agreste Bretagne (`primary`) ; calendrier
  CIVAM Auvergne-Rhône-Alpes (`secondary`, `table`, lecture graphique de barres à ± un demi-mois) ; Wikipédia fr, en, de
  (`wikipedia`, **`read: "snippet"`** : phrase lue dans le wikitexte d'une révision datée, article non lu en entier).
- **Entrées d'absence** : `solanum_melongena:absence_fao56_cycle` (totaux illisibles dans la page HTML de la FAO), `ribes_uva_crispa:absence_native_range`.
