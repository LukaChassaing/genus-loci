import sys
from gen_blocks import *

OUT = sys.argv[1]
TR = " (traduit du tchèque par nous)"
counts = {}


def hdr(latin, fr, section, extra=""):
    return f"""// Jeu de référence {latin} ({fr}). Rosa sect. {section}. Arc « fleurs, arbustes » (docs/fleurs/conception.md, docs/fleurs/especes.md).
// Format : data/validation/FORMAT.md. Pas encore de génome data/species/ : fichier vérifié par `dendro-validate --check` seulement.
// Dates de floraison : mois publiés convertis en jours de l'année (1-based, année non bissextile) par nous.
// Observables nouveaux (signalés dans FORMAT.md) : life_form_raunkiaer, growth_form, inflorescence_type, flower_colour, pollination_syndrome,
// fruit_type, chromosome_number_2n, clonal_spread, elevation_belt, fruit_length_cm, petal_length_mm, flowering_flushes_per_year, leaf_habit, phyllotaxis.{extra}"""


def done(F):
    counts[F.subject] = F.write(f"{OUT}/{F.subject}.ron")


# ---------------------------------------------------------------- R. canina
F = File("rosa_canina", hdr("Rosa canina L.", "églantier, rosier des chiens", "Caninae", "\n// Méiose « canina » : voir l'entrée herklotz_canina_meiosis."))
S = "Rosa canina, Europe centrale"
if_block(F, IF("rosa-canina", "Rosa canina L."), "if", "Rosa canina, Suisse", (6, 6), "Nanophanérophyte", "2n=35", "3", "2+", "Haies, lisières, amas de pierres / coll.-mont.(-subalp.)", "Eurasiat.", R="3")
F.cat("if_flower_colour", "flower_colour", IF("rosa-canina", "Rosa canina L."), "Rosa canina, Suisse", "rose pâle", quote="Fleurs gén. rose pâle.")
F.cat("if_fruit", "fruit_type", IF("rosa-canina", "Rosa canina L."), "Rosa canina, Suisse", "cynorrhodon gros, lisse, rouge vif, mûrissant tardivement", quote="Fruit gros, toujours lisse, rouge vif, mûrissant tardivement")
pl_block(F, PL(4073, "Rosa canina", "cs"), "pladias", "Rosa canina, République tchèque", h=(1, 3), fl=(6, 7), lf="nanophanérophyte" + TR, gf="arbuste (keř)" + TR,
         infl="corymbe (chocholík)" + TR, col="blanche, rose" + TR, pol="entomophilie, autogamie" + TR, fruit="fruit charnu (dužnatý plod)" + TR, EL="7x", EF="4", belt="plaines à montagnes" + TR)
W = WP("de", "Rosa canina")
F.e("dewiki_height", "height_m", W, S, "arbuste libre", None, 2.0, 3.0, "m", "range", "Meist wird sie zwei bis drei Meter hoch, selten vier", "Rarement 4 m ; plus haut en grimpant dans l'ombre (voir dewiki_height_climber).")
F.e("dewiki_height_climber", "height_m", W, S, "en appui sur la végétation, à l'ombre (Spreizklimmer)", None, 5.0, None, "m", "max_record", "im Schatten über 5 m hoch", "Classe « plus de 5 m » : borne dans min.")
F.e("dewiki_longevity", "longevity_years", W, S, "pied entier (souche), maximum", None, None, 300.0, "years", "max_record", "sie wird maximal bis zu 300 Jahre alt", "Âge maximal de la plante, pas d'une tige ; source primaire non nommée dans l'article.")
F.e("dewiki_shoot_first_year", "shoot_length_cm", W, S, "pousse de l'année (Schössling) issue de la base", None, 200.0, None, "cm", "max_record", "Im ersten Jahr wachsen bis über 2 m lange", "« bis über 2 m » : classe « plus de 2 m », borne dans min. Pousses basales simples la première année (basitonie).")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 3.5, 4.5, "cm", "range", None, "« meist 3,5 bis 4,5 cm, seltener zwischen 2,5 und 5 cm ».")
F.flowering("dewiki_flowering", W, S, 6, 6, quote="Blütezeit ist im Juni, sie ist einmal blühend.")
F.e("dewiki_flushes", "flowering_flushes_per_year", W, S, "rosier sauvage", 1.0, None, None, "-", "single", "sie ist einmal blühend", "Non remontant.")
F.cat("dewiki_fruit_winter", "fruit_persistence_winter", W, S, "cynorrhodons souvent encore sur l'arbuste au printemps", quote="häufig sind sie auch im Frühling noch am Strauch")
F.cat("dewiki_clonal", "clonal_spread", W, S, "drageons (Wurzelsprosse), stolons souterrains, marcottage des rameaux", quote="durch Wurzelsprosse, unterirdische Ausläufer")
F.cat("dewiki_mycorrhiza", "mycorrhiza_type", W, S, "arbusculaire (VA)", quote="bildet eine VA-Mykorrhiza aus")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa canina, Alpes", None, 1680.0, None, None, "m", "max_record", None, "« In den Alpen steigt sie bis in Höhenlagen von 1680 Metern ».")
W = WP("en", "Rosa canina")
F.e("enwiki_height", "height_m", W, "Rosa canina, aire native", None, None, 1.0, 5.0, "m", "range", "normally ranging in height from 1–5 m", "Peut grimper plus haut dans les arbres.")
F.e("enwiki_hip_length", "fruit_length_cm", W, "Rosa canina, aire native", "cynorrhodon ovale", None, 1.5, 2.0, "cm", "range", None, "« an oval, 1.5–2 cm, red-orange hips ».")
F.e("enwiki_hip_maturity", "fruit_maturity_doy", W, "Rosa canina, aire native", mconv(9, 10), None, *months(9, 10), "doy", "range", None, "« Flowers mature in September to October » ; les fruits peuvent rester plusieurs mois sur la plante.")
F.cat("enwiki_canina_meiosis", "ploidy", W, "Rosa sect. Caninae", "méiose canina : 7 bivalents seulement, autres chromosomes en univalents ; souvent pentaploïde (x = 7)", quote="only seven bivalents are formed")
W = WP("fr", "Rosa canina")
F.flowering("frwiki_flowering", W, "Rosa canina, France", 5, 7, quote="Sa floraison a lieu de mai à juillet.")
F.e("frwiki_flower_diameter", "flower_diameter_cm", W, "Rosa canina, France", None, None, 4.0, 5.0, "cm", "range", None, "« de quatre à cinq centimètres de diamètre », cinq pétales blanc rosé.")
H = Src("Herklotz V., Zhang M., Nascimento T. et al. 2025. Bimodal centromeres in pentaploid dogroses shed light on their unique meiosis. Nature 643: 148-157. doi:10.1038/s41586-025-09171-z.",
        "https://doi.org/10.1038/s41586-025-09171-z", "primary", "abstract", "en")
