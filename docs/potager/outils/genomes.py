# Génère data/species/<id>.ron des 25 cultures de l'arc potager (modèle de couvert, bloc `crop`),
# et la table des valeurs calibrées et estimées (docs/potager/valeurs.md).
#
# Usage : python3 -I docs/potager/outils/genomes.py            (écrit les fichiers)
#         python3 -I docs/potager/outils/genomes.py --check    (contrôle seul)
#
# Chaque valeur porte sa provenance :
#   "[id]"          entrée de data/validation/<espèce>.ron (le script vérifie qu'elle existe) ;
#   "[id] conv: …"  valeur tirée d'une entrée par un calcul de nous (conversion, milieu d'une plage) ;
#   "calib: …"      calée sur une entrée du banc (dite), qui ne compte alors plus comme un test ;
#   "proxy: …"      valeur d'une autre espèce ou d'une autre grandeur, faute de mieux ;
#   "estimé: …"     aucune source lue : ordre de grandeur, à sourcer.
# Les paramètres STICS sont des valeurs calées d'un modèle, jamais des mesures.
import os, re, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "..")
VAL = os.path.join(ROOT, "data", "validation")
OUT = os.path.join(ROOT, "data", "species")


def V(v, src):
    return (v, src)


# Valeurs communes (déclarées une fois).
EST_DENS = "estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue"
EST_DEPTH = "estimé : profondeur de semis usuelle (connaissance générale)"
EST_COVER = "estimé : couverture du sol du couvert complet"
EST_TCX = "estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue)"
EST_TDMAX = "estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce"
PROXY_TD = "proxy : température minimale de germination (Harrington), faute de seuil de développement publié"
EST_TC = "estimé : plateau de croissance (aucun optimum lu)"
EST_IR = "estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce)"
EST_HAB = "estimé : port dessiné"
EST_RENDER = "estimé : forme, taille et couleurs dessinées (connaissance botanique générale, conception §7.1)"
EST_DRP = "estimé : début du remplissage de l'organe récolté, part du cycle"

# Gel proxy des espèces frileuses (tomate, STICS, prototype).
FROST_TOMATO = dict(tdebgel_c=V(0.0, "proxy : tomate [solanum_lycopersicum:stics_frost_veg]"), t10_c=V(0.0, "proxy : tomate"),
                    t90_c=V(-4.0, "proxy : tomate"), tletale_c=V(-5.0, "proxy : tomate [solanum_lycopersicum:stics_tletale]"))

C = {}

