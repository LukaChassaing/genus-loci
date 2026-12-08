# Canon visuel des planches de *Genus Loci : Seed Master*

> **Mise à jour du 2026-12-06.** Le récit sous dôme est archivé ([`archives/seed_master_v2_recit_sombre.md`](archives/seed_master_v2_recit_sombre.md)). Restent valables ici : le style peint (§1, hors palette par époque) et **les personnages (§8)**, ainsi que la règle des références jointes. Le plan du site, les caméras, les dômes et les échelles de l'Arbre (§2 à §5) ne s'appliquent plus ; le canon visuel de la version 3 (la ville, le jardin, le vieux cerisier) reste à écrire. Tenues de la version 3 (2026-12-08) : Line et Carl sont jardiniers (portraits `godot/art/personnages/line.jpg` et `carl.jpg`, fiches `docs/jeu/personnages/`). Les visages restent ceux des références ci-dessous.


Date : 2026-11-30. Ce document fixe la géométrie que **toutes** les planches doivent respecter : le plan du site, les caméras, les échelles et la forme des dômes. L'agent `controle-planches` (`.claude/agents/controle-planches.md`) l'applique et refuse toute planche qui le contredit.

Pourquoi ce document : d'une planche à l'autre, le dôme changeait de forme, rien n'était placé au même endroit et l'arbre changeait d'échelle (constat du propriétaire, 2026-11-30). Midjourney ne retient pas une géométrie d'une image à l'autre. Il faut donc écrire la géométrie une fois pour toutes, et la vérifier sur chaque image.

Statuts :
- **[validé]** : décidé par le propriétaire ;
- **[sourcé]** : fait réel, avec sa source dans `docs/sources.md` ;
- **[proposition]** : choix de conception, à valider par le propriétaire avant de produire en série.

---

## 1. Le style (validé)

- Toujours le bloc de style et le `--sref` de `godot/art/recit/LISEZMOI.md` : peinture à l'huile empâtée, couteau, palette terre. Jamais de génération sans `--sref`, même pour gagner en lisibilité.
- Les planches de référence validées sont listées en tête de `docs/jeu/archives/seed_master_v2_recit_sombre.md`. Des copies locales sont dans `godot/art/recit/v2/references/`.

### La palette par époque [validé le 2026-12-01]

La couleur dit l'époque, **progressivement** : le passé lointain est chaud et doré, un sépia de fin de journée d'été ; en avançant, la lumière se neutralise, les blancs deviennent nets et le contraste monte, jusqu'au blanc froid et clinique de l'arcologie. Jamais de saut brusque entre deux époques voisines (demande du propriétaire : « un poil trop marqué/rapide » au premier essai).

Repères mesurés (convention de dessin, pas un fait) avec `godot/art/recit/v2/outils/etalonne.py` : chaleur = moyenne R − moyenne B ; contraste = écart des luminances entre 5 % et 95 % ; saturation moyenne (TSV).

