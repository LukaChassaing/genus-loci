//! Arc « potager » API of `TreeSim`: a garden bed (`dendro_core::crop`) —
//! its plants and produce as instances for `godot/scripts/garden_view.gd`,
//! its state for the HUD and the plates, and the gardener's actions (logged
//! and rewindable like a cut).

use crate::TreeSim;
use dendro_core::{CropHabit, GardenAction, HarvestOrgan, ProduceShape, ProduceSurface};
use godot::prelude::*;

/// Floats per plant in `get_bed_plants`.
pub const PLANT_STRIDE: usize = 11;
/// Floats per organ in `get_bed_produce`.
pub const PRODUCE_STRIDE: usize = 13;

fn color(c: [f32; 3]) -> Color {
    Color::from_rgba(c[0], c[1], c[2], 1.0)
}

fn habit_name(h: CropHabit) -> &'static str {
    match h {
        CropHabit::Upright => "upright",
        CropHabit::Bush => "bush",
        CropHabit::Trailing => "trailing",
        CropHabit::Twining => "twining",
        CropHabit::Tendril => "tendril",
        CropHabit::Rosette => "rosette",
        CropHabit::Tuft => "tuft",
        CropHabit::Sympodial => "sympodial",
    }
}

fn organ_name(o: HarvestOrgan) -> &'static str {
    match o {
        HarvestOrgan::Fruit => "fruit",
        HarvestOrgan::Pod => "pod",
        HarvestOrgan::Root => "root",
        HarvestOrgan::Tuber => "tuber",
        HarvestOrgan::Bulb => "bulb",
        HarvestOrgan::Leaves => "leaves",
        HarvestOrgan::Head => "head",
        HarvestOrgan::Shank => "shank",
    }
}

fn shape_name(s: ProduceShape) -> (&'static str, i64) {
    match s {
        ProduceShape::Sphere => ("sphere", 0),
        ProduceShape::Ellipsoid => ("ellipsoid", 0),
        ProduceShape::Ovoid => ("ovoid", 0),
        ProduceShape::Pyriform => ("pyriform", 0),
        ProduceShape::Elongated => ("elongated", 0),
        ProduceShape::Ribbed { lobes } => ("ribbed", lobes as i64),
        ProduceShape::Taproot => ("taproot", 0),
        ProduceShape::Tuber => ("tuber", 0),
        ProduceShape::Bulb => ("bulb", 0),
        ProduceShape::Head => ("head", 0),
        ProduceShape::Bunch => ("bunch", 0),
        ProduceShape::Pod => ("pod", 0),
    }
}

fn surface_name(s: ProduceSurface) -> &'static str {
    match s {
        ProduceSurface::Smooth => "smooth",
        ProduceSurface::Glossy => "glossy",
        ProduceSurface::Bloom => "bloom",
        ProduceSurface::Hairy => "hairy",
        ProduceSurface::Netted => "netted",
        ProduceSurface::Achenes => "achenes",
    }
}

#[godot_api(secondary)]
impl TreeSim {
    /// The species grows on a garden bed (canopy model): draw `get_bed_plants` and
    /// `get_bed_produce`, not the tree meshes (empty for a bed).
    #[func]
    fn is_bed(&self) -> bool {
        self.backend.live().bed().is_some()
    }

    /// Plants of the bed, 11 floats each: x, z (m, bed centred), height (m), ground radius (m),
    /// yaw (rad), development to full cover (0..1), senescence (0..1), frost damage (0..1),
    /// flowering stalk (m), flowering (0/1), twining (0/1).
    #[func]
    fn get_bed_plants(&self) -> PackedFloat32Array {
        let p = self.backend.live().bed_plants(400);
        let mut v: Vec<f32> = Vec::with_capacity(p.len() * PLANT_STRIDE);
        for i in &p {
            v.extend_from_slice(&[i.x, i.z, i.height_m, i.radius_m, i.yaw, i.dev, i.senescence, i.frost, i.stalk_m, i.flowering, i.twining as u8 as f32]);
        }
        PackedFloat32Array::from(&v[..])
    }

    /// Fruits and storage organs of the bed, 13 floats each: position (3, y < 0 underground),
    /// length (m), diameter (m), maturity (0..1), colour (3), tilt (rad), yaw (rad),
    /// underground (0/1), spare (0).
    #[func]
    fn get_bed_produce(&self) -> PackedFloat32Array {
        let p = self.backend.live().bed_produce(3000);
        let mut v: Vec<f32> = Vec::with_capacity(p.len() * PRODUCE_STRIDE);
        for i in &p {
            v.extend_from_slice(&i.pos);
            v.extend_from_slice(&[i.length_m, i.diameter_m, i.maturity]);
            v.extend_from_slice(&i.color);
            v.extend_from_slice(&[i.tilt, i.yaw, i.underground as u8 as f32, 0.0]);
        }
        PackedFloat32Array::from(&v[..])
    }

