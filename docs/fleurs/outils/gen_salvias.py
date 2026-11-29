import sys
from gen_blocks import *

OUT = sys.argv[1]
TR = " (traduit du tchèque par nous)"
counts = {}


def hdr(latin, fr, form, extra=""):
    return f"""// Jeu de référence {latin} ({fr}). Lamiaceae, Salvia ; forme de croissance : {form}. Arc « fleurs, arbustes » (docs/fleurs/conception.md, docs/fleurs/especes.md).
// Format : data/validation/FORMAT.md. Pas encore de génome data/species/ : fichier vérifié par `dendro-validate --check` seulement.
// Dates de floraison : mois publiés convertis en jours de l'année (1-based, année non bissextile) par nous.
// Hauteurs : hauteur de la tige florifère (hampe) chez les herbacées, du pied entier chez les ligneux.
// Observables nouveaux (signalés dans FORMAT.md) : life_form_raunkiaer, growth_form, life_cycle, phyllotaxis, inflorescence_type, flower_colour,
// pollination_syndrome, fruit_type, chromosome_number_2n, corolla_length_mm, nutlet_length_mm, inflorescence_length_cm, shoot_cyclicity,
// elevation_belt, flowering_flushes_per_year, leaf_habit, staminal_lever.{extra}"""


def done(F):
    counts[F.subject] = F.write(f"{OUT}/{F.subject}.ron")


ZYG = "zygomorphic"
VERT = "pseudospica e verticillastris composita"

# ---------------------------------------------------------------- S. pratensis
F = File("salvia_pratensis", hdr("Salvia pratensis L.", "sauge des prés", "hémicryptophyte vivace"))
src = IF("salvia-pratensis", "Salvia pratensis L.")
S = "Salvia pratensis, Suisse"
if_block(F, src, "if", S, (5, 8), "Hémicryptophyte vivace", "2n=18", "4", "2", "Prairies sèches, talus, bords des champs / coll.-mont.(-subalp.)", "Origine : Médit.", R="4")
F.e("if_height", "height_m", src, S, "tige florifère", None, 0.3, 0.6, "m", "range", "Haut. 30-60 cm.", None)
F.e("if_corolla", "corolla_length_mm", src, S, None, None, 20.0, 25.0, "mm", "range", None, "« Corolle longue de 2-2,5 cm, bleu violacé, rarement rose, à lèvre sup. haute, courbée en faucille ».")
F.cat("if_stamens", "staminal_lever", src, S, "2 étamines (genre entier) ; style saillant à stigmate fourchu", quote="Etamines 2 (chez toutes les espèces de Salvia ).")
pl_block(F, PL(4293, "Salvia pratensis", "en"), "pladias", "Salvia pratensis, République tchèque", h=(0.2, 0.8), fl=(5, 7), lf="hemicryptophyte", gf="polycarpic perennial non-clonal herb",
         phyl="opposite, rosulate", infl=VERT, col="white, pink, violet", pol="insect-pollination, selfing", fruit="dry fruit", n2=(18.0, "« Chromosome number (2n): 18 », x = 2."),
         EL="7", EF="3", repro="mostly by seed/spores, rarely vegetatively ; rhizome-like pleiocorm", shoot="monocyclic shoots prevailing", belt="lowlands, colline belt (submontane belt)", origin="native")
