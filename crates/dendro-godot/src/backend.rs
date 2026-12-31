//! Simulation backend for the Godot front-end.
//!
//! `Backend` adapts `dendro_core::Simulation` to the units and conventions the Godot side
//! expects. Only `mesh_data_to_array_mesh` knows about Godot types.

use godot::classes::mesh::{ArrayType, PrimitiveType};
use godot::classes::ArrayMesh;
use godot::prelude::*;

pub use dendro_core::MeshData;
use dendro_core::{ClimateParams, Genome, HorizonKind, Phase, Simulation, SoilProfile};

/// Pruning timeline (undo, rewind, control tree).
#[path = "prune.rs"]
mod prune;
/// Save / load (recipe files, replay on a worker thread).
#[path = "save_load.rs"]
pub(crate) mod save_load;
/// Moving through the tree's past (free mode): yearly checkpoints, jumps, side-by-side copies.
#[path = "time.rs"]
pub(crate) mod time;

/// Frame-cost profiler of the binding (read by the bench, `DENDRO_PROFILE=1`): accumulated time and
/// call count per key, taken and cleared by `TreeSim.prof_take()`. Costs one `Instant::now()` per
/// timed call, so it is always on.
pub(crate) mod prof {
    use std::sync::Mutex;
    use std::time::Instant;

    /// (key, total ms, calls, longest call ms).
    static ACC: Mutex<Vec<(&'static str, f64, u32, f64)>> = Mutex::new(Vec::new());

    /// Adds the time elapsed since `t0` under `key` (milliseconds).
    pub fn add(key: &'static str, t0: Instant) {
        add_ms(key, t0.elapsed().as_secs_f64() * 1000.0);
    }

    /// Adds `ms` milliseconds under `key` (time measured elsewhere, e.g. on the mesh worker).
    pub fn add_ms(key: &'static str, ms: f64) {
        let mut acc = ACC.lock().unwrap_or_else(|e| e.into_inner());
        match acc.iter_mut().find(|e| e.0 == key) {
            Some(e) => {
                e.1 += ms;
                e.2 += 1;
                e.3 = e.3.max(ms);
            }
            None => acc.push((key, ms, 1, ms)),
        }
    }

    /// Times `f` under `key`.
    pub fn time<T>(key: &'static str, f: impl FnOnce() -> T) -> T {
        let t0 = Instant::now();
        let r = f();
        add(key, t0);
        r
    }

    /// Everything accumulated since the last call: (key, total ms, calls, longest call ms).
    pub fn take() -> Vec<(&'static str, f64, u32, f64)> {
        std::mem::take(&mut *ACC.lock().unwrap_or_else(|e| e.into_inner()))
    }
}

/// Converts mesh data to an `ArrayMesh` (one surface, or none when the mesh is empty), encoded in
/// Rust in Godot's storage format (`surface.rs`).
pub fn mesh_data_to_array_mesh(data: &MeshData) -> Gd<ArrayMesh> {
    mesh_data_to_array_mesh_named(data, "other")
}

/// `mesh_data_to_array_mesh`, with the encoding and the surface creation (GPU upload) profiled under
/// `<key>.convert` and `<key>.upload`.
pub fn mesh_data_to_array_mesh_named(data: &MeshData, key: &'static str) -> Gd<ArrayMesh> {
    if data.is_empty() {
        return ArrayMesh::new_gd();
    }
    let raw = prof::time(prof_key(key, ".convert"), || crate::surface::encode(data));
    prof::time(prof_key(key, ".upload"), || crate::surface::to_array_mesh(Some(&raw)))
}

/// The same mesh through Godot's own conversion (`add_surface_from_arrays`): the reference the Rust
/// encoding is checked against (`TreeSim.debug_compare_surfaces`).
pub fn mesh_data_to_array_mesh_godot(data: &MeshData) -> Gd<ArrayMesh> {
    let mut mesh = ArrayMesh::new_gd();
    if data.is_empty() {
        return mesh;
    }
    let n = data.positions.len();

    let verts: PackedVector3Array = data.positions.iter().map(|p| Vector3::new(p[0], p[1], p[2])).collect();
    let mut arrays = VarArray::new();
    arrays.resize(ArrayType::MAX.ord() as usize, &Variant::nil());
    arrays.set(ArrayType::VERTEX.ord() as usize, &verts.to_variant());
    if data.normals.len() == n {
        let v: PackedVector3Array = data.normals.iter().map(|p| Vector3::new(p[0], p[1], p[2])).collect();
        arrays.set(ArrayType::NORMAL.ord() as usize, &v.to_variant());
        if data.tangents.len() == n {
            let t: PackedFloat32Array = data.tangents.iter().flatten().copied().collect();
            arrays.set(ArrayType::TANGENT.ord() as usize, &t.to_variant());
        }
    }
    if data.uvs.len() == n {
        let v: PackedVector2Array = data.uvs.iter().map(|p| Vector2::new(p[0], p[1])).collect();
        arrays.set(ArrayType::TEX_UV.ord() as usize, &v.to_variant());
    }
    if data.colors.len() == n {
        let v: PackedColorArray = data.colors.iter().map(|c| Color::from_rgba(c[0], c[1], c[2], c[3])).collect();
        arrays.set(ArrayType::COLOR.ord() as usize, &v.to_variant());
    }
    if data.uv2.len() == n {
        let v: PackedVector2Array = data.uv2.iter().map(|p| Vector2::new(p[0], p[1])).collect();
        arrays.set(ArrayType::TEX_UV2.ord() as usize, &v.to_variant());
    }
    let idx = PackedInt32Array::from_iter(data.indices.iter().map(|&i| i as i32));
    arrays.set(ArrayType::INDEX.ord() as usize, &idx.to_variant());

    mesh.add_surface_from_arrays(PrimitiveType::TRIANGLES, &arrays);
    mesh
}

/// Static `<key><suffix>` names for the profiler (no allocation per call).
fn prof_key(key: &'static str, suffix: &'static str) -> &'static str {
    let upload = suffix == ".upload";
    match key {
        "wood" => if upload { "wood.upload" } else { "wood.convert" },
        "leaf" => if upload { "leaf.upload" } else { "leaf.convert" },
        "root" => if upload { "root.upload" } else { "root.convert" },
        "fine_root" => if upload { "fine_root.upload" } else { "fine_root.convert" },
        "flower" => if upload { "flower.upload" } else { "flower.convert" },
        "wound" => if upload { "wound.upload" } else { "wound.convert" },
        "control" => if upload { "control.upload" } else { "control.convert" },
        "flux" => if upload { "flux.upload" } else { "flux.convert" },
        _ => if upload { "other.upload" } else { "other.convert" },
    }
}

