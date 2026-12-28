//! Growth-form, perennation and floral trait blocks of the genome (arc
//! « fleurs, arbustes, arbrisseaux », docs/fleurs/conception.md §4).
//!
//! Three `#[serde(default)]` blocks of [`crate::Genome`]:
//! * [`HabitTraits`] (`habit`): several stems on one genet, basal renewal,
//!   suckers, layering, stems that are not self-supporting, opposite
//!   leaves, square stems, herbaceous stems without secondary growth;
//! * [`PerennationTraits`] (`perennation`): life cycle (polycarpic,
//!   monocarpic, annual), height of the renewal buds (winter dieback of the
//!   shoots of a chamaephyte, annual aerial part of a hemicryptophyte),
//!   rosette and bolting, lifespan of one stem;
//! * [`FloralTraits`] (`floral`): inflorescence, position of the flowers,
//!   opening flower by flower, flower and fruit shape and colours.
//!
//! Every default is **neutral**: it reproduces exactly the behaviour of the
//! engine before these blocks existed (a single-stemmed tree with blossom
//! cards), and the code they drive only runs when a value is not neutral
//! (`tests/tree_hashes.rs` proves the 22 trees unchanged bit for bit).
//! The blocks are generic: the same traits describe a rose, a sage, and,
//! later, a strawberry (rosette + stolons = `sucker_*`), a raspberry
//! (biennial canes = `stem_lifespan_years: 2` + `stems_die_after_fruiting`),
//! a currant (basitonic shrub) or an annual (`LifeCycle::Annual`).
//! No field names a species.

use serde::{Deserialize, Serialize};

/// Section of the stems (renderer only).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum StemSection {
    /// Round stems (default).
    #[default]
    Round,
    /// Square stems (Lamiaceae): the thin (herbaceous) axes are drawn with
    /// four sides.
    Square,
}

/// Growth form of the individual (genet) beyond the single-stemmed tree.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct HabitTraits {
    /// Living stems at most on the genet (1 = a tree, default). With more
    /// than 1, the shoots born on the collar are stems (order-0 axes) that
    /// compete for light in the same voxel grid, on one root system.
    pub max_stems: u8,
    /// Yearly probability, per free stem place, that a collar bud breaks
    /// without any cut (basitonic renewal, Barthélémy & Caraglio 2007).
    pub basal_shoot_rate: f32,
    /// Vigour of a basal shoot, as the boost of a released latent bud
    /// (same scale as `pruning.sprout_vigour` x 0.5: 1 = a normal shoot,
    /// 2-3 = the 2 m first-year shoots of a basitonic rose).
    pub basal_shoot_vigour: f32,
    /// Mean light (0..1) of the stems below which renewal is favoured:
    /// the rate doubles when the existing stems are shaded or aged.
    pub basal_renewal_light: f32,
    /// Yearly probability of a sucker (or underground stolon) shoot.
    pub sucker_rate: f32,
    /// Distance (m) from the collar at which a sucker comes up.
    pub sucker_distance_m: f32,
    /// Yearly probability, per metre of stem lying on the ground, that it
    /// roots and sends up a new stem of the same genet (layering).
    pub layering: f32,
    /// 1 = self-supporting stems (default). Below 1 a stem that grows
    /// longer than `self_support` x its critical buckling length (Greenhill,
    /// see `crate::stems`) arches over and goes on along the ground.
    pub self_support: f32,
    /// false: herbaceous stems, no rings, no thickening (default true).
    pub secondary_growth: bool,
    /// Stem section (renderer).
    pub stem_section: StemSection,
    /// Leaves (and lateral buds) per node: 1 = alternate (default); 2 =
    /// opposite, decussate when `architecture.phyllotaxis_deg` is 90.
    pub leaves_per_node: u8,
    /// Arch (deg) reached at the tip of a long new shoot of a shrub (cane):
    /// its segments turn progressively towards the horizontal. 0 = straight.
    pub cane_arch_deg: f32,
    /// Gravitropic set-point (deg from the vertical) of the stems of a
    /// multi-stemmed genet: the stems spread from the collar like a
    /// fountain. 0 = upright (default).
    pub stem_angle_deg: f32,
    /// Height (m) of the wire of a trellis or the top of a stake the stems
    /// of a non self-supporting plant are trained on (vegetable-garden arc,
    /// form H: grapevine on a Guyot trellis); 0 = no support (default).
    /// Read only when `self_support < 1`.
    #[serde(default, skip_serializing_if = "is_zero")]
    pub support_height_m: f32,
    /// The stolons of the suckers run on the ground surface (runners of a
    /// strawberry, form F) instead of under it (default `false`).
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub runners: bool,
}