F.cat("herklotz_canina_meiosis", "ploidy", H, "Rosa sect. Caninae, roses pentaploïdes", "2n = 5x = 35 : 14 chromosomes en bivalents (hérédité biparentale), 21 univalents transmis par la mère seule",
      quote="14 chromosomes form bivalents and are transmitted biparentally", note="Résumé PubMed (PMID 40533552) lu. Vaut pour toute la section Caninae (canina, rubiginosa, tomentosa, agrestis, micrantha, corymbifera, glauca, villosa), pas pour les autres sections.")
done(F)

# ---------------------------------------------------------------- R. arvensis
F = File("rosa_arvensis", hdr("Rosa arvensis Huds.", "rosier des champs", "Synstylae"))
src = IF("rosa-arvensis", "Rosa arvensis Huds.")
if_block(F, src, "if", "Rosa arvensis, Suisse", (6, 7), "Nanophanérophyte ; Liane", "2n=14", "3", "3w", "Forêts, lisières, haies / coll.-mont.", "Eur.", R="4")
F.e("if_height", "height_m", src, "Rosa arvensis, Suisse", "port rampant ou grimpant", None, None, 1.0, "m", "max_record", "Arbuste rampant ou grimpant, atteignant 1 m de haut", None)
F.cat("if_styles", "flower_structure", src, "Rosa arvensis, Suisse", "styles soudés en colonne (caractère de la section Synstylae) ; fleurs blanches", quote="Styles soudés en colonne")
pl_block(F, PL(4072, "Rosa arvensis", "en"), "pladias", "Rosa arvensis, République tchèque", h=(1, 1.5), fl=(6, 7), lf="nanophanerophyte", gf="woody liana",
         infl="corymbus", col="white", pol="insect-pollination, selfing", n2=None, EL="5", EF="5", repro="by seed/spores and vegetatively ; stolon", belt="lowlands, colline belt", origin="native")
W = WP("de", "Rosa arvensis")
S = "Rosa arvensis, Europe centrale"
F.cat("dewiki_habit", "growth_form", W, S, "arbuste couché, rampant sur plusieurs mètres ou grimpant ; rameaux au sol qui s'enracinent", quote="oft mehrere Meter weit kriechender oder ein kletternder Strauch")
F.e("dewiki_leaf_length", "leaf_length_cm", W, S, "feuille composée entière", None, 7.0, 10.0, "cm", "range", None, "Feuille imparipennée de 3-7 folioles (souvent 5 ou 7), folioles de 1-3 cm.")
F.flowering("dewiki_flowering", W, S, 6, 7, quote="Die Blütezeit reicht von Juni bis Juli.")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 2.5, 5.0, "cm", "range", None, "Fleurs parfumées, actinomorphes, à 5 pièces.")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa arvensis, Alpes", None, 1400.0, None, None, "m", "max_record", None, "« Im Alpenraum besiedelt sie Höhenlagen bis zu 1400 Metern ».")
W = WP("en", "Rosa arvensis")
F.e("enwiki_height", "height_m", W, "Rosa arvensis, aire native", "port sarmenteux (rambling)", None, 3.0, 3.7, "m", "range", None, "« between 3 and 3.7 m tall » (modèle convert de l'article) : diverge fortement d'Info Flora (≤ 1 m) : longueur des tiges grimpantes plutôt que hauteur d'un pied libre.")
F.e("enwiki_flower_diameter", "flower_diameter_cm", W, "Rosa arvensis, aire native", None, None, 4.0, 5.0, "cm", "range", None, "« white, 4 to 5 cm across ».")
F.flowering("enwiki_flowering_england", W, "Rosa arvensis, Angleterre", 7, 7, note="« July in England » (cité de Beales 1988 p. 208 dans l'article, non lu).")
F.flowering("enwiki_flowering_bulgaria", W, "Rosa arvensis, Bulgarie", 5, 6, note="« May–June in Bulgaria » (cité de Dimitrov 1973 dans l'article, non lu).")
W = WP("fr", "Rosa arvensis")
F.flowering("frwiki_flowering", W, "Rosa arvensis, France", 6, 8, note="« Période de floraison : juin-août ».")
F.e("frwiki_flushes", "flowering_flushes_per_year", W, "Rosa arvensis, France", None, 1.0, None, None, "-", "single", "à floraison non remontante", None)
done(F)

