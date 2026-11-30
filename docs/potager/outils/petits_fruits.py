# Génère data/species/<id>.ron des 9 petits fruits de l'arc potager (modèle par bourgeons, genet multicaule de l'arc fleurs).
#
# Usage : python3 -I docs/potager/outils/petits_fruits.py [--check]
#
# Gabarit : le génome de l'églantier (data/species/rosa_canina.ron), arbuste multicaule calé par l'arc fleurs. Toute
# valeur reprise sans changement est déclarée « proxy : églantier » dans le RON produit ; chaque valeur changée porte
# sa provenance, avec les mêmes conventions que genomes.py ([id] lu, conv, calib, proxy, estimé). Le script vérifie
# que chaque [id] existe dans data/validation/<espèce>.ron.
import os, re, sys
sys.dont_write_bytecode = True

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..", "..")
sys.path.insert(0, HERE)
from genomes import refs, check_tags  # noqa: E402

TEMPLATE = os.path.join(ROOT, "data", "species", "rosa_canina.ron")
PROXY = "proxy : églantier (data/species/rosa_canina.ron, gabarit calé par l'arc fleurs)"


def parse(path):
    """Ordered blocks {name: [(key, value)]} and top-level scalar lines of a genome RON (one value per line)."""
    blocks, order, top = {}, [], []
    cur = None
    for raw in open(path):
        line = raw.split("//")[0].rstrip()
        if not line.strip():
            continue
        m = re.match(r"^    ([a-z_]+): \($", line)
        if m:
            cur = m.group(1)
            blocks[cur] = []
            order.append(cur)
            continue
        if line == "    ),":
            cur = None
            continue
        m = re.match(r"^\s+([a-z_0-9]+): (.*),$", line)
        if m and cur:
            blocks[cur].append([m.group(1), m.group(2)])
        elif m:
            top.append([m.group(1), m.group(2)])
    return order, blocks, top


def V(v, src):
    return (v, src)


EST = "estimé"
S = {}

