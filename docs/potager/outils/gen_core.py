# Entrées tirées de FAO-56, Harrington (OSU), STICS v10 (pySTICS), Agreste Bretagne.
# Chaque fonction ajoute des dicts à E[subject].
from collections import defaultdict
E = defaultdict(list)
ACC = "2026-11-29"

def add(sp, **k):
    d = dict(id=None, quantity=None, age=None, site=None, extra=None, value=None, min=None, max=None,
             unit=None, spread="single", source=None, url=None, accessed=ACC, kind=None, read=None,
             lang="en", quote=None, note=None)
    d.update(k)
    E[sp].append(d)

# ---------------- FAO-56 ----------------
FAO_SRC = ("Allen R.G., Pereira L.S., Raes D. & Smith M. 1998. Crop evapotranspiration: guidelines for computing crop "
           "water requirements. FAO Irrigation and Drainage Paper 56. FAO, Rome.")
FAO_URL6 = "https://www.fao.org/3/x0490e/x0490e0b.htm"
FAO_URL8 = "https://www.fao.org/3/x0490e/x0490e0e.htm"
GROUP_INI = {"small": ("a. Small Vegetables", 0.7), "solan": ("b. Solanaceae", 0.6), "cucurb": ("c. Cucurbitaceae", 0.5),
             "roots": ("d. Roots and Tubers", 0.5), "legum": ("e. Legumes", 0.4), "peren": ("f. Perennial Vegetables", 0.5)}

def fao_kc(sp, crop, ini, mid, end, h, group=None, ini_from_group=False, hnote=None, endnote=None):
    site = f"FAO-56 Table 12, ligne « {crop} »"
    cond = "climat subhumide (RHmin ~45 %, u2 ~2 m/s), culture non stressée, bien conduite ; ETo Penman-Monteith"
    if ini is not None:
        n = "Kc ini de la ligne de la culture."
        if ini_from_group:
            g = GROUP_INI[group]
            n = f"Cellule Kc ini vide sur la ligne de la culture : valeur de la ligne de groupe « {g[0]} » ({g[1]}), qui s'applique à toutes les cultures du groupe."
        add(sp, id="fao56_kc_ini", quantity="crop_kc_ini", site=site, extra=cond, value=ini, unit="-",
            source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6, kind="handbook", read="table", note=n)
    add(sp, id="fao56_kc_mid", quantity="crop_kc_mid", site=site, extra=cond, value=mid, unit="-",
        source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6, kind="handbook", read="table",
        note="Kc de mi-saison (couvert complet). Les appels de note collés aux nombres dans la page HTML (ex. « 1.152 » = 1,15 note 2) ont été retirés par nous.")
    if isinstance(end, tuple):
        add(sp, id="fao56_kc_end", quantity="crop_kc_end", site=site, extra=cond, min=end[0], max=end[1], unit="-",
            spread="range", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6, kind="handbook", read="table",
            note=endnote or "Kc de fin de saison (plage publiée).")
    else:
        add(sp, id="fao56_kc_end", quantity="crop_kc_end", site=site, extra=cond, value=end, unit="-",
            source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6, kind="handbook", read="table",
            note=endnote or "Kc de fin de saison (à la récolte).")
    if h is not None:
        if isinstance(h, tuple):
            add(sp, id="fao56_height", quantity="height_m", site=site, extra="hauteur maximale moyenne de la culture",
                min=h[0], max=h[1], unit="m", spread="range", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6,
                kind="handbook", read="table", note=hnote or "« Maximum Crop Height (h) ».")
        else:
            add(sp, id="fao56_height", quantity="height_m", site=site, extra="hauteur maximale moyenne de la culture",
                value=h, unit="m", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6, kind="handbook",
                read="table", note=hnote or "« Maximum Crop Height (h) ».")

def fao_root(sp, crop, zmin, zmax, p, pnote=None):
    site = f"FAO-56 Table 22, ligne « {crop} »"
    add(sp, id="fao56_root_depth", quantity="root_depth_m", site=site,
        extra="profondeur racinaire effective maximale (Zr)", min=zmin, max=zmax, unit="m", spread="range",
        source=FAO_SRC + " Chapitre 8, Table 22.", url=FAO_URL8, kind="handbook", read="table",
        note="Note 1 de la table : les grandes valeurs valent pour un sol sans couche limitante, et pour modéliser le stress hydrique en culture pluviale ; les petites pour le pilotage de l'irrigation.")
    add(sp, id="fao56_depletion_p", quantity="depletion_fraction_p", site=site,
        extra="pour ETc ~5 mm/j ; p = p_table + 0,04 (5 - ETc)", value=p, unit="fraction",
        source=FAO_SRC + " Chapitre 8, Table 22.", url=FAO_URL8, kind="handbook", read="table",
        note=pnote or "Fraction de l'eau totale disponible (TAW) que la culture peut extraire sans stress (RAW = p × TAW). Proche du REW de BILJOU : stress quand REW < 1 - p.")

