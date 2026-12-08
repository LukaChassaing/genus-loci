//! Heredity of the laboratory: additive genetic values, crossing and
//! segregation (quantitative genetics, infinitesimal model).
//!
//! Each heritable *axis* (earliness, vigour, fruit, bloom; `data/heredity.ron`)
//! carries an additive genetic value `z`, in additive standard deviations.
//! A genome trait mapped to an axis becomes
//! `species value × (1 + sign × z × cv_a)`, `z` clamped to `±max_sigma`.
//! Two other kinds of axes: **additive** ones (`additive > 0`: the trait is
//! shifted by `sign × z × additive`, in its own unit, e.g. a frost threshold
//! in degC) and **colour** ones (`colour`: the colour moves toward a target
//! colour, a share `per_sd` of the way per additive SD).
//! The axis → field mapping is data; the code only knows how to reach a few
//! fields of [`Genome`] by path (no species-specific code).
//!
//! Axes are only ever **appended** to `data/heredity.ron`: the draws of an
//! axis depend on its index, so an existing plant keeps its values.
//!
//! Infinitesimal model (Fisher 1918; Falconer & Mackay 1996; Barton,
//! Etheridge & Véber 2017): the offspring of A × B has
//! `z = (z_A + z_B) / 2 + N(0, 1/2)` (segregation variance `V_A / 2` in a
//! non-inbred population); an individual drawn from the population has
//! `z ~ N(0, 1)`. A garden bed is a population of `n` plants simulated as one
//! canopy: its value is the mean of `n` individuals, so the draws are divided
//! by `n` (variance `1/n`, `1/(2n)`), never the value of a single plant.

use crate::genome::Genome;
use crate::rng;
use serde::Deserialize;
use std::collections::BTreeMap;
use std::sync::OnceLock;

/// RON source of the heredity table (`data/heredity.ron`).
pub const HEREDITY_RON: &str = include_str!("../../../data/heredity.ron");

/// One heritable axis.
#[derive(Clone, Debug, Deserialize)]
pub struct HeredityAxis {
    pub id: String,
    pub label_fr: String,
    /// Additive genetic coefficient of variation of the mapped traits.
    pub cv_a: f32,
    /// Where `cv_a` comes from (shown in the game's help).
    pub source: String,
    /// Genome fields `(path, sign)`: +1 the trait grows with `z`, -1 it shrinks.
    pub fields: Vec<(String, f32)>,
    /// Family of traits in the game's gene tree (« Fruits », « Rythme »…).
    #[serde(default)]
    pub rameau: String,
    /// Open from the start of a game (otherwise found, then opened).
    #[serde(default)]
    pub ouvert: bool,
    /// Words for `z > 0` and `z < 0` (« plus précoce », « plus tardive »).
    #[serde(default)]
    pub plus_fr: String,
    #[serde(default)]
    pub moins_fr: String,
    /// 0: multiplicative axis; > 0: additive shift per additive SD, in the
    /// unit of the fields (all fields of the axis share it).
    #[serde(default)]
    pub additive: f32,
    /// Colour axis (the fields are colours).
    #[serde(default)]
    pub colour: Option<ColourShift>,
}

/// A colour axis: `z > 0` moves the colour toward `plus`, `z < 0` toward
/// `minus`, a share `per_sd` of the way per additive SD (capped at 1).
#[derive(Clone, Debug, Deserialize)]
pub struct ColourShift {
    pub plus: [f32; 3],
    pub minus: [f32; 3],
    pub per_sd: f32,
}

/// The heredity table.
#[derive(Clone, Debug, Deserialize)]
pub struct Heredity {
    /// Bound on |z| (provisional game bound, see the data file).
    pub max_sigma: f32,
    /// Shift of one genome edit on its axis, in additive standard deviations
    /// (game value, see the data file).
    #[serde(default = "default_edit_step")]
    pub edit_step: f32,
    pub axes: Vec<HeredityAxis>,
}

fn default_edit_step() -> f32 {
    1.0
}

/// Additive genetic values by axis id (missing axis = 0, the species mean).
pub type Breeding = BTreeMap<String, f32>;

