//! Flowers described by the architecture (lot F3, docs/fleurs/conception.md §3).
//!
//! For a species whose `floral.inflorescence` is not `Cluster`, the blossom
//! cards of `Simulation::flower_mesh` are replaced by **instances**: one per
//! flower, bud or fruit, placed on the shoot system by the floral traits and
//! drawn by the front end (`godot/scripts/flower_mesh.gd`, one template per
//! species built from the same traits). The core only exports positions,
//! orientations, stages, sizes and colours; it builds no geometry.
//!
//! * **Where**: `TerminalOnCurrentShoot` puts an inflorescence at the end of
//!   the current year's shoots, the main axis included (the flowering stem
//!   of a sage); `LateralOnOldWood` puts short flowering shoots along wood
//!   at least `min_wood_age_years` old (the laterals of a rose's second-year
//!   cane), with the candidate rule of the blossom cards (light, radius).
//!   Which shoots flower is drawn once per shoot (`flower_density` is the
//!   probability), in the stream `S_FLORAL`.
//! * **How**: `Solitary` (one flower), `Corymb` (a flat-topped cluster on
//!   pedicels), `Raceme` and `Spike` (a spiral along the last
//!   `inflorescence_length_cm`), `Verticillaster` and `Panicle` (pairs of
//!   opposite cymes at `flowering_nodes` nodes, decussate from node to node:
//!   the false spike of the Lamiaceae). Prusinkiewicz & Lindenmayer 1990,
//!   *The Algorithmic Beauty of Plants* §3.3 (read in part) for the
//!   vocabulary of racemes and the acropetal sequence.
//! * **When**: each flower has its own stage. Along an inflorescence the
//!   opening is shifted by `flowering_sequence` over `sequence_span` of the
//!   flush (acropetal: the base first). Stage `-1..0` bud, `0..1` open
//!   (wilting over the last fifth), then a fruit for the flowers that set
//!   one (`fruit_set`, late frost), which swells, ripens and is taken or
//!   falls (`fruit_ripening_days`, `fruit_persistence_days`), or stays over
//!   winter (`fruit_overwinter`).
//! * **Colour**: the flower colour of the genome, varied per individual in
//!   OKLCH (Ottosson 2020, « A perceptual color space for image
//!   processing », bottosson.github.io/posts/oklab, cited, not re-read
//!   for this work: matrices as published there, round trip tested) by
//!   `color_jitter` (stream `S_COLOR`); frost-killed flowers brown.
//!
//! Calibration: the counts of inflorescences per shoot (one per bearing
//! shoot, one per ~30 cm of old wood) and the geometry spreads below are
//! estimated by eye (no source gives the number of flowers per rose bush).

use crate::fmath::DMath;
use crate::form::{FlowerPosition, FloweringSequence, Inflorescence};
use crate::growth::Node;
use crate::math::Vec3;
use crate::phenology::ReproStage;
use crate::rng::{self, S_COLOR, S_FLORAL};
use crate::sim::Simulation;

/// At most this many instances (flowers, buds and fruits) per plant: the
/// render budget (docs/fleurs/conception.md §5.1: ~400 full flowers at
/// LOD0, the rest far away and cheap).
pub const MAX_FLOWER_INSTANCES: usize = 2400;

/// Spacing (m) of the flowering laterals along bearing old wood.
const LATERAL_SPACING_M: f32 = 0.3;

/// What an instance shows.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum FlowerKind {
    /// A flower or a flower bud (see `stage`).
    Flower = 0,
    /// A fruit (rose hip, nutlets in their calyx; see `stage`).
    Fruit = 1,
}

/// One flower, bud or fruit, for the renderer.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct FlowerInstance {
    pub kind: FlowerKind,
    /// Attachment point (m, plant frame).
    pub pos: [f32; 3],
    /// Direction the flower faces (axis of the corolla, from the pedicel to
    /// the mouth); a fruit hangs along it.
    pub facing: [f32; 3],
    /// Direction of the bearing axis there (orients the upper lip of a
    /// zygomorphic flower towards the axis tip).
    pub axis: [f32; 3],
    /// Flower: `-1..0` bud (swelling), `0..1` open (wilting over the last
    /// fifth). Fruit: `0..1` swelling, `1..2` ripening.
    pub stage: f32,
    /// Flower diameter or corolla length, fruit diameter (m).
    pub size_m: f32,
    /// Main colour (petals, upper lip; fruit), sRGB 0..1.
    pub color: [f32; 3],
    /// Second colour (lower lip, centre; calyx of a fruit), sRGB 0..1.
    pub color2: [f32; 3],
}

