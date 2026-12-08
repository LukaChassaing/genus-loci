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
    // An edit may pass the bound of the species (a laboratory curiosity), up to edit_max_sigma.
    let past = h.edit(&z(&[("precocite", h.max_sigma - 0.2)]), "precocite", 1.0);
    assert!((past["precocite"] - (h.max_sigma + 0.8)).abs() < 1e-6);
    let top = h.edit(&z(&[("precocite", h.edit_max_sigma - 0.2)]), "precocite", 1.0);
    assert_eq!(top["precocite"], h.edit_max_sigma);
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

/// The first four axes keep their rank: the draws of an axis depend on its
/// index, so appending axes never changes a plant already sown.
#[test]
fn the_first_axes_keep_their_rank() {
    let ids: Vec<&str> = Heredity::get().axes.iter().map(|a| a.id.as_str()).collect();
    assert_eq!(&ids[..4], &["precocite", "vigueur", "fruits", "floraison"]);
    let all = Heredity::get();
    let zero: Breeding = all.axes.iter().map(|a| (a.id.clone(), 0.0)).collect();
    for g in Genome::registry() {
        assert_eq!(&all.express(g, &zero), g, "{}", g.species);
    }
}

/// Cold hardiness shifts the frost thresholds by `additive` degC per SD, the
/// four bed thresholds together (their order is kept).
#[test]
fn cold_hardiness_shifts_the_frost_thresholds() {
    let h = Heredity::get();
    let step = h.axes.iter().find(|a| a.id == "froid").unwrap().additive;
    let g = Genome::registry()[Genome::index_of("prunus_avium").unwrap()].clone();
    let e = h.express(&g, &z(&[("froid", 2.0)]));
    assert!((e.tolerances.frost_c - (g.tolerances.frost_c - 2.0 * step)).abs() < 1e-5);
    assert!((e.reproduction.flower_frost_c - (g.reproduction.flower_frost_c - 2.0 * step)).abs() < 1e-5);
    let t = Genome::registry()[Genome::index_of("solanum_lycopersicum").unwrap()].clone();
    let et = h.express(&t, &z(&[("froid", -1.0)]));
    let (a, b) = (t.crop.as_ref().unwrap().frost.as_ref().unwrap(), et.crop.as_ref().unwrap().frost.as_ref().unwrap());
    assert!((b.tletale_c - (a.tletale_c + step)).abs() < 1e-5);
    assert!(b.tdebgel_c >= b.t10_c && b.t10_c >= b.t90_c && b.t90_c >= b.tletale_c);
}

/// Drought tolerance moves up and stays in 0..1.
#[test]
fn drought_tolerance_is_bounded() {
    let h = Heredity::get();
    let g = Genome::registry()[Genome::index_of("quercus_robur").unwrap()].clone();
    let e = h.express(&g, &z(&[("secheresse", 2.0)]));
    assert!(e.tolerances.drought > g.tolerances.drought);
    for x in [-3.0, 3.0] {
        for s in Genome::registry() {
            let d = h.express(s, &z(&[("secheresse", x)])).tolerances.drought;
            assert!((0.0..=1.0).contains(&d), "{}", s.species);
        }
    }
}

/// Fruit colour: toward red for z > 0, toward yellow for z < 0; on a bed the
/// unripe end of the colour ramp stays.
#[test]
fn fruit_colour_moves_the_ripe_colour_only() {
    let h = Heredity::get();
    let g = Genome::registry()[Genome::index_of("malus_domestica").unwrap()].clone();
    let red = h.express(&g, &z(&[("couleur_fruits", 3.0)])).reproduction.fruit_color_ripe;
    let yellow = h.express(&g, &z(&[("couleur_fruits", -3.0)])).reproduction.fruit_color_ripe;
    let c = h.axes.iter().find(|a| a.id == "couleur_fruits").unwrap().colour.clone().unwrap();
    let d = |x: [f32; 3], y: [f32; 3]| (0..3).map(|k| (x[k] - y[k]).powi(2)).sum::<f32>();
    let o = g.reproduction.fruit_color_ripe;
    assert!(d(red, c.plus) < d(o, c.plus), "toward the anthocyanin red");
    assert!(d(yellow, c.minus) < d(o, c.minus), "toward yellow");
    let t = Genome::registry()[Genome::index_of("solanum_lycopersicum").unwrap()].clone();
    let e = h.express(&t, &z(&[("couleur_fruits", -2.0)]));
    assert_eq!(e.produce.colour_ramp[0], t.produce.colour_ramp[0], "unripe end unchanged");
    assert_ne!(e.produce.colour_ramp.last(), t.produce.colour_ramp.last(), "ripe end changed");
}

