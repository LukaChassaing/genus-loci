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

    /// The same instances, already packed for the two MultiMeshes of `FlowerView`
    /// (`flower_mesh.gd`): `[flowers, fruits, aabb]`, each buffer 16 floats per instance (a 3x4
    /// transform by rows, then the custom data: stage, colour packed r + 256 g + 65536 b, second
    /// colour packed, size). Frame: +Y = facing, +Z = toward the tip of the bearing axis, scaled by the
    /// size. Built here rather than in GDScript: a cherry in bloom carries thousands of flowers and the
    /// GDScript loop took ~16 ms (up to 57 ms) at each change in the time-lapse (bench 2026-12-21).
    #[func]
    fn get_flower_multimesh(&self) -> VarArray {
        let inst = self.backend.live().flower_instances();
        let (mut bf, mut bt) = (Vec::<f32>::new(), Vec::<f32>::new());
        let (mut lo, mut hi) = ([f32::MAX; 3], [f32::MIN; 3]);
        let pack = |c: [f32; 3]| -> f32 {
            let q = |x: f32| (x.clamp(0.0, 1.0) * 255.0).round();
            q(c[0]) + 256.0 * q(c[1]) + 65536.0 * q(c[2])
        };
        for i in &inst {
            let y = Vector3::from_array(i.facing).normalized();
            let ax = Vector3::from_array(i.axis);
            let mut z = ax - y * ax.dot(y);
            if z.length_squared() < 1e-6 {
                z = y.cross(if y.x.abs() < 0.9 { Vector3::new(1.0, 0.0, 0.0) } else { Vector3::new(0.0, 0.0, -1.0) });
            }
            let z = z.normalized();
            let x = y.cross(z);
            let (p, s) = (i.pos, i.size_m);
            let buf = if i.kind == FlowerKind::Fruit { &mut bt } else { &mut bf };
            buf.extend_from_slice(&[
                x.x * s, y.x * s, z.x * s, p[0],
                x.y * s, y.y * s, z.y * s, p[1],
                x.z * s, y.z * s, z.z * s, p[2],
                i.stage, pack(i.color), pack(i.color2), s,
            ]);
            for k in 0..3 {
                lo[k] = lo[k].min(p[k]);
                hi[k] = hi[k].max(p[k]);
            }
        }
        let aabb = if inst.is_empty() {
            Aabb::default()
        } else {
            let lo = Vector3::from_array(lo) - Vector3::splat(0.1);
            Aabb::new(lo, Vector3::from_array(hi) + Vector3::splat(0.1) - lo)
        };
        let mut out = VarArray::new();
        out.push(&PackedFloat32Array::from(&bf[..]).to_variant());
        out.push(&PackedFloat32Array::from(&bt[..]).to_variant());
        out.push(&aabb.to_variant());
        out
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
        d.set("anther_color", color(f.anther_color.unwrap_or([0.96, 0.78, 0.18])));
        d.set("petal_fade", f.petal_fade);
        // Pétale photographié éventuel (godot/art/fleurs/petales/<id>.webp, flower_mesh.gd).
        d.set("species_id", g.id.as_str());
        d.set("anther_size", f.anther_size);
        d.set("stamen_spread", f.stamen_spread);
        d.set("stamen_count", f.stamen_count);
        d.set("petal_eye", f.petal_eye);
        d.set("bract_display", f.bract_display);
        d.set("bract_color", color(f.bract_color));
        d.set("calyx_color", color(f.calyx_color));
        d.set("pedicel_m", f.pedicel_cm * 0.01);
        d.set("flowers_per_node", f.flowers_per_node);
        d.set("fruit_elongation", f.fruit_elongation);
        d.set("sepals_on_fruit", f.sepals_on_fruit);
        d.set("fruit_pendent", f.fruit_pendent);
        d.set("fruit_color_ripe", color(r.fruit_color_ripe));
        // For the botanical plates: how showy the flowers and fruits are (0 = inconspicuous), corolla,
        // flower and fruit sizes (cm, same fallback as the renderer: a third of the cluster), fruit mass.
        d.set("flower_display", r.flower_display);
        d.set("fruit_display", r.fruit_display);
        d.set("showy_corolla", r.showy_corolla);
        d.set("flower_size_cm", g.flower_diameter_cm());
        let (fl3d, fr3d) = sim.blossoms_in_3d();
        d.set("flowers_3d", fl3d);
        d.set("fruits_3d", fr3d);
        let fruit_cm = g.fruit_diameter_cm();
        d.set("fruit_size_cm", fruit_cm);
        d.set("fruit_mass_g", r.fruit_mass_g);
        d.set("flower_cluster_cm", r.flower_cluster_cm);
        d.set("fruit_cluster_cm", r.fruit_cluster_cm);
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
        // Seed or dry fruit sown whole (the « graine » view); empty when not described.
        let mut sd = VarDictionary::new();
        if let Some(k) = r.seed {
            sd.set("length_m", k.length_mm * 0.001);
            sd.set("width_m", k.width_mm * 0.001);
            sd.set("thickness_m", k.thickness_mm * 0.001);
            sd.set("bend", k.bend);
            sd.set("angles", k.angles as i64);
            sd.set("beaks", k.beaks as i64);
            sd.set("ridges", k.ridges);
            sd.set("color", color(k.color));
            sd.set("gloss", k.gloss);
            sd.set("hilum", k.hilum);
            sd.set("hilum_color", color(k.hilum_color));
            sd.set("grain", k.grain);
        }
        d.set("seed", &sd);
        let mut hd = VarDictionary::new();
        if let Some(h) = r.husk {
            hd.set("diameter_m", h.diameter_mm * 0.001);
            hd.set("valves", h.valves as i64);
            hd.set("spines", h.spines as i64);
            hd.set("spine_length_m", h.spine_length_mm * 0.001);
            hd.set("wall_m", h.wall_mm * 0.001);
            hd.set("color_out", color(h.color_out));
            hd.set("color_in", color(h.color_in));
        }
        d.set("husk", &hd);
        // Winter bud (drawn while the tree is leafless); empty when not described.
        let mut bd = VarDictionary::new();
        if let Some(b) = g.leaf.winter_bud {
            bd.set("length_m", b.length_mm * 0.001);
            bd.set("width_m", b.width_mm * 0.001);
            bd.set("color", color(b.color));
            bd.set("gloss", b.gloss);
            bd.set("lateral_scale", b.lateral_scale);
            bd.set("internode_m", g.architecture.internode_length_m);
        }
        d.set("winter_bud", &bd);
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
