//! Canopy model of the vegetable-garden arc (« potager »; lots P1, P3, P4,
//! P6 of docs/potager/conception.md §8).
//!
//! An annual or biennial vegetable is not grown bud by bud: one **bed**
//! (`BedState`, carried by `Simulation::bed`) holds one crop at a time, as a
//! single canopy state at a daily step (conception §3.11: a bed of 30
//! lettuces costs one state; each plant is *drawn* from it). The perennial
//! small fruits (grapevine, currants, cane fruits, blueberries, strawberry)
//! stay on the bud model and the multi-stemmed genet of the arc « fleurs ».
//!
//! Every equation is the published form of a model that was read, or is
//! declared stylised; every species number is in `data/species/<id>.ron`
//! next to the id of the reference entry it comes from:
//!
//! * development (STICS, Beaudoin et al. 2023, *STICS soil-crop model*,
//!   Quae, open access, Eq. 3.2): `udev(T)` in degree-days between `tdmin`,
//!   `tdmax` and `tcxstop`, counted from the **emergence** of a sown crop
//!   (or the planting of a transplant), never from a fixed date; stages
//!   `lax` (maximal leaf area), `flo`, `drp` (start of filling of the
//!   harvested organ), `mat` at thresholds in degree-days (`stlevlax`,
//!   `stlevflo`, `stlevdrp`, `stdrpmat`). STICS parameters are **calibrated
//!   values of a model**, not measurements (docs/potager/especes.md);
//! * photoperiod (STICS Eq. 3.3): `rfp = (1 - sensiphot)(P - phosat) /
//!   (phosat - phobase) + 1`, bounded to [sensiphot, 1], applied between
//!   emergence and `drp`; STICS counts the day to the -6 deg civil twilight
//!   (§3.3.3), hence `climate::photoperiod_civil_h`;
//! * induction thresholds (bulbing, tuber or flower induction): the `drp`
//!   stage may start only on a day whose (astronomical) day length crosses
//!   a threshold, or whose night is cool enough (conception §3.2, §3.5);
//! * vernalisation (STICS Eq. 3.4, block `vernalisation` common with the
//!   arc « fleurs »): here it gates the **flowering (bolting)** of a crop,
//!   not its vegetative development (a carrot root grows without cold; it
//!   bolts after it). Engine choice, declared in docs/sources.md;
//! * harvest index (STICS Eq. 8.4): `ir = min(vitircarb (t - t_drp), irmax)`
//!   of the above-ground production; the production itself is the engine's
//!   **stylised productivity index** (cover x temperature x water x
//!   nitrogen x day length / 14 h, as for the trees) times an efficiency
//!   `rue_equiv` **calibrated per species** on a published yield
//!   (decision of 2026-11-29, conception §3.4 a);
//! * fruits of indeterminate crops: a boxcar train of cohorts (STICS §8.1.2,
//!   after TOMGRO, cited): fruits set per day `afruitpot x udev x nbinflo x
//!   density x trophic ratio x frost x temperature`, each cohort ripening
//!   in `dureefruit` degree-days; potential growth of a fruit is a logistic
//!   of its age (STICS adds an exponential phase, Eq. 8.11: simplification,
//!   declared);
//! * frost (STICS §4.4.4.1): damage interpolated between `tdebgel` (0 %),
//!   `t10` (10 %), `t90` (90 %) and death of the crop at `tletale`;
//! * water (FAO-56, Allen et al. 1998, Eq. 56 and tables 12 and 22):
//!   `ETc = Kc ETo`, `Kc` piecewise over the four FAO stages, stress when
//!   the rooted REW falls below `1 - p`; ETc is shared between transpiration
//!   (canopy cover) and soil evaporation (bare share; stylised partition);
//! * germination (Harrington's table, read through OSU Extension): soil
//!   degree-days above the minimum germination temperature, capped at the
//!   optimum, none above the maximum; the sum is **calibrated** on the
//!   published days to emergence at 20 degC (`crate::soil_extra` gives the
//!   soil temperature);
//! * nitrogen fixation (STICS §6.2, stylised): potential fixation x
//!   temperature trapezoid of the nodules (`tempnod1-4`) x non-anoxic share
//!   x min(water, mineral-N inhibition); it covers the demand the soil does
//!   not meet. Demand, potential fixation and residues are estimated or
//!   calibrated (declared per species).
//!
//! No line names a species: every behaviour comes from `CropTraits`.

use crate::climate::Weather;
use crate::fmath::DMath;
use crate::form::{LifeCycle, VernalisationTraits};
use crate::genome::Genome;
use crate::rng;
use crate::soil::SoilColumn;
use crate::soil_extra::{SoilExtra, MULCH_EVAP};
use serde::{Deserialize, Serialize};

/// Random stream of the plants of a bed (position, size: drawing only).
pub(crate) const S_PLANT: u64 = 60;
/// Random stream of the fruits and storage organs (size, hue: drawing only).
pub(crate) const S_FRUIT: u64 = 61;

/// Width and length (m) of the bed drawn and reported by the front end. A
/// common kitchen-garden bed (≈ 1.2 m wide, general knowledge); the model
/// itself works per m2.
pub const BED_WIDTH_M: f32 = 1.2;
pub const BED_LENGTH_M: f32 = 2.4;

/// Dose of one irrigation of the default gardener (mm; **estimated**).
pub const AUTO_IRRIGATION_MM: f32 = 20.0;

/// Depth (m) of the soil read for the mineral N "available at sowing" (the
/// 0-90 cm of end-of-winter soil N measurements; convention, not a source).
pub const N_PROFILE_M: f32 = 0.9;

// ----------------------------------------------------------------------
// Traits (genome block `crop`)
// ----------------------------------------------------------------------

/// Organ taken at harvest.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum HarvestOrgan {
    /// Fleshy fruits picked as they ripen (boxcar train).
    #[default]
    Fruit,
    /// Pods or dry seeds (pulses).
    Pod,
    /// Fleshy taproot or hypocotyl (underground).
    Root,
    /// Tubers on stolons (underground).
    Tuber,
    /// Bulb (half-buried).
    Bulb,
    /// The whole leafy plant (rosette, leaves).
    Leaves,
    /// Head of wrapped leaves.
    Head,
    /// Shank of leaf sheaths (leek).
    Shank,
}

impl HarvestOrgan {
    pub fn underground(self) -> bool {
        matches!(self, HarvestOrgan::Root | HarvestOrgan::Tuber)
    }
    pub fn label_fr(self) -> &'static str {
        match self {
            HarvestOrgan::Fruit => "fruits",
            HarvestOrgan::Pod => "gousses",
            HarvestOrgan::Root => "racine charnue",
            HarvestOrgan::Tuber => "tubercules",
            HarvestOrgan::Bulb => "bulbe",
            HarvestOrgan::Leaves => "feuilles",
            HarvestOrgan::Head => "pomme",
            HarvestOrgan::Shank => "fût",
        }
    }
}

/// Port of the plants of a bed (drawing template; conception §5.2).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum CropHabit {
    /// Erect leafy stem.
    #[default]
    Upright,
    /// Low bushy plant (dwarf bean, courgette).
    Bush,
    /// Stems running on the ground (squash, melon).
    Trailing,
    /// Twining stem on a stake (climbing bean).
    Twining,
    /// Climbing by tendrils on a support (pea, cucumber).
    Tendril,
    /// Rosette of leaves at ground level (lettuce, cabbage, beet, carrot).
    Rosette,
    /// Tuft of upright narrow leaves (leek, onion, garlic).
    Tuft,
    /// Sympodial stem, staked (tomato).
    Sympodial,
}

/// Germination of a sown crop (Harrington; temperatures of the **soil**).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct GerminationTraits {
    /// Minimum, optimum, maximum germination temperature (degC).
    pub tmin_c: f32,
    pub topt_c: f32,
    pub tmax_c: f32,
    /// Soil degree-days above `tmin_c` (capped at `topt_c`) from sowing to
    /// emergence (calibration on the published days at 20 degC).
    pub gdd: f32,
}

impl Default for GerminationTraits {
    fn default() -> Self {
        GerminationTraits { tmin_c: 5.0, topt_c: 25.0, tmax_c: 35.0, gdd: 100.0 }
    }
}

/// STICS photoperiod response (Eq. 3.3).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct PhotoperiodTraits {
    /// Base and saturating day lengths (h); `phobase < phosat` = long-day
    /// plant, `phobase > phosat` = short-day plant.
    pub phobase_h: f32,
    pub phosat_h: f32,
    /// Slowest relative development (0..1).
    pub sensiphot: f32,
    /// Day length to the civil twilight (-6 deg, STICS) rather than to
    /// sunrise and sunset.
    #[serde(default = "yes")]
    pub civil_twilight: bool,
}

fn yes() -> bool {
    true
}

/// A threshold that must be crossed before the `drp` stage (bulbing,
/// tuber initiation): day length (astronomical) above or below a value,
/// and/or nights cool enough.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct InductionTraits {
    /// Day length threshold (h); `None` = no day-length condition.
    pub photoperiod_h: Option<f32>,
    /// `true`: the day must be at least that long (long-day response);
    /// `false`: at most that long.
    pub long_day: bool,
    /// Night minimum temperature at or below which the day counts (degC);
    /// `None` = no night condition. Each warmer night delays the stage by a
    /// day (conception §3.5: rule declared, no dose-response read).
    pub max_night_c: Option<f32>,
}