/// sRGB 0..1 -> OKLab (Ottosson 2020).
fn srgb_to_oklab(c: [f32; 3]) -> [f32; 3] {
    let lin = c.map(|v| if v <= 0.04045 { v / 12.92 } else { ((v + 0.055) / 1.055).dpowf(2.4) });
    let [r, g, b] = lin;
    let l = 0.412_221_46 * r + 0.536_332_55 * g + 0.051_445_995 * b;
    let m = 0.211_903_5 * r + 0.680_699_5 * g + 0.107_396_96 * b;
    let s = 0.088_302_46 * r + 0.281_718_85 * g + 0.629_978_7 * b;
    let [l, m, s] = [l, m, s].map(|v| v.max(0.0).dpowf(1.0 / 3.0));
    [
        0.210_454_26 * l + 0.793_617_8 * m - 0.004_072_047 * s,
        1.977_998_5 * l - 2.428_592_2 * m + 0.450_593_7 * s,
        0.025_904_037 * l + 0.782_771_77 * m - 0.808_675_77 * s,
    ]
}

/// OKLab -> sRGB 0..1 (clamped).
fn oklab_to_srgb(lab: [f32; 3]) -> [f32; 3] {
    let [ll, a, b] = lab;
    let l = ll + 0.396_337_78 * a + 0.215_803_76 * b;
    let m = ll - 0.105_561_346 * a - 0.063_854_17 * b;
    let s = ll - 0.089_484_18 * a - 1.291_485_5 * b;
    let [l, m, s] = [l * l * l, m * m * m, s * s * s];
    let lin = [
        4.076_741_7 * l - 3.307_711_6 * m + 0.230_969_94 * s,
        -1.268_438 * l + 2.609_757_4 * m - 0.341_319_38 * s,
        -0.004_196_086_3 * l - 0.703_418_6 * m + 1.707_614_7 * s,
    ];
    lin.map(|v| {
        let v = v.clamp(0.0, 1.0);
        if v <= 0.003_130_8 {
            v * 12.92
        } else {
            1.055 * v.dpowf(1.0 / 2.4) - 0.055
        }
    })
}

/// `c` moved in OKLCH by (ΔL, relative ΔC, Δh in degrees).
pub fn oklch_shift(c: [f32; 3], d: [f32; 3]) -> [f32; 3] {
    let [l, a, b] = srgb_to_oklab(c);
    let ch = (a * a + b * b).sqrt();
    let h = b.datan2(a) + d[2].to_radians();
    let ch = (ch * (1.0 + d[1])).max(0.0);
    let (sh, chh) = h.dsin_cos();
    oklab_to_srgb([(l + d[0]).clamp(0.0, 1.0), ch * chh, ch * sh])
}

/// Interpolation of two sRGB colours in OKLCH (lightness, chroma, hue by
/// the shorter way): the maturation ramps of fruits (`crate::crop`).
pub fn mix_oklch(c0: [f32; 3], c1: [f32; 3], t: f32) -> [f32; 3] {
    let [l0, a0, b0] = srgb_to_oklab(c0);
    let [l1, a1, b1] = srgb_to_oklab(c1);
    let (ch0, ch1) = ((a0 * a0 + b0 * b0).sqrt(), (a1 * a1 + b1 * b1).sqrt());
    let (h0, h1) = (b0.datan2(a0), b1.datan2(a1));
    let mut dh = h1 - h0;
    let pi = std::f32::consts::PI;
    if dh > pi {
        dh -= 2.0 * pi;
    } else if dh < -pi {
        dh += 2.0 * pi;
    }
    // A grey end keeps the hue of the other end.
    let h = if ch0 < 1e-3 { h1 } else if ch1 < 1e-3 { h0 } else { h0 + dh * t };
    let l = l0 + (l1 - l0) * t;
    let ch = ch0 + (ch1 - ch0) * t;
    let (sh, chh) = h.dsin_cos();
    oklab_to_srgb([l.clamp(0.0, 1.0), ch * chh, ch * sh])
}

fn mix3(a: [f32; 3], b: [f32; 3], t: f32) -> [f32; 3] {
    [0, 1, 2].map(|k| a[k] + (b[k] - a[k]) * t)
}

