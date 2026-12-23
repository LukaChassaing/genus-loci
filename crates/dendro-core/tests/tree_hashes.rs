//! Empreintes bit à bit des plantes, à 100 ans (graine 42).
//!
//! Deux empreintes par plante (méthode de `examples/state_hash.rs`) :
//! - `hash`, la sortie publique : statistiques, cernes, quatre maillages ;
//! - `state`, l'état interne (`Simulation::state_hash()`).
//!
//! Elles prouvent qu'un changement du moteur ne touche que les plantes
//! visées. Tout trait nouveau du génome a une valeur neutre par défaut, et
//! ce test prouve qu'elle l'est.
//!
//! Les valeurs de référence sont dans `tests/golden/hashes_100y.tsv`, une
//! ligne par plante du registre, et non dans le code. Après un changement
//! voulu, on les régénère :
//!
//! ```text
//! DENDRO_BLESS=1 cargo test --release -p dendro-core --test tree_hashes -- --include-ignored
//! ```
//!
//! La commande liste les plantes dont l'empreinte a changé ; le message de
//! commit dit pourquoi. Le fichier se relit dans la revue comme un
//! changement de données.
//!
//! Deux étages (docs/tests/strategie.md) :
//! - à chaque commit, un archétype par catégorie du registre (la première
//!   plante de la catégorie), à coût fixe quel que soit le nombre de plantes ;
//! - au passage complet (`--ignored`, `scripts/test.sh complet`), toutes les
//!   plantes.

use dendro_core::{Genome, MeshData, Simulation};
use std::collections::BTreeMap;
use std::path::PathBuf;

const YEARS: u32 = 100;
const SEED: u64 = 42;

fn golden_path() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/golden/hashes_100y.tsv")
}

/// `id -> (hash, state)` of the golden file (empty if it does not exist).
fn read_golden() -> BTreeMap<String, (u64, u64)> {
    let Ok(text) = std::fs::read_to_string(golden_path()) else {
        return BTreeMap::new();
    };
    text.lines()
        .filter(|l| !l.starts_with('#') && !l.trim().is_empty())
        .map(|l| {
            let f: Vec<&str> = l.split('\t').collect();
            assert_eq!(f.len(), 3, "tests/golden/hashes_100y.tsv: bad line {l:?}");
            let hex = |s: &str| u64::from_str_radix(s, 16).unwrap_or_else(|e| panic!("tests/golden/hashes_100y.tsv: {s:?}: {e}"));
            (f[0].to_string(), (hex(f[1]), hex(f[2])))
        })
        .collect()
}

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
        m.tangents.iter().flatten().for_each(|&v| self.f32(v));
        m.indices.iter().for_each(|&i| self.u32(i));
    }
}

/// Same two hashes as `examples/state_hash.rs`.
fn hashes(genome: Genome) -> (u64, u64) {
    let mut sim = Simulation::new(genome, SEED);
    sim.advance_days(365 * YEARS);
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

/// Hashes of `ids`, as many at a time as there are cores.
fn compute(ids: &[String]) -> BTreeMap<String, (u64, u64)> {
    let n = std::thread::available_parallelism().map_or(4, |n| n.get());
    let mut out = BTreeMap::new();
    for chunk in ids.chunks(n) {
        let hs: Vec<_> = chunk
            .iter()
            .map(|id| {
                let id = id.clone();
                std::thread::spawn(move || {
                    let g = Genome::by_id(&id).unwrap_or_else(|| panic!("{id}: not in the registry"));
                    (id, hashes(g))
                })
            })
            .collect();
        for h in hs {
            let (id, v) = h.join().expect("a plant panicked while growing");
            out.insert(id, v);
        }
    }
    out
}

/// Compares `ids` with the golden file; with `DENDRO_BLESS=1`, rewrites the
/// rows of `ids` instead (the other rows are kept, the rows of plants no
/// longer in the registry are dropped) and lists the plants that changed.
fn check(ids: &[String]) {
    let got = compute(ids);
    // The two tests of this file may bless at the same time: read, merge and
    // write the file under one lock.
    static FILE: std::sync::Mutex<()> = std::sync::Mutex::new(());
    let _guard = FILE.lock().unwrap_or_else(|e| e.into_inner());
    let mut golden = read_golden();
    let mut changed = Vec::new();
    for (id, &(h, s)) in &got {
        match golden.get(id) {
            Some(&(gh, gs)) if gh == h && gs == s => {}
            Some(&(gh, gs)) => changed.push(format!("{id}: hash {h:016x} (attendu {gh:016x}), state {s:016x} (attendu {gs:016x})")),
            None => changed.push(format!("{id}: absente du fichier de référence (hash {h:016x}, state {s:016x})")),
        }
    }
    if std::env::var_os("DENDRO_BLESS").is_some() {
        let registry: std::collections::BTreeSet<&str> = Genome::registry().iter().map(|g| g.id.as_str()).collect();
        golden.retain(|id, _| registry.contains(id.as_str()));
        golden.extend(got);
        let mut text = String::from(
            "# Empreintes à 100 ans, graine 42 : id, hash (sortie publique), state (état interne).\n\
             # Généré par DENDRO_BLESS=1 (crates/dendro-core/tests/tree_hashes.rs) ; ne pas éditer à la main.\n",
        );
        for (id, (h, s)) in &golden {
            // (one line per plant, sorted by id)
            text.push_str(&format!("{id}\t{h:016x}\t{s:016x}\n"));
        }
        std::fs::create_dir_all(golden_path().parent().unwrap()).unwrap();
        std::fs::write(golden_path(), text).unwrap();
        println!("{} plante(s) régénérée(s) :\n{}", changed.len(), changed.join("\n"));
        return;
    }
    assert!(
        changed.is_empty(),
        "{} plante(s) modifiée(s) ; si c'est voulu, régénérer avec DENDRO_BLESS=1 et dire pourquoi dans le commit :\n{}",
        changed.len(),
        changed.join("\n")
    );
}

/// The first plant of each registry category (menu order). Garden beds
/// (`crop` block, canopy model) are left out here as before: their run is
/// checked by `tests/garden.rs`.
fn archetypes() -> Vec<String> {
    let mut seen = Vec::new();
    let mut ids = Vec::new();
    for g in Genome::registry() {
        if g.crop.is_some() || seen.contains(&g.category) {
            continue;
        }
        seen.push(g.category);
        ids.push(g.id.clone());
    }
    ids
}

#[test]
fn archetypes_are_bit_identical_at_100_years() {
    check(&archetypes());
}

#[test]
#[ignore = "passage complet (scripts/test.sh complet) : toutes les plantes, ~0,3 s chacune sur 4 cœurs"]
fn every_plant_is_bit_identical_at_100_years() {
    let ids: Vec<String> = Genome::registry().iter().filter(|g| g.crop.is_none()).map(|g| g.id.clone()).collect();
    check(&ids);
}