/// Harvested organ and its share of the production (STICS Eq. 8.4).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct HarvestTraits {
    pub organ: HarvestOrgan,
    /// Maximal harvest index (0..1).
    pub irmax: f32,
    /// Daily increase of the harvest index after `drp` (1/day).
    pub vitircarb_per_day: f32,
    /// Production (g fresh harvested mass per m2 and per day) of a full,
    /// unstressed canopy at optimal temperature on a 14 h day:
    /// **calibrated** per species on a published yield.
    pub rue_equiv_g_m2_day: f32,
}

impl Default for HarvestTraits {
    fn default() -> Self {
        HarvestTraits { organ: HarvestOrgan::Leaves, irmax: 1.0, vitircarb_per_day: 1.0, rue_equiv_g_m2_day: 10.0 }
    }
}

/// Boxcar train of fruits (STICS §8.1.2).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct FruitTrainTraits {
    /// Development time of one fruit from set to ripeness (degC.day).
    pub dureefruit_gdd: f32,
    /// Number of compartments (cohorts kept at once).
    pub nboite: u8,
    /// Fruits set per inflorescence and per degree-day (`afruitpot`).
    pub afruitpot: f32,
    /// Inflorescences per plant (`nbinflo`).
    pub nbinflo: f32,
    /// Largest mass of one fruit (g, fresh): the `pgrainmaxi` of the model
    /// (the `fruit_mass_g` of the conception, read here for crop genomes).
    pub mass_g: f32,
    /// Range of day temperature (mean) for full fruit set (degC); set falls
    /// to 0 at 5 degC beyond either bound (stylised trapezoid).
    pub set_temp_c: (f32, f32),
    /// Flowers abort when the day maximum exceeds this (degC; `None` = no).
    pub abortion_tmax_c: Option<f32>,
    /// Flowers drop when the night minimum exceeds this (degC; `None` = no).
    pub abortion_night_c: Option<f32>,
}

impl Default for FruitTrainTraits {
    fn default() -> Self {
        FruitTrainTraits {
            dureefruit_gdd: 600.0,
            nboite: 6,
            afruitpot: 0.01,
            nbinflo: 6.0,
            mass_g: 100.0,
            set_temp_c: (10.0, 30.0),
            abortion_tmax_c: None,
            abortion_night_c: None,
        }
    }
}

/// Tuber growth limited by the soil temperature (conception §3.5).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct TuberTraits {
    /// Optimal soil temperature range for tuber growth (degC).
    pub soil_opt_c: (f32, f32),
    /// No tuber growth below / above (degC).
    pub soil_limits_c: (f32, f32),
}

/// STICS four frost thresholds of the foliage (degC, daily minimum).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct FrostTraits {
    /// Start of damage (0 %).
    pub tdebgel_c: f32,
    /// 10 % and 90 % of the foliage killed.
    pub t10_c: f32,
    pub t90_c: f32,
    /// The whole crop is killed.
    pub tletale_c: f32,
    /// Flowers: 10 % and 90 % killed (`None` = as the foliage).
    #[serde(default)]
    pub flowers_c: Option<(f32, f32)>,
}

/// Symbiotic N2 fixation (STICS §6.2, stylised).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct FixationTraits {
    /// Largest fixation of the crop (kg N/ha/day).
    pub fixmax_kg_ha_day: f32,
    /// Nodule temperature trapezoid (degC, soil): 0 below `[0]`, full
    /// between `[1]` and `[2]`, 0 above `[3]` (`tempnod1-4`).
    pub tempnod_c: [f32; 4],
    /// Development (degC.day since emergence) at which the nodules start
    /// fixing and at which they senesce.
    pub start_gdd: f32,
    pub end_gdd: f32,
    /// Mineral N of the rooted soil (kg N/ha) at which fixation is fully
    /// inhibited (`fxn`, stylised linear).
    pub inhibition_n_kg_ha: f32,
}

/// Nitrogen of a crop.
#[derive(Clone, Debug, Default, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct NitrogenTraits {
    /// N taken up over the cycle by an unstressed crop (kg N/ha); 0 = the
    /// crop's N is not modelled (no demand, no stress).
    pub demand_kg_ha: f32,
    pub fixation: Option<FixationTraits>,
    /// Share of the crop's N left in the bed with the residues at harvest.
    pub residue_share: f32,
}

/// Biennial bolting after vernalisation (only for a crop left in place).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct BoltingTraits {
    /// Degree-days (above `tdmin`) from the end of vernalisation to
    /// flowering, and from flowering to ripe seeds.
    pub to_flower_gdd: f32,
    pub to_seed_gdd: f32,
    /// Height of the flowering stalk (m).
    pub stalk_height_m: f32,
}

/// Canopy model of an annual or biennial vegetable (genome block `crop`).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct CropTraits {
    /// Default gardener: day of year (1-based) of sowing or planting.
    pub sowing_doy: u32,
    /// Planted as a young plant rather than sown in place.
    pub transplant: bool,
    /// Development already done by a transplant (degC.day since emergence).
    pub transplant_dev_gdd: f32,
    /// Plants per m2.
    pub density_per_m2: f32,
    /// Sowing depth (m): the soil temperature read for germination.
    pub sowing_depth_m: f32,
    /// Development thresholds (degC, STICS `tdmin`, `tdmax`, `tcxstop`).
    pub tdmin_c: f32,
    pub tdmax_c: f32,
    pub tcxstop_c: f32,
    /// Growth temperature trapezoid (degC): 0 at `tcmin`, 1 over `tcopt`,
    /// 0 at `tcmax` (STICS `tcmin`, `tcmax`; the plateau is the published
    /// optimum range or estimated).
    pub tcmin_c: f32,
    pub tcopt_c: (f32, f32),
    pub tcmax_c: f32,
    pub germination: GerminationTraits,
    /// Stages (degC.day of development since emergence): maximal leaf area,
    /// flowering (0 = no flowering in the cycle), start of filling of the
    /// harvested organ; then `drp` to maturity.
    pub stlevlax: f32,
    pub stlevflo: f32,
    pub stlevdrp: f32,
    pub stdrpmat: f32,
    pub photoperiod: Option<PhotoperiodTraits>,
    pub induction: Option<InductionTraits>,
    /// FAO-56 crop coefficients and depletion fraction.
    pub kc_ini: f32,
    pub kc_mid: f32,
    pub kc_end: f32,
    /// Kc at mid-season on stakes (FAO-56 table 12 note), `None` = `kc_mid`.
    pub kc_mid_staked: Option<f32>,
    pub depletion_p: f32,
    /// Largest rooting depth (m) and crop height (m).
    pub root_depth_max_m: f32,
    pub height_max_m: f32,
    /// Ground cover of the full canopy (0..1).
    pub cover_max: f32,
    pub harvest: HarvestTraits,
    pub fruits: Option<FruitTrainTraits>,
    pub tuber: Option<TuberTraits>,
    pub frost: Option<FrostTraits>,
    pub nitrogen: NitrogenTraits,
    pub bolting: Option<BoltingTraits>,
    /// Juvenile phase (degC.day of development since emergence) before the
    /// cold counts towards vernalisation (the genome's `vernalisation`).
    pub vernalisation_after_gdd: f32,
    pub habit: CropHabit,
    /// Becomes twining when the day maximum reaches this temperature around
    /// the first trifoliate leaf (degC; `None` = never).
    pub twining_trigger_temp_c: Option<f32>,
}

impl Default for CropTraits {
    fn default() -> Self {
        CropTraits {
            sowing_doy: 100,
            transplant: false,
            transplant_dev_gdd: 0.0,
            density_per_m2: 10.0,
            sowing_depth_m: 0.02,
            tdmin_c: 5.0,
            tdmax_c: 30.0,
            tcxstop_c: 40.0,
            tcmin_c: 5.0,
            tcopt_c: (15.0, 25.0),
            tcmax_c: 35.0,
            germination: GerminationTraits::default(),
            stlevlax: 400.0,
            stlevflo: 0.0,
            stlevdrp: 0.0,
            stdrpmat: 300.0,
            photoperiod: None,
            induction: None,
            kc_ini: 0.7,
            kc_mid: 1.0,
            kc_end: 0.9,
            kc_mid_staked: None,
            depletion_p: 0.4,
            root_depth_max_m: 0.5,
            height_max_m: 0.3,
            cover_max: 1.0,
            harvest: HarvestTraits::default(),
            fruits: None,
            tuber: None,
            frost: None,
            nitrogen: NitrogenTraits::default(),
            bolting: None,
            vernalisation_after_gdd: 0.0,
            habit: CropHabit::Upright,
            twining_trigger_temp_c: None,
        }
    }
}

/// Shape of a fruit or storage organ (drawing: profile of revolution).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum ProduceShape {
    #[default]
    Sphere,
    Ellipsoid,
    Ovoid,
    Pyriform,
    Elongated,
    /// Ribbed globe (squash, ribbed tomato).
    Ribbed {
        lobes: u8,
    },
    Taproot,
    Tuber,
    Bulb,
    Head,
    Bunch,
    Pod,
}

/// Surface of a fruit (drawing).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum ProduceSurface {
    #[default]
    Smooth,
    Glossy,
    Bloom,
    Hairy,
    Netted,
    Achenes,
}

