//! Les 22 arbres restent identiques bit à bit (arc « fleurs »,
//! docs/fleurs/conception.md §4.4).
//!
//! Valeurs de référence prises sur `main` (commit 7503ad3) avant le premier
//! changement de l'arc, avec `examples/state_hash.rs` (100 ans, graine 42) :
//! `hash` (sortie publique : statistiques, cernes, quatre maillages) et
//! `state` (`Simulation::state_hash()`, état interne). Tout trait nouveau du
//! génome a une valeur neutre par défaut ; ce test prouve qu'elle l'est.
//!
//! Changements voulus : le 2026-12-14, le pommier, le poirier et le prunier
//! reçoivent `vertical_vigour` (0,3 : une pousse dressée reçoit une plus
//! grande part de vigueur, docs/sources.md) ; leurs deux valeurs sont
//! reprises après ce changement, les 19 autres arbres restent identiques.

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
    ("pyrus_communis", 0x422ec419fd396612, 0xc782cdc25acb4d46),
    ("malus_domestica", 0xe767f146b3e05a52, 0x5e6f499901d147d0),
    ("prunus_domestica", 0xa46df51a19783951, 0x871d6e076fd6403b),
    ("pseudotsuga_menziesii", 0xb65dba62f9348575, 0x6485519219d1b176),
    ("picea_abies", 0xcea94b95f78a3080, 0x9c4084baf29b7978),
    ("taxus_baccata", 0x03981ad444488059, 0x0817d0af93515393),
    ("larix_decidua", 0xcec64dde16eb44f5, 0x7c8960e804bf7109),
    ("pinus_pinaster", 0x6b4403c461c98a7f, 0x1af7c1f0ff9c50f3),
    ("pinus_sylvestris", 0xa36d73015f91d026, 0xae49db1ca6c36f3a),
    ("abies_alba", 0xfd18b1a35959f641, 0x1c4a7a9fab2bca7a),
];

/// The 27 roses and sages of the arc « fleurs », same two hashes, taken on
/// the base of the arc « potager » (commit 29fd6a8) before its first change
/// (docs/potager/implementation.md).
const FLORA_REFERENCE: [(&str, u64, u64); 27] = [
    ("rosa_canina", 0x29660b621c0ff34c, 0x28c95e1befc94b7e),
    ("salvia_rosmarinus", 0xe2e6c07c5f41e434, 0x02e93d1855b303cc),
    ("rosa_micrantha", 0xc6b30664ebd4d8bd, 0xc5ede7cf73ed52c1),
    ("rosa_gallica", 0xebc474c5eef7ac5a, 0x69bdb0202fe22afa),
    ("rosa_majalis", 0xc9a1b3f2b8d50d57, 0x6f8a8dd279ab78c9),
    ("rosa_pendulina", 0x82ff46ee7668e46e, 0xcb314e7a7cb7de47),
    ("rosa_corymbifera", 0x7bf468301660e0a9, 0xd816007880887424),
    ("rosa_arvensis", 0x073cc845251f869a, 0x3cea7c67f954cffa),
    ("rosa_agrestis", 0x8d8197e7be073639, 0x8083daf6cfbac795),
    ("rosa_glauca", 0xe82c926761a94d23, 0x2165bd36e45d057a),
    ("rosa_spinosissima", 0xee0670936eb63a05, 0x7a33f303e5433c20),
    ("rosa_rubiginosa", 0xe5cea78fe8a3fefb, 0x35fd78b914be1993),
    ("rosa_tomentosa", 0x8d8197e7be073639, 0x8083daf6cfbac795),
    ("rosa_sempervirens", 0x417a84492aa8cc9d, 0x88afd6cc7a9b6814),
    ("rosa_villosa", 0x226765a8bb28de6c, 0x05883af4691c1181),
    ("salvia_lavandulifolia", 0x01d32185aa984c72, 0x8fa34a0224cdde9e),
    ("salvia_fruticosa", 0x40485addba7cbda8, 0xafd2dacb356ca2ed),
    ("salvia_officinalis", 0x05c6bd9078fc7da6, 0xb14d96eb310c41bc),
    ("salvia_argentea", 0x136c892837d5e016, 0xf7c228bd75ec2d96),
    ("salvia_austriaca", 0x276f423d0a671fb0, 0x2514f9ea672d7ad8),
    ("salvia_aethiopis", 0x136c892837d5e016, 0xd6de1aad5cbd570a),
    ("salvia_nemorosa", 0x1cd500c77bb0888f, 0x71a2c0e205984297),
    ("salvia_pratensis", 0x4664bd1815b21d08, 0x710b77e14e09103f),
    ("salvia_verbenaca", 0x1cd500c77bb0888f, 0xafe4d7babadc0bc8),
    ("salvia_glutinosa", 0x901af912a2ad60c3, 0x1ddab9492e80f469),
    ("salvia_sclarea", 0xaf4f79254cc18218, 0xd25ecd325039075b),
    ("salvia_verticillata", 0x1cd500c77bb0888f, 0x9197394cf2cee036),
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

#[test]
fn the_27_roses_and_sages_are_bit_identical_at_100_years() {
    let mut bad = Vec::new();
    for chunk in FLORA_REFERENCE.chunks(4) {
        let handles: Vec<_> = chunk
            .iter()
            .map(|&(id, hash, state)| std::thread::spawn(move || (id, hash, state, hashes(Genome::by_id(id).expect("flora genome")))))
            .collect();
        for h in handles {
            let (id, hash, state, (gh, gs)) = h.join().expect("thread");
            if gh != hash || gs != state {
                bad.push(format!("{id}: hash {gh:016x} (attendu {hash:016x}), state {gs:016x} (attendu {state:016x})"));
            }
        }
    }
    assert!(bad.is_empty(), "roses ou sauges modifiées :\n{}", bad.join("\n"));
}