W = WP("de", "Salvia pratensis")
S = "Salvia pratensis, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 0.3, 0.5, "m", "range", None, "« meist 30 bis 50 (20 bis 60) Zentimetern ».")
F.e("dewiki_taproot", "root_depth_m", W, S, "racine pivotante ligneuse", None, 0.5, 0.8, "m", "range", None, "« bis 50, selten bis zu 80 Zentimeter lang ».")
F.e("dewiki_taproot_deep", "root_depth_m", W, S, "même article, autre section", None, 1.0, None, "m", "max_record", None, "« Die Pfahlwurzel reicht bis über 1 Meter tief » : contredit l'entrée précédente du même article ; la divergence est gardée.")
F.e("dewiki_verticillasters", "verticillasters_per_inflorescence", W, S, None, None, 6.0, 12.0, "-", "range", None, "« Sechs bis zwölf Scheinquirle » en épi lâche.")
F.e("dewiki_inflorescence_length", "inflorescence_length_cm", W, S, None, None, 10.0, 30.0, "cm", "range", None, "Inflorescence parfois ramifiée.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, "4 nucules par fleur", 2.0, None, None, "mm", "single", None, "Nucules ovoïdes, lisses, brun noir.")
F.flowering("dewiki_flowering", W, S, 5, 8, note="« von Ende Mai bis in den August » : la borne basse est fin mai (≈ DOY 141), nous gardons le mois entier.")
F.cat("dewiki_lever", "staminal_lever", W, S, "levier staminal (« Schlagbaummechanismus ») actionné surtout par les bourdons ; fleurs femelles à étamines réduites ; autopollinisation notable",
      quote="der Hebelmechanismus kann nur von Hummeln, seltener von anderen Bienen, betätigt werden")
F.e("dewiki_altitude", "max_altitude_m", W, "Salvia pratensis, Puschlav (Grisons)", None, 1920.0, None, None, "m", "max_record", None, "Le plus souvent jusqu'à 1600 m ; 1710 m dans l'Allgäu ; 1920 m dans le Puschlav.")
W = WP("en", "Salvia pratensis")
F.e("enwiki_flowers_per_cluster", "flowers_per_cluster", W, "Salvia pratensis, aire native", "fleurs par verticille", None, 4.0, 6.0, "-", "range", "four to six flowers in each verticil forming a lax spike", None)
F.e("enwiki_leaf_length", "leaf_length_cm", W, "Salvia pratensis, aire native", "feuilles basales", None, None, 15.0, "cm", "max_record", None, "« up to 15 cm long », plus petites vers le haut ; opposées.")
W = WP("fr", "Salvia pratensis")
F.e("frwiki_corolla", "corolla_length_mm", W, "Salvia pratensis, France", None, None, 20.0, 30.0, "mm", "range", None, "Corolle zygomorphe bilabiée, bleu foncé-violet.")
F.flowering("frwiki_flowering", W, "Salvia pratensis, France", 6, 8, note="« Période de floraison : juin-août ».")
done(F)

# ---------------------------------------------------------------- S. officinalis
F = File("salvia_officinalis", hdr("Salvia officinalis L.", "sauge officinale", "chaméphyte (sous-arbrisseau)"))
src = IF("salvia-officinalis", "Salvia officinalis L.")
S = "Salvia officinalis, Suisse (subspontanée)"
if_block(F, src, "if", S, (5, 7), "Chamaephyte ligneux", "2n=14", "4", "1+", "Prés secs, rocailles, parfois subspontané / coll.", "Eur. mérid.", R="4")
F.e("if_height", "height_m", src, S, None, None, 0.5, 1.0, "m", "range", "Haut. 50-100 cm.", None)
F.cat("if_woody_base", "growth_form", src, S, "tige ligneuse à la base (seule Salvia suisse dans ce cas)", quote="Tige ligneuse à la base (seul. chez cette espèce de S. ).")
F.e("if_flowers_per_cluster", "flowers_per_cluster", src, S, "fleurs par pseudoverticille", None, 2.0, 10.0, "-", "range", None, "« Fleurs par 2-10, en pseudoverticilles espacés ».")
F.e("if_corolla", "corolla_length_mm", src, S, None, None, 17.0, 25.0, "mm", "range", None, "« Corolle bleu violacé, longue de 1,7-2,5 cm ».")
F.e("if_leaf_length", "leaf_length_cm", src, S, "limbe", None, 2.0, 7.0, "cm", "range", None, "Limbe long de 2-7 cm et large de 0,5-2 cm.")
pl_block(F, PL(4292, "Salvia officinalis", "cs"), "pladias", "Salvia officinalis, République tchèque (cultivée)", h=(0.2, 0.7), fl=(5, 7), lf="chaméphyte" + TR, gf="sous-arbrisseau (keříček)" + TR,
         infl="pseudo-épi de verticillastres" + TR, col="blanche, violette" + TR, pol="entomophilie" + TR, fruit="fruit sec" + TR)
W = WP("de", "Salvia officinalis")
S = "Salvia officinalis, Europe centrale"
F.e("dewiki_height", "height_m", W, S, "Halbstrauch", None, None, 0.8, "m", "max_record", "erreicht Wuchshöhen von bis zu 80 Zentimetern", None)
F.flowering("dewiki_flowering", W, S, 5, 7, quote="Die Blütezeit reicht in Mitteleuropa von Mai bis Juli.")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 20.0, 30.0, "mm", "range", None, "Violettes, rarement roses ou blanches.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, None, 2.0, 3.0, "mm", "range", None, "Quatre nucules noires.")
F.e("dewiki_altitude", "max_altitude_m", W, "Salvia officinalis, Grenade (Espagne)", None, 2000.0, None, None, "m", "max_record", None, "« bis etwa 2000 Meter Meereshöhe ».")
W = WP("it", "Salvia officinalis")
F.cat("itwiki_life_form", "life_form_raunkiaer", W, "Salvia officinalis, Italie", "chaméphyte suffrutescent (Ch suffr) : bourgeons d'hiver à 2-30 cm, pousses herbacées qui sèchent chaque année",
      quote="normalmente le porzioni erbacee seccano annualmente", note="Définition de Pignatti reprise par l'article (source non lue).")
F.flowering("itwiki_flowering", W, "Salvia officinalis, Italie", 3, 5, note="« Fioritura: da marzo a maggio (luglio) » : jusqu'à juillet parfois.")
W = WP("en", "Salvia officinalis")
F.cat("enwiki_leaf_habit", "leaf_habit", W, "Salvia officinalis", "sous-arbrisseau persistant à tiges ligneuses", quote="is a perennial, evergreen subshrub, with woody stems", note="Port d'environ 2 ft (0,6 m) de haut et de large pour le type « Old World ».")
done(F)

# ---------------------------------------------------------------- S. sclarea
F = File("salvia_sclarea", hdr("Salvia sclarea L.", "sauge sclarée, orvale", "hémicryptophyte bisannuelle (monocarpique)"))
src = IF("salvia-sclarea", "Salvia sclarea L.")
S = "Salvia sclarea, Suisse"
if_block(F, src, "if", S, (6, 7), "Hémicryptophyte monocarpique", "2n=22", "4", "1", "Vignes, chemins, décombres / coll.", "Médit.", R="3")
F.e("if_height", "height_m", src, S, None, None, 0.4, 0.8, "m", "range", "Haut. 40-80 cm.", None)
F.e("if_flowers_per_cluster", "flowers_per_cluster", src, S, "fleurs par pseudoverticille", None, 4.0, 6.0, "-", "range", None, "Bractées 3-4 fois plus longues que le calice, lavées de violet rose (trait visuel majeur).")
F.e("if_corolla", "corolla_length_mm", src, S, None, None, 20.0, 30.0, "mm", "range", None, "Lèvre supérieure lilas à rose, lèvre inférieure jaune blanchâtre.")
F.e("if_leaf_length", "leaf_length_cm", src, S, "limbe des feuilles de la rosette", None, None, 15.0, "cm", "max_record", None, "« limbe atteignant 15 cm de long ».")
pl_block(F, PL(4295, "Salvia sclarea", "en"), "pladias", "Salvia sclarea, République tchèque (néophyte)", h=(0.3, 1.4), fl=(6, 7), lf="hemicryptophyte", phyl="opposite, rosulate", infl=VERT,
         col="white, pink, violet", fruit="dry fruit", origin="neophyte")
W = WP("de", "Salvia sclarea")
S = "Salvia sclarea, Europe"
F.cat("dewiki_life_cycle", "life_cycle", W, S, "bisannuelle à vivace, sempervirente, à racine pivotante (pléiocorme)", quote="eine immergrüne zweijährige bis ausdauernde krautige Pflanze")
F.e("dewiki_height", "height_m", W, S, None, None, 0.5, 1.1, "m", "range", None, "Jusqu'à 2 m pour les formes cultivées actuelles.")
F.e("dewiki_inflorescence_length", "inflorescence_length_cm", W, S, None, None, 15.0, 40.0, "cm", "range", None, "Verticillastres de 4-6 fleurs, inflorescence souvent ramifiée en panicule.")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 20.0, 28.0, "mm", "range", None, "Bleu clair, rose ou lilas.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, 2.0, None, None, "mm", "single", None, "Nucules ovoïdes, mucilagineuses mouillées.")
F.e("dewiki_taproot_y1", "root_depth_m", W, "Salvia sclarea, culture", "première année", None, 0.9, 1.2, "m", "range", None, "« im ersten Jahr 90–120 cm ».")
F.e("dewiki_taproot_y2", "root_depth_m", W, "Salvia sclarea, culture", "deuxième année", None, 1.3, 1.5, "m", "range", None, "« im zweiten Jahr 130–150 cm ».")
F.cat("dewiki_pollination", "staminal_lever", W, S, "levier « Schlagbaum » ; fleur protandre ; pollinisateurs efficaces : xylocopes ; autocompatible, environ moitié des graines par autofécondation",
      quote="Große Holzbienen als wirksame Bestäuber", note="Observation de Kugler (1972, Dalmatie) rapportée par l'article.")
F.e("dewiki_altitude", "max_altitude_m", W, S, None, 2000.0, None, None, "m", "max_record", None, "Jusqu'à 2000 m ; en Valais à peine au-dessus de 900 m.")
W = WP("fr", "Salvia sclarea")
F.e("frwiki_height", "height_m", W, "Salvia sclarea, nature", None, None, 0.4, 1.0, "m", "range", None, "« de 40-100 cm de hauteur dans la nature mais pouvant atteindre 1,60 m en culture ».")
F.flowering("frwiki_flowering", W, "Salvia sclarea, France", 6, 6, quote="La floraison se fait en juin.")
W = WP("it", "Salvia sclarea")
F.cat("itwiki_life_form", "life_form_raunkiaer", W, "Salvia sclarea, Italie", "hémicryptophyte bisannuelle (H bienn)", quote="La forma biologica è emicriptofita bienne (H bienn)")
done(F)

# ---------------------------------------------------------------- S. glutinosa
F = File("salvia_glutinosa", hdr("Salvia glutinosa L.", "sauge glutineuse", "hémicryptophyte vivace (ombre)"))
src = IF("salvia-glutinosa", "Salvia glutinosa L.")
S = "Salvia glutinosa, Suisse"
if_block(F, src, "if", S, (7, 9), "Hémicryptophyte vivace", "2n=16", "2", "3+", "Forêts, buissons, mégaphorbiées / (coll.-)mont.(-subalp.)", "Eurasiat.", R="4")
F.e("if_height", "height_m", src, S, None, None, 0.4, 1.0, "m", "range", "Haut. 40-100 cm.", None)
F.e("if_corolla", "corolla_length_mm", src, S, None, None, 30.0, 45.0, "mm", "range", None, "« Corolle longue de 3-4,5 cm, jaune, à lèvre sup. grande, courbée en faucille ».")
pl_block(F, PL(4290, "Salvia glutinosa", "en"), "pladias", "Salvia glutinosa, République tchèque", h=(0.5, 1), fl=(6, 8), lf="hemicryptophyte", gf="polycarpic perennial non-clonal herb",
         phyl="opposite", infl=VERT, col="yellow", pol="insect-pollination", fruit="dry fruit", n2=(16.0, "« Chromosome number (2n): 16 (32) »."), EL="4", EF="6",
         repro="only by seed/spores ; pleiocorm", shoot="monocyclic shoots prevailing", belt="submontane belt, montane belt (colline belt)", origin="native")
W = WP("de", "Salvia glutinosa")
S = "Salvia glutinosa, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 0.4, 0.8, "m", "range", None, "« 40 bis 80, selten bis zu 120 Zentimetern ».")
F.flowering("dewiki_flowering", W, S, 7, 9, quote="Die Blütezeit erstreckt sich im Hochsommer von Juli bis September.")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 30.0, 45.0, "mm", "range", None, "Jaune vif ponctuée ou striée de brun rouge.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, None, 3.5, 3.8, "mm", "range", None, "Diaspores : calices collants avec les nucules.")
F.cat("dewiki_lever", "staminal_lever", W, S, "levier staminal ; fleur protandre ; bourdons à langue moyenne ou longue efficaces ; abeilles Hylaeus voleuses de nectar", quote="Durch den „Schlagbaum“-Mechanismus und die Vormännlichkeit")
F.e("dewiki_altitude", "max_altitude_m", W, "Salvia glutinosa, Alpes", None, 1700.0, None, None, "m", "max_record", None, "Allgäu (Rotwand) et Val Müstair 1700 m.")
W = WP("en", "Salvia glutinosa")
F.e("enwiki_height", "height_m", W, "Salvia glutinosa, Italie", None, None, 0.4, 0.6, "m", "range", None, "« approximately 40-60 cm tall », cité de Pignatti 1982 (Flora d'Italia, non lue).")
F.e("enwiki_altitude", "max_altitude_m", W, "Salvia glutinosa, aire native", "de 100 à 1600 m", None, 100.0, 1600.0, "m", "range", None, "Bois caducifoliés et mixtes, ombre et mi-ombre, sols calcaires.")
done(F)

# ---------------------------------------------------------------- S. verbenaca
F = File("salvia_verbenaca", hdr("Salvia verbenaca L.", "sauge fausse-verveine", "hémicryptophyte vivace"))
src = IF("salvia-verbenaca", "Salvia verbenaca L.")
S = "Salvia verbenaca, Suisse"
if_block(F, src, "if", S, (5, 8), "Hémicryptophyte vivace", "2n=42", "4", "1+", "Prés secs, décombres ; thermophile ; rarem. adventice / coll.", "Médit.", R="3")
F.e("if_height", "height_m", src, S, None, None, 0.2, 0.6, "m", "range", "Haut. 20-60 cm.", None)
F.e("if_flowers_per_cluster", "flowers_per_cluster", src, S, "fleurs par pseudoverticille", None, 6.0, 10.0, "-", "range", "Pseudoverticilles à 6-10 fleurs.", None)
F.e("if_corolla", "corolla_length_mm", src, S, None, None, 6.0, 10.0, "mm", "range", None, "« Corolle lilas ou violet clair, parfois bleu clair ou blanche, longue de 6-10(-15) mm ».")
pl_block(F, PL(4298, "Salvia verbenaca", "cs"), "pladias", "Salvia verbenaca, République tchèque", h=(0.1, 0.7), fl=(5, 7), lf="hémicryptophyte" + TR, infl="pseudo-épi de verticillastres" + TR, col="violette, bleue" + TR, fruit="fruit sec" + TR)
W = WP("de", "Salvia verbenaca")
S = "Salvia verbenaca, Europe"
F.e("dewiki_height", "height_m", W, S, None, None, 0.1, 0.8, "m", "range", None, "Rosette basale de feuilles lobées.")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 6.0, 15.0, "mm", "range", None, "Violette, rarement bleuâtre ou rose.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, 3.0, None, None, "mm", "single", None, "Nucules aplaties, fortement mucilagineuses.")
F.flowering("dewiki_flowering", W, S, 5, 9, quote="Die Blütezeit ist von Mai bis September.")
F.e("dewiki_2n", "chromosome_number_2n", W, S, "plusieurs cytotypes : 42, 54, 59, 60, 64", None, 42.0, 64.0, "-", "range", None, None)
F.cat("dewiki_cleistogamy", "pollination_syndrome", W, S, "fleurs chasmogames pollinisées par les bourdons ; petites fleurs d'automne autogames", quote="bildet der Eisenkraut-Salbei im Herbst kleinere Blüten")
W = WP("en", "Salvia verbenaca")
F.flowering("enwiki_flowering", W, "Salvia verbenaca, aire native", 6, 9, quote="It is in flower from June to September")
F.e("enwiki_seed_ripening", "fruit_maturity_doy", W, "Salvia verbenaca, aire native", mconv(7, 10), None, *months(7, 10), "doy", "range", "the seeds ripen from July to October", None)
W = WP("it", "Salvia verbenaca")
F.flowering("itwiki_flowering", W, "Salvia verbenaca, Italie", 4, 8, note="« a quote basse e climi caldi tutto l'anno, altrimenti da aprile a agosto ».")
done(F)

# ---------------------------------------------------------------- S. nemorosa
F = File("salvia_nemorosa", hdr("Salvia nemorosa L.", "sauge des bois", "hémicryptophyte vivace",
         "\n// Info Flora ne traite que l'hybride S. ×sylvestris (redirection) : pas d'entrée Info Flora."))
pl_block(F, PL(4291, "Salvia nemorosa", "en"), "pladias", "Salvia nemorosa, République tchèque", h=(0.3, 0.9), fl=(6, 7), lf="hemicryptophyte", gf="polycarpic perennial non-clonal herb",
         phyl="opposite", infl=VERT, col="white, red-violet, blue-violet", pol="insect-pollination", fruit="dry fruit", n2=(14.0, "« Chromosome number (2n): 14 (12, 16) »."), EL="8", EF="3",
         repro="only by seed/spores ; pleiocorm", shoot="monocyclic shoots prevailing", belt="lowlands, colline belt", origin="native")
W = WP("de", "Salvia nemorosa")
S = "Salvia nemorosa, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 0.3, 0.5, "m", "range", None, "« 30 bis 50 cm, selten nur 20 cm oder bis 70 cm hohe, ausdauernde Pflanze (Hemikryptophyt) ».")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 10.0, 15.0, "mm", "range", None, "Lilas-bleu, rarement 8 mm.")
F.cat("dewiki_lever", "staminal_lever", W, S, "levier staminal présent", quote="Die Staubblätter besitzen einen Hebelmechanismus.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, 1.75, None, None, "mm", "single", None, "Brun foncé, mucilagineuses.")
F.flowering("dewiki_flowering_de", W, "Salvia nemorosa, Allemagne", 6, 7, note="« für Deutschland Juni und Juli ».")
F.flowering("dewiki_flowering_at", W, "Salvia nemorosa, Autriche", 6, 9, note="« für Österreich Juni bis September (Oktober) ».")
F.e("dewiki_2n", "chromosome_number_2n", W, S, None, 14.0, None, None, "-", "single", None, None)
F.e("dewiki_altitude", "max_altitude_m", W, "Salvia nemorosa, Caucase", None, 1470.0, None, None, "m", "max_record", None, None)
W = WP("fr", "Salvia nemorosa")
F.e("frwiki_height", "height_m", W, "Salvia nemorosa, jardins", None, None, None, 0.6, "m", "max_record", None, "« peut mesurer jusqu'à 60 cm ».")
F.flowering("frwiki_flowering", W, "Salvia nemorosa, jardins", 7, 10, note="« floraison apicale de juillet à octobre » (plante cultivée).")
F.cat("frwiki_rebloom", "flowering_flushes_per_year", W, "Salvia nemorosa, jardins", "remontance après rabattage des hampes fanées", quote="rabattre les branches de fleurs fanées pour faciliter une nouvelle floraison",
      note="Seconde floraison induite par la coupe (conseil horticole) : rejoint le modèle de taille (`pruning.rs`).")
done(F)

# ---------------------------------------------------------------- S. verticillata
F = File("salvia_verticillata", hdr("Salvia verticillata L.", "sauge verticillée", "hémicryptophyte vivace"))
src = IF("salvia-verticillata", "Salvia verticillata L.")
S = "Salvia verticillata, Suisse"
if_block(F, src, "if", S, (6, 9), "Hémicryptophyte vivace", "2n=16", "4", "2", "Prés secs, talus, décombres, voies ferrées ; thermophile / coll.-mont.(-subalp.)", "Médit. or.", R="4")
F.e("if_height", "height_m", src, S, None, None, 0.3, 0.6, "m", "range", "Haut. 30-60 cm.", None)
F.e("if_flowers_per_cluster", "flowers_per_cluster", src, S, "fleurs par pseudoverticille", None, 15.0, 30.0, "-", "range", None, "« Fleurs par 15-30, en pseudoverticilles espacés » : verticillastres très fournis.")
F.e("if_corolla", "corolla_length_mm", src, S, None, None, 10.0, 15.0, "mm", "range", None, "Violet clair ; lèvre supérieure +/- droite.")
F.cat("if_basal_leaves", "leaf_habit", src, S, "feuilles basales généralement sèches à la floraison", quote="Feuilles basales gén. sèches lors de la floraison.")
pl_block(F, PL(4299, "Salvia verticillata", "en"), "pladias", "Salvia verticillata, République tchèque", h=(0.2, 1), fl=(6, 7), lf="hemicryptophyte", gf="polycarpic perennial non-clonal herb",
         phyl="opposite, rosulate", infl=VERT, col="pink, violet", pol="insect-pollination", fruit="dry fruit", n2=(16.0, "« Chromosome number (2n): 16 (32) »."), EL="7", EF="4",
         repro="mostly by seed/spores, rarely vegetatively ; rhizome-like pleiocorm", shoot="monocyclic shoots prevailing", belt="lowlands, colline belt (submontane belt)", origin="native")
W = WP("de", "Salvia verticillata")
S = "Salvia verticillata, Europe centrale"
F.e("dewiki_height", "height_m", W, S, None, None, 0.3, 0.6, "m", "range", None, "« 30 bis 60, selten bis 80 Zentimeter ».")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 10.0, 15.0, "mm", "range", None, "Violet vif, rarement blanche ; fleurs penchées après l'anthèse.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, None, 1.5, 1.75, "mm", "range", None, None)
F.e("dewiki_altitude", "max_altitude_m", W, "Salvia verticillata, Caucase", None, 2380.0, None, None, "m", "max_record", None, "1700 m environ en Europe centrale, 1800 m en Engadine, 2380 m au Caucase.")
done(F)

# ---------------------------------------------------------------- S. rosmarinus
F = File("salvia_rosmarinus", hdr("Salvia rosmarinus Spenn. (syn. Rosmarinus officinalis L.)", "romarin", "nanophanérophyte / sous-arbrisseau persistant",
         "\n// Nom accepté par GBIF et WFO (2026-06). Info Flora l'a encore sous Rosmarinus officinalis (page lue)."))
src = IF("rosmarinus-officinalis", "Rosmarinus officinalis L.")
S = "Salvia rosmarinus, Suisse (cultivé, subspontané au sud)"
if_block(F, src, "if", S, (3, 10), "Nanophanérophyte", "2n=24", "3", "1+", "Prés steppiques, broussailles, endroits secs ; cultivé / coll.", "Médit.", R="4")
F.e("if_height", "height_m", src, S, None, None, 0.5, 1.5, "m", "range", "Arbuste haut de 50-150 cm, très ramifié et très aromatique.", None)
F.e("if_leaf_length", "leaf_length_cm", src, S, "feuilles persistantes linéaires, révolutées", None, 1.4, 4.0, "cm", "range", None, "Larges de 1,5-4 mm.")
F.e("if_flowers_per_cluster", "flowers_per_cluster", src, S, "grappes courtes axillaires", None, 5.0, 10.0, "-", "range", None, "« Fleurs par 5-10 en grappes courtes, axillaires ».")
F.e("if_corolla", "corolla_length_mm", src, S, None, 10.0, None, None, "mm", "single", None, "« Corolle bleu clair à blanche, longue d'env. 1 cm » ; « Etamines 2, à filets saillants ».")
F.e("if_nutlet", "nutlet_length_mm", src, S, None, None, 2.0, 2.5, "mm", "range", None, None)
W = WP("de", "Salvia rosmarinus")
S = "Salvia rosmarinus, Méditerranée"
F.e("dewiki_height", "height_m", W, S, None, None, 0.5, 2.0, "m", "range", None, "« erreicht eine Größe von 0,5 bis 2 Meter » ; vieux rameaux à écorce qui s'exfolie.")
F.flowering("dewiki_flowering_main", W, S, 3, 4, quote="Hauptblütezeit ist aber März bis April.", note="Fleurs possibles toute l'année.")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 10.0, 12.0, "mm", "range", None, "Bleu clair, rarement rose ou blanche.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, None, 1.5, 2.0, "mm", "range", None, "Dispersées par les fourmis (pseudostrophiole huileuse), d'après Hegi (cité).")
F.cat("dewiki_pollinators", "pollination_syndrome", W, S, "abeilles à langue longue (Bombus, Xylocopa, Megachile, Eucera)", quote="von langrüsseligen Apiden (Bombus, Xylocopa, Megachile, Eucera) bestäubt")
W = WP("en", "Salvia rosmarinus")
F.e("enwiki_longevity", "longevity_years", W, "Salvia rosmarinus", "durée de vie possible d'un pied", None, None, 35.0, "years", "max_record", "The plant can live as long as 35 years.", "Source primaire citée par l'article, non lue.")
F.e("enwiki_height_upright", "height_m", W, "Salvia rosmarinus, formes dressées", None, None, 1.2, 1.8, "m", "range", None, "« 4–6 ft » converti par nous (1,2-1,8 m) ; formes dressées à retombantes.")
F.cat("enwiki_out_of_season", "flowering_season", W, "Salvia rosmarinus, hémisphère nord", "floraison possible hors saison, de mi-février à début décembre", quote="as late as early December and as early as mid-February")
W = WP("es", "Salvia rosmarinus")
F.e("eswiki_flushes", "flowering_flushes_per_year", W, "Salvia rosmarinus, Espagne", "printemps et automne", 2.0, None, None, "-", "single", "Florece dos veces al año, en primavera y en otoño.", None)
F.e("eswiki_altitude", "max_altitude_m", W, "Salvia rosmarinus, Espagne", "du littoral à la basse montagne", 1500.0, None, None, "m", "max_record", None, "« desde la costa hasta 1500 m ».")
F.e("eswiki_height", "height_m", W, "Salvia rosmarinus, Espagne", None, None, None, 2.0, "m", "max_record", None, "« puede llegar a medir hasta 2 m de altura ».")
W = WP("it", "Salvia rosmarinus")
F.flowering("itwiki_flowering", W, "Salvia rosmarinus, Italie", 3, 10, note="« fioritura da marzo ad ottobre », par intermittence toute l'année dans les sites abrités ; arrêt estival (estivation) en climat chaud et sec.")
F.e("itwiki_height", "height_m", W, "Salvia rosmarinus, Italie", None, None, 0.5, 3.0, "m", "range", None, "« altezze di 50–300 cm », racines profondes.")
done(F)

# ---------------------------------------------------------------- S. aethiopis
F = File("salvia_aethiopis", hdr("Salvia aethiopis L.", "sauge d'Éthiopie", "hémicryptophyte bisannuelle ou vivace monocarpique"))
pl_block(F, PL(4288, "Salvia aethiopis", "cs"), "pladias", "Salvia aethiopis, République tchèque", h=(0.4, 1.2), fl=(5, 6), lf="hémicryptophyte" + TR, gf="herbe vivace monocarpique non clonale" + TR,
         infl="pseudo-épi de verticillastres" + TR, col="blanche" + TR, pol="entomophilie" + TR, fruit="fruit sec" + TR, n2=(22.0, "« Počet chromozomů (2n): 22, 24 »."),
         EL="9", EF="3", repro="uniquement par graines" + TR)
W = WP("de", "Salvia aethiopis")
S = "Salvia aethiopis, Europe"
F.cat("dewiki_life_cycle", "life_cycle", W, S, "bisannuelle ou vivace pluriannuelle polycarpique (« pollakanth » = qui fleurit plusieurs fois), hémicryptophyte", quote="einen biennen oder plurienn-pollakanthen, mesomorphen, Hemikryptophyten", note="Diverge de Pladias (« monokarpická vytrvalá », vivace monocarpique) : divergence gardée. L'article cite FloraWeb et BiolFlor (non lus).")
F.e("dewiki_height", "height_m", W, S, None, None, 0.25, 0.6, "m", "range", None, "« meist 25 bis 60 (20 bis 100) Zentimetern ».")
F.e("dewiki_leaf_length", "leaf_length_cm", W, S, "feuilles basales laineuses", None, 10.0, 25.0, "cm", "range", None, "« meist 10 bis 25 (5 bis 30) Zentimetern ».")
F.e("dewiki_inflorescence_length", "inflorescence_length_cm", W, S, "inflorescence pyramidale très ramifiée", None, None, 45.0, "cm", "max_record", None, None)
F.e("dewiki_flower_length", "corolla_length_mm", W, S, "longueur de la fleur", None, 14.0, 20.0, "mm", "range", None, "« Die zwittrigen Blüten sind bei einer Länge von 1,4 bis 2 Zentimetern ».")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, None, 1.7, 3.0, "mm", "range", None, None)
F.e("dewiki_altitude", "max_altitude_m", W, "Salvia aethiopis, péninsule Ibérique", "de 500 à 1400 m", None, 500.0, 1400.0, "m", "range", None, None)
W = WP("it", "Salvia aethiopis")
F.cat("itwiki_life_form", "life_form_raunkiaer", W, "Salvia aethiopis, Italie", "hémicryptophyte scapeuse (H scap)", quote="La forma biologica è emicriptofita scaposa (H scap)")
F.flowering("itwiki_flowering", W, "Salvia aethiopis, Italie", 5, 6, note="« Fioritura: da maggio a giugno (luglio) ».")
done(F)

# ---------------------------------------------------------------- S. argentea
F = File("salvia_argentea", hdr("Salvia argentea L.", "sauge argentée", "hémicryptophyte bisannuelle ou vivace courte",
         "\n// Absente d'Info Flora et de Pladias : seules des Wikipédia ont été lues."))
W = WP("de", "Salvia argentea")
S = "Salvia argentea, Méditerranée"
F.cat("dewiki_life_cycle", "life_cycle", W, S, "bisannuelle ou vivace, odeur désagréable", quote="Der Silber-Salbei ist eine zweijährige oder ausdauernde krautige Pflanze")
F.e("dewiki_height", "height_m", W, S, None, None, 0.35, 1.0, "m", "range", None, "« Sie wird bis 35 bis 100 Zentimeter groß ».")
F.flowering("dewiki_flowering", W, S, 6, 7, quote="Die Blütezeit ist Juni und Juli.")
F.e("dewiki_inflorescence_length", "inflorescence_length_cm", W, S, None, None, 17.0, 70.0, "cm", "range", None, "Verticilles de 6 à 10 fleurs.")
F.e("dewiki_flowers_per_cluster", "flowers_per_cluster", W, S, None, None, 6.0, 10.0, "-", "range", None, None)
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 17.0, 26.0, "mm", "range", None, None)
F.e("dewiki_2n", "chromosome_number_2n", W, S, None, 22.0, None, None, "-", "single", None, None)
W = WP("fr", "Salvia argentea")
F.cat("frwiki_life_cycle", "life_cycle", W, S, "rosette la première année, floraison la seconde", quote="Elle forme une rosette de feuilles la première année, et fleurit la seconde année.")
W = WP("en", "Salvia argentea")
F.e("enwiki_rosette", "crown_width_m", W, "Salvia argentea, culture", "rosette de feuilles basales", 1.0, None, None, "m", "single", None, "« basal leaves that measure 1 m wide and 30 to 60 cm high ».")
F.e("enwiki_leaf_length", "leaf_length_cm", W, "Salvia argentea, culture", None, None, 20.0, 30.0, "cm", "range", None, "Feuilles couvertes de poils soyeux (aspect laineux) ; diverge de dewiki (limbe 6-9 cm).")
F.e("enwiki_stalk_height", "height_m", W, "Salvia argentea, culture", "hampes en candélabre", None, 0.6, 0.9, "m", "range", None, "« on 60 to 90 cm candelabra-like stalks » ; fleurs blanches teintées de jaune ou de rose.")
W = WP("es", "Salvia argentea")
F.e("eswiki_stalk_height", "height_m", W, "Salvia argentea", "tiges florales de la seconde année", 0.5, None, None, "m", "single", None, "« tallos de hasta unos 50 cm de altura en su segundo año ».")
done(F)

