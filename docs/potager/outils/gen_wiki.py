# Entrées Wikipédia (phrases lues dans le wikitexte de la révision datée) et BBCH.
import json, os
from gen_core import add, E

META = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "wiki", "meta.json")))
LANGN = {"fr": "français", "en": "anglais", "de": "allemand"}
# mois -> (premier jour, dernier jour), année non bissextile, 1-based
M = {1: (1, 31), 2: (32, 59), 3: (60, 90), 4: (91, 120), 5: (121, 151), 6: (152, 181), 7: (182, 212),
     8: (213, 243), 9: (244, 273), 10: (274, 304), 11: (305, 334), 12: (335, 365)}
MN = {1: "janv.", 2: "févr.", 3: "mars", 4: "avr.", 5: "mai", 6: "juin", 7: "juil.", 8: "août", 9: "sept.", 10: "oct.", 11: "nov.", 12: "déc."}

def months(a, b):
    lab = MN[a] if a == b else f"{MN[a]}-{MN[b]}"
    return M[a][0], M[b][1], f"{lab} = DOY {M[a][0]}-{M[b][1]} (jour de l'année compté depuis 1, année non bissextile ; conversion par nous)"

def wk(sp, key, id, q, unit, value=None, mn=None, mx=None, site=None, extra=None, spread=None, quote=None, note=None, read="snippet"):
    m = META[key]
    lang = m["lang"]
    src = (f"Wikipédia en {LANGN[lang]}, article « {m['title']} », révision {m['revid']} du {m['ts'][:10]}.")
    if spread is None:
        spread = "range" if (mn is not None or mx is not None) and value is None else "single"
        if value is not None and (mn is not None or mx is not None):
            spread = "range"
    add(sp, id=id, quantity=q, site=site, extra=extra, value=value, min=mn, max=mx, unit=unit, spread=spread,
        source=src, url=f"https://{lang}.wikipedia.org/w/index.php?oldid={m['revid']}", kind="wikipedia", read=read,
        lang=lang, quote=quote, note=(note or "") + " Phrase lue dans le wikitexte de la révision ; l'article n'a pas été lu en entier ; la référence de l'article n'a pas été suivie.")

BBCH_SRC = ("Meier U. (éd.) 2001. Growth stages of mono- and dicotyledonous plants. BBCH Monograph, 2e édition. Federal "
            "Biological Research Centre for Agriculture and Forestry (BBA). (La réédition JKI 2018, doi:10.5073/20180906-074619, "
            "dit le contenu identique ; sa couche texte est illisible.)")
BBCH_URL = "https://www.daera-ni.gov.uk/sites/default/files/2026-07/BBCH-Skala_en.pdf"


