# *Bloomery* (nom de travail : *Genus Loci : Seed Master*), conception du jeu (version 3, légère : le concours)

Date : 2026-12-06. Statut : direction validée par le propriétaire le 2026-12-06. Ce qui n'est pas encore tranché est marqué **[ouvert]** ; ce qui est proposé mais pas encore validé, **[proposition]**. Un fait réel que le jeu affirme porte **[à sourcer]** tant que `docs/sources.md` ne le couvre pas ; aucun texte livré ne l'affirme avant sa source.

**Rapport avec les versions précédentes :**
- **Version 3, premier jet** (le vieux cerisier au pied de la tour, les repas synthétisés en labo, la ville qui se colore) : remplacé le jour même par le concours (« je n'aime pas ce pitch »). Il reste lisible dans l'historique git, commit `f36a4fe`.
- **Version 2** (le dôme, la brèche, la Grande Faim, le voyage dans le temps, l'effacement) : **archivée** dans [`archives/seed_master_v2_recit_sombre.md`](archives/seed_master_v2_recit_sombre.md). Le propriétaire l'a jugée trop pessimiste, lugubre, malaisante et alambiquée pour des joueurs occasionnels.
- **Version 1** ([`conception.md`](conception.md), « la Mémoire du bois ») : déjà remplacée pour le récit. Ce qui reste valable : l'architecture dans `godot/` et la tranche jouable déjà codée, qui sert de prototype.

---

## 1. Le pitch

> Chaque année, la région organise son grand concours botanique, et chaque année c'est **Haute-Culture** qui gagne. Cette année, pour la première fois, notre ville s'est inscrite. Elle n'a ni le budget ni l'expérience de Haute-Culture, mais elle a développé un **simulateur** capable de prédire comment une plante va pousser. Bien utilisé, il peut faire la différence. Aide Line à présenter les plus belles fleurs et le meilleur potager, aide Carl à présenter le plus beau verger, et battez Haute-Culture.

En une ligne : **un jeu de jardin léger et compétitif, à deux domaines : le petit nouveau, armé d'un simulateur, contre le champion de la région.**

### Le ton
- **Léger et lumineux.** Pas de catastrophe ni de vrai méchant : une rivalité sportive, avec des adversaires qu'on a envie de battre mais pas de détester.
- **Facile à suivre.** Un but clair (gagner le prix), un adversaire clair (Haute-Culture), des quêtes courtes, des personnages qu'on retient.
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
- **Haute-Culture** est la ville championne : elle gagne le prix de la région chaque année.
- **Notre ville** [ouvert : son nom] est plus petite et s'inscrit pour la première fois. Elle a développé le simulateur (§5).
- Aucun lieu réel : les villes et la région sont fictives.

---

## 3. Le concours

### 3.1 Le prix de la région
- Le concours a lieu **chaque année**. Haute-Culture le gagne chaque année : elle « joue dans la cour des grands ».
- **Cette année, notre ville est inscrite** pour la première fois. C'est le point de départ du jeu.
- Le prix est remis **à une ville**, pas à une personne : le classement additionne toutes les catégories (§3.2). C'est ce qui oblige Line et Carl, et donc le joueur, à jouer les deux domaines.

### 3.2 Les catégories (principe validé le 2026-12-06 ; le détail est une [proposition])

**Principe.** Le concours compte **beaucoup de catégories, réparties sur l'année** (une épreuve par saison). Chaque plante, à chaque âge, peut concourir quelque part : c'est ce qui règle le temps long de Carl (§6.6). On ne peut pas tout présenter : **choisir où s'inscrire** est un choix stratégique, et c'est là que le simulateur sert.

Ces catégories sont un choix de conception, pas une description des vrais concours horticoles. Si le jeu affirme comment de vrais jurys notent, c'est **[à sourcer]**.

#### Le calendrier [proposition]

| Saison | Line | Carl |
|---|---|---|
| **Printemps** | fleurs printanières, plus beaux jeunes plants | floraison du verger, meilleure greffe |
| **Été** | potager (tomates, courges…), roses, sauges | fruits d'été (cerises, groseilles) |
| **Automne** | grosses courges, graines gardées | fruits d'automne (pommes, poires, noix), couleurs d'automne |
| **Hiver** | [ouvert] | silhouette d'hiver : l'architecture de l'arbre nu, après la taille |

#### Les catégories de Carl, en détail (demandé par le propriétaire le 2026-12-06)

**Par âge de l'arbre** (Carl peut gagner dès la première édition) :
- **Jeune arbre** : vigueur et qualité de formation d'un arbre jeune.
- **Arbre mature** : un arbre en pleine production.
- **Arbre remarquable** : un vieil arbre retrouvé et soigné ; la catégorie de prestige.

Les âges qui délimitent ces classes sont à fixer et **[à sourcer]** par espèce (âge de mise à fruit, maturité).

**Meilleure greffe(s)** : la réussite d'une greffe, et pourquoi pas l'arbre qui porte plusieurs variétés greffées (pratique réelle **[à sourcer]**).

**Verger**, jugé sur une fiche qui détaille l'arbre :

| Partie de la fiche | Ce que le jury regarde | Ce que le moteur porte déjà |
|---|---|---|
| **Espèce et variété** | ce qui est présenté ; une variété rare ou nouvelle compte | l'espèce (`data/species/`) ; les variétés viendront avec le génome et le croisement (jalon M6) |
| **Floraison** | originalité (couleur), quantité, durée, précocité | couleur des fleurs (`flower_color`), phénologie de la floraison (`phenology.rs`, `floral.rs`) |
| **Port de l'arbre** | la forme de conduite : plein vent, gobelet, palissage (espalier, cordon…), etc. | la taille existe (`pruning.rs`), **pas les formes de conduite** : à coder |
| **Fruits** | voir la liste ci-dessous : c'est le terrain de jeu | calibre (`fruit_diameter`), nouaison (`fruit_set`), maturation (`fruit_ripening_days`), tenue sur l'arbre (`fruit_persistence_days`), couleurs (`fruit_color_unripe`, `fruit_color_ripe`), type (`fruit_kind`), grappes (`fruit_cluster_cm`) |

**Les fruits, le terrain de jeu** [proposition] : des prix courts et drôles, à côté de la note de verger, tous lus dans les traits du moteur :
- le plus gros fruit, et le plus petit ;
- la couleur la plus inattendue ;
- le premier fruit mûr de la région, et le plus tardif ;
- le fruit qui tient le plus longtemps sur l'arbre ;
- la récolte la plus abondante ;
- la plus belle grappe ;
- le panier le plus varié cueilli sur **un seul arbre** (multi-greffe).

Le goût n'est pas un critère tant que le moteur n'a pas de trait qui le porte [ouvert : pas de trait moteur aujourd'hui].

#### Les catégories de Line [proposition]
- **Beauté florale** : couleur, forme, abondance des fleurs, floraison au bon moment (`flower_color`, `floral.rs`).
- **Potager** : taille, aspect, rendement des légumes (arc potager, FAO-56).
- **Jeunes plants**, **graines gardées**, **plus grosse courge**.
- Le détail des fiches de Line, sur le modèle de celle du verger, reste à écrire [ouvert].

#### Les prix à côté [proposition]
- **Originalité** (Line et Carl) : une variété nouvelle, obtenue par croisement et sélection. Arrive avec le jalon M6 de `docs/roadmap.md`, non codé.
- **Prix du public** : les visiteurs votent ; la beauté et l'originalité y comptent plus que la perfection, un bon terrain face à la symétrie de Haute-Culture.
- **Thème de l'année** : une catégorie qui change à chaque édition (« le bleu », « le plus petit fruit »…). Haute-Culture n'y a pas d'avance.

#### Le classement [proposition]
- Chaque catégorie rapporte des points à la ville ; le classement régional fait la somme sur l'année.
- Chaque médaille rapporte aussi des points dans l'arbre des gènes commun (§6.3).
- Haute-Culture est forte dans les catégories classiques, où l'expérience compte (verger, roses), et plus fragile dans les nouvelles (jeune arbre, originalité, thème de l'année). Battre Haute-Culture, c'est finir devant elle au total, pas gagner chaque catégorie.
- [ouvert] Le nombre d'inscriptions par édition, et le nombre total de catégories : affaire d'équilibrage.

### 3.2 bis La tranche jouable (codée le 2026-12-06)

Une première édition jouable, pour savoir si la boucle du concours est amusante avant de construire le reste. Menu principal → **Concours**.

- **Le lieu et la date** : une édition de printemps et d'été dans **les Prés**, le climat actuel du moteur. Clairsève contre Haute-Culture.
- **Trois épreuves**, définies dans `godot/data/concours/edition_ete.json`, sans code propre à une espèce :

| Épreuve | Héros | Ce que le joueur choisit | Jour du jury (réglage de jeu) |
|---|---|---|---|
| Beauté florale : les sauges | Line | l'espèce de sauge (dix candidates, plantes de 3 ans) | 21 mai |
| Potager : les tomates | Line | la date de semis, arroser chaque semaine, pailler | 8 septembre |
| Floraison du verger | Carl | l'arbre adulte (merisier, prunier, poirier, pommier de 12 ans) | 26 avril |

- **Le jury** (`godot/scripts/concours/contest_jury.gd`) fait pousser chaque entrée avec le moteur jusqu'au jour du jury, puis la note à partir de ce que le moteur calcule : la floraison visible et la vigueur pour les fleurs et le verger, le volume des fruits mûrs pour le potager. La meilleure entrée de chaque épreuve reçoit 100, l'autre une note en proportion. Le total départage les villes.
- **Haute-Culture** présente des choix « d'expérience », fixés dans le fichier de l'édition, sans simulateur. Elle est notée par le même jury, avec la même météo.
- **Le simulateur** fait pousser l'entrée du joueur sous huit autres tirages de météo et résume ce qu'il voit (« en pleine fleur 5 fois sur 8 le jour du jury »). Il ne connaît pas la météo de l'année. C'est possible grâce à une **graine de météo séparée** de celle de la plante, ajoutée au moteur (`Simulation::reseed_weather`) : la même plante, une autre météo.
- **L'équilibre mesuré** (30 années de météo) : avec les choix par défaut, Clairsève ne gagne jamais ; avec de bons choix tirés du simulateur, elle gagne 24 années sur 30. Battable avec du talent, pas d'office.
- **Tout est réglage de jeu** : les jours du jury, les âges, les pondérations du jury, l'arrosage hebdomadaire (15 mm), le seuil de maturité (0,9) et les choix de Haute-Culture sont des constantes de conception, pas des faits botaniques.
- **Limites connues** : la graine de météo séparée n'est pas sauvegardée (une partie de concours ne se sauvegarde pas encore) ; les roses ne donnent pas encore de fleurs à 3 ans dans le moteur, d'où les sauges ; pas encore de vue 3D des entrées dans l'écran du concours.

### 3.2 ter Un concours se prépare en quatre phases (décision du propriétaire, 2026-12-06)

La tranche jouable (§3.2 bis) est « trop peu pour être amusante » : on y choisit une seule entrée, puis on attend le verdict. Un vrai concours se prépare en quatre phases (détail des phases : [proposition]) :

1. **Choisir ses plantes pour chaque catégorie.** On engage **plusieurs plantes** par catégorie (plusieurs sauges, plusieurs pieds de tomates, plusieurs arbres), dans la limite de la place disponible (planches, pots, arbres du verger) [ouvert : combien].
2. **Préparer.** Comme aujourd'hui avec la date du premier semis : date de semis, sol, paillage, tuteurage ; pour Carl, le choix des arbres et une première taille.
3. **Cultiver avec le simulateur.** Le temps avance semaine après semaine jusqu'au jour du jury. On s'occupe des plantes : arroser, pailler, tailler, récolter au bon moment, et réagir à la météo (sécheresse, gel tardif). Le temps de Line et de Carl est compté chaque semaine [proposition] : on ne peut pas tout faire, il faut choisir. À tout moment, le simulateur peut projeter une plante jusqu'au jour du jury, sous plusieurs météos possibles.
4. **Le jour du concours.** Pour chaque catégorie, on choisit **une plante parmi toutes celles qu'on a fait pousser**, puis le jury note.

Pourquoi plusieurs plantes par catégorie : deux plantes de la même espèce ne poussent pas pareil (variation individuelle, puis génétique quand le croisement existera). Les cultiver toutes et garder la meilleure, c'est le cœur du travail de sélectionneur.

**Ce qui manque au moteur ou au jeu pour ces phases :**
- **une planche à plusieurs plantes** dans la vue 3D : aujourd'hui, la scène montre une plante ou une planche de potager à la fois ;
- **une variation individuelle plus marquée** entre plantes d'une même espèce : aujourd'hui, la graine de la plante change surtout la phase juvénile ; le génome individuel avec héritabilité arrive au jalon M6 (`docs/roadmap.md`) ;
- **des actions de protection** (voile contre le gel tardif, par exemple) : absentes du moteur ;
- **un calendrier hebdomadaire** et un budget de temps.

**Codé (2026-12-09) : les concours joués avec les plantes de l'atelier.** L'édition d'été (`partie.json`, `concours`) se joue dans l'atelier, avec ses trois catégories : Floraison du verger (Carl, 26 avril), Beauté florale : les sauges (Line, 21 mai), Potager : les tomates (Line, 8 septembre). Elle revient chaque année.
- **1. S'inscrire** : à la Gare (carte de Clairsève), une fiche par catégorie sur le tableau ; on inscrit jusqu'à 3 plantes vivantes d'une espèce admise, jusqu'à la veille du jury.
- **2 et 3. Préparer et cultiver** : ce sont les semaines de l'atelier. Au simulateur, une plante inscrite se projette jusqu'au jour de son jury d'un clic (« Jusqu'au jury »).
- **4. Le jour du jury** : la semaine avance jour par jour ; le jour exact du jury, le jury (`ContestJury.measure`, le même que la tranche de §3.2 bis) relève l'état de chaque plante inscrite. Le bilan l'annonce, puis une fenêtre fait choisir la plante présentée, d'après ce que le jury a relevé (« en pleine fleur », « encore en boutons »…). La meilleure entrée reçoit 100, l'autre en proportion ; à égalité, Clairsève passe devant. Première place : 20 crédits, +2 réputation et une réussite « une médaille au concours » dans l'arbre des gènes ; deuxième : 5 crédits, +1. Sans plante inscrite, Haute-Culture l'emporte sans choix à faire.
- **Haute-Culture** pousse sous **la même météo** que la partie (même graine, même calendrier, `reseed_weather_at` ; contrôle de l'auto-test : même température au dixième de degré le jour du jury). Comme Clairsève, elle cultive trois plantes par catégorie, aux valeurs génétiques tirées comme une graine de la grainothèque, et présente la meilleure ; ses sauges ont 3 ans, ses arbres 12, ses tomates sont semées le 20 avril et arrosées.
- **Équilibre mesuré** (12 années de météo, en jouant par défaut : tout le verger inscrit, une sauge et des tomates semées au début, la meilleure plante présentée) : Clairsève gagne l'édition 3 fois sur 12 et obtient au moins une médaille 9 fois sur 12. La première édition se perd donc le plus souvent au total, avec une médaille possible, comme le veut le récit. Tout est réglage de jeu : jours, âges, graines, récompenses, pondérations du jury.
- **Les éditions d'automne et de printemps (codées le même jour)**, ouvertes au deuxième labo comme au récit (acte II) :
  - **Automne, Sablerive** : Fruits d'automne, poires et pommes (Carl, 20 septembre ; nouveau relevé du jury `fruits` : les fruits visibles, comptés quand ils sont mûrs, d'après la maturité que le moteur expose désormais à Godot, `get_fruit_ripeness`) ; Potager d'automne, les courges (Line, 28 septembre).
  - **Printemps, Montcimes** : Jeune arbre (Carl, 1er mai ; arbres de 6 ans au plus, `age_max`, jugés sur la hauteur, la couronne et les réserves) ; Floraison de printemps, les fraisiers (Line, 26 mai).
  - Une édition ouverte après son jury de l'année montre directement celle de l'an prochain. Le tableau de la Gare montre les quatre catégories les plus proches : choix à faire, puis inscriptions ouvertes, puis résultats récents.
  - **Équilibre mesuré** (12 années de météo, au deuxième labo, une courge, un fraisier et un prunier plantés au début) : fruits d'automne 9 premières places sur 12 (le poirier de Haute-Culture n'a souvent pas encore mûri le 20 septembre : au simulateur de le prévoir) ; courges 2 sur 12 ; fraisiers 9 sur 24 ; jeune arbre 2 sur 24. L'acte II est celui où Clairsève peut battre Haute-Culture dans plusieurs catégories, comme au récit.
  - **Défaut du moteur trouvé et corrigé** en réglant les courges : le paillage gelait le sol (−8 °C en juillet), parce qu'il n'amortissait que le terme qui réchauffe le sol dans la récurrence de température (`soil_extra.rs`). Il amortit désormais les deux termes : la moyenne suit l'air, seule l'oscillation diminue. Test `p2_mulch_damps_the_soil_temperature_without_freezing_it` ; sans paillage, le calcul est identique. Le geste « Pailler » de l'atelier en profite (avant, il empêchait la planche de lever).