/// One inflorescence before its flowers are stamped.
struct Inflo {
    /// Base and tip of the flowering part.
    base: Vec3,
    tip: Vec3,
    key: u64,
    /// Id of the bearing shoot.
    node: u32,
}

impl Simulation {
    /// The flowers are placed by the architecture (`floral.inflorescence`
    /// is not `Cluster`): draw [`Simulation::flower_instances`] instead of
    /// the blossom cards of [`Simulation::flower_mesh`].
    pub fn floral_architectural(&self) -> bool {
        self.genome.floral.architectural()
    }

    /// This individual's colour shift in OKLCH (ΔL, ΔC, Δh), drawn once from
    /// the seed (`S_COLOR`) and scaled by `floral.color_jitter`.
    pub fn flower_color_shift(&self) -> [f32; 3] {
        let j = self.genome.floral.color_jitter;
        let n = |k: u64| rng::normal(rng::hash(self.seed, S_COLOR, k, 0)).clamp(-2.0, 2.0);
        [j[0] * n(1), j[1] * n(2), j[2] * n(3)]
    }

    /// Main and second flower colours of this individual (OKLCH variation).
    pub fn flower_colors(&self) -> ([f32; 3], [f32; 3]) {
        let f = &self.genome.floral;
        let c1 = self.genome.reproduction.flower_color;
        let c2 = f.flower_color_secondary.unwrap_or(c1);
        let d = self.flower_color_shift();
        if d == [0.0; 3] {
            return (c1, c2);
        }
        (oklch_shift(c1, d), oklch_shift(c2, d))
    }

    /// Bearing shoots and where their inflorescence sits.
    fn inflorescences(&self) -> Vec<Inflo> {
        let g = &self.genome;
        let (f, r) = (&g.floral, &g.reproduction);
        let nodes = &self.shoots.nodes;
        let ext = self.shoots.ext;
        let year = self.year();
        let branch_light = |n: &Node| if n.leaf_n > 0.0 { n.leaf_q / n.leaf_n } else { n.light };
        let draw = |id: u32, k: u64| rng::unit(rng::hash(self.seed, S_FLORAL, id as u64, (year as u64) << 8 | k));
        let mut out = Vec::new();
        let len_inf = (f.inflorescence_length_cm * 0.01).max(0.0);
        match f.flower_position {
            FlowerPosition::TerminalOnCurrentShoot => {
                let mut has_child = vec![false; nodes.len()];
                for n in nodes.iter().skip(1) {
                    if n.terminal {
                        has_child[n.parent as usize] = true;
                    }
                }
                for (i, n) in nodes.iter().enumerate().skip(1) {
                    // A determinate leafy shoot (a rosette leaf: no bud at
                    // all) carries no flower.
                    if n.is_snag() || !n.leafy || has_child[i] || branch_light(n) < r.min_light || (!n.term_bud && n.lat_buds == 0) {
                        continue;
                    }
                    let tip = n.end(ext);
                    let len = (tip - n.start).length();
                    if len < 0.02 || draw(n.id, 0) >= r.flower_density.min(1.0) {
                        continue;
                    }
                    // Flowering part: the last `inflorescence_length` of the
                    // shoot (at most 70 % of it); a short shoot carries a
                    // single flower or a compact cluster at its tip.
                    let l = if len_inf > 0.0 { len_inf.min(0.7 * len) } else { 0.0 };
                    let dir = n.dir;
                    out.push(Inflo { base: tip - dir * l, tip, key: rng::hash(self.seed, S_FLORAL, n.id as u64, 1), node: n.id });
                }
            }
            FlowerPosition::LateralOnOldWood => {
                let max_r = r.max_wood_radius_mm * 0.001;
                for n in nodes.iter().skip(1) {
                    if n.is_snag() || n.order == 0 && !g.habit.multi_stem() || branch_light(n) < r.min_light || n.radius() > max_r {
                        continue;
                    }
                    let wood_age = year.saturating_sub(n.birth_year) + (n.unit_years as u32).saturating_sub(1);
                    if wood_age < r.min_wood_age_years {
                        continue;
                    }
                    let tip = n.end(ext);
                    let len = (tip - n.start).length();
                    let count = ((r.flower_density * len / LATERAL_SPACING_M).round() as usize).clamp(1, 6);
                    for k in 0..count {
                        if draw(n.id, 10 + k as u64) >= r.flower_density.min(1.0) {
                            continue;
                        }
                        // A flowering lateral, turned out (away from the plant's
                        // axis, where the light is) and up.
                        let along = n.start + n.dir * (len * (0.2 + 0.8 * draw(n.id, 30 + k as u64)));
                        let az = std::f32::consts::TAU * draw(n.id, 50 + k as u64);
                        let u = n.dir.any_perpendicular();
                        let w = n.dir.cross(u);
                        let (s, c) = az.dsin_cos();
                        let side = u * c + w * s;
                        let outward = Vec3::new(along.x, 0.0, along.z).normalize_or(side);
                        let d = (side * 0.4 + outward * 0.6 + Vec3::Y * 0.7).normalize_or(Vec3::Y);
                        let shoot = 0.04 + 0.08 * draw(n.id, 70 + k as u64);
                        let tip = along + d * shoot;
                        out.push(Inflo { base: tip - d * len_inf.min(shoot * 0.8), tip, key: rng::hash(self.seed, S_FLORAL, n.id as u64, 100 + k as u64), node: n.id });
                    }
                }
            }
        }
        out
    }