# ---------------------------------------------------------------- R. rubiginosa
F = File("rosa_rubiginosa", hdr("Rosa rubiginosa L.", "rosier rouillé, églantier odorant", "Caninae (sous-section Rubigineae)"))
src = IF("rosa-rubiginosa", "Rosa rubiginosa L.")
if_block(F, src, "if", "Rosa rubiginosa, Suisse", (6, 7), "Nanophanérophyte", "2n=35", "4", "2+", "Buissons, prés secs / coll.-mont.(-subalp.)", "Eurasiat.", R="4")
F.cat("if_flower_colour", "flower_colour", src, "Rosa rubiginosa, Suisse", "rose vif", quote="Pétales rose vif")
pl_block(F, PL(4085, "Rosa rubiginosa", "cs"), "pladias", "Rosa rubiginosa, République tchèque", h=(1.5, 2), fl=(6, 7), infl="corymbe" + TR, col="rose" + TR, pol="entomophilie, autogamie" + TR,
         n2=(35.0, "« Počet chromozomů (2n): 35 », ploïdie x = 5."), EL="7", EF="4", repro="uniquement par graines" + TR)
W = WP("de", "Rosa rubiginosa")
S = "Rosa rubiginosa, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 1.0, 3.0, "m", "range", None, "« Wuchshöhen von 1 bis 3, selten bis zu 5 Metern ».")
F.e("dewiki_height_max", "height_m", W, S, None, 5.0, None, None, "m", "max_record", None, "« selten bis zu 5 Metern ».")
F.flowering("dewiki_flowering", W, S, 6, 6, quote="Die Blütezeit liegt im Juni.")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 3.0, 5.0, "cm", "range", None, "Fleurs parfumées.")
F.e("dewiki_hip_length", "fruit_length_cm", W, S, None, None, 1.5, 2.0, "cm", "range", None, "Cynorrhodon globuleux à ovoïde, vert puis jaune puis écarlate à maturité.")
F.cat("dewiki_root", "root_architecture", W, S, "enracinement profond", quote="Die Wein-Rose wurzelt tief", note="Qualitatif, sans profondeur chiffrée.")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa rubiginosa, Alpes d'Allgäu (Tyrol)", None, 1400.0, None, None, "m", "max_record", None, "Dans les Alpes calcaires « kaum über 1200 Meter », 1400 m dans le Tyrol.")
W = WP("en", "Rosa rubiginosa")
S = "Rosa rubiginosa, aire native"
F.e("enwiki_height", "height_m", W, S, None, None, 2.0, 3.0, "m", "range", "a dense deciduous shrub 2-3 m high and across", None)
F.e("enwiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 1.8, 3.0, "cm", "range", None, "Diverge de dewiki (3-5 cm).")
F.e("enwiki_flowers_per_cluster", "flowers_per_cluster", W, S, None, None, 2.0, 7.0, "-", "range", "produced in clusters of 2–7 together", None)
F.e("enwiki_hip_diameter", "fruit_diameter_cm", W, S, None, None, 1.0, 2.0, "cm", "range", None, "« globose to oblong red hip 1–2 cm in diameter ».")
done(F)

# ---------------------------------------------------------------- R. spinosissima
F = File("rosa_spinosissima", hdr("Rosa spinosissima L. (syn. R. pimpinellifolia L.)", "rosier pimprenelle", "Pimpinellifoliae",
         "\n// Nom : WFO (2026-06) et GBIF acceptent R. spinosissima L. ; R. pimpinellifolia L. y est un synonyme (les Wikipédia en et fr gardent pimpinellifolia)."))
src = IF("rosa-spinosissima", "Rosa spinosissima L.")
S = "Rosa spinosissima, Suisse"
if_block(F, src, "if", S, (5, 5), "Nanophanérophyte ; Chamaephyte ligneux", "2n=28", "4", "2", "Rocailles et prés secs ; sols calcaires / coll.-subalp.", "Eurasiat.", R="4")
F.e("if_height", "height_m", src, S, None, None, 0.1, 0.8, "m", "range", "Haut. 10-80 cm.", None)
F.e("if_flower_diameter", "flower_diameter_cm", src, S, None, 4.0, None, None, "cm", "single", None, "« Fleurs blanches, gén. solitaires, rarement roses, diamètre env. 4 cm ».")
F.cat("if_fruit", "fruit_type", src, S, "cynorrhodon sphérique, noirâtre, glabre", quote="Fruit sphérique, noirâtre, glabre.")
pl_block(F, PL(4089, "Rosa spinosissima", "cs"), "pladias", "Rosa spinosissima, République tchèque", h=(0.5, 1), fl=(5, 6), infl="fleurs solitaires" + TR, col="blanche, blanc jaunâtre, rose" + TR,
         n2=(28.0, "« Počet chromozomů (2n): 28 », ploïdie x = 4."), EL="8", EF="4", repro="par graines et végétativement" + TR)
W = WP("de", "Rosa spinosissima")
S = "Rosa spinosissima, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 0.3, 1.8, "m", "range", None, "« Wuchshöhen von 30 bis 180 Zentimetern ».")
F.flowering("dewiki_flowering", W, S, 5, 6, quote="Die Blütezeit erstreckt sich von Mai bis Juni.")
F.cat("dewiki_clonal", "clonal_spread", W, S, "colonies par drageons et stolons souterrains de plusieurs mètres ; pionnière des dunes", quote="auf die viele Meter langen Wurzelausläufer zurückzuführen")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa spinosissima, Pyrénées et Alpes du Sud", None, 2000.0, None, None, "m", "max_record", None, "« bis in Höhenlagen von 2000 Metern ».")
W = WP("en", "Rosa spinosissima")
F.e("enwiki_height", "height_m", W, "Rosa pimpinellifolia, aire native", None, None, 0.2, 1.4, "m", "range", "usually from 20–140 cm high but sometimes up to 2 metres", None)
F.e("enwiki_flower_diameter", "flower_diameter_cm", W, "Rosa pimpinellifolia, aire native", None, None, 2.0, 4.0, "cm", "range", None, "Cinq pétales ; cynorrhodons globuleux pourpre foncé à noirs.")
done(F)

# ---------------------------------------------------------------- R. gallica
F = File("rosa_gallica", hdr("Rosa gallica L.", "rosier de France, rose de Provins", "Gallicanae"))
src = IF("rosa-gallica", "Rosa gallica L.")
S = "Rosa gallica, Suisse"
if_block(F, src, "if", S, (6, 6), "Nanophanérophyte", "2n=21,28", "3", "2+", "Haies, forêts claires de feuillus / coll.-mont.", "Eur. mérid.", n2_range=(21.0, 28.0), R="4")
F.e("if_height", "height_m", src, S, "formant des colonies", None, 0.2, 1.0, "m", "range", "Arbuste haut de 0,2-1 m, formant des colonies", None)
F.e("if_flower_diameter", "flower_diameter_cm", src, S, "fleurs gén. solitaires sur long pédoncule", None, 5.0, 7.0, "cm", "range", None, "« Fleurs roses ou pourpres, gén. solitaires sur long pédoncule, diamètre 5-7 cm ».")
pl_block(F, PL(4077, "Rosa gallica", "cs"), "pladias", "Rosa gallica, République tchèque", h=(0.3, 1), fl=(6, 7), infl="fleurs solitaires" + TR, col="rose" + TR,
         n2=(28.0, "« Počet chromozomů (2n): 28 », ploïdie x = 4."), EL="7", EF="4", repro="par graines et végétativement" + TR)
W = WP("de", "Rosa gallica")
S = "Rosa gallica, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, 1.0, None, None, "m", "single", None, "« Wuchshöhen von etwa 1 Meter ».")
F.cat("dewiki_clonal", "clonal_spread", W, S, "longs stolons souterrains", quote="Es werden weithin kriechende Ausläufer gebildet.")
F.flowering("dewiki_flowering", W, S, 6, 7, quote="Die Blütezeit reicht von Juni bis Juli.")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 4.0, 6.0, "cm", "range", None, "Fleurs parfumées.")
F.e("dewiki_hip_length", "fruit_length_cm", W, S, None, 1.5, None, None, "cm", "single", None, "« bei einer Länge von etwa 1,5 Zentimetern », brun rouge à maturité.")
W = WP("en", "Rosa gallica")
F.e("enwiki_hip_diameter", "fruit_diameter_cm", W, "Rosa gallica, aire native", None, None, 1.0, 1.3, "cm", "range", None, "« globose to ovoid, 10–13 mm diameter ».")
W = WP("fr", "Rosa gallica")
F.e("frwiki_flushes", "flowering_flushes_per_year", W, "Rosa gallica et groupe Gallica", None, 1.0, None, None, "-", "single", None, "« Tous les rosiers du groupe Gallica ont une floraison unique (non remontants) ».")
done(F)

