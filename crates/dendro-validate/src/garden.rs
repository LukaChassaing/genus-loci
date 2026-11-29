//! Bench readings of the arc « fruits et légumes » (docs/potager/conception.md,
//! `dendro_core::crop`): called first for the crops on a bed (genome with a
//! `crop` block) and for the potager observables of the small fruits
//! (category `SmallFruit`, bud model), so the trees and the flowers are read
//! exactly as before. `None` = the arc « fleurs » table or the generic table
//! applies.
//!
//! * Crop runs: four years of the default gardener (`measure::run_crop`):
//!   heights, roots, yields, dates and nitrogen of every crop that left the
//!   bed.
//! * Cycle lengths published for another sowing month (FAO-56 table 11) are
//!   re-run with a crop sown on the 1st of that month (`crop_sown_on`).
//! * Emergence times published at a soil temperature (Harrington) are read
//!   through the bed's germination sum at that constant temperature.
//! * A value that a genome file declares calibrated on an entry (comment
//!   « calib » citing `[id]`) is marked as calibration: it is not a test.

use crate::data::Entry;
use crate::eval::{living, SpeciesCtx};
use crate::measure::YearRec;
use crate::verdict::{Measured, Nature};
use dendro_core::{crop, CropEnd, Genome, LifeCycle, SpeciesCategory};

fn text(e: &Entry) -> String {
    format!(
        "{} {} {} {}",
        e.conditions.site.clone().unwrap_or_default(),
        e.conditions.extra.clone().unwrap_or_default(),
        e.quote.clone().unwrap_or_default(),
        e.note.clone().unwrap_or_default()
    )
    .to_lowercase()
}

fn has(t: &str, kws: &[&str]) -> bool {
    kws.iter().any(|k| t.contains(k))
}

/// Ids of the reference entries the genome file declares a calibration on
/// (a comment line containing « calib » and `[id]`).
fn calibrated_ids(id: &str) -> Vec<String> {
    let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join(format!("../../data/species/{id}.ron"));
    let Ok(text) = std::fs::read_to_string(path) else { return Vec::new() };
    let mut out = Vec::new();
    for line in text.lines() {
        let Some(c) = line.split_once("//").map(|x| x.1) else { continue };
        if !c.contains("calib") {
            continue;
        }
        let mut rest = c;
        while let Some(i) = rest.find('[') {
            let Some(j) = rest[i..].find(']') else { break };
            for one in rest[i + 1..i + j].split(',') {
                let one = one.trim();
                if !one.contains(':') && !one.is_empty() {
                    out.push(one.to_string());
                }
            }
            rest = &rest[i + j..];
        }
    }
    out
}

/// First temperature (degC) written « (12.3 °C » or « 20-30 °C » in a text.
fn temp_in(t: &str) -> Option<f32> {
    let i = t.find("°c")?;
    let head = &t[..i];
    let num: String = head.chars().rev().skip_while(|c| *c == ' ').take_while(|c| c.is_ascii_digit() || *c == '.' || *c == ',').collect::<Vec<_>>().into_iter().rev().collect();
    let v: f32 = num.replace(',', ".").parse().ok()?;
    // « 20-30 °C » : the lower bound is the number before the dash.
    let before = head.trim_end().strip_suffix(&num).unwrap_or("");
    if before.ends_with('-') {
        let lo: String = before[..before.len() - 1].chars().rev().take_while(|c| c.is_ascii_digit() || *c == '.').collect::<Vec<_>>().into_iter().rev().collect();
        if let Ok(lo) = lo.parse::<f32>() {
            return Some(0.5 * (lo + v));
        }
    }
    Some(v)
}