    /// Shoots that end in an inflorescence this year (`TerminalOnCurrentShoot`
    /// species only): (id, length of the leafy part below the
    /// inflorescence). Empty for every tree.
    pub(crate) fn terminal_inflorescence_bases(&self) -> Vec<(u32, f32)> {
        let f = &self.genome.floral;
        if !f.architectural() || f.flower_position != FlowerPosition::TerminalOnCurrentShoot || !self.trunk_alive() || !self.repro.mature || self.repro.hold {
            return Vec::new();
        }
        let nodes = &self.shoots.nodes;
        self.inflorescences()
            .into_iter()
            .filter_map(|inf| {
                let i = self.shoots.index_of(inf.node)?;
                Some((inf.node, (inf.base - nodes[i].start).length()))
            })
            .collect()
    }

    /// Ids of the shoots that carry an inflorescence this year (the
    /// flowering shoots that die back on a chamaephyte, `crate::perennation`).
    pub(crate) fn flowering_shoot_ids(&self) -> Vec<u32> {
        if !self.genome.floral.architectural() || self.repro.flush == 0 {
            return Vec::new();
        }
        let mut ids: Vec<u32> = self.inflorescences().into_iter().map(|i| i.node).collect();
        ids.sort_unstable();
        ids.dedup();
        ids
    }

