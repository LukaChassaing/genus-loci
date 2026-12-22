//! Procedural temperate-oceanic climate and a soil water bucket.
//!
//! Weather generator for western Europe, anchored on the Meteo-France
//! 1991-2020 statistics of Rennes-St Jacques (48.07 degN, station 35281001,
//! "Fiche climatologique, statistiques 1991-2020 et records", edition of
//! 06/06/2025, read in full): annual mean 12.4 degC, monthly mean Tn from
//! 2.9 degC (February) to 13.8 degC (August) and Tx from 9.2 degC (January)
//! to 24.8 degC (July), 30.1 days a year with Tn <= 0 degC, 43.5 with Tx >=
//! 25 degC; 691 mm of precipitation (115 days >= 1 mm), wetter
//! autumn-winter, Penman PET 837 mm/yr (2001-2020).
//!
//! Temperature: daily Tmax and Tmin from a WGEN-type generator (Richardson
//! 1981; see `crate::tempgen` for the model, its sources and its calibration
//! on the monthly normals and day counts of the fiche); the daily mean is
//! (Tx + Tn) / 2, the Meteo-France definition. On top of it each year draws
//! seeded anomalies (warm/cold year, cold spring, dry summer), whose
//! expected values are removed from the seasonal means so that the normals
//! are kept. The anomaly probabilities and sizes are stylised settings (no
//! source).
//!
//! Precipitation: occurrence and exponential amounts with a seasonal cosine
//! (calibration, see `Climate::day`).
//!
//! Potential evapotranspiration: Hargreaves & Samani 1985, "Reference crop
//! evapotranspiration from temperature", Appl Eng Agric 1(2):96-99, in the
//! form given as the temperature-only fallback of FAO-56 (Allen et al.
//! 1998, FAO Irrigation and Drainage Paper 56, eq. 52), with the
//! extraterrestrial radiation Ra of FAO-56 eq. 21 (eqs. 23-25 for the
//! inverse Earth-Sun distance, declination and sunset hour angle). Inputs:
//! the generated daily mean, the generated diurnal range and latitude.
//! Full Penman-Monteith would need radiation, humidity and wind that this
//! generator does not produce honestly.
//!
//! # Wind (mechanics, milestone M1)
//! Each day also gets a daily mean wind and a daily maximum gust at 10 m
//! over open ground (the anemometer standard of the station), calibrated on
//! the same Meteo-France fiche (Rennes-St Jacques 35281001, statistics
//! 1991-2020; records 1981-2026; fiche read): 10-min mean wind 3.9 m/s in
//! January-February down to 3.2 m/s in August-September (3.6 m/s over the
//! year); days with a gust >= 16 m/s: 6.2, 5.5, 4.8, 3.8, 2.5, 1.4, 1.4,
//! 1.2, 1.7, 3.2, 4.0, 6.0 per month (41.7 a year); days with a gust >= 28
//! m/s: 0.6 a year; highest gust 38 m/s (15 Oct 1987), monthly records 23-38
//! m/s.
//! * Daily maximum gust: a Weibull body (shape `gust_weibull_k`, scale
//!   following a seasonal cosine) spliced above `gust_tail_start_ms` onto an
//!   exponential (Gumbel-domain) tail of scale `gust_tail_scale_ms`. A pure
//!   Weibull fitted to the two exceedance counts (k ~ 1.9) makes 38 m/s a
//!   once-in-300-years gust; the exponential tail gives the station's
//!   record a return period of ~45 years, as observed. Annual maxima of
//!   such a tail follow a Gumbel law, the usual extreme-value model of wind
//!   speeds (e.g. Palutikof et al. 1999, "A review of methods to calculate
//!   extreme wind speeds", Meteorol Appl 6:119-132; not read). The four
//!   parameters are a least-squares fit (scratch script, not shipped) to the
//!   12 monthly counts >= 16 m/s, the yearly count >= 28 m/s and a
//!   45-year return period for 38 m/s: calibration.
//! * Daily mean wind: Weibull with shape 2 (the Rayleigh case, the usual
//!   first guess for wind speed distributions; estimated, no fit to Rennes
//!   daily data) and a seasonal mean fitted to the monthly normals.
//! * Both are drawn from one standard normal deviate per day (a Gaussian
//!   copula, so gust and mean wind of a day are comonotone: a
//!   simplification), autocorrelated from day to day (AR(1), rho 0.5:
//!   estimated, storms last one to two days).
//! * Direction: the wind blows from the west-south-west, the dominant
//!   sector of strong winds in Brittany (stated without a wind rose:
//!   estimated), always from that direction by default (a spread can be
//!   set, `wind_azimuth_sd_deg`). Azimuths are those of
//!   `mechanics::WindLoad`.
//!
//! A separate random stream (`S_WIND`) leaves temperature and rain
//! unchanged.

use crate::fmath::DMath;
use crate::rng::{self, S_RAIN, S_RAIN_AMT, S_TEMP, S_WIND, S_YEAR};
use crate::tempgen::{self, TempTables};
use serde::{Deserialize, Serialize};
use std::f32::consts::TAU;

