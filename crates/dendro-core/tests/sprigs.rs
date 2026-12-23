//! Feuillage HD : les rameaux instanciés (`leaf_sprigs`) montrent la même couronne que les cartes plates
//! (`leaf_mesh`), carte pour carte, et leurs tampons suivent la disposition de `MultiMesh.buffer`.
use dendro_core::{Genome, Simulation, SPRIG_STRIDE};

#[test]
fn sprigs_match_the_card_mesh() {
    for (id, years) in [("quercus_robur", 25), ("pinus_sylvestris", 20), ("betula_pendula", 15)] {
        let mut sim = Simulation::new(Genome::by_id(id).expect(id), 11);
        sim.advance_days(365 * years + 200);
        let cards = sim.leaf_mesh();
        let sp = sim.leaf_sprigs();
        assert!(!cards.positions.is_empty(), "{id}: pas de feuilles en été");
        assert_eq!(sp.cards.len() % SPRIG_STRIDE, 0);
        assert_eq!(sp.twigs.len() % SPRIG_STRIDE, 0);
        assert_eq!(sp.card_count() * 4, cards.positions.len(), "{id}: une instance par carte");
        assert!(sp.twig_count() > 0 && sp.twig_count() <= sp.card_count(), "{id}: une ramille par grappe au plus");
        let (m, s2) = sim.leaf_mesh_and_sprigs();
        assert_eq!(m, cards, "{id}: même maillage par les deux chemins");
        assert_eq!(s2, sp);
        for k in 0..sp.card_count() {
            let i = &sp.cards[k * SPRIG_STRIDE..(k + 1) * SPRIG_STRIDE];
            // Base de l'instance (origine) + longueur (axe y) = la carte : son centre est la moyenne de ses 4 sommets.
            let o = [i[3], i[7], i[11]];
            let y = [i[1], i[5], i[9]];
            let x = [i[0], i[4], i[8]];
            let mid: Vec<f32> = (0..3).map(|c| o[c] + 0.5 * y[c]).collect();
            let q = &cards.positions[k * 4..k * 4 + 4];
            for c in 0..3 {
                let centre = q.iter().map(|p| p[c]).sum::<f32>() / 4.0;
                assert!((centre - mid[c]).abs() < 1e-4, "{id}: carte {k} déplacée");
            }
            // Repère orthogonal : x . y = 0, |x| = |y| = côté de la carte.
            let dot: f32 = (0..3).map(|c| x[c] * y[c]).sum();
            let lx: f32 = (0..3).map(|c| x[c] * x[c]).sum::<f32>().sqrt();
            let ly: f32 = (0..3).map(|c| y[c] * y[c]).sum::<f32>().sqrt();
            assert!(dot.abs() < 1e-4 * lx * ly + 1e-7 && (lx - ly).abs() < 1e-4 * ly, "{id}: carte {k} déformée");
            // Lumière codée dans custom.w (4 x centièmes + u0 (+ 2 si miroir)).
            let w = i[19];
            assert!((0.0..=403.0).contains(&w), "{id}: custom.w {w}");
        }
    }
}
