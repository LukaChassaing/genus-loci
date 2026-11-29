//! Sonde d'un semis hors calendrier (banc du potager : récoltes d'automne).
//!
//! cargo run --release -p dendro-core --example autumn_probe -- <id> <jour de semis 0-based>
use dendro_core::{GardenAction, Genome, Simulation};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let id = a.get(1).map(String::as_str).unwrap_or("raphanus_sativus");
    let sow: u32 = a.get(2).and_then(|s| s.parse().ok()).unwrap_or(212);
    let g = Genome::find(id).expect("espèce");
    let mut sim = Simulation::new(g, 1);
    sim.garden(GardenAction::Auto(false));
    sim.advance_days(sow);
    sim.garden(GardenAction::Auto(true));
    sim.sow(None, 0.0, false);
    sim.advance_days(400);
    for r in &sim.bed().unwrap().records {
        println!("{:?} semis {} levée {:?} mat {:?} récolte {:?} fin {}", r.end, r.sow_day, r.emergence_day, r.mat_day, r.first_harvest_day, r.end_day);
    }
}