# Fraisier : rosette pérenne à stolons (forme F).
S["fragaria_ananassa"] = dict(
    species="Fragaria × ananassa", en="Garden strawberry", fr="Fraisier", form="StoloniferousRosette",
    head="Forme F : rosette pérenne qui se multiplie par stolons [bbch_stolons] ; plantes filles = genets clonaux (drageons sur stolon aérien).",
    vern=dict(tfroid_c=V(3.0, "[stics_tfroid]"), ampfroid_c=V(4.0, "[stics_tfroid] (ampfroid 4 °C)"), jvc_days=V(30.0, "[stics_jvc]")),
    blocks=dict(
        architecture=dict(hydraulic_path_max_m=V(0.25, "calib : hauteur du couvert 0,2 m [fao56_height] (0,4 m dans STICS [stics_hautmax])"),
                          max_shoot_length_m=V(0.25, "estimé : hampes et pétioles"), internode_length_m=V(0.05, "calib : hauteur du couvert 0,2 m [fao56_height]"),
                          max_order=V(3, EST), gravitropism=V(0.2, EST), sag_coefficient=V(2.0, EST)),
        leaf=dict(length_cm=V(7.0, "estimé : foliole et pétiole d'une feuille trifoliée"), width_cm=V(6.0, EST), lobes=V(0, EST), serration=V(0.8, "feuilles dentées (description, conception §7.1)"),
                  deciduous=V("false", "estimé : rosette en partie persistante en hiver"), leaf_longevity_years=V(1.5, EST)),
        phenology=dict(gdd_base_c=V(7.0, "[stics_tdmin]"), gdd_budburst=V(60.0, EST), leaf_expansion_gdd=V(150.0, EST)),
        roots=dict(max_depth_m=V(0.25, "[fao56_root_depth] conv: milieu de 0,2-0,3 m"), lateral_spread=V(0.3, EST), lateral_depth_m=V(0.15, EST), taproot_dominance=V(0.1, "estimé : racines fasciculées")),
        tolerances=dict(frost_c=V(-15.0, "[stics_tletale]"), drought=V(0.2, "estimé : p = 0,20, la plus faible réserve du potager [fao56_depletion_p]"), shade=V(0.3, EST)),
        reproduction=dict(first_flowering_age_years=V(1.0, "estimé : fleurit l'année après la plantation"), bloom_gdd=V(250.0, EST), bloom_duration_gdd=V(250.0, EST),
                          min_wood_age_years=V(0, "fleurs sur la pousse de l'année (hampe florale)"), flower_color=V("(0.97, 0.96, 0.92)", "fleurs blanches (description, conception §7.1)"),
                          flower_frost_c=V(-2.0, "[stics_tgelflo] (10 % de dégâts)"), fruit_ripening_days=V(30.0, "estimé"), fruit_persistence_days=V(15.0, EST),
                          fruit_color_unripe=V("(0.85, 0.88, 0.70)", EST), fruit_color_ripe=V("(0.82, 0.08, 0.10)", "fraise rouge (description, conception §7.1)"),
                          fruit_kind=V("Fleshy", "faux-fruit charnu (réceptacle), akènes en surface"), fruit_overwinter=V(0.0, "pas de fruit en hiver")),
        pruning=dict(typical_lifespan_years=V(4.0, "estimé : une plantation est renouvelée tous les 3-4 ans (durée du banc, pas une longévité)")),
        habit=dict(max_stems=V(6, "estimé : couronnes de la touffe"), basal_shoot_rate=V(0.5, EST), basal_shoot_vigour=V(1.0, EST),
                   sucker_rate=V(4.0, "estimé : stolons par an [bbch_stolons] (aucun nombre lu)"), sucker_distance_m=V(0.35, "estimé : longueur d'un stolon"),
                   runners=V("true", "stolons aériens qui s'enracinent : plantes filles [bbch_stolons]"),
                   secondary_growth=V("false", "herbacée"), cane_arch_deg=V(0.0, EST), stem_angle_deg=V(55.0, "estimé : pétioles étalés en rosette")),
        perennation=dict(rosette_internode_factor=V(0.6, "calib : rosette (forme F) assez haute pour un couvert de 0,2 m [fao56_height] ; couronne persistante : la mort hivernale des feuilles n'est pas simulée, pour garder stolons et plantes filles (simplification)"), stem_lifespan_years=V(3.0, EST)),
        floral=dict(inflorescence=V("Corymb", "cyme de fleurs blanches (description, conception §7.1)"), flowers_per_node=V(5.0, EST), flower_position=V("TerminalOnCurrentShoot", "hampe de l'année"),
                    petal_count=V(5, "cinq pétales (conception §7.1)"), flower_size_cm=V(2.5, EST), flower_color_secondary=V("Some((0.98, 0.85, 0.20))", "cœur jaune (conception §7.1)"),
                    fruit_size_cm=V(3.0, "estimé : fraise de 3 cm"), fruit_elongation=V(1.25, "fraise conique (conception §7.1)"), sepals_on_fruit=V(1.0, "calice vert persistant"), fruit_pendent=V(0.8, EST),
                    calyx_color=V("(0.25, 0.48, 0.18)", EST), pedicel_cm=V(4.0, EST)),
    ),
    produce=dict(shape="Ovoid", size=(3.5, 3.0), surface="Achenes", ramp=[(0.0, (0.85, 0.88, 0.70)), (0.6, (0.95, 0.75, 0.70)), (1.0, (0.82, 0.08, 0.10))]),
    soil_ph=(5.5, 6.5, "[dewiki_soil_ph]"),
)