/// Climate parameters (defaults: Rennes-St Jacques, temperate oceanic,
/// 48 degN).
///
/// Saved in every save file: fields are never reused with a new meaning,
/// and new fields carry a serde default (older saves, which also hold the
/// fields of the former AR(1) temperature model, `temp_amplitude_c`,
/// `coldest_doy`, `daily_temp_sd`, `daily_temp_autocorr`, `dtr_mean_c`,
/// `dtr_amplitude_c`, load with the current default temperature model:
/// unknown fields are ignored).
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
pub struct ClimateParams {
    pub latitude_deg: f32,
    /// Annual mean temperature (degC). The monthly normal tables below are
    /// shifted uniformly so that their day-weighted annual mean of
    /// (Tn + Tx) / 2 equals this value.
    pub mean_temp_c: f32,
    /// Standard deviation of the annual mean anomaly (degC).
    pub annual_temp_sd: f32,
    /// Mean annual precipitation (mm).
    pub annual_precip_mm: f32,
    /// Mean probability that a day is wet.
    pub wet_day_prob: f32,
    /// Probability that a year has a dry, hot summer.
    pub dry_year_prob: f32,
    /// Probability that a year has a cold spring.
    pub cold_spring_prob: f32,
    /// Monthly normals of the daily minimum and maximum temperature (degC,
    /// January first; see `crate::tempgen`).
    #[serde(default = "tn_normals_default")]
    pub tn_normals_c: [f32; 12],
    #[serde(default = "tx_normals_default")]
    pub tx_normals_c: [f32; 12],
    /// Monthly standard deviations of the Tn and Tx residuals (degC;
    /// calibrated, see `crate::tempgen`).
    #[serde(default = "tn_sd_default")]
    pub tn_sd_c: [f32; 12],
    #[serde(default = "tx_sd_default")]
    pub tx_sd_c: [f32; 12],
    /// Multiplier of the residual standard deviations (1 = the calibrated
    /// station climate; larger values give a more variable climate).
    #[serde(default = "temp_sd_scale_default")]
    pub temp_sd_scale: f32,
    /// Wind climate (see the module header). Annual mean of the daily mean
    /// wind at 10 m (m/s) and half its seasonal swing (windiest around
    /// `windiest_doy`).
    #[serde(default = "wind_mean_default")]
    pub wind_mean_ms: f32,
    #[serde(default = "wind_amplitude_default")]
    pub wind_amplitude_ms: f32,
    /// Day of year (0-based) of the windiest season.
    #[serde(default = "windiest_doy_default")]
    pub windiest_doy: f32,
    /// Daily maximum gust at 10 m: Weibull shape, annual mean scale (m/s),
    /// relative seasonal swing of the scale, start of the exponential tail
    /// (m/s) and its scale (m/s).
    #[serde(default = "gust_k_default")]
    pub gust_weibull_k: f32,
    #[serde(default = "gust_scale_default")]
    pub gust_scale_ms: f32,
    #[serde(default = "gust_seasonal_default")]
    pub gust_seasonal_amp: f32,
    #[serde(default = "gust_tail_start_default")]
    pub gust_tail_start_ms: f32,
    #[serde(default = "gust_tail_scale_default")]
    pub gust_tail_scale_ms: f32,
    /// Day-to-day autocorrelation of the wind deviate.
    #[serde(default = "wind_autocorr_default")]
    pub wind_autocorr: f32,
    /// Direction the dominant strong winds blow towards (deg, azimuth of
    /// `mechanics::WindLoad`), and its day-to-day spread (deg).
    #[serde(default = "wind_azimuth_default")]
    pub wind_towards_deg: f32,
    #[serde(default = "wind_azimuth_sd_default")]
    pub wind_azimuth_sd_deg: f32,
}

fn wind_mean_default() -> f32 {
    3.55
}
fn wind_amplitude_default() -> f32 {
    0.35
}
fn windiest_doy_default() -> f32 {
    15.0
}
fn gust_k_default() -> f32 {
    2.6
}
fn gust_scale_default() -> f32 {
    11.75
}
fn gust_seasonal_default() -> f32 {
    0.14
}
fn gust_tail_start_default() -> f32 {
    20.0
}
fn gust_tail_scale_default() -> f32 {
    3.0
}
fn wind_autocorr_default() -> f32 {
    0.5
}
fn wind_azimuth_default() -> f32 {
    // From the west-south-west (247.5 deg on the compass) towards the
    // east-north-east; the game's +x axis is taken as east (convention).
    22.5
}
fn wind_azimuth_sd_default() -> f32 {
    // One direction for every wind (simplification): it keeps the
    // mechanics screen of `crate::wind` exact (a direction-dependent
    // critical speed would need one screen per direction).
    0.0
}


/// Meteo-France, fiche climatologique Rennes-St Jacques (35281001),
/// "Temperature minimale (moyenne en degC)", 1991-2020.
fn tn_normals_default() -> [f32; 12] {
    [3.3, 2.9, 4.5, 6.0, 9.3, 12.1, 13.7, 13.8, 11.4, 9.3, 5.9, 3.6]
}

/// Same fiche, "Temperature maximale (moyenne en degC)", 1991-2020.
fn tx_normals_default() -> [f32; 12] {
    [9.2, 10.2, 13.2, 16.0, 19.3, 22.6, 24.8, 24.7, 21.9, 17.2, 12.5, 9.6]
}

/// Calibration (`crate::tempgen` header): fitted by simulation (5 000 years
/// x 4 seeds, scratch script not shipped) to the monthly counts Tn <= 0 degC
/// of the fiche, January-April and October-December; May-September linearly
/// interpolated between April and October.
fn tn_sd_default() -> [f32; 12] {
    [4.67, 4.6, 3.32, 2.71, 2.88, 3.04, 3.2, 3.36, 3.52, 3.68, 4.16, 5.14]
}

/// Calibration (same fit): monthly counts Tx >= 25 degC in April, May, June,
/// September and October, Tx <= 0 degC in December-February; March, July,
/// August and November linearly interpolated. July and August are not fitted:
/// their mean Tx (24.8, 24.7 degC) sits at the 25 degC threshold, and the
/// station's 13.8 and 12.2 days (fewer than half the days although the mean
/// is almost 25) reveal a right-skewed distribution that a Gaussian residual
/// cannot reproduce at any standard deviation.
fn tx_sd_default() -> [f32; 12] {
    [4.3, 4.0, 4.11, 4.22, 4.35, 2.91, 2.99, 3.07, 3.15, 2.96, 3.35, 3.73]
}

fn temp_sd_scale_default() -> f32 {
    1.0
}