/// Leaf form of the plants of a bed (drawing only).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum LeafKind {
    /// Undivided blade (lettuce, spinach, pepper, basil).
    #[default]
    Simple,
    /// Palmately lobed (cucurbits, cabbage, radish, turnip).
    Lobed,
    /// Pinnate, leaflets on a rachis (tomato, potato, pea, faba bean).
    Pinnate,
    /// Three leaflets (bean).
    Trifoliate,
    /// Long narrow strap or tube (leek, onion, garlic).
    Strap,
    /// Finely divided (carrot, parsley).
    Feathery,
}

/// How a fruit or vegetable is drawn (genome block `produce`, read by the
/// front end only; conception §5.2 and §6.1). Neutral default: nothing
/// drawn.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct ProduceTraits {
    pub shape: ProduceShape,
    /// Length and diameter at maturity (cm).
    pub size_cm: (f32, f32),
    pub surface: ProduceSurface,
    /// Colour by maturity 0..1 (sRGB 0..1), interpolated in OKLCH.
    pub colour_ramp: Vec<(f32, [f32; 3])>,
    /// Drawn in the soil cut-away.
    pub underground: bool,
    /// Leaf colour of the plants of the bed (sRGB 0..1).
    pub leaf_color: [f32; 3],
    /// Organs per plant drawn (tubers per plant, fruits of a cluster):
    /// drawing only (no published count was read: estimated).
    pub per_plant: f32,
    /// Leaf form of the plants (drawing).
    pub leaf_kind: LeafKind,
}

impl Default for ProduceTraits {
    fn default() -> Self {
        ProduceTraits {
            shape: ProduceShape::Sphere,
            size_cm: (3.0, 3.0),
            surface: ProduceSurface::Smooth,
            colour_ramp: Vec::new(),
            underground: false,
            leaf_color: [0.25, 0.45, 0.18],
            per_plant: 1.0,
            leaf_kind: LeafKind::Simple,
        }
    }
}

impl ProduceTraits {
    pub fn is_neutral(&self) -> bool {
        *self == ProduceTraits::default()
    }
    /// Colour at maturity `m` (0..1), OKLCH interpolation of the ramp.
    pub fn colour_at(&self, m: f32) -> [f32; 3] {
        let r = &self.colour_ramp;
        if r.is_empty() {
            return [0.3, 0.5, 0.2];
        }
        if m <= r[0].0 {
            return r[0].1;
        }
        for w in r.windows(2) {
            if m <= w[1].0 {
                let t = ((m - w[0].0) / (w[1].0 - w[0].0).max(1e-4)).clamp(0.0, 1.0);
                return crate::floral::mix_oklch(w[0].1, w[1].1, t);
            }
        }
        r[r.len() - 1].1
    }
}

/// Soil reaction response (pH) of a species: a factor of the nutrient
/// availability, trapezoidal between the bounds (conception §2.1). `None`
/// (default) = no response (every tree).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct SoilPhTraits {
    pub min: f32,
    pub opt_low: f32,
    pub opt_high: f32,
    pub max: f32,
}

impl SoilPhTraits {
    /// Factor 0..1 at soil pH `ph`.
    pub fn factor(&self, ph: f32) -> f32 {
        trapezoid(ph, self.min, self.opt_low, self.opt_high, self.max)
    }
}

// ----------------------------------------------------------------------
// Published forms
// ----------------------------------------------------------------------

/// Daily development units (degC.day), STICS Eq. 3.2.
pub fn udev(t: f32, tdmin: f32, tdmax: f32, tcxstop: f32) -> f32 {
    if t <= tdmin {
        0.0
    } else if t < tdmax {
        t - tdmin
    } else if t < tcxstop {
        (tdmax - tdmin) * (t - tcxstop) / (tdmax - tcxstop)
    } else {
        0.0
    }
}

/// Photoperiodic slowing of development, STICS Eq. 3.3.
pub fn rfp(p: f32, phobase: f32, phosat: f32, sensiphot: f32) -> f32 {
    let d = phosat - phobase;
    if d.abs() < 1e-4 {
        return 1.0;
    }
    let r = (1.0 - sensiphot) * (p - phosat) / d + 1.0;
    r.clamp(sensiphot.min(1.0), 1.0)
}

/// Trapezoid 0 → 1 → 0 over `a <= b <= c <= d`.
pub fn trapezoid(x: f32, a: f32, b: f32, c: f32, d: f32) -> f32 {
    if x <= a || x >= d {
        0.0
    } else if x < b {
        (x - a) / (b - a).max(1e-4)
    } else if x <= c {
        1.0
    } else {
        (d - x) / (d - c).max(1e-4)
    }
}

/// Share of the foliage killed by a night at `tmin` (STICS §4.4.4.1):
/// piecewise linear 0 at `tdebgel`, 0.1 at `t10`, 0.9 at `t90`, 1 at
/// `tletale`.
pub fn frost_damage(tmin: f32, tdebgel: f32, t10: f32, t90: f32, tletale: f32) -> f32 {
    if tmin >= tdebgel {
        0.0
    } else if tmin >= t10 {
        0.1 * (tdebgel - tmin) / (tdebgel - t10).max(1e-4)
    } else if tmin >= t90 {
        0.1 + 0.8 * (t10 - tmin) / (t10 - t90).max(1e-4)
    } else if tmin > tletale {
        0.9 + 0.1 * (t90 - tmin) / (t90 - tletale).max(1e-4)
    } else {
        1.0
    }
}

/// Smooth 0..1 rise (Hermite) of `x` over 0..1.
fn smooth(x: f32) -> f32 {
    let x = x.clamp(0.0, 1.0);
    x * x * (3.0 - 2.0 * x)
}

/// Normalised potential mass of a fruit of relative age `a` (0..1):
/// logistic, 0 at set, 1 at ripeness (simplified STICS Eq. 8.11).
fn fruit_curve(a: f32) -> f32 {
    let l = |x: f32| 1.0 / (1.0 + (-10.0 * (x - 0.5)).dexp());
    let (l0, l1) = (l(0.0), l(1.0));
    ((l(a.clamp(0.0, 1.0)) - l0) / (l1 - l0)).clamp(0.0, 1.0)
}

// ----------------------------------------------------------------------
// State
// ----------------------------------------------------------------------

/// Why a crop left the bed.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum CropEnd {
    Harvested,
    /// Killed by frost (`tletale`).
    Frost,
    /// Pulled out by the gardener.
    Cleared,
    /// A biennial that flowered and set seed (monocarpic death).
    Seeded,
}

/// A cohort of fruits of the boxcar train.
#[derive(Clone, Debug, PartialEq)]
pub struct FruitCohort {
    pub set_day: u64,
    /// Development since set (degC.day).
    pub age: f32,
    /// Fruits per m2.
    pub n: f32,
    /// Mass of one fruit (g).
    pub mass: f32,
}

/// One crop on a bed.
#[derive(Clone, Debug, PartialEq)]
pub struct CropState {
    pub species: String,
    pub sow_day: u64,
    pub density: f32,
    pub transplanted: bool,
    pub germ_sum: f32,
    /// Development since emergence (degC.day, x rfp before `drp`).
    pub dev: f32,
    pub dev_after_drp: f32,
    /// Vernalising days since sowing (STICS Eq. 3.4).
    pub jvi: f32,
    /// Development since vernalisation was complete (bolting of a biennial).
    pub bolt_sum: f32,
    pub emergence_day: Option<u64>,
    pub lax_day: Option<u64>,
    pub flo_day: Option<u64>,
    pub drp_day: Option<u64>,
    pub mat_day: Option<u64>,
    pub bolt_day: Option<u64>,
    pub first_ripe_day: Option<u64>,
    /// Ground cover of the canopy (0..1) and the share killed by frost.
    pub cover: f32,
    pub frost_loss: f32,
    pub height_m: f32,
    pub root_depth_m: f32,
    /// Above-ground production since emergence (g/m2, fresh harvested-mass
    /// equivalent), and the organ produced, standing and harvested.
    pub biomass: f32,
    pub organ_cum: f32,
    pub organ: f32,
    pub harvested: f32,
    pub harvests: u32,
    pub fruits: Vec<FruitCohort>,
    pub fruits_set: f32,
    pub sink_ratio: f32,
    /// Running means of the daily allocation to the fruits (g/m2/day) and
    /// of the development rate (degC.day/day), for the trophic regulation.
    pub supply_rate: f32,
    pub udev_rate: f32,
    pub n_uptake: f32,
    pub n_fixed: f32,
    pub n_demand: f32,
    pub twining: bool,
    pub water_stress_sum: f32,
    pub days: u32,
    pub end: Option<(CropEnd, u64)>,
}

/// A crop that left the bed (bench, journal).
#[derive(Clone, Debug, PartialEq)]
pub struct CropRecord {
    pub species: String,
    pub sow_day: u64,
    pub emergence_day: Option<u64>,
    pub flo_day: Option<u64>,
    pub drp_day: Option<u64>,
    pub mat_day: Option<u64>,
    pub bolt_day: Option<u64>,
    pub first_harvest_day: Option<u64>,
    pub end_day: u64,
    pub end: CropEnd,
    /// Harvested fresh mass (g/m2).
    pub harvested_g_m2: f32,
    pub density: f32,
    pub fruits_set: f32,
    pub n_uptake: f32,
    pub n_fixed: f32,
    pub residue_n: f32,
    /// Mineral N of the 0-0.9 m soil when the crop was sown (kg N/ha).
    pub soil_n_at_sowing: f32,
    pub max_height_m: f32,
    pub max_root_depth_m: f32,
    pub mean_water_stress: f32,
    pub twining: bool,
}

