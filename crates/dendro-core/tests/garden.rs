//! Arc « fruits et légumes » : le modèle de couvert d'une planche
//! (`crate::crop`, `crate::soil_extra`), lots P1 à P4 et P6 de
//! docs/potager/conception.md §8. Les seuils des tests sont les critères de
//! fin de lot de la conception, ou des propriétés des équations.

use dendro_core::crop::{self, CropEnd, GardenAction};
use dendro_core::{ClimateParams, Genome, Simulation};

fn genome(id: &str) -> Genome {
    Genome::by_id(id).unwrap_or_else(|| panic!("data/species/{id}.ron"))
}

// ------------------------------------------------------------------ P1

/// STICS Eq. 3.2 (Beaudoin et al. 2023): 0 below tdmin, T - tdmin up to
/// tdmax, linear decline to 0 at tcxstop.
#[test]
fn p1_development_units_follow_stics_eq_3_2() {
    let (tdmin, tdmax, tcx) = (10.0, 30.0, 35.0);
    assert_eq!(crop::udev(5.0, tdmin, tdmax, tcx), 0.0);
    assert_eq!(crop::udev(10.0, tdmin, tdmax, tcx), 0.0);
    assert!((crop::udev(20.0, tdmin, tdmax, tcx) - 10.0).abs() < 1e-6);
    // Above tdmax: (tdmax - tdmin)(T - tcxstop)/(tdmax - tcxstop).
    assert!((crop::udev(32.0, tdmin, tdmax, tcx) - 12.0).abs() < 1e-5);
    assert!((crop::udev(30.0, tdmin, tdmax, tcx) - 20.0).abs() < 1e-5);
    assert_eq!(crop::udev(35.0, tdmin, tdmax, tcx), 0.0);
    assert_eq!(crop::udev(40.0, tdmin, tdmax, tcx), 0.0);
}

/// A lettuce bed: the default gardener sows on the genome's day, the crop
/// emerges, grows and is harvested; no tree mesh is drawn for a bed.
#[test]
fn p1_a_lettuce_emerges_grows_and_is_harvested() {
    let g = genome("lactuca_sativa");
    let sow = g.crop.as_ref().unwrap().sowing_doy as u64;
    let mut s = Simulation::new(g, 3);
    s.advance_days(250);
    let b = s.bed().expect("a crop genome makes a bed");
    let r = b.records.first().expect("a harvested crop");
    assert_eq!(r.sow_day + 1, sow, "sown on the calendar day");
    assert!(r.emergence_day.unwrap() > r.sow_day && r.emergence_day.unwrap() < r.sow_day + 20);
    assert_eq!(r.end, CropEnd::Harvested);
    assert!(r.harvested_g_m2 > 100.0, "harvest {} g/m2", r.harvested_g_m2);
    assert!(r.max_height_m > 0.2 && r.max_height_m <= 0.31, "height {}", r.max_height_m);
    assert!(s.wood_mesh().positions.is_empty() && s.leaf_mesh().positions.is_empty() && s.rings().is_empty());
    assert!(s.is_alive());
}

/// The gardener's actions are logged and replayed: a save of a bed sown by
/// hand, watered and mulched lands on the same state.
#[test]
fn p1_a_sowing_log_replays_to_the_same_state() {
    let g = genome("raphanus_sativus");
    let mut s = Simulation::new(g, 5);
    s.garden(GardenAction::Auto(false));
    s.advance_days(120);
    assert!(s.sow(None, 60.0, false));
    s.advance_days(10);
    s.garden(GardenAction::Water(15.0));
    s.garden(GardenAction::Mulch(0.8));
    s.advance_days(40);
    s.garden(GardenAction::Harvest);
    s.advance_days(30);
    let file = dendro_core::SaveFile::capture(&s, "planche", 0);
    let back = dendro_core::SaveFile::from_ron(&file.to_ron()).unwrap().replay().unwrap();
    assert_eq!(back.state_hash(), s.state_hash());
    let r = &s.bed().unwrap().records;
    assert_eq!(r.len(), 1);
    assert!(r[0].harvested_g_m2 > 0.0 && (r[0].density - 60.0).abs() < 1e-6);
}

