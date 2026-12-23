//! Moving through a tree's past (`dendro_core::history`): a rewound tree that grows on is the tree that
//! grew directly, a new action in the past starts a new branch, and the memory budget thins the copies.

use dendro_core::{Genome, History, Simulation};

const Y: u64 = 365;

/// Grow `s` to `to_day`, stopping at every year start so that `h` keeps its copies (as the front-end does).
fn grow(s: &mut Simulation, h: &mut History, to_day: u64) {
    h.observe(s);
    while s.days_elapsed() < to_day {
        let next_year = (s.days_elapsed() / Y + 1) * Y;
        let n = (to_day.min(next_year) - s.days_elapsed()) as u32;
        s.advance_days(n);
        h.observe(s);
    }
}

/// A 30-year oak with cuts, a drought and a storm, some of them on the very day a yearly copy is taken.
/// Returns the tree and, on a few days, `(day, state hash, height, diameter, shoot nodes)` as grown.
fn scripted(h: &mut History) -> (Simulation, Vec<(u64, u64, f32, f32, usize)>) {
    let mut s = Simulation::new(Genome::quercus_robur(), 3);
    *h = History::new(&s, dendro_core::history::DEFAULT_BUDGET_BYTES);
    let mut hashes = Vec::new();
    grow(&mut s, h, 6 * Y + 40);
    assert!(s.raise_crown(0.8) > 0);
    grow(&mut s, h, 10 * Y + 100);
    s.set_drought(true);
    grow(&mut s, h, 11 * Y); // a year start: the copy is taken before the drought ends
    s.set_drought(false);
    grow(&mut s, h, 12 * Y + 150);
    hashes.push((s.days_elapsed(), s.state_hash(), s.height_m(), s.dbh_cm(), s.shoot_node_count()));
    grow(&mut s, h, 18 * Y);
    assert!(s.thin_crown(0.2) > 0);
    grow(&mut s, h, 20 * Y);
    hashes.push((s.days_elapsed(), s.state_hash(), s.height_m(), s.dbh_cm(), s.shoot_node_count()));
    grow(&mut s, h, 23 * Y + 200);
    s.storm(28.0);
    grow(&mut s, h, 30 * Y);
    hashes.push((s.days_elapsed(), s.state_hash(), s.height_m(), s.dbh_cm(), s.shoot_node_count()));
    (s, hashes)
}

#[test]
fn rewound_tree_grows_back_into_the_same_tree() {
    let mut h = History::new(&Simulation::new(Genome::quercus_robur(), 3), 1);
    let (live, hashes) = scripted(&mut h);
    assert_eq!(h.horizon(), 30 * Y);
    assert!(h.checkpoint_days().len() >= 29, "{:?}", h.checkpoint_days());
    let end = *hashes.last().unwrap();
    let fresh = Simulation::new(Genome::quercus_robur(), 3);
    for &(day, hash, height, dbh, nodes) in &hashes {
        let back = h.seek(&live, day);
        assert_eq!(back.days_elapsed(), day);
        // The rewound tree keeps the later events in its log (they come back on their day), so its state is
        // the one grown directly from germination with the whole log; its wood is the one grown live.
        assert_eq!(back.state_hash(), Simulation::replayed(&fresh, live.prune_log(), day).state_hash(), "rewound to day {day}");
        assert_eq!((back.height_m(), back.dbh_cm(), back.shoot_node_count()), (height, dbh, nodes), "rewound to day {day}");
        if day == end.0 {
            assert_eq!(back.state_hash(), hash);
        }
    }
    // Rewound before every event, then grown on: the logged events come back on their day.
    for from in [3 * Y + 100, 11 * Y, 12 * Y + 150, 18 * Y, 25 * Y + 7] {
        let mut s = h.seek(&live, from);
        let mut h2 = h.clone();
        assert!(h2.observe(&s).is_none(), "seeking alone abandons nothing");
        grow(&mut s, &mut h2, end.0);
        assert_eq!(s.state_hash(), end.1, "rewound to day {from} and grown back");
        assert_eq!(h2.horizon(), 30 * Y);
    }
}