| Époque | Planche | Chaleur (image) | Contraste | Saturation | Chaleur du sol (quart bas) |
|---|---|---|---|---|---|
| 1650 | `ref_gland_1650` | ~41 | ~177 | ~0,46 | ~62 (cadrage serré, sol sombre : hors série) |
| 1870 | `ref_ferme_1870` (mosaïque, étalonnée) | ~65 | ~141 | ~0,47 | ~120 |
| 1950 | `ref_ferme_1950` (étalonnée) | ~49 | ~148 | ~0,47 | ~117 |
| 2040 | `ref_ferme_2040` (ciel pâli) | ~10 | ~142 | ~0,39 | ~85 |
| 2050 | `ref_chantier_2050` | ~24 | ~145 | ~0,28 | ~73 |
| ~2080 | `ref_complexe_2080` | ~19 | ~121 | ~0,20 | ~57 |
| 2100 | `ref_arche_2100` | ~12 | ~148 | ~0,20 | ~40 |
| 2100 → 2995 | `ref_age_dome` | ~17 | ~185 | ~0,31 | ~27 |
| ~2250 | `ref_haies_2250` | ~14 | ~176 | ~0,36 | ~63 (prés et haies : sol plus chaud que `ref_age_dome`, écart toléré, propre au sujet) |
| ~2500 | `ref_dehors_2500` | ~29 | ~153 | ~0,29 | dehors : désert beige, exception assumée (la progression se juge sur l'intérieur du dôme) |
| ~2950 (DRS) | `ref_drs` (étalonnée) | ~0 | ~165 | ~0,07 | ~0 : la plus froide, presque monochrome |
| 3000, après la brèche | `ref_sablier` | ~42 | ~106 | ~0,39 | ~47 : **rupture assumée**, la progression vers le blanc froid se brise ; lumière filtrée, ocre-gris, sombre |
| 3000, le départ | `ref_depart` | ~39 | ~162 | ~0,28 | ~37 |
| 3000, le trajet | `ref_trajet_champ` (étalonnée) | ~41 | ~135 | ~0,30 | ~41 |
| 3000, l'entrée de la Flèche | `ref_fleche_entree` | ~51 | ~130 | ~0,32 | ~63 |
| 3000, la brèche vue par Carl | `ref_breche_carl` | ~45 | ~112 | ~0,32 | ~47 |
| après | sous le dôme | plus froid encore, blanc arcologique ; repère : `ref_age_dome` | | | |

- **La chaleur se juge d'abord sur le sol** (quart bas de l'image) : sur l'image entière, elle dépend de la part de ciel bleu (la 2040, à grand ciel, mesure ~10 sur l'image mais ~85 au sol, bien entre 1950 et 2050). Le sol doit refroidir d'une époque à l'autre ; l'image entière sert de contrôle secondaire.
- Un ciel trop saturé (bleu électrique) se corrige en local sur le ciel seul (masque bleu dominant), sans toucher au sol.
- Une planche refaite par retouche successive dérive vers le jaune (essai du 2026-12-01 : 1950 et 2040 étaient montées à ~60 de chaleur) ; on la mesure et, si besoin, on l'étalonne en local avec `etalonne.py <source> <sortie> <chaleur> <contraste> <saturation>` : seules les couleurs changent, le dessin reste.

## 2. Le plan du site, vu de dessus [validé le 2026-11-30]

Le §2.9 de `archives/seed_master_v2_recit_sombre.md` disait à la fois que le grand dôme est « centré sur l'Arbre » et que la Flèche « porte le sommet ». Les deux sont incompatibles. Proposition :

- **L'Arbre est au centre du centre** [validé le 2026-12-01] : le centre du grand dôme, la Flèche et l'Arbre sont au même point. La Flèche, bâtie vers 2100, s'est refermée autour du petit dôme et du vieux labo de 2050 : ils sont dans son cœur. Abandonné : l'Arbre à 300 m du pied de la Flèche, et la convention qui la rapprochait à 125 m en caméra A'.
- [proposition] **Le puits** : l'Arbre est au fond d'un puits central qui traverse le fût jusqu'à la résille. La caméra E regarde vers le haut à travers le petit dôme : les parois du puits, et tout en haut un disque de lumière.
- **Avant 2100**, rien ne change : la ferme, puis le petit dôme seul dans les champs (caméras A et A').
- **Orientation fixe** (pour garder la même scène d'une planche à l'autre) :
  - la ferme regarde le sud ;
  - l'Arbre est à **l'est** de la maison, un peu en avant de sa façade (au sud-est), à quelques dizaines de mètres [revu le 2026-12-01 : depuis le gland, on voit la façade sud et le pignon est de la maison, `ref_gland_1650` et `ref_premier_saut`] ;
- **La chute de la Flèche (la brèche, ~3000)** : **seule sa partie haute tombe**, vers le nord ; le fût massif et le socle restent debout, brisés, noircis [validé le 2026-12-01, référence `ref_breche.jpg`]. Le sommet du dôme se déchire à la verticale de la Flèche, donc juste au-dessus de l'Arbre. La déchirure fait **environ 2 km de diamètre** [validé le 2026-12-01, d'abord fixé à 100 m puis élargi avec la Flèche massive] ; ses décombres écrasent une partie du centre de contrôle, dans le socle de la Flèche, qui brûle ensuite. Le sable tombe en colonne au centre et s'étale ; [proposition] une partie descend par le puits et s'amasse sur le petit dôme, qui tient. Aucune planche ne montre le petit dôme brisé.
- **Grand dôme** [validé le 2026-12-01] : **calotte surbaissée**, environ **5 km** de haut au centre et **100 km** de diamètre ; pente au bord d'une dizaine de degrés. Portée seulement par la Flèche (§2.9 de `archives/seed_master_v2_recit_sombre.md`). Pour les images, seule compte la règle de visibilité du §4.

