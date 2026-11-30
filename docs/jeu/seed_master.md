# *Genus Loci : Seed Master*, conception du récit (version 2)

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
| Le dôme et son envergure | `https://cdn.midjourney.com/edb5041b-ebb0-4e37-9752-4637aa142044/0_1.png` | `--sref` du présent, image prompt des vues du dôme |
| La ferme et le chêne, vers 1950 | `https://cdn.midjourney.com/c5486023-ee92-4b93-8c8c-b4e1b3545905/0_2.png` | image prompt des scènes de la ferme (1650 à 2100) |
| Line | `https://cdn.midjourney.com/02e7288e-fa90-4791-9938-1c382aac60f9/0_3.png` | image prompt de Line |
| Carl | `https://cdn.midjourney.com/891305e8-52b1-4b40-abc6-772835a4f8df/0_1.png` | image prompt de Carl |
| Le service de soins | `https://cdn.midjourney.com/bc84a5c0-f698-4229-9105-9924724f9081/0_1.png` | décor de Carl |
| L'effacement (les mains) | `https://cdn.midjourney.com/5eef059d-fae7-4b0e-907d-2a8ddb8d87c0/0_3.png` | motif de l'effacement |

Les autres planches de l'artefact ont été refaites le 2026-11-30 à partir de ces références et restent à valider.

**Géométrie des planches** : plan du site, caméras fixes, dômes et échelles de l'Arbre sont fixés dans `docs/jeu/canon_visuel.md` ; l'agent `controle-planches` l'applique à chaque planche (décision du propriétaire, 2026-11-30, après une série incohérente : toutes les planches non validées sont à reprendre).

Règles de cohérence relevées par le propriétaire : la maison de la ferme est la même de 1650 à 2040 ; le gland de 1650 germe à quelque distance de la maison (garder cette distance) ; à partir de 2050, le chêne est **entièrement sous** le petit dôme, comme sous une cloche ; l'Arbre de 2950 est colossal.

---

## 1. Pitch

> Vers 2100, pour sauver la dernière région fertile d'un monde devenu désert, l'Alliance BIOSEEED l'a couverte d'un dôme immense. Ça devait durer une génération. Huit siècles et demi plus tard, le dôme est tout ce qui reste de vivant. Puis le cœur de MASTER prend feu, la tour qui portait le sommet s'effondre, et du sable se met à tomber du centre du ciel. Les serres meurent en quelques semaines. Une technicienne des serres et son frère, soignant sans remèdes, cherchent une réserve de semences dans un laboratoire abandonné de BIOSEEED. Ils n'y trouvent que des graines mortes et un chêne de treize siècles, le dernier arbre. En le touchant, ils découvrent qu'ils peuvent descendre dans la mémoire de leurs ancêtres par le bois : c'est ce que cherchait *Genus Loci*, le programme abandonné de BIOSEEED. Chaque graine qu'ils ramènent du passé, ils la paient d'une part d'eux-mêmes qu'ils y laissent, jusqu'à s'effacer.