fn is_zero(x: &f32) -> bool {
    *x == 0.0
}

impl Default for HabitTraits {
    fn default() -> Self {
        HabitTraits {
            max_stems: 1,
            basal_shoot_rate: 0.0,
            basal_shoot_vigour: 1.0,
            basal_renewal_light: 0.0,
            sucker_rate: 0.0,
            sucker_distance_m: 0.0,
            layering: 0.0,
            self_support: 1.0,
            secondary_growth: true,
            stem_section: StemSection::Round,
            leaves_per_node: 1,
            cane_arch_deg: 0.0,
            stem_angle_deg: 0.0,
            support_height_m: 0.0,
            runners: false,
        }
    }
}

impl HabitTraits {
    /// Every field at its neutral (tree) value.
    pub fn is_neutral(&self) -> bool {
        *self == HabitTraits::default()
    }
    /// Several stems on the genet (basitonic shrub, clump).
    pub fn multi_stem(&self) -> bool {
        self.max_stems > 1
    }
    /// Code of `crate::stems` has something to do.
    pub fn stems_active(&self) -> bool {
        self.multi_stem() || self.sucker_rate > 0.0 || self.layering > 0.0 || self.self_support < 1.0
    }
}

/// Life cycle of the genet.
#[derive(Clone, Copy, Debug, Default, PartialEq, Serialize, Deserialize)]
pub enum LifeCycle {
    /// Flowers year after year (trees, shrubs, perennials; default).
    #[default]
    Polycarpic,
    /// Flowers once, from `min_age_years` on (and after its cold
    /// requirement), then dies after fruiting (biennials such as clary).
    Monocarpic { min_age_years: f32 },
    /// Germinates, flowers and dies within the year.
    Annual,
}

/// Perennation: how the plant spends the bad season and renews itself
/// (Raunkiær 1934, via Info Flora and Pladias).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct PerennationTraits {
    pub life_cycle: LifeCycle,
    /// Height (m) of the renewal buds over winter. `None` = a tree or a
    /// shrub whose shoots all overwinter (default). `Some(h)`: at the end of
    /// the season, the current year's shoots above `h` die (chamaephyte:
    /// h = 0.02-0.3 m, a woody base remains); `Some(0.0)`: the whole aerial
    /// part dies and the stock sprouts again from its collar buds in spring
    /// (hemicryptophyte).
    pub perennating_bud_height_m: Option<f32>,
    /// Internode factor of the rosette before bolting (1 = no rosette,
    /// default; ~0.05 = leaves pressed to the ground).
    pub rosette_internode_factor: f32,
    /// Mean lifespan (years) of one stem of a multi-stemmed genet; past it
    /// the stem dies (stochastic, `crate::stems`). 0 = no age limit
    /// (default; stems die of shade and of the carbon balance only).
    pub stem_lifespan_years: f32,
    /// A stem dies after it has fruited (hapaxanthic stems: the floricanes
    /// of a raspberry, the flowering stems of a monocarpic rosette clone).
    pub stems_die_after_fruiting: bool,
}

impl Default for PerennationTraits {
    fn default() -> Self {
        PerennationTraits {
            life_cycle: LifeCycle::Polycarpic,
            perennating_bud_height_m: None,
            rosette_internode_factor: 1.0,
            stem_lifespan_years: 0.0,
            stems_die_after_fruiting: false,
        }
    }
}

impl PerennationTraits {
    /// Every field at its neutral (tree) value.
    pub fn is_neutral(&self) -> bool {
        *self == PerennationTraits::default()
    }
    /// The plant has a rosette stage (short internodes before bolting).
    pub fn rosette(&self) -> bool {
        self.rosette_internode_factor < 1.0
    }
    /// Code of `crate::perennation` has something to do.
    pub fn active(&self) -> bool {
        self.life_cycle != LifeCycle::Polycarpic || self.perennating_bud_height_m.is_some() || self.rosette() || self.stem_lifespan_years > 0.0 || self.stems_die_after_fruiting
    }
}

/// Arrangement of the flowers on the flowering axis.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum Inflorescence {
    /// Blossom cards spread along the bearing wood (the former renderer;
    /// default, every tree).
    #[default]
    Cluster,
    /// One flower at the end of the bearing shoot.
    Solitary,
    /// A flat-topped cluster of flowers on pedicels of unequal length.
    Corymb,
    /// Flowers on pedicels along the end of the axis.
    Raceme,
    /// Sessile flowers along the end of the axis.
    Spike,
    /// Whorls of two opposite cymes at each flowering node (Lamiaceae,
    /// « verticillastre »), stacked in a false spike.
    Verticillaster,
    /// Branched inflorescence (candelabra): verticillasters on the main
    /// axis and on a few side branches.
    Panicle,
}