impl Heredity {
    /// The embedded table (parsed once).
    pub fn get() -> &'static Heredity {
        static H: OnceLock<Heredity> = OnceLock::new();
        H.get_or_init(|| ron::from_str(HEREDITY_RON).expect("data/heredity.ron"))
    }

    /// Axes that change at least one trait of this genome.
    pub fn axes_for(&self, g: &Genome) -> Vec<&HeredityAxis> {
        let mut probe = g.clone();
        self.axes
            .iter()
            .filter(|a| {
                a.fields.iter().any(|(p, _)| {
                    if a.colour.is_some() {
                        colour_relevant(&probe, p)
                    } else {
                        // A multiplicative trait at zero (block unused by this species) is not heritable here.
                        field_mut(&mut probe, p).is_some_and(|f| a.additive > 0.0 || *f != 0.0)
                    }
                })
            })
            .collect()
    }

    /// The genome expressed with these genetic values. All-zero values give
    /// back the genome unchanged (bit for bit).
    pub fn express(&self, g: &Genome, z: &Breeding) -> Genome {
        let mut out = g.clone();
        for axis in &self.axes {
            let v = z.get(&axis.id).copied().unwrap_or(0.0).clamp(-self.max_sigma, self.max_sigma);
            if v == 0.0 {
                continue;
            }
            for (path, sign) in &axis.fields {
                let s = sign * v;
                if let Some(c) = &axis.colour {
                    shift_colour(&mut out, path, c, s);
                } else if let Some(f) = field_mut(&mut out, path) {
                    if axis.additive > 0.0 {
                        *f += s * axis.additive;
                    } else if *f != 0.0 {
                        *f *= (1.0 + s * axis.cv_a).max(0.05);
                    }
                }
            }
        }
        out.reproduction.fruit_set = out.reproduction.fruit_set.min(g.reproduction.fruit_set.max(1.0));
        out.tolerances.drought = out.tolerances.drought.clamp(0.0, 1.0);
        if let Some(c) = out.crop.as_mut() {
            c.depletion_p = c.depletion_p.clamp(0.05, 0.95);
        }
        out
    }

    /// Values of `n` plants drawn from the population (stock seed), averaged.
    pub fn sample(&self, seed: u64, n: u32) -> Breeding {
        let s = 1.0 / (n.max(1) as f32).sqrt();
        self.axes.iter().enumerate().map(|(i, a)| (a.id.clone(), self.bound(s * rng::normal(rng::hash(seed, rng::S_HEREDITY, 0, i as u64))))).collect()
    }

    /// Expected value of the offspring of A × B (midparent).
    pub fn midparent(&self, a: &Breeding, b: &Breeding) -> Breeding {
        self.axes.iter().map(|x| (x.id.clone(), 0.5 * (a.get(&x.id).copied().unwrap_or(0.0) + b.get(&x.id).copied().unwrap_or(0.0)))).collect()
    }

    /// Standard deviation of the offspring around the midparent, for `n` plants
    /// averaged (in additive standard deviations): `sqrt(1 / (2n))`.
    pub fn segregation_sd(n: u32) -> f32 {
        (0.5 / n.max(1) as f32).sqrt()
    }

    /// Values of `n` offspring of a cross whose midparent is `mid`, averaged.
    pub fn offspring(&self, mid: &Breeding, seed: u64, n: u32) -> Breeding {
        let s = Self::segregation_sd(n);
        self.axes
            .iter()
            .enumerate()
            .map(|(i, a)| {
                let m = mid.get(&a.id).copied().unwrap_or(0.0);
                (a.id.clone(), self.bound(m + s * rng::normal(rng::hash(seed, rng::S_HEREDITY, 1, i as u64))))
            })
            .collect()
    }

    /// Values after one targeted edit: `axis` moved by `edit_step` in the
    /// direction of `sign` (bounded by `max_sigma`); the other axes unchanged.
    /// Unknown axis: unchanged.
    pub fn edit(&self, z: &Breeding, axis: &str, sign: f32) -> Breeding {
        let mut out = z.clone();
        if self.axes.iter().any(|a| a.id == axis) {
            let v = out.get(axis).copied().unwrap_or(0.0) + sign.signum() * self.edit_step;
            out.insert(axis.to_string(), self.bound(v));
        }
        out
    }

    fn bound(&self, v: f32) -> f32 {
        v.clamp(-self.max_sigma, self.max_sigma)
    }
}