# Framboisier : tiges bisannuelles (forme G).
S["rubus_idaeus"] = dict(
    species="Rubus idaeus", en="Raspberry", fr="Framboisier", form="BiennialCanes",
    head="Forme G : tiges bisannuelles ; non remontant : fruits sur les tiges de 2e année (floricanes) [enwiki_fruiting_canes].",
    blocks=dict(
        architecture=dict(hydraulic_path_max_m=V(2.0, "calib : hauteur 1,5 m [fao56_height] (catégorie FAO « Berries (bushes) »)"), max_shoot_length_m=V(1.2, EST), max_order=V(3, EST)),
        leaf=dict(length_cm=V(12.0, "estimé : feuille pennée de 3-5 folioles, blanche dessous (conception §7.1)"), width_cm=V(8.0, EST), lobes=V(0, EST), serration=V(0.8, EST)),
        roots=dict(max_depth_m=V(0.9, "[fao56_root_depth] conv: milieu de 0,6-1,2 m")),
        tolerances=dict(frost_c=V(-4.0, PROXY)),
        reproduction=dict(first_flowering_age_years=V(1.0, "les tiges fleurissent leur 2e année"), min_wood_age_years=V(1, "fruits sur les tiges de 2e année [enwiki_fruiting_canes]"),
                          flower_color=V("(0.97, 0.96, 0.92)", "petites fleurs blanches (conception §7.1)"), fruit_ripening_days=V(45.0, EST),
                          fruit_color_unripe=V("(0.80, 0.85, 0.65)", EST), fruit_color_ripe=V("(0.80, 0.10, 0.22)", "framboise rouge (conception §7.1)"), fruit_kind=V("Fleshy", "polydrupe"),
                          fruit_overwinter=V(0.0, "pas de fruit en hiver"), bloom_gdd=V(600.0, EST)),
        pruning=dict(typical_lifespan_years=V(12.0, "estimé : durée du banc (plantation), pas une longévité")),
        habit=dict(max_stems=V(12, EST), basal_shoot_rate=V(0.8, "estimé : primocanes de l'année"), basal_shoot_vigour=V(2.5, EST), sucker_rate=V(0.5, "estimé : drageonnant (non chiffré, especes.md)"), sucker_distance_m=V(0.5, EST),
                   cane_arch_deg=V(20.0, EST), stem_angle_deg=V(10.0, "tiges dressées")),
        perennation=dict(stem_lifespan_years=V(2.0, "tiges bisannuelles [enwiki_fruiting_canes]"), stems_die_after_fruiting=V("true", "la floricane meurt après la récolte")),
        floral=dict(inflorescence=V("Raceme", EST), flowers_per_node=V(4.0, EST), petal_count=V(5, "Rosaceae"), flower_size_cm=V(1.2, "petites fleurs (conception §7.1)"),
                    flower_color_secondary=V("Some((0.95, 0.95, 0.85))", EST), fruit_size_cm=V(1.8, EST), fruit_elongation=V(1.1, EST), sepals_on_fruit=V(0.5, EST), fruit_pendent=V(0.6, EST)),
    ),
    produce=dict(shape="Bunch", size=(1.8, 1.7), surface="Hairy", ramp=[(0.0, (0.80, 0.85, 0.65)), (1.0, (0.80, 0.10, 0.22))]),
    soil_ph=(6.0, 7.0, "[enwiki_soil_ph]"),
)

S["rubus_fruticosus"] = dict(
    species="Rubus fruticosus", en="Bramble", fr="Ronce", form="BiennialCanes",
    head="Agrégat de microespèces ; tiges bisannuelles [frwiki_cane_cycle] de 3-4 m, dressées puis arquées [frwiki_cane_length], qui marcottent [dewiki_clonal].",
    blocks=dict(
        architecture=dict(hydraulic_path_max_m=V(2.8, "calib : tiges de 3-4 m [frwiki_cane_length]"), max_shoot_length_m=V(2.5, EST)),
        leaf=dict(length_cm=V(10.0, "estimé : feuille palmée à 3-5 folioles (conception §7.1)"), width_cm=V(9.0, EST), deciduous=V("false", "estimé : semi-persistant"), leaf_longevity_years=V(1.5, EST)),
        roots=dict(max_depth_m=V(0.9, "[fao56_root_depth] conv: milieu de 0,6-1,2 m")),
        reproduction=dict(first_flowering_age_years=V(1.0, "les tiges fleurissent leur 2e année"), min_wood_age_years=V(1, "fruits sur les tiges de 2e année [frwiki_cane_cycle]"),
                          flower_color=V("(0.97, 0.90, 0.92)", "fleurs blanches à rose pâle (conception §7.1)"), fruit_ripening_days=V(55.0, EST),
                          fruit_color_unripe=V("(0.55, 0.12, 0.15)", "mûre rouge avant d'être noire (conception §7.1)"), fruit_color_ripe=V("(0.08, 0.05, 0.10)", "mûre noire brillante"),
                          fruit_kind=V("Fleshy", "polydrupe"), fruit_overwinter=V(0.0, "pas de fruit en hiver"), bloom_gdd=V(750.0, EST)),
        pruning=dict(typical_lifespan_years=V(15.0, "estimé : durée du banc, pas une longévité")),
        habit=dict(max_stems=V(12, EST), basal_shoot_rate=V(0.7, EST), basal_shoot_vigour=V(3.0, EST), sucker_rate=V(0.6, "estimé, de l'ordre de 3 drageons par m2 [frwiki_suckers]"), sucker_distance_m=V(0.8, EST),
                   self_support=V(0.15, "calib : tiges qui s'arquent au-delà de 1-2 m (cf. rosier des champs, arc fleurs)"), layering=V(0.5, "marcottage des tiges arquées [dewiki_clonal] (taux estimé)"),
                   cane_arch_deg=V(80.0, "tiges arquées [frwiki_cane_length]"), stem_angle_deg=V(25.0, EST)),
        perennation=dict(stem_lifespan_years=V(2.0, "tiges bisannuelles [frwiki_cane_cycle]"), stems_die_after_fruiting=V("true", "la tige meurt après fructification")),
        floral=dict(inflorescence=V("Panicle", "grappes de fleurs (conception §7.1)"), flowers_per_node=V(6.0, EST), petal_count=V(5, "Rosaceae"), flower_size_cm=V(2.5, EST),
                    flower_color_secondary=V("Some((0.98, 0.93, 0.95))", EST), fruit_size_cm=V(1.8, EST), fruit_elongation=V(1.2, EST), sepals_on_fruit=V(0.3, EST), fruit_pendent=V(0.5, EST)),
    ),
    produce=dict(shape="Bunch", size=(2.0, 1.7), surface="Glossy", ramp=[(0.0, (0.45, 0.62, 0.30)), (0.5, (0.65, 0.10, 0.12)), (1.0, (0.08, 0.05, 0.10))]),
)