/// Wraps the simulation of one tree.
pub struct Backend {
    sim: Simulation,
    /// Fraction of a day not yet simulated (the core steps in whole days).
    carry_days: f64,
    drought: bool,
    /// Index of the soil preset used at the next reset.
    soil: usize,
    /// Index of the species (`Genome::builtin()`) used at the next reset.
    species: usize,
    /// Pruning timeline: checkpoints and control tree (see `prune.rs`).
    timeline: prune::Timeline,
    /// Load in progress / last load outcome (see `save_load.rs`).
    load: save_load::LoadState,
    /// Mechanics of the shown tree (« Mécanique » panel), see `mechanics`.
    mech: Option<MechCache>,
    /// Sway parameters for the shader (see `sway`).
    sway: Sway,
    /// Additive genetic values of the plant (laboratory, `dendro_core::heredity`),
    /// applied to the species genome at the next reset. Empty: the species mean.
    pub(crate) breeding: dendro_core::Breeding,
    /// Free mode: genetic values expressed up to the bound of a genome edit (curiosities grow as set);
    /// false elsewhere (the workshop, the story), where they stop at the bound of the species.
    pub(crate) curiosities: bool,
    /// Origin and parents of a free-mode plant (« Ajouter une plante »), written with the save and kept across resets.
    pub(crate) lineage: dendro_core::Lineage,
    /// Yearly checkpoints of the free mode (see `time.rs`); off elsewhere.
    pub(crate) time: time::TimeState,
}

/// The mechanics model and critical speeds of one state of the tree (they do not depend on the wind
/// speed of the panel slider): rebuilt when the day or the wood changes, so moving the slider costs
/// one O(n) evaluation. The critical speed search (~80 passes with the dynamics and the large
/// deflections: up to ~1 s on an old oak) runs on a worker thread; until it is done the snapshot
/// reports none (`critical_pending`).
struct MechCache {
    day: u64,
    wood_version: u64,
    model: dendro_core::MechanicsModel,
    critical: Option<dendro_core::CriticalSpeeds>,
    worker: Option<std::thread::JoinHandle<dendro_core::CriticalSpeeds>>,
    /// Last evaluation (slider speed) and its snapshot.
    last: Option<(f32, dendro_core::MechanicsSnapshot)>,
}

impl Drop for MechCache {
    /// A critical speed search still running is waited for: a detached worker could still be running
    /// Rust code when Godot unloads the library at exit.
    fn drop(&mut self) {
        if let Some(w) = self.worker.take() {
            let _ = w.join();
        }
    }
}

/// Sway parameters for the shader, cached per (year, leaves on/off) (see `Backend::sway`).
#[derive(Clone, Copy, Default)]
pub struct Sway {
    /// Natural frequency (Hz) and still-air damping ratio, with today's foliage.
    pub freq_hz: f32,
    pub damping: f32,
    /// Static displacement of the stem top under a 10 m/s gust (m): scaled by (U/10)² for the mean bend.
    pub top_per_10ms: f32,
    pub height: f32,
    key: (u32, bool),
}