```
                 N
   maison(1650-2040) — quelques dizaines de m — Arbre (petit dôme dès 2050)
   puis bâtiment du labo à sa place               = centre du grand dôme
                                                  = cœur de la Flèche (dès 2100)
                 S  ← caméra A, dans le champ, à ~150 m au sud
```

## 3. Les caméras fixes [validé le 2026-11-30]

Une série vue de la même caméra se lit comme un accéléré : seul le temps change. Toute planche de lieu déclare sa caméra ; une caméra non listée ici doit être ajoutée au canon avant de produire.

| Caméra | Lieu, point de vue | Époques | Référence de cadrage |
|---|---|---|---|
| **A, la ferme** | dans le champ au sud, à ~150 m, à hauteur d'homme. La maison est à gauche du centre, l'Arbre à droite, **un peu devant elle** (plus près de la caméra), à quelques dizaines de mètres [revu le 2026-12-01 ; avant : « derrière elle »]. Horizon bas (environ au tiers inférieur), grand ciel. | 1650 → 2040 | `ref_ferme_1870` (validée le 2026-12-01 : maison dans le bon sens, pignon à droite, Arbre un peu devant elle) ; `ref_ferme_1950` (refaite le 2026-12-01 à partir de `ref_ferme_1870`, même cadrage) |
| **A', la ferme, reculée** [validé le 2026-11-30] | même axe et même côté que A, mais **reculée** (de l'ordre de 300 m) pour que le petit dôme tienne en entier. Le petit dôme, posé sur l'horizon, occupe environ 40 % de la largeur du cadre, à droite du centre, sommet vers 60 % de la hauteur de l'image ; ciel au-dessus. Le bâtiment du labo, à la place de la maison, est à gauche du dôme ; un anneau bas du labo entoure sa base. L'Arbre est au centre du dôme, **0,55 à 0,6 de sa hauteur**, couronne large et basse (plus large que haute), tronc épais et court bien lisible au-dessus de l'anneau : on doit lire un chêne de 400 ans, pas un jeune arbre rond (demande du propriétaire, 2026-11-30). Pas de Flèche en A' : en 2100, on voit son socle commencer à se refermer autour du petit dôme [proposition]. | 2050 → 2100 | `ref_chantier_2050` (fournie par le propriétaire, 2026-12-01 : le petit dôme en chantier, armature hexagonale, grue et échafaudages ; labo à gauche, nuages crème) ; vers 2080 : `ref_complexe_2080` (dôme fini et vitré sur son anneau de galeries, complexe agrandi derrière un mur blanc, champs irrigués, désert à l'horizon) |
| **A'', l'Arche** [validé le 2026-12-01] | même axe que A et A', **environ 2,5 km au sud**, depuis une légère hauteur, des arbres au premier plan. L'ossature de la Flèche en chantier occupe les trois quarts de la largeur et sort par le haut ; au fond de la clairière centrale, le petit dôme (environ 8 % de la largeur) et le labo à sa gauche. Autour, le chantier, puis les champs irrigués de la dernière région fertile ; collines sèches à l'horizon. Mesuré : ossature ~10 fois la largeur du petit dôme (canon : fût 1,5-2,5 km, soit 12 à 20 fois ; écart toléré), clairière ~2,3 fois le dôme. | 2100 (chapitre IV) | `ref_arche_2100` (fournie par le propriétaire, 2026-12-01) |
| **B, vers le centre** | dans les champs sous le grand dôme, à quelques kilomètres du centre, face au nord. La Flèche monte jusqu'au haut du cadre ; l'Arbre n'est pas visible, il est dans son cœur. La résille du grand dôme se devine dans le ciel. | 2100 → 3000 | `ref_age_dome` (fournie par le propriétaire, 2026-12-01) : vue depuis l'arche d'une arcologie à flanc de colline, les champs en damier et la rivière, la Flèche au loin sur son socle en terrasses, la résille hexagonale dans le ciel. Variante de cadrage admise pour B (surplomb plutôt que champs). Pendant la DRS : `ref_drs` (depuis la terrasse d'une arcologie ; la Flèche à plein régime, colonne de lumière vers la voûte, vapeur autour du socle, conduites lumineuses ; file calme et blocs de ration gris ; écran à courbe descendante, sans texte). Vers 2250 : `ref_haies_2250` (au ras des prés, la Flèche massive à gauche, une arcologie à droite, la résille hexagonale dans le ciel). |
| **C, depuis le bord** | du haut d'une arcologie près du bord du grand dôme, vers le centre. | 2100 → 3000 | `ref_dome` (validée, version retouchée du 2026-12-01) ; après la brèche, `ref_breche` (la nuit de l'incendie) puis `ref_sablier` (quelques semaines après, même point de vue sous l'arche : Flèche brisée et noircie, plafond de poussière et de fumée coincé sous la voûte, colonne de sable qui tombe du trou sur le centre, champs hors-sol morts et ensablés, rivière basse) |
| **D, le dehors** [revu le 2026-12-01] | **vue aérienne de très haut**, presque au bord de l'espace, en oblique, pour voir le grand dôme en entier (calotte surbaissée d'environ 100 km de diamètre et 5 km de haut) et l'état du dehors autour. Seule vue où l'on voit sa silhouette entière. Avant la brèche : sommet intact, pas de fumée. | 2100 → 3000 (planche de référence : vers 2500) | `ref_dehors_2500` (fournie par le propriétaire, 2026-12-01) : vue à environ 30 km d'altitude, horizon presque droit ; dôme en lentille très plate à résille hexagonale régulière ; la Flèche au centre, **exagérée environ deux fois** pour rester lisible (convention propre à cette caméra), avec sa longue ombre ; la rivière vivante sous le verre devient un lit sec dehors et traverse un lac de barrage mort ; villes en damier ensablées, routes droites, tempêtes de poussière. Pas de ruines debout : à cette altitude, le monde d'avant ne se lit qu'en traces. |
| **E, sous le petit dôme** | depuis une arche des galeries qui entourent le petit dôme, un peu au-dessus du sol, face à l'Arbre et au plan d'eau. Dès 2100, l'oculus au sommet du dôme et le rayon du puits [validé le 2026-12-01] ; [proposition] un ciel projeté sur les alvéoles. | 2050 → 3000 | `ref_coeur` (fournie par le propriétaire, 2026-12-01 ; avant la brèche) ; `ref_decouverte` (même cadrage, 3000 : ciel projeté éteint, alvéoles sombres, le jour et le sable tombent de l'oculus, eau croupie, l'Arbre identique)  |
| **E', le contrechamp du Mementus** [validé le 2026-12-01] | de l'autre côté du plan d'eau, face à la caméra E : au premier plan, le terminal du Mementus au bord de l'eau, la caroteuse qui court au sol jusqu'au pied du tronc ; l'Arbre au milieu ; au fond, la grande arche des galeries, celle qui encadre la caméra E. | 3000 (la découverte) | `ref_activation` (fournie par le propriétaire, 2026-12-01 : Line, la paume sur le lecteur, Carl derrière elle) |
| **F, la réserve** [validé le 2026-12-01] | dans le socle de la Flèche, au ras du sol, dans une allée de la réserve de graines : étagères et bocaux brisés à gauche, terminal mort à droite, la verrière effondrée au-dessus, ouverte sur le jour. Après la brèche : graines carbonisées, cendres froides, congères de sable, écran fendu ; ni feu, ni texte, ni emblème. | 3000 (acte I) | `ref_reserve` (fournie par le propriétaire, 2026-12-01) |
| **G, le premier saut (vue subjective)** [validé le 2026-12-01] | dans le corps de la paysanne, à genoux au bord du pré, à l'emplacement de l'Arbre, regard vers la maison : genoux, tablier et avant-bras en bas du cadre, ses deux mains tassent une petite butte de terre (deux paumes) sur le gland enterré ; chaume à gauche, pré à droite, la maison de 1650 à gauche du cadre, à quelques dizaines de mètres, pignon à droite, horizon au tiers supérieur. Automne, rien ne pousse. | 1650 (prologue, premier saut) | `ref_premier_saut` (fournie par le propriétaire, 2026-12-01) |