/// Traits of the crop in place (derived data: not part of the state hash;
/// rebuilt from the species id).
#[derive(Clone, Debug)]
pub struct CropSpec {
    pub id: String,
    pub traits: CropTraits,
    pub vern: Option<VernalisationTraits>,
    pub monocarpic: bool,
}

impl CropSpec {
    pub fn of(g: &Genome) -> Option<CropSpec> {
        let traits = g.crop.clone()?;
        Some(CropSpec { id: g.id.clone(), traits, vern: g.vernalisation.clone(), monocarpic: g.perennation.life_cycle != LifeCycle::Polycarpic })
    }
}

/// Stable key of a species id (FNV-1a), for the replayable log.
pub fn species_key(id: &str) -> u64 {
    let mut h: u64 = 0xcbf2_9ce4_8422_2325;
    for b in id.as_bytes() {
        h ^= *b as u64;
        h = h.wrapping_mul(0x0000_0100_0000_01b3);
    }
    h
}

/// An action of the gardener (logged, replayable: `pruning::Action::Garden`).
#[derive(Clone, Copy, Debug, PartialEq)]
pub enum GardenAction {
    /// Sow (or plant, `transplant`) a species (`species_key`; 0 = the
    /// simulation's own species) at a density (plants/m2; <= 0 = the
    /// species' default).
    Sow { species: u64, density: f32, transplant: bool },
    /// Harvest what is ripe (fruits) or the whole crop (other organs).
    Harvest,
    /// Pull the crop out (residues left in the bed).
    Clear,
    /// Irrigation (mm, added to the day's rain).
    Water(f32),
    /// Mulch cover 0..1 (0 = removed).
    Mulch(f32),
    /// Stakes or trellis on / off.
    Stake(bool),
    /// The default gardener (calendar of the genome) on / off.
    Auto(bool),
}

/// A garden bed: the crop in place, the soil states, the gardener.
#[derive(Clone, Debug)]
pub struct BedState {
    pub crop: Option<CropState>,
    pub spec: Option<CropSpec>,
    pub soil: SoilExtra,
    pub auto: bool,
    pub staked: bool,
    pub water_today: f32,
    pub last_auto_sow_year: Option<u32>,
    pub records: Vec<CropRecord>,
    /// Water given by the default gardener since the bed was made (mm).
    pub irrigated_mm: f32,
    soil_n_at_sowing: f32,
    max_height: f32,
    max_root: f32,
}

impl BedState {
    pub(crate) fn new(soil: &SoilColumn) -> Self {
        BedState {
            crop: None,
            spec: None,
            soil: SoilExtra::new(soil),
            auto: true,
            staked: true,
            water_today: 0.0,
            last_auto_sow_year: None,
            records: Vec::new(),
            irrigated_mm: 0.0,
            soil_n_at_sowing: 0.0,
            max_height: 0.0,
            max_root: 0.0,
        }
    }

    /// The hashed part of the bed (the spec is derived from the species id).
    pub(crate) fn hash_text(&self) -> String {
        format!("{:?}|{:?}|{}|{}|{:?}|{:?}", self.crop, self.soil, self.auto, self.staked, self.last_auto_sow_year, self.records)
    }

    pub(crate) fn sow(&mut self, spec: CropSpec, day: u64, density: f32, transplant: bool, soil: &mut SoilColumn) {
        if self.crop.is_some() {
            self.finish(CropEnd::Cleared, day, soil);
        }
        let t = &spec.traits;
        let density = if density > 0.0 { density } else { t.density_per_m2 };
        let mut c = CropState {
            species: spec.id.clone(),
            sow_day: day,
            density,
            transplanted: transplant,
            germ_sum: 0.0,
            dev: 0.0,
            dev_after_drp: 0.0,
            jvi: 0.0,
            bolt_sum: 0.0,
            emergence_day: None,
            lax_day: None,
            flo_day: None,
            drp_day: None,
            mat_day: None,
            bolt_day: None,
            first_ripe_day: None,
            cover: 0.0,
            frost_loss: 0.0,
            height_m: 0.0,
            root_depth_m: 0.0,
            biomass: 0.0,
            organ_cum: 0.0,
            organ: 0.0,
            harvested: 0.0,
            harvests: 0,
            fruits: Vec::new(),
            fruits_set: 0.0,
            sink_ratio: 1.0,
            supply_rate: 0.0,
            udev_rate: 0.0,
            n_uptake: 0.0,
            n_fixed: 0.0,
            n_demand: 0.0,
            twining: false,
            water_stress_sum: 0.0,
            days: 0,
            end: None,
        };
        if transplant {
            c.emergence_day = Some(day);
            c.dev = t.transplant_dev_gdd;
            c.germ_sum = t.germination.gdd;
            c.root_depth_m = 0.1_f32.min(t.root_depth_max_m);
        }
        soil.rew_critical = (1.0 - t.depletion_p).clamp(0.05, 0.95);
        self.soil_n_at_sowing = self.soil.n_rooted(soil, N_PROFILE_M);
        self.max_height = 0.0;
        self.max_root = 0.0;
        self.crop = Some(c);
        self.spec = Some(spec);
    }

    /// End the crop: record it, return the residues to the soil.
    pub(crate) fn finish(&mut self, why: CropEnd, day: u64, soil: &mut SoilColumn) {
        let (Some(mut c), Some(spec)) = (self.crop.take(), self.spec.take()) else {
            return;
        };
        // Whatever is left standing (unripe fruits, a crop pulled out) is
        // not harvested.
        let n_plant = c.n_uptake + c.n_fixed;
        let residue = n_plant * spec.traits.nitrogen.residue_share.clamp(0.0, 1.0);
        self.soil.add_residue(residue);
        c.end = Some((why, day));
        self.records.push(CropRecord {
            species: c.species.clone(),
            sow_day: c.sow_day,
            emergence_day: c.emergence_day,
            flo_day: c.flo_day,
            drp_day: c.drp_day,
            mat_day: c.mat_day,
            bolt_day: c.bolt_day,
            first_harvest_day: c.first_ripe_day,
            end_day: day,
            end: why,
            harvested_g_m2: c.harvested,
            density: c.density,
            fruits_set: c.fruits_set,
            n_uptake: c.n_uptake,
            n_fixed: c.n_fixed,
            residue_n: residue,
            soil_n_at_sowing: self.soil_n_at_sowing,
            max_height_m: self.max_height,
            max_root_depth_m: self.max_root,
            mean_water_stress: if c.days > 0 { c.water_stress_sum / c.days as f32 } else { 0.0 },
            twining: c.twining,
        });
        for l in soil.layers.iter_mut() {
            l.root_len = 0.0;
        }
        // Keep the record list bounded (a bed replanted every year for
        // centuries): the bench reads the first ones.
        if self.records.len() > 400 {
            self.records.remove(0);
        }
    }

    /// Harvest now: ripe fruits, or the whole organ of a single-harvest
    /// crop (it then leaves the bed).
    pub(crate) fn harvest(&mut self, day: u64, soil: &mut SoilColumn) {
        let Some(c) = self.crop.as_mut() else { return };
        let Some(spec) = self.spec.as_ref() else { return };
        if spec.traits.fruits.is_some() {
            pick_ripe(c, spec, day);
        } else if c.emergence_day.is_some() {
            c.harvested += c.organ;
            c.organ = 0.0;
            c.harvests += 1;
            c.first_ripe_day.get_or_insert(day);
            self.finish(CropEnd::Harvested, day, soil);
        }
    }

