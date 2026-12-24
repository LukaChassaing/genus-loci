//! Sonde : silhouette d'un arbre isolé (sol par défaut), à comparer aux descriptions sourcées du port (`crown_shape`
//! des jeux de référence) et aux photos.
//!
//! cargo run --release -p dendro-core --example silhouette_probe -- <espece>[,<espece>...] [âges, défaut 20,60,100] [graine, défaut 7]
//!
//! Par âge, le 19 juillet : hauteur H, largeur du feuillage / H, base de la couronne (feuille la plus basse) / H, fût sans grosse
//! branche / H, charpentières, hauteur relative de la plus grande largeur, et le profil : largeur du feuillage
//! (2 x le 90e centile de la distance à l'axe) dans dix tranches de hauteur, du pied au sommet, en part de la plus
//! grande. Un cône a sa plus grande largeur en bas ; un dôme ou un vase, dans la moitié haute.

use dendro_core::{Genome, Simulation};

fn main() {
    let a: Vec<String> = std::env::args().collect();
    let ids: Vec<String> = a.get(1).map(|s| s.split(',').map(String::from).collect()).unwrap_or(vec!["quercus_robur".into()]);
    let ages: Vec<u32> = a.get(2).map(|s| s.split(',').map(|x| x.parse().unwrap()).collect()).unwrap_or(vec![20, 60, 100]);
    let seed: u64 = a.get(3).and_then(|s| s.parse().ok()).unwrap_or(7);
    for id in &ids {
        let g = Genome::by_id(id).unwrap_or_else(|| panic!("espèce inconnue : {id}"));
        let mut s = Simulation::new(g, seed);
        let mut done = 0;
        for &age in &ages {
            s.advance_years(age - done);
            done = age;
            // Mesuré en juillet (jour 200), sur une copie : feuilles déployées.
            let mut s = s.clone();
            s.advance_days(200);
            let h = s.height_m();
            let m = s.shape_metrics();
            let leaves = s.leaf_mesh();
            let wood = s.wood_mesh();
            // Axe du tronc : centre des sommets du bois sous 1,3 m.
            let base: Vec<&[f32; 3]> = wood.positions.iter().filter(|p| p[1] < 1.3).collect();
            let n = base.len().max(1) as f32;
            let (ax, az) = (base.iter().map(|p| p[0]).sum::<f32>() / n, base.iter().map(|p| p[2]).sum::<f32>() / n);
            let mut bands: Vec<Vec<f32>> = vec![Vec::new(); 10];
            let mut low = f32::INFINITY;
            for p in &leaves.positions {
                let y = p[1];
                low = low.min(y);
                let b = ((y / h.max(0.1)) * 10.0).floor().clamp(0.0, 9.0) as usize;
                bands[b].push(((p[0] - ax).powi(2) + (p[2] - az).powi(2)).sqrt());
            }
            let widths: Vec<f32> = bands
                .iter_mut()
                .map(|v| {
                    if v.len() < 8 {
                        return 0.0;
                    }
                    v.sort_by(|x, y| x.total_cmp(y));
                    2.0 * v[v.len() * 9 / 10]
                })
                .collect();
            let wmax = widths.iter().cloned().fold(0.0, f32::max).max(1e-3);
            let imax = widths.iter().position(|&w| w == wmax).unwrap_or(0);
            let profile: Vec<String> = widths.iter().map(|w| format!("{:.0}", 10.0 * w / wmax)).collect();
            println!(
                "{id:26} {age:3} ans  H {h:5.1} m  l/H {:.2}  base {:.2}  fût {:.2}  charp. {:2}  largeur max à {:.2}  profil {}",
                m.crown_width_to_height,
                if low.is_finite() { low / h } else { 0.0 },
                m.clear_bole_m / h,
                m.scaffold_limbs,
                (imax as f32 + 0.5) / 10.0,
                profile.join(" ")
            );
        }
    }
}
