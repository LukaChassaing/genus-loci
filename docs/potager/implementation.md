# Arc « fruits et légumes » (potager) : ce qui est implémenté

Date : 2026-11-29. Compagnon de `docs/potager/conception.md` (la spécification) : ce document dit ce qui a été fait, lot par lot (P1 à P8 ; P9 hors périmètre), où, comment, et ce qui s'écarte de la conception. Les valeurs non lues des génomes sont dans `docs/potager/valeurs.md` (généré) ; les écarts au banc et les choix du moteur dans `docs/sources.md` (« Arc potager » et « Écarts connus »).

## Principe tenu : les 22 arbres et les 27 roses et sauges ne bougent pas

- Tous les blocs nouveaux du génome sont `#[serde(default)]` et ne sont pas sérialisés quand ils sont neutres (`crop`, `produce`, `soil_ph`, `habit.support_height_m`, `habit.runners`, `leaf.palmate`) ; le champ `ph` des horizons de sol est facultatif et n'est lu que par un génome qui a `soil_ph`.
- Le code nouveau ne tourne que pour un génome qui le demande : `Simulation::bed` (`Option<BedState>`) n'existe que pour un génome à bloc `crop` (et le modèle par bourgeons ne tourne alors pas) ; `ph_factor` n'est `Some` que pour un génome à `soil_ph` ; le palissage n'est lu que si `support_height_m > 0` ; plusieurs drageons par an seulement si `sucker_rate > 1` (en dessous, le tirage est exactement celui d'avant).
- L'état nouveau (planche, culture, sol de la planche) n'entre dans `hash_settled` que s'il existe.
- `SoilColumn::step` est découpé en `step_inner` avec deux demandes (arbre : formule BILJOU inchangée, opérations flottantes dans le même ordre ; planche : demandes FAO-56) ; le drainage par couche est noté (`drained`) sans rien changer au calcul.
- Flux aléatoires nouveaux : `S_PLANT` 60 (plantes d'une planche, dessin) et `S_FRUIT` 61 (fruits et organes, dessin). Les flux 0-5, 10-14, 20, 30-32, 40 et 50-54 étaient pris.
- Preuve : `examples/state_hash.rs` (100 ans, graine 42) donne pour les 49 espèces de la base exactement les mêmes lignes qu'avant le premier changement (comparaison par identifiant : le registre compte maintenant 83 espèces) ; `tests/tree_hashes.rs` vérifie les 22 arbres **et désormais les 27 roses et sauges** (valeurs prises sur la base 29fd6a8).

## Lots

| Lot | Fait | Où |
|---|---|---|
| P1 couvert | temps thermique STICS Eq. 3.2 depuis la levée, stades `lax`, `flo`, `drp`, `mat`, couvert, hauteur, racines ; planche et jardinier par défaut ; actions `Sow`, `Harvest`, `Clear`, `Water`, `Mulch`, `Stake`, `Auto` dans le journal rejouable (sauvegarde v3) ; durée du banc en années pour une planche | `crop.rs`, `sim.rs`, `pruning.rs`, `save.rs` |
| P2 sol | température du sol par couche (STICS §10.2), azote minéral stylisé à bilan fermé (minéralisation, résidus, lessivage, absorption), paillis, arrosage | `soil_extra.rs`, `soil.rs` |
| P3 levée, photopériode, vernalisation, gel | germination sur la température du sol (Harrington), STICS Eq. 3.3 (photopériode civile, `climate::photoperiod_civil_h`), seuils d'induction (bulbaison, tubérisation), vernalisation commune STICS Eq. 3.4 après phase juvénile, gel à quatre seuils (STICS §4.4.4.1) | `crop.rs`, `climate.rs` |
| P4 organes récoltés | indice de récolte STICS Eq. 8.4, efficience calée par espèce, train de fruits (STICS §8.1.2) avec régulation trophique, tubérisation limitée par la température du sol, racines charnues et bulbes | `crop.rs` |
| P5 rendu | instances de plantes par port et forme de feuille, organes par profil de révolution, coupe du sol (racines, tubercules sur stolons, nodosités), en-tête du HUD, planches illustrées | `crop_api.rs`, `garden_view.gd` |
| P6 légumineuses | fixation stylisée (STICS §6.2 : potentiel x température des nodosités x aération x min(eau, inhibition par l'azote du sol)), résidus, rotation par l'API `Simulation::sow(Some(id))` | `crop.rs`, `soil_extra.rs` |
| P7 petits fruits | 9 génomes au modèle par bourgeons ; palissage (`habit.support_height_m`), stolons aériens (`habit.runners`), réponse au pH (`soil_ph`, pH des 4 sols), feuilles palmées (rendu), mycorhize éricoïde | `growth.rs`, `stems.rs`, `sim.rs`, `crop.rs`, `proc_textures.gd` |
| P8 contenu | 34 génomes, banc, fiches `docs/species/`, planches branchées | `data/species/`, `dendro-validate/src/garden.rs`, `docs/` |

## Le modèle de couvert (`crates/dendro-core/src/crop.rs`)

Une **planche** (`BedState`) porte une culture à la fois (`CropState`), son sol (`SoilExtra`), le jardinier par défaut et l'historique des cultures (`CropRecord`). Le pas journalier (`Simulation::bed_day`, appelé par `step_day` à la place du modèle par bourgeons) :

1. température du sol par couche ;
2. eau : `ETc = Kc ETo` (FAO-56), Kc par morceaux (initial jusqu'à 10 % de couverture, développement jusqu'à `lax`, mi-saison, fin sur le dernier quart du cycle : correspondance déclarée des stades FAO sur ceux de STICS), partagée en transpiration (couvert) et évaporation du sol (sol nu, réduite par le paillis) ; stress sous `REW < 1 - p` ; le jardinier par défaut arrose 20 mm (estimé) quand la réserve facilement utilisable est épuisée ;
3. culture : gel, vernalisation, germination ou développement, stades, induction, montée d'une bisannuelle laissée en place, couvert, hauteur, racines, azote, production (`rue_equiv` x couverture x température x eau x azote x jour/14 h), organe récolté (indice de récolte ou train de fruits) ;
4. jardinier par défaut : sème au jour du génome (une fois par an), cueille les fruits mûrs chaque jour, récolte à maturité ; les résidus rendent une part de l'azote de la culture au sol.

Les génomes des cultures n'écrivent pas les blocs d'arbre (architecture, feuille, bois...) : `genome.rs` leur donne ceux du chêne comme **blocs inertes**, jamais lus par le modèle de couvert (commentaire dans le code et dans chaque RON).

## Traits du génome

| Bloc | Contenu |
|---|---|
| `crop` (`CropTraits`) | calendrier (`sowing_doy`, `transplant`), densité, seuils STICS (`tdmin`, `tdmax`, `tcxstop`), croissance (`tcmin`, `tcopt`, `tcmax`), germination (Harrington), stades (`stlevlax`, `stlevflo`, `stlevdrp`, `stdrpmat`), photopériode, induction, Kc et p (FAO-56), racines, hauteur, couverture, récolte (`organ`, `irmax`, `vitircarb`, `rue_equiv`), train de fruits, tubérisation, gel, azote et fixation, montée, phase juvénile de vernalisation, port, déclencheur volubile |
| `produce` (`ProduceTraits`) | dessin : forme (sphère, ovoïde, côtes, pivot, tubercule, bulbe, pomme, gousse, grappe...), taille, surface, rampe de couleur (OKLCH), souterrain, couleur des feuilles, organes par plante, forme des feuilles (`leaf_kind`) |
| `soil_ph` (`SoilPhTraits`) | trapèze de pH qui multiplie la productivité et la vigueur de la pousse |
| `habit.support_height_m`, `habit.runners`, `leaf.palmate` | palissage, stolons aériens, limbe palmé (rendu) |
| `GrowthForm` | F `StoloniferousRosette`, G `BiennialCanes`, H `TendrilClimber`, I `StorageOrgan` (étiquettes) |
| `SpeciesCategory` | `Vegetable` (« Légumes et aromatiques »), `SmallFruit` (« Petits fruits »), après les catégories existantes : les index des 49 espèces de la base ne changent pas |

Écarts à la conception §5 : `fruit_mass_g` est lu dans `crop.fruits.mass_g` (pas dans `reproduction`) ; le bloc `frost` porte un seul jeu de seuils pour le feuillage, plus un couple pour les fleurs ; `growth_habit` s'appelle `crop.habit` ; `twining_trigger_temp_c` est un champ de `crop` ; `induction` couvre aussi la nuit fraîche de la tubérisation ; la montée d'une bisannuelle a son bloc `bolting`.

## Génomes

- **25 cultures** (`docs/potager/outils/genomes.py`) : chaque valeur porte sa provenance dans le RON (`[id]` lu, `conv`, `calib`, `proxy`, `estimé`) ; le script vérifie que chaque `[id]` existe. Calage (`docs/potager/outils/calage.py`, examples `crop_calib.rs`) : (1) la somme de degrés-jours du cycle sur une durée publiée (cycle FAO-56 au mois de la source, ou durée française quand la FAO manque), semée à Rennes ; (2) l'efficience `rue_equiv` sur un rendement publié (la même statistique que le banc : médiane par graine puis médiane des graines) ; les espèces sans rendement prennent la moyenne des efficiences calées du même organe (feuilles et pommes : le poireau). La somme de germination est calée sur la durée de levée à 20 °C (Harrington) : la durée à 10 °C est le test.
- **9 petits fruits** (`docs/potager/outils/petits_fruits.py`) : gabarit de l'églantier (calé par l'arc fleurs), déclaré « proxy » ligne par ligne ; les valeurs changées portent leur provenance.
- `docs/potager/valeurs.md` liste toutes les valeurs non lues telles quelles (1 200 lignes environ).

## Banc (`crates/dendro-validate`)

- `measure::run_crop` : quatre ans de jardinier par défaut par graine ; `measure::crop_sown_on` : une culture semée à une date (cycles FAO d'un autre mois, récoltes d'automne).
- `garden.rs` : paramètres comparés comme tels (« indicatif »), rendements, dates, cycles, levée à température de sol constante, azote, bulbaison ; observables du potager des petits fruits (Kc, cycle, rendement : non modélisés au modèle par bourgeons). Une entrée citée par un commentaire `calib` d'un génome est comptée comme calage.

## Rendu (lot P5)

- `crates/dendro-godot/src/crop_api.rs` : `is_bed`, `get_bed_plants` (11 flottants par plante), `get_bed_produce` (13 par organe), `get_produce_traits`, `get_bed_info`, `get_soil_temperatures`, `garden_action` (journalisée et rembobinable comme une coupe) ; `get_leaf_palmate`.
- `godot/scripts/garden_view.gd` (`GardenView`) : gabarits construits une fois par espèce, `MultiMeshInstance3D` remplies quand l'état change (une fois par jour simulé au plus) : plantes (port x forme des feuilles : limbe plié à 6 segments, feuilles lobées, pennées, trifoliées, en ruban, finement divisées), tuteurs et rames, organes (profils de révolution 10 x 7, côtes en `cos(n θ)`, pomme, gousse aplatie, grappe de baies), racines (au plus 40 éventails, aucun pour une racine charnue), stolons des tubercules, nodosités (sphères roses, grossies pour être vues), bordure et terre de la planche, paillis. Le bloc de sol de `main.gd` englobe la planche (`root_envelope`) : on voit les organes souterrains par le coin découpé (`DENDRO_CAM=bedcut`).
- Accroches : `main.gd` (`add_child(GardenView.new(self))` ; l'auto-test de la section 11 saute les deux catégories nouvelles), `hud.gd` (en-tête : « planche · date · stade de la culture »), `plate_view.gd` (illustrations `res://art/potager/planche_<id>.webp`), `proc_textures.gd` (limbe palmé), `ui_selftest.gd` (7 en-têtes de catégorie au plus, format de sauvegarde v3, appel de `GardenSelftest`).
- Variables : `DENDRO_NO_POTAGER=1` (mesure « avant »), `DENDRO_CAM=bed|bedcut|produce`.

## Ce qui n'est pas fait

- Association céréale-légumineuse (conception §4, P6) : une planche ne porte qu'une culture ; la rotation est faite et testée.
- Interface du jardinier dans le HUD (semer une autre espèce, arroser, pailler) : les actions existent dans le cœur et l'API Godot (`garden_action`), sans boutons ; les boutons « Cernes », « Mécanique », « Taille » restent affichés pour une planche (sans effet utile).
- Imposteur pré-rendu (LOD1) : la mesure ne le demande pas (voir Performance).
- Les fruits en grappe des petits fruits sont dessinés en grappes de baies (`flower_mesh.gd`, `_bunch_fruit`) mais gardent le matériau des fruits de l'arc fleurs ; le fraisier et la vigne restent des silhouettes du modèle par bourgeons (voir « Écarts connus »).
- Semis d'automne par le jardinier par défaut (une seule culture par an, au jour du génome) ; la montée en graine de la laitue et de l'épinard (aucun seuil lu).

## Performance (2026-11-30, machine de l'utilisateur : i5-3570K, Radeon HD 7950)

Banc `DENDRO_BENCH=8 DENDRO_STATIC=1 DENDRO_VSYNC=0`, 1280 x 720, MSAA 2, mi-juillet ; « sans » = `DENDRO_NO_POTAGER=1` (la planche n'est pas dessinée). Le propriétaire utilisait la machine pendant la mesure (processus en priorité basse) : chiffres indicatifs.

| Scène | Sans | Avec |
|---|---|---|
| Chêne pédonculé, 100 ans (référence) | 198,9 images/s (5,03 ms ; GPU 4,78 ms) | — |
| Tomates (3 pieds tuteurés, ~130 fruits) | 522,8 images/s (1,91 ms) | 502,6 images/s (1,99 ms ; GPU 1,76 ms) |
| Carottes (230 pieds, feuillage divisé) | 463,9 images/s (2,16 ms) | 250,3 images/s (4,00 ms ; GPU 3,74 ms ; p99 4,9 ms) |
| Haricots (72 pieds, nodosités) | — | 351,0 images/s (2,85 ms) |
| Vigne palissée, 6 ans (modèle par bourgeons) | — | 470,3 images/s (2,13 ms) |

La planche la plus chère (carottes, avant allègement des pinnules : 7,2 ms) coûte maintenant ~1,9 ms de GPU. Le critère P5 (« 60 images/s avec 10 planches et 6 pérennes ») n'est pas mesurable tel quel : le jeu montre une simulation à la fois. Par addition, dix planches de carottes (le pire cas) feraient ~20 ms de GPU, soit environ 45 images/s : sous la cible ; une planche moyenne (tomates, haricots) coûte 0,2 à 1 ms. Le cœur : `performance_garden_10_years` (20 planches x 10 ans) tourne en 0,32 s (seuil 2 s).