# ---------------------------------------------------------------- S. lavandulifolia
F = File("salvia_lavandulifolia", hdr("Salvia lavandulifolia Vahl (= S. officinalis subsp. lavandulifolia (Vahl) Gams)", "sauge d'Espagne, sauge à feuilles de lavande", "chaméphyte (sous-arbrisseau)",
         "\n// Nom : WFO (2026-06) la traite comme S. officinalis subsp. lavandulifolia ; GBIF garde le rang d'espèce. Choix à faire (docs/fleurs/especes.md).\n// Absente d'Info Flora et de Pladias ; Flora iberica (non accessible) serait la source de référence."))
W = WP("de", "Salvia lavandulifolia")
S = "Salvia lavandulifolia, Espagne et sud de la France"
F.cat("dewiki_growth_form", "growth_form", W, S, "sous-arbrisseau (Halbstrauch) à rameaux dressés ou ascendants", quote="Der Halbstrauch besitzt aufrechte oder aufsteigende Zweige.")
F.e("dewiki_height", "height_m", W, S, None, None, 0.3, 1.0, "m", "range", None, "« Er wird 30 bis 100 Zentimeter hoch ».")
F.e("dewiki_flowers_per_cluster", "flowers_per_cluster", W, S, None, None, 6.0, 8.0, "-", "range", None, "« sechs- bis achtblütigen Scheinquirlen ».")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 20.0, 25.0, "mm", "range", None, "Bleu violet clair.")
F.cat("dewiki_habitat", "elevation_belt", W, S, "rocailles de l'étage montagnard", quote="Er wächst in Felsfluren der Montanstufe.")
W = WP("es", "Salvia lavandulifolia")
F.e("eswiki_height", "height_m", W, "Salvia lavandulifolia, Espagne", None, None, 0.3, 0.5, "m", "range", None, "« arbusto perenne, aromático, de baja estatura (30-50 cm) ».")
W = WP("en", "Salvia lavandulifolia")
F.cat("enwiki_leaf_habit", "leaf_habit", W, "Salvia lavandulifolia", "feuilles persistantes gris blanchâtre ; port couché d'environ 30 cm", quote="whitish-gray evergreen leaves")
F.e("enwiki_flowering_duration", "flowering_duration_days", W, "Salvia lavandulifolia", "fin de printemps - début d'été", 30.0, None, None, "days", "single", None, "« blooming for about one month in late spring and early summer » (un mois ≈ 30 jours, conversion par nous).")
done(F)

