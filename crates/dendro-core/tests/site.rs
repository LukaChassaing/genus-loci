//! Another site lived on the same days (`climate::SiteShift`): the home
//! weather shifted by the difference of the station normals.

use dendro_core::climate::monthly_at;
use dendro_core::{Genome, Simulation, SiteShift};

/// Briançon (Météo-France 05023001, 1981-2010 sheet) minus Rennes
/// (35281001, 1991-2020): monthly Tn, Tx and the rain ratio (docs/sources.md).
fn briancon() -> SiteShift {
    let tn_r = [3.3, 2.9, 4.5, 6.0, 9.3, 12.1, 13.7, 13.8, 11.4, 9.3, 5.9, 3.6];
    let tx_r = [9.2, 10.2, 13.2, 16.0, 19.3, 22.6, 24.8, 24.7, 21.9, 17.2, 12.5, 9.6];
    let rr_r = [66.6, 51.6, 48.9, 51.2, 58.1, 50.9, 44.0, 43.5, 56.6, 73.1, 73.2, 73.3];
    let tn_b = [-4.8, -4.7, -1.7, 0.9, 5.2, 8.1, 10.5, 10.4, 7.2, 3.7, -1.0, -3.6];
    let tx_b = [5.0, 5.9, 9.8, 11.6, 16.9, 21.4, 24.8, 24.6, 19.8, 14.4, 8.6, 5.5];
    let rr_b = [58.5, 39.3, 46.8, 71.3, 67.3, 68.9, 51.5, 54.4, 72.0, 99.0, 69.9, 60.2];
    let f = |a: [f32; 12], b: [f32; 12], div: bool| -> [f32; 12] { std::array::from_fn(|i| if div { b[i] / a[i] } else { b[i] - a[i] }) };
    SiteShift { latitude_deg: 44.91, dtn_c: f(tn_r, tn_b, false), dtx_c: f(tx_r, tx_b, false), precip_mult: f(rr_r, rr_b, true) }
}

#[test]
fn monthly_table_is_linear_between_mid_months() {
    let v: [f32; 12] = std::array::from_fn(|i| i as f32);
    assert!((monthly_at(&v, 15) - 0.0).abs() < 0.05, "mid-January");
    assert!((monthly_at(&v, 105) - 3.0).abs() < 0.1, "mid-April");
    // Late December runs back towards January.
    assert!(monthly_at(&v, 364) < 11.0 && monthly_at(&v, 364) > 5.0);
}

/// Same draws as home, shifted by the normals: a cold day at home is a cold
/// day there, colder by the difference of the normals.
#[test]
fn same_days_shifted_by_the_normals() {
    let g = Genome::by_id("prunus_avium").expect("cherry");
    let site = briancon();
    let mut home = Simulation::new(g.clone(), 11);
    let mut away = Simulation::new(g, 11);
    away.set_site(Some(site));
    let (mut rain_h, mut rain_a) = (0.0, 0.0);
    for _ in 0..365 {
        home.advance_days(1);
        away.advance_days(1);
        let (h, a) = (home.weather(), away.weather());
        let doy = ((home.days_elapsed() - 1) % 365) as u32;
        assert!((a.tmin_c - h.tmin_c - monthly_at(&site.dtn_c, doy)).abs() < 0.3, "day {doy}: {h:?} {a:?}");
        assert!((a.tmax_c - h.tmax_c - monthly_at(&site.dtx_c, doy)).abs() < 0.3, "day {doy}: {h:?} {a:?}");
        assert_eq!(a.precip_mm > 0.0, h.precip_mm > 0.0, "same rain days");
        rain_h += h.precip_mm;
        rain_a += a.precip_mm;
    }
    // 759 mm against 691 mm in the normals.
    assert!(rain_a > rain_h && rain_a < 1.3 * rain_h, "{rain_a} vs {rain_h}");
}

/// A cherry taken to the mountain in bloom loses more open flowers to frost
/// than at home (frost threshold of its open flowers, `flower_frost_c`).
/// Taken there before budburst it is delayed with the site and need not.
#[test]
fn a_cold_site_freezes_more_flowers() {
    let g = Genome::by_id("prunus_avium").expect("cherry");
    let (mut lost_home, mut lost_away) = (0.0, 0.0);
    for seed in 1..=8u64 {
        let mut home = Simulation::new(g.clone(), seed);
        home.advance_days(8 * 365 + 60);
        while home.bloom_progress() < 0.05 {
            home.advance_days(1);
        }
        let mut away = home.clone();
        away.set_site(Some(briancon()));
        home.advance_days(40);
        away.advance_days(40);
        lost_home += home.flower_frost_loss();
        lost_away += away.flower_frost_loss();
    }
    assert!(lost_away > lost_home + 0.4, "away {lost_away} vs home {lost_home} (8 trees)");
}

/// Taken back home, the plant lives the home weather again.
#[test]
fn back_home_is_home() {
    let g = Genome::by_id("prunus_avium").expect("cherry");
    let mut home = Simulation::new(g.clone(), 4);
    let mut away = Simulation::new(g, 4);
    away.set_site(Some(briancon()));
    away.advance_days(30);
    away.set_site(None);
    home.advance_days(30);
    home.advance_days(1);
    away.advance_days(1);
    assert_eq!(home.weather(), away.weather());
}
