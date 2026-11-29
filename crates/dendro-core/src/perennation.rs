//! Perennation: how a plant spends the bad season and renews itself (lot F6,
//! docs/fleurs/conception.md §2.3 B, C, D).
//!
//! Active only for a genome whose `perennation` block is not neutral, or that
//! needs vernalisation, or whose stems have no secondary growth; the state
//! ([`PerennationState`]) is `None` for every tree and is hashed only when
//! present.
//!
//! * **Hemicryptophyte** (`perennating_bud_height_m: Some(0)`): at the end
//!   of the season the whole aerial part dies; the stock (the collar node and
//!   its reserves) keeps `habit.max_stems` renewal buds, which break in
//!   spring with the vigour `habit.basal_shoot_vigour` (reserves of the
//!   stock, same mechanism as a released latent bud). Raunkiær 1934 via Info
//!   Flora and Pladias (definitions, `salvia_officinalis:itwiki_life_form`).
//! * **Chamaephyte** (`Some(h > 0)`): the current year's flowering shoots
//!   above `h` die back after flowering (the herbaceous parts dry every year,
//!   the woody base remains).
//! * **Rosette and bolting** (`rosette_internode_factor < 1`): the shoots of
//!   the collar are rosette leaves (short, spread flat) in a year without
//!   flowering; in a flowering year every other collar shoot bolts into a
//!   flowering stem.
//! * **Vernalisation** (`Genome::vernalisation`, STICS Eq. 3.4): the plant
//!   flowers only once the sum of vernalising days reaches `jvc_days`; the
//!   sum is reset after each flowering of a polycarpic plant.
//! * **Life cycle**: a monocarpic plant dies after its first fruiting (the
//!   season after it flowered ends); an annual dies at the end of its first
//!   season. That death is the death of the genet (`DeathCause::Monocarpic`),
//!   without resprouting.
//!
//! Calibration: the rule « every other collar shoot bolts » and the
//! rosette geometry (75° from the vertical) are stylised; no source gives
//! them.

use crate::form::LifeCycle;
use crate::growth::NONE;
use crate::sim::Simulation;
use crate::vitality::DeathCause;

/// Bud height (m) at or below which a plant is a hemicryptophyte (the whole
/// aerial part dies).
const HEMICRYPTOPHYTE_MAX_H: f32 = 0.005;

/// State of perennation (hashed only when present).
#[derive(Clone, Debug, Default, PartialEq)]
pub(crate) struct PerennationState {
    /// Vernalising days summed since germination (or the last flowering).
    pub vern_sum: f32,
    /// The plant flowered this year (a flush started).
    pub flowered: bool,
    /// Aerial parts renewed (hemicryptophyte) or flowering shoots cut back
    /// (chamaephyte), since germination.
    pub renewals: u32,
    /// Flowering shoots cut back by the winter (chamaephyte), since germination.
    pub cut_back: u32,
}

impl Simulation {
    /// The genome asks for perennation code (`Simulation::peren` is `Some`).
    pub(crate) fn perennation_wanted(g: &crate::Genome) -> bool {
        g.perennation.active() || g.vernalisation.is_some() || !g.habit.secondary_growth
    }

    /// The plant still needs vernalisation before it can flower.
    pub(crate) fn vernalisation_pending(&self) -> bool {
        match (&self.genome.vernalisation, &self.peren) {
            (Some(v), Some(p)) => v.progress(p.vern_sum) < 1.0,
            _ => false,
        }
    }

    /// Daily step (after the reproduction step of the day).
    pub(crate) fn perennation_daily(&mut self, temp_c: f32) {
        let Some(mut p) = self.peren.take() else { return };
        if let Some(v) = &self.genome.vernalisation {
            if v.progress(p.vern_sum) < 1.0 {
                p.vern_sum += v.day_value(temp_c);
            }
        }
        if self.repro.flush > 0 && !p.flowered {
            p.flowered = true;
            // A polycarpic plant needs a new winter before it flowers again.
            if self.genome.perennation.life_cycle == LifeCycle::Polycarpic {
                p.vern_sum = 0.0;
            }
        }
        self.peren = Some(p);
        self.repro.hold = self.vernalisation_pending();
    }

    /// Collar shoots of this year's flush are rosette leaves (1), or every
    /// other one bolts (2); 0 = no rosette. Read by `growth.rs` at the flush.
    pub(crate) fn rosette_mode(&self, year: u32) -> u8 {
        let pt = &self.genome.perennation;
        if !pt.rosette() {
            return 0;
        }
        // Flowers this year: past the juvenile phase and vernalised.
        let age = year as f32;
        let flowers = age + 0.5 >= self.repro.first_age() && !self.vernalisation_pending();
        if flowers {
            2
        } else {
            1
        }
    }

