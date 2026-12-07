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
| `atelier/portrait_line`, `atelier/portrait_carl` | Portraits de l'interface : les références du canon visuel (`recit/v2/references/ref_line.jpg`, `ref_carl.jpg`) recadrées au visage. |
| `icones/*.png` | Seize icônes peintes (médaillons détourés, 96 px) : temps, crédits, réputation, semaine, température, arroser, pailler, récolter, tailler, semer, planter, arracher, fleur, fruit, gel, vigueur. Découpées d'une planche générée dans ChatGPT le 2026-12-06, sans texte. Absentes : un glyphe les remplace (`scripts/atelier/atelier_icons.gd`). |
| `atelier/serres_vide`, `atelier/verger_vide` | Les serres et le verger **vides** (terre nue, bacs vides) : le jeu y pose les vraies plantes dessinées par le moteur. Emplacements, terre des planches (`sols`) et pieds des arbres (`pieds`) dans `data/atelier/partie.json`. |
| `atelier/simulateur`, `atelier/demandes`, `atelier/journal`, `atelier/bilan` | Les planches du simulateur (écran de verre vide où le jeu montre la plante), du tableau des demandes (notes vierges), du carnet (pages vierges où le jeu écrit) et du bilan (la terrasse au coucher du soleil). Zones d'écriture dans `scripts/atelier/atelier_screen.gd`. |
| `atelier/domaine_line`, `atelier/domaine_carl` | Les planches des domaines (2026-12-07) : les jardins de Line (potager, serre, jardin de fleurs) et le domaine de Carl (verger, forêt), pleines de cultures ; les cadres cliquables des zones sont dans `data/atelier/partie.json` (`domaines.*.cadres`). Les anciennes planches à emplacements (`serres`, `serres_vide`, `verger`, `verger_vide`) ne sont plus utilisées. |

