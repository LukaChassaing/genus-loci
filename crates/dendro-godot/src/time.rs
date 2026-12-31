//! Moving through the tree's past in the free mode (child module of `backend`): the yearly checkpoints
//! of `dendro_core::History`, the jump to a day, the abandoned future and the copies shown side by side.
//!
//! Off by default (the workshop, the story and the comparison trees keep no history); the free mode turns
//! it on (`TreeSim.time_enable`). Every step of `Backend::advance_days` stops at the start of each year
//! and is observed, so the history holds a copy of every year (or every 2, 4... years under its memory
//! budget, `dendro_core::history`).

use super::Backend;
use dendro_core::history::DEFAULT_BUDGET_BYTES;
use dendro_core::save::SavedEvent;
use dendro_core::{Abandoned, Action, History, SaveError, SaveFile, Simulation, DAYS_PER_YEAR};
use std::path::Path;

#[derive(Default)]
pub struct TimeState {
    pub on: bool,
    pub history: Option<History>,
    /// The branch left by the last action in the past, until the front-end keeps it.
    pub abandoned: Option<Abandoned>,
    /// Height (m) and trunk diameter (cm) at the furthest day reached (for the abandoned branch's save).
    horizon_stats: (f32, f32),
    /// The same, for the abandoned branch.
    abandoned_stats: (f32, f32),
    /// Duration of the last jump (ms).
    pub last_seek_ms: f64,
}

impl Backend {
    /// Keep (or drop) the yearly checkpoints of this tree; the history starts from the current state.
    pub fn time_enable(&mut self, on: bool) {
        self.time.on = on;
        self.time.history = None;
        self.time.abandoned = None;
        if on {
            self.time_restart(None);
        }
    }

    /// A new history from `start` (or from the current tree): after a reset, a load, a new weather seed.
    pub(crate) fn time_restart(&mut self, start: Option<&Simulation>) {
        if !self.time.on {
            return;
        }
        self.time.abandoned = None;
        let mut h = History::new(start.unwrap_or(&self.sim), DEFAULT_BUDGET_BYTES);
        h.observe(&self.sim);
        self.time.horizon_stats = (self.sim.height_m(), self.sim.dbh_cm());
        self.time.history = Some(h);
    }

    /// A history built while a save was replayed (`save_load.rs`).
    pub(crate) fn time_install(&mut self, h: History) {
        if self.time.on {
            self.time.abandoned = None;
            self.time.horizon_stats = (self.sim.height_m(), self.sim.dbh_cm());
            self.time.history = Some(h);
        }
    }

    /// Follow the live tree (after a step, before a jump). A new action in the past leaves a branch.
    pub(crate) fn time_observe(&mut self) {
        let Some(h) = self.time.history.as_mut() else { return };
        if let Some(a) = h.observe(&self.sim) {
            self.time.abandoned = Some(a);
            self.time.abandoned_stats = self.time.horizon_stats;
        }
        if self.sim.days_elapsed() >= h.horizon() {
            self.time.horizon_stats = (self.sim.height_m(), self.sim.dbh_cm());
        }
    }

    /// Advance `whole` days, stopping at the start of each year for the history.
    pub(crate) fn time_advance(&mut self, whole: u32) -> bool {
        if self.time.history.is_none() {
            return self.sim.advance_days(whole);
        }
        self.time_observe();
        let mut left = whole as u64;
        let mut changed = false;
        let y = DAYS_PER_YEAR as u64;
        while left > 0 {
            let d = self.sim.days_elapsed();
            let n = left.min((d / y + 1) * y - d);
            changed |= self.sim.advance_days(n as u32);
            left -= n;
            self.time_observe();
        }
        changed
    }