/// Bench of the conception (§3.11, lot P1): 20 beds for 10 years stay far
/// below one oak century.
#[test]
#[ignore]
fn performance_garden_10_years() {
    let ids = ["lactuca_sativa", "solanum_lycopersicum", "solanum_tuberosum", "daucus_carota", "lathyrus_oleraceus"];
    let t = std::time::Instant::now();
    for k in 0..20 {
        let mut s = Simulation::new(genome(ids[k % ids.len()]), k as u64);
        s.advance_years(10);
        assert!(!s.bed().unwrap().records.is_empty());
    }
    let dt = t.elapsed().as_secs_f64();
    eprintln!("20 planches x 10 ans : {dt:.2} s");
    assert!(dt < 2.0, "{dt:.2} s");
}

// ------------------------------------------------------------------ P2

/// Soil temperature (STICS §10.2): the daily amplitude is damped with depth,
/// so the day-to-day swing of the deep layers is smaller.
#[test]
fn p2_soil_temperature_is_damped_with_depth() {
    assert!(dendro_core::soil_extra::SoilExtra::damping(0.0) == 1.0);
    assert!(dendro_core::soil_extra::SoilExtra::damping(0.1) < dendro_core::soil_extra::SoilExtra::damping(0.05));
    let mut s = Simulation::new(genome("lactuca_sativa"), 2);
    s.advance_days(150);
    let mut series: Vec<Vec<f32>> = Vec::new();
    for _ in 0..60 {
        s.advance_days(1);
        series.push(s.soil_temperatures());
    }
    let swing = |k: usize| series.windows(2).map(|w| (w[1][k] - w[0][k]).abs()).sum::<f32>() / 59.0;
    let n = series[0].len();
    assert!(n > 5);
    assert!(swing(0) > swing(3) && swing(3) > swing(n - 1), "swings {} {} {}", swing(0), swing(3), swing(n - 1));
    // Summer: the topsoil is warm.
    assert!(series[30][0] > 10.0 && series[30][0] < 30.0, "{:?}", series[30]);
}

/// The stylised nitrogen balance closes: mineral N now = mineralised +
/// residues mineralised - leached - taken up.
#[test]
fn p2_the_nitrogen_balance_closes() {
    let mut s = Simulation::new(genome("lathyrus_oleraceus"), 4);
    s.advance_years(4);
    let b = s.bed().unwrap();
    let t = &b.soil.totals;
    let n: f32 = s.soil_mineral_n().iter().sum();
    let expect = t.mineralised + t.residue_mineralised - t.leached - t.uptake;
    assert!((n - expect).abs() < 0.01 * t.mineralised.max(1.0), "N {n} expected {expect} ({t:?})");
    assert!(t.leached > 0.0 && t.uptake > 0.0 && t.residue_added > 0.0);
}

// ------------------------------------------------------------------ P3

/// Carrot: emergence in 7 ± 2 days at 20 degC of soil
/// [daucus_carota:harrington_emergence_20c] (P3 criterion).
#[test]
fn p3_carrot_emerges_in_7_days_at_20_degrees() {
    let t = genome("daucus_carota").crop.unwrap();
    let d = crop::emergence_days_at(&t, 20.0).unwrap();
    assert!((5..=9).contains(&d), "{d} days");
    // Colder soil, slower emergence; under the minimum, none.
    assert!(crop::emergence_days_at(&t, 10.0).unwrap() > d);
    assert!(crop::emergence_days_at(&t, 4.0).is_none());
}