impl Backend {
    pub fn new(seed: u64) -> Self {
        Self::with_site(seed, 0, Genome::default_index())
    }

    /// `soil` indexes `SoilProfile::presets()`, `species` indexes `Genome::registry()`;
    /// out-of-range values fall back to the first soil and the default species (the oak).
    pub fn with_site(seed: u64, soil: usize, species: usize) -> Self {
        Self::with_site_bred(seed, soil, species, &dendro_core::Breeding::new())
    }

    /// As `with_site`, the species genome expressed with these genetic values.
    pub fn with_site_bred(seed: u64, soil: usize, species: usize, breeding: &dendro_core::Breeding) -> Self {
        Self::with_site_bred_free(seed, soil, species, breeding, false)
    }

    /// As `with_site_bred`; `curiosities`: the values are expressed up to the bound of a genome edit
    /// (`Heredity::express_within`, the free mode) instead of the bound of the species.
    pub fn with_site_bred_free(seed: u64, soil: usize, species: usize, breeding: &dendro_core::Breeding, curiosities: bool) -> Self {
        let mut presets = SoilProfile::presets();
        let soil = if soil < presets.len() { soil } else { 0 };
        let profile = presets.swap_remove(soil);
        let genomes = Genome::registry();
        let species = if species < genomes.len() { species } else { Genome::default_index() };
        let h = dendro_core::Heredity::get();
        let genome = h.express_within(&genomes[species], breeding, if curiosities { h.edit_max_sigma } else { h.max_sigma });
        let mut sim = Simulation::with_site(genome, seed, ClimateParams::default(), profile);
        sim.set_record_wind_debris(true);
        let mut b = Self { sim, carry_days: 0.0, drought: false, soil, species, timeline: prune::Timeline::default(), load: save_load::LoadState::default(), mech: None, sway: Sway::default(), breeding: breeding.clone(), curiosities, lineage: Default::default(), time: time::TimeState::default() };
        b.timeline_reset();
        b
    }

    pub fn reset(&mut self, seed: u64) {
        let time_on = self.time.on;
        let lineage = std::mem::take(&mut self.lineage);
        *self = Self::with_site_bred_free(seed, self.soil, self.species, &self.breeding, self.curiosities);
        self.lineage = lineage;
        self.time_enable(time_on);
    }

    /// Separate weather seed (see `Simulation::reseed_weather`); day 0 only. The rewind
    /// timeline restarts from this state. Not saved: a saved tree reloads with the
    /// weather of its plant seed.
    pub fn reseed_weather(&mut self, weather_seed: u64) -> bool {
        if !self.sim.reseed_weather(weather_seed) {
            return false;
        }
        self.timeline_reset();
        true
    }

    /// A simplified greenhouse around the plant from today on (None: open air).
    pub fn set_greenhouse(&mut self, g: Option<dendro_core::Greenhouse>) {
        self.sim.set_greenhouse(g);
    }

    pub fn greenhouse(&self) -> Option<dendro_core::Greenhouse> {
        self.sim.greenhouse()
    }

    /// Another site's climate from today on (None: back home; `dendro_core::SiteShift`).
    pub fn set_site(&mut self, site: Option<dendro_core::SiteShift>) {
        self.sim.set_site(site);
    }

    /// A copy of the live simulation whose future weather is drawn with another seed
    /// (`Simulation::fork_weather`); its own timeline starts from today.
    pub fn forked(&self, weather_seed: u64) -> Backend {
        let mut b = Backend::with_site_bred_free(self.sim.seed(), self.soil, self.species, &self.breeding, self.curiosities);
        b.sim = self.sim.checkpoint();
        b.sim.fork_weather(weather_seed);
        b.drought = self.drought;
        b.lineage = self.lineage.clone();
        b.timeline_reset();
        b
    }

    /// Separate weather seed and weather calendar offset (`Simulation::reseed_weather_at`).
    pub fn reseed_weather_at(&mut self, weather_seed: u64, year_offset: u32) -> bool {
        if !self.sim.reseed_weather_at(weather_seed, year_offset) {
            return false;
        }
        self.timeline_reset();
        true
    }

    pub fn set_soil(&mut self, soil: usize) {
        self.soil = soil;
    }

    pub fn soil_index(&self) -> usize {
        self.soil
    }

    /// Species used from the next reset on (like the soil).
    pub fn set_species(&mut self, species: usize) {
        self.species = species;
    }

    /// Genetic values used from the next reset on (see `breeding`).
    pub fn set_breeding(&mut self, breeding: dendro_core::Breeding) {
        self.breeding = breeding;
    }

    /// Index of the species selected for the next reset.
    pub fn species_index(&self) -> usize {
        self.species
    }

    /// Scientific names of the built-in species, in index order.
    pub fn species_names() -> Vec<String> {
        Genome::registry().iter().map(|g| g.species.clone()).collect()
    }

    /// French common names of the built-in species, in index order.
    pub fn species_common_names() -> Vec<String> {
        Genome::registry().iter().map(|g| g.common_name_fr.clone()).collect()
    }