# ---------------------------------------------------------------- R. tomentosa
F = File("rosa_tomentosa", hdr("Rosa tomentosa Sm.", "rosier tomenteux", "Caninae (sous-section Vestitae)"))
src = IF("rosa-tomentosa", "Rosa tomentosa Sm.")
if_block(F, src, "if", "Rosa tomentosa, Suisse", (6, 7), "Nanophanérophyte", "2n=35", "3", "2+", "Buissons, forêts de feuillus ; sols secs / coll.-mont.", "Eur.", R="4")
pl_block(F, PL(4090, "Rosa tomentosa", "cs"), "pladias", "Rosa tomentosa, République tchèque", h=(1, 2), fl=(6, 7), infl="corymbe" + TR, col="rose" + TR, EL="8", EF="4", repro="uniquement par graines" + TR)
W = WP("de", "Rosa tomentosa")
S = "Rosa tomentosa, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 1.0, 3.0, "m", "range", None, "Arbuste dressé à longues branches.")
F.flowering("dewiki_flowering_austria", W, "Rosa tomentosa, Autriche", 6, 7, quote="Die Blütezeit reicht in Österreich nur von Juni bis Juli.")
F.cat("dewiki_reproduction", "pollination_syndrome", W, S, "entomogamie, autogamie et formation de graines sans pollinisation", quote="Samenbildung ohne Bestäubung")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa tomentosa, Alpes d'Allgäu", None, 1400.0, None, None, "m", "max_record", None, "Rarement au-dessus de 1200 m dans les Alpes ; 1400 m au Grünten.")
W = WP("en", "Rosa tomentosa")
F.e("enwiki_height", "height_m", W, "Rosa tomentosa, aire native", None, 3.0, None, None, "m", "single", "It is a shrub growing to about 3 m.", None)
F.flowering("enwiki_flowering_british", W, "Rosa tomentosa, îles Britanniques", 6, 7, note="« typically flowers between June and July » ; en Bulgarie, mai.")
F.flowering("enwiki_flowering_bulgaria", W, "Rosa tomentosa, Bulgarie", 5, 5, note="« in Bulgaria, it flowers in May ».")
W = WP("fr", "Rosa tomentosa")
F.e("frwiki_flower_diameter", "flower_diameter_cm", W, "Rosa tomentosa, France", None, 4.0, None, None, "cm", "single", None, "« de 4 cm de diamètre », rose clair à blanc, juin-juillet.")
done(F)

