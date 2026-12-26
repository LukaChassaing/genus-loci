//! How deep inside the foliage the blossom cards sit: for each card, the gap between it and the outer edge of the
//! leaf cards in its sector (height band x azimuth), seen from the side.
//!
//!   cargo run -p dendro-core --release --example candle_probe -- aesculus_hippocastanum 1 60 125
use dendro_core::{Genome, Simulation};

fn main() {
    let a: Vec<String> = std::env::args().skip(1).collect();
    let g = Genome::find(&a[0]).expect("species id");
    let seed: u64 = a[1].parse().unwrap();
    let years: u32 = a[2].parse().unwrap();
    let doy: u32 = a[3].parse().unwrap();
    let mut sim = Simulation::new(g, seed);
    sim.advance_days(years * 365 + doy);
    let leaves = sim.leaf_mesh();
    let fl = sim.flower_mesh();
    let (hb, az) = (0.5f32, 24usize);
    let h = sim.height_m();
    let nb = (h / hb) as usize + 2;
    let mut env = vec![0f32; nb * az];
    let cell = |p: [f32; 3]| -> (usize, f32) {
        let r = (p[0] * p[0] + p[2] * p[2]).sqrt();
        let t = (p[2].atan2(p[0]) / std::f32::consts::TAU + 0.5) * az as f32;
        let b = ((p[1] / hb).max(0.0) as usize).min(nb - 1);
        (b * az + (t as usize).min(az - 1), r)
    };
    for p in &leaves.positions {
        let (c, r) = cell(*p);
        env[c] = env[c].max(r);
    }
    // Leaf card sizes: the longest edge of each card (4 vertices).
    let mut ls: Vec<f32> = leaves.positions.chunks(4).map(|q| {
        let d = |a: [f32; 3], b: [f32; 3]| ((a[0] - b[0]).powi(2) + (a[1] - b[1]).powi(2) + (a[2] - b[2]).powi(2)).sqrt();
        d(q[0], q[1]).max(d(q[1], q[2])).max(d(q[0], q[2]))
    }).collect();
    ls.sort_by(|a, b| a.partial_cmp(b).unwrap());
    if !ls.is_empty() {
        println!("leaf card diagonal (m): p10 {:.2} p50 {:.2} p90 {:.2}", ls[ls.len() / 10], ls[ls.len() / 2], ls[ls.len() * 9 / 10]);
    }
    let mut depths = Vec::new();
    let mut ys = Vec::new();
    for q in fl.positions.chunks(4) {
        let mut m = [0f32; 3];
        for p in q {
            for k in 0..3 {
                m[k] += p[k] / q.len() as f32;
            }
        }
        // Outermost corner of the card.
        let rmax = q.iter().map(|p| (p[0] * p[0] + p[2] * p[2]).sqrt()).fold(0.0, f32::max);
        let (c, _) = cell(m);
        depths.push(env[c] - rmax);
        ys.push(m[1] / h);
    }
    depths.sort_by(|a, b| a.partial_cmp(b).unwrap());
    let n = depths.len();
    let q = |f: f32| depths[((n as f32 - 1.0) * f) as usize];
    println!("tree {h:.1} m, flower density {:.2}, {} flower cards, {} leaf verts", sim.flower_density(), n, leaves.positions.len());
    println!("depth inside the side envelope (m): p10 {:.2} p25 {:.2} p50 {:.2} p75 {:.2} p90 {:.2}", q(0.1), q(0.25), q(0.5), q(0.75), q(0.9));
    let out = depths.iter().filter(|d| **d <= 0.1).count();
    println!("cards within 0.1 m of the edge or beyond: {out} ({:.0} %)", 100.0 * out as f32 / n.max(1) as f32);
    let mut hist = [0usize; 5];
    for y in &ys {
        hist[((y * 5.0) as usize).min(4)] += 1;
    }
    println!("cards by fifth of tree height (bottom to top): {hist:?}");
}
