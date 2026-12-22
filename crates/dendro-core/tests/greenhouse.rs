//! The simplified greenhouse (`climate::Greenhouse`): set points, no rain,
//! humidity lowers the evaporative demand; a tomato sown early does better.

use dendro_core::crop::GardenAction;
use dendro_core::{Genome, Greenhouse, Simulation};

fn tomato(seed: u64) -> Simulation {
    let mut s = Simulation::new(Genome::by_id("solanum_lycopersicum").expect("tomato"), seed);
    s.garden(GardenAction::Auto(false));
    s
}

#[test]
fn set_points_hold_and_no_rain() {
    let g = Greenhouse { heat_min_c: 8.0, vent_max_c: 28.0, rh: 0.7, irrigation: 0.0 };
    let mut s = tomato(3);
    s.set_greenhouse(Some(g));
    let mut rained = false;
    for _ in 0..365 {
        s.advance_days(1);
        let w = s.weather();
        assert!(w.tmin_c >= 8.0 - 1e-3 && w.tmax_c <= 28.0 + 1e-3, "{w:?}");
        rained |= w.precip_mm > 0.0;
        assert_eq!(w.gust_ms, 0.0);
    }
    assert!(!rained, "no rain under glass");
}

#[test]
fn humid_air_lowers_the_demand() {
    let mut dry = tomato(5);
    let mut wet = tomato(5);
    dry.set_greenhouse(Some(Greenhouse { heat_min_c: 10.0, vent_max_c: 26.0, rh: 0.3, irrigation: 0.0 }));
    wet.set_greenhouse(Some(Greenhouse { heat_min_c: 10.0, vent_max_c: 26.0, rh: 0.85, irrigation: 0.0 }));
    let (mut pd, mut pw) = (0.0, 0.0);
    for _ in 0..365 {
        dry.advance_days(1);
        wet.advance_days(1);
        pd += dry.weather().pet_mm;
        pw += wet.weather().pet_mm;
    }
    assert!(pw < 0.5 * pd, "humid {pw} vs dry {pd}");
}

/// Sown on 1 March, watered weekly: under a heated greenhouse the tomatoes
/// carry more organ mass by mid-June than in open air.
#[test]
fn an_early_tomato_does_better_under_glass() {
    let grow = |glass: bool| {
        let mut s = tomato(7);
        if glass {
            s.set_greenhouse(Some(Greenhouse { heat_min_c: 12.0, vent_max_c: 28.0, rh: 0.7, irrigation: 0.0 }));
        }
        s.advance_days(59);
        s.garden(GardenAction::Sow { species: 0, density: 0.0, transplant: false });
        for _ in 0..15 {
            s.advance_days(7);
            s.garden(GardenAction::Water(15.0));
        }
        let c = s.bed().unwrap().crop.as_ref().unwrap();
        c.organ + c.harvested
    };
    let (open, glass) = (grow(false), grow(true));
    assert!(glass > open, "glass {glass} vs open {open}");
}

/// Without a greenhouse nothing changes (the default).
#[test]
fn default_is_open_air() {
    let s = tomato(1);
    assert!(s.greenhouse().is_none());
}

/// A tree under a greenhouse with automatic watering keeps a moist soil
/// through the summer; without it (no rain under glass) the soil dries.
#[test]
fn automatic_watering_keeps_a_tree_watered() {
    let grow = |irrigation: f32| {
        let mut s = Simulation::new(Genome::prunus_avium(), 21);
        s.set_greenhouse(Some(Greenhouse { heat_min_c: 12.0, vent_max_c: 30.0, rh: 0.7, irrigation }));
        s.advance_days(3 * 365 + 200);
        s.soil_water()
    };
    let (dry, watered) = (grow(0.0), grow(1.0));
    assert!(watered > 0.5 && watered > dry + 0.3, "watered {watered} vs dry {dry}");
}