# ---------------------------------------------------------------- R. agrestis
F = File("rosa_agrestis", hdr("Rosa agrestis Savi", "rosier des haies", "Caninae (sous-section Rubigineae)"))
src = IF("rosa-agrestis", "Rosa agrestis Savi")
if_block(F, src, "if", "Rosa agrestis, Suisse", (6, 7), "Nanophanérophyte", "2n=(35)42", "4", "2+", "Buissons, lisières / coll.-mont.", "Eur.", n2_range=(35.0, 42.0), R="4")
F.cat("if_flower_colour", "flower_colour", src, "Rosa agrestis, Suisse", "blanc rosé ou blanc", quote="Fleurs blanc rosé ou blanches.")
pl_block(F, PL(4071, "Rosa agrestis", "en"), "pladias", "Rosa agrestis, République tchèque", h=(1, 1.5), fl=(6, 7), lf="nanophanerophyte", gf="shrub", infl="corymbus", col="white",
         pol="insect-pollination, selfing", fruit="fleshy fruit – hip", n2=(42.0, "« Chromosome number (2n): 42 », « Ploidy level (x): 6 »."), EL="8", EF="3", repro="only by seed/spores", belt="lowlands, colline belt, submontane belt", origin="native")
W = WP("de", "Rosa agrestis")
F.e("dewiki_height", "height_m", W, "Rosa agrestis, Europe centrale", None, None, 2.0, None, "m", "max_record", None, "« Wuchshöhen von über 2 Metern » : classe « plus de 2 m », borne dans min.")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa agrestis, Alpes calcaires", None, 1200.0, None, None, "m", "max_record", None, "« kaum Höhenlagen von über 1200 Metern » ; 1100 m au Grünten.")
W = WP("es", "Rosa agrestis")
F.e("eswiki_height", "height_m", W, "Rosa agrestis, péninsule Ibérique", None, None, None, 3.0, "m", "max_record", None, "« hasta 3 m de altura », tiges dressées ou arquées.")
F.e("eswiki_hip_length", "fruit_length_cm", W, "Rosa agrestis, péninsule Ibérique", None, None, 1.0, 1.5, "cm", "range", "Fruto de 10-15 mm, oblongo-ovoideo, glabro, rojo.", None)
F.flowering("eswiki_flowering", W, "Rosa agrestis, péninsule Ibérique", 5, 6, quote="Florece de mayo a junio.")
W = WP("fr", "Rosa agrestis")
F.e("frwiki_flower_diameter", "flower_diameter_cm", W, "Rosa agrestis, France", None, None, 2.0, 4.0, "cm", "range", None, "Blanches à rose pâle ; cynorrhodons ovoïdes rouge-orangé.")
done(F)

# ---------------------------------------------------------------- R. sempervirens
F = File("rosa_sempervirens", hdr("Rosa sempervirens L.", "rosier toujours vert", "Synstylae",
         "\n// Absente d'Info Flora et de Pladias (méditerranéenne) : seules des Wikipédia ont été lues ; Flora iberica et Flora Europaea non accessibles (voir docs/fleurs/especes.md)."))
W = WP("en", "Rosa sempervirens")
S = "Rosa sempervirens, Méditerranée"
F.e("enwiki_height_bush", "height_m", W, S, "port buissonnant", None, None, 1.5, "m", "max_record", "a bushy shrub that can reach 1.5 meters high", None)
F.e("enwiki_height_climbing", "height_m", W, S, "formes grimpantes", None, None, 3.5, "m", "max_record", "Climbing forms can reach 3.5 m in height.", None)
F.cat("enwiki_leaf_habit", "leaf_habit", W, S, "persistant (feuilles coriaces gardées une grande partie de l'hiver)", quote="These relatively leathery, dark green leaves persist much of the winter.", note="L'article cite Flora Europaea (non lue) pour « evergreen shrub ».")
F.e("enwiki_altitude", "max_altitude_m", W, "Rosa sempervirens, Alpes-Maritimes", None, 700.0, None, None, "m", "max_record", None, "« up to 700 m in the Maritime Alps ».")
F.e("enwiki_hip_length", "fruit_length_cm", W, S, None, 1.0, None, None, "cm", "single", None, "« about 1 cm long », globuleux ou ovoïdes, rouge orangé.")
W = WP("fr", "Rosa sempervirens")
F.e("frwiki_flower_diameter", "flower_diameter_cm", W, S, "fleurs en corymbes peu fournis", None, 3.0, 5.0, "cm", "range", None, "Blanches, simples, légèrement odorantes (traduction de l'article anglais, même texte).")
W = WP("es", "Rosa sempervirens")
S = "Rosa sempervirens, péninsule Ibérique"
F.e("eswiki_height", "height_m", W, S, "tiges grimpantes ou rampantes", None, None, 5.0, "m", "max_record", "Arbusto espinoso de hasta 5 m de altura", "Diverge de l'article anglais (3,5 m).")
F.e("eswiki_flowers_per_cluster", "flowers_per_cluster", W, S, None, None, 1.0, 9.0, "-", "range", None, "« solitarias o en grupos de dos a nueve ».")
F.e("eswiki_petal_length", "petal_length_mm", W, S, None, None, 10.0, 30.0, "mm", "range", None, "« cinco pétalos blancos, de 10 a 30 mm ».")
F.cat("eswiki_phenology", "flowering_season", W, S, "floraison au printemps, fruits en automne", quote="Florece en primavera y fructifica en otoño.")
done(F)

