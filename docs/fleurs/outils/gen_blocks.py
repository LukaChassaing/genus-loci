from gen_common import *

LANDOLT = "valeur de lumière L de Landolt et al. 2010 (via Info Flora) : 1 très ombragé, 2 ombragé, 3 endroits éclairés, 4 lumineux, 5 très lumineux ; « + » = +0,5 (conversion par nous)"
LANDOLT_F = "valeur d'humidité H de Landolt et al. 2010 (via Info Flora) : 1 très sec, 1+ sec, 2 moyennement sec, 2+ moite, 3 moyennement humide, 3+ humide, 4 très humide, 4+ détrempé, 5 submergé ; « + » = +0,5 ; « w » = humidité variable (conversion par nous)"


def lv(s):
    """Landolt value text ('2+', '3w') -> float."""
    v = float(s[0])
    if '+' in s:
        v += 0.5
    return v


RPH = {'1': (2.5, 5.5, 'très acide'), '2': (3.5, 6.5, 'acide'), '3': (4.5, 7.5, 'légèrement acide à neutre'), '4': (5.5, 8.5, 'neutre à basique'), '5': (6.5, 8.5, 'basique')}


def if_block(F, src, pre, site, fl, te, n2, L, H, milieux, dist, quote_fl=None, n2_range=None, R=None):
    a, b = fl
    F.flowering(f"{pre}_flowering", src, site, a, b, note=f"« Période de floraison » de Flora Helvetica 2018 : {a}-{b} (mois)." if a != b else f"« Période de floraison » de Flora Helvetica 2018 : {a} (mois).")
    F.cat(f"{pre}_life_form", "life_form_raunkiaer", src, site, te, note="« Type écologique » d'Info Flora (catégories de Raunkiær).")
    if n2_range:
        F.e(f"{pre}_2n", "chromosome_number_2n", src, site, None, None, n2_range[0], n2_range[1], "-", "range", None, f"Flora Helvetica : « {n2} » (plusieurs cytotypes).")
    else:
        F.e(f"{pre}_2n", "chromosome_number_2n", src, site, None, float(n2.split('=')[1]), None, None, "-", "single", None, f"Flora Helvetica : « {n2} ».")
    if L is not None:
        F.e(f"{pre}_light_landolt", "light_indicator", src, site, LANDOLT, lv(L), None, None, "Landolt L (1-5)", "single", None, f"Valeur de lumière L = « {L} ». Indicateur de station, pas une tolérance mesurée.")
    if H is not None:
        F.e(f"{pre}_moisture_landolt", "moisture_indicator", src, site, LANDOLT_F, lv(H), None, None, "Landolt F (1-5)", "single", None, f"Valeur d'humidité H = « {H} » : une valeur basse indique une station sèche (sens inverse d'une tolérance à la sécheresse).")
    if R is not None:
        lo, hi, lab = RPH[R]
        F.e(f"{pre}_soil_ph", "soil_ph_range", src, site, f"valeur de réaction R de Landolt et al. 2010 = {R} : « {lab} (pH {lo:g}-{hi:g}) » d'après la légende d'Info Flora", None, lo, hi, "pH", "range", None,
            "Plage de pH de la classe de réaction de l'espèce (légende d'Info Flora), pas une mesure de sol." + (" Borne haute « >8.5 » ramenée à 8,5." if R == '5' else ""))
    F.cat(f"{pre}_habitat", "elevation_belt", src, site, milieux, note=f"Milieux et étages en Suisse (coll. = collinéen, mont. = montagnard, subalp. = subalpin) ; distribution mondiale : {dist}.")


def pl_block(F, src, pre, site, h=None, fl=None, lf=None, gf=None, infl=None, col=None, pol=None, fruit=None, n2=None, EL=None, EF=None, repro=None, belt=None, origin=None, phyl=None, shoot=None):
    if h:
        F.e(f"{pre}_height", "height_m", src, site, "plante adulte (pied entier)", None, h[0], h[1], "m", "range", None, "Champ « Height [m] » (« Výška [m] » dans l'export tchèque).")
    if fl:
        a, b = fl
        F.flowering(f"{pre}_flowering", src, site, a, b, note="Champ « Flowering period [month] » (« Doba kvetení » dans l'export tchèque).")
    if lf:
        F.cat(f"{pre}_life_form", "life_form_raunkiaer", src, site, lf, note="Champ « Life form » (Raunkiær).")
    if gf:
        F.cat(f"{pre}_growth_form", "growth_form", src, site, gf, note="Champ « Growth form ».")
    if phyl:
        F.cat(f"{pre}_phyllotaxis", "phyllotaxis", src, site, phyl, note="Champ « Leaf arrangement (phyllotaxis) ».")
    if infl:
        F.cat(f"{pre}_inflorescence", "inflorescence_type", src, site, infl, note="Champ « Inflorescence type ».")
    if col:
        F.cat(f"{pre}_flower_colour", "flower_colour", src, site, col, note="Champ « Flower colour » (catégories, pas de mesure spectrale).")
    if pol:
        F.cat(f"{pre}_pollination", "pollination_syndrome", src, site, pol, note="Champ « Pollination syndrome ».")
    if fruit:
        F.cat(f"{pre}_fruit_type", "fruit_type", src, site, fruit, note="Champ « Fruit type ».")
    if n2:
        if isinstance(n2, tuple):
            F.e(f"{pre}_2n", "chromosome_number_2n", src, site, None, n2[0], None, None, "-", "single", None, n2[1])
        else:
            F.e(f"{pre}_2n", "chromosome_number_2n", src, site, None, float(n2), None, None, "-", "single", None, "Champ « Chromosome number (2n) ».")
    if EL:
        F.e(f"{pre}_light_ellenberg", "light_indicator", src, site, "valeur indicatrice de type Ellenberg pour la République tchèque (1 = ombre profonde, 9 = plein soleil)", float(EL[0]), None, None, "Ellenberg L (1-9)", "single", None, f"Champ « Light indicator value » : {EL}.")
    if EF:
        F.e(f"{pre}_moisture_ellenberg", "moisture_indicator", src, site, "valeur indicatrice d'humidité de type Ellenberg (1 = sols très secs ... 12 = immergé)", float(EF[0]), None, None, "Ellenberg F (1-12)", "single", None, f"Champ « Moisture indicator value » : {EF}.")
    if repro:
        F.cat(f"{pre}_clonal", "clonal_spread", src, site, repro, note="Champs « Reproduction type » et « Shoot metamorphosis ».")
    if shoot:
        F.cat(f"{pre}_shoot_cyclicity", "shoot_cyclicity", src, site, shoot, note="Champ « Shoot life span (cyclicity) » : pousses qui fleurissent et meurent dans l'année.")
    if belt:
        F.cat(f"{pre}_belt", "elevation_belt", src, site, belt, note="Champ « Elevational belt in the Czech Republic »" + (f" ; origine en République tchèque : {origin}." if origin else "."))
