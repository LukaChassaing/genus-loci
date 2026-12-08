# Peintures optionnelles

Le jeu charge ces images au lancement (sans import Godot) si elles existent, sinon il peint
lui-même un fond procédural. Formats acceptés : `.png`, `.jpg`, `.jpeg`, `.webp`.

| Nom (sans extension) | Usage |
|---|---|
| `title_backdrop` | Écran titre, 16:9 (depuis le 2026-12-06 : Clairsève au printemps, la serre-atelier en fleurs, peinte dans ChatGPT dans le style des planches, claire et colorée). Sujet à gauche (~65 %), tiers droit plus sombre et calme (le menu s'y pose). Recadrage « cover », jamais étiré. |
| `setup_backdrop` | Écran de préparation de l'Arboretum, 16:9. |
| `pause_backdrop` | Menu pause, 16:9, facultatif. Absent : vue du jeu floutée et assombrie. |
| `atelier/atelier_serres` | L'atelier des serres, 16:9 : à gauche les serres de Line, au centre l'étagère des graines et la table du simulateur, à droite la terrasse du verger de Carl, devant le banc du laboratoire. Les points cliquables sont placés sur cette image (`scripts/atelier/atelier_screen.gd`, `POIS`). Généré dans ChatGPT le 2026-12-06 dans le style des planches ; de petits signes illisibles sur l'écran du simulateur ont été effacés (règle : pas de texte). Absent : fond vert uni. |
| `concours/pres_printemps` | Écran du concours, 16:9 : les Prés au printemps, les stands du concours, Clairsève au loin. Généré dans ChatGPT le 2026-12-06 dans le style des planches (références de style : `recit/v2/references/ref_haies_2250.jpg` et `ref_ferme_1950.jpg`), sans texte ni logo. Absent : fond vert uni. |

Les planches botaniques (écran « Planches ») sont entièrement dessinées par le code : aucune image n'est nécessaire.
| `atelier/serres`, `atelier/verger`, `atelier/grainotheque` | Les planches des serres de Line (six planches de culture), du verger de Carl (cinq places) et de la grainothèque, 16:9, tiers droit calme pour le panneau latéral. Les emplacements cliquables sont posés sur ces images (`data/atelier/partie.json`, `emplacements`). Générées dans ChatGPT le 2026-12-06, même conversation et même style que l'atelier. |
| `atelier/portrait_line`, `atelier/portrait_carl` | Portraits de l'interface : `personnages/line.jpg` et `personnages/carl.jpg` (en jardiniers, 2026-12-08) recadrés au visage. |
| `icones/*.png` | Seize icônes peintes (médaillons détourés, 96 px) : temps, crédits, réputation, semaine, température, arroser, pailler, récolter, tailler, semer, planter, arracher, fleur, fruit, gel, vigueur. Découpées d'une planche générée dans ChatGPT le 2026-12-06, sans texte. Absentes : un glyphe les remplace (`scripts/atelier/atelier_icons.gd`). |
| `atelier/serres_vide`, `atelier/verger_vide` | Les serres et le verger **vides** (terre nue, bacs vides) : le jeu y pose les vraies plantes dessinées par le moteur. Emplacements, terre des planches (`sols`) et pieds des arbres (`pieds`) dans `data/atelier/partie.json`. |
| `atelier/simulateur`, `atelier/demandes`, `atelier/journal`, `atelier/bilan` | Les planches du simulateur (écran de verre vide où le jeu montre la plante), du tableau des demandes (notes vierges), du carnet (pages vierges où le jeu écrit) et du bilan (la terrasse au coucher du soleil). Zones d'écriture dans `scripts/atelier/atelier_screen.gd`. |
| `atelier/domaine_line`, `atelier/domaine_carl` | Les planches des domaines (2026-12-07) : les jardins de Line (potager, serre, jardin de fleurs) et le domaine de Carl (verger, forêt), pleines de cultures ; les cadres cliquables des zones sont dans `data/atelier/partie.json` (`domaines.*.cadres`). Les anciennes planches à emplacements (`serres`, `serres_vide`, `verger`, `verger_vide`) ne sont plus utilisées. |
| `atelier/laboratoire` | Le laboratoire de sélection, 16:9 : la paillasse au soleil (microscope, pinceaux de pollinisation, sachets sur les fleurs, boîtes de graines), un carnet vierge, la fenêtre sur la ville ; le jeu y pose le croisement (`LAB_BENCH`, `scripts/atelier/atelier_screen.gd`). Généré dans ChatGPT le 2026-12-07, même conversation et même style que l'atelier. |
| `atelier/labo_cooperative` | Le labo de la Coopérative (labo 2, voie de la Coopérative), 16:9, même cadrage que `atelier/laboratoire` : la paillasse de bois, l'éditeur de génome de laiton et son écran de verre, un enfumoir, des pots de tomates ; étagères de miel, de cadres de cire et de cagettes ; par la fenêtre, les ruchers, le potager et les tomates. Généré dans ChatGPT le 2026-12-09 avec `atelier/laboratoire` jointe comme modèle de style et de cadrage. Choisi par `partie.json` (`laboratoires`, `planches`). |
| `atelier/labo_conservatoire` | Le labo du Conservatoire (labo 2, voie du Conservatoire), 16:9, même cadrage : la vieille réserve de graines voûtée sous la bibliothèque, meubles à tiroirs, bocaux, sachets kraft aux étiquettes vierges, livres sans titre, épis séchés ; sur la paillasse, une loupe de laiton, des boîtes de graines, un herbier ouvert, l'éditeur de génome de laiton et de bois ; au fond, un soupirail cintré sur les vieux arbres. Généré dans ChatGPT le 2026-12-09, même conversation. |
| `atelier/labo_hesperides` | Le labo du Jardin des Hespérides (labo 3), 16:9, même cadrage : paillasse de pierre blanche polie, éditeur de génome blanc et laiton, cloches de verre sur de jeunes plants ; le simulateur en grand, écran de verre suspendu qui montre un arbre et ses racines ; à gauche, la vitrine des curiosités (fleur bleue, arbre fruitier nain, cerisier pleureur miniature) ; au fond, la baie vitrée sur le jardin en terrasses et les orangers. Généré dans ChatGPT le 2026-12-09, même conversation. |
| `personnages/*` | Les portraits des personnages du récit, 640 × 960 (2:3), buste sur fond gris chaud, peints au couteau. `line` et `carl` ont été repeints en jardiniers souriants à partir des références du canon visuel ; les sept autres (Paul Itique, Germaine Ation, Abel Yeille, Jeanne Étique, les jumeaux Haute-Tige, Simon Métrie, Ève Aluation) ont été peints dans ChatGPT le 2026-12-08 avec ces deux références jointes. Fiches et prompts : `docs/jeu/personnages/`. Pas encore utilisés par le jeu. |
| `paysages/pres`, `paysages/coteaux`, `paysages/cimes` | Les horizons du simulateur, un par région (§6.13 de `docs/jeu/seed_master.md`) : ciel, puis un horizon lointain en trois tiers (jardins, vergers, forêt) au-dessus d'une prairie plate et vide. L'horizon de chaque tableau est mesuré et noté dans `scripts/backdrop.gd` (`REGIONS`). Fruitiers en feuilles (pas de fleurs : la saison est un étalonnage). Générés dans ChatGPT le 2026-12-07. |


## Ouverture et écran de démarrage

Le démarrage de Godot n'affiche plus de logo : `application/boot_splash/show_image=false` et un fond uni
parchemin clair (`bg_color`, la même couleur que `SPLASH` dans `scripts/intro_screen.gd`). L'ouverture
(`intro.tscn`, scène de lancement, environ 3,5 s, abrégée par toute touche ou tout clic) fait monter
`title_backdrop` depuis cette couleur, la balaie d'une lumière chaude, fait tomber des pétales dessinés en
code, pose « Bloomery », puis passe en fondu enchaîné à l'écran titre. Aucune image
supplémentaire. Jamais dans les lancements automatiques (`DENDRO_*`) ; `DENDRO_NO_INTRO=1` la saute ;
capture : `DENDRO_INTRO_SHOT=<png absolu>` (`DENDRO_INTRO_T=<s>`).
