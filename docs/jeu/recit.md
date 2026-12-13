# Le récit de *Bloomery* [proposition, 2026-12-08]

Demande du propriétaire : « un récit qui tient sur à peu près cinq heures de jeu, logique, avec une progression et un endgame qui permet la rejouabilité, avec une boucle de jeu maîtrisée. Carte blanche sur les noms, les personnages, les concours, les choix du joueur. » La carte de Clairsève et de la vallée sert de support.

Ce document prolonge `seed_master.md` (le pitch §1, le concours §3, les héros §4, le simulateur §5, la trame en trois laboratoires §6.15) sans le contredire. Tout est **[proposition]** tant que le propriétaire ne l'a pas validé. Aucun nom de lieu réel : les noms ci-dessous sont inventés **[à vérifier : qu'aucun ne désigne un lieu réel connu]**.

---

## 1. En une phrase

Trois années de concours dans la vallée d'Ambrelune : Clairsève, petite ville armée d'un simulateur, apprend la sélection des plantes de laboratoire en laboratoire, choisit ses alliés et sa manière de faire, puis va battre Haute-Culture chez elle, à la Grande Finale.

## 2. Le joueur et les personnages

Une fiche par personnage, avec son portrait : [`personnages/`](personnages/README.md).

**Le joueur** est **l'opérateur du simulateur** de Clairsève (§5 de `seed_master.md`). On ne le voit jamais : Line et Carl lui parlent (« Aide Line à… »).