def build():
    # ---------------- petits fruits ----------------
    sp = "fragaria_ananassa"
    wk(sp, "fr_fragaria", "frwiki_short_day_induction", "flower_induction_photoperiod_h", "hours", mx=13.0, spread="range",
       site="fraisiers non remontants (« de jours courts »)", extra="induction florale sous 13 h de jour et à 15 °C ou moins",
       note="Groupe photopériodique : jours courts.")
    wk(sp, "fr_fragaria", "frwiki_long_day_induction", "flower_induction_photoperiod_h", "hours", mn=16.0, mx=17.0,
       site="fraisiers remontants (« de jours longs »)", extra="induction florale entre 16 et 17 h de jour, à 15-20 °C",
       note="L'article signale un débat sur l'équivalence de « remontant » et « jour neutre ».")
    wk(sp, "fr_fragaria", "frwiki_heat_inhibition", "flower_inhibition_temp_c", "degC", mn=26.0, mx=30.0,
       site="fraisiers à jours neutres", extra="floraison et fructification inhibées au-delà de 26 à 30 °C selon la variété")
    wk(sp, "de_fragaria", "dewiki_planting_to_harvest", "planting_to_harvest_days", "days", mn=49.0, mx=56.0,
       site="plants frigo (« Frigopflanzen ») plantés en mai ou juin", extra="« 7-8 semaines » converties en jours par nous")
    wk(sp, "de_fragaria", "dewiki_yield_elsanta", "yield_t_ha", "t/ha", mn=30.0, spread="max_record",
       site="cultivar 'Elsanta', culture professionnelle", extra="« bis über 30 t/ha » : rendement élevé à très élevé",
       note="Classe « plus de » : la borne est dans min.")
    wk(sp, "de_fragaria", "dewiki_soil_ph", "soil_ph_range", "pH", mn=5.5, mx=6.5, site="culture", extra="sol légèrement acide favorable")
    add(sp, id="bbch_stolons", quantity="clonal_spread", site="BBCH, fraisier (section attribuée à « Meier et al., 1994 » dans le pied de page de la monographie)", extra="stolons : stade principal 4 « Development of stolons and young plants »",
        unit="category", source=BBCH_SRC + " Section Strawberry.", url=BBCH_URL, kind="handbook", read="full",
        note="Le stade principal 4 du fraisier est consacré aux stolons et aux plantes filles : la multiplication clonale fait partie du cycle décrit.")

    sp = "rubus_idaeus"
    wk(sp, "en_rubus_idaeus", "enwiki_soil_ph", "soil_ph_range", "pH", mn=6.0, mx=7.0, site="culture", extra="sol drainé, riche en matière organique")
    wk(sp, "en_rubus_idaeus", "enwiki_fruiting_canes", "fruiting_cane_age", "category", site="framboisiers cultivés",
       extra="non remontants : fruits sur les tiges de 2e année (floricanes) ; remontants : fruits en fin d'été sur les tiges de l'année (primocanes) et récolte d'été sur les tiges de 2e année")
    wk(sp, "de_rubus_idaeus", "dewiki_yield_germany_2024", "yield_t_ha", "t/ha", 8.3, site="Allemagne, 2024, exploitations agricoles",
       extra="près de 7000 t sur 382 ha de plein champ et 454 ha sous abri haut ; « im Mittel 8,3 t/ha »",
       note="Moyenne plein champ et abri confondus ; l'article précise que le plein champ rend nettement moins.")

    sp = "rubus_fruticosus"
    wk(sp, "fr_rubus_fruticosus", "frwiki_cane_length", "cane_length_m", "m", mn=3.0, mx=4.0, site="ronce commune, tiges aériennes",
       extra="tiges bisannuelles (plus rarement vivaces), d'abord dressées puis recourbées en fin de 1re année ; jusqu'à 10 m",
       note="Longueur des tiges, pas hauteur de la touffe.")
    wk(sp, "fr_rubus_fruticosus", "frwiki_cane_cycle", "shoot_lifespan", "category", site="ronce commune",
       extra="tiges bisannuelles, plus rarement vivaces")
    wk(sp, "fr_rubus_fruticosus", "frwiki_suckers", "sucker_density_per_m2", "-", 3.0, site="ronce commune",
       extra="drageons par m² en moyenne ; multiplication aussi par bouturage", note="Unité : drageons par m².")
    wk(sp, "de_rubus_fruticosus", "dewiki_clonal", "clonal_spread", "category", site="ronces (agrégat), multiplication végétative",
       extra="stolons jusqu'à 6 m chez certaines petites espèces, drageons, et surtout marcottage des tiges arquées au contact du sol (« Absenker »)")
    wk(sp, "de_rubus_fruticosus", "dewiki_yield_switzerland_2020", "yield_t_ha", "t/ha", 13.9, site="Suisse, 2020, mûres cultivées",
       extra="rapport calculé par nous : 460 t (estimation provisoire, hors bio) / 33 ha",
       note="Mûres cultivées (cultivars hybrides, souvent sans épines), pas la ronce sauvage.")

    sp = "ribes_nigrum"
    wk(sp, "en_ribes_nigrum", "enwiki_flower_frost", "frost_damage_temp_c", "degC", -1.9, site="cassissier, fleurs ouvertes ou en bouton",
       extra="organe : fleurs")
    wk(sp, "fr_ribes_nigrum", "frwiki_flower_frost", "frost_damage_temp_c", "degC", -2.0, site="cassissier, fleurs ouvertes ou en bouton",
       extra="organe : fleurs", note="Même phrase que l'article anglais, arrondie.")
    wk(sp, "en_ribes_nigrum", "enwiki_soil_ph", "soil_ph_range", "pH", 6.0, site="culture", extra="« about 6 » idéal ; chauler un sol trop acide")

    sp = "vitis_vinifera"
    wk(sp, "fr_vitis", "frwiki_root_depth", "root_depth_m", "m", mn=2.0, mx=5.0, site="vigne cultivée", extra="généralement 2 à 5 m, parfois 12-15 m ou plus")
    wk(sp, "fr_vitis", "frwiki_root_depth_record", "root_depth_m", "m", mx=15.0, spread="max_record", site="vigne cultivée", extra="« parfois jusqu'à 12-15 mètres voire plus »",
       note="Record : la borne est dans max.")
    wk(sp, "en_vitis", "enwiki_anthocyanin_temp", "anthocyanin_opt_temp_c", "degC", mn=16.0, mx=22.0, site="raisin, de la véraison à la vendange",
       extra="anthocyanes corrélées positivement aux températures de 16-22 °C")

    sp = "vaccinium_myrtillus"
    wk(sp, "de_vaccinium_myrtillus", "dewiki_height", "height_m", "m", mn=0.1, mx=0.6, site="sous-arbrisseau, station naturelle", extra="10-60 cm convertis en m")
    wk(sp, "de_vaccinium_myrtillus", "dewiki_root_depth", "root_depth_m", "m", mx=1.0, spread="max_record", site="station naturelle", extra="« Tiefwurzler (bis 1 m) »")
    wk(sp, "de_vaccinium_myrtillus", "dewiki_longevity", "longevity_years", "years", mx=30.0, spread="max_record", site="pied (ramet)",
       extra="« bis zu 30 Jahren » ; le clone, par ses rhizomes, peut être plus âgé et couvrir plusieurs milliers de m²")
    wk(sp, "de_vaccinium_myrtillus", "dewiki_clonal", "clonal_spread", "category", site="station naturelle",
       extra="multiplication végétative par rhizomes traçants (« Ausläuferbildung (Wurzelkriecher) »), jusqu'à plusieurs milliers de m²")
    lo, hi, ex = months(4, 5)
    wk(sp, "en_vaccinium_myrtillus", "enwiki_flowering", "flowering_doy", "doy", mn=float(lo), mx=float(hi), site="aire naturelle", extra=ex)
    lo, hi, ex = months(7, 9)
    wk(sp, "de_vaccinium_myrtillus", "dewiki_fruit", "fruit_maturity_doy", "doy", mn=float(lo), mx=float(hi), site="aire naturelle", extra=ex)
    wk(sp, "de_vaccinium_myrtillus", "dewiki_fruit_diameter", "fruit_diameter_cm", "cm", mx=1.0, spread="max_record", site="baie mûre", extra="« maximal 1 Zentimeter »")
    wk(sp, "de_vaccinium_myrtillus", "dewiki_mycorrhiza", "mycorrhiza_type", "category", site="station naturelle",
       extra="mycorhize (« Wurzelpilzen (Mykorrhiza) ») qui lui permet d'exploiter l'humus brut",
       note="La phrase ne nomme pas le type ; les Éricacées sont connues pour la mycorhize éricoïde (non sourcé ici).")
    wk(sp, "de_vaccinium_myrtillus", "dewiki_landolt_r", "soil_reaction_indicator", "category", site="Suisse (Landolt et al. 2010 cité par l'article)",
       extra="Landolt R = 3 (« stark sauer ») ; L = 2 ; F = 3w+ ; N = 2", note="Indicateur de réaction du sol : sol très acide.")
    wk(sp, "de_vaccinium_myrtillus", "dewiki_altitude", "max_altitude_m", "m", 2350.0, spread="max_record", site="Alpes, sous la protection de la neige",
       extra="2840 m cité pour un site des Grisons (Munt Baselgia)")

    sp = "vaccinium_corymbosum"
    wk(sp, "en_vaccinium_corymbosum", "enwiki_chilling", "chilling_hours", "hours", mn=800.0, spread="range", site="cultivars de myrtille arbustive",
       extra="« most cultivars have a chilling requirement greater than 800 hours »", note="Borne basse : la plupart des cultivars demandent plus.")
    wk(sp, "en_vaccinium_corymbosum", "enwiki_soil_ph", "soil_ph_range", "pH", mn=4.5, mx=5.5, site="culture", extra="sol très acide obligatoire")
    wk(sp, "fr_vaccinium_corymbosum", "frwiki_winter_hardiness", "winter_hardiness_c", "degC", -30.0, site="aire naturelle (Amérique du Nord)",
       extra="résiste jusqu'à -30 °C ; moins rustique que V. angustifolium")

    # ---------------- légumes-fruits ----------------
    sp = "solanum_lycopersicum"
    wk(sp, "fr_tomato", "frwiki_growth_temp_opt", "growth_temp_opt_c", "degC", mn=15.0, mx=25.0, site="culture", extra="15 °C la nuit, 25 °C le jour")
    wk(sp, "fr_tomato", "frwiki_cold_damage", "cold_damage_temp_c", "degC", 2.0, site="culture", extra="« craint le gel et ne supporte pas les températures inférieures à + 2 °C »")
    wk(sp, "fr_tomato", "frwiki_transplanting", "transplanting_doy", "doy", mn=105.0, mx=135.0, site="France, repiquage en pleine terre",
       extra="15 avril-15 mai = DOY 105-135 (conversion par nous), « sitôt que la période des gelées est passée »")
    wk(sp, "fr_tomato", "frwiki_yield_france_2017", "yield_t_ha", "t/ha", 158.9, site="France, 2017, toutes cultures (serres comprises)",
       extra="743 772 t sur 4681 ha", note="L'article cite FranceAgriMer, Chiffres clés 2017.")
    wk(sp, "fr_tomato", "frwiki_yield_south_europe", "yield_t_ha", "t/ha", mn=50.0, mx=90.0, site="pays du sud de l'Europe", extra="plein champ dominant ; le nord, sous serre, atteint 418-499 t/ha")

    sp = "capsicum_annuum"
    wk(sp, "de_pepper", "dewiki_fruit_set_temp", "fruit_set_temp_c", "degC", mn=16.0, mx=32.0, site="poivron, culture", extra="taux de fécondation le plus élevé")
    wk(sp, "de_pepper", "dewiki_flower_formation_temp", "flower_formation_temp_opt_c", "degC", mn=16.0, mx=21.0, site="poivron, culture", extra="optimum de formation des fleurs")
    wk(sp, "de_pepper", "dewiki_flower_drop_night", "flower_abortion_temp_c", "degC", 24.0, site="poivron, culture",
       extra="nuits au-dessus de 24 °C : chute des fleurs ; au-dessus de 32 °C la nuit, le début du développement des fruits est inhibé")

    sp = "solanum_melongena"
    wk(sp, "fr_eggplant", "frwiki_growth_temp_range", "growth_temp_range_c", "degC", mn=10.0, mx=35.0, site="culture",
       extra="plage 10-12 °C à 32-35 °C ; optimum nocturne 17-22 °C, diurne 22-27 °C")
    wk(sp, "fr_eggplant", "frwiki_germination_opt", "germination_temp_opt_c", "degC", mn=20.0, mx=30.0, site="semis", extra="optimum de germination")
    wk(sp, "fr_eggplant", "frwiki_transplant_min_temp", "transplant_min_temp_c", "degC", 10.0, site="climat tempéré chaud", extra="repiquage de plants de 6-7 semaines quand la minimale atteint 10 °C")
    wk(sp, "fr_eggplant", "frwiki_soil_ph", "soil_ph_range", "pH", mn=5.5, mx=6.0, site="culture", extra="sol légèrement acide et drainant")
    wk(sp, "fr_eggplant", "frwiki_yield_france", "yield_t_ha", "t/ha", 25.0, site="France, Midi (vallées du Rhône et de la Garonne)", extra="rendement moyen")
    wk(sp, "en_eggplant", "enwiki_sowing_lead", "sowing_to_transplant_days", "days", mn=56.0, mx=70.0, site="climat tempéré, semis à l'abri",
       extra="semis 8 à 10 semaines avant la date sans gel (converties en jours par nous)")

    sp = "cucurbita_pepo"
    lo, hi, ex = months(4, 4)
    wk(sp, "fr_zucchini", "frwiki_sowing", "sowing_doy", "doy", mn=float(lo), mx=float(hi), site="climat tempéré, semis en godet à environ 20 °C", extra=ex)

    sp = "cucurbita_maxima"
    wk(sp, "fr_cmaxima", "frwiki_fruit_mass", "fruit_mass_g", "g", mx=200000.0, spread="max_record", site="potirons, selon les variétés",
       extra="« de moins d'un kilogramme à plus de 200 kg »", note="Classe « plus de 200 kg » : la borne est dans max ; le bas de gamme est sous 1 kg.")
    wk(sp, "de_cmaxima", "dewiki_record_fruit", "fruit_mass_g", "g", 621000.0, spread="max_record", site="Autriche, 2016, concours",
       extra="621 kg (légende d'image de l'article)", note="Record de concours, hors culture courante.")
    wk(sp, "en_cmaxima", "enwiki_soil_ph", "soil_ph_range", "pH", mn=6.0, mx=6.8, site="culture")

    sp = "cucumis_sativus"
    wk(sp, "fr_cucumber", "frwiki_yield_france_2017", "yield_t_ha", "t/ha", 228.2, site="France, 2017", extra="133 498 t sur 585 ha (serres en majorité)",
       note="L'article cite FranceAgriMer, Chiffres clés 2017.")
    wk(sp, "de_cucumber", "dewiki_yield_usa_2023", "yield_t_ha", "t/ha", 19.51, site="États-Unis, 2023, concombres et cornichons", extra="plein champ dominant")

    sp = "cucumis_melo"
    wk(sp, "fr_melon", "frwiki_yield_france_2024", "yield_t_ha", "t/ha", 22.8, site="France, 2024", extra="322 410 t sur 14 110 ha")
    wk(sp, "de_melon", "dewiki_winter_melon_mass", "fruit_mass_g", "g", mn=1500.0, mx=3000.0, site="melons d'hiver (groupe Inodorus)", extra="1,5 à 3 kg")

    # ---------------- légumineuses ----------------
    sp = "phaseolus_vulgaris"
    wk(sp, "fr_bean", "frwiki_twining_trigger", "twining_trigger_temp_c", "degC", 30.0, site="haricot",
       extra="une température chaude (30 °C) au stade de la première feuille trifoliolée déclenche toujours le port volubile")
    wk(sp, "fr_bean", "frwiki_nodule_temp", "n_fixation_temp_c", "degC", mn=25.0, mx=30.0, site="haricot, nodosités", extra="optimum de développement des nodosités ; pH 6-7")
    wk(sp, "fr_bean", "frwiki_foliage_frost", "frost_damage_temp_c", "degC", -1.0, site="haricot", extra="organe : feuillage ; « le feuillage gèle à partir de -1 °C »")
    wk(sp, "fr_bean", "frwiki_sowing_temp", "sowing_min_temp_c", "degC", 15.0, site="France moyenne", extra="température moyenne de l'air ; sol à 15-18 °C ; vers la mi-mai, après les saints de glace")
    wk(sp, "fr_bean", "frwiki_heat_abortion", "flower_abortion_temp_c", "degC", 32.0, site="haricot", extra="fortes chaleurs : avortement des fleurs et des gousses")
    wk(sp, "fr_bean", "frwiki_harvest_green", "sowing_to_harvest_days", "days", mn=40.0, spread="range", site="haricot vert (gousses immatures)", extra="« à partir de 40 jours » selon les variétés")
    wk(sp, "fr_bean", "frwiki_harvest_dry", "sowing_to_harvest_days", "days", mn=75.0, mx=90.0, site="haricot sec (grains)", extra="deux mois et demi à trois mois, convertis en jours par nous (30 j par mois)")
    wk(sp, "fr_bean", "frwiki_yield_green_dwarf", "yield_t_ha", "t/ha", mn=7.0, mx=8.0, site="haricot vert nain, conditions optimales")
    wk(sp, "fr_bean", "frwiki_yield_green_pole", "yield_t_ha", "t/ha", mn=14.0, mx=16.0, site="haricot vert à rames, conditions optimales")
    wk(sp, "fr_bean", "frwiki_soil_ph", "soil_ph_range", "pH", 6.5, site="haricot", extra="pH optimum ; s'accommode de sols plus basiques")

    sp = "lathyrus_oleraceus"
    wk(sp, "fr_pea", "frwiki_germination_min", "germination_temp_min_c", "degC", 5.0, site="pois", extra="« peut germer à partir de +5 °C »")
    wk(sp, "fr_pea", "frwiki_flower_frost", "frost_damage_temp_c", "degC", -3.5, site="pois", extra="organe : fleurs ; nœuds végétatifs détruits à partir de -6 °C ; jeunes plants tolérants")
    wk(sp, "fr_pea", "frwiki_growth_temp_opt", "growth_temp_opt_c", "degC", mn=15.0, mx=19.0, site="pois", extra="température moyenne optimale ; au-delà de 27 °C végétation et pollinisation affectées")
    wk(sp, "fr_pea", "frwiki_soil_ph", "soil_ph_range", "pH", mn=5.5, mx=7.0, site="pois")
    wk(sp, "fr_pea", "frwiki_n_fixation_share", "n_fixation_share", "fraction", 0.7, site="pois protéagineux",
       extra="besoins en azote ~250 kg/ha couverts par les reliquats du sol et « surtout (environ 70 %) » par la fixation symbiotique",
       note="L'apport massif d'engrais azoté inhiberait l'activité des nodosités.")
    wk(sp, "fr_pea", "frwiki_n_need", "crop_n_demand", "kg/ha", 250.0, site="pois protéagineux", extra="besoins totaux en azote de la culture")
    wk(sp, "fr_pea", "frwiki_yield_france_2006", "yield_t_ha", "t/ha", 4.4, site="France, 2006, pois protéagineux (grain sec)", extra="44 q/ha convertis en t/ha par nous")
    wk(sp, "fr_pea", "frwiki_yield_petits_pois", "yield_t_ha", "t/ha", mn=4.0, mx=7.0, site="petits pois (récolte en vert)", extra="40 à 70 q/ha convertis en t/ha par nous")
    wk(sp, "en_pea", "enwiki_sowing_soil_temp", "sowing_min_temp_c", "degC", 10.0, site="pois", extra="semer dès que le sol atteint 10 °C ; croissance optimale 13-18 °C")

    sp = "vicia_faba"
    wk(sp, "de_faba", "dewiki_germination_min", "germination_temp_min_c", "degC", mn=2.0, mx=3.0, site="féverole et fève", extra="température du sol à laquelle les graines germent déjà")
    wk(sp, "de_faba", "dewiki_vernalisation", "vernalisation_need", "category", site="féverole et fève",
       extra="besoin d'un certain stimulus de vernalisation et bonne résistance au gel : semis possible dès février en sol ouvert hors gel")
    wk(sp, "de_faba", "dewiki_n_residual", "n_residual_after_crop", "kg/ha", mx=125.0, spread="max_record", site="féverole, après récolte",
       extra="« bis zu 125 kg Stickstoff pro Hektar » restent dans le sol pour la culture suivante")
    wk(sp, "de_faba", "dewiki_seed_yield", "yield_t_ha", "t/ha", mn=1.5, mx=7.0, site="féverole, grain sec", extra="15 à 70 dt/ha convertis en t/ha par nous")
    wk(sp, "fr_faba", "frwiki_growth_temp_opt", "growth_temp_opt_c", "degC", 20.0, site="fève", extra="« température optimale de croissance autour de 20 °C » ; craint les fortes chaleurs ; pH ≥ 6")
    wk(sp, "en_faba", "enwiki_sowing_italy", "sowing_doy", "doy", 306.0, site="Italie, tradition", extra="semis le 2 novembre (Toussaint des morts) = DOY 306 (conversion par nous)")

    sp = "vicia_lens"
    wk(sp, "fr_lentil", "frwiki_soil_ph", "soil_ph_range", "pH", mn=6.0, mx=8.0, site="lentille", extra="sol léger, sablonneux, légèrement calcaire")
    wk(sp, "fr_lentil", "frwiki_yield", "yield_t_ha", "t/ha", 1.4, site="lentille, grain sec", extra="« environ 1400 kg/ha » ; jusqu'à 3600 kg/ha observés")
    wk(sp, "fr_lentil", "frwiki_yield_record", "yield_t_ha", "t/ha", 3.6, spread="max_record", site="lentille, grain sec", extra="3600 kg/ha observés")

    # ---------------- racines et tubercules ----------------
    sp = "daucus_carota"
    wk(sp, "fr_carrot", "frwiki_growth_temp_opt", "growth_temp_opt_c", "degC", mn=16.0, mx=21.0, site="carotte cultivée", extra="température moyenne optimale")
    wk(sp, "de_carrot", "dewiki_vernalisation", "vernalisation_temp_range_c", "degC", mn=1.0, mx=10.0, site="carotte cultivée",
       extra="un stimulus de froid de 1 à 10 °C après la phase juvénile peut faire monter la carotte dès la 1re année")
    wk(sp, "fr_carrot", "frwiki_yield_france_2017", "yield_t_ha", "t/ha", 44.7, site="France, 2017", extra="559 472 t sur 12 507 ha",
       note="L'article cite FranceAgriMer, Chiffres clés 2017.")
    wk(sp, "en_carrot", "enwiki_soil_ph", "soil_ph_range", "pH", mn=6.3, mx=6.8, site="culture", extra="sol profond, meuble, drainé")
    wk(sp, "de_carrot", "dewiki_soil_ph", "soil_ph_range", "pH", mn=6.5, mx=7.5, site="culture", extra="optimum")

    sp = "raphanus_sativus"
    wk(sp, "en_radish", "enwiki_growth_temp_opt", "growth_temp_opt_c", "degC", mn=10.0, mx=18.3, site="radis", extra="meilleure qualité des racines à 50-65 °F (convertis en °C par nous) et sous des jours de longueur modérée")
    wk(sp, "en_radish", "enwiki_soil_ph", "soil_ph_range", "pH", mn=6.5, mx=7.0, site="radis", extra="plein soleil, limon sableux léger")

    sp = "solanum_tuberosum"
    wk(sp, "fr_potato", "frwiki_root_depth", "root_depth_m", "m", mx=0.8, spread="max_record", site="pomme de terre", extra="système fasciculé superficiel, « peut s'enfoncer jusqu'à 0,8 m »")
    wk(sp, "de_potato", "dewiki_growth_temp_opt", "growth_temp_opt_c", "degC", mn=18.0, mx=20.0, site="pomme de terre cultivée", extra="moyenne journalière optimale")
    wk(sp, "de_potato", "dewiki_tuber_night_temp", "tuberisation_max_night_temp_c", "degC", 15.0, site="pomme de terre cultivée", extra="nuit au plus à 15 °C pour favoriser la tubérisation")
    wk(sp, "de_potato", "dewiki_tuber_soil_temp", "tuber_growth_soil_temp_c", "degC", mn=15.0, mx=18.0, site="pomme de terre cultivée", extra="température du sol optimale pour la croissance des tubercules")
    wk(sp, "de_potato", "dewiki_growth_limits", "growth_temp_range_c", "degC", mn=10.0, mx=30.0, site="pomme de terre cultivée", extra="sous 10 °C ou au-dessus de 30 °C la croissance s'arrête presque")
    wk(sp, "de_potato", "dewiki_planting_soil_temp", "planting_min_soil_temp_c", "degC", 8.0, site="plantation", extra="sol à 8 °C au moins (moins si les plants sont prégermés)")
    wk(sp, "de_potato", "dewiki_maturity_groups", "crop_cycle_days", "days", mn=90.0, mx=180.0, site="groupes de précocité",
       extra="précoces 90-120 j, mi-précoces 120-150 j, tardives 150-180 j")
    wk(sp, "de_potato", "dewiki_soil_ph", "soil_ph_range", "pH", mn=5.0, mx=6.0, site="culture")
    wk(sp, "de_potato", "dewiki_yield_germany", "yield_t_ha", "t/ha", 39.0, mx=43.8, site="Allemagne, moyenne citée", extra="« durchschnittliche Hektarertrag » 39,0 t/ha ; 2023 : 43,8 t/ha",
       note="La période de la moyenne n'est pas explicite dans la phrase ; 43,8 t/ha pour 2023 en max.")
    wk(sp, "fr_potato", "frwiki_yield_europe_2024", "yield_t_ha", "t/ha", 25.25, site="Europe, 2024", extra="Océanie 42,66 ; Amériques 30,47 ; Asie 22,22 ; Afrique 15,43 t/ha")
    add(sp, id="bbch_tuber_initiation", quantity="bbch_stage_definition", site="BBCH, pomme de terre (section attribuée à « Hack et al., 1993 » dans le pied de page de la monographie)",
        extra="stade 40 : initiation de la tubérisation, extrémité des premiers stolons gonflée au double du diamètre du stolon ; 41-48 : 10 à 100 % de la masse finale ; 49 : peau formée",
        unit="category", source=BBCH_SRC + " Section Potato.", url=BBCH_URL, kind="handbook", read="full",
        note="Définition des stades de tubérisation, à relier au stade idrp de STICS.")

    sp = "pastinaca_sativa"
    wk(sp, "fr_parsnip", "frwiki_life_cycle", "life_cycle", "category", site="panais", extra="bisannuelle ; 0,5-1 m de haut en fleur")
    lo, hi, ex = months(2, 6)
    wk(sp, "fr_parsnip", "frwiki_sowing", "sowing_doy", "doy", mn=float(lo), mx=float(hi), site="France", extra=ex + " ; récolte 4 mois après le semis")
    wk(sp, "fr_parsnip", "frwiki_yield", "yield_t_ha", "t/ha", mn=35.0, mx=50.0, site="panais")
    wk(sp, "de_parsnip", "dewiki_yield", "yield_t_ha", "t/ha", 45.0, site="Allemagne, moyenne", extra="« durchschnittlich ca. 45 t/ha » ; jusqu'à 70 t/ha irrigué ; 15 t/ha de feuilles")
    wk(sp, "de_parsnip", "dewiki_root_mass", "storage_organ_mass_g", "g", mn=100.0, mx=1200.0, site="racine récoltée", extra="0,1 à 1,2 kg")
    wk(sp, "de_parsnip", "dewiki_germination_days", "emergence_days", "days", mn=15.0, mx=20.0, site="semis en plein champ", extra="« Die Keimung braucht 15 bis 20 Tage »")
    wk(sp, "de_parsnip", "dewiki_soil_ph", "soil_ph_range", "pH", mn=5.5, mx=7.0, site="culture")

    sp = "brassica_rapa"
    wk(sp, "de_turnip", "dewiki_sowing_to_harvest", "sowing_to_harvest_days", "days", mn=50.0, mx=100.0, site="navet", extra="selon les variétés")

    # ---------------- feuilles et bulbes ----------------
    sp = "lactuca_sativa"
    wk(sp, "de_lettuce", "dewiki_bolting_height", "height_m", "m", mn=0.3, mx=1.0, site="laitue montée en graine (l'été)", extra="hampe florale de 30-100 cm",
       note="Hauteur de la plante montée, pas de la pomme récoltée.")
    wk(sp, "en_lettuce", "enwiki_soil_ph", "soil_ph_range", "pH", mn=6.0, mx=6.8, site="culture", extra="plein soleil, sol meuble riche en azote")

    sp = "brassica_oleracea"
    wk(sp, "fr_cabbage", "frwiki_life_cycle", "life_cycle", "category", site="chou cabus", extra="bisannuelle formant une rosette de 30 à 60 cm de haut et de large")
    wk(sp, "en_cabbage", "enwiki_root_top", "root_fraction_top_30cm", "fraction", 0.9, site="chou", extra="~90 % de la masse racinaire dans les 20-30 premiers cm ; quelques latérales jusqu'à 2 m")
    wk(sp, "en_cabbage", "enwiki_root_max", "root_depth_m", "m", mx=2.0, spread="max_record", site="chou", extra="racines latérales jusqu'à 2 m")
    wk(sp, "en_cabbage", "enwiki_growth_temp", "growth_temp_opt_c", "degC", mn=4.0, mx=24.0, site="chou", extra="meilleure croissance ; des périodes prolongées hors de la plage peuvent provoquer une montée prématurée")
    wk(sp, "en_cabbage", "enwiki_emergence", "emergence_days", "days", mn=4.0, mx=6.0, site="semis à ~13 mm", extra="sol à 20-30 °C")
    wk(sp, "en_cabbage", "enwiki_soil_ph", "soil_ph_range", "pH", mn=6.0, mx=6.8, site="culture")

    sp = "allium_ampeloprasum"
    wk(sp, "de_leek", "dewiki_life_cycle", "life_cycle", "category", site="poireau (Lauch)", extra="bisannuelle de 60 à 80 cm")
    wk(sp, "de_leek", "dewiki_height", "height_m", "m", mn=0.6, mx=0.8, site="poireau", extra="60-80 cm convertis en m")
    lo, hi, ex = months(3, 4)
    wk(sp, "de_leek", "dewiki_sowing", "sowing_doy", "doy", mn=float(lo), mx=float(hi), site="Allemagne, sortes d'automne et d'hiver, pépinière en plein champ", extra=ex)
    wk(sp, "de_leek", "dewiki_transplanting", "transplanting_doy", "doy", mn=141.0, mx=212.0, site="Allemagne, sortes d'automne et d'hiver",
       extra="fin mai-début juin à fin juillet ; « fin mai » pris au 21 mai = DOY 141, fin juillet = DOY 212 (conversion par nous)")
    wk(sp, "de_leek", "dewiki_yield_winter", "yield_t_ha", "t/ha", 25.0, site="poireau d'hiver", extra="« um 25 t pro Hektar »")
    wk(sp, "fr_leek", "frwiki_yield_france_2017", "yield_t_ha", "t/ha", 31.9, site="France, 2017", extra="158 273 t sur 4955 ha",
       note="L'article cite FranceAgriMer, Chiffres clés 2017.")
    wk(sp, "fr_leek", "frwiki_planting_to_harvest", "planting_to_harvest_days", "days", mn=150.0, mx=210.0, site="poireau",
       extra="récolte 5 à 7 mois après la plantation (30 j par mois, conversion par nous) ; section marquée « à sourcer » dans l'article")

    sp = "allium_cepa"
    wk(sp, "en_onion", "enwiki_long_day", "bulbing_photoperiod_h", "hours", mn=14.0, spread="range", site="oignons européens traditionnels (« long-day »)", extra="bulbes formés seulement après 14 h de jour ou plus")
    wk(sp, "en_onion", "enwiki_intermediate_day", "bulbing_photoperiod_h", "hours", mn=12.0, mx=13.0, site="oignons d'Europe du Sud et d'Afrique du Nord (« intermediate-day »)")
    wk(sp, "en_onion", "enwiki_short_day", "bulbing_photoperiod_h", "hours", mn=11.0, mx=12.0, site="oignons « short-day », semés à l'automne en climat doux")
    wk(sp, "en_onion", "enwiki_bulbing_weeks", "sowing_to_bulbing_days", "days", mn=84.0, mx=126.0, site="oignon", extra="bulbaison après 12 à 18 semaines (converties en jours par nous)")
    wk(sp, "de_onion", "dewiki_vernalisation", "vernalisation_temp_c", "degC", 6.0, site="sortes d'Europe centrale", extra="environ 6 °C pendant au moins deux semaines déclenchent la montée",
       note="Les bulbilles sont gardées 3-4 semaines à 30-40 °C après récolte pour éviter la montée.")
    lo, hi, ex = months(3, 4)
    wk(sp, "de_onion", "dewiki_sowing", "sowing_doy", "doy", mn=float(lo), mx=105.0, site="Allemagne, semis direct", extra="mars à début avril = DOY 60-105 (« début avril » pris au 15 avril ; conversion par nous)")
    wk(sp, "fr_onion", "frwiki_yield_france_2017", "yield_t_ha", "t/ha", 36.8, site="France, 2017", extra="452 182 t sur 12 274 ha", note="L'article cite FranceAgriMer, Chiffres clés 2017.")
    wk(sp, "fr_onion", "frwiki_life_cycle", "life_cycle", "category", site="oignon", extra="herbacée bisannuelle")

    sp = "allium_sativum"
    wk(sp, "en_garlic", "enwiki_cloves", "cloves_per_bulb", "-", mn=10.0, mx=20.0, site="ail", extra="bulbe de 10 à 20 caïeux")
    wk(sp, "en_garlic", "enwiki_scape", "height_m", "m", mx=1.0, spread="max_record", site="ail, hampe florale", extra="hampe dressée jusqu'à 1 m")

    sp = "spinacia_oleracea"
    wk(sp, "en_spinach", "enwiki_life_cycle", "life_cycle", "category", site="épinard", extra="annuelle (rarement bisannuelle)")
    wk(sp, "en_spinach", "enwiki_height", "height_m", "m", mx=0.3, spread="max_record", site="épinard", extra="jusqu'à 1 ft (~30 cm)")

    sp = "ocimum_basilicum"
    wk(sp, "fr_basil", "frwiki_height", "height_m", "m", mn=0.2, mx=0.6, site="basilic", extra="20-60 cm")
    wk(sp, "de_basil", "dewiki_height", "height_m", "m", mn=0.12, mx=0.7, site="basilic", extra="annuelle de 12-70 cm")
    wk(sp, "de_basil", "dewiki_life_cycle", "life_cycle", "category", site="basilic", extra="herbacée annuelle dressée")
    wk(sp, "en_basil", "enwiki_germination_opt", "germination_temp_opt_c", "degC", mn=34.5, mx=39.0, site="graines de basilic", extra="optimum de germination",
       note="Phrase marquée {{cn}} (référence manquante) dans l'article : à confirmer.")
    wk(sp, "en_basil", "enwiki_germination_min", "germination_temp_min_c", "degC", mn=9.8, mx=13.2, site="graines de basilic", extra="minimum de germination",
       note="Phrase marquée {{cn}} (référence manquante) dans l'article : à confirmer.")
    wk(sp, "de_basil", "dewiki_growth_min", "base_temp_growth_c", "degC", 12.0, site="basilic", extra="« unter 12 °C findet praktisch kein Wachstum statt »")
    wk(sp, "de_basil", "dewiki_soil_ph", "soil_ph_range", "pH", mn=6.5, mx=7.2, site="culture")
    wk(sp, "fr_basil", "frwiki_transplanting", "transplanting_doy", "doy", mn=141.0, mx=151.0, site="France, pleine terre",
       extra="« vers la fin mai », hors gelées : 21-31 mai = DOY 141-151 (conversion par nous)")

    sp = "petroselinum_crispum"
    wk(sp, "fr_parsley", "frwiki_frost", "frost_damage_temp_c", "degC", -6.0, site="persil", extra="sensible aux gelées prolongées sous -6 °C")
    wk(sp, "en_parsley", "enwiki_life_cycle", "life_cycle", "category", site="persil", extra="bisannuelle : rosette et racine pivotante de réserve la 1re année, floraison la 2e")
    wk(sp, "de_parsley", "dewiki_height", "height_m", "m", mn=0.3, mx=0.9, site="persil en fleur", extra="30-90 cm, rarement 1 m")

