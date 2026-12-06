//! Separate weather seed (`Simulation::reseed_weather`), used by the game's simulator
//! to forecast the same plant under other weather draws.

use dendro_core::{Genome, Simulation};

fn temps(sim: &mut Simulation, days: u32) -> Vec<f32> {
    (0..days)
        .map(|_| {
            sim.advance_days(1);
            sim.temperature_c()
        })
        .collect()
}

/// Reseeding with the plant seed changes nothing: same weather, same tree, bit for bit.
#[test]
fn same_weather_seed_is_identical() {
    let mut a = Simulation::new(Genome::quercus_robur(), 11);
    let mut b = Simulation::new(Genome::quercus_robur(), 11);
    assert!(b.reseed_weather(11));
    assert_eq!(temps(&mut a, 3 * 365), temps(&mut b, 3 * 365));
    assert_eq!(a.height_m().to_bits(), b.height_m().to_bits());
}

/// Another weather seed draws other weather; the plant seed is kept.
#[test]
fn other_weather_seed_changes_weather_only() {
    let mut a = Simulation::new(Genome::quercus_robur(), 11);
    let mut b = Simulation::new(Genome::quercus_robur(), 11);
    assert!(b.reseed_weather(12));
    assert_eq!(a.seed(), b.seed());
    let (ta, tb) = (temps(&mut a, 365), temps(&mut b, 365));
    assert!(ta.iter().zip(&tb).filter(|(x, y)| x != y).count() > 300, "weather should differ on most days");
    // The same weather seed as another plant gives that plant's weather.
    let mut c = Simulation::new(Genome::quercus_robur(), 12);
    assert_eq!(tb, temps(&mut c, 365));
}

/// Only on day 0: once weather was drawn, reseeding is refused.
#[test]
fn reseed_refused_after_day_zero() {
    let mut a = Simulation::new(Genome::quercus_robur(), 3);
    a.advance_days(1);
    assert!(!a.reseed_weather(4));
}