    /// Registry ids (`data/species/<id>.ron`) of the built-in species, in index order.
    pub fn species_ids() -> Vec<String> {
        Genome::registry().iter().map(|g| g.id.clone()).collect()
    }

    /// French menu group of each built-in species (« Feuillus », « Fruitiers », « Résineux »), in index order.
    pub fn species_categories() -> Vec<String> {
        Genome::registry().iter().map(|g| g.category.label_fr().to_string()).collect()
    }

    pub fn soil_names() -> Vec<String> {
        SoilProfile::presets().into_iter().map(|p| p.name).collect()
    }

    /// Depth of rock under the current soil, or a negative value when there is none.
    pub fn bedrock_depth_m(&self) -> f32 {
        self.sim.soil_profile().bedrock_depth_m.unwrap_or(-1.0)
    }

    /// Depth of the permanent water table, or a negative value when there is none.
    pub fn water_table_depth_m(&self) -> f32 {
        self.sim.soil_profile().water_table_depth_m.unwrap_or(-1.0)
    }

    /// The simulated thin layers merged into runs of the same horizon kind, top to bottom:
    /// (bottom depth m, kind 0 litter / 1 topsoil / 2 subsoil / 3 parent material / 4 rock, mean water 0..1).
    pub fn soil_horizons(&self) -> Vec<(f32, i32, f32)> {
        let mut out: Vec<(f32, i32, f32, f32)> = Vec::new(); // bottom, kind, water*thickness, thickness
        for l in self.sim.soil_layers() {
            let kind = match l.kind {
                HorizonKind::Organic => 0,
                HorizonKind::Topsoil => 1,
                HorizonKind::Subsoil => 2,
                HorizonKind::Parent => 3,
            };
            let t = (l.bottom_m - l.top_m).max(0.0);
            match out.last_mut() {
                Some(last) if last.1 == kind => {
                    last.0 = l.bottom_m;
                    last.2 += l.water * t;
                    last.3 += t;
                }
                _ => out.push((l.bottom_m, kind, l.water * t, t)),
            }
        }
        let mut merged: Vec<(f32, i32, f32)> =
            out.into_iter().map(|(b, k, w, t)| (b, k, if t > 0.0 { w / t } else { 0.0 })).collect();
        // Rock under a shallow soil is shown as its own dry layer (kind 4).
        if let Some(rock) = self.sim.soil_profile().bedrock_depth_m {
            merged.retain(|h| h.0 <= rock + 0.01);
            merged.push((rock + 100.0, 4, 0.0));
        }
        merged
    }

    /// Depth down to which the soil is dry (water below 0.15) without interruption from the surface.
    pub fn dry_front_m(&self) -> f32 {
        let mut depth = 0.0;
        for l in self.sim.soil_layers() {
            if l.water >= 0.15 {
                break;
            }
            depth = l.bottom_m;
        }
        depth
    }

    pub fn build_fine_root_mesh(&self) -> MeshData {
        self.sim.fine_root_mesh()
    }

    pub fn advance_days(&mut self, days: f64) -> bool {
        self.carry_days += days.max(0.0);
        let whole = self.carry_days.floor();
        self.carry_days -= whole;
        if whole < 1.0 {
            return false;
        }
        self.time_advance(whole as u32)
    }

    /// Fraction 0..1 of the day carried over by `advance_days` (the time of day: 0 = midnight).
    pub fn day_fraction(&self) -> f64 {
        self.carry_days
    }

    /// Latitude of the site (degrees).
    pub fn latitude_deg(&self) -> f64 {
        self.sim.climate_params().latitude_deg as f64
    }

    /// Day length (h) today at the site (dendro_core::climate::photoperiod_h).
    pub fn photoperiod_h(&self) -> f64 {
        dendro_core::climate::photoperiod_h(self.sim.climate_params().latitude_deg, self.sim.day_of_year()) as f64
    }

    pub fn set_drought(&mut self, active: bool) {
        self.drought = active;
        self.sim.set_drought(active);
    }

    pub fn age_years(&self) -> f64 {
        self.sim.age_years() as f64
    }

    /// 1..=365 (the core counts from 0).
    pub fn day_of_year(&self) -> u32 {
        self.sim.day_of_year() + 1
    }

    pub fn year(&self) -> u32 {
        self.sim.year()
    }

    pub fn phase(&self) -> u8 {
        match self.sim.phase() {
            Phase::Dormant => 0,
            Phase::BudBurst => 1,
            Phase::LeafExpansion => 2,
            Phase::Mature => 3,
            Phase::Colouring => 4,
            Phase::LeafFall => 5,
        }
    }

    pub fn height_m(&self) -> f64 {
        self.sim.height_m() as f64
    }

    /// Carbon status and fate of the tree (`dendro_core::vitality`).
    pub fn vitality(&self) -> dendro_core::VitalityInfo {
        self.sim.vitality()
    }

