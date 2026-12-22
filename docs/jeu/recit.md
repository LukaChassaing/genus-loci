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
| **Montcimes** | la Montagne | une ville concurrente, dans la vallée alpine : son arène de granit aux galeries de bois reçoit l'Édition de printemps (acte II), en mai, après le gel tardif. Son équipe, menée par Gilles Lacier, connaît le gel par cœur |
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
| **Les Arènes de Sablerive et de Montcimes** | acte II | au bout des routes du Sud et de la montagne, sur les bords de la carte : les Éditions d'automne et de printemps |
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
  - l'**Édition de printemps à Montcimes** : le gel tardif ; floraison, jeunes plants, et « la plus belle couronne » à la place de « meilleure greffe » (le jeu ne greffe pas). Clairsève peut y battre Haute-Culture dans plusieurs catégories.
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
- **Un terrain qui tourne** (les Prés, Sablerive, Montcimes). [proposition, 2026-12-20] La différence entre terrains passe par leur thème du lieu, pas par leur climat (séjour au terrain retiré le 2026-12-09). Un climat par terrain reste une piste possible : le moteur sait décaler le climat d'un lieu (`climate::SiteShift`).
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
- les concours du récit, en quatre phases, avec plusieurs catégories par édition (détail ci-dessous) ;
- le simulateur et ses huit météos ;
- le lecteur de dialogues sur parchemin (`dialogue_box.gd`) ;
- la carte de Clairsève et le Marché : chaque fin de semaine, ce qui est mûr se vend (seed_master.md §6.15) ;
- les climats Prés, Sud et Montagne du moteur ;
- (2026-12-20) les 22 scènes du récit, jouées à leur moment dans la partie ; les choix A, C et D avec leurs effets ; le journal du parcours ; les objectifs de l'acte III, qui ouvrent la Grande Finale ; les trois fins, lues dans son classement (§9).

**À construire, dans l'ordre proposé** :
1. Les **laboratoires 1, 2 et 3** : les gestes, le pas, la borne et la cadence en données ; une modification à pas et à borne donnés dans le moteur (§6.15).
2. Le **carnet d'objectifs** et les **chapitres** : objectifs lus dans le moteur ; scènes de passage, avec le lecteur de dialogues.
3. **La carte de Clairsève**, sur une planche peinte : lieux qui s'ouvrent ; Hôtel de ville, Marché, Parc des Vieux Arbres, Arène des Prés.
4. ~~Les concours branchés sur les plantes de l'atelier~~ : faits (ci-dessous).
5. ~~**Les choix** A à D, avec leurs effets (données), et le journal du parcours.~~ Fait (§9).
6. ~~**Les fins**~~ (faites, §9) ~~et **les saisons libres**~~ (faites, ci-dessous).

7. **Les planches à peindre** (style au couteau, sans texte, Line et Carl sans dérive) :
   - la carte de Clairsève et la carte de la vallée ;
   - le labo de la Coopérative, le Conservatoire, le Jardin des Hespérides ;
   - l'Hôtel de ville, le Marché, le Parc des Vieux Arbres ;
   - les trois terrains de concours ;
   - les portraits de Germaine, Abel, Jeanne, Paul, Rose et Narcisse, Simon et Ève.