# ---------------------------------------------------------------- S. fruticosa
F = File("salvia_fruticosa", hdr("Salvia fruticosa Mill.", "sauge de Grèce, sauge trilobée", "nanophanérophyte persistant",
         "\n// Absente d'Info Flora et de Pladias : seules des Wikipédia ont été lues."))
W = WP("de", "Salvia fruticosa")
S = "Salvia fruticosa, Méditerranée orientale"
F.flowering("dewiki_flowering", W, S, 3, 6, quote="Die Blütezeit am Naturstandort reicht von März bis Juni.")
F.e("dewiki_inflorescence_length", "inflorescence_length_cm", W, S, None, None, None, 30.0, "cm", "max_record", None, "Grappe dressée de verticillastres isolés.")
F.e("dewiki_flowers_per_cluster", "flowers_per_cluster", W, S, None, None, 2.0, 6.0, "-", "range", None, None)
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 16.0, 25.0, "mm", "range", None, "Bleu violet à rose, rarement blanche.")
F.e("dewiki_2n", "chromosome_number_2n", W, S, None, 14.0, None, None, "-", "single", None, None)
F.e("dewiki_height_cultivated", "height_m", W, "Salvia fruticosa, culture en Europe centrale", "gèle en hiver froid", None, 0.6, 0.75, "m", "range", None, "Hauteur réduite par le gel hivernal, pas une hauteur en station.")
F.cat("dewiki_galls", "fruit_type", W, S, "galles laineuses (« pommes de sauge ») d'environ 2,5 cm ; fruit : petites nucules noires", quote="Galläpfel von etwa 2,5 Zentimeter Durchmesser", note="Galles d'insecte, pas des fruits : élément visuel.")
W = WP("en", "Salvia fruticosa")
F.e("enwiki_height", "height_m", W, "Salvia fruticosa", None, 0.6, None, None, "m", "single", None, "« grows 0.6 m high and wide », hampes 0,3 m au-dessus du feuillage.")
F.e("enwiki_corolla", "corolla_length_mm", W, "Salvia fruticosa", None, 13.0, None, None, "mm", "single", None, "« about 1.3 cm long » : diverge de dewiki (16-25 mm).")
W = WP("fr", "Salvia fruticosa")
F.e("frwiki_height", "height_m", W, "Salvia fruticosa", None, None, None, 2.0, "m", "max_record", None, "« peut atteindre 2 mètres de haut et de large ».")
F.e("frwiki_altitude", "max_altitude_m", W, "Salvia fruticosa", None, 1350.0, None, None, "m", "max_record", None, "« généralement inférieures à 1 000 m, rarement jusqu'à 1 350 m ».")
W = WP("it", "Salvia fruticosa")
F.e("itwiki_altitude", "max_altitude_m", W, "Salvia fruticosa", "de 100 à 800 m", None, 100.0, 800.0, "m", "range", None, "Près des forêts de conifères, des cours d'eau, sur rochers calcaires.")
done(F)