impl Default for ClimateParams {
    /// Rennes-St Jacques 1991-2020 (see the module header).
    fn default() -> Self {
        ClimateParams {
            latitude_deg: 48.07,
            mean_temp_c: 12.4,
            annual_temp_sd: 0.6,
            // Calibration: 760 gives the station's ~690 mm once dry years
            // and the generator's other terms are applied (tested below).
            annual_precip_mm: 760.0,
            wet_day_prob: 0.42,
            dry_year_prob: 0.12,
            cold_spring_prob: 0.15,
            tn_normals_c: tn_normals_default(),
            tx_normals_c: tx_normals_default(),
            tn_sd_c: tn_sd_default(),
            tx_sd_c: tx_sd_default(),
            temp_sd_scale: temp_sd_scale_default(),
            wind_mean_ms: wind_mean_default(),
            wind_amplitude_ms: wind_amplitude_default(),
            windiest_doy: windiest_doy_default(),
            gust_weibull_k: gust_k_default(),
            gust_scale_ms: gust_scale_default(),
            gust_seasonal_amp: gust_seasonal_default(),
            gust_tail_start_ms: gust_tail_start_default(),
            gust_tail_scale_ms: gust_tail_scale_default(),
            wind_autocorr: wind_autocorr_default(),
            wind_towards_deg: wind_azimuth_default(),
            wind_azimuth_sd_deg: wind_azimuth_sd_default(),
        }
    }
}

/// One day of weather.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub struct Weather {
    /// Daily mean air temperature (degC).
    pub temp_c: f32,
    /// Daily minimum / maximum air temperature (degC; `temp_c` is their
    /// mean).
    pub tmin_c: f32,
    pub tmax_c: f32,
    /// Precipitation (mm).
    pub precip_mm: f32,
    /// Potential evapotranspiration (mm).
    pub pet_mm: f32,
    /// Day length (h).
    pub photoperiod_h: f32,
    /// Daily mean wind at 10 m over open ground (m/s).
    pub wind_mean_ms: f32,
    /// Daily maximum gust at 10 m over open ground (m/s).
    pub gust_ms: f32,
    /// Direction the wind blows towards (deg, `mechanics::WindLoad`).
    pub wind_azimuth_deg: f32,
}

#[derive(Clone, Copy, Debug, Default)]
struct YearAnomaly {
    temp_offset: f32,
    cold_spring: bool,
    dry_summer: bool,
    precip_mult: f32,
}

/// Stateful daily weather generator.
#[derive(Clone, Debug)]
pub struct Climate {
    params: ClimateParams,
    seed: u64,
    /// Standardised Tmax / Tmin residuals of the previous day.
    chi: [f32; 2],
    /// AR(1) standard normal deviate of the wind of the previous day.
    wind_ar: f32,
    /// Added to the simulation year before drawing that year's weather (0 by
    /// default): plants started in different years can share one calendar.
    year_offset: u32,
    tables: TempTables,
    /// Uniform shift of the normal tables to `mean_temp_c` (degC).
    shift_c: f32,
    year: u32,
    anomaly: YearAnomaly,
}

/// Day length (h) from latitude and 0-based day of year, using solar
/// declination and the standard -0.833 deg horizon correction.
///
/// Same family as the daylength models compared in Forsythe et al. 1995, "A
/// model comparison for daylength as a function of latitude and day of year",
/// Ecol Model 80:87-95, doi:10.1016/0304-3800(94)00034-f (who find such
/// formulas within minutes of almanac values at mid-latitudes). The
/// declination expression here is the common sinusoidal approximation, not
/// their exact CBM formula.
pub fn photoperiod_h(latitude_deg: f32, doy: u32) -> f32 {
    let decl = 23.44_f32.to_radians() * (TAU * (284.0 + doy as f32 + 1.0) / 365.0).dsin();
    let lat = latitude_deg.to_radians();
    let c = ((-0.833_f32).to_radians().dsin() - lat.dsin() * decl.dsin()) / (lat.dcos() * decl.dcos());
    let h = c.clamp(-1.0, 1.0).dacos();
    24.0 * h / std::f32::consts::PI
}

/// Day length (h) to the civil twilight (sun 6 deg below the horizon): the
/// definition of STICS (Beaudoin et al. 2023, §3.3.3), 50-70 minutes longer
/// than [`photoperiod_h`] at mid-latitudes. Same formula, other angle; the
/// trees keep [`photoperiod_h`].
pub fn photoperiod_civil_h(latitude_deg: f32, doy: u32) -> f32 {
    let decl = 23.44_f32.to_radians() * (TAU * (284.0 + doy as f32 + 1.0) / 365.0).dsin();
    let lat = latitude_deg.to_radians();
    let c = ((-6.0_f32).to_radians().dsin() - lat.dsin() * decl.dsin()) / (lat.dcos() * decl.dcos());
    let h = c.clamp(-1.0, 1.0).dacos();
    24.0 * h / std::f32::consts::PI
}

/// Daily extraterrestrial radiation Ra (MJ m-2 day-1) at a latitude and
/// 0-based day of year: FAO-56 (Allen et al. 1998) eq. 21, with eq. 23
/// (inverse relative Earth-Sun distance), eq. 24 (declination) and eq. 25
/// (sunset hour angle); solar constant 0.0820 MJ m-2 min-1.
pub fn extraterrestrial_radiation_mj(latitude_deg: f32, doy: u32) -> f32 {
    let j = doy as f32 + 1.0;
    let phi = latitude_deg.to_radians();
    let dr = 1.0 + 0.033 * (TAU * j / 365.0).dcos();
    let decl = 0.409 * (TAU * j / 365.0 - 1.39).dsin();
    let ws = (-phi.dtan() * decl.dtan()).clamp(-1.0, 1.0).dacos();
    let ra = 24.0 * 60.0 / std::f32::consts::PI
        * 0.0820
        * dr
        * (ws * phi.dsin() * decl.dsin() + phi.dcos() * decl.dcos() * ws.dsin());
    ra.max(0.0)
}