    /// Self-test hook (`Simulation::test_trunk_dies`).
    pub fn test_trunk_dies(&mut self) {
        self.sim.test_trunk_dies();
    }

    /// The first trunk is alive (false once dead, even if the stump resprouted).
    pub fn trunk_alive(&self) -> bool {
        self.sim.trunk_alive()
    }

    /// Something is alive (leaves or buds on living wood, stump sprouts included).
    pub fn is_alive(&self) -> bool {
        self.sim.is_alive()
    }

    pub fn trunk_diameter_cm(&self) -> f64 {
        self.sim.dbh_cm() as f64
    }

    pub fn crown_radius_m(&self) -> f64 {
        self.sim.crown_radius_m() as f64
    }

    pub fn crown_symmetry(&self) -> f64 {
        self.sim.crown_symmetry() as f64
    }

    pub fn root_depth_m(&self) -> f64 {
        self.sim.root_depth_m() as f64
    }

    pub fn temperature_c(&self) -> f64 {
        self.sim.temperature_c() as f64
    }

    pub fn soil_water(&self) -> f64 {
        self.sim.soil_water() as f64
    }

    pub fn leaf_color(&self) -> [f32; 4] {
        let c = self.sim.leaf_color();
        [c[0], c[1], c[2], 1.0]
    }

    pub fn build_wood_mesh(&self) -> MeshData {
        self.sim.wood_mesh()
    }

    pub fn build_leaf_mesh(&self) -> MeshData {
        self.sim.leaf_mesh()
    }

    pub fn build_root_mesh(&self) -> MeshData {
        self.sim.root_mesh()
    }

    pub fn build_flower_mesh(&self) -> MeshData {
        self.sim.flower_mesh()
    }

    pub fn flower_version(&self) -> i64 {
        self.sim.flower_version() as i64
    }

    pub fn flower_density(&self) -> f64 {
        self.sim.flower_density() as f64
    }

    pub fn bloom_progress(&self) -> f64 {
        self.sim.bloom_progress() as f64
    }

    pub fn fruit_density(&self) -> f64 {
        self.sim.fruit_density() as f64
    }

    pub fn fruit_ripeness(&self) -> f64 {
        self.sim.fruit_ripeness() as f64
    }

    pub fn flower_color(&self) -> [f32; 4] {
        let c = self.sim.flower_color();
        [c[0], c[1], c[2], 1.0]
    }

    pub fn fruit_color(&self) -> [f32; 4] {
        let c = self.sim.fruit_color();
        [c[0], c[1], c[2], 1.0]
    }

    /// Bark traits of the species being simulated (renderer only).
    pub fn bark_color(&self) -> [f32; 4] {
        let c = self.sim.genome().bark.color;
        [c[0], c[1], c[2], 1.0]
    }

    pub fn bark_lenticels(&self) -> f32 {
        self.sim.genome().bark.lenticels
    }

    pub fn bark_fissures(&self) -> f32 {
        self.sim.genome().bark.fissures
    }

    pub fn bark_gloss(&self) -> f32 {
        self.sim.genome().bark.gloss
    }

    pub fn bark_scan(&self) -> String {
        self.sim.genome().bark.scan.clone().unwrap_or_default()
    }

    /// Leaf shape of the species being simulated (for the leaf texture).
    pub fn leaf_length_m(&self) -> f32 {
        self.sim.genome().leaf.length_cm * 0.01
    }

    pub fn leaf_width_m(&self) -> f32 {
        self.sim.genome().leaf.width_cm * 0.01
    }

    pub fn leaf_lobes(&self) -> i32 {
        self.sim.genome().leaf.lobes as i32
    }

    pub fn leaf_palmate(&self) -> bool {
        self.sim.genome().leaf.palmate
    }

    /// Leaflets of a palmately compound leaf (0 = simple leaf).
    pub fn leaf_leaflets(&self) -> i32 {
        self.sim.genome().leaf.leaflets as i32
    }

    pub fn leaf_lobe_depth(&self) -> f32 {
        self.sim.genome().leaf.lobe_depth
    }

    pub fn leaf_pinnate_leaflets(&self) -> bool {
        self.sim.genome().leaf.pinnate_leaflets
    }

    pub fn leaf_leaflet_aspect(&self) -> f32 {
        self.sim.genome().leaf.leaflet_aspect
    }

    /// Leaves per node (1 alternate, 2 opposite), `HabitTraits::leaves_per_node`.
    pub fn leaves_per_node(&self) -> i32 {
        self.sim.genome().habit.leaves_per_node.max(1) as i32
    }

    pub fn leaf_serration(&self) -> f32 {
        self.sim.genome().leaf.serration
    }