### Le titre
- **BIOSEEED MASTER** se prononce comme *biocide master*. Le monde de l'an 3000 n'entend pas le jeu de mots ; le joueur l'entend dès le début.
- ***Genus Loci* est le nom du programme de BIOSEEED pour descendre dans le passé et en revenir** (décision du 2026-11-30, qui remplace « le nom du don »). Il se lit à trois niveaux :
  - *genus*, la lignée, et aussi le « genre » des botanistes ;
  - *loci*, les lieux, et aussi, en génétique, les emplacements des gènes sur le chromosome ;
  - l'écho de *genius loci*, l'esprit du lieu.

  Le programme lit la lignée inscrite dans un lieu (l'Arbre) et dans des gènes (ses loci anormaux, §4.5).
- **Le titre oppose deux programmes de BIOSEEED** : MASTER mesure, *Genus Loci* se souvient. On simule avec l'un, on paie avec l'autre (§5.1).

### La thèse
**Ce que l'optimisation a jugé « sans intérêt » était ce qui faisait tenir le vivant** : la diversité des lignées, les haies, les insectes, les plantes médicinales et parfumées, les gestes des paysans. Le monde est mort de son uniformité ; l'Arche qui l'a sauvé a recommencé la même erreur en vase clos pendant huit siècles et demi. Le jeu le fait vivre au joueur, et la simulation le juge : rien n'y est affirmé que le moteur ne puisse montrer.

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
| vers 1650 | Un gland germe sur une ferme de la lignée des héros : **l'Arbre**. |
| 1850-1950 | La diversité des cultures est à son plus haut : chaque vallée a ses blés, ses poiriers, ses haricots ; chaque ferme garde ses graines. Environ 75 % de la diversité génétique des cultures aurait été perdue au XXe siècle **[à sourcer : FAO]**. |
| 2000-2080 | Grande consolidation : semenciers, chimistes, laboratoires pharmaceutiques et distributeurs fusionnent au nom de la démographie et de la sécurité alimentaire. Naissance de l'**Alliance BIOSEEED**, **fondée par un ancêtre des héros**, et de son système **MASTER**. Concentration réelle du marché des semences **[à sourcer]** ; aucune entreprise réelle n'est nommée dans le jeu. |
| 2060-2100 | **La catastrophe** : le climat se dérègle, les terres se dessèchent une à une, l'agriculture s'effondre, puis viennent les famines et les guerres. Le monde devient un désert [nom de la catastrophe : ouvert, sur le modèle du double nom de la Grande Faim]. |
| vers 2050 | **Le premier dôme** : la maison de la ferme, restée la même depuis des siècles, est rasée pour faire le centre du **premier complexe de BIOSEEED**. Un petit dôme de verre est bâti **autour de l'Arbre**. C'est la vraie bascule de la ferme. |
| vers 2100 | **L'Arche** : BIOSEEED couvre d'un dôme la dernière région fertile, pour la protéger le temps que le climat se rétablisse. Le fondateur décide **ce qui entre** (lignées, plantes, insectes) **et qui entre**. Le second dôme, immense, est centré sur le premier complexe : la Flèche s'élève à côté du petit dôme de l'Arbre. **Un dôme dans le dôme.** Le climat ne s'est jamais rétabli. |
| 2100-2920 | **L'âge du dôme** : arcologies, serres géantes, champs sans fin sous un ciel piloté par MASTER. Chaque mètre carré doit nourrir un nombre fixe de gens. Les derniers jardins, les dernières haies et les dernières réserves de semences hors de BIOSEEED disparaissent ; les mots du vivant se perdent (§2.8). |
| à partir de 2920 environ | **La DRS** : les rendements baissent lentement, c'est l'usure d'un monde clos. On en parle en pourcentages, et ça ne fait pas encore peur. |
| vers 2950 | **La brèche** (§2.10) : le cœur de MASTER prend feu, la Flèche s'effondre, le sommet du dôme se déchire. Les serres meurent en quelques semaines : **la Grande Faim**. Début du jeu. |

Une trentaine de générations séparent le fondateur des héros : il est devenu un mythe, une statue et un nom sur des façades. [proposition] Les héros ne savent pas qu'il est leur ancêtre, et l'apprendre est une révélation du récit.

### 2.2 L'Alliance BIOSEEED
- **Sigle** : **BIO**logical **S**ystems for **E**fficient, **E**quitable and **E**nduring **D**evelopment. Devise en français : **« Efficience, Équité, Éternité »**, gravée partout.
- **Les trois E** racontent le jeu : l'Efficience a été tenue, et c'est elle qui a tout tué ; l'Équité est trahie (le tri aux portes, le Calibre) ; l'Éternité s'effondre (la brèche). La devise s'effrite au fil des actes [proposition : une enseigne en ruine qui n'affiche plus que « BIOSE… D »].
- **Monopole** : nourriture **et** médicaments. Sa chute coupe les deux.
- **MASTER** : le système, l'IA qui a conseillé l'humanité puis piloté le dôme (climat, cultures, rations). **Son biais** : il a appris sur des archives qui ne gardaient que les gagnants (rendements, lignées d'élite, champs mesurés). Les savoirs qui ne s'écrivaient pas (haies, variétés locales, graines gardées, taille, mélanges) n'y figuraient pas. C'est un biais du survivant : MASTER a optimisé un monde dont il ne voyait que la moitié.
- **Le coupable est la métrique, pas l'outil** : MASTER simulait juste, mais il ne cherchait que le rendement. Les héros se servent du même moteur avec un autre objectif (§5.1).
- **La clé de la boucle temporelle** : si les ancêtres gardent, notent et transmettent autre chose, MASTER apprend autre chose, d'autres lignées entrent sous le dôme, et tout le présent change.
- **Juridique** : « Bioseed » est le nom d'un semencier réel (Inde, groupe DCM Shriram) et une marque déposée aux États-Unis. L'orthographe à trois E et le sigle propre au jeu nous en distinguent ; à faire vérifier par un spécialiste des marques avant la sortie commerciale.

### 2.3 Le Calibre
- Les fruits sont classés par apparence en catégories « Extra », « I » et « II » **[à sourcer : normes de commercialisation des fruits et légumes]**. En l'an 3000, la même logique s'applique aux humains, sans jamais être nommée comme une discrimination : c'est de la « santé publique ».
- [proposition] **Il naît aux portes de l'Arche** : vers 2100, il a fallu trier qui entrait sous le dôme. Les « Extra » descendent des admis.
- Chaque citoyen a un **calibre**, mesuré par les capteurs de l'arcologie (peau, symétrie, marqueurs biologiques, régularité nutritionnelle) : **Extra, Catégorie I, Catégorie II**. Le calibre ouvre les étages, les emplois, les rations, les rencontres.
- Les **Hors-Calibre** vivent aux marges du dôme, là où le climat est mal tenu.
- Le Calibre est un système de la société ; il ne fait plus partie du coût du don (§4.4). La « honte » des marques a été abandonnée.

### 2.4 La Grande Faim
- **Deux noms** : à l'écran, « Défaillance de rendement systémique (DRS) », le lent déclin d'avant la brèche ; dans la rue, **« la Grande Faim »**, ce qui arrive après, en quelques semaines.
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

**Les factions changent avec le passé** : une réserve de graines sauvée fait des Glaneurs des semenciers ; des haies qui ont tenu font des Hors-Calibre un peuple de paysans. Le passé change la politique du présent, pas seulement le paysage.

### 2.8 Les mots perdus [proposition]
Après huit siècles et demi sous le dôme, des mots du vivant n'ont plus de sens : « graine », « semer », « saison » (il n'y en a plus), « abeille », « verger », « pépin ». Les héros les croisent dans des archives sans savoir ce qu'ils désignent. On mesure ainsi la profondeur du temps sans aucune explication. Mécanique possible : chaque descente rend un mot, que le héros comprend désormais.

Référence d'ambiance : *Le Drame de l'an 3000* d'Aimé Blanc (1946), où les mots « femme » et « enfant » sont devenus des énigmes. On en garde l'idée générale, pas les détails ; on évite sa fin (deux survivants qui refondent l'humanité) : chez nous, le monde ne repart pas de zéro, il est réparé par le passé.

### 2.9 Le dôme et le dehors (validé le 2026-11-30)
- **Un dôme dans le dôme** (décision du 2026-11-30) : le premier, petit, est bâti vers 2050 autour de l'Arbre, à la place de la maison de la ferme, au centre du premier complexe de BIOSEEED ; le second, immense, vers 2100, est centré sur lui.
- **Le grand dôme** couvre **la dernière région fertile** de la planète, un grand bassin : immense, mais pas un continent. Il culmine à plusieurs kilomètres au centre [ordre de grandeur à fixer]. On assume une démesure d'ingénierie, sans prétendre qu'on saurait le construire.
- **La Flèche** : la tour centrale qui porte le sommet du dôme et abrite le cœur de MASTER. [validé le 2026-11-30, `canon_visuel.md` §2] Le centre du grand dôme est donc la Flèche, et non l'Arbre : l'Arbre et son petit dôme sont à son pied, à quelque 300 m ; à la brèche, elle tombe à l'opposé de l'Arbre.
- **Image de référence** (choisie par le propriétaire le 2026-11-30 : « ce qui représente le mieux mon imaginaire du dôme et de son envergure ») : arcologies et champs sous une voûte hexagonale à peine visible, la Flèche au centre. Midjourney : `https://cdn.midjourney.com/edb5041b-ebb0-4e37-9752-4637aa142044/0_1.png`. Toutes les planches gardent le style peint de référence (`godot/art/recit/LISEZMOI.md`).
- **Le dehors** : un **désert aride, battu par des tempêtes de poussière**, sous une chaleur mortelle. « Irrespirable » au sens de la poussière et de la chaleur, pas d'un air chimiquement empoisonné : rendre l'atmosphère de toute la planète chimiquement irrespirable ne serait pas crédible. Les tempêtes de poussière peuvent rendre l'air dangereux à respirer **[à sourcer]**.
- **Le seul vivant connu est sous le dôme.** Règle absolue, sans mystère sur l'extérieur : le mur est plus net, l'enjeu maximal.

### 2.10 La brèche et le sablier (validé le 2026-11-30)
- **Un accident venu de l'intérieur** : pendant la DRS, MASTER tourne à plein pour compenser des rendements qui baissent. Son cœur surchauffe et prend feu ; la Flèche s'effondre et déchire le sommet du dôme. Un seul accident fait tomber MASTER et perce le dôme.
- **Impossible à réparer** : seuls les drones de MASTER montaient aussi haut, et ils sont tombés avec lui. Plus personne ne sait construire à cette hauteur.
- **Le sablier** : du sable tombe du centre du ciel. La poussière et la chaleur entrent d'en haut, se déposent et s'étendent peu à peu : le dôme devient lentement le dehors. Le compte à rebours se lit dans le ciel, sans interface.
- **Pourquoi tout meurt** : les cultures hors-sol ne vivent pas sans MASTER (plus de pompes, de lumière, de nutriments), et la poussière et la chaleur achèvent ce qui tenait encore.
- **Pourquoi l'Arbre tient** : il pousse dans une vraie terre, avec des racines profondes, et les chênes supportent assez bien la sécheresse **[à sourcer]**. C'est le seul être vivant du dôme qui ne dépende d'aucune machine : tout ce que l'optimisation a produit meurt, ce qui venait d'avant tient. [proposition] **Son petit dôme le protège** : la brèche est au centre, juste au-dessus, mais le dôme de 2050 retient le sable qui tombe autour. Le dôme dans le dôme explique à la fois sa survie et pourquoi la région du labo est la plus touchée.

Rejetés pour la cause et la forme : un dôme continental ; une maladie des plantes (« la Rouille ») ; une pandémie ; MASTER qui ouvre lui-même le dôme ; un extérieur redevenu vivant.

---

## 3. Les héros

Le joueur choisit **Carl** ou **Line**, frère et sœur. Personnalité et apparence sont fixes ; l'ordre de naissance est fixe aussi [ouvert : lequel est l'aîné]. À eux deux, ils forment le nom de **Carl Linnaeus** (Linné), qui a nommé et classé le vivant ; eux ne l'ont jamais vu. Le clin d'œil doit se comprendre même sans y prêter attention.

**Principe du monde** : en l'an 3000, les machines mesurent tout ; les humains ne restent que là où la machine ne sait pas faire. Après la brèche, il en faut d'un coup beaucoup plus.

| | Line | Carl |
|---|---|---|
| Métier | **technicienne des serres scellées** : elle répare les machines des grandes serres (conduites de nutriments, bras, capteurs). Elle voit les plantes tous les jours, mais seulement les lignées « parfaites » de MASTER, toutes identiques. Elle sait rallumer un terminal de MASTER. Après la brèche, elle assiste à la mort des serres, et ses réparations ne servent plus à rien. | **soignant** dans un service de la Grande Faim. BIOSEEED fabriquait les médicaments et il n'y en a plus ; après la brèche, son service déborde. |
| Calibre | Extra | Extra |
| Personnalité | précise, ambitieuse, rationnelle ; croit au système parce qu'il l'a choisie ; sait aimer mais pas le dire | chaleureux, à l'écoute, charmeur ; lit les gens et croit sincèrement les protéger |
| Arc | passer des plantes parfaites au vivant | celui qui soignait les corps voit le sien s'effacer |
| Axes de départ | Raison forte, Cœur moyen | Cœur fort, Raison moyenne |

À eux deux, ils sont les mains d'un système qui ne tient plus : Line répare les machines qui nourrissaient le monde, Carl soigne les gens qu'elles ne nourrissent plus.

**Le paradoxe a un visage** : celui ou celle qu'on ne joue pas reste dans le présent et est le premier touché par le paradoxe de lignée (§4.4).

Rejetés : pour Line, calibreuse en station (trier des légumes n'est plus un métier humain en l'an 3000), goûteuse, gardienne du Catalogue, signataire de conformité, répartitrice des rations ; pour Carl, calibreur ou inspecteur du Calibre.

---

## 4. Le don et le programme *Genus Loci*

### 4.1 Ce qu'il est
Le héros peut **descendre dans la mémoire de ses ancêtres par le bois** : en touchant un bois qui a des cernes, il vit l'année que ces cernes ont gardée, dans la vie d'un ancêtre présent ce jour-là. Il y est présent, il parle, il peut convaincre et agir avec les gens. Le « don » est une **compatibilité héritée** : seule la lignée peut se synchroniser avec la mémoire de l'Arbre. Le programme *Genus Loci* de BIOSEEED en est l'explication technique (§4.5).

### 4.2 La découverte : par l'Arbre [proposition, remplace la bêche et l'écharde]
La version précédente (une bêche de contrebande et une écharde) a été jugée trop alambiquée. Le don est lié à l'Arbre et se découvre par concours de circonstances.

1. **La brèche** ouvre le jeu : le sable tombe du ciel, les serres meurent, la Grande Faim arrive en quelques semaines.
2. **Le motif.** La Grande Faim touche le frère ou la sœur qu'on ne joue pas. Si on joue Carl, le soignant n'a rien à donner à sa propre sœur ; si on joue Line, c'est son frère, qui a soigné tout le monde, qui dépérit. Le héros cherche une solution, illégale : une rumeur dit que les anciens labos de BIOSEEED gardaient des réserves de semences, et il y en a un sur l'ancienne ferme de la famille [ouvert : comment ils l'apprennent].
3. **L'acte I** : atteindre le labo. C'est une lutte viscérale contre la faim dans un monde qu'on croyait invulnérable : jauge de faim, corps qui parle (mains qui tremblent, vertiges), marché noir, sable qui tombe, délation.
4. **La solution rationnelle échoue.** La réserve est là, mais les graines sont mortes : elles ne germent plus depuis des siècles. MASTER se rallume à moitié sur un terminal de secours (c'est Line qui sait le faire, ou Carl qui la regarde faire) : il peut simuler, mais il n'a plus rien à planter.
5. **Le concours de circonstances.** L'Arbre est enfermé au cœur du bâtiment ; personne ne l'a touché depuis des générations, et c'est désormais le seul être vivant de la région. Trois variantes :
   - a. le sol cède et le héros se rattrape à une racine ;
   - b. le sable crève une verrière et le héros s'abrite contre le tronc ;
   - c. épuisé, il s'adosse au tronc sans y penser.

   Recommandation : **c**, le geste le plus banal pour la découverte la plus grande.
6. **Ce qui reste** : il ne restait plus de graines ni de savoir ; il reste un arbre vivant. L'ironie : le héros descend pour sauver son frère ou sa sœur, alors que le paradoxe de lignée touche cette personne en premier.

### 4.3 L'Arbre, seule porte
- Le don ne marche qu'avec du bois qui a assez de cernes pour remonter loin, et il n'en reste pas d'autre : **l'Arbre est la seule porte**, et après la brèche le seul arbre vivant. Il permet de remonter jusqu'au **point de bascule**, quand la diversité génétique des plantes était à son plus haut.
- **Son allure** : un chêne colossal et unique, trapu, au tronc creux de plusieurs mètres de large, aux racines-contreforts énormes, la couronne cassée et reconstituée par de nombreuses tiges repartant de la souche. Il écrase tout ce qui l'entoure (demande du propriétaire, 2026-11-30 : « nettement plus massif »).
- **Son âge** : environ 1300 ans en 2950. Pour un chêne seul, c'est exceptionnel **[à sourcer : âge des plus vieux chênes]**. Il est pleinement crédible s'il a été cassé et a chaque fois **réitéré** : une chandelle ou une trogne repartie de souche, comme le moteur sait déjà le faire (un tronc cassé n'est pas une mort). Précédent réel d'un chêne clonal très ancien : un clone de *Quercus palmeri* en Californie, estimé à plus de 13 000 ans (May et al., 2009, *PLoS ONE*) **[à vérifier]**.
- **Le seul arbre du dôme** : tous les autres ont été abattus pour faire de la place. Le fondateur l'a gardé, sous le premier dôme, au cœur de son laboratoire, là où se dressait la maison de la ferme [ouvert : pourquoi ; piste : ses cernes sont une archive de climat sur des siècles, et MASTER s'est calibré dessus].
- [proposition] **Des cernes sans saisons** : un chêne a besoin d'hiver (levée de dormance) **[à sourcer]**. Sous un dôme sans saisons, MASTER a dû maintenir un faux hiver dans son secteur, ou l'Arbre aurait dépéri. Ses cernes postérieurs à 2100 sont réguliers comme un code-barres : le passé sous le dôme est lisible, mais plat.
- [proposition] **Un détail vrai devenu mécanique** : un chêne très âgé est presque toujours creux, son cœur (ses premières années) a pourri **[à sourcer]**. Pour atteindre les années les plus anciennes, il faut retrouver dans les archives du labo une carotte de sondage prélevée quand le cœur était sain.

### 4.4 Le coût : l'effacement (validé le 2026-11-30)
**Le vrai arc est « la mémoire contre la mémoire » : ce que tu ramènes du passé, tu le paies de ce que tu y laisses.**

1. **L'effacement.** À chaque descente, le héros laisse dans le passé un souvenir et une part de sa substance. Son corps devient progressivement éthéré, en filigrane, fantomatique : d'abord le bout des doigts, puis les mains, enfin le visage. Jusqu'à disparaître complètement si l'on va au bout. Les souvenirs cédés ne reviennent jamais.
2. [proposition] **Les souvenirs sont plantés, pas détruits.** Le souvenir cédé est laissé à un ancêtre. Exemple : le héros cède la berceuse de sa mère ; au retour, elle est devenue une tradition de la famille, transmise depuis trois siècles. Il l'entend dans le présent sans savoir que c'était la sienne ; le joueur, lui, le sait.
3. [proposition] **Une jauge à double sens** : plus le héros s'efface au présent, plus il est solide dans le passé. Au présent, on le remarque de moins en moins et les capteurs ne le voient plus (un coût, et un atout pour se faufiler). Dans le passé, les ancêtres le voient et l'entendent de mieux en mieux.
4. **Le paradoxe de lignée.** Chaque ancêtre est un maillon de la naissance du héros. Les actes des ancêtres, changés par ses conseils, peuvent défaire les hasards qui l'ont fait naître. À chaque retour : un portrait qui change, un parent qui n'a jamais existé, un nom qui disparaît des registres. Le frère ou la sœur qu'on ne joue pas est le premier touché. [proposition] L'effacement peut se lire de deux façons, le prix du don ou le paradoxe qui commence ; le jeu ne tranche pas.
- **Règle de jouabilité** : aucun de ces coûts ne fait perdre la partie ; le joueur paie en conséquences de récit, choisies et visibles. Les grands gestes coûtent beaucoup, les gestes simples peu.

Abandonnés : les marques d'écorce, la honte et la chute de calibre comme coût du don.

### 4.5 L'explication technique : le programme *Genus Loci* (validé le 2026-11-30)
Une raison « rationnelle » au retour dans le passé, sur le modèle de l'Animus d'*Assassin's Creed* (une machine qui fait revivre la mémoire d'ancêtres). Chez nous, la mémoire est dans le bois, et des gènes l'expliquent. C'est la part de fantaisie assumée du jeu ; tout le reste de la génétique reste sourcé.

- **Pourquoi BIOSEEED a gardé l'Arbre.** Le premier complexe (vers 2050) séquence tout ce qui pousse sur les terres de la ferme. Le génome du chêne contient des **loci sans équivalent** dans aucune autre espèce connue. On le juge unique, on l'épargne, et on bâtit autour de lui le premier dôme et le laboratoire. Vers 2100, quand tout ce qui entre dans l'Arche est séquencé, il reste le seul de son espèce. S'y ajoute la vraie science : ses cernes sont une archive de climat (dendroclimatologie), et MASTER s'est calibré dessus.
- **Ce que font ces loci** [fantaisie assumée] : ils font du bois une archive qui garde, en plus du climat, l'empreinte de ceux qui ont vécu près de l'Arbre.
- **Le Mementus** (nom validé le 2026-11-30 ; ex-« lecteur ») : l'appareil du programme *Genus Loci* lit cette mémoire à partir d'une **carotte de sondage**, prélevée avec une tarière de Pressler, l'outil réel des dendrologues qui extrait un cylindre de bois sans abattre l'arbre **[à sourcer]**. Il exige une **compatibilité génétique** : il ne se synchronise qu'avec un descendant des ancêtres qui ont vécu près de l'Arbre. C'est pour ça que seule la lignée peut descendre.
- **Pour lire le bois, il faut y écrire** [proposition] : chaque lecture échange une part de la mémoire du lecteur contre celle du bois. C'est la version technique de « la mémoire contre la mémoire » (§4.4). Les souvenirs plantés chez les ancêtres sont cette écriture, et c'est elle qui permet d'agir sur le passé au lieu de seulement le revoir. L'effacement en est la conséquence physique.
- **Pourquoi le labo a été abandonné** [proposition] : les premiers sujets de test se sont effacés ; le programme a été arrêté et le labo scellé. Les héros trouvent dans les archives les dossiers de ceux qui ont disparu avant eux (piste pour la voix, §8).
- **Le premier contact reste un concours de circonstances** (§4.2) : en s'adossant au tronc, le héros a une vision brève et involontaire ; la compatibilité se manifeste avant qu'il ne comprenne quoi que ce soit.
- **L'étude de l'Arbre vient plus tard dans l'histoire** (décision du propriétaire) [ouvert : quand et comment]. Le héros charge une carotte de l'Arbre dans le terminal : le génome du chêne s'affiche, et ses loci anormaux **n'ont pas l'apparence des autres** (sans nom, instables, d'une autre couleur que ceux de MASTER). Chaque locus décodé ouvre quelque chose [proposition] : des cernes plus anciens, donc des époques plus lointaines ; une meilleure maîtrise des descentes ; un coût plus faible.

---

## 5. Les mécaniques

### 5.1 La boucle
1. **Présent** (point & click peint) : explorer, enquêter, survivre à la faim, sous le sablier.
2. **Simuler, dans la console de MASTER** [proposition, idée du propriétaire] : avant de descendre, le héros teste son conseil dans MASTER. Il sème, accélère le temps, regarde pousser sur cinquante ans. Les vues du simulateur (planches, banc, croissance accélérée) sont la console de MASTER : la machine qui a fait le monde clos sert à le réparer. Simuler ne coûte rien, mais MASTER a des **angles morts** : ce qui a été oublié, il ne peut pas le prévoir (§5.3). Il affiche désormais ce qu'il ignore, comme les « Écarts connus » de notre moteur.
3. **Descente** : vivre un moment de la vie d'un ancêtre (dialogues, choix, persuasion), puis jouer les gestes en 3D sur la vraie plante simulée. Descendre coûte (§4.4) : on a le choix entre se fier au modèle gratuit et payer pour le vrai.
4. **Rejeu** : le moteur fait passer les décennies, sans tricherie. Mêmes gestes, même monde.
5. **Retour** : le présent est changé (lignées entrées sous le dôme, graines, ce que MASTER a appris, factions, famille). **Le passé nourrit littéralement le présent** : la faim baisse ou monte selon ce qu'on y a fait.

**Le cœur du jeu : les graines et les gestes d'entretien** : semer, garder les graines, sélectionner, greffer, tailler, planter une haie, ne pas drainer un pré. **Enjeu concret** : ramener des variétés anciennes **résistantes à la sécheresse**, capables de tenir dans un dôme qui s'assèche. Le moteur du potager simule déjà le stress hydrique (méthode FAO-56) et peut juger sans tricher si une graine ramenée tiendra.

**Frontière à tenir** : le bois est réel, la console est un modèle. Le passé n'est jamais révélé comme une simulation de MASTER : ce retournement annulerait le coût du don. Une ambiguïté plus fine reste permise (MASTER prédit des choses qui arrivent vraiment).

### 5.2 Convaincre : trois axes, simples
- **Raison** et **Cœur** sont innés ; **la Main s'apprend**.
- Trois crans par axe : faible, moyen, fort.
- **La Main part faible pour les deux héros** : personne en l'an 3000 ne sait tenir un outil de culture. Line sait réparer une machine, pas tenir une bêche. La Main monte quand on apprend un geste auprès d'un ancêtre.
- **Céder un souvenir fait descendre Raison ou Cœur d'un cran**, selon le souvenir.
- **Chaque époque croit à une façon de convaincre** : un paysan regarde si tu sais tenir l'outil (Main), un fondateur d'entreprise n'écoute que les données (Raison). Le choix du héros rend certaines époques plus faciles que d'autres.
- [proposition] **L'effacement joue aussi** : plus le héros s'efface, mieux il est entendu dans le passé et moins il l'est au présent.
- En une phrase : *on perd sa tête et son cœur dans le passé, et on y gagne des mains.*
- Le propriétaire a validé le principe mais le juge « déjà velu » : à garder aussi simple que possible.

### 5.3 Les Oubliées
Les plantes jugées « sans intérêt » par BIOSEEED, et laissées hors du dôme. Ce sont des **quêtes annexes** : dans le passé, les sauver (garder une bouture, semer, cacher un pied, les faire entrer dans l'Arche) ; dans le présent, elles **réapparaissent**, d'abord dans le Jardin des Oubliées autour de l'Arbre [proposition : le lieu de base du joueur]. Le futur retrouve ses couleurs à mesure qu'on joue. Elles ont un **effet réel dans la simulation** : un joueur qui les néglige peut finir la quête principale, mais avec un monde plus fragile.

[proposition] **Chaque famille réactive aussi un module de MASTER** : sans pollinisateurs dans ses données, MASTER ne sait pas modéliser la pollinisation par les insectes ; sans les savoirs des simples et des haies, il ne les prévoit pas. Ce qu'on a oublié, la machine ne peut pas le prévoir.

| Famille | Exemples | Lore | Effet en jeu |
|---|---|---|---|
| **Mellifères** | sauges, romarin, lavande, trèfle | les pollinisateurs ont disparu, tout est pollinisé par assistance, et les drones sont tombés avec MASTER | sauver les mellifères (et les insectes avec elles) garde les pollinisateurs en vie à travers les siècles ; la première abeille du présent est une créature de légende. **Débloque la multiplication des lignées pollinisées par les insectes** (verrou de la quête principale). |
| **Médicinales** | sauge officinale, romarin, camomille | BIOSEEED produisait aussi les médicaments ; sa chute coupe les soins | seuls remèdes du présent : soigner son frère ou sa sœur, soigner les autres, négocier avec les factions. Carl est celui qui sait à quoi elles servent. |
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
- **Un chapitre = un ancêtre et un point de bascule.** [proposition] Sept chapitres :

| Chapitre | Époque | Ancêtre | Point de bascule |
|---|---|---|---|
| I | vers 1870 | la semeuse (Perrine de la v1, transposée) | diversité maximale : quelles graines garder, et comment |
| II | vers 1950 | un descendant | hybrides et engrais |
| III | vers 2050 | une agronome de la famille, et le jeune fondateur | **la maison est rasée** : le premier complexe de BIOSEEED et le premier dôme sont bâtis autour de l'Arbre [proposition] |
| IV | vers 2100 | **le fondateur de BIOSEEED** | **l'Arche** : ce qui entre sous le dôme (lignées, plantes, insectes) et qui entre. Le vrai point de bascule du jeu, son cœur moral. |
| V | vers 2250 | un ancêtre de l'âge du dôme | les dernières haies et les derniers jardins du dôme tombent pour faire de la place |
| VI | vers 2600 | un ancêtre de l'âge du dôme | la dernière réserve de semences hors de BIOSEEED est détruite [ouvert] |
| VII | vers 2950 | le héros | le présent, sous le sablier |

- **Réutilisation de la tranche v1** : le bocage, la tempête, Perrine, la serpe et la rondelle comme carte des chapitres deviennent le matériau du chapitre I, sans nom de lieu réel. La date passe de 1801 à la période de diversité maximale [ouvert].

---

## 7. Ce qu'il faudra au moteur (lots futurs, non lancés)

- **Un chêne d'environ 1300 ans**, réitéré à partir de sa souche après des cassures, et le **cœur creux**. Le moteur simule aujourd'hui de 100 à 300 ans et sait déjà faire repartir un tronc cassé ; longévité des très vieux chênes **[à sourcer]**.
- **Le climat du dôme** : un climat constant et piloté (sans saisons) de 2100 à 2950, puis la dérive après la brèche (chaleur, sécheresse, poussière). Le moteur prend déjà le climat en entrée.
- **La console de MASTER** : les vues existantes du simulateur (planches, banc, croissance accélérée) habillées en terminal, avec des modules désactivés tant que les Oubliées correspondantes ne sont pas sauvées.
- **Pollinisation** : un facteur de nouaison lié aux mellifères présentes (la nouaison est prévue dans l'arc potager, §3.6 de `docs/potager/conception.md`).
- **Haies** : forme de croissance, effet coupe-vent, abri des auxiliaires.
- **Diversité génétique, maladie et sélection** : le laboratoire de semences (M6 de `docs/roadmap.md`) devient une priorité du récit.
- **L'état du monde présent** calculé à partir du rejeu (lignées entrées sous le dôme, rendements, haies) pour piloter les retours.

---

## 8. *Genus Loci* et les fins [à creuser avec soin]

**Tranché** : *Genus Loci* est le programme de BIOSEEED pour descendre et remonter (§1, §4.5). Ce n'est plus une entité à part.

Le propriétaire veut consacrer une discussion à part au reste : « c'est un bon morceau à ne pas rater ». Questions à trancher :
- **Le don a-t-il une voix ?** La voix qui ne dit que ce que le bois sait (v1, §1, point 4) peut être celle du don ; elle choisit ce qu'elle dit. [proposition] Les héros ne sont peut-être pas les premiers : des ancêtres auraient eu le don et se seraient effacés dans le bois, et la voix serait la leur.
- **Ce que le don veut**, s'il veut quelque chose : se souvenir, être transmis, s'éteindre ?
- **Le couple MASTER et *Genus Loci*** : l'un mesure, l'autre se souvient. Les fins peuvent jouer sur leur rapport.
- **Les fins**, toutes jugées par la simulation. Pistes évoquées : redémarrer MASTER nourri des savoirs retrouvés, le laisser mort et rendre le savoir aux gens, le transformer en gardien de la diversité ; pour le héros, exister encore ou s'effacer dans un monde guéri. [proposition] Un héros entièrement effacé ne meurt pas : il rejoint la voix du don, dans l'Arbre.

---

## 9. Points encore ouverts

1. Ce que veut le don, s'il a une voix, et les fins (§8).
2. Le nombre et le découpage des chapitres (§6).
3. La découverte du don : variante a, b ou c, et comment les héros apprennent l'existence du labo (§4.2).
4. Le nom de la catastrophe d'avant le dôme, et l'ordre de grandeur du dôme (§2.1, §2.9).
5. Pourquoi le fondateur a gardé l'Arbre (§4.3).
6. Le nom de la ferme de la lignée.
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
| Durée de vie des semences en banque de graines | §1 (le mur), §4.2 |
| Normes de commercialisation des fruits : catégories Extra, I, II | §2.3 |
| Biosphere 2 : mort des pollinisateurs dans une serre close | §2.5 |
| Pollinisation manuelle de vergers en Chine | §2.5 |
| Brevets sur les semences, catalogues officiels de variétés | §2.6 |
| Tempêtes de poussière dangereuses pour la respiration | §2.9 |
| Tolérance des chênes à la sécheresse, enracinement profond | §2.10 |
| Besoin de froid (levée de dormance) des chênes | §4.3 |
| Les très vieux chênes sont souvent creux ; longévité des chênes | §4.3, §7 |
| Clone de *Quercus palmeri* estimé à plus de 13 000 ans (May et al., 2009) | §4.3 |
| La dendroclimatologie reconstruit le climat à partir des cernes | §4.3 |
| Lien entre odorat et mémoire | §5.3 |
| Tarière de Pressler (carotte de sondage sans abattre l'arbre) | §4.5 |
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
- Présent au **XXXe siècle** (vers 2950) : le XXVe siècle était trop proche pour un vrai mur (contre-exemple : *Idiocratie*). Notre calendrier est gardé.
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
