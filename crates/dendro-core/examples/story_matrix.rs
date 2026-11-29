//! Matrix of outcomes of the narrative vertical slice (docs/jeu/conception.md, §8 lot 0): every line
//! species × site × custom of the canon (`godot/story/canon.json`) is grown with its canonical events
//! (the 1827 gesture included, nobody plays), then classified like the game does (§3.4).
//!
//!   cargo run -p dendro-core --release --example story_matrix -- [--canon path] [--g 35] [--seed 1801]
//!       [--only L0] [--scan-g 30:40] [--threshold 0.5] [--replay-check]
//!
//! STORY_STEM_PROBE=<years>: storms young trees until the bole snaps and prints whether that counts as
//! a death (it must not, §3.4). STORY_TRACE=1: yearly vitality of each line on stderr.
//!
//! No species or soil is named here: they all come from the canon file (the CI greps the crates for
//! species-specific code). The canon is JSON; it is read with the RON parser, which accepts the JSON
//! subset the canon uses (objects, arrays, strings, numbers, booleans; no null).

use dendro_core::{ClimateParams, DamageKind, Genome, Simulation, SoilProfile, WindLoad};
use ron::Value;
use std::collections::BTreeMap;

type Ops = Vec<Op>;

#[derive(Clone, Debug)]
struct Op {
    day: u64,
    op: String,
    arg: String,
    if_alive: bool,
}

fn parse_op(s: &str) -> Option<Op> {
    let (body, if_alive) = match s.strip_suffix("?vivant") {
        Some(b) => (b, true),
        None => (s, false),
    };
    let f: Vec<&str> = body.split(':').collect();
    if f.len() < 3 {
        return None;
    }
    let year: u64 = f[0].parse().ok()?;
    let doy: u64 = f[1].parse().ok()?;
    Some(Op { day: year * 365 + doy.max(1) - 1, op: f[2].to_string(), arg: f.get(3).unwrap_or(&"0").to_string(), if_alive })
}

fn get<'a>(v: &'a Value, k: &str) -> &'a Value {
    match v {
        Value::Map(m) => m.iter().find(|(a, _)| matches!(a, Value::String(s) if s == k)).map(|(_, b)| b).unwrap_or_else(|| panic!("canon: missing key {k}")),
        _ => panic!("canon: {k} is not in an object"),
    }
}

fn strs(v: &Value) -> Vec<String> {
    match v {
        Value::Seq(s) => s.iter().map(|x| if let Value::String(t) = x { t.clone() } else { panic!("canon: not a string") }).collect(),
        Value::String(t) if t.is_empty() => vec![],
        Value::String(t) => vec![t.clone()],
        _ => panic!("canon: not a list"),
    }
}

fn num(v: &Value) -> f64 {
    match v {
        Value::Number(n) => n.into_f64(),
        _ => panic!("canon: not a number"),
    }
}

struct Canon {
    seed: u64,
    year_zero: i64,
    g: f32,
    common: Vec<String>,
    gesture: BTreeMap<String, Vec<String>>,
    customs: BTreeMap<String, Vec<String>>,
    l0: (String, String, String),
    species: Vec<String>,
    sites: Vec<String>,
    matrix_customs: Vec<String>,
}

fn read_canon(path: &str) -> Canon {
    let text = std::fs::read_to_string(path).unwrap_or_else(|e| panic!("{path}: {e}"));
    let v: Value = ron::from_str(&text).unwrap_or_else(|e| panic!("{path}: {e}"));
    let map_of = |k: &str| -> BTreeMap<String, Vec<String>> {
        match get(&v, k) {
            Value::Map(m) => m.iter().map(|(a, b)| (if let Value::String(s) = a { s.clone() } else { String::new() }, strs(b))).collect(),
            _ => panic!("canon: {k}"),
        }
    };
    let l0 = get(&v, "L0");
    let mx = get(&v, "matrice");
    let s = |x: &Value| if let Value::String(t) = x { t.clone() } else { panic!("canon: not a string") };
    Canon {
        seed: num(get(&v, "graine")) as u64,
        year_zero: num(get(&v, "annee_zero")) as i64,
        g: num(get(&v, "G")) as f32,
        common: strs(get(&v, "communs")),
        gesture: map_of("geste_1827"),
        customs: map_of("coutumes"),
        l0: (s(get(l0, "essence")), s(get(l0, "site")), s(get(l0, "taille_1827"))),
        species: strs(get(mx, "essences")),
        sites: strs(get(mx, "sites")),
        matrix_customs: strs(get(mx, "coutumes")),
    }
}