    /// One day of the bed. `photo_astro`, `photo_civil`: day lengths (h).
    pub(crate) fn step(&mut self, soil: &mut SoilColumn, w: &Weather, day: u64, photo_astro: f32, photo_civil: f32) -> f32 {
        self.soil.step_temperature(soil, w.temp_c, w.tmin_c, w.tmax_c);
        let mulch = self.soil.mulch.clamp(0.0, 1.0);
        let precip = w.precip_mm + std::mem::take(&mut self.water_today);
        let Some(spec) = self.spec.clone() else {
            // Bare bed: the trees' bare-ground evaporation (0.7 ETP), less
            // under mulch.
            let e = w.pet_mm * 0.7 * (1.0 - MULCH_EVAP * mulch);
            soil.step_crop(precip, e, 0.0, false);
            self.soil.step_nitrogen(soil);
            return 0.0;
        };
        let t = &spec.traits;
        // Water: FAO-56 ETc = Kc ETo, shared by cover.
        let (kc, cover) = {
            let c = self.crop.as_ref().unwrap();
            (kc_today(t, c, self.staked), (c.cover * (1.0 - c.frost_loss)).clamp(0.0, 1.0))
        };
        // Default gardener: irrigation when the rooted REW falls below
        // `1 - p` (the readily available water of FAO-56; dose estimated).
        let mut precip = precip;
        if self.auto && soil.rooted_rew() < 1.0 - t.depletion_p {
            precip += AUTO_IRRIGATION_MM;
            self.irrigated_mm += AUTO_IRRIGATION_MM;
        }
        let etc = kc * w.pet_mm;
        let e_soil = etc * (1.0 - cover) * (1.0 - MULCH_EVAP * mulch);
        let t_pot = etc * cover;
        let wd = soil.step_crop(precip, e_soil, t_pot, cover > 0.05);
        let wf = ((wd.rew / (1.0 - t.depletion_p).max(0.05)).min(1.0) * (1.0 - wd.anoxic)).clamp(0.0, 1.0);
        self.soil.step_nitrogen(soil);
        let c = self.crop.as_mut().unwrap();
        c.days += 1;
        c.water_stress_sum += 1.0 - wf;
        let tsol_sow = self.soil.temp_at(soil, t.sowing_depth_m);
        let tsol_root = self.soil.temp_mean(soil, c.root_depth_m.max(0.1));
        let end = crop_day(c, &spec, &mut self.soil, soil, w, day, photo_astro, photo_civil, tsol_sow, tsol_root, wf, wd.anoxic);
        self.max_height = self.max_height.max(c.height_m);
        self.max_root = self.max_root.max(c.root_depth_m);
        set_crop_roots(soil, c.root_depth_m);
        if let Some(why) = end {
            self.finish(why, day, soil);
        } else if self.auto {
            // Default gardener: pick ripe fruits every day, harvest a
            // single-harvest crop at maturity.
            let c = self.crop.as_mut().unwrap();
            if t.fruits.is_some() {
                pick_ripe(c, &spec, day);
                // End of the season at maturity (fruits still unripe stay
                // in the bed with the residues).
                if c.mat_day.is_some() {
                    self.finish(CropEnd::Harvested, day, soil);
                }
            } else if c.mat_day.is_some() {
                // A crop that bolted first is harvested all the same (the
                // organ stopped growing at bolting).
                self.harvest(day, soil);
            }
        }
        wf
    }
}

/// Root length per layer of a crop rooted to `depth` (relative units:
/// density falling linearly to 30 % at the root front; stylised, the shape
/// only weights the uptake between layers).
fn set_crop_roots(soil: &mut SoilColumn, depth: f32) {
    for l in soil.layers.iter_mut() {
        if depth <= 0.0 || l.top >= depth {
            l.root_len = 0.0;
            continue;
        }
        let bottom = l.bottom.min(depth);
        let mid = 0.5 * (l.top + bottom);
        l.root_len = 1000.0 * (bottom - l.top) * (1.0 - 0.7 * mid / depth);
    }
}

/// FAO-56 Kc of the day: initial stage until 10 % cover, development to
/// full cover (`lax`), mid-season, late season over the last quarter of the
/// development from `lax` to maturity (engine mapping of the FAO stages on
/// the STICS stages, declared).
fn kc_today(t: &CropTraits, c: &CropState, staked: bool) -> f32 {
    let mid = if staked { t.kc_mid_staked.unwrap_or(t.kc_mid) } else { t.kc_mid };
    if c.emergence_day.is_none() || c.cover < 0.1 {
        return t.kc_ini;
    }
    if c.lax_day.is_none() {
        let f = (c.dev / t.stlevlax.max(1.0)).clamp(0.0, 1.0);
        return t.kc_ini + (mid - t.kc_ini) * f;
    }
    let total = (t.stlevdrp + t.stdrpmat).max(t.stlevlax + 1.0);
    let dev = c.dev;
    let late = t.stlevlax + 0.75 * (total - t.stlevlax);
    if dev <= late {
        mid
    } else {
        let f = ((dev - late) / (total - late).max(1.0)).clamp(0.0, 1.0);
        mid + (t.kc_end - mid) * f
    }
}

fn pick_ripe(c: &mut CropState, spec: &CropSpec, day: u64) {
    let Some(ft) = spec.traits.fruits.as_ref() else { return };
    let mut picked = 0.0;
    for f in c.fruits.iter_mut() {
        if f.age >= ft.dureefruit_gdd && f.n > 0.0 {
            picked += f.n * f.mass;
            f.n = 0.0;
        }
    }
    c.fruits.retain(|f| f.n > 0.0);
    if picked > 0.0 {
        c.harvested += picked;
        c.organ = (c.organ - picked).max(0.0);
        c.harvests += 1;
        c.first_ripe_day.get_or_insert(day);
    }
}

/// The crop's day. Returns how it ended, if it did.
#[allow(clippy::too_many_arguments)]
fn crop_day(
    c: &mut CropState,
    spec: &CropSpec,
    extra: &mut SoilExtra,
    soil: &SoilColumn,
    w: &Weather,
    day: u64,
    photo_astro: f32,
    photo_civil: f32,
    tsol_sow: f32,
    tsol_root: f32,
    wf: f32,
    anoxic: f32,
) -> Option<CropEnd> {
    let t = &spec.traits;
    // Frost (STICS four thresholds), after emergence.
    let mut flower_kill = 0.0;
    if let (Some(f), Some(_)) = (t.frost.as_ref(), c.emergence_day) {
        if w.tmin_c <= f.tletale_c {
            return Some(CropEnd::Frost);
        }
        let d = frost_damage(w.tmin_c, f.tdebgel_c, f.t10_c, f.t90_c, f.tletale_c);
        if d > 0.0 {
            c.frost_loss = 1.0 - (1.0 - c.frost_loss) * (1.0 - d);
        }
        flower_kill = match f.flowers_c {
            Some((a, b)) => frost_damage(w.tmin_c, a + 0.5 * (a - b).abs().max(0.5), a, b, b - 5.0),
            None => d,
        };
        if c.frost_loss > 0.995 {
            return Some(CropEnd::Frost);
        }
    }
    // Frozen foliage is replaced as the canopy develops (stylised: the
    // frozen share falls with development, over the leaf-out time).
    if c.frost_loss > 0.0 {
        let u = udev(w.temp_c, t.tdmin_c, t.tdmax_c, t.tcxstop_c);
        c.frost_loss *= 1.0 - (u / t.stlevlax.max(50.0)).min(1.0);
    }
    // Vernalisation (STICS Eq. 3.4), once the juvenile phase is over
    // (`vernalisation_after_gdd` of development since emergence).
    if let Some(v) = spec.vern.as_ref() {
        if c.emergence_day.is_some() && c.dev >= t.vernalisation_after_gdd {
            c.jvi += v.day_value(w.temp_c);
        }
    }
    // Germination and emergence on the soil temperature at sowing depth.
    if c.emergence_day.is_none() {
        let g = &t.germination;
        if tsol_sow > g.tmin_c && tsol_sow < g.tmax_c {
            c.germ_sum += tsol_sow.min(g.topt_c) - g.tmin_c;
        }
        if c.germ_sum >= g.gdd {
            c.emergence_day = Some(day);
        }
        return None;
    }
    let u = udev(w.temp_c, t.tdmin_c, t.tdmax_c, t.tcxstop_c);
    // Development since emergence (x photoperiod before drp, STICS), and
    // since drp (the filling of the harvested organ).
    if c.drp_day.is_none() {
        let r = match t.photoperiod.as_ref() {
            Some(p) => rfp(if p.civil_twilight { photo_civil } else { photo_astro }, p.phobase_h, p.phosat_h, p.sensiphot),
            None => 1.0,
        };
        c.dev += u * r;
    } else {
        c.dev += u;
        c.dev_after_drp += u;
    }
    if c.lax_day.is_none() && c.dev >= t.stlevlax {
        c.lax_day = Some(day);
    }
    if c.flo_day.is_none() && t.stlevflo > 0.0 && c.dev >= t.stlevflo && spec.vern.is_none() {
        c.flo_day = Some(day);
    }
    // drp: thermal time and, if any, the induction condition of the day.
    if c.drp_day.is_none() && c.dev >= t.stlevdrp {
        let ok = match t.induction.as_ref() {
            None => true,
            Some(ind) => {
                let photo_ok = match ind.photoperiod_h {
                    Some(h) if ind.long_day => photo_astro >= h,
                    Some(h) => photo_astro <= h,
                    None => true,
                };
                let night_ok = ind.max_night_c.is_none_or(|n| w.tmin_c <= n);
                photo_ok && night_ok
            }
        };
        if ok && c.bolt_day.is_none() {
            c.drp_day = Some(day);
        }
    }
    if c.mat_day.is_none() && c.drp_day.is_some() && c.dev_after_drp >= t.stdrpmat {
        c.mat_day = Some(day);
    }
    // Twining switch (bean): first trifoliate leaf ~ the first 10-20 % of
    // the way to full cover (mapping estimated).
    if let Some(trig) = t.twining_trigger_temp_c {
        let f = c.dev / t.stlevlax.max(1.0);
        if (0.1..=0.2).contains(&f) && w.tmax_c >= trig {
            c.twining = true;
        }
    }
    // Bolting of a biennial left in place: vernalisation complete, then
    // degree-days to flowering and to seed.
    if let (Some(v), Some(b)) = (spec.vern.as_ref(), t.bolting.as_ref()) {
        if v.progress(c.jvi) >= 1.0 {
            c.bolt_sum += u;
            if c.bolt_day.is_none() && c.bolt_sum > 0.0 {
                c.bolt_day = Some(day);
            }
            if c.flo_day.is_none() && c.bolt_sum >= b.to_flower_gdd {
                c.flo_day = Some(day);
            }
            if c.bolt_sum >= b.to_flower_gdd + b.to_seed_gdd && spec.monocarpic {
                return Some(CropEnd::Seeded);
            }
        }
    }
    // Canopy: cover and height rise with development to `lax`; after
    // maturity the cover declines (senescence over the late season).
    let f_lax = (c.dev / t.stlevlax.max(1.0)).clamp(0.0, 1.0);
    let mut cover = t.cover_max * smooth(f_lax);
    if c.mat_day.is_some() {
        cover *= (1.0 - c.dev_after_drp.max(t.stdrpmat) / (t.stdrpmat * 2.0).max(1.0) + 0.5).clamp(0.2, 1.0);
    }
    c.cover = cover;
    let h_ref = if t.stlevflo > 0.0 { t.stlevflo.max(t.stlevlax) } else { t.stlevlax };
    c.height_m = t.height_max_m * smooth(c.dev / h_ref.max(1.0)).max(0.05);
    if let Some(b) = t.bolting.as_ref() {
        if c.bolt_day.is_some() {
            c.height_m = c.height_m.max(b.stalk_height_m * smooth(c.bolt_sum / b.to_flower_gdd.max(1.0)));
        }
    }
    c.root_depth_m = (t.root_depth_max_m * (0.1 + 0.9 * f_lax)).min(t.root_depth_max_m);
    // Nitrogen: demand by development, the soil first, then fixation.
    let total = (t.stlevdrp + t.stdrpmat).max(t.stlevlax).max(1.0);
    let n = &t.nitrogen;
    let mut f_n = 1.0;
    if n.demand_kg_ha > 0.0 {
        let prog = (c.dev / total).clamp(0.0, 1.0);
        let want = (n.demand_kg_ha * prog - c.n_demand).max(0.0);
        c.n_demand += want;
        let from_soil = extra.uptake(soil, c.root_depth_m, want);
        c.n_uptake += from_soil;
        let mut got = from_soil;
        if let Some(fx) = n.fixation.as_ref() {
            let prop = trapezoid(c.dev, fx.start_gdd, fx.start_gdd + 0.25 * (fx.end_gdd - fx.start_gdd), fx.end_gdd - 0.1 * (fx.end_gdd - fx.start_gdd), fx.end_gdd);
            let fxt = trapezoid(tsol_root, fx.tempnod_c[0], fx.tempnod_c[1], fx.tempnod_c[2], fx.tempnod_c[3]);
            let fxa = 1.0 - anoxic;
            let fxw = (wf / 0.5).min(1.0);
            let fxn = (1.0 - extra.n_rooted(soil, c.root_depth_m) / fx.inhibition_n_kg_ha.max(1.0)).clamp(0.0, 1.0);
            let pot = fx.fixmax_kg_ha_day * prop * fxt * fxa * fxw.min(fxn);
            let fix = pot.min((c.n_demand - c.n_uptake - c.n_fixed).max(0.0));
            c.n_fixed += fix;
            got += fix;
        }
        let _ = got;
        let ratio = ((c.n_uptake + c.n_fixed) / c.n_demand.max(1e-3)).clamp(0.0, 1.0);
        f_n = 0.6 + 0.4 * ratio;
    }
    // Production (stylised index x calibrated efficiency).
    let f_t = trapezoid(w.temp_c, t.tcmin_c, t.tcopt_c.0, t.tcopt_c.1, t.tcmax_c);
    let eff_cover = (cover * (1.0 - c.frost_loss)).clamp(0.0, 1.0);
    let db = t.harvest.rue_equiv_g_m2_day * eff_cover * f_t * wf * f_n * (w.photoperiod_h / 14.0);
    let dev_stop = c.end.is_some() || (spec.vern.is_some() && c.bolt_day.is_some());
    if !dev_stop {
        c.biomass += db;
    }
    // Harvested organ.
    if let Some(drp) = c.drp_day {
        let days = (day.saturating_sub(drp)) as f32;
        let ir = (t.harvest.vitircarb_per_day * days).min(t.harvest.irmax);
        let target = ir * c.biomass;
        let mut d_organ = (target - c.organ_cum).max(0.0);
        if let Some(tb) = t.tuber.as_ref() {
            d_organ *= trapezoid(tsol_root, tb.soil_limits_c.0, tb.soil_opt_c.0, tb.soil_opt_c.1, tb.soil_limits_c.1);
        }
        if dev_stop {
            d_organ = 0.0;
        }
        c.organ_cum += d_organ;
        if let Some(ft) = t.fruits.as_ref() {
            fruit_day(c, ft, t, d_organ, db, u, w, day, flower_kill);
        } else {
            c.organ += d_organ;
        }
    } else if let (Some(ft), Some(_)) = (t.fruits.as_ref(), c.flo_day) {
        // Flowers before the first fruits fill: fruits age only.
        fruit_day(c, ft, t, 0.0, db, u, w, day, flower_kill);
    }
    None
}