- **Les cartes (codées le 2026-12-10), à la place des catégories et des thèmes.** Chaque édition est un seul concours. Ève Aluation y tire chaque année une **carte Famille** (quelles plantes concourent) et une **carte Critère** (ce que le jury mesure), d'après la météo de la partie, l'année et l'édition : le même tirage à chaque chargement (`partie.json`, `concours.cartes` ; `AtelierState.draw_cards`, `resolve_cat`).
  - **Familles** : les fruitiers, les sauges (romarin compris), les rosiers, les petits fruits, le potager, les arbres (feuillus et résineux), toutes les plantes. Elles suivent les catégories de la grainothèque ou le genre.
  - **Critères** : la plus fleurie ; fleurs bleues, blanches, roses, jaunes ; la plus chargée en fruits mûrs ; les plus gros légumes ; le plus beau panier ; la plus haute ; la plus large ; le plus gros tronc (10 ans au plus) ; la plus symétrique. Tous se lisent dans le moteur (`ContestJury.judge`) ; la symétrie est une mesure ajoutée au moteur (`crown_symmetry` : 1 moins le coefficient de variation de la portée de la couronne sur 8 secteurs, mesure de jeu).
  - **Une famille retire les critères qu'elle ne peut pas remplir** (les sauges ne concourent pas aux plus gros légumes ; le potager ni aux fleurs ni à la taille). **Le lieu retire les cartes impossibles à sa date** (Montcimes, 12 mars : ni fruitiers, ni rosiers, ni petits fruits, ni potager, ni fruits, ni fleurs blanches ou roses) et quelques paires (les fruitiers ne fleurissent plus le 22 juin). Exclusions tirées des floraisons et maturités mesurées dans le moteur ; ce sont des données, pas du code.
  - **Haute-Culture** cultive les espèces de la famille tirée (deux graines chacune) et présente la meilleure. Quand la symétrie est tirée, elle réduit la couronne de ses arbres au cœur de l'hiver de l'année du jury (une réduction de couronne le dernier hiver rend la couronne plus régulière : test `tests/symmetry.rs`, mesuré sur cerisier, poirier, chêne ; répétée chaque hiver, elle l'abîme). Carl a la même taille : « Équilibrer ».
  - **À l'écran** : des cartes en papier ivoire au cadre doré, une illustration peinte par carte (`art/cartes/<id>`, 19 cartes et le dos ; le jeu écrit le titre). La première visite d'une arène retourne les deux cartes tirées, puis montre le paquet du lieu, les cartes retirées estompées.
- **Les arènes (codées le 2026-12-10), à la place de la Gare.** Pour attirer du monde en ville, Paul Itique a ouvert l'**Arène des Prés**, aux portes de Clairsève (Édition d'été) ; l'**Arène de Sablerive** et l'**Arène de Montcimes** sont au bout des routes du Sud et de la montagne, sur les bords de la carte (Éditions d'automne et d'hiver, au deuxième labo). On s'y inscrit directement ; le jury s'y tient. La carte de Clairsève est repeinte avec les trois arènes (la gare et le tramway retirés).
- **Les concours du récit (codés le 2026-12-20)**. Chaque édition a de nouveau plusieurs catégories : les catégories fixes du récit, plus la catégorie tirée aux cartes. Détail dans `docs/jeu/recit.md` §8.
  - **Les éditions ont leurs années** : la Fête des semis l'an 1 (sans Haute-Culture), l'Édition d'été les ans 1 et 2, la Grande Finale l'an 3, les saisons libres ensuite. Clés `an`, `an_min`, `sauf_an` de `partie.json`.
  - **Montcimes passe au printemps** : son jury tombe en mai, après le gel tardif. Son paquet est recalculé d'après les floraisons mesurées dans le moteur au 15 mai.
  - **Les graines gardées concourent** : la catégorie n'admet que les plantes nées de graines gardées dans l'atelier.
  - **La meilleure greffe est remplacée** par « la plus belle couronne » (la symétrie) : le jeu ne greffe pas.
  - **La Finale** reprend toutes les catégories fixes et le thème de l'année. Elle donne un classement total et le prix du public (`finale_result()`).
  - **Le choix D** pondère la note de Clairsève au jury, par la justesse ou l'originalité.
  - **Les saisons libres** : le terrain tourne, sans changer de climat ; Haute-Culture progresse ; il y a des défis de saison.
  - **La Nouvelle saison+** garde l'herbier et les médailles.
  - Réglages notés dans `docs/sources.md`.
- **Écarts et limites** : la meilleure greffe n'a pas de mécanique (remplacée, voir ci-dessus) ; la planche de la Gare n'est pas peinte (le tableau des demandes la remplace) ; la tranche du menu principal (« Concours ») reste en place, inchangée.
- Auto-test : 21 contrôles `concours:` de plus (inscription, désinscription, espèce refusée, même météo, jury au jour exact, choix, notes, médaille, sans inscription, total, sauvegarde, retour l'année suivante, fiches de la Gare).

### 3.3 Haute-Culture, la rivale [proposition]
- Une ville riche et expérimentée, avec des équipes rodées et des jardins impeccables.
- **Son style** : tout symétrique, tout parfait, très classique. Face à elle, Line et Carl ont un style plus libre et plus inventif.
- **Ses champions** : un duo un peu crâneur, mais sympathique et fair-play. On a envie de les battre, pas de les détester.
- **Ce qui leur manque** : le simulateur. Ils comptent sur l'expérience ; nous, sur la prédiction.

---

## 4. Les héros

Frère et sœur (proposé au §7 bis : Carl l'aîné, Line la cadette). Leur apparence est fixée par le canon visuel (`canon_visuel.md`, §8, références `ref_line.jpg` et `ref_carl.jpg`). Ils représentent notre ville au concours, chacun dans son domaine.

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

**Pourquoi c'est à peu près rationnel.** Les modèles de culture existent déjà : ils simulent la croissance d'une plante selon son espèce, le climat et le sol. Notre moteur fait ce travail (croissance des arbres, potager avec le stress hydrique selon la méthode de la FAO, arc des fleurs ; voir `docs/sources.md`).

**Pourquoi c'est un avantage au concours, « si c'est bien utilisé » :**
- **Tomber juste le jour du jury.** Une floraison trop tôt ou trop tard ne vaut rien le jour du concours. Le simulateur prédit la date de floraison selon l'espèce et la météo ; le moteur calcule déjà la phénologie de la floraison (`floral.rs`).
- **Tester avant de planter.** Essayer un semis, une taille, une greffe, puis regarder le résultat en accéléré, au lieu de le découvrir une saison trop tard. C'est indispensable pour Carl.
- **Viser l'originalité.** Prédire ce que donnera un croisement avant de le faire (quand le jalon M6 sera codé).

**Frontière à tenir** : le simulateur et le jardin réel tournent sur le même moteur. Le simulateur prédit ; le jardin réel suit les mêmes lois, mais avec la vraie météo du jeu, qui peut surprendre. **C'est ce qui donne du sens à « bien utilisé »** : le simulateur ne gagne pas à la place du joueur. Il donne une prévision, et le joueur doit savoir la lire, prendre de la marge et réagir quand la saison ne suit pas.

**La mise en abyme.** Le joueur se sert du simulateur comme Line et Carl s'en servent. [proposition] Le joueur pourrait même *être* l'opérateur du simulateur de la ville, celui qui conseille Line et Carl, d'où le « Aide Line à… » et le titre *Seed Master*.

**Rigueur** : l'interface n'affiche le nom d'un vrai gène que s'il est sourcé ; sinon, elle parle de traits (« couleur des fleurs »).

### 5.1 Le décor du simulateur (demande du propriétaire, 2026-12-06)

**Aujourd'hui** : l'arbre pousse sur un bloc de sol en coupe, devant un fond en dégradé (`godot/scripts/backdrop.gd`, teinté selon la saison). C'est un îlot dans le vide.

**Ce qui est demandé** : un arrière-plan qui dépend de **la région, de la saison et de la catégorie**.

Proposition :
- **La région** donne le paysage du fond : la plaine et ses champs, les collines sèches du Sud, les pentes et les sommets de la Montagne.
- **La saison** change la lumière, la végétation du fond et le sol : neige, feuilles mortes, herbe sèche. Le fond en dégradé suit déjà la saison ; le décor le fera aussi.
- **La catégorie** donne le premier plan et le lieu : le verger et ses rangs pour « verger », les planches pour « potager », un coin de parc ou une place de la ville pour « arbre remarquable », le stand du concours le jour du jury.
- **La coupe du sol** reste disponible comme vue pédagogique (racines, horizons), mais n'est plus le cadre par défaut [proposition].
- **Le style** : des fonds peints au couteau, sans texte, dans le style des planches (règles de `canon_visuel.md` §1). Le jeu sait déjà afficher un fond peint plein écran à partir d'une image (`godot/scripts/painted_backdrop.gd`, utilisé par l'écran titre).
- **Le volume** : trois régions × quatre saisons donnent douze fonds de paysage, plus quelques premiers plans par catégorie. C'est faisable, et compatible avec la machine cible (Radeon HD 7950), puisque ce sont des images.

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
- « Aide Carl à greffer une variété que Haute-Culture n'a pas. »

### 6.2 D'où viennent les plantes [proposition]
- **Des graines qu'on garde** de ses propres récoltes.
- **Des échanges** avec les jardiniers de la ville, et des récompenses de quêtes et de concours.
- **Des vieux arbres de la ville**, à retrouver et à greffer : chacun est une variété.
- **Des croisements** (originalité), quand le jalon M6 sera codé.

### 6.3 L'arbre des gènes commun (validé le 2026-12-06)
Un seul arbre de progression (les perks), **partagé par les deux domaines** : les points viennent des deux côtés, et les perks servent des deux côtés. **Le joueur qui ne fait que le potager plafonne : pour battre Haute-Culture, il faut jouer les deux.**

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
3. **Face à Haute-Culture** : la finale contre le champion.
4. [ouvert] Un prix au-dessus du régional, si le jeu veut une suite ou une fin.

### 6.5 Choisir sa région (idée du propriétaire, 2026-12-06 ; détail [proposition])

**Le principe.** Au début de la partie, le joueur choisit **la région** où se tient le concours. Le climat de la région rend certaines plantes faciles et d'autres difficiles : c'est un avantage ou un inconvénient à sélectionner telle plante plutôt qu'une autre, et c'est aussi **le réglage de la difficulté**. Haute-Culture est la championne de la région choisie, quelle qu'elle soit.

**Trois régions, simples à comprendre** (décision du propriétaire, 2026-12-06). Des types de climat, pas des lieux réels ; les noms sont provisoires [proposition] :

| Région | Difficulté | Climat | Avantagées | Difficile | 
|---|---|---|---|---|
| **La Plaine** (tempérée) | facile | le climat actuel du moteur, doux et arrosé | presque tout : le mode découverte | peu de contraintes |
| **Le Sud** (sec) | moyenne | étés secs et chauds, hivers doux | les plantes qui tiennent la sécheresse (sauges, romarin) | l'arrosage ; certains fruitiers peuvent manquer de froid en hiver |
| **La Montagne** | difficile | saison courte, hiver froid, neige, vent | les résineux, les petits fruits | le potager doit être rapide ; gelées tardives sur les floraisons précoces ; la neige casse les branches |

Chaque effet de cette table est **[à sourcer]** avant d'être affirmé en jeu.

**Pourquoi c'est rationnel.** Les espèces du moteur portent déjà les traits qui feront la différence entre régions :
- le **besoin en froid** de l'hiver avant de débourrer (`chilling_requirement_days`, par exemple chez le merisier et l'épicéa) ;
- la **tolérance au gel tardif** des jeunes pousses (`tolerances.frost_c`) ;
- la **tolérance à la sécheresse** (`tolerances.drought`) ;
- la phénologie, qui suit la température.

Le joueur qui choisit des plantes adaptées à sa région part avec un avantage, et le simulateur aide à le voir avant de planter.