/// Reference evapotranspiration (mm/day) after Hargreaves & Samani 1985
/// (Appl Eng Agric 1:96-99), as FAO-56 eq. 52:
/// `ET0 = 0.0023 (Tmean + 17.8) (Tmax - Tmin)^0.5 x 0.408 Ra`.
pub fn hargreaves_pet_mm(tmean_c: f32, dtr_c: f32, ra_mj: f32) -> f32 {
    (0.0023 * (tmean_c + 17.8) * dtr_c.max(0.0).sqrt() * 0.408 * ra_mj).max(0.0)
}

/// Saturation vapour pressure (kPa) at `t_c` degC, FAO-56 (Allen et al.
/// 1998) eq. 11.
pub fn sat_vapour_kpa(t_c: f32) -> f32 {
    0.6108 * (17.27 * t_c / (t_c + 237.3)).dexp()
}

/// A simplified greenhouse around a plant: what the glass and its controls
/// change to the day's weather. A first version for the game: no radiation
/// model of the glass, no heat balance; the controls simply hold the air
/// between two set points.
#[derive(Clone, Copy, Debug, PartialEq, Serialize, Deserialize)]
pub struct Greenhouse {
    /// Heating set point: the night never goes below it (degC).
    pub heat_min_c: f32,
    /// Ventilation set point: the day never goes above it (degC).
    pub vent_max_c: f32,
    /// Relative humidity held in the air (0..1).
    pub rh: f32,
    /// Automatic watering of a tree (not of a garden bed, which has its
    /// gardener): each day the soil gets back this share of the day's
    /// evaporative demand inside (0 = none, the player waters; 1 = all of
    /// it). A game rule, not a measured irrigation schedule.
    #[serde(default)]
    pub irrigation: f32,
}

impl Greenhouse {
    /// The weather inside: temperatures held between the set points, no rain
    /// (watering is up to the gardener), no wind, and an evaporative demand
    /// scaled by the vapour pressure deficit.
    ///
    /// PET: Hargreaves-Samani (FAO-56 eq. 52) on the inside temperatures, then
    /// scaled by the ratio of the inside deficit `e°(T)(1 - RH)` to the deficit
    /// Hargreaves implicitly assumes, `e°(T) - e°(Tmin)` (dew point taken as
    /// Tmin, FAO-56 eq. 48). A game simplification of FAO-56, declared as such.
    pub fn apply(&self, w: Weather, ra_mj: f32) -> Weather {
        let lo = self.heat_min_c.min(self.vent_max_c);
        let hi = self.vent_max_c.max(lo + 1.0);
        let mut tmin = w.tmin_c.clamp(lo, hi);
        let mut tmax = w.tmax_c.clamp(lo, hi);
        if tmax - tmin < 1.0 {
            // A day keeps at least 1 degC of range, inside the set points.
            let mid = (0.5 * (tmax + tmin)).clamp(lo + 0.5, hi - 0.5);
            tmin = mid - 0.5;
            tmax = mid + 0.5;
        }
        let temp = 0.5 * (tmin + tmax);
        let dtr = tmax - tmin;
        let es = sat_vapour_kpa(temp);
        let implicit = (es - sat_vapour_kpa(tmin)).max(0.05);
        let inside = es * (1.0 - self.rh.clamp(0.0, 0.98));
        let pet = hargreaves_pet_mm(temp, dtr, ra_mj) * (inside / implicit).clamp(0.05, 3.0);
        Weather { temp_c: temp, tmin_c: tmin, tmax_c: tmax, precip_mm: 0.0, pet_mm: pet, wind_mean_ms: 0.0, gust_ms: 0.0, ..w }
    }
}

/// Another site lived on the same days: the weather drawn at home, shifted
/// by the month-by-month difference between the two sites' station normals
/// (used by the game for a plant taken to a contest ground for a few weeks).
///
/// Same weather situation on both sites: a cold spring or a wet week at home
/// is a cold spring or a wet week there too (the daily anomalies are shared;
/// a game simplification, no correlation between the two stations measured).
/// Temperatures: the daily Tmin / Tmax plus the difference of the monthly
/// normals of Tn / Tx (linear between mid-months). Rain: each day's amount
/// times the ratio of the monthly normals (the rain days stay those of home:
/// only the totals follow the other site). PET: Hargreaves-Samani on the
/// shifted temperatures with the Ra of the site's latitude; day length of the
/// site's latitude.
#[derive(Clone, Copy, Debug, PartialEq, Serialize, Deserialize)]
pub struct SiteShift {
    pub latitude_deg: f32,
    /// Monthly additions to the daily minimum / maximum (degC, January first).
    pub dtn_c: [f32; 12],
    pub dtx_c: [f32; 12],
    /// Monthly multipliers of the rain amounts.
    pub precip_mult: [f32; 12],
}

/// Value of a monthly table on day `doy` (0-based), linear between the
/// middles of the months (wrapping round the year).
pub fn monthly_at(v: &[f32; 12], doy: u32) -> f32 {
    let x = (doy as f32 + 0.5) / 365.0 * 12.0 - 0.5;
    let x = x.rem_euclid(12.0);
    let i = x.floor() as usize % 12;
    let f = x - x.floor();
    v[i] * (1.0 - f) + v[(i + 1) % 12] * f
}

impl SiteShift {
    pub fn apply(&self, w: Weather, doy: u32) -> Weather {
        let mut tmin = w.tmin_c + monthly_at(&self.dtn_c, doy);
        let mut tmax = w.tmax_c + monthly_at(&self.dtx_c, doy);
        if tmax - tmin < tempgen::MIN_DTR_C {
            let mid = 0.5 * (tmax + tmin);
            tmax = mid + 0.5 * tempgen::MIN_DTR_C;
            tmin = mid - 0.5 * tempgen::MIN_DTR_C;
        }
        let temp = 0.5 * (tmin + tmax);
        let ra = extraterrestrial_radiation_mj(self.latitude_deg, doy);
        let pet = hargreaves_pet_mm(temp, tmax - tmin, ra);
        Weather {
            temp_c: temp,
            tmin_c: tmin,
            tmax_c: tmax,
            precip_mm: w.precip_mm * monthly_at(&self.precip_mult, doy).max(0.0),
            pet_mm: pet,
            photoperiod_h: photoperiod_h(self.latitude_deg, doy),
            ..w
        }
    }
}