    /// Leaf arrangement on the shoot (for the leaf texture): leaves per
    /// shoot, tip bunching 0..1, petiole / blade length, droop 0..1.
    pub fn leaf_arrangement(&self) -> [f32; 4] {
        let l = &self.sim.genome().leaf;
        [l.leaves_per_shoot, l.tip_bunching, l.petiole_ratio, l.leaf_droop]
    }

    /// Leaf form for the foliage texture: 0 broad leaf, 1 needle, 2 scale.
    pub fn leaf_type(&self) -> i32 {
        match self.sim.genome().leaf.leaf_type {
            dendro_core::LeafType::Broad => 0,
            dendro_core::LeafType::Needle => 1,
            dendro_core::LeafType::Scale => 2,
        }
    }

    /// Foliage card size in leaf lengths (`LeafTraits::cluster_size_leaves`).
    pub fn leaf_cluster_size(&self) -> f32 {
        self.sim.genome().leaf.cluster_size_leaves
    }

    /// The species keeps green foliage over winter.
    pub fn evergreen(&self) -> bool {
        self.sim.evergreen()
    }

    /// Fruit kind for the fruit texture: 0 fleshy, 1 nut, 2 samara, 3 pendent cone, 4 erect cone, 5 aril.
    pub fn fruit_kind(&self) -> i32 {
        match self.sim.genome().reproduction.fruit_kind {
            dendro_core::FruitKind::Fleshy => 0,
            dendro_core::FruitKind::Nut => 1,
            dendro_core::FruitKind::Samara => 2,
            dendro_core::FruitKind::ConePendent => 3,
            dendro_core::FruitKind::ConeErect => 4,
            dendro_core::FruitKind::Aril => 5,
            dendro_core::FruitKind::Hip => 6,
            dendro_core::FruitKind::Nutlets => 7,
            dendro_core::FruitKind::Acorn => 8,
        }
    }

    /// Samara wings: 0 a pair, 1 a single long wing, 2 a round wing.
    pub fn samara_shape(&self) -> i32 {
        match self.sim.genome().reproduction.samara_shape {
            dendro_core::SamaraShape::Pair => 0,
            dendro_core::SamaraShape::Single => 1,
            dendro_core::SamaraShape::Disc => 2,
        }
    }

    pub fn samara_angle_deg(&self) -> f32 {
        self.sim.genome().reproduction.samara_angle_deg
    }

    /// Size of one fruit card (cm), `ReproductionTraits::fruit_cluster_cm`.
    pub fn fruit_cluster_cm(&self) -> f32 {
        self.sim.genome().reproduction.fruit_cluster_cm
    }

    pub fn flower_cluster_cm(&self) -> f32 {
        self.sim.genome().reproduction.flower_cluster_cm
    }

    /// Fruits sessile in the leaf axils, `ReproductionTraits::axillary_fruit`.
    pub fn axillary_fruit(&self) -> bool {
        self.sim.genome().reproduction.axillary_fruit
    }

    /// Living shoot tips with a terminal bud, 8 floats each (`Simulation::bud_sites`).
    pub fn bud_sites(&self) -> Vec<f32> {
        self.sim.bud_sites()
    }

    /// Spines on the husk of the fruit (`ReproductionTraits::husk`); 0 = none or no husk.
    pub fn fruit_spines(&self) -> i32 {
        self.sim.genome().reproduction.husk.map_or(0, |h| h.spines as i32)
    }

    /// Shape of the blossom cards: 0 rounded cluster, 1 erect panicle.
    pub fn blossom_shape(&self) -> i32 {
        match self.sim.genome().reproduction.blossom_shape {
            dendro_core::BlossomShape::Cluster => 0,
            dendro_core::BlossomShape::ErectPanicle => 1,
            dendro_core::BlossomShape::PendentCatkin => 2,
            dendro_core::BlossomShape::PendentRaceme => 3,
            dendro_core::BlossomShape::Tuft => 4,
        }
    }

    /// Diameter of one fruit (cm), `Genome::fruit_diameter_cm`.
    pub fn fruit_diameter_cm(&self) -> f32 {
        self.sim.genome().fruit_diameter_cm()
    }

    /// Earlywood / latewood contrast 0..1 for the ring view (1 = ring-porous).
    pub fn ring_contrast(&self) -> f32 {
        self.sim.genome().wood.ring_contrast
    }

    pub fn ring_widths_mm(&self) -> Vec<f32> {
        self.sim.rings().iter().map(|r| r.width_mm).collect()
    }

    pub fn ring_stress(&self) -> Vec<f32> {
        self.sim.rings().iter().map(|r| r.water_stress).collect()
    }

    pub fn ring_earlywood_fraction(&self) -> Vec<f32> {
        self.sim.rings().iter().map(|r| r.earlywood_fraction).collect()
    }

    pub fn ring_forced_drought(&self) -> Vec<u8> {
        self.sim.rings().iter().map(|r| r.forced_drought as u8).collect()
    }

    pub fn root_spread_m(&self) -> f64 {
        self.sim.root_spread_m() as f64
    }

