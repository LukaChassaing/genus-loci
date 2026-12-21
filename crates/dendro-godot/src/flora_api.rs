//! Arc « fleurs » API of `TreeSim`: flowers placed by the architecture
//! (`dendro_core::floral`), their traits for the front-end templates
//! (`godot/scripts/flower_mesh.gd`), and the stems of a multi-stemmed genet.

use crate::TreeSim;
use dendro_core::{FlowerKind, FlowerPosition, Inflorescence, StemSection, Symmetry};
use godot::prelude::*;

/// Floats per instance in `get_flower_instances`.
pub const FLOWER_STRIDE: usize = 18;

fn color(c: [f32; 3]) -> Color {
    Color::from_rgba(c[0], c[1], c[2], 1.0)
}

#[godot_api(secondary)]
impl TreeSim {
    /// Flowers are placed by the architecture (draw `get_flower_instances`, not the flower cards).
    #[func]
    fn get_floral_architectural(&self) -> bool {
        self.backend.live().floral_architectural()
    }

    /// Every flower, bud and fruit to draw today, 18 floats each: kind (0 flower, 1 fruit), position
    /// (3), facing (3), bearing axis (3), stage (flower: -1..0 bud, 0..1 open; fruit: 0..1 swelling,
    /// 1..2 ripening), size (m), colour (3), second colour (3). Empty for the flower-card species.
    #[func]
    fn get_flower_instances(&self) -> PackedFloat32Array {
        let inst = self.backend.live().flower_instances();
        let mut v: Vec<f32> = Vec::with_capacity(inst.len() * FLOWER_STRIDE);
        for i in &inst {
            v.push(if i.kind == FlowerKind::Fruit { 1.0 } else { 0.0 });
            v.extend_from_slice(&i.pos);
            v.extend_from_slice(&i.facing);
            v.extend_from_slice(&i.axis);
            v.push(i.stage);
            v.push(i.size_m);
            v.extend_from_slice(&i.color);
            v.extend_from_slice(&i.color2);
        }
        PackedFloat32Array::from(&v[..])
    }

    /// Floral traits of the species, for the flower templates and the plates: inflorescence,
    /// symmetry ("actinomorphic" / "zygomorphic"), petal_count, petal shape, lips, stamens, colours
    /// of this individual (OKLCH variation), calyx, fruit size and shape; plus leaves_per_node and
    /// square_stem (habit).
    #[func]
    fn get_floral_traits(&self) -> VarDictionary {
        let sim = self.backend.live();
        let g = sim.genome();
        let (f, r) = (&g.floral, &g.reproduction);
        let mut d = VarDictionary::new();
        let inflo = match f.inflorescence {
            Inflorescence::Cluster => "cluster",
            Inflorescence::Solitary => "solitary",
            Inflorescence::Corymb => "corymb",
            Inflorescence::Raceme => "raceme",
            Inflorescence::Spike => "spike",
            Inflorescence::Verticillaster => "verticillaster",
            Inflorescence::Panicle => "panicle",
        };
        d.set("architectural", f.architectural());
        d.set("inflorescence", inflo);
        d.set("symmetry", if f.symmetry == Symmetry::Zygomorphic { "zygomorphic" } else { "actinomorphic" });
        d.set("terminal", f.flower_position == FlowerPosition::TerminalOnCurrentShoot);
        d.set("petal_count", f.petal_count as i64);
        d.set("petal_width_ratio", f.petal_width_ratio);
        d.set("petal_notch", f.petal_notch);
        d.set("petal_cup", f.petal_cup);
        d.set("lip_ratio", f.lip_ratio);
        d.set("upper_lip_falcate", f.upper_lip_falcate);
        d.set("lower_lip_lobes", f.lower_lip_lobes as i64);
        d.set("stamen_display", f.stamen_display);
        d.set("staminal_lever", f.staminal_lever);
        let (c1, c2) = sim.flower_colors();
        d.set("flower_color", color(c1));
        d.set("flower_color_secondary", color(c2));
        d.set("bract_display", f.bract_display);
        d.set("bract_color", color(f.bract_color));
        d.set("calyx_color", color(f.calyx_color));
        d.set("pedicel_m", f.pedicel_cm * 0.01);
        d.set("fruit_elongation", f.fruit_elongation);
        d.set("sepals_on_fruit", f.sepals_on_fruit);
        d.set("fruit_pendent", f.fruit_pendent);
        d.set("fruit_color_ripe", color(r.fruit_color_ripe));
        // For the botanical plates: how showy the flowers and fruits are (0 = inconspicuous), corolla,
        // flower and fruit sizes (cm, same fallback as the renderer: a third of the cluster), fruit mass.
        d.set("flower_display", r.flower_display);
        d.set("fruit_display", r.fruit_display);
        d.set("showy_corolla", r.showy_corolla);
        d.set("flower_size_cm", if f.flower_size_cm > 0.0 { f.flower_size_cm } else { r.flower_cluster_cm / 3.0 });
        // A large fleshy fruit of a cluster-card species (apple, pear) is one fruit of the card's size, as drawn
        // in 3D (godot/scripts/main.gd); otherwise a third of the cluster.
        let fruit_cm = if f.fruit_size_cm > 0.0 {
            f.fruit_size_cm
        } else if !f.architectural() && r.fruit_kind == dendro_core::FruitKind::Fleshy && r.fruit_cluster_cm >= 5.0 {
            r.fruit_cluster_cm
        } else {
            r.fruit_cluster_cm / 3.0
        };
        d.set("fruit_size_cm", fruit_cm);
        d.set("fruit_mass_g", r.fruit_mass_g);
        // Section and skin of a fleshy fruit (plates only).
        let core = match r.fruit_core {
            dendro_core::FruitCore::Unspecified => "",
            dendro_core::FruitCore::Stone => "stone",
            dendro_core::FruitCore::Pips => "pips",
            dendro_core::FruitCore::Seeds => "seeds",
        };
        d.set("fruit_core", core);
        d.set("fruit_blush", r.fruit_blush);
        d.set("fruit_height_ratio", r.fruit_height_ratio);
        d.set("fruit_neck", r.fruit_neck);
        d.set("fruit_color_unripe", color(r.fruit_color_unripe));
        d.set("fruit_flesh_color", color(r.fruit_flesh_color.unwrap_or([0.95, 0.90, 0.70])));
        d.set("leaves_per_node", g.habit.leaves_per_node as i64);
        d.set("square_stem", g.habit.stem_section == StemSection::Square);
        d
    }

    /// Life form today: alive (the genet), monocarpic / annual life cycle, death_cause (French label).
    #[func]
    fn get_life_info(&self) -> VarDictionary {
        let sim = self.backend.live();
        let g = sim.genome();
        let mut d = VarDictionary::new();
        d.set("alive", sim.is_alive());
        d.set("monocarpic", g.perennation.life_cycle != dendro_core::LifeCycle::Polycarpic);
        d.set("death_cause", sim.vitality().cause.label_fr());
        d
    }

    /// The stems of the genet: living, dead_total, max_basal_diameter_mm (at 10 cm), mean_age_years,
    /// spread_m (farthest stem base from the collar).
    #[func]
    fn get_stem_report(&self) -> VarDictionary {
        let s = self.backend.live().stem_report();
        let mut d = VarDictionary::new();
        d.set("living", s.living as i64);
        d.set("dead_total", s.dead_total as i64);
        d.set("max_basal_diameter_mm", s.max_basal_diameter_mm);
        d.set("mean_age_years", s.mean_age_years);
        d.set("spread_m", s.spread_m);
        d
    }
}