#[test]
fn new_action_in_the_past_starts_a_new_branch() {
    let mut h = History::new(&Simulation::new(Genome::quercus_robur(), 3), 1);
    let (live, _) = scripted(&mut h);
    let old_log = live.prune_log().to_vec();
    let branch = 15 * Y + 60;
    let mut s = h.seek(&live, branch);
    assert!(h.observe(&s).is_none());
    assert!(s.raise_crown(2.0) > 0);
    let gone = h.observe(&s).expect("the future after the new cut is abandoned");
    assert_eq!((gone.branch_day, gone.horizon), (branch, 30 * Y));
    assert_eq!(gone.log, old_log);
    assert_eq!(h.horizon(), branch);
    assert!(h.checkpoint_days().iter().all(|&d| d <= branch));
    // The later events (the thinning of year 18, the storm of year 23) are gone from the log.
    assert!(s.prune_log().iter().all(|e| e.day <= branch));
    assert!(s.prune_log().len() < old_log.len());
    grow(&mut s, &mut h, 30 * Y);
    let fresh = Simulation::new(Genome::quercus_robur(), 3);
    let direct = Simulation::replayed(&fresh, s.prune_log(), 30 * Y);
    assert_eq!(s.state_hash(), direct.state_hash(), "the new branch is the tree grown directly with its log");
    // And rewinding on the new branch is exact too.
    assert_eq!(h.seek(&s, 22 * Y + 10).state_hash(), Simulation::replayed(&fresh, s.prune_log(), 22 * Y + 10).state_hash());
}

#[test]
fn memory_budget_thins_the_copies_and_seeking_stays_exact() {
    let mut s = Simulation::new(Genome::quercus_robur(), 9);
    let mut h = History::new(&s, 3 << 20);
    grow(&mut s, &mut h, 25 * Y);
    assert!(h.stride() > 1, "a 3 MB budget cannot hold 25 copies");
    assert!(h.bytes() <= 3 << 20 || h.checkpoint_days().len() == 1, "{} bytes", h.bytes());
    let stride = h.stride() as u64 * Y;
    assert!(h.checkpoint_days().iter().all(|d| d % stride == 0), "{:?}", h.checkpoint_days());
    let mut direct = Simulation::new(Genome::quercus_robur(), 9);
    direct.advance_days((17 * Y + 300) as u32);
    assert_eq!(h.seek(&s, 17 * Y + 300).state_hash(), direct.state_hash());
}

fn rss_kb() -> Option<i64> {
    let s = std::fs::read_to_string("/proc/self/status").ok()?;
    s.lines().find(|l| l.starts_with("VmRSS"))?.split_whitespace().nth(1)?.parse().ok()
}

/// Costs of the yearly copies for a 100- and a 200-year oak: memory of one copy (resident memory measured
/// on Linux, and the estimate), memory if every year were kept, what the default budget keeps, and the time
/// of a jump back (best case: onto a copy; worst case: the replay of a whole stride).
#[test]
#[ignore]
fn performance_history_oak() {
    let mut s = Simulation::new(Genome::quercus_robur(), 7);
    let mut h = History::new(&s, dendro_core::history::DEFAULT_BUDGET_BYTES);
    let mut all_years: usize = 0;
    let mut grown_to = 0;
    for age in [100u64, 200] {
        let t = std::time::Instant::now();
        while s.days_elapsed() < age * Y {
            s.advance_days(Y as u32);
            h.observe(&s);
            all_years += s.checkpoint_bytes_estimate();
        }
        let grow_s = t.elapsed().as_secs_f64();
        let r0 = rss_kb();
        let copies: Vec<Simulation> = (0..8).map(|_| s.checkpoint()).collect();
        let measured = match (r0, rss_kb()) {
            (Some(a), Some(b)) => format!("{:.2} MB", (b - a) as f64 / 8.0 / 1024.0),
            _ => "n/a".into(),
        };
        drop(copies);
        let time = |day: u64| {
            let t = std::time::Instant::now();
            let back = h.seek(&s, day);
            assert_eq!(back.days_elapsed(), day);
            t.elapsed().as_secs_f64() * 1e3
        };
        let stride = h.stride() as u64;
        let on_copy = time((age / 2 / stride) * stride * Y);
        let worst = time(((age / 2 / stride) * stride + stride) * Y - 1);
        println!(
            "oak {age} years ({:.1} s of growth since {grown_to}): one copy {measured} measured, {:.2} MB estimated; every year kept: {:.0} MB; \
             kept under the {} MB budget: {} copies, every {} year(s), {:.0} MB; jump back onto a copy {on_copy:.0} ms, worst jump {worst:.0} ms",
            grow_s,
            s.checkpoint_bytes_estimate() as f64 / 1048576.0,
            all_years as f64 / 1048576.0,
            dendro_core::history::DEFAULT_BUDGET_BYTES >> 20,
            h.checkpoint_days().len(),
            h.stride(),
            h.bytes() as f64 / 1048576.0
        );
        grown_to = age;
        assert!(worst < 1500.0, "a jump must stay under 1.5 s");
    }
}