/// Cooling of a cold spring and warming of a dry summer (degC; stylised,
/// no source).
const COLD_SPRING_C: f32 = 2.5;
const DRY_SUMMER_C: f32 = 1.3;
/// Frequencies of cold springs and dry summers assumed to be contained in
/// the station normals (the defaults of `ClimateParams`).
const REF_COLD_SPRING_PROB: f32 = 0.15;
const REF_DRY_YEAR_PROB: f32 = 0.12;

/// Smooth bump: 1 in [a+r, b-r], 0 outside [a, b], linear ramps.
fn window(doy: f32, a: f32, b: f32, r: f32) -> f32 {
    ((doy - a) / r).clamp(0.0, 1.0) * ((b - doy) / r).clamp(0.0, 1.0)
}

impl Climate {
    pub fn new(params: ClimateParams, seed: u64) -> Self {
        let tables = TempTables::new(&params.tn_normals_c, &params.tx_normals_c, &params.tn_sd_c, &params.tx_sd_c);
        let table_mean = 0.5 * (tempgen::annual_mean(&params.tn_normals_c) + tempgen::annual_mean(&params.tx_normals_c));
        let shift_c = params.mean_temp_c - table_mean;
        let mut c = Climate { params, seed, chi: [0.0; 2], wind_ar: 0.0, year_offset: 0, tables, shift_c, year: u32::MAX, anomaly: YearAnomaly::default() };
        c.set_year(0);
        c
    }

    pub fn params(&self) -> &ClimateParams {
        &self.params
    }

    fn set_year(&mut self, year: u32) {
        if self.year == year {
            return;
        }
        self.year = year;
        let s = self.seed;
        let y = year as u64;
        let p = &self.params;
        self.anomaly = YearAnomaly {
            temp_offset: p.annual_temp_sd * rng::normal(rng::hash(s, S_YEAR, y, 0)),
            cold_spring: rng::unit(rng::hash(s, S_YEAR, y, 1)) < p.cold_spring_prob,
            dry_summer: rng::unit(rng::hash(s, S_YEAR, y, 2)) < p.dry_year_prob,
            precip_mult: (1.0 + 0.15 * rng::normal(rng::hash(s, S_YEAR, y, 3))).clamp(0.6, 1.4),
        };
    }

    /// Shifts the calendar of the weather: simulation year `y` draws the weather
    /// of year `y + offset`. Set before the first day is drawn.
    pub fn set_year_offset(&mut self, offset: u32) {
        self.year_offset = offset;
        self.year = u32::MAX;
        self.set_year(offset);
    }

    /// From now on, draws the weather with another seed (same calendar, same
    /// autoregressive state): the past is kept, the future is another draw.
    pub fn reseed_future(&mut self, seed: u64) {
        self.seed = seed;
        self.year = u32::MAX;
    }

    /// True if the given year was drawn as a naturally dry summer.
    pub fn is_dry_year(&mut self, year: u32) -> bool {
        let year = year.wrapping_add(self.year_offset);
        let prev = self.year;
        self.set_year(year);
        let d = self.anomaly.dry_summer;
        self.set_year(prev);
        d
    }

