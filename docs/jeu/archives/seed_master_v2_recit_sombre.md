# *Genus Loci : Seed Master*, conception du récit (version 2)

> **Archivé le 2026-12-06.** Ce récit (le dôme, la brèche, la Grande Faim, le voyage dans le temps, l'effacement) n'est plus le canon : le propriétaire l'a jugé trop pessimiste, lugubre et alambiqué pour des joueurs occasionnels. Le récit en vigueur est [`../seed_master.md`](../seed_master.md) (version 3). Ce document est gardé pour mémoire.


Date : 2026-11-30. Statut : direction validée par le propriétaire au fil de la discussion du 2026-11-29 au 2026-11-30. Ce qui n'est pas encore tranché est marqué **[ouvert]** ; ce qui est proposé mais pas encore validé, **[proposition]**.

**Rapport avec `docs/jeu/conception.md`** (« la Mémoire du bois », version 1) :
- **Remplacé** : le monde, l'époque, les lieux, le protagoniste et les enjeux (§1, §2, §3.5, §4 de la v1). Le récit ne se passe plus en Bretagne ni à Rennes : le monde est fictif.
- **Toujours valable** : le principe du rejeu déterministe (§1, point 3), la voix qui ne dit que ce que le bois sait (§1, point 4), le format des scènes (§6), l'architecture dans `godot/` (§7), la bible artistique pour le passé (§5) et la tranche jouable déjà codée, qui sert de prototype de la mécanique.

Mêmes conventions de marques que la v1 : **[à sourcer]** pour un fait réel cité par le jeu et pas encore couvert par `docs/sources.md` ; aucun texte livré ne l'affirme avant sa source.

Support de discussion illustré (chronologie, héros, embranchements, planches Midjourney) : artefact « Genus Loci : Seed Master », https://claude.ai/artifact/68jLGBAyLaNmRPLFcQ3C26 (privé).

**Planches de référence validées par le propriétaire (2026-11-30)**, à donner en image prompt ou en `--sref` pour garder la cohérence (style, ferme, dôme, personnages) :

| Sujet | URL Midjourney | Rôle |
|---|---|---|
| Style (champ au matin) | `https://cdn.midjourney.com/f6105580-7662-4a72-986c-419529c95021/0_3.png` | `--sref` de toutes les planches |
| Le dôme et son envergure | `godot/art/recit/v2/references/ref_dome.jpg` (retouche du propriétaire, 2026-12-01, Flèche massive ; à téléverser sur Midjourney avant usage). Base d'origine : `https://cdn.midjourney.com/edb5041b-ebb0-4e37-9752-4637aa142044/0_1.png`, Flèche trop fine | `--sref` du présent, image prompt des vues du dôme |
| Le gland, vers 1650 | `godot/art/recit/v2/references/ref_gland_1650.jpg` (retouche du propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | la maison de 1650 (mêmes volumes, matériaux d'époque) ; planche de la chronologie |
| Le premier saut, 1650 | `godot/art/recit/v2/references/ref_premier_saut.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra G, vue subjective de la paysanne |
| La ferme et le chêne, vers 1870 | `godot/art/recit/v2/references/ref_ferme_1870.jpg` (retouche du propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | référence de cadrage de la caméra A : la maison de 1650 dans le bon sens, l'Arbre à droite et un peu devant, rapport ~3 |
| La ferme et le chêne, vers 2040 | `godot/art/recit/v2/references/ref_ferme_2040.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | BIOSEEED naissante : labo accolé, drone, fanions |
| Le complexe, vers 2080 | `godot/art/recit/v2/references/ref_complexe_2080.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra A' : petit dôme fini, complexe agrandi, dernière région fertile |
| L'Arche, vers 2100 | `godot/art/recit/v2/references/ref_arche_2100.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra A'' : l'ossature ouverte de la Flèche autour du petit dôme |
| L'âge du dôme, 2100-2995 | `godot/art/recit/v2/references/ref_age_dome.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra B : arcologies, champs en damier, la Flèche massive au loin |
| Les haies tombent, vers 2250 | `godot/art/recit/v2/references/ref_haies_2250.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | chapitre V, caméra B : les machines blanches avalent les dernières haies |
| Le dehors, vers 2500 | `godot/art/recit/v2/references/ref_dehors_2500.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra D : le dôme entier vu de très haut, image clé du prologue |
| La DRS, vers 2950 | `godot/art/recit/v2/references/ref_drs.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra B : la Flèche à plein régime, la file des rations |
| Le sablier, 3000 | `godot/art/recit/v2/references/ref_sablier.jpg` (fournie par le propriétaire, 2026-12-01 ; à téléverser sur Midjourney avant usage) | caméra C, quelques semaines après `ref_breche` |
| Le départ, 3000 | `godot/art/recit/v2/references/ref_depart.jpg` (générée avec ChatGPT, 2026-12-01) | acte I : Line et Carl quittent le service ; Flèche brisée très loin à l'horizon |
| Le trajet, 3000 | `godot/art/recit/v2/references/ref_trajet_champ.jpg` (ChatGPT, 2026-12-01) | acte I : le champ hors-sol qui meurt, interminable (refaite le 2026-12-01 : rangs encore verts, arrosage à la main) |
| L'entrée de la Flèche, 3000 | `godot/art/recit/v2/references/ref_fleche_entree.jpg` (ChatGPT, 2026-12-01) | acte I : la porte du socle, à moitié ensablée |
| La brèche vue par Carl, 3000 | `godot/art/recit/v2/references/ref_breche_carl.jpg` (ChatGPT, 2026-12-01) | acte I : vue subjective, la main devant le soleil |
| La ferme et le chêne, vers 1950 | `godot/art/recit/v2/references/ref_ferme_1950.jpg` (refaite par le propriétaire le 2026-12-01 depuis `ref_ferme_1870` ; à téléverser sur Midjourney avant usage). Ancienne version, maison blanche : `https://cdn.midjourney.com/c5486023-ee92-4b93-8c8c-b4e1b3545905/0_2.png`, abandonnée | image prompt des scènes de la ferme (1650 à 2040), avec `ref_ferme_1870` |
| Line | `https://cdn.midjourney.com/02e7288e-fa90-4791-9938-1c382aac60f9/0_3.png` | image prompt de Line |
| Carl | `https://cdn.midjourney.com/891305e8-52b1-4b40-abc6-772835a4f8df/0_1.png` | image prompt de Carl |
| Le service de soins | `https://cdn.midjourney.com/bc84a5c0-f698-4229-9105-9924724f9081/0_1.png` | décor de Carl |
| L'effacement (les mains) | `https://cdn.midjourney.com/5eef059d-fae7-4b0e-907d-2a8ddb8d87c0/0_3.png` | motif de l'effacement |

Les autres planches de l'artefact ont été refaites le 2026-11-30 à partir de ces références et restent à valider.

**Géométrie des planches** : plan du site, caméras fixes, dômes et échelles de l'Arbre sont fixés dans `docs/jeu/canon_visuel.md` ; l'agent `controle-planches` l'applique à chaque planche (décision du propriétaire, 2026-11-30, après une série incohérente : toutes les planches non validées sont à reprendre).

Règles de cohérence relevées par le propriétaire : la maison de la ferme est la même de 1650 à 2040 ; le gland de 1650 germe à quelque distance de la maison (garder cette distance) ; à partir de 2050, le chêne est **entièrement sous** le petit dôme, comme sous une cloche ; l'Arbre de 3000 est colossal.

---

## 1. Pitch

> Vers 2100, pour sauver la dernière région fertile d'un monde devenu désert, l'Alliance BIOSEEED l'a couverte d'un dôme immense. Ça devait durer une génération. Neuf siècles plus tard, le dôme est tout ce qui reste de vivant. Puis le cœur de MASTER prend feu, la tour qui portait le sommet s'effondre, et du sable se met à tomber du centre du ciel. Les serres déclinent : autour de la brèche il ne reste rien, vers les bords elles tiennent encore, malades. Une technicienne des serres et son frère, soignant sans remèdes, cherchent une réserve de semences dans un laboratoire abandonné de BIOSEEED. Ils n'y trouvent que des graines mortes et un chêne de plus de treize siècles, le dernier arbre, dont les cernes gardent l'empreinte de chaque main qui l'a touché. En cherchant « graine » dans le vieux catalogue, ils rallument par hasard la machine de *Genus Loci*, le programme abandonné de BIOSEEED, qui permet d'habiter ceux qui ont touché l'Arbre. Chaque graine qu'ils ramènent du passé, ils la paient d'une part d'eux-mêmes qu'ils y laissent, jusqu'à s'effacer.

### Le titre
- **BIOSEEED MASTER** se prononce comme *biocide master*. Le monde de l'an 3000 n'entend pas le jeu de mots ; le joueur l'entend dès le début.
- ***Genus Loci* est le nom du programme de BIOSEEED pour descendre dans le passé et en revenir** (décision du 2026-11-30, qui remplace « le nom du don »). Il se lit à trois niveaux :
  - *genus*, le « genre » des botanistes, et aussi l'origine ;
  - *loci*, les lieux, et aussi, en génétique, les emplacements des gènes sur le chromosome ;
  - l'écho de *genius loci*, l'esprit du lieu.

  Le programme exploite la mémoire inscrite dans un lieu (les cernes de l'Arbre) grâce à des gènes (ses loci uniques, §4.4).
- **Le titre oppose deux programmes de BIOSEEED** : MASTER mesure, *Genus Loci* se souvient. On simule avec l'un, on paie avec l'autre (§5.1).

### La thèse
**Ce que l'optimisation a jugé « sans intérêt » était ce qui faisait tenir le vivant** : la diversité des lignées, les haies, les insectes, les plantes médicinales et parfumées, les gestes des paysans. Le monde est mort de son uniformité ; l'Arche qui l'a sauvé a recommencé la même erreur en vase clos pendant neuf siècles. Le jeu le fait vivre au joueur, et la simulation le juge : rien n'y est affirmé que le moteur ne puisse montrer.

### Le mur
Le présent doit être face à un **vrai mur**, pas à un oubli qu'on répare en réapprenant (contre-exemple : *Idiocratie*, où il suffit de recommencer à arroser avec de l'eau). Ce qui manque n'existe **plus nulle part** :
- **dehors, il n'y a plus rien** : un désert aride sous des tempêtes de poussière (§2.9). Le seul vivant connu est sous le dôme ;
- **un monde clos ne peut pas importer de diversité** : c'est une île. Avec le temps viennent la dérive génétique, l'appauvrissement des lignées, des maladies adaptées aux monocultures, des sols épuisés **[à sourcer]** ;
- **les lignées qui sont entrées sous le dôme étaient déjà triées** : seules les lignées d'élite sont passées (§6, chapitre IV) ;
- **les banques de graines ne germent plus** **[à sourcer : durée de vie des semences en conservation]**.

Un savoir se réapprend ; un gène perdu ne revient pas. La seule diversité qui reste est dans le passé, avant les portes : c'est la raison du voyage dans le temps.

---

## 2. Le monde

### 2.1 Chronologie [proposition pour les dates]

Le jeu garde notre calendrier (décision du propriétaire), mais le monde reste fictif : aucun lieu ni aucune entreprise réels.

| Période | Ce qui se passe |
|---|---|
| vers 1650 | Un gland germe sur une ferme : **l'Arbre**. |
| 1850-1950 | La diversité des cultures est à son plus haut : chaque vallée a ses blés, ses poiriers, ses haricots ; chaque ferme garde ses graines. Environ 75 % de la diversité génétique des cultures aurait été perdue au XXe siècle **[à sourcer : FAO]**. |
| 2000-2080 | Grande consolidation : semenciers, chimistes, laboratoires pharmaceutiques et distributeurs fusionnent au nom de la démographie et de la sécurité alimentaire. BIOSEEED, née vers 2040 sur la ferme, grossit avec elle jusqu'à devenir l'**Alliance BIOSEEED**, avec son système **MASTER**. Concentration réelle du marché des semences **[à sourcer]** ; aucune entreprise réelle n'est nommée dans le jeu. |
| 2060-2100 | **La catastrophe** : le climat se dérègle de plus en plus vite, les terres se dessèchent une à une, l'agriculture comme on la connaissait s'effondre. Puis viennent les instabilités, les famines et les guerres. Les puissantes corporations privées ont de plus en plus de pouvoir et se substituent aux États (revu le 2026-12-01). Vers 2080, la région de la ferme est l'une des dernières encore fertiles : ses champs sont irrigués, le désert gagne autour d'elle et monte à l'horizon (validé le 2026-12-01, `ref_complexe_2080`). Ailleurs, le monde devient un désert [nom de la catastrophe : ouvert, sur le modèle du double nom de la Grande Faim]. |
| vers 2040 | **BIOSEEED naît sur la ferme** (validé le 2026-12-01). Le contexte : le changement climatique oblige à anticiper, et l'on se met à séquencer le vivant dans chaque région pour y chercher des variétés qui tiendront (sécheresse, chaleur, maladies nouvelles). Des programmes de séquençage du vivant et l'étude des variétés locales pour l'adaptation au climat existent déjà **[à sourcer : grands programmes de séquençage du vivant, ressources génétiques et adaptation au climat]**. Le fils de la ferme, futur fondateur, y monte une petite société de génomique de terrain, l'une des nombreuses qui naissent alors. Un labo moderne est accolé à la maison, côté ouest, à la place de l'appentis ; des drones survolent les champs, des fanions marquent les prélèvements. La maison reste habitée. [proposition] En séquençant le vieux chêne de la ferme, il trouve des loci qui ne ressemblent à rien : c'est pour eux que l'Arbre est gardé. |
| vers 2050 | **Le premier dôme** : la maison de la ferme, restée la même depuis des siècles, est rasée pour faire le centre du **premier complexe de BIOSEEED** ; le labo accolé en 2040 est gardé. Un petit dôme de verre est bâti **autour de l'Arbre**. C'est la vraie bascule de la ferme. |
| vers 2100 | **L'Arche** : BIOSEEED couvre d'un dôme la dernière région fertile, pour la protéger le temps que le climat se rétablisse. Le fondateur décide **ce qui entre** (lignées, plantes, insectes) **et qui entre**. Le second dôme, immense, est centré sur l'Arbre : la Flèche est bâtie **autour** du petit dôme, qui en devient le cœur. **Un dôme dans le dôme.** Le climat ne s'est jamais rétabli. |
| 2100-2995 | **L'âge du dôme** : arcologies, serres géantes, champs sans fin sous un ciel piloté par MASTER. Chaque mètre carré doit nourrir un nombre fixe de gens. Les derniers jardins, les dernières haies et les dernières réserves de semences hors de BIOSEEED disparaissent ; les mots du vivant se perdent (§2.8). |
| à partir de 2995 environ | **La DRS** (revu le 2026-12-01 : d'abord vers 2920) : les rendements baissent lentement, c'est l'usure d'un monde clos. Pour maintenir un monde viable sous le dôme, le système consomme de plus en plus d'énergie (validé le 2026-12-01) : c'est ce qui pousse MASTER à tourner à plein jusqu'à la brèche. Au début du récit, Line et Carl ont donc environ cinq ans de crise derrière eux : c'est parce que le système est sous tension qu'ils ont leur fonction. |
| vers 3000 | **La brèche** (§2.10) : le cœur de MASTER prend feu, la Flèche est brisée, le sommet du dôme se déchire. Sans MASTER, les cultures déclinent : **la Grande Faim**. Le vivant agonise, il n'est pas mort (revu le 2026-12-01). Début du jeu. |

Une trentaine de générations séparent le fondateur des héros : il est devenu un mythe, une statue et un nom sur des façades. Il n'est pas leur ancêtre (revu le 2026-12-01) : sa famille est celle de la ferme de l'Arbre, pas celle de Line et Carl.

### 2.2 L'Alliance BIOSEEED
- **Sigle** : **BIO**logical **S**ystems for **E**fficient, **E**quitable and **E**nduring **D**evelopment. Devise en français : **« Efficience, Équité, Éternité »**, gravée partout.
- **Les trois E** racontent le jeu : l'Efficience a été tenue, et c'est elle qui a tout tué ; l'Équité est trahie (le tri aux portes, le Calibre) ; l'Éternité s'effondre (la brèche). La devise s'effrite au fil des actes [proposition : une enseigne en ruine qui n'affiche plus que « BIOSE… D »].
- **Monopole** : nourriture **et** médicaments. Sa chute coupe les deux.
- **MASTER** : le système, l'IA qui a conseillé l'humanité puis piloté le dôme (climat, cultures, rations). **Son biais** : il a appris sur des archives qui ne gardaient que les gagnants (rendements, lignées d'élite, champs mesurés). Les savoirs qui ne s'écrivaient pas (haies, variétés locales, graines gardées, taille, mélanges) n'y figuraient pas. C'est un biais du survivant : MASTER a optimisé un monde dont il ne voyait que la moitié.
- **Le coupable est la métrique, pas l'outil** : MASTER simulait juste, mais il ne cherchait que le rendement. Les héros se servent du même moteur avec un autre objectif (§5.1).
- **La clé de la boucle temporelle** : si les gens du passé gardent, notent et transmettent autre chose, MASTER apprend autre chose, d'autres lignées entrent sous le dôme, et tout le présent change.
- **Juridique** : « Bioseed » est le nom d'un semencier réel (Inde, groupe DCM Shriram) et une marque déposée aux États-Unis. L'orthographe à trois E et le sigle propre au jeu nous en distinguent ; à faire vérifier par un spécialiste des marques avant la sortie commerciale.

### 2.3 Le Calibre
- Les fruits sont classés par apparence en catégories « Extra », « I » et « II » **[à sourcer : normes de commercialisation des fruits et légumes]**. En l'an 3000, la même logique s'applique aux humains, sans jamais être nommée comme une discrimination : c'est de la « santé publique ».
- [proposition] **Il naît aux portes de l'Arche** : vers 2100, il a fallu trier qui entrait sous le dôme. Les « Extra » descendent des admis.
- Chaque citoyen a un **calibre**, mesuré par les capteurs de l'arcologie (peau, symétrie, marqueurs biologiques, régularité nutritionnelle) : **Extra, Catégorie I, Catégorie II**. Le calibre ouvre les étages, les emplois, les rations, les rencontres.
- Les **Hors-Calibre** vivent aux marges du dôme, là où le climat est mal tenu.
- Le Calibre est un système de la société ; il ne fait plus partie du coût des descentes (§4.6). La « honte » des marques a été abandonnée.

### 2.4 La Grande Faim
- **Deux noms** : à l'écran, « Défaillance de rendement systémique (DRS) », le lent déclin d'avant la brèche ; dans la rue, **« la Grande Faim »**, la pénurie qui suit la brèche : pas une extinction, une agonie.
- **La nourriture n'est plus que des chiffres** : rations en unités nutritives (blocs, gels, boissons), dosées en calories et nutriments. Le mot « goût » a presque disparu ; peu de gens ont mangé un fruit entier.
- **Conséquence pour la direction artistique** : le présent est net, froid, chiffré, en lumière de serre ; le passé est texturé, odorant, sale, vivant. Chaque descente est un choc des sens.

### 2.5 Le paysage sous le dôme
- **Serres géantes scellées** : bras robotisés, lumière pilotée, nutrition au goutte-à-goutte, pollinisation par drones. Les cultures sont des lignées d'élite de MASTER, toutes identiques, alignées à perte de vue. Tout est hors-sol et dépend de MASTER.
- **Champs à perte de vue** sous un **ciel piloté** : le ciel est littéralement le plafond du dôme, et MASTER y fabrique le climat. Il n'y a plus de saisons.
- **Les pollinisateurs ont disparu.** Ils avaient décliné dehors avant la catastrophe, et ceux qu'on a fait entrer n'ont pas survécu au monde clos. Il y a un précédent réel : dans Biosphere 2, une serre close construite en Arizona au début des années 1990, les pollinisateurs sont morts **[à sourcer]**. Pour les gens de l'an 3000, qu'un insecte ait fait ce travail paraît irréel. Des vergers sont déjà pollinisés à la main aujourd'hui dans certaines régions de Chine **[à sourcer]**.

### 2.6 Le contrôle
- **Cultiver soi-même est interdit.** Le Code de production réserve toute culture aux installations certifiées : dans un monde clos, une plante non contrôlée peut contaminer tout le monde. Posséder un outil de culture ou des graines est un délit. Échos réels à sourcer : brevets sur les semences, catalogues officiels de variétés.
- **La dénonciation est un service civique**, avec une interface souriante, qui rapporte des points de calibre.
- **Le journal des gestes** : MASTER notait chaque geste de chacun. Dans le moteur, c'est le journal qui permet de rejouer une partie ; dans le monde, c'est la surveillance.
- **Le malaise voulu** : tout est montré comme normal, propre et poli. Il ne vient pas d'une brutalité visible mais de **gens gentils qui font des choses terribles** en croyant bien faire.

### 2.7 Les factions [proposition : une couche de complexité, sans méchants simples]

| Faction | Ce qu'elle veut | Pourquoi on la comprend | Ce qu'elle cache |
|---|---|---|---|
| Le Conseil des arcologies | redémarrer MASTER à l'identique | des millions de morts sans plan dans les semaines qui viennent | il rationne d'abord les étages bas |
| Les Héritiers de l'Alliance | récupérer brevets et labo | ils détiennent les derniers stocks | ils savaient depuis des années que le dôme s'usait |
| Les Glaneurs | piller les ruines pour trouver des graines | les seuls à chercher du vivant | ils revendent les graines, donc les perdent |
| Les Hors-Calibre | survivre aux marges | jamais admis au centre | des gestes oraux gardés en secret |

**Les factions changent avec le passé** **[à revoir entièrement, demande du propriétaire du 2026-12-01]** : le principe (le passé change la politique du présent, pas seulement le paysage) reste, mais ses exemples sont retirés (« les Glaneurs deviennent des semenciers », « les Hors-Calibre deviennent un peuple de paysans »).

### 2.8 Les mots perdus [proposition]
Après neuf siècles sous le dôme, des mots du vivant n'ont plus de sens : « graine », « semer », « saison » (il n'y en a plus), « abeille », « verger », « pépin ». Les héros les croisent dans des archives sans savoir ce qu'ils désignent. On mesure ainsi la profondeur du temps sans aucune explication. Mécanique possible : chaque descente rend un mot, que le héros comprend désormais.

Référence d'ambiance : *Le Drame de l'an 3000* d'Aimé Blanc (1946), où les mots « femme » et « enfant » sont devenus des énigmes. On en garde l'idée générale, pas les détails ; on évite sa fin (deux survivants qui refondent l'humanité) : chez nous, le monde ne repart pas de zéro, il est réparé par le passé.

### 2.9 Le dôme et le dehors (validé le 2026-11-30)
- **Un dôme dans le dôme** (décision du 2026-11-30) : le premier, petit, est bâti vers 2050 autour de l'Arbre, à la place de la maison de la ferme, au centre du premier complexe de BIOSEEED ; le second, immense, vers 2100, est centré sur lui.
- **Le grand dôme** couvre **la dernière région fertile** de la planète, un grand bassin : immense, mais pas un continent. Il culmine à **environ 5 km** au centre, pour **environ 100 km de diamètre** (validé le 2026-12-01) : une **calotte surbaissée**, pas une demi-sphère. Au sol, de l'ordre de 7 800 km², la taille d'un département français ; au bord, le verre descend vers le sol en pente douce (une dizaine de degrés). Une demi-sphère de 5 km de haut n'aurait fait que 10 km de diamètre, moins que Paris : une ville sous cloche, pas une région. La traversée du dôme est un voyage de plusieurs jours. On assume une démesure d'ingénierie, sans prétendre qu'on saurait le construire.
- **La Flèche** (validé le 2026-12-01) : **une seule tour, massive**, au centre, qui porte seule le sommet de la voûte, sans pilier secondaire (démesure assumée). Elle concentre tout ce qui fait vivre le dôme :
  - le **centre de contrôle** et le cœur de MASTER ;
  - les **réserves de graines** ;
  - le **système d'alimentation en énergie** (pompes, lumière, serres) ;
  - le **système de gestion du ciel** (lumière, climat, résille).

  **Un socle en terrasses d'environ 4 km**, qui abrite le centre de contrôle, et **un fût de 1,5 à 2,5 km de large** qui s'affine en aiguilles (validé le 2026-12-01, d'après l'image retouchée par le propriétaire). **L'Arbre est dans la Flèche, au centre du centre** (validé le 2026-12-01) : bâtie vers 2100 autour du petit dôme de 2050 et du vieux labo, elle les enferme en son cœur. Le centre du grand dôme, la Flèche et l'Arbre sont donc au même point (`canon_visuel.md` §2). C'est la place du bien le plus précieux de BIOSEEED : les loci uniques, et les cernes sur lesquels MASTER s'est calibré. **Le puits** (validé le 2026-12-01, `ref_coeur.jpg`) : l'Arbre est au fond d'un puits central qui traverse le fût ; un oculus au sommet du petit dôme reçoit la lumière que le système de gestion du ciel envoie par le puits. [proposition] **Le ciel projeté** : sur les alvéoles du petit dôme, la gestion du ciel projette un ciel avec ses nuages, le seul que l'Arbre ait connu pendant 850 ans. À la brèche, ce faux ciel s'éteint. **La découverte en image** : `references/ref_decouverte.jpg` (fournie par le propriétaire le 2026-12-01), même cadrage que `ref_coeur` : alvéoles sombres, le vrai jour et le sable qui tombent de l'oculus, l'eau croupie, l'Arbre intact. **L'oculus est vitré** (validé le 2026-12-01) : le sable glisse sur le verre et s'amasse tout autour du dôme. L'Arbre reste intact sous une cloche qui s'ensevelit peu à peu, et **la lumière baisse à mesure que le sable monte**. C'est le sablier vu du cœur : le compte à rebours se lit dans la lumière qui reste. Sur `ref_decouverte`, la poussière qui semble flotter à l'intérieur se lit comme le sable qui coule sur le verre, éclairé par le jour. Tout étant en un seul point, un seul accident peut tout faire tomber (§2.10).
- **Image de référence** (choisie par le propriétaire le 2026-11-30 : « ce qui représente le mieux mon imaginaire du dôme et de son envergure ») : arcologies et champs sous une voûte hexagonale à peine visible, la Flèche au centre. Midjourney : `https://cdn.midjourney.com/edb5041b-ebb0-4e37-9752-4637aa142044/0_1.png`. Toutes les planches gardent le style peint de référence (`godot/art/recit/LISEZMOI.md`).
- **Le dehors** : un **désert aride, battu par des tempêtes de poussière**, sous une chaleur mortelle. « Irrespirable » au sens de la poussière et de la chaleur, pas d'un air chimiquement empoisonné : rendre l'atmosphère de toute la planète chimiquement irrespirable ne serait pas crédible. Les tempêtes de poussière peuvent rendre l'air dangereux à respirer **[à sourcer]**.
- **Le seul vivant connu est sous le dôme.** Règle absolue, sans mystère sur l'extérieur : le mur est plus net, l'enjeu maximal.

### 2.10 La brèche et le sablier (validé le 2026-11-30)
- **Un accident venu de l'intérieur** : pendant la DRS, MASTER tourne à plein pour compenser des rendements qui baissent. Son cœur surchauffe et prend feu ; le haut de la Flèche se brise et déchire le sommet du dôme. Un seul accident fait tomber MASTER et perce le dôme.
- **La déchirure et les décombres** (validé le 2026-12-01) : le sommet, à environ 5 km de haut, se brise sur **environ 2 km de diamètre** (revu le même jour : la Flèche massive, en perdant son haut, arrache un pan de voûte au moins aussi large qu'elle ; un trou de 100 m ne tient plus). Les décombres tombent de toute cette hauteur et se fracassent au pied de la Flèche : ils détruisent une partie du centre de contrôle, puis l'incendie achève le reste. Les **réserves de graines** sont perdues ainsi, écrasées puis brûlées.
- **Tout tombe d'un coup** : comme la Flèche concentre le contrôle, l'énergie et le ciel, la brèche coupe tout à la fois. Les serres perdent pompes et lumière, le ciel s'éteint ou se dérègle.
- **La Flèche brisée** (validé le 2026-12-01) : sa partie haute se brise et tombe vers le nord, à l'opposé de l'Arbre ; le fût massif reste debout, éventré et noirci, sous le trou du ciel. La fumée de l'incendie reste prisonnière sous la voûte et s'étale sous la résille, le trou étant sa seule sortie. C'est dans ses ruines que se joue le début de l'acte I. Référence : `godot/art/recit/v2/references/ref_breche.jpg` (retouche du propriétaire, même cadrage que `ref_dome`).
- **Impossible à réparer** : seuls les drones de MASTER montaient aussi haut, et ils sont tombés avec lui. Plus personne ne sait construire à cette hauteur.
- **Le sablier** : du sable tombe du centre du ciel. La poussière et la chaleur entrent d'en haut, se déposent et s'étendent peu à peu, **depuis le centre** : le dôme devient lentement le dehors. Autour de la brèche il ne reste rien ; vers les bords, le dôme tient encore, déréglé et malade (revu le 2026-12-01). Le compte à rebours se lit dans le ciel, sans interface.
- **Le vivant agonise, il n'est pas mort** (validé le 2026-12-01) : sans MASTER, les cultures hors-sol déclinent sans toutes mourir d'un coup ; celles sur alimentation de secours, les serres qu'on fait tourner à la main et les cultures en vraie terre tiennent encore un moment, malades et clairsemées. Des herbes sauvages poussent dans les fissures. Les réserves de graines du centre sont perdues (le désespoir de l'acte I), mais le dôme ne l'est pas encore : ramener des savoirs du passé sert à sauver ce qui reste, avant que tout s'effondre.
- **Pourquoi tout meurt** : les cultures hors-sol ne vivent pas sans MASTER (plus de pompes, de lumière, de nutriments), et la poussière et la chaleur achèvent ce qui tenait encore.
- **Pourquoi l'Arbre tient** : il pousse dans une vraie terre, avec des racines profondes, et les chênes supportent assez bien la sécheresse **[à sourcer]**. C'est le seul être vivant du dôme qui ne dépende d'aucune machine : tout ce que l'optimisation a produit meurt, ce qui venait d'avant tient. [proposition] **Son petit dôme le protège** : la brèche est juste au-dessus de lui. Les décombres tombent autour du socle et dans le puits, mais le dôme de 2050 tient. Ensuite, le sable descend par le puits, glisse sur le verre et s'amasse tout autour du petit dôme (validé le 2026-12-01) : le sablier tombe littéralement sur l'Arbre, et la cloche s'ensevelit peu à peu. [proposition] **La première vraie lumière** : la gestion du ciel est morte, mais le trou ouvre le puits sur le ciel du dehors ; pour la première fois depuis 850 ans, l'Arbre reçoit le vrai soleil, avec le sable.

Rejetés pour la cause et la forme : un dôme continental ; une maladie des plantes (« la Rouille ») ; une pandémie ; MASTER qui ouvre lui-même le dôme ; un extérieur redevenu vivant.

---

## 3. Les héros

**Carl** et **Line**, frère et sœur, sont **tous les deux dans l'aventure** (validé le 2026-12-01). Personnalité et apparence sont fixes ; l'ordre de naissance est fixe aussi [ouvert : lequel est l'aîné]. À eux deux, ils forment le nom de **Carl Linnaeus** (Linné), qui a nommé et classé le vivant ; eux ne l'ont jamais vu. Le clin d'œil doit se comprendre même sans y prêter attention.

**Principe du monde** : en l'an 3000, les machines mesurent tout ; les humains ne restent que là où la machine ne sait pas faire. Après la brèche, il en faut d'un coup beaucoup plus.

**Le duo : une qui descend, un qui veille (validé le 2026-12-01).** Il n'y a plus de choix de héros. **C'est toujours le même qui descend**, ce qui est plus simple : **Line** (validé le 2026-12-01), puisque garder un corps en vie est le métier de Carl. Le Mementus projette un esprit et laisse le corps inerte dans le présent : il faut quelqu'un pour le garder en vie, et c'est le métier de Carl. Line rallume et règle la machine, puis part ; Carl veille sur son corps, au présent. [proposition] Au présent, le joueur joue les deux et passe de l'un à l'autre ; dans le passé, il ne joue que Line.

| | Line | Carl |
|---|---|---|
| Métier | **technicienne des serres scellées** : elle assure la maintenance des grandes serres (conduites de nutriments, bras, capteurs), très sollicitée depuis que la DRS met le système sous tension. Elle voit les plantes tous les jours, mais seulement les lignées « parfaites » de MASTER, toutes identiques. Elle sait rallumer un terminal de MASTER. Après la brèche, elle assiste à la mort des serres, et ses réparations ne servent plus à rien. | **soignant** : il soutient le système de santé, débordé par les conséquences du rationnement progressif et du manque de minéraux dans la nourriture **[à sourcer : carences minérales, baisse de la teneur en minéraux des cultures]**. Avant la brèche, il a encore des moyens ; après, les médicaments, que fabriquait BIOSEEED, viennent à manquer et son service déborde. |
| Rôle dans le duo | descend dans le passé ; s'efface | veille sur le corps de Line ; touché par le paradoxe |
| Calibre | Extra | Extra |
| Personnalité | précise, ambitieuse, rationnelle ; croit au système parce qu'il l'a choisie ; sait aimer mais pas le dire | chaleureux, à l'écoute, charmeur ; lit les gens et croit sincèrement les protéger |
| Arc | passer des plantes parfaites au vivant, en y laissant d'elle-même | celui qui soigne les corps regarde celui de sa sœur s'effacer, et perd l'enfance qu'ils avaient en commun |
| Axes de départ | Raison forte, Cœur moyen | Cœur fort, Raison moyenne |

À eux deux, ils sont les mains d'un système qui ne tient plus : Line répare les machines qui nourrissaient le monde, Carl soigne les gens qu'elles ne nourrissent plus.

**Le paradoxe a un visage, celui de Carl** (validé le 2026-12-01) : il reste au présent pendant que Line change le passé, et c'est lui que le paradoxe touche (§4.6).

Rejetés : le choix d'un seul héros (et la version où Line et Carl avaient le même métier, essayée le 2026-12-01 pour simplifier) ; des descentes alternées entre les deux. Pour Line, calibreuse en station (trier des légumes n'est plus un métier humain en l'an 3000), goûteuse, gardienne du Catalogue, signataire de conformité, répartitrice des rations ; pour Carl, calibreur ou inspecteur du Calibre.

---

## 4. La mémoire des cernes et le programme *Genus Loci*

Refonte du 2026-11-30 (soir). Le don hérité et la compatibilité de lignée sont abandonnés, jugés trop farfelus : n'importe qui ne descend pas par son sang, c'est **l'Arbre qui est le vecteur**, et *Genus Loci* n'est que le programme qui en exploite la mémoire.

### 4.1 Ce que le bois garde (validé le 2026-11-30)
- **La part vraie** : un arbre garde dans ses cernes la mémoire des années qu'il a vécues. La largeur du cerne dit la sécheresse ou l'année humide ; un cerne de gel garde un froid tardif ; une cicatrice garde un feu ou une blessure ; le bois de réaction (bois de tension chez le chêne) garde le vent qui l'a couché. La datation se fait à l'année près (interdatation) **[à sourcer : dendroclimatologie, cernes de gel, bois de tension du chêne]**. Le moteur calcule déjà ces cernes (`rings.rs`) : le passé que l'on parcourt est fait de vraie simulation.
- **La part fantastique commence ici** : le cerne en formation garde aussi **l'empreinte de celui qui pose la main sur l'arbre**.
- [proposition] Un cerne se lit par saison : bois de printemps, bois d'été ; l'hiver n'est pas du bois, c'est le trait entre deux cernes, quand l'arbre dort. Une empreinte se date donc à la saison près.

### 4.2 La descente (validé le 2026-11-30)
- **On ne descend que là où quelqu'un a touché l'Arbre.** Chaque contact est une porte : la paysanne qui tasse la terre sur le gland en 1650, des enfants qui grimpent, des initiales gravées, un fermier qui s'adosse au tronc pendant la moisson, le fondateur de BIOSEEED en 2050. L'enquête de chaque époque : qui a touché l'Arbre, et pourquoi.
- **Le héros habite le corps de celui qui a touché l'Arbre**, sur le modèle de l'Animus d'*Assassin's Creed*. Il vit le moment depuis cette personne.
- **Une empreinte = une seule influence.** Le héros peut tenter d'influencer **un** choix de cette personne, **une fois dans sa vie**. L'influence peut réussir ou échouer (persuasion, §5.2) ; une empreinte utilisée est consommée.
- [ouvert] **Peut-on créer une porte ?** Par exemple, amener quelqu'un à revenir toucher l'Arbre une autre année.
- [proposition] **Les années sans contact sont muettes.** Sous le petit dôme (dès 2050), presque plus personne ne touche l'Arbre : ces siècles sont presque fermés, réguliers « comme un code-barres ». Le verre coupe le présent du passé.
- [proposition] **La portée est celle du lieu** : la mémoire de l'Arbre couvre son ombre et ses racines (*genius loci*). Les descentes se jouent sur la ferme, autour de lui, et la zone jouable grandit avec l'Arbre (quelques mètres en 1650 ; la cour, la maison et le pré en 1950).
- [proposition] **Seul le vivant s'écrit.** Agir dans le passé exige d'écrire dans le cambium vivant ; le bois mort (une poutre, un meuble) ne se lit que comme un film, sans pouvoir agir. C'est pour ça que l'Arbre, dernier vieux bois vivant, est la seule porte.

### 4.3 La découverte : un fabuleux hasard (validé le 2026-12-01)
La main sur le tronc est abandonnée. **C'est par un fabuleux hasard que Line redémarre le Mementus**, dans le labo où le frère et la sœur cherchaient autre chose.

- **Le départ (validé le 2026-12-01)** : après la brèche, les malades de la Grande Faim débordent, et le service de Carl ne tient plus. Pas de visage précis à sauver : c'est tout le service qui sombre. Line sait vaguement que le **centre de contrôle** stocke des connaissances. Elle veut aller voir par elle-même et demande à Carl de l'accompagner. Il accepte à contrecœur de quitter son service pour s'embarquer dans l'aventure.
- **L'acte I, dans l'ordre (validé le 2026-12-01)** :
  1. le trajet vers le centre, à travers le dôme qui s'ensable. C'est un vrai périple : le service de Carl est loin du centre. Le trajet sert à montrer la complicité du frère et de la sœur, leur attachement, leurs souvenirs communs, pour que la perte de ces souvenirs pèse plus tard (validé le 2026-12-01) ;
  2. le parcours des ruines du centre de contrôle, dans le socle de la Flèche, écrasé par les décombres du sommet puis ravagé par l'incendie (§2.10) ;
  3. l'accès au cœur de la Flèche : le petit dôme et le vieux labo, au centre du centre ;
  4. les recherches : le savoir espéré n'est plus là, et les réserves de graines ont été détruites par les décombres puis l'incendie. Le terminal de la réserve est mort, écran fendu ; seul le vieux terminal du labo, au cœur, marche encore (référence : `references/ref_reserve.jpg`) ;
  5. le désespoir ;
  6. l'activation du système, par le fabuleux hasard ci-dessous.
- **Pourquoi la machine marche encore** : le labo, bâti vers 2050, est plus ancien que la Flèche et a gardé sa propre alimentation de secours. Il ne dépendait pas de l'énergie de la Flèche, et le petit dôme l'a protégé des décombres.
- **Le mot « graine »** : Dans le labo, protégé par le petit dôme, Line rallume un vieux terminal relié au catalogue des réserves et lance une recherche avec le seul mot qu'elle a, « graine ». En 3000, c'est un mot à moitié perdu (§2.8) : dans les serres, on dit « lot », « intrant », « lignée ». Le vieux catalogue ne trouve qu'une entrée vivante : **« gland, 1650, échantillon unique »**. C'est l'Arbre lui-même, classé comme une graine. Le système réveille l'appareil associé à l'échantillon : le Mementus, branché sur l'Arbre par sa caroteuse. Il ne restait qu'une seule semence vivante dans toute la réserve, et elle mesure trente mètres.
- **Le geste** (validé le 2026-12-01, `references/ref_activation.jpg`) : en 3000, tous les terminaux s'ouvrent par la paume, un geste que les techniciens font cent fois par jour. Pour valider le chargement, Line pose la main sur le lecteur, comme toujours, et la machine la projette. Carl rattrape son corps qui s'effondre : il devient le veilleur dès la première seconde. L'Arbre enregistre les mains, la machine lit les mains, Line entre par la sienne.
- [proposition] **Le prologue** : le Mementus commence par le cerne le plus ancien, celui de 1650. La première empreinte est celle de la paysanne qui tasse la terre sur le gland. Line habite son corps quelques secondes, les mains dans la terre froide, puis la machine décroche. Le joueur voit l'origine de tout, apprend la règle et touche de la terre, ce que personne n'a fait depuis des siècles.

Pistes écartées : une session de test restée ouverte depuis l'arrêt du programme (le premier saut serait choisi par quelqu'un du passé) ; le courant du labo détourné pour sauver une serre (l'action ne se passe pas au labo).

### 4.4 L'Arbre, seule porte
- **Son allure** : un chêne colossal et unique, trapu, au tronc de plusieurs mètres de large, aux racines-contreforts énormes, la couronne large et pleine, plus large que haute. **Il reste toujours intact, quelle que soit l'époque** (validé le 2026-12-01) : ni tronc creux, ni couronne cassée, même après la brèche. Référence : `godot/art/recit/v2/references/ref_coeur.jpg`. Il écrase tout ce qui l'entoure (demande du propriétaire, 2026-11-30 : « nettement plus massif »). Géométrie des planches : `docs/jeu/canon_visuel.md`.
- **Son âge** : environ 1350 ans en 3000. Pour un chêne seul, c'est exceptionnel **[à sourcer : âge des plus vieux chênes]**. Qu'il traverse plus de treize siècles intact, sans creux ni cassure, est une **fantaisie assumée** : elle va avec ses loci uniques. Le moteur, lui, continue de simuler les cassures et la réitération pour les autres arbres ; seul l'Arbre du récit y échappe.
- **Pourquoi il a été gardé (validé le 2026-11-30)** : **ses gènes qui permettent d'enregistrer les souvenirs sont uniques** [fantaisie assumée]. Le premier complexe (vers 2050) séquence tout ce qui pousse sur la ferme ; le génome du chêne porte des **loci sans équivalent**. On le juge unique, on l'épargne, et on bâtit autour de lui le premier dôme et le laboratoire. S'y ajoute la vraie science : ses cernes sont une archive de climat, et MASTER s'est calibré dessus.
- **Le seul arbre du dôme** : tous les autres ont été abattus pour faire de la place.
- [proposition] **Des cernes sans saisons** : un chêne a besoin d'hiver (levée de dormance) **[à sourcer]**. Sous le dôme, MASTER a dû maintenir un faux hiver dans son secteur.

### 4.5 Le programme *Genus Loci* et le Mementus (validé le 2026-11-30)
- ***Genus Loci*** est le programme de BIOSEEED qui exploite la mémoire des cernes pour remonter le temps. **L'Arbre est le vecteur**, le programme n'est que l'outil.
- **Le Mementus** lit cette mémoire par une **caroteuse branchée en permanence dans le tronc** (validé le 2026-12-01, `ref_activation.jpg`) : une conduite part du terminal, longe le sol et entre dans l'Arbre au pied du tronc. Elle s'inspire de la tarière de Pressler, l'outil réel des dendrologues qui extrait un cylindre de bois sans abattre l'arbre **[à sourcer]**, mais elle reste en place et lit les cernes sans rien prélever. Il affiche pour chaque cerne le climat de l'année et ses empreintes ; il projette le héros dans le corps de celui qui a laissé l'empreinte.
- [proposition] **Lire, c'est écrire** : chaque descente inscrit un peu du héros dans le bois. C'est la version technique de « la mémoire contre la mémoire », et l'effacement (§4.6) en est la conséquence physique.
- [proposition] **Pourquoi le labo a été abandonné** : les premiers sujets de test se sont effacés ; le programme a été arrêté et le labo scellé.
- **L'étude de l'Arbre vient plus tard dans l'histoire** [ouvert : quand et comment]. Depuis le terminal, par la caroteuse, le génome du chêne s'affiche, et ses loci de mémoire **n'ont pas l'apparence des autres** (sans nom, instables, d'une autre couleur). [proposition] Chaque locus décodé ouvre quelque chose : des cernes plus anciens, une meilleure maîtrise des descentes, un coût plus faible.

### 4.6 Le coût : l'effacement (validé le 2026-11-30)
**Le vrai arc est « la mémoire contre la mémoire » : ce que tu ramènes du passé, tu le paies de ce que tu y laisses.**

1. **L'effacement.** À chaque descente, le héros laisse dans le passé un souvenir et une part de sa substance. Son corps devient progressivement éthéré, en filigrane, fantomatique : d'abord le bout des doigts, puis les mains, enfin le visage. Jusqu'à disparaître complètement si l'on va au bout. Les souvenirs cédés ne reviennent jamais.
2. [proposition] **Les souvenirs sont plantés, pas détruits.** Le souvenir cédé reste chez la personne qu'on a habitée. Exemple : le héros cède la berceuse de sa mère ; au retour, elle est devenue une tradition de la ferme, transmise depuis trois siècles.
3. [proposition] **Une jauge à double sens** : plus le héros s'efface au présent, plus son influence pèse dans le passé.
4. **Le paradoxe touche Carl** (revu le 2026-12-01). Changer le passé change le présent, par enchaînement de causes, et c'est Carl, resté au présent, qui le subit. **Leurs souvenirs communs divergent** : une enfance que l'un se rappelle et l'autre non, une maison, un jeu, une dispute qui n'ont existé que pour l'un des deux. [proposition] Les deux coûts se croisent : l'effacement retire à Line ses propres souvenirs (Carl se rappelle la berceuse de leur mère, elle non) ; le paradoxe réécrit ceux de Carl (Line se rappelle un été qu'il n'a jamais vécu). Le joueur voit ainsi deux pertes différentes sur un même passé.
- **Règle de jouabilité** : aucun de ces coûts ne fait perdre la partie ; le joueur paie en conséquences de récit, choisies et visibles.

Abandonnés : les marques d'écorce, la honte et la chute de calibre comme coût ; le don hérité et la compatibilité de lignée ; la découverte par la main sur le tronc ; « des voix dans les cernes » (les sujets effacés qui vivraient dans l'Arbre).

---

## 5. Les mécaniques

### 5.1 La boucle
1. **Présent** (point & click peint) : explorer, enquêter, survivre à la faim, sous le sablier.
2. **Simuler, dans la console de MASTER** [proposition, idée du propriétaire] : avant de descendre, le héros teste son conseil dans MASTER. Il sème, accélère le temps, regarde pousser sur cinquante ans. Les vues du simulateur (planches, banc, croissance accélérée) sont la console de MASTER : la machine qui a fait le monde clos sert à le réparer. Simuler ne coûte rien, mais MASTER a des **angles morts** : ce qui a été oublié, il ne peut pas le prévoir (§5.3). Il affiche désormais ce qu'il ignore, comme les « Écarts connus » de notre moteur.
3. **Descente** : habiter celui qui a touché l'Arbre et tenter d'influencer un de ses choix (dialogues, persuasion), puis jouer les gestes en 3D sur la vraie plante simulée. Descendre coûte (§4.6) : on a le choix entre se fier au modèle gratuit et payer pour le vrai.
4. **Rejeu** : le moteur fait passer les décennies, sans tricherie. Mêmes gestes, même monde.
5. **Retour** : le présent est changé (lignées entrées sous le dôme, graines, ce que MASTER a appris, factions, famille). **Le passé nourrit littéralement le présent** : la faim baisse ou monte selon ce qu'on y a fait.

**Le cœur du jeu : les graines et les gestes d'entretien** : semer, garder les graines, sélectionner, greffer, tailler, planter une haie, ne pas drainer un pré. **Enjeu concret** : ramener des variétés anciennes **résistantes à la sécheresse**, capables de tenir dans un dôme qui s'assèche. Le moteur du potager simule déjà le stress hydrique (méthode FAO-56) et peut juger sans tricher si une graine ramenée tiendra.

**Frontière à tenir** : le bois est réel, la console est un modèle. Le passé n'est jamais révélé comme une simulation de MASTER : ce retournement annulerait le coût des descentes. Une ambiguïté plus fine reste permise (MASTER prédit des choses qui arrivent vraiment).

### 5.2 Convaincre : trois axes, simples
- **Raison** et **Cœur** sont innés ; **la Main s'apprend**.
- Trois crans par axe : faible, moyen, fort.
- **La Main part faible pour les deux héros** : personne en l'an 3000 ne sait tenir un outil de culture. Line sait réparer une machine, pas tenir une bêche. La Main monte quand on apprend un geste dans le corps de celui qu'on habite.
- **Céder un souvenir fait descendre Raison ou Cœur d'un cran**, selon le souvenir.
- **Chaque époque croit à une façon de convaincre** : un paysan regarde si tu sais tenir l'outil (Main), un fondateur d'entreprise n'écoute que les données (Raison). Line part forte en Raison : les époques qui croient au Cœur ou à la Main lui sont plus difficiles.
- [proposition] **L'effacement joue aussi** : plus le héros s'efface, mieux il est entendu dans le passé et moins il l'est au présent.
- En une phrase : *on perd sa tête et son cœur dans le passé, et on y gagne des mains.*
- Le propriétaire a validé le principe mais le juge « déjà velu » : à garder aussi simple que possible.

### 5.3 Les Oubliées
Les plantes jugées « sans intérêt » par BIOSEEED, et laissées hors du dôme. Ce sont des **quêtes annexes** : dans le passé, les sauver (garder une bouture, semer, cacher un pied, les faire entrer dans l'Arche) ; dans le présent, elles **réapparaissent**, d'abord dans le Jardin des Oubliées autour de l'Arbre [proposition : le lieu de base du joueur]. Le futur retrouve ses couleurs à mesure qu'on joue. Elles ont un **effet réel dans la simulation** : un joueur qui les néglige peut finir la quête principale, mais avec un monde plus fragile.

[proposition] **Chaque famille réactive aussi un module de MASTER** : sans pollinisateurs dans ses données, MASTER ne sait pas modéliser la pollinisation par les insectes ; sans les savoirs des simples et des haies, il ne les prévoit pas. Ce qu'on a oublié, la machine ne peut pas le prévoir.

| Famille | Exemples | Lore | Effet en jeu |
|---|---|---|---|
| **Mellifères** | sauges, romarin, lavande, trèfle | les pollinisateurs ont disparu, tout est pollinisé par assistance, et les drones sont tombés avec MASTER | sauver les mellifères (et les insectes avec elles) garde les pollinisateurs en vie à travers les siècles ; la première abeille du présent est une créature de légende. **Débloque la multiplication des lignées pollinisées par les insectes** (verrou de la quête principale). |
| **Médicinales** | sauge officinale, romarin, camomille | BIOSEEED produisait aussi les médicaments ; sa chute coupe les soins | seuls remèdes du présent : soigner le service de Carl, négocier avec les factions. Carl sait à quoi elles servent ; Line doit aller les chercher dans le passé. |
| **De haie** | églantier, aubépine, prunellier | abri des auxiliaires, coupe-vent, eau retenue | **résilience** : la maladie, les ravageurs et le sable avancent moins vite |
| **Parfumées** | roses anciennes, sauge sclarée, chèvrefeuille | souvent multipliées par bouture, de main en main : une variété perdue l'est pour toujours | **trophées**, les plus dures à récupérer (quêtes sur plusieurs époques) ; **ancre** : une parfumée protège un souvenir choisi de l'effacement ; chaque parfumée possédée réduit le prix des descentes. Lien odeur et mémoire **[à sourcer]**. |

**Le double sens** : le héros paie le monde en couleur avec ses souvenirs. Voir refleurir autour de l'Arbre un rosier qu'on ne se rappelle plus avoir aimé est un piètre échange. Les parfumées sont la seule façon de garder ce qui compte le plus.

Rejeté : les « souvenirs greffés » des ancêtres à la place des siens (idée du porte-greffe).

### 5.4 Répartition des arcs du simulateur

| Arc | Rôle dans le jeu |
|---|---|
| Arbres | portes du temps (cernes), haies et chênaie, gestes d'entretien |
| Potager | quête principale : retrouver la diversité des cultures, des variétés qui tiennent la sécheresse |
| Fleurs | les Oubliées : quêtes annexes, couleurs du futur, résilience |
| Serre (plus tard) | les exotiques [à repenser : le dehors étant mort, elles ne peuvent venir que du passé] |

### 5.5 Le terminal de MASTER et les gènes (validé le 2026-11-30)
- **Des manipulations « à l'ancienne »** sur un terminal de ce qui reste de MASTER : vieux, en ligne de commande, lent. Line sait s'en servir.
- **La plante « parfaite »** : le terminal contient les lignées d'élite sélectionnées par MASTER. Le joueur y bouge un gène et le simulateur fait pousser la plante : les fleurs d'un fruitier passent du blanc au rose, par exemple. C'est la mécanique d'étude des gènes, et le tutoriel du terminal.
- [proposition] **Une seule version par locus** : sur chaque locus, la lignée de MASTER n'a qu'une version du gène ; les autres s'affichent grisées, « perdues ». Elles n'existent plus que dans le passé, et les graines ramenées des descentes les débloquent. La quête devient concrète : retrouver des versions de gènes, puis les tester dans le terminal.
- **Rigueur** : le moteur porte des **traits** (blocs des génomes `data/species/*.ron`, dont la couleur des fleurs) ; l'interface n'affiche le nom d'un vrai gène que s'il est sourcé (par exemple MYB10 pour la couleur rouge chez le pommier **[à sourcer]**). Seuls les loci anormaux de l'Arbre sont de la fantaisie, et ils sont présentés différemment (§4.5).

---

## 6. Structure

- **Un seul jeu complet**, en plusieurs chapitres [ouvert : combien]. Équipe : le propriétaire et Claude ; pas de contrainte de temps.
- **Un chapitre = une empreinte (celle de quelqu'un qui a touché l'Arbre à son époque) et un point de bascule.** [proposition] Six chapitres :

| Chapitre | Époque | Qui a touché l'Arbre | Point de bascule |
|---|---|---|---|
| I | vers 1870 | la semeuse (Perrine de la v1, transposée) | diversité maximale : quelles graines garder, et comment |
| II | vers 1950 | un paysan de la ferme | hybrides et engrais |
| III | vers 2050 | une agronome de la famille, et le jeune fondateur | **la maison est rasée** : le premier complexe de BIOSEEED et le premier dôme sont bâtis autour de l'Arbre [proposition] |
| IV | vers 2100 | **le fondateur de BIOSEEED** | **l'Arche** : ce qui entre sous le dôme (lignées, plantes, insectes) et qui entre. Le vrai point de bascule du jeu, son cœur moral. |
| V | vers 2250 | quelqu'un de l'âge du dôme [ouvert : qui touche encore l'Arbre sous le petit dôme ?] | les dernières haies et les derniers jardins du dôme tombent pour faire de la place |
| VI | vers 3000 | Line et Carl | le présent, sous le sablier |

- **Réutilisation de la tranche v1** : le bocage, la tempête, Perrine, la serpe et la rondelle comme carte des chapitres deviennent le matériau du chapitre I, sans nom de lieu réel. La date passe de 1801 à la période de diversité maximale [ouvert].

---

## 7. Ce qu'il faudra au moteur (lots futurs, non lancés)

- **Un chêne d'environ 1350 ans**, toujours intact (fantaisie assumée). Le moteur simule aujourd'hui de 100 à 300 ans ; longévité des très vieux chênes **[à sourcer]**.
- **Le climat du dôme** : un climat constant et piloté (sans saisons) de 2100 à 3000, puis la dérive après la brèche (chaleur, sécheresse, poussière). Le moteur prend déjà le climat en entrée.
- **La console de MASTER** : les vues existantes du simulateur (planches, banc, croissance accélérée) habillées en terminal, avec des modules désactivés tant que les Oubliées correspondantes ne sont pas sauvées.
- **Pollinisation** : un facteur de nouaison lié aux mellifères présentes (la nouaison est prévue dans l'arc potager, §3.6 de `docs/potager/conception.md`).
- **Haies** : forme de croissance, effet coupe-vent, abri des auxiliaires.
- **Diversité génétique, maladie et sélection** : le laboratoire de semences (M6 de `docs/roadmap.md`) devient une priorité du récit.
- **L'état du monde présent** calculé à partir du rejeu (lignées entrées sous le dôme, rendements, haies) pour piloter les retours.

---

## 8. *Genus Loci* et les fins [à creuser avec soin]

**Tranché** : *Genus Loci* est le programme de BIOSEEED pour descendre et remonter (§1, §4.5). Ce n'est plus une entité à part.

Le propriétaire veut consacrer une discussion à part au reste : « c'est un bon morceau à ne pas rater ». Questions à trancher :
- **L'Arbre a-t-il une voix ?** La voix qui ne dit que ce que le bois sait (v1, §1, point 4) peut être celle de l'Arbre. Rejeté le 2026-11-30 : les voix des sujets effacés dans les cernes.
- **Ce que l'Arbre veut**, s'il veut quelque chose : se souvenir, être transmis, s'éteindre ?
- **Le couple MASTER et *Genus Loci*** : l'un mesure, l'autre se souvient. Les fins peuvent jouer sur leur rapport.
- **Les fins**, toutes jugées par la simulation. Pistes évoquées : redémarrer MASTER nourri des savoirs retrouvés, le laisser mort et rendre le savoir aux gens, le transformer en gardien de la diversité ; pour Line, exister encore ou s'effacer dans un monde guéri ; pour Carl, ce qu'il reste de leur enfance commune.

---

## 9. Points encore ouverts

1. Ce que veut l'Arbre, s'il a une voix, et les fins (§8).
2. Le nombre et le découpage des chapitres (§6).
3. Peut-on créer une porte (§4.2) ?
4. Le nom de la catastrophe d'avant le dôme, et l'ordre de grandeur du dôme (§2.1, §2.9).
6. Le nom de la ferme.
7. L'ordre de naissance de Carl et Line.
8. Le lieu de base du joueur dans le présent (Jardin des Oubliées autour de l'Arbre ?).
9. Vérification juridique des noms BIOSEEED et Mementus avant la sortie.
10. Peintures du présent : une série sert de support de discussion (artefact du 2026-11-30) ; les peintures définitives viendront une fois la conception stabilisée. Ne pas graver BIOSEEED dans un logo avant la vérification juridique.

---

## 10. Faits réels cités, à sourcer

| Fait | Section |
|---|---|
| Environ 75 % de la diversité génétique des cultures perdue au XXe siècle (FAO) | §2.1 |
| Concentration du marché mondial des semences | §2.1 |
| Dérive génétique et appauvrissement dans une population close | §1 (le mur) |
| Durée de vie des semences en banque de graines | §1 (le mur), §4.3 |
| Normes de commercialisation des fruits : catégories Extra, I, II | §2.3 |
| Biosphere 2 : mort des pollinisateurs dans une serre close | §2.5 |
| Pollinisation manuelle de vergers en Chine | §2.5 |
| Brevets sur les semences, catalogues officiels de variétés | §2.6 |
| Tempêtes de poussière dangereuses pour la respiration | §2.9 |
| Tolérance des chênes à la sécheresse, enracinement profond | §2.10 |
| Besoin de froid (levée de dormance) des chênes | §4.4 |
| Les très vieux chênes sont souvent creux ; longévité des chênes | §4.4, §7 |
| Clone de *Quercus palmeri* estimé à plus de 13 000 ans (May et al., 2009) | §4.4 |
| La dendroclimatologie reconstruit le climat à partir des cernes ; cernes de gel ; bois de tension du chêne | §4.1, §4.4 |
| Lien entre odorat et mémoire | §5.3 |
| Tarière de Pressler (carotte de sondage sans abattre l'arbre), modèle de la caroteuse du Mementus | §4.5 |
| Gènes de la couleur des fleurs et des fruits (MYB10 chez le pommier) | §5.5 |
| Sauges mellifères ; *Salvia* de *salvare* ; sirop de cynorrhodon au Royaume-Uni pendant la Seconde Guerre mondiale | §5.3 |
| L'arrachage des haies favorise l'érosion | §5.3 |
| Précédents réels de vulnérabilité par uniformité : famine irlandaise, banane Gros Michel, helminthosporiose du maïs en 1970 | §1 (thèse) |

---

## Journal des décisions du propriétaire

**2026-11-29**
- Pas de lieux réels (Rennes, Bretagne) : un monde fictif, plus simple à vendre et plus ouvert.
- Garder la descente dans le passé par les cernes, le paradoxe de boucle temporelle et la rencontre avec la semeuse ; l'enjeu « sauver un arbre du vent » est trop faible.
- *Genus Loci : Seed Master* est le nom de l'ensemble (arbres, fruits, légumes, fleurs, tout scénario botanique) et le titre du jeu.
- Le paradoxe personnel (l'ancêtre) est validé ; le pouvoir de remonter le temps est un don du héros.
- Présent au XXVe siècle, futur proche de notre époque, utopie biomoderne au goût amer ; l'hyper-optimisation mène à une impasse génétique. (Remplacé le 2026-11-30 par le XXXe siècle.)
- SEED MASTER : corporation, monopole agroalimentaire et pharmaceutique, labo, système et IA ; elle a « acheté le monde » par alliances, rachats et fusions, et l'a rasé en monocultures.
- Le don ne peut pas servir tout de suite faute d'arbre ; la porte est un arbre de plusieurs siècles autour duquel un labo désaffecté a été bâti. (Revu le 2026-11-30 : le don se découvre à l'Arbre.)
- « Alliance » et « MASTER » validés ; « le Silence » rejeté.
- Le fondateur de l'Alliance est un ancêtre du héros.
- Deux héros au choix, un homme et une femme, à personnalité et apparence fixes.
- Révélation du don par contact avec du bois de chêne dans un monde de composites.
- Les fleurs deviennent les plantes oubliées qui recolorent le futur.

**2026-11-30**
- Un frère et une sœur, pas de variante aîné/cadet selon le héros ; l'autre est directement touché par le paradoxe.
- Acte I : une lutte viscérale contre la faim ; les factions en couche supplémentaire.
- Coût du don : « la mémoire contre la mémoire » et le paradoxe de lignée par les actes des ancêtres.
- Les Oubliées doivent avoir un vrai effet de jeu ; lore des mellifères (pollinisateurs disparus), médicinales (BIOSEEED faisait les médicaments), parfumées (trophées, mémoire, dégâts réduits).
- Un seul jeu complet en plusieurs chapitres ; pas de contrainte de temps ; équipe de deux.
- Double nom du mal : « Défaillance de rendement systémique (DRS) » et « la Grande Faim ».
- Porte-greffe (souvenirs greffés) rejeté.
- Calibre Extra / I / II / Hors-Calibre validé.
- Axes Raison / Cœur / Main validés en principe, à garder simples.
- Nom de la corporation : BIOSEEED (« biocide master » avec MASTER), le triple E ayant un sens.
- Prénoms : Carl et Line.
- Les passages dans le simulateur deviennent la console de MASTER (idée du propriétaire).
- ***Genus Loci* est le don** ; la question de l'entité est résolue. (Remplacé le même jour : *Genus Loci* est le programme de BIOSEEED.)
- La découverte par la bêche et l'écharde est abandonnée, jugée alambiquée : le don se découvre au contact de l'Arbre, dans le labo, par concours de circonstances, alors que le héros y cherche une autre solution.
- Présent au **XXXe siècle** (vers 3000) : le XXVe siècle était trop proche pour un vrai mur (contre-exemple : *Idiocratie*). Notre calendrier est gardé.
- Référence d'ambiance : *Le Drame de l'an 3000* (Aimé Blanc, 1946).
- Nom de la corporation confirmé : **BIOSEEED** ; les graphies BIO-SE3D et BIOSE³D ont été envisagées et écartées.
- Métiers : **Line, technicienne des serres scellées** ; **Carl, soignant** dans un service de la Grande Faim. Trier des légumes n'est plus un métier humain en l'an 3000.
- Le futur « qui aurait oublié » ne convainc pas : **le dôme** remplace l'oubli par un enfermement. Vers 2100, une partie du monde est mise sous un dôme pour se protéger ; ce qui devait la confiner est ce qui reste, le dehors est réduit à néant. Ça explique le ciel piloté, les monocultures, le rendement à outrance et les manquements éthiques.
- Le dôme est très grand mais pas continental ; la brèche est **au centre**, un **accident venu de l'intérieur**, impossible à réparer si haut ; dehors, un **désert aride à l'air irrespirable** ; le seul vivant est sous le dôme. L'histoire commence avec la brèche et la panne du système, ce qui explique qu'il ne reste qu'un arbre.
- Rejetés : la Rouille (maladie des plantes), MASTER qui ouvre lui-même le dôme, la pandémie, le dôme continental.
- **L'effacement** remplace les marques d'écorce et la honte : le corps devient progressivement éthéré, en filigrane, fantomatique. Le vrai arc est « la mémoire contre la mémoire » : en ramenant du passé, on y laisse une part de soi, jusqu'à disparaître complètement.
- Le terme « aïeul » est remplacé par **ancêtre** (« souche », « ascendant » et « porte-graine » écartés).
- **Le terminal de MASTER** : des manipulations « à l'ancienne » pour étudier les gènes à partir d'une plante « parfaite » sélectionnée par MASTER (bouger un gène, voir les fleurs d'un fruitier devenir blanches ou roses).
- **Une raison technique au retour dans le temps**, à la manière de l'Animus d'*Assassin's Creed* : des gènes de l'Arbre, uniques, expliquent qu'on l'ait gardé et que le retour soit possible ; ils apparaissent différemment des autres dans l'interface (un peu de fantaisie assumée).
- ***Genus Loci* devient le nom du programme de BIOSEEED pour descendre et remonter.**
- L'étude de l'Arbre dans le terminal vient **plus tard dans l'histoire**.
- **Linnéa devient Line** : plus simple à prononcer, et le clin d'œil à Linné reste.
- **Le Mementus** désigne l'appareil du programme *Genus Loci* (sur le modèle de l'Animus d'*Assassin's Creed*).
- **Line voit les plantes** dans les serres (plus simple) : des lignées d'élite de MASTER, toutes identiques.
- **La maison de la ferme ne change pas** au fil des siècles (planches de 1650 à 2040 : la même maison) ; la bascule est sa démolition vers 2050 pour faire le centre du premier complexe de BIOSEEED.
- **Un dôme dans le dôme** : un premier petit dôme autour de l'Arbre vers 2050, le second, immense, vers 2100.
- **Refonte du don (2026-11-30, soir)** : le don hérité est jugé trop farfelu. Les cernes gardent le climat (vrai) et, part fantastique, l'empreinte de qui pose la main sur l'Arbre ; *Genus Loci* exploite cette donnée par le Mementus, l'Arbre est le vecteur. Le héros habite le corps de celui qui a touché l'Arbre (comme l'Animus) et peut influencer **un** de ses choix, une fois dans sa vie, avec succès ou échec. Line ou Carl redémarrent la machine par un fabuleux hasard (la main sur le tronc est abandonnée). L'Arbre a été gardé parce que ses gènes qui enregistrent les souvenirs sont uniques. Rejetés : les voix des effacés dans les cernes. Ouvert : créer une porte.
- **Même métier pour les deux héros, et forme du hasard (2026-12-01)** : Line et Carl sont tous deux techniciens des serres scellées, dans la même équipe ; le choix du héros ne change que des nuances. Le fabuleux hasard : venu au labo pour la réserve de semences, le héros cherche « graine », mot à moitié perdu, et le catalogue ne trouve que « gland, 1650, échantillon unique », l'Arbre ; la carotte se charge dans le Mementus. Propositions : la paume sur le lecteur, le prologue de 1650. Écartés : Carl soignant ; la session restée ouverte ; le courant détourné.
- **Le duo (2026-12-01, plus tard)** : on revient aux deux métiers (Line technicienne, Carl soignant) et les deux héros sont dans l'aventure ; il n'y a plus de choix de héros. C'est toujours Line qui descend ; Carl veille sur son corps au présent, et c'est lui que le paradoxe touche : leurs souvenirs communs divergent, une enfance que l'un se rappelle et l'autre non. Écartés : le même métier pour les deux ; des descentes alternées.
- **La déchirure (2026-12-01)** : grand dôme d'environ 5 km de haut ; le sommet se brise sur une centaine de mètres de diamètre (porté à environ 2 km le même jour) ; les décombres détruisent une partie du centre de contrôle, dont les réserves de graines, puis l'incendie achève le reste.
- **La Flèche massive et la calotte (2026-12-01)** : grand dôme en calotte surbaissée, environ 5 km de haut et 100 km de diamètre ; une seule Flèche massive, sans pilier secondaire, qui est à la fois centre de contrôle, réserve de graines, système d'énergie et gestion du ciel. Proposition : la Flèche brisée, le fût debout.
- **Le départ et l'acte I (2026-12-01)** : pas de visage précis à sauver, c'est tout le service de Carl qui ne tient plus. Line sait vaguement que le centre de contrôle stocke des connaissances ; elle y va et demande à Carl de l'accompagner, il accepte à contrecœur. Acte I : trajet vers le centre, ruines, accès au petit dôme, recherches, désespoir, activation du système.
- **La Flèche, plus massive (2026-12-01)** : base de l'ordre de 1 km de large, qui s'affine vers le haut ; l'image de référence du dôme, où elle fait environ 300 m, est à retoucher. L'estimation sur cette image confirme 5 km de haut et une calotte dont on ne voit qu'une partie.
- **Nouvelle référence du dôme (2026-12-01)** : le propriétaire a retouché l'image pour une Flèche massive : socle en terrasses d'environ 4 km, fût de 1,5 à 2,5 km, aiguilles. Elle remplace l'ancienne (`references/ref_dome.jpg`).
- **La brèche en image (2026-12-01)** : le propriétaire a retouché la référence du dôme pour montrer la Flèche après le désastre (`ref_breche.jpg`) ; la Flèche brisée est validée et la déchirure passe à environ 2 km.
- **L'Arbre au centre du centre (2026-12-01)** : la Flèche a été bâtie autour du petit dôme et du vieux labo ; l'Arbre est en son cœur, au centre exact du grand dôme. Abandonné : l'Arbre à 300 m du pied de la Flèche. Propositions : le puits de lumière ; le sable qui tombe par le puits sur le petit dôme ; le vrai soleil après la brèche.
- **L'Arbre intact et le cœur (2026-12-01)** : l'Arbre reste toujours intact, quelle que soit l'époque (abandonnés : le tronc creux, la couronne cassée et réitérée). Le propriétaire a fourni la référence du cœur (`ref_coeur.jpg`) : petit dôme à résille hexagonale sur un anneau bas de galeries, plan d'eau, oculus au sommet ; le puits est validé ; le ciel projeté sur les alvéoles est proposé.
- **La découverte en image (2026-12-01)** : référence `ref_decouverte.jpg`, le cœur en 3000 sous le jour et le sable, même cadrage que `ref_coeur`. Ouvert : oculus ouvert ou vitré.
- **L'oculus vitré (2026-12-01)** : le sable glisse sur le verre et s'amasse autour du petit dôme ; l'Arbre reste intact sous une cloche qui s'ensevelit, et la lumière baisse à mesure que le sable monte. Écarté : l'oculus ouvert, avec un filet de sable sur le tertre.
- **La réserve détruite en image (2026-12-01)** : référence `ref_reserve.jpg` (caméra F) : graines carbonisées, sable, cendres froides, terminal mort. Une première version, photographique, avec texte, emblème et feu encore actif, a été refaite par le propriétaire.
- **L'activation en image (2026-12-01)** : référence `ref_activation.jpg` : Line pose la paume sur le lecteur, Carl derrière elle, la main sur son épaule ; résille hexagonale, sable sur le verre, l'Arbre intact ; un câble lumineux relie le terminal aux racines. Le geste de la paume est validé.
- **La caroteuse (2026-12-01)** : le Mementus est relié à l'Arbre par une caroteuse branchée en permanence dans le tronc (la conduite lumineuse de `ref_activation`). Abandonnés : la carotte d'archive chargée dans la machine ; l'écriture dans le bois vivant par ce câble.
- **Plan du cœur (2026-12-01)** : le Mementus est de l'autre côté du plan d'eau, face à la grande arche ; `ref_decouverte` (depuis l'arche) et `ref_activation` (depuis le Mementus, l'arche au fond) se répondent en champ et contrechamp.
- **Le chantier de 2050 (2026-12-01)** : référence `ref_chantier_2050.jpg` (caméra A') : le petit dôme en construction autour de l'Arbre. Le critère de largeur du petit dôme passe de 3 fois à 2-2,5 fois la couronne.
- **Plus de lignée des héros (2026-12-01)** : c'est l'Arbre qui relie les époques, pas une famille. La ferme de 1650 n'est plus « de la lignée des héros », et un chapitre n'est plus « souvent celui d'un ancêtre » : c'est l'empreinte de quelqu'un qui a touché l'Arbre à son époque. L'Arbre est préservé, jamais cassé, brûlé ni coupé. Le fondateur de BIOSEEED n'est plus l'ancêtre des héros (décision du propriétaire) ; sa famille reste celle de la ferme de l'Arbre.
- **La maison de 1650 (2026-12-01)** : le mur blanc était un anachronisme. Le propriétaire a retouché la planche du gland : mêmes volumes qu'en 1950 (rez-de-chaussée, étage, combles), murs de moellons non enduits, tuiles moussues ; référence `ref_gland_1650.jpg`. Proposé : une planche du premier saut en vue subjective (les mains de la paysanne tassant la terre sur le gland, à l'automne, sans pousse).
- **Le premier saut en image (2026-12-01)** : référence `ref_premier_saut.jpg` (caméra G, vue subjective) : à genoux au bord du pré, près de la maison, les mains de la paysanne tassent la terre sur le gland, à l'automne. Refusés en cours de route : un point de vue couché au ras du sol, une plantation au milieu d'un grand champ, une texture de craquelure hors style, le chaume du mauvais côté.
- **Les planches de 1650 en miroir (2026-12-01)** : depuis le gland, on voyait la façade et le pignon gauche de la maison, ce qui plaçait le gland devant la maison et à sa gauche, contre la caméra A (Arbre à droite). Les deux planches (`ref_gland_1650`, `ref_premier_saut`) sont retournées en miroir : le gland est devant la maison et à sa droite. Canon : l'Arbre est au sud-est de la maison, un peu devant sa façade ; la maison montre son pignon à droite, côté Arbre, l'appentis au bout gauche. `ref_ferme_1950` est à refaire dans ce sens.
- **La planche de 1870 (2026-12-01)** : référence `ref_ferme_1870.jpg`, nouvelle référence de cadrage de la caméra A. Même maison qu'en 1650 (plan trapu, toit raide, pignon à droite à trois niveaux, appentis et bûcher à gauche, petits carreaux), l'Arbre à droite, un peu devant elle, environ 3 fois sa hauteur, tronc sans contreforts. Refusés en chemin : la maison longue et basse (maison de maître), la maison en tour, l'image de référence prise pour base.
- **La planche de 1950 refaite (2026-12-01)** : `ref_ferme_1950.jpg`, faite depuis `ref_ferme_1870` (même cadrage, même maison). L'Arbre a grandi (rapport ~3,2, tronc ~+28 %, conforme aux +23 % du canon) ; maïs hybride en rangs, bottes de foin, petit tracteur gris sans cabine de la fin des années 1940 (l'ancien, à cabine, faisait années 1960). Refusés en chemin : un tronc doublé avec contreforts, un maïs en bandes plates. L'ancienne planche (maison blanche, pignon à gauche) est gardée sous `ref_ferme_1950_v1_maison_blanche.jpg`.
- **BIOSEEED naissante, fondée sur la ferme (2026-12-01)** : en 2040, BIOSEEED n'est pas encore puissante ; le fils de la ferme y monte une société de génomique de terrain (labo accolé à la maison, drones, prélèvements). Le lieu s'explique : c'est sa maison. Le labo accolé devient le labo de 2050 quand la maison est rasée. Abandonné : « La ferme arpentée » (BIOSEEED déjà puissante, maison fermée). Planche : `ref_ferme_2040.jpg`, tronc retouché pour suivre le canon.
- **Le contexte de 2040 (2026-12-01)** : on séquence dans chaque région parce que le changement climatique impose d'anticiper et de trouver de nouvelles solutions ; BIOSEEED est l'une des sociétés de terrain nées de cet élan.
- **La palette par époque (2026-12-01)** : les planches refaites avaient dérivé vers un jaune sépia uniforme, de plus en plus chaud en avançant (1950 et 2040 à ~60 de chaleur). Règle validée : la couleur dit l'époque, progressivement, du doré du passé au blanc froid de l'arcologie (`canon_visuel.md` §1). `ref_ferme_1950` et `ref_ferme_2040` sont étalonnées en local (chaleur ~49 et ~38) ; un premier étalonnage, plus marqué, a été jugé trop rapide.
- **Des ciels différents (2026-12-01)** : 1870, 1950 et 2040 venaient de la même base et avaient le même ciel, nuage pour nuage. 1870 garde le grand cumulus ; 1950 reçoit un ciel d'été à cumulus moyens épars, peints au couteau (refusé en chemin : un ciel vide aux petits nuages nets, hors style). 2040 : ciel haut et clair à cirrus, d'abord d'un bleu électrique, pâli en local sur le ciel seul. Règle : deux planches voisines de la même caméra n'ont jamais le même ciel.
- **La diversité de 1870 (2026-12-01)** : la planche montrait un seul grand champ blond, sans la diversité que le texte annonce. `ref_ferme_1870` est refaite en mosaïque de petites parcelles entre les haies : blés de plusieurs teintes, haricots à rames, verger de poiriers, potager près de la maison, prairie fleurie, meules. Maison, Arbre et ciel inchangés ; le sol est réchauffé en local (~120) pour rester plus chaud que 1950 (~117). Le contraste avec les rangs droits de 1950 se voit maintenant.
- **La catastrophe, revue (2026-12-01)** : le dérèglement s'accélère, l'agriculture « comme on la connaissait » s'effondre, viennent les instabilités, les famines et les guerres ; les corporations privées prennent de plus en plus de pouvoir et se substituent aux États. Retiré de la carte : « Le monde est mort de son uniformité » (l'idée reste au §1, la diversité perdue). La planche de 2060-2100 est à refaire en caméra A' à partir de `ref_chantier_2050`.
- **La planche de 2080 (2026-12-01)** : `ref_complexe_2080.jpg`, caméra A', faite depuis `ref_chantier_2050`. Le petit dôme est fini (résille hexagonale vitrée sur l'anneau de galeries), l'Arbre est le même, le complexe a grandi (serres, panneaux solaires, mur blanc : le pouvoir passe aux corporations). Refusés en chemin : une cloche lisse à pans et un chêne rond (ancienne planche) ; un premier plan désertique, incohérent avec « la dernière région fertile » couverte en 2100. Écart toléré : dôme ~1,7 fois la couronne (canon 2 à 2,5), vide franc tout autour.
- **L'Arche en image (2026-12-01)** : `ref_arche_2100.jpg`, nouvelle caméra A'' (~2,5 km au sud, même axe). Au début du chantier, la Flèche est une ossature très ouverte de piliers et de nervures blancs ; le petit dôme et le labo sont visibles au fond de la clairière centrale, le futur puits (proposé : ~300 m). Autour : chantier, champs irrigués, collines sèches. Écart toléré : l'ossature fait ~10 fois le dôme au lieu de 12 à 20. Remplace l'ancienne planche (Flèche en aiguille, Arbre à côté).
- **L'âge du dôme en image (2026-12-01)** : `ref_age_dome.jpg`, référence de la caméra B. La Flèche y est massive (socle en terrasses, fût, aiguilles), la résille hexagonale se devine dans le ciel ; la rivière rejoint celle de `ref_arche_2100`. Palette : sol ~27, plus froid que 2100 (~40). Remplace l'ancienne planche à Flèche en aiguille.
- **Le présent passe en 3000 (2026-12-01)** : toutes les mentions de 2950 deviennent 3000, plus simple à saisir pour entrer dans l'univers. En découlent : l'Arbre a environ 1350 ans (« plus de treize siècles »), l'âge sous le dôme dure neuf siècles (au lieu de huit et demi), le cerne du présent est le 1350e. L'âge du dôme et la DRS : voir l'entrée suivante sur 2995.
- **Les haies tombent, en image (2026-12-01)** : `ref_haies_2250.jpg` (chapitre V). Des machines blanches à chenilles, dans le style des arcologies, avalent des haies champêtres aux couleurs variées (églantier, sureau, ronce, chèvrefeuille) ; des jalons blancs tracent déjà les futures parcelles géantes : les cultures attendent la fin des chantiers. La Flèche massive à gauche, une arcologie à droite, la résille hexagonale. Style : contrasté, blancs et ombres francs, pas de doré. Refusés en chemin : un petit drone hors style, une aiguille à droite, une résille en triangles, des chenilles en travers, des monocultures en rayures, un rendu trop illustré puis trop flou.
- **Chapitre « La dernière banque » retiré (2026-12-01)** : l'ancien chapitre VI (vers 2600, la dernière réserve de semences hors de BIOSEEED détruite) est supprimé, avec sa planche. Il reste six chapitres ; le présent (vers 3000) devient le chapitre VI.
- **Les factions à revoir (2026-12-01)** : retiré de la page l'embranchement « Une haie qui tient : les Hors-Calibre du présent deviennent un peuple de paysans » ; tout le pan « les factions changent avec le passé » est à revoir.
- **Le dehors, vers 2500 (2026-12-01)** : la carte « Le dehors » passe dans le passé, vers 2500 (cerne 850). Sa planche est à refaire en vue aérienne de très haut (caméra D revue) : le dôme entier, intact (pas de fumée avant la brèche), seul dans le désert.
- **Le dehors en image (2026-12-01)** : `ref_dehors_2500.jpg`, image clé du prologue (caméra D). Le dôme entier vu d'environ 30 km d'altitude, lentille de verre très plate sur un disque vert ; la Flèche massive au centre, exagérée pour être lisible ; une seule rivière, vivante dedans, lit sec dehors jusqu'au lac de barrage mort ; villes ensablées et routes droites ; tempêtes de poussière. Refusés en chemin : la fumée de la brèche (anachronique en 2500), une bulle haute, des ruines debout hors d'échelle, un désert orange façon Mars, un effet de maquette, une vue orbitale trop lointaine, une Flèche en cathédrale, un ciel et un verre craquelés. Étalonnages en local entre les retouches (contraste remonté de ~89 à ~165).
- **La DRS et l'énergie (2026-12-01)** : pendant la DRS, le système consomme de plus en plus d'énergie pour maintenir un monde viable sous le dôme. La planche de la DRS est à refaire entièrement.
- **La DRS en image (2026-12-01)** : `ref_drs.jpg`. La Flèche tourne à plein : la **colonne de lumière** qu'elle lance vers la voûte est validée comme l'image de l'énergie consommée pour maintenir les conditions (le propriétaire : elle correspond à « ça consomme plus d'énergie »). Vapeur autour du socle, conduites lumineuses dans les champs jaunis par plaques ; au premier plan, une file calme reçoit des blocs de ration gris, un écran ne montre qu'une courbe qui descend. Palette la plus froide de la série (presque monochrome), contraste remonté en local de ~122 à ~165.
- **Le sablier en image (2026-12-01)** : `ref_sablier.jpg`, fait depuis `ref_breche` (même point de vue sous l'arche), quelques semaines après. L'incendie est éteint, la Flèche brisée et noircie ; poussière et fumée forment un plafond coincé sous la voûte ; par le trou, un peu de vrai ciel et une colonne de sable qui tombe sur le centre ; les champs hors-sol sont morts, gagnés par les dunes ; ni haie ni arbre dans les champs. Palette : rupture assumée (lumière ocre-gris filtrée). L'ancienne planche (tour intacte, champs verts, haies, dôme raté) est abandonnée.
- **La DRS à partir de 2995 (2026-12-01)** : la DRS commence vers 2995 au lieu de 2920 ; l'âge du dôme couvre 2100-2995. Au début du récit, les héros ont environ cinq ans de crise derrière eux, et c'est la tension du système qui leur donne leur fonction : Line, à la maintenance des serres, très sollicitée ; Carl, au soutien du système de santé, face aux suites du rationnement progressif et du manque de minéraux dans la nourriture. Sur la page, la présentation des héros vient juste après la DRS.
- **DRS, phrase retirée (2026-12-01)** : « les écrans parlent en pourcentages, et ça ne fait pas encore peur » est retiré de la page et de la chronologie.
- **Carl a des moyens avant la brèche (2026-12-01)** : il ne « soigne sans médicaments » qu'après la brèche, quand la production de BIOSEEED s'arrête ; pendant la DRS, le système de santé fonctionne encore, sous tension.
- **« Brisée » plutôt que « décapitée » (2026-12-01)** : pour la Flèche après la brèche, on dit « brisée ».
- **Le cœur de la Flèche (2026-12-01)** : `ref_coeur` illustre désormais sa propre carte, juste après l'âge du dôme (le petit dôme au fond du puits, l'Arbre, le plan d'eau, l'oculus). La carte du départ (acte I) aura sa propre image.
- **Le trajet, mise en place de la perte (2026-12-01)** : le trajet vers le centre montre la complicité et l'attachement de Line et Carl ; c'est ce que l'effacement et le paradoxe leur prendront ensuite. Sur la planche du départ, la Flèche brisée n'est qu'une silhouette lointaine : l'hôpital est loin du centre.
- **Le départ en image (2026-12-01)** : `ref_depart.jpg`, première planche faite avec ChatGPT (projet « Genus Loci », avec `ref_line` et `ref_carl` en fichiers du projet). Dans le hall d'hôpital débordant, Line, sac à l'épaule, se tourne vers Carl, la main encore sur le lit d'une patiente ; par la verrière, la Flèche brisée n'est qu'une silhouette au loin. Refusés en chemin : une Flèche en cheminée, puis trop proche ; des visages qui dérivaient (Line rousse et frisée, Carl en jeune premier). Le canon gagne une section « Les personnages » (§8).
- **Carl corrigé (2026-12-01)** : `ref_depart.jpg` refaite avec `ref_carl` et `ref_line` joints au message (passerelle locale, sans intervention du propriétaire) : Carl a enfin le visage de sa référence (cheveux courts en bataille, oreilles décollées, visage large). Les versions précédentes, faites de mémoire ou avec les références dans les fichiers du projet, l'avaient changé d'homme.
- **Line corrigée aussi (2026-12-01)** : `ref_depart.jpg` refaite une dernière fois avec `ref_line` jointe au message : Line a ses sourcils fins, son visage ovale et ses yeux clairs. La retouche par l'éditeur d'image de ChatGPT, sans les références sous les yeux, ne suffisait pas.
- **Trois planches de l'acte I (2026-12-01)** : `ref_trajet_champ` (Line et Carl longent un champ hors-sol mort sans fin, moment de complicité ; Flèche brisée au loin, retouchée pour être massive), `ref_fleche_entree` (minuscules au pied du socle noirci, devant une porte immense à moitié ensablée), `ref_breche_carl` (vue subjective de Carl : sa main masque le soleil qui perce par la déchirure ; contraste entre la poussière dedans et le ciel bleu dehors ; né sous le dôme, il n'a jamais vu le vrai ciel). Générées avec ChatGPT, références des héros et de style jointes.
- **La main de Carl (2026-12-01)** : contre le soleil, la paume est tournée vers le ciel ; en vue subjective, on voit le dos de la main. `ref_breche_carl.jpg` corrigée en ce sens.
- **Le vivant agonise (2026-12-01)** : le présent était trop violent (« il n'y a plus rien du tout ») et ôtait son enjeu au jeu. Désormais, le sable gagne depuis le centre ; vers les bords le dôme tient, malade ; les cultures déclinent sans toutes mourir ; des herbes sauvages poussent dans les fissures. Rejeté : des jardins cachés des Hors-Calibre. La planche du champ devient un champ qui meurt, avec encore des rangs verts. Refaite le même jour (Line et Carl comparés aux références : inchangés) et étalonnée sur l'ancienne (chaleur ~40, contraste ~134, saturation 0,30).