**Les concours du récit (codés le 2026-12-20)** (`partie.json`, `concours` ; `atelier_state.gd`) :
- **Les éditions, à leur date** (années comptées depuis l'an 1) :
  - la **Fête des semis**, l'an 1 seulement, le 1er juin aux Prés. Concours local contre « Les jardins familiaux », sans Haute-Culture, avec des récompenses plus petites. Deux catégories : les premiers semis en fleur, la plus belle couronne du verger ;
  - l'**Édition d'été**, les ans 1 et 2 (l'an 2, c'est « l'Édition d'été de l'an 2 »). Catégories : floraison du verger (25 avril), sauges (20 mai), tomates (7 septembre), la catégorie tirée aux cartes (21 juin) ;
  - l'**Édition d'automne à Sablerive**, au deuxième labo. Catégories : la grosse courge (calibre), les fruits d'automne, les graines gardées (seules les plantes nées de graines gardées dans l'atelier), la catégorie tirée ;
  - l'**Édition de printemps à Montcimes**, au deuxième labo, en mai après le gel tardif (id interne `hiver`). Catégories : floraison de printemps, jeunes plants, la plus belle couronne (à la place de « meilleure greffe » : le jeu ne greffe pas ; la couronne la plus régulière, mesure de symétrie du moteur), la catégorie tirée.
- **La Grande Finale**, l'an 3 :
  - toutes les catégories fixes des trois éditions et le thème de l'année, d'avril à septembre ;
  - planche de Haute-Culture au jury, inscription à l'Arène des Prés (la carte n'a pas encore de lieu pour Haute-Culture) ;
  - **le prix du public** : la ville dont les plantes présentées montrent le plus de fleurs ouvertes et de fruits mûrs, toutes catégories réunies ;
  - `finale_result()` donne au récit, une fois toutes les catégories jugées, `jouee`, `total_gagne` (Clairsève devant Haute-Culture au total), `rang`, `prix_public` et le classement des quatre villes.
- **Le thème de l'année** :
  - tiré au début de l'acte III, d'après la graine de la partie, parmi six thèmes : le bleu, le plus petit fruit, le premier fruit mûr de la vallée, une fleur qui n'existait pas, le blanc, l'arbre le plus régulier ;
  - il devient une catégorie de l'été de l'an 2 et de la Finale ;
  - chacun se mesure dans le moteur.
