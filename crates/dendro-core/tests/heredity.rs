//! Heredity of the laboratory (`dendro_core::heredity`, roadmap M6).

use dendro_core::{Breeding, Genome, Heredity, Simulation};

fn z(v: &[(&str, f32)]) -> Breeding {
    v.iter().map(|(k, x)| (k.to_string(), *x)).collect()
}

/// Zero genetic values give every species back unchanged.
#[test]
fn zero_values_leave_every_species_unchanged() {
    let h = Heredity::get();
    let zero = z(&[("precocite", 0.0), ("vigueur", 0.0), ("fruits", 0.0), ("floraison", 0.0)]);
    for g in Genome::registry() {
        assert_eq!(&h.express(g, &Breeding::new()), g, "{}", g.species);
        assert_eq!(&h.express(g, &zero), g, "{}", g.species);
    }
}

/// Every species has at least one heritable axis, and beds only crop axes.
#[test]
fn every_species_has_axes() {
    let h = Heredity::get();
    for g in Genome::registry() {
        let axes = h.axes_for(g);
        assert!(!axes.is_empty(), "{} has no heritable axis", g.species);
        if g.crop.is_some() {
            assert!(axes.iter().all(|a| a.id != "floraison"), "{}: a bed has no tree bloom", g.species);
        }
    }
}

/// An early cherry needs fewer degree-days to bloom; a vigorous one longer shoots.
#[test]
fn express_moves_the_mapped_traits() {
    let h = Heredity::get();
    let g = Genome::registry()[Genome::index_of("prunus_avium").unwrap()].clone();
    let e = h.express(&g, &z(&[("precocite", 2.0), ("vigueur", 1.0)]));
    assert!(e.reproduction.bloom_gdd < g.reproduction.bloom_gdd);
    assert!(e.phenology.gdd_budburst < g.phenology.gdd_budburst);
    assert!(e.architecture.max_shoot_length_m > g.architecture.max_shoot_length_m);
    assert_eq!(e.reproduction.flower_density, g.reproduction.flower_density);
    // Bounded: 10 sigma acts as max_sigma.
    let b = h.express(&g, &z(&[("precocite", 10.0)]));
    let m = h.express(&g, &z(&[("precocite", h.max_sigma)]));
    assert_eq!(b, m);
}

/// Exit criterion of M6: the offspring of two cherries follow the midparent
/// value with the segregation variance V_A / 2. With N = 4000 offspring the
/// standard error of the mean is sqrt(0.5 / N) = 0.011 and that of the
/// variance about 0.5 x sqrt(2 / N) = 0.011: bounds of 4 standard errors.
#[test]
fn offspring_follow_the_midparent() {
    let h = Heredity::get();
    let a = z(&[("precocite", 1.6), ("fruits", -0.4)]);
    let b = z(&[("precocite", 0.4), ("fruits", 1.2)]);
    let mid = h.midparent(&a, &b);
    let n = 4000;
    for axis in ["precocite", "fruits", "vigueur"] {
        let m = mid[axis];
        let xs: Vec<f64> = (0..n).map(|i| h.offspring(&mid, 1000 + i as u64, 1)[axis] as f64).collect();
        let mean = xs.iter().sum::<f64>() / n as f64;
        let var = xs.iter().map(|x| (x - mean).powi(2)).sum::<f64>() / (n - 1) as f64;
        assert!((mean - m as f64).abs() < 4.0 * (0.5 / n as f64).sqrt(), "{axis}: mean {mean} vs {m}");
        assert!((var - 0.5).abs() < 4.0 * 0.5 * (2.0 / n as f64).sqrt(), "{axis}: variance {var}");
    }
    // A bed of 9 plants: variance of the mean 1 / 18.
    let xs: Vec<f64> = (0..n).map(|i| h.offspring(&mid, 9000 + i as u64, 9)["vigueur"] as f64).collect();
    let mean = xs.iter().sum::<f64>() / n as f64;
    let var = xs.iter().map(|x| (x - mean).powi(2)).sum::<f64>() / (n - 1) as f64;
    let v = 1.0 / 18.0;
    assert!((var - v).abs() < 4.0 * v * (2.0 / n as f64).sqrt(), "bed variance {var}");
}

/// A genome edit moves one axis by edit_step, bounded, and leaves the others.
#[test]
fn an_edit_moves_one_axis() {
    let h = Heredity::get();
    let a = z(&[("precocite", 0.4), ("fruits", -0.6)]);
    let e = h.edit(&a, "precocite", 1.0);
    assert!((e["precocite"] - (0.4 + h.edit_step)).abs() < 1e-6);
    assert_eq!(e["fruits"], -0.6);
    let top = h.edit(&z(&[("precocite", h.max_sigma - 0.2)]), "precocite", 1.0);
    assert_eq!(top["precocite"], h.max_sigma);
    assert_eq!(h.edit(&a, "nope", 1.0), a);
}

/// Population draws: mean 0, variance 1 (1/n for a bed); deterministic.
#[test]
fn population_draws() {
    let h = Heredity::get();
    assert_eq!(h.sample(7, 1), h.sample(7, 1));
    let n = 4000;
    let xs: Vec<f64> = (0..n).map(|i| h.sample(i as u64, 1)["precocite"] as f64).collect();
    let mean = xs.iter().sum::<f64>() / n as f64;
    let var = xs.iter().map(|x| (x - mean).powi(2)).sum::<f64>() / (n - 1) as f64;
    assert!(mean.abs() < 4.0 / (n as f64).sqrt(), "mean {mean}");
    assert!((var - 1.0).abs() < 4.0 * (2.0 / n as f64).sqrt(), "variance {var}");
}

/// In the simulation, an early cherry blooms earlier than the species mean.
#[test]
fn an_early_cherry_blooms_earlier() {
    let h = Heredity::get();
    let g = Genome::registry()[Genome::index_of("prunus_avium").unwrap()].clone();
    let bloom_day = |g: Genome| {
        let mut sim = Simulation::new(g, 11);
        sim.advance_days(365 * 7 + 31);
        let mut d = 31;
        // First day of bloom (stage Blooming: 0 < progress < 1).
        while !(sim.bloom_progress() > 0.0 && sim.bloom_progress() < 1.0) && d < 250 {
            sim.advance_days(1);
            d += 1;
        }
        d
    };
    let late = bloom_day(h.express(&g, &z(&[("precocite", -2.0)])));
    let mean = bloom_day(g.clone());
    let early = bloom_day(h.express(&g, &z(&[("precocite", 2.0)])));
    assert!(early < mean && mean < late, "bloom days early {early}, mean {mean}, late {late}");
}