/// Fruit colour is a trait of the plants grown for their fruit only.
#[test]
fn fruit_colour_only_where_fruits_matter() {
    let h = Heredity::get();
    let has = |sp: &str| h.axes_for(&Genome::registry()[Genome::index_of(sp).unwrap()]).iter().any(|a| a.id == "couleur_fruits");
    for sp in ["malus_domestica", "prunus_avium", "ribes_nigrum", "solanum_lycopersicum"] {
        assert!(has(sp), "{sp}");
    }
    for sp in ["salvia_officinalis", "picea_abies", "quercus_robur", "lactuca_sativa"] {
        assert!(!has(sp), "{sp}");
    }
}

/// An early-harvest line ripens its fruit sooner; the bloom date is untouched.
#[test]
fn early_harvest_ripens_sooner() {
    let h = Heredity::get();
    let g = Genome::registry()[Genome::index_of("prunus_avium").unwrap()].clone();
    let e = h.express(&g, &z(&[("recolte", 1.5)]));
    assert!(e.reproduction.fruit_ripening_days < g.reproduction.fruit_ripening_days);
    assert_eq!(e.reproduction.bloom_gdd, g.reproduction.bloom_gdd);
}

fn sp(id: &str) -> Genome {
    Genome::registry()[Genome::index_of(id).unwrap()].clone()
}

fn has(h: &Heredity, g: &Genome, axis: &str) -> bool {
    h.axes_for(g).iter().any(|a| a.id == axis)
}

/// Flower colour: only flowers with a coloured corolla (not catkins); pinker
/// one way, whiter the other; a sage's lower lip follows, a rose's heart stays.
#[test]
fn flower_colour_only_on_showy_corollas() {
    let h = Heredity::get();
    for id in ["malus_domestica", "prunus_avium", "rosa_canina", "salvia_officinalis"] {
        assert!(has(h, &sp(id), "couleur_fleurs"), "{id}");
    }
    for id in ["quercus_robur", "corylus_avellana", "betula_pendula", "pinus_sylvestris", "solanum_lycopersicum"] {
        assert!(!has(h, &sp(id), "couleur_fleurs"), "{id}");
    }
    let g = sp("malus_domestica");
    let pink = h.express(&g, &z(&[("couleur_fleurs", 3.0)])).reproduction.flower_color;
    let white = h.express(&g, &z(&[("couleur_fleurs", -3.0)])).reproduction.flower_color;
    assert!(pink[1] < g.reproduction.flower_color[1] - 0.2, "{pink:?}");
    assert!(white[1] > g.reproduction.flower_color[1], "{white:?}");
    let s = sp("salvia_officinalis");
    let e = h.express(&s, &z(&[("couleur_fleurs", 2.0)]));
    assert_ne!(e.floral.flower_color_secondary, s.floral.flower_color_secondary);
    let r = sp("rosa_canina");
    let e = h.express(&r, &z(&[("couleur_fleurs", 2.0)]));
    assert_eq!(e.floral.flower_color_secondary, r.floral.flower_color_secondary);
    // The fruits keep their colour.
    assert_eq!(e.reproduction.fruit_color_ripe, r.reproduction.fruit_color_ripe);
}

/// The habit axes are offered to woody plants, not to herbs nor beds.
#[test]
fn habit_only_on_woody_plants() {
    let h = Heredity::get();
    for id in ["malus_domestica", "prunus_avium", "picea_abies", "rosa_canina"] {
        assert!(has(h, &sp(id), "pleureur") && has(h, &sp(id), "colonnaire"), "{id}");
    }
    for id in ["salvia_pratensis", "solanum_lycopersicum", "lactuca_sativa"] {
        assert!(!has(h, &sp(id), "pleureur") && !has(h, &sp(id), "colonnaire"), "{id}");
    }
}

