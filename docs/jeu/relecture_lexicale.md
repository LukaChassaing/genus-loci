# Relecture lexicale et chasse aux tics (2026-12-08)

Passe sur le texte vu par le joueur ou la joueuse, le récit et la doc de conception. But : un mot pour une chose, des phrases simples, moins de tournures « générées ». Rien n'est committé. Les noms (personnages, lieux, Concordia, titre du jeu) sont **proposés, pas appliqués**.

## 1. Bilan général

Le texte de l'atelier est déjà sobre : phrases courtes, tutoiement constant, vocabulaire stable. Les tics de modèle de langage sont rares. Ils se concentrent sur quelques bulles du laboratoire et dans la doc. Le mode Récit (« la Mémoire du bois », 1801-2026) a un autre registre : littéraire, en vouvoiement, avec beaucoup de phrases-chocs. J'ai harmonisé ses consignes d'interface, mais pas ses dialogues (voir §5).

Les données (`partie.json`, `arbre_genes.json`, `edition_ete.json`) et `data/heredity.ron` sont propres : aucun changement. Comme `heredity.ron` n'a pas été modifié, le test Rust n'avait pas besoin d'être relancé.

## 2. Changements faits, par fichier

**`godot/scripts/atelier/atelier_screen.gd`** (5 chaînes)
- Arbre des gènes, aide : « On ne crée pas un trait, on le trouve : quand le labo étudie une plante qui porte un trait de façon marquée… » → « Un trait se trouve sur une plante : quand le labo étudie une plante qui le porte de façon marquée… » (on enlève l'effet « pas X, on Y »).
- Jauge de distance : « Au-delà, ce n'est plus vraiment l'espèce : une curiosité de laboratoire, qu'on garde dans la vitrine du labo, sans graines. » → « Au-delà, on sort de l'espèce : c'est une curiosité de laboratoire, gardée dans la vitrine du labo, sans graines. »
- Avertissement de curiosité : « Elle rejoindra la vitrine du labo, pour le plaisir, mais sans graines : on ne la sème pas, on ne la plante pas. » → « Elle ira dans la vitrine du labo, sans graines : on ne pourra ni la semer ni la planter. » Le mot « curiosité » est gardé, car l'auto-test le cherche.
- Onglet Modifier : « Modifier le génome, c'est copier dans une lignée la variante d'un gène qu'on a trouvée ailleurs : on obtient une variété nouvelle… » → « Modifier le génome copie une variante de gène trouvée sur une autre plante. On obtient une nouvelle variété… ». La joueuse ne voyait « lignée » qu'ici : partout ailleurs, c'est « variété ».

- Projection : « Le %s (avenir médian) » → « Le %s (avenir typique) ». « Médian » est un mot de statisticien.

**`godot/scripts/concours/contest_screen.gd`** (3 chaînes) : « entrée » est un calque de l'anglais *entry*.
- « Ton entrée » → « Tes choix ».
- « Le simulateur fait pousser ton entrée… » → « …fait pousser ta plante… ».
- « Entrée modifiée : relance une prévision. » → « Choix modifiés : relance une prévision. »

**`godot/scripts/atelier/atelier_state.gd`** (1 chaîne)
- « Déjà au plus loin sur cet axe. » → « Déjà au plus loin dans ce sens. » C'est le même message que dans l'écran. « Axe » est un mot du code : la joueuse voit « trait ».

**`godot/scripts/title_screen.gd`** (1 chaîne)
- Récit : « Un chêne couché après la tempête. Une rondelle. Et, au cœur du bois, l'année où on l'a semé. » → « Un chêne couché par la tempête. Dans une rondelle de son bois, on lit l'année où il a été semé. » On perd la triade en fragments et le « au cœur du ».

**`godot/scripts/story/story_scene.gd`** (7 chaînes) : les consignes passent au tutoiement, comme dans le reste du jeu.
- « Survolez la toile ; cliquez ce qui vous arrête. » → « Survole le tableau ; clique sur ce qui t'intrigue. »
- « Trouvez le cerne le plus étroit depuis 1970, et cliquez-le. » (2 fois) → « Trouve le cerne le plus étroit depuis 1970, et clique dessus. »
- « Poncer : glissez… », « Compter : survolez… », « Cliquez-le. » → « glisse », « survole », « Clique dessus. »
- « Le bois se souvient de vous. » → « Le bois se souvient de toi. » Le génie du lieu tutoie déjà Lise (« Tu comptes juste »).

**`godot/scripts/story/story.gd`** : « depuis votre dernière visite » → « depuis ta dernière visite ».

**`godot/scripts/story/dialogue_box.gd`** (3 chaînes) : « Clic : suite » → « Clic : continuer », comme dans `story_scene.gd`.

**`godot/scripts/ring_view.gd`** : « %d cernes — survolez pour les détails » → « %d cernes — survole-les pour les détails ».

**`godot/scripts/prune_tool.gd`** : « un chicot reste : il meurt, retarde la fermeture et invite la carie » → « …et favorise la carie » (« invite » est un calque de l'anglais *invites*).

**`docs/jeu/recit.md`**
- « La main tendue d'Rose » (2 fois) → « La main tendue de Rose » (faute d'élision).
- « Concordia n'est pas un ennemi : c'est la barre à franchir. » → « Concordia est une rivale qu'on respecte : la barre à franchir. »
- « la résistance au froid prend tout son sens » → « la résistance au froid devient décisive ».
- « ce qui lui manque, c'est l'audace » → « mais elle manque d'audace ».
- « Une seule porte s'ouvre : c'est la grande bifurcation… et la raison d'en refaire une. » → deux phrases, « une raison ».

**`docs/jeu/seed_master.md`** (tics les plus voyants seulement)
- §6.14 : « **On ne crée pas un trait, on le trouve (validé).** » → « **Un trait se trouve sur une plante (validé).** »
- §6.14 : « Elle ne veut pas des chiffres, elle veut voir sa plante changer » → « Plutôt que des chiffres, elle veut voir sa plante changer ».
- §6.14 : « C'est pour le plaisir. » → « Elle est là pour être regardée. »
- §5 : « Notre moteur fait littéralement ce travail » → « Notre moteur fait ce travail ».
- Le journal des décisions n'est pas touché : il cite le propriétaire (« pour le plaisir », « là on peut vraiment s'amuser »).

