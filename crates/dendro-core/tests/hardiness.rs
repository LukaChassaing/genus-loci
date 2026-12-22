//! Winter cold below the species' hardiness (`crate::hardiness`).

use dendro_core::hardiness::frost_kill_radius_m;
use dendro_core::vitality::DeathCause;
use dendro_core::{Genome, Greenhouse, Simulation};

fn oak_with(cold_min_c: Option<f32>, seed: u64) -> Simulation {
    let mut g = Genome::quercus_robur();
    g.tolerances.cold_min_c = cold_min_c;
    Simulation::new(g, seed)
}

#[test]
fn killing_radius_grows_with_the_cold() {
    assert_eq!(frost_kill_radius_m(0.0), 0.0);
    assert_eq!(frost_kill_radius_m(2.9), 0.0);
    let mut prev = 0.0;
    for d in 3..20 {
        let r = frost_kill_radius_m(d as f32);
        assert!(r > prev, "{d}: {r}");
        prev = r;
    }
}

/// A limit the climate never reaches changes nothing (and an absent trait,
/// the default of every existing species, is the old behaviour).
#[test]
fn a_hardy_plant_is_unchanged() {
    let mut a = oak_with(None, 4);
    let mut b = oak_with(Some(-40.0), 4);
    a.advance_years(12);
    b.advance_years(12);
    assert_eq!(format!("{:?}", a.stats()), format!("{:?}", b.stats()));
    assert_eq!(b.cold_deficit_k(), 0.0);
}

/// A tender plant (wood damaged below 10 °C) left outside dies of the cold
/// within a few winters; the same plant in a heated greenhouse (12 °C at
/// night at least) never feels it and grows on.
#[test]
fn a_tender_plant_needs_the_greenhouse() {
    let mut out = oak_with(Some(10.0), 1);
    out.advance_years(3);
    assert!(!out.trunk_alive(), "{:?}", out.stats());
    assert_eq!(out.vitality().cause, DeathCause::Frost);

    let mut glass = oak_with(Some(10.0), 1);
    glass.set_greenhouse(Some(Greenhouse { heat_min_c: 12.0, vent_max_c: 30.0, rh: 0.7, irrigation: 1.0 }));
    for _ in 0..5 * 365 {
        glass.advance_days(1);
        assert_eq!(glass.cold_deficit_k(), 0.0);
    }
    let st = glass.stats();
    assert!(glass.trunk_alive() && st.leafy_shoots > 20 && st.dead_wood_nodes == 0, "{st:?}");
}

/// A hard winter freezes the crown of a half-hardy tree but not its stem:
/// the shoots below the frozen part sprout again and the tree recovers.
#[test]
fn a_frozen_crown_resprouts_below() {
    let mut s = oak_with(Some(-8.0), 2);
    let mut frozen = 0usize;
    for _ in 0..10 {
        s.advance_years(1);
        frozen = frozen.max(s.stats().dead_wood_nodes);
    }
    let st = s.stats();
    assert!(frozen > 50, "no dieback ({frozen})");
    assert!(s.trunk_alive() && st.leafy_shoots > 200, "{st:?}");
}