RIBES_COMMON = dict(
    architecture=dict(hydraulic_path_max_m=V(2.0, "calib : hauteur 1,5 m [fao56_height]"), max_shoot_length_m=V(0.7, EST)),
    roots=dict(max_depth_m=V(0.9, "[fao56_root_depth] conv: milieu de 0,6-1,2 m")),
    reproduction=dict(first_flowering_age_years=V(2.0, EST), min_wood_age_years=V(1, "grappes sur le bois de 2 ans et plus (estimé)"), fruit_kind=V("Fleshy", "baie"),
                      fruit_overwinter=V(0.0, "pas de fruit en hiver"), bloom_gdd=V(250.0, "estimé : floraison précoce (avril)"), fruit_ripening_days=V(75.0, EST)),
    pruning=dict(typical_lifespan_years=V(20.0, "estimé : durée du banc, pas une longévité")),
    habit=dict(max_stems=V(10, EST), basal_shoot_rate=V(0.5, EST), basal_shoot_vigour=V(1.8, EST), sucker_rate=V(0.0, "ne drageonne pas (estimé)"), cane_arch_deg=V(30.0, EST), stem_angle_deg=V(20.0, EST)),
    perennation=dict(stem_lifespan_years=V(6.0, "estimé : renouvellement des vieilles tiges")),
    leaf=dict(length_cm=V(6.0, "feuilles lobées « en feuille d'érable » (conception §7.1) ; taille estimée"), width_cm=V(6.5, EST), lobes=V(5, "feuille lobée"), serration=V(0.6, EST),
              palmate=V("true", "lobes palmés « en feuille d'érable » (conception §7.1)")),
)

S["ribes_rubrum"] = dict(
    species="Ribes rubrum", en="Redcurrant", fr="Groseillier rouge", form="BasitonicShrub",
    head="Forme A : arbuste multicaule ; seulement 6 entrées de référence (especes.md).",
    blocks=dict(RIBES_COMMON, reproduction=dict(RIBES_COMMON["reproduction"], flower_color=V("(0.80, 0.82, 0.55)", "petites fleurs verdâtres (conception §7.1)"),
                                                 fruit_color_unripe=V("(0.75, 0.85, 0.55)", EST), fruit_color_ripe=V("(0.85, 0.08, 0.12)", "groseilles rouges translucides (conception §7.1)")),
                floral=dict(inflorescence=V("Raceme", "grappe pendante (conception §7.1)"), flowers_per_node=V(10.0, EST), petal_count=V(5, EST), flower_size_cm=V(0.6, EST),
                            flower_color_secondary=V("Some((0.70, 0.60, 0.40))", EST), fruit_size_cm=V(0.9, EST), fruit_elongation=V(1.0, "baie ronde"), sepals_on_fruit=V(0.2, EST), fruit_pendent=V(1.0, "grappes pendantes"))),
    produce=dict(shape="Bunch", size=(8.0, 0.9), surface="Glossy", ramp=[(0.0, (0.75, 0.85, 0.55)), (1.0, (0.85, 0.08, 0.12))]),
)

