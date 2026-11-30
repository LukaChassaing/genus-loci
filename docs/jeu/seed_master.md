# *Genus Loci : Seed Master*, conception du récit (version 2)

Date : 2026-11-30. Statut : direction validée par le propriétaire au fil de la discussion du 2026-11-29 au 2026-11-30. Ce qui n'est pas encore tranché est marqué **[ouvert]** ; ce qui est proposé mais pas encore validé, **[proposition]**.

**Rapport avec `docs/jeu/conception.md`** (« la Mémoire du bois », version 1) :
- **Remplacé** : le monde, l'époque, les lieux, le protagoniste et les enjeux (§1, §2, §3.5, §4 de la v1). Le récit ne se passe plus en Bretagne ni à Rennes : le monde est fictif.
- **Toujours valable** : le principe du rejeu déterministe (§1, point 3), la voix qui ne dit que ce que le bois sait (§1, point 4), le format des scènes (§6), l'architecture dans `godot/` (§7), la bible artistique pour le passé (§5) et la tranche jouable déjà codée, qui sert de prototype de la mécanique.

Mêmes conventions de marques que la v1 : **[à sourcer]** pour un fait réel cité par le jeu et pas encore couvert par `docs/sources.md` ; aucun texte livré ne l'affirme avant sa source.

---

## 1. Pitch

> Au XXVe siècle, l'humanité vit dans des arcologies radieuses, nourrie par MASTER, le système de l'Alliance BIOSEEED qui a optimisé chaque champ de la planète. Puis les récoltes cessent. MASTER s'effondre, et le savoir avec lui. Un frère et une sœur, qui jugeaient les fruits et les gens sur leur apparence, découvrent un don interdit : descendre dans la mémoire de leurs aïeux par le bois. La seule porte est un arbre de plusieurs siècles, enfermé au cœur d'un laboratoire abandonné de BIOSEEED. Chaque geste qu'ils conseillent dans le passé peut guérir le présent, ou effacer l'un d'eux.

### Le titre
- **BIOSEEED MASTER** se prononce comme *biocide master*. Le monde de 2450 n'entend pas le jeu de mots ; le joueur l'entend dès le début.
- ***Genus Loci*** joue sur deux mots latins : *genus*, le genre, la lignée uniforme (la logique de MASTER), et *genius loci*, l'esprit du lieu (la mémoire vivante). Voir §8 sur l'entité du même nom.

### La thèse
**Ce que l'optimisation a jugé « sans intérêt » était ce qui faisait tenir le vivant** : la diversité des lignées, les haies, les insectes, les plantes médicinales et parfumées, les gestes des paysans. Le jeu le fait vivre au joueur, et la simulation le juge : rien n'y est affirmé que le moteur ne puisse montrer.

---

## 2. Le monde

### 2.1 Chronologie [proposition pour les dates]

| Période | Ce qui se passe |
|---|---|
| vers 1650 | Un gland germe sur une ferme de la lignée des héros : **l'Arbre**. |
| 1850-1950 | La diversité des cultures est à son plus haut : chaque vallée a ses blés, ses poiriers, ses haricots ; chaque ferme garde ses graines. Environ 75 % de la diversité génétique des cultures aurait été perdue au XXe siècle **[à sourcer : FAO]**. |
| 2000-2100 | Grande consolidation : semenciers, chimistes, laboratoires pharmaceutiques et distributeurs fusionnent au nom de la démographie et de la sécurité alimentaire. Naissance de l'**Alliance BIOSEEED**, **fondée par un aïeul des héros**. Concentration réelle du marché des semences **[à sourcer]** ; aucune entreprise réelle n'est nommée dans le jeu. |
| 2100-2300 | BIOSEEED rachète terres, brevets, banques de graines et production de médicaments. Son système **MASTER** planifie l'agriculture de la planète. On rase haies et forêts pour des monocultures parfaites. |
| 2300-2420 | L'âge des arcologies : l'humanité vit dans des villes-forêts verticales ; dehors, des serres géantes et des champs sans fin sous un ciel piloté. |
| vers 2420 | Les récoltes s'effondrent : **la Grande Faim**. |
| vers 2440 | MASTER entre en contradiction et tombe en panne ; BIOSEEED se disloque ; le savoir disparaît. |
| vers 2450 | Début du jeu. |

