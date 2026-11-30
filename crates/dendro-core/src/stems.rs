//! Genet with several stems (lot F5, docs/fleurs/conception.md §2.3 A, E).
//!
//! Active only when `habit.stems_active()` (several stems, suckers,
//! layering, stems that are not self-supporting); the state
//! ([`StoolState`]) is `None` for every tree and hashed only when present.
//!
//! * **Several stems on one collar**: the shoots of the collar node are
//!   stems (order-0 axes, `growth.rs::spawn`) competing for light in the
//!   same voxel grid on one root system; the collar feeds them from the
//!   stock's reserves like a cut host its sprouts (`basal_shoot_vigour`).
//! * **Basitonic renewal** (Barthélémy & Caraglio 2007, Ann Bot 99:375-407,
//!   read in part): each spring, every free stem place (`max_stems` minus the
//!   living stems) gets a collar bud with probability `basal_shoot_rate`,
//!   doubled when the stems' foliage is shaded below `basal_renewal_light`.
//! * **Death of a stem**, not of the genet: past half of
//!   `perennation.stem_lifespan_years` the yearly probability rises to 0.6 at
//!   1.5 times it; a stem whose foliage stays below half of
//!   `basal_renewal_light` dies with probability 0.3 a year; hapaxanthic stems
//!   die after fruiting (`stems_die_after_fruiting`). The stem stands as dead
//!   wood and breaks off (the dead-wood rule of the trees).
//! * **Suckers** (`sucker_rate`, `sucker_distance_m`): an underground stolon
//!   from the collar to the sucker, whose bud sends up a new stem.
//! * **Layering** (`layering`, lot F7): a stem lying on the ground more than
//!   0.5 m from the collar roots and sends up a new stem the next spring.
//!   No root system is added at the rooting point (simplification).
//!
//! Streams: `S_STEMS`, `S_SUCKER`, `S_LAYER` (drawn only for these genomes).
//! Calibration: the hazard shapes and the stolon depth are estimated; no
//! source gives the lifespan of a rose stem (docs/fleurs/especes.md).

use crate::fmath::DMath;
use crate::growth::NONE;
use crate::math::Vec3;
use crate::rng::{self, S_LAYER, S_STEMS, S_SUCKER};
use crate::sim::Simulation;

/// Height (m) at which the basal diameter of a stem is read
/// (`stem_basal_diameter_mm`, conception §2.2: 10 cm above the ground).
pub const BASAL_DIAMETER_HEIGHT_M: f32 = 0.10;

/// The stems of the genet today.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct StemReport {
    /// Living stems (order-0 axes on the collar or on a sucker / layer).
    pub living: u32,
    /// Stems that died since germination.
    pub dead_total: u32,
    /// Largest diameter (mm) of a living stem at 10 cm.
    pub max_basal_diameter_mm: f32,
    /// Mean age (years) of the living stems.
    pub mean_age_years: f32,
    /// Ages (years) at death of the stems that died.
    pub death_ages: Vec<u32>,
    /// Horizontal spread (m) of the genet: farthest stem base from the collar.
    pub spread_m: f32,
    /// Length (m, along its axis) of the longest stem that grew this year
    /// (a basal shoot of the year, `shoot_length_cm`).
    pub longest_new_stem_m: f32,
    /// Farthest living shoot tip from the collar, horizontally (m): the
    /// extent of a plant whose stems run along the ground.
    pub reach_m: f32,
}

impl Simulation {
    /// Indices of the stem bases: the axis on the collar, and every other
    /// order-0 axis that does not continue its parent (a basal shoot, a
    /// sucker, a layer: only multi-stemmed genets have them).
    pub(crate) fn stem_bases(&self) -> Vec<usize> {
        let nodes = &self.shoots.nodes;
        nodes
            .iter()
            .enumerate()
            .skip(1)
            .filter(|(_, n)| {
                n.order == 0
                    && n.parent != NONE
                    && !self.shoots.ground_ids.contains(&n.id)
                    && (n.parent == 0 || !n.terminal || self.shoots.ground_ids.contains(&nodes[n.parent as usize].id))
            })
            .map(|(i, _)| i)
            .collect()
    }

