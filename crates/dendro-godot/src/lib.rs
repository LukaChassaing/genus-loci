//! Thin gdext layer: exposes `TreeSim` to Godot. All behaviour lives in `backend.rs`.
mod backend;
/// Pruning (« Taille ») functions of `TreeSim`.
mod prune_api;
/// Save / load (« Sauvegarder », « Charger ») functions of `TreeSim`.
mod save_api;
/// Wind (« Tempête », history, sway) functions of `TreeSim`.
mod wind_api;
/// Arc « fleurs » functions of `TreeSim` (flower instances, floral traits, stems).
mod flora_api;
/// Arc « potager » functions of `TreeSim` (garden bed instances, state, gardener's actions).
mod crop_api;
/// Moving through the tree's past (free mode): yearly copies, jumps, side-by-side copies.
mod time_api;
/// Godot surfaces encoded in Rust; mesh worker thread.
mod surface;
mod atlas;

use backend::{mesh_data_to_array_mesh_godot, mesh_data_to_array_mesh_named, prof, Backend};
use surface::MeshWorker;
use godot::classes::ArrayMesh;
use godot::prelude::*;

struct DendroExtension;

#[gdextension]
unsafe impl ExtensionLibrary for DendroExtension {
    /// Species files: an exported game ships `data/species` next to its
    /// executable (docs/build.md); run from the repository, the engine keeps
    /// its default, `data/species` of the source tree (`Genome::species_dir`).
    fn on_stage_init(stage: InitStage) {
        if stage == InitStage::MainLoop {
            let exe = godot::classes::Os::singleton().get_executable_path().to_string();
            if let Some(dir) = std::path::Path::new(&exe).parent().map(|p| p.join("data/species")) {
                if dir.is_dir() && std::env::var_os("DENDRO_SPECIES_DIR").is_none() {
                    if let Err(e) = dendro_core::Genome::set_species_dir(&dir) {
                        godot_warn!("{e}");
                    }
                }
            }
        }
    }
}

#[derive(GodotClass)]
#[class(base=RefCounted)]
pub struct TreeSim {
    backend: Backend,
    /// Background mesh builds (`mesh_request` / `mesh_poll` / `mesh_take`).
    meshes: MeshWorker,
    base: Base<RefCounted>,
}

#[godot_api]
impl IRefCounted for TreeSim {
    fn init(base: Base<RefCounted>) -> Self {
        static INDEX_THRESHOLD: std::sync::Once = std::sync::Once::new();
        INDEX_THRESHOLD.call_once(surface::init_index_threshold);
        Self { backend: Backend::new(1), meshes: MeshWorker::default(), base }
    }
}

impl TreeSim {
    fn breeding_of(d: &VarDictionary) -> dendro_core::Breeding {
        d.iter_shared().filter_map(|(k, v)| v.try_to::<f64>().ok().map(|x| (k.to_string(), x as f32))).collect()
    }
    fn breeding_dict(b: &dendro_core::Breeding) -> VarDictionary {
        let mut d = VarDictionary::new();
        for (k, v) in b {
            d.set(&k.as_str().to_variant(), &(*v as f64).to_variant());
        }
        d
    }
}

#[godot_api]
impl TreeSim {
    #[func]
    fn reset(&mut self, seed: i64) {
        self.backend.reset(seed as u64);
        self.meshes.invalidate();
    }
    /// Gives the weather its own seed (day 0 only, right after `reset`): same plant,
    /// other weather draws. Returns false after day 0. Used by the contest's simulator.
    #[func]
    fn reseed_weather(&mut self, weather_seed: i64) -> bool {
        self.backend.reseed_weather(weather_seed as u64)
    }
    /// Puts the plant under a simplified greenhouse from today on: heating set point,
    /// ventilation set point (degC) and air humidity (0..1). No rain inside: water it.
    #[func]
    fn set_greenhouse(&mut self, heat_min_c: f64, vent_max_c: f64, rh: f64) {
        self.backend.set_greenhouse(Some(dendro_core::Greenhouse { heat_min_c: heat_min_c as f32, vent_max_c: vent_max_c as f32, rh: rh as f32, irrigation: 0.0 }));
    }
    /// The same, with automatic watering of a tree: each day the soil gets back
    /// `irrigation` times the day's evaporative demand inside (free mode: 1).
    #[func]
    fn set_greenhouse_watered(&mut self, heat_min_c: f64, vent_max_c: f64, rh: f64, irrigation: f64) {
        self.backend.set_greenhouse(Some(dendro_core::Greenhouse { heat_min_c: heat_min_c as f32, vent_max_c: vent_max_c as f32, rh: rh as f32, irrigation: irrigation as f32 }));
    }
    /// Back to open air.
    #[func]
    fn clear_greenhouse(&mut self) {
        self.backend.set_greenhouse(None);
    }
    /// The greenhouse the plant lives under today: [heating set point, ventilation set
    /// point (degC), air humidity (0..1), automatic watering], or empty in open air (a reloaded save too).
    #[func]
    fn get_greenhouse(&self) -> PackedFloat32Array {
        let v: Vec<f32> = match self.backend.greenhouse() {
            Some(g) => vec![g.heat_min_c, g.vent_max_c, g.rh, g.irrigation],
            None => Vec::new(),
        };
        PackedFloat32Array::from(v.as_slice())
    }
    /// Takes the plant to another site from today on: its latitude and, month by month
    /// (January first, 12 values each), what to add to the daily minimum and maximum
    /// (degC) and what to multiply the rain by. Returns false if a table is not 12 long.
    #[func]
    fn set_site(&mut self, latitude_deg: f64, dtn_c: PackedFloat32Array, dtx_c: PackedFloat32Array, precip_mult: PackedFloat32Array) -> bool {
        let t = |a: &PackedFloat32Array| -> Option<[f32; 12]> { a.as_slice().try_into().ok() };
        let (Some(dtn_c), Some(dtx_c), Some(precip_mult)) = (t(&dtn_c), t(&dtx_c), t(&precip_mult)) else {
            return false;
        };
        self.backend.set_site(Some(dendro_core::SiteShift { latitude_deg: latitude_deg as f32, dtn_c, dtx_c, precip_mult }));
        true
    }
    /// Back home.
    #[func]
    fn clear_site(&mut self) {
        self.backend.set_site(None);
    }

