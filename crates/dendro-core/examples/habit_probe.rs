//! Sonde : port d'un arbre selon les axes pleureur / colonnaire (arbre des gènes, étape 2).
//! `cargo run --release -p dendro-core --example habit_probe -- <espece> <ans>`
use dendro_core::{Breeding, Genome, Heredity, Simulation};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let sp = a.get(1).cloned().unwrap_or("malus_domestica".into());
    let years: u32 = a.get(2).and_then(|s| s.parse().ok()).unwrap_or(12);
    let g0 = Genome::registry().iter().find(|g| g.id == sp).expect("espèce").clone();
    let h = Heredity::get();
    for axis in ["pleureur", "colonnaire"] {
        for z in [-3.0f32, 0.0, 3.0] {
            let mut b = Breeding::new();
            b.insert(axis.into(), z);
            let g = h.express(&g0, &b);
            if let Ok(dir) = std::env::var("HABIT_RON") {
                let txt = ron::ser::to_string_pretty(&g, Default::default()).unwrap();
                std::fs::write(format!("{dir}/{sp}_{axis}_{z:+.0}.ron"), txt).unwrap();
            }
            let mut sim = Simulation::new(g, 7);
            sim.advance_years(years);
            let m = sim.shape_metrics();
            println!("{sp} {axis:>10} z={z:+.0}  h={:.2} m  l/h={:.2}  tips_y={:+.2}", sim.height_m(), m.crown_width_to_height, m.tip_rise);
        }
    }
}