def fao_cycle(sp, crop, stages, total, month, region, idx=""):
    s = " / ".join(str(x) for x in stages)
    add(sp, id=f"fao56_cycle{idx}", quantity="crop_cycle_days", site=f"FAO-56 Table 11, ligne « {crop} », {region}",
        extra=f"plantation ou semis : {month} ; stades initial / développement / mi-saison / fin = {s} jours",
        value=total, unit="days", source=FAO_SRC + " Chapitre 6, Table 11.", url=FAO_URL6, kind="handbook",
        read="table", note="Durée totale du cycle, du semis ou de la plantation à la récolte, pour cette région et cette date. Valeurs indicatives selon FAO-56 : elles varient avec le climat et la variété.")

# ---------------- Harrington (OSU) ----------------
H_SRC = ("Harrington J.F. Soil temperature conditions for vegetable seed germination. Dept of Vegetable Crops, University "
         "of California at Davis ; reproduit par OSU Extension Service (publié avril 2013, revu 2024).")
H_URL = "https://extension.oregonstate.edu/gardening/techniques/soil-temperature-conditions-vegetable-seed-germination"

def f2c(f):
    return round((f - 32) * 5 / 9, 1)

def harr(sp, crop, tmin=None, rng=None, opt=None, tmax=None, d10=None, d20=None):
    base = dict(source=H_SRC, url=H_URL, kind="secondary", read="table")
    if tmin is not None:
        add(sp, id="harrington_germ_min", quantity="germination_temp_min_c", site=f"Harrington, ligne « {crop} »",
            extra=f"température du sol ; {tmin} °F publié, converti en °C par nous", value=f2c(tmin), unit="degC",
            note="Minimum de germination. La source est en °F.", **base)
    if rng is not None:
        add(sp, id="harrington_germ_opt", quantity="germination_temp_opt_c", site=f"Harrington, ligne « {crop} »",
            extra=f"température du sol ; plage optimale {rng[0]}-{rng[1]} °F, optimum {opt} °F, convertis en °C par nous",
            value=(f2c(opt) if rng[0] <= opt <= rng[1] else None), min=f2c(rng[0]), max=f2c(rng[1]), unit="degC", spread="range",
            note=("Optimum (valeur) et plage optimale (min, max) de germination." if rng[0] <= opt <= rng[1] else
                  f"Plage optimale de germination. L'optimum publié ({opt} °F = {f2c(opt)} °C) sort de la plage publiée : incohérence de la table, valeur laissée à None."), **base)
    if tmax is not None:
        add(sp, id="harrington_germ_max", quantity="germination_temp_max_c", site=f"Harrington, ligne « {crop} »",
            extra=f"température du sol ; {tmax} °F publié, converti en °C par nous", value=f2c(tmax), unit="degC",
            note="Maximum de germination.", **base)
    for t_f, d, tag in ((50, d10, "10c"), (68, d20, "20c")):
        if d is not None:
            add(sp, id=f"harrington_emergence_{tag}", quantity="emergence_days", site=f"Harrington, ligne « {crop} »",
                extra=f"sol à {t_f} °F ({f2c(t_f)} °C, conversion par nous), semis à un demi-pouce (~1,3 cm)",
                value=d, unit="days", note="Jours jusqu'à l'apparition des plantules.", **base)

# ---------------- STICS ----------------
def stics_src(f):
    return (f"STICS v10, fichier de paramètres plante « {f} » (distribution JavaSTICS reprise par pySTICS, OmbreaPV, "
            f"dépôt GitHub, licence MIT ; formalismes : Beaudoin N. et al. 2023, STICS soil-crop model. Conceptual "
            f"framework, equations and uses. Éditions Quae).")

def stics_url(f):
    return f"https://github.com/OmbreaPV/pySTICS/blob/main/src/pystics/parametrization_files/plant/{f}"

def stics(sp, f, proto, pid, q, unit, value=None, mn=None, mx=None, extra=None, note=None, spread=None):
    pn = ("Paramétrage « prototype » selon le livre STICS (§2.5.1 : performance incertaine). " if proto else "")
    add(sp, id=f"stics_{pid}", quantity=q, site=f"STICS v10, {f}", extra=extra, value=value, min=mn, max=mx,
        unit=unit, spread=spread or ("range" if mn is not None else "single"), source=stics_src(f), url=stics_url(f),
        kind="secondary", read="full",
        note=pn + "Paramètre de modèle calé (calibration STICS), pas une mesure. " + (note or ""))

# ---------------- Agreste ----------------
AG_SRC = "Agreste, Draaf Bretagne. Mémento 2024, p. 26 : « Légumes et pommes de terre en 2023 » (statistique agricole annuelle 2023 provisoire)."
AG_URL = "https://draaf.bretagne.agriculture.gouv.fr/IMG/pdf/memento_2024-26.pdf"