    /// Stems of the genet: count, basal diameter, ages, deaths.
    pub fn stem_report(&self) -> StemReport {
        let nodes = &self.shoots.nodes;
        let year = self.year();
        let mut rep = StemReport::default();
        let mut age_sum = 0.0;
        for b in self.stem_bases() {
            let n = &nodes[b];
            if n.is_snag() {
                continue;
            }
            rep.living += 1;
            age_sum += year.saturating_sub(n.birth_year) as f32;
            rep.spread_m = rep.spread_m.max(n.start.horizontal_len());
            // Walk the stem up to 10 cm above its base.
            let y0 = n.start.y;
            let mut j = b;
            let mut d;
            loop {
                let m = &nodes[j];
                d = 2000.0 * m.radius();
                if m.end(1.0).y >= y0 + BASAL_DIAMETER_HEIGHT_M {
                    break;
                }
                match nodes.iter().position(|c| c.parent == j as u32 && c.terminal) {
                    Some(c) => j = c,
                    None => break,
                }
            }
            rep.max_basal_diameter_mm = rep.max_basal_diameter_mm.max(d);
            // A stem of this year: every node of its axis born this year.
            if n.birth_year == year {
                let mut len = 0.0;
                let mut j = b;
                loop {
                    let m = &nodes[j];
                    if m.birth_year != year {
                        len = 0.0;
                        break;
                    }
                    len += m.length;
                    match nodes.iter().position(|c| c.parent == j as u32 && c.terminal) {
                        Some(c) => j = c,
                        None => break,
                    }
                }
                rep.longest_new_stem_m = rep.longest_new_stem_m.max(len);
            }
        }
        if rep.living > 0 {
            rep.mean_age_years = age_sum / rep.living as f32;
        }
        rep.reach_m = nodes.iter().filter(|n| !n.is_snag() && n.start.y > -0.01).map(|n| n.end(1.0).horizontal_len()).fold(0.0, f32::max);
        if let Some(s) = &self.stool {
            rep.dead_total = s.death_ages.len() as u32;
            rep.death_ages = s.death_ages.clone();
        }
        rep
    }
}

/// State of a multi-stemmed genet (hashed only when present).
#[derive(Clone, Debug, Default, PartialEq)]
pub(crate) struct StoolState {
    /// Living stems: (base node id, year first seen).
    pub stems: Vec<(u32, u32)>,
    /// Ages (years) at death of the stems that died.
    pub death_ages: Vec<u32>,
    /// Suckers and layers that rooted.
    pub suckers: u32,
    pub layers: u32,
}

/// Depth (m) of the stolon of a sucker under the ground.
const STOLON_DEPTH_M: f32 = 0.05;

impl Simulation {
    /// Living stems: (base index, mean light of their foliage).
    fn living_stems(&self) -> Vec<(usize, f32)> {
        let nodes = &self.shoots.nodes;
        self.stem_bases()
            .into_iter()
            .filter(|&b| !nodes[b].is_snag())
            .map(|b| {
                let n = &nodes[b];
                (b, if n.leaf_n > 0.0 { n.leaf_q / n.leaf_n } else { n.light })
            })
            .collect()
    }