**Total : 9 scripts de jeu, 23 chaînes affichées ; 2 fichiers de doc, 9 passages.** Aucune donnée JSON ni `heredity.ron` touchés.

## 3. Le champ lexical : relevé et harmonisations

| Notion | Ce qui s'affiche à l'écran | État |
|---|---|---|
| trait / caractère / axe | « trait » partout ; « axe » n'apparaissait qu'une fois | harmonisé (« dans ce sens ») ; « axe » reste dans le code et les notes JSON |
| variété / lignée | « variété » partout ; « lignée » une fois | harmonisé. La doc (§6.14, §6.15, recit.md) dit encore « lignée » pour une suite de générations : c'est juste, à garder en doc |
| étudier / analyser | « étudier », « étude » | cohérent, aucun « analyser » |
| croiser / croisement | « croiser », « croisement » | cohérent |
| modifier / édition | « modifier le génome », « premier génome modifié » | cohérent. « Édition » ne désigne en jeu que l'édition d'un concours. La doc dit aussi « édition » pour la génétique (§6.14) : ambiguïté de doc seulement |
| points de gènes | « points de gènes » | cohérent |
| réussites / jalons | « Réussite » à l'écran ; `jalons` dans les données | cohérent (jalon reste interne) |
| curiosité de laboratoire | toujours en entier | cohérent ; le test s'appuie dessus |
| demandes / quêtes | « demande », « Demande accomplie » | cohérent, aucune « quête » |
| semaine / tour | « semaine », « Finir la semaine » | cohérent, aucun « tour » |
| temps | « unité du temps de Line » / « unités de temps » | léger écart, laissé tel quel (le contexte suffit) |
| Line et Carl | toujours cette graphie | cohérent |
| tu / vous | atelier, concours, arbre des gènes : **tu** | les consignes du Récit sont passées au tu (§2). Les dialogues entre personnages restent au vous : c'est de la fiction de 1801 |
| Clic : suite / continuer | les deux | harmonisé en « Clic : continuer » |

### « Planche » : trois sens, pas deux