/// Everything the game's reading (`releve.gd`) needs for the matrix.
struct Outcome {
    state: &'static str,
    death_year: i64,
    resprouted: bool,
    k1987: i64,
    up_year: i64,
    height: f32,
    dbh: f32,
    collar: f32,
    recuts: u32,
    heads: u32,
    sprouts: u32,
    ring1976: f32,
    ring_ratio: f32,
    min_recent: (i64, f32),
    kept: Vec<i64>,
    rings: usize,
    pre_crit: (f32, f32, f32),
    first: String,
    soil_water: f32,
    saturated: f32,
    hash: u64,
    damages_2026: usize,
    break_h: f32,
}

fn apply(sim: &mut Simulation, op: &Op, g: f32) -> usize {
    if op.if_alive && !sim.trunk_alive() {
        return 0;
    }
    let a: f32 = if op.arg == "$G" { g } else { op.arg.parse().unwrap_or(0.0) };
    match op.op.as_str() {
        "top" => sim.top_at(a).map_or(0, |_| 1),
        "raise" => sim.raise_crown(a),
        "pollard" => sim.pollard_recut(),
        "coppice" => sim.coppice().map_or(0, |_| 1),
        "thin" => sim.thin_crown(a),
        "reduce" => sim.reduce_crown(a),
        "drought" => {
            sim.set_drought(a > 0.5);
            1
        }
        "storm" => {
            if op.arg == "$G" && sim.uprooted().is_some() {
                return 0; // the final storm only hits a standing tree
            }
            sim.storm(a).len()
        }
        other => panic!("unknown op {other}"),
    }
}

fn line_ops(c: &Canon, custom: &str) -> Ops {
    let mut v: Ops = Vec::new();
    for s in c.gesture.get(custom).into_iter().flatten().chain(c.customs.get(custom).into_iter().flatten()).chain(c.common.iter()) {
        v.push(parse_op(s).unwrap_or_else(|| panic!("bad op {s}")));
    }
    v.sort_by_key(|o| o.day);
    v
}

/// Grows the line up to (not including) the final storm; returns the sim and the remaining op.
/// Also tells whether a canonical felling (`coppice` op) was applied.
fn grow_to_final(c: &Canon, species: &str, site: &str, custom: &str, seed: u64) -> (Simulation, Op, bool) {
    let genome = Genome::by_id(species).unwrap_or_else(|| panic!("unknown species {species}"));
    let soil = SoilProfile::find_preset(site).unwrap_or_else(|| panic!("unknown soil {site}"));
    let profile = SoilProfile::presets().swap_remove(soil);
    let mut sim = Simulation::with_site(genome, seed, ClimateParams::default(), profile);
    sim.set_record_wind_debris(true);
    let ops = line_ops(c, custom);
    let (last, rest) = ops.split_last().expect("canon has a final storm");
    let mut felled = false;
    let trace = std::env::var("STORY_TRACE").is_ok();
    for op in rest {
        let mut now = sim.days_elapsed();
        while op.day > now {
            let step = if trace { (op.day - now).min(365) } else { op.day - now };
            sim.advance_days(step as u32);
            now = sim.days_elapsed();
            if trace {
                let v = sim.vitality();
                let pm = sim.prune_metrics();
                eprintln!(
                    "  an {} : h {:.1} m, dbh {:.1}, feuilles {:.0} m2, réserve {:.2}, vigueur {:.2}, p_mort {:.3}, tronc {}, rejets {}, mort {:?}",
                    now / 365, sim.height_m(), sim.dbh_cm(), pm.leaf_area_m2, v.reserve, v.vigour, v.death_probability, sim.trunk_alive(), pm.sprouts, v.death_age_years
                );
            }
        }
        let n = apply(&mut sim, op, c.g);
        if trace {
            eprintln!("  -> jour {} : {} {} : {} coupe(s)", op.day, op.op, op.arg, n);
        }
        felled |= op.op == "coppice" && n > 0;
    }
    let now = sim.days_elapsed();
    sim.advance_days((last.day - now) as u32);
    (sim, last.clone(), felled)
}

