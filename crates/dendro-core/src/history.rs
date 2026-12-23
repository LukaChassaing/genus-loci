//! Moving through a tree's past: yearly checkpoints and the branch rule.
//!
//! A [`History`] follows a live [`Simulation`] and keeps copies of it at the
//! start of whole years (day `365 * y`, before that day's logged events are
//! applied), so that the tree can be put back to any earlier day by
//! restoring the latest copy at or before it and replaying the intervention
//! log from there ([`Simulation::replayed`]). Replaying is deterministic:
//! growing on from the restored state gives exactly the tree that grew
//! there the first time, as long as nothing new is logged.
//!
//! **Branch rule.** The log keeps the events later than the restored day
//! (they are re-applied when their day comes again). Any new logged action
//! (a cut, a storm, a drought switched on or off, a greenhouse...) made
//! while the tree is in its past drops those later events
//! (`PruneState::record`): a new branch starts on that day. The years
//! grown on the old branch after that day are the *abandoned future*;
//! [`History::observe`] reports it once ([`Abandoned`]: the old log and the
//! furthest day reached) so that the front-end can keep it, e.g. as a save
//! file, and tell the player. Checkpoints later than the branch day are
//! dropped, and the furthest day reached ([`History::horizon`]) becomes
//! today.
//!
//! **Memory.** A checkpoint is a full copy of the simulation (scratch
//! buffers dropped): about 1 MB for a 25-year oak, 2.3 MB at 100 years,
//! 3 MB at 200 years (resident memory measured by
//! `tests/history.rs::performance_history_oak`). Copies are kept every
//! `stride` years under a memory budget: when the budget is exceeded the
//! stride doubles and every other copy goes. Every year stays reachable;
//! only the replay before reaching it gets longer (at most `stride` years,
//! 20 to 40 ms per year of an old oak).
//!
//! Not covered: changes that are not logged (`Simulation::set_site`, a new
//! weather seed) are not replayed; the front-end restarts the history when
//! it makes them.

use crate::pruning::LogEvent;
use crate::sim::{Simulation, DAYS_PER_YEAR};

/// Default memory budget of the checkpoints (bytes): a 200-year oak keeps
/// one copy every 2 years under it.
pub const DEFAULT_BUDGET_BYTES: usize = 256 << 20;

/// Bytes of a checkpoint per shoot node (estimate; calibrated against the
/// resident memory of copies of a 25- to 200-year oak, 110 to 130 B per
/// node, see `tests/history.rs`).
pub const BYTES_PER_NODE: usize = 125;

/// The branch the player left: the log as it was and the furthest day
/// that branch had reached.
#[derive(Clone, Debug, PartialEq)]
pub struct Abandoned {
    /// Day on which the new branch started.
    pub branch_day: u64,
    /// Furthest day grown on the old branch.
    pub horizon: u64,
    /// The old branch's whole log (events after `branch_day` included).
    pub log: Vec<LogEvent>,
}

/// Yearly checkpoints of one tree and its branch bookkeeping.
#[derive(Clone, Debug)]
pub struct History {
    base: Simulation,
    /// Copies at the start of whole years, ascending day, all on the
    /// current branch.
    points: Vec<Simulation>,
    sizes: Vec<usize>,
    /// Years between two kept copies (1, 2, 4...).
    stride: u32,
    budget: usize,
    /// Furthest day reached on the current branch.
    horizon: u64,
    /// The log as last observed.
    log: Vec<LogEvent>,
}

impl Simulation {
    /// Number of shoot nodes (living and dead): the size of the tree's state.
    pub fn shoot_node_count(&self) -> usize {
        self.shoots.nodes.len()
    }

    /// Estimated memory of a checkpoint of this simulation (bytes).
    pub fn checkpoint_bytes_estimate(&self) -> usize {
        64 * 1024 + self.shoot_node_count() * BYTES_PER_NODE
    }

    /// True when no event logged for today has been applied yet (the state
    /// is the start of the day): a checkpoint taken now replays exactly.
    fn at_start_of_day(&self) -> bool {
        let log = self.prune_log();
        let first_today = log.iter().position(|e| e.day >= self.day).unwrap_or(log.len());
        self.prune.cursor <= first_today
    }
}

impl History {
    /// A history starting at `sim` (usually the fresh day-0 simulation; the
    /// past before it cannot be revisited).
    pub fn new(sim: &Simulation, budget_bytes: usize) -> History {
        History {
            base: sim.checkpoint(),
            points: Vec::new(),
            sizes: Vec::new(),
            stride: 1,
            budget: budget_bytes.max(1),
            horizon: sim.days_elapsed(),
            log: sim.prune_log().to_vec(),
        }
    }

