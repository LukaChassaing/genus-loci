# *Genus Loci : Seed Master*, conception du jeu (version 3, légère : le concours)

Date : 2026-12-06. Statut : direction validée par le propriétaire le 2026-12-06. Ce qui n'est pas encore tranché est marqué **[ouvert]** ; ce qui est proposé mais pas encore validé, **[proposition]**. Un fait réel que le jeu affirme porte **[à sourcer]** tant que `docs/sources.md` ne le couvre pas ; aucun texte livré ne l'affirme avant sa source.

**Rapport avec les versions précédentes :**
- **Version 3, premier jet** (le vieux cerisier au pied de la tour, les repas synthétisés en labo, la ville qui se colore) : remplacé le jour même par le concours (« je n'aime pas ce pitch »). Il reste lisible dans l'historique git, commit `f36a4fe`.
- **Version 2** (le dôme, la brèche, la Grande Faim, le voyage dans le temps, l'effacement) : **archivée** dans [`archives/seed_master_v2_recit_sombre.md`](archives/seed_master_v2_recit_sombre.md). Le propriétaire l'a jugée trop pessimiste, lugubre, malaisante et alambiquée pour des joueurs occasionnels.
- **Version 1** ([`conception.md`](conception.md), « la Mémoire du bois ») : déjà remplacée pour le récit. Ce qui reste valable : l'architecture dans `godot/` et la tranche jouable déjà codée, qui sert de prototype.

---

## 1. Le pitch

> Chaque année, la région organise son grand concours botanique, et chaque année c'est **Concordia** qui gagne. Cette année, pour la première fois, notre ville s'est inscrite. Elle n'a ni le budget ni l'expérience de Concordia, mais elle a développé un **simulateur** capable de prédire comment une plante va pousser. Bien utilisé, il peut faire la différence. Aide Line à présenter les plus belles fleurs et le meilleur potager, aide Carl à présenter le plus beau verger, et battez Concordia.

En une ligne : **un jeu de jardin léger et compétitif, à deux domaines : le petit nouveau, armé d'un simulateur, contre le champion de la région.**

### Le ton
- **Léger et lumineux.** Pas de catastrophe ni de vrai méchant : une rivalité sportive, avec des adversaires qu'on a envie de battre mais pas de détester.
- **Facile à suivre.** Un but clair (gagner le prix), un adversaire clair (Concordia), des quêtes courtes, des personnages qu'on retient.
- **L'outsider.** Notre ville est petite et nouvelle ; son seul atout est le simulateur, et c'est le joueur qui doit le rendre décisif.

### Ce qui est gardé (décisions du propriétaire, 2026-12-06)
- **Les noms Line et Carl**, faciles à retenir. À eux deux, ils forment le nom de Carl Linnaeus (Linné), qui a nommé et classé le vivant : un clin d'œil qu'on n'a pas besoin de comprendre.
- **Le côté futuriste.**
- **Le simulateur comme technologie du monde du jeu** : la mise en abyme a plu. Le joueur utilise le même outil que les héros.
- **Le style peint au couteau.**
- **Les deux domaines** (Line : potager, fleurs, plantes ; Carl : arbres, fruitiers) et **l'arbre des gènes commun**.

### Ce qui est abandonné (2026-12-06)
- De la version 2 : le dôme, la lignée unique par culture, la brèche et le sablier, la Grande Faim, les factions, **le voyage dans le temps** (« ça s'arrête là »), l'effacement et le paradoxe.
- Du premier jet de la version 3 : le vieux cerisier-déclic, les repas synthétisés en labo, la ville qui a oublié de jardiner et qui se colore.

---

## 2. Le monde

- **Une région du futur**, avec plusieurs villes. Architecture claire et lumineuse : verre, terrasses, jardins suspendus.
- **Le jardinage y est un loisir populaire, presque un sport** [proposition], pratiqué avec des outils modernes. Le grand concours botanique régional en est l'événement de l'année.
- **Concordia** est la ville championne : elle gagne le prix de la région chaque année.
- **Notre ville** [ouvert : son nom] est plus petite et s'inscrit pour la première fois. Elle a développé le simulateur (§5).
- Aucun lieu réel : les villes et la région sont fictives.

---

## 3. Le concours

### 3.1 Le prix de la région
- Le concours a lieu **chaque année**. Concordia le gagne chaque année : elle « joue dans la cour des grands ».
- **Cette année, notre ville est inscrite** pour la première fois. C'est le point de départ du jeu.
- Le prix est remis **à une ville**, pas à une personne : le classement additionne toutes les catégories (§3.2). C'est ce qui oblige Line et Carl, et donc le joueur, à jouer les deux domaines.

### 3.2 Les catégories [proposition]

| Catégorie | Domaine | Ce que le jury regarde | Ce que le moteur sait déjà calculer |
|---|---|---|---|
| **Beauté florale** | Line | couleur, forme, abondance des fleurs, floraison au bon moment | couleur des fleurs (`flower_color`) et phénologie de la floraison (`crates/dendro-core/src/floral.rs`) |
| **Potager** | Line | taille, aspect, rendement des légumes | croissance et rendement du potager (arc potager, stress hydrique selon la méthode FAO-56) |
| **Verger** | Carl | fruits (couleur, quantité), port et santé de l'arbre | croissance des arbres, couleur des fruits mûrs (`fruit_color_ripe`) |
| **Originalité** | les deux | une variété nouvelle, obtenue par croisement et sélection | **pas encore** : le croisement est prévu au jalon M6 de `docs/roadmap.md`, non codé |

- **Le goût** n'est pas un critère tant que le moteur n'a pas de trait qui le porte [ouvert : pas de trait moteur aujourd'hui].
- Ces catégories sont un choix de conception, pas une description des vrais concours horticoles. Si le jeu affirme comment de vrais jurys notent, c'est **[à sourcer]**.

### 3.3 Concordia, la rivale [proposition]
- Une ville riche et expérimentée, avec des équipes rodées et des jardins impeccables.
- **Son style** : tout symétrique, tout parfait, très classique. Face à elle, Line et Carl ont un style plus libre et plus inventif.
- **Ses champions** : un duo un peu crâneur, mais sympathique et fair-play. On a envie de les battre, pas de les détester.
- **Ce qui leur manque** : le simulateur. Ils comptent sur l'expérience ; nous, sur la prédiction.

---

## 4. Les héros

Frère et sœur [ouvert : lequel est l'aîné]. Leur apparence est fixée par le canon visuel (`canon_visuel.md`, §8, références `ref_line.jpg` et `ref_carl.jpg`). Ils représentent notre ville au concours, chacun dans son domaine.

| | **Line** | **Carl** |
|---|---|---|
| Domaine | **le potager, les fleurs, les plantes** | **les arbres, les fruitiers** |
| Catégories du concours | beauté florale, potager, originalité | verger, originalité |
| Métier, ou rôle dans la ville | [ouvert] | [ouvert] |
| Rythme de jeu | cycles courts, des jours ou des semaines : semer, récolter, garder ses graines | cycles longs : greffer, tailler, attendre les fruits |
| Caractère [proposition] | vive, précise, impatiente : elle veut voir le résultat tout de suite | chaleureux, patient : il voit loin |

Le contraste de rythme fait la personnalité des deux, ce qui les rend faciles à retenir.

---

## 5. La technologie : le simulateur

**Qui l'a fait.** Notre ville l'a développé (décision du propriétaire, 2026-12-06). [ouvert : qui exactement, par exemple un labo de la ville, une école, une petite entreprise du coin.]

**Pourquoi c'est à peu près rationnel.** Les modèles de culture existent déjà : ils simulent la croissance d'une plante selon son espèce, le climat et le sol. Notre moteur fait littéralement ce travail (croissance des arbres, potager avec le stress hydrique selon la méthode de la FAO, arc des fleurs ; voir `docs/sources.md`).

**Pourquoi c'est un avantage au concours, « si c'est bien utilisé » :**
- **Tomber juste le jour du jury.** Une floraison trop tôt ou trop tard ne vaut rien le jour du concours. Le simulateur prédit la date de floraison selon l'espèce et la météo ; le moteur calcule déjà la phénologie de la floraison (`floral.rs`).
- **Tester avant de planter.** Essayer un semis, une taille, une greffe, puis regarder le résultat en accéléré, au lieu de le découvrir une saison trop tard. C'est indispensable pour Carl.
- **Viser l'originalité.** Prédire ce que donnera un croisement avant de le faire (quand le jalon M6 sera codé).

**Frontière à tenir** : le simulateur et le jardin réel tournent sur le même moteur. Le simulateur prédit ; le jardin réel suit les mêmes lois, mais avec la vraie météo du jeu, qui peut surprendre. **C'est ce qui donne du sens à « bien utilisé »** : le simulateur ne gagne pas à la place du joueur. Il donne une prévision, et le joueur doit savoir la lire, prendre de la marge et réagir quand la saison ne suit pas.

**La mise en abyme.** Le joueur se sert du simulateur comme Line et Carl s'en servent. [proposition] Le joueur pourrait même *être* l'opérateur du simulateur de la ville, celui qui conseille Line et Carl, d'où le « Aide Line à… » et le titre *Seed Master*.

**Rigueur** : l'interface n'affiche le nom d'un vrai gène que s'il est sourcé ; sinon, elle parle de traits (« couleur des fleurs »).

---

## 6. Les mécaniques

### 6.1 Deux domaines séparés (validé le 2026-12-06)
- **Line** : potager, fleurs, plantes. **Carl** : arbres, fruitiers.
- Chaque domaine a **sa propre planche** (son lieu, son écran) et **sa propre progression**.
- Les quêtes sont adressées à l'un ou à l'autre : « Aide Line à… », « Aide Carl à… ».

Exemples de quêtes [proposition] :
- « Aide Line à faire fleurir ses sauges pile pour le jour du jury. »
- « Aide Line à présenter la plus belle courge du concours. »
- « Aide Carl à préparer un poirier digne de la catégorie verger. »
- « Aide Carl à greffer une variété que Concordia n'a pas. »

### 6.2 D'où viennent les plantes [proposition]
- **Des graines qu'on garde** de ses propres récoltes.
- **Des échanges** avec les jardiniers de la ville, et des récompenses de quêtes et de concours.
- **Des vieux arbres de la ville**, à retrouver et à greffer : chacun est une variété.
- **Des croisements** (originalité), quand le jalon M6 sera codé.

### 6.3 L'arbre des gènes commun (validé le 2026-12-06)
Un seul arbre de progression (les perks), **partagé par les deux domaines** : les points viennent des deux côtés, et les perks servent des deux côtés. **Le joueur qui ne fait que le potager plafonne : pour battre Concordia, il faut jouer les deux.**

Les liens entre domaines suivent la vraie biologie [proposition ; chaque lien est **[à sourcer]** avant d'être affirmé en jeu] :

| Perk | Se débloque surtout par | Sert surtout à |
|---|---|---|
| **Pollinisation** | les fleurs de Line, qui attirent les abeilles | les fruitiers de Carl : sans pollinisateurs, peu de fruits |
| **Sol vivant** (champignons associés aux racines) | les arbres de Carl | le potager de Line |
| **Haie** | les haies plantées par Carl | le potager de Line : les insectes utiles qu'elle abrite limitent les ravageurs |
| **Couleurs** | une variété trouvée d'un côté | ouvre des variétés de l'autre côté |

### 6.4 La progression [proposition]
1. **Les qualifications de la ville** : se faire une place, choisir ses premières variétés.
2. **Le concours régional** : affronter les autres villes, catégorie par catégorie.
3. **Face à Concordia** : la finale contre le champion.
4. [ouvert] Un prix au-dessus du régional, si le jeu veut une suite ou une fin.

### 6.5 Le problème du temps long de Carl [ouvert]
Un arbre fruitier ne passe pas du semis aux fruits jugés en une seule année de concours **[à sourcer : délai de mise à fruit selon l'espèce et le mode de multiplication]**. Le pitch parle de « cette année ». Options à trancher :
- **Plusieurs éditions** : le jeu couvre plusieurs concours annuels. La première année, Carl présente ce qu'il peut ; ses arbres mûrissent pour les éditions suivantes.
- **Partir d'arbres existants** : Carl travaille sur de vieux arbres de la ville, déjà en âge de fructifier, qu'il taille, soigne et prépare pour le jury.
- **La greffe** : greffer une variété sur un arbre déjà établi, pour obtenir des fruits plus vite qu'avec un semis **[à sourcer]**.

Le simulateur est le meilleur argument pour Carl : il peut voir où ira son arbre avant que la saison ne le montre.

### 6.6 Les arcs du moteur
Le moteur couvre déjà les deux domaines :

| Arc du moteur | Domaine | Exemples d'espèces déjà dans `data/species/` |
|---|---|---|
| Arbres | Carl | chêne, merisier, pommier, poirier, prunier, noyer, châtaignier, noisetier |
| Potager | Line | tomate, haricot, carotte, courge, laitue, basilic, fraisier |
| Fleurs | Line | roses (églantier, rosier gallique…) et sauges (sauge officinale, romarin, sauge sclarée…) ; voir `docs/fleurs/` |

---

## 7. Le style

Le style peint au couteau est gardé (validé). Les règles de `canon_visuel.md` §1 (style) et §8 (Line et Carl, références jointes à chaque génération) restent valables. Le canon visuel de notre ville, de Concordia et du concours reste à écrire [ouvert]. La tenue de Line est à revoir [ouvert].

---

## 8. Points ouverts

- **Le nom « Concordia »** : il plaît au propriétaire. C'est aussi le nom d'un lieu du jeu vidéo *Borderlands: The Pre-Sequel* et un nom de lieu courant ; à vérifier (droit et homonymies) avant de le figer.
- Le nom de notre ville.
- Qui a développé le simulateur dans notre ville (§5).
- Lequel est l'aîné ; le métier ou le rôle de Line et de Carl.
- Le jeu couvre-t-il une seule édition du concours ou plusieurs (§6.5) ?
- Le concours est annuel ; y a-t-il aussi des épreuves par saison ?
- Le prix au-dessus du régional, et la fin du jeu.
- La forme de l'arbre des gènes : combien de perks, combien de points.
- Les champions de Concordia : noms, apparence.
- La place de BIOSEEED : [proposition] l'entreprise qui commercialise le simulateur, sans rien de sombre ; ou l'abandonner.
- Le canon visuel de la version 3.

---

## 9. Faits réels cités, à sourcer

- Les modèles de culture simulent la croissance selon l'espèce, le climat et le sol (le moteur en est un ; la méthode FAO-56 est déjà dans `docs/sources.md`).
- La date de floraison dépend de l'espèce et de la météo, et peut se prédire (le moteur la calcule ; les sources sont celles de l'arc des fleurs, `docs/fleurs/conception.md` §3.3).
- Le merisier (cerisier doux) a besoin de pollinisation croisée par les insectes pour bien fructifier **[à sourcer]**.
- Les champignons associés aux racines (mycorhizes) aident la nutrition des plantes (Wang & Qiu 2006, déjà dans `docs/sources.md`, pour leur répartition ; l'effet sur le potager est **[à sourcer]**).
- Les haies abritent des insectes auxiliaires qui limitent les ravageurs **[à sourcer]**.
- Un fruitier issu d'un semis ne reproduit pas forcément la variété de son parent, et met plus longtemps à fructifier qu'un arbre greffé **[à sourcer]**.
- Le fonctionnement des vrais concours horticoles, si le jeu s'en réclame **[à sourcer]**.

---

## Journal des décisions du propriétaire

- **Pivot vers un jeu léger (2026-12-06).** Après réflexion et des avis autour de lui, le propriétaire juge le récit de la version 2 trop pessimiste, lugubre, malaisant et alambiqué pour des joueurs occasionnels. Il garde les noms, le côté futuriste, le simulateur comme technologie du monde (la mise en abyme) et le style peint. Il demande : Line pour les fleurs, les plantes et le potager ; Carl pour les arbres et les fruitiers ; des domaines séparés (planche et progression différentes) ; un arbre des gènes (perks) commun, pour obliger à faire un peu de tout.
- **Plus de voyage dans le temps (2026-12-06)**, même en version légère : « ça s'arrête là ». Il faut seulement un léger prétexte et une explication à peu près rationnelle de la technologie.
- **Ni dôme ni lignée unique (2026-12-06)** : restes du récit sombre, rejetés pour rester léger.
- **Premier jet de la v3 (2026-12-06)** : une ville du futur où l'on mange des repas de labo et qui redécouvre le jardinage grâce à un vieux cerisier. Écrit puis rejeté le jour même.
- **Le concours (2026-12-06).** « Je n'aime pas ce pitch » : le propriétaire propose plutôt un concours avec une autre ville, sur la beauté ou l'originalité des fleurs, ou un concours botanique. Il aime le nom **Concordia** pour l'une des villes.
- **Concordia et le simulateur (2026-12-06).** Concordia « joue dans la cour des grands » et gagne chaque année le prix de la région ; cette année, notre ville est inscrite ; elle a développé un simulateur, qui peut être un avantage « si c'est bien utilisé ».
