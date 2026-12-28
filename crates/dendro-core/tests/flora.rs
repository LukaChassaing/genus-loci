//! Arc « fleurs, arbustes, arbrisseaux » (docs/fleurs/conception.md §7):
//! neutral defaults of the new trait blocks, then one test per lot.

use dendro_core::{FloralTraits, Genome, HabitTraits, PerennationTraits, ReproductionTraits, SpeciesCategory};

/// The trees: every registry species outside the arc's categories.
fn trees() -> Vec<Genome> {
    Genome::builtin()
        .into_iter()
        .filter(|g| !matches!(g.category, SpeciesCategory::Shrub | SpeciesCategory::Herb | SpeciesCategory::Vegetable | SpeciesCategory::SmallFruit))
        .collect()
}

// ---------------------------------------------------------------- F1

#[test]
fn f1_new_blocks_default_to_the_former_behaviour() {
    let trees = trees();
    assert_eq!(trees.len(), 73, "the 73 trees of the registry");
    let r = ReproductionTraits::default();
    assert_eq!(r.bloom_window_doy, (40, 200, 170), "former hard-coded bloom window");
    assert_eq!((r.bloom_flushes_max, r.rebloom_after_cut, r.fruit_overwinter, r.ploidy), (1, 0.0, 0.0, 2));
    for g in &trees {
        // Opposite leaves (horse chestnut) are the one habit trait a tree may carry.
        let mut habit = g.habit.clone();
        habit.leaves_per_node = 1;
        assert!(habit.is_neutral(), "{}: habit", g.id);
        assert!(g.perennation.is_neutral(), "{}: perennation", g.id);
        // A tree may describe the look of its flowers drawn in 3D (apple, pear), not place them by the
        // architecture.
        assert!(g.floral.is_neutral_but_look(), "{}: floral", g.id);
        assert!(!g.habit.stems_active() && !g.perennation.active() && !g.floral.architectural(), "{}", g.id);
        assert_eq!(g.reproduction.bloom_window_doy, (40, 200, 170), "{}", g.id);
        assert_eq!(g.reproduction.bloom_flushes_max, 1, "{}", g.id);
        assert_eq!(g.reproduction.fruit_overwinter, 0.0, "{}", g.id);
    }
    assert_eq!(HabitTraits::default().max_stems, 1);
    assert!(HabitTraits::default().secondary_growth);
    assert_eq!(PerennationTraits::default().perennating_bud_height_m, None);
    assert_eq!(FloralTraits::default().petal_count, 5);
}

#[test]
fn f1_tree_genomes_serialise_without_the_new_blocks() {
    for g in trees() {
        let text = ron::to_string(&g).expect("serialise");
        for key in ["habit", "perennation", "floral", "bloom_window_doy", "bloom_flushes_max", "fruit_overwinter", "ploidy", "meiosis_kind"] {
            // A tree with opposite leaves keeps its `habit` block (the test above checks that nothing else in it
            // differs from a tree's; the round trip below that it reads back the same).
            if key == "habit" && g.habit.leaves_per_node > 1 {
                continue;
            }
            if key == "floral" && !g.floral.is_neutral() {
                continue;
            }
            assert!(!text.contains(key), "{}: `{key}` serialised", g.id);
        }
        let back = Genome::from_ron(&text).expect("parse back");
        assert_eq!(back.habit, g.habit);
        assert_eq!(back.reproduction, g.reproduction);
    }
}

#[test]
fn f1_categories_shrub_and_herb_come_after_the_trees() {
    let reg = Genome::registry();
    let first_new = reg.iter().position(|g| matches!(g.category, SpeciesCategory::Shrub | SpeciesCategory::Herb)).unwrap_or(reg.len());
    assert!(reg[..first_new].iter().all(|g| !matches!(g.category, SpeciesCategory::Shrub | SpeciesCategory::Herb)));
    // After them: the arc « potager » (vegetables, small fruits), never a tree.
    assert!(reg[first_new..].iter().all(|g| !matches!(g.category, SpeciesCategory::Broadleaf | SpeciesCategory::FruitTree | SpeciesCategory::Conifer)));
    assert_eq!(SpeciesCategory::Shrub.label_fr(), "Arbustes et arbrisseaux");
    assert_eq!(SpeciesCategory::Herb.label_fr(), "Fleurs et herbacées");
}

// ---------------------------------------------------------------- F3

use dendro_core::{FlowerKind, ReproStage, Simulation};