/// Long-day onion: bulbing at Rennes (day length > 14 h from late April),
/// not under a 12 h day (P3 criterion).
#[test]
fn p3_long_day_onion_bulbs_at_rennes_not_under_12_hours() {
    let g = genome("allium_cepa");
    let at = |lat: f32| {
        let c = ClimateParams { latitude_deg: lat, ..ClimateParams::default() };
        let mut s = Simulation::with_climate(g.clone(), 1, c);
        s.advance_days(300);
        let b = s.bed().unwrap();
        b.records.first().and_then(|r| r.drp_day).or_else(|| b.crop.as_ref().and_then(|c| c.drp_day))
    };
    let rennes = at(48.07).expect("bulbing at Rennes");
    assert!((100..200).contains(&(rennes % 365)), "bulbing day {}", rennes % 365 + 1);
    assert!(at(5.0).is_none(), "no bulbing under a 12 h day");
}

/// Four-threshold frost (STICS §4.4.4.1).
#[test]
fn p3_frost_damage_has_four_thresholds() {
    let f = |t| crop::frost_damage(t, 0.0, 0.0, -4.0, -5.0);
    assert_eq!(f(1.0), 0.0);
    assert!((f(0.0) - 0.0).abs() < 1e-6 || (f(0.0) - 0.1).abs() < 1e-6);
    assert!((f(-4.0) - 0.9).abs() < 1e-5);
    assert_eq!(f(-5.0), 1.0);
    assert!(f(-2.0) > 0.1 && f(-2.0) < 0.9);
}

/// A late frost kills transplanted tomatoes (STICS tletale -5 degC): the
/// crop ends by frost when the night falls below it.
#[test]
fn p3_tomatoes_die_in_the_autumn_frost_or_are_harvested() {
    let mut s = Simulation::new(genome("solanum_lycopersicum"), 8);
    s.advance_years(3);
    for r in &s.bed().unwrap().records {
        assert!(matches!(r.end, CropEnd::Harvested | CropEnd::Frost));
        assert!(r.harvested_g_m2 > 0.0);
    }
}

// ------------------------------------------------------------------ P4

/// Potato: yield within the published 25-44 t/ha
/// [solanum_tuberosum:frwiki_yield_europe_2024, dewiki_yield_germany_2023]
/// (calibrated on dewiki_yield_germany: rue_equiv), median of 5 seeds.
#[test]
fn p4_potato_yield_is_within_25_44_t_ha() {
    let mut v: Vec<f32> = (1..=5u64)
        .map(|seed| {
            let mut s = Simulation::new(genome("solanum_tuberosum"), seed);
            s.advance_years(3);
            let r = &s.bed().unwrap().records;
            r.iter().map(|r| r.harvested_g_m2 / 100.0).sum::<f32>() / r.len() as f32
        })
        .collect();
    v.sort_by(|a, b| a.partial_cmp(b).unwrap());
    assert!((25.0..=44.0).contains(&v[2]), "median {} t/ha ({v:?})", v[2]);
}

/// Field tomato: fruits of different ages on the same plants, coloured by
/// cohort (green to red), and the boxcar train conserves mass.
#[test]
fn p4_tomato_bears_fruits_of_different_ages() {
    let g = genome("solanum_lycopersicum");
    let mut s = Simulation::new(g.clone(), 2);
    // Late August of the first year.
    s.advance_days(236);
    let b = s.bed().unwrap();
    let c = b.crop.as_ref().expect("tomatoes in place");
    let ages: Vec<f32> = c.fruits.iter().map(|f| f.age).collect();
    assert!(c.fruits.len() >= 2, "cohorts {ages:?}");
    let spread = ages.iter().cloned().fold(f32::MIN, f32::max) - ages.iter().cloned().fold(f32::MAX, f32::min);
    assert!(spread > 100.0, "ages {ages:?}");
    // Standing fruit mass = sum of the cohorts.
    let standing: f32 = c.fruits.iter().map(|f| f.n * f.mass).sum();
    assert!((standing - c.organ).abs() < 1e-2 * c.organ.max(1.0), "{standing} vs {}", c.organ);
    assert!(c.organ + c.harvested <= c.organ_cum + 1e-2);
    // Drawn fruits: several colours.
    let p = s.bed_produce(2000);
    assert!(p.len() > 10);
    let reds = p.iter().filter(|f| f.color[0] > 0.6 && f.color[1] < 0.4).count();
    let greens = p.iter().filter(|f| f.color[1] > f.color[0]).count();
    assert!(reds > 0 && greens > 0, "{reds} red, {greens} green of {}", p.len());
}

