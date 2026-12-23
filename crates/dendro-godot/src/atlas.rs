//! Carte de normales de l'atlas de feuilles (feuillage HD, foliage_hd.gd).
//!
//! L'atlas peint (albédo gris, alpha = silhouette) donne une hauteur : chaque limbe est bombé (alpha adouci,
//! plus haut au milieu qu'au bord), la nervure et les veines, plus claires dans la peinture, sont en relief.
//! La normale suit le gradient de cette hauteur. Rendu seulement : aucune donnée de la simulation.

/// Normales (RGB8, convention OpenGL : +y vers le haut de l'image) de l'atlas `rgba` (RGBA8, `w` x `h`).
/// `relief` règle la pente (1 = défaut).
pub fn leaf_normal_map(rgba: &[u8], w: usize, h: usize, relief: f32) -> Vec<u8> {
    let n = w * h;
    if w < 3 || h < 3 || rgba.len() < n * 4 {
        return vec![128, 128, 255].repeat(n);
    }
    let alpha: Vec<f32> = (0..n).map(|i| rgba[i * 4 + 3] as f32 / 255.0).collect();
    // Bombé du limbe : alpha flouté deux fois (boîte de rayon ~ 1/170 de la largeur d'une tuile).
    let r = (h / 170).max(2);
    let dome = box_blur(&box_blur(&alpha, w, h, r), w, h, r);
    let height: Vec<f32> = (0..n)
        .map(|i| {
            let a = alpha[i];
            let lum = (rgba[i * 4] as f32 + rgba[i * 4 + 1] as f32 + rgba[i * 4 + 2] as f32) / (3.0 * 255.0);
            // Bombé (racine : un dôme arrondi plutôt qu'un cône) + veines claires en relief.
            a * (0.9 * dome[i].sqrt() + 0.35 * lum)
        })
        .collect();
    let k = relief * h as f32 / 256.0 * 2.5;
    let mut out = vec![0u8; n * 3];
    for y in 0..h {
        let y0 = y.saturating_sub(1);
        let y1 = (y + 1).min(h - 1);
        for x in 0..w {
            let x0 = x.saturating_sub(1);
            let x1 = (x + 1).min(w - 1);
            let dx = height[y * w + x1] - height[y * w + x0];
            let dy = height[y1 * w + x] - height[y0 * w + x];
            // Image y vers le bas, normale +y vers le haut : le signe de dy s'inverse.
            let (nx, ny, nz) = (-dx * k, dy * k, 1.0f32);
            let l = (nx * nx + ny * ny + nz * nz).sqrt();
            let o = (y * w + x) * 3;
            out[o] = ((nx / l * 0.5 + 0.5) * 255.0).round() as u8;
            out[o + 1] = ((ny / l * 0.5 + 0.5) * 255.0).round() as u8;
            out[o + 2] = ((nz / l * 0.5 + 0.5) * 255.0).round() as u8;
        }
    }
    out
}

/// Flou en boîte séparable de rayon `r`, bords répétés.
fn box_blur(src: &[f32], w: usize, h: usize, r: usize) -> Vec<f32> {
    let inv = 1.0 / (2 * r + 1) as f32;
    let mut tmp = vec![0.0f32; src.len()];
    for y in 0..h {
        let row = &src[y * w..(y + 1) * w];
        let mut acc: f32 = (0..=2 * r).map(|i| row[i.saturating_sub(r).min(w - 1)]).sum();
        for x in 0..w {
            tmp[y * w + x] = acc * inv;
            acc += row[(x + r + 1).min(w - 1)] - row[x.saturating_sub(r)];
        }
    }
    let mut out = vec![0.0f32; src.len()];
    for x in 0..w {
        let col = |y: usize| tmp[y * w + x];
        let mut acc: f32 = (0..=2 * r).map(|i| col(i.saturating_sub(r).min(h - 1))).sum();
        for y in 0..h {
            out[y * w + x] = acc * inv;
            acc += col((y + r + 1).min(h - 1)) - col(y.saturating_sub(r));
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    /// Un disque opaque au centre : la normale penche vers l'extérieur sur son bord, à plat au centre et dehors.
    #[test]
    fn dome_normals_point_outward() {
        let (w, h) = (64usize, 64usize);
        let mut rgba = vec![0u8; w * h * 4];
        for y in 0..h {
            for x in 0..w {
                let d = ((x as f32 - 32.0).powi(2) + (y as f32 - 32.0).powi(2)).sqrt();
                if d < 20.0 {
                    rgba[(y * w + x) * 4..(y * w + x) * 4 + 4].copy_from_slice(&[150, 150, 150, 255]);
                }
            }
        }
        let n = leaf_normal_map(&rgba, w, h, 1.0);
        let px = |x: usize, y: usize| n[(y * w + x) * 3] as i32 - 128;
        assert!(px(50, 32) > 10, "bord droit : normale vers +x ({})", px(50, 32));
        assert!(px(14, 32) < -10, "bord gauche : normale vers -x ({})", px(14, 32));
        assert!(px(32, 32).abs() <= 3, "centre à plat ({})", px(32, 32));
        assert!(px(2, 2).abs() <= 1, "hors du limbe à plat");
    }
}