/// The numeric genome fields an axis may name. Unknown paths and absent
/// optional blocks give `None` (the axis then leaves the species alone).
///
/// A garden bed reads only its `crop` block (the tree blocks are inert there,
/// see `genome.rs`), a plant on the bud model only the tree blocks.
pub fn field_mut<'a>(g: &'a mut Genome, path: &str) -> Option<&'a mut f32> {
    if g.crop.is_some() != path.starts_with("crop.") {
        return None;
    }
    Some(match path {
        "tolerances.frost_c" => &mut g.tolerances.frost_c,
        "tolerances.drought" => &mut g.tolerances.drought,
        "reproduction.flower_frost_c" => &mut g.reproduction.flower_frost_c,
        "reproduction.fruit_ripening_days" => &mut g.reproduction.fruit_ripening_days,
        "crop.stdrpmat" => &mut g.crop.as_mut()?.stdrpmat,
        "crop.depletion_p" => &mut g.crop.as_mut()?.depletion_p,
        "crop.frost.tdebgel_c" => &mut g.crop.as_mut()?.frost.as_mut()?.tdebgel_c,
        "crop.frost.t10_c" => &mut g.crop.as_mut()?.frost.as_mut()?.t10_c,
        "crop.frost.t90_c" => &mut g.crop.as_mut()?.frost.as_mut()?.t90_c,
        "crop.frost.tletale_c" => &mut g.crop.as_mut()?.frost.as_mut()?.tletale_c,
        "phenology.gdd_budburst" => &mut g.phenology.gdd_budburst,
        "reproduction.bloom_gdd" => &mut g.reproduction.bloom_gdd,
        "reproduction.fruit_set" => &mut g.reproduction.fruit_set,
        "reproduction.fruit_mass_g" => &mut g.reproduction.fruit_mass_g,
        "reproduction.flower_density" => &mut g.reproduction.flower_density,
        "architecture.max_shoot_length_m" => &mut g.architecture.max_shoot_length_m,
        "crop.stlevflo" => &mut g.crop.as_mut()?.stlevflo,
        "crop.stlevdrp" => &mut g.crop.as_mut()?.stlevdrp,
        "crop.harvest.rue_equiv_g_m2_day" => &mut g.crop.as_mut()?.harvest.rue_equiv_g_m2_day,
        "crop.fruits.mass_g" => &mut g.crop.as_mut()?.fruits.as_mut()?.mass_g,
        _ => return None,
    })
}

/// Does this colour field exist and show on this genome? The tree fruit
/// colour (plants with fully shown fruits, not conifers), the produce colour
/// ramp (fruit crops).
fn colour_relevant(g: &Genome, path: &str) -> bool {
    match path {
        // Plants whose fruits are fully shown (`fruit_display` ~1: cherries, apples, berries, hips),
        // not the cones of a conifer nor the nutlets of a sage (0.6) or the acorns of an oak (0).
        "reproduction.fruit_color_ripe" => {
            g.crop.is_none() && g.reproduction.fruit_display >= 0.95 && g.category != crate::genome::SpeciesCategory::Conifer
        }
        // Beds: only fruit crops (tomato, squash…): the « fruit colour » of a lettuce means nothing.
        "produce.colour_ramp" => g.crop.as_ref().is_some_and(|c| c.fruits.is_some()) && !g.produce.colour_ramp.is_empty(),
        _ => false,
    }
}

fn mix(a: [f32; 3], b: [f32; 3], t: f32) -> [f32; 3] {
    [0, 1, 2].map(|k| a[k] + (b[k] - a[k]) * t)
}

/// Moves a colour field toward the axis target. On a produce ramp, each stop
/// moves in proportion to its maturity: the unripe (green) end stays, the
/// ripe end takes the new colour.
fn shift_colour(g: &mut Genome, path: &str, c: &ColourShift, s: f32) {
    if !colour_relevant(g, path) {
        return;
    }
    let target = if s > 0.0 { c.plus } else { c.minus };
    let t = (s.abs() * c.per_sd).min(1.0);
    match path {
        "reproduction.fruit_color_ripe" => g.reproduction.fruit_color_ripe = mix(g.reproduction.fruit_color_ripe, target, t),
        "produce.colour_ramp" => {
            for (m, col) in g.produce.colour_ramp.iter_mut() {
                *col = mix(*col, target, t * m.clamp(0.0, 1.0));
            }
        }
        _ => {}
    }
}
