//! Arc « fruits et légumes », lot P7 : les petits fruits pérennes, au modèle
//! par bourgeons et au genet multicaule de l'arc « fleurs »
//! (docs/potager/conception.md §8). Médiane de 5 graines.

use dendro_core::{ClimateParams, FlowerKind, Genome, Simulation, SoilProfile};

fn genome(id: &str) -> Genome {
    Genome::by_id(id).unwrap_or_else(|| panic!("data/species/{id}.ron"))
}

fn median(mut v: Vec<f32>) -> f32 {
    v.sort_by(|a, b| a.partial_cmp(b).unwrap());
    v[v.len() / 2]
}

/// Raspberry (non-remontant): no fruit on the first-year canes; fruits on
/// the canes in their second year [rubus_idaeus:enwiki_fruiting_canes]; a
/// cane lives two years at most.
#[test]
fn p7_raspberry_fruits_on_second_year_canes() {
    let mut first_year = Vec::new();
    let mut later = Vec::new();
    let mut oldest = 0u32;
    for seed in 1..=5u64 {
        let mut s = Simulation::new(genome("rubus_idaeus"), seed);
        let mut max_first = 0usize;
        let mut max_later = 0usize;
        for day in 0..(6 * 365) {
            s.advance_days(1);
            let doy = day % 365;
            if (150..260).contains(&doy) {
                let n = s.flower_instances().iter().filter(|f| f.kind == FlowerKind::Fruit).count();
                if day < 365 {
                    max_first = max_first.max(n);
                } else {
                    max_later = max_later.max(n);
                }
            }
        }
        first_year.push(max_first as f32);
        later.push(max_later as f32);
        oldest = oldest.max(s.stem_report().death_ages.iter().copied().max().unwrap_or(0));
    }
    assert_eq!(median(first_year.clone()), 0.0, "fruits on first-year canes: {first_year:?}");
    assert!(median(later.clone()) > 10.0, "fruits on second-year canes: {later:?}");
    assert!(oldest <= 2, "a cane lived {oldest} years");
}

/// Highbush blueberry: pH 4.5-5.5 [vaccinium_corymbosum:enwiki_soil_ph]; it
/// declines on a calcareous soil (rendzina) and grows on an acid one (podzol).
#[test]
fn p7_blueberry_declines_on_calcareous_soil() {
    let grow = |soil: SoilProfile| {
        median(
            (1..=5u64)
                .map(|seed| {
                    let mut s = Simulation::with_site(genome("vaccinium_corymbosum"), seed, ClimateParams::default(), soil.clone());
                    s.advance_days(8 * 365 + 200);
                    s.stats().leafy_shoots as f32
                })
                .collect(),
        )
    };
    let acid = grow(SoilProfile::sandy_podzol());
    let chalk = grow(SoilProfile::shallow_rendzina());
    assert!(chalk < 0.5 * acid, "leafy shoots: rendzina {chalk}, podzol {acid}");
}

/// Strawberry: 30 vernalising days around 3 degC (STICS, prototype;
/// [fragaria_ananassa:stics_jvc], [stics_tfroid]) — lot P3 criterion.
#[test]
fn p3_strawberry_needs_30_vernalising_days() {
    let v = genome("fragaria_ananassa").vernalisation.expect("strawberry vernalisation");
    let mut sum = 0.0;
    for d in 1..=30 {
        sum += v.day_value(3.0);
        if d < 30 {
            assert!(v.progress(sum) < 1.0);
        }
    }
    assert!((v.progress(sum) - 1.0).abs() < 1e-6);
    assert_eq!(v.day_value(7.0), 0.0);
}

/// Strawberry: runners on the ground make clonal daughter plants (form F,
/// [fragaria_ananassa:bbch_stolons]).
#[test]
fn p7_strawberry_makes_runners() {
    let mut s = Simulation::new(genome("fragaria_ananassa"), 2);
    s.advance_years(3);
    let r = s.stem_report();
    assert!(s.suckers() >= 3 && r.living >= 4, "{} runners, {} rosettes", s.suckers(), r.living);
    assert!(r.spread_m > 0.2, "daughter plants spread {} m", r.spread_m);
}

/// Grapevine on a trellis (form H): the stem is tied up to the wire and the
/// canes run along it; without the support the liana lies on the ground.
#[test]
fn p7_grapevine_is_trained_on_its_wire() {
    let g = genome("vitis_vinifera");
    let mut on = Simulation::new(g.clone(), 3);
    on.advance_years(4);
    let mut free_g = g.clone();
    free_g.habit.support_height_m = 0.0;
    let mut off = Simulation::new(free_g, 3);
    off.advance_years(4);
    assert!(on.height_m() > 0.8, "trellised vine {} m", on.height_m());
    assert!(off.height_m() < 0.6 * on.height_m(), "vine without support {} m vs {} m", off.height_m(), on.height_m());
}
