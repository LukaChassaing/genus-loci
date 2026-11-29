//! Bench readings for the shrubs and herbs of the arc « fleurs »
//! (docs/fleurs/conception.md §4.3, `dendro-validate`): called first for
//! those species only (`measure::arc_species`), so every tree is read
//! exactly as before. `None` = the generic table of `eval.rs` applies.
//!
//! * Heights are the largest height of the year (a herb has no aerial part
//!   in winter; a hemicryptophyte's height is that of its flowering stem).
//! * Organ sizes (flower, corolla, hip, inflorescence, flowers per node) are
//!   genome parameters (the renderer draws them), compared as such.
//! * Categories (life form, inflorescence, colour, fruit, phyllotaxis, life
//!   cycle, clonal spread...) are rules: the published category must agree
//!   with the traits of the genome (conception §3.2: a colour is tested by
//!   its category, never by a value).
//! * Two longevities, as decided on 2026-11-29: the genet (`longevity_years`,
//!   the death of the plant) and the stem (`stem_longevity_years`, ages at
//!   death of the stems of a multi-stemmed genet).

use crate::data::Entry;
use crate::eval::{living, SpeciesCtx};
use crate::measure::YearRec;
use crate::verdict::{Measured, Nature};
use dendro_core::{FruitKind, Genome, Inflorescence, LifeCycle, Symmetry};

fn text(e: &Entry) -> String {
    format!("{} {} {}", e.conditions.extra.clone().unwrap_or_default(), e.quote.clone().unwrap_or_default(), e.note.clone().unwrap_or_default()).to_lowercase()
}

fn has(t: &str, kws: &[&str]) -> bool {
    kws.iter().any(|k| t.contains(k))
}

impl SpeciesCtx {
    fn season_h(&self, age: u32) -> Vec<f64> {
        self.year(age, |y| y.season_height_m)
    }
    fn life_season_max(&self, f: impl Fn(&YearRec) -> f64) -> Vec<f64> {
        self.runs.iter().map(|r| living(r).iter().map(&f).fold(f64::MIN, f64::max)).collect()
    }
}

/// Raunkiær life form of the genome, from its traits (French word stem).
pub fn life_form(g: &Genome) -> &'static str {
    match (g.perennation.life_cycle, g.perennation.perennating_bud_height_m) {
        (LifeCycle::Annual, _) => "thérophyte",
        (_, Some(h)) if h <= 0.005 => "hémicryptophyte",
        (_, Some(_)) => "chaméphyte",
        _ => "phanérophyte",
    }
}

/// Colour class of an sRGB colour: white, yellow, pink, red, violet, blue.
pub fn colour_class(c: [f32; 3]) -> &'static str {
    let (r, g, b) = (c[0], c[1], c[2]);
    let mx = r.max(g).max(b);
    let mn = r.min(g).min(b);
    if mn > 0.80 && mx - mn < 0.15 {
        return "blanc";
    }
    let d = (mx - mn).max(1e-4);
    let h = if mx == r {
        60.0 * (((g - b) / d) % 6.0)
    } else if mx == g {
        60.0 * ((b - r) / d + 2.0)
    } else {
        60.0 * ((r - g) / d + 4.0)
    };
    let h = if h < 0.0 { h + 360.0 } else { h };
    match h {
        h if (35.0..75.0).contains(&h) => "jaune",
        h if (200.0..255.0).contains(&h) => "bleu",
        h if (255.0..300.0).contains(&h) => "violet",
        h if (300.0..345.0).contains(&h) || ((0.0..35.0).contains(&h) && mn > 0.45) => "rose",
        _ => "rouge",
    }
}

/// Classes allowed by a published colour text (several words may appear).
fn colour_ok(t: &str, cls: &str) -> bool {
    let words: [(&[&str], &[&str]); 6] = [
        (&["blanc", "white", "weiß", "crème", "cream"], &["blanc", "jaune", "rose"]),
        (&["jaune", "yellow", "gelb"], &["jaune", "blanc"]),
        (&["rose", "pink", "rosa"], &["rose", "rouge", "violet"]),
        (&["rouge", "red", "carmin", "pourpre", "purple", "écarlate"], &["rouge", "rose", "violet"]),
        (&["violet", "lilas", "lilac", "mauve"], &["violet", "bleu", "rose"]),
        (&["bleu", "blue", "blau"], &["bleu", "violet"]),
    ];
    words.iter().any(|(kw, allowed)| has(t, kw) && allowed.contains(&cls))
}

