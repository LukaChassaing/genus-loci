//! Les 22 arbres restent identiques bit à bit (arc « fleurs »,
//! docs/fleurs/conception.md §4.4).
//!
//! Valeurs de référence prises sur `main` (commit 7503ad3) avant le premier
//! changement de l'arc, avec `examples/state_hash.rs` (100 ans, graine 42) :
//! `hash` (sortie publique : statistiques, cernes, quatre maillages) et
//! `state` (`Simulation::state_hash()`, état interne). Tout trait nouveau du
//! génome a une valeur neutre par défaut ; ce test prouve qu'elle l'est.

use dendro_core::{Genome, MeshData, Simulation};

const REFERENCE: [(&str, u64, u64); 22] = [
    ("quercus_robur", 0x20cd60a630b86578, 0xb8ebb4e6be8a6a57),
    ("prunus_avium", 0x4b213628e52f293e, 0x0d7d337fbc669c1d),
    ("betula_pendula", 0x14146e4f89c6560b, 0xc1b374718f3a3285),
    ("carpinus_betulus", 0xdee40e8c018e39b1, 0x0409358a5e1514d0),
    ("castanea_sativa", 0xb29f95845a3609f1, 0x88b3dd3d312687af),
    ("quercus_petraea", 0x2ef256288057431d, 0x5536de69e7feb7a0),
    ("acer_pseudoplatanus", 0xd763773d47ab4054, 0xe1dcea308191a2e4),
    ("fraxinus_excelsior", 0x0264bc5ccfa55bb6, 0x9700d006582ba902),
    ("fagus_sylvatica", 0xe5e79c24c75a1b1b, 0x03171dbfdd333cbd),
    ("tilia_cordata", 0x17953aad5e82bca8, 0xa952c8fba8a687de),
    ("corylus_avellana", 0xffad77faab9cbdc9, 0x671cc83bca897354),
    ("juglans_regia", 0x73aac5aaa73a47f9, 0x28142150bba69a70),
    ("pyrus_communis", 0xc9061c1d452c8c52, 0x95ac9182b6b1479e),
    ("malus_domestica", 0x94296645cc6ee04a, 0x97d3b40de102bc95),
    ("prunus_domestica", 0xbfffb0f8c491b48d, 0xe55ca7a7439c3683),
    ("pseudotsuga_menziesii", 0xb65dba62f9348575, 0x6485519219d1b176),
    ("picea_abies", 0xcea94b95f78a3080, 0x9c4084baf29b7978),
    ("taxus_baccata", 0x03981ad444488059, 0x0817d0af93515393),
    ("larix_decidua", 0xcec64dde16eb44f5, 0x7c8960e804bf7109),
    ("pinus_pinaster", 0x6b4403c461c98a7f, 0x1af7c1f0ff9c50f3),
    ("pinus_sylvestris", 0xa36d73015f91d026, 0xae49db1ca6c36f3a),
    ("abies_alba", 0xfd18b1a35959f641, 0x1c4a7a9fab2bca7a),
];

struct Fnv(u64);
impl Fnv {
    fn bytes(&mut self, b: &[u8]) {
        for &x in b {
            self.0 ^= x as u64;
            self.0 = self.0.wrapping_mul(0x100000001b3);
        }
    }
    fn u32(&mut self, v: u32) {
        self.bytes(&v.to_le_bytes());
    }
    fn f32(&mut self, v: f32) {
        self.u32(v.to_bits());
    }
    fn mesh(&mut self, m: &MeshData) {
        self.u32(m.positions.len() as u32);
        m.positions.iter().flatten().for_each(|&v| self.f32(v));
        m.normals.iter().flatten().for_each(|&v| self.f32(v));
        m.uvs.iter().flatten().for_each(|&v| self.f32(v));
        m.colors.iter().flatten().for_each(|&v| self.f32(v));
        m.uv2.iter().flatten().for_each(|&v| self.f32(v));
        m.indices.iter().for_each(|&i| self.u32(i));
    }
}

/// Same two hashes as `examples/state_hash.rs`.
fn hashes(genome: Genome) -> (u64, u64) {
    let mut sim = Simulation::new(genome, 42);
    sim.advance_days(365 * 100);
    let s = sim.stats();
    let mut h = Fnv(0xcbf29ce484222325);
    for v in [s.age_years, s.height_m, s.dbh_cm, s.crown_radius_m, s.root_depth_m, s.root_spread_m] {
        h.f32(v);
    }
    for n in [s.shoot_nodes, s.leafy_shoots, s.root_nodes, s.dead_wood_nodes] {
        h.u32(n as u32);
    }
    for r in sim.rings() {
        h.u32(r.year);
        for v in [r.width_mm, r.earlywood_mm, r.latewood_mm, r.earlywood_fraction, r.water_stress] {
            h.f32(v);
        }
    }
    for m in [&sim.wood_mesh(), &sim.leaf_mesh(), &sim.root_mesh(), &sim.fine_root_mesh()] {
        h.mesh(m);
    }
    (h.0, sim.state_hash())
}

#[test]
fn the_22_trees_are_bit_identical_at_100_years() {
    // Four at a time: the user's machine has four cores and is in use.
    let mut bad = Vec::new();
    for chunk in REFERENCE.chunks(4) {
        let handles: Vec<_> = chunk
            .iter()
            .map(|&(id, hash, state)| std::thread::spawn(move || (id, hash, state, hashes(Genome::by_id(id).expect("tree genome")))))
            .collect();
        for h in handles {
            let (id, hash, state, (gh, gs)) = h.join().expect("thread");
            if gh != hash || gs != state {
                bad.push(format!("{id}: hash {gh:016x} (attendu {hash:016x}), state {gs:016x} (attendu {state:016x})"));
            }
        }
    }
    assert!(bad.is_empty(), "arbres modifiés :\n{}", bad.join("\n"));
}