build()

CIVAM_SRC = ("CIVAM, avec la Draaf et l'ARS Auvergne-Rhône-Alpes (Programme national pour l'alimentation). Calendrier des semis, "
             "plantations et récoltes (fiche technique, 4 p., 2017).")
CIVAM_URL = "https://draaf.auvergne-rhone-alpes.agriculture.gouv.fr/IMG/pdf/FICHE_TECH_CALENDRIER_SEMIS_PLANTATIONS_RECOLTES-2_cle091634.pdf"
QK = {"semis": "sowing_doy", "plantation": "transplanting_doy", "récolte": "harvest_doy"}

def civam(sp, line, what, a, b, idx=""):
    lo, hi, ex = months(a, b)
    add(sp, id=f"civam_{QK[what].replace('_doy', '')}{idx}", quantity=QK[what], site=f"Auvergne-Rhône-Alpes, jardin potager ; ligne « {line} »",
        extra=f"{what} : " + ex, min=float(lo), max=float(hi), unit="doy", spread="range", source=CIVAM_SRC, url=CIVAM_URL,
        kind="secondary", read="table", lang="fr",
        note="Calendrier en barres de couleur sans chiffres : lecture graphique par nous, arrondie au mois (± un demi-mois). Calendrier indicatif pour le centre-est de la France, pas pour Rennes.")