    /// Before the flush: basal renewal (collar buds that break without any
    /// cut) and suckers placed away from the collar.
    pub(crate) fn stems_before_flush(&mut self, year: u32) {
        let h = self.genome.habit.clone();
        let stems = self.living_stems();
        // Basal renewal starts once the young plant is established (past the
        // juvenile phase of its architecture): a seedling has one stem.
        let established = year as f32 >= self.genome.architecture.juvenile_phase_years;
        if h.multi_stem() && established {
            let free = (h.max_stems as usize).saturating_sub(stems.len());
            let mean_light = if stems.is_empty() { 1.0 } else { stems.iter().map(|s| s.1).sum::<f32>() / stems.len() as f32 };
            // Shaded or aged stems favour renewal (the rate doubles).
            let rate = if mean_light < h.basal_renewal_light { 2.0 * h.basal_shoot_rate } else { h.basal_shoot_rate };
            let mut want = 0u8;
            for j in 0..free {
                if rng::unit(rng::hash(self.seed, S_STEMS, year as u64, j as u64)) < rate.min(1.0) {
                    want += 1;
                }
            }
            // A seedling always has its first stem; renewal buds of a
            // perennating stock are already there.
            let st = &mut self.shoots.nodes[0];
            if want > st.lat_buds {
                st.lat_buds = want;
                st.bud_year = year;
                st.sprout = st.sprout.max(h.basal_shoot_vigour.max(0.0));
            }
        }
        if h.sucker_rate > 0.0 && h.sucker_distance_m > 0.0 && stems.len() < 2 * h.max_stems.max(1) as usize && year > 0 {
            // A rate above 1 gives several suckers (or runners) a year: the
            // whole part, plus one with the probability of the fraction. For
            // a rate below 1 this is the single draw `u(0) < rate` (the roses).
            let whole = h.sucker_rate.floor() as u64;
            let n = whole + (rng::unit(rng::hash(self.seed, S_SUCKER, year as u64, 0)) < h.sucker_rate.fract()) as u64;
            for j in 0..n {
                let u = |k: u64| rng::unit(rng::hash(self.seed, S_SUCKER, year as u64, k + 3 * j));
                let az = std::f32::consts::TAU * u(1);
                let dist = h.sucker_distance_m * (0.6 + 0.8 * u(2));
                let (s, c) = az.dsin_cos();
                let dir = Vec3::new(c, 0.0, s);
                let mut n = self.shoots.nodes[0].clone();
                let r = self.genome.wood.twig_radius_mm * 0.001;
                n.parent = 0;
                // A runner (strawberry, form F) lies on the ground; a sucker's
                // stolon runs under it.
                n.start = Vec3::new(0.0, if h.runners { 0.004 } else { -STOLON_DEPTH_M }, 0.0);
                n.dir = dir;
                n.length = dist;
                n.grow_from = dist;
                n.area = std::f32::consts::PI * r * r;
                n.path_end = dist;
                n.order = 0;
                n.limb_base_y = 0.0;
                n.sag = 0.0;
                n.unit_years = 1;
                n.terminal = false;
                n.leafy = false;
                n.term_bud = false;
                n.lat_buds = 1;
                n.birth_year = year;
                n.starve = 0;
                n.snag_since = crate::growth::NONE;
                n.bud_year = year;
                n.light = 1.0;
                n.sprout = h.basal_shoot_vigour.max(0.5);
                n.wounded = false;
                n.cut_end = false;
                n.old_leaf = 0.0;
                let i = self.shoots.push_node(n);
                let id = self.shoots.nodes[i].id;
                self.shoots.ground_ids.push(id);
                if let Some(s) = &mut self.stool {
                    s.suckers += 1;
                }
            }
        }
    }