    /// Every flower, bud and fruit to draw today (empty for the blossom-card
    /// species, before first flowering, and once the plant is dead).
    pub fn flower_instances(&self) -> Vec<FlowerInstance> {
        let g = &self.genome;
        let (f, r) = (&g.floral, &g.reproduction);
        if !self.trunk_alive() {
            return Vec::new();
        }
        if !f.architectural() {
            return self.card_flower_instances();
        }
        let rp = &self.repro;
        let blooming = rp.stage == ReproStage::Blooming;
        let fruiting = rp.stage == ReproStage::Fruiting;
        let winter = rp.winter_fruit > 0.0;
        if !(blooming || fruiting || winter) || (r.flower_display <= 0.0 && r.fruit_display <= 0.0) {
            return Vec::new();
        }
        let inflo = self.inflorescences();
        if inflo.is_empty() {
            return Vec::new();
        }
        let per = match f.inflorescence {
            Inflorescence::Solitary => 1.0,
            Inflorescence::Corymb => f.flowers_per_node.max(1.0),
            _ => f.flowers_per_node.max(1.0) * f.flowering_nodes.max(1.0),
        };
        // Thin the inflorescences evenly if the plant would exceed the budget.
        let keep = (MAX_FLOWER_INSTANCES as f32 / (per * inflo.len() as f32)).min(1.0);
        let size = if f.flower_size_cm > 0.0 { f.flower_size_cm * 0.01 } else { r.flower_cluster_cm * 0.01 / 3.0 };
        let fruit_size = if f.fruit_size_cm > 0.0 { f.fruit_size_cm * 0.01 } else { r.fruit_cluster_cm * 0.01 / 3.0 };
        let (c1, c2) = self.flower_colors();
        const FROSTED: [f32; 3] = [0.48, 0.36, 0.24];
        let span = match f.flowering_sequence {
            FloweringSequence::Simultaneous => 0.0,
            _ => f.sequence_span.clamp(0.0, 0.9),
        };
        let life = 1.0 - span;
        let set = r.fruit_set * (1.0 - rp.frost_loss) * rp.crop;
        let ripe = rp.ripeness(r);
        let swell = rp.fruit_swell();
        let remaining = rp.fruit_remaining(r);
        let fcol = self.fruit_color();
        let calyx = f.calyx_color;
        let mut out = Vec::new();
        for inf in &inflo {
            let u = |s: u64| rng::unit(rng::mix(inf.key ^ s.wrapping_mul(0x9E37_79B9_7F4A_7C15)));
            if u(1) >= keep {
                continue;
            }
            let axis = (inf.tip - inf.base).normalize_or(Vec3::Y);
            let ax = if (inf.tip - inf.base).length() < 1e-4 { Vec3::Y } else { axis };
            let pu = ax.any_perpendicular();
            let pw = ax.cross(pu);
            // Flower slots: (position, facing, relative position 0 base..1 tip).
            let mut slots: Vec<(Vec3, Vec3, f32)> = Vec::new();
            let az0 = std::f32::consts::TAU * u(2);
            let around = |az: f32| {
                let (s, c) = az.dsin_cos();
                pu * c + pw * s
            };
            match f.inflorescence {
                Inflorescence::Cluster | Inflorescence::Solitary => {
                    let outward = Vec3::new(inf.tip.x, 0.0, inf.tip.z).normalize_or(ax);
                    slots.push((inf.tip, (ax * 0.6 + Vec3::Y * 0.3 + outward * 0.6).normalize_or(Vec3::Y), 0.0));
                }
                Inflorescence::Corymb => {
                    let n = (f.flowers_per_node * (1.0 + f.flowers_per_node_spread * (2.0 * u(3) - 1.0))).round().max(1.0) as usize;
                    let ped = f.pedicel_cm * 0.01;
                    for k in 0..n {
                        // Central flower first (it opens first), then a ring.
                        let rr = if k == 0 { 0.0 } else { ped * (0.6 + 0.4 * u(10 + k as u64)) };
                        let side = around(az0 + std::f32::consts::TAU * k as f32 / (n.max(2) - 1) as f32);
                        let p = inf.tip + side * rr * 0.8 + ax * ped * 0.3 * (1.0 - rr / ped.max(1e-3));
                        // Turned out, towards the light outside the bush.
                        let outward = Vec3::new(p.x, 0.0, p.z).normalize_or(side);
                        let face = (Vec3::Y * 0.5 + outward * 0.7 + ax * 0.3 + side * (0.4 * rr / ped.max(1e-3))).normalize_or(Vec3::Y);
                        slots.push((p, face, if k == 0 { 0.0 } else { 0.5 + 0.5 * u(40 + k as u64) }));
                    }
                }
                Inflorescence::Raceme | Inflorescence::Spike => {
                    let n = (f.flowers_per_node * f.flowering_nodes).round().max(1.0) as usize;
                    let ped = if f.inflorescence == Inflorescence::Raceme { f.pedicel_cm * 0.01 } else { 0.25 * size };
                    for k in 0..n {
                        let t = if n > 1 { k as f32 / (n - 1) as f32 } else { 1.0 };
                        let side = around(az0 + (137.5f32).to_radians() * k as f32);
                        let p = inf.base + (inf.tip - inf.base) * t + side * ped;
                        slots.push((p, (side + ax * 0.35).normalize_or(side), t));
                    }
                }
                Inflorescence::Verticillaster | Inflorescence::Panicle => {
                    let nn = f.flowering_nodes.round().max(1.0) as usize;
                    for j in 0..nn {
                        let t = if nn > 1 { j as f32 / (nn - 1) as f32 } else { 1.0 };
                        // Fewer flowers in the top whorls (the spike tapers).
                        let fpn = f.flowers_per_node * (1.0 + f.flowers_per_node_spread * (2.0 * u(200 + j as u64) - 1.0)) * (1.0 - 0.4 * t * t);
                        let n = (fpn.round().max(2.0) as usize).div_ceil(2) * 2;
                        let pos = inf.base + (inf.tip - inf.base) * t;
                        // Two opposite cymes, decussate from node to node.
                        let cyme_az = az0 + std::f32::consts::FRAC_PI_2 * j as f32;
                        for k in 0..n {
                            let side_of = (k % 2) as f32;
                            let in_cyme = (k / 2) as f32;
                            let fan = (n / 2) as f32;
                            let spread = if fan > 1.0 { (in_cyme / (fan - 1.0) - 0.5) * 1.6 } else { 0.0 };
                            let side = around(cyme_az + std::f32::consts::PI * side_of + spread);
                            let p = pos + side * (0.18 * size);
                            let face = (side + ax * 0.25).normalize_or(side);
                            slots.push((p, face, t));
                        }
                    }
                }
            }
            for (k, &(p, face, t)) in slots.iter().enumerate() {
                let fu = |s: u64| u(1000 + 37 * k as u64 + s);
                let onset = span
                    * match f.flowering_sequence {
                        FloweringSequence::Acropetal => t,
                        FloweringSequence::Basipetal => 1.0 - t,
                        FloweringSequence::Simultaneous => 0.0,
                    };
                let jit = 0.92 + 0.16 * fu(1);
                let sets = fu(2) < set;
                let frosted = fu(3) < rp.frost_loss;
                let v = 0.94 + 0.12 * fu(4);
                let shade = |c: [f32; 3]| c.map(|x| (x * v).min(1.0));
                if blooming && r.flower_display > 0.0 && fu(5) < rp.flush_scale {
                    let pg = (rp.bloom - onset) / life.max(0.05);
                    if pg < 1.0 {
                        let (a, b) = if frosted { (mix3(c1, FROSTED, 0.7), mix3(c2, FROSTED, 0.7)) } else { (shade(c1), shade(c2)) };
                        out.push(FlowerInstance {
                            kind: FlowerKind::Flower,
                            pos: p.to_array(),
                            facing: face.to_array(),
                            axis: ax.to_array(),
                            stage: pg.max(-1.0),
                            size_m: size * jit,
                            color: a,
                            color2: b,
                        });
                        continue;
                    }
                    // Past its own bloom: a young fruit if it set.
                    if sets && !frosted && r.fruit_display > 0.0 {
                        let young = ((pg - 1.0) * life * 0.5).clamp(0.05, 0.4);
                        out.push(self.fruit_instance(p, face, ax, young, fruit_size * jit, r.fruit_color_unripe, calyx));
                    }
                    continue;
                }
                if r.fruit_display <= 0.0 || !sets || frosted {
                    continue;
                }
                if fruiting && fu(6) < remaining {
                    out.push(self.fruit_instance(p, face, ax, swell + ripe, fruit_size * jit, shade(fcol), calyx));
                } else if winter && fu(6) < rp.winter_fruit / r.fruit_overwinter.max(1e-3) {
                    // Kept over winter: ripe, darker, wrinkling.
                    let c = mix3(r.fruit_color_ripe, [0.25, 0.08, 0.05], 0.25);
                    out.push(self.fruit_instance(p, face, ax, 2.0, fruit_size * jit * 0.92, shade(c), mix3(calyx, [0.30, 0.22, 0.14], 0.7)));
                }
            }
        }
        out
    }