    /// Weather of day `doy` (0..365) of `year`. Must be called once per day in
    /// order (the daily anomaly is autoregressive).
    pub fn day(&mut self, year: u32, doy: u32, forced_drought: bool) -> Weather {
        let year = year.wrapping_add(self.year_offset);
        self.set_year(year);
        let p = &self.params;
        let a = self.anomaly;
        let d = doy as f32;
        let s = self.seed;

        // Precipitation: wetter autumn-winter (oceanic regime; Rennes has
        // ~73 mm/month in Oct-Dec against ~44 mm in Jul-Aug). Calibration:
        // peak in mid-December, +-18 % wet-day frequency and +-10 % amount.
        let summer = window(d, 125.0, 265.0, 25.0);
        let season = (TAU * (d - 350.0) / 365.0).dcos();
        let p_wet_clim = p.wet_day_prob * (1.0 + 0.18 * season);
        let mut p_wet = p_wet_clim;
        let mean_amount = p.annual_precip_mm / (365.0 * p.wet_day_prob) * (1.0 + 0.10 * season);
        let mut mult = a.precip_mult;
        if a.dry_summer {
            p_wet *= 1.0 - 0.6 * summer;
            mult *= 1.0 - 0.5 * summer;
        }
        let wet = rng::unit(rng::hash(s, S_RAIN, year as u64, doy as u64)) < p_wet;
        let mut precip = if wet {
            mean_amount * mult * rng::exponential(rng::hash(s, S_RAIN_AMT, year as u64, doy as u64))
        } else {
            0.0
        };

        // Temperature: WGEN-type Tmax/Tmin (see `crate::tempgen`).
        let t = &self.tables;
        let (tn_norm, tx_norm) = (tempgen::interpolate(&t.tn_knots, doy), tempgen::interpolate(&t.tx_knots, doy));
        // Wet/dry conditioning around the normals: a wet day has
        // WET_DTR_RATIO x the normal range, dry days the complement so that
        // the climatological wet-day frequency keeps the monthly means.
        let pw = p_wet_clim.clamp(0.0, 0.9);
        let half = 0.5 * (1.0 - tempgen::WET_DTR_RATIO) * (tx_norm - tn_norm);
        let off = if wet { -half } else { half * pw / (1.0 - pw) };
        // Year anomalies, minus their expected value in the station climate
        // (its normals already contain the average year). The reference
        // frequencies are fixed: raising `cold_spring_prob` or
        // `dry_year_prob` still makes springs colder or summers warmer on
        // average.
        let spring = window(d, 55.0, 150.0, 20.0);
        let mut anomaly = a.temp_offset + COLD_SPRING_C * REF_COLD_SPRING_PROB * spring - DRY_SUMMER_C * REF_DRY_YEAR_PROB * summer;
        if a.cold_spring {
            anomaly -= COLD_SPRING_C * spring;
        }
        if a.dry_summer {
            anomaly += DRY_SUMMER_C * summer;
        }
        let eps = [
            rng::normal(rng::hash(s, S_TEMP, year as u64, doy as u64)),
            rng::normal(rng::hash(s, S_TEMP, year as u64, 1000 + doy as u64)),
        ];
        self.chi = t.step(self.chi, eps);
        let k = p.temp_sd_scale;
        let base = self.shift_c + anomaly;
        let mut tmax = tx_norm + base + off + k * tempgen::interpolate(&t.tx_sd_knots, doy) * self.chi[0];
        let mut tmin = tn_norm + base - off + k * tempgen::interpolate(&t.tn_sd_knots, doy) * self.chi[1];
        if tmax - tmin < tempgen::MIN_DTR_C {
            let mid = 0.5 * (tmax + tmin);
            tmax = mid + 0.5 * tempgen::MIN_DTR_C;
            tmin = mid - 0.5 * tempgen::MIN_DTR_C;
        }
        let temp = 0.5 * (tmax + tmin);
        let dtr = tmax - tmin;

        // PET: Hargreaves-Samani with FAO-56 Ra (see module header). It
        // responds to the warmer, clearer (larger diurnal range) days of a
        // dry summer by itself.
        let photo = photoperiod_h(p.latitude_deg, doy);
        let ra = extraterrestrial_radiation_mj(p.latitude_deg, doy);
        let mut pet = hargreaves_pet_mm(temp, dtr, ra);
        if forced_drought {
            // Gameplay control, not weather: no rain and +40 % demand.
            precip = 0.0;
            pet *= 1.4;
        }
        // Wind (module header): one AR(1) standard normal deviate per day,
        // mapped on the seasonal gust and mean-wind laws (Gaussian copula).
        let rho_w = p.wind_autocorr.clamp(0.0, 0.99);
        let zw = rng::normal(rng::hash(s, S_WIND, year as u64, doy as u64));
        self.wind_ar = rho_w * self.wind_ar + (1.0 - rho_w * rho_w).sqrt() * zw;
        let (wind_mean_ms, gust_ms) = wind_of_deviate(p, d, self.wind_ar);
        let wind_azimuth_deg = p.wind_towards_deg + p.wind_azimuth_sd_deg * rng::normal(rng::hash(s, S_WIND, year as u64, (doy as u64) | 1 << 32));
        Weather {
            temp_c: temp,
            tmin_c: tmin,
            tmax_c: tmax,
            precip_mm: precip,
            pet_mm: pet,
            photoperiod_h: photo,
            wind_mean_ms,
            gust_ms,
            wind_azimuth_deg,
        }
    }
}
/// Exceedance probability of the daily maximum gust `x` (m/s) on a day
/// whose Weibull scale is `c` (module header: Weibull body spliced onto an
/// exponential tail).
pub fn gust_exceedance(p: &ClimateParams, c: f32, x: f32) -> f64 {
    let k = p.gust_weibull_k as f64;
    let c = c.max(0.1) as f64;
    let xs = p.gust_tail_start_ms as f64;
    let x = x.max(0.0) as f64;
    if x <= xs {
        (-(x / c).dpowf(k)).dexp()
    } else {
        (-(xs / c).dpowf(k)).dexp() * (-(x - xs) / (p.gust_tail_scale_ms.max(0.1) as f64)).dexp()
    }
}

/// Weibull scale (m/s) of the daily maximum gust on day `doy` (0-based).
pub fn gust_scale_on(p: &ClimateParams, doy: f32) -> f32 {
    p.gust_scale_ms * (1.0 + p.gust_seasonal_amp * (TAU * (doy - p.windiest_doy) / 365.0).dcos())
}

/// Daily (mean wind, maximum gust) in m/s for a standard normal deviate `z`
/// on day `doy`: inverse of the seasonal laws at the same quantile.
fn wind_of_deviate(p: &ClimateParams, doy: f32, z: f32) -> (f32, f32) {
    // Exceedance probability of the quantile, computed directly in the
    // tail (no 1 - u cancellation): Phi(-z) = erfc(z / sqrt 2) / 2.
    let q = (0.5 * (z as f64 / std::f64::consts::SQRT_2).derfc()).clamp(1e-300, 1.0 - 1e-16);
    let c = gust_scale_on(p, doy);
    let k = p.gust_weibull_k.max(0.5) as f64;
    let xs = p.gust_tail_start_ms as f64;
    let qs = gust_exceedance(p, c, p.gust_tail_start_ms);
    let gust = if q >= qs {
        c as f64 * (-q.dln()).dpowf(1.0 / k)
    } else {
        xs + p.gust_tail_scale_ms as f64 * (qs / q).dln()
    };
    // Daily mean wind, Weibull shape 2: scale = mean / Gamma(1.5).
    const GAMMA_1_5: f64 = 0.886_226_925_452_758;
    let mean = p.wind_mean_ms + p.wind_amplitude_ms * (TAU * (doy - p.windiest_doy) / 365.0).dcos();
    let vm = (mean.max(0.1) as f64 / GAMMA_1_5) * (-q.dln()).sqrt();
    // The day's gust is at least its mean wind.
    (vm as f32, (gust as f32).max(vm as f32))
}


/// Single-layer soil water bucket (mm of plant-extractable water).
#[derive(Clone, Debug)]
pub struct SoilWater {
    pub capacity_mm: f32,
    pub water_mm: f32,
}

impl SoilWater {
    pub fn new(capacity_mm: f32) -> Self {
        SoilWater { capacity_mm, water_mm: capacity_mm }
    }

    /// Relative extractable water 0..1.
    pub fn rew(&self) -> f32 {
        (self.water_mm / self.capacity_mm).clamp(0.0, 1.0)
    }