def build_civam():
    for sp, line, rows in [
        ("lactuca_sativa", "Laitues", [("semis", 2, 10), ("récolte", 3, 11)]),
        ("spinacia_oleracea", "Epinard", [("semis", 2, 4), ("semis", 8, 9, "_autumn"), ("récolte", 4, 6), ("récolte", 9, 12, "_autumn")]),
        ("phaseolus_vulgaris", "Haricots", [("semis", 5, 7), ("récolte", 6, 9)]),
        ("lathyrus_oleraceus", "Pois", [("semis", 3, 7), ("récolte", 6, 9)]),
        ("petroselinum_crispum", "Persil et Ciboulette", [("semis", 4, 8), ("récolte", 1, 12)]),
        ("brassica_oleracea", "Choux frisé, blanc, rouge", [("plantation", 3, 8), ("récolte", 8, 12)]),
        ("allium_ampeloprasum", "Poireaux", [("semis", 4, 5), ("plantation", 5, 8), ("récolte", 8, 12), ("récolte", 1, 2, "_winter")]),
        ("allium_sativum", "Ail", [("semis", 10, 11), ("récolte", 4, 6)]),
        ("allium_cepa", "Oignons", [("semis", 3, 6), ("récolte", 6, 8)]),
        ("cucumis_sativus", "Concombre", [("plantation", 5, 8), ("récolte", 7, 9)]),
        ("solanum_melongena", "Aubergine", [("plantation", 6, 7), ("récolte", 8, 9)]),
        ("capsicum_annuum", "Poivrons et piments", [("plantation", 6, 7), ("récolte", 8, 9)]),
        ("solanum_lycopersicum", "Tomates", [("plantation", 5, 8), ("récolte", 7, 9)]),
        ("solanum_tuberosum", "Pommes de terre", [("plantation", 2, 7), ("récolte", 4, 12)]),
        ("daucus_carota", "Carotte", [("semis", 3, 6), ("récolte", 6, 12)]),
        ("pastinaca_sativa", "Panais", [("semis", 3, 5), ("récolte", 8, 12)]),
        ("raphanus_sativus", "Radis", [("semis", 2, 4), ("semis", 8, 10, "_autumn"), ("récolte", 4, 5), ("récolte", 9, 11, "_autumn")]),
        ("beta_vulgaris", "Betterave", [("semis", 3, 8), ("récolte", 5, 12)]),
    ]:
        for r in rows:
            civam(sp, line, r[0], r[1], r[2], r[3] if len(r) > 3 else "")
    for e in E["allium_sativum"]:
        if e["id"] == "civam_sowing":
            e["note"] += " Pour l'ail, la barre « semis » est la plantation des caïeux à l'automne."

