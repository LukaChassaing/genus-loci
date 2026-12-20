//! Curiosities of the free mode (`Heredity::express_within` up to
//! `edit_max_sigma`): every heritable axis of a plant pushed to the end of
//! the editor, in one direction then the other, must still grow without a
//! panic and with finite values. Past the bound of the species, the fields
//! keep their own limits; this test checks that those limits hold.
//!
//! Every commit: one archetype per registry category (fixed cost). Complete
//! pass (`--ignored`, `scripts/test.sh complet`): every plant.

use dendro_core::{Breeding, Genome, Heredity, Simulation};

fn grows_at_the_extremes(g: &Genome) -> Result<(), String> {
    let h = Heredity::get();
    let bound = h.edit_max_sigma;
    for sign in [1.0f32, -1.0] {
        let z: Breeding = h.axes_for(g).iter().map(|a| (a.id.clone(), sign * bound)).collect();
        let e = h.express_within(g, &z, bound);
        let mut s = Simulation::new(e, 7);
        s.advance_days(3 * 365 + 190);
        let st = s.stats();
        for (name, v) in [("height", st.height_m), ("dbh", st.dbh_cm), ("crown", st.crown_radius_m), ("roots", st.root_depth_m)] {
            if !v.is_finite() || v < 0.0 {
                return Err(format!("{} at {sign:+}{bound} σ: {name} = {v}", g.id));
            }
        }
    }
    Ok(())
}

fn check(ids: Vec<Genome>) {
    let n = std::thread::available_parallelism().map_or(4, |n| n.get());
    let mut bad = Vec::new();
    for chunk in ids.chunks(n) {
        let hs: Vec<_> = chunk
            .iter()
            .cloned()
            .map(|g| std::thread::spawn(move || (g.id.clone(), grows_at_the_extremes(&g))))
            .collect();
        for h in hs {
            match h.join() {
                Ok((_, Ok(()))) => {}
                Ok((_, Err(e))) => bad.push(e),
                Err(_) => bad.push("a plant panicked at the extremes of the editor".into()),
            }
        }
    }
    assert!(bad.is_empty(), "{}", bad.join("\n"));
}

#[test]
fn curiosity_bound_is_wider_than_the_species() {
    let h = Heredity::get();
    let g = Genome::by_id("malus_domestica").unwrap();
    let z: Breeding = [("vigueur".to_string(), h.edit_max_sigma)].into_iter().collect();
    let at_bound = h.express(&g, &z);
    let free = h.express_within(&g, &z, h.edit_max_sigma);
    assert_ne!(at_bound, free, "the free mode must express past the bound of the species");
    assert_eq!(h.express_within(&g, &z, h.max_sigma), at_bound);
}

#[test]
fn archetypes_grow_at_the_extremes_of_the_editor() {
    let mut seen = Vec::new();
    let picks: Vec<Genome> = Genome::registry()
        .iter()
        .filter(|g| {
            let new = !seen.contains(&g.category);
            if new {
                seen.push(g.category);
            }
            new
        })
        .cloned()
        .collect();
    check(picks);
}

#[test]
#[ignore = "passage complet (scripts/test.sh complet) : toutes les plantes aux extrêmes de l'éditeur"]
fn every_plant_grows_at_the_extremes_of_the_editor() {
    check(Genome::builtin());
}