/// Underground organs are drawn below the ground (cut-away of the soil).
#[test]
fn p4_tubers_and_roots_are_drawn_underground() {
    for (id, day) in [("solanum_tuberosum", 210), ("daucus_carota", 200)] {
        let mut s = Simulation::new(genome(id), 1);
        s.advance_days(day);
        let p = s.bed_produce(500);
        assert!(!p.is_empty(), "{id}: no organ drawn");
        assert!(p.iter().all(|o| o.underground && o.pos[1] < 0.0), "{id}");
    }
}

// ------------------------------------------------------------------ P6

/// Pea: share of its N from fixation near 70 % [lathyrus_oleraceus:
/// frwiki_n_fixation_share]: within 50-90 %, median of 5 seeds x 3 crops.
#[test]
fn p6_pea_fixes_most_of_its_nitrogen() {
    let mut shares = Vec::new();
    for seed in 1..=5u64 {
        let mut s = Simulation::new(genome("lathyrus_oleraceus"), seed);
        s.advance_years(3);
        for r in &s.bed().unwrap().records {
            shares.push(r.n_fixed / (r.n_fixed + r.n_uptake).max(1e-3));
        }
    }
    shares.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let m = shares[shares.len() / 2];
    assert!((0.5..=0.9).contains(&m), "median share {m} ({shares:?})");
}

/// Rotation: a crop sown after broad beans finds more mineral N (0-0.9 m)
/// than one sown on the same day after a crop that left no residue N.
#[test]
fn p6_more_nitrogen_after_broad_beans() {
    let after = |first: &str| {
        let mut s = Simulation::new(genome("brassica_oleracea"), 6);
        s.garden(GardenAction::Auto(false));
        s.advance_days(305);
        assert!(s.sow(Some(first), 0.0, first != "vicia_faba"));
        s.advance_days(365 - 305 + 180);
        s.garden(GardenAction::Harvest);
        s.garden(GardenAction::Clear);
        s.advance_days(60);
        s.soil_mineral_n_to(0.9)
    };
    let faba = after("vicia_faba");
    let leek = after("allium_ampeloprasum");
    assert!(faba > leek + 10.0, "N after faba {faba:.0}, after leek {leek:.0} kg/ha");
}

/// Mulch damps the daily swing of the soil temperature without shifting its
/// mean: over a summer, a mulched bed stays within 2 degC of a bare one on
/// average (it drifted ~15 degC below, frozen in July, before 2026-12-09),
/// and its day-to-day changes are smaller.
#[test]
fn p2_mulch_damps_the_soil_temperature_without_freezing_it() {
    let run = |mulch: f32| -> Vec<f32> {
        let mut s = Simulation::new(genome("solanum_lycopersicum"), 31);
        s.garden(GardenAction::Auto(false));
        s.advance_days(75);
        assert!(s.sow(None, 3.0, false));
        s.garden(GardenAction::Mulch(mulch));
        let mut top = Vec::new();
        for _ in 0..120 {
            s.advance_days(1);
            top.push(s.soil_temperatures()[0]);
        }
        top
    };
    let bare = run(0.0);
    let mulched = run(0.8);
    let mean = |v: &[f32]| v.iter().sum::<f32>() / v.len() as f32;
    let swing = |v: &[f32]| v.windows(2).map(|w| (w[1] - w[0]).abs()).sum::<f32>() / (v.len() - 1) as f32;
    assert!((mean(&mulched) - mean(&bare)).abs() < 2.0, "mean {} vs {}", mean(&mulched), mean(&bare));
    assert!(mean(&mulched) > 5.0, "a mulched bed is not frozen in summer: {}", mean(&mulched));
    assert!(swing(&mulched) < swing(&bare), "swing {} vs {}", swing(&mulched), swing(&bare));
}
