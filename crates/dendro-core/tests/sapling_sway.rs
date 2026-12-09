//! Un jeune arbre plie au vent (retour de test du 2026-12-09) : avant, sous
//! 2,5 cm au collet, aucun bois ne pliait (fréquence propre nulle, aucune
//! flèche) et l'arbre restait figé dans la tempête. Et pas de saut de
//! raideur d'une année à l'autre quand le collet grossit.

use dendro_core::{Genome, Simulation, WindLoad};

fn sway(id: &str, years: u32) -> Vec<(f32, f32)> {
    let g = Genome::registry()[Genome::index_of(id).unwrap()].clone();
    let mut s = Simulation::new(g, 133);
    let mut out = Vec::new();
    for _ in 0..years {
        s.advance_years(1);
        let snap = s.mechanics_model().evaluate(&WindLoad { leaf_fraction: Some(1.0), ..WindLoad::new(10.0) });
        out.push((snap.natural_frequency_hz, snap.top_deflection_m));
    }
    out
}

#[test]
fn young_trees_bend() {
    for id in ["quercus_robur", "prunus_avium"] {
        let v = sway(id, 10);
        for (y, &(f, d)) in v.iter().enumerate().skip(1) {
            assert!(f > 0.0 && d > 0.0, "{id} an {}: f0 {f} Hz, flèche {d} m", y + 1);
        }
        // Pas de raidissement brutal : la flèche sous 10 m/s ne tombe pas de
        // plus de moitié d'une année à la suivante.
        for y in 2..v.len() {
            assert!(v[y].1 > 0.5 * v[y - 1].1, "{id} an {} : flèche {} m après {} m", y + 1, v[y].1, v[y - 1].1);
        }
    }
}