    /// Day of the oldest reachable state.
    pub fn start_day(&self) -> u64 {
        self.base.days_elapsed()
    }

    /// Furthest day reached on the current branch.
    pub fn horizon(&self) -> u64 {
        self.horizon
    }

    /// Days of the kept checkpoints, oldest first.
    pub fn checkpoint_days(&self) -> Vec<u64> {
        self.points.iter().map(|p| p.days_elapsed()).collect()
    }

    /// Estimated memory of the kept checkpoints (bytes, base included).
    pub fn bytes(&self) -> usize {
        self.sizes.iter().sum::<usize>() + self.base.checkpoint_bytes_estimate()
    }

    /// Years between two kept checkpoints.
    pub fn stride(&self) -> u32 {
        self.stride
    }

    /// Follow the live simulation: call after every step and before every
    /// seek. Notices a changed log (a new branch: returns the abandoned
    /// future when there was one), moves the horizon, and keeps a copy when
    /// `sim` stands at the start of a whole year.
    pub fn observe(&mut self, sim: &Simulation) -> Option<Abandoned> {
        let now = sim.days_elapsed();
        let mut abandoned = None;
        let log = sim.prune_log();
        if log != self.log.as_slice() {
            // First event that differs: everything up to the start of its day still holds.
            let i = self.log.iter().zip(log).position(|(a, b)| a != b).unwrap_or(self.log.len().min(log.len()));
            let div = match (self.log.get(i), log.get(i)) {
                (Some(a), Some(b)) => a.day.min(b.day),
                (Some(a), None) => a.day,
                (None, Some(b)) => b.day,
                (None, None) => now,
            };
            if self.horizon > now {
                abandoned = Some(Abandoned { branch_day: now, horizon: self.horizon, log: std::mem::take(&mut self.log) });
                self.horizon = now;
            }
            let keep = self.points.iter().take_while(|p| p.days_elapsed() <= div).count();
            self.points.truncate(keep);
            self.sizes.truncate(keep);
            self.log = log.to_vec();
        }
        self.horizon = self.horizon.max(now);
        if now % DAYS_PER_YEAR as u64 == 0 && now > self.start_day() && sim.at_start_of_day() {
            let year = (now / DAYS_PER_YEAR as u64) as u32;
            let have = self.points.last().map_or(0, |p| p.days_elapsed());
            if year % self.stride == 0 && now > have {
                self.points.push(sim.checkpoint());
                self.sizes.push(sim.checkpoint_bytes_estimate());
                self.thin();
            }
        }
        abandoned
    }

    /// Doubles the stride until the copies fit the budget.
    fn thin(&mut self) {
        while self.bytes() > self.budget && self.points.len() > 1 {
            self.stride *= 2;
            let stride = self.stride as u64 * DAYS_PER_YEAR as u64;
            let mut k = 0;
            let keep: Vec<bool> = self.points.iter().map(|p| p.days_elapsed() % stride == 0).collect();
            self.points.retain(|_| {
                k += 1;
                keep[k - 1]
            });
            k = 0;
            self.sizes.retain(|_| {
                k += 1;
                keep[k - 1]
            });
        }
    }

    /// Latest kept state at or before `day` (the base when none).
    pub fn state_before(&self, day: u64) -> &Simulation {
        self.points.iter().rev().find(|p| p.days_elapsed() <= day).unwrap_or(&self.base)
    }

    /// The tree on `day` of the current branch, with the events logged for
    /// that day applied (as the live tree is right after the player acted
    /// that day), rebuilt from the latest checkpoint at or before it, or
    /// from `live` itself when that is closer. `live` must be the observed
    /// simulation. Later events stay in the log.
    pub fn seek(&self, live: &Simulation, day: u64) -> Simulation {
        let day = day.max(self.start_day());
        let from = self.state_before(day);
        let live_day = live.days_elapsed();
        let mut s = if live_day <= day && live_day >= from.days_elapsed() {
            let mut s = live.checkpoint();
            advance(&mut s, day);
            s
        } else {
            Simulation::replayed(from, &self.log, day)
        };
        s.apply_due_events();
        s
    }
}

fn advance(s: &mut Simulation, to_day: u64) {
    while s.days_elapsed() < to_day {
        let n = (to_day - s.days_elapsed()).min(3650) as u32;
        s.advance_days(n);
    }
}