/// Full-bloom days (1-based) over `years` years after `skip`, and the
/// largest number of open flowers seen at full bloom.
fn bloom_days(mut sim: Simulation, skip: u32, years: u32) -> (Vec<u32>, usize) {
    sim.advance_years(skip);
    let mut days = Vec::new();
    let mut most = 0;
    for _ in 0..years {
        let mut full = None;
        for d in 0..365 {
            sim.advance_days(1);
            if sim.repro_stage() == ReproStage::Blooming && sim.bloom_progress() >= 0.3 && full.is_none() {
                full = Some(d + 1);
                let open = sim.flower_instances().iter().filter(|i| i.kind == FlowerKind::Flower && i.stage >= 0.0).count();
                most = most.max(open);
            }
        }
        days.extend(full);
    }
    (days, most)
}

#[test]
fn f3_a_late_summer_sage_flowers_in_july_september() {
    // A test sage: the meadow clary given a late onset window and forcing
    // sum (S. glutinosa flowers in July-September, salvia_glutinosa:if_flowering).
    let mut g = Genome::by_id("salvia_pratensis").expect("sage");
    g.reproduction.bloom_window_doy = (170, 260, 240);
    g.reproduction.bloom_gdd = 1100.0;
    let (days, open) = bloom_days(Simulation::new(g, 3), 2, 3);
    assert_eq!(days.len(), 3, "flowers every year: {days:?}");
    assert!(days.iter().all(|&d| (182..=273).contains(&d)), "full bloom in July-September: {days:?}");
    assert!(open > 20, "flowers drawn one by one on the stems: {open}");
}

#[test]
fn f3_flowers_open_acropetally_on_a_spike() {
    let g = Genome::by_id("salvia_pratensis").expect("sage");
    let mut sim = Simulation::new(g, 5);
    sim.advance_years(2);
    // Early in the bloom the lowest whorls are open, the top still in bud.
    for _ in 0..200 {
        sim.advance_days(1);
        if sim.repro_stage() == ReproStage::Blooming && sim.bloom_progress() > 0.15 {
            break;
        }
    }
    let inst = sim.flower_instances();
    let open: Vec<f32> = inst.iter().filter(|i| i.kind == FlowerKind::Flower && i.stage >= 0.0).map(|i| i.pos[1]).collect();
    let buds: Vec<f32> = inst.iter().filter(|i| i.kind == FlowerKind::Flower && i.stage < 0.0).map(|i| i.pos[1]).collect();
    assert!(!open.is_empty() && !buds.is_empty(), "open {} buds {}", open.len(), buds.len());
    let mean = |v: &[f32]| v.iter().sum::<f32>() / v.len() as f32;
    assert!(mean(&open) < mean(&buds), "acropetal: open flowers below the buds ({} vs {})", mean(&open), mean(&buds));
}

#[test]
fn f3_a_rose_keeps_its_hips_in_january() {
    let g = Genome::by_id("rosa_canina").expect("rose");
    assert!(g.floral.architectural());
    let mut sim = Simulation::new(g, 1);
    sim.advance_years(6);
    sim.advance_days(15); // mid-January of year 7
    let hips = sim.flower_instances().iter().filter(|i| i.kind == FlowerKind::Fruit).count();
    assert!(hips > 5, "hips kept over winter: {hips}");
    assert!(sim.fruit_density() > 0.0);
    // ... and they are gone by the summer.
    sim.advance_days(150);
    assert_eq!(sim.flower_instances().iter().filter(|i| i.kind == FlowerKind::Fruit && i.stage >= 1.9).count(), 0);
}

#[test]
fn f3_two_flushes_in_a_year() {
    let mut g = Genome::by_id("salvia_pratensis").expect("sage");
    g.reproduction.bloom_flushes_max = 2;
    g.reproduction.rebloom_gap_days = 40.0;
    let mut sim = Simulation::new(g, 2);
    sim.advance_years(2);
    let mut flushes = 0;
    let mut was = ReproStage::Waiting;
    for _ in 0..365 {
        sim.advance_days(1);
        let st = sim.repro_stage();
        if st == ReproStage::Blooming && was != ReproStage::Blooming {
            flushes += 1;
        }
        was = st;
    }
    assert_eq!(flushes, 2, "spring and late-summer flushes");
}

// ---------------------------------------------------------------- F6

use dendro_core::{LifeCycle, VernalisationTraits};

/// Largest height (m) during year `y` (1-based), and the height on the last day.
fn season_heights(sim: &mut Simulation) -> (f32, f32) {
    let mut hmax: f32 = 0.0;
    for _ in 0..365 {
        sim.advance_days(1);
        hmax = hmax.max(sim.height_m());
    }
    (hmax, sim.height_m())
}