/// The habit shows on the grown tree: weeping tips hang lower, a columnar
/// crown is narrower and its tips more erect (12 years, same seed).
#[test]
fn habit_shows_on_the_grown_tree() {
    let h = Heredity::get();
    let g = sp("malus_domestica");
    let grow = |b: Breeding| {
        let mut s = Simulation::new(h.express(&g, &b), 7);
        s.advance_years(12);
        s.shape_metrics()
    };
    let base = grow(Breeding::new());
    let weep = grow(z(&[("pleureur", 3.0)]));
    let col = grow(z(&[("colonnaire", 3.0)]));
    assert!(weep.tip_rise < base.tip_rise - 0.2, "weeping {} vs {}", weep.tip_rise, base.tip_rise);
    assert!(col.crown_width_to_height < base.crown_width_to_height * 0.95, "columnar {} vs {}", col.crown_width_to_height, base.crown_width_to_height);
    assert!(col.tip_rise > base.tip_rise + 0.1, "columnar tips {} vs {}", col.tip_rise, base.tip_rise);
}

/// Distance to the species: draws and crosses stay viable (inside the bound);
/// a plant at the bound on one trait (the goal of recurrent selection) too;
/// only an edit past the bound makes a laboratory curiosity.
#[test]
fn distance_to_the_species() {
    let h = Heredity::get();
    let g = sp("malus_domestica");
    for seed in 0..10_000u64 {
        let b = h.sample(seed, 1);
        assert!(!h.is_curiosity(&g, &b), "seed {seed}");
        let kid = h.offspring(&h.midparent(&b, &h.sample(seed + 77_777, 1)), seed, 1);
        assert!(!h.is_curiosity(&g, &kid));
    }
    let top = z(&[("fruits", h.max_sigma)]);
    assert!((h.distance(&g, &top) - 1.0).abs() < 1e-6);
    assert!(!h.is_curiosity(&g, &top));
    let past = h.edit(&top, "fruits", 1.0);
    assert!(h.is_curiosity(&g, &past));
    // The engine does not simulate beyond the bound: the expression is the bound's.
    assert_eq!(h.express(&g, &past), h.express(&g, &top));
    assert_eq!(h.distance(&g, &Breeding::new()), 0.0);
}

/// The edit of a laboratory: its own step, its own bound, never pulling a
/// value back toward the mean; the full edit is the same with the table's
/// step and bound.
#[test]
fn edit_with_step_and_bound() {
    let h = Heredity::get();
    let start = z(&[("vigueur", 0.0)]);
    let half = h.edit_with(&start, "vigueur", 1.0, 0.5, 2.0);
    assert!((half["vigueur"] - 0.5).abs() < 1e-6, "{half:?}");
    let down = h.edit_with(&start, "vigueur", -1.0, 0.5, 2.0);
    assert!((down["vigueur"] + 0.5).abs() < 1e-6, "{down:?}");
    // Capped at the bound.
    let near = h.edit_with(&z(&[("vigueur", 1.8)]), "vigueur", 1.0, 0.5, 2.0);
    assert!((near["vigueur"] - 2.0).abs() < 1e-6, "{near:?}");
    // Already beyond the bound (a crossing went further): the edit leaves it there.
    let beyond = h.edit_with(&z(&[("vigueur", 2.4)]), "vigueur", 1.0, 0.5, 2.0);
    assert!((beyond["vigueur"] - 2.4).abs() < 1e-6, "{beyond:?}");
    // Toward the mean from beyond the bound: allowed, one step.
    let back = h.edit_with(&z(&[("vigueur", 2.4)]), "vigueur", -1.0, 0.5, 2.0);
    assert!((back["vigueur"] - 1.9).abs() < 1e-6, "{back:?}");
    // A bound larger than the table's is clamped to edit_max_sigma.
    let far = h.edit_with(&z(&[("vigueur", h.edit_max_sigma)]), "vigueur", 1.0, 1.0, 99.0);
    assert!((far["vigueur"] - h.edit_max_sigma).abs() < 1e-6, "{far:?}");
    // The full edit.
    for v in [-4.5f32, -1.0, 0.0, 2.2, 4.9] {
        for s in [-1.0f32, 1.0] {
            assert_eq!(h.edit(&z(&[("vigueur", v)]), "vigueur", s), h.edit_with(&z(&[("vigueur", v)]), "vigueur", s, h.edit_step, h.edit_max_sigma.max(h.max_sigma)));
        }
    }
    // Unknown axis or no step: unchanged.
    assert_eq!(h.edit_with(&start, "inconnu", 1.0, 0.5, 2.0), start);
    assert_eq!(h.edit_with(&start, "vigueur", 1.0, 0.0, 2.0), start);
}
