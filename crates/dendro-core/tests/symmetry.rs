//! Crown symmetry (`Simulation::crown_symmetry`, a game measure) and the
//! balancing pruning that raises it (`reduce_crown`, used by Haute-Culture).

use dendro_core::{Genome, Simulation};

#[test]
fn symmetry_is_a_fraction_and_zero_without_crown() {
    let g = Genome::by_id("prunus_avium").expect("cherry");
    let s = Simulation::new(g.clone(), 3);
    assert_eq!(s.crown_symmetry(), 0.0, "a seed has no crown");
    let mut t = Simulation::new(g, 3);
    t.advance_years(8);
    let v = t.crown_symmetry();
    assert!(v > 0.0 && v <= 1.0, "{v}");
}

/// A crown reduction in the last winter before the measure (about 20 % of
/// the reach) evens out the crown: on average over seeds, a more symmetric
/// tree 100 days later. (Repeated every winter it does not: the regrowth
/// after the cuts is uneven; measured, not asserted.)
#[test]
fn a_last_winter_reduction_evens_out_the_crown() {
    for id in ["prunus_avium", "pyrus_communis", "quercus_robur"] {
        let g = Genome::by_id(id).expect(id);
        let (mut free, mut pruned) = (0.0, 0.0);
        for seed in 1..=8u64 {
            let mut a = Simulation::new(g.clone(), seed);
            a.advance_days(7 * 365 + 40);
            let mut b = a.clone();
            b.reduce_crown(0.2);
            a.advance_days(100);
            b.advance_days(100);
            free += a.crown_symmetry();
            pruned += b.crown_symmetry();
        }
        assert!(pruned > free, "{id}: pruned {pruned} vs free {free}");
    }
}