# ---------------------------------------------------------------- R. micrantha
F = File("rosa_micrantha", hdr("Rosa micrantha Borrer ex Sm.", "rosier à petites fleurs", "Caninae (sous-section Rubigineae)"))
src = IF("rosa-micrantha", "Rosa micrantha Borrer ex Sm.")
if_block(F, src, "if", "Rosa micrantha, Suisse", (6, 6), "Nanophanérophyte", "2n=28,35,42", "4", "2", "Pinèdes, rocailles / coll.-mont.", "Eur., médit.", n2_range=(28.0, 42.0), R="4")
pl_block(F, PL(4082, "Rosa micrantha", "en"), "pladias", "Rosa micrantha, République tchèque", h=(1, 2.5), fl=(6, 7), infl="corymbus, flores solitarii", col="pink", pol="insect-pollination, selfing",
         n2=(35.0, "« Chromosome number (2n): 35 », « Ploidy level (x): 5 »."), EL="8", EF="3", repro="by seed/spores and vegetatively ; stolon", belt="lowlands, colline belt", origin="native")
W = WP("en", "Rosa micrantha")
F.cat("enwiki_ploidy", "ploidy", W, "Rosa micrantha", "hexaploïde à reproduction pleinement sexuée (contrairement aux Caninae pentaploïdes)", quote="has been found to be hexaploid with fully sexual reproduction", note="Source primaire citée par l'article, non lue. Diverge de Pladias (2n = 35).")
W = WP("es", "Rosa micrantha")
S = "Rosa micrantha, péninsule Ibérique"
F.e("eswiki_height", "height_m", W, S, None, None, None, 1.5, "m", "max_record", None, "« de hasta 1,5 m de altura », rameaux arqués retombants.")
F.e("eswiki_flower_diameter", "flower_diameter_cm", W, S, None, None, None, 3.0, "cm", "max_record", None, "« de hasta 3 cm de diámetro ».")
F.e("eswiki_flowers_per_cluster", "flowers_per_cluster", W, S, "inflorescences en ombelle", None, 2.0, 4.0, "-", "range", None, "« generalmente en grupos de 2-4 ».")
F.e("eswiki_petal_length", "petal_length_mm", W, S, None, None, 10.0, 15.0, "mm", "range", None, "« Pétalos de 1-1,5 cm de largo ».")
F.e("eswiki_hip_length", "fruit_length_cm", W, S, None, None, 1.0, 2.0, "cm", "range", None, "Fruit ovale ou sphérique, rouge écarlate.")
W = WP("fr", "Rosa micrantha")
F.e("frwiki_flower_diameter", "flower_diameter_cm", W, "Rosa micrantha, France", None, None, 1.0, 4.0, "cm", "range", None, "Isolées ou groupées par 4, écloses en juin ; les cynorrhodons perdent vite leurs sépales.")
done(F)

# ---------------------------------------------------------------- R. pendulina
F = File("rosa_pendulina", hdr("Rosa pendulina L.", "rosier des Alpes", "Cinnamomeae"))
src = IF("rosa-pendulina", "Rosa pendulina L.")
S = "Rosa pendulina, Suisse"
if_block(F, src, "if", S, (6, 7), "Nanophanérophyte", "2n=28", "3", "3+", "Mégaphorbiées, forêts de montagnes, rocailles / mont.-subalp.(-alp.)", "Eur. centr. et mérid.", R="4")
F.e("if_height", "height_m", src, S, None, None, 0.5, 2.0, "m", "range", "Haut. 0,5-2 m.", None)
F.e("if_flower_diameter", "flower_diameter_cm", src, S, None, 4.0, None, None, "cm", "single", None, "« Fleurs rouge carmin vif, parfois roses, diamètre env. 4 cm ».")
F.cat("if_fruit", "fruit_type", src, S, "cynorrhodon ovoïde, rouge et penché à maturité", quote="Fruit ovoïde, rétréci dans le haut, rouge et penché à maturité")
pl_block(F, PL(4084, "Rosa pendulina", "cs"), "pladias", "Rosa pendulina, République tchèque", h=(1, 2), fl=(5, 7), infl="fleurs solitaires" + TR, col="rose, rouge violacé" + TR,
         n2=(28.0, "« Počet chromozomů (2n): 28 », ploïdie x = 4."), EL="6x", EF="6", repro="par graines et végétativement" + TR)
W = WP("de", "Rosa pendulina")
S = "Rosa pendulina, Alpes"
F.e("dewiki_hip_length", "fruit_length_cm", W, S, "fruit pendant", None, None, 2.5, "cm", "max_record", None, "« bei einer Länge von bis zu 2,5 Zentimeter », ovoïde à oblong en bouteille, rouge orangé.")
F.flowering("dewiki_flowering", W, S, 5, 7, quote="Die Blütezeit reicht von Mai bis Juli.")
F.e("dewiki_altitude_record", "max_altitude_m", W, "Rosa pendulina, Alpes d'Allgäu", None, 2175.0, None, None, "m", "max_record", None, "Observée au sommet du Laufbacher Eck à 2175 m ; « bis in Höhenlagen von etwa 2000 Metern » en général.")
W = WP("en", "Rosa pendulina")
F.e("enwiki_height", "height_m", W, "Rosa pendulina, aire native", "arbuste grimpant ou sarmenteux", None, 0.5, 2.0, "m", "range", None, "« between 0.5 and 2 m, rarely 3 m tall » ; peu d'aiguillons dans le haut.")
W = WP("fr", "Rosa pendulina")
F.flowering("frwiki_flowering", W, "Rosa pendulina, France", 6, 8, note="« Floraison : de juin à août ».")
F.e("frwiki_altitude", "max_altitude_m", W, "Rosa pendulina, France", "de 500 à 2600 m", None, 500.0, 2600.0, "m", "range", None, "« Altitude : entre 500 et 2600 m » (plage altitudinale ; la borne haute est le maximum).")
done(F)

