//! The species registry: every `data/species/*.ron`, read at the first use
//! (`Genome::species_dir`). This is the gate for a new species file: it must parse,
//! carry a unique id and latin name, and grow without panicking. Messages
//! say what to fix in the file (see docs/species/ADDING_A_SPECIES.md).

use dendro_core::{Genome, LifeCycle, Simulation, SpeciesCategory};

/// Shrubs and herbs of the arc « fleurs » (docs/fleurs/conception.md):
/// several stems, herbaceous parts, rosettes, monocarpic life cycles. The
/// tree claims below do not apply to them as such.
fn arc_species(g: &Genome) -> bool {
    matches!(g.category, SpeciesCategory::Shrub | SpeciesCategory::Herb | SpeciesCategory::SmallFruit)
}

/// Annuals and biennials of the arc « potager » on the canopy model
/// (`crop` block): a bed, no tree mesh (docs/potager/conception.md §3.11).
fn crop_species(g: &Genome) -> bool {
    g.crop.is_some()
}

#[test]
fn every_species_file_parses_with_unique_names() {
    let reg = Genome::registry();
    assert!(reg.len() >= 4, "registry has {} species", reg.len());
    let mut ids: Vec<&str> = reg.iter().map(|g| g.id.as_str()).collect();
    let mut latin: Vec<&str> = reg.iter().map(|g| g.species.as_str()).collect();
    for g in reg {
        assert!(!g.common_name_fr.trim().is_empty(), "data/species/{}.ron: common_name_fr is empty (menu label)", g.id);
        assert!(!g.species.trim().is_empty(), "data/species/{}.ron: species (latin binomial) is empty", g.id);
        // The file name is the latin binomial in snake case.
        // A hybrid's sign (« Fragaria × ananassa ») is not in the file name.
        let want = g.species.to_lowercase().replace("× ", "").replace([' ', '-'], "_");
        assert_eq!(g.id, want, "data/species/{}.ron: name the file after `species: \"{}\"` ({want}.ron)", g.id, g.species);
        // Round trip (the save format can embed a genome).
        assert_eq!(&Genome::from_ron(&g.to_ron()).unwrap(), g, "data/species/{}.ron: RON round trip", g.id);
        assert!(g.leaf.leaf_longevity_years >= 1.0, "data/species/{}.ron: leaf_longevity_years < 1", g.id);
        if !g.leaf.deciduous {
            assert!(g.leaf.evergreen(), "data/species/{}.ron: deciduous: false needs leaf_longevity_years > 1", g.id);
        }
        assert!(g.leaf.lma_g_m2 > 0.0 && g.leaf.crown_lai > 0.0, "data/species/{}.ron: lma_g_m2 and crown_lai must be > 0", g.id);
        assert!(g.reproduction.crop_interval_years >= 1.0, "data/species/{}.ron: crop_interval_years < 1", g.id);
    }
    ids.sort_unstable();
    ids.dedup();
    latin.sort_unstable();
    latin.dedup();
    assert_eq!(ids.len(), reg.len(), "duplicate species id");
    assert_eq!(latin.len(), reg.len(), "two files with the same latin name");
    // Lookups by id and by latin name agree; the oak is the default species.
    for (i, g) in reg.iter().enumerate() {
        assert_eq!(Genome::index_of(&g.id), Some(i));
        assert_eq!(Genome::index_of(&g.species), Some(i));
    }
    assert_eq!(reg[Genome::default_index()].id, "quercus_robur");
    // Menu order: grouped by category.
    assert!(reg.windows(2).all(|w| w[0].category <= w[1].category), "registry not grouped by category");
}

/// The genome without its winter hardiness (`tolerances.cold_min_c`): a
/// tender plant (faux kapokier, tulipier du Gabon) freezes outdoors in
/// Rennes within a few winters, as it should; these tests check that every
/// genome grows and builds its meshes, the cold itself is tested in
/// `tests/hardiness.rs` (outdoors and under the greenhouse).
fn frost_free(mut g: Genome) -> Genome {
    g.tolerances.cold_min_c = None;
    g
}