S["ribes_nigrum"] = dict(
    species="Ribes nigrum", en="Blackcurrant", fr="Cassissier", form="BasitonicShrub",
    head="Forme A : arbuste multicaule à feuilles aromatiques.",
    blocks=dict(RIBES_COMMON, reproduction=dict(RIBES_COMMON["reproduction"], flower_color=V("(0.62, 0.52, 0.50)", "fleurs en clochette vert pourpré (conception §7.1)"),
                                                 flower_frost_c=V(-1.9, "[enwiki_flower_frost]"), fruit_color_unripe=V("(0.55, 0.70, 0.40)", EST), fruit_color_ripe=V("(0.06, 0.05, 0.10)", "cassis noir brillant (conception §7.1)")),
                floral=dict(inflorescence=V("Raceme", "grappe pendante courte (conception §7.1)"), flowers_per_node=V(6.0, EST), petal_count=V(5, EST), flower_size_cm=V(0.8, EST),
                            flower_color_secondary=V("Some((0.55, 0.60, 0.35))", EST), fruit_size_cm=V(1.0, EST), fruit_elongation=V(1.0, "baie ronde"), sepals_on_fruit=V(0.3, EST), fruit_pendent=V(1.0, "grappes pendantes"))),
    produce=dict(shape="Bunch", size=(5.0, 1.0), surface="Glossy", ramp=[(0.0, (0.55, 0.70, 0.40)), (1.0, (0.06, 0.05, 0.10))]),
    soil_ph=(5.5, 6.5, "[enwiki_soil_ph] conv: « about 6 », plateau ±0,5 estimé"),
)

S["ribes_uva_crispa"] = dict(
    species="Ribes uva-crispa", en="Gooseberry", fr="Groseillier à maquereau", form="BasitonicShrub",
    head="Forme A : arbuste multicaule épineux ; seulement 6 entrées de référence (especes.md).",
    blocks=dict(RIBES_COMMON, reproduction=dict(RIBES_COMMON["reproduction"], flower_color=V("(0.75, 0.45, 0.40)", "petite fleur rougeâtre penchée (conception §7.1)"),
                                                 fruit_color_unripe=V("(0.60, 0.78, 0.45)", EST), fruit_color_ripe=V("(0.72, 0.85, 0.50)", "grosse baie verte translucide veinée (conception §7.1)")),
                floral=dict(inflorescence=V("Solitary", "fleur isolée (conception §7.1)"), flowers_per_node=V(1.5, EST), petal_count=V(5, EST), flower_size_cm=V(0.9, EST),
                            flower_color_secondary=V("Some((0.85, 0.80, 0.55))", EST), fruit_size_cm=V(2.0, "estimé : grosse baie"), fruit_elongation=V(1.15, EST), sepals_on_fruit=V(0.5, EST), fruit_pendent=V(1.0, EST))),
    produce=dict(shape="Ellipsoid", size=(2.3, 2.0), surface="Hairy", ramp=[(0.0, (0.60, 0.78, 0.45)), (1.0, (0.72, 0.85, 0.50))]),
)