    /// A copy of this plant, same past, whose future weather is another draw (`weather_seed`).
    /// The game's simulator projects a real plant under several possible futures with it.
    #[func]
    fn fork_weather(&self, weather_seed: i64) -> Gd<TreeSim> {
        let backend = self.backend.forked(weather_seed as u64);
        Gd::from_init_fn(|base| TreeSim { backend, meshes: MeshWorker::default(), base })
    }
    /// Weather seed plus a calendar offset (day 0 only): simulation year `y` lives the weather
    /// of year `y + year_offset`, so plants of different ages share one calendar.
    #[func]
    fn reseed_weather_at(&mut self, weather_seed: i64, year_offset: i64) -> bool {
        self.backend.reseed_weather_at(weather_seed as u64, year_offset.max(0) as u32)
    }
    /// Soil preset used from the next `reset` on.
    #[func]
    fn set_soil(&mut self, index: i64) {
        self.backend.set_soil(index.max(0) as usize);
    }
    #[func]
    fn get_soil(&self) -> i64 {
        self.backend.soil_index() as i64
    }
    #[func]
    fn get_soil_names(&self) -> PackedStringArray {
        Backend::soil_names().iter().map(|n| GString::from(n.as_str())).collect()
    }
    /// Index of a soil preset from its id (`data/soils/<id>.ron`, e.g. `gley_clay`), -1 when unknown.
    #[func]
    fn find_soil(&self, id: GString) -> i64 {
        dendro_core::SoilProfile::find_preset(&id.to_string()).map_or(-1, |i| i as i64)
    }
    /// Ids of the soil presets, in index order (see `get_soil_names`).
    #[func]
    fn get_soil_ids(&self) -> PackedStringArray {
        dendro_core::SoilProfile::preset_ids().iter().map(|n| GString::from(*n)).collect()
    }
    /// Genetic values of the plant (laboratory), `{axis id: z}` in additive standard deviations,
    /// applied to the species genome from the next `reset` on. `{}`: the species mean.
    /// Free mode: the genetic values are expressed up to the bound of a genome edit, so a curiosity
    /// grows as set (`Heredity::express_within`), from the next reset on; off by default (the workshop
    /// and the story stop at the bound of the species).
    #[func]
    fn set_free_curiosities(&mut self, on: bool) {
        self.backend.curiosities = on;
    }
    #[func]
    fn get_free_curiosities(&self) -> bool {
        self.backend.curiosities
    }
    /// Genetic values in use (`set_breeding`, or those of a loaded save), `{axis id: z}`.
    #[func]
    fn get_breeding(&self) -> VarDictionary {
        Self::breeding_dict(&self.backend.breeding)
    }
    #[func]
    fn set_breeding(&mut self, values: VarDictionary) {
        let mut b = dendro_core::Breeding::new();
        for (k, v) in values.iter_shared() {
            if let Ok(x) = v.try_to::<f64>() {
                b.insert(k.to_string(), x as f32);
            }
        }
        self.backend.set_breeding(b);
    }
    /// Origin and parents of a free-mode plant (« graine », « plant », « croisement », « ogm »; parent names),
    /// written with the next save and kept across resets.
    #[func]
    fn set_lineage(&mut self, origin: GString, parents: PackedStringArray) {
        self.backend.lineage = dendro_core::Lineage { origin: origin.to_string(), parents: parents.as_slice().iter().map(|p| p.to_string()).collect() };
    }
    /// `{origin, parents}` of the plant (those of a loaded save, or `set_lineage`).
    #[func]
    fn get_lineage(&self) -> VarDictionary {
        let mut d = VarDictionary::new();
        d.set("origin", self.backend.lineage.origin.as_str());
        d.set("parents", &self.backend.lineage.parents.iter().map(|p| GString::from(p.as_str())).collect::<PackedStringArray>());
        d
    }
    /// Heritable axes of the species selected for the next reset:
    /// `[{id, label, cv_a, source, rameau, ouvert, plus, moins, kind}]`
    /// (`data/heredity.ron`; kind: "nombre" | "decalage" | "couleur").
    #[func]
    fn get_heredity_axes(&self) -> Array<VarDictionary> {
        let g = &dendro_core::Genome::registry()[self.backend.species_index().min(dendro_core::Genome::registry().len() - 1)];
        dendro_core::Heredity::get()
            .axes_for(g)
            .into_iter()
            .map(|a| {
                let mut d = VarDictionary::new();
                d.set(&"id".to_variant(), &a.id.as_str().to_variant());
                d.set(&"label".to_variant(), &a.label_fr.as_str().to_variant());
                d.set(&"cv_a".to_variant(), &(a.cv_a as f64).to_variant());
                d.set(&"source".to_variant(), &a.source.as_str().to_variant());
                d.set(&"rameau".to_variant(), &a.rameau.as_str().to_variant());
                d.set(&"ouvert".to_variant(), &a.ouvert.to_variant());
                d.set(&"plus".to_variant(), &a.plus_fr.as_str().to_variant());
                d.set(&"moins".to_variant(), &a.moins_fr.as_str().to_variant());
                let kind = if a.colour.is_some() { "couleur" } else if a.additive > 0.0 { "decalage" } else { "nombre" };
                d.set(&"kind".to_variant(), &kind.to_variant());
                d
            })
            .collect()
    }
    /// Every axis of the table, whatever the species: `[{id, label, rameau, ouvert}]` (the gene tree).
    #[func]
    fn get_all_heredity_axes(&self) -> Array<VarDictionary> {
        dendro_core::Heredity::get()
            .axes
            .iter()
            .map(|a| {
                let mut d = VarDictionary::new();
                d.set(&"id".to_variant(), &a.id.as_str().to_variant());
                d.set(&"label".to_variant(), &a.label_fr.as_str().to_variant());
                d.set(&"rameau".to_variant(), &a.rameau.as_str().to_variant());
                d.set(&"ouvert".to_variant(), &a.ouvert.to_variant());
                d
            })
            .collect()
    }
    /// What the species selected for the next reset would look like with these genetic values, in
    /// the units the lab shows (the visual Modifier tab): `{fruit_colour (Color), fruit_g, fruit_set,
    /// shoot_m, rue, budburst_gdd, bloom_gdd, ripening, frost_c, drought, flowers, bed, branch_deg, limb_deg,
    /// twig_deg, spread, leaf_lobes, leaf_length_cm, leaf_width_cm, leaf_serration, flower_cm, petals,
    /// internode_m, height_limit_m}`.
    /// Beds: `ripening` is the fill-to-maturity degC.day, `frost_c` the lethal frost, `drought` the
    /// FAO-56 depletion fraction; trees: days to ripe fruit, leaf frost threshold, tolerance 0..1.
    #[func]
    fn heredity_preview(&self, values: VarDictionary) -> VarDictionary {
        let reg = dendro_core::Genome::registry();
        let g0 = &reg[self.backend.species_index().min(reg.len() - 1)];
        let h = dendro_core::Heredity::get();
        let g = h.express_within(g0, &Self::breeding_of(&values), if self.backend.curiosities { h.edit_max_sigma } else { h.max_sigma });
        let mut d = VarDictionary::new();
        let mut put = |k: &str, v: Variant| d.set(&k.to_variant(), &v);
        let rgb = |c: [f32; 3]| Color::from_rgb(c[0], c[1], c[2]).to_variant();
        put("bed", g.crop.is_some().to_variant());
        put("bloom_gdd", (g.reproduction.bloom_gdd as f64).to_variant());
        put("budburst_gdd", (g.phenology.gdd_budburst as f64).to_variant());
        put("flowers", (g.reproduction.flower_density as f64).to_variant());
        put("fruit_set", (g.reproduction.fruit_set as f64).to_variant());
        put("shoot_m", (g.architecture.max_shoot_length_m as f64).to_variant());
        // Habit (laboratory habit axes): branch insertion and set-point angles (deg from the
        // vertical), crown spread ratio; flower colour of the corolla.
        put("flower_colour", rgb(g.reproduction.flower_color));
        put("branch_deg", (g.architecture.branching_angle_deg as f64).to_variant());
        put("limb_deg", (0.5 * (g.architecture.limb_setpoint_low_deg + g.architecture.limb_setpoint_high_deg) as f64).to_variant());
        put("twig_deg", (g.architecture.twig_setpoint_deg as f64).to_variant());
        put("spread", (g.architecture.crown_spread_ratio as f64).to_variant());
        // Leaf, flower and height axes (2026-12-09): leaf lobes (both sides), blade length and width
        // (cm), margin serration 0..1; flower diameter (cm, the drawn one) and petals; internode (m)
        // and hydraulic limit (m, adult height).
        put("leaf_lobes", (g.leaf.lobes as i64).to_variant());
        put("leaf_length_cm", (g.leaf.length_cm as f64).to_variant());
        put("leaf_width_cm", (g.leaf.width_cm as f64).to_variant());
        put("leaf_serration", (g.leaf.serration as f64).to_variant());
        let flower_cm = if g.floral.flower_size_cm > 0.0 { g.floral.flower_size_cm } else { g.reproduction.flower_cluster_cm / 3.0 };
        put("flower_cm", (flower_cm as f64).to_variant());
        put("petals", (g.floral.petal_count as i64).to_variant());
        put("internode_m", (g.architecture.internode_length_m as f64).to_variant());
        put("height_limit_m", (g.architecture.hydraulic_path_max_m as f64).to_variant());
        match &g.crop {
            Some(c) => {
                put("fruit_colour", rgb(g.produce.colour_at(1.0)));
                put("fruit_g", (c.fruits.as_ref().map(|f| f.mass_g).unwrap_or(0.0) as f64).to_variant());
                put("rue", (c.harvest.rue_equiv_g_m2_day as f64).to_variant());
                put("ripening", (c.stdrpmat as f64).to_variant());
                put("frost_c", (c.frost.as_ref().map(|f| f.tletale_c).unwrap_or(f32::NAN) as f64).to_variant());
                put("drought", (c.depletion_p as f64).to_variant());
                put("bloom_gdd", (c.stlevflo as f64).to_variant());
                put("budburst_gdd", (c.stlevflo as f64).to_variant());
            }
            None => {
                put("fruit_colour", rgb(g.reproduction.fruit_color_ripe));
                put("fruit_g", (g.reproduction.fruit_mass_g as f64).to_variant());
                put("rue", 0.0f64.to_variant());
                put("ripening", (g.reproduction.fruit_ripening_days as f64).to_variant());
                put("frost_c", (g.tolerances.frost_c as f64).to_variant());
                put("drought", (g.tolerances.drought as f64).to_variant());
            }
        }
        d
    }
    /// Population draw (stock seed) of `n` plants averaged: `{axis id: z}`. Deterministic in `seed`.
    #[func]
    fn heredity_sample(&self, seed: i64, n: i64) -> VarDictionary {
        Self::breeding_dict(&dendro_core::Heredity::get().sample(seed as u64, n.max(1) as u32))
    }
    /// Offspring (`n` plants averaged) of a cross whose parents have values `a` and `b`.
    #[func]
    fn heredity_cross(&self, a: VarDictionary, b: VarDictionary, seed: i64, n: i64) -> VarDictionary {
        let h = dendro_core::Heredity::get();
        let mid = h.midparent(&Self::breeding_of(&a), &Self::breeding_of(&b));
        Self::breeding_dict(&h.offspring(&mid, seed as u64, n.max(1) as u32))
    }
    /// Values after one genome edit: `axis` moved by one step in the direction of `sign`, bounded.
    #[func]
    fn heredity_edit(&self, values: VarDictionary, axis: GString, sign: f64) -> VarDictionary {
        Self::breeding_dict(&dendro_core::Heredity::get().edit(&Self::breeding_of(&values), &axis.to_string(), sign as f32))
    }
    /// Values after one edit of `step` additive standard deviations toward `sign`, bounded by `bound`
    /// (the laboratory's own step and bound, `data/atelier/partie.json`); never pulls a value back.
    #[func]
    fn heredity_edit_with(&self, values: VarDictionary, axis: GString, sign: f64, step: f64, bound: f64) -> VarDictionary {
        Self::breeding_dict(&dendro_core::Heredity::get().edit_with(&Self::breeding_of(&values), &axis.to_string(), sign as f32, step as f32, bound as f32))
    }
    /// Bound of an edit in the most complete laboratory (additive standard deviations).
    #[func]
    fn heredity_edit_max_sigma(&self) -> f64 {
        let h = dendro_core::Heredity::get();
        h.edit_max_sigma.max(h.max_sigma) as f64
    }
    /// Distance of these genetic values from the species selected for the next reset:
    /// `{distance (0 = the species mean, 1 = its bound), curiosite (bool: beyond the bound on
    /// one axis at least, a laboratory curiosity), axe (the farthest axis, "" at the mean)}`.
    #[func]
    fn heredity_distance(&self, values: VarDictionary) -> VarDictionary {
        let reg = dendro_core::Genome::registry();
        let g = &reg[self.backend.species_index().min(reg.len() - 1)];
        let h = dendro_core::Heredity::get();
        let b = Self::breeding_of(&values);
        let mut d = VarDictionary::new();
        d.set(&"distance".to_variant(), &(h.distance(g, &b) as f64).to_variant());
        d.set(&"curiosite".to_variant(), &h.is_curiosity(g, &b).to_variant());
        // The axis that sets the distance (the farthest from the species mean), "" at the mean.
        let far = h.axes_for(g).into_iter().map(|a| (a.id.as_str(), b.get(&a.id).copied().unwrap_or(0.0).abs())).filter(|x| x.1 > 0.0).fold(("", 0.0f32), |m, x| if x.1 > m.1 { x } else { m });
        d.set(&"axe".to_variant(), &far.0.to_variant());
        d
    }
    /// Bound of the genetic values (additive standard deviations).
    #[func]
    fn heredity_max_sigma(&self) -> f64 {
        dendro_core::Heredity::get().max_sigma as f64
    }
    /// Spread (standard deviation, in additive standard deviations) of `n` offspring around the
    /// midparent: sqrt(1 / 2n).
    #[func]
    fn heredity_segregation_sd(&self, n: i64) -> f64 {
        dendro_core::Heredity::segregation_sd(n.max(1) as u32) as f64
    }
    /// Species used from the next `reset` on (index into `get_species_names`).
    #[func]
    fn set_species(&mut self, index: i64) {
        self.backend.set_species(index.max(0) as usize);
    }
    #[func]
    fn get_species(&self) -> i32 {
        self.backend.species_index() as i32
    }
    /// Scientific names of the built-in species.
    #[func]
    fn get_species_names(&self) -> PackedStringArray {
        Backend::species_names().iter().map(|n| GString::from(n.as_str())).collect()
    }
    /// French common names of the built-in species.
    #[func]
    fn get_species_common_names(&self) -> PackedStringArray {
        Backend::species_common_names().iter().map(|n| GString::from(n.as_str())).collect()
    }
    /// Published values of a species (`data/validation/<id>.ron`, next to the species directory), for
    /// the « Savoir » panel: `[{quantity, value, min, max, has_value, has_min, has_max, unit, spread, age, site, extra, source,
    /// source_kind, note}]` (value, min, max, age: -1 when absent; text fields "" when absent). `[]` when
    /// the species has no reference file or it does not parse.
    #[func]
    fn get_species_facts(&self, id: GString) -> Array<VarDictionary> {
        let mut out = Array::new();
        let Some(dir) = dendro_core::Genome::species_dir().parent().map(|p| p.join("validation")) else {
            return out;
        };
        let Ok(file) = dendro_validate::data::load(&dir.join(format!("{id}.ron"))) else {
            return out;
        };
        let num = |v: Option<f64>| v.unwrap_or(-1.0).to_variant();
        let txt = |v: &Option<String>| v.clone().unwrap_or_default().to_variant();
        for e in &file.entries {
            let mut d = VarDictionary::new();
            let mut put = |k: &str, v: Variant| d.set(&k.to_variant(), &v);
            put("quantity", e.quantity.to_variant());
            put("value", num(e.value));
            put("min", num(e.min));
            put("max", num(e.max));
            put("has_value", e.value.is_some().to_variant());
            put("has_min", e.min.is_some().to_variant());
            put("has_max", e.max.is_some().to_variant());
            put("unit", e.unit.to_variant());
            put("spread", e.spread_kind.to_variant());
            put("age", num(e.conditions.age_years));
            put("site", txt(&e.conditions.site));
            put("extra", txt(&e.conditions.extra));
            put("source", e.source.to_variant());
            put("source_kind", e.source_kind.to_variant());
            put("note", txt(&e.note));
            out.push(&d);
        }
        out
    }
    /// What the game sets for a species (its genome), for the botanical sheet: `{shade, drought, waterlogging}`
    /// tolerances 0..1, `leaf_frost_c` (frost that damages expanding leaves), `flower_frost_c` and `deciduous`;
    /// `{}` for an unknown index.
    #[func]
    fn get_species_sheet(&self, index: i32) -> VarDictionary {
        let mut d = VarDictionary::new();
        let Some(g) = dendro_core::Genome::registry().get(index.max(0) as usize) else {
            return d;
        };
        d.set(&"shade".to_variant(), &g.tolerances.shade.to_variant());
        d.set(&"drought".to_variant(), &g.tolerances.drought.to_variant());
        d.set(&"waterlogging".to_variant(), &g.roots.waterlogging_tolerance.to_variant());
        d.set(&"leaf_frost_c".to_variant(), &g.tolerances.frost_c.to_variant());
        d.set(&"flower_frost_c".to_variant(), &g.reproduction.flower_frost_c.to_variant());
        d.set(&"deciduous".to_variant(), &g.leaf.deciduous.to_variant());
        d
    }
    /// Botanical classification (`data/taxonomy.ron`, next to the species directory), for the « Classification »
    /// panel: `{familles: {latin: {fr, autres_noms}}, genres: {latin: {famille, fr, ancienne_famille}},
    /// hybrides: {latin: {parents, source}}, rangs: [{espece, rang, abrev, nom, nom_complet, fr, note, trait, source}],
    /// erreur}` (`rang`: sous_espece, variete, forme, groupe, cultivar; `erreur` "" when the file reads).
    #[func]
    fn get_taxonomy(&self) -> VarDictionary {
        let mut out = VarDictionary::new();
        let (t, err) = match dendro_core::taxonomy::Taxonomy::read() {
            Ok(t) => (t, String::new()),
            Err(e) => (dendro_core::taxonomy::Taxonomy::default(), e),
        };
        let strs = |v: &[String]| v.iter().map(|s| GString::from(s.as_str())).collect::<PackedStringArray>();
        let mut fams = VarDictionary::new();
        for (k, f) in &t.familles {
            let mut d = VarDictionary::new();
            d.set(&"fr".to_variant(), &f.fr.to_variant());
            d.set(&"autres_noms".to_variant(), &strs(&f.autres_noms).to_variant());
            fams.set(&k.to_variant(), &d.to_variant());
        }
        let mut gens = VarDictionary::new();
        for (k, g) in &t.genres {
            let mut d = VarDictionary::new();
            d.set(&"famille".to_variant(), &g.famille.to_variant());
            d.set(&"fr".to_variant(), &g.fr.to_variant());
            d.set(&"ancienne_famille".to_variant(), &g.ancienne_famille.to_variant());
            gens.set(&k.to_variant(), &d.to_variant());
        }
        let mut hybs = VarDictionary::new();
        for (k, h) in &t.hybrides {
            let mut d = VarDictionary::new();
            d.set(&"parents".to_variant(), &strs(&h.parents).to_variant());
            d.set(&"source".to_variant(), &h.source.to_variant());
            hybs.set(&k.to_variant(), &d.to_variant());
        }
        let mut ranks = Array::<VarDictionary>::new();
        for r in &t.rangs {
            let mut d = VarDictionary::new();
            d.set(&"espece".to_variant(), &r.espece.to_variant());
            d.set(&"rang".to_variant(), &r.rang.id().to_variant());
            d.set(&"abrev".to_variant(), &r.rang.abbreviation().to_variant());
            d.set(&"nom".to_variant(), &r.nom.to_variant());
            d.set(&"nom_complet".to_variant(), &r.full_name().to_variant());
            d.set(&"fr".to_variant(), &r.fr.to_variant());
            d.set(&"note".to_variant(), &r.note.to_variant());
            d.set(&"trait".to_variant(), &r.trait_id.to_variant());
            d.set(&"source".to_variant(), &r.source.to_variant());
            ranks.push(&d);
        }
        out.set(&"familles".to_variant(), &fams.to_variant());
        out.set(&"genres".to_variant(), &gens.to_variant());
        out.set(&"hybrides".to_variant(), &hybs.to_variant());
        out.set(&"rangs".to_variant(), &ranks.to_variant());
        out.set(&"erreur".to_variant(), &err.to_variant());
        out
    }
    /// Registry ids of the built-in species (`data/species/<id>.ron`), in index order.
    #[func]
    fn get_species_ids(&self) -> PackedStringArray {
        Backend::species_ids().iter().map(|n| GString::from(n.as_str())).collect()
    }
    /// French menu group of each species (« Feuillus », « Fruitiers », « Résineux »), in index order.
    #[func]
    fn get_species_categories(&self) -> PackedStringArray {
        Backend::species_categories().iter().map(|n| GString::from(n.as_str())).collect()
    }
    /// Index of a species given by registry id or latin binomial, -1 if unknown. Indices shift when a
    /// species file is added: persist ids, not indices.
    #[func]
    fn find_species(&self, id_or_latin: GString) -> i32 {
        dendro_core::Genome::index_of(&id_or_latin.to_string()).map_or(-1, |i| i as i32)
    }
    /// Index of the species shown when nothing is chosen (the oak).
    #[func]
    fn get_default_species(&self) -> i32 {
        dendro_core::Genome::default_index() as i32
    }
    #[func]
    fn get_bedrock_depth_m(&self) -> f64 {
        self.backend.bedrock_depth_m() as f64
    }
    #[func]
    fn get_water_table_depth_m(&self) -> f64 {
        self.backend.water_table_depth_m() as f64
    }
    #[func]
    fn get_horizon_bottoms(&self) -> PackedFloat32Array {
        self.backend.soil_horizons().iter().map(|h| h.0).collect()
    }
    #[func]
    fn get_horizon_kinds(&self) -> PackedInt32Array {
        self.backend.soil_horizons().iter().map(|h| h.1).collect()
    }
    #[func]
    fn get_horizon_water(&self) -> PackedFloat32Array {
        self.backend.soil_horizons().iter().map(|h| h.2).collect()
    }
    #[func]
    fn get_dry_front_m(&self) -> f64 {
        self.backend.dry_front_m() as f64
    }
    #[func]
    fn build_fine_root_mesh(&self) -> Gd<ArrayMesh> {
        mesh_data_to_array_mesh_named(&prof::time("fine_root.build", || self.backend.build_fine_root_mesh()), "fine_root")
    }
    #[func]
    fn advance_days(&mut self, days: f64) -> bool {
        prof::time("sim", || self.backend.advance_days(days))
    }
    /// Time of day 0..1 (0 = midnight): the fraction of a day carried by advance_days.
    #[func]
    fn get_day_fraction(&self) -> f64 {
        self.backend.day_fraction()
    }
    #[func]
    fn get_latitude_deg(&self) -> f64 {
        self.backend.latitude_deg()
    }
    /// Day length (h) today at the site.
    #[func]
    fn get_photoperiod_h(&self) -> f64 {
        self.backend.photoperiod_h()
    }
    #[func]
    fn set_drought(&mut self, active: bool) {
        self.backend.set_drought(active);
    }
    #[func]
    fn get_age_years(&self) -> f64 {
        self.backend.age_years()
    }
    #[func]
    fn get_day_of_year(&self) -> i64 {
        self.backend.day_of_year() as i64
    }
    #[func]
    fn get_year(&self) -> i64 {
        self.backend.year() as i64
    }
    #[func]
    fn get_phase(&self) -> i64 {
        self.backend.phase() as i64
    }
    #[func]
    fn get_height_m(&self) -> f64 {
        self.backend.height_m()
    }
    #[func]
    fn get_trunk_diameter_cm(&self) -> f64 {
        self.backend.trunk_diameter_cm()
    }
    /// Vitality (« État » of the HUD, see `dendro_core::vitality`): `modelled` (bool), `reserve`,
    /// `vigour`, `death_probability` (per year), `cost_ratio`, `dieback` (branches killed last season),
    /// `trunk_alive`, `alive` (stump sprouts count), `death_age` (years, -1 while alive), `cause` (French
    /// label, "" while alive), `standing_dead`, `collapse_in` (years, -1), `collapsed`, `resprouted`,
    /// `bark_beetle_probability` (per year; > 0 only for a host in a crisis year, see `BioticTraits`).
    /// Self-test hook: the trunk dies now of decline (`Simulation::test_trunk_dies`), so the game's
    /// reaction to a dead trunk is tested without growing a tree for decades.
    #[func]
    fn test_trunk_dies(&mut self) {
        self.backend.test_trunk_dies();
    }

