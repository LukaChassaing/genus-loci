//! Arc « fleurs » : a quick look at a shrub or a herb, year by year (height,
//! stems, bloom dates, flower and fruit instances, fruits kept in January).
//!
//!   cargo run -p dendro-core --release --example flora_probe -- rosa_canina [--seed 1] [--years 12]

use dendro_core::{FlowerKind, Genome, ReproStage, Simulation};

fn main() {
    let mut args = std::env::args().skip(1);
    let id = args.next().unwrap_or_else(|| "rosa_canina".into());
    let (mut seed, mut years) = (1u64, 12u32);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--seed" => seed = args.next().unwrap().parse().unwrap(),
            "--years" => years = args.next().unwrap().parse().unwrap(),
            o => panic!("unknown {o}"),
        }
    }
    let g = Genome::find(&id).unwrap_or_else(|| panic!("unknown species {id}"));
    println!("{} ({})", g.species, g.id);
    let mut sim = Simulation::new(g, seed);
    for y in 0..years {
        let (mut onset, mut full, mut end) = (None, None, None);
        let (mut max_fl, mut max_fr, mut jan_fr, mut max_h, mut flushes) = (0usize, 0usize, 0usize, 0.0f32, 0u32);
        let mut was = ReproStage::Waiting;
        for d in 0..365 {
            sim.advance_days(1);
            let st = sim.repro_stage();
            if st == ReproStage::Blooming && was != ReproStage::Blooming {
                flushes += 1;
                onset.get_or_insert(d + 1);
            }
            if st == ReproStage::Blooming && sim.bloom_progress() >= 0.3 {
                full.get_or_insert(d + 1);
            }
            if was == ReproStage::Blooming && st != ReproStage::Blooming {
                end = Some(d + 1);
            }
            was = st;
            max_h = max_h.max(sim.height_m());
            if d % 5 == 0 || d == 14 {
                let inst = sim.flower_instances();
                let fl = inst.iter().filter(|i| i.kind == FlowerKind::Flower && i.stage >= 0.0).count();
                let fr = inst.iter().filter(|i| i.kind == FlowerKind::Fruit).count();
                max_fl = max_fl.max(fl);
                max_fr = max_fr.max(fr);
                if d == 14 {
                    jan_fr = fr;
                }
            }
        }
        let st = sim.stem_report();
        println!(
            "year {:2}: h max {:.2} m, h now {:.2}, stems {} (basal d max {:.1} mm, dead {}), nodes {}, rings {}, bloom {:?}/{:?}-{:?} ({flushes} flush), open max {max_fl}, fruits max {max_fr}, fruits mid-Jan {jan_fr}, alive {}",
            y + 1,
            max_h,
            sim.height_m(),
            st.living,
            st.max_basal_diameter_mm,
            st.dead_total,
            sim.stats().shoot_nodes,
            sim.rings().len(),
            onset,
            full,
            end,
            sim.is_alive()
        );
    }
}