#[test]
fn f6_meadow_clary_flowering_stem_every_year_on_a_perennial_stock() {
    let g = Genome::by_id("salvia_pratensis").expect("sage");
    assert!(!g.habit.secondary_growth);
    let mut sim = Simulation::new(g, 4);
    let (h1, _) = season_heights(&mut sim);
    assert!(h1 < 0.15, "first year: a rosette ({h1:.2} m)");
    for y in 2..=6 {
        let (h, winter) = season_heights(&mut sim);
        assert!((0.3..=0.6).contains(&h), "year {y}: flowering stem of 0.3-0.6 m (salvia_pratensis:if_height), got {h:.2}");
        assert!(winter < 0.1, "year {y}: the aerial part dies in winter ({winter:.2} m)");
        assert!(sim.is_alive() && sim.vitality().death_age_years.is_none(), "the stock lives on");
    }
    assert!(sim.rings().is_empty(), "herbaceous stems: no ring");
}

#[test]
fn f6_a_biennial_rosette_first_year_flowers_then_dies_the_second() {
    // A test monocarpic sage (clary: rosette the 1st year, flowering the 2nd,
    // salvia_sclarea:if_life_form, dewiki_life_cycle), vernalised by the
    // first winter (STICS form; values for the test only).
    let mut g = Genome::by_id("salvia_pratensis").expect("sage");
    g.perennation.life_cycle = LifeCycle::Monocarpic { min_age_years: 1.0 };
    g.vernalisation = Some(VernalisationTraits { tfroid_c: 6.0, ampfroid_c: 6.0, jvc_days: 40.0, jvcmini_days: 5.0 });
    g.reproduction.first_flowering_age_years = 0.5;
    let mut sim = Simulation::new(g, 6);
    let mut flowered_y1 = false;
    for _ in 0..365 {
        sim.advance_days(1);
        flowered_y1 |= sim.repro_stage() == ReproStage::Blooming;
    }
    assert!(!flowered_y1, "no flowering before vernalisation");
    assert!(sim.is_alive());
    let mut flowered_y2 = false;
    for _ in 0..365 {
        sim.advance_days(1);
        flowered_y2 |= sim.repro_stage() == ReproStage::Blooming;
    }
    assert!(flowered_y2, "flowers in its second year");
    let v = sim.vitality();
    // Death ages count the season in which the plant died (2 = its 2nd).
    assert_eq!(v.death_age_years, Some(2), "dies after fruiting, in its second season");
    assert_eq!(v.cause, dendro_core::DeathCause::Monocarpic);
    assert!(!v.resprouted);
}

#[test]
fn f6_a_sub_shrub_keeps_its_woody_base_and_loses_its_flowering_shoots() {
    // Garden sage: chamaephyte with a woody base, the herbaceous flowering
    // parts dry every year (salvia_officinalis:itwiki_life_form, if_woody_base).
    let g = Genome::by_id("salvia_officinalis").expect("garden sage");
    assert!(g.habit.secondary_growth && g.perennation.perennating_bud_height_m.is_some());
    let mut sim = Simulation::new(g, 8);
    sim.advance_years(6);
    let mut summer: f32 = 0.0;
    for _ in 0..240 {
        sim.advance_days(1);
        summer = summer.max(sim.height_m());
    }
    let rings = sim.rings().len();
    sim.advance_days(125);
    assert!(rings >= 6, "woody base: rings ({rings})");
    assert!(sim.cut_back_shoots() > 10 && sim.height_m() <= summer, "flowering shoots cut back by winter: {} ({summer:.2} -> {:.2} m)", sim.cut_back_shoots(), sim.height_m());
    assert!(sim.height_m() > 0.2 && sim.is_alive(), "the woody base remains ({:.2} m)", sim.height_m());
}

// ---------------------------------------------------------------- F5

#[test]
fn f5_dog_rose_multi_stemmed_basitonic_shrub() {
    // Rosa canina: 2-3 m, rarely 4 (rosa_canina:dewiki_height; at most 5 m);
    // basal shoots of more than 2 m in their first year
    // (dewiki_shoot_first_year); the stool lives on. Median of 5 seeds.
    let mut heights = Vec::new();
    let mut shoots = Vec::new();
    let mut stems = Vec::new();
    for seed in 1..=5u64 {
        let mut sim = Simulation::new(Genome::by_id("rosa_canina").expect("rose"), seed);
        let mut longest: f32 = 0.0;
        for _ in 0..25 {
            // Read in late October, when the year's shoots are complete.
            sim.advance_days(300);
            longest = longest.max(sim.stem_report().longest_new_stem_m);
            sim.advance_days(65);
        }
        heights.push(sim.height_m());
        shoots.push(longest);
        stems.push(sim.stem_report().living as f32);
        assert!(sim.is_alive(), "seed {seed}: the stool lives on");
    }
    let med = |v: &mut Vec<f32>| {
        v.sort_by(f32::total_cmp);
        v[v.len() / 2]
    };
    let (h, s, n) = (med(&mut heights), med(&mut shoots), med(&mut stems));
    assert!((2.0..=3.5).contains(&h), "height at 25 years {h:.2} m (2-3 m, rarely 4)");
    assert!(h <= 5.0);
    assert!(s >= 2.0, "longest basal shoot of a year {s:.2} m (> 2 m published, rosa_canina:dewiki_shoot_first_year)");
    assert!(n >= 3.0, "several living stems ({n})");
}