    #[func]
    fn get_vitality(&self) -> VarDictionary {
        let v = self.backend.vitality();
        let mut d = VarDictionary::new();
        let mut put = |k: &str, x: Variant| d.set(&k.to_variant(), &x);
        put("modelled", v.modelled.to_variant());
        put("reserve", (v.reserve as f64).to_variant());
        put("vigour", (v.vigour as f64).to_variant());
        put("death_probability", (v.death_probability as f64).to_variant());
        put("bark_beetle_probability", (v.bark_beetle_probability as f64).to_variant());
        put("cost_ratio", (v.cost_ratio as f64).to_variant());
        put("dieback", (v.dieback_branches as i64).to_variant());
        put("trunk_alive", self.backend.trunk_alive().to_variant());
        put("alive", self.backend.is_alive().to_variant());
        put("death_age", v.death_age_years.map_or(-1i64, |a| a as i64).to_variant());
        put("cause", v.cause.label_fr().to_variant());
        put("standing_dead", v.standing_dead.to_variant());
        put("collapse_in", v.collapse_in_years.map_or(-1i64, |a| a as i64).to_variant());
        put("collapsed", v.collapsed.to_variant());
        put("resprouted", v.resprouted.to_variant());
        d
    }
    /// The first trunk is alive (cheap check for the time-lapse: it pauses when the trunk dies).
    #[func]
    fn get_trunk_alive(&self) -> bool {
        self.backend.trunk_alive()
    }
    #[func]
    fn get_crown_radius_m(&self) -> f64 {
        self.backend.crown_radius_m()
    }
    /// Regularity of the crown around the stem, 0..1 (1: the same reach on every side).
    #[func]
    fn get_crown_symmetry(&self) -> f64 {
        self.backend.crown_symmetry()
    }
    #[func]
    fn get_root_depth_m(&self) -> f64 {
        self.backend.root_depth_m()
    }
    #[func]
    fn get_temperature_c(&self) -> f64 {
        self.backend.temperature_c()
    }
    #[func]
    fn get_soil_water(&self) -> f64 {
        self.backend.soil_water()
    }
    #[func]
    fn get_leaf_color(&self) -> Color {
        let c = self.backend.leaf_color();
        Color::from_rgba(c[0], c[1], c[2], c[3])
    }
    #[func]
    fn build_wood_mesh(&self) -> Gd<ArrayMesh> {
        mesh_data_to_array_mesh_named(&prof::time("wood.build", || self.backend.build_wood_mesh()), "wood")
    }
    /// Normal map (RGB8 bytes) of a painted leaf atlas (RGBA8 bytes, `w` x `h`): domed blades, raised veins
    /// (atlas.rs). Used by foliage_hd.gd for the 3-D sprigs.
    #[func]
    fn leaf_normal_map(rgba: PackedByteArray, w: i64, h: i64, relief: f64) -> PackedByteArray {
        PackedByteArray::from(atlas::leaf_normal_map(rgba.as_slice(), w.max(0) as usize, h.max(0) as usize, relief as f32).as_slice())
    }
    /// Whether background builds (`mesh_request`) also lay out the leaf sprigs (`mesh_take` slot 7); off by default.
    #[func]
    fn set_leaf_sprigs(&mut self, on: bool) {
        self.meshes.sprigs = on;
    }
    /// The leaves as instances of a 3-D sprig, card for card the crown of `build_leaf_mesh`: `[cards, twigs]`,
    /// two `PackedFloat32Array` in `MultiMesh.buffer` layout (20 floats per instance: transform, colour, custom;
    /// conventions: `dendro_core::SprigInstances`). Drawn by foliage_hd.gd.
    #[func]
    fn build_leaf_sprigs(&self) -> VarArray {
        surface::sprigs_to_array(&prof::time("leaf.sprigs", || self.backend.live().leaf_sprigs()))
    }
    /// The leaf mesh (crossed cards).
    #[func]
    fn build_leaf_mesh(&self) -> Gd<ArrayMesh> {
        mesh_data_to_array_mesh_named(&prof::time("leaf.build", || self.backend.build_leaf_mesh()), "leaf")
    }
    #[func]
    fn build_root_mesh(&self) -> Gd<ArrayMesh> {
        mesh_data_to_array_mesh_named(&prof::time("root.build", || self.backend.build_root_mesh()), "root")
    }
    /// Flower and fruit cards (alpha 1.0 = flower, 0.5 = fruit); empty when nothing shows.
    #[func]
    fn build_flower_mesh(&self) -> Gd<ArrayMesh> {
        mesh_data_to_array_mesh_named(&prof::time("flower.build", || self.backend.build_flower_mesh()), "flower")
    }
    #[func]
    fn get_flower_version(&self) -> i64 {
        self.backend.flower_version()
    }
    /// Visible bloom 0..1 (opening, full bloom, petal fall).
    #[func]
    fn get_flower_density(&self) -> f64 {
        self.backend.flower_density()
    }
    /// Monotonic bloom progress 0..1 this year (0 before bloom, 1 after petal fall).
    #[func]
    fn get_bloom_progress(&self) -> f64 {
        self.backend.bloom_progress()
    }
    /// Visible fruit 0..1.
    #[func]
    fn get_fruit_density(&self) -> f64 {
        self.backend.fruit_density()
    }
    /// Fruit ripeness 0..1 this year (0 green, 1 ripe).
    #[func]
    fn get_fruit_ripeness(&self) -> f64 {
        self.backend.fruit_ripeness()
    }
    #[func]
    fn get_flower_color(&self) -> Color {
        let c = self.backend.flower_color();
        Color::from_rgba(c[0], c[1], c[2], c[3])
    }
    /// Fruit colour today (green -> ripe red).
    #[func]
    fn get_fruit_color(&self) -> Color {
        let c = self.backend.fruit_color();
        Color::from_rgba(c[0], c[1], c[2], c[3])
    }
    #[func]
    fn get_bark_color(&self) -> Color {
        let c = self.backend.bark_color();
        Color::from_rgba(c[0], c[1], c[2], c[3])
    }
    /// Strength 0..1 of horizontal lenticel bands.
    #[func]
    fn get_bark_lenticels(&self) -> f32 {
        self.backend.bark_lenticels()
    }
    /// Strength 0..1 of deep vertical fissures.
    #[func]
    fn get_bark_fissures(&self) -> f32 {
        self.backend.bark_fissures()
    }
    /// Bark glossiness 0..1.
    #[func]
    fn get_bark_gloss(&self) -> f32 {
        self.backend.bark_gloss()
    }
    /// Scanned bark of adult wood (scan id of `godot/data/ecorces.tsv`), "" for the painted bark.
    #[func]
    fn get_bark_scan(&self) -> GString {
        GString::from(self.backend.bark_scan().as_str())
    }
    #[func]
    fn get_leaf_length_m(&self) -> f32 {
        self.backend.leaf_length_m()
    }
    #[func]
    fn get_leaf_width_m(&self) -> f32 {
        self.backend.leaf_width_m()
    }
    /// Number of leaf lobes (both sides; 0 = unlobed).
    #[func]
    fn get_leaf_lobes(&self) -> i32 {
        self.backend.leaf_lobes()
    }
    /// Palmately lobed blades (grapevine, currants) rather than pinnate oak lobes.
    #[func]
    fn get_leaf_palmate(&self) -> bool {
        self.backend.leaf_palmate()
    }
    /// Leaflets of a palmately compound leaf (horse chestnut); 0 = simple leaf.
    #[func]
    fn get_leaf_leaflets(&self) -> i32 {
        self.backend.leaf_leaflets()
    }
    /// Palmate lobes: share of a lobe cut by the sinuses (0 = default).
    #[func]
    fn get_leaf_lobe_depth(&self) -> f32 {
        self.backend.leaf_lobe_depth()
    }
    /// The leaflets sit in pairs along a rachis (odd-pinnate: ash, walnut).
    #[func]
    fn get_leaf_pinnate_leaflets(&self) -> bool {
        self.backend.leaf_pinnate_leaflets()
    }
    /// Width / length of one leaflet of a compound leaf (0 = default).
    #[func]
    fn get_leaf_leaflet_aspect(&self) -> f32 {
        self.backend.leaf_leaflet_aspect()
    }
    /// Leaves per node: 1 alternate, 2 opposite (the painted shoots of the leaf atlas).
    #[func]
    fn get_leaves_per_node(&self) -> i32 {
        self.backend.leaves_per_node()
    }
    /// Leaf margin serration 0..1.
    #[func]
    fn get_leaf_serration(&self) -> f32 {
        self.backend.leaf_serration()
    }
    /// Leaf arrangement for the leaf texture: (leaves per shoot, tip
    /// bunching 0..1, petiole / blade length ratio, droop 0..1).
    #[func]
    fn get_leaf_arrangement(&self) -> Vector4 {
        let a = self.backend.leaf_arrangement();
        Vector4::new(a[0], a[1], a[2], a[3])
    }
    /// Earlywood / latewood contrast 0..1 for the ring view (1 = ring-porous oak).
    /// Leaf form of the species: 0 broad leaf, 1 needle, 2 scale (foliage texture).
    #[func]
    fn get_leaf_type(&self) -> i32 {
        self.backend.leaf_type()
    }
    /// Foliage card size in leaf (needle) lengths.
    #[func]
    fn get_leaf_cluster_size(&self) -> f32 {
        self.backend.leaf_cluster_size()
    }
    /// The species keeps green foliage over winter (several leaf cohorts).
    #[func]
    fn get_evergreen(&self) -> bool {
        self.backend.evergreen()
    }
    /// Size of one flower cluster (cm): a catkin, a raceme, a tuft.
    #[func]
    fn get_flower_cluster_cm(&self) -> f32 {
        self.backend.flower_cluster_cm()
    }
    /// Fruit kind: 0 fleshy, 1 nut, 2 samara, 3 pendent cone, 4 erect cone, 5 aril, 6 hip, 7 nutlets, 8 acorns
    /// (fruit texture).
    #[func]
    fn get_fruit_kind(&self) -> i32 {
        self.backend.fruit_kind()
    }
    /// Size of one fruit card (cm): large fleshy fruits (apple, pear) get a single-fruit texture.
    #[func]
    fn get_fruit_cluster_cm(&self) -> f32 {
        self.backend.fruit_cluster_cm()
    }
    /// Fruits sessile in the leaf axils (painted in the foliage atlas, not as blossom cards).
    #[func]
    fn get_axillary_fruit(&self) -> bool {
        self.backend.axillary_fruit()
    }
    /// Living shoot tips that end in a terminal bud: per tip the tip point, the unit direction of the shoot, its
    /// radius (m) and its length (m), 8 floats (the winter buds, BudView).
    #[func]
    fn get_bud_sites(&self) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.bud_sites().as_slice())
    }
    /// Spines on the husk of the fruit (0: none): the fruit cards show spiny capsules (horse chestnut).
    #[func]
    fn get_fruit_spines(&self) -> i32 {
        self.backend.fruit_spines()
    }
    /// Samara wings (fruit card): 0 a pair, 1 a single long wing (ash), 2 a round wing (elm).
    #[func]
    fn get_samara_shape(&self) -> i32 {
        self.backend.samara_shape()
    }
    /// Paired samaras: angle between the wings (degrees, 0 = default).
    #[func]
    fn get_samara_angle_deg(&self) -> f32 {
        self.backend.samara_angle_deg()
    }
    /// Shape of the blossom cards (flower texture): 0 rounded cluster, 1 erect panicle (« chandelle »), 2 catkin,
    /// 3 hanging raceme, 4 tuft.
    #[func]
    fn get_blossom_shape(&self) -> i32 {
        self.backend.blossom_shape()
    }
    /// Diameter of one fruit (cm): a cluster holds a single fruit when it is not much larger.
    #[func]
    fn get_fruit_diameter_cm(&self) -> f32 {
        self.backend.fruit_diameter_cm()
    }
    #[func]
    fn get_ring_contrast(&self) -> f32 {
        self.backend.ring_contrast()
    }
    #[func]
    fn get_ring_widths(&self) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.ring_widths_mm().as_slice())
    }
    #[func]
    fn get_ring_stress(&self) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.ring_stress().as_slice())
    }
    #[func]
    fn get_ring_earlywood_fraction(&self) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.ring_earlywood_fraction().as_slice())
    }
    #[func]
    fn get_ring_forced_drought(&self) -> PackedByteArray {
        PackedByteArray::from(self.backend.ring_forced_drought().as_slice())
    }
    #[func]
    fn get_root_spread_m(&self) -> f64 {
        self.backend.root_spread_m()
    }
    /// `[r_max, depth(sector 0, bin 0), ...]`: max root depth (m, 0 = none) on a polar grid of
    /// `sectors` azimuth sectors (atan2(z, x), sector-major) x `bins` radial bins out to r_max.
    #[func]
    fn get_root_envelope(&self, sectors: i64, bins: i64) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.root_envelope(sectors.clamp(1, 256) as usize, bins.clamp(1, 256) as usize).as_slice())
    }
    /// Root water uptake (= transpiration) of the last simulated day, mm/day.
    #[func]
    fn get_water_uptake_mm(&self) -> f64 {
        self.backend.water_uptake_mm()
    }
    /// Triplets per soil layer, top down: bottom depth (m), uptake (mm/day), root density 0..1.
    #[func]
    fn get_uptake_profile(&self) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.uptake_profile().as_slice())
    }
    #[func]
    fn get_leaf_density(&self) -> f64 {
        self.backend.leaf_density()
    }
    #[func]
    fn get_wood_version(&self) -> i64 {
        self.backend.wood_version()
    }
    #[func]
    fn get_leaf_version(&self) -> i64 {
        self.backend.leaf_version()
    }
    #[func]
    fn get_root_version(&self) -> i64 {
        self.backend.root_version()
    }
    /// The day's flows in real units (L/day, g C/day, g/day), keyed by name (see backend `flux_values`).
    #[func]
    fn get_flux(&self) -> VarDictionary {
        let mut d = VarDictionary::new();
        for (k, v) in self.backend.flux_values() {
            d.set(&k.to_variant(), &(v as f64).to_variant());
        }
        d
    }
    /// Flow paths: `[shoot ribbons, root ribbons, hypha ribbons (ArrayMesh, see FluxGeometry::ribbon_mesh),
    /// gas site positions (PackedVector3Array), gas site (kind 0 leaf / 1 wood / 2 root, weight) pairs
    /// (PackedFloat32Array)]`.
    #[func]
    fn build_flux_geometry(&self) -> VarArray {
        use dendro_core::{FluxGeometry, GasSiteKind};
        let g = prof::time("flux.build", || self.backend.flux_geometry());
        let mut a = VarArray::new();
        a.push(&mesh_data_to_array_mesh_named(&FluxGeometry::ribbon_mesh(&g.shoot_paths, 0.0), "flux").to_variant());
        a.push(&mesh_data_to_array_mesh_named(&FluxGeometry::ribbon_mesh(&g.root_paths, 0.5), "flux").to_variant());
        a.push(&mesh_data_to_array_mesh_named(&FluxGeometry::ribbon_mesh(&g.hyphae, 1.0), "flux").to_variant());
        let pos: PackedVector3Array = g.gas_sites.iter().map(|s| Vector3::new(s.pos[0], s.pos[1], s.pos[2])).collect();
        let info: PackedFloat32Array = g
            .gas_sites
            .iter()
            .flat_map(|s| {
                let k = match s.kind {
                    GasSiteKind::Leaf => 0.0,
                    GasSiteKind::Wood => 1.0,
                    GasSiteKind::Root => 2.0,
                };
                [k, s.weight]
            })
            .collect();
        a.push(&pos.to_variant());
        a.push(&info.to_variant());
        a
    }
    /// Profiler of the binding (bench, `DENDRO_PROFILE=1`): `{key: Vector3(total ms, calls, longest call ms)}` accumulated
    /// since the last call (sim stepping, `<mesh>.build` / `.convert` / `.upload`, `flux.build`).
    #[func]
    fn prof_take(&self) -> VarDictionary {
        let mut d = VarDictionary::new();
        for (k, ms, n, max) in prof::take() {
            d.set(&k.to_variant(), &Vector3::new(ms as f32, n as f32, max as f32).to_variant());
        }
        d
    }

    /// Starts building the meshes of `kinds` (bit mask: 1 wood, 2 leaves, 4 roots + fine roots, 8 flowers)
    /// on the worker thread, from a copy of the tree as it is now. Returns false (nothing started) while a
    /// build is running or its result has not been taken yet.
    #[func]
    fn mesh_request(&mut self, kinds: i64) -> bool {
        let b = &self.backend;
        let versions = [b.wood_version(), b.leaf_version(), b.root_version(), b.flower_version()];
        let sim = self.backend.live();
        prof::time("async.request", || self.meshes.request(sim, kinds as u32, versions))
    }

    /// Mask of the kinds of a finished build waiting to be taken (0 = none yet).
    #[func]
    fn mesh_poll(&mut self) -> i64 {
        self.meshes.poll() as i64
    }

    /// True while a build runs on the worker thread.
    #[func]
    fn mesh_busy(&self) -> bool {
        self.meshes.busy()
    }

    /// The kinds of `mask` from the finished build (the others stay waiting, see `mesh_poll`): `[kinds mask,
    /// versions (PackedInt64Array: wood, leaf, root, flower, of the snapshot), wood, leaf, roots, fine roots,
    /// flowers]`, the meshes as `ArrayMesh` (null for kinds not taken). Empty when none.
    #[func]
    fn mesh_take(&mut self, mask: i64) -> VarArray {
        let mut a = VarArray::new();
        let Some(b) = self.meshes.take(mask as u32) else { return a };
        if b.millis > 0.0 {
            prof::add_ms("async.worker", b.millis);
        }
        a.push(&(b.kinds as i64).to_variant());
        a.push(&PackedInt64Array::from(&b.versions[..]).to_variant());
        let t0 = std::time::Instant::now();
        let built = |k: usize| b.kinds & (1 << k) != 0;
        let kind_of_slot = [surface::WOOD, surface::LEAF, surface::ROOT, surface::ROOT, surface::FLOWER];
        let slot_surface = [surface::WOOD, surface::LEAF, surface::ROOT, surface::KINDS, surface::FLOWER];
        const KEYS: [&str; 5] = ["install.wood", "install.leaf", "install.root", "install.fine_root", "install.flower"];
        for (slot, &k) in kind_of_slot.iter().enumerate() {
            if built(k) {
                let m = prof::time(KEYS[slot], || surface::to_array_mesh(b.surfaces[slot_surface[slot]].as_ref()));
                a.push(&m.to_variant());
            } else {
                a.push(&Variant::nil());
            }
        }
        // Slot 7 (appended): the leaf sprigs of the same build, `[cards, twigs]` (see `build_leaf_sprigs`).
        match b.sprigs.as_ref() {
            Some(sp) => a.push(&surface::sprigs_to_array(sp).to_variant()),
            None => a.push(&Variant::nil()),
        }
        prof::add("async.install", t0);
        a
    }

    /// Drops the build in flight and any build waiting (call when the shown tree is replaced).
    #[func]
    fn mesh_invalidate(&mut self) {
        self.meshes.invalidate();
    }

    /// Self-test: encodes the current wood, leaf, root, fine-root and flower meshes and the flux ribbons
    /// both in Rust and through Godot's `add_surface_from_arrays`, and compares the stored surfaces
    /// (format, vertex / attribute / index bytes, counts, AABB). Returns "" when identical, else what
    /// differs; "skipped" when the rendering server keeps no surface data (headless).
    #[func]
    fn debug_compare_surfaces(&self) -> GString {
        use godot::classes::RenderingServer;
        let live = self.backend.live();
        let g = live.flux_geometry(dendro_core::FluxBudget::default());
        let meshes = [
            ("wood", live.wood_mesh()),
            ("leaf", live.leaf_mesh()),
            ("root", live.root_mesh()),
            ("fine_root", live.fine_root_mesh()),
            ("flower", live.flower_mesh()),
            ("wound", live.wound_mesh()),
            ("flux", dendro_core::FluxGeometry::ribbon_mesh(&g.root_paths, 0.5)),
            // Layouts without normals (no normal / tangent block), without UVs, without colours.
            ("bare", dendro_core::MeshData {
                positions: vec![[0.0, 0.0, 0.0], [1.0, 0.5, -2.0], [0.25, 3.0, 1.0]],
                colors: vec![[1.0, 0.6, 0.2, 0.5]; 3],
                indices: vec![0, 1, 2],
                ..Default::default()
            }),
            ("normals_only", dendro_core::MeshData {
                positions: vec![[0.0, 0.0, 0.0], [1.0, 0.5, -2.0], [0.25, 3.0, 1.0]],
                normals: vec![[0.0, 0.0, -1.0], [-0.6, -0.8, 0.0], [0.0, -1.0, 0.0]],
                indices: vec![0, 2, 1],
                ..Default::default()
            }),
        ];
        let mut rs = RenderingServer::singleton();
        let mut report = Vec::new();
        let mut compared = 0;
        for (name, m) in meshes.iter() {
            if m.is_empty() {
                continue;
            }
            let ours = surface::to_array_mesh(Some(&surface::encode(m)));
            let godot = mesh_data_to_array_mesh_godot(m);
            let a = rs.mesh_get_surface(ours.get_rid(), 0);
            let b = rs.mesh_get_surface(godot.get_rid(), 0);
            if b.is_empty() || b.get("vertex_data").is_none() {
                continue;
            }
            compared += 1;
            for key in ["format", "primitive", "vertex_count", "index_count", "vertex_data", "attribute_data", "index_data"] {
                if a.get(key) != b.get(key) {
                    report.push(format!("{name}.{key}"));
                }
            }
            if ours.get_aabb() != godot.get_aabb() {
                report.push(format!("{name}.aabb {:?} vs {:?}", ours.get_aabb(), godot.get_aabb()));
            }
        }
        if compared == 0 {
            return GString::from("skipped");
        }
        GString::from(report.join(", ").as_str())
    }

    /// Static mechanics (« Mécanique ») under a steady gust of `wind_speed_ms` at 10 m, today's foliage:
    /// safety factors per failure mode, weakest section, expected failure, critical speeds (m/s, -1 when
    /// above 80 m/s), masses, moments, drag, `saturated_root_fraction` (share of the roots in saturated layers,
    /// which weakens the anchorage). See `dendro_core::mechanics`; cached per day / wood version.
    #[func]
    fn get_mechanics(&mut self, wind_speed_ms: f64) -> VarDictionary {
        let s = prof::time("mech", || self.backend.mechanics(wind_speed_ms.clamp(0.0, 80.0) as f32).clone());
        let mut d = VarDictionary::new();
        let mut put = |k: &str, v: Variant| {
            d.set(&k.to_variant(), &v);
        };
        let crit = |v: Option<f32>| v.map_or(-1.0, |x| x as f64);
        put("wind_ms", (s.wind_speed_ms as f64).to_variant());
        put("leaf_fraction", (s.leaf_fraction as f64).to_variant());
        put("stem_safety", (s.stem_safety as f64).to_variant());
        put("limb_safety", (s.limb_safety as f64).to_variant());
        put("anchorage_safety", (s.anchorage_safety as f64).to_variant());
        put("min_safety", (s.stem_safety.min(s.limb_safety).min(s.anchorage_safety) as f64).to_variant());
        put("expected_mode", (s.expected_failure.code() as i64).to_variant());
        put("expected_label", GString::from(s.expected_failure.label_fr()).to_variant());
        put("critical_stem", crit(s.critical.stem_break).to_variant());
        put("critical_limb", crit(s.critical.limb_break).to_variant());
        put("critical_uproot", crit(s.critical.uprooting).to_variant());
        match s.critical.first() {
            Some((m, v)) => {
                put("first_mode", (m.code() as i64).to_variant());
                put("first_label", GString::from(m.label_fr()).to_variant());
                put("first_speed", (v as f64).to_variant());
            }
            None => {
                put("first_mode", (-1i64).to_variant());
                put("first_label", GString::from("").to_variant());
                put("first_speed", (-1.0f64).to_variant());
            }
        }
        if let Some(w) = s.weakest {
            put("weak_role", (w.role.code() as i64).to_variant());
            put("weak_height_m", (w.height_m as f64).to_variant());
            put("weak_diameter_cm", (w.diameter_cm as f64).to_variant());
            put("weak_safety", (w.safety as f64).to_variant());
            put("weak_decayed", w.decayed.to_variant());
        }
        put("base_moment_knm", (s.base_moment_nm as f64 / 1000.0).to_variant());
        put("critical_moment_knm", (s.critical_turning_moment_nm as f64 / 1000.0).to_variant());
        put("mass_kg", (s.above_ground_mass_kg as f64).to_variant());
        put("wood_mass_kg", (s.wood_mass_kg as f64).to_variant());
        put("leaf_mass_kg", (s.leaf_mass_kg as f64).to_variant());
        put("stem_mass_kg", (s.stem_mass_kg as f64).to_variant());
        put("drag_kn", (s.drag_n as f64 / 1000.0).to_variant());
        put("pressure_height_m", (s.centre_of_pressure_m as f64).to_variant());
        put("crown_area_m2", (s.crown_frontal_area_m2 as f64).to_variant());
        put("crown_cd", (s.crown_drag_coefficient as f64).to_variant());
        put("buckling_safety", (s.buckling_safety as f64).to_variant());
        put("natural_frequency_hz", (s.natural_frequency_hz as f64).to_variant());
        put("damping_ratio", (s.damping_ratio as f64).to_variant());
        put("dynamic_factor", (s.dynamic_factor as f64).to_variant());
        put("top_deflection_m", (s.top_deflection_m as f64).to_variant());
        put("saturated_root_fraction", (self.backend.mechanics_saturated_fraction() as f64).to_variant());
        put("critical_pending", self.backend.mechanics_pending().to_variant());
        d
    }
    /// Safety factor of every shoot segment (node order) of the last `get_mechanics` speed.
    #[func]
    fn get_mechanics_safety(&mut self, wind_speed_ms: f64) -> PackedFloat32Array {
        PackedFloat32Array::from(self.backend.mechanics(wind_speed_ms.clamp(0.0, 80.0) as f32).segment_safety.as_slice())
    }
    /// The wood coloured by safety factor under `wind_speed_ms` (red <= 1, green >= 4; minor wood faded).
    #[func]
    fn build_mechanics_mesh(&mut self, wind_speed_ms: f64) -> Gd<ArrayMesh> {
        let m = prof::time("mech.build", || self.backend.mechanics_mesh(wind_speed_ms.clamp(0.0, 80.0) as f32));
        mesh_data_to_array_mesh_named(&m, "other")
    }
}