    /// Root envelope for the soil display: `[r_max, then sectors x bins max depths]` (see
    /// `Simulation::root_envelope`), with `r_max` = root spread + 0.5 m (fine-root reach).
    pub fn root_envelope(&self, sectors: usize, bins: usize) -> Vec<f32> {
        // A garden bed: a soil body that holds the whole bed (half diagonal + a margin), as deep
        // as the crop's roots (at least 0.35 m, so the storage organs show in the cut).
        if let Some(b) = self.sim.bed() {
            let half = 0.5 * (dendro_core::crop::BED_WIDTH_M.powi(2) + dendro_core::crop::BED_LENGTH_M.powi(2)).sqrt();
            let r_max = half + 0.25;
            let d = b.crop.as_ref().map_or(0.0, |c| c.root_depth_m).max(0.35);
            let mut v = vec![r_max];
            v.extend(std::iter::repeat_n(d, sectors * bins));
            return v;
        }
        let r_max = self.sim.root_spread_m() + 0.5;
        let mut v = vec![r_max];
        v.extend(self.sim.root_envelope(sectors, bins, r_max));
        v
    }

    /// Root water uptake of the last simulated day (mm/day).
    pub fn water_uptake_mm(&self) -> f64 {
        self.sim.water_uptake_mm() as f64
    }

    /// Per simulated soil layer, top down: (bottom depth m, uptake mm/day, root density 0..1).
    pub fn uptake_profile(&self) -> Vec<f32> {
        self.sim.soil_layers().iter().flat_map(|l| [l.bottom_m, l.uptake_mm, l.root_density]).collect()
    }

    pub fn leaf_density(&self) -> f64 {
        self.sim.leaf_density() as f64
    }

    pub fn wood_version(&self) -> i64 {
        self.sim.wood_version() as i64
    }

    pub fn leaf_version(&self) -> i64 {
        self.sim.leaf_version() as i64
    }

    pub fn root_version(&self) -> i64 {
        self.sim.root_version() as i64
    }

    /// The day's flows (see `dendro_core::flux`), as named values in real units.
    pub fn flux_values(&self) -> Vec<(&'static str, f32)> {
        let f = self.sim.flux_snapshot();
        let myco = match f.mycorrhiza {
            dendro_core::MycorrhizaType::None => 0.0,
            dendro_core::MycorrhizaType::Arbuscular => 1.0,
            dendro_core::MycorrhizaType::Ecto => 2.0,
            dendro_core::MycorrhizaType::Ericoid => 3.0,
        };
        vec![
            ("crown_area_m2", f.crown_area_m2),
            ("uptake_l", f.uptake_l),
            ("xylem_l", f.xylem_l),
            ("transpiration_l", f.transpiration_l),
            ("growth_water_l", f.growth_water_l),
            ("storage_buffer_l", f.storage_buffer_l),
            ("rain_l", f.rain_l),
            ("interception_l", f.interception_l),
            ("n_uptake_g", f.nutrient_uptake_g[0]),
            ("p_uptake_g", f.nutrient_uptake_g[1]),
            ("k_uptake_g", f.nutrient_uptake_g[2]),
            ("n_xylem_g", f.nutrient_xylem_g[0]),
            ("n_remob_g", f.nutrient_remob_g[0]),
            ("n_resorb_g", f.nutrient_resorb_g[0]),
            ("myco_n_g", f.myco_nutrients_g[0]),
            ("myco_p_g", f.myco_nutrients_g[1]),
            ("nutrient_limitation", f.nutrient_limitation),
            ("gpp_gc", f.gpp_gc),
            ("resp_leaf_gc", f.resp_leaf_gc),
            ("resp_wood_gc", f.resp_wood_gc),
            ("resp_root_gc", f.resp_root_gc),
            ("resp_growth_gc", f.resp_growth_gc),
            ("alloc_shoots_gc", f.alloc_shoots_gc),
            ("alloc_wood_gc", f.alloc_wood_gc),
            ("alloc_roots_gc", f.alloc_roots_gc),
            ("alloc_fruits_gc", f.alloc_fruits_gc),
            ("alloc_reserves_gc", f.alloc_reserves_gc),
            ("alloc_myco_gc", f.alloc_myco_gc),
            ("reserves_used_gc", f.reserves_used_gc),
            ("phloem_down_gc", f.phloem_down_gc),
            ("phloem_up_gc", f.phloem_up_gc),
            ("ethanol_gc", f.ethanol_gc),
            ("litter_gc", f.litter_gc),
            ("co2_in_g", f.co2_in_g),
            ("o2_out_g", f.o2_out_g),
            ("o2_in_g", f.o2_in_g),
            ("co2_out_g", f.co2_out_g),
            ("co2_out_leaf_g", f.co2_out_organs_g[0]),
            ("co2_out_wood_g", f.co2_out_organs_g[1]),
            ("co2_out_root_g", f.co2_out_organs_g[2]),
            ("root_hypoxia", f.root_hypoxia),
            ("water_stress", f.water_stress),
            ("mycorrhiza", myco),
            ("myco_activity", f.myco_activity),
            ("myco_water_l", f.myco_water_l),
        ]
    }