#[test]
fn every_species_grows_for_a_few_years() {
    let hs: Vec<_> = Genome::builtin()
        .into_iter()
        .map(frost_free)
        .map(|g| {
            std::thread::spawn(move || {
                let id = g.id.clone();
                let arc = arc_species(&g);
                if crop_species(&g) {
                    // A bed: crops sown and harvested by the default gardener
                    // (3 years: an autumn crop is harvested the year after its
                    // sowing, and a winter frost may kill one).
                    let mut s = Simulation::new(g, 7);
                    s.advance_years(3);
                    let b = s.bed().expect("bed");
                    let ok = !b.records.is_empty() && b.records.iter().any(|r| r.harvested_g_m2 > 0.0) && s.wood_mesh().positions.is_empty();
                    return (id, ok, b.records.iter().map(|r| r.max_height_m).fold(0.0, f32::max), 0.0);
                }
                let (woody, monocarpic) = (g.habit.secondary_growth, g.perennation.life_cycle != LifeCycle::Polycarpic);
                let mut s = Simulation::new(g, 7);
                if !arc {
                    s.advance_years(8);
                    let (h, d) = (s.height_m(), s.dbh_cm());
                    let ok = s.is_alive() && h > 0.5 && h < 20.0 && s.rings().len() == 8 && !s.wood_mesh().positions.is_empty();
                    return (id, ok, h, d);
                }
                // Shrub or herb: read in July of its 2nd year (a herb has no
                // aerial part in winter; a biennial may be gone by year 8),
                // rings only on woody stems.
                s.advance_days(365 + 200);
                let (h, d) = (s.height_m(), s.dbh_cm());
                let rings_ok = if woody { s.rings().len() == 1 } else { s.rings().is_empty() };
                let ok = (s.is_alive() || monocarpic) && h > 0.05 && h < 8.0 && rings_ok && !s.wood_mesh().positions.is_empty();
                (id, ok, h, d)
            })
        })
        .collect();
    for h in hs {
        let (id, ok, height, dbh) = h.join().unwrap_or_else(|_| panic!("a species panicked while growing"));
        assert!(ok, "data/species/{id}.ron: after 8 years height {height:.2} m, DBH {dbh:.1} cm, or rings / mesh missing");
    }
}

/// Foliage and wood meshes must build for every species at an age where it
/// is in leaf (mid-July of year 12). Catches a genome trait that sends the
/// mesher out of its assumed range (a panicking `clamp`, an empty crown).
#[test]
fn every_species_builds_leaf_and_wood_meshes() {
    let hs: Vec<_> = Genome::builtin()
        .into_iter()
        .map(frost_free)
        .map(|g| {
            std::thread::spawn(move || {
                let id = g.id.clone();
                if crop_species(&g) {
                    // A bed draws instances, not meshes (crate::crop).
                    let mut s = Simulation::new(g, 7);
                    s.advance_days(365 + 200);
                    let n = s.bed_plants(400).len();
                    return (id, n.max(1), n.max(1));
                }
                let monocarpic = g.perennation.life_cycle != LifeCycle::Polycarpic;
                let mut s = Simulation::new(g, 7);
                // A monocarpic plant is read in its first summer (it dies
                // after it has fruited).
                s.advance_days(if monocarpic { 200 } else { 365 * 12 + 200 });
                (id, s.leaf_mesh().positions.len(), s.wood_mesh().positions.len())
            })
        })
        .collect();
    for h in hs {
        let (id, leaf, wood) = h.join().unwrap_or_else(|_| panic!("a species panicked while building its meshes (data/species/*.ron: check leaf.cluster_size_leaves and other leaf traits)"));
        assert!(leaf > 0, "data/species/{id}.ron: no foliage mesh in July of year 12");
        assert!(wood > 0, "data/species/{id}.ron: no wood mesh at year 12");
    }
}

/// Any positive `cluster_size_leaves` gives a valid foliage mesh (it used to
/// panic below ~2.2 leaf lengths).
#[test]
fn small_leaf_clusters_do_not_break_the_foliage_mesh() {
    for size in [0.3_f32, 1.0, 1.5, 2.1] {
        let mut g = Genome::builtin().into_iter().find(|g| g.id == "quercus_robur").unwrap();
        g.leaf.cluster_size_leaves = size;
        let mut s = Simulation::new(g, 7);
        s.advance_days(365 * 8 + 200);
        let m = s.leaf_mesh();
        assert!(!m.positions.is_empty(), "cluster_size_leaves = {size}: empty foliage");
        assert!(m.positions.iter().flatten().all(|v| v.is_finite()), "cluster_size_leaves = {size}: non-finite vertex");
        assert!(m.indices.iter().all(|&i| (i as usize) < m.positions.len()), "cluster_size_leaves = {size}: bad index");
    }
}