/// 0-based day of year of the 1st of the first French month named in `t`.
fn month_start(t: &str) -> Option<u32> {
    const M: [(&str, u32); 12] = [
        ("janvier", 0),
        ("février", 31),
        ("mars", 59),
        ("avril", 90),
        ("mai", 120),
        ("juin", 151),
        ("juillet", 181),
        ("août", 212),
        ("septembre", 243),
        ("octobre", 273),
        ("novembre", 304),
        ("décembre", 334),
    ];
    let i = t.find("semis :").or_else(|| t.find("plantation"))?;
    let tail = &t[i..];
    M.iter().filter_map(|(m, d)| tail.find(m).map(|k| (k, *d))).min_by_key(|x| x.0).map(|x| x.1)
}

fn median(mut v: Vec<f64>) -> f64 {
    v.sort_by(|a, b| a.partial_cmp(b).unwrap());
    if v.is_empty() {
        f64::NAN
    } else {
        v[v.len() / 2]
    }
}

/// Per seed, the median over its crops of `f` (crops that left the bed).
fn per_seed(sp: &SpeciesCtx, f: impl Fn(&dendro_core::CropRecord) -> Option<f64>) -> Vec<f64> {
    sp.runs.iter().filter_map(|r| {
        let v: Vec<f64> = r.crops.iter().filter_map(&f).collect();
        if v.is_empty() {
            None
        } else {
            Some(median(v))
        }
    }).collect()
}

/// Measurement of an entry of the arc « potager », `None` = other tables.
pub fn garden_entry(sp: &SpeciesCtx, e: &Entry) -> Option<Measured> {
    let g = &sp.genome;
    if g.crop.is_some() {
        let m = crop_entry(sp, g, e);
        return Some(if calibrated_ids(&g.id).iter().any(|i| *i == e.id) && m.comparable() { m.calib() } else { m });
    }
    if g.category == SpeciesCategory::SmallFruit {
        return small_fruit_entry(sp, g, e);
    }
    None
}

impl SpeciesCtx {
    /// Per seed, the largest value of `f` over the living years.
    pub fn life_season_max_pub(&self, f: impl Fn(&YearRec) -> f64) -> Vec<f64> {
        self.runs.iter().map(|r| living(r).iter().map(&f).fold(f64::MIN, f64::max)).collect()
    }
}

fn param(v: f64, what: &str) -> Measured {
    Measured::one(v, what.to_string(), Nature::Param)
}