# ---------------------------------------------------------------- R. glauca
F = File("rosa_glauca", hdr("Rosa glauca Pourr. (syn. R. ferruginea Vill. ex Loisel.)", "rosier glauque, rosier à feuilles rouges", "Caninae (sous-section Rubrifoliae)"))
src = IF("rosa-glauca", "Rosa glauca Pourr.")
S = "Rosa glauca, Suisse"
if_block(F, src, "if", S, (6, 7), "Nanophanérophyte", "2n=28", None, None, "Buissons, amas de pierres / (coll.-)mont.-subalp.", "Eur. centr. et mérid.")
F.e("if_height", "height_m", src, S, None, None, 1.0, 3.0, "m", "range", "Haut. 1-3 m.", None)
F.e("if_flower_diameter", "flower_diameter_cm", src, S, "fleurs gén. par 3", None, 2.0, 4.0, "cm", "range", None, "« Fleurs gén. par 3, rose vif, diamètre 2-4 cm ».")
F.cat("if_leaf_colour", "leaf_colour", src, S, "folioles glauques ou lavées de pourpre ; rameaux pourpres", quote="Folioles ovales-lancéolées, glauques ou lavées de pourpre", note="Trait de rendu (feuillage coloré) : génome `pigments` / `bark`.")
pl_block(F, PL(4078, "Rosa glauca", "en"), "pladias", "Rosa glauca, République tchèque (néophyte)", h=(1.5, 2.5), fl=(5, 7), lf="nanophanerophyte", gf="shrub", infl="flores solitarii", col="red-violet",
         pol="insect-pollination, selfing", repro="only by seed/spores", origin="neophyte")
W = WP("de", "Rosa glauca")
S = "Rosa glauca, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 1.0, 2.5, "m", "range", None, "« 1 bis 2,5, selten bis zu 3 Metern ».")
F.flowering("dewiki_flowering", W, S, 6, 7, quote="Die Blütezeit reicht von Juni bis Juli.")
F.e("dewiki_flowers_per_cluster", "flowers_per_cluster", W, S, None, None, 1.0, 5.0, "-", "range", None, "« Wenige (ein bis fünf) Blüten ».")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 3.0, 3.5, "cm", "range", None, None)
F.e("dewiki_hip_diameter", "fruit_diameter_cm", W, S, None, 1.5, None, None, "cm", "single", None, "Orange à écarlate, globuleux à aplati.")
F.e("dewiki_light", "light_indicator", W, S, "Ellenberg, cité par l'article (source non lue)", 8.0, None, None, "Ellenberg L (1-9)", "single", None, "« Lichtzahl L8 = Halblicht- bis Volllichtpflanze ».")
W = WP("en", "Rosa glauca")
F.e("enwiki_flower_diameter", "flower_diameter_cm", W, "Rosa glauca, aire native", "en grappes de 2 à 5", None, 2.5, 4.0, "cm", "range", None, None)
F.e("enwiki_hip_diameter", "fruit_diameter_cm", W, "Rosa glauca, aire native", None, None, 1.0, 1.5, "cm", "range", None, "« dark red globose hip 10–15 mm in diameter ».")
done(F)

# ---------------------------------------------------------------- R. villosa
F = File("rosa_villosa", hdr("Rosa villosa L. (syn. R. pomifera Herrm.)", "rosier velu, rosier pomme", "Caninae (sous-section Vestitae)",
         "\n// Nom : WFO accepte R. villosa L. ; GBIF rattache le binôme à un autre auteur (Nyár. Ciocârlan) : ambiguïté à trancher (docs/fleurs/especes.md). R. mollis Sm. est distinct."))
src = IF("rosa-villosa", "Rosa villosa L.")
if_block(F, src, "if", "Rosa villosa, Suisse", (6, 6), "Nanophanérophyte", "2n=28", "3", "1+", "Pentes rocheuses, fentes de rochers / mont.-subalp.", "Eur. centr. et mérid.", R="4")
pl_block(F, PL(4091, "Rosa villosa", "cs"), "pladias", "Rosa villosa, République tchèque", h=(1, 2), fl=(6, 7), infl="corymbe" + TR, col="rose" + TR, EL="7", EF="4", repro="par graines et végétativement" + TR)
W = WP("de", "Rosa villosa")
S = "Rosa villosa, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 1.5, 2.0, "m", "range", None, "Arbuste dense, souvent à stolons souterrains.")
F.cat("dewiki_clonal", "clonal_spread", W, S, "stolons souterrains fréquents", quote="oft unterirdische Ausläufer bildet")
F.flowering("dewiki_flowering", W, S, 6, 7, quote="Die Blütezeit liegt im Juni und Juli.")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, None, 5.0, "cm", "max_record", None, "« Durchmesser bis zu 5 Zentimetern ».")
F.e("dewiki_hip_length", "fruit_length_cm", W, S, None, None, None, 2.5, "cm", "max_record", None, "Globuleux-ovoïde, rouge vif, à soies molles ; comestible (« Apfel-Rose »).")
W = WP("fr", "Rosa villosa")
F.e("frwiki_flower_diameter", "flower_diameter_cm", W, "Rosa villosa, France", None, None, 4.0, 5.0, "cm", "range", None, "Roses à centre clair, juin-juillet.")
F.e("frwiki_hip_diameter", "fruit_diameter_cm", W, "Rosa villosa, France", None, 2.5, None, None, "cm", "single", None, "Rouges à maturité, à poils glanduleux, sépales dressés.")
done(F)