build_civam()

ORIG = [
    ("fragaria_ananassa", "en_fragaria", "hybride né en Bretagne dans les années 1750 du croisement de F. virginiana (est de l'Amérique du Nord) et de F. chiloensis (rapportée du Chili par Frézier en 1714)"),
    ("rubus_idaeus", "fr_rubus_idaeus", "Europe et Asie tempérée et froide (de la Turquie à la Sibérie, à la Chine et au Japon)"),
    ("rubus_fruticosus", "fr_rubus_fruticosus", "Eurasie"),
    ("ribes_rubrum", "en_ribes_rubrum", "Europe occidentale ; cultivars à gros fruits obtenus en Belgique et dans le nord de la France au XVIIe siècle"),
    ("ribes_nigrum", "en_ribes_nigrum", "parties tempérées de l'Europe centrale et du Nord et de l'Asie du Nord, sols humides et fertiles"),
    ("vitis_vinifera", "fr_vitis", "Proche-Orient ; domestiquée il y a 6000 à 8000 ans à partir de vignes sauvages eurasiatiques"),
    ("vaccinium_myrtillus", "en_vaccinium_myrtillus", "holarctique : presque toute l'Europe, Asie du Nord et centrale, Japon, Groenland, ouest du Canada et des États-Unis"),
    ("vaccinium_corymbosum", "en_vaccinium_corymbosum", "est du Canada, est et sud des États-Unis (de l'Ontario à la Nouvelle-Écosse, jusqu'à la Floride et l'est du Texas)"),
    ("solanum_lycopersicum", "fr_tomato", "Mexique ; espèces sauvages apparentées surtout andines (de l'Équateur au nord du Chili)"),
    ("capsicum_annuum", "fr_pepper", "de la Colombie au sud des États-Unis"),
    ("solanum_melongena", "fr_eggplant", "Asie, cultivée dès la préhistoire"),
    ("cucurbita_pepo", "fr_zucchini", "Amériques ; la courgette est une sélection italienne du XVIIIe siècle"),
    ("cucurbita_maxima", "fr_cmaxima", "sud de l'Amérique du Sud (Argentine, Uruguay)"),
    ("cucumis_sativus", "fr_cucumber", "contreforts de l'Himalaya, nord de l'Inde ; domestiqué en Inde il y a au moins 3000 ans"),
    ("cucumis_melo", "fr_melon", "Afrique intertropicale (le genre Cucumis est probablement asiatique)"),
    ("phaseolus_vulgaris", "fr_bean", "Mésoamérique (une domestication double Mésoamérique et Andes a été proposée ; phrase marquée « référence nécessaire »)"),
    ("lathyrus_oleraceus", "fr_pea", "forme sauvage de l'est du bassin méditerranéen jusqu'au Caucase, à l'Iran et au Turkménistan"),
    ("vicia_faba", "en_faba", "ancêtre sauvage non identifié, origine inconnue ; légumineuses carbonisées d'un possible progéniteur sur le site natoufien d'el-Wad"),
    ("vicia_lens", "fr_lentil", "régions tempérées chaudes de l'Ancien Monde ; domestication attestée en Iran entre 9500 et 8000 ans avant notre ère"),
    ("daucus_carota", "fr_carrot", "époque et régions d'origine non clairement identifiées ; premières carottes domestiquées violettes et jaunes en Asie centrale et en Asie mineure"),
    ("beta_vulgaris", "en_beet", "espèce indigène des Açores, de l'Europe de l'Ouest à la Méditerranée et à l'Inde (Wikipédia fr : betterave potagère « originaire du Proche-Orient »)"),
    ("raphanus_sativus", "fr_radish", "quatre groupes génétiques domestiqués indépendamment, dont un de l'ouest de l'Eurasie (Méditerranée - mer Noire)"),
    ("solanum_tuberosum", "fr_potato", "zone restreinte du sud du Pérou et du nord-ouest de la Bolivie, il y a environ 8000 ans ; la sous-espèce tuberosum vient de Chiloé et du sud du Chili"),
    ("pastinaca_sativa", "fr_parsnip", "Europe (Eurasie pour l'article anglais)"),
    ("brassica_rapa", "fr_turnip", "probablement domestiqué indépendamment en Chine et en Europe de l'Est"),
    ("lactuca_sativa", "en_lettuce", "d'abord cultivée par les anciens Égyptiens, à partir d'une plante à huile (laitue sauvage L. serriola apparentée)"),
    ("brassica_oleracea", "en_cabbage", "probablement domestiqué quelque part en Europe avant 1000 av. J.-C."),
    ("allium_ampeloprasum", "fr_leek", "possiblement Europe ou Moyen-Orient, où il aurait été domestiqué"),
    ("allium_cepa", "fr_onion", "domestication il y a plusieurs milliers d'années, Baloutchistan ou plus largement de la Palestine à l'Inde"),
    ("allium_sativum", "fr_garlic", "Asie centrale"),
    ("spinacia_oleracea", "fr_spinach", "domestication probable en Asie centrale (Afghanistan, Tadjikistan actuels)"),
    ("ocimum_basilicum", "en_basil", "Asie tropicale et subtropicale et Australasie, de l'Inde et du Sri Lanka au sud-est de la Chine et au nord de l'Australie (Wikipédia fr : Asie du Sud ou Afrique centrale)"),
    ("petroselinum_crispum", "en_parsley", "Grèce, Balkans, Algérie et Maroc"),
]