    /// End of the season: deaths of stems (age, shade, after fruiting) and
    /// layering of the stems lying on the ground.
    pub(crate) fn stems_season_end(&mut self, year: u32) {
        let Some(mut st) = self.stool.take() else { return };
        let (h, p) = (self.genome.habit.clone(), self.genome.perennation.clone());
        let stems = self.living_stems();
        // Ages: stem ids seen for the first time are born this year.
        let ids: Vec<u32> = stems.iter().map(|&(b, _)| self.shoots.nodes[b].id).collect();
        st.stems.retain(|(id, _)| ids.contains(id));
        for &id in &ids {
            if !st.stems.iter().any(|(i, _)| *i == id) {
                st.stems.push((id, year));
            }
        }
        let flowered = self.repro.flush > 0;
        let shade = h.basal_renewal_light * 0.5;
        for &(b, light) in &stems {
            let id = self.shoots.nodes[b].id;
            let born = st.stems.iter().find(|(i, _)| *i == id).map_or(year, |s| s.1);
            let age = year.saturating_sub(born) as f32;
            let mut hz = 0.0f32;
            let life = p.stem_lifespan_years;
            if life > 0.0 && age > 0.5 * life {
                // Ageing stems: the yearly death probability rises from 0 at
                // half the mean lifespan to 0.6 at 1.5 x (estimated shape).
                hz += 0.6 * ((age - 0.5 * life) / life).min(1.0);
            }
            if h.multi_stem() && age >= 2.0 && light < shade {
                hz += 0.3;
            }
            if p.stems_die_after_fruiting && flowered && age >= 1.0 {
                hz = 1.0;
            }
            if hz > 0.0 && rng::unit(rng::hash(self.seed, S_STEMS, id as u64, (year as u64) << 8 | 0x5A)) < hz.min(1.0) {
                self.shoots.kill_subtree(b, year);
                st.death_ages.push(age as u32);
                st.stems.retain(|(i, _)| *i != id);
            }
        }
        // Layering: a stem lying on the ground roots and sends up a new stem
        // (the next spring, from a released bud at the rooting point).
        if h.layering > 0.0 {
            let n_living = self.living_stems().len();
            let cap = 3 * h.max_stems.max(1) as usize;
            let cand: Vec<usize> = (1..self.shoots.nodes.len())
                .filter(|&i| {
                    let n = &self.shoots.nodes[i];
                    !n.is_snag() && n.order == 0 && n.lat_buds == 0 && n.end(1.0).y < 0.03 && n.start.y < 0.08 && n.start.y > -0.01 && n.end(1.0).horizontal_len() > 0.5
                })
                .collect();
            let mut made = 0;
            for i in cand {
                if n_living + made >= cap {
                    break;
                }
                let n = &self.shoots.nodes[i];
                if rng::unit(rng::hash(self.seed, S_LAYER, n.id as u64, year as u64)) < (h.layering * n.length).min(0.9) {
                    // The rooting point: a short node going into the ground,
                    // whose released bud sends up the new stem next spring.
                    let at = n.end(1.0);
                    let mut r = n.clone();
                    let tw = self.genome.wood.twig_radius_mm * 0.001;
                    r.parent = i as u32;
                    r.start = Vec3::new(at.x, -0.015, at.z);
                    r.dir = Vec3::new(0.0, -1.0, 0.0);
                    r.length = 0.02;
                    r.grow_from = 0.02;
                    r.area = std::f32::consts::PI * tw * tw;
                    r.path_end = n.path_end + 0.02;
                    r.order = 0;
                    r.terminal = false;
                    r.leafy = false;
                    r.term_bud = false;
                    r.lat_buds = 1;
                    r.unit_years = 1;
                    r.birth_year = year;
                    r.bud_year = year + 1;
                    r.snag_since = NONE;
                    r.sprout = h.basal_shoot_vigour.max(0.5);
                    r.wounded = false;
                    r.cut_end = false;
                    r.old_leaf = 0.0;
                    r.light = 1.0;
                    let k = self.shoots.push_node(r);
                    let id = self.shoots.nodes[k].id;
                    self.shoots.ground_ids.push(id);
                    st.layers += 1;
                    made += 1;
                }
            }
        }
        self.stool = Some(st);
        self.wood_version += 1;
        self.leaf_version += 1;
    }
}

impl Simulation {
    /// Stems layered (rooted where they lay on the ground) since germination.
    pub fn layers(&self) -> u32 {
        self.stool.as_ref().map_or(0, |s| s.layers)
    }

    /// Suckers sent up since germination.
    pub fn suckers(&self) -> u32 {
        self.stool.as_ref().map_or(0, |s| s.suckers)
    }
}