    /// Drawing traits of the species: produce shape, lobes, size (cm), surface, underground,
    /// leaf colour, habit and harvested organ of the crop, bed size (m). Empty for a tree.
    #[func]
    fn get_produce_traits(&self) -> VarDictionary {
        let sim = self.backend.live();
        let g = sim.genome();
        let mut d = VarDictionary::new();
        let p = &g.produce;
        let (shape, lobes) = shape_name(p.shape);
        d.set("shape", shape);
        d.set("lobes", lobes);
        d.set("length_cm", p.size_cm.0);
        d.set("diameter_cm", p.size_cm.1);
        d.set("surface", surface_name(p.surface));
        d.set("underground", p.underground);
        d.set("leaf_color", color(p.leaf_color));
        d.set("ripe_color", color(p.colour_at(1.0)));
        d.set(
            "leaf_kind",
            match p.leaf_kind {
                dendro_core::LeafKind::Simple => "simple",
                dendro_core::LeafKind::Lobed => "lobed",
                dendro_core::LeafKind::Pinnate => "pinnate",
                dendro_core::LeafKind::Trifoliate => "trifoliate",
                dendro_core::LeafKind::Strap => "strap",
                dendro_core::LeafKind::Feathery => "feathery",
            },
        );
        if let Some(c) = &g.crop {
            d.set("habit", habit_name(c.habit));
            d.set("organ", organ_name(c.harvest.organ));
            d.set("height_max_m", c.height_max_m);
            d.set("legume", c.nitrogen.fixation.is_some());
            // Day of year (1-based) the default gardener sows or plants the bed (the season of its seeds).
            d.set("sowing_doy", c.sowing_doy as i64);
            // Plants on one bed (the population the laboratory averages over).
            d.set("plants_per_bed", (c.density_per_m2 * dendro_core::crop::BED_WIDTH_M * dendro_core::crop::BED_LENGTH_M).round().max(1.0) as i64);
        }
        d.set("bed_width_m", dendro_core::crop::BED_WIDTH_M);
        d.set("bed_length_m", dendro_core::crop::BED_LENGTH_M);
        d
    }

    /// State of the bed for the HUD: bed area (m2), crop in place (species id, BBCH stage, sowing day,
    /// development, cover, height, root depth, standing organ g/m2, harvested g/m2, fruits per
    /// m2, nodules per plant), the default gardener, mulch, the last finished crop (yield t/ha,
    /// end), soil mineral N 0-0.9 m (kg/ha) and the topsoil temperature. Empty for a tree.
    #[func]
    fn get_bed_info(&self) -> VarDictionary {
        let sim = self.backend.live();
        let mut d = VarDictionary::new();
        let Some(b) = sim.bed() else { return d };
        d.set("auto", b.auto);
        d.set("staked", b.staked);
        d.set("mulch", b.soil.mulch);
        d.set("records", b.records.len() as i64);
        d.set("irrigated_mm", b.irrigated_mm);
        d.set("soil_n_kg_ha", sim.soil_mineral_n_to(dendro_core::crop::N_PROFILE_M));
        d.set("tsol_top_c", b.soil.tsol.first().copied().unwrap_or(f32::NAN));
        d.set("nodules", dendro_core::crop::nodules_per_plant(b) as i64);
        d.set("area_m2", dendro_core::crop::BED_WIDTH_M * dendro_core::crop::BED_LENGTH_M);
        if let Some(c) = &b.crop {
            d.set("species", c.species.clone());
            d.set("bbch", sim.crop_bbch().unwrap_or(0) as i64);
            d.set("sow_day", c.sow_day as i64);
            d.set("emerged", c.emergence_day.is_some());
            d.set("dev", c.dev);
            d.set("cover", c.cover * (1.0 - c.frost_loss));
            d.set("height_m", c.height_m);
            d.set("root_depth_m", c.root_depth_m);
            d.set("organ_g_m2", c.organ);
            d.set("harvested_g_m2", c.harvested);
            d.set("fruits_m2", c.fruits.iter().map(|f| f.n).sum::<f32>());
            d.set("flowering", c.flo_day.is_some() && c.mat_day.is_none());
            d.set("flowered", c.flo_day.is_some());
            d.set("ripe", c.mat_day.is_some() || c.first_ripe_day.is_some());
            d.set("bolted", c.bolt_day.is_some());
            d.set("twining", c.twining);
        }
        if let Some(r) = b.records.last() {
            d.set("last_yield_t_ha", r.harvested_g_m2 / 100.0);
            d.set("last_species", r.species.clone());
            d.set("last_end", format!("{:?}", r.end));
            d.set("last_cycle_days", (r.end_day - r.sow_day) as i64);
        }
        d
    }

    /// Soil temperature per layer of the bed (degC), top to bottom; empty for a tree.
    #[func]
    fn get_soil_temperatures(&self) -> PackedFloat32Array {
        PackedFloat32Array::from(&self.backend.live().soil_temperatures()[..])
    }

    /// A gardener's action now (logged, rewindable): "sow" (value = density, 0 = default),
    /// "plant" (transplant), "harvest", "clear", "water" (mm), "mulch" (cover 0..1), "stake"
    /// (value > 0.5 on), "auto" (default gardener on/off). Returns false on a tree.
    #[func]
    fn garden_action(&mut self, name: GString, value: f32) -> bool {
        let a = match name.to_string().as_str() {
            "sow" => GardenAction::Sow { species: 0, density: value, transplant: false },
            "plant" => GardenAction::Sow { species: 0, density: value, transplant: true },
            "harvest" => GardenAction::Harvest,
            "clear" => GardenAction::Clear,
            "water" => GardenAction::Water(value),
            "mulch" => GardenAction::Mulch(value),
            "stake" => GardenAction::Stake(value > 0.5),
            "auto" => GardenAction::Auto(value > 0.5),
            _ => return false,
        };
        self.backend.garden(a)
    }
}
