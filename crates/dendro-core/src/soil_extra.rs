//! Soil states of a garden bed (vegetable-garden arc, lot P2;
//! docs/potager/conception.md §3.8-§3.9): temperature per layer, a
//! stylised mineral-nitrogen pool, mulch. They exist only on a simulation
//! whose genome has a `crop` block (`Simulation::bed`); the trees never
//! carry them, so their state hashes and their soil water balance are
//! unchanged (decision of 2026-11-29: « hors hachage d'abord »).
//!
//! * **Temperature** (STICS, Beaudoin et al. 2023, §10.2, after McCann et
//!   al. 1991, cited by STICS, not read): daily amplitude damped with depth
//!   `ampl(z) = (Tmax - Tmin) exp(-z sqrt(omega / (2 diftherm)))`, omega =
//!   7.272e-5 rad/s, `diftherm` = 5.37e-3 cm2/s, z in cm; daily recurrence
//!   `tsol(z,t) = tsol(z,t-1) - ampl(z)/ampl(0) (T(t-1) - Tmin(t))
//!   + 0.1 (T(t-1) - tsol(z,t-1)) + ampl(z)/2`. STICS takes the crop
//!   temperature `T`; we take the air mean (`Weather::temp_c`).
//! * **Mineral nitrogen** (kg N/ha per layer), **stylised and declared as
//!   such** (conception §3.8: no STICS nitrogen module was read in detail):
//!   humus mineralisation at a first-order rate (estimated), Q10
//!   temperature response (estimated), reduced in dry soil; leaching with
//!   the water that drains out of each layer (the cascade of `soil.rs`);
//!   uptake by the crop from its rooted layers; crop residues returned to a
//!   fast-decaying pool (estimated rate). Every flux is counted, so the
//!   balance closes exactly (`tests/garden.rs`).
//! * **Mulch** (`GardenAction::Mulch`): reduces soil evaporation and the
//!   amplitude of the soil temperature. STICS treats mulches (§10.3, not
//!   read): both factors are **estimated**, to be sourced.

use crate::fmath::DMath;
use crate::soil::SoilColumn;

/// Angular frequency of the daily cycle (rad/s), STICS §10.2.
const OMEGA: f32 = 7.272e-5;
/// Soil thermal diffusivity (cm2/s), STICS §10.2 (constant `diftherm`).
const DIFTHERM: f32 = 5.37e-3;
/// Relaxation of the soil temperature towards the air (1/day), STICS Eq. (the
/// 0.1 of the recurrence).
const RELAX: f32 = 0.1;

/// Humus mineralisation rate at 15 degC in moist soil (1/year of the organic
/// N stock of the topsoil). **Estimated** (order of magnitude of annual
/// mineralisation of cultivated soils, about 1 % of organic N; no source
/// read): to be sourced.
const K_HUMUS_PER_YEAR: f32 = 0.01;
/// Q10 of mineralisation (**estimated**, the usual value 2; not read).
const Q10: f32 = 2.0;
/// Mass ratio C / organic matter (0.58, the "van Bemmelen" factor, general
/// soil-science knowledge, not read) and N / C of humus (0.1, **estimated**).
const C_PER_OM: f32 = 0.58;
const N_PER_C: f32 = 0.1;
/// Decay rate of fresh crop residues (1/day at 15 degC; **estimated**: most
/// of a legume's residue N mineralised within a few months).
const K_RESIDUE_PER_DAY: f32 = 0.01;
/// Share of the mineral N of a layer the crop can take up in a day when its
/// roots fill the layer (**estimated**, stylised uptake capacity).
const UPTAKE_SHARE_PER_DAY: f32 = 0.05;
/// Mulch: soil evaporation and soil temperature amplitude multiplied by
/// `1 - MULCH_EVAP * cover` and `1 - MULCH_AMPL * cover` (**estimated**).
pub const MULCH_EVAP: f32 = 0.5;
pub const MULCH_AMPL: f32 = 0.5;

/// Nitrogen fluxes since the bed was created (kg N/ha), for the balance.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct NitrogenTotals {
    pub mineralised: f32,
    pub residue_mineralised: f32,
    pub leached: f32,
    pub uptake: f32,
    pub residue_added: f32,
}