    /// End of the season (leaf fall complete): death of a monocarpic plant
    /// after fruiting, of an annual; winter dieback of the shoots.
    pub(crate) fn perennation_season_end(&mut self, year: u32) {
        let Some(mut p) = self.peren.take() else { return };
        let pt = self.genome.perennation.clone();
        let dies = match pt.life_cycle {
            LifeCycle::Polycarpic => false,
            LifeCycle::Monocarpic { .. } => p.flowered,
            LifeCycle::Annual => true,
        };
        if dies && self.trunk_alive() {
            p.flowered = false;
            self.peren = Some(p);
            self.genet_dies(year, DeathCause::Monocarpic);
            return;
        }
        if let Some(h) = pt.perennating_bud_height_m {
            if h <= HEMICRYPTOPHYTE_MAX_H {
                self.renew_aerial_part(year);
            } else {
                p.cut_back += self.cut_back_flowering_shoots(h, year);
            }
            p.renewals += 1;
        }
        p.flowered = false;
        self.peren = Some(p);
    }

    /// Hemicryptophyte: the aerial part dies down to the stock, which keeps
    /// its renewal buds.
    fn renew_aerial_part(&mut self, year: u32) {
        loop {
            let nodes = &self.shoots.nodes;
            let Some(i) = (1..nodes.len()).find(|&i| nodes[i].parent == 0 && nodes[i].start.y >= -0.01) else { break };
            self.shoots.remove_subtree(i, false);
        }
        let habit = &self.genome.habit;
        let rosette = self.genome.perennation.rosette();
        // Renewal buds: one per stem place, twice as many for a rosette
        // plant (rosette leaves and flowering stems).
        let n = (habit.max_stems.max(1) as u32 * if rosette { 2 } else { 1 }).min(24) as u8;
        let st = &mut self.shoots.nodes[0];
        st.leafy = false;
        st.old_leaf = 0.0;
        st.term_bud = false;
        st.lat_buds = n;
        st.bud_year = year + 1;
        st.sprout = habit.basal_shoot_vigour.max(0.0);
        self.wood_version += 1;
        self.leaf_version += 1;
        self.flower_version += 1;
    }

    /// Chamaephyte: the flowering part of the shoots that flowered this year
    /// dies back (the last `inflorescence_length_cm` of the shoot), never
    /// below `h`; the rest of the shoot lignifies and keeps its buds.
    fn cut_back_flowering_shoots(&mut self, h: f32, year: u32) -> u32 {
        let ids = self.flowering_shoot_ids();
        let renewal = self.genome.habit.leaves_per_node.max(1);
        let infl = (self.genome.floral.inflorescence_length_cm * 0.01).max(0.02);
        let mut removed = false;
        let mut cut = 0;
        for id in ids {
            let Some(i) = self.shoots.index_of(id) else { continue };
            let n = &self.shoots.nodes[i];
            if i == 0 || n.parent == NONE || n.end(1.0).y <= h {
                continue;
            }
            let floor = if n.dir.y > 0.1 { ((h - n.start.y) / n.dir.y).max(0.0) } else { 0.0 };
            let keep = (n.length - infl).max(floor);
            if keep <= 0.01 {
                self.shoots.remove_subtree(i, false);
            } else if keep < n.length {
                let nd = &mut self.shoots.nodes[i];
                nd.path_end -= nd.length - keep;
                nd.length = keep;
                nd.grow_from = nd.grow_from.min(keep);
                nd.term_bud = false;
                // Renewal buds of the woody part below the dead flowering part.
                nd.lat_buds = nd.lat_buds.max(renewal);
                nd.bud_year = year;
            }
            removed = true;
            cut += 1;
        }
        if removed {
            self.wood_version += 1;
            self.leaf_version += 1;
            self.flower_version += 1;
        }
        cut
    }

    /// Flowering shoots cut back by the winter since germination (chamaephyte).
    pub fn cut_back_shoots(&self) -> u32 {
        self.peren.as_ref().map_or(0, |p| p.cut_back)
    }

    /// Death of the genet (monocarpic plant after fruiting, annual): every
    /// node becomes dead wood, no resprouting.
    pub(crate) fn genet_dies(&mut self, year: u32, cause: DeathCause) {
        let r = self.shoots.nodes[0].radius();
        self.shoots.kill_all(year, false);
        let v = &mut self.vit;
        if v.death_year == NONE {
            v.death_year = year;
            v.cause = cause;
        }
        v.collapse_year = year + crate::vitality::collapse_years(r, self.genome.wood.snag_years_per_m).max(1);
        v.collapsed = false;
        v.resprouted = false;
        v.reserve = 0.0;
        v.vigour = 0.0;
        self.prune.light_dirty = true;
        self.wood_version += 1;
        self.leaf_version += 1;
        self.flower_version += 1;
        self.root_version += 1;
    }
}