    /// Flow path geometry (`dendro_core::flux::FluxGeometry`).
    pub fn flux_geometry(&self) -> dendro_core::FluxGeometry {
        self.sim.flux_geometry(dendro_core::FluxBudget::default())
    }

    /// Drops the cached mechanics: the tree was replaced or cut outside the normal stepping (a cut, an
    /// undo or rewind, a load), where (day, wood version) alone could repeat for a different tree.
    pub(crate) fn mechanics_stale(&mut self) {
        self.mech = None;
        self.sway.freq_hz = 0.0;
    }

    /// Static mechanics of the tree today under a steady gust of `speed` m/s at 10 m (today's foliage,
    /// see `dendro_core::mechanics`), with the critical speeds; cached per (day, wood version, speed).
    pub fn mechanics(&mut self, speed: f32) -> &dendro_core::MechanicsSnapshot {
        let (day, wv) = (self.sim.days_elapsed(), self.sim.wood_version());
        let az = self.sim.climate_params().wind_towards_deg;
        if !self.mech.as_ref().is_some_and(|c| c.day == day && c.wood_version == wv) {
            let model = self.sim.mechanics_model();
            let m2 = model.clone();
            // The prevailing direction of the climate's winds (storms blow from it too).
            let worker = std::thread::spawn(move || m2.critical_speeds(&dendro_core::WindLoad { azimuth_deg: az, ..dendro_core::WindLoad::new(0.0) }));
            self.mech = Some(MechCache { day, wood_version: wv, model, critical: None, worker: Some(worker), last: None });
        }
        let c = self.mech.as_mut().expect("mechanics cache just filled");
        if c.worker.as_ref().is_some_and(|w| w.is_finished()) {
            c.critical = c.worker.take().and_then(|w| w.join().ok());
            c.last = None;
        }
        if !c.last.as_ref().is_some_and(|l| l.0 == speed) {
            let mut snap = c.model.evaluate(&dendro_core::WindLoad { azimuth_deg: az, ..dendro_core::WindLoad::new(speed) });
            snap.critical = c.critical.unwrap_or_default();
            c.last = Some((speed, snap));
        }
        &c.last.as_ref().expect("mechanics snapshot just computed").1
    }

    /// Share of the root length in saturated soil layers in the cached mechanics state (0..1).
    pub fn mechanics_saturated_fraction(&self) -> f32 {
        self.mech.as_ref().map_or(0.0, |c| c.model.saturated_root_fraction())
    }

    /// The critical speed search of the cached state is still running.
    pub fn mechanics_pending(&self) -> bool {
        self.mech.as_ref().is_some_and(|c| c.critical.is_none())
    }

    /// The parts the wind broke off since the last call.
    pub fn take_wind_debris(&mut self) -> Vec<dendro_core::WindDebris> {
        self.sim.take_wind_debris()
    }

    /// A storm now (« Tempête »): a gust of `gust` m/s at 10 m tests the tree; logged, rewindable
    /// like a cut (a checkpoint is kept before it). Returns the number of damage entries.
    pub fn storm(&mut self, gust: f32) -> usize {
        self.checkpoint_before_event();
        self.mechanics_stale();
        self.sim.storm(gust).len()
    }

    /// A gardener's action on a bed now: logged, rewindable like a cut.
    pub fn garden(&mut self, a: dendro_core::GardenAction) -> bool {
        if self.sim.bed().is_none() {
            return false;
        }
        self.checkpoint_before_event();
        self.sim.garden(a)
    }

    /// Sway parameters of the tree for the shader, recomputed once per year and when the foliage
    /// turns on or off (one model build and one evaluation).
    pub fn sway(&mut self) -> Sway {
        let leafy = self.sim.leaf_density() > 0.5;
        let key = (self.sim.year(), leafy);
        if self.sway.key != key || self.sway.freq_hz <= 0.0 {
            let az = self.sim.climate_params().wind_towards_deg;
            let m = self.sim.mechanics_model();
            let snap = m.evaluate(&dendro_core::WindLoad { azimuth_deg: az, leaf_fraction: Some(if leafy { 1.0 } else { 0.0 }), ..dendro_core::WindLoad::new(10.0) });
            self.sway = Sway { freq_hz: snap.natural_frequency_hz, damping: snap.damping_ratio, top_per_10ms: snap.top_deflection_m, height: self.sim.height_m(), key };
        }
        self.sway
    }

    /// Wood mesh coloured by the safety factor of each segment under `speed` m/s.
    pub fn mechanics_mesh(&mut self, speed: f32) -> MeshData {
        let colors = dendro_core::mechanics::safety_colors(self.mechanics(speed));
        self.sim.wood_mesh_tinted(&colors)
    }
}