# ---------------------------------------------------------------- R. corymbifera
F = File("rosa_corymbifera", hdr("Rosa corymbifera Borkh. (syn. R. dumetorum Thuill.)", "rosier des buissons", "Caninae",
         "\n// Souvent inclus dans R. canina s.l. par les flores ; Pladias ne le distingue pas (aucune fiche)."))
src = IF("rosa-corymbifera", "Rosa corymbifera Borkh.")
if_block(F, src, "if", "Rosa corymbifera, Suisse", (6, 6), "Nanophanérophyte", "2n=35", "3", "2+", "Lisières, buissons, amas de pierres / coll.-mont.(-subalp.)", "Eur.", R="4")
F.cat("if_leaf", "leaf_indument", src, "Rosa corymbifera, Suisse", "folioles pubescentes dessous (différence avec R. canina)", quote="Folioles pubescentes dessous , au moins sur la nervure médiane")
W = WP("de", "Rosa corymbifera")
S = "Rosa corymbifera, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 2.0, 3.0, "m", "range", None, "Arbuste caduc large.")
F.flowering("dewiki_flowering", W, S, 6, 6, quote="Die Blütezeit liegt im Juni.")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, None, 4.0, 5.0, "cm", "range", None, "« Die zwittrigen Blüten sind 4 bis 5 Zentimetern » (le mot Durchmesser manque dans la phrase).")
F.e("dewiki_hip_length", "fruit_length_cm", W, S, None, None, 1.5, 2.0, "cm", "range", None, "Orange-rouge à maturité, ovoïde ou globuleux.")
F.e("dewiki_2n", "chromosome_number_2n", W, S, None, 35.0, None, None, "-", "single", None, "« Die Chromosomenzahl beträgt 2n = 35 ».")
F.cat("dewiki_reproduction", "pollination_syndrome", W, S, "entomogamie, autogamie, graines sans pollinisation", quote="es erfolgt Samenbildung ohne Bestäubung")
done(F)

# ---------------------------------------------------------------- R. majalis
F = File("rosa_majalis", hdr("Rosa majalis Herrm. (syn. R. cinnamomea L. p.p.)", "rosier de mai, rosier cannelle", "Cinnamomeae",
         "\n// Nom : WFO (2026-06) place R. majalis sous R. cinnamomea L. ; Info Flora, Pladias et GBIF acceptent R. majalis : à trancher."))
src = IF("rosa-majalis", "Rosa majalis Herrm.")
S = "Rosa majalis, Suisse"
if_block(F, src, "if", S, (5, 7), "Nanophanérophyte", "2n=14", "3", "2+", "Buissons, rocailles, vires rocheuses / coll.-mont.(-subalp.)", "Eurosib.", R="3")
F.e("if_height", "height_m", src, S, None, None, 1.0, 1.5, "m", "range", "Arbuste haut de 100-150(-200) cm.", "Jusqu'à 2 m.")
F.e("if_flower_diameter", "flower_diameter_cm", src, S, "fleurs gén. solitaires", None, 3.0, 4.0, "cm", "range", None, "« Fleurs gén. solitaires, rose vif, diamètre 3-4 cm ».")
pl_block(F, PL(4080, "Rosa majalis", "en"), "pladias", "Rosa majalis, République tchèque", h=(1, 1.5), fl=(6, 6), lf="nanophanerophyte", gf="shrub", infl="flores solitarii", col="pink",
         pol="insect-pollination", EL="7", EF="5", repro="by seed/spores and vegetatively ; stolon", belt="lowlands, colline belt, submontane belt", origin="native")
W = WP("de", "Rosa majalis")
S = "Rosa majalis, Europe centrale"
F.cat("dewiki_clonal", "clonal_spread", W, S, "peuplements denses en colonies par stolons souterrains", quote="Mittels unterirdischer Ausläufer bildet die Art dichte, kolonienartige Bestände aus.")
F.e("dewiki_flower_diameter", "flower_diameter_cm", W, S, None, 5.0, None, None, "cm", "single", "Der Blütendurchmesser beträgt etwa 5 Zentimeter.", None)
F.flowering("dewiki_flowering", W, S, 5, 5, note="« relativ früh – meist im Mai » (floraison précoce pour une rose sauvage).")
F.e("dewiki_hip_diameter", "fruit_diameter_cm", W, S, None, None, 1.0, 1.5, "cm", "range", None, "Globuleux à piriforme.")
F.e("dewiki_2n", "chromosome_number_2n", W, S, "diploïde ; triploïdes (3n = 21) aussi signalés", 14.0, None, None, "-", "single", None, None)
F.cat("dewiki_self_incompatibility", "pollination_syndrome", W, S, "entomogamie (pollen sans nectar) ; auto-incompatibilité gamétophytique (GSI)", quote="Sie bietet keinen Nektar an", note="Bourdons et abeilles à langue courte, syrphes, coléoptères.")
F.e("dewiki_altitude", "max_altitude_m", W, "Rosa majalis, Alpes d'Allgäu", None, 1180.0, None, None, "m", "max_record", None, "Au-dessus de Pfronten.")
W = WP("fr", "Rosa majalis")
F.e("frwiki_height", "height_m", W, "Rosa majalis, France", None, None, 1.5, 2.0, "m", "range", None, "Arbrisseau drageonnant à tiges grêles.")
done(F)

for k, v in counts.items():
    print(k, v)
print("TOTAL", sum(counts.values()))