#[test]
fn f5_stems_are_renewed_when_old_ones_die() {
    let mut g = Genome::by_id("rosa_canina").expect("rose");
    g.perennation.stem_lifespan_years = 6.0;
    let mut sim = Simulation::new(g, 3);
    sim.advance_years(30);
    let r = sim.stem_report();
    assert!(r.dead_total >= 3, "old stems died: {}", r.dead_total);
    assert!(r.living >= 3, "and were replaced: {}", r.living);
    assert!(r.max_basal_diameter_mm > 5.0 && r.max_basal_diameter_mm < 60.0, "basal diameter {:.1} mm", r.max_basal_diameter_mm);
}

// ---------------------------------------------------------------- F7

#[test]
fn f7_a_trailing_rose_stays_low_runs_far_and_layers() {
    // Rosa arvensis-like test genome: at most 1 m without support
    // (rosa_arvensis:if_height), trailing shoots of several metres that root
    // (dewiki_habit).
    let mut g = Genome::by_id("rosa_canina").expect("rose");
    g.habit.self_support = 0.15;
    g.habit.layering = 0.4;
    let mut sim = Simulation::new(g, 2);
    sim.advance_years(15);
    let r = sim.stem_report();
    assert!(sim.height_m() <= 1.3, "low: {:.2} m", sim.height_m());
    assert!(r.reach_m >= 2.0, "runs along the ground: reach {:.2} m", r.reach_m);
    assert!(sim.layers() > 0, "layered stems: {}", sim.layers());
}

// ------------------------------------------- lot criteria on the real genomes (F8)

#[test]
fn f8_sticky_sage_flowers_in_july_september() {
    // salvia_glutinosa:if_flowering, July-September.
    let (days, open) = bloom_days(Simulation::new(Genome::by_id("salvia_glutinosa").expect("sticky sage"), 1), 2, 3);
    assert_eq!(days.len(), 3, "flowers every year: {days:?}");
    assert!(days.iter().all(|&d| (182..=273).contains(&d)), "full bloom in July-September: {days:?}");
    assert!(open > 10, "{open} open flowers");
}

#[test]
fn f8_clary_sage_rosette_then_flowers_and_dies_in_its_second_year() {
    // salvia_sclarea:if_life_form (monocarpic), itwiki_life_form (biennial).
    let mut sim = Simulation::new(Genome::by_id("salvia_sclarea").expect("clary"), 1);
    let (mut h1, mut fl1) = (0.0f32, false);
    for _ in 0..365 {
        sim.advance_days(1);
        h1 = h1.max(sim.height_m());
        fl1 |= sim.repro_stage() == ReproStage::Blooming;
    }
    assert!(!fl1 && h1 < 0.2, "year 1: a rosette ({h1:.2} m), no flower");
    let (mut h2, mut fl2) = (0.0f32, false);
    for _ in 0..365 {
        sim.advance_days(1);
        h2 = h2.max(sim.height_m());
        fl2 |= sim.repro_stage() == ReproStage::Blooming;
    }
    assert!(fl2 && (0.4..=1.1).contains(&h2), "year 2: flowering stem of {h2:.2} m (salvia_sclarea:if_height, dewiki_height)");
    assert_eq!(sim.vitality().cause, dendro_core::DeathCause::Monocarpic, "dies after fruiting");
}

#[test]
fn f8_field_rose_trails_and_layers() {
    // rosa_arvensis:if_height (1 m at most), dewiki_habit (trailing over several metres, rooting).
    let mut sim = Simulation::new(Genome::by_id("rosa_arvensis").expect("field rose"), 1);
    sim.advance_years(15);
    let r = sim.stem_report();
    assert!(sim.height_m() <= 1.0, "low: {:.2} m", sim.height_m());
    assert!(r.reach_m >= 2.0, "runs along the ground: reach {:.2} m", r.reach_m);
    assert!(sim.layers() > 0, "layered stems: {}", sim.layers());
}

#[test]
fn f8_dog_rose_stool_alive_at_100_years() {
    // Conception §7, F5: « souche vivante à 100 ans » (the genet lives up to 300 years, rosa_canina:dewiki_longevity).
    let mut sim = Simulation::new(Genome::by_id("rosa_canina").expect("dog rose"), 1);
    sim.advance_years(100);
    let r = sim.stem_report();
    assert!(sim.is_alive() && sim.vitality().death_age_years.is_none(), "the stool lives");
    assert!(r.living >= 2 && r.dead_total > 0, "renewed stems: {} living, {} dead", r.living, r.dead_total);
    assert!(sim.height_m() <= 5.0, "height {:.2} m", sim.height_m());
}