# ---------------------------------------------------------------- feuilles
C["lactuca_sativa"] = dict(
    species="Lactuca sativa", en="Lettuce", fr="Laitue", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(91, "[fao56_cycle] conv: semis d'avril de la FAO (1er avril), dans la plage [civam_sowing]"),
    density_per_m2=V(11.0, EST_DENS + " (30 x 30 cm)"), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(3.5, "[stics_tdmin]"), tdmax_c=V(30.0, "[stics_tdmax]"), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(3.5, "proxy : tdmin [stics_tdmin]"), tcopt_c=V((12.0, 22.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax [stics_tdmax]"),
    germ=dict(tmin_c=V(1.7, "[harrington_germ_min]"), topt_c=V(23.9, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(356.0, "[stics_lev_lax]"), stlevflo=V(0.0, "pas de floraison dans le cycle récolté"), stlevdrp=V(0.0, "organe récolté : la plante entière, depuis la levée"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m=V(0.4, "[fao56_root_depth] conv: milieu de 0,3-0,5 m"), height_max_m=V(0.3, "[fao56_height]"), cover_max=V(0.9, EST_COVER),
    harvest=dict(organ="Head", irmax=V(1.0, "la tête entière est récoltée (estimé)"), vitircarb_per_day=V(1.0, "estimé : sans objet (récolte de la plante entière)"), rue="est"),
    frost=dict(tdebgel_c=V(0.0, "estimé : début des dégâts 1 °C au-dessus de t10"), t10_c=V(-1.0, "[stics_frost_juv]"), t90_c=V(-4.0, "[stics_frost_juv]"), tletale_c=V(-5.0, "[stics_tletale]")),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Simple", produce=dict(shape="Head", size_cm=(14.0, 18.0), surface="Smooth", ramp=[(0.0, (0.55, 0.75, 0.32)), (1.0, (0.74, 0.86, 0.42))], leaf=(0.30, 0.52, 0.18), per_plant=1.0),
)

C["spinacia_oleracea"] = dict(
    species="Spinacia oleracea", en="Spinach", fr="Épinard", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(60, "[civam_sowing] conv: 1er mars, dans la plage février-avril"),
    density_per_m2=V(30.0, EST_DENS), sowing_depth_m=V(0.02, EST_DEPTH),
    tdmin_c=V(1.7, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(1.7, "proxy : tdmin"), tcopt_c=V((10.0, 20.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(1.7, "[harrington_germ_min]"), topt_c=V(21.1, "[harrington_germ_opt]"), tmax_c=V(29.4, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.6, "frac"), stlevflo=V(0.0, "pas de floraison dans le cycle récolté"), stlevdrp=V(0.0, "plante entière récoltée"),
    stdrpmat="calib:civam_harvest:90",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m=V(0.4, "[fao56_root_depth] conv: milieu de 0,3-0,5 m"), height_max_m=V(0.3, "[fao56_height]"), cover_max=V(0.9, EST_COVER),
    harvest=dict(organ="Leaves", irmax=V(1.0, "rosette entière récoltée (estimé)"), vitircarb_per_day=V(1.0, "sans objet"), rue="est"),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Simple", produce=dict(shape="Head", size_cm=(10.0, 20.0), surface="Glossy", ramp=[(0.0, (0.30, 0.55, 0.20)), (1.0, (0.20, 0.42, 0.16))], leaf=(0.20, 0.42, 0.16), per_plant=1.0),
)

C["brassica_oleracea"] = dict(
    species="Brassica oleracea", en="Cabbage (headed group)", fr="Chou cabus", form="MonocarpicHerb", life="Monocarpic",
    note="Génome du groupe Capitata (chou cabus) : un génome par groupe de cultivars (décision du 2026-11-29) ; les autres groupes sont à faire.",
    sowing_doy=V(121, "[civam_transplanting] conv: plantation au 1er mai, dans la plage mars-août"), transplant=V(True, "[civam_transplanting]"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(2.8, EST_DENS + " (60 x 60 cm)"), sowing_depth_m=V(0.02, EST_DEPTH),
    tdmin_c=V(4.4, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(24.0, "[enwiki_growth_temp] conv: borne haute de la meilleure croissance"), tcxstop_c=V(30.0, EST_TCX.replace("5 °C", "6 °C")),
    tcmin_c=V(4.0, "[enwiki_growth_temp]"), tcopt_c=V((12.0, 20.0), EST_TC + " dans la plage 4-24 °C [enwiki_growth_temp]"), tcmax_c=V(24.0, "[enwiki_growth_temp]"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(29.4, "proxy : optimum de germination du navet (Brassica rapa), absent pour le chou"), tmax_c=V(37.8, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.55, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.45, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m=V(0.65, "[fao56_root_depth] conv: milieu de 0,5-0,8 m"), height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.95, EST_COVER),
    harvest=dict(organ="Head", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="est"),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Head", size_cm=(16.0, 18.0), surface="Bloom", ramp=[(0.0, (0.55, 0.70, 0.50)), (1.0, (0.62, 0.76, 0.58))], leaf=(0.42, 0.58, 0.46), per_plant=1.0),
)

C["allium_ampeloprasum"] = dict(
    species="Allium ampeloprasum", en="Leek", fr="Poireau", form="StorageOrgan", life="Monocarpic",
    note="Groupe Porrum (poireau) ; synonyme d'usage : Allium porrum L.",
    sowing_doy=V(152, "[dewiki_transplanting] conv: plantation au 1er juin, dans les plages [civam_transplanting]"), transplant=V(True, "[dewiki_transplanting]"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(25.0, EST_DENS + " (rangs de 30 cm, 13 cm sur le rang)"), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(1.7, "proxy : seuil de germination de l'oignon [allium_cepa:harrington_germ_min], aucune valeur pour le poireau"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(1.7, "proxy : tdmin"), tcopt_c=V((12.0, 22.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(1.7, "proxy : oignon"), topt_c=V(23.9, "proxy : oignon"), tmax_c=V(35.0, "proxy : oignon"), gdd=V(91.5, "proxy : oignon (calage sur [allium_cepa:harrington_emergence_20c])")),
    stlevlax=V(0.6, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.3, "frac_drp"),
    stdrpmat="calib:frwiki_planting_to_harvest:180",
    kc="proxy_onion", p="proxy_onion",
    root_depth_max_m=V(0.45, "proxy : oignon [allium_cepa:fao56_root_depth] conv: milieu de 0,3-0,6 m"), height_max_m=V(0.7, "[dewiki_height] conv: milieu de 60-80 cm"), cover_max=V(0.6, EST_COVER + " (feuillage dressé)"),
    harvest=dict(organ="Shank", irmax=V(0.8, EST_IR), vitircarb_per_day=V(0.01, EST_IR), rue="calib:frwiki_yield_france_2017"),
    habit=V("Tuft", EST_HAB),
    leaf_kind="Strap", produce=dict(shape="Elongated", size_cm=(25.0, 3.0), surface="Smooth", ramp=[(0.0, (0.90, 0.93, 0.85)), (1.0, (0.94, 0.95, 0.88))], leaf=(0.32, 0.48, 0.42), per_plant=1.0),
)

C["allium_cepa"] = dict(
    species="Allium cepa", en="Onion", fr="Oignon", form="StorageOrgan", life="Monocarpic",
    note="Type de jours longs (oignons européens) : bulbaison après 14 h de jour [enwiki_long_day].",
    sowing_doy=V(91, "[fao56_cycle] conv: semis d'avril de la FAO, dans les plages [dewiki_sowing] et [civam_sowing]"),
    density_per_m2=V(40.0, EST_DENS + " (25 x 10 cm)"), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(1.7, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(1.7, "proxy : tdmin"), tcopt_c=V((12.0, 24.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(1.7, "[harrington_germ_min]"), topt_c=V(23.9, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.55, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(1276.0, "calib : bulbaison 12-18 semaines après le semis [enwiki_bulbing_weeks] (milieu, 105 j ; outil crop_calib)"),
    induction=dict(photoperiod_h=V(14.0, "[enwiki_long_day]"), long_day=V(True, "[enwiki_long_day]")),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.5, EST_COVER + " (feuilles tubulaires)"),
    harvest=dict(organ="Bulb", irmax=V(0.8, EST_IR), vitircarb_per_day=V(0.015, EST_IR), rue="calib:frwiki_yield_france_2017"),
    vern=dict(tfroid_c=V(6.0, "[dewiki_vernalisation]"), ampfroid_c=V(4.0, "estimé : demi-amplitude de la plage vernalisante"), jvc_days=V(14.0, "[dewiki_vernalisation] conv: « au moins deux semaines »")),
    vernalisation_after_gdd=V(400.0, "estimé : phase juvénile avant que le froid compte"),
    bolting=dict(to_flower_gdd=V(500.0, "estimé"), to_seed_gdd=V(600.0, "estimé"), stalk_height_m=V(1.0, "estimé : hampe florale")),
    habit=V("Tuft", EST_HAB),
    leaf_kind="Strap", produce=dict(shape="Bulb", size_cm=(6.0, 7.0), surface="Glossy", ramp=[(0.0, (0.90, 0.88, 0.70)), (1.0, (0.72, 0.48, 0.20))], leaf=(0.34, 0.50, 0.40), per_plant=1.0),
)

C["allium_sativum"] = dict(
    species="Allium sativum", en="Garlic", fr="Ail", form="StorageOrgan", life="Annual",
    note="Multiplication par caïeux : plantés comme des plants (la germination n'est pas simulée).",
    sowing_doy=V(305, "[civam_sowing] conv: 1er novembre, dans la plage octobre-novembre"), transplant=V(True, "caïeux plantés : la levée n'est pas simulée (simplification)"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(25.0, EST_DENS + " (25 x 15 cm)"), sowing_depth_m=V(0.04, EST_DEPTH),
    tdmin_c=V(1.7, "proxy : oignon [allium_cepa:harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(1.7, "proxy : tdmin"), tcopt_c=V((10.0, 22.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(1.7, "proxy : oignon"), topt_c=V(23.9, "proxy : oignon"), tmax_c=V(35.0, "proxy : oignon"), gdd=V(91.5, "proxy : oignon")),
    stlevlax=V(0.55, "frac"), stlevflo=V(0.0, "hampe non simulée"), stlevdrp=V(0.45, "frac_drp"),
    stdrpmat="calib:civam_harvest:210",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.3, "[fao56_height]"), cover_max=V(0.4, EST_COVER + " (feuilles étroites)"),
    harvest=dict(organ="Bulb", irmax=V(0.7, EST_IR), vitircarb_per_day=V(0.015, EST_IR), rue="est"),
    habit=V("Tuft", EST_HAB),
    leaf_kind="Strap", produce=dict(shape="Bulb", size_cm=(4.5, 5.5), surface="Smooth", ramp=[(0.0, (0.92, 0.90, 0.84)), (1.0, (0.95, 0.92, 0.86))], leaf=(0.36, 0.52, 0.40), per_plant=1.0),
)

C["petroselinum_crispum"] = dict(
    species="Petroselinum crispum", en="Parsley", fr="Persil", form="MonocarpicHerb", life="Monocarpic",
    sowing_doy=V(91, "[civam_sowing] conv: 1er avril, début de la plage"),
    density_per_m2=V(25.0, EST_DENS), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(4.4, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(4.4, "proxy : tdmin"), tcopt_c=V((12.0, 22.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(23.9, "[harrington_germ_opt]"), tmax_c=V(32.2, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.6, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.0, "feuilles récoltées depuis la levée"),
    stdrpmat=V(700.0, "estimé : aucune durée de cycle lue (le persil se récolte toute l'année [civam_harvest])"),
    kc="proxy_lettuce", p="proxy_lettuce",
    root_depth_max_m=V(0.4, "proxy : laitue [lactuca_sativa:fao56_root_depth]"), height_max_m=V(0.3, "[dewiki_height] conv: bas de la plage 30-90 cm (hauteur des feuilles, la hampe monte plus haut)"), cover_max=V(0.8, EST_COVER),
    harvest=dict(organ="Leaves", irmax=V(0.8, "estimé : part des feuilles coupées"), vitircarb_per_day=V(1.0, "sans objet"), rue="est"),
    frost=dict(tdebgel_c=V(-4.0, "estimé"), t10_c=V(-6.0, "[frwiki_frost] (gelées prolongées sous -6 °C)"), t90_c=V(-10.0, "estimé"), tletale_c=V(-12.0, "estimé")),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Feathery", produce=dict(shape="Head", size_cm=(15.0, 20.0), surface="Smooth", ramp=[(0.0, (0.25, 0.50, 0.18)), (1.0, (0.20, 0.45, 0.15))], leaf=(0.22, 0.46, 0.16), per_plant=1.0),
)

C["ocimum_basilicum"] = dict(
    species="Ocimum basilicum", en="Basil", fr="Basilic", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(146, "[frwiki_transplanting] conv: milieu de la plage 21-31 mai"), transplant=V(True, "[frwiki_transplanting]"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(16.0, EST_DENS + " (25 x 25 cm)"), sowing_depth_m=V(0.005, EST_DEPTH),
    tdmin_c=V(12.0, "proxy : seuil de croissance [dewiki_growth_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(38.0, "estimé"),
    tcmin_c=V(12.0, "[dewiki_growth_min]"), tcopt_c=V((20.0, 30.0), EST_TC), tcmax_c=V(38.0, "estimé"),
    germ=dict(tmin_c=V(11.5, "[enwiki_germination_min] conv: milieu de 9,8-13,2 °C"), topt_c=V(36.8, "[enwiki_germination_opt] conv: milieu de 34,5-39 °C"), tmax_c=V(42.0, "estimé"), gdd=V(80.0, "estimé : aucune durée de levée lue")),
    stlevlax=V(0.6, "frac"), stlevflo=V(0.0, "pincé avant floraison (non simulée)"), stlevdrp=V(0.0, "feuilles récoltées"),
    stdrpmat=V(500.0, "estimé : aucune durée de cycle lue"),
    kc="proxy_lettuce", p="proxy_lettuce",
    root_depth_max_m=V(0.4, "proxy : laitue"), height_max_m=V(0.4, "[frwiki_height] conv: milieu de 20-60 cm"), cover_max=V(0.8, EST_COVER),
    harvest=dict(organ="Leaves", irmax=V(0.6, "estimé"), vitircarb_per_day=V(1.0, "sans objet"), rue="est"),
    frost=FROST_TOMATO,
    habit=V("Upright", EST_HAB),
    leaf_kind="Simple", produce=dict(shape="Head", size_cm=(8.0, 10.0), surface="Glossy", ramp=[(0.0, (0.35, 0.62, 0.25)), (1.0, (0.30, 0.58, 0.22))], leaf=(0.30, 0.58, 0.22), per_plant=1.0),
)

# ---------------------------------------------------------------- racines
def root_crop(**kw):
    return kw

C["daucus_carota"] = dict(
    species="Daucus carota", en="Carrot", fr="Carotte", form="StorageOrgan", life="Monocarpic",
    note="Carotte cultivée (subsp. sativus).",
    sowing_doy=V(75, "[fao56_cycle] conv: mi-mars (semis de février-mars de la FAO), dans la plage [civam_sowing]"),
    density_per_m2=V(80.0, EST_DENS + " (rangs de 25 cm, 5 cm sur le rang)"), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(4.4, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(4.4, "proxy : tdmin"), tcopt_c=V((16.0, 21.0), "[frwiki_growth_temp_opt]"), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(26.7, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.3, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.3, "[fao56_height]"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Root", irmax=V(0.75, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="calib:frwiki_yield_france_2017"),
    vern=dict(tfroid_c=V(5.5, "[dewiki_vernalisation] conv: milieu de 1-10 °C"), ampfroid_c=V(4.5, "[dewiki_vernalisation] conv: demi-largeur de 1-10 °C"), jvc_days=V(40.0, "estimé : aucun nombre de jours lu")),
    vernalisation_after_gdd=V(600.0, "estimé : phase juvénile [dewiki_vernalisation] (« après la phase juvénile », durée non lue)"),
    bolting=dict(to_flower_gdd=V(600.0, "estimé"), to_seed_gdd=V(700.0, "estimé"), stalk_height_m=V(1.2, "estimé : hampe florale")),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Feathery", produce=dict(shape="Taproot", size_cm=(18.0, 3.5), surface="Smooth", ramp=[(0.0, (0.95, 0.70, 0.35)), (1.0, (0.93, 0.47, 0.10))], leaf=(0.25, 0.50, 0.18), per_plant=1.0, underground=True),
)

C["beta_vulgaris"] = dict(
    species="Beta vulgaris", en="Beetroot", fr="Betterave potagère", form="StorageOrgan", life="Monocarpic",
    note="Groupe Conditiva (betterave potagère) ; les seuils STICS sont ceux de la betterave sucrière (proxy déclaré).",
    sowing_doy=V(105, "[fao56_cycle] conv: mi-avril (semis d'avril-mai de la FAO), dans la plage [civam_sowing]"),
    density_per_m2=V(25.0, EST_DENS + " (30 x 13 cm)"), sowing_depth_m=V(0.02, EST_DEPTH),
    tdmin_c=V(3.0, "[stics_tdmin] (betterave sucrière, proxy)"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(3.0, "[stics_tcmin] (sucrière)"), tcopt_c=V((14.0, 24.0), EST_TC), tcmax_c=V(30.0, "[stics_tcmin] (sucrière, tcmax)"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(29.4, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.3, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Root", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="est"),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Simple", produce=dict(shape="Sphere", size_cm=(7.0, 7.0), surface="Smooth", ramp=[(0.0, (0.60, 0.20, 0.30)), (1.0, (0.42, 0.05, 0.16))], leaf=(0.25, 0.42, 0.20), per_plant=1.0, underground=True),
)

C["raphanus_sativus"] = dict(
    species="Raphanus sativus", en="Radish", fr="Radis", form="StorageOrgan", life="Annual",
    sowing_doy=V(75, "[fao56_cycle] conv: mi-mars (semis de mars-avril de la FAO), dans la plage [civam_sowing]"),
    density_per_m2=V(100.0, EST_DENS + " (rangs de 20 cm, 5 cm sur le rang)"), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(4.4, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(4.4, "proxy : tdmin"), tcopt_c=V((10.0, 18.3), "[enwiki_growth_temp_opt]"), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(29.4, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.6, "frac"), stlevflo=V(0.0, "récolté avant la montée"), stlevdrp=V(0.3, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.3, "[fao56_height]"), cover_max=V(0.8, EST_COVER),
    harvest=dict(organ="Root", irmax=V(0.5, EST_IR), vitircarb_per_day=V(0.03, EST_IR), rue="est"),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Sphere", size_cm=(2.5, 2.5), surface="Glossy", ramp=[(0.0, (0.95, 0.85, 0.85)), (1.0, (0.85, 0.10, 0.22))], leaf=(0.30, 0.52, 0.20), per_plant=1.0, underground=True),
)

C["pastinaca_sativa"] = dict(
    species="Pastinaca sativa", en="Parsnip", fr="Panais", form="StorageOrgan", life="Monocarpic",
    sowing_doy=V(75, "[civam_sowing] conv: mi-mars, dans les plages [civam_sowing] et [frwiki_sowing]"),
    density_per_m2=V(25.0, EST_DENS), sowing_depth_m=V(0.015, EST_DEPTH),
    tdmin_c=V(1.7, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(1.7, "proxy : tdmin"), tcopt_c=V((12.0, 22.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(1.7, "[harrington_germ_min]"), topt_c=V(18.3, "[harrington_germ_opt]"), tmax_c=V(29.4, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.3, "frac_drp"),
    stdrpmat="calib:frwiki_sowing:120",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Root", irmax=V(0.75, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="calib:dewiki_yield"),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Pinnate", produce=dict(shape="Taproot", size_cm=(25.0, 5.0), surface="Smooth", ramp=[(0.0, (0.95, 0.93, 0.82)), (1.0, (0.92, 0.88, 0.70))], leaf=(0.30, 0.50, 0.22), per_plant=1.0, underground=True),
)

C["brassica_rapa"] = dict(
    species="Brassica rapa", en="Turnip", fr="Navet", form="StorageOrgan", life="Monocarpic",
    note="Groupe Rapifera (navet).",
    sowing_doy=V(91, "estimé : semis de printemps (aucune date française lue pour le navet)"),
    density_per_m2=V(25.0, EST_DENS), sowing_depth_m=V(0.015, EST_DEPTH),
    tdmin_c=V(4.4, PROXY_TD + " [harrington_germ_min]"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(4.4, "proxy : tdmin"), tcopt_c=V((12.0, 22.0), EST_TC), tcmax_c=V(30.0, "proxy : tdmax"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(29.4, "[harrington_germ_opt]"), tmax_c=V(40.6, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.0, "pas de floraison la 1re année"), stlevdrp=V(0.3, "frac_drp"),
    stdrpmat="calib:dewiki_sowing_to_harvest:75",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.6, "[fao56_height]"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Root", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.015, EST_IR), rue="est"),
    habit=V("Rosette", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Ellipsoid", size_cm=(6.0, 8.0), surface="Smooth", ramp=[(0.0, (0.96, 0.95, 0.92)), (1.0, (0.70, 0.40, 0.62))], leaf=(0.30, 0.50, 0.22), per_plant=1.0, underground=True),
)

C["solanum_tuberosum"] = dict(
    species="Solanum tuberosum", en="Potato", fr="Pomme de terre", form="StorageOrgan", life="Annual",
    sowing_doy=V(91, "[fao56_cycle] conv: plantation d'avril de la FAO (1er avril), dans la plage [civam_transplanting]"),
    density_per_m2=V(4.0, EST_DENS + " (75 x 33 cm)"), sowing_depth_m=V(0.08, EST_DEPTH + " (tubercule de semence)"),
    tdmin_c=V(2.0, "[stics_tdmin]"), tdmax_c=V(25.0, "[stics_tdmax]"), tcxstop_c=V(30.0, "proxy : arrêt de croissance au-delà de 30 °C [dewiki_growth_limits]"),
    tcmin_c=V(3.0, "[stics_tcmin]"), tcopt_c=V((18.0, 20.0), "[dewiki_growth_temp_opt]"), tcmax_c=V(30.0, "[stics_tcmin] (tcmax)"),
    germ=dict(tmin_c=V(2.0, "proxy : base de développement [stics_tdmin] (croissance des germes ; planter en sol à 8 °C au moins [dewiki_planting_soil_temp])"), topt_c=V(18.0, "proxy : optimum de croissance [dewiki_growth_temp_opt]"), tmax_c=V(30.0, "[dewiki_growth_limits]"), gdd=V(150.0, "estimé : levée des tubercules de semence (aucune durée lue)")),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.0, "floraison non simulée"), stlevdrp=V(450.0, "[stics_lev_drp]"),
    induction=dict(max_night_c=V(15.0, "[dewiki_tuber_night_temp]")),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.6, "[fao56_height]"), cover_max=V(0.95, EST_COVER),
    harvest=dict(organ="Tuber", irmax=V(0.85, "[stics_irmax]"), vitircarb_per_day=V(0.018, "[stics_irmax] (vitircarb)"), rue="calib:dewiki_yield_germany"),
    tuber=dict(soil_opt_c=V((15.0, 18.0), "[dewiki_tuber_soil_temp]"), soil_limits_c=V((10.0, 30.0), "proxy : limites de croissance de la plante [dewiki_growth_limits]")),
    frost=FROST_TOMATO,
    habit=V("Bush", EST_HAB),
    leaf_kind="Pinnate", produce=dict(shape="Tuber", size_cm=(7.0, 5.0), surface="Smooth", ramp=[(0.0, (0.90, 0.85, 0.70)), (1.0, (0.80, 0.68, 0.46))], leaf=(0.28, 0.45, 0.20), per_plant=8.0, underground=True),
)

# ---------------------------------------------------------------- légumineuses
FIX = dict(fixmax_kg_ha_day=V(5.0, "estimé : fixation journalière maximale (aucune valeur STICS lue)"),
           inhibition_n_kg_ha=V(100.0, "estimé : azote minéral qui inhibe la fixation (fxn, forme stylisée)"))

C["lathyrus_oleraceus"] = dict(
    species="Lathyrus oleraceus", en="Pea", fr="Pois", form="TendrilClimber", life="Annual",
    note="Synonyme d'usage : Pisum sativum L. (FAO, STICS, BBCH).",
    sowing_doy=V(121, "[fao56_cycle] conv: semis de mai de la FAO (1er mai), dans la plage [civam_sowing], sol à 10 °C au moins [enwiki_sowing_soil_temp]"),
    density_per_m2=V(80.0, EST_DENS), sowing_depth_m=V(0.04, EST_DEPTH),
    tdmin_c=V(0.0, "[stics_tdmin]"), tdmax_c=V(25.0, "[stics_tdmax]"), tcxstop_c=V(30.0, EST_TCX),
    tcmin_c=V(0.0, "proxy : tdmin"), tcopt_c=V((15.0, 19.0), "[frwiki_growth_temp_opt]"), tcmax_c=V(27.0, "[frwiki_growth_temp_opt] (végétation entravée au-delà de 27 °C)"),
    germ=dict(tmin_c=V(4.4, "[harrington_germ_min]"), topt_c=V(23.9, "[harrington_germ_opt]"), tmax_c=V(29.4, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.55, "frac"), stlevflo=V(684.0, "[stics_lev_flo]"), stlevdrp=V(780.0, "estimé : début du remplissage des graines 100 °C·j après la floraison"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.5, "[fao56_height]"), cover_max=V(0.9, EST_COVER),
    harvest=dict(organ="Pod", irmax=V(0.65, "[stics_irmax]"), vitircarb_per_day=V(0.022, "[stics_irmax] (vitircarb)"), rue="calib:frwiki_yield_france_2006"),
    frost=dict(tdebgel_c=V(-3.5, "[frwiki_flower_frost]"), t10_c=V(-4.5, "[stics_tgelflo]"), t90_c=V(-6.5, "[stics_tgelflo]"), tletale_c=V(-25.0, "[stics_tletale]")),
    nitrogen=dict(demand_kg_ha=V(250.0, "[frwiki_n_need]"), residue_share=V(0.3, "estimé : part de l'azote laissée par les pailles et racines"),
                  fixation=dict(FIX, tempnod_c=V((0.0, 15.0, 25.0, 35.0), "[stics_tempnod]"), start_gdd=V(150.0, "estimé : nodosités actives après la levée"), end_gdd=V(1100.0, "estimé : sénescence des nodosités au remplissage"))),
    habit=V("Tendril", EST_HAB),
    leaf_kind="Pinnate", produce=dict(shape="Pod", size_cm=(8.0, 1.5), surface="Smooth", ramp=[(0.0, (0.55, 0.78, 0.35)), (1.0, (0.62, 0.70, 0.36))], leaf=(0.42, 0.58, 0.40), per_plant=4.0),
)

C["phaseolus_vulgaris"] = dict(
    species="Phaseolus vulgaris", en="Common bean", fr="Haricot", form="MonocarpicHerb", life="Annual",
    note="Haricot vert nain par défaut ; port volubile si 30 °C au stade de la première feuille trifoliolée [frwiki_twining_trigger].",
    sowing_doy=V(135, "[frwiki_sowing_temp] conv: mi-mai, dans la plage [civam_sowing]"),
    density_per_m2=V(25.0, EST_DENS), sowing_depth_m=V(0.03, EST_DEPTH),
    tdmin_c=V(10.0, "estimé : base de développement des légumineuses de saison chaude (aucune valeur STICS lue)"), tdmax_c=V(30.0, EST_TDMAX), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(10.0, "proxy : tdmin"), tcopt_c=V((18.0, 28.0), EST_TC), tcmax_c=V(35.0, "estimé"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(26.7, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.45, "frac_flo"), stlevdrp=V(0.55, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Pod", irmax=V(0.5, EST_IR), vitircarb_per_day=V(0.02, EST_IR), rue="calib:frwiki_yield_green_dwarf"),
    frost=dict(tdebgel_c=V(-1.0, "[frwiki_foliage_frost]"), t10_c=V(-1.5, "estimé"), t90_c=V(-4.0, "proxy : tomate"), tletale_c=V(-5.0, "proxy : tomate")),
    nitrogen=dict(demand_kg_ha=V(150.0, "estimé : besoin plus faible que le pois (rendement plus faible) ; aucune valeur lue"), residue_share=V(0.3, "estimé"),
                  fixation=dict(FIX, tempnod_c=V((10.0, 25.0, 30.0, 38.0), "[frwiki_nodule_temp] (plateau 25-30 °C) ; bornes estimées"), start_gdd=V(100.0, "estimé"), end_gdd=V(700.0, "estimé"))),
    twining_trigger_temp_c=V(30.0, "[frwiki_twining_trigger]"),
    habit=V("Bush", EST_HAB),
    leaf_kind="Trifoliate", produce=dict(shape="Pod", size_cm=(12.0, 0.9), surface="Smooth", ramp=[(0.0, (0.45, 0.70, 0.30)), (1.0, (0.40, 0.66, 0.26))], leaf=(0.30, 0.52, 0.22), per_plant=10.0),
)

C["vicia_faba"] = dict(
    species="Vicia faba", en="Broad bean", fr="Fève", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(306, "[enwiki_sowing_italy] et [fao56_cycle_autumn] (semis de novembre)"),
    density_per_m2=V(20.0, EST_DENS), sowing_depth_m=V(0.05, EST_DEPTH),
    tdmin_c=V(2.5, "proxy : germination dès 2-3 °C [dewiki_germination_min]"), tdmax_c=V(25.0, "proxy : pois [lathyrus_oleraceus:stics_tdmax]"), tcxstop_c=V(30.0, EST_TCX),
    tcmin_c=V(2.5, "proxy : tdmin"), tcopt_c=V((15.0, 22.0), "[frwiki_growth_temp_opt] (autour de 20 °C)"), tcmax_c=V(30.0, "estimé"),
    germ=dict(tmin_c=V(2.5, "[dewiki_germination_min] conv: milieu de 2-3 °C"), topt_c=V(20.0, "estimé"), tmax_c=V(30.0, "estimé"), gdd=V(150.0, "estimé : aucune durée de levée lue")),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.55, "frac_flo"), stlevdrp=V(0.65, "frac_drp"),
    stdrpmat="calib:fao56_cycle_autumn",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.8, "[fao56_height]"), cover_max=V(0.9, EST_COVER),
    harvest=dict(organ="Pod", irmax=V(0.5, EST_IR), vitircarb_per_day=V(0.02, EST_IR), rue="calib:dewiki_seed_yield"),
    frost=dict(tdebgel_c=V(-4.0, "proxy : pois [lathyrus_oleraceus:frwiki_flower_frost], fève « bonne résistance au gel » [dewiki_vernalisation]"), t10_c=V(-5.0, "proxy : pois"), t90_c=V(-8.0, "estimé"), tletale_c=V(-15.0, "estimé")),
    nitrogen=dict(demand_kg_ha=V(250.0, "proxy : pois [lathyrus_oleraceus:frwiki_n_need]"), residue_share=V(0.45, "calib : reliquat jusqu'à 125 kg N/ha [dewiki_n_residual] (borne haute)"),
                  fixation=dict(FIX, tempnod_c=V((0.0, 15.0, 25.0, 35.0), "proxy : pois [lathyrus_oleraceus:stics_tempnod]"), start_gdd=V(150.0, "estimé"), end_gdd=V(1200.0, "estimé"))),
    habit=V("Upright", EST_HAB),
    leaf_kind="Pinnate", produce=dict(shape="Pod", size_cm=(15.0, 2.2), surface="Hairy", ramp=[(0.0, (0.45, 0.68, 0.32)), (1.0, (0.35, 0.50, 0.25))], leaf=(0.42, 0.55, 0.45), per_plant=6.0),
)

C["vicia_lens"] = dict(
    species="Vicia lens", en="Lentil", fr="Lentille", form="MonocarpicHerb", life="Annual",
    note="Synonyme d'usage : Lens culinaris Medik.",
    sowing_doy=V(91, "[fao56_cycle] conv: semis d'avril de la FAO"),
    density_per_m2=V(150.0, EST_DENS), sowing_depth_m=V(0.03, EST_DEPTH),
    tdmin_c=V(0.0, "proxy : pois [lathyrus_oleraceus:stics_tdmin]"), tdmax_c=V(25.0, "proxy : pois"), tcxstop_c=V(30.0, EST_TCX),
    tcmin_c=V(0.0, "proxy : pois"), tcopt_c=V((15.0, 22.0), EST_TC), tcmax_c=V(30.0, "estimé"),
    germ=dict(tmin_c=V(4.4, "proxy : pois [lathyrus_oleraceus:harrington_germ_min]"), topt_c=V(23.9, "proxy : pois"), tmax_c=V(29.4, "proxy : pois"), gdd=V(130.0, "proxy : pois (calage du pois)")),
    stlevlax=V(0.5, "frac"), stlevflo=V(0.5, "frac_flo"), stlevdrp=V(0.6, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.5, "[fao56_height]"), cover_max=V(0.8, EST_COVER),
    harvest=dict(organ="Pod", irmax=V(0.4, EST_IR), vitircarb_per_day=V(0.015, EST_IR), rue="calib:frwiki_yield"),
    nitrogen=dict(demand_kg_ha=V(120.0, "estimé : proportionné au rendement, plus faible que le pois ; aucune valeur lue"), residue_share=V(0.3, "estimé"),
                  fixation=dict(FIX, tempnod_c=V((0.0, 15.0, 25.0, 35.0), "proxy : pois [lathyrus_oleraceus:stics_tempnod]"), start_gdd=V(150.0, "estimé"), end_gdd=V(1100.0, "estimé"))),
    habit=V("Tendril", EST_HAB),
    leaf_kind="Pinnate", produce=dict(shape="Pod", size_cm=(1.5, 0.8), surface="Smooth", ramp=[(0.0, (0.55, 0.72, 0.38)), (1.0, (0.70, 0.62, 0.40))], leaf=(0.40, 0.56, 0.38), per_plant=10.0),
)

# ---------------------------------------------------------------- fruits
def fruits(dur, dur_src, mass, mass_src, set_c, set_src, nbinflo=V(6.0, "proxy : tomate [solanum_lycopersicum:stics_nbinflo]"),
           afruitpot=V(0.4, "proxy : tomate (afruitpot 0,4) [solanum_lycopersicum:stics_nbinflo]"), nboite=V(6, "estimé : nombre de compartiments"),
           ab_tmax=None, ab_night=None):
    d = dict(dureefruit_gdd=V(dur, dur_src), nboite=nboite, afruitpot=afruitpot, nbinflo=nbinflo, mass_g=V(mass, mass_src), set_temp_c=V(set_c, set_src))
    if ab_tmax: d["abortion_tmax_c"] = ab_tmax
    if ab_night: d["abortion_night_c"] = ab_night
    return d

C["solanum_lycopersicum"] = dict(
    species="Solanum lycopersicum", en="Tomato", fr="Tomate", form="MonocarpicHerb", life="Annual",
    note="Tomate indéterminée de plein champ, tuteurée.",
    sowing_doy=V(121, "[frwiki_transplanting] et [civam_transplanting] conv: plantation au 1er mai"), transplant=V(True, "[frwiki_transplanting]"),
    transplant_dev_gdd=V(0.0, "STICS compte depuis la plantation (ilev) [stics_lev_flo]"),
    density_per_m2=V(2.5, EST_DENS + " (80 x 50 cm)"), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(10.0, "[stics_tdmin]"), tdmax_c=V(30.0, "[stics_tdmax]"), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(10.0, "[stics_tcmin]"), tcopt_c=V((15.0, 25.0), "[frwiki_growth_temp_opt]"), tcmax_c=V(33.0, "[stics_tcmin] (tcmax)"),
    germ=dict(tmin_c=V(10.0, "[harrington_germ_min]"), topt_c=V(29.4, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(270.0, "[stics_lev_flo]"), stlevdrp=V(300.0, "[stics_lev_flo] (stlevdrp 300)"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), kc_mid_staked="fao56_kc_mid_staked", p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(1.5, "[fao56_kc_mid_staked] (tuteurs de 1,5-2 m ; la FAO donne 0,6 m sans tuteur [fao56_height])"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.7, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="calib:frwiki_yield_south_europe"),
    fruits=fruits(655.0, "[stics_dureefruit]", 100.0, "estimé : tomate ronde moyenne (aucune masse lue)", (15.0, 25.0), "proxy : optimum de croissance [frwiki_growth_temp_opt]",
                  nbinflo=V(6.0, "[stics_nbinflo]"), afruitpot=V(0.4, "[stics_nbinflo] (afruitpot)")),
    frost=dict(tdebgel_c=V(0.0, "[stics_frost_veg] (tdebgel)"), t10_c=V(0.0, "[stics_frost_veg]"), t90_c=V(-4.0, "[stics_frost_veg]"), tletale_c=V(-5.0, "[stics_tletale]"), flowers_c=V((0.0, -3.0), "[stics_frost_veg] (tgelflo10, tgelflo90)")),
    habit=V("Sympodial", EST_HAB),
    leaf_kind="Pinnate", produce=dict(shape="Sphere", size_cm=(5.0, 6.0), surface="Glossy", ramp=[(0.0, (0.35, 0.60, 0.20)), (0.7, (0.55, 0.65, 0.25)), (0.85, (0.95, 0.55, 0.12)), (1.0, (0.85, 0.12, 0.08))], leaf=(0.25, 0.45, 0.18), per_plant=1.0),
)

C["capsicum_annuum"] = dict(
    species="Capsicum annuum", en="Sweet pepper", fr="Poivron", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(152, "[civam_transplanting] conv: plantation au 1er juin"), transplant=V(True, "[civam_transplanting]"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(3.0, EST_DENS), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(10.0, "proxy : tomate [solanum_lycopersicum:stics_tdmin]"), tdmax_c=V(30.0, "proxy : tomate"), tcxstop_c=V(35.0, EST_TCX),
    tcmin_c=V(10.0, "proxy : tomate"), tcopt_c=V((16.0, 28.0), EST_TC), tcmax_c=V(33.0, "proxy : tomate"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(29.4, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(270.0, "proxy : tomate [solanum_lycopersicum:stics_lev_flo]"), stlevdrp=V(300.0, "proxy : tomate"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.7, "[fao56_height]"), cover_max=V(0.8, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="est"),
    fruits=fruits(655.0, "proxy : tomate [solanum_lycopersicum:stics_dureefruit]", 150.0, "estimé : poivron carré (aucune masse lue)", (16.0, 32.0), "[dewiki_fruit_set_temp]",
                  ab_night=V(24.0, "[dewiki_flower_drop_night]")),
    frost=FROST_TOMATO,
    habit=V("Upright", EST_HAB),
    leaf_kind="Simple", produce=dict(shape="Ribbed", lobes=4, size_cm=(9.0, 8.0), surface="Glossy", ramp=[(0.0, (0.20, 0.50, 0.15)), (0.8, (0.18, 0.45, 0.12)), (0.9, (0.55, 0.25, 0.08)), (1.0, (0.80, 0.08, 0.06))], leaf=(0.22, 0.45, 0.16), per_plant=1.0),
)

C["solanum_melongena"] = dict(
    species="Solanum melongena", en="Aubergine", fr="Aubergine", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(152, "[civam_transplanting] conv: plantation au 1er juin ; minimale à 10 °C [frwiki_transplant_min_temp]"), transplant=V(True, "[civam_transplanting]"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(2.5, EST_DENS), sowing_depth_m=V(0.01, EST_DEPTH),
    tdmin_c=V(10.0, "[frwiki_growth_temp_range] (plage de croissance dès 10-12 °C)"), tdmax_c=V(30.0, "proxy : tomate"), tcxstop_c=V(35.0, "[frwiki_growth_temp_range] (32-35 °C)"),
    tcmin_c=V(10.0, "[frwiki_growth_temp_range]"), tcopt_c=V((22.0, 30.0), EST_TC), tcmax_c=V(35.0, "[frwiki_growth_temp_range]"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(29.4, "[harrington_germ_opt]"), tmax_c=V(35.0, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.5, "frac"), stlevflo=V(270.0, "proxy : tomate [solanum_lycopersicum:stics_lev_flo]"), stlevdrp=V(300.0, "proxy : tomate"),
    stdrpmat="calib:civam_harvest:121",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.8, "[fao56_height]"), cover_max=V(0.8, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="calib:frwiki_yield_france"),
    fruits=fruits(655.0, "proxy : tomate [solanum_lycopersicum:stics_dureefruit]", 250.0, "estimé : aubergine moyenne (aucune masse lue)", (18.0, 30.0), EST_TC),
    frost=FROST_TOMATO,
    habit=V("Upright", EST_HAB),
    leaf_kind="Simple", produce=dict(shape="Elongated", size_cm=(18.0, 7.0), surface="Glossy", ramp=[(0.0, (0.55, 0.40, 0.60)), (1.0, (0.20, 0.06, 0.22))], leaf=(0.30, 0.42, 0.26), per_plant=1.0),
)

C["cucurbita_pepo"] = dict(
    species="Cucurbita pepo", en="Courgette", fr="Courgette", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(120, "[frwiki_sowing] conv: fin avril, dernier jour de la plage (la FAO sème en mai-juin [fao56_cycle])"),
    density_per_m2=V(1.0, EST_DENS + " (1 m2 par pied)"), sowing_depth_m=V(0.03, EST_DEPTH),
    tdmin_c=V(10.0, "proxy : tomate [solanum_lycopersicum:stics_tdmin] (plante de saison chaude ; aucun seuil lu pour les cucurbitacées)"), tdmax_c=V(32.0, "estimé"), tcxstop_c=V(38.0, "estimé"),
    tcmin_c=V(10.0, "proxy : tdmin"), tcopt_c=V((20.0, 30.0), EST_TC), tcmax_c=V(38.0, "estimé"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(35.0, "[harrington_germ_opt]"), tmax_c=V(37.8, "[harrington_germ_max]"), gdd=V(40.0, "estimé : aucune durée de levée lue (proxy de l'ordre du concombre)")),
    stlevlax=V(0.45, "frac"), stlevflo=V(0.3, "frac_flo"), stlevdrp=V(0.32, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.3, "[fao56_height]"), cover_max=V(0.9, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.015, EST_IR), rue="est"),
    fruits=fruits(100.0, "estimé : courgette cueillie jeune, une semaine après la floraison (aucune durée lue)", 250.0, "estimé : courgette cueillie à 20 cm", (18.0, 30.0), EST_TC,
                  nbinflo=V(3.0, "estimé"), afruitpot=V(0.02, "estimé")),
    frost=FROST_TOMATO,
    habit=V("Bush", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Elongated", size_cm=(20.0, 5.0), surface="Glossy", ramp=[(0.0, (0.30, 0.50, 0.20)), (1.0, (0.12, 0.30, 0.10))], leaf=(0.28, 0.48, 0.22), per_plant=1.0),
)

C["cucurbita_maxima"] = dict(
    species="Cucurbita maxima", en="Winter squash", fr="Potiron", form="MonocarpicHerb", life="Annual",
    sowing_doy=V(152, "[fao56_cycle] conv: semis de juin de la FAO (1er juin) ; aucune date française lue"),
    density_per_m2=V(0.5, EST_DENS + " (2 m2 par pied)"), sowing_depth_m=V(0.03, EST_DEPTH),
    tdmin_c=V(10.0, "proxy : courgette (tomate)"), tdmax_c=V(32.0, "estimé"), tcxstop_c=V(38.0, "estimé"),
    tcmin_c=V(10.0, "proxy : tdmin"), tcopt_c=V((20.0, 30.0), EST_TC), tcmax_c=V(38.0, "estimé"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(32.2, "[harrington_germ_opt] (borne haute de la plage optimale)"), tmax_c=V(37.8, "[harrington_germ_max]"), gdd=V(40.0, "estimé : proxy courgette")),
    stlevlax=V(0.45, "frac"), stlevflo=V(0.35, "frac_flo"), stlevdrp=V(0.38, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.95, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="est"),
    fruits=fruits(400.0, "estimé : fruit de garde mûri sur pied (aucune durée lue)", 5000.0, "estimé : potiron de 5 kg, dans la plage « < 1 kg à > 200 kg » [frwiki_fruit_mass]", (18.0, 30.0), EST_TC,
                  nbinflo=V(2.0, "estimé"), afruitpot=V(0.004, "estimé : un à deux potirons par pied (connaissance générale)"), nboite=V(3, "estimé")),
    frost=FROST_TOMATO,
    habit=V("Trailing", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Ribbed", lobes=10, size_cm=(18.0, 28.0), surface="Smooth", ramp=[(0.0, (0.40, 0.55, 0.25)), (0.6, (0.70, 0.62, 0.25)), (1.0, (0.90, 0.45, 0.08))], leaf=(0.30, 0.48, 0.22), per_plant=1.0),
)

C["cucumis_sativus"] = dict(
    species="Cucumis sativus", en="Cucumber", fr="Concombre", form="TendrilClimber", life="Annual",
    sowing_doy=V(152, "[civam_transplanting] conv: plantation au 1er juin (FAO : juin-août)"), transplant=V(True, "[civam_transplanting]"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(2.5, EST_DENS), sowing_depth_m=V(0.02, EST_DEPTH),
    tdmin_c=V(10.0, "proxy : courgette (tomate)"), tdmax_c=V(32.0, "estimé"), tcxstop_c=V(38.0, "estimé"),
    tcmin_c=V(10.0, "proxy : tdmin"), tcopt_c=V((20.0, 30.0), EST_TC), tcmax_c=V(38.0, "estimé"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(35.0, "[harrington_germ_opt]"), tmax_c=V(40.6, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.45, "frac"), stlevflo=V(0.3, "frac_flo"), stlevdrp=V(0.32, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(1.5, "estimé : palissé (la FAO donne 0,3 m au sol [fao56_height])"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.015, EST_IR), rue="calib:dewiki_yield_usa_2023"),
    fruits=fruits(150.0, "estimé : concombre cueilli vert (aucune durée lue)", 300.0, "estimé : concombre de 25 cm", (18.0, 30.0), EST_TC, nbinflo=V(4.0, "estimé"), afruitpot=V(0.02, "estimé")),
    frost=FROST_TOMATO,
    habit=V("Tendril", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Elongated", size_cm=(22.0, 4.5), surface="Smooth", ramp=[(0.0, (0.40, 0.62, 0.25)), (1.0, (0.18, 0.40, 0.12))], leaf=(0.28, 0.50, 0.22), per_plant=1.0),
)

C["cucumis_melo"] = dict(
    species="Cucumis melo", en="Melon", fr="Melon", form="MonocarpicHerb", life="Annual",
    note="Rendement non calé : le rendement français [frwiki_yield_france_2024] vient surtout du Sud-Ouest et du Sud-Est ; en Bretagne, sans abri, la saison est trop courte (efficience proxy, écart consigné).",
    sowing_doy=V(135, "[fao56_cycle] conv: plantation de mai de la FAO (mi-mai) ; aucune date française lue"), transplant=V(True, "estimé : planté (plants élevés sous abri)"),
    transplant_dev_gdd=V(0.0, "le développement est compté depuis la plantation"),
    density_per_m2=V(1.0, EST_DENS), sowing_depth_m=V(0.02, EST_DEPTH),
    tdmin_c=V(10.0, "proxy : courgette (tomate)"), tdmax_c=V(32.0, "estimé"), tcxstop_c=V(38.0, "estimé"),
    tcmin_c=V(10.0, "proxy : tdmin"), tcopt_c=V((22.0, 30.0), EST_TC), tcmax_c=V(38.0, "estimé"),
    germ=dict(tmin_c=V(15.6, "[harrington_germ_min]"), topt_c=V(32.2, "[harrington_germ_opt]"), tmax_c=V(37.8, "[harrington_germ_max]"), days20="harrington_emergence_20c"),
    stlevlax=V(0.45, "frac"), stlevflo=V(0.35, "frac_flo"), stlevdrp=V(0.38, "frac_drp"),
    stdrpmat="calib:fao56_cycle",
    kc=("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end"), p="fao56_depletion_p",
    root_depth_max_m="fao_mid", height_max_m=V(0.4, "[fao56_height]"), cover_max=V(0.85, EST_COVER),
    harvest=dict(organ="Fruit", irmax=V(0.6, EST_IR), vitircarb_per_day=V(0.012, EST_IR), rue="est"),
    fruits=fruits(450.0, "estimé : du fruit noué au melon mûr (aucune durée lue)", 1200.0, "estimé : melon charentais ; le melon d'hiver pèse 1,5-3 kg [dewiki_winter_melon_mass]", (18.0, 32.0), EST_TC,
                  nbinflo=V(2.0, "estimé"), afruitpot=V(0.01, "estimé : deux à trois melons par pied (connaissance générale)"), nboite=V(4, "estimé")),
    frost=FROST_TOMATO,
    habit=V("Trailing", EST_HAB),
    leaf_kind="Lobed", produce=dict(shape="Sphere", size_cm=(14.0, 14.0), surface="Netted", ramp=[(0.0, (0.45, 0.58, 0.30)), (0.8, (0.60, 0.65, 0.38)), (1.0, (0.85, 0.78, 0.48))], leaf=(0.30, 0.50, 0.22), per_plant=1.0),
)


# ---------------------------------------------------------------- outils
def refs(sp):
    s = open(os.path.join(VAL, sp + ".ron")).read()
    out = {}
    for m in re.finditer(r'\(\s*id:\s*"([^"]+)",\s*quantity:\s*"([^"]+)",\s*conditions:\s*\((.*?)\),\s*value:\s*(\S+),\s*min:\s*(\S+),\s*max:\s*(\S+),', s, re.S):
        i, q, cond, v, a, b = m.groups()
        f = lambda x: None if x.startswith("None") else float(x.replace("Some(", "").rstrip(",)"))
        out[i] = dict(q=q, v=f(v), min=f(a), max=f(b), extra=cond)
    return out


def check_tags(sp, R, src, errs):
    for spec in re.findall(r"\[([^\]]+)\]", src):
        for one in spec.split(","):
            one = one.strip()
            if ":" in one:
                osp, oid = one.split(":", 1)
                if oid not in refs(osp):
                    errs.append(f"{sp}: référence inconnue {one}")
            elif one not in R:
                errs.append(f"{sp}: référence inconnue {one}")


def fmt(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int,)) and not isinstance(v, bool):
        return str(v)
    if isinstance(v, float):
        r = repr(round(v, 4))
        return r if "." in r or "e" in r else r + ".0"
    if isinstance(v, tuple):
        return "(" + ", ".join(fmt(x) for x in v) + ")"
    return str(v)


TABLE = []  # (espèce, champ, valeur, statut, provenance)


def status(src):
    s = src.split(":")[0].strip()
    if src.startswith("["):
        return "conversion" if "conv:" in src else "lu"
    return {"calib": "calibration", "proxy": "proxy", "estimé": "estimé"}.get(s, "choix")


if __name__ == "__main__":
    check_only = "--check" in sys.argv
    import json
    CAL = {}
    calf = os.path.join(os.path.dirname(os.path.abspath(__file__)), "calage.json")
    if os.path.exists(calf):
        CAL = json.load(open(calf))
    errs = []
    for sp, d in sorted(C.items()):
        R = refs(sp)
        cal = CAL.get(sp, {})
        lines = []
        def emit(key, val, src, ind=8):
            check_tags(sp, R, src, errs)
            TABLE.append((sp, key, fmt(val), status(src), src))
            lines.append(" " * ind + f"{key}: {fmt(val)},  // {src}")
        # Calibrated or derived stage values.
        total = cal.get("total")
        lines_head = [f"// {d['species']} : {d['fr'].lower()}. Arc « fruits et légumes » (docs/potager/conception.md, docs/potager/especes.md).",
                      "// Modèle de couvert d'une planche (bloc crop, crates/dendro-core/src/crop.rs). Références : data/validation/" + sp + ".ron, citées [id].",
                      "// Fichier généré par docs/potager/outils/genomes.py : chaque valeur porte sa provenance (lu, conversion, calibration, proxy, estimé) ;",
                      "// les blocs d'arbre (architecture, feuille, bois...) sont absents : le modèle de couvert ne les lit pas (genome.rs, blocs inertes).",
                      "// Les paramètres STICS sont des valeurs calées d'un modèle, jamais des mesures."]
        if d.get("note"):
            lines_head.append("// " + d["note"])
        out = lines_head + ["(", f'    species: "{d["species"]}",', f'    common_name: "{d["en"]}",', f'    common_name_fr: "{d["fr"]}",',
                            "    category: Vegetable,", f"    growth_form: Some({d['form']}),"]
        life = d["life"]
        if life == "Annual":
            out.append("    perennation: (life_cycle: Annual),")
        else:
            out.append("    perennation: (life_cycle: Monocarpic(min_age_years: 1.0)),  // bisannuelle : graines la 2e année (cycle de vie des fiches)")
        if d.get("vern"):
            v = d["vern"]
            parts = []
            for k in ("tfroid_c", "ampfroid_c", "jvc_days"):
                check_tags(sp, R, v[k][1], errs)
                TABLE.append((sp, "vernalisation." + k, fmt(v[k][0]), status(v[k][1]), v[k][1]))
                parts.append(f"{k}: {fmt(v[k][0])}")
            out.append(f"    vernalisation: Some(({', '.join(parts)})),  // " + " ; ".join(f"{k} {v[k][1]}" for k in ("tfroid_c", "ampfroid_c", "jvc_days")))
        out.append("    crop: Some((")
        lines = []
        for k in ("sowing_doy", "transplant", "transplant_dev_gdd", "density_per_m2", "sowing_depth_m", "tdmin_c", "tdmax_c", "tcxstop_c", "tcmin_c", "tcopt_c", "tcmax_c"):
            if k in d:
                emit(k, d[k][0], d[k][1])
        g = d["germ"]
        gdd = g.get("gdd")
        if gdd is None:
            e = R[g["days20"]]
            topt = g["topt_c"][0]
            tmin = g["tmin_c"][0]
            gdd = V(round((min(20.0, topt) - tmin) * e["v"], 1), f"calib : levée en {int(e['v'])} j à 20 °C [{g['days20']}] : (min(20, topt) - tmin) x jours")
        lines.append("        germination: (")
        for k in ("tmin_c", "topt_c", "tmax_c"):
            emit(k, g[k][0], g[k][1], 12)
        emit("gdd", gdd[0], gdd[1], 12)
        lines.append("        ),")
        # Stages: fractions of the calibrated total.
        tot_src = d["stdrpmat"]
        tot = total or (tot_src[0] if isinstance(tot_src, tuple) else 1000.0)
        def stage(key):
            v, src = d[key]
            if src == "frac":
                return round(v * tot, 1), f"estimé : {int(v*100)} % du cycle calé (indice foliaire maximal)"
            if src in ("frac_drp", "frac_flo"):
                return round(v * tot, 1), EST_DRP.replace("organe récolté", "organe récolté" if src == "frac_drp" else "floraison") + f" ({int(v*100)} % du cycle calé)"
            return v, src
        lax = stage("stlevlax"); flo = stage("stlevflo"); drp = stage("stlevdrp")
        emit("stlevlax", lax[0], lax[1]); emit("stlevflo", flo[0], flo[1]); emit("stlevdrp", drp[0], drp[1])
        if isinstance(tot_src, tuple):
            emit("stdrpmat", tot_src[0], tot_src[1])
        else:
            parts = tot_src.split(":")
            ref = parts[1]
            mat = max(cal.get("total", 1000.0) - cal.get("dev_drp", drp[0]), 50.0)
            target = parts[2] + " j" if len(parts) > 2 else "durée de l'entrée"
            emit("stdrpmat", round(mat, 1), f"calib : cycle du semis à la récolte calé sur [{ref}] ({target}, climat de Rennes ; outil crop_calib)")
        if "induction" in d:
            lines.append("        induction: Some((")
            for k, (v, s) in d["induction"].items():
                if k == "photoperiod_h":
                    emit(k, f"Some({fmt(v)})", s, 12)
                elif k == "max_night_c":
                    emit(k, f"Some({fmt(v)})", s, 12)
                else:
                    emit(k, v, s, 12)
            lines.append("        )),")
        # Water.
        kc = d["kc"]
        proxy_map = {"proxy_lettuce": "lactuca_sativa", "proxy_carrot": "daucus_carota", "proxy_beet": "beta_vulgaris", "proxy_onion": "allium_cepa"}
        if isinstance(kc, str):
            o = proxy_map[kc]; RO = refs(o)
            for k, i in zip(("kc_ini", "kc_mid", "kc_end"), ("fao56_kc_ini", "fao56_kc_mid", "fao56_kc_end")):
                emit(k, RO[i]["v"], f"proxy : [{o}:{i}]")
            emit("depletion_p", RO["fao56_depletion_p"]["v"], f"proxy : [{o}:fao56_depletion_p]")
        else:
            for k, i in zip(("kc_ini", "kc_mid", "kc_end"), kc):
                e = R[i]
                if e["v"] is None:
                    emit(k, round(0.5 * (e["min"] + e["max"]), 3), f"[{i}] conv: milieu de {e['min']}-{e['max']}")
                else:
                    emit(k, e["v"], f"[{i}]")
            if d.get("kc_mid_staked"):
                emit("kc_mid_staked", f"Some({fmt(R[d['kc_mid_staked']]['v'])})", f"[{d['kc_mid_staked']}]")
            emit("depletion_p", R[d["p"]]["v"], f"[{d['p']}]")
        rd = d["root_depth_max_m"]
        if rd == "fao_mid":
            e = R["fao56_root_depth"]
            rd = V(round(0.5 * (e["min"] + e["max"]), 3), f"[fao56_root_depth] conv: milieu de {e['min']}-{e['max']} m")
        emit("root_depth_max_m", rd[0], rd[1])
        emit("height_max_m", d["height_max_m"][0], d["height_max_m"][1])
        emit("cover_max", d["cover_max"][0], d["cover_max"][1])
        h = d["harvest"]
        lines.append("        harvest: (")
        lines.append(f"            organ: {h['organ']},")
        emit("irmax", h["irmax"][0], h["irmax"][1], 12)
        emit("vitircarb_per_day", h["vitircarb_per_day"][0], h["vitircarb_per_day"][1], 12)
        rue = cal.get("rue", 20.0)
        if h["rue"] == "est":
            emit("rue_equiv_g_m2_day", rue, "proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py)", 12)
        else:
            emit("rue_equiv_g_m2_day", round(rue, 2), f"calib : rendement [{h['rue'].split(':')[1]}] (outil calage.py)", 12)
        lines.append("        ),")
        if "fruits" in d:
            lines.append("        fruits: Some((")
            for k, (v, s) in d["fruits"].items():
                if k in ("abortion_tmax_c", "abortion_night_c"):
                    emit(k, f"Some({fmt(v)})", s, 12)
                else:
                    emit(k, v, s, 12)
            lines.append("        )),")
        if "tuber" in d:
            lines.append("        tuber: Some((")
            for k, (v, s) in d["tuber"].items():
                emit(k, v, s, 12)
            lines.append("        )),")
        if "frost" in d:
            lines.append("        frost: Some((")
            for k, (v, s) in d["frost"].items():
                emit(k, f"Some({fmt(v)})" if k == "flowers_c" else v, s, 12)
            lines.append("        )),")
        if "nitrogen" in d:
            n = d["nitrogen"]
            lines.append("        nitrogen: (")
            emit("demand_kg_ha", n["demand_kg_ha"][0], n["demand_kg_ha"][1], 12)
            emit("residue_share", n["residue_share"][0], n["residue_share"][1], 12)
            fx = n["fixation"]
            lines.append("            fixation: Some((")
            for k in ("fixmax_kg_ha_day", "tempnod_c", "start_gdd", "end_gdd", "inhibition_n_kg_ha"):
                v, s = fx[k]
                emit(k, list(v) if False else v, s, 16)
            lines.append("            )),")
            lines.append("        ),")
        if "bolting" in d:
            lines.append("        bolting: Some((")
            for k, (v, s) in d["bolting"].items():
                emit(k, v, s, 12)
            lines.append("        )),")
        if "vernalisation_after_gdd" in d:
            emit("vernalisation_after_gdd", d["vernalisation_after_gdd"][0], d["vernalisation_after_gdd"][1])
        if "twining_trigger_temp_c" in d:
            emit("twining_trigger_temp_c", f"Some({fmt(d['twining_trigger_temp_c'][0])})", d["twining_trigger_temp_c"][1])
        lines.append(f"        habit: {d['habit'][0]},  // {d['habit'][1]}")
        out += lines + ["    )),"]
        p = d["produce"]
        shape = p["shape"] + (f"(lobes: {p['lobes']})" if "lobes" in p else "")
        ramp = ", ".join(f"({fmt(float(m))}, {fmt(c)})" for m, c in p["ramp"])
        out += [f"    produce: (  // {EST_RENDER}", f"        shape: {shape},", f"        size_cm: {fmt(p['size_cm'])},", f"        surface: {p['surface']},",
                f"        colour_ramp: [{ramp}],", f"        leaf_color: {fmt(p['leaf'])},", f"        per_plant: {fmt(float(p['per_plant']))},", f"        leaf_kind: {d['leaf_kind']},"]
        if p.get("underground"):
            out.append("        underground: true,")
        out += ["    ),", ")", ""]
        text = "\n".join(out)
        if not check_only:
            open(os.path.join(OUT, sp + ".ron"), "w").write(text)
    if errs:
        print("\n".join(errs))
        sys.exit(1)
    # Table des valeurs non lues (docs/potager/valeurs.md).
    if not check_only:
        md = ["# Arc potager : provenance des valeurs des génomes de culture", "",
              "Fichier généré par `docs/potager/outils/genomes.py` (ne pas éditer à la main). Une ligne par valeur **non lue telle quelle** "
              "(conversion, calibration, proxy, estimé) des 25 génomes au modèle de couvert ; les valeurs lues renvoient à leur entrée dans le RON.", "",
              "| Espèce | Champ | Valeur | Statut | Provenance |", "|---|---|---|---|---|"]
        for sp, k, v, st, src in TABLE:
            if st != "lu":
                md.append(f"| {sp} | `{k}` | {v} | {st} | {src.replace('|', '/')} |")
        open(os.path.join(ROOT, "docs", "potager", "valeurs.md"), "w").write("\n".join(md) + "\n")
    print(f"{len(C)} génomes, {len(TABLE)} valeurs, {sum(1 for t in TABLE if t[3]=='lu')} lues")