Pourquoi A' : avec les rapports du §4, le petit dôme ne tient pas dans le cadrage de 1950 (il sortirait par le haut et par la droite) ; essai du 2026-11-30, 48 candidates refusées. Le propriétaire a choisi de reculer la caméra plutôt que de réduire le dôme.

La planche de 1650 garde son cadrage serré sur le gland (validée telle quelle). Le gland germe **à l'emplacement de l'Arbre**, à distance de la maison ; cette distance (quelques dizaines de mètres : une cour et un bout de pré, comme sur `ref_ferme_1950`) se retrouve sur toutes les planches des caméras A et A' [validé : « garde cette distance »].

## 4. Les dômes

### Le grand dôme (validé par `ref_dome`)
- Voûte **à résille hexagonale**, à peine visible, très haute ; la Flèche au centre, l'Arbre dans son cœur.
- **Règle de visibilité (bloquante)** : depuis l'intérieur, sauf au bord (caméra C), **on ne voit jamais le grand dôme comme une sphère ou une bulle posée dans le paysage.** Depuis le centre, il est au-dessus : une résille dans le ciel, et la Flèche qui y monte. Sa silhouette entière n'apparaît que de l'extérieur (caméra D) ou de très loin. La planche de 2100 qui le montre comme une boule à droite du cadre est fausse.
- **La Flèche** est **massive** [validé le 2026-12-01 ; elle abrite le centre de contrôle, les réserves de graines, l'énergie et la gestion du ciel] : **un socle en terrasses d'environ 4 km de large** (le centre de contrôle), d'où part **un fût de 1,5 à 2,5 km de large**, qui s'affine en plusieurs aiguilles jusqu'à la résille, à environ 5 km. Blanche. Référence : `ref_dome.jpg`, retouchée par le propriétaire le 2026-12-01 (estimations faites sur l'image : champ supposé de 60°, Flèche à 15-17 km). L'ancienne version, où la Flèche n'était qu'une aiguille d'environ 300 m, est gardée sous `ref_dome_v1_fleche_fine.jpg` et ne sert plus. Elle sort toujours **par le haut du cadre**. On ne voit jamais sa pointe sous le ciel, sauf en caméra D.