| Personnage | Qui | Rôle dans le jeu |
|---|---|---|
| **Line** | une des deux jardiniers de Clairsève, la cadette, vive et impatiente | potager, fleurs, plantes ; cycles courts |
| **Carl** | l'autre jardinier de Clairsève, l'aîné, chaleureux et patient | arbres, fruitiers ; cycles longs |
| **Paul Itique** | le maire de Clairsève, enthousiaste et un peu brouillon | pour attirer du monde en ville, il ouvre l'Arène des Prés et inscrit Clairsève au Grand Concours ; la ville paie le labo et le simulateur de l'Atelier ; il tient le budget (choix de l'acte II) |
| **Germaine Ation** | l'ancienne grainetière, mémoire des variétés anciennes | voie du Conservatoire (acte II) ; les trouvailles dans les vieux arbres |
| **Abel Yeille** | l'apiculteur qui dirige la coopérative maraîchère | voie de la Coopérative (acte II) ; les ruches, le marché |
| **Jeanne Étique** | la directrice du Jardin des Hespérides, savante et malicieuse | le grand laboratoire (acte III) ; les curiosités, les Parentés |
| **Rose et Narcisse Haute-Tige** | les champions de Haute-Culture, jumeaux crâneurs mais fair-play | les rivaux ; Rose pour les fleurs et le potager, Narcisse pour le verger |
| **Simon Métrie** | le jardinier en chef de Haute-Culture, maître du style symétrique | il parle peu ; il a gagné vingt ans de suite |
| **Ève Aluation** | la présidente du jury de la vallée | elle annonce les thèmes de l'année et les verdicts |
| **Pépé Nière** | le vieux pépiniériste propriétaire de l'Atelier des serres, grand ami de Paul Itique | il prête son atelier à Line et Carl pour le concours et garde la paillasse : c'est lui qui tient le labo de l'Atelier |
| **Ali Mentaire** | le cuisinier de l'Auberge, gourmand et généreux | ses envies : des plantes comestibles en fleur, contre crédits, réputation et recettes |

**Des noms qui jouent sur les mots** (demande du propriétaire, « comme fait Ankama dans *Dofus* ») : chaque nom se lit comme un mot lié au rôle. Line et Carl restent tels quels (Linné, §1 de `seed_master.md`).

| Nom | Se lit | Pourquoi | Variantes en réserve |
|---|---|---|---|
| Paul Itique | politique | le maire | — |
| Germaine Ation | germination | la grainetière des variétés anciennes | Mémé Moire (mémoire) |
| Abel Yeille | abeille | l'apiculteur de la coopérative | Paul Len (pollen) |
| Jeanne Étique | génétique | la directrice du grand laboratoire | Gene Ethic |
| Narcisse et Rose Haute-Tige | narcissique ; une « haute tige » (un arbre à grand tronc, et un air de grand monde) | les jumeaux crâneurs de Haute-Culture | — |
| Simon Métrie | symétrie | le jardinier en chef de Haute-Culture, maître du style symétrique | — |
| Haute-Culture (la ville rivale) | haute couture | la championne élégante, aux jardins taillés à la perfection ; les jumeaux Haute-Tige en sont la famille en vue | Gloriette (un kiosque de jardin, et la gloire) |
| Ève Aluation | évaluation | la présidente du jury | Judith Hérie (?) |

Ton (§1 de `seed_master.md`) : léger, lumineux, une rivalité sportive. Personne n'est méchant. Haute-Culture est une rivale qu'on respecte : la barre à franchir.

## 3. Le monde, sur la carte

### 3.1 La vallée d'Ambrelune (carte régionale)

La vallée relie les villes du concours. Chaque édition a lieu sur un **terrain** dont le climat est un climat du moteur :

| Lieu | Climat du moteur | Rôle |
|---|---|---|
| **Clairsève** | les Prés | notre ville, sur ses toits-jardins |
| **Haute-Culture** | les Prés | la championne : sa grande arène de marbre blanc, entourée de jardins à la française, reçoit la Grande Finale (acte III) |
| **Les Prés de la Fête** | les Prés | l'Arène des Prés, aux portes de Clairsève : un grand amphithéâtre neuf, en pierre claire, avec des verrières au-dessus des gradins ; Paul Itique l'a fait construire pour attirer du monde en ville. Elle reçoit l'Édition d'été (acte I) |
| **Sablerive** | le Sud (collines sèches) | une ville concurrente, au bout de la route du Sud : son arène de grès ancienne, aux voiles tendues sur les gradins, reçoit l'Édition d'automne (acte II). Son équipe, menée par Ariane Dité, ne jure que par les plantes qui savent avoir soif |
| **Montcimes** | la Montagne | une ville concurrente, dans la vallée alpine : son arène de granit aux galeries de bois reçoit l'Édition d'hiver (acte II), la plus dure : presque rien ne fleurit en mars. Son équipe, menée par Gilles Lacier, connaît le gel par cœur |
| **Le Jardin des Hespérides** | les Prés, sur la colline | le grand laboratoire (acte III) |

### 3.2 Clairsève (carte de la ville, à la manière de *Bladesong*)

Une carte peinte sur parchemin, dont les lieux s'ouvrent au fil du récit. Chaque lieu est une **planche** (une scène peinte, §6.11).

| Lieu | Ouvert à | Ce qu'on y fait |
|---|---|---|
| **L'Atelier des serres** (le cœur) | prologue | le simulateur ; le labo de l'Atelier (laboratoire 1) ; « Finir la semaine » |
| **Les Jardins de Line** (toits-terrasses) | prologue | potager, serre, jardin de fleurs |
| **Le Domaine de Carl** (sur la pente) | prologue | verger, forêt |
| **La Grainothèque** | prologue | graines, plants, variétés |
| **L'Hôtel de ville** | acte I | les demandes des habitants, le budget (choix de l'acte II) |
| **Le Marché** | acte I | la vente de la semaine : ce qui mûrit se vend (crédits) ; elle se lit au bilan de la semaine, ce n'est pas un lieu de la carte |
| **Le Parc des Vieux Arbres** | acte I | les trouvailles : des traits rares sur de très vieux arbres ; leurs graines anciennes (codé, seed_master.md §6.15) |
| **La Coopérative** et ses ruchers | acte II, voie A | le labo de la Coopérative (laboratoire 2, voie A) |
| **Le Conservatoire** (la vieille réserve de graines sous la bibliothèque) | acte II, voie B | le labo du Conservatoire (laboratoire 2, voie B) |
| **L'Arène des Prés** | acte I | l'arène de concours botaniques ouverte par Paul Itique, aux portes de Clairsève : on y inscrit ses plantes à l'Édition d'été |
| **Les Arènes de Sablerive et de Montcimes** | acte II | au bout des routes du Sud et de la montagne, sur les bords de la carte : les Éditions d'automne et d'hiver |
| **Le Belvédère** | acte III | la vue sur la vallée ; on y voit le Jardin des Hespérides et Haute-Culture |