/// Boxcar train of one day: set, growth by allocation, ageing.
#[allow(clippy::too_many_arguments)]
fn fruit_day(c: &mut CropState, ft: &FruitTrainTraits, t: &CropTraits, d_organ: f32, db: f32, u: f32, w: &Weather, day: u64, flower_kill: f32) {
    let dur = ft.dureefruit_gdd.max(1.0);
    // Growth demand of the cohorts today.
    let mut demand = 0.0;
    for f in &c.fruits {
        if f.age < dur {
            demand += f.n * ft.mass_g * (fruit_curve((f.age + u) / dur) - fruit_curve(f.age / dur));
        }
    }
    let r = if demand > 0.0 { (d_organ / demand).min(1.0) } else { 1.0 };
    for f in c.fruits.iter_mut() {
        if f.age < dur {
            let dm = ft.mass_g * (fruit_curve((f.age + u) / dur) - fruit_curve(f.age / dur)) * r;
            f.mass += dm;
            c.organ += f.n * dm;
        }
        f.age += u;
    }
    if demand > 0.0 {
        c.sink_ratio = r;
    }
    // Trophic regulation of fruit set (stylised form of STICS's source/sink
    // index): fruits are set only while the remaining growth of the fruits
    // already set is less than what the source can supply before they
    // ripen (supply: the share `irmax` of the day's production; supply and
    // development rates as running means over about ten days).
    c.supply_rate += 0.1 * (t.harvest.irmax * db - c.supply_rate);
    c.udev_rate += 0.1 * (u - c.udev_rate);
    let mut remaining = 0.0;
    for f in &c.fruits {
        if f.age < dur {
            remaining += f.n * ft.mass_g * (1.0 - fruit_curve(f.age / dur));
        }
    }
    let can_fill = c.supply_rate * dur / c.udev_rate.max(0.5);
    let load = if can_fill > 0.0 { remaining / can_fill } else if remaining > 0.0 { 1.0 } else { 0.0 };
    // Fruit set (STICS Eq. 8.8) from flowering until half a fruit's growth
    // before the end of the season (`stdrpmat` after drp): fruits set later
    // could not ripen (the gardener tops the plants; the half is
    // **estimated**). Fruits still green at the end are lost, as in a
    // garden at the first frosts.
    let setting = c.flo_day.is_some() && c.mat_day.is_none() && c.dev_after_drp + 0.5 * dur < t.stdrpmat;
    if setting && u > 0.0 {
        let (lo, hi) = ft.set_temp_c;
        let mut f_set = trapezoid(w.temp_c, lo - 5.0, lo, hi, hi + 5.0);
        if ft.abortion_tmax_c.is_some_and(|x| w.tmax_c > x) {
            f_set = 0.0;
        }
        if ft.abortion_night_c.is_some_and(|x| w.tmin_c > x) {
            f_set = 0.0;
        }
        let trophic = (1.0 - load).clamp(0.0, 1.0);
        let n_new = ft.afruitpot * u * ft.nbinflo * c.density * trophic * f_set * (1.0 - flower_kill);
        if n_new > 0.0 {
            c.fruits_set += n_new;
            let step = dur / ft.nboite.max(1) as f32;
            match c.fruits.last_mut() {
                Some(f) if f.age < step => {
                    f.mass = (f.mass * f.n) / (f.n + n_new);
                    f.n += n_new;
                }
                _ => c.fruits.push(FruitCohort { set_day: day, age: 0.0, n: n_new, mass: 0.0 }),
            }
        }
    }
}

// ----------------------------------------------------------------------
// Queries and drawing data (exported to the front end)
// ----------------------------------------------------------------------

/// Stage of a crop for the display, coded BBCH (Meier 2001: principal stage
/// x 10 + secondary stage). STICS stages are not BBCH stages: this is the
/// game's translation table (conception §3.1), the same for every species:
/// emergence 09, leaves 10-19 to full cover 39, harvested organ 41-49 (root,
/// tuber, bulb, head) or flowering 60-69, fruits 71-79, ripe 89, bolting 51.
pub fn bbch(c: &CropState, t: &CropTraits) -> u8 {
    if c.emergence_day.is_none() {
        return ((c.germ_sum / t.germination.gdd.max(1.0)) * 8.0).clamp(0.0, 8.0) as u8;
    }
    if c.bolt_day.is_some() {
        return if c.flo_day.is_some() { 65 } else { 51 };
    }
    if let Some(_m) = c.mat_day {
        return if t.fruits.is_some() || t.harvest.organ == HarvestOrgan::Pod { 89 } else { 49 };
    }
    if c.drp_day.is_some() {
        let p = (c.dev_after_drp / t.stdrpmat.max(1.0)).clamp(0.0, 0.99);
        return match t.harvest.organ {
            HarvestOrgan::Fruit | HarvestOrgan::Pod => 71 + (p * 9.0) as u8,
            _ => 41 + (p * 8.0) as u8,
        };
    }
    if c.flo_day.is_some() {
        return 65;
    }
    let f = (c.dev / t.stlevlax.max(1.0)).clamp(0.0, 1.0);
    if f < 1.0 {
        10 + (f * 9.0) as u8
    } else {
        39
    }
}