/// Which shoots carry the flowers.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum FlowerPosition {
    /// Laterally, on wood at least `reproduction.min_wood_age_years` old,
    /// never on the stem (default, the former rule).
    #[default]
    LateralOnOldWood,
    /// At the end of the current year's shoots, the main axis included (a
    /// flowering stem).
    TerminalOnCurrentShoot,
}

/// Order of opening along an inflorescence.
/// In a bouquet of a blossom-card tree (`flowers_per_node` > 1) the
/// central flower stands for the tip: `Basipetal` opens it first (an apple's
/// king bloom), `Acropetal` the ring first.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum FloweringSequence {
    /// Every flower opens at the same time (default, the former rule).
    #[default]
    Simultaneous,
    /// From the base towards the tip (open raceme; ABOP §3.3).
    Acropetal,
    /// From the tip towards the base.
    Basipetal,
}

/// Floral symmetry (renderer template).
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum Symmetry {
    /// Radial: petals in a circle (Rosa; default).
    #[default]
    Actinomorphic,
    /// Bilateral, two-lipped corolla (Salvia).
    Zygomorphic,
}

/// Flowers described by the architecture (see `crate::floral`). Read only
/// when `inflorescence` is not `Cluster`.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(default)]
pub struct FloralTraits {
    pub inflorescence: Inflorescence,
    /// Flowers per flowering node (per verticillaster, both cymes; per
    /// corymb for a corymb). Also read by a blossom-card tree with flowers
    /// drawn in 3D: above 1, each blossom place is a bouquet of this many
    /// flowers (the cyme of an apple spur).
    pub flowers_per_node: f32,
    /// Relative spread of `flowers_per_node` between nodes (0..1).
    pub flowers_per_node_spread: f32,
    /// Flowering nodes of one inflorescence (verticillasters of a spike).
    pub flowering_nodes: f32,
    /// Length (cm) of the flowering part of the axis.
    pub inflorescence_length_cm: f32,
    pub flower_position: FlowerPosition,
    pub flowering_sequence: FloweringSequence,
    /// Days between the opening of the first and of the last flower of an
    /// inflorescence (sequence other than `Simultaneous`), as a share of
    /// the bloom: the flush lasts `bloom_duration_gdd`, one flower lasts
    /// `1 - sequence_span` of it.
    pub sequence_span: f32,
    /// Petals (actinomorphic) or corolla lobes.
    pub petal_count: u8,
    pub symmetry: Symmetry,
    /// Diameter (cm) of an actinomorphic flower, length of the corolla of a
    /// zygomorphic one. 0 = `reproduction.flower_cluster_cm / 3`.
    pub flower_size_cm: f32,
    /// Petal width / length.
    pub petal_width_ratio: f32,
    /// Notch at the petal tip, 0..1 (rose petals are emarginate).
    pub petal_notch: f32,
    /// Cupping of the petals, 0 (flat) .. 1 (bowl).
    pub petal_cup: f32,
    /// Upper lip length / lower lip length (zygomorphic).
    pub lip_ratio: f32,
    /// Sickle curvature of the upper lip (hood), 0..1.
    pub upper_lip_falcate: f32,
    /// Lobes of the lower lip.
    pub lower_lip_lobes: u8,
    /// Visibility of the stamens, 0..1 (the yellow crown of a rose).
    pub stamen_display: f32,
    /// Staminal lever (Salvia): pedagogical text and visit animation.
    pub staminal_lever: bool,
    /// Second colour: lower lip, or flower centre. `None` = the flower colour.
    pub flower_color_secondary: Option<[f32; 3]>,
    /// Colour of the anthers (renderer). `None` = yellow.
    pub anther_color: Option<[f32; 3]>,
    /// The corolla opens in the second colour and fades to the flower colour
    /// as the flower ages (renderer): 0 none, 1 the whole petal at opening
    /// (an apple: rose-pink, fading to white when fully open).
    pub petal_fade: f32,
    /// Length of an anther as a share of the flower diameter, drawn as a
    /// plump spindle (renderer); 0 = two thin crossed blades of 0.026.
    pub anther_size: f32,
    /// How far the stamens splay out (renderer): 1 spread over the petals
    /// (default), towards 0 an upright tuft at the centre.
    pub stamen_spread: f32,
    /// Stamens drawn per flower (renderer); 0 = the default (20).
    pub stamen_count: f32,
    /// Share of the petal length, from its base, in the second colour
    /// (renderer): the pale eye of a dog rose. 0 = a thin rim (default).
    pub petal_eye: f32,
    /// Variation between individuals in OKLCH: (ΔL, ΔC relative, Δh deg).
    pub color_jitter: [f32; 3],
    /// Coloured bracts, 0..1 and their colour.
    pub bract_display: f32,
    pub bract_color: [f32; 3],
    /// Calyx colour (also the colour of the persistent calyx in fruit).
    pub calyx_color: [f32; 3],
    /// Pedicel length (cm).
    pub pedicel_cm: f32,
    /// Fruit hanging (0 = held up, 1 = pendent).
    pub fruit_pendent: f32,
    /// Fruit diameter (cm). 0 = `reproduction.fruit_cluster_cm / 3`.
    pub fruit_size_cm: f32,
    /// Fruit length / diameter (oval hip ~1.4, bottle-shaped ~2).
    pub fruit_elongation: f32,
    /// Sepals kept on the ripe fruit, 0 (fallen) .. 1 (erect crown).
    pub sepals_on_fruit: f32,
}