### 3.3 Les villes du concours (2026-12-12)

Demande du propriétaire : des arènes à la mesure de l'événement (sur le modèle des grands amphithéâtres antiques, celle de Clairsève modernisée puisqu'elle vient d'ouvrir), une arène à Haute-Culture, Sablerive et Montcimes comme villes concurrentes, ce qui explique qu'on change d'arène à chaque édition, et d'autres concurrents pour le lore.
- **Le Grand Concours de la vallée** tourne de ville en ville : chaque édition se tient dans l'arène d'une ville qui concourt elle aussi. La ville hôte accueille les équipes le jour du jury (`accueil_jury` dans `partie.json`), puis Ève Aluation ouvre le jury.
- **Les équipes** : Clairsève (Line et Carl, Paul Itique), Haute-Culture (Rose et Narcisse Haute-Tige, Simon Métrie), Sablerive (menée par **Ariane Dité**, « aridité », spécialiste des plantes de sécheresse), Montcimes (menée par **Gilles Lacier**, « glacier », spécialiste du gel et des floraisons tardives).
- **Les planches** des quatre arènes (`art/concours/`) : `arene_pres` (Clairsève, neuve, pierre claire et verrières), `sablerive` (grès ocre, voiles de couleur, oliviers), `montcimes` (granit, galeries de bois, sommets enneigés), `haute_culture` (marbre blanc, dorures, jardins à la française ; la Grande Finale).
- **Au classement** (2026-12-12) : les trois villes rivales concourent à chaque jury (`concours.equipes` dans `partie.json`). Chacune cultive les entrées de la catégorie avec ses propres graines et ses atouts génétiques (Sablerive : +1 écart-type de résistance à la sécheresse, un peu moins de vigueur ; Montcimes : +1 de résistance au froid, une floraison plus tardive ; Haute-Culture : sans atout, mais elle taille ses arbres en hiver), et présente sa meilleure plante. Le climat de l'édition, simulé par le moteur, décide : aucun bonus de note. Ève Aluation juge toutes les éditions ; son verdict donne la place de Clairsève et le classement des quatre villes ; le journal et le total de l'édition les gardent. Atouts : réglages de jeu.

## 4. La boucle de jeu, maîtrisée

Trois boucles emboîtées. Chacune a un but visible et une fin nette.

1. **La semaine (2 à 3 minutes).** On lit le carnet d'objectifs et les demandes. Line et Carl ont chacun 6 unités de temps. On sème, soigne, taille, récolte. Au labo, on étudie, croise ou modifie. On projette au simulateur. On clique « Finir la semaine », puis vient le bilan.
2. **La saison (12 à 13 semaines, environ 30 minutes).** Une saison mène à une **édition du concours**, en quatre phases (§3.2 ter de `seed_master.md`) :
   - s'inscrire et choisir ses plantes ;
   - préparer ;
   - cultiver en suivant le simulateur ;
   - le jour du jury.
   Les saisons creuses se passent vite : « Passer jusqu'au printemps » avance les semaines d'hiver sans rien à faire.
3. **L'acte (environ 1 h 30).** Un laboratoire, un carnet d'objectifs, deux éditions. L'acte se ferme sur une scène de dialogue et un choix.