fn crop_entry(sp: &SpeciesCtx, g: &Genome, e: &Entry) -> Measured {
    let c = g.crop.as_ref().unwrap();
    let t = text(e);
    let rule = |ok: bool, detail: String, what: &str| Measured::rule(ok, detail, what.to_string(), Nature::Param);
    match e.quantity.as_str() {
        "crop_kc_ini" => param(c.kc_ini as f64, "paramètre crop.kc_ini (FAO-56)"),
        "crop_kc_mid" if e.id.contains("staked") => param(c.kc_mid_staked.unwrap_or(c.kc_mid) as f64, "paramètre crop.kc_mid_staked"),
        "crop_kc_mid" if has(&t, &["table", "sécher"]) => Measured::not_modeled("raisin de table : la vigne est un petit fruit au modèle par bourgeons"),
        "crop_kc_mid" => param(c.kc_mid as f64, "paramètre crop.kc_mid (FAO-56)"),
        "crop_kc_end" if e.id.contains("dry") => param(c.kc_end as f64, "paramètre crop.kc_end").nc("haricot sec : le génome est un haricot vert, récolté avant la dessiccation"),
        "crop_kc_end" => param(c.kc_end as f64, "paramètre crop.kc_end (FAO-56)"),
        "depletion_fraction_p" => param(c.depletion_p as f64, "paramètre crop.depletion_p (FAO-56)"),
        "height_m" => {
            if has(&t, &["hampe", "scape", "fleur", "bolting", "montée"]) {
                return Measured::not_modeled("hampe florale de la 2e année : le jardinier récolte avant la montée (la montée n'a lieu que si la culture est laissée en place)");
            }
            let v = sp.life_season_max_pub(|y| y.season_height_m);
            let m = Measured::values(v, "hauteur maximale du couvert (paramètre crop.height_max_m atteint à la floraison ou au couvert complet)", Nature::Param);
            if e.id == "fao56_height" && c.kc_mid_staked.is_some() {
                m.nc("la FAO donne la hauteur sans tuteur ; le génome est une tomate tuteurée (1,5-2 m, note 2 de la table 12)")
            } else {
                m
            }
        }
        "root_depth_m" => Measured::values(sp.life_season_max_pub(|y| y.root_depth_m), "profondeur racinaire maximale de la culture (paramètre crop.root_depth_max_m)", Nature::Param),
        "germination_temp_min_c" => param(c.germination.tmin_c as f64, "paramètre crop.germination.tmin_c (température du sol)"),
        "germination_temp_opt_c" => param(c.germination.topt_c as f64, "paramètre crop.germination.topt_c"),
        "germination_temp_max_c" => param(c.germination.tmax_c as f64, "paramètre crop.germination.tmax_c"),
        "emergence_days" => match temp_in(&t) {
            Some(ts) if has(&t, &["sol à", "°f", "sol"]) => match crop::emergence_days_at(c, ts) {
                Some(d) => Measured::one(d as f64, format!("jours de levée à {ts:.1} °C de sol constants (somme de germination du génome)"), Nature::Emergent),
                None => Measured::forced(crate::verdict::Cat::Out, format!("pas de levée à {ts:.1} °C (sous le minimum de germination du génome)")),
            },
            _ => Measured::values(
                per_seed(sp, |r| r.emergence_day.map(|d| (d - r.sow_day) as f64)),
                "jours du semis à la levée, jardinier par défaut, climat de Rennes",
                Nature::Emergent,
            ),
        },
        "base_temp_development_c" => param(c.tdmin_c as f64, "paramètre crop.tdmin_c (STICS)"),
        "max_temp_development_c" => param(c.tdmax_c as f64, "paramètre crop.tdmax_c (STICS)"),
        "base_temp_growth_c" => rule(
            e.min.is_none_or(|v| (v - c.tcmin_c as f64).abs() < 0.05) && e.max.is_none_or(|v| (v - c.tcmax_c as f64).abs() < 0.05),
            format!("tcmin {} °C, tcmax {} °C", c.tcmin_c, c.tcmax_c),
            "seuils de croissance STICS du génome",
        ),
        "growth_temp_range_c" => rule(
            e.min.is_none_or(|v| (v - c.tcmin_c as f64).abs() <= 2.0) && e.max.is_none_or(|v| (v - c.tcmax_c as f64).abs() <= 3.0),
            format!("croissance de {} à {} °C", c.tcmin_c, c.tcmax_c),
            "bornes de croissance du génome",
        ),
        "growth_temp_opt_c" => {
            let (a, b) = (e.min.or(e.value).unwrap_or(f64::NAN), e.max.or(e.value).unwrap_or(f64::NAN));
            rule(c.tcopt_c.0 as f64 <= b + 0.5 && c.tcopt_c.1 as f64 >= a - 0.5, format!("plateau de croissance {}-{} °C", c.tcopt_c.0, c.tcopt_c.1), "plateau de croissance qui recoupe la plage publiée")
        }
        "thermal_time_stage" => {
            let (v, what) = if e.id.contains("lax") {
                (c.stlevlax, "paramètre crop.stlevlax")
            } else if e.id.contains("drp") {
                (c.stlevdrp, "paramètre crop.stlevdrp")
            } else {
                (c.stlevflo, "paramètre crop.stlevflo")
            };
            param(v as f64, what)
        }
        "fruit_growth_thermal_time" => match &c.fruits {
            Some(f) => param(f.dureefruit_gdd as f64, "paramètre crop.fruits.dureefruit_gdd"),
            None => Measured::not_modeled("pas de train de fruits pour ce génome"),
        },
        "inflorescences_per_plant" => match &c.fruits {
            Some(f) => param(f.nbinflo as f64, "paramètre crop.fruits.nbinflo"),
            None => Measured::not_modeled("pas de train de fruits"),
        },
        "fruit_set_temp_c" => match &c.fruits {
            Some(f) => rule(
                e.min.is_none_or(|v| (v - f.set_temp_c.0 as f64).abs() < 0.05) && e.max.is_none_or(|v| (v - f.set_temp_c.1 as f64).abs() < 0.05),
                format!("nouaison pleine de {} à {} °C", f.set_temp_c.0, f.set_temp_c.1),
                "plage de nouaison du génome",
            ),
            None => Measured::not_modeled("pas de train de fruits"),
        },
        "flower_abortion_temp_c" => match c.fruits.as_ref().and_then(|f| f.abortion_night_c.or(f.abortion_tmax_c)) {
            Some(v) => param(v as f64, "paramètre crop.fruits.abortion_*_c"),
            None => Measured::not_modeled("avortement des fleurs à la chaleur non simulé pour une culture à gousses récoltées en une fois"),
        },
        "fruit_mass_g" => match &c.fruits {
            Some(f) if e.spread_kind == "max_record" || has(&t, &["record", "légende"]) => {
                param(f.mass_g as f64, "paramètre crop.fruits.mass_g").nc("record de concours, pas un fruit de potager")
            }
            Some(f) if e.id.contains("winter") || has(&t, &["melon d'hiver"]) => param(f.mass_g as f64, "paramètre crop.fruits.mass_g").nc("melon d'hiver ; le génome est un melon charentais"),
            Some(f) => param(f.mass_g as f64, "paramètre crop.fruits.mass_g (masse maximale d'un fruit)"),
            None => Measured::not_modeled("pas de train de fruits"),
        },
        "storage_organ_mass_g" => Measured::values(
            per_seed(sp, |r| (r.end == CropEnd::Harvested && r.harvested_g_m2 > 0.0).then(|| (r.harvested_g_m2 / r.density.max(1e-3)) as f64)),
            "masse récoltée par plante (moyenne de la planche)",
            Nature::Emergent,
        ),
        "harvest_index_max" => param(c.harvest.irmax as f64, "paramètre crop.harvest.irmax (STICS)"),
        "yield_t_ha" => {
            let m = Measured::values(per_seed(sp, |r| Some(r.harvested_g_m2 as f64 / 100.0)), "rendement de la planche (t/ha de matière fraîche), jardinier par défaut, climat de Rennes", Nature::Emergent);
            if has(&t, &["plein champ"]) {
                m
            } else if has(&t, &["serre"]) {
                m.nc("rendement de serre ; la planche est en plein air")
            } else if e.id.contains("cauliflower") {
                m.nc("chou-fleur ; le génome est le groupe du chou cabus")
            } else if has(&t, &["petits pois"]) || e.id.contains("petits_pois") {
                m.nc("pois frais (petits pois) ; le génome est un pois récolté sec")
            } else if e.id.contains("pole") {
                m.nc("haricot à rames ; le génome par défaut est un haricot nain")
            } else {
                m
            }
        }
        "crop_cycle_days" if e.id.starts_with("absence") => Measured::not_measurable("entrée d'absence"),
        "crop_cycle_days" => {
            if e.min.is_some() && e.value.is_none() {
                // A range of cultivar groups: the default gardener's cycles.
                return Measured::values(per_seed(sp, |r| (r.end != CropEnd::Frost).then(|| (r.end_day - r.sow_day) as f64)), "durée du semis ou de la plantation à la récolte, jardinier par défaut", Nature::Emergent);
            }
            let Some(sow) = month_start(&t) else {
                return Measured::not_measurable("mois de semis non reconnu");
            };
            let v: Vec<f64> = (1..=sp.runs.len() as u64)
                .filter_map(|seed| crate::measure::crop_sown_on(g, seed, sow, c.transplant))
                .filter(|r| r.end != CropEnd::Frost)
                .map(|r| (r.end_day - r.sow_day) as f64)
                .collect();
            Measured::values(v, format!("cycle d'une culture semée ou plantée le 1er du mois de la source (jour {}), climat de Rennes", sow + 1), Nature::Emergent)
                .warn("la FAO donne la durée pour un autre climat (table 11)")
        }
        "planting_to_harvest_days" | "sowing_to_harvest_days" => {
            let m = Measured::values(per_seed(sp, |r| (r.end == CropEnd::Harvested).then(|| (r.end_day - r.sow_day) as f64)), "durée du semis ou de la plantation à la récolte, jardinier par défaut", Nature::Emergent);
            if has(&t, &["sec", "dry", "dessic"]) && c.harvest.organ == crop::HarvestOrgan::Pod && c.twining_trigger_temp_c.is_some() {
                m.nc("haricot sec ; le génome est un haricot vert")
            } else {
                m
            }
        }
        "sowing_to_bulbing_days" => Measured::values(per_seed(sp, |r| r.drp_day.map(|d| (d - r.sow_day) as f64)), "jours du semis au début de la bulbaison (stade drp)", Nature::Emergent),
        "harvest_doy" if !e.id.contains("autumn") && !e.id.contains("winter") => Measured::values(
            per_seed(sp, |r| (r.end == CropEnd::Harvested).then(|| (r.first_harvest_day.unwrap_or(r.end_day) % 365 + 1) as f64)),
            "jour de l'année de la (première) récolte, jardinier par défaut",
            Nature::Emergent,
        ),
        "sowing_doy" if c.transplant => Measured::not_modeled("semis en pépinière : le jardinier par défaut plante des plants (transplanting_doy)"),
        "sowing_doy" | "transplanting_doy" if e.id.contains("autumn") => {
            Measured::rule(true, "seconde saison : le jardinier par défaut sème une fois par an (l'automne est testé par la récolte)", "date de semis d'automne", Nature::Param)
                .nc("le jardinier par défaut ne sème qu'au printemps")
        }
        "harvest_doy" if e.id.contains("autumn") => {
            // Autumn crop: sown on the first day of the published autumn sowing window.
            let Some(sow) = sp_autumn_sowing(&sp.id) else { return Measured::not_measurable("pas de date de semis d'automne publiée") };
            let v: Vec<f64> = (1..=sp.runs.len() as u64)
                .filter_map(|seed| crate::measure::crop_sown_on(g, seed, sow, c.transplant))
                .filter(|r| r.end == CropEnd::Harvested)
                .map(|r| (r.first_harvest_day.unwrap_or(r.end_day) % 365 + 1) as f64)
                .collect();
            Measured::values(v, format!("récolte d'une culture semée au début de la fenêtre d'automne (jour {})", sow + 1), Nature::Emergent)
        }
        "harvest_doy" if e.id.contains("winter") => Measured::values(
            per_seed(sp, |r| (r.end == CropEnd::Harvested).then(|| (r.first_harvest_day.unwrap_or(r.end_day) % 365 + 1) as f64)),
            "jour de la récolte, jardinier par défaut",
            Nature::Emergent,
        )
        .nc("fenêtre de récolte d'hiver : le jardinier par défaut récolte dès la maturité"),
        "sowing_doy" | "transplanting_doy" => rule(
            e.min.is_none_or(|a| c.sowing_doy as f64 >= a) && e.max.is_none_or(|b| c.sowing_doy as f64 <= b) && e.value.is_none_or(|v| (v - c.sowing_doy as f64).abs() <= 15.0),
            format!("jardinier par défaut : jour {}{}", c.sowing_doy, if c.transplant { " (plantation)" } else { " (semis)" }),
            "date du jardinier par défaut dans la plage publiée",
        ),
        "frost_damage_temp_c" => match &c.frost {
            Some(f) => {
                // The organ is named first in the extra (« organe : fleurs... »).
                let organ = e.conditions.extra.clone().unwrap_or_default().to_lowercase();
                let flowers = organ.starts_with("organe : fleur") || organ.starts_with("organe : fleurs");
                let (lo, hi) = match (flowers, f.flowers_c) {
                    (true, Some((a, b))) => (b, a),
                    _ => (f.t90_c, f.t10_c),
                };
                if e.value.is_some() && e.min.is_none() {
                    param(f.tdebgel_c as f64, "paramètre crop.frost.tdebgel_c (début des dégâts)")
                } else {
                    rule(
                        e.min.is_none_or(|v| (v - lo as f64).abs() < 0.05) && e.max.is_none_or(|v| (v - hi as f64).abs() < 0.05),
                        format!("10 % à {hi} °C, 90 % à {lo} °C"),
                        "seuils de gel STICS du génome",
                    )
                }
            }
            None => Measured::not_modeled("aucun seuil de gel dans le génome (espèce rustique : gel non simulé)"),
        },
        "frost_lethal_c" => match &c.frost {
            Some(f) => param(f.tletale_c as f64, "paramètre crop.frost.tletale_c"),
            None => Measured::not_modeled("aucun seuil de gel dans le génome"),
        },
        "cold_damage_temp_c" => Measured::not_modeled("dégâts du froid au-dessus de 0 °C (chilling injury) non simulés"),
        "twining_trigger_temp_c" => match c.twining_trigger_temp_c {
            Some(v) => param(v as f64, "paramètre crop.twining_trigger_temp_c"),
            None => Measured::not_modeled("pas de port volubile"),
        },
        "n_fixation_share" => Measured::values(
            per_seed(sp, |r| (r.n_fixed + r.n_uptake > 0.0).then(|| (r.n_fixed / (r.n_fixed + r.n_uptake)) as f64)),
            "part de l'azote de la culture venue de la fixation (azote du sol stylisé)",
            Nature::Emergent,
        ),
        "n_fixation_temp_c" => match c.nitrogen.fixation.as_ref() {
            Some(fx) => rule(
                e.min.is_none_or(|v| (v - fx.tempnod_c[1] as f64).abs() < 0.05) && e.max.is_none_or(|v| (v - fx.tempnod_c[2] as f64).abs() < 0.05),
                format!("plateau de fixation {}-{} °C", fx.tempnod_c[1], fx.tempnod_c[2]),
                "plateau de température des nodosités",
            ),
            None => Measured::not_modeled("pas de fixation"),
        },
        "crop_n_demand" => param(c.nitrogen.demand_kg_ha as f64, "paramètre crop.nitrogen.demand_kg_ha"),
        "n_residual_after_crop" => Measured::values(per_seed(sp, |r| Some(r.residue_n as f64)), "azote des résidus rendu à la planche (kg N/ha)", Nature::Emergent),
        "bulbing_photoperiod_h" => match c.induction.as_ref().and_then(|i| i.photoperiod_h) {
            Some(h) if e.id.contains("long") => param(h as f64, "paramètre crop.induction.photoperiod_h (oignon de jours longs)"),
            Some(h) => param(h as f64, "paramètre crop.induction.photoperiod_h").nc("autre type d'oignon (jours intermédiaires ou courts) ; le génome est un oignon de jours longs"),
            None => Measured::not_modeled("pas de seuil de bulbaison"),
        },
        "vernalisation_temp_c" | "vernalisation_opt_temp_c" => match &g.vernalisation {
            Some(v) => param(v.tfroid_c as f64, "paramètre vernalisation.tfroid_c (STICS)"),
            None => Measured::not_modeled("pas de besoin de vernalisation dans le génome"),
        },
        "vernalisation_temp_range_c" => match &g.vernalisation {
            Some(v) => rule(
                e.min.is_none_or(|a| ((v.tfroid_c - v.ampfroid_c) as f64 - a).abs() < 0.05) && e.max.is_none_or(|b| ((v.tfroid_c + v.ampfroid_c) as f64 - b).abs() < 0.05),
                format!("tfroid {} ± {} °C", v.tfroid_c, v.ampfroid_c),
                "plage vernalisante du génome",
            ),
            None => Measured::not_modeled("pas de besoin de vernalisation"),
        },
        "vernalisation_days_required" => match &g.vernalisation {
            Some(v) => param(v.jvc_days as f64, "paramètre vernalisation.jvc_days"),
            None => Measured::not_modeled("pas de besoin de vernalisation"),
        },
        "life_cycle" => {
            let biennial = has(&t, &["bisannuelle", "biennial", "bienn", "zweijährig"]) && !has(&t, &["rarement bisannuelle", "rarely biennial"]);
            let mono = g.perennation.life_cycle != LifeCycle::Annual;
            rule(biennial == mono, format!("cycle du génome : {:?}", g.perennation.life_cycle), "annuelle ou bisannuelle")
        }
        "bbch_stage_definition" => rule(true, "table de traduction BBCH du jeu (crop::bbch : 41-49 organe récolté)".into(), "stade BBCH affiché"),
        "soil_ph_range" => Measured::not_modeled("pas de réponse au pH pour les cultures de planche (seuls les petits fruits en ont une)"),
        "native_range" => Measured::not_modeled("aire d'origine : pas une grandeur simulée"),
        "cloves_per_bulb" => Measured::not_modeled("caïeux non simulés (bulbe d'un seul tenant)"),
        "root_fraction_top_30cm" => Measured::not_modeled("répartition verticale des racines d'une culture stylisée (décroissance linéaire)"),
        "sowing_min_temp_c" | "planting_min_soil_temp_c" | "transplant_min_temp_c" | "sowing_to_transplant_days" => {
            Measured::not_modeled("règle de jardinier (pépinière, date de semis) : le jardinier par défaut suit un calendrier fixe")
        }
        "flower_formation_temp_opt_c" | "vernalisation_need" | "tuberisation_max_night_temp_c" | "tuber_growth_soil_temp_c" => match e.quantity.as_str() {
            "tuberisation_max_night_temp_c" => match c.induction.as_ref().and_then(|i| i.max_night_c) {
                Some(v) => param(v as f64, "paramètre crop.induction.max_night_c"),
                None => Measured::not_modeled("pas de condition de nuit"),
            },
            "tuber_growth_soil_temp_c" => match &c.tuber {
                Some(tb) => rule(
                    e.min.is_none_or(|a| (a - tb.soil_opt_c.0 as f64).abs() < 0.05) && e.max.is_none_or(|b| (b - tb.soil_opt_c.1 as f64).abs() < 0.05),
                    format!("optimum {}-{} °C de sol", tb.soil_opt_c.0, tb.soil_opt_c.1),
                    "température de sol de la tubérisation",
                ),
                None => Measured::not_modeled("pas de tubérisation"),
            },
            _ => Measured::not_modeled("observable sans processus dans le modèle de couvert"),
        },
        q => Measured::not_measurable(format!("observable « {q} » non relié par le banc (arc potager)")),
    }
}