### Le petit dôme (2050) [validé le 2026-11-30]
- **Forme** : une hémisphère de verre à **résille hexagonale**, de la même famille que le grand dôme (même architecte : BIOSEEED), avec des alvéoles bien plus grandes à l'échelle de l'objet. Jamais une bulle lisse, jamais un cylindre, jamais une serre à pignons.
- **Taille** : environ **2 fois la hauteur de l'Arbre** et **2 à 2,5 fois la largeur de sa couronne** (de l'ordre de 60 m de haut et 120 m de diamètre) [revu le 2026-12-01 : l'ancien « 3 fois » supposait une couronne étroite ; pour une demi-sphère de 2 fois la hauteur de l'Arbre, avec une couronne d'environ 1,7 fois sa hauteur, le rapport tombe vers 2,4]. L'Arbre est **entièrement dessous**, avec un vide franc entre la couronne et le verre, sur les côtés comme au-dessus, comme un objet sous une cloche.
- **Base** : posé au sol, sur un anneau bas de galeries blanches du labo (2 ou 3 étages), autour d'un plan d'eau et d'un tertre où pousse l'Arbre (`ref_coeur`). La maison n'existe plus.
- **Plan du cœur** [validé le 2026-12-01] : la grande arche des galeries d'un côté du plan d'eau, le terminal du Mementus de l'autre, l'Arbre sur son tertre entre les deux. L'arche se voit des deux points de vue (E et E') : elle sert de repère pour que les deux images se lisent comme un même lieu.
- **Le puits** [proposition, 2026-12-01] : de l'ordre de **300 m** de diamètre au pied (mesuré sur `ref_arche_2100` : la clairière fait ~2,3 fois le petit dôme), assez pour laisser un vide franc autour du petit dôme. Au début du chantier (2100), la Flèche n'est qu'une ossature ouverte de piliers et de nervures blancs : on voit le petit dôme au fond.
- **Oculus** (dès 2100) : un disque **vitré** au sommet, au débouché du puits de la Flèche [validé le 2026-12-01].
- **Après la brèche (3000)** : le sable glisse sur le verre et s'amasse tout autour du dôme ; jamais de sable à l'intérieur, jamais de verre brisé. Plus le sable monte, plus la lumière baisse : d'une planche à l'autre après 3000, le sable ne redescend jamais (même règle de monotonie que l'Arbre).

## 5. Les échelles

Midjourney ne comprend pas les mètres. On vérifie donc des **rapports** entre éléments visibles, estimés à l'œil sur l'image.

### L'Arbre d'époque en époque [sourcé, sauf la dernière ligne]
Diamètres : White (1998), arbre isolé sur station moyenne, jusqu'à 300 ans. Au-delà, prolongement de son propre modèle (accroissement en surface constant, ~80 cm²/an), qui donne une borne haute. Hauteur et diamètre des plus vieux chênes : Eaton et al. (2016), *European Atlas of Forest Tree Species*. Les deux sont dans `docs/sources.md`.

| Année | Âge | Diamètre du tronc | Tronc / homme (1,75 m) | Hauteur | Arbre / maison |
|---|---|---|---|---|---|
| 1650 | gland | — | — | plantule | — |
| 1870 | 220 ans | ~1,3 m | ~0,75 | ~30 m | ~3 (`ref_ferme_1870`, mesuré : ~500 px contre ~165 px) |
| 1950 | 300 ans | ~1,6 m | ~0,9 | ~30 m | ~3,2 (`ref_ferme_1950`, refaite le 2026-12-01, mesuré : ~535 px contre ~165 px ; tronc ~+28 % sur 1870) |
| 2040-2050 | 390-400 ans | ~1,9 m | ~1,1 | ~30 m | ~3 (puis Arbre / bâtiment du labo ~3). `ref_ferme_2040` : rapport ~3,3, tronc ~+15 % sur 1950 (retouché le 2026-12-01 ; la première version faisait ~+55 %) |
| 2100 | 450 ans | ~2,0 m | ~1,2 | ~30 m | — |
| 2250 | 600 ans | ~2,4 m | ~1,4 | ~28 m | — |
| 2600 | 950 ans | ~3 m | ~1,7 | ~25 m | — |
| 3000 | 1350 ans | ~3,5-4 m, plein, contreforts | ≥ 2 | ~25 m, plus large que haut | — |

- **Règle de monotonie (bloquante)** : d'une planche à l'autre, l'Arbre ne rapetisse jamais, ni en diamètre de tronc, ni en largeur de couronne. 1950 est le plancher de toutes les planches postérieures.
- La hauteur plafonne vers 30 m puis baisse un peu : les vieux chênes retranchent leur couronne (`growth.rs`, déjà sourcé). **L'impression de masse vient du tronc et de la largeur**, pas de la hauteur.
- **3000 [fantaisie assumée, validée]** : un chêne de 1350 ans est au-delà de ce que l'Atlas donne pour les plus vieux (plus de 1000 ans possibles, 3-4 m de diamètre). On reste dans ces diamètres, mais on pousse l'allure : tronc massif, couronne large et pleine, racines-contreforts énormes. **L'Arbre reste toujours intact** [validé le 2026-12-01] : jamais de tronc creux ni de couronne cassée, même après la brèche. Référence : `ref_coeur.jpg`.

### Les autres rapports
- **La maison** (1650 → 2040) : la même ferme, un étage et des combles. **Orientation** [validé le 2026-12-01] : la façade regarde le sud ; vue de la caméra A ou du gland, le **pignon est à droite** (côté Arbre), la façade s'étire vers la gauche, la cheminée est vers la gauche du faîtage et l'**appentis et le bûcher sont au bout gauche** (ouest). L'ancienne planche de 1950 (pignon à gauche, maison blanche, `ref_ferme_1950_v1_maison_blanche.jpg`) est abandonnée. Toit de tuiles rouges ; mur clair seulement aux époques tardives [validé]. Faîtage de l'ordre de 9-10 m (convention de dessin, pas un fait). **Les volumes restent les mêmes, les matériaux suivent l'époque** (revu le 2026-12-01, le propriétaire : « en 1650, on n'a pas des murs blancs ») : vers 1650, murs de moellons et de torchis non enduits, gris-ocre, tuiles anciennes inégales et moussues, petites ouvertures à volets de bois sans vitres ; le mur clair vient plus tard. Référence de 1650 : `godot/art/recit/v2/references/ref_gland_1650.jpg` (retouche du propriétaire, 2026-12-01) : rez-de-chaussée, étage et combles, moellons, tuiles moussues, cheminée qui fume, appentis et bûcher.
- **Le bâtiment du labo** (2040 →) [validé le 2026-12-01] : accolé à la maison dès 2040, côté gauche (ouest), à la place de l'appentis : un niveau, toit plat, murs clairs, bandeau de fenêtres, quelques panneaux solaires, pas plus haut que le rez-de-chaussée (`ref_ferme_2040`). En 2050, la maison est rasée et le labo reste, à sa place, à gauche de l'Arbre dans la caméra A : blanc, bas ; l'Arbre fait environ 3 fois sa hauteur. [ouvert] Le labo a-t-il été agrandi en 2050 (il est plus haut que le seul rez-de-chaussée sur `ref_chantier_2050`) ?
- **Un personnage au pied de l'Arbre** : environ 1/17 de sa hauteur.