fn finish(c: &Canon, mut sim: Simulation, last: &Op, felled: bool, g: f32, threshold: f32, with_crit: bool) -> Outcome {
    let yz = c.year_zero;
    let az = sim.climate_params().wind_towards_deg;
    let crit = if with_crit && sim.uprooted().is_none() {
        sim.mechanics_model().critical_speeds(&WindLoad { azimuth_deg: az, ..WindLoad::new(0.0) })
    } else {
        Default::default()
    };
    let first = crit.first().map_or("aucun".to_string(), |(m, v)| format!("{} {:.0}", m.label_fr(), v));
    let soil_water = sim.soil_water();
    let saturated = sim.mechanics_model().saturated_root_fraction();
    let (height, dbh, collar) = (sim.height_m(), sim.dbh_cm(), sim.collar_diameter_cm());
    let before = sim.wind_history().len();
    let final_day = last.day;
    apply(&mut sim, last, g);
    let hist = sim.wind_history().to_vec();
    let new: Vec<_> = hist[before..].iter().filter(|d| d.day == final_day).collect();
    let vit = sim.vitality();
    let pm = sim.prune_metrics();
    let bm = sim.bole_metrics();
    let state: &'static str = if felled && pm.sprouts > 0 {
        "mort_abattu_rejets"
    } else if felled {
        "mort_abattu"
    } else if sim.uprooted().is_some() {
        "deracine"
    } else if vit.death_age_years.is_some() && vit.resprouted {
        "mort_rejets"
    } else if vit.death_age_years.is_some() && vit.standing_dead && !vit.collapsed {
        "mort_sur_pied"
    } else if vit.death_age_years.is_some() && vit.collapsed {
        "mort_effondre"
    } else if vit.death_age_years.is_some() {
        "mort_autre"
    } else if new.iter().any(|d| d.kind == DamageKind::Stem) {
        "tronc_casse"
    } else if new.iter().any(|d| d.kind == DamageKind::Top) {
        "cime_cassee"
    } else if new.iter().any(|d| d.kind == DamageKind::Limb) {
        "branches"
    } else {
        "intact"
    };
    // Most severe damage of 1987: uprooted (3) > stem (0) > top (1) > limb (2).
    let severity = |k: i64| match k {
        3 => 4,
        0 => 3,
        1 => 2,
        2 => 1,
        _ => 0,
    };
    let k1987 = hist.iter().filter(|d| d.storm && d.day / 365 == 185).map(|d| d.kind.code() as i64).max_by_key(|k| severity(*k)).unwrap_or(-1);
    let rings = sim.rings().to_vec();
    for (i, r) in rings.iter().enumerate() {
        assert_eq!(r.year as usize, i, "ring {i} has year {}", r.year);
    }
    let w: Vec<f32> = rings.iter().map(|r| r.width_mm).collect();
    let ring1976 = w.get(174).copied().unwrap_or(f32::NAN);
    let base: f32 = if w.len() > 174 { w[164..174].iter().sum::<f32>() / 10.0 } else { f32::NAN };
    let mut min_recent = (-1i64, f32::INFINITY);
    for (i, &x) in w.iter().enumerate().take(225).skip(168) {
        if x < min_recent.1 {
            min_recent = (i as i64, x);
        }
    }
    let mut kept: Vec<i64> = Vec::new();
    for (i, r) in rings.iter().enumerate() {
        let lo = i.saturating_sub(10);
        let narrow = if i >= 10 {
            let mut prev: Vec<f32> = w[lo..i].to_vec();
            prev.sort_by(|a, b| a.total_cmp(b));
            r.width_mm < threshold * prev[prev.len() / 2]
        } else {
            false
        };
        if r.forced_drought || narrow || i == 0 || i + 1 == rings.len() {
            kept.push(yz + i as i64);
        }
    }
    for d in hist.iter().filter(|d| d.storm) {
        kept.push(yz + (d.day / 365) as i64);
    }
    for e in sim.prune_journal() {
        if !e.natural {
            kept.push(yz + (e.day / 365) as i64);
        }
    }
    kept.sort();
    kept.dedup();
    Outcome {
        state,
        // `death_age_years` is the age at death: the index of the year of death + 1.
        death_year: vit.death_age_years.map_or(-1, |a| yz + a as i64 - 1),
        resprouted: vit.resprouted,
        k1987,
        up_year: sim.uprooted().map_or(-1, |(d, _)| yz + (d / 365) as i64),
        height,
        dbh,
        collar,
        recuts: bm.pollard_max_recuts,
        heads: bm.pollard_heads,
        sprouts: pm.sprouts,
        ring1976,
        ring_ratio: ring1976 / base,
        min_recent: (if min_recent.0 >= 0 { yz + min_recent.0 } else { -1 }, min_recent.1),
        kept,
        rings: rings.len(),
        pre_crit: (crit.uprooting.unwrap_or(-1.0), crit.stem_break.unwrap_or(-1.0), crit.limb_break.unwrap_or(-1.0)),
        first,
        soil_water,
        saturated,
        hash: sim.state_hash(),
        damages_2026: new.len(),
        break_h: new.iter().filter(|d| d.kind == DamageKind::Stem).map(|d| d.height_m).next().unwrap_or(-1.0),
    }
}

