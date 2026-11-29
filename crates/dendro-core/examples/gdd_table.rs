//! Calibration aid for flowering dates (arc « fleurs »): mean forcing sum
//! (degC.day above 5 degC from February 1, the default `gdd_base_c` and
//! `forcing_start_doy`) reached on each day of the year, default climate,
//! over 30 years. A species' `bloom_gdd` for a target onset day is read
//! from it (then checked by the bench, `flowering_doy`).
//!
//!   cargo run -p dendro-core --release --example gdd_table [-- --base 5 --start 31]

use dendro_core::{ClimateParams, Genome, Simulation};

fn main() {
    let mut args = std::env::args().skip(1);
    let (mut base, mut start) = (5.0f32, 31u32);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--base" => base = args.next().unwrap().parse().unwrap(),
            "--start" => start = args.next().unwrap().parse().unwrap(),
            o => panic!("unknown {o}"),
        }
    }
    let years = 30u32;
    let mut sum = vec![0.0f64; 365];
    // Any genome: only the weather is read.
    let mut sim = Simulation::with_climate(Genome::registry()[0].clone(), 1, ClimateParams::default());
    for _ in 0..years {
        let mut g = 0.0f32;
        for d in 0..365u32 {
            sim.advance_days(1);
            if d >= start {
                g += (sim.temperature_c() - base).max(0.0);
            }
            sum[d as usize] += g as f64;
        }
    }
    println!("doy(1-based) gdd");
    for (d, s) in sum.iter().enumerate() {
        if d % 5 == 0 {
            println!("{} {:.0}", d + 1, s / years as f64);
        }
    }
}