    /// The tree on `day` of its current branch; false when there is no history (the caller falls back).
    pub(crate) fn time_seek(&mut self, day: u64) -> bool {
        if self.time.history.is_none() {
            return false;
        }
        self.time_observe();
        let t = std::time::Instant::now();
        let now = self.sim.days_elapsed();
        let h = self.time.history.as_ref().expect("history");
        if day >= now && h.state_before(day).days_elapsed() <= now {
            // Forward with no copy ahead: grow on (the yearly copies are taken on the way).
            self.time_advance((day - now) as u32);
            self.time.last_seek_ms = t.elapsed().as_secs_f64() * 1e3;
            return true;
        }
        let sim = h.seek(&self.sim, day);
        self.time.last_seek_ms = t.elapsed().as_secs_f64() * 1e3;
        self.adopt(sim);
        true
    }

    /// Latest copy at or before `day` from the history, if one is closer than `other`.
    pub(crate) fn time_state_before(&self, day: u64) -> Option<&Simulation> {
        self.time.history.as_ref().map(|h| h.state_before(day))
    }

    /// `(start day, furthest day, kept copies, years between copies, estimated MB, last jump ms)`.
    pub fn time_summary(&mut self) -> Option<(u64, u64, usize, u32, f64, f64)> {
        self.time_observe();
        let h = self.time.history.as_ref()?;
        Some((h.start_day(), h.horizon(), h.checkpoint_days().len(), h.stride(), h.bytes() as f64 / 1048576.0, self.time.last_seek_ms))
    }

    /// Write the abandoned branch (the old log grown to its furthest day) as a save named `name`.
    pub fn time_save_abandoned(&mut self, path: &Path, name: &str, written_unix: i64) -> Result<(), SaveError> {
        let Some(a) = self.time.abandoned.take() else { return Err(SaveError::Invalid("aucune suite abandonnée".into())) };
        let mut file = SaveFile::capture(&self.sim, name, written_unix);
        file.breeding = self.breeding.clone();
        file.events = a.log.iter().map(SavedEvent::from).collect();
        file.day = a.horizon;
        file.meta.age_years = a.horizon as f32 / DAYS_PER_YEAR as f32;
        file.meta.cuts = a.log.iter().filter(|e| matches!(e.action, Action::Cut(_))).count() as u32;
        file.meta.height_m = self.time.abandoned_stats.0;
        file.meta.dbh_cm = self.time.abandoned_stats.1;
        file.meta.state_hash = String::new(); // not computed (the old branch is no longer in memory)
        file.write(path)
    }

    /// Branch day and furthest day of the abandoned branch waiting to be kept.
    pub fn time_abandoned(&self) -> Option<(u64, u64)> {
        self.time.abandoned.as_ref().map(|a| (a.branch_day, a.horizon))
    }

    /// A copy of this tree for a side-by-side view: on `day` of the current branch, or (`unpruned`)
    /// the same tree with every cut left out, started from the last state before its first cut (the
    /// caller grows it to the day it wants). Same site, species, genetic values; no history.
    pub fn time_copy(&mut self, day: u64, unpruned: bool) -> Backend {
        self.time_observe();
        let mut b = Backend::with_site_bred_free(self.sim.seed(), self.soil, self.species, &self.breeding, self.curiosities);
        b.lineage = self.lineage.clone();
        let sim = if unpruned {
            let log = self.sim.prune_log().to_vec();
            let first_cut = log.iter().find(|e| matches!(e.action, Action::Cut(_))).map_or(u64::MAX, |e| e.day);
            let start = self.time_state_before(first_cut.min(day)).cloned().unwrap_or_else(|| b.sim.checkpoint());
            let kept: Vec<_> = log.into_iter().filter(|e| !matches!(e.action, Action::Cut(_))).collect();
            Simulation::replayed(&start, &kept, start.days_elapsed())
        } else if let Some(h) = self.time.history.as_ref() {
            h.seek(&self.sim, day)
        } else {
            self.sim.checkpoint()
        };
        b.adopt(sim);
        b.timeline_reset();
        b
    }
}