fn row(label: &str, o: &Outcome) {
    let kept_tail: Vec<String> = o.kept.iter().rev().take(6).map(|y| y.to_string()).collect();
    println!(
        "| {label} | **{}** | {} | {} | {} | {:.1} | {:.1} | {:.0} | {}/{} | {} | {:.2} ({:.2}) | {} {:.2} | {} | {} ({}…) | {:.0}/{:.0}/{:.0} | {} | {:.2} / {:.2} | {} {} | `{:016x}` |",
        o.state,
        if o.death_year >= 0 { format!("{}{}", o.death_year, if o.resprouted { " rejets" } else { "" }) } else { "—".into() },
        o.k1987,
        if o.up_year >= 0 { o.up_year.to_string() } else { "—".into() },
        o.height,
        o.dbh,
        o.collar,
        o.recuts,
        o.heads,
        o.sprouts,
        o.ring1976,
        o.ring_ratio,
        o.min_recent.0,
        o.min_recent.1,
        o.rings,
        o.kept.len(),
        kept_tail.join(" "),
        o.pre_crit.0,
        o.pre_crit.1,
        o.pre_crit.2,
        o.first,
        o.soil_water,
        o.saturated,
        o.damages_2026,
        if o.break_h >= 0.0 { format!("à {:.1} m", o.break_h) } else { String::new() },
        o.hash
    );
}