S["vitis_vinifera"] = dict(
    species="Vitis vinifera", en="Grapevine", fr="Vigne", form="TendrilClimber",
    head="Forme H : liane à vrilles palissée (taille Guyot : un geste du joueur, pruning.rs) ; support = fil à 0,8 m (estimé).",
    blocks=dict(
        architecture=dict(hydraulic_path_max_m=V(4.0, "calib : hauteur palissée 1,5-2 m [fao56_height]"), max_shoot_length_m=V(1.5, "estimé : sarments de l'année"), internode_length_m=V(0.08, EST),
                          max_order=V(4, EST), apical_dominance_young=V(0.6, EST)),
        leaf=dict(length_cm=V(14.0, "feuille palmatilobée dentée (conception §7.1) ; taille estimée"), width_cm=V(14.0, EST), lobes=V(5, "feuille à 5 lobes"), serration=V(0.7, EST),
                  palmate=V("true", "lobes palmés (conception §7.1)")),
        phenology=dict(gdd_base_c=V(10.0, "[stics_tdmin]"), gdd_budburst=V(80.0, "estimé : débourrement d'avril"), leaf_expansion_gdd=V(280.0, "[stics_lev_flo_cultivars] conv: milieu de 254-306 °C·j (débourrement-floraison)")),
        wood=dict(density_kg_m3=V(600.0, PROXY)),
        roots=dict(max_depth_m=V(1.5, "[fao56_root_depth] conv: milieu de 1-2 m (2-5 m selon [frwiki_root_depth])"), lateral_spread=V(2.0, EST)),
        tolerances=dict(frost_c=V(-2.0, "[stics_frost_veg] (10 % du feuillage)")),
        reproduction=dict(first_flowering_age_years=V(3.0, "estimé : jeune vigne"), bloom_gdd=V(280.0, "[stics_lev_flo_cultivars] conv: milieu, base 10 °C"), bloom_duration_gdd=V(80.0, EST),
                          min_wood_age_years=V(0, "grappes sur les sarments de l'année"), flower_color=V("(0.75, 0.80, 0.55)", "petites fleurs verdâtres (conception §7.1)"),
                          flower_frost_c=V(-2.0, "[stics_frost_veg]"), fruit_ripening_days=V(100.0, "estimé : de la floraison à la vendange (cycle 180-210 j [fao56_cycle, fao56_cycle_wine])"),
                          fruit_color_unripe=V("(0.45, 0.62, 0.30)", EST), fruit_color_ripe=V("(0.22, 0.10, 0.25)", "raisin noir pruiné (conception §7.1)"), fruit_kind=V("Fleshy", "baie"),
                          fruit_overwinter=V(0.0, "pas de fruit en hiver"), fruit_persistence_days=V(30.0, EST)),
        pruning=dict(typical_lifespan_years=V(30.0, "estimé : durée du banc, pas une longévité")),
        habit=dict(max_stems=V(1, "un cep"), basal_shoot_rate=V(0.0, EST), self_support=V(0.1, "liane : ne se tient pas seule"), support_height_m=V(0.8, "estimé : fil porteur d'une taille Guyot (aucune hauteur lue)"),
                   sucker_rate=V(0.0, EST), cane_arch_deg=V(0.0, EST), stem_angle_deg=V(0.0, EST)),
        perennation=dict(stem_lifespan_years=V(60.0, "estimé : le cep vit des décennies")),
        floral=dict(inflorescence=V("Panicle", "grappe (thyrse) opposée à une feuille (conception §7.1)"), flowers_per_node=V(30.0, EST), flower_position=V("TerminalOnCurrentShoot", "grappes sur les sarments de l'année"),
                    petal_count=V(5, EST), flower_size_cm=V(0.3, "fleurs minuscules"), flower_color_secondary=V("Some((0.80, 0.82, 0.55))", EST),
                    fruit_size_cm=V(1.4, EST), fruit_elongation=V(1.0, "baie ronde"), sepals_on_fruit=V(0.0, EST), fruit_pendent=V(1.0, "grappes pendantes")),
    ),
    produce=dict(shape="Bunch", size=(16.0, 1.4), surface="Bloom", ramp=[(0.0, (0.45, 0.62, 0.30)), (0.7, (0.45, 0.55, 0.30)), (0.8, (0.45, 0.20, 0.30)), (1.0, (0.22, 0.10, 0.25))]),
)

S["vaccinium_myrtillus"] = dict(
    species="Vaccinium myrtillus", en="Bilberry", fr="Myrtille", form="SubShrub",
    head="Forme B : sous-arbrisseau rhizomateux [dewiki_clonal] de sol très acide (Landolt R = 3) [dewiki_landolt_r].",
    blocks=dict(
        architecture=dict(hydraulic_path_max_m=V(0.45, "calib : 10-60 cm [dewiki_height]"), max_shoot_length_m=V(0.15, EST), internode_length_m=V(0.012, EST), max_order=V(4, EST)),
        leaf=dict(length_cm=V(2.5, "petites feuilles ovales finement dentées (conception §7.1) ; taille estimée"), width_cm=V(1.4, EST), lobes=V(0, EST), serration=V(0.4, EST)),
        roots=dict(max_depth_m=V(0.6, "[dewiki_root_depth] (jusqu'à 1 m) ; estimé"), lateral_spread=V(0.8, EST)),
        tolerances=dict(frost_c=V(-6.0, EST), shade=V(0.5, "estimé : sous-bois clair (L = 2 [dewiki_landolt_r])")),
        reproduction=dict(first_flowering_age_years=V(2.0, EST), bloom_gdd=V(200.0, "calib : floraison avril-mai [enwiki_flowering]"), min_wood_age_years=V(1, EST),
                          flower_color=V("(0.92, 0.70, 0.72)", "fleurs en grelot rosées (conception §7.1)"), fruit_ripening_days=V(70.0, "calib : baies de juillet-septembre [dewiki_fruit]"),
                          fruit_color_unripe=V("(0.65, 0.75, 0.50)", EST), fruit_color_ripe=V("(0.15, 0.18, 0.35)", "baie bleu-noir pruinée (conception §7.1)"), fruit_kind=V("Fleshy", "baie"), fruit_overwinter=V(0.0, "pas de fruit en hiver")),
        symbiosis=dict(mycorrhiza=V("Ericoid", "mycorhize [dewiki_mycorrhiza] (éricoïde chez les Éricacées)")),
        pruning=dict(typical_lifespan_years=V(25.0, "un pied vit jusqu'à 30 ans [dewiki_longevity] ; durée du banc")),
        habit=dict(max_stems=V(14, EST), basal_shoot_rate=V(0.5, EST), basal_shoot_vigour=V(1.2, EST), sucker_rate=V(0.8, "rhizomes traçants [dewiki_clonal] (taux estimé)"), sucker_distance_m=V(0.3, EST),
                   cane_arch_deg=V(10.0, EST), stem_angle_deg=V(15.0, EST)),
        perennation=dict(stem_lifespan_years=V(6.0, EST)),
        floral=dict(inflorescence=V("Solitary", "fleurs isolées penchées (conception §7.1)"), flowers_per_node=V(1.0, EST), petal_count=V(5, EST), flower_size_cm=V(0.6, EST),
                    flower_color_secondary=V("Some((0.85, 0.55, 0.60))", EST), fruit_size_cm=V(0.8, "au plus 1 cm [dewiki_fruit_diameter]"), fruit_elongation=V(1.0, "baie ronde"), sepals_on_fruit=V(0.4, "couronne du calice"), fruit_pendent=V(0.7, EST)),
    ),
    produce=dict(shape="Sphere", size=(0.8, 0.8), surface="Bloom", ramp=[(0.0, (0.65, 0.75, 0.50)), (0.6, (0.55, 0.25, 0.40)), (1.0, (0.15, 0.18, 0.35))]),
    soil_ph=(4.0, 5.0, "proxy : myrtille arbustive [vaccinium_corymbosum:enwiki_soil_ph] décalée de -0,5 (sol très acide, Landolt R = 3 [dewiki_landolt_r])"),
)

