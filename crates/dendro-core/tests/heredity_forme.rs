//! Axes héréditaires de la forme (2026-12-09) : lobes, taille et dentelure des
//! feuilles, taille des fleurs, fleur double, hauteur, étalement. Chaque axe
//! bouge son champ dans le bon sens ; les axes déjà là gardent leurs tirages.

use dendro_core::{Breeding, Genome, Heredity, Simulation};

fn z(v: &[(&str, f32)]) -> Breeding {
    v.iter().map(|(k, x)| (k.to_string(), *x)).collect()
}

fn sp(id: &str) -> Genome {
    Genome::registry()[Genome::index_of(id).unwrap()].clone()
}

fn has(h: &Heredity, g: &Genome, axis: &str) -> bool {
    h.axes_for(g).iter().any(|a| a.id == axis)
}

const NEW_AXES: [&str; 7] = ["lobes_feuille", "taille_feuille", "dentelure", "taille_fleur", "fleur_double", "hauteur", "etalement"];

/// Les onze axes d'avant gardent leur rang, les sept nouveaux viennent après.
#[test]
fn new_axes_are_appended() {
    let ids: Vec<&str> = Heredity::get().axes.iter().map(|a| a.id.as_str()).collect();
    assert_eq!(
        &ids[..11],
        &["precocite", "vigueur", "fruits", "floraison", "recolte", "couleur_fruits", "froid", "secheresse", "couleur_fleurs", "pleureur", "colonnaire"]
    );
    assert_eq!(&ids[11..18], &NEW_AXES);
    for a in &Heredity::get().axes[11..18] {
        assert!(!a.rameau.is_empty() && !a.label_fr.is_empty() && !a.source.is_empty() && !a.ouvert, "{}", a.id);
    }
}

/// Tirages relevés avant l'ajout des axes (graines 7 et 2026 : plante de la
/// grainothèque, puis descendant d'un croisement) : ils ne changent pas.
#[test]
fn existing_axes_keep_their_draws() {
    let h = Heredity::get();
    #[rustfmt::skip]
    let before: [(u64, &str, f32, f32); 22] = [
        (7, "precocite", 0.7477263, -0.34713477), (7, "vigueur", 0.5176537, -0.27628475),
        (7, "fruits", -0.22503462, -0.0396055), (7, "floraison", -0.0099549005, -0.2651438),
        (7, "recolte", -1.528911, 0.6135764), (7, "couleur_fruits", 0.11840569, 1.6415522),
        (7, "froid", 0.40699244, 0.032451153), (7, "secheresse", -0.9393652, -0.34257632),
        (7, "couleur_fleurs", 1.0130315, 0.56997037), (7, "pleureur", 1.0369031, 0.28792772),
        (7, "colonnaire", 1.9286503, 0.5088943),
        (2026, "precocite", 1.532314, -0.4239828), (2026, "vigueur", -0.073504746, -0.8947369),
        (2026, "fruits", -1.6306019, -1.4281213), (2026, "floraison", 0.81240684, 0.14666623),
        (2026, "recolte", -0.26514256, -0.8823477), (2026, "couleur_fruits", -0.59564304, -1.148186),
        (2026, "froid", 1.9895731, 0.76801705), (2026, "secheresse", -1.3238031, -1.2715473),
        (2026, "couleur_fleurs", 1.4000005, 2.4772096), (2026, "pleureur", 0.46170723, 0.83622414),
        (2026, "colonnaire", 0.13029654, 2.27011),
    ];
    for (seed, axis, drawn, kid) in before {
        let s = h.sample(seed, 1);
        let k = h.offspring(&h.midparent(&s, &h.sample(seed + 1, 1)), seed, 1);
        assert_eq!(s[axis], drawn, "graine {seed}, {axis}");
        assert_eq!(k[axis], kid, "graine {seed}, {axis} (descendant)");
    }
}

/// Valeurs nulles sur les nouveaux axes : chaque espèce reste identique.
#[test]
fn zero_on_new_axes_leaves_every_species() {
    let h = Heredity::get();
    let zero = z(&NEW_AXES.map(|a| (a, 0.0)));
    for g in Genome::registry() {
        assert_eq!(&h.express(g, &zero), g, "{}", g.species);
    }
}

/// Lobes : un chêne (10 lobes, les deux côtés) en gagne une paire ; un érable
/// (feuille palmée, 5 lobes) en gagne un ; une feuille sans lobes n'en a pas.
#[test]
fn lobes_feuille() {
    let h = Heredity::get();
    let oak = sp("quercus_robur");
    assert_eq!(h.express(&oak, &z(&[("lobes_feuille", 2.0)])).leaf.lobes, oak.leaf.lobes + 2);
    assert_eq!(h.express(&oak, &z(&[("lobes_feuille", -2.0)])).leaf.lobes, oak.leaf.lobes - 2);
    let maple = sp("acer_pseudoplatanus");
    assert!(h.express(&maple, &z(&[("lobes_feuille", 2.0)])).leaf.lobes > maple.leaf.lobes);
    assert!(has(h, &oak, "lobes_feuille") && has(h, &maple, "lobes_feuille"));
    assert!(!has(h, &sp("prunus_avium"), "lobes_feuille"));
}

