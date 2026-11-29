//! Arc « fleurs, arbustes, arbrisseaux » (docs/fleurs/conception.md §7):
//! neutral defaults of the new trait blocks, then one test per lot.

use dendro_core::{FloralTraits, Genome, HabitTraits, PerennationTraits, ReproductionTraits, SpeciesCategory};

/// The trees: every registry species outside the arc's categories.
fn trees() -> Vec<Genome> {
    Genome::builtin().into_iter().filter(|g| !matches!(g.category, SpeciesCategory::Shrub | SpeciesCategory::Herb)).collect()
}

// ---------------------------------------------------------------- F1

#[test]
fn f1_new_blocks_default_to_the_former_behaviour() {
    let trees = trees();
    assert_eq!(trees.len(), 22, "the 22 trees of the registry");
    let r = ReproductionTraits::default();
    assert_eq!(r.bloom_window_doy, (40, 200, 170), "former hard-coded bloom window");
    assert_eq!((r.bloom_flushes_max, r.rebloom_after_cut, r.fruit_overwinter, r.ploidy), (1, 0.0, 0.0, 2));
    for g in &trees {
        assert!(g.habit.is_neutral(), "{}: habit", g.id);
        assert!(g.perennation.is_neutral(), "{}: perennation", g.id);
        assert!(g.floral.is_neutral(), "{}: floral", g.id);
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
    assert!(reg[first_new..].iter().all(|g| matches!(g.category, SpeciesCategory::Shrub | SpeciesCategory::Herb)));
    assert_eq!(SpeciesCategory::Shrub.label_fr(), "Arbustes et arbrisseaux");
    assert_eq!(SpeciesCategory::Herb.label_fr(), "Fleurs et herbacées");
}