S["vaccinium_corymbosum"] = dict(
    species="Vaccinium corymbosum", en="Highbush blueberry", fr="Myrtille arbustive", form="BasitonicShrub",
    head="Forme A : arbuste multicaule de sol acide (pH 4,5-5,5 [enwiki_soil_ph]) : il dépérit en sol calcaire.",
    blocks=dict(
        architecture=dict(hydraulic_path_max_m=V(2.0, "calib : hauteur 1,5 m [fao56_height]"), max_shoot_length_m=V(0.7, EST)),
        leaf=dict(length_cm=V(6.0, "feuilles elliptiques (conception §7.1) ; taille estimée"), width_cm=V(3.0, EST), lobes=V(0, EST), serration=V(0.1, EST)),
        roots=dict(max_depth_m=V(0.9, "[fao56_root_depth] conv: milieu de 0,6-1,2 m")),
        tolerances=dict(frost_c=V(-4.0, PROXY)),
        reproduction=dict(first_flowering_age_years=V(2.0, EST), min_wood_age_years=V(1, EST), flower_color=V("(0.96, 0.95, 0.92)", "fleurs blanches en grelot (conception §7.1)"),
                          fruit_ripening_days=V(70.0, EST), fruit_color_unripe=V("(0.65, 0.75, 0.50)", EST), fruit_color_ripe=V("(0.35, 0.45, 0.70)", "grosses baies bleu clair pruinées (conception §7.1)"),
                          fruit_kind=V("Fleshy", "baie"), fruit_overwinter=V(0.0, "pas de fruit en hiver")),
        phenology=dict(chilling_requirement_days=V(60.0, "estimé : besoin de froid élevé (> 800 h [enwiki_chilling], non converti en jours par une source)")),
        symbiosis=dict(mycorrhiza=V("Ericoid", "estimé : mycorhize éricoïde des Éricacées (comme la myrtille [vaccinium_myrtillus:dewiki_mycorrhiza])")),
        pruning=dict(typical_lifespan_years=V(25.0, "estimé : durée du banc, pas une longévité")),
        habit=dict(max_stems=V(8, EST), basal_shoot_rate=V(0.4, EST), basal_shoot_vigour=V(1.8, EST), sucker_rate=V(0.0, EST), cane_arch_deg=V(15.0, EST), stem_angle_deg=V(15.0, EST)),
        perennation=dict(stem_lifespan_years=V(8.0, EST)),
        floral=dict(inflorescence=V("Raceme", "grappes de fleurs (conception §7.1)"), flowers_per_node=V(8.0, EST), petal_count=V(5, EST), flower_size_cm=V(0.9, EST),
                    flower_color_secondary=V("Some((0.95, 0.90, 0.88))", EST), fruit_size_cm=V(1.4, "estimé : grosses baies"), fruit_elongation=V(0.9, EST), sepals_on_fruit=V(0.4, "couronne du calice"), fruit_pendent=V(0.5, EST)),
    ),
    produce=dict(shape="Sphere", size=(1.4, 1.5), surface="Bloom", ramp=[(0.0, (0.65, 0.75, 0.50)), (0.6, (0.55, 0.35, 0.50)), (1.0, (0.35, 0.45, 0.70))]),
    soil_ph=(4.5, 5.5, "[enwiki_soil_ph]"),
)