    /// Daily update. `demand_mm` is the potential canopy+soil evaporation.
    /// Actual ET declines linearly below REW 0.4: Granier, Breda, Biron &
    /// Villette 1999, "A lumped water balance model to evaluate duration and
    /// intensity of drought constraints in forest stands", Ecol Model
    /// 116:269-283 (BILJOU; transpiration reduced once relative extractable
    /// water < 0.4).
    /// Returns actual evapotranspiration (mm).
    pub fn step(&mut self, precip_mm: f32, demand_mm: f32) -> f32 {
        // Calibration: flat 10 % interception loss, a simplification (real
        // interception varies with canopy, season and rain intensity).
        self.water_mm += precip_mm * 0.9;
        let supply = (self.rew() / 0.4).min(1.0);
        let et = (demand_mm * supply).min(self.water_mm);
        self.water_mm = (self.water_mm - et).clamp(0.0, self.capacity_mm);
        et
    }

    /// Change capacity (e.g. as roots deepen) keeping relative water content.
    pub fn set_capacity(&mut self, capacity_mm: f32) {
        let rew = self.rew();
        self.capacity_mm = capacity_mm;
        self.water_mm = rew * capacity_mm;
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn climate_is_plausible() {
        // Checked against the Rennes-St Jacques 1991-2020 normals (module
        // header): mean 12.4 degC, Jan 6.2, Jul 19.2, 691 mm on 115 days
        // >= 1 mm, Penman PET 856 mm (Jan 22 mm, Jul 137 mm; figures of an
        // earlier edition of the fiche, 836.9 mm for 2001-2020 in the 2025
        // edition). The PET range was 450-850 mm for the former ad hoc
        // index; it now encodes the station Penman total +-12 % (Hargreaves
        // is a different method).
        let mut c = Climate::new(ClimateParams::default(), 7);
        let (mut t, mut p, mut pet, mut wet1) = (0.0f64, 0.0f64, 0.0f64, 0.0f64);
        let (mut jan, mut jul, mut pet_jan, mut pet_jul, mut dtr_jan, mut dtr_jul) = (0.0, 0.0, 0.0, 0.0, 0.0, 0.0);
        let years = 30;
        for y in 0..years {
            for d in 0..365 {
                let w = c.day(y, d, false);
                t += w.temp_c as f64;
                p += w.precip_mm as f64;
                pet += w.pet_mm as f64;
                wet1 += (w.precip_mm >= 1.0) as u8 as f64;
                if d < 31 {
                    jan += w.temp_c as f64;
                    pet_jan += w.pet_mm as f64;
                    dtr_jan += (w.tmax_c - w.tmin_c) as f64;
                }
                if (181..212).contains(&d) {
                    jul += w.temp_c as f64;
                    pet_jul += w.pet_mm as f64;
                    dtr_jul += (w.tmax_c - w.tmin_c) as f64;
                }
            }
        }
        let n = (years * 365) as f64;
        let yf = years as f64;
        let t = t / n;
        let p = p / yf;
        let pet = pet / yf;
        let jan = jan / (31.0 * yf);
        let jul = jul / (31.0 * yf);
        let (pet_jan, pet_jul) = (pet_jan / yf, pet_jul / yf);
        let (dtr_jan, dtr_jul) = (dtr_jan / (31.0 * yf), dtr_jul / (31.0 * yf));
        let wet1 = wet1 / yf;
        println!("T {t:.2} jan {jan:.2} jul {jul:.2} P {p:.0} wet>=1 {wet1:.0} PET {pet:.0} jan {pet_jan:.1} jul {pet_jul:.1} dtr {dtr_jan:.1}/{dtr_jul:.1}");
        assert!((11.9..12.9).contains(&t), "mean T {t}");
        assert!((5.0..7.5).contains(&jan) && (18.0..20.5).contains(&jul), "jan {jan} jul {jul}");
        assert!((600.0..800.0).contains(&p), "precip {p}");
        assert!((95.0..140.0).contains(&wet1), "days >= 1 mm {wet1}");
        assert!((750.0..960.0).contains(&pet), "pet {pet}");
        assert!((8.0..35.0).contains(&pet_jan) && (115.0..165.0).contains(&pet_jul), "pet jan {pet_jan} jul {pet_jul}");
        assert!((5.0..7.0).contains(&dtr_jan) && (10.0..12.5).contains(&dtr_jul), "dtr {dtr_jan} {dtr_jul}");
        let ph_june = photoperiod_h(48.0, 171);
        let ph_dec = photoperiod_h(48.0, 354);
        assert!((15.8..16.5).contains(&ph_june), "{ph_june}");
        assert!((8.0..8.8).contains(&ph_dec), "{ph_dec}");
    }

    #[test]
    fn temperature_matches_rennes_monthly_normals_and_frost_days() {
        // Calibration checks (crate::tempgen): monthly Tn and Tx normals of
        // the Meteo-France fiche (1991-2020) and the yearly count of days
        // with Tn <= 0 degC (30.1), with the working tolerance of
        // docs/validation/physics.md (+-4 days). The tails left out of the
        // fit (Tn <= -5, Tx >= 30, records) are judged by the validation
        // bench, not here.
        let p = ClimateParams::default();
        let mut c = Climate::new(p.clone(), 7);
        let years = 300u32;
        let (mut tn, mut tx, mut n, mut frost) = ([0.0f64; 12], [0.0f64; 12], [0.0f64; 12], 0.0f64);
        for y in 0..years {
            for d in 0..365 {
                let w = c.day(y, d, false);
                let m = tempgen::month_of(d);
                tn[m] += w.tmin_c as f64;
                tx[m] += w.tmax_c as f64;
                n[m] += 1.0;
                frost += (w.tmin_c <= 0.0) as u8 as f64;
                assert!(w.tmax_c - w.tmin_c >= tempgen::MIN_DTR_C - 1e-4 && (w.temp_c - 0.5 * (w.tmax_c + w.tmin_c)).abs() < 1e-4);
            }
        }
        for m in 0..12 {
            let (a, b) = (tn[m] / n[m], tx[m] / n[m]);
            assert!((a - p.tn_normals_c[m] as f64).abs() < 0.3, "month {m}: Tn {a:.2} vs {}", p.tn_normals_c[m]);
            assert!((b - p.tx_normals_c[m] as f64).abs() < 0.3, "month {m}: Tx {b:.2} vs {}", p.tx_normals_c[m]);
        }
        let frost = frost / years as f64;
        assert!((26.1..34.1).contains(&frost), "frost days {frost:.1}");
        // A warmer site shifts every month uniformly.
        let warm = ClimateParams { mean_temp_c: p.mean_temp_c + 3.0, ..p.clone() };
        let (mut a, mut b) = (Climate::new(p, 3), Climate::new(warm, 3));
        for d in 0..365 {
            let (wa, wb) = (a.day(0, d, false), b.day(0, d, false));
            assert!((wb.temp_c - wa.temp_c - 3.0).abs() < 1e-3);
        }
    }

    #[test]
    fn wind_climate_matches_rennes_statistics() {
        // Targets: Meteo-France fiche 35281001 (module header). 10-min mean
        // wind 3.9 m/s (Jan) .. 3.2 m/s (Aug), 3.6 m/s over the year; days
        // with a gust >= 16 m/s 41.7 a year (6.2 in January, 1.2 in August);
        // >= 28 m/s 0.6 a year; record 38 m/s in 45 years (1981-2026). Over
        // 1000 simulated years (one seed): the yearly and monthly counts
        // within +-20 % (monthly +-1 day), the 38 m/s return period between
        // 20 and 100 years (sampling of a 45-year record), the annual
        // maximum's median between 24 and 30 m/s (P(max >= 28) = 1 -
        // exp(-0.6) = 0.45 if gust days are Poisson). Tolerances: ours.
        let mut c = Climate::new(ClimateParams::default(), 11);
        let years = 1000u32;
        let mdays = [31u32, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
        let (mut n16, mut n28, mut n38) = ([0.0f64; 12], 0.0f64, 0.0f64);
        let (mut mean_jan, mut mean_aug, mut mean_all) = (0.0f64, 0.0f64, 0.0f64);
        let mut annual_max = Vec::new();
        for y in 0..years {
            let mut mx = 0.0f32;
            let (mut m, mut left) = (0usize, mdays[0]);
            for d in 0..365 {
                if left == 0 {
                    m += 1;
                    left = mdays[m];
                }
                left -= 1;
                let w = c.day(y, d, false);
                assert!(w.gust_ms >= w.wind_mean_ms && w.wind_mean_ms >= 0.0);
                mean_all += w.wind_mean_ms as f64;
                if m == 0 {
                    mean_jan += w.wind_mean_ms as f64;
                }
                if m == 7 {
                    mean_aug += w.wind_mean_ms as f64;
                }
                if w.gust_ms >= 16.0 {
                    n16[m] += 1.0;
                }
                n28 += (w.gust_ms >= 28.0) as u8 as f64;
                n38 += (w.gust_ms >= 38.0) as u8 as f64;
                mx = mx.max(w.gust_ms);
            }
            annual_max.push(mx);
        }
        let yf = years as f64;
        let obs = [6.2, 5.5, 4.8, 3.8, 2.5, 1.4, 1.4, 1.2, 1.7, 3.2, 4.0, 6.0];
        let sim: Vec<f64> = n16.iter().map(|n| n / yf).collect();
        let tot: f64 = sim.iter().sum();
        annual_max.sort_by(|a, b| a.total_cmp(b));
        let med = annual_max[annual_max.len() / 2];
        let ret38 = yf / n38.max(1.0);
        println!(
            "mean {:.2} (Jan {:.2}, Aug {:.2}) m/s; >=16: {tot:.1}/yr {sim:.1?}; >=28: {:.2}/yr; 38 m/s every {ret38:.0} yr; annual max median {med:.1} m/s, max {:.1}",
            mean_all / (yf * 365.0),
            mean_jan / (yf * 31.0),
            mean_aug / (yf * 31.0),
            n28 / yf,
            annual_max[annual_max.len() - 1]
        );
        assert!((3.4..3.8).contains(&(mean_all / (yf * 365.0))));
        assert!((3.6..4.2).contains(&(mean_jan / (yf * 31.0))) && (2.9..3.5).contains(&(mean_aug / (yf * 31.0))));
        assert!((33.4..50.0).contains(&tot), ">=16 m/s: {tot} days");
        for (m, (s, o)) in sim.iter().zip(obs.iter()).enumerate() {
            assert!((s - o).abs() <= 1.0, "month {m}: {s:.2} days >= 16 m/s vs {o}");
        }
        assert!((0.48..0.72).contains(&(n28 / yf)), ">=28 m/s: {}", n28 / yf);
        assert!((20.0..100.0).contains(&ret38), "38 m/s every {ret38} years");
        assert!((24.0..30.0).contains(&med), "annual max median {med}");
    }

    #[test]
    fn wind_does_not_change_temperature_or_rain() {
        // The wind draws use their own stream: the rest of the weather is
        // the same as with the wind switched off (zero mean, no gusts).
        let calm = ClimateParams { wind_mean_ms: 0.0, wind_amplitude_ms: 0.0, gust_scale_ms: 0.1, ..ClimateParams::default() };
        let mut a = Climate::new(ClimateParams::default(), 3);
        let mut b = Climate::new(calm, 3);
        for y in 0..3 {
            for d in 0..365 {
                let (wa, wb) = (a.day(y, d, false), b.day(y, d, false));
                assert_eq!((wa.temp_c, wa.precip_mm, wa.pet_mm, wa.tmin_c), (wb.temp_c, wb.precip_mm, wb.pet_mm, wb.tmin_c));
            }
        }
    }
}