/// One plant of a bed for the renderer.
#[derive(Clone, Copy, Debug, Default)]
pub struct PlantInstance {
    /// Position in the bed (m, bed centred on the origin, x across).
    pub x: f32,
    pub z: f32,
    /// Height (m) and ground radius (m) of this plant.
    pub height_m: f32,
    pub radius_m: f32,
    /// Rotation about the vertical (rad).
    pub yaw: f32,
    /// Development 0..1 (to full cover) and senescence 0..1.
    pub dev: f32,
    pub senescence: f32,
    /// Frost damage 0..1.
    pub frost: f32,
    /// Bolting stalk height (m), 0 if none.
    pub stalk_m: f32,
    /// Flowering 0..1.
    pub flowering: f32,
    /// Twining on a stake.
    pub twining: bool,
}

/// One fruit or storage organ for the renderer.
#[derive(Clone, Copy, Debug, Default)]
pub struct ProduceInstance {
    /// Position (m), relative to the bed centre; `y` < 0 underground.
    pub pos: [f32; 3],
    /// Length and diameter (m).
    pub length_m: f32,
    pub diameter_m: f32,
    /// Maturity 0..1 (colour ramp).
    pub maturity: f32,
    pub color: [f32; 3],
    /// Tilt about the horizontal axes (rad) and yaw.
    pub tilt: f32,
    pub yaw: f32,
    pub underground: bool,
}

/// Plants of the bed in place (up to `max`).
pub fn plant_instances(bed: &BedState, seed: u64, max: usize) -> Vec<PlantInstance> {
    let (Some(c), Some(spec)) = (bed.crop.as_ref(), bed.spec.as_ref()) else { return Vec::new() };
    let t = &spec.traits;
    let spacing = (1.0 / c.density.max(0.05)).sqrt();
    let nx = ((BED_WIDTH_M / spacing).floor() as usize).max(1);
    let nz = ((BED_LENGTH_M / spacing).floor() as usize).max(1);
    let emerged = c.emergence_day.is_some();
    let f_lax = (c.dev / t.stlevlax.max(1.0)).clamp(0.0, 1.0);
    let sen = if c.mat_day.is_some() { (c.dev_after_drp / t.stdrpmat.max(1.0) - 1.0).clamp(0.0, 1.0) } else { 0.0 };
    let stalk = match (t.bolting.as_ref(), c.bolt_day) {
        (Some(b), Some(_)) => b.stalk_height_m * smooth(c.bolt_sum / b.to_flower_gdd.max(1.0)),
        _ => 0.0,
    };
    let flowering = if c.flo_day.is_some() && c.mat_day.is_none() { 1.0 } else { 0.0 };
    let r_full = 0.5 * spacing * t.cover_max.sqrt().max(0.3);
    let mut out = Vec::new();
    let key = species_key(&c.species) ^ c.sow_day;
    for iz in 0..nz {
        for ix in 0..nx {
            if out.len() >= max {
                return out;
            }
            let k = (iz * nx + ix) as u64;
            let h = rng::hash(seed, S_PLANT, key, k);
            let jx = rng::unit(h) - 0.5;
            let jz = rng::unit(rng::mix(h)) - 0.5;
            let size = 0.85 + 0.3 * rng::unit(rng::mix(h ^ 0x51));
            let x = -0.5 * BED_WIDTH_M + spacing * (ix as f32 + 0.5) + 0.15 * spacing * jx;
            let z = -0.5 * BED_LENGTH_M + spacing * (iz as f32 + 0.5) + 0.15 * spacing * jz;
            if !emerged {
                continue;
            }
            out.push(PlantInstance {
                x,
                z,
                height_m: c.height_m * size,
                radius_m: r_full * smooth(f_lax).max(0.08) * size,
                yaw: rng::unit(rng::mix(h ^ 0x77)) * std::f32::consts::TAU,
                dev: f_lax,
                senescence: sen,
                frost: c.frost_loss,
                stalk_m: stalk * size,
                flowering,
                twining: c.twining || t.habit == CropHabit::Twining,
            });
        }
    }
    out
}

/// Fruits and storage organs of the bed in place, drawn from the state:
/// standing organ mass shared among the plants, fruits by cohort (maturity
/// = age / dureefruit), with a per-organ variation (stream `S_FRUIT`).
pub fn produce_instances(bed: &BedState, g: &Genome, seed: u64, plants: &[PlantInstance], max: usize) -> Vec<ProduceInstance> {
    let (Some(c), Some(spec)) = (bed.crop.as_ref(), bed.spec.as_ref()) else { return Vec::new() };
    let t = &spec.traits;
    let p = &g.produce;
    if plants.is_empty() || p.is_neutral() {
        return Vec::new();
    }
    let mut out = Vec::new();
    let key = species_key(&c.species) ^ c.sow_day.rotate_left(17);
    let (len_full, dia_full) = (0.01 * p.size_cm.0, 0.01 * p.size_cm.1);
    let organ = t.harvest.organ;
    if let Some(ft) = t.fruits.as_ref() {
        // Fruits per plant of each cohort (a bed of 2.9 m2).
        let dur = ft.dureefruit_gdd.max(1.0);
        for (ci, f) in c.fruits.iter().enumerate() {
            let per_plant = f.n / c.density.max(1e-3);
            let whole = per_plant.floor() as usize + (rng::unit(rng::hash(seed, S_FRUIT, key, ci as u64)) < per_plant.fract()) as usize;
            let m = (f.age / dur).clamp(0.0, 1.0);
            let scale = (f.mass / ft.mass_g.max(1e-3)).clamp(0.02, 1.0).dpowf(1.0 / 3.0);
            let n_coh = c.fruits.len().max(1) as f32;
            for (pi, pl) in plants.iter().enumerate() {
                // One truss (cluster) per cohort and plant: on a staked or
                // climbing stem the oldest trusses are the lowest (they
                // develop upwards); on a bush the fruits hang under the
                // leaves near the base; a trailing plant lays them on the
                // ground along its runners.
                let ht = rng::hash(seed, S_FRUIT, key ^ ((ci as u64) << 32), pi as u64);
                for k in 0..whole.min(12) {
                    // At most six fruits per truss; a cohort spans several
                    // trusses one above the other, at alternate sides.
                    let tr = (k / 6) as f32;
                    let truss_a = (ci as f32 * 2.0 + tr) * 2.4 + rng::unit(ht) * 0.6;
                    let truss_y = pl.height_m * (0.15 + 0.65 * (ci as f32 + tr * 0.5) / (n_coh + 0.5)).min(0.85 * pl.height_m.max(0.1));
                    if out.len() >= max {
                        return out;
                    }
                    let h = rng::hash(seed, S_FRUIT, key ^ ((ci as u64) << 32), (pi * 16 + k) as u64);
                    let (a, rr, y) = match t.habit {
                        CropHabit::Trailing => (rng::unit(h) * std::f32::consts::TAU, pl.radius_m * (0.35 + 0.55 * rng::unit(rng::mix(h))), 0.5 * dia_full * scale),
                        CropHabit::Bush => (rng::unit(h) * std::f32::consts::TAU, pl.radius_m * (0.15 + 0.35 * rng::unit(rng::mix(h))), (0.5 * dia_full * scale).max(0.15 * pl.height_m)),
                        _ => {
                            // A hanging truss: the fruits around a point 8-14 cm
                            // from the stem, the lower ones further down.
                            let j = rng::unit(rng::mix(h)) - 0.5;
                            let kk = (k % 6) as f32;
                            (truss_a + 0.6 * j, 0.08 + 0.06 * rng::unit(rng::mix(h ^ 7)), truss_y - 0.035 * kk - 0.03 * rng::unit(rng::mix(h ^ 11)))
                        }
                    };
                    let v = 0.9 + 0.2 * rng::unit(rng::mix(h ^ 3));
                    out.push(ProduceInstance {
                        pos: [pl.x + rr * a.dcos(), y.max(0.5 * dia_full * scale), pl.z + rr * a.dsin()],
                        length_m: len_full * scale * v,
                        diameter_m: dia_full * scale * v,
                        maturity: m,
                        color: p.colour_at(m),
                        tilt: 0.3 * (rng::unit(rng::mix(h ^ 5)) - 0.5),
                        yaw: a,
                        underground: false,
                    });
                }
            }
        }
        return out;
    }
    // A storage organ (root, tuber, bulb, head, shank, pods): its standing
    // mass relative to a full-size organ gives its size.
    let mass_per_plant = c.organ / c.density.max(1e-3);
    if mass_per_plant <= 0.0 && organ != HarvestOrgan::Leaves {
        return out;
    }
    let n_per = p.per_plant.max(1.0);
    // Full-size mass of one organ: a solid of the drawn size at the
    // density of water (drawing only).
    let full_g = 1.0e6 * std::f32::consts::FRAC_PI_6 * len_full * dia_full * dia_full;
    let ripe = c.mat_day.is_some();
    for (pi, pl) in plants.iter().enumerate() {
        for k in 0..(n_per as usize).min(20) {
            if out.len() >= max {
                return out;
            }
            let h = rng::hash(seed, S_FRUIT, key, (pi * 32 + k) as u64);
            // Unequal tubers (sizes drawn; no published distribution).
            let share = if n_per > 1.0 { 0.4 + 1.2 * rng::unit(h) } else { 1.0 };
            let m_one = mass_per_plant / n_per * share;
            let scale = (m_one / full_g.max(1e-3)).clamp(0.0, 1.6).dpowf(1.0 / 3.0);
            if scale < 0.05 {
                continue;
            }
            let a = rng::unit(rng::mix(h)) * std::f32::consts::TAU;
            let (pos, underground) = match organ {
                HarvestOrgan::Tuber => {
                    let r = 0.05 + 0.2 * rng::unit(rng::mix(h ^ 1));
                    ([pl.x + r * a.dcos(), -(0.06 + 0.14 * rng::unit(rng::mix(h ^ 2))), pl.z + r * a.dsin()], true)
                }
                HarvestOrgan::Root => ([pl.x, -0.5 * len_full * scale + 0.01, pl.z], true),
                HarvestOrgan::Bulb => ([pl.x, 0.2 * dia_full * scale, pl.z], false),
                HarvestOrgan::Shank => ([pl.x, 0.5 * len_full * scale, pl.z], false),
                _ => ([pl.x, 0.5 * dia_full * scale, pl.z], false),
            };
            let m = if ripe { 1.0 } else { (c.dev_after_drp / t.stdrpmat.max(1.0)).clamp(0.0, 1.0) };
            out.push(ProduceInstance {
                pos,
                length_m: len_full * scale,
                diameter_m: dia_full * scale,
                maturity: m,
                color: p.colour_at(m),
                tilt: if organ == HarvestOrgan::Tuber { 1.2 * (rng::unit(rng::mix(h ^ 4)) - 0.5) } else { 0.0 },
                yaw: a,
                underground: underground || p.underground,
            });
        }
    }
    out
}

