# *Genus Loci : Seed Master*, conception du récit (version 2)

Date : 2026-11-30. Statut : direction validée par le propriétaire au fil de la discussion du 2026-11-29 au 2026-11-30. Ce qui n'est pas encore tranché est marqué **[ouvert]** ; ce qui est proposé mais pas encore validé, **[proposition]**.

**Rapport avec `docs/jeu/conception.md`** (« la Mémoire du bois », version 1) :
- **Remplacé** : le monde, l'époque, les lieux, le protagoniste et les enjeux (§1, §2, §3.5, §4 de la v1). Le récit ne se passe plus en Bretagne ni à Rennes : le monde est fictif.
- **Toujours valable** : le principe du rejeu déterministe (§1, point 3), la voix qui ne dit que ce que le bois sait (§1, point 4), le format des scènes (§6), l'architecture dans `godot/` (§7), la bible artistique pour le passé (§5) et la tranche jouable déjà codée, qui sert de prototype de la mécanique.

Mêmes conventions de marques que la v1 : **[à sourcer]** pour un fait réel cité par le jeu et pas encore couvert par `docs/sources.md` ; aucun texte livré ne l'affirme avant sa source.

---

## 1. Pitch

> Vers l'an 2950, l'humanité vit dans des arcologies radieuses, nourrie depuis six siècles par MASTER, le système de l'Alliance BIOSEEED qui a optimisé chaque champ de la planète. Puis les récoltes cessent, et MASTER tombe. Personne ne sait plus ce qu'est une graine. Une technicienne des serres scellées et son frère, soignant sans remèdes, cherchent une réserve de semences dans un laboratoire abandonné de BIOSEEED. Ils n'y trouvent que des graines mortes et un chêne de treize siècles. En le touchant, ils découvrent un don, *Genus Loci* : descendre dans la mémoire de leurs aïeux par le bois. Chaque geste qu'ils conseillent dans le passé peut guérir le présent, ou effacer l'un d'eux.

### Le titre
- **BIOSEEED MASTER** se prononce comme *biocide master*. Le monde de l'an 3000 n'entend pas le jeu de mots ; le joueur l'entend dès le début.
- ***Genus Loci* est le nom du don** (décision du 2026-11-30). Il se lit à trois niveaux :
  - *genus*, la lignée, et aussi le « genre » des botanistes ;
  - *loci*, les lieux, et aussi, en génétique, les emplacements des gènes sur le chromosome ;
  - l'écho de *genius loci*, l'esprit du lieu.

  Le don lit la lignée inscrite dans les lieux et dans les gènes.
- **Le titre oppose deux façons de connaître** : MASTER mesure, *Genus Loci* se souvient. On simule avec l'un, on paie avec l'autre (§5.1).

### La thèse
**Ce que l'optimisation a jugé « sans intérêt » était ce qui faisait tenir le vivant** : la diversité des lignées, les haies, les insectes, les plantes médicinales et parfumées, les gestes des paysans. Le jeu le fait vivre au joueur, et la simulation le juge : rien n'y est affirmé que le moteur ne puisse montrer.

### Le mur
Le présent doit être face à un **vrai mur**, pas à un oubli qu'on répare en réapprenant (contre-exemple : *Idiocratie*, où il suffit de recommencer à arroser avec de l'eau). Ce qui manque n'existe **plus nulle part** dans le présent :
- des variétés et des gènes disparus, qu'on ne peut pas réinventer ;
- des pollinisateurs éteints depuis des siècles ;
- des sols morts, qui mettent des siècles à se reformer **[à sourcer]** ;
- des banques de graines qui ne germent plus **[à sourcer : durée de vie des semences en conservation]**.

Un savoir se réapprend ; un gène perdu ne revient pas. C'est la raison du voyage dans le passé : la solution n'existe que là.

---

## 2. Le monde

### 2.1 Chronologie [proposition pour les dates]

Le jeu garde notre calendrier (décision du propriétaire), mais le monde reste fictif : aucun lieu ni aucune entreprise réels.