# ---------------------------------------------------------------- S. austriaca
F = File("salvia_austriaca", hdr("Salvia austriaca Jacq.", "sauge d'Autriche", "hémicryptophyte vivace à rosette"))
pl_block(F, PL(4289, "Salvia austriaca", "cs"), "pladias", "Salvia austriaca, République tchèque", h=(0.4, 1), fl=(5, 6), lf="hémicryptophyte" + TR, infl="pseudo-épi de verticillastres" + TR,
         col="blanc jaunâtre" + TR, fruit="fruit sec" + TR, EL="9", EF="2")
W = WP("de", "Salvia austriaca")
S = "Salvia austriaca, Europe centrale et orientale"
F.e("dewiki_height", "height_m", W, S, None, None, 0.6, 0.8, "m", "range", None, "« 60 bis 80 (selten 50 bis 100) cm ».")
F.cat("dewiki_rosette", "phyllotaxis", W, S, "rosette basale plaquée au sol ; feuilles caulinaires sessiles, pennatifides", quote="Die Grundblätter liegen flach dem Boden auf")
F.e("dewiki_leaf_length", "leaf_length_cm", W, S, "feuilles basales", None, 3.0, 10.0, "cm", "range", None, "Rarement 12 cm.")
F.e("dewiki_corolla", "corolla_length_mm", W, S, None, None, 15.0, 20.0, "mm", "range", None, "Blanc jaunâtre ; rarement 12 mm.")
F.flowering("dewiki_flowering", W, S, 5, 9, quote="Blütezeit ist Mai bis September.")
F.e("dewiki_nutlet", "nutlet_length_mm", W, S, None, 3.0, None, None, "mm", "single", None, "Ellipsoïdes.")
F.e("dewiki_2n", "chromosome_number_2n", W, S, None, 18.0, None, None, "-", "single", None, None)
W = WP("en", "Salvia austriaca")
F.e("enwiki_inflorescence_length", "inflorescence_length_cm", W, "Salvia austriaca, culture", None, None, 20.0, 25.0, "cm", "range", None, "Hampe de 60 cm ou plus au-dessus du feuillage ; verticilles de 6 fleurs ou plus, jaune pâle.")
done(F)

for k, v in counts.items():
    print(k, v)
print("TOTAL", sum(counts.values()))