fn main() {
    let mut canon_path = format!("{}/../../godot/story/canon.json", env!("CARGO_MANIFEST_DIR"));
    let (mut g_over, mut seed_over, mut only, mut scan, mut threshold, mut replay_check) = (None, None, String::new(), None, 0.5f32, false);
    let mut args = std::env::args().skip(1);
    while let Some(a) = args.next() {
        match a.as_str() {
            "--canon" => canon_path = args.next().unwrap(),
            "--g" => g_over = Some(args.next().unwrap().parse::<f32>().unwrap()),
            "--seed" => seed_over = Some(args.next().unwrap().parse::<u64>().unwrap()),
            "--only" => only = args.next().unwrap(),
            "--replay-check" => replay_check = true,
            "--threshold" => threshold = args.next().unwrap().parse().unwrap(),
            "--scan-g" => {
                let s = args.next().unwrap();
                let (a, b) = s.split_once(':').unwrap();
                scan = Some((a.parse::<u32>().unwrap(), b.parse::<u32>().unwrap()));
            }
            other => panic!("unknown argument {other}"),
        }
    }
    let mut c = read_canon(&canon_path);
    if std::env::var("STORY_STEM_PROBE").is_ok() {
        // A broken bole (kind 0) must not count as a death (§3.4): storm young trees until one snaps.
        for sp in &c.species {
            for g in (30..=70).step_by(4) {
                let profile = SoilProfile::presets().swap_remove(0);
                let mut sim = Simulation::with_site(Genome::by_id(sp).unwrap(), c.seed, ClimateParams::default(), profile);
                sim.advance_days(std::env::var("STORY_STEM_PROBE").unwrap().parse::<u32>().unwrap_or(40) * 365 + 200);
                let d = sim.storm(g as f32);
                if !d.is_empty() && !d.iter().any(|x| x.kind == DamageKind::Stem) {
                    println!("{sp} G={g}: {:?}", d.iter().map(|x| x.kind).collect::<Vec<_>>());
                    break;
                }
                if d.iter().any(|x| x.kind == DamageKind::Stem) {
                    sim.advance_days(365);
                    let v = sim.vitality();
                    println!("{sp} G={g}: tronc cassé ; death_age {:?}, trunk_alive {}, alive {}, resprouted {}", v.death_age_years, sim.trunk_alive(), sim.is_alive(), v.resprouted);
                    break;
                }
            }
        }
        return;
    }
    if let Some(g) = g_over {
        c.g = g;
    }
    let seed = seed_over.unwrap_or(c.seed);
    println!("Canon : {canon_path}, G = {:.1} m/s ({:.0} km/h), graine {seed}, seuil du cerne retenu {threshold}", c.g, c.g * 3.6);
    println!();
    println!("| Ligne | État 2026 | Mort | kind 1987 | Déraciné | H (m) | DBH (cm) | Collet (cm) | recoupes/têtes | rejets | cerne 1976 mm (rapport) | min 1970-2026 | cernes | retenues (dernières) | crit. déracinement/tronc/branche (m/s) | premier mode | REW / racines saturées (veille) | dégâts 2026 | hachage |");
    println!("|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|");
    let mut lines: Vec<(String, String, String, String)> = vec![("L0".into(), c.l0.0.clone(), c.l0.1.clone(), c.l0.2.clone())];
    if only != "L0" {
        for sp in &c.species {
            for site in &c.sites {
                for cu in &c.matrix_customs {
                    lines.push((format!("{sp} · {site} · {cu}"), sp.clone(), site.clone(), cu.clone()));
                }
            }
        }
    }
    for (label, sp, site, cu) in &lines {
        let t0 = std::time::Instant::now();
        let (sim, last, felled) = grow_to_final(&c, sp, site, cu, seed);
        if let (Some((a, b)), true) = (scan, label == "L0") {
            for g in a..=b {
                let o = finish(&c, sim.checkpoint(), &last, felled, g as f32, threshold, g == a);
                row(&format!("L0, G = {g}"), &o);
            }
        }
        let fresh = {
            let genome = Genome::by_id(sp).unwrap();
            let profile = SoilProfile::presets().swap_remove(SoilProfile::find_preset(site).unwrap());
            let mut f = Simulation::with_site(genome, seed, ClimateParams::default(), profile);
            f.set_record_wind_debris(true);
            f
        };
        let o = finish(&c, sim.checkpoint(), &last, felled, c.g, threshold, true);
        row(label, &o);
        if replay_check {
            // The final state rebuilt from its log alone, then a rewind to February 1827 followed by a
            // forward advance (C4's method): both must give the same hash as the scripted run.
            let mut live = sim;
            apply(&mut live, &last, c.g);
            let log = live.prune_log().to_vec();
            let end = live.days_elapsed();
            let replayed = Simulation::replayed(&fresh, &log, end);
            let mut rewound = Simulation::replayed(&fresh, &log, 25 * 365 + 39);
            rewound.advance_days((end - rewound.days_elapsed()) as u32);
            println!(
                "<!-- {label}: scripted {:016x}, replayed {:016x}, rewound+advanced {:016x}, log {} events -->",
                live.state_hash(),
                replayed.state_hash(),
                rewound.state_hash(),
                log.len()
            );
        }
        eprintln!("{label}: {:.1} s", t0.elapsed().as_secs_f32());
    }
}
