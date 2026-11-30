# *Genus Loci : la Mémoire du bois*, document de conception

> **Version 1, remplacée pour le récit (2026-11-30).** Le monde, l'époque, les lieux réels, le protagoniste et les enjeux de ce document sont remplacés par [`seed_master.md`](seed_master.md) (*Genus Loci : Seed Master*, monde fictif, XXVe siècle). Restent valables : le rejeu déterministe, la voix qui ne dit que ce que le bois sait, la bible artistique du passé (§5), le format des scènes (§6), l'architecture dans `godot/` (§7). La tranche jouable décrite ici sert de prototype de la mécanique.

Date : 2026-11-29. Statut : proposition du directeur créatif, à valider par le propriétaire (décisions ouvertes en fin de document, §9).
Titre de travail : **« Genus Loci : la Mémoire du bois »** (le nom définitif est une décision ouverte).

Ce document décrit un jeu de rôle narratif en *point & click* bâti autour du cœur de simulation `dendro-core`. Il est fait pour être exploité directement : un développeur Godot y trouve le format des données, l'architecture et les lots ; la personne qui génère les images y trouve la bible et la liste complète des prompts.

**Convention des marques.**
- **[à sourcer]** : fait historique, botanique ou régional cité dans un texte du jeu, que `docs/sources.md` ne couvre pas encore. Aucun texte ainsi marqué ne part en production sans sa source.
- **[à ajouter]** : fonction de la liaison ou du GDScript qui n'existe pas aujourd'hui.
- **[à vérifier par exécution]** : sortie de la simulation que je ne peux pas affirmer sans faire tourner le moteur.

---

## 1. Pitch et idée forte

### Pitch

> Au matin d'une tempête de novembre, une dendrochronologue rennaise trouve couché dans un champ du bocage le chêne émondé que trois siècles de paysans ont taillé. En posant la main sur le cœur de sa rondelle, elle descend dans le premier cerne et rencontre la jeune femme qui a semé le gland, en 1801. Chaque geste qu'elle conseille dans le passé change le bois, et chaque retour en 2026 montre l'arbre que ces gestes ont fait pousser, debout, cassé, couché ou disparu.

### L'idée forte : le temps long de l'arbre contre le temps court des humains

Un jeu de rôle raconte d'habitude un héros qui change le monde. Ici, le monde est un arbre, et il ne ment pas.