/// Taille des feuilles : longueur et largeur du limbe ensemble.
#[test]
fn taille_feuille() {
    let h = Heredity::get();
    let g = sp("prunus_avium");
    let big = h.express(&g, &z(&[("taille_feuille", 2.0)]));
    let small = h.express(&g, &z(&[("taille_feuille", -2.0)]));
    assert!(big.leaf.length_cm > g.leaf.length_cm && big.leaf.width_cm > g.leaf.width_cm);
    assert!(small.leaf.length_cm < g.leaf.length_cm && small.leaf.width_cm < g.leaf.width_cm);
    let ratio = |g: &Genome| g.leaf.length_cm / g.leaf.width_cm;
    assert!((ratio(&big) - ratio(&g)).abs() < 1e-4, "la forme reste");
    assert!(!has(h, &sp("lactuca_sativa"), "taille_feuille"), "pas sur une planche");
}

/// Dentelure : plus dentée, bornée à 1 ; une marge entière (chêne) reste entière.
#[test]
fn dentelure() {
    let h = Heredity::get();
    let g = sp("malus_domestica");
    assert!(h.express(&g, &z(&[("dentelure", 2.0)])).leaf.serration > g.leaf.serration);
    assert!(h.express(&g, &z(&[("dentelure", -2.0)])).leaf.serration < g.leaf.serration);
    for s in Genome::registry() {
        let v = h.express(s, &z(&[("dentelure", 3.0)])).leaf.serration;
        assert!((0.0..=1.0).contains(&v), "{}", s.species);
    }
    assert!(!has(h, &sp("quercus_robur"), "dentelure"));
}

/// Taille des fleurs : la fleur dessinée (diamètre) et le bouquet de cartes.
/// Seulement les corolles colorées.
#[test]
fn taille_fleur() {
    let h = Heredity::get();
    let r = sp("rosa_canina");
    let e = h.express(&r, &z(&[("taille_fleur", 2.0)]));
    assert!(e.floral.flower_size_cm > r.floral.flower_size_cm);
    assert!(e.reproduction.flower_cluster_cm > r.reproduction.flower_cluster_cm);
    let a = sp("malus_domestica");
    assert!(h.express(&a, &z(&[("taille_fleur", 2.0)])).reproduction.flower_cluster_cm > a.reproduction.flower_cluster_cm);
    assert!(h.express(&a, &z(&[("taille_fleur", -2.0)])).reproduction.flower_cluster_cm < a.reproduction.flower_cluster_cm);
    for id in ["rosa_canina", "malus_domestica", "prunus_avium", "salvia_officinalis"] {
        assert!(has(h, &sp(id), "taille_fleur"), "{id}");
    }
    for id in ["quercus_robur", "corylus_avellana", "picea_abies", "solanum_lycopersicum"] {
        assert!(!has(h, &sp(id), "taille_fleur"), "{id}");
    }
}

/// Fleur double : des pétales en plus sur une rose, jamais moins que l'espèce ;
/// pas sur les corolles à lèvres des sauges ni sur les fleurs en bouquet de cartes.
#[test]
fn fleur_double() {
    let h = Heredity::get();
    let step = h.axes.iter().find(|a| a.id == "fleur_double").unwrap().additive;
    let r = sp("rosa_canina");
    let e = h.express(&r, &z(&[("fleur_double", 2.0)]));
    assert_eq!(e.floral.petal_count as f32, r.floral.petal_count as f32 + 2.0 * step);
    assert_eq!(h.express(&r, &z(&[("fleur_double", -2.0)])).floral.petal_count, r.floral.petal_count);
    assert!(has(h, &r, "fleur_double"));
    for id in ["salvia_officinalis", "malus_domestica", "quercus_robur", "vitis_vinifera"] {
        assert!(!has(h, &sp(id), "fleur_double"), "{id}");
        let g = sp(id);
        assert_eq!(h.express(&g, &z(&[("fleur_double", 3.0)])).floral.petal_count, g.floral.petal_count, "{id}");
    }
}

/// Hauteur : entre-nœuds plus longs et limite hydraulique plus loin ; la
/// longueur maximale d'une pousse (Vigueur) ne bouge pas. Le pommier de 12 ans
/// est plus haut.
#[test]
fn hauteur() {
    let h = Heredity::get();
    let g = sp("quercus_robur");
    let e = h.express(&g, &z(&[("hauteur", 2.0)]));
    assert!(e.architecture.internode_length_m > g.architecture.internode_length_m);
    assert!(e.architecture.hydraulic_path_max_m > g.architecture.hydraulic_path_max_m);
    assert_eq!(e.architecture.max_shoot_length_m, g.architecture.max_shoot_length_m);
    let lo = h.express(&g, &z(&[("hauteur", -2.0)]));
    assert!(lo.architecture.hydraulic_path_max_m < g.architecture.hydraulic_path_max_m);
    assert!(!has(h, &sp("salvia_pratensis"), "hauteur"), "pas sur une herbe");

    let a = sp("malus_domestica");
    let grow = |b: Breeding| {
        let mut s = Simulation::new(h.express(&a, &b), 7);
        s.advance_years(12);
        s.height_m()
    };
    let (base, tall) = (grow(Breeding::new()), grow(z(&[("hauteur", 3.0)])));
    assert!(tall > base, "hauteur {tall} contre {base}");
}

/// Étalement : couronne plus large, charpentières plus ouvertes.
#[test]
fn etalement() {
    let h = Heredity::get();
    let g = sp("malus_domestica");
    let e = h.express(&g, &z(&[("etalement", 2.0)]));
    assert!(e.architecture.crown_spread_ratio > g.architecture.crown_spread_ratio);
    assert!(e.architecture.branching_angle_deg > g.architecture.branching_angle_deg);
    let n = h.express(&g, &z(&[("etalement", -2.0)]));
    assert!(n.architecture.crown_spread_ratio < g.architecture.crown_spread_ratio);
    assert!(n.architecture.branching_angle_deg < g.architecture.branching_angle_deg);
    assert!(!has(h, &sp("salvia_pratensis"), "etalement"));
}
