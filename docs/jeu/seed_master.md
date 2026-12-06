# *Genus Loci : Seed Master*, conception du jeu (version 3, légère)

Date : 2026-12-06. Statut : direction validée par le propriétaire le 2026-12-06. Ce qui n'est pas encore tranché est marqué **[ouvert]** ; ce qui est proposé mais pas encore validé, **[proposition]**. Un fait réel que le jeu affirme porte **[à sourcer]** tant que `docs/sources.md` ne le couvre pas ; aucun texte livré ne l'affirme avant sa source.

**Rapport avec les versions précédentes :**
- **Version 2** (le dôme, la brèche, la Grande Faim, le voyage dans le temps, l'effacement) : **archivée** dans [`archives/seed_master_v2_recit_sombre.md`](archives/seed_master_v2_recit_sombre.md). Après l'avoir fait lire autour de lui, le propriétaire l'a jugée trop pessimiste, lugubre, malaisante et alambiquée : des joueurs occasionnels ne peuvent pas la suivre.
- **Version 1** ([`conception.md`](conception.md), « la Mémoire du bois ») : déjà remplacée pour le récit. Ce qui reste valable : l'architecture dans `godot/` et la tranche jouable déjà codée, qui sert de prototype.

---

## 1. Le pitch

> Dans la ville du futur, on mange des repas synthétisés en labo : nutritifs, pratiques, tous pareils. Personne n'a jamais vu une graine. Un beau jour, au pied d'une tour, un vieux cerisier oublié donne des fruits. Carl en goûte un ; Line trouve le noyau. Le frère et la sœur redécouvrent qu'on peut faire pousser des choses, pour rien d'autre que la beauté, le goût et le plaisir. Aide Line à faire fleurir son potager, aide Carl à faire revivre les vergers, et regarde la ville reprendre des couleurs.

En une ligne : **un jeu de jardin léger, à deux domaines, dans un futur qui a oublié qu'on pouvait faire pousser des choses.**

### Le ton
- **Léger et lumineux.** Pas de catastrophe, pas de méchant, pas de famine. Le monde ne va pas mal : il a simplement oublié quelque chose de bon.
- **Facile à suivre.** Un prétexte simple, des quêtes courtes, des personnages qu'on retient.
- **Un monde qui se colore.** La ville part de teintes crème et blanches ; chaque jardin y ajoute de la couleur. C'est le moteur visuel du jeu, et il va avec le style peint (§7).

### Ce qui est gardé de la version 2 (décision du propriétaire, 2026-12-06)
- **Les noms Line et Carl**, faciles à retenir. À eux deux, ils forment le nom de Carl Linnaeus (Linné), qui a nommé et classé le vivant : un clin d'œil qu'on n'a pas besoin de comprendre.
- **Le côté futuriste.**
- **Le simulateur comme technologie du monde du jeu** : la mise en abyme a plu, le joueur a l'impression d'utiliser un vrai outil de ce monde.
- **Le style peint au couteau.**

### Ce qui est abandonné (2026-12-06)
Le dôme, la lignée unique par culture, la brèche et le sablier, la Grande Faim, les factions, **le voyage dans le temps** (« ça s'arrête là »), l'effacement et le paradoxe.

---

## 2. Le monde

- **Une ville du futur**, belle, très minérale : verre, terrasses, tours blanches.
- **On ne cultive plus.** La nourriture est synthétisée en labo : des repas nutritifs, pratiques et tous pareils. Comme cette nourriture n'a ni graine, ni noyau, ni pépin, plus personne ne sait qu'une plante vient d'une graine.
- **La ville a gardé des arbres d'ornement** [proposition] dans ses parcs, entretenus par des robots, taillés pour la forme, sans fruits. Quelques vieux arbres oubliés ont survécu dans des coins.
- **Personne n'est contre les jardins.** On les a juste oubliés. Quand ils reviennent, les voisins sont curieux, puis conquis.

---

## 3. Le déclic [proposition, retenue comme base le 2026-12-06]

Au pied d'une tour, un **vieux cerisier** oublié donne des fruits.
1. **Carl** en goûte un : un goût qu'aucun repas de synthèse n'a jamais eu.
2. **Line** trouve le noyau dans sa main et comprend que c'est une graine, et qu'on peut en refaire un arbre.
3. Ils font pousser leurs premières plantes sur la friche au pied de la tour. Les voisins veulent goûter, puis jardiner aussi. Le jeu commence.

Le cerisier est le premier repère du jeu, celui qu'on voit sur l'écran titre.

---

## 4. Les héros

Frère et sœur [ouvert : lequel est l'aîné]. Leur apparence est fixée par le canon visuel (`canon_visuel.md`, §8, références `ref_line.jpg` et `ref_carl.jpg`). Chacun a son domaine.

| | **Line** | **Carl** |
|---|---|---|
| Domaine | **le potager, les fleurs, les plantes** | **les arbres, les fruitiers** |
| Métier au départ [proposition] | elle travaille au **labo de synthèse alimentaire**, où l'on recrée les saveurs | **agent d'entretien des parcs** de la ville, aux arbres d'ornement taillés par des robots |
| Rythme de jeu | cycles courts, des jours ou des semaines : semer, récolter, garder ses graines | cycles longs, des années : greffer, tailler, attendre les fruits |
| Caractère [proposition] | vive, précise, impatiente : elle veut voir le résultat tout de suite | chaleureux, patient : il plante pour dans vingt ans |
| Ce que le déclic change pour lui ou elle | elle découvre que ce que son labo imite existe en vrai | il découvre que ses arbres peuvent donner des fruits |

Le contraste de rythme fait la personnalité des deux, ce qui les rend faciles à retenir.

---

## 5. La technologie : le simulateur [proposition, retenue comme base le 2026-12-06]

**L'explication dans le monde du jeu.** Pour recréer des saveurs, le labo de synthèse modélise les plantes d'où elles viennent : comment elles poussent, ce qu'elles produisent. Ce logiciel de modélisation est le simulateur. Line le détourne pour faire pousser de vraies plantes en accéléré avant de les planter.

**Pourquoi c'est à peu près rationnel.** Les modèles de culture existent déjà : ils simulent la croissance d'une plante selon son espèce, le climat et le sol. Notre moteur fait littéralement ce travail (croissance des arbres, potager avec le stress hydrique selon la méthode de la FAO, arc des fleurs ; voir `docs/sources.md`).

**La mise en abyme.** L'outil qui avait remplacé les plantes sert à les faire revenir. Le joueur utilise le simulateur comme Line l'utilise : c'est une vraie machine de ce monde.

**Ce qu'il sert à faire en jeu :**
- **Tester avant de planter.** Line essaie un croisement, Carl une greffe, et ils regardent le résultat en accéléré. C'est indispensable pour Carl, dont les arbres mettent des années à pousser.
- **Lire les traits des plantes.** Chaque nouvelle variété révèle des traits (couleur des fleurs, couleur et goût des fruits, tenue à la sécheresse) qui alimentent l'arbre des gènes commun (§6.3). Le moteur porte déjà ces traits par espèce (par exemple `flower_color` et `fruit_color_ripe` du merisier, `data/species/prunus_avium.ron`).

**Frontière à tenir** [proposition] : le simulateur et le jardin réel tournent sur le même moteur. Le simulateur prédit ; le jardin réel suit les mêmes lois avec la vraie météo du jeu. Pas de tricherie.

**Rigueur** : l'interface n'affiche le nom d'un vrai gène que s'il est sourcé ; sinon, elle parle de traits (« couleur des fleurs »).

---

## 6. Les mécaniques

### 6.1 Deux domaines séparés (validé le 2026-12-06)
- **Line** : potager, fleurs, plantes. **Carl** : arbres, fruitiers.
- Chaque domaine a **sa propre planche** (son lieu, son écran) et **sa propre progression**.
- Les quêtes sont adressées à l'un ou à l'autre : « Aide Line à… », « Aide Carl à… ».

Exemples de quêtes [proposition] :
- « Aide Line à faire goûter une vraie tomate à sa collègue du labo. »
- « Aide Line à fleurir le marché du quartier. »
- « Aide Carl à faire donner des cerises au vieux cerisier l'an prochain. »
- « Aide Carl à greffer le premier pommier de son parc. »

### 6.2 D'où viennent les plantes [proposition]
- **Des noyaux et des pépins** des fruits qu'on récolte (le premier vient du vieux cerisier).
- **Des graines qu'on garde** de ses propres récoltes.
- **Des voisins et d'une grainothèque de quartier** qui grandit à mesure que la ville s'y met : échanges, cadeaux, récompenses de quêtes.
- **Des vieux arbres oubliés** de la ville, à retrouver : chacun est une variété (et une petite histoire).

### 6.3 L'arbre des gènes commun (validé le 2026-12-06)
Un seul arbre de progression (les perks), **partagé par les deux domaines** : les points viennent des deux côtés, et les perks servent des deux côtés. **Le joueur qui ne fait que le potager plafonne : pour avancer fort, il faut jouer les deux.**

Les liens entre domaines suivent la vraie biologie [proposition ; chaque lien est **[à sourcer]** avant d'être affirmé en jeu] :

| Perk | Se débloque surtout par | Sert surtout à |
|---|---|---|
| **Pollinisation** | les fleurs de Line, qui attirent les abeilles | les fruitiers de Carl : sans pollinisateurs, peu de fruits |
| **Sol vivant** (champignons associés aux racines) | les arbres de Carl | les rendements du potager de Line |
| **Haie** | les haies plantées par Carl | le potager de Line : les insectes utiles qu'elle abrite limitent les ravageurs |
| **Couleurs et goûts** | une variété trouvée d'un côté | ouvre des variétés de l'autre côté |

### 6.4 La progression
**Une parcelle, puis le quartier, puis la ville** [proposition]. Chaque étape ajoute des voisins, des quêtes, des variétés et de la couleur au décor. [ouvert : nombre d'étapes et de quartiers.]

### 6.5 Les arcs du moteur
Le moteur couvre déjà les deux domaines :

| Arc du moteur | Domaine | Exemples d'espèces déjà dans `data/species/` |
|---|---|---|
| Arbres | Carl | chêne, merisier, pommier, poirier, prunier, noyer, châtaignier, noisetier |
| Potager | Line | tomate, haricot, carotte, courge, laitue, basilic, fraisier |
| Fleurs | Line | roses (églantier, rosier gallique…) et sauges (sauge officinale, romarin, sauge sclarée…) ; voir `docs/fleurs/` |

---

## 7. Le style

Le style peint au couteau est gardé (validé). Les règles de `canon_visuel.md` §1 (style) et §8 (Line et Carl, références jointes à chaque génération) restent valables. Le canon visuel de la ville, des jardins et du vieux cerisier reste à écrire [ouvert]. La tenue de Line est à revoir avec son nouveau métier [ouvert].

---

## 8. Points ouverts

- Lequel est l'aîné.
- Le métier de Carl et celui de Line (proposés au §4).
- Le nombre d'étapes de progression (§6.4) et la fin du jeu, s'il y en a une.
- La forme de l'arbre des gènes : combien de perks, combien de points.
- Le nom de la ville.
- La place de BIOSEEED : [proposition] on peut en faire simplement l'entreprise qui fabrique le simulateur ou les repas de synthèse, sans rien de sombre ; ou l'abandonner.
- Le canon visuel de la version 3.

---

## 9. Faits réels cités, à sourcer

- Les modèles de culture simulent la croissance selon l'espèce, le climat et le sol (le moteur en est un ; la méthode FAO-56 est déjà dans `docs/sources.md`).
- Le merisier (cerisier doux) a besoin de pollinisation croisée par les insectes pour bien fructifier **[à sourcer]**.
- Les champignons associés aux racines (mycorhizes) aident la nutrition des plantes (Wang & Qiu 2006, déjà dans `docs/sources.md`, pour leur répartition ; l'effet sur les rendements du potager est **[à sourcer]**).
- Les haies abritent des insectes auxiliaires qui limitent les ravageurs **[à sourcer]**.
- Un cerisier issu d'un noyau ne reproduit pas forcément la variété de son parent **[à sourcer]** (une bonne raison de jeu pour la greffe chez Carl).

---

## Journal des décisions du propriétaire

- **Pivot vers un jeu léger (2026-12-06).** Après réflexion et des avis autour de lui, le propriétaire juge le récit de la version 2 trop pessimiste, lugubre, malaisant et alambiqué pour des joueurs occasionnels. Il garde les noms, le côté futuriste, le simulateur comme technologie du monde (la mise en abyme) et le style peint. Il demande : Line pour les fleurs, les plantes et le potager ; Carl pour les arbres et les fruitiers ; des domaines séparés (planche et progression différentes) ; un arbre des gènes (perks) commun, pour obliger à faire un peu de tout.
- **Plus de voyage dans le temps (2026-12-06)**, même en version légère : « ça s'arrête là ». Il faut seulement un léger prétexte et une explication à peu près rationnelle de la technologie.
- **Ni dôme ni lignée unique (2026-12-06)** : restes du récit sombre, rejetés pour rester léger.
- **Le monde (2026-12-06)** : une ville du futur où l'on mange des repas synthétisés en labo ; un beau jour, on redécouvre qu'on peut faire pousser des choses pour la beauté, le goût et le plaisir. Le déclic du vieux cerisier, le métier de Line au labo de synthèse (d'où vient le simulateur) et celui de Carl aux parcs ont servi de base à cette réécriture.