**Ce qui manque au moteur :**
- **Un seul climat existe aujourd'hui** (`crates/dendro-core/src/climate.rs` : tempéré océanique, d'après une station réelle qu'on ne nomme pas en jeu). Le climat est entièrement paramétré (latitude, normales de température, pluie, vent, printemps froids) : chaque région sera un nouveau jeu de paramètres, **sourcé** sur des normales climatiques réelles.
- **La résistance au froid de l'hiver n'est pas modélisée** (seul le gel tardif l'est ; voir le commentaire de `data/species/picea_abies.ron`). Il la faut pour la Montagne.
- Les espèces de climat froid ou sec sont peu nombreuses dans `data/species/` ; il en faudra d'autres, sourcées, pour que chaque région ait ses bonnes plantes.

**La région change le décor du simulateur** (§5.1). [ouvert] Change-t-elle aussi la ville rivale (une Haute-Culture de montagne, une Haute-Culture du Sud) ?

### 6.6 Le temps long de Carl (résolu par les catégories, 2026-12-06)
Un arbre fruitier ne passe pas du semis aux fruits jugés en une seule année **[à sourcer : délai de mise à fruit selon l'espèce et le mode de multiplication]**. Les **catégories par âge** (§3.2) règlent le problème : la première année, Carl concourt en « jeune arbre » et en « meilleure greffe » ; ses arbres montent ensuite vers « arbre mature » au fil des éditions, et de vieux arbres retrouvés peuvent viser « arbre remarquable » tout de suite. Le jeu couvre donc **plusieurs éditions** du concours [proposition].

### 6.7 Les arcs du moteur
Le moteur couvre déjà les deux domaines :

| Arc du moteur | Domaine | Exemples d'espèces déjà dans `data/species/` |
|---|---|---|
| Arbres | Carl | chêne, merisier, pommier, poirier, prunier, noyer, châtaignier, noisetier |
| Potager | Line | tomate, haricot, carotte, courge, laitue, basilic, fraisier |
| Fleurs | Line | roses (églantier, rosier gallique…) et sauges (sauge officinale, romarin, sauge sclarée…) ; voir `docs/fleurs/` |

### 6.8 Les formes de conduite (demande du propriétaire, 2026-12-06)

**Juste des exemples, et un vrai enjeu éducatif.** Le jeu montre quelques formes classiques de conduite des fruitiers, chacune avec un **schéma** clair pour le joueur. Les schémas s'inspireront d'un livre de photos du propriétaire. Ils seront **redessinés**, pas copiés : le style des schémas est le nôtre, les photos ne servent que de référence.

Exemples de formes [proposition ; les formes décrites par espèce sont maintenant sourcées dans *La taille des arbres fruitiers*, Ulmer, sommaire : `docs/sources.md`, « Taille des fruitiers et porte-greffes » ; les descriptions du tableau restent **[à sourcer]** forme par forme] :

| Famille | Exemples | Ce qui la caractérise |
|---|---|---|
| **Formes libres, en volume** | plein vent (haute tige), demi-tige, basse tige | un tronc nu plus ou moins haut, puis une couronne libre |
| **Formes en volume taillées** | gobelet ; axe central (fuseau) | gobelet : pas d'axe central, quelques charpentières obliques autour d'un centre ouvert ; axe : un axe central dominant |
| **Formes palissées, à plat** | palmette, éventail, cordon, U | toutes les branches dans un seul plan, contre un mur ou un fil ; cordon : bras horizontaux ; U : deux bras verticaux |

**Reconnaître la forme automatiquement** [proposition, à valider]. Le moteur connaît toute l'architecture de l'arbre : on peut mesurer quelques grandeurs et en déduire la forme par des règles simples, comme le ferait un jardinier qui regarde l'arbre.
- **Hauteur du tronc nu** : le moteur la mesure déjà (`BoleMetrics.clear_bole_m`, `crates/dendro-core/src/pruning.rs`). Elle sépare plein vent, demi-tige et basse tige.
- **Axe central ou centre ouvert** : un axe qui domine jusqu'en haut, ou au contraire des charpentières qui partent du même niveau et laissent le centre vide (gobelet).
- **Nombre et angle des charpentières** : obliques (gobelet), horizontales (cordon), verticales (U).
- **Planéité** : si toutes les branches tiennent dans un plan mince, l'arbre est palissé. Une analyse en composantes principales des points de l'architecture le dit directement (la troisième dimension est presque nulle).
- **Régularité et symétrie** : ce n'est pas une forme mais une note de jury, qui sert aussi à décrire le style de Haute-Culture.

Ce qui ne correspond à aucune forme est une **forme libre**, qui reste jugée sur sa beauté.

**Comment le valider** : faire pousser, par des tailles scriptées, un arbre de chaque forme, et vérifier que le classement les reconnaît, avec un test automatique comme ceux du moteur.

**Ce qui manque au moteur** : la taille existe (coupes, journal, cicatrisation, `pruning.rs`), mais pas le **palissage**, c'est-à-dire attacher et courber les branches. Il faut le coder pour les formes à plat.

### 6.9 La structure du jeu : le récit, la carte, le concours (décision du propriétaire, 2026-12-06)

- **Le mode récit** est le jeu complet. **Le concours n'en est qu'une composante**, qui revient à chaque édition.
- **Hors concours**, la mécanique de jeu est celle du sélectionneur : **croisements, études et modifications génétiques** des plantes (la partie « laboratoire » ; le croisement est le jalon M6 de `docs/roadmap.md`). Les modifications génétiques restent à cadrer [ouvert] : ce qu'elles permettent, et comment le jeu les explique sans affirmer de fait non sourcé.
- **Une carte** de Clairsève permet d'aller **de planche en planche** pour gérer le jeu, à la manière de *Bladesong* (référence du propriétaire). Planches possibles [proposition] : les serres sur les toits (Line), le verger et les parcs (Carl), l'atelier des serres (le simulateur et le laboratoire), la grainothèque, le terrain du concours.
- **Les concours restent jouables seuls** (mode « Concours » du menu principal, comme aujourd'hui) : une édition jouable sans le récit, avec un stock de départ.

### 6.10 La boucle de jeu, sur la structure de *Bladesong* (référence du propriétaire, 2026-12-06)

Le propriétaire a montré la structure de *Bladesong* : autour de la forge, cœur du jeu, gravitent d'autres planches, enjeux et mécaniques. On en reprend **la structure**, pas l'apparence : notre jeu reste lumineux, peint au couteau, futuriste.

| Dans *Bladesong* | Chez nous [proposition] |
|---|---|
| **La forge** (en 3D) : le cœur, où l'on fabrique l'épée | **Le simulateur** (la scène 3D du moteur) : on y fait pousser, on taille, on projette jusqu'au jour du jury |
| **Le hall de l'atelier** : une scène peinte fixe, avec des points cliquables (forge, jardin) | **L'atelier des serres** : scène peinte avec des points cliquables vers le simulateur, les serres de Line, le verger de Carl, le laboratoire |
| **La barre d'icônes en bas** : forge, coffre, arbre de compétences, factions, marchands, sortie | **Simulateur, grainothèque** (graines, plants, récoltes), **arbre des gènes** (les perks communs, §6.3), **réputation** (le jury, les villes, Haute-Culture), **échanges** (grainetiers, voisins), **sortir** vers la carte |
| **Les ressources en haut**, dont des points d'action par jour (« 2/8 ») | crédits, graines, et **le temps de Line et de Carl par semaine** (§3.2 ter) |
| **Les commandes des clients** : des exigences (longueur, poids, tranchant) contre de l'expérience et de l'argent | **Les demandes des habitants** (« Aide Line à… ») : des exigences sur des traits que le moteur calcule (une couleur de fleur, une floraison à une date, un calibre de fruit), contre des points de gènes et de la réputation |
| **« Finir la journée »**, puis le bilan (gains, entretien) | **« Finir la semaine »** : le moteur avance de sept jours, puis le bilan (récoltes, météo, plantes qui ont souffert) |
| **La carte de la ville**, parchemin avec des lieux | **La carte de Clairsève**, dans notre style, avec ses lieux : serres, verger, grainothèque, marché, terrain du concours |
| **Un lieu** : scène peinte, texte, portrait, choix de dialogue | Même chose ; le jeu a déjà ce lecteur, hérité du récit de la v2 : `godot/scripts/story/story_scene.gd`, `poi_layer.gd` (points cliquables), `dialogue_box.gd` et `portrait.gd` (répliques, choix), `passage_controller.gd` (passage du décor peint au simulateur 3D, avec des objectifs) |
| **Les quêtes et le journal** | les quêtes du récit, et le calendrier des concours |

**Le concours** s'insère dans cette boucle comme un grand événement du calendrier : inscription, préparation, semaines de culture, jour du jury (§3.2 ter). Il reste jouable seul depuis le menu (§6.9).

### 6.11 L'atelier et la semaine (squelette codé le 2026-12-06)

Menu principal → **Atelier**. Ce qui est jouable :
- **L'atelier des serres**, scène peinte (`godot/art/atelier/atelier_serres.jpg`) avec des points cliquables (`PoiLayer`, hérité du récit) : les serres de Line, la grainothèque, le simulateur, le verger de Carl, le laboratoire (§6.12).
- **La barre du haut** : la semaine et la date, le temps de Line et de Carl (6 unités chacun par semaine, réglage de jeu), les crédits et la réputation, « Finir la semaine ».
- **La barre du bas** : Simulateur, Grainothèque, Demandes, Journal. Arbre des gènes, Réputation, Échanges et Carte sont **à venir** (affichés, inactifs).
- **Les serres de Line** : semer une planche de potager (le jour même) ou planter une vivace de pépinière (une sauge d'un an), arroser, pailler, récolter (les fruits mûrs rapportent des crédits et des graines), arracher. **Le verger de Carl** : planter un fruitier de pépinière (3 ans), tailler (éclaircir la couronne), arracher. Chaque action coûte du temps.
- **« Finir la semaine »** : le moteur avance de 7 jours pour toutes les plantes, puis le bilan, lu dans le moteur (levée, floraison, défloraison, fruits mûrs, gel, branches perdues, mort) et les demandes accomplies.
- **Les demandes** (`godot/data/atelier/partie.json`) : une sauge en fleur avant le 1er juin, un arbre du verger en fleur avant le 10 mai, une tomate mûre avant le 15 août.
- **Le simulateur** projette une plante réelle, avec tout son passé, sous 8 météos futures possibles ; **« Voir en 3D »** ouvre une copie de la plante dans la scène 3D, et le menu de la pause ramène à l'atelier ; rien de ce qu'on fait en 3D ne revient dans la partie.
- **La sauvegarde** : `user://atelier.json`, la configuration et le journal des actions ; la partie est reconstruite en rejouant ce journal (vérifié par l'auto-test).

**Les planches (2026-12-06, retour du propriétaire : « des planches pour un peu tout plutôt que des modales vertes »).** On va de planche peinte en planche peinte : l'atelier, **les serres de Line** (six planches de culture), **le verger de Carl** (cinq places), **la grainothèque**. Dans les serres et le verger, chaque emplacement est cliquable et porte un repère (icône de l'état, nom de la plante) ; un **panneau latéral**, avec le **portrait** de Line ou de Carl, montre la plante choisie (hauteur, floraison, fruits mûrs, réserves) et ses actions, ou propose de semer sur un emplacement libre. Les valeurs portent des **icônes** (temps, crédits, réputation, semaine, température, actions, fleur, fruit, gel, vigueur). Le simulateur, les demandes, le journal et le bilan restent des fenêtres. Les portraits viennent des références du canon visuel (`ref_line.jpg`, `ref_carl.jpg`), recadrés au visage.

**Les vraies plantes sur la peinture (2026-12-06, « résous ces problèmes »).**
- Les planches des serres et du verger sont peintes **vides** (terre nue, bacs vides). Chaque plante réelle est **dessinée par le moteur** (`scripts/atelier/plant_vignette.gd` : bois, feuilles, fleurs, ou la planche de potager par `GardenView`), hors de la scène 3D, puis posée à sa place sur la peinture, au pied de son emplacement et à l'échelle de sa hauteur, avec un léger fondu peint. Ce qu'on voit est l'état réel : une planche vide est vide, une laitue est une laitue, un jeune prunier est petit.
- **La grainothèque** a ses points cliquables : les bocaux et tiroirs (graines), les pots (plants de pépinière) ; une graine choisie montre sa fiche et « Aller semer » mène au premier emplacement libre.
- **Le simulateur, les demandes, le journal et le bilan** ont chacun leur planche : l'écran de verre du simulateur montre la plante aujourd'hui et son avenir « médian » (la projection du milieu des huit) ; les demandes sont des notes épinglées sur le tableau de liège ; le journal s'écrit à l'encre sur les pages du carnet ; le bilan de la semaine s'affiche sur la terrasse au coucher du soleil.

**Des zones plutôt que des emplacements (2026-12-07).** Retour du propriétaire : « plutôt qu'un emplacement par plante, des cadres cliquables », sur des planches « ouvertes et évocatrices du domaine ».
- **Deux planches de domaine**, pleines de cultures : **les jardins de Line** (cadres : le potager, la serre, le jardin de fleurs) et **le domaine de Carl** (cadres : le verger, la forêt). Chaque cadre porte son nom et le nombre de plantes et de places.
- **Cliquer un cadre ouvre la fenêtre de la zone**, sur la planche floutée : la liste des plantes de la zone ; la plante choisie en **aperçu 3D vivant** (dessinée par le moteur, elle tourne lentement, on la fait pivoter à la souris) avec ses valeurs et ses actions ; de quoi semer ou planter depuis la grainothèque.
- **La serre** est une zone à part, avec ses réglages : chauffage (jamais sous…), aération (jamais au-dessus de…), humidité de l'air. Les réglages sont journalisés et rejoués comme les actions. Pour l'instant, seules les planches de potager vont sous le verre (le moteur ne sait arroser que le potager, et il ne pleut pas dans la serre).
- **Les fenêtres floutent la planche** derrière elles ; **le journal** s'ouvre ainsi en fenêtre sur la planche du carnet.

**La serre dans le moteur (version simplifiée, 2026-12-07)** : `climate::Greenhouse` (`set_greenhouse`). Le chauffage tient un plancher de température, l'aération un plafond ; pas de pluie ni de vent sous le verre ; la demande en eau (Hargreaves-Samani, FAO-56 eq. 52) est multipliée par le rapport du déficit de vapeur intérieur `e°(T)(1 - HR)` (FAO-56 eq. 11) au déficit que Hargreaves suppose implicitement, `e°(T) - e°(Tmin)` (point de rosée pris à Tmin, FAO-56 eq. 48). Ce que la version simplifiée ne fait pas : le rayonnement à travers le verre, le bilan de chaleur, l'effet de serre lui-même (une serre non chauffée n'y est pas plus chaude que dehors). Tests : `crates/dendro-core/tests/greenhouse.rs`.

Ce que le moteur a reçu pour ça :
- **une météo commune** à des plantes d'âges différents : `Simulation::reseed_weather_at(graine, décalage d'année)`. Un arbre de 12 ans et une planche semée cette année vivent la même pluie ; les températures convergent en quelques jours (le résidu de température est autorégressif) ;
- **une bifurcation de la météo** : `Simulation::fork_weather`, même passé, autre avenir (le simulateur).

Limites connues :
- **la serre est une version simplifiée** (voir plus haut) : pas de rayonnement ni de bilan de chaleur ;
- les vignettes sont redessinées chaque semaine et après chaque action ; un emplacement planté depuis peu peut montrer une plante encore minuscule (c'est sa vraie taille) ;
- arroser n'existe que pour le potager (le moteur n'a pas d'arrosage des arbres) ;
- la vue 3D ne sait pas encore ramener une action dans la partie (c'est voulu pour l'instant : c'est une copie) ;
- la carte, l'arbre des gènes, la réputation et les échanges sont à venir ; le concours n'est pas encore branché sur les plantes de l'atelier.

### 6.12 Le laboratoire (codé le 2026-12-07)

Retour du propriétaire : « on dev le labo », puis « implémente le génome directement, il faut que l'UI/UX soit adaptée à la feature entière ». Le laboratoire est une planche de l'atelier (`godot/art/atelier/laboratoire.jpg`). À droite, les plantes de l'atelier (une fleur marque celles qui ont fleuri cette année, « étudiée » celles dont on connaît les valeurs) ; sur la paillasse, **quatre onglets, un par geste** : **Étudier**, **Croiser**, **Modifier**, **Variétés**. Chaque onglet montre la plante dessinée par le moteur, ses valeurs en barres, le coût (temps, crédits) et, s'il manque quelque chose, ce qui manque (« étudie d'abord la plante », « n'a pas encore fleuri »…). Après un croisement ou une modification, la paillasse passe à l'onglet Variétés.

**Ce qu'on y fait.**
- **Étudier une plante** (1 unité de temps de celui qui s'en occupe) : le labo lit ses **valeurs génétiques** sur quatre axes, montrées en barres et en mots (« un peu plus précoce », « dans la moyenne »…) : **précocité**, **vigueur**, **fruits**, **floraison**. Avant l'étude, on ne voit que la plante elle-même (« ? »).
- **Croiser deux plantes** (2 unités) : deux plantes **de la même espèce**, qui **ont fleuri cette année** (il faut du pollen et une fleur à polliniser). Si les deux parents sont étudiés, la paillasse montre ce qu'on attend de la descendance : la **moyenne des parents** (le point) et la plage où tombe le plus souvent la descendance (la bande). Le croisement donne une **variété** nommée (« Merisier Clairsève n°1 ») et 3 sachets dans la grainothèque.
- **Semer une variété** : chaque plant tiré d'un sachet a ses propres valeurs, autour de la moyenne des parents, avec une part de hasard. Sélectionner, c'est cultiver plusieurs plants et garder le meilleur.
- **Modifier le génome** (2 unités de temps et 20 crédits, depuis le 2026-12-10 ; 15 avec un bon acheté au bilan) : sur une plante **étudiée** (on ne modifie que ce qu'on connaît), choisir un caractère (précocité, vigueur, fruits, floraison) et un sens (plus, moins) ; l'aperçu montre la valeur actuelle et la valeur visée. Une modification déplace le caractère **d'un cran** (un écart-type additif, borné) et donne une **variété nouvelle**, en 3 sachets ; la plante elle-même ne change pas (on modifie une lignée, puis on la sème). L'écran cite un exemple réel : l'édition CRISPR du gène de floraison *SP5G* rend la tomate plus précoce (Soyk et al. 2017). La taille du cran est un **réglage de jeu [à sourcer]** : dans la réalité, l'effet d'une édition dépend du gène et de l'espèce.
- **Variétés** : chaque variété obtenue, son origine (croisement de A et B, ou génome de A modifié), la date, les sachets restants, ses valeurs attendues avec la plage des plants, et « Aller semer ».

**Le modèle (moteur, `crates/dendro-core/src/heredity.rs`, données `data/heredity.ron`).** Génétique quantitative, **modèle infinitésimal** (Fisher 1918 ; Falconer & Mackay 1996 ; Barton, Etheridge & Véber 2017, voir `docs/sources.md`) :
- chaque axe porte une valeur génétique additive `z`, en écarts-types additifs de l'espèce ; un trait du génome vaut `valeur de l'espèce × (1 + sens × z × CV_A)` ; les traits touchés par chaque axe sont des **données** (débourrement et floraison, ou levée-floraison d'une planche ; longueur de pousse, ou efficience d'une planche ; nouaison et masse des fruits ; densité de fleurs), jamais du code d'espèce ;
- un descendant de A × B a `z = (zA + zB)/2 + N(0, 1/2)` (variance de ségrégation V_A/2) ; une graine de la grainothèque, `z ~ N(0, 1)` ;
- **une planche de potager est une population** (densité de semis × surface, ~9 pieds pour la tomate) : sa valeur est la moyenne de ses pieds, de variance 1/n, jamais celle d'un seul pied ;
- les valeurs d'une plante sont tirées **une fois**, au semis, et gardées dans la sauvegarde ; une partie d'avant le labo (plantes sans valeurs) se rejoue à la moyenne de l'espèce (vérifié par l'auto-test).

**Ce qui n'est pas sourcé, et le dit.** Le CV_A de 8,5 % est la médiane de la hauteur des arbres forestiers de Cornelius (1994), relevée dans un résumé de recherche, **texte non consulté** ; il sert de **proxy** aux quatre axes **[à sourcer]**. La borne de ±3 écarts-types est une borne de jeu **[à sourcer]** (le jalon M6 veut des bornes par espèce, avec source). L'étude lit la vraie valeur : dans la réalité, c'est une **estimation** (descendances, marqueurs) ; c'est une simplification du jeu.

Tests : `crates/dendro-core/tests/heredity.rs` (une modification déplace un seul axe d'un cran, bornée ; valeurs nulles = génome inchangé pour toutes les espèces ; descendance : moyenne des parents et variance V_A/2 sur 4 000 tirages, bornes à 4 erreurs-types ; planche : variance 1/(2n) ; un merisier précoce fleurit plus tôt dans la simulation) ; auto-test de l'atelier (étudier, croiser, semer une variété, relire la partie).

**Graines, traits, noms, planche (codé le 2026-12-09).** On ne modifie jamais une plante, seulement des graines : le geste « Garder des graines » (une fois par an, sur une plante qui a fleuri ou porte des fruits) donne un sachet au nom de la plante ; ses plants sont des demi-frères (père tiré dans l'espèce, moyenne z_mère/2 ; Falconer & Mackay 1996, `docs/sources.md`) ; le labo modifie un sachet (il le consomme). Sept axes de plus dans `data/heredity.ron` : lobes et taille de la feuille, dentelure, taille de la fleur, fleur double, hauteur, étalement (sources et **[à sourcer]** dans le fichier). Chaque variété du labo reçoit un nom latin tiré d'une réserve de 589 épithètes selon les axes les plus changés, accordé au genre grammatical du genre (`data/atelier/noms_latins.json`, `scripts/atelier/latin_names.gd`) : « Quercus robur var. pinnatifida ». La planche de la plante (`scripts/plant_plate.gd`, bouton « Planche » de la fenêtre d'une plante, et « Planche de cette plante » dans la vue 3D) montre son vrai port, sa feuille, sa fleur, ses cernes, ses mesures et ce qui la distingue de l'espèce. Limites : les lobes changent en nombre, pas en profondeur ; une fleur double garde un seul rang de pétales ; la fleur dessinée est générique (un chêne n'a pas de chatons).

Limites : les arbres fleurissent tard (un merisier de pépinière de 3 ans ne fleurit pas avant ~5 ans) ; c'est pour ça que l'atelier démarre avec **deux merisiers** de 12 ans au verger. Pas encore de croisement entre espèces proches, ni de banque de graines récoltées sur les arbres, ni d'arbre des gènes.

### 6.13 Le décor du simulateur (codé le 2026-12-07)

Demande du propriétaire : un arrière-plan « en fonction de la région, de la saison et de la catégorie, plutôt qu'un îlot dans le vide ».
- **Un tableau par région** (`godot/art/paysages/pres.jpg`, `coteaux.jpg`, `cimes.jpg`), peint dans le style des planches : un horizon lointain en trois tiers, **jardins** (gauche), **vergers** (milieu), **forêt** (droite), au-dessus d'une prairie plate. Le tableau est le ciel et l'horizon de la scène 3D, son horizon calé sur l'horizon du monde ; il tourne avec la caméra (quatre fois sur le tour, chaque reprise fondue dans la suivante).
- **La catégorie** choisit le tiers derrière la plante au départ : un légume ou une fleur devant les jardins, un fruitier devant les vergers, un feuillu ou un résineux devant la forêt (sol de forêt, plus de litière).
- **La saison** est un étalonnage : verts frais au printemps, arbres lointains ocre à l'automne, gris l'hiver, et **neige** en hiver aux Cimes. Pas de source : c'est un réglage de couleurs, pas une phénologie.
- **Le sol continue** autour de la motte : une prairie (la même herbe que le dessus de la motte : saison, sécheresse, gel, litière) qui reçoit l'ombre de l'arbre et se fond dans la prairie peinte. Le paysage est **coupé** comme la motte : la moitié côté caméra est retirée le long d'une ligne qui passe par le tronc, pour garder la coupe du sol, les racines et les flux sous les yeux ; sous la coupe, le sol sombre de la coupe (les tirets du calque Flux restent lisibles). En vue « rayons X », la prairie s'efface ; avec un calque, le tableau s'assombrit.
- **La région** vient de la partie : `partie.json` → `region` (« les Prés » pour Clairsève) ; l'arboretum prend les Prés ; `DENDRO_REGION` pour les captures. Le climat des régions n'est **pas** encore simulé (les Cimes ont le climat de Rennes) : seul le décor change.

### 6.14 L'arbre des gènes : les traits [proposition, révisée le 2026-12-08]

Demande du propriétaire : « la partie labo, gènes, éditions de gènes avec un système d'arbre de perks ». Première proposition (16 perks, dont une branche « Techniques ») révisée le jour même : « pense plutôt au joueur casual, peut-être 50 ans, institutrice, qui aime son temps libre ; elle a planté quelques arbres, fait un potager. Qu'est-ce qu'elle pourrait voir dans un jeu où l'on peut éditer les gènes (dans une certaine mesure) et croiser des espèces ? » Il aime les Alliances, les Parentés et les Caractères (« Traits, c'est un bon terme quand on parle du vivant ») ; il est mitigé sur les Techniques, qui sont retirées. Puis, le même jour, il **valide** : on trouve les traits ; les vraies variétés comme repères ; la distance à l'espèce sans borne dure ; l'hérédité progressive ; l'onglet Modifier visuel (détails ci-dessous). Cadre inchangé : un seul arbre commun à Line et Carl (§6.3) ; les cernes ne sont jamais une monnaie ; tout fait biologique est **[à sourcer]** avant d'être écrit dans le jeu.

**L'idée pour le joueur ou la joueuse occasionnels.** Plutôt que des chiffres, on veut **voir sa plante changer** : un cerisier à fleurs roses, un pommier qui tient dans un pot, des feuilles qui rougissent à l'automne, une mûre sans épines, des tomates plus sucrées. Chaque trait se montre sur la plante dessinée par le moteur. Quand il existe une vraie variété qui porte ce trait, l'écran la nomme (« comme le cerisier pleureur du Japon ») [à sourcer] : on apprend quelque chose de vrai en jouant.

**Un trait se trouve sur une plante (validé).** Un trait nouveau vient toujours d'une **plante qui le porte** : un vieil arbre de la ville (§6.2), un échange avec un jardinier, un lot gagné au concours, ou une espèce proche (Parentés). Le labo le **copie** ensuite dans une lignée (édition) ou le fait passer par **croisement**. C'est la logique réelle de l'édition génomique : on reproduit une variante qui existe déjà quelque part [à sourcer]. Pour la joueuse, ça fait de chaque trouvaille une petite chasse au trésor.

**« Vous avez réinventé… » (validé).** Le propriétaire veut que le joueur qui croit inventer une plante bizarre à force d'éditions soit **sidéré** de découvrir qu'elle existe : quand une plante du labo s'approche du profil d'une **variété réelle connue** (un catalogue de variétés par espèce, en données, chacune avec sa source), le jeu le révèle : « Votre création existe déjà : c'est le pommier colonnaire 'McIntosh Wijcik', trouvé en 1961 sur un arbre au Canada » [exemple à sourcer]. Chaque variété reconnue entre dans un **herbier des variétés**, une collection à compléter.

**La distance à l'espèce, sans borne dure (validé).** On ne bloque pas le joueur. Un **indicateur de distance à l'espèce** monte à chaque trait qu'on pousse loin de sa nature (un pommier persistant n'est plus un pommier). Passé un seuil, la plante devient une **curiosité de laboratoire** : on peut l'admirer dans la vitrine du labo, la dessiner, la garder, mais elle **n'est pas viable dans le jeu** : on ne la plante pas dehors, elle ne donne pas de graines, elle ne concourt pas. Elle est là pour être regardée. Dans les bornes de l'espèce, le moteur simule une plante crédible ; au-delà, il n'en prétend rien (le seuil et les bornes de chaque trait sont [à sourcer]). **Le mode libre fait exception (2026-12-20, choix du propriétaire)** : son panneau « Conception » fait pousser les curiosités telles qu'on les règle, jusqu'à `edit_max_sigma`. La plante y reste un jeu de réglages, pas une prédiction : chaque champ garde ses limites, et un changement multiplicatif ne descend pas sous 5 % de la valeur de l'espèce (test `curiosities.rs`, toutes les plantes aux deux extrêmes).

**Une hérédité progressive (validé).** Le propriétaire préfère à « un sur quatre aura des fleurs roses » une transmission **progressive** : chaque trait a une **intensité** (une fleur blanche, rosée, rose, rose vif ; un port à peine retombant, puis franchement pleureur), et la descendance tombe autour de la moyenne de ses parents. Pour obtenir l'intensité voulue, on **recroise** et on garde les meilleurs, génération après génération : c'est la **sélection récurrente** et le **rétrocroisement**, réellement pratiqués en amélioration des plantes [à sourcer]. C'est le modèle actuel du labo (`heredity.rs`, modèle infinitésimal), étendu à de nouveaux axes. Simplification assumée : dans la réalité, certains de ces traits dépendent d'un gène à effet fort (la couleur des fleurs, le port pleureur ou colonnaire) ; le jeu les rend progressifs, et la fiche du trait le dit.

#### L'arbre : trois branches

| Branche | Ce qu'elle apporte | Comment on l'ouvre |
|---|---|---|
| **Traits** | ce qu'on peut changer chez une plante, rangé par ce qu'on voit (sept rameaux, ci-dessous) | des points de gènes, et une plante qui porte le trait |
| **Parentés** | croiser deux espèces du même genre : sauge des bois × sauge des prés, rosiers sauvages entre eux, framboisier × ronce, cassis × groseillier à maquereau, chêne pédonculé × chêne sessile (des hybrides réels de chaque paire existent [à sourcer]) ; un hybride mêle les traits des deux espèces | un croisement réussi chez Line **et** un chez Carl, puis genre par genre |
| **Alliances** | les ponts entre les deux domaines : **Pollinisation** (les fleurs de Line font nouer les fruits de Carl), **Sol vivant** (les champignons des racines des fruitiers profitent au potager ; le moteur sait déjà que pommier, merisier et églantier ont le bon type, pas le chêne), **Haie** (la haie de Carl abrite les insectes utiles au potager de Line) | une réussite dans le domaine qui donne, au profit de l'autre |

#### Les sept rameaux des Traits

La colonne « Moteur » dit si le moteur sait déjà simuler et dessiner le trait (`prêt`), ou ce qui manque.

| Rameau | Traits | Exemple réel à montrer [à sourcer] | Moteur |
|---|---|---|---|
| **Fleurs** | couleur ; taille des bouquets ; abondance ; date de floraison | cerisiers du Japon roses ou blancs | prêt (`flower_color`, `flower_cluster_cm`, `flower_density`, `bloom_gdd`) |
| **Fruits** | grosseur ; couleur ; abondance ; **saveur** | pommes rouges, jaunes ou vertes ; tomates cerises ou cœur-de-bœuf | prêt, sauf la saveur : nouvelle valeur de jeu, qui compte pour le jury |
| **Feuilles** | forme (taille, lobes, dentelure) ; couleurs d'automne ; feuillage pourpre ; garder ses feuilles l'hiver (marcescence, seulement chez les espèces qui le font) | hêtre pourpre, érables aux rouges d'automne | forme, automne et marcescence prêts (`leaf`, `pigments`) ; le pourpre d'été est à dessiner |
| **Silhouette** | taille de l'arbre (nain à vigoureux) ; port **pleureur** ; port **colonnaire** ; port étalé | pommiers colonnaires, cerisiers pleureurs, arbres nains de patio | prêt : le moteur fait pousser ces formes (vigueur, angle des branches, gravitropisme, dominance apicale) |
| **Écorce** | couleur de l'écorce ; couleur des jeunes rameaux ; **épines** (rosiers, ronces) | mûres sans épines, cornouillers aux rameaux rouges | couleurs prêtes (`bark`) ; les épines sont à dessiner |
| **Rythme** | réveil au printemps (débourrement) ; besoin de froid l'hiver (dormance) ; levée rapide au potager ; récolte précoce ou tardive | variétés précoces et tardives d'un même fruitier | prêt (`phenology`, `crop`) |
| **Résistances** | au froid (bois et fleurs) ; à la sécheresse | variétés de montagne, de Provence | prêt (`tolerances`, `flower_frost_c`) |

Au départ, quatre traits sont ouverts : ce sont les quatre axes du labo d'aujourd'hui (précocité, vigueur, grosseur des fruits, abondance des fleurs). Les autres s'ouvrent avec des points de gènes, une fois qu'on a trouvé une plante qui les porte.

#### Ce que voit le joueur ou la joueuse

- **L'écran** : une planche peinte façon herbier, un arbre de parenté des plantes du jeu (les Rosacées réunissent les rosiers et fraisiers de Line et les cerisiers, pommiers, poiriers de Carl). Les traits sont des bourgeons rangés en sept rameaux. Un trait ouvert **fleurit**, avec la même lumière que le survol du menu.
- **Au labo**, l'onglet Modifier devient **visuel** (validé) : des pastilles de couleur pour la fleur, des silhouettes d'arbres pour le port, une feuille qui change de forme. L'aperçu montre la plante telle qu'elle poussera, dessinée par le moteur.
- **Au croisement**, on voit l'intensité de chaque trait chez les deux parents, et la plage où tombera la descendance ; on voit, génération après génération, le trait se rapprocher de ce qu'on vise.
- **L'indicateur de distance à l'espèce** est toujours visible sur la paillasse ; il prévient avant qu'une lignée devienne une curiosité de laboratoire.
- **L'herbier des variétés** : les variétés réelles qu'on a « réinventées », avec leur histoire.

#### Les points de gènes

Ils viennent de **réussites observées**, chacune comptée une seule fois et lue dans le moteur, jamais de la durée de jeu : une demande accomplie, la première floraison d'une variété obtenue, une variété qui dépasse ses deux parents, une médaille, la trouvaille d'un vieil arbre. Chaque réussite est marquée **Line** ou **Carl**. Le pot est commun ; les Parentés et les Alliances demandent des réussites des deux côtés (§6.3). Prix et nombre de points : réglage de jeu, à mesurer.

#### Ordre de développement proposé

1. **L'écran de l'arbre et les points**, avec les traits « prêts » qui se mélangent : grosseur et couleur des fruits, taille de l'arbre, rythme, résistances. L'onglet Modifier devient visuel.
2. **Les traits à intensité visible** : couleur des fleurs, port pleureur et colonnaire, puis épines (à dessiner) ; **l'indicateur de distance à l'espèce** et les curiosités de laboratoire.
2 bis. **Le catalogue des variétés réelles** et l'herbier des variétés (« Votre création existe déjà »), avec leurs sources.
3. **Les trouvailles** : les vieux arbres de la ville et les échanges qui apportent un trait.
4. **Les Alliances**, chacune avec son mécanisme dans le moteur et ses sources.
5. **Les Parentés** : le génome d'un hybride entre deux espèces.

#### Étape 1, codée (2026-12-08)

- **Quatre traits de plus dans le moteur** (`data/heredity.ron`, ajoutés en fin de liste : une plante déjà semée garde ses valeurs) : **date de récolte** (jours jusqu'au fruit mûr ; planches : degrés-jours jusqu'à la maturité), **couleur des fruits** (le fruit mûr va vers le rouge pourpre ou vers le jaune ; seulement chez les plantes dont les fruits sont pleinement montrés, hors conifères, et les cultures à fruits), **résistance au froid** (les seuils de gel des feuilles et des fleurs, ou les quatre seuils d'une planche, descendent de 1 °C par écart-type) et **résistance à la sécheresse** (tolérance des arbres ; part de la réserve utile épuisable des planches). Deux nouvelles sortes d'axes dans `heredity.rs` : additifs (décalage dans l'unité du trait) et couleurs. Réglages de jeu, **[à sourcer]** (`docs/sources.md`).
- **Les quatre traits d'avant sont ouverts au départ** ; les quatre nouveaux sont **à trouver** : quand le labo étudie une plante qui en porte un de façon marquée (au moins un écart-type), il est trouvé (« Trouvaille : le Poirier n°3 porte un trait remarquable… »), puis il s'ouvre pour 2 points de gènes. L'étude lit tous les traits ; on ne modifie que les traits ouverts.
- **Les points de gènes** viennent de réussites, chacune une fois : première étude, premier trait trouvé, premier croisement (chez Line, chez Carl), premier génome modifié, une variété obtenue qui fleurit (chez Line, chez Carl), une variété qui dépasse ses parents, chaque demande accomplie. Les réglages sont dans `partie.json` (`genes`).
- **La fenêtre de l'arbre des gènes** (barre du bas « Gènes », ou depuis le laboratoire) : les sept rameaux de Traits, chaque trait en bourgeon (ouvert, trouvé avec son bouton « Ouvrir », à trouver, ou à venir), les Parentés et les Alliances (à venir), la liste des réussites. Les traits sans moteur (couleur des fleurs, port pleureur, épines…) sont montrés « à venir ».
- **L'onglet Modifier visuel** : une carte par trait ouvert, les deux sens avec les mots du trait (« supporte mieux le gel »), et un aperçu « aujourd'hui → la variété visée » dessiné d'après le moteur (`heredity_preview`) : fruits à leur taille et leur couleur, silhouette, rameau fleuri, frise de saison, thermomètre, gouttes ; dessous, les valeurs du moteur (« les jeunes feuilles gèlent à −3,1 °C → −4,1 °C »).
- Tests : `crates/dendro-core/tests/heredity.rs` (13 tests : rang des premiers axes, décalage exact des seuils de gel, sécheresse bornée, couleur du fruit mûr seulement, couleur limitée aux plantes à fruits, date de récolte) ; auto-test de l'atelier (traits ouverts au départ, points, une réussite ne compte qu'une fois, trouvaille, ouverture contre des points, modification d'un trait ouvert avec l'aperçu du moteur, relecture de la sauvegarde, fenêtre de l'arbre).
- **Pas encore** : la planche peinte en cladogramme (la fenêtre est un panneau sur la planche floutée), l'indicateur de distance à l'espèce, le catalogue des variétés réelles, les traits « à venir », les Parentés et les Alliances.

#### Étape 2, codée (2026-12-08)

- **Trois traits à intensité visible** (ajoutés en fin de `data/heredity.ron`) :
  - **Couleur des fleurs** : les pétales vont vers le rose vif ou vers le blanc. Seulement les plantes à corolle colorée visible : un nouveau trait du génome, `reproduction.showy_corolla` (pommier, cerisier, prunier, poirier, rosiers, ronces, fraisier, myrtilles, sauges), pas les chatons (noisetier, chêne) ni les petites fleurs verdâtres (vigne, groseilliers). La seconde couleur suit quand elle fait partie de la même corolle (la lèvre d'une sauge), pas quand elle est distincte (le cœur jaune d'une rose).
  - **Port pleureur** : les rameaux et les charpentières visent un angle plus bas, ploient davantage, se redressent plus tard en bord de couronne, et la flèche s'arque. Pour que les pousses puissent pendre, le plancher de direction des pousses (−0,3, « ne pas pousser dans le sol ») devient un trait du génome, `architecture.shoot_floor_y`, abaissé par ce port loin du sol.
  - **Port colonnaire** : branches insérées plus serrées et plus dressées, couronne plus étroite, axe principal plus dominant.
  - Ces deux ports ne concernent que les plantes ligneuses (pas les herbacées ni les planches). Une troisième sorte de champ s'ajoute aux axes, `rel` (des rapports multiplicatifs à côté d'angles en degrés). Les valeurs sont des réglages de jeu **[à sourcer]**.
  - Mesuré sur des arbres simulés 12 à 15 ans (`examples/habit_probe.rs`, test `habit_shows_on_the_grown_tree`) :
    - colonnaire à +3 : le merisier passe de 0,51 à 0,29 de largeur/hauteur ;
    - pleureur à +3 : les pointes des rameaux passent de montantes (+0,30 à +0,46) à l'horizontale ou un peu en dessous (−0,16 à −0,19) ;
    - sur le pommier, la flèche s'arque en parasol.
  - Limite : un pleureur reste moins spectaculaire qu'un cerisier pleureur greffé en tête, à reprendre si besoin.
- **La distance à l'espèce** (`Heredity::distance`) : la valeur génétique la plus éloignée de la moyenne, rapportée à la borne de l'espèce (`max_sigma`). Les tirages et les croisements restent dans la borne. Une plante à la borne sur un trait (le but de la sélection récurrente) reste **viable** (testé sur 10 000 tirages et descendants).
- **Les curiosités de laboratoire** : seule une modification peut passer la borne, jusqu'à `edit_max_sigma` (5 écarts-types). La variété obtenue est alors une **curiosité de laboratoire** :
  - elle entre dans la vitrine du labo (onglet Variétés, mention « Curiosité de laboratoire ») ;
  - elle n'a pas de graines : on ne la sème pas, on ne la plante pas, elle ne concourt pas ;
  - le moteur ne la simule pas au-delà de la borne : son expression reste celle de la borne.
- **Sur la paillasse (onglet Modifier)** :
  - une jauge « Distance à l'espèce » en deux zones, la variété puis la curiosité, avec « aujourd'hui → la variété visée » ;
  - un avertissement **avant** la modification si la variété visée serait une curiosité ;
  - les aperçus des nouveaux traits : des fleurs à la couleur du moteur, et une silhouette dont les branches suivent les angles du moteur.
- Tests : 17 tests d'hérédité (4 nouveaux) ; auto-test de l'atelier (traits offerts, aperçus, plante à la borne viable, curiosité sans graines, jauge et avertissement, vitrine).
- **Pas encore** :
  - les épines (à dessiner) ;
  - le catalogue des variétés réelles et l'herbier (étape 2 bis) ;
  - les noms réels comme repères (« comme le cerisier pleureur du Japon ») attendent leurs sources.

#### L'éditeur de génome en 3D (2026-12-10)

Demande du propriétaire : « revois l'édition de génome, ça doit être un pan important du jeu, rends-le mémorable, visuels très forts, 3D ; on tourne sur PC, pas dans le navigateur, sers-toi de cet avantage ». Au labo, onglet Modifier, l'établi reste comme vue d'ensemble ; son bouton **« Ouvrir l'éditeur de génome »** ouvre une scène 3D plein écran (`godot/scripts/atelier/genome_chamber.gd`, rendu Forward+ : brouillard volumétrique, glow, SSAO, reflets, particules GPU) :
- **Une chambre de nuit.** Au fond, la double hélice du sachet tourne lentement, des poussières de sève montent autour. Sur son axe, une perle par caractère héréditaire de l'espèce, à la couleur de son rameau dans l'arbre des gènes : allumée si le trait est ouvert, en verre sombre s'il reste à trouver. Un clic sur une perle allumée choisit le trait ; un halo tourne autour de la perle choisie.
- **Deux socles éclairés par des faisceaux** : à gauche la plante que donne le sachet aujourd'hui, à droite celle que donnerait le sachet modifié. Le moteur fait pousser les deux (`TreeSim`, même graine, même météo ; seules les valeurs génétiques changent, `trial_sim`) de la graine à l'été suivant l'âge de pépinière (une planche : 110 jours après sa date de semis), à la même échelle. L'éditeur mesure la différence entre les deux plantes (hauteur, couronne, feuillage, fleurs, fruits ; pour une planche, chaque mesure de la planche), favorise une plante grande, et s'arrête au jour où elle se voit le plus (★ sur la date). La réglette « Pousse » ramène à n'importe quel jour ; « Revoir la pousse » rejoue. Au-dessus de chaque socle : hauteur, « en fleur », « en fruits ».
- **Le pupitre**, en bas : le trait choisi et ce qu'il fait, « moins … » / « plus … », la distance à l'espèce (et l'avertissement de curiosité), le temps, les crédits (ou « bon »), le sachet, et **« Modifier le génome »**.
- **La modification, jouée** : l'hélice s'arrête, la caméra s'approche de la perle, un faisceau descend la frapper, un éclair, une onde et une gerbe d'étincelles ; la perle change d'éclat ; la caméra recule vers le socle de droite, où la plante modifiée repousse sous des étincelles dorées. « Nouvelle variété : … », puis « Voir la variété » mène à l'onglet Variétés. Un clic passe la scène.
- Le montage d'une plante 3D (bois, feuilles, fleurs, ou planche de potager) est sorti de la vignette dans `plant_mount.gd`, partagé par la vignette et l'éditeur. La date de semis du moteur est exposée à Godot (`sowing_doy` dans `get_produce_traits`).
- Auto-test : ouverture, une perle par caractère, deux plantes poussées jusqu'à l'été par le moteur avec des valeurs différentes, clic sur une perle (rayon depuis la caméra), sens, perle à trouver refusée, pousse qui avance, scène jouée et passée d'un clic, variété nouvelle et sachet pris, retour à l'onglet Variétés. Captures : `DENDRO_ATELIER_PANNEAU=laboratoire DENDRO_ATELIER_LABO=modifier DENDRO_ATELIER_CHAMBRE=1` (ou `=modifier`, avec `DENDRO_ATELIER_TEMPS`).
- **Peaufiné le même jour** :
  - les sons, synthétisés sans enregistrement (`audio/outils/synth_genome.py`) : une perle choisie tinte (verre), le faisceau monte (souffle et note qui glisse), la perle frappée sonne un accord de cloches de verre sur un coup grave, la plante qui repousse égrène des tintements sur une gamme pentatonique ; la chambre a son ambiance en boucle (nappe grave qui respire), la musique du labo s'efface pendant qu'on y est ;
  - la caméra tourne autour de la scène en glissant à la souris (clic gauche ou droit), la molette approche ; un clic sans glisser choisit une perle ;
  - une réglette 3D devant l'hélice, à la hauteur de la perle choisie : la valeur du sachet (perle de la couleur du rameau), la valeur visée (perle fantôme, violette au-delà de l'espèce), la borne de l'espèce (deux traits violets). Pendant la modification, la perle glisse jusqu'à la valeur visée ;
  - capture figée à un instant de la scène : `DENDRO_ATELIER_CHAMBRE=modifier DENDRO_ATELIER_TEMPS=<s>` arrête le temps du jeu à cet instant.

#### Le labo par étapes (2026-12-10)

Retour du propriétaire sur la paillasse (onglets, aplat vide, liste à droite) : « tout devrait être en une seule colonne mais par étape ». Le labo est maintenant une colonne au milieu de la planche, sans panneau à droite, avec un fil d'étapes (« 1 · Le geste › 2 · La plante › 3 · Étudier ») dont une étape faite se rouvre d'un clic ; l'arbre des gènes est à droite du fil.
- **Étape 1, le geste** : une carte peinte par geste (`art/cartes/geste_<id>`, générées dans ChatGPT le 2026-12-10, même méthode et mêmes références que les cartes de l'achat spécial) : Étudier (loupe sur une feuille, herbier, microscope), Croiser (pinceau qui porte le pollen d'une fleur à l'autre), Modifier (graine qui luit dans une boîte de Petri). Un geste que le labo ne permet pas est absent.
- **« Variétés » n'est plus un geste** (« ça n'a pas de sens, la liste des graines devrait être centralisée ») : les variétés sont rangées avec les autres sachets à la grainothèque, dont la fiche d'une variété dit maintenant son nom latin et ce qui la distingue ; la vitrine des curiosités du labo est au bas de la grainothèque. Après un croisement ou une modification, le jeu mène à la grainothèque, la variété nouvelle choisie.
- **Étape 2, la plante** : des cartes (icône, nom, nom latin, « étudiée · a fleuri »). Pour croiser, la première carte choisie est le parent A, la seconde le parent B (une lettre en coin), puis l'étape 3 ; « Changer » y ramène. Pour modifier, des cartes de sachets.
- **Étape 3, l'étude** : le nom latin sous le nom de la plante, et la **rose des caractères** (`trait_rose.gd`) au lieu des curseurs à plat : un pétale par caractère ouvert, de la couleur de son rameau ; le cercle en pointillé est la moyenne de l'espèce, un pétale qui le dépasse dit « plus », un pétale plus court « moins ». À côté, la légende (du plus marqué au moins marqué), allumée au survol d'un pétale.
- **L'éditeur 3D** reprend les codes de l'établi : la double hélice est **horizontale**, les perles (plus petites, plus espacées) juste devant elle, la réglette dessous. La réglette de pousse ne bouge plus toute seule : l'éditeur cherche, semaine après semaine, le jour où les deux plantes diffèrent le plus et s'y place ; on la déplace librement ; « ★ Le jour où ça se voit le plus » y ramène.

#### L'arbre des gènes dessiné (2026-12-08)

Le propriétaire voulait un mélange de deux références : un graphe de nœuds reliés dont les chemins s'allument, et un éventail de branches nommées depuis une base, avec une fiche de détail. Il le voulait « très graphique, coloré, très plaisant à manipuler ». La fenêtre de l'arbre est donc devenue une vue dessinée (`godot/scripts/atelier/gene_tree_view.gd`) :
- **La disposition.** Une **graine** en bas au centre. Les **Traits** s'ouvrent en éventail vers le haut, un rameau par famille, chacune avec sa couleur : Fleurs rose, Fruits rouge, Feuilles vert, Silhouette blé, Écorce cuivre, Rythme ambre, Résistances bleu glacier. Les **Parentés** (violet) partent à gauche, les **Alliances** (turquoise) à droite. Des arcs de repère, comme des cernes, rythment l'éventail.
- **Les états d'un bourgeon** :
  - ouvert : halo, fond coloré, chemin doré où **la sève coule** ;
  - trouvé : anneau qui tourne, halo qui pulse, pastille du prix ;
  - à trouver : sobre ;
  - à venir : en pointillé pâle.
- **La manipulation** : un bourgeon survolé grossit et la lumière remonte sa branche jusqu'à la graine. Un clic le garde dans la **fiche** de gauche (description, état, plante où il a été trouvé, bouton « Ouvrir »). Ouvrir un trait fait **éclore** le bourgeon et allume son chemin.
- **Sans bourgeon choisi**, la fiche montre la liste des réussites. Les points sont rappelés sous la graine.
- **Les finitions** :
  - à l'ouverture de la fenêtre, l'arbre **pousse depuis la graine**, chaque bourgeon éclosant quand sa branche l'atteint ;
  - du pollen monte doucement, et une lumière chaude entoure la graine ;
  - survoler un rameau éclaire tous ses bourgeons ;
  - chaque nom cherche une place libre (dessous, dessus, à côté) pour ne couvrir ni un bourgeon, ni un autre nom, ni les titres.
- Reste à faire : la planche peinte en fond. La vue est dessinée en code, sur le fond de la fenêtre.

#### Revue UI/UX du labo (2026-12-08)

Relue avec la joueuse occasionnelle en tête (captures des quatre onglets et de l'arbre). Corrigé :
- **Croiser** : le bouton sortait de l'écran sous la barre du bas, poussé par la prévision. Le geste est maintenant au-dessus, toujours visible, et la prévision défile. Seuls les traits qui s'écartent de la moyenne sont listés. Un test le vérifie dans l'auto-test.
- **Étudier** : une phrase « Ce qui la distingue : nettement moins vigoureuse, un peu plus étalé… » en tête. Les traits ouverts d'abord, chacun avec l'icône de sa famille. Les traits pas encore ouverts viennent ensuite, grisés.
- **Variétés** : la grille ne garde que les traits marqués, pour voir plusieurs variétés à la fois. Une curiosité de laboratoire montre la phrase « Ce qui la distingue ».
- **Modifier** :
  - « Valeur génétique » devient « Intensité du trait ».
  - La jauge nomme le trait qui fixe la distance (« 76 % → 76 % · vigueur »).
  - « N autres traits » devient un lien vers l'arbre des gènes.
  - Le temps et les crédits ont une bulle d'aide.
- **Libellés** :
  - « Prendre la plante choisie » devient « Mettre ici : Merisier n°1 », grisé avec « C'est ce parent » si la plante y est déjà.
  - La liste dit « parent A » / « parent B ».

**[ouvert]** La liste exacte des traits par espèce et leurs bornes (avec sources) ; le calcul de la distance à l'espèce et son seuil ; le catalogue des variétés réelles (lesquelles, avec quelles sources) ; la saveur (comment la chiffrer, ce qu'elle change) ; les prix ; l'endroit où l'on trouve chaque trait.

### 6.15 La trame du récit : trois laboratoires [proposition, 2026-12-08]

Demande du propriétaire : « une trame qui guide le joueur d'un premier labo à un second plus complet, à un dernier qui permet de tout faire. Comme ça on échelonne la modif génétique, en capacité et en magnitude. »

**Le principe.** Le récit avance en trois chapitres, un par laboratoire. Chaque chapitre a un **carnet d'objectifs** court (quatre ou cinq lignes), tenus par Line et Carl. Les objectifs se lisent dans le moteur, comme les réussites de l'arbre des gènes (§6.14). Quand le carnet est rempli, une **scène de dialogue** sur parchemin (le lecteur du récit existe déjà, `dialogue_box.gd`) ouvre le laboratoire suivant. Le joueur ou la joueuse apprend un geste à la fois. La modification génétique arrive quand la sélection classique est comprise, d'abord à petits pas, puis entière.

| | Chapitre 1 · **Le labo de l'Atelier** | Chapitre 2 · **Le labo de la Coopérative ou du Conservatoire** | Chapitre 3 · **Le labo du Jardin des Hespérides** |
|---|---|---|---|
| Gestes | Étudier, Croiser, Variétés | + **Modifier** | + Modifier sans retenue (curiosités), puis Parentés et Alliances quand elles seront codées |
| Pas d'une modification | — | **un demi-cran** (0,5 écart-type) | **un cran** (1 écart-type) |
| Jusqu'où | — | **±2 écarts-types** : toujours une variété de l'espèce, jamais de curiosité | jusqu'à la borne de l'espèce, et **au-delà** (curiosités de laboratoire, §6.14) |
| Cadence | — | une modification par semaine | deux par semaine |
| Arbre des gènes | les quatre traits de départ ; on peut déjà **trouver** les autres | on **ouvre** les traits trouvés | tout |
| Ce qu'on apprend | lire une plante, croiser, semer une variété, recroiser | copier un trait trouvé ailleurs dans une lignée | pousser un trait jusqu'au bout, voir ce qui n'est plus l'espèce |

Les réglages (pas, borne, cadence, gestes de chaque laboratoire) sont des **données** (`partie.json`). Le moteur reçoit une modification à pas et à borne donnés. Ce sont des réglages de jeu, pas des faits, et le texte du jeu le dit.

**Les carnets d'objectifs** [exemples, à valider] :
- **Chapitre 1** : étudier deux plantes ; réussir un premier croisement ; faire fleurir une variété obtenue ; accomplir deux demandes. À la fin, Carl reçoit une lettre : la Coopérative ou le Conservatoire prête son labo aux deux jardiniers (choix B de `recit.md`).
- **Chapitre 2** : modifier une lignée ; semer une variété modifiée ; obtenir **par recroisement** une variété nettement marquée sur un trait (au moins 1,5 écart-type, l'hérédité progressive de §6.14) ; accomplir trois demandes ; (plus tard) une médaille au concours. À la fin, une invitation au Jardin des Hespérides.
- **Chapitre 3** : jeu libre, l'herbier des variétés réelles (§6.14), les curiosités.

**À l'écran.**
- Le carnet d'objectifs est un **petit cartouche sur papier**, en haut de l'atelier, replié par défaut : le chapitre et « 2 / 4 ». Le détail apparaît au survol, et un clic le déplie.
- Chaque objectif rempli se coche avec un son de plume.
- Le labo affiche le nom du laboratoire. Un geste pas encore disponible est **absent**, pas grisé (moins de fouillis) ; au survol de la paillasse, une info-bulle dit ce qu'apporte le laboratoire suivant.
- Trois planches de laboratoire, peintes dans le style des autres (ChatGPT, navigateur intégré, Line et Carl sans dérive) :
  - la paillasse actuelle de l'atelier ;
  - le labo de la Coopérative (ou du Conservatoire), plus équipé ;
  - le labo du Jardin des Hespérides, lumineux et futuriste, avec le simulateur en grand.

**Codé (2026-12-08).** Les trois labos sont dans `data/atelier/partie.json` (`laboratoires`) : gestes, pas, borne, modifications par semaine, ouverture des traits, objectifs pour passer au suivant. Le moteur reçoit une modification à pas et à borne donnés (`Heredity::edit_with`, qui ne ramène jamais une valeur vers la moyenne ; test `edit_with_step_and_bound`). Le passage au labo suivant se vérifie en fin de semaine et s'écrit au journal. À l'écran : le nom du labo en tête de la paillasse, « Labo suivant · 2 / 4 » avec les objectifs cochés au survol, un onglet absent tant que le labo ne le permet pas, et la cadence (« 1 / 1 cette semaine ») près du bouton Modifier. Au labo de l'Atelier, l'arbre des gènes refuse d'ouvrir un trait trouvé. Écarts avec le tableau : il n'existe que trois demandes dans les données et on peut les manquer, donc le premier labo n'en demande **qu'une** et le deuxième **aucune** (le Marché avait ajouté le 2026-12-09 quatre demandes de marchands, retirées le 2026-12-10) ; le deuxième labo s'appelait « de la Coopérative » en attendant le choix B (codé le 2026-12-09, voir plus bas). Une partie d'avant les labos commence au labo où ses réussites la placent, et au moins au deuxième si elle a déjà modifié un génome. Les planches peintes des labos sont faites (2026-12-09, voir plus bas).

**Codé (2026-12-08, suite) : le carnet et les scènes de passage.**
- **Le carnet d'objectifs** est un cartouche dans la barre du haut de l'atelier : « Chapitre 1 · 2/4 » (au dernier labo, « Chapitre 3 » seul). Au survol, une info-bulle donne ce que permet le labo et les objectifs cochés ou non. Un clic déplie le carnet sous le cartouche : le chapitre, le nom du labo, une ligne par objectif (✓ ou ○, avec le compte), puis ce qu'apporte le labo suivant. Le carnet se relit deux fois par seconde ; quand un objectif se coche, une plume gratte (`audio/bruitages/plume_*.ogg`, synthétisés par `audio/outils/synth_plume.py`).
- **La scène de passage** se joue quand un labo ouvre, à la fin de la semaine, par-dessus le bilan : le titre « Chapitre 2 · Le labo de la Coopérative » et la boîte de dialogue du récit (`dialogue_box.gd`), sur le papier du carnet, avec les portraits peints des personnages (`art/personnages`). Les répliques sont des données (`partie.json`, `arrivee` de chaque labo, par voie pour le deuxième ; `personnages` : nom, portrait, côté). Au deuxième labo, Abel Yeille (ou Germaine Ation, voie du Conservatoire) écrit aux deux jardiniers ; au troisième, Jeanne Étique les invite. Les répliques disent ce que change le labo en termes de jeu (un demi-cran, deux écarts-types, une modification par semaine ; puis un cran, deux par semaine, au-delà de l'espèce).
- Auto-test : 8 contrôles de plus (cartouche, carnet déplié, scène réplique par réplique, voie du Conservatoire, scène des Hespérides).

**Les planches des labos (2026-12-09).** Trois planches peintes dans ChatGPT, avec la planche du labo de l'Atelier jointe comme modèle de style et de cadrage (la paillasse vue de face sur la moitié basse, là où le jeu pose la paillasse) : `atelier/labo_cooperative` (cabane au milieu des ruchers, miel et tomates), `atelier/labo_conservatoire` (réserve de graines voûtée, tiroirs, herbier) et `atelier/labo_hesperides` (labo vitré blanc et laiton, simulateur en grand, vitrine des curiosités, orangers en terrasses). Chaque labo choisit sa planche dans `partie.json` (`planche`, ou `planches` par voie). Sans personnage, sans texte (dos de livres et étiquettes vérifiés à l'agrandissement).

**Le choix B (2026-12-09).** Quand le deuxième labo ouvre en fin de semaine, le journal écrit que deux lettres arrivent, et la scène de passage commence par elles : « Chapitre 2 · Deux lettres », Carl dit qui écrit (Abel Yeille pour la Coopérative, Germaine Ation pour le Conservatoire), Line demande à laquelle répondre, puis vient la note « Ce choix vaut pour toute la partie » et deux réponses, sans minuterie. La réponse fixe la voie (`voie`, `voie_choisie` dans la sauvegarde) : le nom du labo, sa planche et la suite de la scène (la lettre d'Abel ou celle de Germaine). Le journal écrit alors l'ouverture du labo choisi. Une partie fermée avant de répondre retrouve le choix en rouvrant l'atelier ; une sauvegarde d'avant le choix B, déjà au deuxième labo ou au-delà, garde la Coopérative. Données : `partie.json`, `choix` du deuxième labo (`avant`, `options`, `note`). Les carnets propres à chaque voie sont codés le même jour (ci-dessous).

**Les deux carnets du deuxième labo (2026-12-09).** Le carnet dépend de la voie (`pour_passer` par voie dans `partie.json`), avec ce que le jeu sait déjà compter :
- **La Coopérative** (potager, rendement) : modifier une lignée de **tomates** dans l'éditeur de génome ; semer une variété modifiée ; récolter trois fois des fruits mûrs depuis l'ouverture du labo ; obtenir par croisement une variété nettement marquée (au moins 1,5 écart-type) sur les **fruits** ou la **récolte**.
- **Le Conservatoire** (mémoire, beauté) : modifier une lignée ; trouver deux traits remarquables en étudiant les **arbres** du verger ou de la forêt ; semer une variété modifiée ; obtenir par croisement une variété nettement marquée sur la **couleur des fleurs**, la **couleur des fruits** ou le **port pleureur**. Ces trois traits sont fermés au départ : il faut les trouver, les ouvrir dans l'arbre des gènes, puis les pousser à l'éditeur et recroiser. C'est le carnet le plus long des deux.
- Nouveaux objectifs : `recoltes` (depuis l'ouverture du labo, `labo_debut` dans la sauvegarde), `trouvailles` (traits trouvés sur des plantes des lieux donnés) ; `axes` limite `trait_marque` à certains traits, `espece` limite `varietes`.
- Écarts avec recit.md : l'Alliance Pollinisation et la Parenté Rosiers n'existent pas encore ; les objectifs qui les demandent sont remplacés par leurs équivalents jouables (traits de couleur). Les trois demandes par voie restent hors du carnet (on peut les manquer). Le Parc des Vieux Arbres, les variétés anciennes et le Marché sont codés depuis (ci-dessous).

**Codé (2026-12-09) : le Parc des Vieux Arbres.** Le lieu `parc` de la carte mène à la planche du Parc (`atelier/parc`, à peindre ; en attendant, le jeu prend la planche de repli `atelier/domaine_carl`, réglée dans les données). Données : `partie.json`, `parc` (avec `_note_parc`).
- **Cinq vieux arbres fixes** : un chêne pédonculé de 220 ans, un hêtre de 160 ans, un pin sylvestre de 140 ans, un poirier de 90 ans, un pommier de 80 ans. Ils vieillissent d'un an par année de jeu. On ne les plante pas, on ne les arrache pas, et le moteur ne les fait pas pousser : ce ne sont pas des plantes de l'atelier (ni simulateur, ni labo, ni demandes). Les âges sont des réglages de jeu, pas des faits **[à sourcer]** si le jeu dit un jour jusqu'à quel âge vit chaque espèce.
- **Leurs valeurs génétiques** sont tirées comme celles d'une graine de la grainothèque, avec une graine fixe dans les données. Ensuite, `marques` fixe un ou deux traits marqués, en écarts-types additifs et dans la borne de l'espèce : le froid pour le chêne, le port pleureur pour le hêtre, la sécheresse pour le pin, la couleur des fruits pour le poirier, la couleur des fleurs et la date de récolte pour le pommier. Chaque arbre porte donc au moins un trait rare, c'est-à-dire fermé au départ et marqué (|z| ≥ `seuil_trouvaille`). Ce sont des réglages de jeu. Le code ne connaît aucune espèce : il lit les traits de l'espèce dans le moteur et n'applique que les marques qui y figurent.
- **Étudier un vieil arbre** coûte une unité du temps de Carl, comme une étude au labo. L'étude compte pour le carnet (« étudier deux plantes ») et pour la première étude. Elle peut faire **trouver** un trait, par le même mécanisme qu'au labo ; la trouvaille garde le lieu (`parc`) et l'arbre. Les traits rares de l'arbre sont aussi **relevés au Parc** (`parc.releves` dans la sauvegarde), même s'ils ont déjà été trouvés ailleurs : ainsi, le carnet du Conservatoire ne peut pas se bloquer.
- **Récolter des graines anciennes** demande un arbre étudié et coûte une unité du temps de Carl, une fois par année de jeu et par arbre. La récolte met 2 sachets de la **variété ancienne** de l'arbre (« Hêtre du Parc »…, origine `ancienne`) dans la grainothèque. Les récoltes suivantes remplissent la même variété. Elle se sème comme les autres variétés, en plant de pépinière.
  - Les graines sont pollinisées librement : la variété vaut **la moitié** des valeurs de l'arbre, parce que le père est un arbre quelconque, à la moyenne de l'espèce. Dans le modèle de §6.12, la valeur d'un descendant est la moyenne de celles de ses parents (Falconer & Mackay 1996).
  - Qu'un vieil arbre soit pollinisé par d'autres arbres (allogamie), et que ses semis ne reproduisent pas l'arbre, reste **[à sourcer]** espèce par espèce. Deux simplifications : la saison des graines est ignorée (on récolte à tout moment de l'année de jeu, **[à sourcer]** par espèce si on l'ajoute) ; les plants sont tirés comme la descendance de deux parents connus à la demi-valeur, sans l'écart en plus que donnerait un père inconnu. Le jeu le dit sous la forme d'un réglage : « en moyenne, les plants portent ses traits à moitié ».
- **À l'écran** : un panneau liste les vieux arbres. La fiche de l'arbre choisi donne son espèce et son âge, puis le bouton « Étudier » avec ce qu'il coûte et ce qu'il apporte. Une fois l'arbre étudié, elle dit « Ce qui le distingue », ses traits rares relevés, puis « Récolter des graines » (grisé avec la raison quand c'est impossible) et « Aller semer ». Quand la planche sera peinte, chaque arbre pourra recevoir une `zone` cliquable dans les données.
- **Le carnet du Conservatoire** passe à cinq objectifs : modifier une lignée ; relever deux traits remarquables sur les vieux arbres du Parc (`trouvailles`, `lieux: ["parc"]`) ; faire revivre une variété ancienne (`semis`, origine `ancienne`) ; semer une variété modifiée ; obtenir par croisement une variété nettement marquée sur une couleur ou le port pleureur. Le hêtre, le poirier et le pommier portent justement ces trois traits.
- **Auto-test** : 22 contrôles `parc:` (un trait rare par arbre, dans la borne, fermé au départ ; mêmes valeurs dans toutes les parties ; pas de simulation ; étude sur le temps de Carl ; trouvaille au Parc ; graines seulement après l'étude, une fois par an, à demi-valeur ; semis ; sauvegarde ; planche de repli ; panneau, étude et récolte à l'écran). S'y ajoutent les contrôles du nouveau carnet : un trait déjà trouvé au verger ne compte pas pour le Parc, mais l'étude de deux vieux arbres le relève quand même.
- **Reste à faire** : la planche peinte `atelier/parc`. Elle doit montrer, dans le style des autres planches, une allée de parc ancien avec les cinq arbres reconnaissables : le grand chêne près d'une fontaine, le hêtre aux branches qui retombent jusqu'au sol, le pin sur un talus, le vieux poirier près d'un kiosque et le pommier en fleurs roses. Il faut laisser de la place pour le panneau à droite et dessiner sans personnage ni texte.

**Le Marché de Clairsève (codé le 2026-12-09, simplifié le 2026-12-10, puis vendu espèce par espèce le même jour).** Le Marché n'est plus un lieu de la carte ni une planche : c'est la vente de la fin de semaine, qu'on lit dans le bilan.
- **La vente de la semaine.** À la fin de chaque semaine, Line et Carl cueillent ce qui est mûr sur les plantes des espèces que le Marché achète (`partie.json`, `marche.prix`) et le vendent. Il n'y a ni bouton Récolter ni rien à faire.
  - Le **nombre de fruits** vient du moteur : pour un légume-fruit (tomate, courgette), les fruits cueillis ce jour-là (fruits/m² avant et après la cueillette × surface du lit, `get_bed_info.area_m2`) ; pour un légume-feuille ou un haricot, la récolte entière (les pièces que dessine le moteur) quand toute la planche est prête ; pour un arbre, charge de fruits (0..1) × maturité × surface de la couronne × `fruits_m2`, vendue une fois par an (la plante garde ce qu'elle a vendu dans l'année, `vendu`).
  - **À la pièce** (courgettes, laitues : `unite` « piece ») : nombre × prix × **calibre**, la masse d'un fruit de la lignée (génome, `heredity_preview`) sur celle de l'espèce, bornée entre 0,5 et 2 (1 sans masse dans les données). Une courgette au trait Fruits +2 se vend 2,3 crédits au lieu de 2.
  - **Au kilo** (tomates, haricots, fruits du verger : `unite` « kg ») : poids = nombre × masse d'un fruit de la lignée × prix du kilo. Le génome compte par la masse (tomate au trait Fruits +2 : 117 g au lieu de 100). Les espèces sans masse de fruit dans leurs données prennent `masse_g` du Marché : cerise 8 g, haricot vert 6 g, fraise 15 g, prune 30 g, pomme 150 g, poire 180 g, **estimations [à sourcer]** (docs/sources.md).
  - Chaque espèce est arrondie au crédit ; le total de la semaine est la somme des espèces.
  - Une cueillette de potager entre dans le journal de la plante (action `recolter`, rejouée au chargement). Les plantes qui concourront à un jury à venir ne sont pas cueillies (le jury compte les fruits mûrs) ; le bilan les nomme.
  - Prix, masses et fruits au m² sont des **réglages de jeu**, réglés pour qu'une plante rapporte de l'ordre de 20 à 30 crédits par saison dans une partie d'essai (météo 1, semis début mars) : deux merisiers ≈ 43 kg de cerises (1 crédit le kilo), deux planches de tomates ≈ 55 kg (1 crédit), une planche de haricots 4,3 kg (5 crédits), un poirier ≈ 12 kg (2 crédits), une planche de laitues 21 (1 crédit pièce), une de courgettes 13 (2 crédits pièce).
- **À l'écran.**
  - Au **bilan de la semaine**, un bloc « Vendu au Marché » et le total (« +38 ») ; une ligne par espèce : le nom, combien de planches ou de pieds, le poids ou les pièces vendues, les crédits ; les plantes gardées pour un concours ; « Voir le calcul » déplie une ligne par plante (« Tomate n°4 : 12 tomates de 117 g = 1,4 kg × 1 crédit le kilo = 1,4 »).
  - **En haut**, seulement les crédits : quand ils augmentent, le chiffre monte jusqu'au nouveau total et un « +N » s'envole (pas par-dessus une fenêtre ouverte).
  - Sur la **fiche d'une plante**, ce que le Marché paie ses fruits (« Ses tomates pèsent 117 g, 17 % de plus que celles de l'espèce : le Marché les achète 1 crédit le kilo. »).
  - Retirés : le lieu `marche` de la carte, la planche du Marché et sa feuille des ventes, le bouton « +N ventes ». Le carnet garde la vente au journal.
- **Les commandes des marchands sont retirées** ; le carnet de la Coopérative garde « vendre au Marché pour 50 crédits ». Une partie d'avant garde la valeur de sa cagette (et de l'ancien reste de vente) : elle est vendue au chargement.
- Auto-test : vente sans bouton, tomates, laitue et cerises vendues au fil d'une saison, rien de vendu deux fois le même jour, une ligne par espèce arrondie et un total qui en est la somme, poids et prix au kilo ou à la pièce, crédits des bilans, arbre vendu une fois dans l'année, laitue cueillie entière une fois, partie relue après une cueillette (mêmes lits, mêmes ventes ensuite), calibre et masse qui suivent le trait Fruits, texte de la fiche, poids écrits, espèce non achetée, partie d'avant ; à l'écran, le bloc du bilan (lignes, plantes gardées, calcul plié puis déplié, carte dans l'écran), le « +N » en haut, plus de bouton du Marché. Capture : `DENDRO_ATELIER_PANNEAU=vente` (`DENDRO_ATELIER_DETAIL=1` : le calcul déplié).
- Limite : sur un arbre dont la charge de fruits est déjà pleine (merisier de 12 ans), le trait Fruits ne fait pas vendre plus de cerises ; les fruits du verger n'ont pas de masse dans leurs données, donc leur poids ne suit pas le génome.

**[ouvert]** Les noms (coopérative, grand laboratoire : institut, jardin botanique ?) ; un personnage qui accueille dans chaque labo, ou seulement Line et Carl ; les objectifs exacts ; la place du concours dans le chapitre 2 ; ce qu'une partie déjà commencée devient (proposition : elle commence au chapitre où ses réussites la placent).

### 6.16 Ce que les crédits achètent (codé le 2026-12-10, révisé le même jour)

La boucle de la semaine : « Finir la semaine » ouvre le bilan, la vente au Marché y donne les crédits, et le bilan montre aussitôt l'achat spécial, moins cher qu'ailleurs.

- **Au bilan**, sous la vente : « Achat spécial », trois cartes, chacune avec un visuel peint (`art/cartes/achat_<id>`, généré dans ChatGPT le 2026-12-10 en une planche de trois vignettes, références de style : les cartes de concours `potager` et `panier`), un titre, une phrase et le prix inscrit avec le symbole des crédits. Une carte que la semaine vient de rendre abordable porte « Nouveau » ; une carte trop chère est grisée et dit « il manque N ». Un clic achète sur la carte.
- **Graines de saison** (3 crédits, 4 à la grainothèque) : un sachet de l'espèce de planche déjà eue dont la date de semis du moteur (`sowing_doy`) est la plus proche : passée depuis moins de 21 jours ou dans moins d'une semaine (« à semer maintenant »), sinon la prochaine (« laitue, à semer le 1er avril »). Elles ne font pas découvrir d'espèce : c'est le rôle du plant surprise.
- **Bon de modification** (15 crédits, au lieu de 20 au labo, `prix_modification`) : la carte affiche « 15 + 1 » avec l'icône du sachet, puisque la modification prend toujours un sachet. Acheté, le bon mène au labo, onglet Modifier, et paie la prochaine modification (le prix y affiche « bon »). Un seul bon en attente. La carte n'apparaît qu'avec un labo qui modifie les génomes ; elle est désactivée quand la grainothèque n'a plus aucun sachet. En haut de l'écran, à côté des crédits, le nombre de sachets et de plants de la grainothèque, en tout.
- **Plant surprise** (40 crédits), seulement ici : une espèce du moteur qu'un lieu de l'atelier accueille et que l'atelier n'a jamais eue, tirée au hasard (selon la partie, le jour et ce qui reste à découvrir). La carte la dévoile (« Surprise : Groseillier rouge ! »).
- **À la grainothèque**, onglet « Acheter avec les crédits » : un sachet de graines (4) ou un plant de pépinière (10) de chaque espèce déjà eue.
- Le bilan ne répète plus « Haricot : 720 fruits mûrs » pour une plante vendue la même semaine : la vente le dit. Une plante gardée pour un concours garde sa ligne.
- Prix : réglages de jeu (`boutique` dans `partie.json`). Achats et bons gardés dans la sauvegarde, écrits au journal.
- Auto-test : espèces découvertes et à découvrir, prix à la grainothèque, date de semis lue dans le moteur, graines de saison (laitue au 1er avril, « à semer maintenant », date passée de peu, pas d'espèce jamais eue), plant surprise (prix, espèce nouvelle, tirage reproductible), bon (prix, modification gratuite au labo, un seul), rechargement ; à l'écran, trois cartes, prix, « 15 + 1 », « Nouveau », « il manque 30 », visuels, achats sur la carte, bon qui mène au labo, carte du bon désactivée sans sachet, nombre de sachets en haut, plus de plant surprise à la grainothèque.
- **[ouvert]** La bibliothèque des espèces : 83 espèces dans le moteur, dont des familles entières de rosiers et de sauges ; pour que le plant surprise reste un but, il faudra beaucoup plus d'espèces (l'utilisateur a des livres qui en listent).

### 6.17 Les interactions en conversation (2026-12-12)

Demande du propriétaire : « pour le labo, c'est le responsable du labo qui demande à Line et Carl ce qu'ils veulent faire, ça sera mieux qu'une UI et ça ancre les persos dans le jeu. Uniformise les interactions, récit, dialogues. » Les échanges avec les personnages passent tous par le présentateur de scènes (`story_panel.gd`, docs/jeu/recit.md §9) : une colonne de papier à droite où la conversation s'écrit, le portrait de qui parle au bord, les réponses en boutons ; la réponse choisie s'écrit dans la colonne (« › … »).
- **Le labo** : son responsable accueille Line et Carl et demande quoi faire. Pépé Nière au labo de l'Atelier, Abel ou Germaine selon la voie, Jeanne aux Hespérides (`hote`, `hotes`, `accueil`, `accueils` dans `partie.json` ; les répliques types dans `labo_dialogue`). Réponses : étudier une plante, croiser deux plantes, modifier un sachet (avec l'éditeur de génome), ouvrir l'arbre des gènes, rien pour aujourd'hui.
  - Étudier : « Quelle plante ? », une réponse par plante (nom, nom latin, état) ; pas encore étudiée, « On lit ses caractères ? » ; étudiée, la rose des caractères et sa légende dans la colonne, puis ce qui la distingue ; ensuite la croiser, garder de ses graines, modifier ses graines, autre chose.
  - Croiser : « Laquelle porte la fleur ? », « Et le pollen ? » (la première n'est plus proposée), ce qu'on attend des graines, puis « Croiser » ; la variété nouvelle se voit à la grainothèque.
  - Modifier : « Quel sachet ? », puis l'éditeur de génome en 3D ; au retour, le responsable repose sa question.
  - La vignette peinte du geste (`cartes/geste_<id>`) se pose dans la colonne quand on le choisit.
  - La conversation garde son fil d'une réponse à l'autre ; elle se ferme quand on quitte le labo. Le labo par étapes et l'établi 2D du génome (`genome_bench.gd`, `trait_preview.gd`) sont retirés.
- **Le jour du jury** : devant la planche de l'arène, Ève Aluation dit le lieu, la date, la catégorie et le thème, demande quelle plante on présente (une réponse par plante inscrite, avec son état relevé), puis annonce ce que présentait Haute-Culture et le verdict. **[pas encore vu à l'écran]** : aucune capture ni auto-test d'écran ne déclenche encore un jury.
- **Le tirage des cartes** : les deux éventails à gauche, Ève annonce le tirage dans la colonne, « Continuer » est la réponse.
- Auto-test : Carl et pas de « Modifier » au labo de l'Atelier, Jeanne au dernier labo, les réponses, l'étude (rose, nom latin), « Autre chose », le croisement (A, B, prévision), le sachet qui ouvre l'éditeur, la distance et la curiosité au pupitre de l'éditeur ; le tirage dans la colonne d'Ève. Capture : `DENDRO_ATELIER_TALK=<réponse>,…` (« plante:A », « plante:B »).
- **Pas encore** : l'Hôtel de ville (Paul Itique et les demandes), le bilan de la semaine, la grainothèque et les zones restent des fenêtres ; les passer en conversation demande de décider qui y parle.

### 6.18 L'Auberge et les envies d'Ali (2026-12-12)

Idée du propriétaire : un cuisinier qui donne un prétexte aux plantes comestibles, avec des « commandes spéciales » qui rapportent beaucoup ; précisée ensuite : « Ali a besoin d'un bouquet de fleurs jaunes comestibles » ; pas besoin de récolter, il suffit d'avoir cultivé la plante et qu'elle soit en fleur ; une quête annexe pas faisable tout de suite, bonne pour la rejouabilité (graines à la grainothèque, pas toujours, ou au plant surprise).
- **L'Auberge** est un lieu de la carte dès l'acte I (planche `atelier/auberge`). Ali Mentaire s'y présente (« Avec plaisir » ouvre ses envies), puis, à chaque visite, dit ses envies en conversation.
- **Une envie** se décrit par des critères : la couleur des fleurs (« un bouquet de fleurs jaunes comestibles »), la partie qui se mange, parfois « un arbre » (« un arbre fruitier en fleur »). Les espèces qui y répondent viennent de la table `auberge.comestibles` de `partie.json` (couleur des fleurs, parties qui se mangent), **[à sourcer]** dans *Toutes les plantes belles et comestibles* (Ulmer). Aucune règle par espèce.
- **Servie sans récolte** : à chaque fin de semaine, Ali passe ; si une plante de l'atelier d'une espèce qui convient est en fleur (planche en floraison, ou arbre et vivace fleuris), l'envie est servie : crédits et réputation (40 à 50 et 12 à 20, réglages), et une recette pour le carnet d'Ali (« Beignets de fleurs de courgette »). Une ligne au bilan : « Ali est passé prendre… ».
- **La piste sans la réponse** : Ali nomme les espèces que la grainothèque connaît et qui conviennent, et dit combien d'autres restent à découvrir (plant surprise, graines de saison).
- **Une fenêtre large** : seize semaines ; une envie passée s'en va, Ali en a une autre. Deux envies au plus à la fois, tirées selon la partie et le jour.
- Cinq envies pour commencer : fleurs jaunes, fleurs bleues ou violettes, fleurs blanches, pétales roses, un arbre fruitier en fleur.
- Auto-test : espèces de chaque envie, pas d'envie avant la visite, deux envies, la piste, une courgette semée qui fleurit sert l'envie (crédits, réputation, recette), envie remplacée, envie passée, rechargement ; à l'écran, la carte mène à l'Auberge, Ali se présente et dit ses envies.
- **Pas encore** : les recettes peintes en cartes ; des envies liées au génome (« fleurs jaunes avant le 15 avril ») ; l'asphodèle, la capucine et les autres comestibles absents du moteur.

**Les choix décisifs** (2026-12-12, « gains de graines, plants et perks de gènes automatiquement débloqués, différents selon les choix ») : une réponse à un choix du récit peut porter des `gains` (sachets et plants dans la grainothèque, traits ouverts d'office dans l'arbre des gènes), écrits sous la réponse avant de choisir et au journal. Choix B : la Coopérative donne 3 sachets de tomate, 2 de courgette, 2 de haricot, 2 plants de fraisier et ouvre les traits Récolte et Sécheresse ; le Conservatoire donne 2 sachets de sauge sclarée, 2 plants de rosier gallique, un poirier, un pommier et ouvre Couleur des fleurs et Froid. Les choix A, C et D se jouent depuis le 2026-12-20 (`recit.md` §9.1) : leurs gains et leurs effets (places, crédits par semaine, réputation, bons de modification, pondération du jury) sont dans `partie.json`, `recit.choix`.

---

### 6.19 L'encyclopédie (2026-12-12)

**But** : que le joueur ou la joueuse ne soit jamais perdu. Tout ce qu'on a rencontré reste lisible, et chaque nouveauté s'annonce au moment où elle arrive.

- **Cinq rubriques** :
  - *Personnages*, avec leur portrait ;
  - *Lieux* : ceux de la carte déjà ouverts, avec leur planche, plus Haute-Culture ;
  - *Événements* : le Grand Concours, la semaine à l'atelier, les deux lettres du choix B, une entrée par édition ouverte avec sa ville et son jour du jury ;
  - *Plantes* : chaque espèce que l'atelier a eue. La fiche donne le nom commun, le nom latin, la catégorie du moteur, où elle se cultive et chez qui, la date de semis du moteur pour une planche, si elle sert une envie d'Ali et combien la grainothèque en a.
  - *Savoir-faire* (2026-12-14) : le porte-greffe, connu dès le début, puis, après la première taille de Carl (« Tailler » ou « Équilibrer »), les trois tailles, les trois étages d'une branche, les pousses du haut, tailler court ou long, la couronne taillée de travers ; « Les pousses du haut » et « Une couronne taillée de travers » disent aussi ce que le simulateur ne fait pas encore. Faits tirés de *La taille des arbres fruitiers* (Ulmer, p. 16-23, `docs/sources.md`). La fiche d'un fruitier (pommier, poirier, cerisier, prunier) dit en plus ses formes de taille et ce que changeraient quelques porte-greffes ; les arbres du jeu restent des francs. Nouvelle condition « quand » : `action` (une action déjà faite sur une plante).
- **Quand une entrée apparaît** : la condition « quand » est dans les données (`partie.json`, `encyclopedie`). Les conditions possibles sont : le labo atteint, la voie, un lieu déjà visité (Ali après la première visite à l'Auberge), le jury d'une édition passé (Ève et l'équipe de Haute-Culture au jury d'été, Ariane à l'automne, Gilles à l'hiver), ou la voie choisie.
- **L'annonce** : chaque nouvelle entrée s'affiche en haut de l'écran pendant sept secondes, sous le titre « Nouveau dans l'encyclopédie ». Au-delà de trois entrées, l'annonce écrit « et N autres ». Le bouton « Lire » ouvre la fiche. Les nouveautés sont vérifiées à chaque rafraîchissement de l'écran.
- **Le bouton « Encyclopédie »**, dans la barre du bas, porte un point tant qu'une entrée n'a pas été lue. Dans la fenêtre, une entrée non lue est marquée « nouveau ».
- **Sauvegarde** : les entrées annoncées et lues (`encyclo`) et les lieux visités (`visites`).
- **Capture** : `DENDRO_ATELIER_PANNEAU=encyclo[:<entrée>]` ou `encyclo_annonce`.

## 7. Le style

Le style peint au couteau est gardé (validé). Les règles de `canon_visuel.md` §1 (style) et §8 (Line et Carl, références jointes à chaque génération) restent valables. Le canon visuel de notre ville, de Haute-Culture et du concours reste à écrire [ouvert]. La tenue de Line est à revoir [ouvert].

---

## 7 bis. Propositions sur les points à trancher (2026-12-06)

Le propriétaire a demandé des propositions « qu'on ajustera par la suite ». Tout ce qui suit est **[proposition]**, adopté comme base de travail.

| Point | Proposition | Pourquoi |
|---|---|---|
| **Notre ville** | **Clairsève** | claire comme la ville du futur, et la sève de ce qui pousse ; aucun lieu ni jeu connu de ce nom (recherche du 2026-12-06) |
| **Les trois régions** | **les Prés** (la Plaine, facile), **les Coteaux** (le Sud sec, moyenne), **les Cimes** (la Montagne, difficile) | un mot chacun, qu'on comprend sans explication |
| **Haute-Culture** (ex-Concordia) | rivale renommée le 2026-12-08 | jeu de mots sur « haute couture », dans la veine des noms des personnages |
| **L'aîné** | **Carl**, l'aîné patient ; **Line**, la cadette impatiente | colle au contraste de rythme : celui qui plante pour plus tard, celle qui veut voir tout de suite |
| **Line, hors concours** | elle s'occupe des **serres sur les toits** de Clairsève | son domaine (potager, fleurs), un décor futuriste et lumineux |
| **Carl, hors concours** | **arboriste de la ville** : il soigne les arbres des parcs et des rues, et connaît tous les vieux arbres | son domaine (arbres, fruitiers), et la porte vers la catégorie « arbre remarquable » |
| **Le simulateur** | développé par **l'atelier des serres** de Clairsève, là où travaille Line ; il s'appelle simplement « le simulateur » | une origine locale et modeste, qui va avec l'outsider |
| **BIOSEEED** | **abandonné** pour l'instant | pas de logo ni de marque avant une vérification juridique ; le jeu n'en a plus besoin |
| **Le joueur** | **l'opérateur du simulateur** de Clairsève, qui conseille Line et Carl | explique « Aide Line à… » et le titre *Seed Master* |
| **La catégorie d'hiver de Line** | **aromatiques d'hiver** : sauges et romarin en pot, qui restent verts | des espèces déjà dans le moteur (`docs/fleurs/`) |

## 8. Points ouverts

- **Le nom « Concordia »** (remplacé par **Haute-Culture** le 2026-12-08) : il plaisait au propriétaire. C'est aussi le nom d'un lieu du jeu vidéo *Borderlands: The Pre-Sequel* et un nom de lieu courant ; à vérifier (droit et homonymies) avant de le figer.
- Le nom de notre ville (proposé : Clairsève, §7 bis).
- Qui a développé le simulateur dans notre ville (§5).
- Lequel est l'aîné ; le métier ou le rôle de Line et de Carl (proposés au §7 bis).
- Le nombre d'inscriptions par édition et le nombre total de catégories (§3.2).
- La catégorie d'hiver de Line, et le détail de ses fiches (§3.2).
- Les âges qui séparent jeune arbre, arbre mature et arbre remarquable (§3.2).
- Les noms des trois régions, et si elles changent aussi la rivale (§6.5).
- Comment reconnaître la forme de conduite d'un arbre (§6.8) : la piste proposée est à valider.
- Le prix au-dessus du régional, et la fin du jeu.
- La forme de l'arbre des gènes : combien de perks, combien de points ([proposition] au §6.14).
- Les champions de Haute-Culture : apparence (noms proposés dans `recit.md`).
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
- Les formes de conduite des fruitiers (plein vent, gobelet, axe, palmette, éventail, cordon, U) : descriptions et ce qu'elles changent **[à sourcer]** ; le livre de photos du propriétaire servira de référence visuelle, à citer s'il est utilisé.
- Un arbre peut porter plusieurs variétés greffées **[à sourcer]**.
- Les effets de chaque région sur les plantes (§6.5) : besoin en froid des fruitiers, sécheresse, gelées tardives, avantage des résineux en montagne **[à sourcer]**.
- Les paramètres de chaque région : normales climatiques réelles **[à sourcer]**.

---

## Journal des décisions du propriétaire

- **Le récit complet (2026-12-08).** « Un récit d'à peu près cinq heures, logique, avec une progression et un endgame qui permet la rejouabilité, avec une boucle de jeu maîtrisée ; carte blanche sur les noms, les personnages, les concours, les choix. » Proposition : [`recit.md`](recit.md) (trois actes, trois laboratoires, quatre choix, quatre fins, les saisons libres, la carte de Clairsève et de la vallée d'Ambrelune).
- **Trois laboratoires (2026-12-08).** « Une trame qui guide le joueur d'un premier labo à un second plus complet à un dernier qui permet de tout faire ; on échelonne la modif génétique, en capacité et en magnitude » (§6.15, proposition). Le même jour : l'atelier en **parchemin clair** (« l'arbre sur fond vert, ce n'était pas lisible »), l'interface **simplifiée**, les informations secondaires **au survol** (« ça sera moins fouillis »), des **bus de volume** Musique et Bruitages. L'arbre des gènes dessiné : « parfait ».
- **L'arbre des gènes pour une joueuse occasionnelle (2026-12-08).** Cible : « peut-être 50 ans, institutrice, qui aime son temps libre, elle a planté quelques arbres, fait un potager ». Branches Traits, Parentés, Alliances ; Techniques retirées. On **trouve** un trait sur une plante qui le porte ; le joueur malin est « sidéré » que sa création soit une **variété connue** ; pas de borne dure mais un **indicateur de distance à l'espèce**, au-delà duquel la plante est une **curiosité de laboratoire** (non viable, pour le plaisir) ; **hérédité progressive**, on recroise jusqu'à l'intensité voulue (« un procédé réellement utilisé ») ; onglet Modifier **visuel** (§6.14).

- **Pivot vers un jeu léger (2026-12-06).** Après réflexion et des avis autour de lui, le propriétaire juge le récit de la version 2 trop pessimiste, lugubre, malaisant et alambiqué pour des joueurs occasionnels. Il garde les noms, le côté futuriste, le simulateur comme technologie du monde (la mise en abyme) et le style peint. Il demande : Line pour les fleurs, les plantes et le potager ; Carl pour les arbres et les fruitiers ; des domaines séparés (planche et progression différentes) ; un arbre des gènes (perks) commun, pour obliger à faire un peu de tout.
- **Plus de voyage dans le temps (2026-12-06)**, même en version légère : « ça s'arrête là ». Il faut seulement un léger prétexte et une explication à peu près rationnelle de la technologie.
- **Ni dôme ni lignée unique (2026-12-06)** : restes du récit sombre, rejetés pour rester léger.
- **Premier jet de la v3 (2026-12-06)** : une ville du futur où l'on mange des repas de labo et qui redécouvre le jardinage grâce à un vieux cerisier. Écrit puis rejeté le jour même.
- **Le concours (2026-12-06).** « Je n'aime pas ce pitch » : le propriétaire propose plutôt un concours avec une autre ville, sur la beauté ou l'originalité des fleurs, ou un concours botanique. Il aime le nom **Concordia** pour l'une des villes.
- **Concordia et le simulateur (2026-12-06).** Concordia « joue dans la cour des grands » et gagne chaque année le prix de la région ; cette année, notre ville est inscrite ; elle a développé un simulateur, qui peut être un avantage « si c'est bien utilisé ».
- **Plusieurs catégories (2026-12-06).** « Ça peut être plusieurs catégories. » Pour les arbres : jeune arbre, arbre mature, arbre remarquable, meilleure(s) greffe(s), et le verger jugé sur l'espèce, la variété, la floraison (originalité, quantité, durée, précocité), le port de l'arbre (palissage, plein vent, gobelet, etc.) et les fruits (« là on peut vraiment s'amuser »).
- **Choisir sa région (2026-12-06).** Une région choisie au début donne des avantages et des inconvénients selon les plantes, et module la difficulté (toundra difficile, tempéré, alpin…) ; par exemple, les résineux avantagés en alpin.
- **Trois régions, simples (2026-12-06).** « Faudrait trois régions, simple à comprendre. »
- **Formes de conduite (2026-12-06).** Juste des exemples, avec des schémas pour le joueur, inspirés d'un livre de photos du propriétaire : « un vrai enjeu éducatif ». La forme doit être reconnue automatiquement ; la méthode est encore à trouver.
- **Le décor du simulateur (2026-12-06).** Un arrière-plan en fonction de la région, de la saison et de la catégorie, « plutôt qu'un îlot dans le vide ».
- **Propositions sur les points à trancher (2026-12-06).** « Propose-moi quelque chose sur les points à trancher, on ajustera par la suite » : voir §7 bis.
- **Tranche jouable du concours (2026-12-06).** Le propriétaire valide de commencer par une tranche jouable du concours, avant les régions, les formes et les décors.
- **Tranche jouable codée (2026-12-06).** Trois épreuves (sauges, tomates, floraison du verger), un jury tiré du moteur, Concordia notée pareil, un simulateur qui prévoit sous d'autres météos : §3.2 bis.
- **Le concours en quatre phases (2026-12-06).** « Uniquement avec ce qu'on a c'est trop peu pour être amusant. » Un concours se prépare : choisir des plantes pour chaque catégorie, préparer (date du premier semis…), s'occuper des plantes via le simulateur, puis choisir une plante par catégorie parmi toutes celles qu'on a fait pousser pour le jour du concours (§3.2 ter).
- **Structure du jeu (2026-12-06).** Hors concours : croisements, études et modifications génétiques ; une carte pour aller de planche en planche, « un peu comme Bladesong ». Le concours est une composante du mode récit, mais reste jouable seul (§6.9).
- **Structure de Bladesong (2026-12-06).** Le propriétaire a montré la structure de *Bladesong* comme modèle : un cœur (la forge, chez nous le simulateur) et, autour, d'autres planches, enjeux et mécaniques (§6.10).
- **Atelier et semaine en premier (2026-12-06).** Entre le concours en quatre phases et l'atelier, le propriétaire choisit de commencer par l'atelier et la boucle de la semaine (§6.11).
- **Des planches et des icônes (2026-12-06).** « Ajoute des planches pour un peu tout plutôt que des modales vertes par-dessus le labo, une pour le verger, la serre, la grainothèque, des images de Line et Carl sur les modales qui les concernent, et des petites icônes pour toutes les valeurs plutôt qu'uniquement du texte, comme Bladesong. »
- **Plus de peintures fixes (2026-12-06).** « Résous ces problèmes » : peintures qui ne suivent pas l'état réel, grainothèque sans emplacements, fenêtres pour le simulateur, les demandes, le journal et le bilan. Et « revois la planche du menu, qu'elle soit dans le même esprit, colorée, claire ».
- **Le labo et le décor du simulateur (2026-12-07).** « Aller, on dev le labo et on améliore l'arrière-plan du simu » (§6.12, §6.13).
- **Zones, serre, fenêtres floutées (2026-12-07).** « Plutôt qu'un emplacement par plante/arbre, revois les planches pour intégrer des cadres cliquables pour choisir entre verger et forêt (pour Carl) et potager/serre/jardin de fleurs (pour Line) » ; « lors du clic sur le cadre du verger, une modale avec le choix de l'arbre (aperçu 3D, infos, etc.) » ; « les serres seront à coder dans le moteur, tu peux en faire une version simplifiée avec température d'air/humidité contrôlée via curseur » ; le journal : « la planche en arrière-plan et une modale avec effet de flou ».
- **Le nom du jeu : Bloomery (2026-12-08).** « Bloomery ! Parfait top ++ ». Le mot anglais désigne le bas fourneau où l'on obtient la loupe de fer (*bloom*) ; il se lit aussi « le lieu des fleurs », comme *nursery*. C'est l'analogie avec *Bladesong* (docs/jeu/relecture_lexicale.md). L'écran d'intro, l'écran titre et le nom du projet Godot sont renommés ; le dossier de sauvegarde garde son ancien nom pour ne rien perdre. Le dépôt de marque reste à vérifier avant une sortie publique.
- **Noms du récit (2026-12-08).** « Trouve un autre nom pour Concordia dans la même veine que les autres noms. La maire Paule Itique devient le maire Paul Itique. "Le Semeur", "La paillasse", "La station" sont trop connotés IA. Les Hespérides devient Le Jardin des Hespérides. » Concordia devient **Haute-Culture** (« haute couture ») ; le maire s'appelle **Paul Itique** ; le surnom « le Semeur » disparaît ; les actes et les labos portent le nom de leur lieu : l'Atelier des serres, la Coopérative ou le Conservatoire, le Jardin des Hespérides. Dans le jeu, « paillasse » reste le nom du plan de travail du labo.
- **Les trois labos (2026-12-08).** « On attaque les trois labos du récit » : codés comme décrit au §6.15 (données, moteur, état de partie, écran, auto-test).
- **Le carnet et les scènes de passage (2026-12-08).** « Oui, le carnet » : codés comme décrit au §6.15 (cartouche, carnet déplié, coche à la plume, scènes d'arrivée d'Abel ou de Germaine, puis de Jeanne).
- **Les planches des labos (2026-12-09).** « Oui, les planches » : trois planches, car le labo 2 a deux voies (Coopérative, Conservatoire).
- **Le choix B (2026-12-09).** « Oui, le choix B » : deux lettres, une réponse pour toute la partie (§6.15).
- **Les deux carnets (2026-12-09).** « Oui, les deux carnets » : un carnet par voie au deuxième labo, avec ce que le jeu compte déjà (§6.15).
- **Montcimes (2026-12-09).** « Hautvergier => Montcimes » : le terrain de montagne du concours de printemps s'appelle Montcimes.
- **La carte de Clairsève (2026-12-09).** « Oui, la carte » : planche `atelier/carte_clairseve`, bouton « Carte » de l'atelier, un lieu par zone cliquable (`partie.json`, `carte`). Ouverts dès le début : l'Atelier, les jardins de Line, le domaine de Carl, la Grainothèque, l'Hôtel de ville (qui mène aux demandes), le Marché, le Parc des Vieux Arbres, la Gare. Au deuxième labo : la Coopérative ou le Conservatoire, selon le choix B (mène au labo). Au troisième : le Jardin des Hespérides (mène au labo) et le Belvédère. Le Marché, le Parc, la Gare et le Belvédère ne sont pas encore jouables : un clic ouvre une fenêtre qui dit ce qu'on y fera. La carte est posée entière entre les deux barres, sur la planche de l'atelier assombrie.
- **La carte, style simplifié (2026-12-09).** « Essaye un autre style un peu plus "carte" comme Bladesong, j'aime beaucoup la vue d'oiseau mais je pense que c'est trop de détail pour les yeux du joueur » : carte repeinte presque à plat, en grands aplats, un repère par lieu, même disposition.
- **Le Parc des Vieux Arbres (2026-12-09).** Le Parc de la carte devient jouable : cinq vieux arbres fixes qu'on étudie (temps de Carl, trouvailles) et dont on récolte les graines anciennes une fois par an (une variété ancienne à semer) ; le carnet du Conservatoire demande deux traits relevés au Parc et une variété ancienne semée (§6.15). La planche `atelier/parc` reste à peindre.
- **Le Marché (2026-12-09).** Le Marché de Clairsève devient jouable : la récolte va dans la cagette, on la vend au Marché (prix par espèce fixé à la récolte, doublé pour une récolte hors de la pleine saison, réglages de jeu) ou on la livre aux demandes des marchands ; le carnet de la Coopérative vend au Marché au lieu de récolter (§6.15).
- **La carte en plan (2026-12-09).** « La carte ça ne va pas… à la Bladesong c'est ça » (capture d'un plan de ville à l'encre sur parchemin), puis « plus coloré, mais tu as la forme » : la carte devient un plan vu à la verticale, à la plume et à l'aquarelle sur parchemin. Chaque lieu est un médaillon (disque sombre cerclé d'or, étoile) ; au survol, un halo, puis une info-bulle avec le nom et une phrase qui dit ce qu'on y fait (`phrase`).
- **Les concours dans l'atelier (2026-12-09).** « On passe à la suite » : l'édition d'été se joue avec les plantes de l'atelier, en quatre phases (§3.2 ter, Codé).
- **Les éditions d'automne et de printemps (2026-12-09).** « Oui, les éditions » : Sablerive (fruits d'automne, courges) et Montcimes (jeune arbre, fraisiers), ouvertes au deuxième labo ; correction du paillage dans le moteur.
- **Le menu en deux modes (2026-12-09).** « Dans le menu, le standalone labo/arboretum => mode curiosité, qui rassemble les éléments de gameplay indépendants. Comme ça on a le mode récit et le mode curiosité. Moins de distraction user dans le menu principal » : le menu principal n'a plus que Récit (la campagne de l'atelier : Reprendre, Nouvelle partie), Curiosités (l'arboretum, charger un arbre, le concours d'essai, la Mémoire du bois, les planches, chacun avec une phrase), Options et Quitter.
- **Les terrains de concours (2026-12-09).** « On avait des planches lieu du concours je crois » : la planche des Prés (`concours/pres_printemps`) sert au jury de l'édition d'été ; Sablerive et Montcimes sont peintes dans la même composition. Le jour du jury, la fenêtre de choix s'ouvre devant le terrain de l'édition, puis on revient au bilan.
- **Le simulateur à l'heure (2026-12-09).** « La vitesse de lecture dans le simu mets la par défaut à 1j/seconde. Et tu peux aussi ajouter du plus fin, 1h/seconde, avec cycle jour/nuit pour voir relargage co2/o2 » : la vitesse va de 1 h/s à 10 ans/s, 1 jour/s au départ. Sous 1 jour/s, l'heure s'affiche ; le soleil suit sa hauteur réelle à la latitude du site (déclinaison, angle horaire) ; la nuit, la lumière tombe et le décor passe au bleu sombre ; au calque Flux, le CO₂ absorbé et l'O₂ et la vapeur rejetés par les feuilles suivent la lumière, au prorata de sin(hauteur du soleil) rapporté à midi, tandis que la respiration de l'écorce et des racines continue jour et nuit. C'est un découpage horaire du bilan journalier du moteur, pas une photosynthèse calculée heure par heure ; la forme du profil (proportionnel à sin β) est une hypothèse classique **[à sourcer]**. Limite : la respiration nocturne des feuilles n'est pas encore dessinée. Le moteur expose l'heure (`get_day_fraction`), la latitude et la photopériode.
- **Le climat des terrains (2026-12-10).** « Chaque endroit peut représenter un niveau de difficulté supérieur, et Montcimes c'est le max, difficile de tenir le concours quand il fait froid, les plantes ne sont pas toutes adaptées. » Choix : les plantes inscrites sont installées au jardin du concours quelques semaines avant le jury et y vivent son climat (plutôt qu'une parcelle cultivée sur place ou un climat régional). Climats tirés de stations réelles, noms inventés.
- **Terrains repeints (2026-12-10).** « On dirait que les trois planches c'est le même endroit avec des saisons différentes, et je vois des pétouilles comme les gens dans l'eau à Montcimes » : Sablerive (cour d'un mas vue d'en haut, terrasses, rivière à sec) et Montcimes (vallon, pont de pierre, halle au toit de lauzes) repeintes avec des compositions propres et sans personnage ; les Prés gardent la leur.
- **Les thèmes plutôt que le climat (2026-12-10).** « Je pense que tu vas trop loin, je voyais simplement un thème imposé par le lieu et un thème imposé par le jury. Exemple : Montcimes : thème du lieu plante qui fleurit en janvier/hiver, et thème jury : fleurs multiples bleues. » Puis : « Code les thèmes en ce sens et vire le pan de la gare, fais simple. » Le séjour au terrain est retiré ; chaque édition devient un concours à thème du lieu (condition) et thème du jury (tiré chaque année). Aucune espèce du moteur ne fleurit en janvier : Montcimes juge le 12 mars, « avant la fin de l'hiver ».
- **Les cartes de concours (2026-12-10).** « Je vois bien les thèmes de concours sous forme de carte avec un système de tirage, et en fait le lieu juste désactive certaines cartes. » Puis : « Il faut plus de critères, le plus large, le plus haut, le tronc le plus gros en dessous de 10 ans, etc. et faut faire en sorte que les familles désactivent certains critères. Deux cartes par édition. » Et : « Critère symétrie ? Sympa et donne un avantage direct à Haute-Culture. »
- **Les arènes (2026-12-10).** « Au lieu de la gare faudrait sur la carte un endroit Arène des Prés […] et sur les bords de la carte il y aurait arène de Montcimes et arène de Sablerive. » « Vire la gare, ça ne me parle pas, on inscrit direct dans les arènes. » Le pitch : « pour attirer du monde, Paul Itique a ouvert une arène de concours botanique pour attirer du monde en ville » ; l'arène de Clairsève est celle des Prés.
- **La planche de la plante, les graines, les noms latins (2026-12-09).** « Tout l'aspect planche botanique devrait être revu pour être dynamique, c'est-à-dire porter les infos de la plante qu'on observe et globalement être la représentation 2D fixe de notre arbre. Le génome doit pouvoir être modifié de façon à influencer la taille, la forme, le type de feuille, pareil pour les fleurs. Et du coup faudrait avoir un nom latin généré procéduralement à partir du nœud connu le plus proche. » Et : « On édite jamais un arbre, uniquement les graines. »
- **Retours d'un premier test joué (2026-12-09).** « L'éditeur de génome parait absolument pas au même niveau que le simulateur » ; branches secondaires trop fines ; espèce, terrain et nouvelle graine visibles dans le simu en mode récit ; arbre immobile par vent fort ; retour au labo laborieux depuis le simu ; au tirage, bouton Continuer invisible, titres des cartes illisibles, et « un dialogue de récit sur toute la largeur en bas avec Ève Aluation » ; plus de réputation aux concours (« +100 ? ») et un niveau de jardinier ; « s'inscrire à un concours sans avoir de fleurs à présenter, puis ça devrait apparaître dans la liste des objectifs » ; le Marché « incompris, sous-exploité, mal intégré » ; le journal fermé laisse la planche seule. Fait le même jour :
  - **tirage** : Ève annonce la famille et le critère dans un bandeau de dialogue pleine largeur, le bouton Continuer est dans le bandeau ; titres des cartes en or clair (le mode papier les assombrissait) ;
  - **vue 3D d'une plante de l'atelier** (et passages du récit) : ni espèce, ni terrain, ni nouvelle graine ; bouton « ◂ L'atelier » permanent dans la barre du bas, qui ramène sur la planche d'où la plante a été ouverte ;
  - **journal** : le fermer ramène à la planche d'où on l'a ouvert ;
  - **rameaux** : le bois simulé n'était pas en cause (rameaux de 5 mm, charpentières de 6 à 9 mm à 4 ans) ; les fils pointillés étaient la tige peinte dans la texture des bouquets de feuilles, trop fine (2 px) : elle fait maintenant 3 à 6 px ;
  - **vent** : sous 2,5 cm au collet, aucun bois ne pliait dans le modèle mécanique (fréquence propre nulle, aucune flèche, l'arbre figé) ; la tige plie maintenant à partir d'un seuil qui suit le collet (`SAPLING_FLEX_*`, `mechanics.rs`, **[à sourcer]**), sans changer les arbres au collet de plus de 6,25 cm (test `sapling_sway`) ;
  - **réputation et rangs** : demandes +10, concours +100 (première place) ou +30 (deuxième) ; six rangs de jardinier, d'Apprentis jardiniers à Maîtres jardiniers (titres de jardinier, pas d'arbre : choix du propriétaire, 2026-12-22) (`partie.json`, `rangs`, réglages de jeu), affichés sous la réputation et dans le carnet ;
  - **concours** : « S'inscrire au concours » sans plante ; le concours entre au carnet d'objectifs (jury, plantes admises) ; le jour du jury, les plantes inscrites concourent, ou à défaut les plus âgées des plantes admises (au plus trois) ;
  - **Marché** : la cagette est en haut de l'écran (pièces récoltées, commandes livrables ; un clic mène au Marché) ; chaque commande dit son délai, où en est la cagette, quoi faire, et mène à la zone du jardin ; le bilan de la semaine rappelle ce qui peut être livré ;
  - **éditeur de génome** : l'onglet Modifier devient un établi de nuit dans la langue de l'arbre des gènes (`scripts/atelier/genome_bench.gd`) : la double hélice du sachet, une perle par caractère de l'espèce à la couleur de son rameau (pointillée tant qu'elle est à trouver), la réglette du trait (sachet, variété visée, borne de l'espèce, curiosités), l'aperçu avant / après dessiné d'après le moteur, et la modification jouée (la perle glisse, l'hélice s'illumine). Les sept traits ajoutés le même jour s'ouvrent maintenant dans l'arbre des gènes (Fleurs : taille, fleur double ; Feuilles : lobes, taille, dentelure ; Silhouette : hauteur, étalement) et ont leur aperçu (feuille tracée comme sur la planche, fleur à son nombre de pétales, silhouette sur une règle).

- **Marché simplifié (2026-12-10).** « Encore trop complexe à l'écran, on a 6/6 courgettes, des cagettes » ; « le marché c'est juste de la vente de légumes », le revenu de la semaine = plants × productivité individuelle, et la productivité vient de la taille et du nombre de fruits, donc du génome ; « on raisonne en unités de fruits/légumes et on peut afficher le détail pour les curieux ». Fait : la vente de la semaine (§6.15), sans cagette ni commandes. Le même jour, « fais-moi une proposition pour simplifier encore plus » puis « bosse vraiment l'UI et go » : une ligne par espèce au bilan de la semaine, le calibre compris dans le prix d'un fruit (ou dans son poids), les petits fruits et les fruits du verger au kilo, la feuille et le lieu du Marché retirés, les crédits qui montent en haut, le prix sur la fiche de la plante, les plantes gardées pour un concours nommées.