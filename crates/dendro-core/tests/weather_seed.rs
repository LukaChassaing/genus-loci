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

/// A weather calendar offset: a 3-year-old tree in calendar year 3 lives the same
/// year's rain as a seedling started in calendar year 3 (offset 3).
#[test]
fn year_offset_shares_the_calendar() {
    let mut old = Simulation::new(Genome::quercus_robur(), 5);
    assert!(old.reseed_weather_at(77, 0));
    old.advance_days(3 * 365);
    let mut young = Simulation::new(Genome::prunus_avium(), 6);
    assert!(young.reseed_weather_at(77, 3));
    let (mut same_rain, mut close_t) = (0, 0);
    for _ in 0..365 {
        old.advance_days(1);
        young.advance_days(1);
        let (a, b) = (old.weather(), young.weather());
        if a.precip_mm.to_bits() == b.precip_mm.to_bits() {
            same_rain += 1;
        }
        if (a.temp_c - b.temp_c).abs() < 0.05 {
            close_t += 1;
        }
    }
    assert_eq!(same_rain, 365, "rain is drawn per calendar day");
    assert!(close_t > 350, "temperatures converge within days: {close_t}");
    // Offset 0 is the plain weather seed, bit for bit.
    let mut a = Simulation::new(Genome::quercus_robur(), 9);
    let mut b = Simulation::new(Genome::quercus_robur(), 9);
    assert!(a.reseed_weather(4));
    assert!(b.reseed_weather_at(4, 0));
    assert_eq!(temps(&mut a, 400), temps(&mut b, 400));
}

/// A fork keeps the past and draws another future.
#[test]
fn fork_weather_keeps_past_changes_future() {
    let mut a = Simulation::new(Genome::quercus_robur(), 5);
    assert!(a.reseed_weather_at(8, 2));
    a.advance_days(500);
    let mut b = a.clone();
    let mut c = a.clone();
    assert_eq!(a.height_m().to_bits(), b.height_m().to_bits());
    b.fork_weather(9);
    let ta = temps(&mut a, 200);
    let tb = temps(&mut b, 200);
    let tc = temps(&mut c, 200);
    assert_eq!(ta, tc, "an unforked copy lives the same future");
    assert!(ta.iter().zip(&tb).filter(|(x, y)| x != y).count() > 150, "a fork lives another future");
}