/// Temperature, nitrogen and mulch of a garden bed.
#[derive(Clone, Debug, Default, PartialEq)]
pub struct SoilExtra {
    /// Mean daily temperature per soil layer (degC), at mid-layer.
    pub tsol: Vec<f32>,
    /// Mineral nitrogen per layer (kg N/ha).
    pub n_min: Vec<f32>,
    /// Organic (humus) nitrogen per layer (kg N/ha).
    pub n_org: Vec<f32>,
    /// Fresh crop residue N not yet mineralised (kg N/ha, top layer).
    pub n_residue: f32,
    /// Mulch cover 0..1.
    pub mulch: f32,
    pub totals: NitrogenTotals,
    /// Yesterday's mean air temperature (the recurrence reads T(t-1)).
    t_prev: Option<f32>,
}

impl SoilExtra {
    /// States for a soil column: temperature unset until the first day,
    /// organic N from the organic matter of the horizons, no mineral N.
    pub(crate) fn new(soil: &SoilColumn) -> Self {
        let n = soil.layers.len();
        let mut n_org = Vec::with_capacity(n);
        for l in &soil.layers {
            let h = soil.profile.horizon_at(0.5 * (l.top + l.bottom));
            // Only the worked topsoil mineralises (stylised: the organic
            // matter of the subsoil is old and stable).
            if !matches!(h.kind, crate::soil::HorizonKind::Organic | crate::soil::HorizonKind::Topsoil) {
                n_org.push(0.0);
                continue;
            }
            // kg OM / ha = OM fraction x bulk density (kg/m3) x thickness (m) x 1e4 m2.
            let om_kg_ha = 0.01 * h.organic_matter_pct * h.bulk_density_g_cm3 * 1000.0 * (l.bottom - l.top) * (1.0 - h.stones) * 1.0e4;
            n_org.push(om_kg_ha * C_PER_OM * N_PER_C);
        }
        SoilExtra { tsol: Vec::new(), n_min: vec![0.0; n], n_org, ..Default::default() }
    }

    /// Damping of the daily amplitude at depth `z_m` (STICS §10.2).
    pub fn damping(z_m: f32) -> f32 {
        let z_cm = 100.0 * z_m;
        (-z_cm * (OMEGA / (2.0 * DIFTHERM)).sqrt()).dexp()
    }

    /// One day of soil temperature (STICS §10.2 recurrence) for the layers
    /// of `soil`.
    pub(crate) fn step_temperature(&mut self, soil: &SoilColumn, t_mean: f32, t_min: f32, t_max: f32) {
        if self.tsol.len() != soil.layers.len() {
            self.tsol = vec![t_mean; soil.layers.len()];
        }
        let t_prev = self.t_prev.unwrap_or(t_mean);
        // Mulch damps the daily swing of the soil, both ways: the same factor
        // on the cooling term and on the warming half-amplitude, so the mean
        // soil temperature still relaxes to the air. (Damping only the warming
        // term made a mulched bed drift ~15 degC below the air, frozen in
        // summer: fixed 2026-12-09.) No mulch: factor 1, unchanged.
        let f = 1.0 - MULCH_AMPL * self.mulch.clamp(0.0, 1.0);
        let amp0 = (t_max - t_min).max(0.0) * f;
        for (i, l) in soil.layers.iter().enumerate() {
            let k = Self::damping(0.5 * (l.top + l.bottom));
            let amp = amp0 * k;
            let ts = self.tsol[i];
            // ampl(z)/ampl(0) = k.
            self.tsol[i] = ts - f * k * (t_prev - t_min) + RELAX * (t_prev - ts) + 0.5 * amp;
        }
        self.t_prev = Some(t_mean);
    }

    /// Soil temperature at depth `z_m` (layer containing it).
    pub(crate) fn temp_at(&self, soil: &SoilColumn, z_m: f32) -> f32 {
        match soil.layer_at(z_m.max(0.0)) {
            Some(i) if i < self.tsol.len() => self.tsol[i],
            _ => self.tsol.last().copied().unwrap_or(10.0),
        }
    }