impl Default for FloralTraits {
    fn default() -> Self {
        FloralTraits {
            inflorescence: Inflorescence::Cluster,
            flowers_per_node: 1.0,
            flowers_per_node_spread: 0.0,
            flowering_nodes: 1.0,
            inflorescence_length_cm: 0.0,
            flower_position: FlowerPosition::LateralOnOldWood,
            flowering_sequence: FloweringSequence::Simultaneous,
            sequence_span: 0.0,
            petal_count: 5,
            symmetry: Symmetry::Actinomorphic,
            flower_size_cm: 0.0,
            petal_width_ratio: 1.0,
            petal_notch: 0.0,
            petal_cup: 0.3,
            lip_ratio: 1.0,
            upper_lip_falcate: 0.0,
            lower_lip_lobes: 3,
            stamen_display: 0.0,
            staminal_lever: false,
            flower_color_secondary: None,
            anther_color: None,
            petal_fade: 0.0,
            anther_size: 0.0,
            stamen_spread: 1.0,
            stamen_count: 0.0,
            petal_eye: 0.0,
            color_jitter: [0.0, 0.0, 0.0],
            bract_display: 0.0,
            bract_color: [0.30, 0.42, 0.20],
            calyx_color: [0.28, 0.40, 0.18],
            pedicel_cm: 1.0,
            fruit_pendent: 0.0,
            fruit_size_cm: 0.0,
            fruit_elongation: 1.0,
            sepals_on_fruit: 0.0,
        }
    }
}

impl FloralTraits {
    /// Every field at its neutral value.
    pub fn is_neutral(&self) -> bool {
        *self == FloralTraits::default()
    }
    /// Neutral but for the look of one flower and fruit (size, petals,
    /// stamens, colours, pedicel): what a blossom-card tree may describe
    /// for its flowers drawn in 3D, without placing them by the architecture.
    pub fn is_neutral_but_look(&self) -> bool {
        let d = FloralTraits::default();
        let mut f = self.clone();
        f.flower_size_cm = d.flower_size_cm;
        // Flowers per bouquet at each blossom-card place (sim.rs, blossom_layout).
        f.flowers_per_node = d.flowers_per_node;
        f.flowers_per_node_spread = d.flowers_per_node_spread;
        // Opening order inside a bouquet (same place).
        f.flowering_sequence = d.flowering_sequence;
        f.sequence_span = d.sequence_span;
        f.petal_width_ratio = d.petal_width_ratio;
        f.petal_notch = d.petal_notch;
        f.petal_cup = d.petal_cup;
        f.stamen_display = d.stamen_display;
        f.flower_color_secondary = d.flower_color_secondary;
        f.anther_color = d.anther_color;
        f.petal_fade = d.petal_fade;
        f.anther_size = d.anther_size;
        f.stamen_spread = d.stamen_spread;
        f.stamen_count = d.stamen_count;
        f.petal_eye = d.petal_eye;
        f.calyx_color = d.calyx_color;
        f.pedicel_cm = d.pedicel_cm;
        f.fruit_pendent = d.fruit_pendent;
        f.sepals_on_fruit = d.sepals_on_fruit;
        f == d
    }
    /// Flowers are placed one by one by the architecture (`crate::floral`)
    /// instead of the blossom cards.
    pub fn architectural(&self) -> bool {
        self.inflorescence != Inflorescence::Cluster
    }
}