Relevé de ce qui s'affiche à l'écran :
1. **Planche de potager** (parcelle cultivée) : `atelier_screen.gd` (bulles des traits précocité, vigueur, récolte, froid ; « planche semée le… » ; « Il ne pleut pas sous le verre : arrose les planches. »), `trait_preview.gd` (« Croissance de la planche »), `hud.gd` (« · planche · »), `garden_view.gd` (« planche vide »).
2. **Planche botanique** (illustration d'espèce) : le menu principal « Planches » (`title_screen.gd`), « Planche de l'espèce » et « Planche pas encore dessinée… » (`pause_menu.gd`), « La planche illustrée de cette espèce… » (`plate_view.gd`).
3. **Planche peinte** (un décor, un lieu) : **jamais à l'écran**. Elle n'existe que dans la doc (§6.11, recit.md §3.2 et §8, le canon visuel) et dans les messages de commit.

**Recommandation.**
- Garder « **planche** » pour le potager. C'est le mot du jardinier (« planche de culture »), celui que connaît quiconque jardine.
- Le menu « Planches » devient « **Planches botaniques** » ou « **Herbier** ». C'est la seule collision réelle à l'écran. Je ne l'ai pas changé : c'est un libellé de menu principal, à toi de choisir.
- Dans la doc, les décors peints deviennent des « **tableaux** » (ou « scènes peintes »). J'ai déjà écrit « Survole le tableau » dans la consigne du Récit. Le renommage en masse dans la doc (canon visuel, recit.md, mémoire) reste à faire.

## 4. Les noms à jeu de mots

### 4.1 Personnages

| Nom | À l'oral | Avis | Variantes proposées |
|---|---|---|---|
| **Paule Itique** | « politique » | Très bon : immédiat, léger, juste pour la maire. | à garder |
| **Germaine Ation** | « germ(è)nation » | Bon. Le « Germaine » tire un peu le son vers « germé ». | **Sylvie Culture** (sylviculture : va aussi avec les vieux arbres du Conservatoire) ; **Mémé Moire** (déjà en réserve) |
| **Abel Yeille** | « abeille » | Correct à l'oral, mais l'écrit « Yeille » accroche l'œil. | **Paul Linisateur** (pollinisateur : très Dofus) ; **Paul Len** (pollen, plus sobre) |
| **Jeanne Étique** | « jan-étique » | Le plus faible : le « né » de « génétique » se perd. « Gene Ethic » (en réserve) est en anglais : à écarter. | **Jenny Tique** (« génétique », plus proche) ; **Hélène Zyme** (l'enzyme : drôle pour une directrice de labo) ; **Cloé Nage** (clonage, plus piquant) |
| **Narcisse et Rose Haute-Tige** | narcissique ; haute tige | Très bon : deux fleurs, un terme d'arboriculture et un air hautain. | à garder |
| **Simon Métrie** | « symétrie » | Excellent : parfait pour le jardinier du style à la française. | à garder |
| **Ève Aluation** | « évaluation » | Bon, limpide. « Judith Hérie » (en réserve) est faible. | **Note Hélène** (« note-t-elle ») ; à garder sinon |

### 4.2 Lieux (Clairsève et Concordia mis à part)

Seuls Clairsève et Concordia sont hors de cette liste (Concordia a sa propre section, §4.3). Les noms actuels sont corrects ; voici des variantes à jeu de mots.

| Lieu actuel | Proposition | Pourquoi |
|---|---|---|
| Les Prés de la Fête (concours d'été, acte I) | **Pré-Lude** | le prélude : le premier grand concours |
| Sablerive (sécheresse) | **Aride-en-Ciel** | arc-en-ciel ; le Sud sec |
| Montcimes (gel tardif ; anciennement Hautvergier) | décidé : **Montcimes** (propriétaire, 2026-12-09). Écartés : Gelée-Royale, Givre-en-Mai | |
| Le Parc des Vieux Arbres | **Les Vieilles Branches** | « salut, vieille branche » |
| La Gare des navettes | **La Gare des Boutures** | on y part comme une bouture qu'on envoie ailleurs |
| Le Marché | **Le Marché des Quatre-Saisons** | la marchande des quatre-saisons |
| L'Hôtel de ville | **L'Hôtel de Ville-Fleurie** | le label « Villes et villages fleuris » |
| Le Jardin des Hespérides (grand labo) | à garder (les pommes d'or du mythe, déjà un clin d'œil) ; sinon **Le Jardin d'Éden-Labo** ou **Les Serres d'Hybride** | Éden, et l'hybride des croisements |
| La vallée d'Ambrelune | **La vallée de Pollen-Lune** ou **Val-de-Sève** | le pollen ; la sève (à côté de Clairsève, pour un air de famille) |
| La Coopérative et ses ruchers | **La Coop'Ruche** | coopérative et ruche |
| Le Belvédère | **Le Bel-Vert** | belvédère, et le vert de la vallée |
| L'Atelier des serres | à garder | clair et central |

### 4.3 Concordia (demande du propriétaire)

Une ville riche, classique, symétrique, qui gagne tout depuis vingt ans :
1. **Tiré-au-Cordeau** : « tiré au cordeau », c'est aligné à la perfection. Le nom garde l'écho de « Concordia ».
2. **Buis-le-Roi** : le buis taillé des jardins à la française, avec un clin d'œil à Bois-le-Roi. Riche et classique. (Bois-le-Roi existe ; « Buis-le-Roi » est à vérifier.)
3. **Palmarès-les-Bains** : la ville qui collectionne les prix, avec un air de station chic.
4. **Grand-Parterre** : le grand parterre à la française, et un parterre de juges.
5. **Topiaire-sur-Gloire** : l'art de tailler les arbustes en formes, et la gloire des vingt victoires.

Ma préférence : **Tiré-au-Cordeau**. Il dit la symétrie de Simon Métrie et reste facile à dire.

## 5. Le mode Récit (« la Mémoire du bois »)

Ses dialogues (Lise, Perrine, Mathurin, Armand, Yves) sont écrits dans un registre littéraire voulu. Je ne les ai pas réécrits. Les tournures les plus « générées » à revoir si ce mode reste au jeu (la mémoire du projet note qu'il n'y a plus de voyage dans le temps) :
- les sentences en deux temps : « Le bois ne refuse rien. Il retient. » ; « Les arbres ne parlent pas. / Non. Ils retiennent. » ; « Ce que le bois a retenu peut encore être vécu. Ce qu'il n'a pas retenu est perdu. » ; « Je l'écris pour ne pas avoir à le croire. » ;
- « C'est faux, et c'est noté. » (prologue) ; « Quelqu'un a déjà décidé. » ;
- « Ce n'est pas l'année que j'attendais. » et « Ce n'est pas l'été 1976 mesuré. » (ici, c'est une précision honnête sur le modèle : à garder) ;
- la réplique sur les médecins revient deux fois sous des formes contraires : « Les médecins arrivent avant. » (Armand, 2026) et « Les médecins arrivent toujours après. » (1827). C'est sans doute un écho voulu entre les deux époques : à confirmer.

## 6. Phrases qui affirment un fait sans source visible

Rien n'a été ajouté. Ces phrases sont à vérifier dans `docs/sources.md` et `docs/species/` :
- `plate_view.gd`, fiches du merisier et du chêne : hauteurs (15 à 25 m, 25 à 35 m), longévités (60 à 100 ans, 500 à 1 000 ans), floraison, sols ; « Ses boutons floraux sont formés dès l'été précédent… » ; « Il les forme avant le débourrement… ils ne servent guère qu'une saison ». Ces fiches sont peut-être sourcées dans `docs/species/*.md`, mais la chaîne ne le montre pas.
- `story_scene.gd:673` : « Le bois de printemps s'ouvre en pores, le bois d'été se ferme. Un chêne se lit comme un livre aux lignes doubles. »
- `c1_talus_1801.json` : « Le châtaignier vit très longtemps, lui aussi, et il donne ses fruits plus jeune qu'un chêne. » ; « Le merisier… Il vivra plus longtemps que vous. Pas autant qu'un chêne. » ; « Le chêne pédonculé. Il vit des siècles. » D'autres phrases sont prudentes par construction (« On dit que… », « J'en doute ») : elles passent.
- `c3_talus_1827.json` : « On dit qu'un merisier se remet mal des grosses coupes. » (prudente, mais c'est quand même une affirmation).
- `p4_grange_soir.json` : « Une rondelle sciée au pied garde presque toutes les années. À hauteur de poitrine, il en manquerait quelques-unes… »
- `prune_tool.gd`, conseils de taille (coupe au col, compartimentation, chicot, étêtage, têtard, plomb et chancre, « tailler en été ») : ce sont des faits d'arboriculture, à relier à leurs sources.
- `atelier_screen.gd:902` : « Seulement chez les plantes à vraies fleurs colorées, pas à chatons. » C'est une règle de jeu, mais elle se lit comme un fait.

