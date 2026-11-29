//! Calage du modèle de couvert (arc potager), climat de Rennes par défaut.
//!
//! cargo run --release -p dendro-core --example crop_calib -- dev <id>:<jour de semis>:<jours cible> ...
//! cargo run --release -p dendro-core --example crop_calib -- yield <id> ...
//!
//! `dev` : sème l'espèce au jour donné (années 0 à 2, graines 1 à 5, la
//! culture laissée en place) et imprime le développement (degrés-jours STICS
//! depuis la levée) atteint `jours cible` après le semis, et celui atteint
//! au stade `drp` : la somme de températures qui ferait durer le cycle autant
//! que la référence. `yield` : rendement médian (t/ha) des cultures du
//! jardinier par défaut (graines 1 à 5, 4 ans ; médiane par graine puis
//! médiane des graines, comme le banc), pour caler `rue_equiv`.
//! Sortie : une ligne JSON par espèce.
use dendro_core::{GardenAction, Genome, Simulation};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let mode = a.get(1).map(String::as_str).unwrap_or("dev");
    for spec in &a[2..] {
        if mode == "yield" {
            let g = Genome::find(spec).expect("espèce");
            // Same statistic as the bench (dendro-validate, garden.rs): per
            // seed the median of its crops, then the median of the seeds.
            let med = |mut v: Vec<f32>| {
                v.sort_by(|a, b| a.partial_cmp(b).unwrap());
                if v.is_empty() {
                    0.0
                } else {
                    v[v.len() / 2]
                }
            };
            let mut ys = Vec::new();
            let mut cyc = Vec::new();
            for seed in 1..=5u64 {
                let mut s = Simulation::new(g.clone(), seed);
                s.advance_years(4);
                let rec = &s.bed().unwrap().records;
                ys.push(med(rec.iter().map(|r| r.harvested_g_m2 / 100.0).collect()));
                cyc.push(med(rec.iter().map(|r| (r.end_day - r.sow_day) as f32).collect()));
            }
            println!("{{\"id\": \"{spec}\", \"yield\": {:.3}, \"cycle\": {:.1}, \"n\": {}}}", med(ys.clone()), med(cyc), ys.len());
            continue;
        }
        let mut it = spec.split(':');
        let id = it.next().unwrap();
        let sow: u32 = it.next().and_then(|s| s.parse().ok()).expect("jour de semis");
        let days: u32 = it.next().and_then(|s| s.parse().ok()).expect("jours cible");
        let mut g = Genome::find(id).expect("espèce");
        let c = g.crop.as_mut().expect("crop");
        c.stdrpmat = 1.0e6;
        let tr = c.transplant;
        let (mut devs, mut drps) = (Vec::new(), Vec::new());
        for seed in 1..=5u64 {
            for year in 0..3u32 {
                let mut s = Simulation::new(g.clone(), seed);
                s.garden(GardenAction::Auto(false));
                s.advance_days(year * 365 + sow - 1);
                s.sow(None, 0.0, tr);
                s.advance_days(days);
                if let Some(c) = s.bed().unwrap().crop.as_ref() {
                    devs.push(c.dev);
                    if c.drp_day.is_some() {
                        drps.push(c.dev - c.dev_after_drp);
                    }
                }
            }
        }
        let m = |v: &[f32]| v.iter().sum::<f32>() / v.len().max(1) as f32;
        println!("{{\"id\": \"{id}\", \"total\": {:.1}, \"dev_drp\": {:.1}, \"n\": {}}}", m(&devs), if drps.is_empty() { -1.0 } else { m(&drps) }, devs.len());
    }
}