def fmt(v):
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, float):
        r = repr(round(v, 4))
        return r if "." in r else r + ".0"
    return str(v)


if __name__ == "__main__":
    check = "--check" in sys.argv
    order, blocks, top = parse(TEMPLATE)
    errs = []
    table = []
    for sp, d in sorted(S.items()):
        R = refs(sp)
        check_tags(sp, R, d["head"], errs)
        out = [f"// {d['species']} : {d['fr'].lower()}. Arc « fruits et légumes » (docs/potager/conception.md, docs/potager/especes.md) ; modèle par bourgeons.",
               f"// Références : data/validation/{sp}.ron, citées [id]. Fichier généré par docs/potager/outils/petits_fruits.py.",
               "// Gabarit : l'églantier (data/species/rosa_canina.ron) ; une valeur sans commentaire propre est « " + PROXY + " ».",
               "// " + d["head"], "(", f'    species: "{d["species"]}",', f'    common_name: "{d["en"]}",', f'    common_name_fr: "{d["fr"]}",', "    category: SmallFruit,",
               f"    growth_form: Some({d['form']}),"]
        if d.get("vern"):
            v = d["vern"]
            for k in v:
                check_tags(sp, R, v[k][1], errs)
            out.append("    vernalisation: Some((" + ", ".join(f"{k}: {fmt(v[k][0])}" for k in v) + ")),  // " + " ; ".join(f"{k} {v[k][1]}" for k in v))
        ov = d["blocks"]
        for b in order:
            items = [list(x) for x in blocks[b]]
            o = ov.get(b, {})
            keys = [k for k, _ in items]
            for k in o:
                if k not in keys:
                    items.append([k, None])
            out.append(f"    {b}: (")
            for k, val in items:
                if k in o:
                    nv, src = o[k]
                    check_tags(sp, R, src, errs)
                    table.append((sp, f"{b}.{k}", fmt(nv), src))
                    out.append(f"        {k}: {fmt(nv)},  // {src}")
                else:
                    # Template values the species does not need on this block (fruit kind and meiosis of the rose).
                    if (b, k) in (("reproduction", "meiosis_kind"), ("reproduction", "ploidy")):
                        continue
                    out.append(f"        {k}: {val},  // proxy")
            out.append("    ),")
        if d.get("soil_ph"):
            lo, hi, src = d["soil_ph"]
            check_tags(sp, R, src, errs)
            out.append(f"    // Réponse au pH : plateau {lo}-{hi} {src} ; nul 1,5 unité au-delà (estimé).")
            out.append(f"    soil_ph: Some((min: {fmt(lo - 1.5)}, opt_low: {fmt(lo)}, opt_high: {fmt(hi)}, max: {fmt(hi + 1.5)})),")
        p = d["produce"]
        ramp = ", ".join(f"({fmt(float(m))}, {c})" for m, c in p["ramp"])
        out += ["    produce: (  // estimé : forme, taille et couleurs dessinées (conception §7.1)", f"        shape: {p['shape']},", f"        size_cm: {p['size']},", f"        surface: {p['surface']},",
                f"        colour_ramp: [{ramp}],", "    ),", ")", ""]
        if not check:
            open(os.path.join(ROOT, "data", "species", sp + ".ron"), "w").write("\n".join(out))
    if errs:
        print("\n".join(errs))
        sys.exit(1)
    if not check:
        md = open(os.path.join(ROOT, "docs", "potager", "valeurs.md")).read().rstrip("\n").split("\n")
        md = [l for l in md if not l.startswith("| " + tuple(S)[0][:0] + "PF ")]
        md += ["", "## Petits fruits (modèle par bourgeons, gabarit églantier)", "", "Valeurs changées par rapport au gabarit (les autres sont « proxy : églantier »).", "",
               "| Espèce | Champ | Valeur | Provenance |", "|---|---|---|---|"]
        for sp, k, v, src in table:
            md.append(f"| {sp} | `{k}` | {v} | {src.replace('|', '/')} |")
        open(os.path.join(ROOT, "docs", "potager", "valeurs.md"), "w").write("\n".join(md) + "\n")
    print(f"{len(S)} génomes, {len(table)} valeurs propres")