    #[allow(clippy::too_many_arguments)]
    fn fruit_instance(&self, p: Vec3, face: Vec3, ax: Vec3, stage: f32, size: f32, c: [f32; 3], calyx: [f32; 3]) -> FlowerInstance {
        // A pendent fruit hangs, a held one keeps the flower's facing.
        let pend = self.genome.floral.fruit_pendent.clamp(0.0, 1.0);
        let hang = (face * (1.0 - pend) - Vec3::Y * (pend * 1.5)).normalize_or(-Vec3::Y);
        FlowerInstance { kind: FlowerKind::Fruit, pos: p.to_array(), facing: hang.to_array(), axis: ax.to_array(), stage, size_m: size, color: c, color2: calyx }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn oklch_round_trip_and_hue_shift() {
        let c = [0.85, 0.55, 0.65];
        let back = oklch_shift(c, [0.0, 0.0, 0.0]);
        for k in 0..3 {
            assert!((back[k] - c[k]).abs() < 2e-3, "{back:?}");
        }
        // A hue shift keeps the lightness about the same.
        let l0 = srgb_to_oklab(c)[0];
        let l1 = srgb_to_oklab(oklch_shift(c, [0.0, 0.0, 6.0]))[0];
        assert!((l0 - l1).abs() < 0.02);
    }
}
