//! Sonde du modèle de couvert (arc potager) : cultures successives d'une
//! espèce sur sa planche, climat de Rennes par défaut.
//!
//! cargo run --release -p dendro-core --example crop_probe -- <id> [années] [graine]
use dendro_core::{crop, Genome, Simulation};

fn main() {
    let args: Vec<String> = std::env::args().collect();
    let id = args.get(1).map(String::as_str).unwrap_or("lactuca_sativa");
    let years: u32 = args.get(2).and_then(|s| s.parse().ok()).unwrap_or(3);
    let seed: u64 = args.get(3).and_then(|s| s.parse().ok()).unwrap_or(1);
    let g = Genome::find(id).expect("espèce inconnue");
    let t = g.crop.clone().expect("pas de bloc crop");
    println!("{id}: levée à 10 °C {:?} j, à 20 °C {:?} j", crop::emergence_days_at(&t, 10.0), crop::emergence_days_at(&t, 20.0));
    let mut s = Simulation::new(g, seed);
    let mut hmax: f32 = 0.0;
    for _ in 0..years * 365 {
        s.advance_days(1);
        hmax = hmax.max(s.height_m());
    }
    let b = s.bed().unwrap();
    let doy = |d: Option<u64>| d.map(|d| (d % 365 + 1) as i64).unwrap_or(-1);
    for r in &b.records {
        let y = r.sow_day / 365;
        println!(
            "an {y} semis {} levée {} flo {} drp {} mat {} 1re récolte {} fin {} ({:?}) cycle {} j  rendement {:.1} t/ha  N abs {:.0} fix {:.0} rés {:.0}  N sol semis {:.0}  h {:.2} m  rac {:.2} m  stress {:.2} fruits {:.1}/m2",
            r.sow_day % 365 + 1,
            doy(r.emergence_day),
            doy(r.flo_day),
            doy(r.drp_day),
            doy(r.mat_day),
            doy(r.first_harvest_day),
            r.end_day % 365 + 1,
            r.end,
            r.end_day - r.sow_day,
            r.harvested_g_m2 / 100.0,
            r.n_uptake,
            r.n_fixed,
            r.residue_n,
            r.soil_n_at_sowing,
            r.max_height_m,
            r.max_root_depth_m,
            r.mean_water_stress,
            r.fruits_set
        );
    }
    println!(
        "hauteur maximale vue {hmax:.2} m ; N minéral {:.0} kg/ha ; tsol {:?}",
        s.soil_mineral_n().iter().sum::<f32>(),
        s.soil_temperatures().iter().take(4).collect::<Vec<_>>()
    );
}