def build_origin():
    for sp, key, txt in ORIG:
        wk(sp, key, f"{key[:2]}wiki_native_range", "native_range", "category", site="aire d'origine ou de domestication", extra=txt)
    add("ribes_uva_crispa", id="absence_native_range", quantity="native_range", site="aire d'origine", unit="category",
        source=f"Wikipédia en anglais, article « {META['en_ribes_uva_crispa']['title']} », révision {META['en_ribes_uva_crispa']['revid']}.",
        url=f"https://en.wikipedia.org/w/index.php?oldid={META['en_ribes_uva_crispa']['revid']}", kind="wikipedia", read="snippet",
        note="Entrée d'absence : l'article dit seulement que la culture est si ancienne qu'on distingue mal les buissons sauvages des échappés de culture.")

build_origin()

# Rendement allemand de la pomme de terre : deux entrées (moyenne citée et 2023)
for e in E["solanum_tuberosum"]:
    if e["id"] == "dewiki_yield_germany":
        e["max"] = None; e["spread"] = "single"
        e["extra"] = "« durchschnittliche Hektarertrag » 39,0 t/ha ; la période de la moyenne n'est pas explicite dans la phrase"
        e["note"] = e["note"].replace("La période de la moyenne n'est pas explicite dans la phrase ; 43,8 t/ha pour 2023 en max.", "")
wk("solanum_tuberosum", "de_potato", "dewiki_yield_germany_2023", "yield_t_ha", "t/ha", 43.8, site="Allemagne, 2023", extra="« 2023: 43,8 t/ha »")
