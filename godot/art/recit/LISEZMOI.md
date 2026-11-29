# Peintures du récit (« la Mémoire du bois »)

Les 43 images de la tranche verticale listées au §5.5 de `docs/jeu/conception.md`, sous leur nom exact, en WebP (qualité 90), au format natif de Midjourney :
- fonds et cartons 16:9 : 1456 × 816 ;
- portraits 2:3 : 896 × 1344 environ ;
- objets et textures 1:1 : 1024 × 1024.

Aucun agrandissement n'a été fait. Pour viser 2560 px, utiliser l'« Upscale » subtil de Midjourney plus tard.

## Origine

- **Génération** : Midjourney V8.2 (version courante au 2026-11-29), sur le compte du propriétaire, avec son accord, entre le 2026-11-29 et le 2026-11-30.
- **Droits** : selon les conditions de Midjourney (section 4, « You own all Assets You create »), sous réserve du plan Pro au-delà d'un million de dollars de chiffre d'affaires.
- **Visibilité** : les travaux ont été générés en visibilité publique, réglage du compte.
- **Steam** : à déclarer comme contenu généré par IA.

## Référence de style

`fond_2026_champ_matin` est l'image de référence de style (`--sref`), URL Midjourney :
`https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png`.

Le bloc de style de la bible (§5.5), passé en V8, donnait une peinture trop lisse, proche de la photo. Il a été remplacé par :

> Expressive oil painting, thick impasto and bold palette-knife strokes, simplified flat shapes, stylised monumental clouds, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, visible canvas grain, painterly, not photographic

Paramètres :
- **Fonds** : `--ar 16:9 --stylize 250 --sref <ref> --sw 200` (150 pour les scènes sombres).
- **Nuit de tempête** : sans `--sref`, sinon la référence la rend diurne.
- **Portraits** : `--ar 2:3 --stylize 150 --sref <ref> --sw 100`.
- **Objets** : `--ar 1:1 --stylize 150 --sref <ref> --sw 100`.
- **Textures** : `--tile --stylize 50`.

En V8, `--style raw` devient `--raw`, et `--oref` / `--cref` sont remplacés par le modèle d'édition.

## Cohérence des personnages

1. Un portrait de référence par personnage, choisi parmi 4 : `portrait_*_reference`.
2. Chaque expression est générée avec ce portrait en **image prompt** (URL en tête du prompt, `--iw 2`), suivi de « the same … same face, same clothes » et de l'expression.
3. Perrine en 1827 part de la référence de 1801 avec `--iw 1` et une description vieillie. `portrait_perrine1827_reference` est une copie de `portrait_perrine1827_grave`.

## Écarts à la bible

- **Fond gris uni** : les portraits et les objets ne sont pas détourés. Le jeu les présente dans un cadre ou un médaillon, ou les détoure plus tard.
- **`ecran_titre`** : la rondelle est peinte comme une souche coupée dans le champ, pas comme un disque couché. C'est un arbre générique lointain, conforme à la règle 3.
- **`fond_1827_talus_fevrier`** : plus ensoleillé que « grey February », à refaire si le ton gêne.
- **`fond_descente_cernes`** : un tunnel de bois qui s'ouvre sur un paysage, et non une vue zénithale des cernes. C'est un choix assumé.
- **`objet_serpe`** : la lame est entre la serpe et la faucille, à reprendre si un relecteur la juge fausse.