### 2.2 L'Alliance BIOSEEED
- **Sigle** : **BIO**logical **S**ystems for **E**fficient, **E**quitable and **E**nduring **D**evelopment. Devise en français : **« Efficience, Équité, Éternité »**, gravée partout.
- **Les trois E** racontent le jeu : l'Efficience a été tenue, et c'est elle qui a tout tué ; l'Équité est trahie (le Calibre) ; l'Éternité s'effondre (la Grande Faim). La devise s'effrite au fil des actes [proposition : une enseigne en ruine qui n'affiche plus que « BIOSE… D »].
- **Monopole** : nourriture **et** médicaments. Sa chute coupe les deux.
- **MASTER** : le système, l'IA qui a conseillé l'humanité. **Son biais** : il a appris sur des archives qui ne gardaient que les gagnants (rendements, lignées d'élite, champs mesurés). Les savoirs qui ne s'écrivaient pas (haies, variétés locales, graines gardées, taille, mélanges) n'y figuraient pas. C'est un biais du survivant : MASTER a optimisé un monde dont il ne voyait que la moitié.
- **La clé de la boucle temporelle** : si les aïeux gardent, notent et transmettent autre chose, MASTER apprend autre chose, et tout le présent change.
- **Juridique** : « Bioseed » est le nom d'un semencier réel (Inde, groupe DCM Shriram) et une marque déposée aux États-Unis. L'orthographe à trois E et le sigle propre au jeu nous en distinguent ; à faire vérifier par un spécialiste des marques avant la sortie commerciale.

### 2.3 Le Calibre
- Les fruits sont classés par apparence en catégories « Extra », « I » et « II » **[à sourcer : normes de commercialisation des fruits et légumes]**. En 2450, la même logique s'applique aux humains, sans jamais être nommée comme une discrimination : c'est de la « santé publique ».
- Chaque citoyen a un **calibre**, mesuré en continu par les capteurs de l'arcologie (peau, symétrie, marqueurs biologiques, régularité nutritionnelle) : **Extra, Catégorie I, Catégorie II**. Le calibre ouvre les étages, les emplois, les rations, les rencontres.
- Ceux qui vivent hors des murs sont les **Hors-Calibre**.
- Être marqué physiquement est une **honte** (ambiance de *Bienvenue à Gattaca*). Pendant la Grande Faim, une marque sur la peau fait penser à la faim ou à la maladie ; on s'écarte, on signale.

### 2.4 La Grande Faim
- **Deux noms** : à l'écran, « Défaillance de rendement systémique (DRS) » ; dans la rue, **« la Grande Faim »**. La population ne voit que les conséquences ; les écrans parlent en pourcentages.
- **La nourriture n'est plus que des chiffres** : rations en unités nutritives (blocs, gels, boissons), dosées en calories et nutriments. Le mot « goût » a presque disparu ; peu de gens ont mangé un fruit entier.
- **Conséquence pour la direction artistique** : le présent est net, froid, chiffré, en lumière de serre ; le passé est texturé, odorant, sale, vivant. Chaque descente est un choc des sens.

### 2.5 Le paysage du rêve
- **Serres géantes** biologiquement assistées : bras robotisés, lumière pilotée, nutrition au goutte-à-goutte, pollinisation par drones. On est très loin d'y voir un arbre.
- **Champs extérieurs à perte de vue** sous un **ciel piloté** : MASTER décide où et quand il pleut (ensemencement des nuages, technique réelle à une échelle bien plus modeste **[à sourcer]**).
- **Les pollinisateurs ont disparu depuis longtemps.** Tout est fait par assistance ; pour les gens de 2450, qu'un insecte ait fait ce travail paraît irréel. Des vergers sont déjà pollinisés à la main aujourd'hui dans certaines régions de Chine **[à sourcer]**.
- **Quand MASTER tombe, le ciel tombe aussi** : orages, sécheresses que rien ne corrige, et la **première tempête libre** depuis des siècles.

### 2.6 Le contrôle
- **Cultiver soi-même est interdit.** Le Code de production réserve toute culture aux installations certifiées, au nom de la sécurité sanitaire et de la propriété des lignées. Posséder un outil de culture ou des graines est un délit. Échos réels à sourcer : brevets sur les semences, catalogues officiels de variétés.
- **La dénonciation est un service civique**, avec une interface souriante, qui rapporte des points de calibre.
- **Le malaise voulu** : tout est montré comme normal, propre et poli. Il ne vient pas d'une brutalité visible mais de **gens gentils qui font des choses terribles** en croyant bien faire. Le joueur commence du côté du contrôle.

### 2.7 Les factions [proposition : une couche de complexité, sans méchants simples]

| Faction | Ce qu'elle veut | Pourquoi on la comprend | Ce qu'elle cache |
|---|---|---|---|
| Le Conseil des arcologies | redémarrer MASTER à l'identique | des millions de morts sans plan dans les mois qui viennent | il rationne d'abord les étages bas |
| Les Héritiers de l'Alliance | récupérer brevets et labo | ils détiennent les derniers stocks | ils savaient depuis des années |
| Les Glaneurs | piller les ruines pour trouver des graines | les seuls à chercher du vivant | ils revendent les graines, donc les perdent |
| Les Hors-Calibre | survivre dehors | jamais admis dans les arcologies | des gestes oraux gardés en secret |

**Les factions changent avec le passé** : une banque de graines sauvée en 2250 fait des Glaneurs des semenciers ; des haies qui ont tenu font des Hors-Calibre un peuple de paysans. Le passé change la politique du présent, pas seulement le paysage.

---

## 3. Les héros

Le joueur choisit **Carl** ou **Linnéa**, frère et sœur. Personnalité et apparence sont fixes ; l'ordre de naissance est fixe aussi [ouvert : lequel est l'aîné]. À eux deux, ils forment le nom de **Carl Linnaeus** (Linné), qui a classé le vivant : eux classent les fruits et les gens. Le clin d'œil doit se comprendre même sans y prêter attention.

| | Linnéa | Carl |
|---|---|---|
| Métier | technicienne de calibrage dans une **station de conditionnement** : des machines mesurent et trient les récoltes (Extra, I, II, rebut). Elle ne voit jamais une plante, seulement ce qui en sort. Pendant la Grande Faim, ses lignes calibrent du vide. | **calibreur** au Bureau de santé publique : il mesure, note et classe les gens. |
| Calibre | Extra | Extra (son métier l'exige) |
| Personnalité | précise, ambitieuse, rationnelle ; croit au système parce qu'il l'a choisie ; sait aimer mais pas le dire | chaleureux, à l'écoute, charmeur ; lit les gens et croit sincèrement les protéger |
| Arc | passer des données au vivant | celui qui jugeait les corps porte la honte dans le sien |
| Axes de départ | Raison forte, Cœur moyen | Cœur fort, Raison moyenne |

**Le paradoxe a un visage** : celui ou celle qu'on ne joue pas reste dans le présent et est le premier touché par le paradoxe de lignée (§4.4).

---

## 4. Le don

### 4.1 Ce qu'il est
Le héros peut **descendre dans la mémoire de ses aïeux par le bois** : en touchant un bois qui a des cernes, il vit l'année que ces cernes ont gardée, dans la vie d'un aïeul présent ce jour-là. Il y est présent, il parle, il peut convaincre et agir avec les gens. C'est un **don**, fantastique, réservé à la lignée.

### 4.2 La révélation : la saisie et l'écharde
- **Pourquoi le héros est là** :
  - **Carl** vient sur **dénonciation** : un voisin a signalé un Hors-Calibre « non conforme », Carl vient le classer ;
  - **Linnéa** vient sur des **on-dit** : des légumes « étranges », hors calibre, circulent au marché noir, elle vient les inspecter.
- **Le lieu** : une friche hors des murs. Le potager caché est **abandonné** ; son propriétaire a fui avant l'inspection et n'a pas d'arc dans le récit. Restent des légumes tordus et vivants, et **une vieille bêche à manche de chêne**, outil interdit.
- **La tempête** : la première tempête libre éclate ; le passage vers l'arcologie est bloqué.
- **Le geste** : quel que soit le héros, il **prend la bêche en main pour la première fois** de sa vie et force le passage. Le vieux bois sec éclate ; **une écharde lui entre dans la paume** : première vision, brève (une écharde n'a pas de cernes).
- **L'ironie** : celui ou celle qui fait respecter l'interdit est blessé par l'objet interdit ; le don naît d'un délit.
- **Le fil** : une marque au fer sur le manche porte le nom d'une ferme [ouvert : son nom]. C'est la piste vers l'Arbre.
- **État** : « un peu mieux, à revoir » selon le propriétaire.

### 4.3 L'Arbre, seule porte
- Une fois le don connu, le héros **ne peut pas s'en servir** : il n'y a plus d'arbre.
- Il apprend que dans les **locaux désaffectés de BIOSEEED**, un laboratoire a été **bâti autour d'un chêne de plusieurs siècles**, sur les terres de la ferme du fondateur, donc de la lignée. L'Arbre permet de remonter jusqu'au **point de bascule**, quand la diversité génétique des plantes était à son plus haut.
- [proposition] **Pourquoi BIOSEEED l'a gardé** : ses cernes sont une archive de climat sur des siècles, et MASTER s'est calibré dessus (la dendroclimatologie est une science réelle). L'Arbre fait donc partie de la mémoire de MASTER. Raison cachée : le fondateur n'a pas voulu l'abattre.
- [proposition] **Un détail vrai devenu mécanique** : un chêne très âgé est presque toujours creux, son cœur (ses premières années) a pourri **[à sourcer]**. Pour atteindre les années les plus anciennes, il faut retrouver dans les archives du labo une carotte de sondage prélevée quand le cœur était sain.
- **Acte I** : atteindre le labo. C'est une lutte viscérale contre la faim dans un monde ultra-moderne qu'on croyait invulnérable : jauge de faim, corps qui parle (mains qui tremblent, vertiges), marché noir, traversée de la vallée stérile.

### 4.4 Le coût : grand pouvoir, grand risque, mais jouable
1. **La mémoire contre la mémoire** (irréversible). Pour descendre, le héros **cède un souvenir personnel** ; le joueur le voit s'effacer (une vignette peinte qui se décolore). Le monde peut se rejouer ; **les souvenirs cédés ne reviennent jamais**. C'est ce qui donne du poids à chaque descente.
2. **Le paradoxe de lignée.** Chaque aïeul est un maillon de la naissance du héros. Les actes des aïeux, changés par ses conseils, peuvent défaire les hasards qui l'ont fait naître. À chaque retour : un portrait qui change, un parent qui n'a jamais existé, un nom qui disparaît des registres. Le frère ou la sœur qu'on ne joue pas est le premier touché. Interface [proposition] : l'arbre généalogique qui se fissure.
3. **Les marques d'écorce.** Chaque descente laisse sur la peau une marque d'écorce, qui part de la paume blessée. **Chaque marque visible fait chuter le calibre**, pour Carl comme pour Linnéa : Extra, puis I, puis II, puis Hors-Calibre. Les cacher (gants, film de peau, maquillage) coûte des crédits de nourriture : la faim et la honte se disputent la même ressource. Chez les Hors-Calibre, au contraire, une peau marquée inspire confiance.
- **Règle de jouabilité** : aucun de ces coûts ne fait perdre la partie ; le joueur paie en conséquences de récit, choisies et visibles. Les grands gestes coûtent beaucoup, les gestes simples peu.

---

## 5. Les mécaniques

### 5.1 La boucle
1. **Présent** (point & click peint) : explorer, enquêter, survivre à la faim, trouver une porte.
2. **Descente** : vivre un moment de la vie d'un aïeul (dialogues, choix, persuasion), puis jouer les gestes en 3D sur la vraie plante simulée.
3. **Rejeu** : le moteur fait passer les décennies, sans tricherie. Mêmes gestes, même monde.
4. **Retour** : le présent est changé (paysage, banque de graines, ce que MASTER a appris, factions, famille). **Le passé nourrit littéralement le présent** : la faim baisse ou monte selon ce qu'on y a fait.

**Le cœur du jeu : les graines et les gestes d'entretien** : semer, garder les graines, sélectionner, greffer, tailler, planter une haie, ne pas drainer un pré.

### 5.2 Convaincre : trois axes, simples
- **Raison** et **Cœur** sont innés ; **la Main s'apprend**.
- Trois crans par axe : faible, moyen, fort.
- **La Main part faible pour les deux héros** : personne en 2450 ne sait tenir un outil. Elle monte quand on apprend un geste auprès d'un aïeul.
- **Céder un souvenir fait descendre Raison ou Cœur d'un cran**, selon le souvenir.
- **Chaque époque croit à une façon de convaincre** : un paysan regarde si tu sais tenir l'outil (Main), un fondateur d'entreprise n'écoute que les données (Raison). Le choix du héros rend certaines époques plus faciles que d'autres.
- **Dans le présent**, les marques pénalisent la persuasion auprès des Extra et l'aident auprès des Hors-Calibre.
- En une phrase : *on perd sa tête et son cœur dans le passé, et on y gagne des mains.*
- Le propriétaire a validé le principe mais le juge « déjà velu » : à garder aussi simple que possible.

### 5.3 Les Oubliées
Les plantes jugées « sans intérêt » par BIOSEEED. Ce sont des **quêtes annexes** : dans le passé, les sauver (garder une bouture, semer, cacher un pied) ; dans le présent, elles **réapparaissent**, d'abord dans le Jardin des Oubliées sous le dôme de l'Arbre [proposition : le lieu de base du joueur], puis dans les arcologies et la vallée. Le futur retrouve ses couleurs à mesure qu'on joue. Elles ont un **effet réel dans la simulation** : un joueur qui les néglige peut finir la quête principale, mais avec un monde plus fragile.

| Famille | Exemples | Lore | Effet en jeu |
|---|---|---|---|
| **Mellifères** | sauges, romarin, lavande, trèfle | les pollinisateurs ont disparu, tout est pollinisé par assistance, et les drones s'arrêtent avec MASTER | sauver les mellifères garde les insectes en vie à travers les siècles ; la première abeille du présent est une créature de légende. **Débloque la multiplication des lignées pollinisées par les insectes** (verrou de la quête principale). |
| **Médicinales** | sauge officinale, romarin, camomille | BIOSEEED produisait aussi les médicaments ; sa chute coupe les soins | seuls remèdes du présent : soigner son frère ou sa sœur, soigner les autres, négocier avec les factions |
| **De haie** | églantier, aubépine, prunellier | abri des auxiliaires, coupe-vent, eau retenue | **résilience** : la maladie et les ravageurs avancent moins vite, la vallée reverdit plus vite |
| **Parfumées** | roses anciennes, sauge sclarée, chèvrefeuille | souvent multipliées par bouture, de main en main : une variété perdue l'est pour toujours | **trophées**, les plus dures à récupérer (quêtes sur plusieurs époques) ; **ancre** : une parfumée protège un souvenir choisi de l'effacement ; chaque parfumée possédée réduit le prix des descentes. Lien odeur et mémoire **[à sourcer]**. |

**Le double sens** : le héros paie le monde en couleur avec ses souvenirs. Voir refleurir sous le dôme un rosier qu'on ne se rappelle plus avoir aimé est un piètre échange. Les parfumées sont la seule façon de garder ce qui compte le plus.

Rejeté : les « souvenirs greffés » des aïeux à la place des siens (idée du porte-greffe).

### 5.4 Répartition des arcs du simulateur

| Arc | Rôle dans le jeu |
|---|---|
| Arbres | portes du temps (cernes), haies et chênaie, gestes d'entretien |
| Potager | quête principale : retrouver la diversité des cultures |
| Fleurs | les Oubliées : quêtes annexes, couleurs du futur, résilience |
| Serre (plus tard) | les exotiques, sauvées dans les ruines d'autres continents |

---

## 6. Structure

- **Un seul jeu complet**, en plusieurs chapitres [ouvert : combien]. Équipe : le propriétaire et Claude ; pas de contrainte de temps.
- **Un chapitre = un aïeul et un point de bascule.** [proposition] Six chapitres :

| Chapitre | Époque | Aïeul·e | Point de bascule |
|---|---|---|---|
| I | vers 1870 | la semeuse (Perrine de la v1, transposée) | diversité maximale : quelles graines garder, et comment |
| II | vers 1950 | un descendant | hybrides et engrais |
| III | vers 2040 | une agronome de la famille | la ferme est vendue au futur BIOSEEED |
| IV | vers 2110 | **le fondateur de BIOSEEED** | MASTER apprend sur les archives de la famille |
| V | vers 2250 | une ingénieure du Remembrement | les dernières haies tombent |
| VI | vers 2450 | le héros | le présent |

- **Réutilisation de la tranche v1** : le bocage, la tempête, Perrine, la serpe et la rondelle comme carte des chapitres deviennent le matériau du chapitre I, sans nom de lieu réel. La date passe de 1801 à la période de diversité maximale [ouvert].

---

## 7. Ce qu'il faudra au moteur (lots futurs, non lancés)

- **Un chêne de plusieurs siècles** (environ 800 ans dans la chronologie proposée) et le **cœur creux**. Le moteur simule aujourd'hui de 100 à 300 ans ; longévité des très vieux chênes **[à sourcer]**.
- **Pollinisation** : un facteur de nouaison lié aux mellifères présentes (la nouaison est prévue dans l'arc potager, §3.6 de `docs/potager/conception.md`).
- **Haies** : forme de croissance, effet coupe-vent, abri des auxiliaires.
- **Diversité génétique, maladie et sélection** : le laboratoire de semences (M6 de `docs/roadmap.md`) devient une priorité du récit.
- **L'état du monde présent** calculé à partir du rejeu (rendements, lignées survivantes, haies) pour piloter les retours.

---

## 8. Le *Genus Loci* et les fins [ouvert, à creuser avec soin]

Le propriétaire veut y consacrer une discussion à part : « c'est un bon morceau à ne pas rater ». Questions à trancher :
- **Qui parle** : un fragment de MASTER, l'esprit de l'Arbre, un aïeul, un mélange, ou une ambiguïté tenue jusqu'au bout ?
- **Ce qu'il veut** : renaître, se souvenir, être pardonné, mourir ?
- **Ce qu'il sait et ce qu'il tait** : il ne dit que ce que le bois et les graines savent (chaque réplique sur la plante sort de la simulation), mais il choisit ce qu'il dit.
- **Les fins**, toutes jugées par la simulation. Pistes évoquées : redémarrer MASTER nourri des savoirs retrouvés, le laisser mort et rendre le savoir aux gens, le transformer en gardien de la diversité ; pour le héros, exister encore ou s'effacer dans un monde guéri. [proposition] Un héros entièrement couvert d'écorce ne meurt pas : il devient la voix de l'Arbre.

---

## 9. Points encore ouverts

1. Le *Genus Loci* et les fins (§8).
2. Le nombre et le découpage des chapitres (§6).
3. La scène de révélation : validée dans son principe, « à revoir » dans le détail (§4.2).
4. Le nom de la ferme de la lignée.
5. L'ordre de naissance de Carl et Linnéa.
6. Le lieu de base du joueur dans le présent (Jardin des Oubliées sous le dôme ?).
7. Vérification juridique du nom BIOSEEED avant la sortie.
8. Nouvelles peintures du présent (arcologie, stations de calibrage, serres, champs sous ciel piloté, vallée stérile, labo sous dôme, l'Arbre) : à générer une fois la conception stabilisée ; ne pas graver BIOSEEED dans un logo avant la vérification juridique.

---

## 10. Faits réels cités, à sourcer

| Fait | Section |
|---|---|
| Environ 75 % de la diversité génétique des cultures perdue au XXe siècle (FAO) | §2.1 |
| Concentration du marché mondial des semences | §2.1 |
| Normes de commercialisation des fruits : catégories Extra, I, II | §2.3 |
| Ensemencement des nuages | §2.5 |
| Pollinisation manuelle de vergers en Chine | §2.5 |
| Brevets sur les semences, catalogues officiels de variétés | §2.6 |
| Les très vieux chênes sont souvent creux ; longévité des chênes | §4.3, §7 |
| La dendroclimatologie reconstruit le climat à partir des cernes | §4.3 |
| Lien entre odorat et mémoire | §5.3 |
| Sauges mellifères ; *Salvia* de *salvare* ; sirop de cynorrhodon au Royaume-Uni pendant la Seconde Guerre mondiale | §5.3 |
| L'arrachage des haies favorise l'érosion | §5.3 |
| Précédents réels de vulnérabilité par uniformité : famine irlandaise, banane Gros Michel, helminthosporiose du maïs en 1970 | §1 (thèse) |

---

## Journal des décisions du propriétaire

**2026-11-29**
- Pas de lieux réels (Rennes, Bretagne) : un monde fictif, plus simple à vendre et plus ouvert.
- Garder la descente dans le passé par les cernes, le paradoxe de boucle temporelle et la rencontre avec la semeuse ; l'enjeu « sauver un arbre du vent » est trop faible.
- *Genus Loci : Seed Master* est le nom de l'ensemble (arbres, fruits, légumes, fleurs, tout scénario botanique) et le titre du jeu.
- Le paradoxe personnel (l'aïeul·e) est validé ; le pouvoir de remonter le temps est un don du héros.
- Présent au XXVe siècle, futur proche de notre époque, utopie biomoderne au goût amer ; l'hyper-optimisation mène à une impasse génétique.
- SEED MASTER : corporation, monopole agroalimentaire et pharmaceutique, labo, système et IA ; elle a « acheté le monde » par alliances, rachats et fusions, et l'a rasé en monocultures.
- Le don ne peut pas servir tout de suite faute d'arbre ; la porte est un arbre de plusieurs siècles autour duquel un labo désaffecté a été bâti.
- « Alliance » et « MASTER » validés ; « le Silence » rejeté.
- Le fondateur de l'Alliance est un aïeul du héros.
- Deux héros au choix, un homme et une femme, à personnalité et apparence fixes.
- Révélation du don par contact avec du bois de chêne dans un monde de composites.
- Les fleurs deviennent les plantes oubliées qui recolorent le futur.

**2026-11-30**
- Un frère et une sœur, pas de variante aîné/cadet selon le héros ; l'autre est directement touché par le paradoxe.
- Acte I : une lutte viscérale contre la faim ; les factions en couche supplémentaire.
- Coût du don : « la mémoire contre la mémoire » et le paradoxe de lignée par les actes des aïeux.
- Les Oubliées doivent avoir un vrai effet de jeu ; lore des mellifères (pollinisateurs disparus), médicinales (BIOSEEED faisait les médicaments), parfumées (trophées, mémoire, dégâts réduits).
- Un seul jeu complet en plusieurs chapitres ; pas de contrainte de temps ; équipe de deux.
- Double nom du mal : « Défaillance de rendement systémique (DRS) » et « la Grande Faim ».
- Porte-greffe (souvenirs greffés) rejeté.
- Marques d'écorce gardées : société où l'apparence est valorisée, être marqué est une honte ; chute de calibre pour les deux héros.
- Le *Genus Loci* et les fins : à creuser à part.
- Calibre Extra / I / II / Hors-Calibre validé.
- Axes Raison / Cœur / Main validés en principe, à garder simples.
- Linnéa (calibre les fruits et légumes, jamais les plantes) et Carl (calibre les gens).
- Nom de la corporation : BIOSEEED (« biocide master » avec MASTER), le triple E ayant un sens.
- Révélation : une bêche de contrebande, saisie lors d'une inspection (Carl sur dénonciation, Linnéa sur des on-dit), prise en main pendant la tempête ; pas d'arc pour le propriétaire du potager.