Le **temps de jeu visé** (environ 25 semaines par heure, l'hiver accéléré) :

| Partie | Temps de jeu | Temps du jeu |
|---|---|---|
| Prologue | 15 min | 4 semaines (mars de l'an 1) |
| Acte I · L'Atelier des serres | 1 h 15 | printemps et été de l'an 1 |
| Acte II · La Coopérative ou le Conservatoire | 1 h 30 | automne de l'an 1 au printemps de l'an 2 |
| Acte III · Le Jardin des Hespérides | 1 h 30 | été de l'an 2 au printemps de l'an 3 |
| La Grande Finale | 30 min | été de l'an 3 |

## 5. Le récit, acte par acte

### Prologue · L'inscription (15 min)

- Line et Carl sont les jardiniers de Clairsève : ils entretiennent les parcs, les massifs et les arbres de la ville. Ils n'ont ni serre ni labo.
- **En jeu** (2026-12-13) : une partie neuve s'ouvre sur la scène « Les jardiniers de Clairsève », au Parc des Vieux Arbres, puis enchaîne « L'atelier de Pépé Nière », dans l'atelier (`partie.json`, `prologue`). Chaque scène se joue une fois, dans le présentateur de scènes ; une partie quittée entre les deux ne rejoue que la seconde, une partie commencée avant n'en rejoue aucune. Les annonces de l'encyclopédie attendent la fin de la seconde scène.
- Pour attirer du monde en ville, Paul Itique a ouvert l'Arène des Prés, une arène de concours botaniques aux portes de Clairsève. Il annonce à Line et Carl, au Parc des Vieux Arbres, qu'il a inscrit la ville pour la première fois au Grand Concours de la vallée et qu'ils seront l'équipe de botanique.
- L'Atelier des serres est celui de **Pépé Nière**, vieux pépiniériste et grand ami de Paul. Comme Paul engage la ville dans le concours, Pépé prête son atelier : les serres à Line, la terrasse du verger à Carl. La ville paie la paillasse et le simulateur [proposition : qui paie le simulateur n'est pas encore décidé]. Pépé garde la paillasse : c'est lui qui tient le labo de l'Atelier.
- **Ce qu'on apprend** : la semaine, le temps de Line et Carl, semer une tomate, tailler un merisier, projeter au simulateur.
- Premier passage par la carte de Clairsève : l'Atelier, les Jardins de Line, le Domaine de Carl, la Grainothèque.
- **Fin** : Rose et Narcisse Haute-Tige passent « voir les petits nouveaux ». Ils sont moqueurs, mais polis.

### Acte I · L'Atelier des serres (laboratoire 1 : Étudier, Croiser)

- **Le labo de l'Atelier**. On lit une plante, on croise deux plantes de la même espèce, on sème la variété, on recroise.
- **Carnet d'objectifs** : étudier deux plantes ; réussir un croisement ; faire fleurir une variété obtenue ; accomplir deux demandes ; s'inscrire au concours d'été.
- **Les lieux qui s'ouvrent** : l'Hôtel de ville, le Marché, le Parc des Vieux Arbres, l'Arène des Prés.
- **Les concours** :
  - la **Fête des semis** de Clairsève, un concours local pour apprendre les quatre phases, sans Haute-Culture ;
  - l'**Édition d'été aux Prés de la Fête** (sauges, tomates, floraison du verger : la tranche jouable actuelle). Elle est réglée pour qu'on la perde au total la première fois, avec une médaille possible : prix du public ou jeune arbre.
- **Le choix A · « Les serres ouvertes ».** La semaine qui suit le verdict, la vallée veut voir où poussent les plantes de Clairsève. Paul propose d'ouvrir les serres de Pépé au public, avec un billet à l'entrée (choix du propriétaire, 2026-12-12 ; l'ancien choix A, l'échange proposé par Rose, est abandonné).
  - **Ouvrir** : 6 crédits de billets chaque semaine et 3 points de réputation tout de suite, mais le potager et la serre perdent chacun une place pour l'allée des visiteurs. Les visiteurs reviennent dans les scènes suivantes.
  - **Garder fermé** : toutes les places restent ; Pépé, soulagé, confie ses vieilles boutures (2 plants de rosier gallique, 2 sachets de sauge sclarée, le trait Fleur double).
  - Réglages (6 crédits, 3 points, une place de chaque côté) : des propositions de jeu, pas des faits.
- **La fin d'acte · le choix B · « Qui nous ouvre sa porte ? ».** Deux lettres arrivent le même jour.
  - **La Coopérative** (Abel Yeille) prête son labo, au milieu des ruchers. Voie **utile et nourricière** : potager, rendement, pollinisation.
  - **Le Conservatoire** (Germaine Ation) ouvre la vieille réserve de graines. Voie **de la mémoire et de la beauté** : variétés anciennes, vieux arbres, couleurs.
  - Une seule porte s'ouvre. C'est la grande bifurcation de la partie, et une raison d'en refaire une.

### Acte II · La Coopérative ou le Conservatoire (laboratoire 2 : + Modifier, à petits pas)

- **Le labo** : celui de la Coopérative ou celui du Conservatoire. Modifier arrive, à **un demi-cran** par modification, **sans jamais quitter l'espèce** (±2 écarts-types), **une fois par semaine** (§6.15).
- **Voie A · la Coopérative**
  - Carnet : modifier une lignée de tomates ; nourrir le Marché (récoltes) ; ouvrir l'Alliance **Pollinisation** (les ruches augmentent la nouaison du verger) ; accomplir trois demandes.
  - Abel enseigne : « une plante, c'est d'abord ce qu'elle donne ».
- **Voie B · le Conservatoire**
  - Carnet : relever deux traits rares sur les vieux arbres du Parc (trouvailles) ; faire revivre une variété ancienne (semer des graines récoltées sur un vieil arbre) ; ouvrir la Parenté **Rosiers** ; accomplir trois demandes.
  - Germaine enseigne : « une variété, c'est une histoire qu'on garde ».
- **Commun aux deux voies** :
  - l'**hiver rude**, puis un **gel tardif** au printemps de l'an 2. Le simulateur l'annonce sous plusieurs météos ; la résistance au froid devient décisive ;
  - le **choix C · « Le budget de Paul »** : la ville peut payer **une nouvelle serre** (deux places de plus pour Line, la serre chauffée) ou **un verger communal** (trois places de plus pour Carl, de jeunes arbres). Le style de jeu en dépend.
- **Les concours** :
  - l'**Édition d'automne à Sablerive** : la sécheresse ; grosse courge, fruits d'automne, graines gardées ;
  - l'**Édition de printemps à Montcimes** : le gel tardif ; floraison, jeunes plants, meilleure greffe. Clairsève peut y battre Haute-Culture dans plusieurs catégories.
- **La fin d'acte** : Jeanne Étique, qui a suivi Clairsève, l'invite au Jardin des Hespérides.

### Acte III · Le Jardin des Hespérides (laboratoire 3 : tout)

- **Le labo du Jardin des Hespérides**, le plus complet. Modifier d'**un cran**, jusqu'à la borne de l'espèce et **au-delà** : les curiosités de laboratoire (§6.14). Deux modifications par semaine. Les Parentés et les Alliances, quand elles seront codées.
- **Le thème de l'année** : Ève Aluation le tire au début de l'acte. Il **change à chaque partie** : « le bleu », « le plus petit fruit », « le premier fruit mûr de la vallée », « une fleur qui n'existait pas »…
- **Le choix D · « Fidèle ou audacieux ».** Jeanne montre la vitrine des curiosités et demande : « Que voulez-vous présenter à la vallée ? »
  - **Fidèle au vivant** : on vise les variétés réelles (l'herbier des variétés, « votre création existe déjà »). Le jury récompense la justesse ; une fin possible : le Conservatoire de la vallée.
  - **Audace** : on présente une variété nouvelle, au plus près de la borne de l'espèce. Le prix d'originalité compte plus, et le risque aussi.
- **Les concours** : l'**Édition d'été de l'an 2** (préparation), puis la **Grande Finale à Haute-Culture** (été de l'an 3) : toutes les catégories, sur le terrain de la championne.

### La Grande Finale (30 min)

- Quatre phases, sur une saison entière, avec toutes les plantes et toutes les variétés des trois ans. C'est le moment où la boucle se maîtrise : choisir où s'inscrire, et tomber juste le jour du jury grâce au simulateur.
- **Les fins** (lues dans le classement et les choix) :

| Fin | Condition | Ce qu'on voit |
|---|---|---|
| **Le Grand Prix** | Clairsève devant Haute-Culture au total | la fête sur les toits de Clairsève ; Simon Métrie serre la main de Line et Carl |
| **Le Conservatoire de la vallée** | voie B, choix D « fidèle », et 8 variétés réelles dans l'herbier | Clairsève devient la gardienne des semences de la vallée |
| **Le Prix du public** | perdre au total, gagner le prix du public | une défaite heureuse : « l'an prochain » |

## 6. L'endgame : « Les saisons libres »

Après la Finale, le jeu continue, **une édition par saison, sans fin**. La boucle reste maîtrisée parce que chaque édition a un but nouveau :
- **Un thème de l'année différent** chaque année, tiré dans une liste qui grandit.
- **Un terrain qui tourne** (Prés, Sud, Montagne) : des climats différents dans le moteur, donc des stratégies différentes.
- **Haute-Culture apprend** : chaque année, ses entrées gagnent un peu. On peut tenir le titre, pas le garder sans effort.
- **L'herbier des variétés réelles** est une collection à compléter (§6.14), de même que l'arbre des gènes, les curiosités et les médailles par catégorie.
- **Les défis de saison** : par exemple « gagner une édition sans modifier un seul génome », ou « une médaille avec un arbre planté dans la partie ».

**Rejouer.** Une nouvelle partie offre :
- l'autre voie de l'acte II (Coopérative ou Conservatoire) ;
- l'autre réponse à Rose, qui change l'acte III ;
- l'autre budget de Paul, qui change le jeu ;
- l'autre philosophie à l'acte III, qui change la fin ;
- des météos tirées au hasard et un thème de l'année différent.

Une **Nouvelle saison+** garde l'herbier et les médailles et recommence le récit, avec une Haute-Culture plus forte d'entrée.

## 7. Les choix, résumés

| Choix | Moment | Options | Effet de jeu | Effet de récit |
|---|---|---|---|---|
| A · Les serres ouvertes | la semaine après le concours d'été, acte I | ouvrir / garder fermé | 6 crédits par semaine et 3 de réputation, deux places de Line en moins / toutes les places et les boutures de Pépé | des visiteurs à l'Atelier / Pépé reste maître de ses serres |
| B · Qui nous ouvre sa porte ? | fin de l'acte I | Coopérative / Conservatoire | le laboratoire 2, ses objectifs, la première Alliance ou Parenté | voie utile / voie de la mémoire ; deux lieux de la carte |
| C · Le budget de Paul | hiver de l'acte II | nouvelle serre / verger communal | places en plus pour Line ou pour Carl | qui la ville met en avant |
| D · Fidèle ou audacieux | acte III, au Jardin des Hespérides | fidèle / audace | pondération du jury (justesse ou originalité) | fin du Conservatoire possible |

Seize parcours (2 × 2 × 2 × 2) et trois fins. Le jeu peut afficher le parcours suivi dans le journal.

## 8. Ce que le jeu a déjà, ce qu'il faut construire

**Déjà là** :
- l'atelier et la semaine ;
- les demandes et les réussites ;
- le labo à onglets, l'arbre des gènes, les curiosités ;
- la tranche du concours d'été ;
- le simulateur et ses huit météos ;
- le lecteur de dialogues sur parchemin (`dialogue_box.gd`) ;
- la carte de Clairsève et le Marché : chaque fin de semaine, ce qui est mûr se vend (seed_master.md §6.15) ;
- les climats Prés, Sud et Montagne du moteur.

**À construire, dans l'ordre proposé** :
1. Les **laboratoires 1, 2 et 3** : les gestes, le pas, la borne et la cadence en données ; une modification à pas et à borne donnés dans le moteur (§6.15).
2. Le **carnet d'objectifs** et les **chapitres** : objectifs lus dans le moteur ; scènes de passage, avec le lecteur de dialogues.
3. **La carte de Clairsève**, sur une planche peinte : lieux qui s'ouvrent ; Hôtel de ville, Marché, Parc des Vieux Arbres, Arène des Prés.
4. **Les concours branchés sur les plantes de l'atelier**, en quatre phases, et le calendrier des éditions par terrain.
5. **Les choix** A à D, avec leurs effets (données), et le journal du parcours.
6. **Les fins** et **les saisons libres** (thèmes de l'année, Haute-Culture qui apprend, défis).
7. **Les planches à peindre** (style au couteau, sans texte, Line et Carl sans dérive) :
   - la carte de Clairsève et la carte de la vallée ;
   - le labo de la Coopérative, le Conservatoire, le Jardin des Hespérides ;
   - l'Hôtel de ville, le Marché, le Parc des Vieux Arbres ;
   - les trois terrains de concours ;
   - les portraits de Germaine, Abel, Jeanne, Paul, Rose et Narcisse, Simon et Ève.

**[ouvert]** Tout ce document attend la validation du propriétaire : noms, personnages, choix, fins, rythme.


## 9. Les scènes écrites et leur présentation (2026-12-12)

**Les scènes** sont dans `godot/data/atelier/recit.json`, dans l'ordre de la partie :
- 22 scènes, les 4 choix ;
- chaque scène a sa planche, son moment, sa condition (voie, choix) et, pour un choix, les options et leur effet de jeu ;
- les 6 scènes déjà jouées dans la partie (« Les jardiniers de Clairsève » et « L'atelier de Pépé Nière » au début d'une partie neuve, le choix B, l'arrivée au deuxième labo par chaque voie, l'arrivée aux Hespérides) gardent leurs répliques dans `partie.json` (champ `source`) ;
- les 20 autres sont des **[propositions]** à valider.

**Le présentateur des scènes** (`godot/scripts/atelier/story_panel.gd`), sur le modèle demandé par le propriétaire (planche à gauche, texte à droite, avec notre propre habillage) :
- la planche du lieu occupe l'écran ;
- à droite, une colonne de papier où la scène s'écrit au fil des clics : narration en italique, « NOM – « réplique » », les lignes passées estompées ;
- le portrait de qui parle est posé au bord de la colonne, à la hauteur de sa réplique ;
- « Continuer » sous la dernière ligne, puis les réponses d'un choix en boutons ;
- les scènes des labos l'utilisent déjà.

**Capture** : `DENDRO_ATELIER_RECIT_DIR=<dossier>` (et `DENDRO_ATELIER_RECIT_SCENE=<id>` pour une seule scène) joue chaque scène et enregistre une image par réplique. L'artefact « Le récit de Bloomery » les rassemble pour la relecture.

**Personnages ajoutés aux scènes** : Paul Itique, Rose et Narcisse Haute-Tige (un portrait commun), Simon Métrie.

**Pas encore** :
- les 20 scènes proposées ne se déclenchent pas encore dans la partie ;
- la planche des jardins de Haute-Culture (Grande Finale) est à peindre ;
- un portrait séparé pour Rose et pour Narcisse.