## 7. Nom du jeu (demande du propriétaire)

« Genus Loci : Seed Master » est long, latin et anglais à la fois. Voici des mots inventés de deux ou trois syllabes, à la manière d'Ankama. La recherche web (2026-12-08) est rapide : elle ne trouve **aucun jeu ni marque connus** sous ces noms. Ce n'est **pas** une recherche de marque (INPI, EUIPO) : à faire avant tout choix.

| Nom | Se dit | Évoque | Recherche rapide |
|---|---|---|---|
| **Verdik** | « ver-dik » | le vert et le verdict du jury : le jardin et le concours | aucun jeu de ce nom (proches : *Verdun*, *Verdant*) |
| **Grenaï** | « gre-na-ï » | la graine, avec une finale chantante | aucun jeu de ce nom (proche : *Granatier*) |
| **Bourjon** | « bour-jon » | le bourgeon, l'arbre des gènes | rien trouvé (un jeu itch *Les bourgeons* existe) |
| **Croizo** | « croi-zo » | croiser, la sélection | rien (proche : la société japonaise CROOZ) |
| **Pistilo** | « pis-ti-lo » | le pistil, la fleur | rien (proche : le jeu de cartes *Pişti*) |
| **Florak** | « flo-rak » | la flore, avec un son à la Krosmaga | rien (proches : *Floral*, *Floraison*) |
| **Germix** | « jer-miks » | germer et mélanger (croiser) | rien, mais *Germz* et *GErMiE* parlent de microbes : risque de lire « germs » (microbes) en anglais |
| **Gréfo** | « gré-fo » | la greffe, le verger de Carl | rien trouvé |