/// Vernalisation, in the form of STICS (Beaudoin et al. 2023, *STICS
/// soil-crop model*, Quae, Eq. 3.4, read by the vegetable-garden arc,
/// docs/potager/conception.md §3.3): a day of mean temperature `T` is worth
/// `jvi = max(1 - ((tfroid - T) / ampfroid)^2, 0)` vernalising days; the
/// sum since germination gives `rfv = (sum - jvcmini) / (jvc - jvcmini)`,
/// bounded to 0..1. Common block of the two arcs: it replaces the
/// `bolting_chill_days` proposed in docs/fleurs/conception.md §4.2. Here a
/// plant that needs vernalisation flowers only once `rfv` reaches 1 (clary
/// sage; later cabbages and leeks). `None` (default) = no requirement.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct VernalisationTraits {
    /// Optimal vernalising temperature (degC).
    pub tfroid_c: f32,
    /// Half-width of the vernalising range (degC).
    pub ampfroid_c: f32,
    /// Vernalising days needed (`jvc`).
    pub jvc_days: f32,
    /// Vernalising days below which nothing happens (`jvcmini`).
    #[serde(default)]
    pub jvcmini_days: f32,
}

impl VernalisationTraits {
    /// Vernalising value of a day of mean temperature `t` (STICS Eq. 3.4).
    pub fn day_value(&self, t: f32) -> f32 {
        let x = (self.tfroid_c - t) / self.ampfroid_c.max(1e-3);
        (1.0 - x * x).max(0.0)
    }
    /// Vernalisation progress `rfv` (0..1) after `sum` vernalising days.
    pub fn progress(&self, sum: f32) -> f32 {
        if self.jvc_days <= 0.0 {
            return 1.0;
        }
        ((sum - self.jvcmini_days) / (self.jvc_days - self.jvcmini_days).max(1e-3)).clamp(0.0, 1.0)
    }
}

/// Growth form of the species: a **label** (docs/fleurs/conception.md §2.3,
/// forms A-E; docs/potager/conception.md §2 and §9.2 add F-I). No code
/// reads it: a form is only a combination of traits. Non-exhaustive, so the
/// forms of the vegetable-garden arc can be added without breaking any
/// species file or caller.
#[non_exhaustive]
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub enum GrowthForm {
    /// A. Basitonic multi-stemmed shrub.
    BasitonicShrub,
    /// B. Sub-shrub (chamaephyte).
    SubShrub,
    /// C. Herbaceous perennial (hemicryptophyte).
    HerbaceousPerennial,
    /// D. Biennial, monocarpic or annual herb.
    MonocarpicHerb,
    /// E. Scrambler or climber without support.
    Scrambler,
    /// F. Stoloniferous rosette (vegetable-garden arc: runners that root
    /// and become clonal daughter plants).
    StoloniferousRosette,
    /// G. Biennial canes (first-year primocanes, fruiting floricanes).
    BiennialCanes,
    /// H. Tendril climber on a support (trellis, stake).
    TendrilClimber,
    /// I. Underground storage organ (taproot, tuber, bulb, shank): a trait
    /// added to an annual or biennial on the canopy model (`crate::crop`).
    StorageOrgan,
}

impl GrowthForm {
    /// Letter of the common nomenclature (A-E here, F-I for the garden).
    pub fn letter(self) -> char {
        match self {
            GrowthForm::BasitonicShrub => 'A',
            GrowthForm::SubShrub => 'B',
            GrowthForm::HerbaceousPerennial => 'C',
            GrowthForm::MonocarpicHerb => 'D',
            GrowthForm::Scrambler => 'E',
            GrowthForm::StoloniferousRosette => 'F',
            GrowthForm::BiennialCanes => 'G',
            GrowthForm::TendrilClimber => 'H',
            GrowthForm::StorageOrgan => 'I',
        }
    }
    /// French label.
    pub fn label_fr(self) -> &'static str {
        match self {
            GrowthForm::BasitonicShrub => "arbuste multicaule basitone",
            GrowthForm::SubShrub => "sous-arbrisseau (chaméphyte)",
            GrowthForm::HerbaceousPerennial => "vivace herbacée (hémicryptophyte)",
            GrowthForm::MonocarpicHerb => "bisannuelle ou monocarpique",
            GrowthForm::Scrambler => "sarmenteux sans support",
            GrowthForm::StoloniferousRosette => "rosette stolonifère",
            GrowthForm::BiennialCanes => "tiges bisannuelles (cannes)",
            GrowthForm::TendrilClimber => "liane à vrilles sur support",
            GrowthForm::StorageOrgan => "organe de réserve souterrain",
        }
    }
}