def build_core():
    # ---------- petits fruits ----------
    sp = "fragaria_ananassa"
    fao_kc(sp, "Strawberries", 0.40, 0.85, 0.75, 0.2, hnote="« Maximum Crop Height (h) » ; groupe f. Perennial Vegetables.")
    fao_root(sp, "Strawberries", 0.2, 0.3, 0.20)
    f = "proto_strawberry_plt.xml"
    stics(sp, f, True, "tdmin", "base_temp_development_c", "degC", 7.0, note="tdmin : seuil bas de la réponse du développement à la température (Eq. 3.2).")
    stics(sp, f, True, "tdmax", "max_temp_development_c", "degC", 35.0, note="tdmax : au-delà, le développement ralentit jusqu'à tcxstop (100 °C ici, donc sans arrêt).")
    stics(sp, f, True, "photoperiod", "photoperiod_threshold_h", "hours", mn=8.0, mx=13.0,
          extra="codephot = 1 (plante photopériodique) ; phobase 8 h, phosat 13 h ; sensiphot 0 (sensibilité maximale)",
          note="Eq. 3.3 : rfpi croît de 0 à 1 entre phobase et phosat. phobase < phosat : réponse de type jour long au sens de STICS. Photopériode STICS comptée jusqu'au soleil à -6° (50-70 min de plus que la durée du jour astronomique).")
    stics(sp, f, True, "jvc", "vernalisation_days_required", "days", 30.0,
          extra="codebfroid = 2 (vernalisation) ; jvcmini 0 ; tfroid 3 °C ; ampfroid 4 °C",
          note="Nombre de jours vernalisants (Eq. 3.4) : jvi = max(1 - ((tfroid - T)/ampfroid)², 0).")
    stics(sp, f, True, "tfroid", "vernalisation_opt_temp_c", "degC", 3.0, extra="ampfroid 4 °C (demi-amplitude)",
          note="Température optimale de vernalisation ; un jour à 3 °C compte 1, un jour à -1 °C ou 7 °C compte 0.")
    stics(sp, f, True, "tgelflo", "frost_damage_temp_c", "degC", mn=-5.0, mx=-2.0, extra="organe : fleurs et fruits (fgelflo) ; 10 % de dégâts à -2 °C, 90 % à -5 °C",
          note="Indice de gel fgelflo (§4.4.4.1) ; tdebgel -2 °C.")
    stics(sp, f, True, "tletale", "frost_lethal_c", "degC", -15.0, note="tletale : température létale pour la plante.")
    stics(sp, f, True, "hautmax", "height_m", "m", 0.4, extra="hautmax, hauteur maximale du couvert", note="")
    stics(sp, f, True, "nbinflo", "inflorescences_per_plant", "-", 10.0, extra="codeindetermin = 2 (croissance indéterminée)",
          note="nbinflo de l'Eq. 8.8 (nouaison des fruits).")

    for sp, crop in (("rubus_idaeus", "Berries (bushes)"), ("rubus_fruticosus", "Berries (bushes)"),
                     ("ribes_rubrum", "Berries (bushes)"), ("ribes_nigrum", "Berries (bushes)"),
                     ("ribes_uva_crispa", "Berries (bushes)"), ("vaccinium_corymbosum", "Berries (bushes)")):
        fao_kc(sp, crop, 0.30, 1.05, 0.50, 1.5,
               hnote="« Maximum Crop Height (h) » de la catégorie générique « Berries (bushes) » (groupe m. Grapes and Berries) : FAO-56 ne distingue pas les espèces.")
        fao_root(sp, crop, 0.6, 1.2, 0.50,
                 pnote="Catégorie générique FAO « Berries (bushes) ». Fraction de l'eau totale disponible extractible sans stress (RAW = p × TAW).")
        for e in E[sp]:
            e["note"] = (e["note"] or "") + " Valeur de la catégorie « Berries (bushes) », appliquée par nous à l'espèce : pas une mesure propre à l'espèce."

    sp = "vitis_vinifera"
    fao_kc(sp, "Grapes - Wine", 0.30, 0.70, 0.45, (1.5, 2.0), hnote="« Maximum Crop Height (h) », vigne de cuve (« Wine »).")
    add(sp, id="fao56_kc_mid_table_grape", quantity="crop_kc_mid", site="FAO-56 Table 12, ligne « Grapes - Table or Raisin »",
        extra="raisin de table ou à sécher", value=0.85, unit="-", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6,
        kind="handbook", read="table", note="Kc ini 0,30 et Kc end 0,45 comme la vigne de cuve ; hauteur 2 m.")
    fao_root(sp, "Grapes - Wine", 1.0, 2.0, 0.45)
    fao_cycle(sp, "Grapes", (20, 50, 90, 20), 180, "mai", "High Latitudes")
    fao_cycle(sp, "Grapes", (30, 60, 40, 80), 210, "avril", "Mid Latitudes (wine)", idx="_wine")
    f = "vine_MERLOT_plt.xml"
    stics(sp, f, False, "tdmin", "base_temp_development_c", "degC", 10.0, extra="même valeur pour merlot, chardonnay, pinot noir et syrah",
          note="tdmin (Eq. 3.2).")
    stics(sp, f, False, "tdmax", "max_temp_development_c", "degC", 37.0, extra="même valeur pour les quatre cépages", note="tdmax.")
    stics(sp, f, False, "jvc_cultivars", "dormancy_chilling_requirement", "-", mn=99.0, mx=105.67,
          extra="codebfroid = 3 (dormance, formule de Bidabe 1965) ; jvc : syrah 99, chardonnay 101,16, pinot noir 103, merlot 105,67 ; somme depuis idebdorm",
          note="Besoin en froid en unités de Bidabe (somme de Q10^(-Tmax/10) + Q10^(-Tmin/10), Eq. 3.5) : sans unité physique. Fichiers vine_SYRAH, vine_CHARDOB, vine_PINOTB et vine_MERLOT lus.")
    stics(sp, f, False, "lev_flo_cultivars", "thermal_time_stage", "degC.day", mn=253.9, mx=306.3,
          extra="du débourrement (ilev) à la floraison (iflo), base tdmin 10 °C ; calcul par nous : stlevdrp - stflodrp ; chardonnay 304,9 - 51 = 253,9 ; pinot noir 319,2 - 53 = 266,2 ; merlot 347,7 - 50 = 297,7 ; syrah 371,3 - 65 = 306,3",
          note="Unités de développement STICS (degrés-jours au-dessus de tdmin, plafonnés à tdmax) ; stades STICS, pas BBCH. Différence de deux paramètres publiés, calculée par nous.")
    stics(sp, f, False, "frost_veg", "frost_damage_temp_c", "degC", mn=-5.0, mx=-2.0,
          extra="organe : feuillage (tgelveg10 -2 °C, tgelveg90 -5 °C) ; mêmes valeurs pour les fleurs (tgelflo) ; tdebgel -1,5 °C",
          note="Mêmes valeurs dans les quatre fichiers de cépage.")
    stics(sp, f, False, "tletale", "frost_lethal_c", "degC", -20.0, note="tletale, quatre cépages.")
    stics(sp, f, False, "nbinflo", "inflorescences_per_plant", "-", mn=13.0, mx=20.0,
          extra="grappes par cep : chardonnay 13, pinot noir 13, merlot 14, syrah 20",
          note="nbinflo (Eq. 8.8 : inflorescence = grappe chez la vigne). Dépend de la taille et de la densité du vignoble de calage.")

    # ---------- légumes-fruits ----------
    sp = "solanum_lycopersicum"
    fao_kc(sp, "Tomato", None, 1.15, (0.70, 0.90), 0.6, group="solan",
           endnote="Kc end 0,70-0,90 (plage publiée). Note 2 : sur tuteurs de 1,5-2 m, prendre Kc mid 1,20 et une hauteur plus grande.")
    add(sp, id="fao56_kc_ini", quantity="crop_kc_ini", site="FAO-56 Table 12, ligne de groupe « b. Vegetables - Solanum Family »",
        extra="climat subhumide, culture non stressée", value=0.6, unit="-", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6,
        kind="handbook", read="table", note="Cellule Kc ini vide sur la ligne Tomato : valeur du groupe Solanaceae.")
    add(sp, id="fao56_kc_mid_staked", quantity="crop_kc_mid", site="FAO-56 Table 12, note 2",
        extra="tomate conduite sur tuteurs de 1,5 à 2 m", value=1.20, unit="-", source=FAO_SRC + " Chapitre 6, Table 12, note 2.",
        url=FAO_URL6, kind="handbook", read="table", note="« for tomatoes, dry beans and peas, 1.20 » ; la hauteur h doit aussi être augmentée.")
    fao_root(sp, "Tomato", 0.7, 1.5, 0.40)
    fao_cycle(sp, "Tomato", (30, 40, 45, 30), 145, "avril-mai", "Mediterranean")
    f = "proto_tomato_plt.xml"
    stics(sp, f, True, "tdmin", "base_temp_development_c", "degC", 10.0, note="tdmin (Eq. 3.2).")
    stics(sp, f, True, "tdmax", "max_temp_development_c", "degC", 30.0, note="tdmax.")
    stics(sp, f, True, "tcmin", "base_temp_growth_c", "degC", mn=10.0, mx=33.0, extra="tcmin 10 °C, tcmax 33 °C : bornes de la croissance foliaire",
          note="Distinct de tdmin (développement).")
    stics(sp, f, True, "lev_flo", "thermal_time_stage", "degC.day", 270.0,
          extra="de la levée ou de la plantation (ilev) à la floraison (iflo), base 10 °C ; calcul par nous : stlevdrp 300 - stflodrp 30",
          note="Unités de développement STICS. Stades STICS, pas BBCH.")
    harr(sp, "Tomato", 50, (60, 85), 85, 95, 43, 8)
    add(sp, id="stics_dureefruit", quantity="fruit_growth_thermal_time", site="STICS v10, proto_tomato_plt.xml",
        extra="durée de croissance d'un fruit, de la nouaison à la maturité physiologique (dureefruit), base tdmin 10 °C",
        value=655.0, unit="degC.day", source=stics_src(f), url=stics_url(f), kind="secondary", read="full",
        note="Paramétrage « prototype » (livre STICS §2.5.1). Paramètre calé, pas une mesure. Durée totale du train de compartiments des fruits (Eq. 8.10-8.14, technique « boxcar train » reprise de TOMGRO).")
    stics(sp, f, True, "frost_veg", "frost_damage_temp_c", "degC", mn=-4.0, mx=0.0,
          extra="organe : feuillage (tgelveg10 0 °C, tgelveg90 -4 °C) ; tdebgel 0 °C ; fleurs et fruits : tgelflo10 0 °C, tgelflo90 -3 °C",
          note="Indices de gel (§4.4.4.1).")
    stics(sp, f, True, "tletale", "frost_lethal_c", "degC", -5.0, note="tletale.")
    stics(sp, f, True, "nbinflo", "inflorescences_per_plant", "-", 6.0, extra="codeindetermin = 2 (croissance indéterminée) ; afruitpot 0,4 fruit noué par inflorescence et par degré-jour",
          note="nbinflo de l'Eq. 8.8.")
    add(sp, id="agreste_bretagne_yield_2023", quantity="yield_t_ha", site="Bretagne, 2023, presque toute la production sous serre",
        extra="rapport calculé par nous : 150 291 t récoltées / 543 ha", value=276.8, unit="t/ha", source=AG_SRC, url=AG_URL,
        kind="primary", read="full", lang="fr", note="Statistique agricole annuelle 2023 provisoire. « La quasi-totalité des tomates cultivées en Bretagne le sont sous serres » : rendement de serre chauffée, pas de plein champ ni de potager.")

    sp = "capsicum_annuum"
    fao_kc(sp, "Sweet Peppers (bell)", 0.6, 1.05, 0.90, 0.7, group="solan", ini_from_group=True)
    fao_root(sp, "Sweet Peppers (bell)", 0.5, 1.0, 0.30)
    fao_cycle(sp, "Sweet peppers (bell)", (30, 35, 40, 20), 125, "avril-juin", "Europe and Medit.")
    for e in E[sp]:
        if e["id"] == "fao56_cycle":
            e["extra"] = "plantation : avril-juin ; stades initial / développement / mi-saison / fin = 25/30 / 35 / 40 / 20 jours (initial publié « 25/30 »)"
    harr(sp, "Pepper", 60, (65, 95), 85, 95, None, 12)

    sp = "solanum_melongena"
    fao_kc(sp, "Egg Plant", 0.6, 1.05, 0.90, 0.8, group="solan", ini_from_group=True)
    fao_root(sp, "Egg Plant", 0.7, 1.2, 0.45)
    add(sp, id="absence_fao56_cycle", quantity="crop_cycle_days", site="FAO-56 Table 11, ligne « Egg plant »",
        extra="les totaux de la page HTML sont illisibles (« 130\\1 » ; « 40 » pour des stades 30/45/40/25 qui somment à 140)",
        unit="days", source=FAO_SRC + " Chapitre 6, Table 11.", url=FAO_URL6, kind="handbook", read="table",
        note="Entrée d'absence : la ligne Mediterranean, mai-juin, donne les stades 30/45/40/25 jours mais un total imprimé « 40 ». Nous ne corrigeons pas le total.")
    harr(sp, "Eggplant", 60, (75, 90), 85, 95, None, 8)

    sp = "cucurbita_pepo"
    fao_kc(sp, "Squash, Zucchini", 0.5, 0.95, 0.75, 0.3, group="cucurb", ini_from_group=True)
    fao_root(sp, "Squash, Zucchini", 0.6, 1.0, 0.50)
    fao_cycle(sp, "Squash, Zucchini", (20, 30, 25, 15), 90, "mai-juin", "Medit.; Europe")
    harr(sp, "Squash", 60, (70, 95), 95, 100)

    sp = "cucurbita_maxima"
    fao_kc(sp, "Pumpkin, Winter Squash", 0.5, 1.00, 0.80, 0.4, group="cucurb", ini_from_group=True)
    fao_root(sp, "Pumpkin, Winter Squash", 1.0, 1.5, 0.35)
    fao_cycle(sp, "Pumpkin, Winter squash", (25, 35, 35, 25), 120, "juin", "Europe")
    harr(sp, "Pumpkin", 60, (70, 90), 95, 100)
    for e in E[sp]:
        e["note"] = (e["note"] or "") + " Ligne générique « Pumpkin / Winter squash » : potirons et courges d'hiver, plusieurs espèces de Cucurbita (C. maxima, C. moschata, C. pepo)."

    sp = "cucumis_sativus"
    fao_kc(sp, "Cucumber - Fresh Market", 0.6, 1.00, 0.75, 0.3,
           endnote="Kc end, concombre de marché de frais. Note 2 : sur tuteurs, Kc mid 1,15.")
    fao_root(sp, "Cucumber - Fresh Market", 0.7, 1.2, 0.50)
    fao_cycle(sp, "Cucumber", (20, 30, 40, 15), 105, "juin-août", "Arid Region")
    harr(sp, "Cucumber", 60, (60, 95), 95, 105, None, 6)

    sp = "cucumis_melo"
    fao_kc(sp, "Sweet Melons", 0.5, 1.05, 0.75, 0.4, group="cucurb", ini_from_group=True)
    fao_root(sp, "Sweet Melons", 0.8, 1.5, 0.40)
    fao_cycle(sp, "Sweet melons", (25, 35, 40, 20), 120, "mai", "Mediterranean")
    harr(sp, "Muskmelon", 60, (75, 95), 90, 100, None, 8)

    # ---------- légumineuses ----------
    sp = "phaseolus_vulgaris"
    fao_kc(sp, "Beans, green", 0.5, 1.05, 0.90, 0.4, endnote="Kc end, haricot vert récolté frais. Note 2 : sur rames, Kc mid 1,15.")
    add(sp, id="fao56_kc_end_dry", quantity="crop_kc_end", site="FAO-56 Table 12, ligne « Beans, dry and Pulses »",
        extra="haricot sec, récolté mûr", value=0.35, unit="-", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6,
        kind="handbook", read="table", note="Kc ini 0,4 et Kc mid 1,15 pour le haricot sec.")
    fao_root(sp, "Beans, green", 0.5, 0.7, 0.45)
    fao_cycle(sp, "Beans (green)", (20, 30, 30, 10), 90, "février-mars", "Calif., Mediterranean")
    fao_cycle(sp, "Beans (dry)", (20, 30, 40, 20), 110, "mai-juin", "Continental Climates", idx="_dry")
    harr(sp, "Bean", 60, (60, 85), 80, 95, None, 11)

    sp = "lathyrus_oleraceus"
    fao_kc(sp, "Peas - Fresh", 0.5, 1.15, 1.10, 0.5, endnote="Kc end, pois récolté frais (petit pois). Pois sec : 0,30.")
    fao_root(sp, "Peas - Fresh", 0.6, 1.0, 0.35)
    fao_cycle(sp, "Peas", (15, 25, 35, 15), 90, "mai", "Europe")
    harr(sp, "Pea", 40, (40, 75), 75, 85, 13, 7)
    f = "pea_plt.xml"
    stics(sp, f, False, "tdmin", "base_temp_development_c", "degC", 0.0, note="tdmin (Eq. 3.2). Pois protéagineux de grande culture.")
    stics(sp, f, False, "tdmax", "max_temp_development_c", "degC", 25.0, note="tdmax.")
    stics(sp, f, False, "lev_flo", "thermal_time_stage", "degC.day", 684.0,
          extra="de la levée (ilev) à la floraison (iflo), base 0 °C ; calcul par nous : stlevdrp 900 - stflodrp 216",
          note="Stades STICS, pas BBCH. stlevamf 230 et stamflax 418 °C·j (croissance foliaire) ; stdrpmat 490 °C·j du début du remplissage à la maturité.")
    stics(sp, f, False, "irmax", "harvest_index_max", "fraction", 0.65, extra="vitircarb 0,022 g de grain par g de biomasse et par jour",
          note="Indice de récolte maximal (Eq. 8.4) ; aussi donné en exemple par la Figure 8.2 du livre STICS.")
    stics(sp, f, False, "tgelflo", "frost_damage_temp_c", "degC", mn=-6.5, mx=-4.5,
          extra="organe : fleurs et graines (tgelflo10 -4,5 °C, tgelflo90 -6,5 °C) ; feuillage adulte -4,5 / -10 °C ; jeune -10 / -20 °C ; tdebgel -4 °C",
          note="Indices de gel (§4.4.4.1).")
    stics(sp, f, False, "tletale", "frost_lethal_c", "degC", -25.0, note="tletale.")
    stics(sp, f, False, "tempnod", "n_fixation_temp_c", "degC", mn=15.0, mx=25.0,
          extra="fonction trapézoïdale de la température du sol : tempnod1 0, tempnod2 15, tempnod3 25, tempnod4 35 °C ; min/max = plateau optimal",
          note="Effet de la température sur la fixation de N2 (Eq. 6.35, Figure 6.5 ; mêmes valeurs que l'exemple du livre). Fixation nulle sous 0 °C et au-delà de 35 °C.")
    stics(sp, f, False, "hautmax", "height_m", "m", 0.65, extra="hautmax", note="")

    sp = "vicia_faba"
    fao_kc(sp, "Fababean (broad bean) - Fresh", 0.5, 1.15, 1.10, 0.8, endnote="Kc end, fève récoltée fraîche ; fève sèche : 0,30.")
    fao_root(sp, "Fababean (broad bean) - Fresh", 0.5, 0.7, 0.45)
    fao_cycle(sp, "Faba bean, broad bean", (15, 25, 35, 15), 90, "mai", "Europe")
    fao_cycle(sp, "Faba bean - green (semis d'automne)", (90, 45, 40, 0), 175, "novembre", "Europe", idx="_autumn")

    sp = "vicia_lens"
    fao_kc(sp, "Lentil", None, 1.10, 0.30, 0.5, group="legum")
    add(sp, id="fao56_kc_ini", quantity="crop_kc_ini", site="FAO-56 Table 12, ligne de groupe « e. Legumes »",
        extra="climat subhumide, culture non stressée", value=0.4, unit="-", source=FAO_SRC + " Chapitre 6, Table 12.", url=FAO_URL6,
        kind="handbook", read="table", note="Cellule Kc ini vide sur la ligne Lentil : valeur du groupe Legumes.")
    fao_root(sp, "Lentil", 0.6, 0.8, 0.50)
    fao_cycle(sp, "Lentil", (20, 30, 60, 40), 150, "avril", "Europe")

    # ---------- racines et tubercules ----------
    sp = "daucus_carota"
    fao_kc(sp, "Carrots", 0.7, 1.05, 0.95, 0.3, group="small", ini_from_group=True)
    fao_root(sp, "Carrots", 0.5, 1.0, 0.35)
    fao_cycle(sp, "Carrots", (30, 40, 60, 20), 150, "février-mars", "Mediterranean")
    harr(sp, "Carrot", 40, (45, 85), 80, 95, 17, 7)

    sp = "beta_vulgaris"
    fao_kc(sp, "Beets, table", 0.5, 1.05, 0.95, 0.4, group="roots", ini_from_group=True)
    fao_root(sp, "Beets, table", 0.6, 1.0, 0.50)
    fao_cycle(sp, "Beets, table", (15, 25, 20, 10), 70, "avril-mai", "Mediterranean")
    harr(sp, "Beet", 40, (50, 85), 85, 95, 17, 6)
    f = "sugarbeet_plt.xml"
    stics(sp, f, False, "tdmin", "base_temp_development_c", "degC", 3.0, extra="betterave sucrière (Altissima), pas la betterave potagère",
          note="tdmin (Eq. 3.2).")
    stics(sp, f, False, "tcmin", "base_temp_growth_c", "degC", mn=3.0, mx=30.0, extra="betterave sucrière ; tcmin 3 °C, tcmax 30 °C", note="")

    sp = "raphanus_sativus"
    fao_kc(sp, "Radish", 0.7, 0.90, 0.85, 0.3, group="small", ini_from_group=True)
    fao_root(sp, "Radishes", 0.3, 0.5, 0.30)
    fao_cycle(sp, "Radish", (5, 10, 15, 5), 35, "mars-avril", "Medit.; Europe")
    harr(sp, "Radish", 40, (45, 90), 85, 95, 11, 4)

    sp = "solanum_tuberosum"
    fao_kc(sp, "Potato", 0.5, 1.15, 0.75, 0.6, group="roots", ini_from_group=True,
           endnote="Kc end ; note 4 : environ 0,40 pour une pomme de terre de saison longue avec défanage.")
    fao_root(sp, "Potato", 0.4, 0.6, 0.35)
    fao_cycle(sp, "Potato", (30, 35, 50, 30), 145, "avril", "Europe")
    fao_cycle(sp, "Potato", (25, 30, 45, 30), 130, "mai", "Continental Climate", idx="_continental")
    f = "proto_potato_plt.xml"
    stics(sp, f, True, "tdmin", "base_temp_development_c", "degC", 2.0, note="tdmin (Eq. 3.2).")
    stics(sp, f, True, "tdmax", "max_temp_development_c", "degC", 25.0, note="tdmax.")
    stics(sp, f, True, "tcmin", "base_temp_growth_c", "degC", mn=3.0, mx=30.0, extra="tcmin 3 °C, tcmax 30 °C", note="")
    stics(sp, f, True, "lev_drp", "thermal_time_stage", "degC.day", 450.0,
          extra="de la levée (ilev) au début de la croissance des organes récoltés (idrp, ici la tubérisation), base 2 °C ; stlevdrp",
          note="stflodrp = 0 : la floraison n'est pas un stade utile du paramétrage. stlevamf 150 et stamflax 700 °C·j (feuillage).")
    stics(sp, f, True, "irmax", "harvest_index_max", "fraction", 0.85, extra="vitircarb 0,018 /j ; organes récoltés = tubercules",
          note="Indice de récolte maximal (Eq. 8.4).")
    stics(sp, f, True, "hautmax", "height_m", "m", 0.6, extra="hautmax", note="")

    sp = "pastinaca_sativa"
    fao_kc(sp, "Parsnip", 0.5, 1.05, 0.95, 0.4)
    fao_root(sp, "Parsnip", 0.5, 1.0, 0.40)
    harr(sp, "Parsnip", 35, (50, 70), 65, 85, 27, 14)

    sp = "brassica_rapa"
    fao_kc(sp, "Turnip (and Rutabaga)", 0.5, 1.10, 0.95, 0.6, group="roots", ini_from_group=True)
    fao_root(sp, "Turnip (and Rutabaga)", 0.5, 1.0, 0.50)
    harr(sp, "Turnip", 40, (60, 105), 85, 105, 5, 2)

    # ---------- feuilles et bulbes ----------
    sp = "lactuca_sativa"
    fao_kc(sp, "Lettuce", 0.7, 1.00, 0.95, 0.3, group="small", ini_from_group=True)
    fao_root(sp, "Lettuce", 0.3, 0.5, 0.30)
    fao_cycle(sp, "Lettuce", (20, 30, 15, 10), 75, "avril", "Mediterranean")
    fao_cycle(sp, "Lettuce", (35, 50, 45, 10), 140, "février", "Mediterranean", idx="_feb")
    harr(sp, "Lettuce", 35, (40, 80), 75, 95, 7, 3)
    f = "proto_lettuce_plt.xml"
    stics(sp, f, True, "tdmin", "base_temp_development_c", "degC", 3.5, note="tdmin (Eq. 3.2).")
    stics(sp, f, True, "tdmax", "max_temp_development_c", "degC", 30.0, note="tdmax.")
    stics(sp, f, True, "lev_lax", "thermal_time_stage", "degC.day", 356.0,
          extra="de la levée (ilev) à l'indice foliaire maximal (ilax), base 3,5 °C ; calcul par nous : stlevamf 156 + stamflax 200",
          note="Stades STICS. Pas de stade de récolte fixé par la floraison (stflodrp 0).")
    stics(sp, f, True, "frost_juv", "frost_damage_temp_c", "degC", mn=-4.0, mx=-1.0,
          extra="organe : feuillage (tgeljuv10 et tgelveg10 -1 °C, 90 % à -4 °C) ; tdebgel 0 °C", note="Indices de gel.")
    stics(sp, f, True, "tletale", "frost_lethal_c", "degC", -5.0, note="tletale.")
    stics(sp, f, True, "hautmax", "height_m", "m", 0.2, extra="hautmax", note="")

    sp = "brassica_oleracea"
    fao_kc(sp, "Cabbage", 0.7, 1.05, 0.95, 0.4, group="small", ini_from_group=True)
    fao_root(sp, "Cabbage", 0.5, 0.8, 0.45)
    fao_cycle(sp, "Cabbage", (40, 60, 50, 15), 165, "septembre", "Calif. Desert, USA")
    harr(sp, "Cabbage", 40, None, None, 100, 15, 6)
    add(sp, id="agreste_bretagne_cauliflower_yield_2023", quantity="yield_t_ha", site="Bretagne, 2023, chou-fleur de plein champ (groupe Botrytis)",
        extra="rapport calculé par nous : 147 892 t récoltées / 10 665 ha", value=13.9, unit="t/ha", source=AG_SRC, url=AG_URL,
        kind="primary", read="full", lang="fr", note="Statistique agricole annuelle 2023 provisoire ; chou-fleur, pas le chou cabus de la fiche : même espèce, autre groupe de cultivars. Le même document donne 81 % de la production française.")

    sp = "allium_cepa"
    fao_kc(sp, "Onions - dry", 0.7, 1.05, 0.75, 0.4, group="small", ini_from_group=True)
    fao_root(sp, "Onions - dry", 0.3, 0.6, 0.30)
    fao_cycle(sp, "Onion (dry)", (15, 25, 70, 40), 150, "avril", "Mediterranean")
    harr(sp, "Onion", 35, (50, 95), 75, 95, 13, 5)

    sp = "allium_sativum"
    fao_kc(sp, "Garlic", 0.7, 1.00, 0.70, 0.3, group="small", ini_from_group=True)
    fao_root(sp, "Garlic", 0.3, 0.5, 0.30)

    sp = "spinacia_oleracea"
    fao_kc(sp, "Spinach", 0.7, 1.00, 0.95, 0.3, group="small", ini_from_group=True)
    fao_root(sp, "Spinach", 0.3, 0.5, 0.20)
    fao_cycle(sp, "Spinach", (20, 30, 40, 10), 100, "novembre", "Arid Region")
    harr(sp, "Spinach", 35, (45, 75), 70, 85, 12, 6)

    sp = "petroselinum_crispum"
    harr(sp, "Parsley", 40, (50, 85), 75, 90, 29, 14)

build_core()
