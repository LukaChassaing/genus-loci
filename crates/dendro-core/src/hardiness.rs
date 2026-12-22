//! Winter cold below the species' hardiness (`Tolerances::cold_min_c`).
//!
//! Why: the big greenhouse of the free mode (and the tender plants of the
//! Larousse, p. 68-69: « Min. 10 °C », two snowflakes = down to −5 °C) only
//! makes sense if a plant left outside suffers from the cold. Until now only
//! the expanding leaves felt frost (`tolerances.frost_c`); the wood stood any
//! winter.
//!
//! Rule (a GAME RULE, no source gives such a curve; only the threshold comes
//! from the species file): on a day whose minimum falls `d` degrees below
//! `cold_min_c`, every live shoot thinner than
//! `r = DIEBACK_R0_M x exp((d - DIEBACK_START_K) x DIEBACK_GROWTH_PER_K)`
//! dies (first the youngest twigs, then thicker wood as the cold deepens),
//! nothing below `DIEBACK_START_K`. Thin shoots freeze first: that order is
//! what gardeners describe (« le gel a brûlé les jeunes pousses », tender
//! shrubs frozen to the ground that resprout from the base), the numbers are
//! ours. With `r` = 4 mm at 3 degrees below, 8 mm at 5, 16 mm at 7, 3 cm at
//! 9, 6 cm at 11, 13 cm at 13 degrees below.
//!
//! The frozen part becomes standing dead wood; the live node below releases
//! latent buds that break next spring (reiteration, as after a break). When
//! `r` exceeds the collar radius, the whole stem dies
//! ([`crate::vitality::DeathCause::Frost`]); the stump resprouts with the
//! species' probability, as for any trunk death; its sprouts freeze again
//! in the next cold winter, so a tender plant left outside behaves as a
//! shrub frozen to the ground that resprouts each spring, until its stump
//! gives up. The first winter (the seed still in the ground) is spared. A
//! winter only bites once
//! at each depth: the deepest deficit of the season is remembered (reset on
//! 1 July), so a long cold spell at the same temperature kills nothing more
//! after its first day.

use crate::fmath::DMath;
use crate::sim::Simulation;
use crate::vitality::DeathCause;

/// Degrees below `cold_min_c` before any shoot dies (game rule).
pub const DIEBACK_START_K: f32 = 3.0;
/// Radius (m) of the thinnest shoots that die at `DIEBACK_START_K`.
pub const DIEBACK_R0_M: f32 = 0.004;
/// Growth of the killing radius per degree of deficit (game rule: x2 every
/// 2 degrees).
pub const DIEBACK_GROWTH_PER_K: f32 = 0.35;
/// Day of the year (1 July) on which the season's worst deficit is forgotten.
const RESET_DOY: u32 = 181;

/// Radius (m) below which shoots die `deficit_k` degrees under the
/// species' `cold_min_c` (0 = nothing dies).
pub fn frost_kill_radius_m(deficit_k: f32) -> f32 {
    if deficit_k < DIEBACK_START_K {
        return 0.0;
    }
    DIEBACK_R0_M * ((deficit_k - DIEBACK_START_K) * DIEBACK_GROWTH_PER_K).dexp()
}

impl Simulation {
    /// The day's minimum `tmin` (degC) against the species' hardiness.
    pub(crate) fn cold_day(&mut self, tmin: f32, year: u32, doy: u32) {
        if doy == RESET_DOY {
            self.cold_worst = 0.0;
        }
        let Some(limit) = self.genome.tolerances.cold_min_c else {
            return;
        };
        // The plant starts as a seed in the ground: the winter before its
        // first summer spares it.
        if self.day < RESET_DOY as u64 {
            return;
        }
        let d = limit - tmin;
        if d <= self.cold_worst {
            return;
        }
        self.cold_worst = d;
        let r_kill = frost_kill_radius_m(d);
        // The collar node lives as long as the stem or a resprouting stump.
        if r_kill <= 0.0 || self.shoots.nodes[0].is_snag() {
            return;
        }
        if self.trunk_alive() && self.shoots.nodes[0].radius() < r_kill {
            self.trunk_dies(year, DeathCause::Frost);
            return;
        }
        // Same reserve-fed vigour as the latent buds of a dead trunk's stump.
        let boost = (self.genome.pruning.sprout_vigour * 0.5).min(3.0);
        if self.shoots.frost_dieback(r_kill, boost, year) > 0 {
            self.prune.light_dirty = true;
            self.wood_version += 1;
            self.leaf_version += 1;
            self.flower_version += 1;
        }
    }

    /// Deepest deficit (degrees below `cold_min_c`) of the current winter
    /// (0 = none, or hardiness not modelled).
    pub fn cold_deficit_k(&self) -> f32 {
        self.cold_worst
    }
}