/// 0-based first day of the published autumn sowing window of a species
/// (`civam_sowing_autumn`), read from its reference file.
fn sp_autumn_sowing(id: &str) -> Option<u32> {
    let path = std::path::Path::new(env!("CARGO_MANIFEST_DIR")).join(format!("../../data/validation/{id}.ron"));
    let f = crate::data::load(&path).ok()?;
    let e = f.entries.iter().find(|e| e.id == "civam_sowing_autumn")?;
    e.min.map(|d| (d as u32).saturating_sub(1))
}

fn small_fruit_entry(sp: &SpeciesCtx, g: &Genome, e: &Entry) -> Option<Measured> {
    let t = text(e);
    let rule = |ok: bool, detail: String, what: &str| Some(Measured::rule(ok, detail, what.to_string(), Nature::Param));
    Some(match e.quantity.as_str() {
        "crop_kc_ini" | "crop_kc_mid" | "crop_kc_end" | "depletion_fraction_p" => {
            Measured::not_modeled("petit fruit au modèle par bourgeons : bilan hydrique des arbres (BILJOU), pas de coefficient cultural")
        }
        "crop_cycle_days" | "planting_to_harvest_days" => Measured::not_modeled("cycle de culture : un petit fruit est une plante pérenne au modèle par bourgeons"),
        "yield_t_ha" => Measured::not_modeled("rendement : ni masse des fruits ni densité de plantation dans le modèle par bourgeons"),
        "inflorescences_per_plant" | "dormancy_chilling_requirement" | "photoperiod_threshold_h" | "flower_induction_photoperiod_h" | "flower_inhibition_temp_c" | "anthocyanin_opt_temp_c"
        | "winter_hardiness_c" | "chilling_hours" | "sucker_density_per_m2" | "frost_lethal_c" => {
            Measured::not_modeled("processus de culture STICS ou de pépinière sans équivalent dans le modèle par bourgeons")
        }
        "thermal_time_stage" => Measured::one(g.reproduction.bloom_gdd as f64, "paramètre reproduction.bloom_gdd", Nature::Param)
            .nc("le modèle par bourgeons compte la floraison depuis le 1er février, STICS depuis le débourrement"),
        "base_temp_development_c" => Measured::one(g.phenology.gdd_base_c as f64, "paramètre phenology.gdd_base_c (base des degrés-jours)", Nature::Param),
        "max_temp_development_c" => Measured::not_modeled("pas de plafond de développement dans la phénologie des arbres"),
        "frost_damage_temp_c" => {
            if has(&t, &["fleur", "flower"]) {
                Measured::one(g.reproduction.flower_frost_c as f64, "paramètre reproduction.flower_frost_c (gel des fleurs ouvertes)", Nature::Param)
            } else {
                Measured::one(g.tolerances.frost_c as f64, "paramètre tolerances.frost_c (gel des jeunes feuilles)", Nature::Param)
            }
        }
        "vernalisation_days_required" => match &g.vernalisation {
            Some(v) => Measured::one(v.jvc_days as f64, "paramètre vernalisation.jvc_days", Nature::Param),
            None => Measured::not_modeled("pas de besoin de vernalisation"),
        },
        "vernalisation_opt_temp_c" => match &g.vernalisation {
            Some(v) => Measured::one(v.tfroid_c as f64, "paramètre vernalisation.tfroid_c", Nature::Param),
            None => Measured::not_modeled("pas de besoin de vernalisation"),
        },
        "soil_ph_range" => match &g.soil_ph {
            Some(p) => {
                let (a, b) = (e.min.or(e.value).unwrap_or(f64::NAN), e.max.or(e.value).unwrap_or(f64::NAN));
                return rule(p.opt_low as f64 <= b + 0.05 && p.opt_high as f64 >= a - 0.05, format!("plateau de pH {}-{}", p.opt_low, p.opt_high), "réponse au pH du génome");
            }
            None => Measured::not_modeled("pas de réponse au pH dans le génome"),
        },
        "soil_reaction_indicator" => match &g.soil_ph {
            Some(p) => return rule(p.opt_high <= 5.5, format!("plateau de pH {}-{}", p.opt_low, p.opt_high), "sol acide (valeur de réaction)"),
            None => Measured::not_modeled("pas de réponse au pH"),
        },
        "cane_length_m" => Measured::values(sp.life_season_max_pub(|y| y.longest_new_stem_m.max(y.reach_m)), "plus longue tige (pousse basale de l'année ou portée de la tige), maximum sur la vie", Nature::Emergent),
        "shoot_lifespan" => return rule(g.perennation.stem_lifespan_years == 2.0, format!("stem_lifespan_years = {}", g.perennation.stem_lifespan_years), "tiges bisannuelles"),
        "fruiting_cane_age" => return rule(g.reproduction.min_wood_age_years == 1, format!("min_wood_age_years = {}", g.reproduction.min_wood_age_years), "fruits sur les tiges de 2e année"),
        "native_range" => Measured::not_modeled("aire d'origine : pas une grandeur simulée"),
        "bbch_stage_definition" => Measured::not_modeled("stades BBCH : traduits pour les cultures de planche seulement"),
        _ => return None,
    })
}