- **Le choix D** :
  - une fois fait, il pondère au jury la note des plantes de Clairsève : fidèle, la justesse (proche de la moyenne de l'espèce) ; audace, l'originalité (loin de la moyenne). En audace, une curiosité ne concourt pas ;
  - le jury lit le choix par `choice_d()` (`recit_choice("d")`), avec les poids de l'option (`recit.choix.d`, « ponderation ») : justesse × (1 − distance) + originalité × distance. La justesse attend l'herbier des variétés réelles, qui n'existe pas encore : d'ici là, c'est la proximité de la moyenne de l'espèce.
- **Les saisons libres**, à partir de l'an 4 :
  - une édition par saison, sans fin : printemps, été, automne, et une Édition d'hiver (la couronne la plus régulière, le plus gros tronc) ;
  - le terrain tourne d'année en année (les Prés, Sablerive, Montcimes) : l'arène, la ville qui reçoit et sa planche changent, pas le climat ;
  - un thème différent chaque année ;
  - Haute-Culture gagne un peu chaque année ;
  - trois défis de saison : une catégorie gagnée sans modifier de génome de l'année, une médaille avec un arbre planté dans la partie, le thème gagné.
- **La Nouvelle saison+** (`new_game_plus()`) : une partie neuve, avec une autre météo. Elle garde l'herbier (les variétés obtenues) et les médailles ; Haute-Culture y est plus forte d'entrée.
- **Pas encore** :
  - un bouton pour lancer la Nouvelle saison+ ;
  - une planche par terrain pour les saisons libres : les arènes existantes servent de repli.

**[ouvert]** Tout ce document attend la validation du propriétaire : noms, personnages, choix, fins, rythme.


## 9. Les scènes écrites et leur présentation (2026-12-12)

**Les scènes** sont dans `godot/data/atelier/recit.json`, dans l'ordre de la partie :
- 22 scènes, les 4 choix ;
- chaque scène a sa planche, son moment, sa condition (voie, choix) et, pour un choix, les options et leur effet de jeu ;
- les 6 scènes jouées les premières (« Les jardiniers de Clairsève » et « L'atelier de Pépé Nière » au début d'une partie neuve, le choix B, l'arrivée au deuxième labo par chaque voie, l'arrivée aux Hespérides) gardent leurs répliques dans `partie.json` (champ `source`) ;
- les 16 autres ont leurs répliques dans `recit.json` ; elles se jouent aussi dans la partie depuis le 2026-12-20 (ci-dessous). Leurs textes restent des **[propositions]**, acceptées pour la v1.

**Le présentateur des scènes** (`godot/scripts/atelier/story_panel.gd`), sur le modèle demandé par le propriétaire (planche à gauche, texte à droite, avec notre propre habillage) :
- la planche du lieu occupe l'écran ;
- à droite, une colonne de papier où la scène s'écrit au fil des clics : narration en italique, « NOM – « réplique » », les lignes passées estompées ;
- le portrait de qui parle est posé au bord de la colonne, à la hauteur de sa réplique ;
- « Continuer » sous la dernière ligne, puis les réponses d'un choix en boutons ;
- les scènes des labos l'utilisent déjà.

**Capture** : `DENDRO_ATELIER_RECIT_DIR=<dossier>` (et `DENDRO_ATELIER_RECIT_SCENE=<id>` pour une seule scène) joue chaque scène et enregistre une image par réplique. L'artefact « Le récit de Bloomery » les rassemble pour la relecture.

**Personnages ajoutés aux scènes** : Paul Itique, Rose et Narcisse Haute-Tige (un portrait chacun depuis le 2026-12-20), Simon Métrie.

### 9.1 Les scènes dans la partie (2026-12-20)

Chaque scène de `recit.json` porte un **déclencheur** (champ `declencheur`, à côté de la prose `quand`). Quand il est rempli, la scène s'ouvre d'elle-même dans le présentateur, une seule fois :
- jamais par-dessus le prologue, le choix B, une scène de labo, une autre scène ou une fenêtre ouverte (le choix de la plante présentée au jury, par exemple) : elle attend ;
- plusieurs scènes dues en même temps passent l'une après l'autre, dans l'ordre de `recit.json` ;
- les dates sont des seuils (« à partir de »), jamais des fenêtres : une semaine sautée ne fait rien manquer ;
- une scène à choix ne compte comme jouée qu'à la réponse ; une partie fermée avant la retrouve.

| Scène | Se joue |
|---|---|
| Clairsève, sur les toits | à la première ouverture de la carte, après le prologue |
| Les petits nouveaux | à partir de la semaine 4 |
| Le labo de l'Atelier | à la première visite au labo, après le prologue |
| La Fête des semis | à partir de la semaine 5, avant le premier jury de l'Édition d'été (Ève explique les concours) |
| Choix A · Les serres ouvertes | après le premier jury de l'Édition d'été de l'an 1 ; sans jury d'été, à partir du 5 juillet de l'an 1 |
| Le verdict de l'été | quand toutes les catégories de l'Édition d'été de l'an 1 sont jugées : le palmarès et le classement réels |
| L'hiver rude | au deuxième labo, à partir du 1er décembre de l'an 1 |
| Choix C · Le budget de Paul | à l'Hôtel de ville, après l'hiver rude et à partir du 15 janvier de l'an 2 ; sans visite, à partir du 15 février |
| Sablerive, en pleine sécheresse | quand toutes les catégories de l'Édition d'automne sont jugées : le palmarès réel |
| Le gel de Montcimes | quand toutes les catégories de l'édition de Montcimes sont jugées : le palmarès réel |
| Le thème de l'année | à l'arrivée au Jardin des Hespérides |
| Choix D · Fidèle ou audacieux | à la visite suivante au labo du Jardin ; sans visite, quatre semaines après le thème |
| La Grande Finale à Haute-Culture | quand la Grande Finale s'ouvre (ci-dessous) |
| Les trois fins | quand la Grande Finale est jugée, selon la fin retenue |

Une partie commencée avant le 2026-12-20 ne rejoue pas les scènes déjà dépassées ; les choix qui restent possibles se posent encore.

Les verdicts ne sont plus écrits d'avance (2026-12-22, retours de la partie solo) : Ève lit le palmarès de chaque catégorie et le classement au total, et les répliques qui suivent dépendent de ce que Clairsève a gagné. Un labo ne s'ouvre pas avant la saison de son acte : l'acte II le 1er septembre de l'an 1, l'acte III le 2 juin de l'an 2 (`pas_avant`).

**Les effets des choix** sont des données (`partie.json`, `recit.choix`) ; tout chiffre est un réglage de jeu :
- **A, ouvrir** : +3 de réputation tout de suite, 6 crédits de billets à chaque fin de semaine (au bilan), une place de moins au potager et une à la serre. Une place retirée mais occupée garde sa plante jusqu'à ce qu'elle parte.
- **A, garder fermé** : 2 plants de rosier de France (rosier gallique), 2 plants de sauge sclarée, le trait Fleur double ouvert.
- **C, la nouvelle serre** : deux places de plus à la serre, 3 sachets de tomate et 3 de courgette, le trait Taille des fleurs. Le moteur n'a ni aubergine ni poivron : la scène le disait, elle dit maintenant tomate et courgette.
- **C, le verger communal** : trois places de plus au verger, 2 plants de prunier et 1 de cerisier, le trait Étalement.
- **D, fidèle** : la justesse pèse 1,5 et l'originalité 0,5 dans la note du jury ; les variétés anciennes du vieux poirier et du vieux pommier du Parc (2 sachets chacune) ; le trait Couleur des fruits.
- **D, audace** : la justesse pèse 0,5 et l'originalité 1,5 ; 2 bons de modification ; les traits Fleur double et Port pleureur.
- Le poids du jury se lit par `jury_weights()` (1 et 1 tant que D n'est pas fait) ; c'est le concours qui l'applique.

**Le journal du parcours** : chaque réponse s'écrit au journal (« choix C, « Le budget de Paul » : la nouvelle serre de Line ») ; en haut du journal, « Le parcours » liste les choix A à D faits.

**L'acte III et la Grande Finale.** Le labo du Jardin des Hespérides a désormais son carnet (réglages de jeu) :
- répondre à Jeanne (choix D) ;
- obtenir trois variétés modifiées dans l'éditeur de génome ;
- obtenir une variété marquée à deux écarts-types sur un trait ;
- gagner une médaille à un concours.

Quand tout est coché et que l'an 3 est commencé (1er mars), la Grande Finale s'ouvre : une ligne au bilan et au journal, puis la scène « La Grande Finale à Haute-Culture ». `finale_open()` le dit au concours.

**Les fins**, dans cet ordre, la première qui convient (`partie.json`, `recit.fins`) :
1. **Le Grand Prix** : Clairsève devant Haute-Culture au total de la Grande Finale ;
2. **Le Conservatoire de la vallée** : la voie du Conservatoire, le choix D « fidèle », et 8 variétés ;
3. **Le Prix du public** : sinon.

Le classement se lit par `finale_result()` : {} tant que la Finale n'est pas jugée, puis `{jouee, clairseve, haute_culture, rang, prix_public, total_gagne, classement…}` (l'édition `finale` du concours, §8). Un repli, en attendant ce qui manque :
- **[repli]** l'herbier des variétés réelles n'existe pas encore : les « 8 variétés » de la fin du Conservatoire comptent les variétés obtenues sans curiosité (croisement, modification, variété ancienne) ;
- le prix du public existe (§8), mais la fin « Le Prix du public » reste la fin par défaut d'une Grande Finale perdue : `recit.fins` ne lit pas encore `prix_public`.

**Pas encore** :
- l'herbier des variétés réelles (voir le repli) ;
- les visiteurs des serres ouvertes dans les scènes suivantes (§5, choix A) ;
- la carte de la vallée est peinte (`atelier/carte_vallee`, 2026-12-20) mais n'a pas encore d'écran (le Belvédère).

**Peints le 2026-12-20** : les jardins de Haute-Culture (`atelier/haute_culture`, planche de `finale_ouverture` ; l'arène reste `concours/haute_culture`), les portraits séparés de Rose et de Narcisse (`personnages/rose_haute_tige`, `personnages/narcisse_haute_tige`).