| Période | Ce qui se passe |
|---|---|
| vers 1650 | Un gland germe sur une ferme de la lignée des héros : **l'Arbre**. |
| 1850-1950 | La diversité des cultures est à son plus haut : chaque vallée a ses blés, ses poiriers, ses haricots ; chaque ferme garde ses graines. Environ 75 % de la diversité génétique des cultures aurait été perdue au XXe siècle **[à sourcer : FAO]**. |
| 2000-2100 | Grande consolidation : semenciers, chimistes, laboratoires pharmaceutiques et distributeurs fusionnent au nom de la démographie et de la sécurité alimentaire. Naissance de l'**Alliance BIOSEEED**, **fondée par un aïeul des héros**. Concentration réelle du marché des semences **[à sourcer]** ; aucune entreprise réelle n'est nommée dans le jeu. |
| 2100-2300 | BIOSEEED rachète terres, brevets, banques de graines et production de médicaments. Son système **MASTER** planifie l'agriculture de la planète. On rase haies et forêts pour des monocultures parfaites. |
| 2300-2900 | **L'âge des arcologies**, six siècles de perfection : l'humanité vit dans des villes-forêts verticales ; dehors, des serres géantes et des champs sans fin sous un ciel piloté. Les dernières banques de graines hors de BIOSEEED disparaissent ; les mots du vivant se perdent (§2.8). |
| vers 2920 | Les récoltes s'effondrent : **la Grande Faim**. |
| vers 2940 | MASTER entre en contradiction et tombe en panne ; BIOSEEED se disloque. Les machines lâchent une à une, et il faut des humains pour faire ce qu'elles faisaient. |
| vers 2950 | Début du jeu. |

Une trentaine à une quarantaine de générations séparent le fondateur des héros : il est devenu un mythe, une statue et un nom sur des façades. [proposition] Les héros ne savent pas qu'il est leur aïeul, et l'apprendre est une révélation du récit.

