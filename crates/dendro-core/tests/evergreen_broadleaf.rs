//! A broadleaf TREE with persistent leaves (`deciduous: false`,
//! `leaf_longevity_years` > 1): until now only shrubs and conifers used the
//! cohort mechanism (`LeafTraits::cohort_survival`). The p. 68-69 candidates
//! (cork oak, eucalyptus, Ficus, Nothofagus dombeyi, Macadamia) need it on a
//! branched broadleaf: it keeps foliage in winter and still grows like a tree.

use dendro_core::{Genome, Simulation};

fn oak(evergreen: bool) -> Simulation {
    let mut g = Genome::quercus_robur();
    if evergreen {
        g.leaf.deciduous = false;
        g.leaf.leaf_longevity_years = 2.5;
        g.leaf.marcescence = 0.0;
    }
    Simulation::new(g, 11)
}

#[test]
fn an_evergreen_broadleaf_keeps_its_leaves_in_winter_and_grows() {
    let (mut ev, mut de) = (oak(true), oak(false));
    ev.advance_years(15);
    de.advance_years(15);
    // 15 whole years from 1 January: we are in mid-winter.
    let (we, wd) = (ev.leaf_density(), de.leaf_density());
    assert!(we > 0.3, "evergreen winter foliage {we}");
    assert!(wd < 0.2, "deciduous winter foliage {wd}");
    let (se, sd) = (ev.stats(), de.stats());
    assert!(se.height_m > 0.5 * sd.height_m && se.height_m < 2.0 * sd.height_m, "{se:?} vs {sd:?}");
    assert!(se.dbh_cm > 0.0 && se.leafy_shoots > 50, "{se:?}");
    // Summer: full canopy for both.
    ev.advance_days(200);
    de.advance_days(200);
    assert!(ev.leaf_density() > 0.8 && de.leaf_density() > 0.8);
}

/// Semi-evergreen (`semi_evergreen`, Quercus x turneri / x hispanica): the
/// leaves of the year stay green through the winter, with no autumn
/// colouring, and are replaced at the flush.
#[test]
fn a_semi_evergreen_oak_keeps_green_leaves_until_the_flush() {
    let mut g = Genome::quercus_robur();
    g.leaf.deciduous = false;
    g.leaf.semi_evergreen = true;
    g.leaf.marcescence = 0.0;
    assert!(g.leaf.evergreen());
    let mut s = Simulation::new(g, 11);
    s.advance_years(8);
    // Mid-winter: a full, green crown, drawn.
    assert!(s.leaf_density() > 0.9, "winter {}", s.leaf_density());
    let green = s.leaf_color();
    assert!(green[1] > green[0], "winter colour {green:?}");
    assert!(!s.leaf_mesh().indices.is_empty(), "winter leaves not drawn");
    // Through the spring the old leaves give way to the new: at some point
    // the crown is thinner than in winter, then full again by summer.
    let mut least = 1.0f32;
    for _ in 0..200 {
        s.advance_days(1);
        least = least.min(s.leaf_density());
    }
    assert!(least < 0.5, "no leaf change at the flush ({least})");
    assert!(s.leaf_density() > 0.9);
    // Late autumn (mid-November): still green, nothing fallen.
    s.advance_days(120);
    assert!(s.leaf_density() > 0.9, "autumn {}", s.leaf_density());
    let c = s.leaf_color();
    assert!(c[1] > c[0], "autumn colour {c:?}");
}