Attention : **Bourjon** et **Grenaï** déforment des mots courants (bourgeon, graine). Une institutrice peut les lire comme des fautes, alors que Dofus ou Wakfu ne déforment aucun mot existant. **Verdik** et **Florak** n'ont pas ce risque.

Ma préférence : **Verdik**, qui dit à la fois le jardin et la rivalité, puis **Florak**. On pourrait garder un sous-titre : « Verdik : le Grand Concours ».

## 8. Décisions pour le propriétaire

1. « Planche » : menu « Planches » → « Planches botaniques » ou « Herbier » ? Décors peints → « tableaux » dans la doc ?
2. Noms : Jeanne Étique (le plus faible), Abel Yeille, Germaine Ation ; les lieux ; Concordia ; le titre du jeu.
3. Le Récit « la Mémoire du bois » : le garder et réécrire ses sentences, ou le laisser de côté ?
4. Les faits du §6 : sources à relier, ou phrases à retirer.
5. Les consignes du Récit sont passées au tutoiement (et « la toile » est devenue « le tableau »). Ce mode a un registre littéraire à lui : ce choix est réversible, à confirmer.


## Nom du jeu : qui marche en français et en anglais (demande du propriétaire, 2026-12-08)

Règle : des sons communs aux deux langues (voyelles a, i, o ; consonnes p, t, k, g, r, l), sans « u » ni « eu » ni voyelle nasale français, sans « th » ni « w » anglais. Recherche web rapide sur les jeux et applications ; ce n'est pas une recherche de marque (INPI, EUIPO, USPTO).

| Nom | Français | Anglais | Évoque | Recherche rapide |
|---|---|---|---|---|
| **Pistilo** | pis-ti-lo | pis-TEE-lo | le pistil, même mot dans les deux langues : la fleur, le cœur du croisement | aucun jeu ni marque trouvés |
| **Germino** | jèr-mi-no | JER-mi-no | germer, *germinate* | aucun jeu de ce nom ; voisins sur le thème des microbes (Germz, Germies) |
| **Verdalo** | vèr-da-lo | ver-DAH-lo | vert, *verdant* | aucun jeu ni marque trouvés |
| **Grafto** | graf-to | GRAF-to | *graft* (greffe), compris surtout en anglais | aucun jeu de ce nom ; voisin : le jeu de cartes *Graft* |

