# Arc « fruits et légumes » (le potager) : conception

Date : 2026-11-29. Demande du propriétaire du même jour : lancer l'arc « fruits et légumes » comme l'arc fleurs, en commençant par l'Europe et les cultures courantes en France, avec beaucoup d'espèces. Le moteur reste générique (une espèce = un fichier RON) ; le contenu doit être pédagogique et graphique.

Documents liés :
- `docs/potager/especes.md` : 34 espèces, fiches sourcées ;
- `data/validation/<espèce>.ron` : 34 fichiers, 566 entrées, écrits **avant** les génomes (le banc ne les lit qu'avec `--check`) ;
- `data/validation/FORMAT.md`, section « arc fruits et légumes » : observables et unités nouveaux ;
- `docs/fleurs/conception.md` : l'arc frère, dont ce document reprend les formes, les traits et la méthode (§9).

Ce document ne modifie aucun code. Il dit ce que le moteur sait faire, ce qui lui manque, et dans quel ordre l'ajouter **sans changer un seul des 22 arbres**.

**Statut des références** (comme `docs/sources.md` et l'arc fleurs) :
- **lu** : le texte a été lu ;
- **lu en partie** : les sections citées ont été lues ;
- **cité, non lu** : référence classique que je n'ai pas pu ouvrir, citée pour le vocabulaire ou parce qu'une source lue la cite ; aucun chiffre n'en vient.

Les références principales :
- **STICS** : Beaudoin N. et al. 2023. *STICS soil-crop model. Conceptual framework, equations and uses.* Éditions Quae, accès libre (**lu en partie** : chapitres 2.5, 3 (développement), 4.4.4 (gel), 6.2 (fixation de N2), 8.1 (rendement), 10.2 (température du sol), 2.2.3 (cultures associées)). Les fichiers de paramètres plante de STICS v10 sont **lus** (dépôt pySTICS).
- **FAO-56** : Allen R.G., Pereira L.S., Raes D. & Smith M. 1998. *Crop evapotranspiration.* FAO Irrigation and Drainage Paper 56 (**lu** : tables 11, 12 et 22). Le moteur en utilise déjà les équations 21-25 et 52 (`climate.rs`).
- **BBCH** : Meier U. (éd.) 2001. *Growth stages of mono- and dicotyledonous plants*, 2e éd. (**lu en partie** : principes, échelle générale, pomme de terre, fraisier). Meier 2018 (JKI, doi:10.5073/20180906-074619) : même contenu selon l'éditeur ; couche texte illisible.
- **Cités, non lus** (auteur et année seulement ; la référence complète est à vérifier avant d'entrer dans `docs/sources.md`) : Wang & Engel 1998 et Brooking 1996 (vernalisation, références de la consigne) ; Jones et al. 1991 (TOMGRO, cité par STICS) ; Heuvelink 1999 (TOMSIM) ; Spitters & Schapendonk 1990 (LINTUL) ; Boote et al. 1998 (CROPGRO, DSSAT) ; Bidabe 1965 (dormance, cité par STICS) ; McCann et al. 1991 (température du sol, cité par STICS) ; Corre-Hellou et al. 2009 (association pois-orge, cité par STICS).

Les chiffres botaniques renvoient aux entrées des fichiers de validation, sous la forme `[espèce:id]`.

---

## 1. Ce que le moteur fait aujourd'hui, vu depuis un potager

Lecture du code (`genome.rs`, `sim.rs`, `phenology.rs`, `climate.rs`, `soil.rs`, `roots.rs`, `vitality.rs`, `pruning.rs`, `rng.rs`) et de l'analyse de l'arc fleurs (§1), dont je ne répète pas les points communs (un seul axe d'ordre 0, floraison une fois par an, cernes obligatoires, hachage).

| Mécanisme existant | Où | Utile pour le potager | Limite pour le potager |
|---|---|---|---|
| Somme de températures au-dessus de `gdd_base_c`, comptée depuis `forcing_start_doy` (31 = 1er février), pénalité de froid de Cannell & Smith | `phenology.rs` | La forme « temps thermique » des cultures | Le **départ est une date fixe** : une culture compte depuis **son semis**, et l'arbre ne connaît pas d'au-delà de la floraison (pas de stades BBCH) |
| Indice de productivité journalier `leaf × f_t × eau × nutriments × photopériode/14` | `sim.rs` (≈ ligne 311) | Croissance par jour | `f_t` est **codé en dur** : `((t-4)/14)·((38-t)/8)` bornés à 0-1, soit une base de 4 °C, un plateau à 18 °C, un arrêt à 38 °C. La tomate (base 10 °C [`solanum_lycopersicum:stics_tdmin`]) et le pois (0 °C [`lathyrus_oleraceus:stics_tdmin`]) ne peuvent pas partager ces seuils. |
| Photopériode astronomique (soleil à -0,833°) | `climate::photoperiod_h` | Bulbaison, induction florale, tubérisation | STICS compte jusqu'au soleil à **-6°** (50 à 70 minutes de plus, livre STICS §3.3.3) : un seuil STICS ne se recopie pas tel quel. |
| Gel des jeunes feuilles (`frost_c`) et des fleurs ouvertes (`flower_frost_c`), courbe de dégâts stylisée | `phenology.rs` | Gel tardif | Un seuil par organe, sans 10 % / 90 % ni seuil létal ; aucun froid hivernal tolérable par une annuelle (le moteur ne tue pas une plante entière par le gel) |
| Reproduction : fleurs, nouaison, mûrissement en jours, alternance, **remise à zéro au 1er janvier**, floraison entre les jours 40 et 200 | `phenology.rs::Reproduction` | Fraisier, groseillier, vigne | Pas de masse de fruit, pas de coût en carbone, pas de récolte ; tout s'efface le 31 décembre : une bisannuelle (carotte, chou, poireau) ou une culture d'hiver (ail planté en octobre-novembre [`allium_sativum:civam_sowing`], fève semée en novembre [`vicia_faba:fao56_cycle_autumn`]) traverse cette frontière. |
| Sol en couches, bilan BILJOU, REW de la zone racinée, hypoxie, `nutrient_index` 0-1 | `soil.rs` | Bilan hydrique d'une planche, arrosage | **Pas de température du sol** (les seuils de germination de Harrington en sont), **pas d'azote minéral** (la fixation des légumineuses n'a rien à remplir), pas de paillis |
| Transpiration partagée par couche selon la densité racinaire et le REW | `soil.rs`, `roots.rs` | Racines de 0,2 à 2 m [`*:fao56_root_depth`] | Le système racinaire est un **arbre stylisé** (pivot, latérales, plongeantes) : pas de racine fasciculée, de tubercule ni de racine charnue |
| Bourgeons et lumière (Palubicki), taille, plaies | `growth.rs`, `pruning.rs` | Vigne, groseilliers, framboisiers : la taille est déjà un geste du jeu | Une laitue n'a pas d'architecture à simuler : 100 laitues par bourgeon coûteraient cher pour rien (§3.11) |
| Vieillissement émergent, mort, cernes, DBH | `vitality.rs`, `rings.rs` | Petits fruits ligneux | Sans objet pour une annuelle : blocs à rendre facultatifs (même besoin que l'arc fleurs, `secondary_growth = false`) |
| Flux aléatoires séparés (`S_CROP` pour l'alternance) | `rng.rs` | Modèle à suivre pour tout tirage nouveau | — |
| Hachage d'état `hash_settled` : `Debug` de `shoots.nodes`, `roots`, `rings`, `prune`, `phen`, `vit`, `wind` ; `repro` hors hachage | `save.rs` | Un état nouveau peut vivre hors de ces structures | Ajouter un champ à `Phenology` change le hachage des 22 arbres (voir l'arc fleurs, §4.1) |
| Banc : durée = 1,4 × `typical_lifespan_years`, de 100 à 400 ans | `dendro-validate` | — | Absurde pour un radis de 35 jours [`raphanus_sativus:fao56_cycle`] |

**Conclusion.** Le moteur sait faire pousser un ligneux pérenne dans un sol et un climat. Le potager demande quatre choses qu'il n'a pas :
1. un **modèle de culture au pas journalier** (temps thermique depuis le semis, stades, couvert, organe récolté) pour les annuelles et les bisannuelles, à côté du modèle par bourgeons ;
2. des **états du sol** nouveaux : température par couche, azote minéral ;
3. des **organes de réserve** (racine charnue, tubercule, bulbe) et des **fruits qui ont une masse** ;
4. des **actions de jardinier** inscrites au journal rejouable (`LogEvent`), comme les coupes.

---

## 2. Groupes et formes de croissance

**Nomenclature.** Je garde les cinq formes A à E de l'arc fleurs et j'en ajoute quatre (F à I). Une espèce porte une forme, qui n'est qu'une **combinaison de traits** : aucune ligne de code ne lit le nom de la forme. Le tableau commun est au §9.

| Forme | Arc | Espèces du potager | Moteur à employer |
|---|---|---|---|
| A. Arbuste multicaule basitone | fleurs | groseilliers, cassissier, myrtille arbustive | bourgeons + genet multicaule (`stems.rs`, lot F5 des fleurs) |
| B. Sous-arbrisseau | fleurs | myrtille (en partie), thym, sauge officinale | bourgeons + pérennation (F6) |
| C. Vivace herbacée | fleurs | (rhubarbe, asperge : hors liste) | couvert (§3.11) ou bourgeons |
| D. Bisannuelle, monocarpique, annuelle | fleurs | **toutes les annuelles et bisannuelles du potager** | **couvert** (§3.11) + cycle de vie de F6 |
| E. Sarmenteux, liane sans support | fleurs | ronce (marcottage) | bourgeons + F7 |
| **F. Rosette stolonifère** | potager | fraisier | rosette (F6) + stolons qui s'enracinent : nouveaux genets clonaux |
| **G. Tiges bisannuelles (cannes)** | potager | framboisier, ronce | A avec une **durée de vie de tige fixée à 2 ans** et une floraison sur la tige de 2e année (ou de l'année pour les remontants) |
| **H. Liane à vrilles sur support** | potager | vigne ; pois, concombre (annuels) | E + support (palissage, tuteur) |
| **I. Organe de réserve souterrain** | potager | carotte, betterave, radis, panais, navet (racine) ; pomme de terre (tubercule) ; oignon, ail, poireau (bulbe, fût) | **trait** qui s'ajoute à D : un organe puits, avec sa masse |

### 2.1 Petits fruits

**Fraisier : rosette, stolons, multiplication clonale (forme F).**
- *Biologie.* Rosette pérenne ; les stolons portent des plantes filles qui s'enracinent : le BBCH leur consacre un stade principal [`fragaria_ananassa:bbch_stolons`]. Induction florale de jours courts (< 13 h, ≤ 15 °C) ou de jours longs (16-17 h) selon le type [`fragaria_ananassa:frwiki_short_day_induction`, `frwiki_long_day_induction`], arrêtée au-delà de 26-30 °C [`frwiki_heat_inhibition`].
- *Le moteur sait faire.* La phénologie de floraison par somme de températures, le gel des fleurs (`flower_frost_c`), le sol.
- *Il manque.* La rosette (forme C/D des fleurs) ; des **stolons** : un axe rampant à entre-nœuds longs, dont chaque nœud au sol peut s'enraciner et devenir un individu clonal (proche du marcottage de la forme E) ; une **induction florale par la photopériode** (§3.2) ; des fruits qui ont une masse (§3.6).

**Framboisier et ronce : tiges bisannuelles, drageons (forme G).**
- *Biologie.* Les tiges vivent deux ans : primocanes la 1re année, floricanes la 2e ; les remontants fructifient aussi sur la tige de l'année [`rubus_idaeus:enwiki_fruiting_canes`]. Tiges de ronce de 3-4 m qui s'arquent et marcottent [`rubus_fruticosus:frwiki_cane_length`, `dewiki_clonal`], environ 3 drageons par m² [`rubus_fruticosus:frwiki_suckers`].
- *Le moteur sait faire.* Une tige ligneuse, sa taille, le recépage.
- *Il manque.* Le genet multicaule (F5 des fleurs) avec un trait `stem_lifespan_years` (2 ; défaut : infini) ; `flower_position` sur la tige de l'année ou de l'an passé (trait de l'arc fleurs, avec une valeur « bois de 1 an ») ; les drageons à distance (`sucker_rate`, `sucker_distance_m` de l'arc fleurs).

**Groseilliers et cassissier : arbustes multicaules (forme A).**
- *Biologie.* Arbustes de 1,5 m (catégorie FAO générique) [`ribes_rubrum:fao56_height`] ; fleurs du cassissier gelées sous -1,9 °C [`ribes_nigrum:enwiki_flower_frost`].
- *Il manque.* Uniquement ce que l'arc fleurs prévoit pour les rosiers (F5). C'est le cas le plus simple : **aucun trait propre au potager**, sauf la masse des fruits.

**Vigne : liane, sarments, taille Guyot (forme H).**
- *Biologie.* Liane ligneuse à vrilles ; débourrement après levée de dormance (formule de Bidabe dans STICS, 99 à 106 unités selon le cépage [`vitis_vinifera:stics_jvc_cultivars`]) ; 254 à 306 °C·j (base 10 °C) du débourrement à la floraison [`stics_lev_flo_cultivars`] ; 13 à 20 grappes par cep [`stics_nbinflo`].
- *Le moteur sait faire.* Le modèle par bourgeons (les sarments sont des pousses de l'année), la taille (`pruning.rs` : une taille Guyot est une suite de coupes : garder un long bois de 6 à 12 yeux et un courson de 2 yeux, nombres **à sourcer**), la phénologie chilling-forcing (forme proche de Bidabe).
- *Il manque.* Un **support** : la gravitropie et l'affaissement donnent un port retombant, mais un palissage impose une géométrie (fil horizontal, échalas). Proposition : un trait `support` lu par la croissance comme une consigne d'angle et une hauteur de fil, posé par une action du joueur (§4). Les **vrilles** sont un détail de rendu.

**Myrtilles et Éricacées : sol acide.**
- *Biologie.* La myrtille sauvage vit sur sol très acide (Landolt R = 3) [`vaccinium_myrtillus:dewiki_landolt_r`] avec une mycorhize [`dewiki_mycorrhiza`] ; la myrtille arbustive demande un pH de 4,5-5,5 [`vaccinium_corymbosum:enwiki_soil_ph`] et plus de 800 heures de froid [`enwiki_chilling`].
- *Le moteur sait faire.* Les mycorhizes (vue des flux, sans rétroaction), le besoin de froid (Cannell & Smith), le podzol (un des 4 sols).
- *Il manque.* **Le pH du sol n'existe pas** dans `soil.rs` : il faut un `ph` par horizon (donnée de sol) et une réponse d'espèce. Forme proposée : un facteur de nutrition `f_ph` trapézoïdal entre `ph_min`, `ph_opt_low`, `ph_opt_high`, `ph_max` (traits), qui multiplie la disponibilité en nutriments (`fertility` de `sim.rs`). Défaut neutre : bornes infinies, `f_ph = 1`. Les plages publiées (`soil_ph_range`, 17 entrées pour 16 espèces) servent au calage.

### 2.2 Légumes-fruits annuels

**Tomate : déterminée ou indéterminée, sympodiale.**
- *Biologie.* La tige principale de la tomate est un **sympode** : chaque segment finit en inflorescence et la croissance continue par un bourgeon axillaire situé sous l'inflorescence (**connaissance générale, à sourcer** ; seule la définition de la ramification sympodiale est lue, chez Barthélémy & Caraglio 2007 via l'arc fleurs). Chez une variété **déterminée**, cette relève s'arrête après quelques inflorescences ; chez une **indéterminée**, elle continue (STICS : `codeindetermin = 2` et 6 inflorescences dans le paramétrage prototype [`solanum_lycopersicum:stics_nbinflo`]). Les « gourmands » sont les autres pousses axillaires, que le jardinier pince (connaissance générale, à sourcer).
- *Le moteur sait faire.* La relève d'un apex perdu (`leader_loss_probability`, réitération) ; la taille d'un axe.
- *Il manque.* Une **relève sympodiale régulière** : trait `sympodial_units` (nombre d'unités avant arrêt, `None` = indéterminé) et `leaves_per_sympodial_unit` (valeur à sourcer). Pour le jeu, on garde la tomate dans le **modèle de couvert** (§3.11) avec un **nombre d'inflorescences** qui croît avec le temps thermique tant que la plante est indéterminée, et un rendu architectural « par règles » (L-système) piloté par ces compteurs, sans bourgeons simulés.

**Courges : coureuses.** Annuelles à tiges rampantes ; le potiron porte des fruits de moins de 1 kg à plus de 200 kg [`cucurbita_maxima:frwiki_fruit_mass`]. *Il manque* : un port rampant (forme E sans marcottage) et un fruit très gros posé au sol, qui demande un rendu à part (§6).

**Haricot et pois : volubile, vrilles.** Le haricot devient volubile quand il fait 30 °C au stade de la première feuille trifoliolée [`phaseolus_vulgaris:frwiki_twining_trigger`] : c'est un **interrupteur de forme** par l'environnement, qui fera une belle bulle pédagogique. Le pois grimpe par des vrilles. *Il manque* : le support (forme H) et, pour le haricot, un trait `twining_trigger_temp_c` lu une fois au stade voulu.

**Poivron, aubergine : solanacées frileuses.** Germination minimale 15,6 °C de sol [`capsicum_annuum:harrington_germ_min`, `solanum_melongena:harrington_germ_min`] ; fleurs qui tombent quand les nuits dépassent 24 °C (poivron) [`capsicum_annuum:dewiki_flower_drop_night`] ; repiquage quand la minimale atteint 10 °C (aubergine) [`solanum_melongena:frwiki_transplant_min_temp`]. *Il manque* : des **seuils de gel et de chaleur par stade** (§3.7) et la température du sol (§3.9).

### 2.3 Légumes-racines et tubercules (forme I)

**Carotte : bisannuelle ; la racine pivotante est l'organe de réserve.** Un froid de 1 à 10 °C après la phase juvénile peut la faire monter dès la 1re année [`daucus_carota:dewiki_vernalisation`]. *Il manque* : un organe de réserve qui reçoit une part de la production (§3.4) et se dessine dans la coupe de sol (§6.2) ; le cycle bisannuel (rosette, hiver, montée) qui traverse le 31 décembre ; la vernalisation (§3.3).

**Betterave, radis, panais, navet.** Même forme ; le radis fait son cycle en 35 jours [`raphanus_sativus:fao56_cycle`], le panais demande 4 mois [`pastinaca_sativa:frwiki_sowing`] et lève en 27 jours à 10 °C [`pastinaca_sativa:harrington_emergence_10c`]. Les racines pèsent 0,1 à 1,2 kg pour le panais [`pastinaca_sativa:dewiki_root_mass`].

**Pomme de terre : tubérisation et photopériode.** Les tubercules naissent au bout des **stolons** (BBCH 40 : extrémité gonflée au double du diamètre [`solanum_tuberosum:bbch_tuber_initiation`]). La tubérisation demande des nuits à 15 °C au plus [`dewiki_tuber_night_temp`] ; les tubercules grossissent mieux à 15-18 °C de sol [`dewiki_tuber_soil_temp`]. STICS la place à 450 °C·j (base 2 °C) après la levée, avec un indice de récolte maximal de 0,85 [`stics_lev_drp`, `stics_irmax`]. Les groupes de précocité vont de 90 à 180 jours [`dewiki_maturity_groups`]. L'article allemand affirme aussi que les variétés précoces demandent des jours longs de 15 à 17 h : phrase non reprise en entrée, faute de l'avoir recoupée dans une source primaire (la réponse de la tubérisation à la photopériode est à sourcer). *Il manque* : la tubérisation (§3.5), un organe souterrain multiple (plusieurs tubercules par plante) et sa coupe de sol.

### 2.4 Légumes-feuilles et bulbes

**Laitue : montée en graine.** La laitue monte l'été en une hampe de 30-100 cm [`lactuca_sativa:dewiki_bolting_height`]. **Aucun seuil chiffré** de photopériode ou de chaleur pour la montée n'a été lu : c'est le premier manque de ce groupe. La forme du modèle est celle du §3.2 (photopériode) et du §3.1 (temps thermique), avec des seuils à trouver.

**Chou : vernalisation.** Bisannuelle en rosette [`brassica_oleracea:frwiki_life_cycle`] ; des périodes prolongées hors de 4-24 °C peuvent provoquer une montée prématurée [`brassica_oleracea:enwiki_growth_temp`]. Besoin de vernalisation non chiffré dans les sources lues.

**Poireau.** Bisannuelle de 60-80 cm [`allium_ampeloprasum:dewiki_life_cycle`], récoltée 5 à 7 mois après la plantation [`frwiki_planting_to_harvest`] : le seul légume qui passe l'hiver en place au potager, d'août à février [`allium_ampeloprasum:civam_harvest`, `civam_harvest_winter`].

**Oignon : bulbaison photopériodique.** Les oignons européens « de jours longs » ne forment leurs bulbes qu'après 14 h de jour ; les types intermédiaires après 12-13 h ; les types de jours courts après 11-12 h [`allium_cepa:enwiki_long_day`, `enwiki_intermediate_day`, `enwiki_short_day`]. À Rennes (48,07° N), la durée du jour astronomique dépasse 14 h du 23 avril au 20 août et culmine à 16,1 h au solstice (calcul par nous avec la formule de `climate::photoperiod_h`) : un oignon de jours longs y bulbe en été, un oignon de jours courts y bulbe dès le printemps, trop petit. C'est un cas d'école pour le jeu. Montée en graine après deux semaines vers 6 °C [`allium_cepa:dewiki_vernalisation`].

**Ail.** Multiplication végétative par caïeux, 10-20 par bulbe [`allium_sativum:enwiki_cloves`] ; planté en octobre-novembre, récolté en avril-juin [`allium_sativum:civam_*`].

### 2.5 Légumineuses : nodosités et sol

Le pois couvre environ 70 % de ses 250 kg N/ha par la fixation [`lathyrus_oleraceus:frwiki_n_fixation_share`, `frwiki_n_need`] ; la féverole laisse jusqu'à 125 kg N/ha à la culture suivante [`vicia_faba:dewiki_n_residual`]. Les nodosités du haricot se développent au mieux à 25-30 °C [`phaseolus_vulgaris:frwiki_nodule_temp`] ; STICS donne au pois un plateau de fixation entre 15 et 25 °C de sol [`lathyrus_oleraceus:stics_tempnod`]. *Il manque* : un **pool d'azote minéral** dans le sol (§3.8). C'est la condition de la rotation (§4).

---

## 3. Processus physiologiques nouveaux

Chaque processus est donné avec sa forme mathématique, ses paramètres par espèce, et la manière de le brancher sans changer les arbres. Les formes viennent de STICS (lu) parce qu'il est français, documenté en accès libre, paramétré pour plusieurs espèces de la liste, et qu'il travaille au pas journalier comme `sim.rs`.

**Règle commune de neutralité** (reprise de l'arc fleurs, §4.1) :
1. tout bloc nouveau porte `#[serde(default)]` et un défaut qui reproduit exactement le comportement actuel ;
2. le code nouveau ne tourne que si le trait n'est pas neutre ; **aucune expression existante n'est réécrite** (par exemple `f_t` reste écrit à l'identique pour un génome sans bloc `crop`, même ordre des opérations flottantes) ;
3. aucun tirage nouveau dans les flux aléatoires existants (nouveaux flux `S_SOW`, `S_GERM`, `S_FRUIT`) ;
4. l'état nouveau vit dans une structure à part, `Option<CropState>` et `Option<SoilExtra>`, hors de `Phenology` et de `Node`, et n'entre dans `hash_settled` que si elle est `Some` ;
5. preuve : `cargo run -p dendro-core --release --example state_hash -- --years 100 --seed 42` identique au bit près pour les 22 arbres, avant et après chaque lot.

### 3.1 Temps thermique et stades BBCH

**Forme (STICS Eq. 3.2, lu).** Unité de développement du jour, à partir de la température `T` (moyenne journalière ; STICS prend la température de culture, nous prendrons l'air) :

```
udev(T) = 0                                si T ≤ tdmin
        = T - tdmin                        si tdmin < T < tdmax
        = (tdmax - tdmin) (T - tcxstop) / (tdmax - tcxstop)   si tdmax ≤ T < tcxstop
        = 0                                si T ≥ tcxstop
```

Le stade suivant est atteint quand la somme depuis le stade précédent dépasse un seuil propre à l'espèce. STICS définit une suite de stades (levée `lev`, accélération foliaire `amf`, indice foliaire maximal `lax`, floraison `flo`, début de remplissage `drp`, maturité `mat`), avec des seuils `stlevamf`, `stamflax`, `stlevdrp`, `stflodrp`, `stdrpmat` (°C·j). Exemples lus : pois 684 °C·j de la levée à la floraison (base 0 °C) [`lathyrus_oleraceus:stics_lev_flo`] ; tomate 270 °C·j (base 10 °C) [`solanum_lycopersicum:stics_lev_flo`] ; laitue 356 °C·j de la levée à l'indice foliaire maximal (base 3,5 °C) [`lactuca_sativa:stics_lev_lax`].

**Le BBCH** (lu) code les stades par deux chiffres : le stade principal (0 germination, 1 feuilles, 2 pousses latérales, 3 élongation ou rosette, 4 organes récoltables végétatifs, 5 inflorescence, 6 floraison, 7 fruits, 8 maturité, 9 sénescence) et un stade secondaire 0-9. **Les stades STICS ne sont pas des stades BBCH** : la correspondance (`lev` ≈ BBCH 09, `flo` ≈ 65, `drp` ≈ 71 ou 40 pour la tubérisation, `mat` ≈ 89) est une table de traduction du jeu, pour l'affichage, à écrire espèce par espèce.

**Paramètres par espèce.** `tdmin`, `tdmax`, `tcxstop` (°C) et une liste de stades `(code BBCH, seuil en °C·j depuis le stade précédent)`. Valeurs lues : 18 entrées STICS (7 `base_temp_development_c`, 6 `max_temp_development_c`, 5 `thermal_time_stage`).

**Branchement.** Le compteur part du **jour de semis ou de plantation** (une action du jardinier, §4), pas de `forcing_start_doy`. C'est un nouvel état `CropState { stage, dev_sum, … }`, absent des arbres. `phenology.rs` est inchangé ; le module nouveau `crop.rs` lit la même météo journalière (`Weather`).

### 3.2 Photopériode

**Forme (STICS Eq. 3.3, lu).** Facteur de ralentissement du développement :

```
rfp = (1 - sensiphot) (P - phosat) / (phosat - phobase) + 1,   borné à [sensiphot, 1]
```

avec `P` la photopériode du jour. `phobase < phosat` : plante de jours longs ; `phobase > phosat` : plante de jours courts. Le développement du jour vaut `udev × rfp` entre la levée et le stade `drp`. Exemple lu : fraisier 8-13 h [`fragaria_ananassa:stics_photoperiod`].

**Seuils d'induction (tout ou rien).** Pour la bulbaison de l'oignon (≥ 14 h, 12-13 h, 11-12 h selon le type [`allium_cepa:enwiki_*_day`]) et l'induction florale du fraisier (< 13 h ou 16-17 h [`fragaria_ananassa:frwiki_*_induction`]), un seuil suffit : le stade « bulbaison » ou « induction » ne peut commencer que si `P` franchit le seuil (dans le bon sens), éventuellement pendant `n` jours consécutifs (`n` à sourcer).

**Attention à la définition.** `climate::photoperiod_h` donne la durée du jour astronomique (soleil à -0,833°). STICS compte jusqu'au soleil à -6° (crépuscule civil), soit 50 à 70 minutes de plus (§3.3.3 du livre). Un paramètre STICS doit être converti, ou bien on ajoute une fonction `photoperiod_civil_h` (même formule, angle -6°) **sans toucher** à l'existante, qui sert aux arbres.

**Paramètres.** `phobase_h`, `phosat_h`, `sensiphot` ; `induction_photoperiod_h` et son sens (`LongDay` / `ShortDay` / `Neutral`). Défaut : `Neutral`.

### 3.3 Vernalisation

**Forme (STICS Eq. 3.4, lu).** Valeur vernalisante d'un jour de température moyenne `T` :

```
jvi(T) = max(1 - ((tfroid - T) / ampfroid)², 0)
rfv    = (Σ jvi - jvcmini) / (jvc - jvcmini),   borné à [0, 1]
```

comptée depuis la germination. `rfv` multiplie le développement (une herbacée non vernalisée se développe plus lentement ; chez un ligneux, la dormance bloque tout : STICS Eq. 3.5, formule de Bidabe, que le moteur remplace déjà par Cannell & Smith pour les arbres). Exemple lu : fraisier, 30 jours vernalisants autour de 3 °C (± 4 °C) [`fragaria_ananassa:stics_jvc`, `stics_tfroid`].

**Wang & Engel 1998** et **Brooking 1996** sont les références de la consigne pour la vernalisation des céréales ; je ne les ai pas lus et n'en donne pas la forme (cités, non lus, à lire avant le lot P3). La parabole de STICS a l'avantage d'être lue et d'avoir des paramètres publiés pour une espèce de la liste (le fraisier) : je la recommande, quitte à la comparer ensuite à ces deux modèles. Les valeurs publiées pour la carotte (1-10 °C [`daucus_carota:dewiki_vernalisation`]) et l'oignon (6 °C pendant deux semaines [`allium_cepa:dewiki_vernalisation`]) se traduisent en `tfroid` et `ampfroid` : carotte `tfroid` = 5,5, `ampfroid` = 4,5 couvrent 1-10 °C (**traduction par nous**, à déclarer `estimated`).

**Lien avec l'arc fleurs.** L'arc fleurs propose `bolting_chill_days` (jours ≤ 5 °C, compteur de `phenology.rs`) pour la montaison de *S. sclarea*. Je propose de **remplacer ce compteur par la fonction de STICS** pour les deux arcs : un trait commun `vernalisation { tfroid_c, ampfroid_c, jvc_days, jvcmini_days }`, défaut `jvc_days = 0` (pas de besoin).

### 3.4 Allocation aux organes récoltés : indice de récolte

**Forme (STICS Eq. 8.4, lu).** Pour une culture déterminée, la part de la biomasse aérienne qui va aux organes récoltés croît linéairement depuis le stade `drp` :

```
ir(t) = min(vitircarb × (t - t_drp), irmax)
masse récoltée = ir × biomasse aérienne
```

Exemples lus : pois `irmax` 0,65, `vitircarb` 0,022 /j [`lathyrus_oleraceus:stics_irmax`] ; pomme de terre 0,85 et 0,018 /j [`solanum_tuberosum:stics_irmax`].

**Branchement.** Le moteur n'a pas de biomasse : il a un indice de productivité journalier `p_day` (sans unité). Deux choix :
- **(a) minimal** : la masse récoltée est `ir × Σ p_day × rue_equiv`, où `rue_equiv` (g de matière sèche par unité de productivité) est **calé par espèce** sur un rendement publié (`yield_t_ha`, 27 entrées pour 17 espèces). Pas de nouvelle physique ; chiffres honnêtement déclarés `calibrated`.
- **(b) propre** : un vrai bilan de biomasse par efficience d'utilisation du rayonnement (Monteith), prévu par la roadmap (M2, « Photosynthèse par le rayonnement ») : `ΔB = RUE × PAR × (1 - exp(-k LAI))`. C'est la forme de LINTUL et du module de biomasse de STICS (§4.3, non lu en détail).

Je recommande (a) pour le premier lot et (b) quand M2 l'apportera aux arbres. **Aucun des deux ne touche les arbres** : la masse récoltée est un état de `CropState`.

### 3.5 Tubérisation

**Forme proposée** (assemblage de sources lues, à déclarer comme tel) :
- la tubérisation commence au stade `drp` de STICS (450 °C·j base 2 °C après la levée [`solanum_tuberosum:stics_lev_drp`]), **à condition** que la minimale de la nuit reste sous 15 °C [`dewiki_tuber_night_temp`] : chaque nuit plus chaude retarde le stade d'un jour (règle simple, **à sourcer** : aucune loi dose-réponse n'a été lue) ;
- la croissance des tubercules suit l'indice de récolte (§3.4), multipliée par un facteur de température du sol trapézoïdal, optimal à 15-18 °C [`dewiki_tuber_soil_temp`] et nul sous 10 °C ou au-delà de 30 °C [`dewiki_growth_limits`] ;
- le nombre de tubercules par plante et leur répartition en taille : **non trouvés** (manque) ; le rendu tire leur nombre dans un flux propre.

**Stades affichés** : BBCH 40 à 49 [`bbch_tuber_initiation`].

### 3.6 Nouaison et croissance des fruits

**Forme pour les cultures indéterminées (STICS §8.1.2, lu).** Technique du « train de compartiments » (*boxcar train*, reprise de TOMGRO selon le livre) :
- chaque jour entre la floraison et la fin de nouaison, le nombre de fruits noués vaut `afruitpot × udev × nbinflo × densité × stress trophique × gel des fleurs` (Eq. 8.8) ;
- chaque cohorte traverse `nboite` compartiments en `dureefruit` unités de développement (tomate : 655 °C·j [`solanum_lycopersicum:stics_dureefruit`]) ;
- la croissance potentielle d'un fruit est la somme d'une exponentielle (division cellulaire) et d'une logistique (expansion), normalisée par la masse maximale `pgrainmaxi` (Eq. 8.11) ; la croissance réelle est cette demande multipliée par le rapport source/puits.

**Pour le jeu.** 5 à 10 compartiments par plante sont légers (quelques dizaines d'opérations par jour). Ils donnent exactement ce qu'il faut montrer : des fruits d'âges différents sur la même plante, un rapport source/puits qui fait avorter les dernières fleurs quand la plante est chargée, et une couleur de maturation par cohorte (§6.1).

**Température de nouaison.** Poivron : nouaison optimale à 16-32 °C [`capsicum_annuum:dewiki_fruit_set_temp`], chute des fleurs quand les nuits dépassent 24 °C [`dewiki_flower_drop_night`] ; haricot : avortement au-delà de 32 °C [`phaseolus_vulgaris:frwiki_heat_abortion`]. Forme : un facteur 0-1 sur `afruitpot`, trapézoïdal sur la température (de jour ou de nuit selon le trait).

**Masse d'un fruit.** Le trait existant `fruit_mass_g` est « informatif, sans coût carboné ». Il devient la masse maximale `pgrainmaxi` du modèle, **pour les génomes qui ont un bloc `crop`** seulement ; pour les arbres, rien ne change. Les masses lues sont rares (potiron, melon d'hiver) : premier manque à combler. Les valeurs `pgrainmaxi` de STICS pour la tomate et la vigne n'ont pas été reprises : le livre ne dit pas clairement s'il s'agit de matière sèche ou fraîche.

### 3.7 Gel et chaleur

**Forme (STICS §4.4.4.1, lu).** Pour chaque organe ou stade (plantule, jeune, adulte, fleurs et fruits), quatre seuils : début des dégâts `tdebgel`, 10 % de dégâts `t10`, 90 % `t90`, mort de la plante `tletale`. Le dégât est une interpolation par morceaux de la minimale du jour. Exemples lus : tomate, feuillage 0 / -4 °C, létale -5 °C [`solanum_lycopersicum:stics_frost_veg`, `stics_tletale`] ; pois, fleurs -4,5 / -6,5 °C, létale -25 °C [`lathyrus_oleraceus:stics_tgelflo`, `stics_tletale`] ; vigne -2 / -5 °C, létale -20 °C [`vitis_vinifera:stics_frost_veg`].

**Branchement.** Les traits existants `tolerances.frost_c` et `reproduction.flower_frost_c` restent ce qu'ils sont pour les arbres. Le bloc `frost` nouveau (`Option`) porte les quatre seuils par organe et n'est lu que s'il existe. Les dégâts d'une annuelle tuée par le gel (`tletale`) mettent fin à la culture : c'est le premier cas où le moteur tue une plante entière par le froid.

**Chaleur.** Le plafond `tcxstop` du développement (§3.1), les seuils d'avortement (§3.6), l'inhibition florale du fraisier au-delà de 26-30 °C [`fragaria_ananassa:frwiki_heat_inhibition`].

### 3.8 Fixation de l'azote et azote du sol

**Forme (STICS §6.2, lu).** Fixation potentielle `fixpot = propfixpot × fixmax`, où `propfixpot` (0-1) monte avec le temps thermique entre la formation et la sénescence des nodosités ; fixation réelle `fixpot × fxt × fxa × min(fxw, fxn)`, avec :
- `fxt` : trapèze de la température du sol (`tempnod1` à `tempnod4`, pois 0 / 15 / 25 / 35 °C [`lathyrus_oleraceus:stics_tempnod`]) ;
- `fxa` : part des couches de la zone nodulée qui ne sont pas anoxiques (le moteur a l'hypoxie par couche : `soil.rs::hypoxia`) ;
- `fxw` : part des couches au-dessus du point de flétrissement (le moteur a le REW par couche) ;
- `fxn` : inhibition par l'azote minéral du sol.

**Il manque un pool d'azote.** Proposition minimale (stylisée, déclarée comme telle) : `n_mineral_kg_ha` par couche dans un état de sol nouveau (`Option<SoilExtra>`), alimenté par la minéralisation (fonction de la matière organique, déjà dans `Horizon::organic_matter_pct`), par la fixation et les résidus, vidé par l'absorption des cultures et le lessivage avec l'eau drainée (le drainage existe dans la cascade). Le `nutrient_index` des arbres reste inchangé.

**Effet sur le sol et la rotation.** Les résidus d'une légumineuse rendent de l'azote à la culture suivante : jusqu'à 125 kg N/ha après la féverole [`vicia_faba:dewiki_n_residual`]. C'est mesurable au banc (entrée `n_residual_after_crop`) et visible pour le joueur (couleur de la planche suivante, rendement).

### 3.9 Germination, levée et température du sol

**Seuils lus (Harrington).** Minimum, optimum et maximum de germination (température du sol) et jours jusqu'à la levée à 10 et 20 °C pour 19 espèces de la liste. Le navet lève en 2 jours à 20 °C, le persil en 14, la tomate en 8, le panais en 14 [`*:harrington_emergence_20c`]. Ces couples (température, jours) se traduisent en **temps thermique de levée** au-dessus du minimum de germination : par exemple carotte `1/17` et `1/7` par jour à 10 et 20 °C, base 4,4 °C [`daucus_carota:harrington_*`] → 17 × 5,6 ≈ 95 °C·j et 7 × 15,6 ≈ 109 °C·j : deux estimations proches, signe que la forme linéaire tient (calcul par nous, à refaire espèce par espèce et à déclarer `calibrated`).

**Température du sol (STICS §10.2, lu, d'après McCann et al. 1991).** Amplitude journalière à la profondeur `z` :

```
ampl(z) = (Tmax - Tmin) × exp(-z × sqrt(7,272e-5 / (2 × diftherm)))      diftherm = 5,37e-3 cm²/s
tsol(z, t) = tsol(z, t-1) - (ampl(z)/ampl(0)) × (T(t-1) - Tmin(t)) + 0,1 × (T(t-1) - tsol(z, t-1)) + ampl(z)/2
```

C'est une récurrence journalière par couche, très bon marché. Elle sert à la germination, à la tubérisation (§3.5), à la fixation (§3.8) et au paillage (§4).

**Branchement.** `tsol` est un état de `SoilExtra` (nouveau), calculé seulement si une culture est en place, ou toujours mais **hors du hachage** et sans effet sur les arbres. À terme il pourra servir aux racines des arbres (M2), dans un lot qui assumera le changement de hachage.

### 3.10 Eau : coefficient cultural

**Forme (FAO-56, lu).** `ETc = Kc × ETo`, avec un `Kc` par morceaux : `Kc ini` pendant la phase initiale, montée linéaire pendant le développement, `Kc mid` à mi-saison, descente vers `Kc end` en fin de cycle. Le moteur calcule déjà l'ETP de Hargreaves (FAO-56 Eq. 52) : il ne manque que la courbe `Kc(stade)` et la fraction `p` (stress quand l'eau extractible tombe sous `(1 - p)` de l'eau totale disponible, c'est-à-dire `REW < 1 - p`, BILJOU et FAO-56 décrivent la même chose). 93 coefficients Kc (30 espèces) et 30 profondeurs racinaires FAO sont lus.

**Branchement.** `SoilColumn::step(precip, pet, leaf, season)` reçoit une demande qui dépend de `leaf` ; pour une planche, `pet × Kc` remplace cette demande. Appel séparé, arbres inchangés.

### 3.11 Ce qui est réaliste sur un i5-3570K

| Approche | Exemple | Coût par plante et par jour | Usage proposé |
|---|---|---|---|
| Modèle de couvert 1-D au pas journalier (temps thermique, LAI, biomasse, indice de récolte) | STICS, LINTUL/SIMPLACE (cités) | quelques centaines d'opérations ; un siècle de culture en millisecondes | **toutes les annuelles et bisannuelles**, simulées par **planche** (une densité, un état) |
| Train de compartiments de fruits | STICS (lu), TOMGRO (cité) | 5-10 compartiments | tomate, poivron, aubergine, cucurbitacées, fraisier, vigne |
| Modèle par organe (feuille par feuille) | CROPGRO (DSSAT, cité), TOMSIM (cité) | élevé, horaire chez certains | **non** : trop fin pour l'apport au joueur |
| Modèle par bourgeons (Palubicki, l'existant) | `growth.rs` | celui d'un arbre jeune | **pérennes ligneux** seulement : vigne, framboisier, groseilliers, myrtille arbustive |

Une planche de 30 laitues coûte un seul état de couvert : la forme de chaque laitue est **dessinée** à partir de l'état (LAI, stade, masse), avec une variation par plante tirée dans un flux propre (§6). Un potager de 20 planches et 6 pérennes reste sous le coût d'un seul chêne de 150 ans. Budget à vérifier par un test `performance_garden_10_years` (lot P1).

---

## 4. Le jardinier

Chaque action est **un événement daté du journal rejouable** (`LogEvent`, `pruning.rs`), comme une coupe : elle écrit une entrée de la simulation et ne contourne jamais le modèle. Une partie rechargée rejoue les mêmes actions et retrouve le même état (déterminisme de M0).

| Action | Écrit dans la simulation | Lu par | Ce que le joueur voit |
|---|---|---|---|
| **Semis** (date, densité, profondeur) | crée `CropState` sur une planche : densité (plants/m²), jour 0 du temps thermique | germination (§3.9), couvert | levée plus ou moins rapide selon le sol ; semis trop tôt = graines qui pourrissent (jours sous le minimum de germination) |
| **Repiquage** (date, âge du plant) | crée une culture déjà au stade « plant » (temps thermique initial) | gel (§3.7) | repiquer une tomate avant le 15 avril-15 mai [`solanum_lycopersicum:frwiki_transplanting`] expose au gel tardif |
| **Paillage** (matière, épaisseur) | sur la planche : évaporation du sol réduite, amplitude de `tsol` réduite | `soil.rs` (évaporation), §3.9 | sol plus frais l'été, plus humide ; coefficients **à sourcer** (STICS traite les paillis, §10.3, non lu en détail) |
| **Arrosage** (mm, date) | apport d'eau à la couche de surface, comme une pluie | bilan BILJOU | REW remonte ; le banc peut comparer avec FAO-56 (p, Kc) |
| **Tuteurage, palissage** | `support` (hauteur, angle) | croissance des pérennes ; Kc de la planche | FAO-56, note 2 de la table 12 : sur tuteurs de 1,5-2 m, Kc mid passe à 1,20 pour la tomate [`solanum_lycopersicum:fao56_kc_mid_staked`] : le tuteur se lit dans l'eau consommée |
| **Taille** : gourmands de tomate | supprime une unité sympodiale ou un bourgeon axillaire (compteur du couvert) | §2.2, §3.6 | moins de fruits, plus gros (rapport source/puits) ; l'effet chiffré n'a pas été lu |
| **Taille** : vigne (Guyot), framboisier, groseilliers | coupes de `pruning.rs` (existant) | modèle par bourgeons | nombre d'yeux laissés → nombre de grappes (STICS : 13-20 grappes par cep [`vitis_vinifera:stics_nbinflo`]) |
| **Récolte** | retire les organes mûrs (masse, nombre) de `CropState`, les met dans l'inventaire | inventaire, banc | rendement en kg, comparé aux rendements publiés |
| **Rotation** | la planche garde son état de sol (azote, `tsol`) d'une culture à l'autre | §3.8 | une légumineuse avant un chou : plus d'azote disponible |
| **Association de cultures** | deux cultures sur la même planche | partage de la lumière (dominante et dominée, STICS §2.2.3) et de l'eau | voir ci-dessous |
| **Conservation de semences** | prélève des graines mûres d'une plante simulée, avec ses traits | **laboratoire de *Seed Master*** (M6) | voir ci-dessous |

**Associations : ce qui est prouvé, ce qui est mythe.**
- *Prouvé et modélisé* : l'association **céréale-légumineuse** (pois-orge) a un rendement relatif total (LER) supérieur à 1 pour la matière sèche et l'azote dans les essais de Corre-Hellou et al. 2009, que STICS simule (livre STICS §14 et §2.2.3, lu) : la légumineuse fixe davantage parce que la céréale épuise plus vite l'azote minéral du sol. C'est exactement le mécanisme du §3.8 (`fxn`).
- *Non vérifié* : les tableaux populaires d'« amies et ennemies » (tomate et basilic, carotte et poireau contre les mouches, etc.). **Aucune source primaire lue** ne les confirme ni ne les infirme. Règle du jeu : une association n'a d'effet que par un mécanisme simulé (lumière, eau, azote) ; les autres affirmations apparaissent dans le journal comme « croyance de jardinier, non démontrée », avec un renvoi aux sources quand elles seront lues. **À sourcer** avant d'écrire une bulle.

**Conservation de semences : le lien avec le laboratoire.** La reproduction des arbres existe déjà (fruits, masting). Pour le potager, garder des graines suppose :
1. de **laisser monter** la plante : une bisannuelle (carotte, chou, poireau, oignon) ne donne ses graines que la 2e année, après vernalisation (§3.3) ; la FAO compte 275 jours pour une culture d'oignon porte-graine [`allium_cepa` : ligne « Onion (seed) » de la table 11, non reprise en entrée] ;
2. de connaître le **mode de pollinisation** (autogame ou allogame) : il décide si les graines « restent fidèles ». **Non sourcé ici** : c'est une entrée à ajouter par espèce (`pollination_syndrome` existe déjà dans l'arc fleurs) ;
3. que chaque graine porte un **génome** (les traits de l'espèce avec une variation), ce que prévoit M6 : héritabilité par trait, croisement intra-spécifique, mutation bornée par les plages publiées. Les fichiers de validation donnent ces plages : par exemple trois types photopériodiques d'oignon, des seuils de bulbaison de 11 à 14 h [`allium_cepa:enwiki_*_day`], sont la matière d'une sélection réaliste (un oignon « de jours courts » sélectionné pour Rennes ne bulbera pas à temps : c'est un échec lisible).

---

## 5. Traits de génome à ajouter

Règles : celles de l'arc fleurs (§4.1 de `docs/fleurs/conception.md`). Chaque bloc est un `Option` ou porte `#[serde(default)]` ; le défaut neutre laisse les 22 arbres identiques au bit près.

### 5.1 Traits partagés avec l'arc fleurs (à écrire une seule fois)

| Trait | Arc fleurs | Usage potager | Défaut neutre |
|---|---|---|---|
| `habit.life_cycle` (`Polycarpic`, `Monocarpic { min_age_years }`, `Annual`) | oui | annuelles, bisannuelles, montée en graine | `Polycarpic` |
| `habit.max_stems`, `basal_shoot_rate`, `sucker_rate`, `sucker_distance_m`, `layering`, `self_support` | oui | groseilliers, framboisier, ronce | 1 ; 0 ; 0 ; 0 ; 0 ; 1 |
| `habit.rosette_internode_factor`, `perennating_bud_height_m`, `secondary_growth` | oui | fraisier, légumes-feuilles, herbacées | 1 ; `None` ; `true` |
| `habit.leaves_per_node`, `stem_section` | oui | basilic (Lamiacée) | 1 ; `Round` |
| `reproduction.bloom_window_doy`, `bloom_flushes_max`, `fruit_overwinter` | oui | fraisier remontant, framboisier remontant | (40, 200, 170) ; 1 ; 0 |
| `floral.*` (inflorescence, position, séquence, gabarits de fleur) | oui | fleurs de fraisier, de tomate, de courge | `Cluster`, etc. |
| `vernalisation { tfroid_c, ampfroid_c, jvc_days, jvcmini_days }` | **remplace `bolting_chill_days`** (proposition) | carotte, chou, oignon, fraisier ; montaison des sauges bisannuelles | `jvc_days = 0` |
| `SpeciesCategory` : + `Shrub`, `Herb` (fleurs) ; + `Vegetable`, `SmallFruit` (potager) | oui | menus | inchangé pour les 22 |

### 5.2 Traits propres au potager

**Bloc `crop` (nouveau, `Option<CropTraits>`, absent = arbre ou arbuste au modèle par bourgeons)**

| Champ | Type | Unité | Exemple lu | Rôle |
|---|---|---|---|---|
| `tdmin_c`, `tdmax_c`, `tcxstop_c` | `f32` | °C | tomate 10 / 30 [`solanum_lycopersicum:stics_tdmin`, `stics_tdmax`] | développement (§3.1) |
| `tcmin_c`, `tcmax_c` | `f32` | °C | tomate 10 / 33 [`stics_tcmin`] | croissance (remplace `f_t` pour la culture seulement) |
| `stages` | `Vec<(u8, f32)>` | (code BBCH, °C·j) | pois : floraison à 684 °C·j [`lathyrus_oleraceus:stics_lev_flo`] | stades (§3.1) |
| `photoperiod { phobase_h, phosat_h, sensiphot, civil_twilight }` | struct | h ; 0-1 ; bool | fraisier 8 / 13 [`fragaria_ananassa:stics_photoperiod`] | §3.2 |
| `induction { stage, photoperiod_h, direction, temp_max_c }` | struct | — | oignon ≥ 14 h ; fraisier < 13 h et ≤ 15 °C | bulbaison, induction florale |
| `germination { tmin_c, topt_c, tmax_c, gdd_emergence }` | struct | °C ; °C·j | carotte 4,4 / 26,7 / 35 °C [`daucus_carota:harrington_*`] | §3.9 |
| `kc { ini, mid, end }`, `depletion_p` | `f32` | – ; 0-1 | laitue 0,7 / 1,00 / 0,95 ; 0,30 [`lactuca_sativa:fao56_*`] | §3.10 |
| `root_depth_max_m`, `root_growth_m_per_gdd` | `f32` | m ; m/°C·j | laitue 0,3-0,5 m [`lactuca_sativa:fao56_root_depth`] | racines d'une culture (sans architecture) |
| `harvest { organ, irmax, vitircarb_per_day, rue_equiv }` | struct | énum. ; 0-1 ; /j ; g/unité | pomme de terre `Tuber`, 0,85, 0,018 [`solanum_tuberosum:stics_irmax`] | §3.4 ; `organ` : `Fruit`, `Seed`, `Root`, `Tuber`, `Bulb`, `Leaves`, `Head` |
| `fruit_growth { dureefruit_gdd, nboite, afruitpot, nbinflo, set_temp_c: (f32, f32), abortion_night_c }` | struct | °C·j ; – ; °C | tomate 655 °C·j, 6 inflorescences [`solanum_lycopersicum:stics_dureefruit`, `solanum_lycopersicum:stics_nbinflo`] | §3.6 |
| `tuberisation { max_night_c, soil_opt_c: (f32, f32) }` | struct | °C | 15 °C ; 15-18 °C [`solanum_tuberosum:dewiki_tuber_*`] | §3.5 |
| `frost { tdebgel_c, by_organ: [(Organ, t10, t90)], tletale_c }` | struct | °C | tomate 0 ; feuillage 0 / -4 ; -5 [`solanum_lycopersicum:stics_frost_veg`] | §3.7 |
| `n_fixation { fixmax_kg_ha_day, tempnod_c: [f32; 4], residue_n_kg_ha }` | struct | kg N/ha/j ; °C ; kg N/ha | pois 0 / 15 / 25 / 35 °C [`lathyrus_oleraceus:stics_tempnod`] | §3.8 |
| `growth_habit` | énum. | `Upright`, `Bush`, `Trailing`, `Twining { trigger_temp_c }`, `Tendril`, `Rosette`, `Sympodial { units: Option<u8> }` | haricot volubile à 30 °C [`phaseolus_vulgaris:frwiki_twining_trigger`] | rendu ; support |
| `soil_ph { min, opt_low, opt_high, max }` | struct | pH | myrtille arbustive 4,5-5,5 [`vaccinium_corymbosum:enwiki_soil_ph`] | §2.1 ; **utile aussi aux arbres plus tard** (hors lot) |

**Traits existants dont le sens s'étend** (pour les génomes qui ont un bloc `crop` seulement) : `fruit_mass_g` devient la masse maximale d'un fruit ; `fruit_color_unripe` et `fruit_color_ripe` pilotent la couleur par cohorte ; `typical_lifespan_years` pour le banc : une culture de 35 jours (§7, lot P0).

**Traits de rendu des fruits et légumes** (lus par Godot seulement, bloc `produce`, `#[serde(default)]`) :

| Champ | Type | Défaut | Rôle |
|---|---|---|---|
| `shape` | énum. `Sphere`, `Ellipsoid`, `Ovoid`, `Pyriform`, `Elongated`, `Ribbed { lobes }`, `Taproot`, `Tuber`, `Bulb`, `Head`, `Bunch` | `Sphere` | profil de révolution (§6.1) |
| `size_cm` | `(f32, f32)` | (3, 3) | longueur, diamètre à maturité |
| `surface` | énum. `Smooth`, `Glossy`, `Bloom`, `Hairy`, `Netted`, `Achenes` | `Smooth` | matière (pruine de la myrtille, akènes de la fraise, broderie du melon) |
| `colour_ramp` | `Vec<(f32, [f32; 3])>` | [(0, vert), (1, `fruit_color_ripe`)] | couleur selon la maturité 0-1, interpolée en OKLCH comme les fleurs |
| `underground` | `bool` | `false` | dessiné dans la coupe de sol |

---

## 6. Rendu Godot (machine cible : Radeon HD 7950)

Mêmes principes que l'arc fleurs (§5) : le cœur exporte des **instances**, Godot dessine des `MultiMeshInstance3D`, le shader anime ; rien n'est reconstruit sur le processeur d'un jour à l'autre.

### 6.1 Fruits et légumes procéduraux

- **Géométrie par profil de révolution.** Chaque forme (`produce.shape`) est un profil 2-D (rayon selon la hauteur) tourné autour de l'axe : sphère aplatie (tomate), ovoïde (prune, myrtille), poire, cylindre effilé (carotte, panais), bulbe (oignon), côtes (`Ribbed { lobes }` : potiron, tomate cœur-de-bœuf) par une modulation du rayon en `cos(lobes × θ)`. Un maillage de 8 × 6 sommets suffit au LOD0 (moins de 100 triangles) ; la taille vient de `size_cm` et de la masse simulée (le volume suit la masse à densité constante).
- **Formes composées.** Grappe de raisin et de groseilles (`Bunch`) : petites sphères instanciées le long d'un axe ; pomme de chou et de laitue (`Head`) : couches de feuilles en coquille, nombre selon la masse ; fraise : ovoïde avec une texture d'akènes et un calice.
- **Couleur et maturation.** La maturité de chaque cohorte (§3.6) indexe `colour_ramp` ; l'interpolation se fait en OKLCH dans le cœur (déterministe), comme pour les fleurs. Une tomate passe du vert au rouge par l'orange, un poivron du vert au rouge ou au jaune, une myrtille du vert au bleu pruiné.
- **Variation.** Taille et teinte tirées par fruit dans un flux propre (`S_FRUIT`) ; jamais deux tomates identiques.
- **Niveaux de détail.** LOD0 maillage (< 4 m) ; LOD1 imposteur pré-rendu (4-15 m) ; LOD2 teinte des cartes de feuillage (au-delà). Budget estimé : une planche de tomates de 10 pieds × 30 fruits = 300 instances, soit 30 000 triangles au LOD0 ; à mesurer avec `DENDRO_BENCH`.
- **Plantes de planche.** Les plantes d'une culture au modèle de couvert sont dessinées à partir de l'état (LAI, stade, hauteur, masse) : rosette (laitue, chou), touffe (carotte, poireau), buisson (haricot nain), tige tuteurée (tomate) ou rampante (courge). Un gabarit par `growth_habit`, déformé par l'état et la variation de chaque pied ; instancié.

### 6.2 La coupe du sol : racines, tubercules, bulbes

Le jeu a déjà un **bloc de sol en coupe** (`godot/scripts/soil_block.gd`, « iceberg »). Le potager y ajoute :
- les **organes souterrains** (`produce.underground`) : carotte et panais en profil de révolution plongeant, pomme de terre en tubercules instanciés le long des stolons, bulbes d'oignon et d'ail à moitié enterrés ;
- les **racines d'une culture** comme une densité par couche (le moteur a `SoilLayerState` et les touffes de racines fines) jusqu'à la profondeur simulée, que le banc compare à la FAO [`*:fao56_root_depth`] ;
- des **nodosités** sur les racines des légumineuses (petites sphères roses instanciées, nombre selon `propfixpot`) ;
- la **température du sol** par couche (§3.9) en dégradé de couleur, comme les calques Eau et Flux de l'interface.

### 6.3 Coût

Aucun maillage nouveau n'est reconstruit par image : les instances changent de position, de taille et de couleur par tampon. Le budget du lot P5 est de 60 images par seconde en vue libre avec 10 planches et 6 pérennes, mesuré sur la machine cible.

---

## 7. Planches et décors (Midjourney)

**Règles** : celles de la bible (`docs/jeu/conception.md` §5.2) et de l'arc fleurs (§6) : jamais de texte, **jamais le nom d'un artiste**, d'un studio ou d'une œuvre ; justesse botanique d'abord ; 3 ou 4 variantes, garder la plus juste. Les planches Midjourney sont des **illustrations de fiche**, la planche par code reste la référence (recommandation (a) de l'arc fleurs, décision du propriétaire en attente).

### 7.1 Planches par espèce (2:3)

**Bloc B-PLANCHE-POTAGER** (variante du B-PLANCHE des fleurs, pour montrer l'organe récolté) : `Scientific botanical plate of a cultivated food plant, fine ink line and transparent watercolour washes on warm cream laid paper, a single specimen shown life-size and centred with generous margins, flowering shoot with leaves, a separate flower, the harvested organ shown whole and in longitudinal section, accurate proportions and venation, natural colours, soft even daylight, no shadows on the paper, no text, no labels, no numbers`, puis `--ar 2:3 --v 7 --style raw --stylize 60` et le suffixe **NO** de la bible.

Description à coller après le bloc (tirée des fiches ; les détails de forme sans entrée chiffrée sont de la connaissance botanique générale et doivent être vérifiés à la réception) :

| Espèce | Description |
|---|---|
| *Fragaria × ananassa* | `low rosette of trifoliate toothed leaves on long hairy stalks, a runner with a rooting daughter plant, white five-petalled flowers with a yellow centre, a red conical strawberry with seeds on its surface and green calyx, a section showing the white flesh` |
| *Rubus idaeus* | `upright cane with pinnate leaves white beneath, small white flowers, red raspberries made of many small drupelets, one fruit pulled off its conical white receptacle, a first-year green cane and a second-year brown fruiting cane` |
| *Rubus fruticosus* | `arching prickly bramble cane with palmate five-leaflet leaves, white to pale pink flowers, clusters of blackberries from green through red to glossy black, the cane tip rooting into the soil` |
| *Ribes rubrum* | `woody shoot with lobed maple-like leaves, hanging strings of small translucent red currants, small greenish flowers on a pendent raceme` |
| *Ribes nigrum* | `woody shoot with aromatic lobed leaves, short hanging strings of black glossy currants, small bell-shaped purplish-green flowers` |
| *Ribes uva-crispa* | `spiny woody shoot with small lobed leaves, a single large translucent green gooseberry with veins and fine hairs, a small reddish nodding flower` |
| *Vitis vinifera* | `grapevine cane with palmately lobed toothed leaves and a coiled tendril opposite a leaf, a compact bunch of round dark purple grapes with bloom, a tiny greenish flower cluster, a section of a berry with seeds` |
| *Vaccinium myrtillus* | `low green angular-stemmed dwarf shrub, small oval finely toothed leaves, nodding pinkish urn-shaped flowers, single round blue-black berries with a dusty bloom and a crown-shaped tip, a section showing purple flesh` |
| *Vaccinium corymbosum* | `upright shrub branch with elliptic leaves, clusters of white urn-shaped flowers, clusters of large light blue berries with bloom` |
| *Solanum lycopersicum* | `zigzag hairy tomato stem with pinnate leaves, a truss of yellow star-shaped flowers with reflexed petals, a truss of round tomatoes from green to orange to red, a section showing the locules and seeds in jelly` |
| *Capsicum annuum* | `branching stem with smooth oval leaves, a single white nodding flower, a blocky glossy bell pepper turning from green to red, a section showing the hollow interior and the seed core` |
| *Solanum melongena* | `stem with large lobed felted leaves and a few prickles, a violet star-shaped flower with yellow anthers, a glossy dark purple elongated aubergine with a spiny green calyx, a section of pale flesh with small seeds` |
| *Cucurbita pepo* | `bushy plant with large lobed rough leaves, a large yellow trumpet-shaped flower, a long dark green courgette with the flower still attached, a section of the pale flesh` |
| *Cucurbita maxima* | `trailing vine with large rounded leaves and a coiled tendril, a large yellow flower, a big round ribbed orange squash with a corky stalk, a section showing thick orange flesh and flat seeds` |
| *Cucumis sativus* | `climbing vine with angular hairy leaves and tendrils, small yellow flowers, a long green cucumber with small bumps, a section showing three seed chambers` |
| *Cucumis melo* | `trailing vine with rounded leaves and tendrils, small yellow flowers, a round melon with netted rind, a section of orange flesh and a central seed cavity` |
| *Phaseolus vulgaris* | `twining stem with trifoliate leaves, small white or pale lilac pea-like flowers, slender green pods, a pod opened to show kidney-shaped seeds, root nodules on the root` |
| *Lathyrus oleraceus* | `climbing stem with leaflets and branched tendrils, large leafy stipules, white pea flowers, a green pod split open showing round green peas, root nodules` |
| *Vicia faba* | `stiff square upright stem, grey-green leaves of oval leaflets, white flowers with a black spot on the wings, thick upright green pods, a pod opened to show large flat beans` |
| *Vicia lens* | `slender branched plant with small pinnate leaves ending in tendrils, tiny pale flowers, small flat pods with one or two lens-shaped seeds` |
| *Daucus carota* | `feathery finely divided leaves in a rosette, an orange tapering taproot shown whole and in section with its core, a separate flowering umbel of white flowers from the second year` |
| *Beta vulgaris* | `rosette of glossy leaves with red veins, a round deep red beetroot with a tapering tail, a section showing concentric pale and dark red rings` |
| *Raphanus sativus* | `small rosette of rough lobed leaves, a small round red radish with white tip, a section showing white flesh` |
| *Solanum tuberosum* | `leafy stem with pinnate leaves, a cluster of white or pale violet star-shaped flowers, below ground stolons carrying several tubers of different sizes, a section of a tuber showing the pale flesh` |
| *Pastinaca sativa* | `rosette of pinnate coarse leaves, a long creamy-white tapering root shown whole and in section, a separate yellow flowering umbel` |
| *Brassica rapa* | `rosette of rough lobed leaves, a flattened round root white below and purple above, a section of white flesh` |
| *Lactuca sativa* | `a loose head of soft wavy green leaves, a bolted plant with a tall leafy stalk and small yellow flower heads, a seed head with white pappus` |
| *Brassica oleracea* | `a dense round head of tightly wrapped waxy blue-green leaves, a section through the head showing the folded inner leaves and the core` |
| *Allium ampeloprasum* | `a tall leek with a long white shank and flat folded blue-green leaves in a fan, roots at the base, a section of the concentric layers` |
| *Allium cepa* | `hollow tubular leaves, a golden-brown round bulb with papery skin, a section of the concentric fleshy scales, a separate spherical umbel of white flowers` |
| *Allium sativum* | `flat narrow leaves, a white bulb with papery skin, the bulb split to show the cloves, a curled flowering stalk with small bulbils` |
| *Spinacia oleracea* | `rosette of smooth dark green arrow-shaped leaves, a bolted plant with small green flower clusters in the leaf axils` |
| *Ocimum basilicum* | `square stem, opposite glossy oval leaves, spikes of small white two-lipped flowers in whorls` |
| *Petroselinum crispum* | `rosette of tripinnate curled leaves, a thin white taproot, a separate umbel of small yellow-green flowers from the second year` |

Contrôle à la réception : nombre et forme des pièces florales, vrilles opposées aux feuilles chez la vigne, akènes **sur** la fraise, sections justes (loges de la tomate, cernes de la betterave). Une planche fausse est refusée, même belle.

### 7.2 Décors (16:9, bloc B-PAYSAGE de la bible, suffixes NO et P16)

Chaque décor garde une **zone vide** au tiers central bas, où le potager simulé est incrusté.

| Fichier | Prompt (après B-PAYSAGE) |
|---|---|
| `potager_clos` | `A walled kitchen garden in western France in early summer, old granite and schist walls with espaliered pear trees, raised beds of lettuces, leeks and staked tomatoes, a wooden wheelbarrow, gravel paths, soft morning light after rain, the centre-bottom third left as an empty freshly dug bed of dark soil` |
| `verger_haute_tige` | `An old orchard of tall apple and pear trees in a grazed meadow in autumn, fallen apples in the grass, a wooden ladder against a trunk, low mist, warm low sun, the centre-bottom third left as open short grass` |
| `vigne_coteau` | `A steep vineyard on a hillside of slate above a river in late September, rows of vines trained on wires and stakes, grapes ready for harvest, dry-stone terraces, a stone hut, golden afternoon light, the centre-bottom third left as an empty bare row between the vines` |
| `marche_couvert` | `An old covered market hall with an iron and wood roof in a French town on a summer morning, wooden stalls of tomatoes, courgettes, strawberries, onions and bunches of carrots in crates, people only as distant blurred shapes, the centre-bottom third left as an empty wooden trestle table` |
| `cellier` | `A cool vaulted stone cellar, shelves of stored potatoes, onions hanging in plaits, apples on wooden racks, carrots in a crate of sand, seed packets and glass jars of dried seeds on a table, a single shaft of daylight from a small window, the centre-bottom third left as an empty wooden shelf` |
| `planche_hiver` | `A kitchen garden in January in Brittany, frost on leeks and winter cabbages, straw mulch on empty beds, a cold frame with misted glass, pale low sun, the centre-bottom third left as an empty mulched bed` |
| `serre_tomates` (plus tard) | `The interior of an old glass greenhouse in July, tall tomato plants on strings, cucumbers climbing, warm humid light, the centre-bottom third left as an empty planting bed` |

---

## 8. Plan d'implémentation en lots

Chaque lot se termine par la même preuve : **`state_hash` identique pour les 22 arbres** (sortie publique et état interne), `cargo test` vert, CI grep anti-espèce vide, `docs/sources.md` à jour (sources, calibrations, écarts connus). Les noms de lots commencent par **P** (les fleurs utilisent **F**).

| Lot | Contenu | Critères de fin | Tests |
|---|---|---|---|
| **P0. Données** (ce travail) | 34 espèces, 34 fichiers de validation (566 entrées), conception ; `KNOWN_UNITS` : + `degC.day`, `t/ha`, `kg/ha` (autre agent) ; décisions de nom (§10) | `dendro-validate --check` sans autre erreur que les unités à ajouter ; `cargo test -p dendro-validate` vert une fois `KNOWN_UNITS` mis à jour | `reference_files_load_and_are_consistent` |
| **P1. Plomberie neutre du couvert** | `crop.rs` : `CropState`, temps thermique depuis le semis (Eq. 3.2), stades, couvert simple (LAI par stade), planche ; actions `Sow`, `Transplant`, `Harvest` dans `LogEvent` ; banc : durée pour les cultures courtes (jours, pas ans) | aucun RON d'arbre modifié ; 22 hachages identiques ; une laitue test lève, pousse et se récolte | test unitaire de l'Eq. 3.2 (valeurs du livre) ; `species_registry` ; `state_hash` avant/après ; test de rejeu d'un journal de semis (même hachage) ; `performance_garden_10_years` |
| **P2. Sol : température et azote** | `SoilExtra` : `tsol` par couche (Eq. 10.6-10.8), azote minéral stylisé, paillis, arrosage | arbres inchangés (état hors hachage tant qu'aucune culture n'est en place) ; amplitude de `tsol` atténuée avec la profondeur | test de l'Eq. 10.7 ; test de bilan d'azote (conservation) ; `state_hash` |
| **P3. Germination, photopériode, vernalisation, gel** | Harrington → temps thermique de levée ; Eq. 3.3 et 3.4 ; seuils d'induction ; gel à quatre seuils | carotte : levée en 7 j ± 2 à 20 °C de sol [`daucus_carota:harrington_emergence_20c`] ; oignon de jours longs : bulbaison à Rennes, pas en climat de 12 h ; fraisier : 30 jours vernalisants | tests unitaires ; banc (`emergence_days`, `bulbing_photoperiod_h`) |
| **P4. Organes récoltés** | indice de récolte (§3.4 a), train de fruits (§3.6), tubérisation (§3.5), racines charnues et bulbes | pomme de terre : rendement dans 25-44 t/ha [`solanum_tuberosum:frwiki_yield_europe_2024`, `dewiki_yield_germany`] (calé : `rue_equiv`) ; tomate de plein champ : fruits d'âges différents, couleur par cohorte | banc `yield_t_ha` (5 graines) ; tests de conservation de masse |
| **P5. Rendu** | profils de révolution, `produce`, MultiMesh, LOD, coupe de sol (organes, nodosités, `tsol`), plantes de planche par gabarit | 60 FPS en vue libre, 10 planches + 6 pérennes, HD 7950 | `DENDRO_BENCH`, `DENDRO_SHOT`, `DENDRO_SELFTEST` |
| **P6. Légumineuses et rotation** | fixation (Eq. 6.32-6.37), résidus, rotation, association céréale-légumineuse (lumière et azote) | pois : part fixée proche de 70 % [`lathyrus_oleraceus:frwiki_n_fixation_share`] ; une culture après féverole dispose de plus d'azote | tests ; banc `n_fixation_share`, `n_residual_after_crop` |
| **P7. Petits fruits pérennes** | dépend de F5 (genet multicaule) et F6 (pérennation) de l'arc fleurs : groseilliers, framboisier (tiges de 2 ans), ronce (marcottage, F7), fraisier (stolons), vigne (support, Guyot), myrtille (pH du sol) | framboisier : fructification sur les tiges de 2e année ; myrtille arbustive dépérit en sol calcaire | `tests/small_fruits.rs` (médiane de 5 graines) |
| **P8. Contenu** | 34 génomes RON (statut `measured`, `proxy`, `estimated`, `calibrated` par valeur), fiches `docs/species/`, planches | chaque espèce : RON, banc, planche, test de forme ou de rendement | `species_registry`, banc |
| **P9. Semences et laboratoire** (M6) | récolte de graines, mode de pollinisation, héritabilité des traits de culture (photopériode, précocité) | un oignon sélectionné sur 5 générations à Rennes bulbe plus tôt (test statistique) | tests de M6 |

Ordre recommandé : P1 → P2 → P3 → P4 (on récolte) → P5 (on voit) → P6, puis P7 après F5-F7, P8 au fil des lots, P9 avec M6.

---

## 9. Articulation avec l'arc fleurs

`docs/fleurs/conception.md` (sur `main`) prévoit les blocs `habit` et `floral`, les champs nouveaux de `reproduction`, les modules `stems.rs`, `perennation.rs`, `floral.rs` et les lots F0 à F9. Ce document **n'en duplique aucun** et s'y appuie.

### 9.1 Recouvrements

| Sujet | Arc fleurs | Arc potager | Décision proposée |
|---|---|---|---|
| Genet multicaule, rénovation basitone, drageons | forme A, `stems.rs`, lot F5 | groseilliers, framboisier, ronce, myrtille arbustive | **un seul module** (`stems.rs`) ; le potager ajoute seulement `stem_lifespan_years` (tiges bisannuelles) |
| Pérennation, rosette, montaison, cycle de vie | forme D, `perennation.rs`, lot F6 | toutes les bisannuelles et annuelles du potager | **un seul module** ; pour les cultures, la montaison est un **stade** du couvert (`crop.rs`), déclenché par les mêmes traits |
| Besoin de froid avant montaison | `bolting_chill_days` (jours ≤ 5 °C) | vernalisation de STICS (Eq. 3.4) | **remplacer** `bolting_chill_days` par le bloc commun `vernalisation` (§5.1) : paramètres publiés, même code |
| Liane, marcottage | forme E, lot F7 | ronce ; vigne (avec support) | **un seul module** ; le potager ajoute `support` |
| Floraison par l'architecture, remontance, fenêtre de floraison | `floral.rs`, `bloom_window_doy`, `bloom_flushes_max` | fraisier et framboisier remontants | **réutilisés tels quels** |
| Fruits gardés l'hiver | `fruit_overwinter` | cultures qui traversent le 31 décembre | le potager a besoin d'un **état de culture pluriannuel** (`CropState` ne se remet pas à zéro le 1er janvier) : même principe que `fruit_overwinter`, plus large |
| Feuilles opposées, tige carrée | `leaves_per_node`, `stem_section` | basilic | **réutilisés** |
| Couleur en sRGB, variation en OKLCH, flux propre | §3.2 | maturation des fruits (`colour_ramp`) | **même code de couleur** |
| Instances, MultiMesh, LOD, shader | §5 | fruits, légumes, plantes de planche | **même pipeline** ; gabarits nouveaux |
| Durée du banc pour les plantes courtes | décision 4 | cultures de 35 jours à 7 mois | **une seule règle** : durée en jours pour un génome à bloc `crop` ; en années sinon |
| Catégories du menu | `Shrub`, `Herb` | `Vegetable`, `SmallFruit` | une seule énumération |
| Observables | `life_cycle`, `growth_form`, `clonal_spread`, `flowering_doy`, `soil_ph_range`… | mêmes noms réutilisés, plus ceux de §FORMAT | une seule liste dans `FORMAT.md` |
| Planches Midjourney | B-PLANCHE, décision (a) ou (b) | B-PLANCHE-POTAGER | même décision pour les deux arcs |

### 9.2 Nomenclature commune proposée

1. **Formes de croissance** : une seule lettre par forme, A à I (§2) : A-E de l'arc fleurs, F-I du potager. Dans les fichiers de validation, l'observable `growth_form` porte la lettre et le nom (« F. rosette stolonifère »).
2. **Modules** : `stems.rs` (genets, tiges), `perennation.rs` (forme de vie, cycle), `floral.rs` (inflorescences) pour les fleurs ; `crop.rs` (couvert, stades, organes récoltés) et `soil_extra.rs` (température, azote) pour le potager. Pas de module par arc : un module par mécanisme.
3. **Blocs du génome** : `habit`, `floral`, `vernalisation` (communs) ; `crop`, `produce` (potager). Pas de préfixe d'arc dans les noms.
4. **Lots** : F0-F9 (fleurs), P0-P9 (potager) ; P7 dépend de F5-F7, P3 réutilise le bloc `vernalisation` qui doit exister avant F6.
5. **Unités** : celles de `KNOWN_UNITS` ; ce travail ajoute `degC.day`, `t/ha`, `kg/ha`.
6. **Dates** : mois → jours de l'année (1er janvier = 1, année non bissextile), écrites dans `conditions.extra`, comme les fleurs.

---

## 10. Décisions qui reviennent au propriétaire

1. **Noms des fichiers** (`especes.md`, « Décisions de nom ») : noms acceptés par WFO et GBIF (`lathyrus_oleraceus`, `vicia_lens`, `allium_ampeloprasum`) ou noms d'usage (`pisum_sativum`, `lens_culinaris`, `allium_porrum`) ; un génome par espèce ou par **groupe de cultivars** pour *Brassica oleracea* et *Beta vulgaris* ; agrégat *Rubus fruticosus* ou une microespèce.
2. **Deux moteurs de plante** : garder le modèle par bourgeons pour les pérennes ligneux et ajouter un **modèle de couvert** au pas journalier (STICS simplifié) pour les annuelles. Je le recommande pour le coût et la lisibilité ; c'est un changement d'architecture que la roadmap (M4, risques) avait annoncé.
3. **Biomasse** : rendement calé par espèce (`rue_equiv`, §3.4 a) en attendant M2, ou attendre la photosynthèse par le rayonnement de M2.
4. **Températures du sol et azote** dans `soil.rs` : hors hachage pour commencer (arbres inchangés), ou étendus aux arbres plus tard dans un lot qui change leurs hachages.
5. **`bolting_chill_days` → `vernalisation`** : remplacer le trait proposé par l'arc fleurs par la fonction de STICS, commune aux deux arcs.
6. **Associations de cultures** : n'en simuler que les mécanismes (lumière, eau, azote) et présenter le reste comme « non démontré » tant qu'aucune source n'est lue.
7. **Sources à ouvrir** : CTIFL, SEMAE (ex-GNIS), Agreste national, FAOSTAT (en panne), articles de la littérature horticole pour les sommes de températures, la montée en graine, la masse des fruits, la fixation d'azote. Accès de bibliothèque ou export de données à prévoir.
8. **Planches** : même décision que pour les fleurs (illustrations de fiche ou remplacement de la planche par code).
9. **Unités** : accepter `degC.day`, `t/ha` et `kg/ha` dans `KNOWN_UNITS`.

## Décisions prises (2026-11-29)

Le propriétaire a délégué ces choix. Les recommandations de §10 sont retenues :
- **Noms des fichiers** : les noms acceptés par WFO et GBIF (`lathyrus_oleraceus`, `vicia_lens`, `allium_ampeloprasum`), avec les noms d'usage en synonymes dans les fiches. *Brassica oleracea* et *Beta vulgaris* ont un génome par groupe de cultivars ; *Rubus fruticosus* reste un agrégat.
- **Deux moteurs de plante** : un couvert journalier par planche pour les annuelles, les bourgeons pour les pérennes.
- **Rendement** : une efficience calée par espèce (`rue_equiv`), déclarée « calibration » en attendant la photosynthèse de M2.
- **Température et azote du sol** : hors hachage d'abord. Les étendre aux arbres plus tard fera l'objet d'un lot à part.
- **Vernalisation** : le bloc commun `vernalisation` (STICS) remplace `bolting_chill_days` de l'arc fleurs.
- **Associations de cultures** : seuls les mécanismes sont simulés. Les tableaux d'« amies et ennemies » populaires sont affichés comme « non démontrés ».
- **Planches** : Midjourney fait des illustrations de fiche, à côté des planches dessinées par le code.
- **Unités** : `degC.day`, `t/ha` et `kg/ha` sont ajoutées à `KNOWN_UNITS`.

Reste à ouvrir les sources CTIFL, SEMAE, Agreste national et la littérature horticole.