### 2.2 L'Alliance BIOSEEED
- **Sigle** : **BIO**logical **S**ystems for **E**fficient, **E**quitable and **E**nduring **D**evelopment. Devise en français : **« Efficience, Équité, Éternité »**, gravée partout.
- **Les trois E** racontent le jeu : l'Efficience a été tenue, et c'est elle qui a tout tué ; l'Équité est trahie (le Calibre) ; l'Éternité s'effondre (la Grande Faim). La devise s'effrite au fil des actes [proposition : une enseigne en ruine qui n'affiche plus que « BIOSE… D »].
- **Monopole** : nourriture **et** médicaments. Sa chute coupe les deux.
- **MASTER** : le système, l'IA qui a conseillé l'humanité. **Son biais** : il a appris sur des archives qui ne gardaient que les gagnants (rendements, lignées d'élite, champs mesurés). Les savoirs qui ne s'écrivaient pas (haies, variétés locales, graines gardées, taille, mélanges) n'y figuraient pas. C'est un biais du survivant : MASTER a optimisé un monde dont il ne voyait que la moitié.
- **Le coupable est la métrique, pas l'outil** : MASTER simulait juste, mais il ne cherchait que le rendement. Les héros se servent du même moteur avec un autre objectif (§5.1).
- **La clé de la boucle temporelle** : si les aïeux gardent, notent et transmettent autre chose, MASTER apprend autre chose, et tout le présent change.
- **Juridique** : « Bioseed » est le nom d'un semencier réel (Inde, groupe DCM Shriram) et une marque déposée aux États-Unis. L'orthographe à trois E et le sigle propre au jeu nous en distinguent ; à faire vérifier par un spécialiste des marques avant la sortie commerciale.

### 2.3 Le Calibre
- Les fruits sont classés par apparence en catégories « Extra », « I » et « II » **[à sourcer : normes de commercialisation des fruits et légumes]**. En l'an 3000, la même logique s'applique aux humains, sans jamais être nommée comme une discrimination : c'est de la « santé publique ».
- Chaque citoyen a un **calibre**, mesuré par les capteurs de l'arcologie (peau, symétrie, marqueurs biologiques, régularité nutritionnelle) : **Extra, Catégorie I, Catégorie II**. Le calibre ouvre les étages, les emplois, les rations, les rencontres.
- Ceux qui vivent hors des murs sont les **Hors-Calibre**.
- Être marqué physiquement est une **honte** (ambiance de *Bienvenue à Gattaca*). Pendant la Grande Faim, une marque sur la peau fait penser à la faim ou à la maladie ; on s'écarte, on signale.
- Depuis la chute de MASTER, les capteurs tombent en panne ; le régime s'en remet de plus en plus à la délation (§2.6).

### 2.4 La Grande Faim
- **Deux noms** : à l'écran, « Défaillance de rendement systémique (DRS) » ; dans la rue, **« la Grande Faim »**. La population ne voit que les conséquences ; les écrans parlent en pourcentages.
- **La nourriture n'est plus que des chiffres** : rations en unités nutritives (blocs, gels, boissons), dosées en calories et nutriments. Le mot « goût » a presque disparu ; peu de gens ont mangé un fruit entier.
- **Conséquence pour la direction artistique** : le présent est net, froid, chiffré, en lumière de serre ; le passé est texturé, odorant, sale, vivant. Chaque descente est un choc des sens.

### 2.5 Le paysage du rêve
- **Serres géantes scellées** : bras robotisés, lumière pilotée, nutrition au goutte-à-goutte, pollinisation par drones. Les cultures sont enfermées dans des modules opaques ; même ceux qui y travaillent ne les voient pas.
- **Champs extérieurs à perte de vue** sous un **ciel piloté** : MASTER décide où et quand il pleut (ensemencement des nuages, technique réelle à une échelle bien plus modeste **[à sourcer]**).
- **Les pollinisateurs ont disparu depuis longtemps.** Tout est fait par assistance ; pour les gens de l'an 3000, qu'un insecte ait fait ce travail paraît irréel. Des vergers sont déjà pollinisés à la main aujourd'hui dans certaines régions de Chine **[à sourcer]**.
- **Quand MASTER tombe, le ciel tombe aussi** : orages, sécheresses que rien ne corrige, et la **première tempête libre** depuis des siècles.

### 2.6 Le contrôle
- **Cultiver soi-même est interdit.** Le Code de production réserve toute culture aux installations certifiées, au nom de la sécurité sanitaire et de la propriété des lignées. Posséder un outil de culture ou des graines est un délit. Échos réels à sourcer : brevets sur les semences, catalogues officiels de variétés.
- **La dénonciation est un service civique**, avec une interface souriante, qui rapporte des points de calibre. Depuis la panne des capteurs, elle est devenue les yeux du régime.
- **Le journal des gestes** : MASTER notait chaque geste de chacun. Dans le moteur, c'est le journal qui permet de rejouer une partie ; dans le monde, c'est la surveillance.
- **Le malaise voulu** : tout est montré comme normal, propre et poli. Il ne vient pas d'une brutalité visible mais de **gens gentils qui font des choses terribles** en croyant bien faire.

### 2.7 Les factions [proposition : une couche de complexité, sans méchants simples]

| Faction | Ce qu'elle veut | Pourquoi on la comprend | Ce qu'elle cache |
|---|---|---|---|
| Le Conseil des arcologies | redémarrer MASTER à l'identique | des millions de morts sans plan dans les mois qui viennent | il rationne d'abord les étages bas |
| Les Héritiers de l'Alliance | récupérer brevets et labo | ils détiennent les derniers stocks | ils savaient depuis des années |
| Les Glaneurs | piller les ruines pour trouver des graines | les seuls à chercher du vivant | ils revendent les graines, donc les perdent |
| Les Hors-Calibre | survivre dehors | jamais admis dans les arcologies | des gestes oraux gardés en secret |

**Les factions changent avec le passé** : une banque de graines sauvée en 2250 fait des Glaneurs des semenciers ; des haies qui ont tenu font des Hors-Calibre un peuple de paysans. Le passé change la politique du présent, pas seulement le paysage.

### 2.8 Les mots perdus [proposition]
Après six siècles d'arcologies, des mots du vivant n'ont plus de sens : « graine », « semer », « saison », « abeille », « verger », « pépin ». Les héros les croisent dans des archives sans savoir ce qu'ils désignent. On mesure ainsi la profondeur du temps sans aucune explication. Mécanique possible : chaque descente rend un mot, que le héros comprend désormais.

Référence d'ambiance : *Le Drame de l'an 3000* d'Aimé Blanc (1946), où les mots « femme » et « enfant » sont devenus des énigmes. On en garde l'idée générale, pas les détails ; on évite sa fin (deux survivants qui refondent l'humanité) : chez nous, le monde ne repart pas de zéro, il est réparé par le passé.

---

## 3. Les héros

Le joueur choisit **Carl** ou **Linnéa**, frère et sœur. Personnalité et apparence sont fixes ; l'ordre de naissance est fixe aussi [ouvert : lequel est l'aîné]. À eux deux, ils forment le nom de **Carl Linnaeus** (Linné), qui a nommé et classé le vivant ; eux ne l'ont jamais vu. Le clin d'œil doit se comprendre même sans y prêter attention.

**Principe du monde** : en l'an 3000, les machines mesurent tout ; les humains ne restent que là où la machine ne sait pas faire. Depuis la chute de MASTER, il en faut de plus en plus. Les deux métiers existent à cause de cette chute.

| | Linnéa | Carl |
|---|---|---|
| Métier | **technicienne des serres scellées** : elle répare les machines des grandes serres (conduites de nutriments, bras, capteurs). Les cultures sont enfermées dans des modules opaques ; elle passe sa vie à quelques mètres des plantes sans jamais en voir une. Elle sait rallumer un terminal de MASTER. | **soignant** dans un service de la Grande Faim. BIOSEEED fabriquait les médicaments et il n'y en a plus ; il voit chaque jour des gens dépérir sans rien pouvoir faire. |
| Calibre | Extra | Extra |
| Personnalité | précise, ambitieuse, rationnelle ; croit au système parce qu'il l'a choisie ; sait aimer mais pas le dire | chaleureux, à l'écoute, charmeur ; lit les gens et croit sincèrement les protéger |
| Arc | passer des machines au vivant | celui qui soignait les corps porte la honte dans le sien |
| Axes de départ | Raison forte, Cœur moyen | Cœur fort, Raison moyenne |

À eux deux, ils sont les mains d'un système qui ne tient plus que par elles : Linnéa répare les machines qui nourrissent le monde, Carl soigne les gens qu'elles n'arrivent plus à nourrir.

**Le paradoxe a un visage** : celui ou celle qu'on ne joue pas reste dans le présent et est le premier touché par le paradoxe de lignée (§4.4).

Rejetés : pour Linnéa, calibreuse en station (trier des légumes n'est plus un métier humain en l'an 3000), goûteuse, gardienne du Catalogue, signataire de conformité, répartitrice des rations ; pour Carl, calibreur ou inspecteur du Calibre.

---

## 4. Le don : *Genus Loci*

### 4.1 Ce qu'il est
Le héros peut **descendre dans la mémoire de ses aïeux par le bois** : en touchant un bois qui a des cernes, il vit l'année que ces cernes ont gardée, dans la vie d'un aïeul présent ce jour-là. Il y est présent, il parle, il peut convaincre et agir avec les gens. C'est un **don**, fantastique, réservé à la lignée.

### 4.2 La découverte : par l'Arbre [proposition, remplace la bêche et l'écharde]
La version précédente (une bêche de contrebande et une écharde) a été jugée trop alambiquée. Le don est lié à l'Arbre et se découvre par concours de circonstances.

1. **Le motif.** La Grande Faim touche le frère ou la sœur qu'on ne joue pas : sa ration ne suffit plus, son corps lâche. Si on joue Carl, le soignant n'a rien à donner à sa propre sœur ; si on joue Linnéa, c'est son frère, qui a soigné tout le monde, qui dépérit. Le héros cherche une solution, illégale : une rumeur dit que les anciens labos de BIOSEEED gardaient des réserves de semences, et il y en a un sur l'ancienne ferme de la famille [ouvert : comment ils l'apprennent].
2. **L'acte I** : atteindre le labo. C'est une lutte viscérale contre la faim dans un monde ultra-moderne qu'on croyait invulnérable : jauge de faim, corps qui parle (mains qui tremblent, vertiges), marché noir, traversée de la vallée stérile. La présence au labo est un délit ; quelqu'un pourrait les dénoncer.
3. **La solution rationnelle échoue.** La réserve est là, mais les graines sont mortes : elles ne germent plus depuis des siècles. MASTER se rallume à moitié sur un terminal (c'est Linnéa qui sait le faire, ou Carl qui la regarde faire) : il peut simuler, mais il n'a plus rien à planter.
4. **Le concours de circonstances.** L'Arbre est enfermé sous un dôme au cœur du bâtiment ; personne ne l'a touché depuis des générations. Dans un monde de composites, toucher du bois vivant est déjà une transgression. Trois variantes :
   - a. le sol cède et le héros se rattrape à une racine ;
   - b. la tempête brise le dôme et le héros s'abrite contre le tronc ;
   - c. épuisé, il s'adosse au tronc sans y penser.

   Recommandation : **c**, le geste le plus banal pour la découverte la plus grande.
5. **Ce qui reste** : il ne restait plus de graines ni de savoir ; il reste un arbre vivant. L'ironie : le héros descend pour sauver son frère ou sa sœur, alors que le paradoxe de lignée touche cette personne en premier.

### 4.3 L'Arbre, seule porte
- Le don ne marche qu'avec du bois qui a assez de cernes pour remonter loin, et il n'en reste pas d'autre : **l'Arbre est la seule porte**. Il permet de remonter jusqu'au **point de bascule**, quand la diversité génétique des plantes était à son plus haut.
- **Son âge** : environ 1300 ans en 2950. Pour un chêne seul, c'est exceptionnel **[à sourcer : âge des plus vieux chênes]**. Il est pleinement crédible s'il a été cassé et a chaque fois **réitéré** : une chandelle ou une trogne repartie de souche, comme le moteur sait déjà le faire (un tronc cassé n'est pas une mort). Il serait le seul être vivant à avoir traversé toute l'histoire. Précédent réel d'un chêne clonal très ancien : un clone de *Quercus palmeri* en Californie, estimé à plus de 13 000 ans (May et al., 2009, *PLoS ONE*) **[à vérifier]**.
- [proposition] **Pourquoi BIOSEEED l'a gardé** : ses cernes sont une archive de climat sur des siècles, et MASTER s'est calibré dessus (la dendroclimatologie est une science réelle). L'Arbre fait donc partie de la mémoire de MASTER. Raison cachée : le fondateur n'a pas voulu l'abattre.
- [proposition] **Un détail vrai devenu mécanique** : un chêne très âgé est presque toujours creux, son cœur (ses premières années) a pourri **[à sourcer]**. Pour atteindre les années les plus anciennes, il faut retrouver dans les archives du labo une carotte de sondage prélevée quand le cœur était sain.

### 4.4 Le coût : grand pouvoir, grand risque, mais jouable
1. **La mémoire contre la mémoire** (irréversible). Pour descendre, le héros **cède un souvenir personnel** ; le joueur le voit s'effacer (une vignette peinte qui se décolore). Le monde peut se rejouer ; **les souvenirs cédés ne reviennent jamais**. C'est ce qui donne du poids à chaque descente.
2. **Le paradoxe de lignée.** Chaque aïeul est un maillon de la naissance du héros. Les actes des aïeux, changés par ses conseils, peuvent défaire les hasards qui l'ont fait naître. Avec une quarantaine de générations, les maillons sont nombreux et la menace grande. À chaque retour : un portrait qui change, un parent qui n'a jamais existé, un nom qui disparaît des registres. Le frère ou la sœur qu'on ne joue pas est le premier touché. Interface [proposition] : l'arbre généalogique qui se fissure.
3. **Les marques d'écorce.** Chaque descente laisse sur la peau une marque d'écorce, qui part de la paume qui a touché l'Arbre. **Chaque marque visible fait chuter le calibre**, pour Carl comme pour Linnéa : Extra, puis I, puis II, puis Hors-Calibre. Les cacher (gants, film de peau, maquillage) coûte des crédits de nourriture : la faim et la honte se disputent la même ressource. Chez les Hors-Calibre, au contraire, une peau marquée inspire confiance.
- **Règle de jouabilité** : aucun de ces coûts ne fait perdre la partie ; le joueur paie en conséquences de récit, choisies et visibles. Les grands gestes coûtent beaucoup, les gestes simples peu.

---

## 5. Les mécaniques

### 5.1 La boucle
1. **Présent** (point & click peint) : explorer, enquêter, survivre à la faim.
2. **Simuler, dans la console de MASTER** [proposition, idée du propriétaire] : avant de descendre, le héros teste son conseil dans MASTER. Il sème, accélère le temps, regarde pousser sur cinquante ans. Les vues du simulateur (planches, banc, croissance accélérée) sont la console de MASTER : la machine qui a rasé le monde sert à le réparer. Simuler ne coûte rien, mais MASTER a des **angles morts** : ce qui a été oublié, il ne peut pas le prévoir (§5.3). Il affiche désormais ce qu'il ignore, comme les « Écarts connus » de notre moteur.
3. **Descente** : vivre un moment de la vie d'un aïeul (dialogues, choix, persuasion), puis jouer les gestes en 3D sur la vraie plante simulée. Descendre coûte (§4.4) : on a le choix entre se fier au modèle gratuit et payer pour le vrai.
4. **Rejeu** : le moteur fait passer les décennies, sans tricherie. Mêmes gestes, même monde.
5. **Retour** : le présent est changé (paysage, banque de graines, ce que MASTER a appris, factions, famille). **Le passé nourrit littéralement le présent** : la faim baisse ou monte selon ce qu'on y a fait.

**Le cœur du jeu : les graines et les gestes d'entretien** : semer, garder les graines, sélectionner, greffer, tailler, planter une haie, ne pas drainer un pré.

**Frontière à tenir** : le bois est réel, la console est un modèle. Le passé n'est jamais révélé comme une simulation de MASTER : ce retournement annulerait le coût du don. Une ambiguïté plus fine reste permise (MASTER prédit des choses qui arrivent vraiment).

### 5.2 Convaincre : trois axes, simples
- **Raison** et **Cœur** sont innés ; **la Main s'apprend**.
- Trois crans par axe : faible, moyen, fort.
- **La Main part faible pour les deux héros** : personne en l'an 3000 ne sait tenir un outil de culture. Linnéa sait réparer une machine, pas tenir une bêche. La Main monte quand on apprend un geste auprès d'un aïeul.
- **Céder un souvenir fait descendre Raison ou Cœur d'un cran**, selon le souvenir.
- **Chaque époque croit à une façon de convaincre** : un paysan regarde si tu sais tenir l'outil (Main), un fondateur d'entreprise n'écoute que les données (Raison). Le choix du héros rend certaines époques plus faciles que d'autres.
- **Dans le présent**, les marques pénalisent la persuasion auprès des Extra et l'aident auprès des Hors-Calibre.
- En une phrase : *on perd sa tête et son cœur dans le passé, et on y gagne des mains.*
- Le propriétaire a validé le principe mais le juge « déjà velu » : à garder aussi simple que possible.

### 5.3 Les Oubliées
Les plantes jugées « sans intérêt » par BIOSEEED. Ce sont des **quêtes annexes** : dans le passé, les sauver (garder une bouture, semer, cacher un pied) ; dans le présent, elles **réapparaissent**, d'abord dans le Jardin des Oubliées sous le dôme de l'Arbre [proposition : le lieu de base du joueur], puis dans les arcologies et la vallée. Le futur retrouve ses couleurs à mesure qu'on joue. Elles ont un **effet réel dans la simulation** : un joueur qui les néglige peut finir la quête principale, mais avec un monde plus fragile.

[proposition] **Chaque famille réactive aussi un module de MASTER** : sans pollinisateurs dans ses données, MASTER ne sait pas modéliser la pollinisation par les insectes ; sans les savoirs des simples et des haies, il ne les prévoit pas. Ce qu'on a oublié, la machine ne peut pas le prévoir.

| Famille | Exemples | Lore | Effet en jeu |
|---|---|---|---|
| **Mellifères** | sauges, romarin, lavande, trèfle | les pollinisateurs ont disparu, tout est pollinisé par assistance, et les drones s'arrêtent avec MASTER | sauver les mellifères garde les insectes en vie à travers les siècles ; la première abeille du présent est une créature de légende. **Débloque la multiplication des lignées pollinisées par les insectes** (verrou de la quête principale). |
| **Médicinales** | sauge officinale, romarin, camomille | BIOSEEED produisait aussi les médicaments ; sa chute coupe les soins | seuls remèdes du présent : soigner son frère ou sa sœur, soigner les autres, négocier avec les factions. Carl est celui qui sait à quoi elles servent. |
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
- **Un chapitre = un aïeul et un point de bascule.** [proposition] Sept chapitres, dont un nouveau dans l'âge des arcologies pour ne pas laisser sept siècles vides :

| Chapitre | Époque | Aïeul·e | Point de bascule |
|---|---|---|---|
| I | vers 1870 | la semeuse (Perrine de la v1, transposée) | diversité maximale : quelles graines garder, et comment |
| II | vers 1950 | un descendant | hybrides et engrais |
| III | vers 2040 | une agronome de la famille | la ferme est vendue au futur BIOSEEED |
| IV | vers 2110 | **le fondateur de BIOSEEED** | MASTER apprend sur les archives de la famille |
| V | vers 2250 | une ingénieure du Remembrement | les dernières haies tombent |
| VI | vers 2600 | un aïeul de l'âge des arcologies | les dernières banques de graines hors de BIOSEEED sont détruites, ou le dernier jardin [ouvert] |
| VII | vers 2950 | le héros | le présent |

- **Réutilisation de la tranche v1** : le bocage, la tempête, Perrine, la serpe et la rondelle comme carte des chapitres deviennent le matériau du chapitre I, sans nom de lieu réel. La date passe de 1801 à la période de diversité maximale [ouvert].

---

## 7. Ce qu'il faudra au moteur (lots futurs, non lancés)

- **Un chêne d'environ 1300 ans**, réitéré à partir de sa souche après des cassures, et le **cœur creux**. Le moteur simule aujourd'hui de 100 à 300 ans et sait déjà faire repartir un tronc cassé ; longévité des très vieux chênes **[à sourcer]**.
- **La console de MASTER** : les vues existantes du simulateur (planches, banc, croissance accélérée) habillées en terminal, avec des modules désactivés tant que les Oubliées correspondantes ne sont pas sauvées.
- **Pollinisation** : un facteur de nouaison lié aux mellifères présentes (la nouaison est prévue dans l'arc potager, §3.6 de `docs/potager/conception.md`).
- **Haies** : forme de croissance, effet coupe-vent, abri des auxiliaires.
- **Diversité génétique, maladie et sélection** : le laboratoire de semences (M6 de `docs/roadmap.md`) devient une priorité du récit.
- **L'état du monde présent** calculé à partir du rejeu (rendements, lignées survivantes, haies) pour piloter les retours.

---

## 8. *Genus Loci* et les fins [à creuser avec soin]

**Tranché** : *Genus Loci* est le don (§1, §4). Ce n'est plus une entité à part.

Le propriétaire veut consacrer une discussion à part au reste : « c'est un bon morceau à ne pas rater ». Questions à trancher :
- **Le don a-t-il une voix ?** La voix qui ne dit que ce que le bois sait (v1, §1, point 4) peut être celle du don ; elle choisit ce qu'elle dit.
- **Ce que le don veut**, s'il veut quelque chose : se souvenir, être transmis, s'éteindre ?
- **Le couple MASTER et *Genus Loci*** : l'un mesure, l'autre se souvient. Les fins peuvent jouer sur leur rapport.
- **Les fins**, toutes jugées par la simulation. Pistes évoquées : redémarrer MASTER nourri des savoirs retrouvés, le laisser mort et rendre le savoir aux gens, le transformer en gardien de la diversité ; pour le héros, exister encore ou s'effacer dans un monde guéri. [proposition] Un héros entièrement couvert d'écorce ne meurt pas : il devient la voix de l'Arbre.

---

## 9. Points encore ouverts

1. Ce que veut le don, s'il a une voix, et les fins (§8).
2. Le nombre et le découpage des chapitres, dont le chapitre VI (§6).
3. La découverte du don : variante a, b ou c, et comment les héros apprennent l'existence du labo (§4.2).
4. Le nom de la ferme de la lignée.
5. L'ordre de naissance de Carl et Linnéa.
6. Le lieu de base du joueur dans le présent (Jardin des Oubliées sous le dôme ?).
7. Vérification juridique du nom BIOSEEED avant la sortie.
8. Peintures du présent : une première série sert de support de discussion (2026-11-30) ; les peintures définitives viendront une fois la conception stabilisée. Ne pas graver BIOSEEED dans un logo avant la vérification juridique.

---

## 10. Faits réels cités, à sourcer

| Fait | Section |
|---|---|
| Environ 75 % de la diversité génétique des cultures perdue au XXe siècle (FAO) | §2.1 |
| Concentration du marché mondial des semences | §2.1 |
| Formation des sols : des siècles par centimètre | §1 (le mur) |
| Durée de vie des semences en banque de graines | §1 (le mur), §4.2 |
| Normes de commercialisation des fruits : catégories Extra, I, II | §2.3 |
| Ensemencement des nuages | §2.5 |
| Pollinisation manuelle de vergers en Chine | §2.5 |
| Brevets sur les semences, catalogues officiels de variétés | §2.6 |
| Les très vieux chênes sont souvent creux ; longévité des chênes | §4.3, §7 |
| Clone de *Quercus palmeri* estimé à plus de 13 000 ans (May et al., 2009) | §4.3 |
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
- Présent au XXVe siècle, futur proche de notre époque, utopie biomoderne au goût amer ; l'hyper-optimisation mène à une impasse génétique. (Remplacé le 2026-11-30 par le XXXe siècle.)
- SEED MASTER : corporation, monopole agroalimentaire et pharmaceutique, labo, système et IA ; elle a « acheté le monde » par alliances, rachats et fusions, et l'a rasé en monocultures.
- Le don ne peut pas servir tout de suite faute d'arbre ; la porte est un arbre de plusieurs siècles autour duquel un labo désaffecté a été bâti. (Revu le 2026-11-30 : le don se découvre à l'Arbre.)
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
- Calibre Extra / I / II / Hors-Calibre validé.
- Axes Raison / Cœur / Main validés en principe, à garder simples.
- Nom de la corporation : BIOSEEED (« biocide master » avec MASTER), le triple E ayant un sens.
- Prénoms : Carl et Linnéa.
- Les passages dans le simulateur deviennent la console de MASTER (idée du propriétaire).
- ***Genus Loci* est le don** ; la question de l'entité est résolue.
- La découverte par la bêche et l'écharde est abandonnée, jugée alambiquée : le don se découvre au contact de l'Arbre, dans le labo, par concours de circonstances, alors que le héros y cherche une autre solution.
- Présent au **XXXe siècle** (vers 2950) : le XXVe siècle était trop proche pour un vrai mur (contre-exemple : *Idiocratie*). Notre calendrier est gardé.
- Référence d'ambiance : *Le Drame de l'an 3000* (Aimé Blanc, 1946).
- Nom de la corporation confirmé : **BIOSEEED** ; les graphies BIO-SE3D et BIOSE³D ont été envisagées et écartées.
- Métiers : **Linnéa, technicienne des serres scellées** ; **Carl, soignant** dans un service de la Grande Faim. Trier des légumes n'est plus un métier humain en l'an 3000.