fn inflo_ok(t: &str, i: Inflorescence) -> bool {
    match i {
        Inflorescence::Solitary => has(t, &["solitai", "solitar"]),
        Inflorescence::Corymb => has(t, &["corymb", "ombelle", "umbel", "solitai", "solitar"]),
        Inflorescence::Verticillaster | Inflorescence::Panicle => has(t, &["verticill", "épi", "spica", "pseudospica"]),
        Inflorescence::Raceme | Inflorescence::Spike => has(t, &["grappe", "raceme", "épi", "spike", "axillaire"]),
        Inflorescence::Cluster => false,
    }
}

/// Measurement of an entry of an arc species; `None` = generic table.
pub fn arc_entry(sp: &SpeciesCtx, e: &Entry) -> Option<Measured> {
    let g = &sp.genome;
    let (f, r) = (&g.floral, &g.reproduction);
    let t = text(e);
    let mat = sp.mature_age;
    let age = e.conditions.age_years.map(|a| a.round() as u32);
    let size_cm = if f.flower_size_cm > 0.0 { f.flower_size_cm } else { r.flower_cluster_cm / 3.0 } as f64;
    let fruit_cm = if f.fruit_size_cm > 0.0 { f.fruit_size_cm } else { r.fruit_cluster_cm / 3.0 } as f64;
    let rule = |ok: bool, detail: String, what: &str| Some(Measured::rule(ok, detail, what.to_string(), Nature::Param));
    Some(match e.quantity.as_str() {
        "height_m" => {
            let climbing = has(&t, &["grimp", "climb", "kletter", "sarment", "rambl", "liane"]) && g.habit.self_support < 1.0 && e.max.unwrap_or(0.0) > 1.5;
            let a = age.unwrap_or(mat).min(sp.last_age().max(1));
            let m = if e.spread_kind == "max_record" || e.min.is_none() && e.value.is_none() {
                Measured::values(sp.life_season_max(|y| y.season_height_m), format!("hauteur maximale de l'année, maximum sur {} ans simulés", sp.last_age()), Nature::Emergent)
            } else {
                Measured::values(sp.season_h(a), format!("hauteur maximale de l'année à {a} ans (âge de référence « adulte » du banc)"), Nature::Emergent)
            };
            if climbing {
                m.nc("longueur des tiges grimpantes sur un support : le moteur n'a pas de support (forme E, conception §2.3)")
            } else if has(&t, &["rosette"]) && g.perennation.rosette() {
                m.warn("la hauteur lue est celle de la hampe florale")
            } else {
                m
            }
        }
        "flower_diameter_cm" if f.symmetry == Symmetry::Actinomorphic => Measured::one(size_cm, "paramètre floral.flower_size_cm (diamètre dessiné)", Nature::Param),
        "corolla_length_mm" | "flower_length_mm" => Measured::one(size_cm * 10.0, "paramètre floral.flower_size_cm (longueur de corolle dessinée)", Nature::Param),
        "flowers_per_cluster" => Measured::one(f.flowers_per_node as f64, "paramètre floral.flowers_per_node (fleurs par corymbe ou par verticillastre)", Nature::Param),
        "verticillasters_per_inflorescence" => Measured::one(f.flowering_nodes as f64, "paramètre floral.flowering_nodes", Nature::Param),
        "inflorescence_length_cm" => Measured::one(f.inflorescence_length_cm as f64, "paramètre floral.inflorescence_length_cm", Nature::Param),
        "fruit_length_cm" => Measured::one(fruit_cm * f.fruit_elongation as f64, "paramètres floral.fruit_size_cm x fruit_elongation (fruit dessiné)", Nature::Param),
        "fruit_diameter_cm" => Measured::one(fruit_cm, "paramètre floral.fruit_size_cm (fruit dessiné)", Nature::Param),
        "nutlet_length_mm" => return Some(Measured::not_modeled("nucules non dessinées une à une : seul le calice persistant l'est")),
        "petal_length_mm" => return Some(Measured::not_modeled("longueur des pétales non séparée du diamètre de la fleur")),
        "flowering_flushes_per_year" => {
            if has(&t, &["rabatt", "coupe", "cut"]) {
                return rule(r.rebloom_after_cut > 0.0, format!("rebloom_after_cut = {}", r.rebloom_after_cut), "remontance après coupe des hampes fanées");
            }
            let v: Vec<f64> = sp
                .runs
                .iter()
                .map(|run| {
                    let ys: Vec<f64> = living(run).iter().filter(|y| y.flushes > 0).map(|y| y.flushes as f64).collect();
                    ys.iter().sum::<f64>() / ys.len().max(1) as f64
                })
                .collect();
            Measured::values(v, "floraisons par an (moyenne des années fleuries)", Nature::Emergent)
        }
        "life_form_raunkiaer" => {
            let lf = life_form(g);
            let ok = match lf {
                "phanérophyte" => has(&t, &["phanérophyte", "phanerophyte"]),
                "chaméphyte" => has(&t, &["chaméphyte", "chamaephyte", "chamaeph", "chaméph"]),
                "hémicryptophyte" => has(&t, &["hémicryptophyte", "hemicryptophyte", "emicriptofita"]),
                _ => has(&t, &["thérophyte", "therophyte"]),
            };
            return rule(ok, format!("forme de vie des traits : {lf}"), "type biologique de Raunkiær (traits de pérennation)");
        }
        "life_cycle" => {
            let mono = g.perennation.life_cycle != LifeCycle::Polycarpic;
            let says_mono = has(&t, &["monocarp", "bisannuelle", "zweijährig", "bienn", "rosette la première année"]) && !has(&t, &["polycarp", "pollakanth"]);
            return rule(mono == says_mono, format!("cycle du génome : {:?}", g.perennation.life_cycle), "cycle de vie");
        }
        "phyllotaxis" => return rule(g.habit.leaves_per_node == 2 || !has(&t, &["opposite", "oppos"]), format!("leaves_per_node = {}", g.habit.leaves_per_node), "feuilles opposées"),
        "inflorescence_type" => return rule(inflo_ok(&t, f.inflorescence), format!("inflorescence du génome : {:?}", f.inflorescence), "type d'inflorescence"),
        "flower_colour" => {
            let (c1, c2) = (r.flower_color, f.flower_color_secondary.unwrap_or(r.flower_color));
            let (k1, k2) = (colour_class(c1), colour_class(c2));
            return rule(colour_ok(&t, k1) || colour_ok(&t, k2), format!("catégorie de la couleur du génome : {k1} / {k2}"), "catégorie de couleur (pas une valeur)");
        }
        "staminal_lever" => return rule(f.staminal_lever || !has(&t, &["levier", "hebel", "lever"]), format!("staminal_lever = {}", f.staminal_lever), "levier staminal"),
        "fruit_type" => {
            let ok = match r.fruit_kind {
                FruitKind::Hip => has(&t, &["cynorrhodon", "hip", "fleshy", "charnu"]),
                FruitKind::Nutlets => has(&t, &["sec", "dry", "nucule", "galle"]),
                _ => false,
            };
            return rule(ok, format!("fruit du génome : {:?}", r.fruit_kind), "type de fruit");
        }
        "fruit_persistence_winter" => return rule(r.fruit_overwinter > 0.0, format!("fruit_overwinter = {}", r.fruit_overwinter), "fruits gardés l'hiver"),
        "leaf_habit" => {
            if has(&t, &["sèches", "dry"]) && has(&t, &["basal"]) {
                return Some(Measured::not_modeled("feuilles basales sèches à la floraison : la rosette n'a pas de sénescence propre"));
            }
            let ever = has(&t, &["persist", "evergreen", "immergrün", "sempervir"]);
            return rule(ever == !g.leaf.deciduous, format!("deciduous = {}", g.leaf.deciduous), "feuillage persistant");
        }
        "shoot_cyclicity" => {
            let annual_aerial = matches!(g.perennation.perennating_bud_height_m, Some(h) if h <= 0.005);
            return rule(!has(&t, &["monocyclic"]) || annual_aerial, "partie aérienne annuelle".into(), "pousses monocycliques");
        }
        "clonal_spread" => {
            let clonal = g.habit.sucker_rate > 0.0 || g.habit.layering > 0.0;
            let says_seed_only = has(&t, &["uniquement par graines", "only by seed"]);
            // « mostly by seed, rarely vegetatively »: either reading is right.
            if has(&t, &["rarely", "rarement"]) {
                return rule(true, format!("drageons {} /an, marcottage {}", g.habit.sucker_rate, g.habit.layering), "multiplication végétative (rare)");
            }
            let says_clonal = has(&t, &["stolon", "drageon", "végétativ", "vegetativ", "ausläufer", "colonie", "rhizome", "s'enracinent"]);
            return rule(if says_seed_only { !clonal } else { !says_clonal || clonal }, format!("drageons {} /an, marcottage {}", g.habit.sucker_rate, g.habit.layering), "multiplication végétative");
        }
        "growth_form" => {
            let ok = if has(&t, &["liana", "liane", "couché", "rampant", "kriechend"]) {
                g.habit.self_support < 1.0
            } else if has(&t, &["sous-arbrisseau", "halbstrauch", "subshrub", "keříček", "ligneuse à la base"]) {
                g.habit.secondary_growth && matches!(g.perennation.perennating_bud_height_m, Some(h) if h > 0.005)
            } else if has(&t, &["monocarp"]) {
                g.perennation.life_cycle != LifeCycle::Polycarpic
            } else if has(&t, &["herb", "herbe"]) {
                !g.habit.secondary_growth
            } else if has(&t, &["shrub", "arbuste"]) {
                g.habit.secondary_growth
            } else {
                return Some(Measured::not_measurable("forme de croissance non reconnue par le banc"));
            };
            return rule(ok, format!("forme des traits : {}", g.growth_form.map_or("—", |f| f.label_fr())), "forme de croissance");
        }
        "root_depth_m" => {
            let a = if e.id.ends_with("_y1") { Some(1) } else if e.id.ends_with("_y2") { Some(2) } else { None };
            match a {
                Some(a) => Measured::values(sp.year(a, |y| y.root_depth_m), format!("profondeur racinaire à {a} an(s)"), Nature::Emergent),
                None => Measured::values(sp.life_season_max(|y| y.root_depth_m), "profondeur racinaire maximale sur la vie simulée", Nature::Emergent),
            }
        }
        "shoot_length_cm" if g.habit.multi_stem() => Measured::values(sp.life_season_max(|y| 100.0 * y.longest_new_stem_m), "plus longue tige de l'année (pousse basale), maximum sur la vie", Nature::Emergent),
        "crown_width_m" if g.perennation.rosette() => Measured::values(sp.life_season_max(|y| 2.0 * y.crown_radius_m), "largeur de la rosette ou de la touffe (maximum)", Nature::Emergent).warn("largeur du feuillage lue au 31 décembre"),
        "light_indicator" | "moisture_indicator" => {
            return Some(Measured::not_modeled("valeur indicatrice écologique (Landolt, Ellenberg) : pas une grandeur simulée ; la tolérance à l'ombre ou à la sécheresse du génome en tient lieu"))
        }
        "chromosome_number_2n" | "ploidy" => return Some(Measured::not_modeled("caryologie : la ploïdie du génome est informative (laboratoire, lot F9)")),
        "elevation_belt" | "pollination_syndrome" | "flower_structure" | "leaf_colour" | "leaf_indument" | "flowering_season" => {
            return Some(Measured::not_modeled("catégorie descriptive sans processus dans le moteur"))
        }
        _ => return None,
    })
}