    /// Mean soil temperature over 0..`depth_m`.
    pub(crate) fn temp_mean(&self, soil: &SoilColumn, depth_m: f32) -> f32 {
        let (mut s, mut w) = (0.0, 0.0);
        for (i, l) in soil.layers.iter().enumerate() {
            if l.top >= depth_m.max(0.1) || i >= self.tsol.len() {
                break;
            }
            let t = (l.bottom.min(depth_m.max(0.1)) - l.top).max(0.0);
            s += self.tsol[i] * t;
            w += t;
        }
        if w > 0.0 {
            s / w
        } else {
            self.tsol.first().copied().unwrap_or(10.0)
        }
    }

    /// Mineralisation, residue decay and leaching of one day.
    pub(crate) fn step_nitrogen(&mut self, soil: &SoilColumn) {
        let n = soil.layers.len().min(self.n_min.len());
        for i in 0..n {
            let l = &soil.layers[i];
            let t = self.tsol.get(i).copied().unwrap_or(10.0);
            let f_t = if t <= 0.0 { 0.0 } else { Q10.dpowf((t - 15.0) / 10.0) };
            // Dry soil mineralises less: proportional to the extractable
            // water (stylised).
            let f_w = 0.2 + 0.8 * l.rew();
            let m = self.n_org[i] * K_HUMUS_PER_YEAR / 365.0 * f_t * f_w;
            self.n_org[i] -= m;
            self.n_min[i] += m;
            self.totals.mineralised += m;
        }
        if self.n_residue > 0.0 && n > 0 {
            let t = self.tsol.first().copied().unwrap_or(10.0);
            let f_t = if t <= 0.0 { 0.0 } else { Q10.dpowf((t - 15.0) / 10.0) };
            let m = (self.n_residue * K_RESIDUE_PER_DAY * f_t).min(self.n_residue);
            self.n_residue -= m;
            self.n_min[0] += m;
            self.totals.residue_mineralised += m;
        }
        // Leaching: the share of a layer's water that drained out carries
        // the same share of its mineral N to the layer below (the last layer
        // loses it to the groundwater).
        for i in 0..n {
            let l = &soil.layers[i];
            let held = l.water_mm() + l.drained;
            if l.drained <= 0.0 || held <= 0.0 {
                continue;
            }
            let moved = self.n_min[i] * (l.drained / held).clamp(0.0, 1.0);
            self.n_min[i] -= moved;
            if i + 1 < n {
                self.n_min[i + 1] += moved;
            } else {
                self.totals.leached += moved;
            }
        }
    }

    /// Mineral N of the layers above `depth_m` (kg N/ha).
    pub(crate) fn n_rooted(&self, soil: &SoilColumn, depth_m: f32) -> f32 {
        soil.layers.iter().zip(&self.n_min).filter(|(l, _)| l.top < depth_m).map(|(_, n)| *n).sum()
    }

    /// Total mineral N of the profile (kg N/ha).
    pub fn n_total(&self) -> f32 {
        self.n_min.iter().sum()
    }

    /// Take up to `want` kg N/ha from the layers above `depth_m`; returns
    /// what was taken.
    pub(crate) fn uptake(&mut self, soil: &SoilColumn, depth_m: f32, want: f32) -> f32 {
        if want <= 0.0 {
            return 0.0;
        }
        let mut avail = 0.0;
        for (l, n) in soil.layers.iter().zip(&self.n_min) {
            if l.top < depth_m {
                let frac = ((depth_m - l.top) / l.thick().max(1e-3)).clamp(0.0, 1.0);
                avail += n * frac * UPTAKE_SHARE_PER_DAY;
            }
        }
        let take = want.min(avail);
        if take <= 0.0 {
            return 0.0;
        }
        let k = take / avail;
        for (l, n) in soil.layers.iter().zip(self.n_min.iter_mut()) {
            if l.top < depth_m {
                let frac = ((depth_m - l.top) / l.thick().max(1e-3)).clamp(0.0, 1.0);
                *n -= *n * frac * UPTAKE_SHARE_PER_DAY * k;
            }
        }
        self.totals.uptake += take;
        take
    }

    /// Crop residues incorporated into the bed (kg N/ha).
    pub(crate) fn add_residue(&mut self, n_kg_ha: f32) {
        if n_kg_ha > 0.0 {
            self.n_residue += n_kg_ha;
            self.totals.residue_added += n_kg_ha;
        }
    }
}