1. **Les humains passent, l'arbre reste.** Une scène dure une conversation ; un passage en 3D dure vingt-cinq ou deux cents ans. Perrine a vingt-six ans quand elle sème, cinquante et un quand on décide d'étêter le jeune chêne, et elle meurt sans en voir la vraie forme. Le joueur, lui, la voit. Le décalage entre la durée d'une vie humaine et celle d'un arbre n'est pas un décor, c'est la mécanique : chaque décision humaine est prise à court terme et jugée à long terme, par la simulation.
2. **Les cernes gardent la mémoire, et le jeu la lit.** La rondelle est à la fois la carte des chapitres, le journal et la sauvegarde. Une année n'est accessible que si le bois l'a retenue : un cerne étroit de sécheresse, une tempête, une coupe. **On ne peut descendre que dans les années que le bois a enregistrées.** La liste des chapitres d'une partie est donc calculée par la simulation, pas écrite d'avance.
3. **Le passé se rejoue, il ne se réécrit pas au hasard.** Le cœur est déterministe et sa sauvegarde est une recette (espèce, graine, sol, journal d'interventions) rejouée jour après jour. Changer le passé consiste à modifier le journal et à rejouer. Mêmes gestes, même arbre, au millimètre de cerne près. C'est la règle du monde, et elle est vraie dans le code : *« Rien n'est écrit, mais tout se refait à l'identique si l'on refait les mêmes gestes. »*
4. **Le récit ne sait que ce que le bois sait.** La voix du lieu, le *Genius Loci*, est un personnage dont chaque réplique qui touche à l'arbre est un **gabarit rempli par les sorties de la simulation**. Elle ne peut pas inventer un fait. C'est le principe de fidélité scientifique de la feuille de route, devenu un personnage.
5. **L'échec se lit.** L'arbre peut mourir, casser, être abattu. La cause est toujours lisible : un cerne, une plaie, une vitesse critique. Puis on redescend. Aucune minuterie : une tempête arrive à sa date, pas à la fin d'un compte à rebours.

Ce que ce jeu ose : **les tableaux ne peignent jamais l'arbre.** Dans chaque scène peinte, l'arbre est l'arbre simulé, rendu en 3D dans la toile et passé à travers un filtre pictural (§7.4). Une scène de 2026 montre exactement l'arbre que le joueur a fait pousser, avec sa forme, ses saisons et ses cassures. C'est la seule façon d'avoir de belles images sans jamais contredire la simulation, et c'est aussi ce qui évite de peindre des centaines de variantes.

---

## 2. Monde, époque, lieu, personnages

### 2.1 Le lieu : le Vau-Ruffier

- **Le Vau-Ruffier** est un lieu-dit fictif de la commune fictive de **Saint-Hervelin**, en Ille-et-Vilaine, dans le pays de Montfort, à une vingtaine de kilomètres à l'ouest de Rennes, vers la vallée du Meu.
  - Le Meu et le pays de Montfort existent.
  - Saint-Hervelin et le Vau-Ruffier sont inventés **[à vérifier : aucune commune de ce nom dans le Code officiel géographique de l'INSEE]**. « Vau » (vallon) est un élément courant de la toponymie de Haute-Bretagne **[à sourcer]**.
- **Le paysage** est un bocage de talus plantés sur des limons, au-dessus des schistes du bassin de Rennes **[à sourcer : géologie du bassin, schistes briovériens]**. Il comprend trois terrains, qui sont les trois sols du jeu :
  - **le haut du talus**, terre profonde et bien drainée : `brown_forest_soil`, « Brown forest soil (deep loam) » ;
  - **le bas du champ, près du ruisseau**, argile qui reste gorgée d'eau l'hiver : `gley_clay`, « Waterlogged clay (gley) » ;
  - **la lande au-dessus**, sable maigre et sec : `sandy_podzol`, « Dry sandy soil ».
  - La rendzine (`shallow_rendzina`) n'a pas sa place sur ces schistes : elle reste pour un autre pays, plus tard.
- **Le climat** est celui que le moteur simule, ancré sur la fiche Météo-France de Rennes-Saint-Jacques. Le Vau-Ruffier en est assez proche pour que ce soit honnête.
- **L'arbre de la tranche verticale** est la *ragosse* du Vau-Ruffier. C'est le mot de Haute-Bretagne pour un chêne de talus étêté, émondé tous les sept à douze ans pour le bois de chauffage et les fagots **[à sourcer : terme « ragosse », cycle d'émonde, usages ; consulter un ouvrage sur le bocage d'Ille-et-Vilaine et un locuteur du gallo]**.

### 2.2 L'époque : deux temps qui se répondent

| Temps | Années | Rôle |
|---|---|---|
| **Le présent** | Fin novembre 2026, au lendemain d'une tempête (fictive) | Lise y vit, y revient et y lit le résultat. Il change d'un retour à l'autre. |
| **Les années retenues** | De 1801 au présent, selon ce que le bois a enregistré | Lise y descend. Elle y rencontre ceux qui ont décidé du sort de l'arbre. |

**Repères historiques prévus pour le jeu complet** (chapitres au-delà de la tranche) :
- 1801-1827 : les semailles et la première émonde (tranche verticale) ;
- l'ère des émondes régulières ;
- 1917 : la demande de bois de la guerre **[à sourcer]** ;
- les années 1960 : le remembrement, les talus arasés, l'abandon des émondes quand les fagots ne servent plus **[à sourcer : dates du remembrement dans le pays de Montfort]** ;
- l'été 1976 : la sécheresse **[à sourcer]** ;
- la nuit du 15 au 16 octobre 1987 : la tempête. Sourcé : `docs/sources.md` donne pour Rennes-Saint-Jacques une **rafale maximale de 38 m/s le 15 octobre 1987** ;
- 2026.

**Règle de fidélité climatique.** Le moteur ne rejoue pas la météo d'une année réelle. Son climat est un générateur calé sur les normales 1991-2020 de Rennes, le même en 1801 et en 2026.
- Le récit ne cite donc un événement météorologique que si la simulation peut l'**imposer** :
  - la sécheresse, par `set_drought(true/false)` ;
  - la tempête, par `storm(rafale_ms)`.
- Il le présente alors comme une **entrée imposée au modèle**, jamais comme une reconstitution. L'été 1976 est une sécheresse forcée du moteur, pas l'été 1976 mesuré.
- Aucun texte ne parle d'un hiver froid, d'un printemps tardif ou d'une « année sans été » (1816), que le moteur ne peut pas imposer.
- Le climat de 1801 est celui d'aujourd'hui, ce qui est un écart assumé. Le jeu le dit une fois, dans le carnet de Lise : « *Le modèle prête à 1801 le climat d'aujourd'hui. C'est faux, et c'est noté.* »

### 2.3 Le protagoniste

**Lise Ruaudel**, 34 ans, dendrochronologue. Elle date les bois de charpente pour l'archéologie du bâti et fait le tour des vieux arbres du bocage après chaque tempête, pour le compte de la commune.
- **Ce qu'elle est.** Elle mesure avant de parler. Elle se méfie des belles histoires, surtout des siennes, et a un humour sec qui la protège. Elle a quitté la recherche pour le terrain et n'en parle pas.
- **Sa voix.** Des phrases courtes. Des chiffres quand elle a peur, des images quand elle baisse la garde. Elle vouvoie tout le monde, y compris les morts.
- **Ce qu'elle porte.** Une tarière de Pressler, une loupe de botaniste et un carnet à couverture cirée, qui est le journal du joueur.
  - Clin d'œil vrai : Max Robert Pressler a donné son nom à la tarière et à la loi de répartition de l'accroissement qu'utilise le moteur **[à sourcer : attribution des deux à la même personne, dates]**.
- **Sa règle d'ancrage.** Lise est la seule qui se souvient de toutes les versions. Quand elle remonte, le présent se recompose autour d'elle. Les autres ne gardent que leur version.

### 2.4 Les personnages de la tranche verticale

| Personnage | Époque | Âge | Rôle | Voix |
|---|---|---|---|---|
| **Armand Thébault** | 2026 | 81 ans (né en 1945) | Propriétaire du champ, ancien éleveur. Son père a arasé les talus du Vau-Ruffier et a gardé la ragosse. Armand ne sait pas pourquoi, et ça l'agace. | Peu de mots. Un français de campagne, avec quelques mots de gallo qu'il ne traduit pas. Il répond à côté pour ne pas répondre. Sa tendresse passe par les objets. |
| **Perrine Gaudrel** | 1801, puis 1827 | 26 ans, puis 51 | Fille de Mathurin, veuve tôt, elle relève le talus et sème. En 1827, mère d'Yves, elle reconnaît Lise, qui n'a pas vieilli d'un jour. | Vive, pratique, un rire qui coupe la phrase. Elle parle aux choses (« Allez, toi »). À cinquante ans, plus lente, plus nette, sans un mot de trop. |
| **Mathurin Gaudrel** | 1801 | une soixantaine d'années | Le père. Il veut un châtaignier, parce que ça nourrit l'hiver. Il se méfie des gens de la ville et des glands qui ne rapportent qu'aux petits-enfants. | Bougon, proverbes de son invention qu'il présente comme anciens. Il dit « la Perrine ». |
| **Yves Rozé** | 1827 | 24 ans | Le fils de Perrine. Il a besoin de fagots pour le four et veut étêter le jeune arbre comme on l'a toujours fait. | Pressé, concret, pas méchant. Il compte en hivers. |
| **Le Lieu** | toutes | aucun | Le *Genius Loci*, la mémoire du talus. Sans visage : une encre qui monte dans le fil du bois. Il ne sait que ce que le bois a retenu. | Pas de « je ». Le présent de l'indicatif, des mesures. Phrases nominales. Il dit « ici » pour « moi » et « l'année » pour « le temps ». |

**Le Lieu, règle d'écriture stricte.**
- Toute réplique du Lieu qui affirme un fait sur l'arbre contient au moins un jeton du relevé de simulation (`{rel.…}`, voir §6) ou une condition sur lui.
- Le linter de l'auto-test refuse une réplique du Lieu sans jeton ni condition, sauf si elle est marquée `"poetique": true`. Ces répliques-là ne parlent que du temps, de la mémoire ou de Lise, jamais d'une mesure.

### 2.5 Ce que le monde n'a pas, et que le récit ne prétend pas

Ce sont des écarts assumés, reportés de `docs/sources.md` et de `docs/roadmap.md` :
- **L'arbre est seul.** Le moteur simule un arbre isolé, sans voisins.
  - Un talus arasé ne change donc rien à la simulation. Le récit ne dit jamais que l'arasement du talus a exposé l'arbre au vent.
  - Il peut dire que le père d'Armand l'a fait, pas que le bois l'a senti.
- **Le talus n'est pas modélisé.** Le sol du « haut du talus » est un sol brun profond posé à plat.
- **Le vent quotidien ne casse rien.** Seules les tempêtes imposées (`storm`) cassent ou déracinent.
- **Pas de neige, pas de charge de pluie, pas de ravageur du chêne.** Les scolytes du moteur ne concernent que l'épicéa, et leur présence en Bretagne n'est pas vérifiée : ils ne figurent dans aucun texte.
- **La rondelle.** Le moteur mesure les cernes au collet tant que la tige est plus courte que 1,3 m, puis à 1,3 m. Sa série contient donc toutes les années depuis la germination. Le jeu fait scier la rondelle **« au pied, juste au-dessus de l'empattement »** : c'est cohérent avec cette série, avec une stylisation de quelques années signalée dans le carnet.
- **Les causes de mort** sont lues par des champs numériques (`death_age`, `standing_dead`, `resprouted`, `get_uprooted()`), jamais par le libellé `cause`, qui est un texte d'affichage.

---

## 3. Boucle de jeu

### 3.1 Vue d'ensemble

```
 ┌──────────────── SCÈNE PEINTE (2D) ────────────────┐
 │ fond peint + arbre simulé incrusté (filtre pictural)│
 │ points d'intérêt · dialogues à choix · carnet ·     │
 │ inventaire léger · la Rondelle (carte des années)   │
 └───────────────┬─────────────────────────▲──────────┘
                 │ choix → entrées         │ relevé → variables
                 ▼                         │
 ┌──────────────── PASSAGE 3D (main.gd) ────────────────┐
 │ planter · choisir essence et sol · tailler ·         │
 │ traverser des années · subir une tempête · lire      │
 │ (Cernes, Sol, Mécanique, calques Eau/Flux)           │
 └───────────────┬──────────────────────────────────────┘
                 │ fin du passage : relevé pré-tempête et post-tempête,
                 ▼ sauvegarde de la ligne (.ron), classement de l'état
            retour au récit, qui choisit ses variantes
```

### 3.2 Les scènes peintes

- **Fond.** Un tableau 16:9 sans l'arbre, avec une zone réservée où l'arbre simulé est incrusté (§7.4). Les fonds ne montrent **jamais** de preuve de l'état de l'arbre : pas de fosse de déracinement, pas de branches cassées au sol. Ces traces viennent de la 3D, qui donne la galette racinaire et les débris de `take_wind_debris`. Sinon, un fond peint pourrait contredire l'arbre.
- **Points d'intérêt (PI).** Ce sont des polygones en coordonnées normalisées. Au survol, un liseré d'encre et une étiquette de un à trois mots. Au clic, une observation, un dialogue, un objet ou un passage. Un PI peut dépendre d'une condition : la galette racinaire n'existe que si `rel.deracine`.
- **Dialogues.** Des répliques avec portrait et expression, de deux à quatre choix. Les choix n'ont jamais de minuterie.
  - Un choix peut exiger une condition (un objet, une confiance, une observation faite en 3D). Il est alors **caché**, pas grisé, selon la règle PhET A8 de `docs/ui-recherche.md`.
  - Exception : un choix lié à une observation non faite reste visible, barré d'une ligne d'encre pâle avec l'indice « Regarder d'abord… ». C'est un échafaudage implicite (A6).
- **Carnet de Lise (journal).** Il se remplit tout seul :
  - les observations (PI, lectures 3D) ;
  - les **faits mesurés**, recopiés du relevé avec leur valeur et leur unité ;
  - les personnes rencontrées ;
  - les questions ouvertes.
  - Une page par version de l'arbre. C'est le lieu des notes de fidélité (« modèle : sécheresse imposée, pas reconstituée »).
- **Inventaire léger.** Huit objets au plus dans la tranche. Un objet sert à :
  - débloquer un choix (le gland dans le tablier de Perrine) ;
  - porter une preuve d'une époque à l'autre (le livre d'heures) ;
  - ouvrir une lecture (la tarière, la loupe).
- **La Rondelle.** C'est l'objet central de l'inventaire, et la carte des chapitres.
  - Cliquer dessus ouvre la vue des cernes (`RingView`, existante) de la version courante.
  - Les années retenues y sont marquées d'un fil d'encre, et la carte se remplit à mesure que l'arbre vit.
  - Lise garde toutes les rondelles des versions déjà vécues. Chacune est un fichier `.ron` : la rondelle est littéralement une sauvegarde. Le joueur peut redescendre depuis n'importe laquelle.

### 3.3 Les passages en 3D

Un passage réutilise la scène de simulation `main.tscn` et son HUD, verrouillés selon le passage (§7.2). Cinq verbes, tous des **entrées** du simulateur :

| Verbe | Entrée écrite | API (existe / à ajouter) |
|---|---|---|
| **Semer** | espèce, sol, graine, âge 0 | `set_species`, `set_soil`, `reset(seed)` via `Game.start_simulation` (existe). Identifiants : `find_species(id)` (existe) ; `find_soil(id)` **[à ajouter]** (aujourd'hui index seul, noms anglais dans `get_soil_names()`) |
| **Traverser** | des années | `advance_days` (existe), lecture/vitesse du HUD ; rejeu du journal par `prune_seek_day` (existe) |
| **Tailler** | coupes | `prune_op("top"/"raise"/"pollard"/"coppice"/…)`, `prune_cut`, `prune_undo` (existent). `pollard` ne fait que recouper des têtes existantes : la tête se crée d'abord par `top` entre 1,2 et 4 m |
| **Assécher** | sécheresse forcée | `set_drought` (existe ; journalisée, rejouée, sauvegardée) |
| **Subir une tempête** | rafale à 10 m | `storm(gust_ms)` (existe ; journalisée, rejouée, sauvegarde v2) |

**Lire**, le sixième verbe, n'écrit rien. Le joueur ouvre les panneaux Cernes, Sol, Mécanique, le calque Eau, survole les organes. Certaines lectures sont des **objectifs d'observation**, qui débloquent des choix dans le récit (« Regarder d'abord la vitesse critique »).

**L'arbre qui aurait été.** Le témoin fantôme de la taille (`control_set_cuts`, `control_poll`, `get_control_metrics`, `build_control_wood_mesh`, existants) devient un outil de récit. Pendant une décision de taille, le Lieu montre « ce qui aurait poussé sans la coupe ». Le tableau de comparaison existant (hauteur, diamètre, feuillage, réserves, espérance de vie) est la réponse chiffrée à la question de Perrine : « Et si on n'y touche pas ? »

### 3.4 Le retour au récit : comment les conséquences se propagent

**Trois espaces de variables** (détail au §6) :

| Espace | Durée de vie | Exemples |
|---|---|---|
| `story.*` | Toute la partie, toutes versions confondues. C'est ce dont Lise se souvient. | `story.confiance_perrine`, `story.a_vu_vitesse_critique`, `story.versions_vecues` |
| `ligne.*` | Une version de l'arbre (une *ligne*) : les choix qui l'ont produite | `ligne.essence`, `ligne.site`, `ligne.taille_1827` |
| `rel.*` | Lecture seule : le **relevé** calculé par la simulation à la fin d'un passage, stocké avec la ligne | `rel.etat_2026`, `rel.hauteur_m`, `rel.cerne_1976_rapport`, `rel.annees_retenues` |

**Le relevé** est l'unique pont de la simulation vers le texte. Les dialogues ne lisent jamais `TreeSim` en direct : ils lisent un relevé figé, pour que le texte reste stable pendant la scène et pour que l'auto-test puisse le vérifier.
- Le relevé est **recalculé à chaque rejeu**.
- Si le moteur change (nouvelle calibration), le hachage d'état diffère et le relevé est recalculé. Le carnet note alors : « *Le moteur a changé depuis votre dernière visite : cette version de l'arbre a été recalculée.* » La fidélité passe avant la continuité.

**Le classement de l'état de l'arbre** (`rel.etat`) se fait par des champs numériques, dans cet ordre :
1. `mort_abattu_rejets` : le journal de la ligne contient l'abattage canonique (`coppice` de 1917, `get_prune_journal`) et la souche porte des rejets (`get_prune_metrics().sprouts > 0`). Le recépage n'est pas une mort pour le moteur : on lit donc le journal, pas `death_age`.
2. `mort_abattu` : abattage sans rejets vivants.
3. `deracine` : `get_uprooted().x >= 0`.
4. `mort_rejets` : `death_age >= 0` et `resprouted`.
5. `mort_sur_pied` : `death_age >= 0` et `standing_dead` et pas `collapsed`.
6. `mort_effondre` : `death_age >= 0` et `collapsed`.
7. `tronc_casse` : parmi les entrées de `get_wind_history()` de la tempête de 2026, une de `kind == 0`. Les dégâts de 1987 sont lus à part (`rel.t1987_kind`). L'arbre vit : c'est une chandelle qui rejette des bourgeons latents sous la cassure, **pas une mort**.
8. `cime_cassee` : `kind == 1`.
9. `branches` : `kind == 2` seulement.
10. `intact` : `storm()` a renvoyé 0.

**Variables de propagation entre époques.** Les humains transmettent ce que le bois ne peut pas porter :
- le **livre d'heures** de Perrine (une note manuscrite qui dépend de `ligne.essence` et de `ligne.site`) ;
- la **coutume** de l'émonde, qui décide des événements canoniques appliqués pendant la traversée (§3.5) ;
- la **mémoire d'Armand** : ses répliques sur « ce que disait son père » dépendent de `ligne.*` et de `rel.*`.

**La mémoire des cernes.** `rel.annees_retenues` est la liste des années que le bois a enregistrées :
- cerne de sécheresse forcée (`get_ring_forced_drought`), ou cerne dont la largeur est inférieure à la moitié de la médiane des dix précédents (`get_ring_widths`) ;
- tempête avec dégâts (`get_wind_history`, `storm == true` et `kind` défini) ;
- coupe de la taille (`get_prune_journal`, champ `year`) ;
- première et dernière année.

Ces années deviennent les portes de la Rondelle, donc les chapitres accessibles. Un arbre mort tôt ouvre peu de portes ; un vieil arbre en ouvre beaucoup. C'est le temps long, rendu jouable.

### 3.5 L'histoire canonique : ce que le monde fait si personne ne s'en mêle

Les autres humains de l'histoire agissent aussi sur l'arbre. Leurs gestes sont des **événements canoniques**, écrits dans le journal de la ligne lors de la traversée. Ils dépendent de la coutume choisie par le joueur.

**Calendrier.**
- Le moteur compte des années de 365 jours (`jour = année × 365 + jour_de_l_année − 1`, comme `DENDRO_PRUNE`).
- L'année d'indice 0 est 1802, année de germination. L'année civile est donc 1802 + `get_year()`.
- Le 15 octobre est le jour 288, le 29 novembre le jour 333.

Chaque coutume a deux parties :
- **le geste de 1827**, que le joueur fait lui-même en C4. Le `TimelineRunner` ne l'applique que pour L0, où personne ne joue ;
- **la suite**, ajoutée au journal strictement après le jour 25 × 365 + 39 (9 février 1827).

| Coutume (`ligne.taille_1827`) | Geste de 1827 | Suite canonique (année d'indice : jour : opération : argument) |
|---|---|---|
| `etete` (ragosse) | `25:40:top:2.5` (Yves, février 1827) | `pollard` tous les 9 ans le jour 40, de l'indice 34 (1836) à 160 (1962, dernière émonde, l'hiver des 17 ans d'Armand). Cycle de 9 ans **[à sourcer]**. |
| `elague` (haut jet) | `25:40:raise:3` | `115:40:coppice:0` : en 1917, le bel arbre droit est vendu et abattu, et la souche peut rejeter **[à sourcer : demande de bois de 1917 en Bretagne]**. L'abattage n'a lieu que si le tronc vit encore. |
| `laisse` | aucun | rien |
| `libre` | les coupes du joueur | rien |

Communs à toutes les coutumes :
- sécheresse forcée de l'indice 174 (1976), jour 121 (1er mai) au jour 258 (15 septembre) ;
- tempête de **38 m/s** à l'indice 185 (1987), jour 288 ;
- tempête de la Saint-Saturnin à l'indice 224 (2026), jour 333, de rafale **G = 35 m/s** (126 km/h, valeur de fiction, à caler §8 lot 0). Elle est sautée si l'arbre est déjà couché (`get_uprooted().x >= 0`, déracinement de 1987).

L'ironie de l'histoire est vraie et voulue : la ragosse, au bois sans valeur marchande, est gardée trois siècles, tandis que le chêne droit et beau est vendu. Les arbres émondés deviennent souvent des arbres vétérans parce qu'on n'a pas intérêt à les abattre **[à sourcer : Read 2000, déjà cité non lu dans `sources.md`]**. Le récit ne le dit pas : il le montre.

**Gestes du joueur et gestes du monde.** Chaque chapitre du jeu complet donne au joueur la main sur une de ces dates, par exemple empêcher la vente de 1917 ou reprendre l'émonde en 1987. Il retire ou remplace ainsi un événement canonique. La tranche verticale n'ouvre que la première : 1801-1827.

**Ce que je ne peux pas affirmer [à vérifier par exécution]** : l'état en 2026 de la ligne canonique (chêne pédonculé, haut du talus, graine 1801, coutume `etete`) et de toute autre ligne. Chaque classe d'état du §3.4 a donc son texte. Le lot 0 (§8) fait tourner la matrice et choisit G et la graine pour que la ligne canonique donne l'état du prologue, `deracine` de préférence, `tronc_casse` sinon. Le prologue est écrit pour ces deux classes.

---

## 4. Tranche verticale : prologue et chapitre premier (environ 25 à 30 minutes)

### 4.0 Conventions de cette section

- **Répliques.** `PERSONNE (expression)` renvoie au portrait `portrait_<personne>_<expression>` du §5. Le Lieu n'a pas de portrait : son texte monte à l'encre dans le fil du bois (§7.5).
- **Jetons.** `{rel.hauteur_m|m1}` est remplacé par la valeur du relevé (formateurs au §6.4). Une réplique entre crochets `[si …]` n'est dite que si la condition est vraie.
- **Variables.** `→ story.confiance_perrine +1` modifie une variable ; `→ ligne.essence = quercus_robur` fixe une entrée de la ligne.
- **Boîtes de dialogue et carnet** : fond `texture_carnet` dans les scènes de 2026, `texture_parchemin` dans celles de 1801 et 1827.
- **Durées** indicatives, pour un joueur qui lit tout.

Lignes de la tranche :
- **L0**, la ligne canonique : chêne pédonculé, haut du talus, graine 1801, coutume `etete`. Elle est calculée sans affichage au lancement d'une partie, pendant l'illustration de la nuit de tempête (environ 2 à 3 s pour 225 ans, §5.2 de la feuille de route).
- **L1**, la ligne que le joueur fabrique au chapitre premier.

| # | Scène | Type | Durée |
|---|---|---|---|
| P0 | Écran titre | menu | — |
| P1 | La nuit de la Saint-Saturnin | carton + illustration | 1 min |
| P2 | Le champ du Vau-Ruffier, au matin | scène peinte | 4 min |
| P3 | « Le chablis » | passage 3D (objectifs facultatifs) | 2 min |
| P4 | La grange, le soir | scène peinte + lecture de la rondelle | 3 min |
| P5 | La descente | illustration de transition | 0,5 min |
| C0 | Chapitre premier : le Premier Cerne | carton | — |
| C1 | Le talus neuf, à la Sainte-Catherine 1801 | scène peinte | 5 min |
| C2 | « Semer » (1802 → février 1827) | passage 3D | 3 min |
| C3 | Le talus, février 1827 | scène peinte | 3 min |
| C4 | « Tailler, puis traverser » (1827 → 2026) | passage 3D | 3 min |
| C5 | Le champ, le soir du 29 novembre 2026 | scène peinte, variantes | 3 min |
| C6 | La grange, la nuit | scène peinte, fin de tranche | 1,5 min |

Total : environ 29 minutes pour un joueur qui lit tout, 22 s'il saute les PI et objectifs facultatifs. Si les tests de jeu dépassent 30 minutes, on fond d'abord C6 dans la fin de C5.

---

### P0. Écran titre

- **Fond** : `ecran_titre`. Musique : `mus_theme_memoire.ogg`.
- **Menu** (posé par le jeu, jamais dans l'image) : « Commencer », « Reprendre », « Options », « Arboretum ». L'Arboretum est le bac à sable actuel, qui reste accessible. « Commencer » lance le calcul de L0 et enchaîne sur P1.

### P1. La nuit de la Saint-Saturnin

- **Fond** : `carton_prologue`, titre posé par le jeu : « Prologue. La Saint-Saturnin ». Puis `fond_2026_nuit_tempete`.
- **Audio** : `amb_tempete_nuit.ogg`, `sfx_rafale_lointaine.ogg`.
- **Rôle technique** : pendant cette illustration, `TimelineRunner` calcule L0 par tranches, une barre de progression fine en bas. Le texte avance au clic ; s'il est lu avant la fin du calcul, la dernière ligne attend.

> *Carnet de Lise, écrit à l'encre bleue, révélation lente :*
> Nuit du 28 au 29 novembre 2026.
> Le vent est entré dans le pays de Montfort vers deux heures. À Rennes, la station a relevé une rafale de {rel.rafale_kmh|n0} km/h.
> Je ne dors pas. Demain, la commune veut la liste des vieux arbres tombés. Demain, je compterai.

La tempête de la Saint-Saturnin est **fictive**. Sa rafale G est un paramètre de L0. La Saint-Saturnin se fête le 29 novembre **[à vérifier]**.

---

### P2. Le champ du Vau-Ruffier, au matin

- **Fond** : `fond_2026_champ_matin`. Prairie gorgée d'eau, ciel lavé, lumière rasante, reste de talus au fond. L'arbre de L0 est incrusté dans son état d'après la tempête, au centre gauche. Lumière de l'incrustation : soleil bas au sud-est, couleur ivoire froid.
- **Audio** : `amb_matin_apres_tempete.ogg` (gouttes, corneilles, vent résiduel).
- **Personnages** : Lise, Armand.

**Points d'intérêt**

| PI | Condition | Effet |
|---|---|---|
| **L'arbre** | — | Avant le passage : Lise : « *Je le regarde d'abord. Je parlerai après.* » Ouvre P3. Après le passage : rappel du constat. |
| **La galette racinaire** | `rel.etat == deracine` | « *Une galette de terre et de racines haute comme un homme, debout comme une porte. Le diamètre au collet : {rel.collet_cm\|n0} centimètres.* » → carnet |
| **La chandelle** | `rel.etat == tronc_casse` | « *Le tronc s'arrête à {rel.casse_hauteur_m\|m1} mètres, dans une gerbe d'échardes. Sous la cassure, l'écorce est intacte. Il y a là des bourgeons qui dorment depuis des années.* » → carnet |
| **Les ornières** | `rel.sol_sature` | « *L'eau tient dans les traces de roues. La veille, le sol était plein : {rel.eau_sol\|pct} de sa réserve.* » → carnet, `story.a_vu_sol` |
| **Les ornières** | `not rel.sol_sature` | « *Moins d'eau que je ne l'aurais cru. Ce n'est donc pas la terre qui a lâché la première.* » |
| **Le talus** | — | « *Il ne reste du talus qu'une bosse d'une quarantaine de pas. Il s'arrête net à dix pas de l'arbre, comme si on avait reculé devant lui.* » |
| **La remorque** | — | « *Une tronçonneuse posée sur une remorque, guide de quatre-vingt-dix. Quelqu'un a déjà décidé.* » |
| **Armand** | — | Dialogue ci-dessous |

**Dialogue d'ouverture** (automatique à l'entrée)

> ARMAND (neutre) : C'est vous, la dame des arbres.
> LISE (neutre) : Lise Ruaudel. La mairie m'a donné votre nom.
> ARMAND (neutre) : La mairie donne tout le monde.
> [si `rel.etat == deracine`] ARMAND (neutre) : Il est là. Enfin, il est par terre. Regardez tant que vous voulez, il ne se sauvera plus.
> [si `rel.etat == tronc_casse`] ARMAND (neutre) : Il est là. Ce qui en tient debout.

**Dialogue « Armand »** (pivot ; chaque choix déjà pris disparaît)

1. **« Il est là depuis quand ? »**
   > ARMAND (neutre) : Depuis avant tout le monde. Mon père disait deux cents ans. Mon père disait beaucoup de choses.
   > LISE (attentive) : On peut compter.
   > ARMAND (mefiant) : Compter, c'est pour les sous.

2. **« Cette tête a été émondée. »** [si `rel.recoupes > 0`]
   > ARMAND (emu) : Tous les neuf hivers. La dernière fois, c'était l'hiver de mes dix-sept ans. Mon père en haut, la serpe à la ceinture. Moi en bas, pour faire les fagots.
   > LISE (attentive) : Et après ?
   > ARMAND (neutre) : Après, on a eu le fioul. On n'avait plus besoin de fagots, alors on n'avait plus besoin de monter. Les branches sont devenues des troncs. Elles ont fait comme elles ont voulu.
   > → carnet : « Dernière émonde : hiver {rel.derniere_emonde}. {rel.recoupes} émondes en tout. »

   L'abandon de l'émonde avec le chauffage au fioul et la fin des fours à pain est **[à sourcer]**.

3. **« Qu'est-ce que vous allez en faire ? »**
   > ARMAND (neutre) : Demain, Le Gall vient avec sa grosse scie. Trois hivers de chauffage. Quatre, si on est économe.
   > [si `not story.constat_fait`] LISE (neutre) : Laissez-moi le regarder d'abord.
   > [si `story.constat_fait`] LISE (attentive) : Laissez-moi la journée. Et une rondelle. Au pied, juste au-dessus des racines.
   > [si `story.constat_fait`] ARMAND (mefiant) : Pour quoi faire, une rondelle ?
   > [si `story.constat_fait`] LISE (neutre) : Pour savoir ce qu'il a vécu.
   > [si `story.constat_fait`] ARMAND (neutre) : Il a vécu ici. C'est tout ce qu'il a fait.

4. **« Il n'est pas tombé par hasard. »** [si `story.constat_fait`]
   > [si `rel.etat == deracine`] LISE (neutre) : Ses racines tenaient jusqu'à {rel.crit_deracinement\|ms0} mètres par seconde de rafale, à peu près {rel.crit_deracinement\|kmh0} km/h. Cette nuit, il en est venu {rel.rafale_kmh\|n0}.
   > [si `rel.etat == deracine` et `rel.sol_sature`] LISE (neutre) : Et la terre était pleine d'eau. Une terre gorgée tient mal une racine.
   > [si `rel.etat == tronc_casse`] LISE (neutre) : Le tronc a cédé à {rel.casse_hauteur_m\|m1} mètres. Sa limite était vers {rel.crit_tronc\|kmh0} km/h. Sous la cassure, il reste des bourgeons endormis. Au printemps, il repartira.
   > [si `rel.etat == tronc_casse`] ARMAND (emu) : Une chandelle. Mon grand-père en avait une au bout du chemin. Elle a fait des feuilles pendant trente ans.
   > ARMAND (mefiant) : Vous dites ça comme un médecin.
   > LISE (troublee) : Les médecins arrivent avant.
   > ARMAND (neutre) : Bon. Une rondelle. Une seule. Et vous me direz son âge. Je voudrais savoir si mon père mentait.
   > → `story.rondelle_promise = true` ; fin de la scène, transition vers P4 (fondu au crépuscule, `sfx_tronconneuse_loin.ogg`).

   Faits : un sol saturé ancre moins (`sources.md`, « Mécanique statique » et « Vent dynamique ») ; les bourgeons latents débourrent sous une cassure (`sources.md`, Fink 1983, Meier et al. 2012).

---

### P3. Passage 3D « Le chablis »

**Ce que le joueur fait**
1. Il voit la ragosse **la veille au soir**, avant la tempête : ciel de nuit, vent du jour.
2. Il ouvre la Mécanique, réglée sur la rafale de la nuit. Le bois se colore et les vitesses critiques s'affichent. Lise commente dans un bandeau en bas : « *Le point faible : {rel.premier_mode}. Vers {rel.premier_mode_kmh\|n0} km/h.* »
3. Il appuie sur **« Rejouer la nuit »**, et la tempête passe devant lui. L'arbre tombe, ou casse.
4. Il tourne autour du chablis : la galette racinaire, les débris, la vue des racines (R) et le panneau Sol.
5. **« Revenir au champ »** apparaît dès l'étape 3.

**Objectifs d'observation** (cochés dans le carnet, aucun obligatoire sauf l'étape 3) :
- « Lire le point faible » : panneau Mécanique ouvert → `story.a_vu_vitesse_critique` ;
- « Regarder la terre » : panneau Sol ou calque Eau → `story.a_vu_sol` ;
- « Voir les racines » : survol des racines ou vue R → `story.a_vu_racines`.

**Préparation et verrous**
- Chargement de `L0_veille.ron`, sauvegarde de L0 au jour 224 × 365 + 332, juste avant la tempête, par `Game.start_passage` → `begin_load` (existe).
- Verrous : espèce, sol, graine, nouvelle graine, taille, sécheresse et accéléré sont cachés. Le bouton « Tempête » du panneau Mécanique est remplacé par « Rejouer la nuit » à rafale fixe G.

**API lues**
- `get_mechanics(G)` : `first_label`, `first_speed`, `critical_uproot`, `critical_stem`, `critical_limb`, `anchorage_safety`, `weak_height_m` ;
- `build_mechanics_mesh(G)`, `get_soil_water`, `get_root_depth_m`, `get_root_spread_m`, `get_collar_diameter_cm`, `get_uprooted`, `get_wind_history`, `take_wind_debris`, `get_last_stem_break_year`. Toutes existent.

**API écrites** : `storm(G)` (existe, par `main.storm(gust_ms)`).

**Contrôle de cohérence** : après `storm(G)`, `get_state_hash()` doit égaler le hachage post-tempête de L0 calculé sans affichage. Le déterminisme le garantit ; l'auto-test le vérifie (§8, lot 5).

**Embranchements**
- `story.constat_fait = true` dans tous les cas.
- Si le joueur n'a ouvert ni la Mécanique ni le Sol, la réplique 4 d'Armand reste disponible. Lise s'y appuie alors sur ses propres mots plutôt que sur des chiffres : les répliques avec `{rel.crit_…}` exigent `story.a_vu_vitesse_critique`, sinon une variante sans chiffre est dite : « *Il a cédé par les racines. Je vous dirai pourquoi quand j'aurai regardé de plus près.* »

---

### P4. La grange, le soir

- **Fond** : `fond_2026_grange_soir`. Une grange de pierre, un établi, une lampe d'atelier, des outils pendus, la porte ouverte sur le crépuscule bleu. La rondelle est posée sur deux tréteaux : c'est la vue `RingView` de L0, incrustée dans la toile au filtre pictural, en zone réservée.
- **Audio** : `amb_grange_soir.ogg` (pluie fine sur ardoise, chouette, lampe qui grésille).
- **Personnages** : Lise, Armand (puis Armand sort), le Lieu.

**Ouverture**

> *Carnet :* La rondelle fait {rel.collet_cm\|n0} centimètres. Armand l'a sciée lui-même, sans un mot, puis il l'a portée jusqu'ici comme on porte un veau.
> ARMAND (neutre) : Je vais chercher du café. Ne touchez pas à mes outils.
> LISE (attentive) : Je ne touche qu'au bois.
> ARMAND (mefiant) : C'est mes outils aussi, le bois.

Armand sort. Les PI s'activent.

**Points d'intérêt**

| PI | Effet |
|---|---|
| **La rondelle** | Ouvre la lecture (ci-dessous) |
| **La lampe** | « *Une lampe d'atelier à pince. Je la descends au ras du bois. La lumière rasante, c'est la moitié du métier.* » |
| **Les outils pendus** | « *Une serpe à long manche, usée en croissant. Elle a servi plus que la tronçonneuse.* » [si `rel.recoupes > 0`] « *Une serpe d'émondeur.* » |
| **La porte** | « *Le champ, dans le noir. Il manque quelque chose à l'horizon, et je sais quoi.* » |

**Lecture de la rondelle** (passage de lecture en 2D : `RingView` alimentée par le relevé de L0, sans `main.gd`)

1. **Poncer.** Un glisser horizontal sur la rondelle, trois passes. Les cernes se précisent : le contraste de `RingView` passe de 0,3 à 1. Pur effet de présentation.
   > *Carnet :* Papier 80, puis 180, puis 400. Le bois de printemps s'ouvre en pores, le bois d'été se ferme. Un chêne se lit comme un livre aux lignes doubles.
   Fait vrai pour un bois à zone poreuse comme le chêne (`ring_porous`, `rings.rs`).
2. **Compter.** Le curseur devient la loupe de Lise (`objet_loupe`). Survoler les décennies jusqu'au cœur : le compteur monte au survol. Au cœur :
   > LISE (attentive) : {rel.nb_cernes} cernes. Germé en {rel.annee_germination}.
   > *Carnet :* Une rondelle sciée au pied garde presque toutes les années. À hauteur de poitrine, il en manquerait quelques-unes : le temps que le semis avait mis à monter jusque-là. Le modèle les garde toutes : je note l'écart.
3. **Trouver l'année étroite.** Objectif : « Trouver le cerne le plus étroit depuis 1970. » La fenêtre exclut les premiers cernes du semis, toujours les plus étroits. Le joueur clique un cerne.
   - Juste (indice == `rel.indice_cerne_min_recent`) :
     > [si `rel.annee_cerne_min_recent == 1976`] LISE (troublee) : 1976. {rel.cerne_1976_mm\|mm2} millimètres. Les dix années d'avant faisaient {rel.cerne_1966_1975_mm\|mm2} en moyenne. Cette année-là, il n'a presque pas grandi.
     > [sinon] LISE (attentive) : {rel.annee_cerne_min_recent}. {rel.cerne_min_recent_mm\|mm2} millimètres. Ce n'est pas l'année que j'attendais.
     > *Carnet (toujours) :* Modèle : la sécheresse de 1976 est imposée à la simulation, du 1er mai au 15 septembre. Ce n'est pas l'été 1976 mesuré.
   - Faux : « *Non. Celui-ci fait {rel.cerne_clic_mm\|mm2}. Plus étroit encore, quelque part.* »
4. **Toucher le cœur.** Le cœur (la moelle) se met à briller faiblement. Le clic déclenche la voix.

**Le Lieu**

> *L'encre monte dans le fil du bois, depuis la moelle, en lettres qui ont l'air d'avoir toujours été là.*
> LE LIEU *(poétique)* : Tu comptes juste.
> LISE (troublee) : Armand ?
> LE LIEU : {rel.nb_cernes} années. [si `rel.annee_cerne_min_recent == 1976`] Depuis 1970, une seule a eu soif à ce point. [sinon] La plus étroite depuis 1970 : {rel.annee_cerne_min_recent}.
> LISE (troublee) : Il est vingt-deux heures. J'ai vu treize arbres aujourd'hui. Les arbres ne parlent pas.
> LE LIEU *(poétique)* : Non. Ils retiennent.
> LE LIEU *(poétique)* : Ce que le bois a retenu peut encore être vécu. Ce qu'il n'a pas retenu est perdu.
> LE LIEU *(poétique)* : Le cœur. Pose la main sur le cœur.

**Choix**

1. **« Qui êtes-vous ? »**
   > LE LIEU *(poétique)* : Le talus. Le champ. Ce qui reste quand ils sont partis. Les gens d'autrefois avaient un mot latin pour nous.
   > → retour aux choix ; `story.lieu_nomme = true`. Fait : *genius loci*, génie protecteur d'un lieu dans la religion romaine.
2. **« Et si je refuse ? »**
   > LE LIEU : Demain, la scie. [si `rel.etat == deracine`] Puis le feu. [si `rel.etat == tronc_casse`] Puis les rejets, si on les laisse.
   > LE LIEU *(poétique)* : Le bois ne refuse rien. Il retient.
   > → retour aux choix.
3. **Poser la main sur le cœur.** → P5.

---

### P5. La descente

- **Fond** : `fond_descente_cernes`, image en zoom lent vers le centre et rotation imperceptible.
- **Audio** : `sfx_descente.ogg` puis `amb_brume_novembre.ogg` en fondu.

> Les cernes défilent sous sa paume, du plus serré au plus large, comme on descend un escalier dans le noir. {rel.annees_retenues\|desc\|4}. Puis des années qu'elle ne sait pas nommer. Puis l'odeur de la terre retournée, et le froid.

Le jeton `{rel.annees_retenues|desc|4}` liste les quatre dernières années retenues de L0, de la plus récente à la plus ancienne, par exemple « 1987. 1976. 1962. 1953 ».

---

### C0. Chapitre premier : le Premier Cerne

- **Fond** : `carton_chapitre1`, titre posé par le jeu : « Chapitre premier. Le Premier Cerne ».
- **Audio** : `mus_carton.ogg`.

---

### C1. Le talus neuf, à la Sainte-Catherine 1801

- **Fond** : `fond_1801_talus_novembre`. Brouillard d'automne. Un talus fraîchement relevé, aux mottes nues, avec une bêche plantée. Au-dessus, la lande de bruyère et d'ajoncs ; en bas, un ruisseau entre les joncs ; à la lisière, un merisier presque nu. Pas d'arbre à incruster : rien n'est encore semé.
- **Audio** : `amb_brume_novembre.ogg`, `sfx_beche.ogg` en boucle lointaine.
- **Personnages** : Perrine (1801), Mathurin, Lise.
- **Date** : 25 novembre 1801. « À la Sainte-Catherine, tout bois prend racine » est un vrai dicton français **[à sourcer : recueil de dictons]**. Le semis des glands à l'automne, frais, est la pratique courante, car ils se conservent mal **[à sourcer]**.

**Ouverture**

> *Lise sort du brouillard. La bêche s'arrête.*
> PERRINE (mefiante) : Vous avez perdu votre chemin, ou c'est lui qui vous a perdue ?
> LISE (troublee) : Les deux, je crois.
> MATHURIN (narquois) : Une femme seule, en culotte, dans la brume, à la Sainte-Catherine. Ma grand-mère aurait fait trois signes de croix, et un quatrième pour moi.

**Choix**

1. **« Je viens de Rennes. Je compte les arbres. »**
   > MATHURIN (bougon) : Pour l'impôt ?
   > LISE (neutre) : Pour savoir leur âge.
   > PERRINE (rieuse) : Alors celui-là, comptez vite. Il a l'âge de rien. *(Elle ouvre son tablier : des glands, sur leurs longues queues.)* → `story.confiance_perrine +1`
2. **« Je cherche le Vau-Ruffier. »**
   > PERRINE (serieuse) : Vous y êtes. C'est le talus du maître. Mais c'est nos bras.
3. **Ne rien dire, regarder le talus.**
   > MATHURIN (narquois) : Elle regarde la terre comme un notaire. La Perrine, offre-lui une motte, qu'elle signe.
   > PERRINE (rieuse) : Mon père n'aime que ceux qui parlent. Moi j'aime ceux qui regardent. → `story.confiance_perrine +1`

**La dispute** (automatique après le premier choix)

> PERRINE (rieuse) : Mon père veut un châtaignier, moi je veux un chêne. On se dispute depuis la Toussaint, ça nous tient chaud.
> MATHURIN (bougon) : La châtaigne, ça se mange l'hiver. Le gland aussi, remarque. Par les cochons.
> PERRINE (serieuse) : Un chêne, c'est pour les enfants de mes enfants.
> MATHURIN (bougon) : Tes enfants ? Il faudrait déjà un mari. Le dernier, la fièvre l'a pris avant la moisson.
> PERRINE (serieuse) : …
> PERRINE (serieuse) : Laissez mon mari où il est, mon père.

**Choix**

1. **« Je suis désolée. »**
   > PERRINE (serieuse) : Ne le soyez pas trop. Il ne savait pas planter. → `story.confiance_perrine +1`
2. **« Plantez-le pour lui aussi. »**
   > PERRINE (mefiante) : Vous parlez comme le curé. Mais vous avez peut-être raison. → `story.confiance_perrine +1`
3. **« Qu'est-ce qu'on plante, alors ? »**
   > MATHURIN (narquois) : Voilà une femme qui a de l'ouvrage.

Faits : la glandée des porcs (panage) est une pratique ancienne et répandue **[à sourcer, usage local en Haute-Bretagne]** ; la châtaigne comme nourriture d'hiver en Bretagne **[à sourcer]**.

**Le choix de la graine** : trois PI s'allument, et on clique l'une des trois graines.

| PI | Objet | Ligne | Réplique de Lise | Réaction |
|---|---|---|---|---|
| **Le tablier de Perrine** | `objet_gland` | `ligne.essence = quercus_robur` | « *Le chêne pédonculé. Il vit des siècles. Vos arrière-petits-enfants s'assiéront dessous. Ou dessus, s'ils en font des poutres.* » | PERRINE (rieuse) : Dessous. Les poutres, c'est pour les riches. |
| **La poche de Mathurin** | `objet_chataigne` | `ligne.essence = castanea_sativa` | « *Le châtaignier vit très longtemps, lui aussi, et il nourrit plus tôt qu'un chêne.* » | MATHURIN (narquois) : Elle a du bon sens, la Rennaise. Ça ne se trouve pas sous les sabots. |
| **Le merisier de la lisière** | `objet_noyau_merise` (Lise ramasse un noyau sous l'arbre) | `ligne.essence = prunus_avium` | « *Le merisier. Un beau bois, rouge, et des fruits pour les grives. Il vivra plus longtemps que vous. Pas autant qu'un chêne.* » | PERRINE (mefiante) : Un arbre qui vit moins que ses petits-enfants. Drôle d'idée. Mais c'est joli, au printemps. |

Faits : longévité de plusieurs siècles du chêne pédonculé et du châtaignier ; merisier plus court, de l'ordre du siècle (`sources.md`, « Longévité », et `data/validation/`) ; bois de merisier recherché en ébénisterie **[à sourcer]** ; fruits consommés par les grives **[à sourcer]**.

**Le choix du lieu** : trois PI de terrain s'allument. La réplique de Lise dépend de l'essence choisie.

| PI | Sol (`find_soil` **[à ajouter]**, sinon index via `get_soil_names()`) | Réplique générale | Selon l'essence |
|---|---|---|---|
| **Le haut du talus** | `brown_forest_soil` | « *Là-haut, la terre est profonde et l'eau s'en va. Les racines auront de la place.* » | MATHURIN (songeur) : Sur le talus, au moins, il bornera. **[à sourcer : arbres de talus comme bornes]** |
| **Le bas, près du ruisseau** | `gley_clay` | « *En bas, l'eau reste tout l'hiver. Des racines s'y noient.* » | chêne : « *Le chêne pédonculé supporte l'eau mieux que la plupart. Mieux ne veut pas dire bien.* » ; châtaignier : « *Le châtaignier déteste avoir les pieds dans l'eau.* » ; merisier : « *Le merisier n'aime pas l'eau qui stagne.* » **[à sourcer, les trois]** |
| **La lande** | `sandy_podzol` | « *Sur la lande, c'est du sable. L'été, il n'y reste rien à boire.* » | châtaignier : « *Il aime les terres légères et acides. Pas forcément aussi sèches.* » **[à sourcer]** |

Le joueur peut changer d'avis tant qu'il n'a pas confirmé. Le bouton d'encre « Semer » apparaît quand une graine et un lieu sont choisis.

**Semer**

> PERRINE (rieuse) : Allez, toi. Tu as tout l'hiver pour réfléchir.
> PERRINE (serieuse) : Appuyez la terre avec moi. Il faut que ça tienne, sinon les geais viennent le reprendre.
> **Choix** : « Appuyer la terre » → `story.confiance_perrine +1`, `sfx_motte.ogg` ; ou « Regarder faire ».
> MATHURIN (songeur) : Un gland, c'est rien. Dans cent ans, c'est encore rien pour lui. Pour nous, c'est un cimetière.
> → passage C2.

Le geai, qui disperse et enterre les glands, est un fait **[à sourcer]**.

---

### C2. Passage 3D « Semer » (1802 → février 1827)

**Ce que le joueur fait**
- Il regarde l'arbre germer au printemps 1802, puis traverse vingt-cinq ans à la vitesse qu'il choisit.
- Il peut ouvrir Sol, Cernes et Flux, et le calque Eau. Il voit les années sèches et l'eau du sol.
- Il ne peut rien imposer, ni sécheresse, ni tempête, ni taille : personne n'en a décidé en 1802.

**Préparation**
- `Game.start_passage({"type": "semer", "species_id": ligne.essence, "soil_id": ligne.site, "seed": 1801, "years": 0, …})`.
- Il se ramène à `start_simulation(find_species(id), soil_index, 1801, 0)` (existe), plus la clé `story` qui active `PassageController` (§7.2).

**Verrous HUD** : espèce, sol, graine, nouvelle graine, Taille, Tempête, Sécheresse et sauvegarde rapide cachés. Vitesse plafonnée à 10 ans/s.

**Bandeau du carnet** (non bloquant, 4 s, il ne met pas la simulation en pause) :
- **Premier débourrement** (`get_phase()` passe à la phase feuillée la première année ; mois tiré de `get_day_of_year()`) :
  > {rel.mois_debourrement_1802} 1802. Deux feuilles. Perrine a posé une pierre à côté, pour ne pas marcher dessus.
- **Jalon 1812** (indice 10, jour 150 : pause automatique, carte d'encre, reprise au clic) :
  > Juin 1812. Perrine a épousé Julien Rozé. Leur fils Yves mesure l'arbre avec un bâton entaillé : {rel.h1812_m|m1} mètre(s).
  > [si `rel.h1812_m < 1.0`] Il le dépasse encore de la tête. [si `1.0 <= rel.h1812_m < 1.5`] Ils ont à peu près la même taille. [si `rel.h1812_m >= 1.5`] L'arbre le dépasse.

  On suppose qu'un enfant de 9 ans mesure entre 1,0 et 1,5 m. Le texte ne donne jamais sa taille exacte.
- **Arrêt** : indice 25, jour 40 (9 février 1827). Pause automatique, carte « Février 1827 », bouton « Revenir au talus ».
- **Mort du tronc avant 1827** : `main.gd` met déjà l'accéléré en pause à la mort du tronc. Carte « {rel.annee_mort} », libellé d'affichage `{rel.cause_libelle}`, bouton « Revenir au talus ».

**API lues**
- `get_year`, `get_day_of_year`, `get_phase`, `get_height_m`, `get_trunk_diameter_cm`, `get_crown_radius_m`, `get_vitality` (`alive`, `trunk_alive`, `death_age`, `vigour`, `reserve`, `cause` pour l'affichage seulement), `get_ring_widths`, `get_ring_stress`, `get_soil_water`. Toutes existent.

**API écrites** : aucune ; `advance_days` par le HUD.

**Relevé à la sortie** : `rel.vivant_1827`, `rel.h1827_m`, `rel.dbh1827_cm`, `rel.houppier1827_m`, `rel.vigueur1827`, `rel.stress_moyen_1802_1826`, `rel.annee_mort` (−1 si vivant). La ligne est sauvegardée en `L1_1827.ron` (`save_to`, existe).

**Embranchements** : `rel.vivant_1827` donne C3, variante A ; sinon C3, variante B.

---

### C3. Le talus, février 1827

- **Fond** : `fond_1827_talus_fevrier`. Matin d'hiver gris, talus herbu tassé par vingt-cinq hivers, haies nues, fumée d'une cheminée au loin. Ni givre ni neige peints : la météo de ce jour vient du moteur, et le fond n'en dit rien. L'arbre de L1 à 25 ans est incrusté, sans feuilles s'il est caduc. Lumière froide et diffuse.
- **Audio** : `amb_hiver_1827.ogg` (rouge-gorge, coq lointain, vent faible).
- **Personnages** : Perrine (1827), Yves, Lise.
- **Saison** : on émonde l'hiver, quand l'arbre est au repos **[à sourcer : saison d'émonde]**.

#### Variante A : l'arbre vit

**Ouverture**

> *Perrine regarde Lise longtemps. Elle ne recule pas.*
> PERRINE (saisie) : Vingt-cinq hivers. Et pas une ride.
> LISE (troublee) : Perrine.
> PERRINE (saisie) : Vous savez mon nom. Moi, je n'ai jamais su le vôtre. Je vous ai cherchée, après. J'ai demandé au marché de Rennes. On m'a ri au nez.

**Choix**

1. **« Je m'appelle Lise. »**
   > PERRINE (tendre) : Lise. C'est court, pour vingt-cinq ans d'attente. → `story.nom_donne = true`, `story.confiance_perrine +1`
2. **« Je ne peux pas vous l'expliquer. »**
   > PERRINE (grave) : Ma mère disait qu'il y a une dame dans chaque champ, et qu'il ne faut pas la regarder trop longtemps. Je vous regarde quand même.
3. **« Regardez-le plutôt. »**
   > PERRINE (grave) : Je le regarde tous les jours. C'est vous que je ne voyais plus.

**Yves**

> YVES (presse) : Mère, il fait jour depuis une heure. Si on l'étête ce matin, dans neuf hivers il donne ses premiers fagots.
> PERRINE (grave) : Mon fils veut en faire une ragosse. Comme les autres.
> YVES (bute) : Comme les autres, oui. Les autres chauffent le four. Celui-là, il fait de l'ombre au blé.
> PERRINE (grave) : Moi, je le voudrais droit. Un arbre de haut jet. Qu'on élague le bas, qu'on le laisse monter. On en ferait une charpente, un jour.
> YVES (bute) : Un jour. Toujours un jour. Moi, c'est cet hiver que j'ai froid.

**Lecture de l'arbre**, PI « L'arbre » :

> LISE (attentive) : Il fait {rel.h1827_m|m1} mètres, {rel.dbh1827_cm|n0} centimètres de diamètre à hauteur de poitrine.
> [si `rel.vigueur1827 >= 0.7`] LISE (attentive) : Et il est vigoureux. [si `rel.vigueur1827 < 0.4`] LISE (troublee) : Il peine. Quelque chose lui manque.
> [si `ligne.essence == prunus_avium`] LISE (neutre) : Un merisier cicatrise mal les grosses coupes. **[à sourcer]**
> [si `ligne.site == gley_clay` et `rel.stress_moyen_1802_1826 < 0.1`] LISE (neutre) : L'eau ne lui a jamais manqué, ici.

Le seuil 0,1 du stress moyen est une **calibration** de récit, à revoir au lot 0. Le moteur ne modélise pas l'asphyxie en stress hydrique : cette réplique ne parle que du manque d'eau.

**La décision**

1. **« Étêtez-le. Une ragosse dure longtemps. »** → `ligne.taille_1827 = etete`
   > YVES (convaincu) : Enfin quelqu'un de sensé.
   > PERRINE (tendre) : Vous aussi, alors. *(Elle sourit sans joie.)* Il sera laid, et il sera vieux.
2. **« Élaguez le bas. Laissez-le monter. »**
   - [si `story.confiance_perrine >= 2`] → `ligne.taille_1827 = elague`
     > PERRINE (grave) : C'est mon talus. C'est mon gland. On l'élague.
     > YVES (bute) : Et moi je ramasse des brindilles. Bien, mère.
   - [sinon] → `ligne.taille_1827 = etete`
     > YVES (presse) : Ma mère vous écoute. Moi, j'ai froid.
     > PERRINE (grave) : … Étête-le, Yves.
     > *Carnet :* Perrine ne me connaissait pas assez pour contredire son fils. Je n'ai pas su la convaincre en 1801.
3. **« N'y touchez pas. »** Même règle de confiance (`>= 2`) : → `ligne.taille_1827 = laisse`, sinon `etete`.
   > PERRINE (grave) : Ni serpe ni scie. On verra ce qu'il fait tout seul.
   > YVES (bute) : On verra surtout qu'on aura froid.
4. **« Laissez-moi faire. »** [si `story.confiance_perrine >= 3`] → `ligne.taille_1827 = libre`, inventaire `objet_serpe`
   > PERRINE (tendre) : Tenez. C'était la serpe de mon père. Il disait qu'elle coupe mieux quand on lui parle.
   > LISE (attentive) : Qu'est-ce qu'il lui disait ?
   > PERRINE (tendre) : Des injures. Allez.

**Avant de passer** : PI « Le témoin » : Lise propose de montrer « ce qu'il ferait sans la serpe ». Cela ouvre le témoin dans le passage (`story.veut_temoin`).

→ passage C4.

#### Variante B : l'arbre est mort avant 1827

> PERRINE (grave) : Il n'a pas passé l'année {rel.annee_mort}. *(Elle montre la place sur le talus.)* J'en ai semé un autre. Il n'a pas levé.
> LISE (troublee) : {rel.cause_libelle}.
> PERRINE (grave) : Vous dites des mots de médecin. Les médecins arrivent toujours après.
> LE LIEU : Le bois n'a retenu que {rel.nb_cernes} années. La porte se referme.

La simulation s'arrête à la mort. La ligne L1 est classée `mort_*` ou `mort_rejets` selon `resprouted`, et la traversée jusqu'en 2026 est calculée sans taille. On passe directement à C5 (variantes « mort »).

---

### C4. Passage 3D « Tailler, puis traverser » (1827 → 2026)

**Partie 1 : tailler**

**Préparation** : chargement de `L1_1827.ron`, outil de taille actif, témoin visible si `story.veut_temoin`.

**Selon la coutume** :
- `etete` : l'opération « Tête à 2,5 m » est présélectionnée, et un clic sur le tronc la valide. Appel `prune_op("top", 2.5)`.
- `elague` : « Élaguer à 3 m », `prune_op("raise", 3.0)`.
- `laisse` : un seul bouton, « Ne rien couper ».
- `libre` : outil complet, coupes à la souris, opérations en un clic, annulation (`prune_cut`, `prune_op`, `prune_undo`), et bouton « J'ai fini ».

**Objectif d'observation** : « Comparer avec le témoin » (tableau de comparaison ouvert) → `story.a_vu_temoin`.

**API lues** : `prune_pick`, `prune_preview`, `get_prune_metrics`, `get_control_metrics`, `build_control_wood_mesh`, `get_prune_journal` (existent).
**API écrites** : `prune_op`, `prune_cut`, `prune_undo`, `control_set_cuts(0)` (existent).

**Partie 2 : traverser**

1. Au clic sur « Laisser passer les années », `main.gd` sauvegarde l'arbre taillé en `L1_1827_taille.ron` (`save_to`). Le `TimelineRunner` charge ce fichier dans un `TreeSim` sans affichage et calcule la traversée par tranches :
   - la **suite** canonique de la coutume (§3.5), jamais le geste de 1827, déjà fait par le joueur ;
   - sécheresse de 1976 ;
   - tempête de 1987 ;
   - relevés aux années-jalons ;
   - relevé pré-tempête de 2026, puis `storm(G)` (sauté si l'arbre est déjà couché), puis relevé post-tempête ;
   - enfin `save_to("L1_2026.ron")`.

   Une carte de progression peinte s'affiche, du type de `load_overlay.gd`. Durée de l'ordre de 2 à 3 s.
2. La scène recharge `L1_2026.ron` (`begin_load`/`load_poll`, existent) et revient au jour de la coupe par `prune_seek_day` (existe). Elle rejoue alors en accéléré jusqu'en 2026 : les coupes, sécheresses et tempêtes du journal se réappliquent à leur jour. Que les tempêtes et les sécheresses du journal se rejouent pendant une avance après un retour en arrière est **[à vérifier par exécution]**. Le commentaire de `prune_seek_day` le dit des coupes, et `wind_api.rs` dit des tempêtes « logged and replayed like a cut ».
3. Le témoin, s'il est affiché, pousse à côté : c'est l'arbre jamais taillé. Son coût à 10 ans/s est **[à vérifier par exécution]**. On le masque automatiquement si `control_poll` prend du retard.

**Jalons de la traversée** : bandeau d'encre, 3 s, la vitesse ralentit à 1 an/s autour des tempêtes.

| Année | Condition | Texte |
|---|---|---|
| 1836 | `etete` | Première émonde. Yves a trente-trois ans. Les fagots chauffent le four jusqu'au printemps. |
| 1851 | — | Perrine Gaudrel meurt à soixante-seize ans. L'arbre mesure {rel.h1851_m\|m1} mètres. |
| 1917 | `elague` et vivant | Le bois se vend bien cette année-là. L'arbre droit de Perrine part en charrette : {rel.dbh1917_cm\|n0} centimètres de diamètre. |
| 1945 | — | Naissance d'Armand Thébault, au Vau-Ruffier. Sa mère est une Rozé. |
| 1962 | `etete` | Dernière émonde. Armand a dix-sept ans. |
| 1976 | — | Sécheresse imposée au modèle, de mai à septembre. Cerne de l'année : {rel.cerne_1976_mm\|mm2} mm. |
| 1987 | — | Nuit du 15 au 16 octobre. Rafale de 38 m/s à Rennes. {rel.t1987_texte} |
| année de mort | `rel.annee_mort >= 0` | {rel.annee_mort}. L'arbre meurt ({rel.cause_libelle}). [si `rel.rejets`] La souche rejette. |
| 2026 | — | Nuit du 28 au 29 novembre. *(Tempête G jouée à l'écran.)* |

`rel.t1987_texte` vaut, selon le `kind` de la tempête de 1987 :
- aucun dégât : « *Il tient.* » ;
- `kind == 2` : « *Une charpentière tombe.* » ;
- `kind == 1` : « *La cime casse.* » ;
- `kind == 0` : « *Le tronc casse. Les bourgeons latents repartiront.* » ;
- `kind == 3` : « *Il est déraciné.* »

Si l'arbre est déraciné en 1987, la tempête de 2026 ne frappe qu'un tronc couché : le classement donne `deracine` avec `rel.annee_deracinement == 1987`.

**API lues** : toutes celles de C2, plus `get_wind_history`, `get_uprooted`, `get_last_stem_break_year`, `get_prune_metrics` (`pollard_heads`, `pollard_max_recuts`, `clear_bole_m`), `get_ring_forced_drought`, `get_mechanics(G)` au relevé pré-tempête, `get_state_hash`.
**API écrites** : `prune_op` (`top`, `raise`, `pollard`, `coppice`), `set_drought`, `storm`, `advance_days`, `save_to`, `prune_seek_day`.

**Embranchements** : `rel.etat` (§3.4) choisit la variante de C5.

---

### C5. Le champ, le soir du 29 novembre 2026

- **Fond** : `fond_2026_champ_soir`. Le même champ au couchant : ciel rouge cuivre sous les nuages déchirés, ombres longues, première étoile. L'arbre de L1 est incrusté dans son état réel (debout, cassé, couché, cépée, souche ou rien). Lumière rasante d'ouest, orangée.
- **Audio** : `amb_soir_apres_tempete.ogg`. Musique `mus_retour.ogg` si un arbre vivant est debout ou rejette, `mus_retour_seul.ogg` (même thème, un seul instrument) si rien ne vit.
- **Personnages** : Lise, Armand, le Lieu.

**Ouverture** (toutes variantes)

> *Carnet :* 29 novembre, 17 h 05. Je suis revenue. Le champ aussi. Pas tout à fait le même.

**Armand, selon `rel.etat`**

| `rel.etat` | Répliques |
|---|---|
| `deracine` | ARMAND (neutre) : Vous revoilà. Vous avez oublié quelque chose ? *(S'il s'agit de la même ligne que L0 :)* LE LIEU : Mêmes gestes. Même bois. LISE (troublee) : Rien n'a changé. Au millimètre. |
| `tronc_casse` | ARMAND (emu) : Il a cassé net, à {rel.casse_hauteur_m\|m1} mètres. Mais il repartira. [si `etete`] Une ragosse, ça ne sait pas mourir. LISE (attentive) : Les bourgeons sont là, sous l'écorce. Ils attendaient. |
| `cime_cassee` ou `branches` | ARMAND (neutre) : Il a perdu {rel.nb_degats_2026} branche(s). Le Gall viendra les débiter. Le reste tient. LISE (attentive) : Le reste tient. |
| `intact` | ARMAND (neutre) : Il a tenu. Comme d'habitude. Vous êtes la deuxième à venir le voir aujourd'hui, la commune s'inquiète pour rien. LISE (attentive) : La deuxième ? ARMAND (mefiant) : Vous, ce matin. Vous ne vous rappelez pas ? |
| `mort_abattu_rejets` | ARMAND (neutre) : Un grand chêne ? Il y en a eu un, d'après mon grand-père. Vendu en 1917. La souche a refait des rejets, regardez : une cépée. Ça fait du bon bois de chauffe. *(L'essence est dite selon la ligne.)* |
| `mort_abattu` | ARMAND (neutre) : Vendu en 1917. Il ne reste rien, même pas la souche. |
| `mort_sur_pied` | ARMAND (neutre) : Il est mort en {rel.annee_mort}, bien avant moi. Depuis, il reste debout. Les pics y font leurs trous. |
| `mort_effondre` | ARMAND (neutre) : Il y avait un arbre, là, d'après ma mère. Mort en {rel.annee_mort}. Il est tombé tout seul, des années après. |
| `mort_rejets` | ARMAND (neutre) : L'arbre est mort en {rel.annee_mort}. La souche a rejeté. Ce que vous voyez, c'est ses petits. |

Faits : les pics creusent leurs loges dans le bois mort sur pied **[à sourcer]** ; le chêne et le châtaignier rejettent de souche, avec une aptitude qui baisse avec l'âge **[à sourcer ; le moteur fait rejeter selon l'espèce, sans effet de l'âge : écart à noter]**.

**Le livre d'heures** (toutes variantes, puisque Perrine a semé dans toutes)

> ARMAND (neutre) : Tenez, puisque vous aimez les vieilleries. C'était dans l'armoire de ma mère. La première page.
> → inventaire `objet_livre_heures`. Le clic l'ouvre en plein écran, sur une page manuscrite rendue par le jeu (police manuscrite, §7.5) :
> *« Semé {ligne.essence_article} sur {ligne.site_texte}, à la Sainte-Catherine de l'an dix. P. G. »*
> [si `story.nom_donne`] *En dessous, d'une encre plus pâle, d'une main plus vieille :* *« La dame s'appelait Lise. »*
> LISE (troublee) : *(Elle referme le livre.)* Je peux le garder jusqu'à demain ?
> ARMAND (emu) : Gardez-le tant que vous voulez. Personne ne sait plus lire cette écriture-là.

Le 25 novembre 1801 tombe le 4 frimaire an X du calendrier républicain **[à vérifier]**. Le mélange d'une fête religieuse et de l'an républicain, l'année du Concordat, est voulu.

**Prélever le bois** (si un tronc existe) :
- arbre couché ou cassé : une nouvelle rondelle (`story.rondelle_L1`) ;
- arbre vivant et debout : Lise n'abat pas un arbre vivant. Elle prend une **carotte** à la tarière de Pressler (`objet_tariere`), et la lecture se fait dans une vue en bande **[à ajouter : mode « carotte » de `RingView`, facultatif ; sinon le disque]** ;
- rien ou souche : Lise prend une poignée de terre (`story.terre_L1`), et la voix du Lieu à C6 est plus faible.

---

### C6. La grange, la nuit (fin de la tranche)

- **Fond** : `fond_2026_grange_soir`, même toile, sans la lampe allumée : l'éclairage du jeu est assombri, et seules les rondelles sont éclairées.
- **Incrustations** : la rondelle de L0 à gauche, celle de L1 (ou la carotte, ou rien) à droite.
- **Audio** : `amb_grange_nuit.ogg`, `mus_fin_tranche.ogg`.
- **Personnages** : Lise, le Lieu.

> LE LIEU : La première : {rel0.nb_cernes} années, {rel0.etat_texte}. Celle-ci : {rel.nb_cernes} années, {rel.etat_texte}.
> [si `rel.etat == rel0.etat` et `ligne == L0`] LE LIEU *(poétique)* : Tu as refait les mêmes gestes. Le bois les a reconnus.
> [si `rel.hauteur_m > rel0.hauteur_m`] LE LIEU : Celui-ci est monté plus haut : {rel.hauteur_m|m1} mètres contre {rel0.hauteur_m|m1}.
> LISE (troublee) : Et Perrine ? Elle a vécu la même vie, dans les deux ?
> LE LIEU *(poétique)* : Le bois ne retient pas les gens. Seulement ce qu'ils lui ont fait.
> LE LIEU : Les portes de ce bois : {rel.annees_retenues|liste}.
> LISE (neutre) : *(au carnet)* {rel.annees_retenues|premiere_apres_1827}. C'est par là que je redescendrai.

**Choix**
- **« Redescendre »** : écran « À suivre » ; la porte de l'année suivante brille sur la rondelle.
- **« Comparer les deux versions »** : ouvre une page du carnet en deux colonnes (hauteur, diamètre, âge, état, cause, cerne de 1976, émondes), toutes tirées de `rel0` et `rel`.

**Carton de fin** : « Fin de la tranche verticale. Le bois se souvient de vous. »

---

### 4.1 Récapitulatif des passages et des API

La classe `TreeSim` est déclarée dans `crates/dendro-godot/src/lib.rs`, mais une partie de ses fonctions est dans des blocs `#[godot_api(secondary)]` d'autres fichiers :
- `prune_api.rs` : `prune_*`, `control_*`, `get_prune_*`, `get_stem_*` ;
- `save_api.rs` : `save_to`, `begin_load`, `load_poll`, `get_load_info`, `get_state_hash`, `list_saves`, `read_save_info` ;
- `wind_api.rs` : `storm`, `get_wind_history`, `get_uprooted`, `get_last_stem_break_year`, `get_collar_diameter_cm`, `take_wind_debris`.

Toutes les fonctions marquées « existe » ont été vérifiées dans ces quatre fichiers.

| Passage | Lit (existe) | Écrit (existe) | À ajouter |
|---|---|---|---|
| P3 Le chablis | `get_mechanics`, `build_mechanics_mesh`, `get_soil_water`, `get_root_depth_m`, `get_root_spread_m`, `get_collar_diameter_cm`, `get_uprooted`, `get_wind_history`, `take_wind_debris`, `get_state_hash` | `storm` | verrous HUD, bouton « Rejouer la nuit » |
| P4 Lecture de la rondelle | `get_ring_widths`, `get_ring_stress`, `get_ring_earlywood_fraction`, `get_ring_forced_drought`, `get_ring_contrast`, `get_bark_color` (via relevé) | — | `RingView` : sélection d'un cerne par clic avec signal (aujourd'hui survol seul, `get_hover`) |
| C2 Semer | `get_phase`, `get_year`, `get_day_of_year`, `get_height_m`, `get_trunk_diameter_cm`, `get_crown_radius_m`, `get_vitality`, `get_ring_*` | `reset`, `set_species`, `set_soil`, `advance_days` | `find_soil(id)` (ou correspondance des noms côté GDScript), jalons du `PassageController` |
| C4 Tailler, traverser | `get_prune_metrics`, `get_control_metrics`, `get_prune_journal`, `get_wind_history`, `get_uprooted`, `get_last_stem_break_year`, `get_mechanics` | `prune_op`, `prune_cut`, `prune_undo`, `control_set_cuts`, `set_drought`, `storm`, `save_to`, `prune_seek_day` | restriction des opérations de l'outil de taille ; op `drought` dans le format `DENDRO_PRUNE` ; extraction de l'analyseur des opérations scriptées en `ScriptedOps` |
| Tous | `get_state_hash`, `begin_load`, `load_poll`, `get_load_info` | `save_to` | code numérique de cause de mort (`cause_code`), en remplacement de toute lecture du libellé (facultatif : le classement du §3.4 s'en passe) |

---

## 5. Bible artistique pour Midjourney

### 5.1 Évolution motivée du style

**L'existant** (`docs/prompts-images.md`) : une peinture à l'huile lâche, des coups de brosse et de couteau visibles, un ciel stylisé de grands cumulus, le grain de la toile, une palette printanière claire, une humeur « *calm and cheerful cosy* ».

**Ce qu'on garde** : la technique (huile, couteau, toile), les grands ciels stylisés, la douceur des contours, l'absence de texte. Ce sont l'identité visuelle du projet et les fonds du bac à sable.

**Ce qu'on change, et pourquoi.**
- Le récit traverse une nuit de tempête, une grange à la lampe et un hiver de 1827. « *Cheerful cosy* » ne peut pas peindre ces scènes et contredit le ton demandé, entre le sombre et l'aérien.
- La feuille de route (§7) recommande aussi de ne pas se ranger dans le « cosy ».
- La palette s'élargit donc à **deux registres**, tenus ensemble par une règle : **une seule source de lumière chaude par image**, et le ciel toujours stylisé.
  - **Registre aérien** (2026 au matin, 1801, transitions) : lumière d'aube, ciels crème et or pâle, verts frais, bleu ardoise clair.
  - **Registre sombre** (nuit, grange, hiver) : indigo, terre d'ombre, bleu ardoise profond. Une seule lueur ambre : la lampe, une fenêtre ou une déchirure de ciel.
- Les fonds existants du bac à sable (`title_backdrop`, `setup_backdrop`, `pause_backdrop`) gardent l'ancien bloc. Le récit utilise le nouveau. Les deux partagent la touche, donc l'ensemble reste homogène.

### 5.2 Règles absolues

1. **Jamais de texte** dans l'image : `--no text, letters, words, writing, watermark, signature, frame, border, logo` sur chaque prompt. Le livre d'heures est peint **fermé** ; sa page est composée par le jeu.
2. **Jamais le nom d'un artiste**, vivant ou mort, ni d'un jeu, d'un film ou d'un studio. La technique se décrit par ses moyens : huile, couteau, glacis, grain.
3. **Jamais « l'arbre » du jeu dans un fond.** Les fonds de scène laissent une **zone vide** où l'arbre simulé est incrusté (§7.4). Ils ne montrent aucune trace de son état : ni fosse, ni branche cassée, ni souche. Seuls l'écran titre et les illustrations de transition peuvent peindre des arbres, et ce sont des arbres génériques, lointains, jamais celui de la partie.
4. **Justesse botanique et historique.**
   - Glands du chêne pédonculé au bout de longs pédoncules. Châtaigne dans sa bogue épineuse. Noyau de merise petit et rond.
   - Costumes de 1801 et 1827 sobres, sans coiffe régionale précise : les coiffes bretonnes varient de paroisse en paroisse, et on ne peint que ce qu'on peut sourcer **[à sourcer : costume paysan du pays de Montfort vers 1800-1830, auprès d'un musée ou d'un historien du costume]**.
   - Générer de 3 à 4 variantes, puis garder la plus juste, pas la plus spectaculaire.

### 5.3 Paramètres recommandés

**Version.**
- Rédigé pour **Midjourney V7**, la version que je connais avec certitude, avec `--v 7`.
- **À vérifier au moment de générer** : une version plus récente a pu sortir, et ses paramètres peuvent différer. La référence est la documentation officielle (docs.midjourney.com), pas ce document.

| Usage | Format | Paramètres |
|---|---|---|
| Fonds 16:9, cartons, écran titre | `--ar 16:9` | `--v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 250` + `--no …` |
| Portraits | `--ar 2:3` | `--v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_REF_PERSONNAGE> --ow 150` + `--no …` |
| Objets d'inventaire | `--ar 1:1` | `--v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200` + `--no …` |
| Textures d'interface | `--ar 1:1` | `--v 7 --style raw --stylize 50 --tile` + `--no …` **[`--tile` en V7 : incertain, vérifier ; sinon raccorder à la main]** |

**Pourquoi ces choix.**
- `--style raw` réduit l'esthétique par défaut de Midjourney et suit mieux le prompt : c'est ce qu'il faut pour une direction artistique tenue.
- `--stylize` reste modéré pour la même raison.

**La référence de style (`--sref`).**
1. Générer d'abord `fond_2026_champ_matin` **sans** `--sref`, en 8 à 12 variantes.
2. Choisir celle qui incarne le mieux la bible : touche, ciel, palette. Elle devient l'image de référence de style.
3. L'héberger à une URL stable et ajouter `--sref <URL>` à **tous** les prompts suivants. Garder l'URL dans `godot/art/LISEZMOI.md`.
4. Régénérer ensuite `fond_2026_champ_matin` avec sa propre référence, pour l'homogénéité.
5. Si les registres sombres se décolorent trop vers l'aube de la référence, baisser `--sw` à 120-150 pour ces fonds.

**Taille.**
- Midjourney sort des images d'environ 1,5 mégapixel. Utiliser l'agrandissement (« Upscale », mode subtil) jusqu'à au moins **2560 × 1440** pour les fonds, comme l'exige `docs/prompts-images.md`.
- Portraits : 1024 × 1536 au moins. Objets : 1024 × 1024.

### 5.4 Méthode de cohérence des personnages

Midjourney ne garantit pas qu'un visage reste le même d'une image à l'autre. On combine plusieurs leviers, du plus fort au plus faible.

1. **Une image de référence par personnage.**
   - Un buste neutre, de trois quarts, fond gris uni (`portrait_<x>_reference`), choisi parmi 8 à 16 variantes.
   - Il n'est pas affiché en jeu : c'est la source des autres images.
2. **La référence d'objet ou de personnage.**
   - **En V7**, la fonction s'appelle *Omni Reference* : `--oref <URL>` avec un poids `--ow` (1 à 1000, 100 par défaut). Commencer à `--ow 150`. Monter vers 250-400 si le visage dérive, en sachant que les poids élevés figent aussi la pose et le cadrage.
   - **En V6 ou V6.1**, l'équivalent est `--cref <URL>` avec `--cw` (0 à 100 ; `--cw 0` ne garde que le visage). `--cref` n'existe pas en V7.
   - **Incertitude signalée.** Je ne garantis ni le nom ni les limites de ces paramètres dans la version courante. De mémoire, `--oref` coûte plus de temps GPU et n'est pas compatible avec tous les modes, mais je ne l'affirme pas. Vérifier dans la documentation avant la première génération.
3. **Une chaîne d'identité identique, mot pour mot**, dans chaque prompt du personnage (colonne « identité » ci-dessous), avec un ou deux signes distinctifs (cicatrice, écart entre les dents) qui aident le modèle et l'œil.
4. **Les expressions par retouche plutôt que par régénération.** Partir de l'image de référence, puis utiliser l'éditeur de Midjourney (« Vary Region » ou l'éditeur d'image) **sur le visage seul**, avec un prompt qui ne change que l'expression. Les vêtements, le cadrage et la lumière restent identiques. On s'en tient à **trois expressions** par personnage : au-delà, la ressemblance se dégrade vite.
5. **Le même `--sref`**, et un `--seed` noté par personnage, pour stabiliser touche et lumière.
6. **Le vieillissement de Perrine (1827).** `--oref` sur la référence de Perrine 1801, avec un poids plus bas (`--ow 60` à 100) pour laisser le visage vieillir, et la chaîne d'identité augmentée de l'âge.
7. **Le détourage.** Midjourney ne produit pas de transparence. On génère sur fond gris uni, puis on détoure avec un outil libre (par exemple `rembg`, à installer depuis une source officielle) et on retouche les cheveux à la main. Livraison en PNG avec alpha dans `godot/art/`.

**Chaînes d'identité**

| Personnage | Identité (à coller telle quelle) |
|---|---|
| Lise (2026) | `a French woman of thirty-four, oval face, light freckles, a thin pale scar through the left eyebrow, shoulder-length chestnut hair tied back loosely, grey-green eyes, waxed olive field jacket over a charcoal wool sweater` |
| Armand (2026) | `a French farmer of eighty-one, broad weathered ruddy face, white stubble, heavy white eyebrows, deep crow's feet, faded navy flat cap, worn blue cotton work jacket, large knotted hands` |
| Perrine (1801) | `a Breton peasant woman of twenty-six in 1801, strong dark eyebrows, dark brown hair under a plain white linen cap, a small gap between her front teeth, sun-browned cheeks, brown wool bodice, faded blue linen apron` |
| Perrine (1827) | `the same Breton peasant woman twenty-five years older, fifty-one, strong dark eyebrows now greying, grey-streaked hair under a plain white linen cap, a small gap between her front teeth, lined sun-browned face, dark wool shawl over a brown bodice` |
| Mathurin (1801) | `a gaunt Breton peasant man of about sixty in 1801, long grey hair to the shoulders, short grey beard, wide-brimmed black felt hat, dark wool jacket with horn buttons, sharp amused eyes` |
| Yves (1827) | `a lean Breton peasant man of twenty-four in 1827, strong dark eyebrows like his mother's, unruly dark hair, sunburnt face, unbleached linen shirt, brown wool waistcoat, a hooked billhook at his belt` |

Chapeau et cheveux longs des hommes vers 1800 **[à sourcer]**.

### 5.5 Liste exhaustive des assets de la tranche verticale

**Blocs de style** (déjà inclus dans chaque prompt ci-dessous) :
- **B-PAYSAGE** : `Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain` ;
- **B-PORTRAIT** : `Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain` ;
- **B-OBJET** : `Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain`.

**Suffixes** :
- **NO** = `--no text, letters, words, writing, watermark, signature, frame, border, logo` ;
- **P16** = `--ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 250` ;
- **P23** = `--ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200` ;
- **P11** = `--ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200`.

Tous les fichiers vont dans `godot/art/`, sous leur nom exact (`Game.load_art(nom)` cherche `.png`, `.jpg`, `.jpeg`, `.webp`). Le prompt complet de chaque ligne est le texte de la colonne « Prompt », à copier tel quel : les blocs et les suffixes y sont écrits en entier.

| # | Fichier | Usage | Prompt complet |
|---|---|---|---|
| 1 | `ecran_titre` | Écran titre 16:9 (P0) | `A cross-section disc of an ancient oak trunk lying in wet winter grass at dawn, its growth rings glowing faintly like contour lines on a map, beyond it a Breton hedgerow landscape of low banks and distant pollarded trees receding into mist, huge luminous clouds torn open by a pale gold sunrise, the right third of the image calm and nearly empty pale sky and meadow for a menu, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 250 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 2 | `carton_prologue` | Carton « Prologue. La Saint-Saturnin » 16:9 (P1) | `A rain-soaked hedgerow bank at night seen at ground level, wet ivy and brambles bent by the wind, a single amber farm window glowing far away across a dark field, low racing indigo clouds with one torn gap of pale moonlight, the upper half calm dark sky left empty for a title, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, people` |
| 3 | `carton_chapitre1` | Carton « Chapitre premier. Le Premier Cerne » 16:9 (C0) | `A close still life on bare dark earth: a few fresh acorns on long slender stalks, one half pressed into a freshly turned clod, morning mist and soft cream light, a blurred hedge bank behind, the upper half soft pale mist left empty for a title, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 250 --no text, letters, words, writing, watermark, signature, frame, border, logo, people` |
| 4 | `fond_2026_nuit_tempete` | Illustration de transition 16:9, nuit de tempête (P1), pendant le calcul de L0 | `A violent autumn storm at night over the Breton bocage seen from a low hill, dark fields and hedgerow banks, distant trees bending under the wind, rain sweeping in long diagonal veils, enormous swirling indigo clouds lit from within by a cold moon, one tiny amber farm window, no single tree in the foreground, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, people, lightning` |
| 5 | `fond_2026_champ_matin` | Fond de scène 16:9 (P2) ; zone d'incrustation de l'arbre au centre gauche ; **image de référence de style** | `A waterlogged meadow in the Breton bocage the morning after a storm, puddles mirroring a washed pale sky, low raking light from the left, the remains of an old hedge bank as a long grassy hump in the middle distance, a farmhouse and a small trailer far away on the right, the left-centre middle ground an open empty stretch of flat grass with nothing standing on it, torn clouds clearing to cream and pale gold, crows in the distance, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, people, fallen tree, tree in foreground` |
| 6 | `fond_2026_grange_soir` | Fond de scène 16:9 (P4, C6) ; zone d'incrustation de la rondelle sur les tréteaux | `Interior of an old Breton stone barn at dusk, a heavy wooden workbench, two empty sawhorses in the centre with nothing on them, a clamp work lamp casting one warm amber pool of light, hand tools hanging on the wall including a long-handled hooked billhook, sawdust on the floor, the big door open on a deep blue twilight field and a torn evening sky, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, people, wood slice, log` |
| 7 | `fond_descente_cernes` | Illustration de transition 16:9, la descente (P5) ; rejouée à l'envers pour les retours | `Seen from directly above, concentric tree rings of oak wood with pale wide earlywood bands and dark thin latewood lines, the rings slowly turning into a spiral path that descends into a misty autumn hedgerow landscape at the centre, as if the wood opened into a valley, ink-dark edges dissolving into luminous fog, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 200 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, people` |
| 8 | `fond_1801_talus_novembre` | Fond de scène 16:9 (C1) ; trois PI de terrain : haut du talus, bas près du ruisseau, lande | `Late November morning in 1801 in the Breton countryside, thick soft fog, a freshly raised earth hedge bank of bare turned clods running across the middle ground with a wooden spade planted in it, above it on the right a rising heath of heather and gorse, below it on the left a small stream between rushes in a wet hollow, at the far edge of the field a single almost leafless wild cherry tree, no trees on the bank itself, pale cream light through the fog, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 250 --no text, letters, words, writing, watermark, signature, frame, border, logo, people, modern objects, fences` |
| 9 | `fond_1827_talus_fevrier` | Fond de scène 16:9 (C3) ; zone d'incrustation de l'arbre de 25 ans sur le talus, au centre | `A grey February morning in 1827 in the Breton bocage, a grassy settled hedge bank running across the field, its centre an open empty stretch of bank with nothing growing on it, bare hedges further along, a thatched farmhouse far away with a thin line of chimney smoke, cold diffuse light, a robin on a clod in the foreground, a long low winter sky of soft slate clouds with one pale silver opening, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, people, snow, frost, modern objects` |
| 10 | `fond_2026_champ_soir` | Fond de scène 16:9 (C5) ; même cadrage que n° 5, au couchant | `The same waterlogged meadow in the Breton bocage at sunset after a storm, long copper and rose light from the right, long shadows, puddles burning orange, the long grassy hump of an old hedge bank in the middle distance, a farmhouse far away with one lit window, the left-centre middle ground an open empty stretch of flat grass with nothing standing on it, torn clouds glowing copper under a deepening blue sky, a first star, Oil painting on linen, loose confident brushwork, broad strokes and palette-knife scumbles, stylised monumental sky with large soft-edged clouds, simplified shapes, deep atmospheric perspective, earthy palette of slate blue, peat brown, moss green, wet ochre and bone white, a single warm light source, quiet contemplative mood between melancholy and airy lightness, painterly not photographic, visible canvas grain --ar 16:9 --v 7 --style raw --stylize 150 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, people, fallen tree, tree in foreground` |
| 11 | `portrait_lise_reference` | Référence de production de Lise (source `--oref`, non affichée) | `a French woman of thirty-four, oval face, light freckles, a thin pale scar through the left eyebrow, shoulder-length chestnut hair tied back loosely, grey-green eyes, waxed olive field jacket over a charcoal wool sweater, calm neutral expression, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 12 | `portrait_lise_neutre` | Portrait de dialogue (P2, P4, C1, C3, C5, C6) | `a French woman of thirty-four, oval face, light freckles, a thin pale scar through the left eyebrow, shoulder-length chestnut hair tied back loosely, grey-green eyes, waxed olive field jacket over a charcoal wool sweater, reserved neutral expression, lips closed, steady gaze, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_lise_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 13 | `portrait_lise_attentive` | Portrait de dialogue | `a French woman of thirty-four, oval face, light freckles, a thin pale scar through the left eyebrow, shoulder-length chestnut hair tied back loosely, grey-green eyes, waxed olive field jacket over a charcoal wool sweater, attentive expression with a faint dry half-smile, one eyebrow slightly raised, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_lise_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 14 | `portrait_lise_troublee` | Portrait de dialogue | `a French woman of thirty-four, oval face, light freckles, a thin pale scar through the left eyebrow, shoulder-length chestnut hair tied back loosely, grey-green eyes, waxed olive field jacket over a charcoal wool sweater, troubled expression, brows drawn together, eyes wide and glistening, lips slightly parted, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_lise_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 15 | `portrait_armand_reference` | Référence de production d'Armand (non affichée) | `a French farmer of eighty-one, broad weathered ruddy face, white stubble, heavy white eyebrows, deep crow's feet, faded navy flat cap, worn blue cotton work jacket, large knotted hands, neutral expression, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 16 | `portrait_armand_neutre` | Portrait de dialogue (P2, P4, C5) | `a French farmer of eighty-one, broad weathered ruddy face, white stubble, heavy white eyebrows, deep crow's feet, faded navy flat cap, worn blue cotton work jacket, large knotted hands, gruff closed expression, mouth set in a flat line, looking slightly away, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_armand_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 17 | `portrait_armand_mefiant` | Portrait de dialogue | `a French farmer of eighty-one, broad weathered ruddy face, white stubble, heavy white eyebrows, deep crow's feet, faded navy flat cap, worn blue cotton work jacket, large knotted hands, suspicious expression, eyes narrowed under the heavy brows, chin lowered, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_armand_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 18 | `portrait_armand_emu` | Portrait de dialogue | `a French farmer of eighty-one, broad weathered ruddy face, white stubble, heavy white eyebrows, deep crow's feet, faded navy flat cap, worn blue cotton work jacket, large knotted hands, quietly moved expression, eyes wet and looking into the distance, the ghost of a smile, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_armand_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 19 | `portrait_perrine1801_reference` | Référence de production de Perrine jeune (non affichée ; source aussi de Perrine 1827) | `a Breton peasant woman of twenty-six in 1801, strong dark eyebrows, dark brown hair under a plain white linen cap, a small gap between her front teeth, sun-browned cheeks, brown wool bodice, faded blue linen apron, neutral expression, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 20 | `portrait_perrine1801_rieuse` | Portrait de dialogue (C1) | `a Breton peasant woman of twenty-six in 1801, strong dark eyebrows, dark brown hair under a plain white linen cap, a small gap between her front teeth, sun-browned cheeks, brown wool bodice, faded blue linen apron, laughing openly, the gap in her teeth showing, eyes creased with mischief, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1801_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 21 | `portrait_perrine1801_serieuse` | Portrait de dialogue (C1) | `a Breton peasant woman of twenty-six in 1801, strong dark eyebrows, dark brown hair under a plain white linen cap, a small gap between her front teeth, sun-browned cheeks, brown wool bodice, faded blue linen apron, serious grieving expression, jaw tight, eyes lowered, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1801_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 22 | `portrait_perrine1801_mefiante` | Portrait de dialogue (C1) | `a Breton peasant woman of twenty-six in 1801, strong dark eyebrows, dark brown hair under a plain white linen cap, a small gap between her front teeth, sun-browned cheeks, brown wool bodice, faded blue linen apron, wary expression, head drawn back, one eyebrow lifted, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1801_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 23 | `portrait_perrine1827_reference` | Référence de production de Perrine âgée (non affichée) | `the same Breton peasant woman twenty-five years older, fifty-one, strong dark eyebrows now greying, grey-streaked hair under a plain white linen cap, a small gap between her front teeth, lined sun-browned face, dark wool shawl over a brown bodice, neutral expression, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1801_reference> --ow 80 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 24 | `portrait_perrine1827_grave` | Portrait de dialogue (C3) | `the same Breton peasant woman twenty-five years older, fifty-one, strong dark eyebrows now greying, grey-streaked hair under a plain white linen cap, a small gap between her front teeth, lined sun-browned face, dark wool shawl over a brown bodice, grave composed expression, steady tired eyes, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1827_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 25 | `portrait_perrine1827_saisie` | Portrait de dialogue (C3, reconnaissance) | `the same Breton peasant woman twenty-five years older, fifty-one, strong dark eyebrows now greying, grey-streaked hair under a plain white linen cap, a small gap between her front teeth, lined sun-browned face, dark wool shawl over a brown bodice, stunned expression of recognition, eyes wide, one hand half raised to her mouth, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1827_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 26 | `portrait_perrine1827_tendre` | Portrait de dialogue (C3) | `the same Breton peasant woman twenty-five years older, fifty-one, strong dark eyebrows now greying, grey-streaked hair under a plain white linen cap, a small gap between her front teeth, lined sun-browned face, dark wool shawl over a brown bodice, tender rueful smile, the gap in her teeth just visible, softened eyes, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_perrine1827_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 27 | `portrait_mathurin_reference` | Référence de production de Mathurin (non affichée) | `a gaunt Breton peasant man of about sixty in 1801, long grey hair to the shoulders, short grey beard, wide-brimmed black felt hat, dark wool jacket with horn buttons, sharp amused eyes, neutral expression, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 28 | `portrait_mathurin_bougon` | Portrait de dialogue (C1) | `a gaunt Breton peasant man of about sixty in 1801, long grey hair to the shoulders, short grey beard, wide-brimmed black felt hat, dark wool jacket with horn buttons, sharp amused eyes, grumpy scowl, lower lip pushed out, brows knotted, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_mathurin_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 29 | `portrait_mathurin_narquois` | Portrait de dialogue (C1) | `a gaunt Breton peasant man of about sixty in 1801, long grey hair to the shoulders, short grey beard, wide-brimmed black felt hat, dark wool jacket with horn buttons, sharp amused eyes, sly mocking grin on one side of the mouth, head tilted, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_mathurin_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 30 | `portrait_mathurin_songeur` | Portrait de dialogue (C1) | `a gaunt Breton peasant man of about sixty in 1801, long grey hair to the shoulders, short grey beard, wide-brimmed black felt hat, dark wool jacket with horn buttons, sharp amused eyes, pensive far-away look, mouth relaxed, gaze lowered to the ground, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_mathurin_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 31 | `portrait_yves_reference` | Référence de production d'Yves (non affichée) | `a lean Breton peasant man of twenty-four in 1827, strong dark eyebrows like his mother's, unruly dark hair, sunburnt face, unbleached linen shirt, brown wool waistcoat, a hooked billhook at his belt, neutral expression, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 32 | `portrait_yves_presse` | Portrait de dialogue (C3) | `a lean Breton peasant man of twenty-four in 1827, strong dark eyebrows like his mother's, unruly dark hair, sunburnt face, unbleached linen shirt, brown wool waistcoat, a hooked billhook at his belt, impatient expression, breath visible in cold air, eyes glancing sideways, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_yves_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 33 | `portrait_yves_bute` | Portrait de dialogue (C3) | `a lean Breton peasant man of twenty-four in 1827, strong dark eyebrows like his mother's, unruly dark hair, sunburnt face, unbleached linen shirt, brown wool waistcoat, a hooked billhook at his belt, stubborn expression, arms crossed, jaw set, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_yves_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 34 | `portrait_yves_convaincu` | Portrait de dialogue (C3) | `a lean Breton peasant man of twenty-four in 1827, strong dark eyebrows like his mother's, unruly dark hair, sunburnt face, unbleached linen shirt, brown wool waistcoat, a hooked billhook at his belt, relieved satisfied grin, shoulders relaxed, Oil portrait study on linen, head and shoulders, three-quarter view, loose brushwork with a carefully readable face, soft window light from the left, plain warm grey background, earthy palette of slate blue, peat brown, ochre and bone white, painterly not photographic, visible canvas grain --ar 2:3 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --oref <URL_portrait_yves_reference> --ow 150 --no text, letters, words, writing, watermark, signature, frame, border, logo, modern clothing` |
| 35 | `objet_tariere` | Objet d'inventaire 1:1 : tarière de Pressler de Lise (§2.3 ; carotte en C5) | `A Swedish-style increment borer for sampling tree cores: a T-shaped steel handle with a long thin hollow auger bit and a slim extractor spoon lying beside it, worn steel with a few scratches, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, engraving, brand` |
| 36 | `objet_loupe` | Objet d'inventaire 1:1 : loupe de Lise ; aussi curseur de lecture de la rondelle (P4) | `A small folding botanist's hand lens with a brass rim and a black horn case, opened, catching one warm highlight, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, engraving, brand` |
| 37 | `objet_gland` | Objet d'inventaire 1:1 (C1, graine du chêne) | `Three fresh pedunculate oak acorns hanging together at the end of one long slender stalk, glossy brown with pale stripes, scaly cups, one small lobed oak leaf turning brown, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 38 | `objet_chataigne` | Objet d'inventaire 1:1 (C1, graine du châtaignier) | `A sweet chestnut burr split open in four spiny green-brown valves revealing two glossy mahogany chestnuts with pale bases and small tufted tips, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 39 | `objet_noyau_merise` | Objet d'inventaire 1:1 (C1, graine du merisier) | `A few small round pale wild cherry stones on a curled dry wild cherry leaf with a finely toothed edge, one dark red shrivelled cherry beside them, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo` |
| 40 | `objet_livre_heures` | Objet d'inventaire 1:1 (C5) ; peint fermé, la page ouverte est composée par le jeu | `A small closed prayer book of the early nineteenth century, worn dark brown calf leather with rubbed corners, a faded ribbon marker hanging out, a pressed oak leaf peeking from the pages, plain cover without any ornament, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, cross, open book` |
| 41 | `objet_serpe` | Objet d'inventaire 1:1 (C3, si `libre`) : la serpe de Mathurin | `An old hand-forged billhook with a broad hooked blade and a short worn ash-wood handle bound with an iron ferrule, the edge freshly sharpened and bright, the rest dark and pitted, Oil still-life study on linen, a single object centered with generous empty margin, soft light from the upper left, plain warm grey background, loose brushwork, earthy palette of peat brown, ochre, slate blue and bone white, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 100 --sref <URL_REF_STYLE> --sw 200 --no text, letters, words, writing, watermark, signature, frame, border, logo, engraving, brand` |
| 42 | `texture_parchemin` | Texture d'interface 1:1 raccordable : boîte de dialogue des époques anciennes (C1, C3), étirée en `NinePatchRect` | `Seamless texture of old handmade laid paper, warm ivory with faint chain lines, soft foxing spots and very subtle water stains, evenly lit flat scan, no objects, Oil still-life study on linen, soft light, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 50 --tile --no text, letters, words, writing, watermark, signature, frame, border, logo, shadows, folds` |
| 43 | `texture_carnet` | Texture d'interface 1:1 raccordable : carnet de Lise et boîte de dialogue de 2026 (P1, P2, P4, C5, C6) | `Seamless texture of a modern field notebook page, off-white cream paper with a faint pale blue square grid, slight soft grain, a very faint coffee ring far in one corner, evenly lit flat scan, no objects, Oil still-life study on linen, soft light, painterly not photographic, visible canvas grain --ar 1:1 --v 7 --style raw --stylize 50 --tile --no text, letters, words, writing, watermark, signature, frame, border, logo, shadows, folds` |

**Rendu par le jeu, pas par Midjourney** :
- la rondelle (`RingView`, données du moteur) ;
- l'arbre dans les fonds (incrustation) ;
- la page ouverte du livre d'heures (texte en police manuscrite sur `texture_parchemin`) ;
- l'encre du Lieu (effet de texte, §7.5) ;
- la carte de progression du calcul.

**Contrôle de fin du lot d'images** : chaque fichier existe dans `godot/art/` sous ce nom, et l'auto-test du récit vérifie que tout nom de fond, de portrait ou d'objet cité par les données des scènes figure dans ce tableau, et inversement (§8, lot 5).

---

## 6. Format de données des scènes

### 6.1 Choix : JSON, un fichier par scène

**Retenu : JSON.**
- Fichiers `godot/story/scenes/<id>.json` et `godot/story/passages/<id>.json`, plus `godot/story/canon.json`, `objets.json` et `personnages.json`.

**Raisons**
- **Versionnable et lisible.** Un diff de JSON montre la réplique changée, rien d'autre. Une Resource `.tres` mêle au texte des `uid`, des `ext_resource` et des identifiants de sous-ressources qui changent quand on rouvre l'éditeur.
- **Le projet construit son interface en code**, sans éditeur. `main.tscn` et `title.tscn` ne font que quelques lignes. Une `.tres` à classes Resource personnalisées pousserait vers l'éditeur, qui n'est pas l'outil de ce dépôt.
- **Écrit par un auteur, pas par un programmeur.** N'importe quel éditeur de texte suffit. Les dialogues pourront être extraits vers des fichiers de traduction (CSV ou PO, feuille de route M7) par un script qui lit les clés `texte`.
- **Validable.** Le linter de l'auto-test parcourt le JSON (§8, lot 6) : nœuds orphelins, `aller` vers un nœud absent, jeton inconnu, nom d'image absent de la bible, réplique du Lieu sans jeton.
- **Natif.** `JSON.parse_string` existe. Le RON n'a pas d'analyseur en GDScript.

**Pièges connus**
- Le JSON de Godot rend tous les nombres en `float` : `int()` explicite sur les champs entiers.
- Pas de commentaires : on utilise une clé `"_note"`, ignorée par le chargeur.

**Écarté**
- Les modules tiers de dialogue : une dépendance de plus pour un seul développeur, et un format qui n'est pas le nôtre.
- Les langages de narration à syntaxe propre : excellents, mais il faudrait écrire ou maintenir un interprète GDScript.

### 6.2 Schéma

```text
Scene {
  format: "genus-loci-scene", version: 1,
  id: string,                      // = nom du fichier
  titre: string,                   // carnet, sauvegarde
  epoque: { annee, mois, jour, heure? },
  ligne: "courante" | "L0",        // la ligne dont on lit le relevé
  fond: string,                    // nom pour Game.load_art (bible §5)
  boite: "texture_carnet" | "texture_parchemin",
  audio: { ambiance?: string, musique?: string },
  incrustation?: {                 // l'arbre (ou la rondelle) rendu dans la toile
    source: "arbre" | "rondelle" | "rondelles",
    moment: string,                // clé de sauvegarde de la ligne : "veille_2026", "post_2026", "1827"…
    rect: [x0, y0, x1, y1],        // normalisé 0..1 dans le fond
    sol_y: number,                 // ligne de sol (normalisée) où poser le collet
    soleil: { azimut_deg, hauteur_deg, couleur },
    camera: { yaw_deg, pitch_deg, cadrage: "arbre" | "souche" | "couche" }
  },
  personnages: [ { id, cote: "gauche" | "droite" } ],
  entree: noeud_id,
  pi: [ PI ],
  noeuds: { noeud_id: Noeud }
}

PI { id, etiquette (1 à 3 mots), zone: [[x,y], …] (polygone normalisé),
     si?: Cond, une_fois?: bool, aller?: noeud_id, effets?: [Effet] }

Noeud { repliques: [Replique], choix?: [Choix], suite?: noeud_id | null, effets?: [Effet] }

Replique { qui: "lise" | "armand" | … | "lieu" | "carnet" | "narration",
           expr?: string,          // → portrait_<qui>_<expr> (Perrine : perrine1801 / perrine1827)
           texte: string,          // avec jetons {espace.cle|format}
           si?: Cond, poetique?: bool }

Choix { texte, si?: Cond,          // si faux : choix CACHÉ
        indice_si?: Cond, indice?: string,   // si faux et indice : visible, barré, avec l'indice
        une_fois?: bool, effets?: [Effet], aller?: noeud_id }

Cond =  ["vrai", var] | ["faux", var] | ["==", var, valeur] | ["!=", var, valeur]
      | ["<", var, n] | ["<=", var, n] | [">", var, n] | [">=", var, n]
      | ["a", objet_id] | ["et", Cond, …] | ["ou", Cond, …] | ["non", Cond]

Effet = ["fixe", var, valeur] | ["ajoute", var, n] | ["objet+", id] | ["objet-", id]
      | ["carnet", texte] | ["ligne", cle, valeur] | ["passage", passage_id]
      | ["scene", scene_id] | ["audio", fichier] | ["fin"]
```

**Passage**

```text
Passage {
  format: "genus-loci-passage", version: 1, id,
  type: "constat" | "semer" | "tailler_traverser",
  ligne: "L0" | "courante",
  depart: { charger: moment }                                   // une sauvegarde de la ligne
        | { espece: "ligne.essence", sol: "ligne.site", graine: 1801, annees: 0 },
  verrous: { especes, sol, graine, taille, tempete, secheresse, sauvegarde_rapide, vitesse_max_ans_s },
  taille?: { ops_permises: ["top:2.5"] | ["raise:3"] | [] | "toutes", temoin: Cond },
  actions?: [ { id, libelle, op: ["storm", "$G"] } ],
  jalons?: [ { annee_indice, jour, texte, si?, pause: bool } ],
  objectifs?: [ { id, libelle, quand: "panneau:meca" | "panneau:sol" | "calque:eau" | "survol:racines" | "coupe" | "action:<id>", effets } ],
  arret: { jour_cible?: [annee_indice, jour], ou_mort_du_tronc: bool, apres_action?: id },
  traversee?: { coutume: "ligne.taille_1827", jusqua: [224, 333], tempete_finale: "$G" },
  releve: [ moments ],                                          // quand prendre les relevés
  sortie: { scene, noeud? }
}
```

**Le canon** (`canon.json`)
- On reprend la syntaxe des opérations scriptées de `DENDRO_PRUNE` (`annee:jour:op:arg`) pour qu'un même texte serve au jeu, au banc et à l'auto-test.
- L'op `drought` est **[à ajouter]** à l'analyseur, aujourd'hui dans `prune_tool.gd` et à extraire en `scripted_ops.gd`.

```json
{
  "format": "genus-loci-canon", "version": 1,
  "graine": 1801, "annee_zero": 1802, "G": 35.0,
  "communs": ["174:121:drought:1", "174:258:drought:0", "185:288:storm:38", "224:333:storm:$G"],
  "geste_1827": { "etete": "25:40:top:2.5", "elague": "25:40:raise:3", "laisse": null, "libre": null },
  "coutumes": {
    "etete":  ["34:40:pollard:0", "43:40:pollard:0", "52:40:pollard:0", "61:40:pollard:0", "70:40:pollard:0", "79:40:pollard:0", "88:40:pollard:0", "97:40:pollard:0", "106:40:pollard:0", "115:40:pollard:0", "124:40:pollard:0", "133:40:pollard:0", "142:40:pollard:0", "151:40:pollard:0", "160:40:pollard:0"],
    "elague": ["115:40:coppice:0?vivant"],
    "laisse": [],
    "libre":  []
  },
  "L0": { "essence": "quercus_robur", "site": "brown_forest_soil", "taille_1827": "etete" }
}
```

Le suffixe `?vivant` signifie : l'op n'est appliquée que si le tronc vit à cette date (lecture de `get_trunk_alive`). `geste_1827` n'est appliqué que pour L0. Pour une ligne jouée, le geste est celui du joueur, déjà dans le journal de `L1_1827_taille.ron`. Le `storm:$G` final est sauté si l'arbre est déjà couché.

### 6.3 Variables et relevé

| Espace | Stockage | Écrit par | Exemples |
|---|---|---|---|
| `story.*` | `etat.json` | effets des scènes et objectifs des passages | `confiance_perrine` (int), `nom_donne`, `constat_fait`, `a_vu_vitesse_critique`, `a_vu_sol`, `a_vu_racines`, `a_vu_temoin`, `veut_temoin`, `lieu_nomme`, `rondelle_promise` |
| `ligne.*` | `etat.json`, par ligne | effets `["ligne", …]` | `essence` (id du registre), `site` (nom de sol), `taille_1827`, `essence_article` (« un chêne »), `site_texte` (« le haut du talus ») |
| `rel.*` | `etat.json`, par ligne, recalculé après chaque rejeu | `releve.gd` uniquement | voir ci-dessous |
| `rel0.*` | idem, pour L0 | `releve.gd` | mêmes clés |

**Clés du relevé de la tranche.** Toutes sont lues par des API existantes. « pré » désigne le relevé de la veille de la tempête de 2026, « post » celui du lendemain.

| Clé | Source |
|---|---|
| `etat` | classement du §3.4 (post) |
| `rafale_ms`, `rafale_kmh` | G (canon) |
| `crit_deracinement`, `crit_tronc`, `crit_branche`, `premier_mode`, `premier_mode_kmh` | `get_mechanics(G)` (pré) : `critical_uproot`, `critical_stem`, `critical_limb`, `first_label`, `first_speed` |
| `casse_hauteur_m`, `nb_degats_2026` | `get_wind_history()` (post) : entrées de la tempête de 2026, `height_m` |
| `collet_cm` | `get_collar_diameter_cm()` |
| `eau_sol`, `sol_sature` | `get_soil_water()` (pré) ; seuil de saturation : **calibration de récit à fixer au lot 0**, après avoir vérifié l'unité et l'échelle renvoyées **[à vérifier]** |
| `hauteur_m`, `dbh_cm`, `age_ans` | `get_height_m`, `get_trunk_diameter_cm`, `get_age_years` (pré) |
| `nb_cernes`, `annee_germination` | `get_ring_widths().size()`, `annee_zero` |
| `cerne_1976_mm`, `cerne_1966_1975_mm` | `get_ring_widths()` : indice 174 ; moyenne des indices 164 à 173 |
| `annee_cerne_min_recent`, `indice_cerne_min_recent`, `cerne_min_recent_mm` | `get_ring_widths()` : minimum sur les **indices 168 à 224 (1970 à 2026)**, fenêtre fixe qui exclut le semis ; l'année est 1802 + l'indice |
| `recoupes`, `tetes`, `derniere_emonde` | `get_prune_metrics()` (`pollard_max_recuts`, `pollard_heads`) ; `get_prune_journal()` (année max d'une recoupe) |
| `annee_mort`, `rejets`, `cause_libelle` | `get_vitality()` : `death_age`, `resprouted`, `cause` (**affichage seulement**) |
| `t1987_kind`, `t1987_texte` | `get_wind_history()`, entrée de 1987 |
| `h1812_m`, `h1827_m`, `dbh1827_cm`, `houppier1827_m`, `vigueur1827`, `stress_moyen_1802_1826`, `h1851_m`, `dbh1917_cm`, `mois_debourrement_1802` | relevés aux jalons (`get_height_m`, `get_trunk_diameter_cm`, `get_crown_radius_m`, `get_vitality().vigour`, `get_ring_stress`, `get_phase` + `get_day_of_year`) |
| `annees_retenues` | règle du §3.4 : `get_ring_forced_drought`, `get_ring_widths`, `get_wind_history`, `get_prune_journal` |
| `etat_texte` | libellé français de `etat` (table fixe dans `story_text.gd`) |
| `hash` | `get_state_hash()` (post) |

### 6.4 Jetons et formateurs

Syntaxe : `{espace.cle|format|arg}`. Toute clé absente fait échouer le linter, et s'affiche `⟨?⟩` en jeu, sans planter. Les nombres suivent l'usage français : virgule décimale, espace insécable fine avant `%`.

| Format | Effet | Exemple |
|---|---|---|
| `n0` | entier arrondi | 126 |
| `m1` | mètres, une décimale | 18,4 |
| `mm2` | millimètres, deux décimales | 0,85 |
| `ms0` | m/s arrondi | 34 |
| `kmh0` | m/s → km/h, arrondi | 122 |
| `pct` | 0..1 → pourcentage | 87 % |
| `desc\|k` | liste d'années, décroissante, k premières, séparées par « . » | 1987. 1976. 1962 |
| `liste` | liste d'années, croissante, « , » et « et » | 1827, 1836 et 1976 |
| `premiere_apres_<a>` | première année de la liste postérieure à `a` | 1836 |

### 6.5 Exemple complet : `godot/story/scenes/p2_champ_matin.json`

```json
{
  "format": "genus-loci-scene",
  "version": 1,
  "id": "p2_champ_matin",
  "titre": "Le champ du Vau-Ruffier, au matin",
  "epoque": { "annee": 2026, "mois": 11, "jour": 29, "heure": "09:10" },
  "ligne": "L0",
  "fond": "fond_2026_champ_matin",
  "boite": "texture_carnet",
  "audio": { "ambiance": "amb_matin_apres_tempete.ogg", "musique": null },
  "incrustation": {
    "source": "arbre",
    "moment": "post_2026",
    "rect": [0.10, 0.20, 0.52, 0.86],
    "sol_y": 0.80,
    "soleil": { "azimut_deg": 135, "hauteur_deg": 12, "couleur": "#f1ead6" },
    "camera": { "yaw_deg": 205, "pitch_deg": 4, "cadrage": "couche" }
  },
  "personnages": [ { "id": "lise", "cote": "gauche" }, { "id": "armand", "cote": "droite" } ],
  "entree": "ouverture",
  "pi": [
    { "id": "arbre", "etiquette": "L'arbre",
      "zone": [[0.12, 0.55], [0.50, 0.50], [0.52, 0.84], [0.10, 0.86]],
      "aller": "pi_arbre" },
    { "id": "galette", "etiquette": "La galette racinaire",
      "zone": [[0.36, 0.40], [0.47, 0.38], [0.48, 0.78], [0.35, 0.80]],
      "si": ["==", "rel.etat", "deracine"], "une_fois": true, "aller": "pi_galette" },
    { "id": "chandelle", "etiquette": "La cassure",
      "zone": [[0.24, 0.30], [0.34, 0.30], [0.34, 0.60], [0.24, 0.60]],
      "si": ["==", "rel.etat", "tronc_casse"], "une_fois": true, "aller": "pi_chandelle" },
    { "id": "ornieres", "etiquette": "Les ornières",
      "zone": [[0.55, 0.86], [0.80, 0.84], [0.82, 0.98], [0.52, 0.99]],
      "une_fois": true, "aller": "pi_ornieres" },
    { "id": "talus", "etiquette": "Le talus",
      "zone": [[0.40, 0.58], [0.95, 0.55], [0.95, 0.64], [0.40, 0.66]],
      "une_fois": true, "aller": "pi_talus" },
    { "id": "remorque", "etiquette": "La remorque",
      "zone": [[0.83, 0.60], [0.93, 0.60], [0.93, 0.70], [0.83, 0.70]],
      "une_fois": true, "aller": "pi_remorque" },
    { "id": "armand", "etiquette": "Armand",
      "zone": [[0.70, 0.45], [0.80, 0.45], [0.80, 0.85], [0.70, 0.85]],
      "aller": "hub_armand" }
  ],
  "noeuds": {
    "ouverture": {
      "repliques": [
        { "qui": "carnet", "texte": "Saint-Hervelin, lieu-dit le Vau-Ruffier. 29 novembre, 9 h 10. Treizième arbre de ma liste." },
        { "qui": "armand", "expr": "neutre", "texte": "C'est vous, la dame des arbres." },
        { "qui": "lise", "expr": "neutre", "texte": "Lise Ruaudel. La mairie m'a donné votre nom." },
        { "qui": "armand", "expr": "neutre", "texte": "La mairie donne tout le monde." },
        { "qui": "armand", "expr": "neutre", "si": ["==", "rel.etat", "deracine"],
          "texte": "Il est là. Enfin, il est par terre. Regardez tant que vous voulez, il ne se sauvera plus." },
        { "qui": "armand", "expr": "neutre", "si": ["==", "rel.etat", "tronc_casse"],
          "texte": "Il est là. Ce qui en tient debout." }
      ],
      "suite": null
    },
    "pi_arbre": {
      "repliques": [
        { "qui": "lise", "expr": "neutre", "si": ["faux", "story.constat_fait"],
          "texte": "Je le regarde d'abord. Je parlerai après." },
        { "qui": "carnet", "si": ["vrai", "story.constat_fait"],
          "texte": "Point faible la veille : {rel.premier_mode}, vers {rel.premier_mode_kmh|n0} km/h. Rafale de la nuit : {rel.rafale_kmh|n0} km/h." }
      ],
      "effets": [],
      "choix": [
        { "texte": "Le regarder de près", "si": ["faux", "story.constat_fait"],
          "effets": [["passage", "p3_chablis"]] },
        { "texte": "Revenir", "si": ["vrai", "story.constat_fait"], "aller": null }
      ]
    },
    "pi_galette": {
      "repliques": [
        { "qui": "carnet",
          "texte": "Une galette de terre et de racines haute comme un homme, debout comme une porte. Diamètre au collet : {rel.collet_cm|n0} centimètres." }
      ],
      "effets": [["carnet", "Galette racinaire, collet {rel.collet_cm|n0} cm."]]
    },
    "pi_chandelle": {
      "repliques": [
        { "qui": "carnet",
          "texte": "Le tronc s'arrête à {rel.casse_hauteur_m|m1} mètres, dans une gerbe d'échardes. Sous la cassure, l'écorce est intacte. Il y a là des bourgeons qui dorment depuis des années." }
      ],
      "effets": [["carnet", "Tronc cassé à {rel.casse_hauteur_m|m1} m : chandelle, rejets attendus."]]
    },
    "pi_ornieres": {
      "repliques": [
        { "qui": "carnet", "si": ["vrai", "rel.sol_sature"],
          "texte": "L'eau tient dans les traces de roues. La veille, le sol était plein : {rel.eau_sol|pct} de sa réserve." },
        { "qui": "carnet", "si": ["faux", "rel.sol_sature"],
          "texte": "Moins d'eau que je ne l'aurais cru. Ce n'est donc pas la terre qui a lâché la première." }
      ],
      "effets": [["fixe", "story.a_vu_sol", true]]
    },
    "pi_talus": {
      "repliques": [
        { "qui": "carnet",
          "texte": "Il ne reste du talus qu'une bosse d'une quarantaine de pas. Il s'arrête net à dix pas de l'arbre, comme si on avait reculé devant lui." }
      ]
    },
    "pi_remorque": {
      "repliques": [
        { "qui": "carnet", "texte": "Une tronçonneuse posée sur une remorque, guide de quatre-vingt-dix. Quelqu'un a déjà décidé." }
      ]
    },
    "hub_armand": {
      "repliques": [],
      "choix": [
        { "texte": "« Il est là depuis quand ? »", "une_fois": true, "aller": "armand_age" },
        { "texte": "« Cette tête a été émondée. »", "une_fois": true,
          "si": [">", "rel.recoupes", 0], "aller": "armand_emonde" },
        { "texte": "« Qu'est-ce que vous allez en faire ? »", "aller": "armand_projet" },
        { "texte": "« Il n'est pas tombé par hasard. »",
          "si": ["vrai", "story.constat_fait"], "aller": "armand_cause" },
        { "texte": "Laisser Armand", "aller": null }
      ]
    },
    "armand_age": {
      "repliques": [
        { "qui": "armand", "expr": "neutre", "texte": "Depuis avant tout le monde. Mon père disait deux cents ans. Mon père disait beaucoup de choses." },
        { "qui": "lise", "expr": "attentive", "texte": "On peut compter." },
        { "qui": "armand", "expr": "mefiant", "texte": "Compter, c'est pour les sous." }
      ],
      "suite": "hub_armand"
    },
    "armand_emonde": {
      "repliques": [
        { "qui": "armand", "expr": "emu", "texte": "Tous les neuf hivers. La dernière fois, c'était l'hiver de mes dix-sept ans. Mon père en haut, la serpe à la ceinture. Moi en bas, pour faire les fagots." },
        { "qui": "lise", "expr": "attentive", "texte": "Et après ?" },
        { "qui": "armand", "expr": "neutre", "texte": "Après, on a eu le fioul. On n'avait plus besoin de fagots, alors on n'avait plus besoin de monter. Les branches sont devenues des troncs. Elles ont fait comme elles ont voulu." }
      ],
      "effets": [["carnet", "Dernière émonde : hiver {rel.derniere_emonde}. {rel.recoupes|n0} émondes en tout."]],
      "suite": "hub_armand"
    },
    "armand_projet": {
      "repliques": [
        { "qui": "armand", "expr": "neutre", "texte": "Demain, Le Gall vient avec sa grosse scie. Trois hivers de chauffage. Quatre, si on est économe." },
        { "qui": "lise", "expr": "neutre", "si": ["faux", "story.constat_fait"], "texte": "Laissez-moi le regarder d'abord." },
        { "qui": "lise", "expr": "attentive", "si": ["vrai", "story.constat_fait"], "texte": "Laissez-moi la journée. Et une rondelle. Au pied, juste au-dessus des racines." },
        { "qui": "armand", "expr": "mefiant", "si": ["vrai", "story.constat_fait"], "texte": "Pour quoi faire, une rondelle ?" },
        { "qui": "lise", "expr": "neutre", "si": ["vrai", "story.constat_fait"], "texte": "Pour savoir ce qu'il a vécu." },
        { "qui": "armand", "expr": "neutre", "si": ["vrai", "story.constat_fait"], "texte": "Il a vécu ici. C'est tout ce qu'il a fait." }
      ],
      "suite": "hub_armand"
    },
    "armand_cause": {
      "repliques": [
        { "qui": "lise", "expr": "neutre",
          "si": ["et", ["==", "rel.etat", "deracine"], ["vrai", "story.a_vu_vitesse_critique"]],
          "texte": "Ses racines tenaient jusqu'à {rel.crit_deracinement|ms0} mètres par seconde de rafale, à peu près {rel.crit_deracinement|kmh0} km/h. Cette nuit, il en est venu {rel.rafale_kmh|n0}." },
        { "qui": "lise", "expr": "neutre",
          "si": ["et", ["==", "rel.etat", "deracine"], ["faux", "story.a_vu_vitesse_critique"]],
          "texte": "Il a cédé par les racines. Je vous dirai pourquoi quand j'aurai regardé de plus près." },
        { "qui": "lise", "expr": "neutre",
          "si": ["et", ["==", "rel.etat", "deracine"], ["vrai", "rel.sol_sature"], ["vrai", "story.a_vu_sol"]],
          "texte": "Et la terre était pleine d'eau. Une terre gorgée tient mal une racine." },
        { "qui": "lise", "expr": "neutre", "si": ["==", "rel.etat", "tronc_casse"],
          "texte": "Le tronc a cédé à {rel.casse_hauteur_m|m1} mètres. Sa limite était vers {rel.crit_tronc|kmh0} km/h. Sous la cassure, il reste des bourgeons endormis. Au printemps, il repartira." },
        { "qui": "armand", "expr": "emu", "si": ["==", "rel.etat", "tronc_casse"],
          "texte": "Une chandelle. Mon grand-père en avait une au bout du chemin. Elle a fait des feuilles pendant trente ans." },
        { "qui": "armand", "expr": "mefiant", "texte": "Vous dites ça comme un médecin." },
        { "qui": "lise", "expr": "troublee", "texte": "Les médecins arrivent avant." },
        { "qui": "armand", "expr": "neutre", "texte": "Bon. Une rondelle. Une seule. Et vous me direz son âge. Je voudrais savoir si mon père mentait." }
      ],
      "effets": [
        ["fixe", "story.rondelle_promise", true],
        ["audio", "sfx_tronconneuse_loin.ogg"],
        ["scene", "p4_grange_soir"]
      ]
    }
  }
}
```

**Règles du moteur de scènes pour cet exemple**
- Les répliques dont le `si` est faux sont sautées.
- Un nœud sans `choix` et `suite: null` rend la main aux PI.
- `une_fois` cache un PI ou un choix déjà pris : la mémoire en est `story._pris.<scene>.<id>`.
- Le passage `p3_chablis` revient par sa `sortie` sur `p2_champ_matin`, nœud `hub_armand`, avec `story.constat_fait = true` posé par le passage.

**Exemple de passage** : `godot/story/passages/p3_chablis.json` (extrait de référence) :

```json
{
  "format": "genus-loci-passage", "version": 1, "id": "p3_chablis",
  "type": "constat", "ligne": "L0",
  "depart": { "charger": "veille_2026" },
  "verrous": { "especes": true, "sol": true, "graine": true, "taille": true, "tempete": true,
               "secheresse": true, "sauvegarde_rapide": true, "vitesse_max_ans_s": 0 },
  "actions": [ { "id": "rejouer_nuit", "libelle": "Rejouer la nuit", "op": ["storm", "$G"] } ],
  "objectifs": [
    { "id": "meca", "libelle": "Lire le point faible", "quand": "panneau:meca",
      "effets": [["fixe", "story.a_vu_vitesse_critique", true]] },
    { "id": "sol", "libelle": "Regarder la terre", "quand": "panneau:sol",
      "effets": [["fixe", "story.a_vu_sol", true]] },
    { "id": "racines", "libelle": "Voir les racines", "quand": "survol:racines",
      "effets": [["fixe", "story.a_vu_racines", true]] }
  ],
  "arret": { "apres_action": "rejouer_nuit" },
  "releve": [],
  "sortie": { "scene": "p2_champ_matin", "noeud": "hub_armand",
              "effets": [["fixe", "story.constat_fait", true]] }
}
```

Le relevé de L0 est déjà calculé : ce passage ne relève rien. Il vérifie seulement que le hachage obtenu après `storm(G)` égale `rel0.hash`.

---

## 7. Architecture technique dans `godot/`

### 7.1 Fichiers

```text
godot/
  story.tscn                      # racine Control, script story_scene.gd (3 lignes, comme title.tscn)
  story/                          # DONNÉES (JSON, versionnées)
    canon.json  objets.json  personnages.json
    scenes/  p0_titre.json  p1_nuit.json  p2_champ_matin.json  p4_grange_soir.json  p5_descente.json  c0_carton.json
             c1_talus_1801.json  c3_talus_1827.json  c5_champ_soir.json  c6_grange_nuit.json
    passages/ p3_chablis.json  c2_semer.json  c4_tailler_traverser.json
  scripts/story/
    story.gd               # AUTOLOAD « Story » : état, routage, sauvegarde, lignes
    story_scene.gd         # lecteur de scène peinte (fond, PI, dialogues, carnet, inventaire)
    poi_layer.gd           # polygones, survol, étiquettes, clic
    dialogue_box.gd        # portrait, RichTextLabel à révélation, choix
    ink_effect.gd          # RichTextEffect [encre] (le Lieu, les révélations)
    carnet.gd              # journal de Lise (pages par ligne, comparaison)
    inventory_bar.gd       # 8 cases, objets de objets.json
    story_cond.gd          # évaluation des Cond (pas d'eval, pas d'Expression)
    story_text.gd          # jetons et formateurs (§6.4), libellés d'état
    releve.gd              # TreeSim → Dictionary rel.*, classement de l'état (§3.4)
    timeline_runner.gd     # TreeSim sans affichage : événements, avance par tranches, save_to
    scripted_ops.gd        # analyseur « an:jour:op:arg » extrait de prune_tool.gd (+ op drought)
    passage_controller.gd  # enfant de main.gd en mode passage
    tree_insert.gd         # incrustation de l'arbre simulé dans une toile
    story_selftest.gd      # auto-test sans affichage du récit
  shaders/
    painterly.gdshader     # filtre pictural de l'incrustation
    parchemin.gdshader     # bord brûlé, vignettage, grain
  fonts/                   # polices embarquées (§7.5), licences à côté
```

**Autoload** : ajouter `Story="*res://scripts/story/story.gd"` dans `project.godot`, après `Game`.

**Écran titre** : un bouton « Récit » dans `title_screen.gd`. L'entrée « Commandes », mise de côté, est à retirer selon la feuille de route : décision §9.

### 7.2 Transitions 2D ↔ 3D sans casser `main.gd`

**Aller vers la 3D** : `Story.play_passage(id)`
1. Il résout le départ :
   - `depart.charger` : chemin `.ron` de la ligne ;
   - sinon espèce et sol, par `find_species(id)` et, pour le sol, **[à ajouter]** `find_soil(id)` dans la liaison, ou une correspondance par `get_soil_names()` côté GDScript en attendant.
2. Il appelle **`Game.start_passage(cfg)` [à ajouter]** :
   - `pending = {species, soil, seed, years, story: passage}` ;
   - ou `{load: path, story: passage}` ;
   - puis `change_scene_to_file(MAIN_SCENE)`.

   C'est le chemin de `start_simulation` et de `load_save`, plus une clé.

**Dans `main.gd`** : trois ajouts gardés, sans aucun changement au comportement actuel quand la clé `story` est absente.
1. Dans `_ready()`, après la création du HUD et de `save_flow` :
   ```gdscript
   if cfg.has("story"):
       passage = PassageController.new()
       add_child(passage)
       passage.setup(self, cfg["story"])
   ```
2. Un plafond d'avance, **`var advance_cap_day: int = -1` [à ajouter]**, respecté par l'avance de `_process`. Sans lui, l'accéléré à 10 ans/s dépasse le jour cible d'environ un mois par image. Le contrôleur le fixe sur le prochain jalon ou le jour d'arrêt.
3. Le mode incrustation (§7.4) : `var insert_cfg: Dictionary` posé avant l'entrée dans l'arbre de scène. S'il est rempli, `_ready()` appelle `_ready_insert()` et s'arrête là.

**Les variables `DENDRO_*` ont priorité sur `cfg`** dans `_ready()`, par exemple `DENDRO_SPECIES`. En mode récit, `PassageController` vérifie que l'espèce chargée est celle de la ligne et le signale sinon, par un avertissement en console et dans l'auto-test.

**Ce que fait `PassageController`**
- **Verrous.** Il appelle **`hud.apply_story_locks(locks)` [à ajouter dans `hud.gd`]**, qui cache les sélecteurs d'espèce, de sol et de graine, « Nouvelle graine », Sécheresse, Tempête, Taille et la sauvegarde rapide selon les drapeaux. On cache, on ne grise pas (règle A8). En passage, `save_flow` n'écrit **ni sauvegarde rapide ni sauvegarde automatique** en quittant vers le menu. Sinon un arbre du récit finirait dans l'emplacement tournant du bac à sable, `user://saves/autosave` **[à ajouter : drapeau `save_flow.story_mode`]**.
- **Signaux** **[à ajouter]** :
  - `hud.panel_opened(id)` et `hud.overlay_changed(id)` (ce dernier existe) ;
  - `prune_tool.cut_applied(kind)` ;
  - `organ_hover.hovered(organ)`.

  Ils valident les objectifs.
- **Actions du passage.** Des boutons dans une carte d'objectifs, sur un `CanvasLayer` au-dessus du HUD, collée en haut à gauche pour ne pas couvrir la colonne des panneaux. « Rejouer la nuit » appelle `host.storm(G)`, qui existe : il rafraîchit maillages et débris.
- **Jalons.** Il compare `sim.get_year()` et `get_day_of_year()` à chaque image. Il met en pause par `hud.set_playing(false)` (existe) et affiche le bandeau.
- **Taille restreinte.** Il appelle **`prune_tool.set_allowed_ops(ops)` [à ajouter]**. Témoin : `prune_tool.set_ghost(true)` (existe).
- **Fin.**
  1. `Releve.read(sim, moments)` ;
  2. `sim.save_to(path, nom, maintenant)` dans le dossier du récit ;
  3. `Story.end_passage(resultat)` ;
  4. `Game.go_story()` **[à ajouter]**, soit `change_scene_to_file("res://story.tscn")`.

**Retour au récit.**
- `story_scene.gd` lit `Story.current` (scène, nœud) et rejoue l'effet de sortie du passage.
- Le fondu se fait par un `CanvasLayer` de l'autoload `Story`, qui survit au changement de scène. Il porte un `ColorRect` et un shader de « lavis d'encre », et ne coûte rien hors transition.

**La traversée longue (C4).**
1. `TimelineRunner` calcule sans affichage, dans un `TreeSim` à part (c'est un `RefCounted`, indépendant de celui de `main.gd`).
2. Il avance **par tranches** de 2 ans par image, avec la carte de progression (`load_overlay.gd`, réutilisé). Le calcul reste déterministe, et l'interface vit.
3. Puis `main.gd` charge le résultat (`begin_load`) et `prune_seek_day` ramène au jour de la coupe. L'accéléré rejoue le journal sous les yeux du joueur.
4. Le relevé vient du calcul sans affichage. Le contrôleur vérifie qu'à l'arrivée en 2026 le hachage d'état de la scène 3D égale celui du calcul.

### 7.3 Sauvegarde des variables narratives

**Recommandation : un fichier compagnon, sans changement Rust.**

```text
user://story/<partie>/
  etat.json                 # version, story.*, objets, carnet, position (scène, nœud), lignes
  L0_veille_2026.ron  L0_post_2026.ron
  L1_1827.ron  L1_2026.ron  # écrits par TreeSim.save_to (format v2 existant)
```

`etat.json` (version 1) :

```json
{
  "format": "genus-loci-partie", "version": 1, "moteur": "<get_state_hash de L0 attendu>",
  "position": { "scene": "c3_talus_1827", "noeud": "decision" },
  "story": { "confiance_perrine": 3, "nom_donne": true, "constat_fait": true },
  "objets": ["objet_tariere", "objet_loupe", "objet_gland"],
  "carnet": [ { "ligne": "L0", "texte": "Dernière émonde : hiver 1962. 15 émondes en tout." } ],
  "lignes": {
    "L0": { "parent": null, "choix": { "essence": "quercus_robur", "site": "brown_forest_soil", "taille_1827": "etete" },
            "fichiers": { "veille_2026": "L0_veille_2026.ron", "post_2026": "L0_post_2026.ron" },
            "releve": { "etat": "deracine", "nb_cernes": 225, "hash": "…" } },
    "L1": { "parent": "L0", "choix": { "essence": "castanea_sativa", "site": "brown_forest_soil" },
            "fichiers": { "1827": "L1_1827.ron" }, "releve": { "h1827_m": 7.9 } }
  }
}
```

Les valeurs ci-dessus sont des exemples de forme, pas des sorties du moteur.

- **Dossier séparé** de `user://saves/`. Ainsi :
  - le navigateur de sauvegardes du bac à sable (`save_browser.gd`, `list_saves`) n'y voit pas les fichiers du récit ;
  - `delete_save`, qui ne supprime que des `.ron`, n'orphelinise pas un `etat.json`.

  Le récit gère lui-même la suppression d'une partie : il efface le dossier entier, après confirmation du joueur.
- **Écriture atomique** : `etat.json.tmp` puis renommage. Sauvegarde automatique à l'entrée de chaque scène et à la fin de chaque passage.
- **Rechargement** : chaque `.ron` est validé par `read_save_info` (existe). Une ligne n'est recalculée que si son relevé manque ou si le hachage diffère. Un moteur recalibré change les arbres : le carnet le dit, et le récit relit le nouveau relevé.
- **`save_flow.gd`** reste le système du bac à sable. Le récit réutilise son `LoadOverlay` pour les attentes, pas sa logique de fichiers.

**Alternative** : une sauvegarde v3 côté Rust, avec un champ optionnel `story: Option<String>` (JSON opaque) dans `SaveFile`. On aurait un seul fichier par ligne, mais il faudrait :
- une montée de version (`SAVE_VERSION`) ;
- un test de lecture des v1 et v2 ;
- l'état global de la partie dupliqué ou réparti entre les lignes.

À réserver si le partage de parties par code (M6) le demande. Décision §9.

### 7.4 L'arbre dans la toile : l'incrustation

**`tree_insert.gd`**
1. Crée un `SubViewport` de la taille en pixels du `rect` de la scène, avec `transparent_bg = true`.
2. Y instancie `main.tscn` en **mode incrustation** (`insert_cfg` : chemin `.ron`, soleil, caméra). Le test `if not insert_cfg.is_empty(): _ready_insert(); return` est la **première instruction** de `_ready()`, avant la lecture des `DENDRO_*`, avant `Game.take_pending()` (sinon l'instance volerait la configuration d'un passage), et avant les branches `DENDRO_SHOT`, `SELFTEST`, `BENCH` et `SAVE`. `_ready_insert()` désactive aussi l'entrée (`set_process_input(false)`, `set_process_unhandled_input(false)`), car les raccourcis de `main.gd` supposent un HUD. Il réutilise :
   - `_build_tree_nodes()` et `_apply_species_look()` ;
   - le chargement `begin_load`/`load_poll` ;
   - une reconstruction des maillages forcée.

   Il **ne crée ni HUD, ni bloc de sol, ni sol, ni ciel**, et désactive `_process` après coup. L'indépendance de `_rebuild_meshes(true)` vis-à-vis du HUD est **[à vérifier]**.
3. Rend **une seule image** (`render_target_update_mode = UPDATE_ONCE`, deux images d'attente pour les matériaux), copie la texture en `ImageTexture`, puis libère le `SubViewport`. **Aucun coût par image ensuite.**
4. Affiche la texture dans un `TextureRect` avec `painterly.gdshader` :
   - un filtre de type Kuwahara à 4 secteurs, qui aplatit la 3D en touches ;
   - un léger décalage de teinte vers la palette de la scène ;
   - un bord dissous dans le fond.

   Sous l'arbre, une ombre portée peinte par le code (ellipse floutée, orientée par `soleil`).
5. **Garde-fou** : `main.tscn` en incrustation ne doit pas toucher aux réglages globaux (fenêtre, `content_scale_factor`, `Game.pending`). `_apply_window_overrides()` est sauté en mode incrustation.

**Coût sur la machine cible.** Un rendu unique d'environ 1 mégapixel, et un filtre de quelques millisecondes une seule fois. C'est négligeable. L'auto-test mesure le temps de l'incrustation (lot 3).

**Repli propre** si l'on veut, plus tard, ne plus instancier `main.tscn` : extraire `TreeVisual` (nœuds, matériaux, apparence de l'espèce) de `main.gd`. C'est un chantier plus risqué, hors tranche.

**Les rondelles** (P4, C6) : un `RingView` (existant, `set_data(widths, stress, early, forced)`) rendu dans la toile. Il faut **[à ajouter]** :
- la sélection d'un cerne par clic, avec un signal `ring_clicked(index)` (aujourd'hui `get_hover()` seulement) ;
- un paramètre `contrast` animable pour le ponçage (la propriété `contrast` existe).

### 7.5 Texte stylisé : parchemin, encre, typographie

**Polices.**
- **Aucune police n'est embarquée aujourd'hui.** `UiStyle.font()` crée une `SystemFont` (« Noto Serif », « DejaVu Serif », « Liberation Serif », « Times New Roman », « serif ») : le rendu varie d'une machine à l'autre, ce qui est rédhibitoire pour un parchemin.
- **Proposition** : embarquer dans `godot/fonts/`, avec leurs licences, des polices sous licence libre (OFL ou équivalente) :
  - **texte courant** : une Garamond libre (par exemple EB Garamond) ;
  - **carnet de Lise** : une manuscrite contemporaine lisible (par exemple Caveat) ;
  - **livre d'heures de Perrine** : une cursive ancienne (par exemple une police de chancellerie libre).
- **[Licences à vérifier une à une avant intégration.]** Ce sont des polices, pas des noms d'artistes.
- `UiStyle.font()` prend d'abord la `FontFile` embarquée, puis retombe sur `SystemFont`.
- Les cursives exigent un corps plus grand : 18 px au moins à la base 1280 × 720. L'auto-test vérifie déjà les 12 px minimum et les contrastes : on étend ses règles aux boîtes du récit.

**Parchemin.**
- `NinePatchRect` sur `texture_parchemin` ou `texture_carnet`, avec `parchemin.gdshader` (bord légèrement brûlé, vignettage, grain).
- Repli procédural si l'image manque, dans l'esprit de `proc_textures.gd`.

**Révélation progressive.**
- `RichTextLabel.visible_characters` animé à environ 45 caractères par seconde. Le premier clic complète la réplique, le second passe à la suivante. Pas d'avance automatique.
- Option « texte instantané » dans les Options **[à ajouter]** : accessibilité, et confort à la relecture.

**L'encre du Lieu.**
- Un `RichTextEffect` personnalisé, balise `[encre]`. Chaque caractère monte d'une opacité nulle à pleine, avec un léger flou simulé par un dédoublement décalé qui se résorbe, et une teinte brun-noir.
- Le texte est posé **sur le bois** de la rondelle, et non dans la boîte de dialogue. C'est le seul personnage sans boîte.

**Portraits.** À gauche ou à droite selon `cote`, avec un fondu de 0,15 s entre expressions et un léger vignettage. Le nom du locuteur est en petites capitales (`UiStyle.font(…, tracking)` existe).

### 7.6 Audio (noms de fichiers)

Dans `godot/audio/` (dossier **[à ajouter]**), en `.ogg` :

| Fichier | Usage |
|---|---|
| `mus_theme_memoire.ogg` | écran titre |
| `mus_carton.ogg` | cartons de chapitre |
| `mus_retour.ogg` | retour en 2026 (C5), un arbre vit |
| `mus_retour_seul.ogg` | retour quand l'arbre est mort |
| `mus_fin_tranche.ogg` | C6 |
| `mus_traversee.ogg` | traversée 1827 → 2026 (C4), boucle |
| `amb_tempete_nuit.ogg` | P1 |
| `amb_matin_apres_tempete.ogg` | P2 |
| `amb_grange_soir.ogg` | P4 |
| `amb_grange_nuit.ogg` | C6 |
| `amb_brume_novembre.ogg` | P5, C1 |
| `amb_hiver_1827.ogg` | C3 |
| `amb_soir_apres_tempete.ogg` | C5 |
| `sfx_rafale_lointaine.ogg` | P1 |
| `sfx_tronconneuse_loin.ogg` | fin de P2 |
| `sfx_poncage.ogg` | lecture de la rondelle (P4) |
| `sfx_encre.ogg` | révélation du Lieu |
| `sfx_descente.ogg` | P5 |
| `sfx_beche.ogg` | C1 |
| `sfx_motte.ogg` | « Appuyer la terre » (C1) |
| `sfx_serpe.ogg` | coupe de 1827 (C4) |
| `sfx_page.ogg` | carnet, livre d'heures |
| `sfx_choix.ogg` | validation d'un choix |
| `sfx_objet.ogg` | objet reçu |
| `sfx_tempete_rafale.ogg` | tempête en 3D (P3, C4) |
| `sfx_craquement_bois.ogg` | rupture (P3, C4) |
| `sfx_chute_arbre.ogg` | déracinement (P3, C4) |

---

## 8. Plan de production en lots

Tailles comme dans la feuille de route : **S**, quelques séances ; **M**, quelques semaines. Les lots 3 et 4 peuvent avancer en parallèle de 1 et 2.

### Lot 0 : la vérité du moteur (S), avant tout le reste

**But.** Savoir ce que la simulation fait de chaque ligne de la tranche, avant d'écrire une seule variante de plus.
- **[à ajouter]** un exemple Rust `crates/dendro-core/examples/story_matrix.rs` qui applique `canon.json`, geste de 1827 compris, puisque personne ne joue. Il lit le même format d'opérations que `DENDRO_PRUNE`, plus `drought`.
  - Il couvre 3 essences × 3 sols × 3 coutumes prédéfinies (`etete`, `elague`, `laisse`), soit 27 lignes, plus L0, sur 225 ans.
  - Il imprime pour chacune : état 2026 (classement §3.4), âge à la mort, `kind` de 1987, hauteur, DBH, émondes, cerne de 1976 et son rapport, `annees_retenues`, hachage.
- Vérification croisée côté Godot, pour L0 seulement, avec les crochets existants :
  ```bash
  DENDRO_SPECIES=quercus_robur DENDRO_SOIL=0 DENDRO_SEED=1801 DENDRO_YEARS=225 \
  DENDRO_PRUNE="25:40:top:2.5;34:40:pollard:0;…;160:40:pollard:0" \
  DENDRO_STORM="185:288:38;224:333:35" godot --headless --path godot
  ```
  La sécheresse de 1976 attend l'op `drought`. Le sol 0 doit être confirmé par `get_soil_names()`.
- **Choisir G** entre 30 et 40 m/s, et au besoin la graine, pour que L0 donne `deracine`, ou à défaut `tronc_casse`.
- Fixer les calibrations de récit :
  - seuil de `sol_sature` (après vérification de l'unité de `get_soil_water`) ;
  - seuil de vigueur des répliques de C3 ;
  - seuil du cerne « retenu ».
- Vérifier que `prune_seek_day` en arrière, puis une avance, réapplique aussi les tempêtes et les sécheresses du journal.

**Fini quand**
- La matrice est produite et collée dans `docs/jeu/matrice.md`, comme sortie de l'outil.
- G et la graine de L0 sont fixés dans `canon.json`.
- Chaque classe d'état atteinte par la matrice a son texte au §4, et toute classe non atteinte est marquée comme telle.
- Le rejeu après retour en arrière est confirmé, ou la méthode de la traversée est adaptée.

**Résultats (2026-11-29, détail dans `docs/jeu/matrice.md`)**
- Fait. Le canon du §3.5 tel qu'écrit tuait L0 en 1868 (émondes sur un fût non dégagé). Le geste « étêter » de 1827 devient celui de l'outil de taille : `raise:2.4` puis `top:2.5`. Le cycle de 9 ans est gardé.
- **Graine 27** (et non 1801), **G = 39 m/s** (140 km/h) : L0 perd sa cime en 1987, puis est **déracinée** par la tempête de 2026 (critique : 35 m/s ; déracinée pour tout G de 36 à 40).
- Le rejeu après retour en arrière est confirmé sur les 28 lignes (mêmes hachages).
- Textes corrigés d'après la matrice : le cerne de 1976 (rapport 0,83, pas un arrêt de croissance), le sol saturé (lu sur les racines en couches saturées, `get_mechanics().saturated_root_fraction`), la rafale de la nuit présentée comme une entrée de fiction, pas une mesure de Rennes.

### Lot 1 : moteur de scènes (M)

`story.gd` (autoload), `story_scene.gd`, `poi_layer.gd`, `dialogue_box.gd`, `story_cond.gd`, `story_text.gd`, `carnet.gd`, `inventory_bar.gd`, `story.tscn`, plus le bouton « Récit » de l'écran titre. Le chargeur JSON est accompagné de son **linter**.

**Fini quand**
- `p2_champ_matin.json` (§6.5) se joue de bout en bout avec des images provisoires : rectangles aux noms des fichiers.
- Le linter ne signale rien sur les scènes de la tranche.
- Textes ≥ 12 px et contrastes conformes à l'auto-test existant.
- Aucune régression : `DENDRO_SELFTEST=1 godot --headless --path godot` finit toujours par « ALL PASSED ».

### Lot 2 : ponts vers la 3D (M)

- `Game.start_passage`, `Game.go_story` ;
- dans `main.gd` : clé `story`, `advance_cap_day`, `insert_cfg`, tous gardés ;
- `hud.apply_story_locks`, `hud.panel_opened` ;
- `prune_tool.set_allowed_ops`, `prune_tool.cut_applied` ;
- `organ_hover.hovered` ;
- `PassageController`, `releve.gd`, `timeline_runner.gd` ;
- extraction de `scripted_ops.gd` (comportement de `DENDRO_PRUNE` inchangé) et op `drought` ;
- côté Rust (facultatif) : `find_soil(id)`, et un `cause_code` numérique.

**Fini quand**
- P3, C2 et C4 se jouent avec les vraies données.
- Le hachage d'état de P3 après `storm(G)` égale celui du calcul sans affichage.
- C4 arrive en 2026 avec le même hachage que `TimelineRunner`.
- Un arrêt de passage tombe au jour exact.
- L'auto-test existant et les captures `DENDRO_SHOT` sont inchangés hors mode récit.

### Lot 3 : incrustation et matière (M)

`tree_insert.gd` et mode incrustation de `main.gd`, `painterly.gdshader`, `RingView` cliquable et ponçage, `parchemin.gdshader`, `ink_effect.gd`, polices embarquées et `UiStyle.font()`, fondus d'encre.

**Fini quand**
- Une capture `DENDRO_STORY=p2_champ_matin DENDRO_STORY_SHOT=/chemin.png` **[à ajouter]** montre l'arbre de L0 incrusté dans la toile. Le récit a sa propre variable de capture : `DENDRO_SHOT` fait partie de `Game.AUTOMATION_VARS`, qui envoie droit sur la scène de simulation. `DENDRO_STORY` est routé par `Game._ready` avant ce test.
- L'incrustation prend moins de 150 ms une seule fois sur la machine cible, et rien par image ensuite.
- La scène peinte tient 60 images par seconde.
- Les polices ont leur licence dans `godot/fonts/`.

### Lot 4 : images Midjourney (M, en parallèle)

1. Référence de style, puis 43 fichiers (§5.5) : l'écran titre et 2 cartons, 7 fonds, 24 portraits dont 6 références de production, 7 objets, 2 textures.
2. Détourage des portraits, agrandissement des fonds.
3. Mise à jour de `godot/art/LISEZMOI.md` (URL de la `--sref`, version et paramètres utilisés) et des crédits.

**Fini quand**
- Les 43 fichiers sont présents sous leur nom exact.
- Tailles minimales respectées (fonds ≥ 2560 × 1440, portraits ≥ 1024 × 1536 avec alpha, objets ≥ 1024 × 1024).
- Aucune lettre visible, vérifié à l'œil.
- Liste de contrôle botanique cochée : glands pédonculés, bogue, noyau, aucun arbre dans les zones d'incrustation.
- Conditions d'utilisation de Midjourney vérifiées pour un jeu commercial.

### Lot 5 : contenu de la tranche (M)

- Les 13 scènes et passages du §4 en JSON ; `canon.json`, `objets.json`, `personnages.json`.
- **Les sources** : une section « Récit » dans `docs/sources.md` pour chaque **[à sourcer]** de ce document :
  - ragosse et cycle d'émonde ;
  - remembrement et abandon des fagots ;
  - dicton de la Sainte-Catherine ;
  - glandée ;
  - châtaigne d'hiver ;
  - tolérances à l'engorgement ;
  - costume vers 1800 ;
  - Pressler ;
  - pics et bois mort ;
  - rejets et âge ;
  - geai ;
  - calendrier républicain ;
  - Saint-Saturnin.

  Une relecture du lexique par un locuteur du gallo.

**Fini quand**
- La tranche se joue en 25 à 30 minutes, du titre au carton de fin, pour chacune des 27 lignes de la matrice : parcours scripté du lot 6.
- Plus aucun **[à sourcer]** dans un texte livré.
- Chaque réplique du Lieu porte un jeton ou une condition, ou `poetique: true`.

### Lot 6 : tests (S à M, au fil des lots)

**`story_selftest.gd`**, lancé par `DENDRO_STORY_SELFTEST=1 godot --headless --path godot`. Il doit finir par « STORY ALL PASSED ».
1. **Linter** de toutes les données : schéma, nœuds atteignables, `aller` valides, jetons connus et présents dans le relevé, conditions bien formées.
2. **Croisement des assets** : tout nom cité par les données figure dans la bible (§5.5), et inversement. En mode strict, les fichiers doivent exister dans `godot/art/`.
3. **Fidélité**, pour L0 et trois lignes de la matrice (le jeu complet tourne en `--release` avec `story_matrix`) :
   - relevé calculé ;
   - classement ;
   - chaque jeton du texte de la variante atteinte remplacé sans `⟨?⟩` ;
   - pas de réplique conditionnée par le libellé `cause`.
4. **Déterminisme** : le hachage après `TimelineRunner` égale le hachage après rechargement du `.ron` (`get_load_info().match`, qui existe).
5. **Sauvegarde** : aller-retour de `etat.json` et des `.ron` d'une partie, avec reprise à la même scène et au même nœud.
6. **Parcours scripté** : `DENDRO_STORY_AUTOPLAY="c1:gland,haut,appuyer;c3:etete"` **[à ajouter]** joue la tranche sans affichage jusqu'au carton de fin.
7. **Non-régression** : l'auto-test existant (`DENDRO_SELFTEST`) passe à l'identique, et une capture du bac à sable est inchangée.
8. **Performance** : scène peinte ≥ 60 images par seconde, incrustation < 150 ms, traversée sans affichage de 199 ans < 3 s (même ordre que le budget de rejeu de la feuille de route §5.2).

**Fini quand** l'auto-test du récit tourne dans la future CI à côté de `cargo test` et de `DENDRO_SELFTEST`.

### Lot 7 : son et finition (S)

Les 27 fichiers audio du §7.6, le mixage des ambiances, l'option « texte instantané », un passage d'accessibilité (pas d'information portée par la couleur seule dans les objectifs) et une session de jeu notée dans `docs/qa/`.

**Fini quand** un testeur extérieur termine la tranche sans aide et sait dire pourquoi son arbre est debout, cassé ou couché.

---

## 9. Décisions qui reviennent au propriétaire

| # | Décision | Recommandation |
|---|---|---|
| 1 | **Le titre** | « Genus Loci : la Mémoire du bois ». Alternative : garder *Seed Master* pour le jeu de sélection et faire du récit un autre volet. |
| 2 | **Le récit remplace-t-il le mode « Commandes » mis de côté ?** | Oui. Il donne aux mesures de la taille et aux tempêtes la forme d'objectifs que la feuille de route attendait (M3). Retirer l'entrée « Commandes », ajouter « Récit ». |
| 3 | **Le cadre fantastique** : une voix du lieu et une descente dans les cernes | Le garder. C'est le seul fantastique du jeu, et il est tenu par une règle : le Lieu ne dit que ce que le bois a retenu. |
| 4 | **Un seul arbre pour tout le jeu** | Oui : la ragosse du Vau-Ruffier et ses versions. Une rondelle = une ligne = un `.ron`. |
| 5 | **Sauvegarde : fichier compagnon ou v3** | Compagnon (`user://story/<partie>/etat.json` + `.ron` v2), sans changement Rust. La v3 seulement si le partage de parties l'exige. |
| 6 | **Polices à embarquer** | Une Garamond libre pour le texte, une manuscrite libre pour Lise, une cursive ancienne libre pour Perrine. Licences à vérifier. |
| 7 | **Le récit dépend des fonds peints** | La feuille de route dit les fonds IA « optionnels, jamais nécessaires ». Le récit, lui, en a besoin. Proposer l'exception (le bac à sable reste beau sans eux), ou commander les fonds à un peintre. Vérifier la déclaration de contenu généré exigée par Steam. |
| 8 | **G et l'état de L0** | Fixés par le lot 0 : déracinement de préférence, chandelle à défaut. |
| 9 | **Graine fixe (1801) ou propre à chaque partie** | Fixe pour la tranche : les variantes sont vérifiables et la règle « mêmes gestes, même arbre » est vraie pour tous. Une graine par partie plus tard, si la matrice le supporte. |
| 10 | **Version du moteur à la sortie** | Une recalibration change les arbres des parties en cours. Recommandation : la fidélité d'abord (on recalcule et le carnet l'annonce), et on fige le moteur par version publiée. |
| 11 | **La taille libre en 1827** (confiance ≥ 3) | La garder. Le classement du §3.4 couvre tous les résultats, et c'est la récompense de l'écoute. |
| 12 | **Lieux et lexique** | Saint-Hervelin et le Vau-Ruffier à vérifier comme inventés. Faire relire ragosse, émonde et le parler d'Armand par un locuteur du gallo. |
| 13 | **Ton des morts et du deuil** | Le mari de Perrine est mort de fièvre, et elle meurt en 1851 dans un bandeau de la traversée. C'est sombre sans complaisance. À confirmer. |

---

### Décisions prises (2026-11-29)

Le propriétaire a délégué ces choix (« je te laisse gérer »). Toutes les recommandations du tableau ci-dessus sont retenues, notamment :
- le titre ;
- le récit qui remplace « Commandes » ;
- le cadre fantastique tenu par sa règle ;
- un seul arbre et une graine fixe ;
- la sauvegarde par fichier compagnon ;
- l'exception pour les fonds peints du récit ;
- la fidélité d'abord en cas de recalibration ;
- la taille libre en 1827 ;
- le ton des deuils.

Points encore à faire :
- la vérification des licences de polices ;
- la relecture en gallo ;
- les 26 faits marqués « à sourcer » (aucun texte ne les affirme tant qu'ils ne le sont pas) ;
- la déclaration Steam du contenu généré.

Les images sont générées avec Midjourney sur le compte du propriétaire, en version 8.2 (version courante au 2026-11-29). Les paramètres de §5.3 écrits pour la V7 sont adaptés au moment de générer, et l'adaptation est consignée dans `godot/art/recit/LISEZMOI.md`.

### État de la mise en œuvre (2026-11-29)

- **Fait** : lots 0, 1, 2, 3, 5 (textes de la tranche) et 6 (`DENDRO_STORY_SELFTEST`). L'entrée « Récit » est en tête de l'écran titre.
- **Écarts au document** : graine 27 et non 1801, geste d'étêtage `raise:2.4` + `top:2.5` (lot 0) ; la rafale de la nuit est présentée comme une entrée de fiction, non comme une mesure de Rennes ; les choix de graine et de lieu de C1 se font par le dialogue (les PI de terrain restent des observations), parce que les personnages ne sont pas peints dans les fonds ; `rel.sol_sature` lit la part des racines en couches saturées ; la page des portes de C6 liste les huit plus récentes.
- **Incrustation** : le premier rendu coûte 1,5 à 3 s (le rechargement d'un `.ron` rejoue toute la vie de l'arbre), puis l'image est mise en cache dans la partie et relue en quelques millisecondes ; la cible de 150 ms n'est tenue qu'à partir du cache.
- **Reste** : lot 4 fini (images livrées ; portraits non détourés, posés en médaillon), lot 7 (son, texte instantané dans les Options), mode carotte de `RingView`, sources des faits listés dans `docs/jeu/a_sourcer.md`, relecture en gallo.

---

## Annexe : liste de contrôle de fidélité, à relire avant chaque texte

- [ ] Le texte cite-t-il une météo ? Si oui, est-elle imposée au moteur (`set_drought`, `storm`) et présentée comme telle ?
- [ ] Le texte cite-t-il une mesure de l'arbre ? Si oui, vient-elle d'un jeton `rel.*` ?
- [ ] Une condition lit-elle le libellé `cause` ? Si oui, la remplacer par les champs numériques.
- [ ] Une cassure du tronc est-elle traitée en mort ? Si oui, c'est faux : c'est une chandelle qui rejette.
- [ ] Un fond peint montre-t-il un état de l'arbre ? Si oui, il contredira une variante.
- [ ] Le texte prête-t-il un effet au talus, aux voisins, à la neige ou à un ravageur ? Si oui, le moteur ne le simule pas.
- [ ] Chaque fait botanique, forestier, historique ou régional a-t-il sa source dans `docs/sources.md` ?