## 6. Ce qui ne doit jamais apparaître

- Neige, montagnes enneigées, eau libre à perte de vue dans le dehors (c'est un désert).
- Plafond plat en disque ; dôme lisse sans résille ; dôme en bulle posée dans le paysage (sauf caméra D).
- L'Arbre **à côté** du petit dôme, ou qui le touche ou le traverse.
- Un second grand arbre près de l'Arbre après 2050 (tous les autres ont été abattus, §4.3 de `archives/seed_master_v2_recit_sombre.md`).
- Un tracteur ou une machine recopiés d'une référence dans une époque où ils n'existent pas (avant 1900).
- Texte, lettres, logo (en particulier aucun logo BIOSEEED avant la vérification juridique).

## 7. Grille de contrôle d'une planche

Chaque critère est noté **OK**, **KO** ou **N/A**. Une seule note KO sur un critère bloquant (★) suffit à refuser la planche.

1. ★ Style peint conforme à la référence (pas de rendu photographique).
2. ★ Caméra déclarée respectée (cadrage, côté de la maison et de l'Arbre, hauteur d'horizon).
3. ★ Éléments présents et absents conformes à l'époque (maison, labo, dômes, Flèche, tracteur).
4. ★ Rapport tronc / homme ou Arbre / maison dans la plage du §5 (±30 %), et monotonie respectée par rapport aux planches voisines.
5. ★ Petit dôme : résille hexagonale, Arbre entièrement dessous, vide franc, rapports du §4.
6. ★ Grand dôme : règle de visibilité du §4 ; Flèche qui sort par le haut du cadre.
7. Lumière et saison cohérentes avec la scène (nuit de la brèche, poussière après 3000).
7 bis. Palette de l'époque (§1) : chaleur et contraste entre ceux des époques voisines, sans saut brusque.
7 ter. Ciel propre à la planche : jamais le même ciel (mêmes nuages) que la planche voisine de la même caméra.
8. Aucun élément du §6.

Une planche refusée n'est jamais présentée comme candidate, même « faute de mieux ». On reformule, on régénère, ou on signale l'échec.

## 8. Les personnages [validé le 2026-12-01]

- **Line** : référence `ref_line.jpg`. Cheveux brun foncé **lisses**, attachés lâchement derrière, avec de fines mèches qui tombent des deux côtés du visage ; visage ovale et fin, pommettes hautes ; yeux clairs gris-vert ; **sourcils fins** ; nez droit ; lèvres pleines ; peau claire et unie ; traits doux ; combinaison crème de technicienne, harnais sombre et sangles d'outils.
- **Carl** : référence `ref_carl.jpg`. Début de la trentaine ; cheveux brun foncé **courts**, un peu en bataille et ondulés sur le dessus, implantation pleine (pas de front dégarni) ; **visage large**, mâchoire large et solide, cou épais ; **oreilles décollées** ; sourcils droits, épais et foncés ; yeux gris-bleu ; nez un peu large ; bouche douce ; peau chaude, un peu rougeaude, ombre de barbe légère ; regard bon et fatigué. Jamais émacié, jamais un visage long et étroit, jamais plus âgé. Veste crème de soignant sur un t-shirt blanc.
- **Règle** : toute planche avec Line ou Carl se génère avec les deux références jointes (projet ChatGPT « Genus Loci ») ; avant d'intégrer, on compare chaque visage aux références, côte à côte. Une dérive (cheveux frisés ou roux pour Line ; pour Carl, cheveux longs, visage de jeune premier, ou visage émacié et vieilli) refuse la planche. Les descriptions de ce paragraphe sont relues sur les références elles-mêmes, jamais de mémoire (erreur du 2026-12-01 : une description fausse de Carl l'avait vieilli). Les références doivent être **jointes au message** : mises dans les fichiers d'un projet ChatGPT, elles ne servent pas de modèle visuel (essai du 2026-12-01). Première planche conforme : `ref_depart.jpg`. Planches de l'acte I avec les héros : `ref_depart`, `ref_trajet_champ` (le champ mort, de dos), `ref_fleche_entree` (minuscules au pied de la Flèche), `ref_breche_carl` (vue subjective, seule sa main et sa manche).