/// Root nodules per plant to draw (legumes): the share of the potential
/// fixation reached today, times a drawing count.
pub fn nodules_per_plant(bed: &BedState) -> u32 {
    let (Some(c), Some(spec)) = (bed.crop.as_ref(), bed.spec.as_ref()) else { return 0 };
    let Some(fx) = spec.traits.nitrogen.fixation.as_ref() else { return 0 };
    let prop = trapezoid(c.dev, fx.start_gdd, fx.start_gdd + 0.25 * (fx.end_gdd - fx.start_gdd), fx.end_gdd - 0.1 * (fx.end_gdd - fx.start_gdd), fx.end_gdd);
    (prop * 24.0).round() as u32
}

/// Days from sowing to emergence at a constant soil temperature `t`
/// (protocol of Harrington's table), through the same germination sum as
/// the bed. `None` if it never emerges within 400 days.
pub fn emergence_days_at(traits: &CropTraits, t: f32) -> Option<u32> {
    let g = &traits.germination;
    let mut sum = 0.0;
    for d in 1..=400u32 {
        if t > g.tmin_c && t < g.tmax_c {
            sum += t.min(g.topt_c) - g.tmin_c;
        }
        if sum >= g.gdd {
            return Some(d);
        }
    }
    None
}

// ----------------------------------------------------------------------
// The simulation of a bed
// ----------------------------------------------------------------------

impl crate::sim::Simulation {
    /// One day of a garden bed (called by `step_day` instead of the bud
    /// model when the genome has a `crop` block).
    pub(crate) fn bed_day(&mut self, year: u32, doy: u32, w: &Weather) {
        let lat = self.climate.params().latitude_deg;
        let photo = crate::climate::photoperiod_h(lat, doy);
        let civil = crate::climate::photoperiod_civil_h(lat, doy);
        let day = self.day;
        let Some(mut bed) = self.bed.take() else { return };
        // Default gardener: sow the genome's crop on its calendar day.
        if bed.auto && bed.crop.is_none() && bed.last_auto_sow_year != Some(year) {
            if let Some(spec) = CropSpec::of(&self.genome) {
                if doy + 1 == spec.traits.sowing_doy {
                    let tr = spec.traits.transplant;
                    bed.sow(spec, day, 0.0, tr, &mut self.soil);
                    bed.last_auto_sow_year = Some(year);
                }
            }
        }
        let wf = bed.step(&mut self.soil, w, day, photo, civil);
        self.water_factor = wf;
        self.bed = Some(bed);
        self.leaf_version += 1;
        self.flower_version += 1;
    }

    /// Apply a logged gardener action (`pruning::apply_due_events`).
    pub(crate) fn apply_garden(&mut self, a: GardenAction) {
        let day = self.day;
        let Some(bed) = self.bed.as_mut() else { return };
        match a {
            GardenAction::Sow { species, density, transplant } => {
                let g = if species == 0 { Some(self.genome.clone()) } else { Genome::registry().iter().find(|g| species_key(&g.id) == species).cloned() };
                if let Some(spec) = g.as_ref().and_then(CropSpec::of) {
                    bed.sow(spec, day, density, transplant, &mut self.soil);
                }
            }
            GardenAction::Harvest => bed.harvest(day, &mut self.soil),
            GardenAction::Clear => bed.finish(CropEnd::Cleared, day, &mut self.soil),
            GardenAction::Water(mm) => bed.water_today += mm.max(0.0),
            GardenAction::Mulch(c) => bed.soil.mulch = c.clamp(0.0, 1.0),
            GardenAction::Stake(b) => bed.staked = b,
            GardenAction::Auto(b) => bed.auto = b,
        }
        self.leaf_version += 1;
    }

    /// Do a gardener action now and log it (a new action after rewinding
    /// drops the later events, as a cut does).
    pub fn garden(&mut self, a: GardenAction) -> bool {
        if self.bed.is_none() {
            return false;
        }
        self.apply_garden(a);
        self.prune.log.truncate(self.prune.cursor);
        self.prune.log.push(crate::pruning::LogEvent { day: self.day, action: crate::pruning::Action::Garden(a) });
        self.prune.cursor = self.prune.log.len();
        true
    }

    /// Sow (or plant) a species by id on this bed (`None` = own species).
    pub fn sow(&mut self, species: Option<&str>, density: f32, transplant: bool) -> bool {
        let key = match species {
            None => 0,
            Some(id) if id == self.genome.id => 0,
            Some(id) => match Genome::find(id).filter(|g| g.crop.is_some()) {
                Some(g) => species_key(&g.id),
                None => return false,
            },
        };
        self.garden(GardenAction::Sow { species: key, density, transplant })
    }

    /// The garden bed, if this simulation is one.
    pub fn bed(&self) -> Option<&BedState> {
        self.bed.as_ref()
    }

    /// BBCH-coded stage of the crop in place (see [`bbch`]), `None` if the
    /// bed is empty or not a bed.
    pub fn crop_bbch(&self) -> Option<u8> {
        let b = self.bed.as_ref()?;
        Some(bbch(b.crop.as_ref()?, &b.spec.as_ref()?.traits))
    }

    /// Plants of the bed for the renderer (at most `max`).
    pub fn bed_plants(&self, max: usize) -> Vec<PlantInstance> {
        self.bed.as_ref().map_or_else(Vec::new, |b| plant_instances(b, self.seed, max))
    }

    /// Fruits and storage organs of the bed for the renderer.
    pub fn bed_produce(&self, max: usize) -> Vec<ProduceInstance> {
        let Some(b) = self.bed.as_ref() else { return Vec::new() };
        let plants = plant_instances(b, self.seed, 400);
        // The crop in place may be another species (rotation).
        let g = match b.crop.as_ref() {
            Some(c) if c.species != self.genome.id => Genome::by_id(&c.species).unwrap_or_else(|| self.genome.clone()),
            _ => self.genome.clone(),
        };
        produce_instances(b, &g, self.seed, &plants, max)
    }

    /// Soil temperature per layer of a bed (degC; empty for a tree).
    pub fn soil_temperatures(&self) -> Vec<f32> {
        self.bed.as_ref().map_or_else(Vec::new, |b| b.soil.tsol.clone())
    }

    /// Mineral nitrogen per layer of a bed (kg N/ha; empty for a tree).
    pub fn soil_mineral_n(&self) -> Vec<f32> {
        self.bed.as_ref().map_or_else(Vec::new, |b| b.soil.n_min.clone())
    }

    /// Mineral nitrogen of a bed over 0..`depth_m` (kg N/ha; 0 for a tree).
    pub fn soil_mineral_n_to(&self, depth_m: f32) -> f32 {
        self.bed.as_ref().map_or(0.0, |b| b.soil.n_rooted(&self.soil, depth_m))
    }

    /// Root-weighted soil pH factor of `ph` over the rooted layers (1 when
    /// the soil profile gives no pH).
    pub(crate) fn rooted_ph_factor(&self, ph: &SoilPhTraits) -> f32 {
        let (mut num, mut den) = (0.0, 0.0);
        for l in &self.soil.layers {
            if l.root_len <= 0.0 {
                continue;
            }
            if let Some(v) = self.soil.profile.horizon_at(0.5 * (l.top + l.bottom)).ph {
                num += l.root_len * ph.factor(v);
                den += l.root_len;
            }
        }
        if den > 0.0 {
            num / den
        } else {
            1.0
        }
    }
}
