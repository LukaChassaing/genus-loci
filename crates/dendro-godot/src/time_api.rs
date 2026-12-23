//! Time API of `TreeSim` (free mode): the yearly copies that let the player move back through the tree's
//! past (`backend/time.rs`, `dendro_core::history`), the abandoned branch and the copies shown side by side.
//! Days are days since germination.

use crate::TreeSim;
use godot::prelude::*;
use std::path::Path;

#[godot_api(secondary)]
impl TreeSim {
    /// Keep the yearly copies of this tree (free mode), from its current state on. Off by default.
    #[func]
    fn time_enable(&mut self, on: bool) {
        self.backend.time_enable(on);
    }

    /// `{on, start_day, horizon, day, copies, stride, mb, seek_ms, abandoned, branch_day, abandoned_horizon}`:
    /// `horizon` is the furthest day reached on the current branch; `abandoned` is true while a branch left by
    /// a new action in the past waits to be kept (`time_save_abandoned`).
    #[func]
    fn time_get_info(&mut self) -> VarDictionary {
        let mut d = VarDictionary::new();
        let day = self.backend.live().days_elapsed() as i64;
        d.set("day", day);
        match self.backend.time_summary() {
            Some((start, horizon, copies, stride, mb, ms)) => {
                d.set("on", true);
                d.set("start_day", start as i64);
                d.set("horizon", horizon as i64);
                d.set("copies", copies as i64);
                d.set("stride", stride as i64);
                d.set("mb", mb);
                d.set("seek_ms", ms);
            }
            None => {
                d.set("on", false);
                d.set("start_day", 0i64);
                d.set("horizon", day);
            }
        }
        let ab = self.backend.time_abandoned();
        d.set("abandoned", ab.is_some());
        d.set("branch_day", ab.map_or(-1, |a| a.0 as i64));
        d.set("abandoned_horizon", ab.map_or(-1, |a| a.1 as i64));
        d
    }

    /// Put the tree on `day` of its current branch (back or forward; later logged events stay and come
    /// back on their day). Same as `prune_seek_day`.
    #[func]
    fn time_seek(&mut self, day: i64) {
        self.meshes.invalidate();
        self.backend.prune_seek_day(day.max(0) as u64);
    }

    /// Write the abandoned branch to `path` as a save named `name` and forget it. "" or an error message.
    #[func]
    fn time_save_abandoned(&mut self, path: GString, name: GString, written_unix: i64) -> GString {
        match self.backend.time_save_abandoned(Path::new(&path.to_string()), &name.to_string(), written_unix) {
            Ok(()) => GString::new(),
            Err(e) => GString::from(e.to_string().as_str()),
        }
    }

    /// Forget the abandoned branch without keeping it.
    #[func]
    fn time_drop_abandoned(&mut self) {
        self.backend.time.abandoned = None;
    }

    /// Make `other` a copy of this tree for a side-by-side view: this tree on `day`, or (`unpruned`) the
    /// same tree with every cut left out, as it was before its first cut (grow it with `advance_days`).
    #[func]
    fn time_copy_into(&mut self, mut other: Gd<TreeSim>, day: i64, unpruned: bool) {
        let b = self.backend.time_copy(day.max(0) as u64, unpruned);
        let mut o = other.bind_mut();
        o.meshes.invalidate();
        o.backend = b;
    }
}