**Écartés à la vérification :**
- **Verdik** : en anglais, « -dik » se lit comme un mot grossier.
- **Florak** : trop proche de *Floraku*, un jeu existant.
- **Kultiva** : trop proche de *Cultiva*, un jeu en développement sur le même thème (des pots en terrasse).
- **Hortik** : trop proche de *Hortiku*, une application de jardin, et de *Horticular*.

## Nom du jeu : sur le modèle de *Bladesong* (demande du propriétaire, 2026-12-08)

*Bladesong* (simulation de forge) assemble l'objet qu'on fabrique (*blade*, la lame) et un mot qui donne de la poésie au métier (*song*). Le même montage pour une plante qu'on croise et qu'on greffe :

| Nom | Se dit | Les deux mots | Recherche rapide |
|---|---|---|---|
| **Bloomforge** | bloum-forj / BLOOM-forj | *bloom* = la floraison, et aussi la loupe de fer qui sort du bas fourneau ; *forge* s'écrit pareil en français. Le nom dit le lien avec la forge. | aucun jeu trouvé ; *Bloomcraft* (simulation, 2026) est proche |
| **Graftsong** | graft-song | la greffe et le chant, le calque le plus direct | aucun jeu trouvé |
| **Sapsong** | sap-song | la sève qui monte et le chant | aucun jeu trouvé |
| **Chantepleure** | chant-pleur | vrai mot français : l'arrosoir ancien en terre cuite qu'on remplit par immersion et qui « chante » puis « pleure » en goutte à goutte, fait pour les semis. Même montage que *Bladesong* (un outil, un son), mais en français seulement. | aucun jeu trouvé (*Chantelise* existe, 2010) |

Écarté : **Seedsong**, déjà pris par un prototype de puzzle musical sur itch.io.

Recherches rapides sur les jeux, pas sur les marques déposées.

### Deuxième tour sur la même voie

**En anglais, sur le modèle *Bladesong* (un objet du métier, un mot qui sonne) :**

| Nom | Se dit | Les deux mots | Recherche rapide |
|---|---|---|---|
| **Bloomery** | bloum-eu-ri / BLOOM-eh-ree | vrai mot : le bas fourneau où l'on obtient la loupe de fer (*bloom*). Il se lit aussi « le lieu des fleurs », comme *nursery* (pépinière) ou *orangery*. L'atelier devient une forge à fleurs. | aucun jeu trouvé ; voisins : *Bloomie*, *Bloomies*, *Bloomcraft* |
| **Rootsong** | rout-song | la racine et le chant | aucun jeu trouvé |
| **Budsong** | beud-song | le bourgeon et le chant | aucun jeu trouvé |

Réserve sur **Graftsong** : un jeu annoncé sur Steam, *Graft & Wire*, se passe dans un atelier de biotechnologie.

**En français, sur le modèle *chantepleure* (un vrai mot composé du jardin) :**

| Nom | Ce que c'est | Recherche rapide |
|---|---|---|
| **Chantepleure** | l'arrosoir ancien en terre cuite pour les semis | aucun jeu trouvé |
| **Tire-sève** | terme de taille : la jeune pousse qu'on garde au bout d'une branche raccourcie pour attirer la sève et refermer la plaie | aucun jeu trouvé |

**Idée de montage :** un titre anglais court (Bloomery) et les vieux mots français comme noms d'objets et de gestes dans le jeu. La chantepleure deviendrait l'arrosoir de l'atelier, et « laisser un tire-sève » une option de taille. Il faudra sourcer ces deux pratiques (docs/sources.md) avant qu'un texte du jeu en décrive l'effet.

**Décision (2026-12-08) : Bloomery.** Retenu par le propriétaire. Reste à faire avant une sortie publique : une recherche de marques (INPI, EUIPO, USPTO).

**Décision (2026-12-08) : Concordia devient Haute-Culture.** Se lit « haute couture » : la ville élégante aux jardins taillés à la perfection. Variante gardée en réserve : Gloriette (un kiosque de jardin, et la gloire). Le maire s'appelle Paul Itique.
