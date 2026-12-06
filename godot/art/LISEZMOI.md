# Peintures optionnelles

Le jeu charge ces images au lancement (sans import Godot) si elles existent, sinon il peint
lui-même un fond procédural. Formats acceptés : `.png`, `.jpg`, `.jpeg`, `.webp`.

| Nom (sans extension) | Usage |
|---|---|
| `title_backdrop` | Écran titre, 16:9. Sujet à gauche (~65 %), tiers droit plus sombre et calme (le menu s'y pose). Recadrage « cover », jamais étiré. |
| `setup_backdrop` | Écran de préparation de l'Arboretum, 16:9. |
| `pause_backdrop` | Menu pause, 16:9, facultatif. Absent : vue du jeu floutée et assombrie. |
| `atelier/atelier_serres` | L'atelier des serres, 16:9 : à gauche les serres de Line, au centre l'étagère des graines et la table du simulateur, à droite la terrasse du verger de Carl, devant le banc du laboratoire. Les points cliquables sont placés sur cette image (`scripts/atelier/atelier_screen.gd`, `POIS`). Généré dans ChatGPT le 2026-12-06 dans le style des planches ; de petits signes illisibles sur l'écran du simulateur ont été effacés (règle : pas de texte). Absent : fond vert uni. |
| `concours/pres_printemps` | Écran du concours, 16:9 : les Prés au printemps, les stands du concours, Clairsève au loin. Généré dans ChatGPT le 2026-12-06 dans le style des planches (références de style : `recit/v2/references/ref_haies_2250.jpg` et `ref_ferme_1950.jpg`), sans texte ni logo. Absent : fond vert uni. |

Les planches botaniques (écran « Planches ») sont entièrement dessinées par le code : aucune image n'est nécessaire.
