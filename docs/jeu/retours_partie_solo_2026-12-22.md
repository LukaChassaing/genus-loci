# Retours d'une partie solo du mode récit (2026-12-22)

Une partie entière du mode Récit (l'atelier de Clairsève), jouée comme le ferait un joueur ou une joueuse occasionnelle, pour relever ce qui ne va pas et ce qui manque. Les corrections faites depuis sont notées sous chaque point (« Corrigé »).

## Le parcours joué

**Comment.** Les crochets existants (`DENDRO_ATELIER_SHOT`, `DENDRO_ATELIER_PANNEAU`…) ne capturent que des états isolés : aucun ne permet de jouer le récit en continu. Il a fallu un script de pilotage jetable, hors du dépôt. Il passe par l'écran de l'atelier : « Continuer » et les réponses des scènes, « Finir la semaine » et sa confirmation, les boutons des jurys. Il agit aussi par l'état de la partie, comme un joueur : semer, étudier, croiser, garder des graines, modifier un sachet, s'inscrire aux concours, présenter la meilleure plante au jury, acheter un sachet. La sauvegarde du propriétaire n'a pas été touchée (vérifié par `cmp`).
- Pilote : `/tmp/claude-1000/-home-lkcs-code-dendrologia/aca234c1-4ad4-4c7f-bac8-15c7df8c9d52/scratchpad/partie_solo/pilote.gd`, lancé par `boot.gd` dans le même dossier : `PILOTE=<pilote.gd> godot --path godot -s <boot.gd>`. Variables : `SEED`, `LOAD`, `CHOIX_A/C/D`, `VOIE`, `PARC=1`, `TOUR=1`, `UI=1`.
- Graine météo 4242. Journaux complets (chaque réplique, chaque bilan, chaque ligne de journal) : `coop_log.txt`, `coop2_log.txt`, `cons_log.txt` ; captures dans `shots/`.

**Les parties.**
1. **Partie principale, voie de la Coopérative** (`coop`, semaines 1 à 9, puis `coop2`, repris au point de sauvegarde d'avant le choix A, le 3 mai). Prologue, acte I, choix A « ouvrir », choix B Coopérative, choix C « la serre », choix D « audace ». La partie va jusqu'à la Grande Finale et la fin « Le Prix du public ». 136 semaines, du 1er mars de l'an 1 au 9 octobre de l'an 3.
2. **Voie du Conservatoire** (`cons`), reprise juste avant le choix B. Choix C « le verger », choix D prévu « fidèle », Parc des Vieux Arbres joué, tour de tous les lieux de la carte. 122 semaines, jusqu'à la fin « Le Prix du public ».
3. **Choix A « garder fermé »** (`fermees`) : deux semaines après le choix.
4. **Une semaine aux boutons** (`ui0` : partie neuve ; `ui`, `ui2` : reprise au 16 août de l'an 1). Semer, acheter, étudier, croiser, modifier un sachet, projeter au simulateur et acheter au bilan, chacun par son bouton, en vérifiant l'effet sur l'état de la partie.
5. **Le concours d'essai** (Curiosités) : avant et après le jury (`shots/concours_essai_jury0.png`, `shots/concours_essai_jury1.png`).

Dans tout ce document, `shots/` désigne `/tmp/claude-1000/-home-lkcs-code-dendrologia/aca234c1-4ad4-4c7f-bac8-15c7df8c9d52/scratchpad/partie_solo/shots/`.

**Limite.** Le pilote joue simplement. Il croise les deux premières plantes fleuries d'une espèce, une fois par an, et arrache une plante ordinaire pour semer une variété obtenue. Un joueur ou une joueuse plus réfléchie réussirait peut-être certains objectifs qu'il a manqués (voir point 2.4). Les textes et les enchaînements relevés ici, eux, ne dépendent pas de la qualité du jeu.

---

## 1. Bloquants

1. **La partie se termine sans acte III quand l'acte II n'est pas fini à l'an 3.**
   - Partie `cons`, `VOIE=1`, reprise de `coop2_avant_Chapitre_2_·_Deux_le.json`. Au bout de 122 semaines, le labo du Conservatoire est toujours le labo courant.
   - Les jurys de « La Grande Finale » ont lieu quand même l'an 3, et la fin « Le Prix du public » se joue le 2 octobre de l'an 3.
   - Le joueur ou la joueuse n'a donc jamais vu le Jardin des Hespérides, le thème de l'année, le choix D, ni la scène « La Grande Finale à Haute-Culture » : l'histoire s'arrête au milieu de l'acte II.
   - Les jurys de la Finale ne vérifient pas que la Finale est ouverte (`finale_open()`), et les fins non plus.
   - Capture : `shots/cons_131_arret.png`. Journal : `cons_log.txt`, dernières lignes.
   - Ce qui a bloqué l'acte II est un objectif mal guidé, pas impossible (point 2.4).
   - **Corrigé (4a070bd)** : la Finale est repoussée d'un an tant que les objectifs de l'acte III ne sont pas remplis ; l'année prévue rejoue les éditions de saison. Le guidage de l'objectif (2.4) reste à faire.
2. **Une scène du récit s'ouvre par-dessus la fenêtre du jury.**
   - Au premier jury de l'Édition d'été (« Floraison du verger », 26 avril de l'an 1), la scène « Le verdict de l'été » s'ouvre au-dessus de la question d'Ève Aluation. Le joueur ou la joueuse lit donc le verdict de l'édition avant d'avoir choisi la plante à présenter.
   - Dans le code, `_recit_busy()` (`atelier_screen.gd`) ne tient pas compte de `jury_panel`.
   - Capture `shots/coop_015_choix_Jour_du_jury__Flora.png` : elle devait montrer la question du jury, elle montre la scène du verdict.
   - **Corrigé (4a070bd)** : `_recit_busy()` tient compte de la fenêtre du jury ; vérifié en rejouant la partie jusqu'au 26 avril.
3. **Le simulateur ne sait pas projeter une laitue.**
   - Partie `ui2` : reprise de `coop2_avant_Fidèle_ou_audacieux.json`, 16 août de l'an 1. Au simulateur, on choisit « Laitue n°13 » (dans la serre), puis « Projeter ».
   - L'écran reste vide, aujourd'hui comme le 13 septembre. Le texte dit « Sur 8 années simulées : aucune tomate mûre le 13 septembre ».
   - L'outil censé être le cœur du jeu répond donc sur une autre espèce, sans rien montrer.
   - Capture : `shots/ui2_015_ui_simulateur.png`.
   - Cause : la laitue avait été récoltée le 28 juin, la planche était vide. **Corrigé (4a070bd)** : la planche est marquée « (récoltée) », l'écran dit qu'elle est vide, et la prévision compte ce que la planche donne au lieu de parler de tomates.

Le jeu lui-même n'a fait **aucune erreur de script** en environ 260 semaines jouées (les seules erreurs de la sortie de Godot venaient du pilote). Les boutons essayés un par un ont tous fait ce qu'ils annonçaient (section 4), sauf la projection de la laitue.

## 2. Ce qui ne va pas

1. **La fin « Le Prix du public » dit le contraire du classement.**
   - Ève dit « Haute-Culture remporte la Grande Finale. Le prix du public revient à Clairsève. » C'est faux dans les deux parties.
   - Partie Coopérative : Sablerive est première (847), Haute-Culture deuxième (787), Clairsève dernière (310), et `prix_public` vaut faux. Partie Conservatoire : Sablerive est première, Haute-Culture troisième.
   - Dans `recit.md` §9, c'est la fin par défaut d'une Finale perdue. Le texte affirme pourtant un prix que la partie n'a pas donné.
   - Capture : `shots/coop2_142_scene_Le_Prix_du_public.png`.
   - **Corrigé (4a070bd)** : la fin nomme le vrai vainqueur et la place de Clairsève ; le prix du public n'est dit que s'il est gagné.
2. **Les verdicts sont écrits d'avance et contredisent les jurys qu'on vient de jouer.** Les verdicts se jouent en plus après le *premier* jury de l'édition, alors que les autres catégories restent à juger.
   - « Le verdict de l'été », 26 avril de l'an 1. Ève : « Clairsève, deuxième », « le prix du public revient à Clairsève, pour sa sauge ». Simon : « Votre merisier a fleuri trois jours trop tôt ». Le jury réel venait de donner Clairsève quatrième avec 0 point, les merisiers déjà défleuris. Aucune sauge n'avait été jugée : son jury tombe le 21 mai, les tomates le 8 septembre.
   - « Sablerive, en pleine sécheresse », 13 septembre. Ève : « Grosse courge : Haute-Culture. Fruits d'automne : Clairsève. Graines gardées : Clairsève. » En réalité, Clairsève est quatrième aux graines gardées. Les fruits d'automne (21 septembre) et la courge (28 septembre, gagnée par Montcimes) ne sont pas encore jugés.
   - « Le gel de Montcimes ». Ève annonce « Meilleure greffe : Clairsève ». Cette catégorie n'existe pas : le jeu ne greffe pas, c'est « La plus belle couronne » (`recit.md` §5). Elle donne aussi les jeunes plants à Haute-Culture, alors que Clairsève y était première.
   - Dans les mêmes scènes, Carl dit « On a semé une lignée plus tardive » et Gilles parle de « vos poiriers », quel que soit ce qui a été fait.
   - Journal : `coop2_log.txt`, lignes « présente ».
   - **Corrigé (f2cc132)** : les trois verdicts se jouent quand la dernière catégorie de l'édition est jugée. Ève lit le palmarès réel de chaque catégorie et le classement au total ; les répliques de Paul, Narcisse, Line, Simon et Carl dépendent de ce que Clairsève a gagné ou non. Plus de « meilleure greffe » ni de lignée semée qui n'existe pas.
3. **Le thème annoncé n'est pas le thème joué.**
   - Scène « Le thème de l'année » (16 août de l'an 1) : « Le thème de la Grande Finale sera : « le bleu » ». Le thème jugé ensuite, à l'été de l'an 2 et à la Finale, est « l'arbre le plus régulier ».
   - Au jury, la question d'Ève répète le titre : « Catégorie : le thème de l'année : l'arbre le plus régulier. Le thème du jury : Le thème de l'année : l'arbre le plus régulier. »
   - Capture : `shots/coop2_032_scene_Le_thème_de_l'année.png`.
   - **Corrigé (f2cc132)** : Ève annonce le thème tiré par la partie, avec sa consigne ; la réplique de Line est propre à chaque thème. Au jury, la question dit ce que le jury mesure au lieu de répéter le titre.
4. **L'objectif « nettement marquée » du Conservatoire n'est pas guidé.**
   - Le dernier objectif de l'acte II est resté non coché pendant 122 semaines : « Obtenir par croisement une variété nettement marquée sur la couleur des fleurs ou des fruits, ou le port pleureur ». Le pilote a fait 8 croisements, sans choisir les parents.
   - L'objectif était pourtant à portée. Dans `cons_save.json`, les deux fraisiers les plus pleureurs ont 1,89 et 1,69, soit un milieu à 1,79 ; le seuil est 1,5 dans `partie.json`. Deux pommiers donnent aussi 1,52.
   - Le jeu ne dit ni le seuil, ni quelles plantes portent le trait, ni qu'il faut croiser les deux meilleures. Le joueur ou la joueuse peut tourner en rond deux ans, et le bloquant 1 suit.
   - Un fraisier « pleureur » est aussi un drôle de candidat (point 10).
   - **Corrigé (f2cc132)** : sous l'objectif, le carnet dit le seuil (en crans), et le meilleur couple de plantes étudiées avec son milieu. Si ce milieu suffit, il dit de les croiser ; sinon, de recroiser.
5. **Le rythme des actes est cassé (voie de la Coopérative).**
   - L'acte I dure 14 semaines, du 1er mars au 7 juin de l'an 1.
   - L'acte II dure 10 semaines, du 7 juin au 16 août de l'an 1. L'objectif « variété nettement marquée sur les fruits ou la récolte » était déjà rempli en arrivant.
   - Les objectifs de l'acte III sont tous cochés le 13 septembre de l'an 1 (semaine 29). La Finale ne s'ouvre que le 1er mars de l'an 3 (semaine 106) : 76 semaines sans rien à viser.
   - Les scènes de l'acte II (Sablerive, l'hiver rude, le budget de Paul, Montcimes) se jouent pendant l'acte III, avec l'étiquette « ACTE II ».
   - `recit.md` §4 prévoit l'acte II de l'automne de l'an 1 au printemps de l'an 2, avec ses deux éditions et le choix C.
   - **Corrigé (f2cc132)** : un labo ne s'ouvre pas avant la saison de son acte (`pas_avant`) : l'acte II le 1er septembre de l'an 1, l'acte III le 2 juin de l'an 2. Le carnet rempli plus tôt le dit, avec la date.
6. **Les scènes arrivent dans le mauvais ordre, ou disent ce qui n'est pas.**
   - « La Fête des semis » (7 juin) explique les quatre temps d'un concours et dit « On en a inscrit trois ». Elle se joue *après* les deux jurys de la Fête (2 juin) et après trois jurys de l'Édition d'été.
   - « Les serres ouvertes » (3 mai) commence par « Le lundi qui suit l'Édition d'été ». L'édition court pourtant jusqu'au 8 septembre.
   - « Clairsève, sur les toits » : Carl dit que l'Hôtel de ville, le Parc des Vieux Arbres et l'Arène « s'ouvriront plus tard ». Ils sont ouverts sur la carte dès le prologue, avec l'Auberge (`partie.json`, `carte.lieux` sans `ouvre`).
   - « Les petits nouveaux » (semaine 4) : Rose dit « Vos tomates sont bien parties. Trop serrées ». Aucune tomate n'était semée : le pilote attend la date de semis, et le potager était vide (`shots/coop_009_line_s2.png`, « Le potager · 0/6 »).
   - « Le thème de l'année » et « La Grande Finale à Haute-Culture » parlent des « deux villes ». Quatre villes concourent à chaque jury.
   - **Corrigé (f2cc132)** : la Fête des semis se joue la cinquième semaine, avant le premier jury de l'été, et prévient que la floraison du verger se juge fin avril. Les serres ouvertes suivent le premier jury de l'été. Carl présente tous les lieux de la carte. Rose ne parle plus de tomates. Les scènes comptent les villes.
7. **L'économie étouffe.**
   - De la semaine 25 à la fin, les crédits restent entre 6 et 30. La « Plante surprise » à 40 crédits reste grisée toute la partie (« il manque 22 »).
   - Une plante inscrite à un concours n'est plus vendue (« Pas cueilli, gardé pour le concours »), même huit mois avant son jury. En janvier de l'an 2, toutes les tomates étaient gardées pour le jury du 8 septembre. Rien ne prévient de cet effet au moment de l'inscription.
   - À l'inverse, une quatrième place avec 0 point rapporte +5 crédits et +30 de réputation. La réputation monte à 1403, sans usage visible au-delà du titre de rang.
   - Captures : `shots/coop2_053_bilan_s45.png`, `shots/coop2_143_arret.png`.
   - **En partie corrigé (f2cc132)** : une plante inscrite n'est gardée que les quatre semaines avant son jury (`garde_jours`), et la Fête des semis le dit. Une plante présentée qui finit à 0 point ne rapporte plus rien ; la plante surprise coûte 30 crédits au lieu de 40 (réglage non vérifié en partie). L'usage de la réputation reste à trouver (le carnet dit que le rang ne change rien d'autre).
8. **Des jurys incohérents.**
   - « Floraison du verger » se juge le 25 avril, alors que les merisiers de départ fleurissent fin mars. Les trois plantes inscrites étaient « déjà défleuri » ou « encore en boutons ». Le simulateur pourrait le dire, mais rien n'y invite avant le jury.
   - À égalité 0 contre 0 avec Haute-Culture, Clairsève est « quatrième place », listée devant Haute-Culture.
   - Line présente un merisier de douze ans dans « Les premiers semis en fleur » et dans « Floraison de printemps ». La catégorie des semis admet donc un vieil arbre, et c'est Line qui présente l'arbre de Carl.
   - **En partie corrigé (f2cc132)** : sans plante notée, Clairsève est classée à égalité avec les villes à 0, plus « quatrième » ; « Les premiers semis en fleur » n'admet que des plantes de trois ans au plus. La date du jury du verger n'a pas changé (la Fête des semis prévient). La plante est présentée par celui ou celle qui la cultive.
9. **Les noms de plantes portent deux numéros.** Exemples : « Fraisier Clairsève n°8 n°32 », « Graines de Fraisier Clairsève n°8 n°30 », « Tomate Clairsève n°93 n°113 ». On ne sait plus lequel est la variété et lequel est la plante. Capture : `shots/coop2_143_arret.png`. **Corrigé (f2cc132)** : « Fraisier Clairsève n°8 (pied n°32) ».
10. **Des libellés de traits se contredisent.** Au journal de la semaine 5 :
   - « port colonnaire » (plus étalé) : colonnaire veut dire étroit ;
   - « étalement de la couronne » (couronne plus serrée) ;
   - plus tard, « port pleureur » trouvé sur un fraisier ;
   - au labo, l'étude du Merisier n°1 dit « Ce qui la distingue : nettement plus compacte, fleurs plus petites (nettement), un peu plus étalé » (partie `ui0`) : compacte et étalée à la fois.
   - **En partie corrigé (f2cc132)** : une trouvaille dit d'abord le sens trouvé, puis le trait (« plus étalé (trait « Port colonnaire ») ») ; « moins vigoureuse » remplace « plus compacte ». Le port pleureur reste proposé au fraisier : le moteur traite le fraisier en plante ligneuse.
11. **Des dates de récolte de graines invraisemblables.** Carl récolte les graines du chêne, du hêtre et du pin du Parc le 14 juin, puis le 3 janvier (`cons_log.txt`, « récolte des graines sur le chêne de la Fontaine »). Glands et faînes mûrissent à l'automne. **Corrigé (f2cc132)** : chaque vieil arbre a sa saison de graines mûres (`graines_mures`) ; hors saison, le Parc dit quand revenir.
12. **Le choix A annonce une chose et en donne une autre.** L'option « Garder les serres fermées » promet « 2 plants de rosier gallique, 2 sachets de sauge sclarée ». Le journal donne « 2 plants de rosier de france et 2 plants de sauge sclarée ». Le choix B écrit aussi en minuscules « rosier de france », « les traits date de récolte et résistance à la sécheresse ». Captures : `shots/fermees_003_choix_Les_serres_ouvertes.png`, `fermees_log.txt`. **Corrigé (f2cc132)** : l'option dit « 2 plants de rosier de France, 2 plants de sauge sclarée » ; les noms d'espèces et de traits gardent leurs majuscules.
13. **Des fenêtres se recouvrent.**
    - Le bandeau « Nouveau dans l'encyclopédie » reste posé sur le titre du bilan, sur le carnet d'objectifs, sur l'arbre des gènes et sur le simulateur, plusieurs semaines de suite tant qu'on ne le lit pas (`shots/coop_008_bilan_s1.png`, `shots/cons_029_carnet.png`, `shots/cons_030_genes.png`).
    - La carte du bilan est plus haute que l'écran en 1280 × 720. Son titre « Semaine n (… → …) » passe sous la barre du haut, et « Continuer » sous la barre du bas (`shots/coop_033_bilan_s15.png`, `shots/coop2_053_bilan_s45.png`).
    - Les gains flottants (« +16 », « +8 », « +28 ») passent sur les titres des scènes (`shots/coop_017_scene_Le_verdict_de_l'été.png`, `shots/coop2_032_scene_Le_thème_de_l'année.png`).
    - **Corrigé (f2cc132)** : le bandeau s'affiche en haut à droite et jamais par-dessus une fenêtre, une scène ou un jury ; le haut du bilan défile, « Continuer » reste visible ; pas de gain flottant pendant une scène.
14. **Le carnet d'objectifs est noyé.** Il liste neuf concours ou plus (« 21 plantes admises à l'atelier »…), et la liste descend sous la barre du bas. Les objectifs du labo, eux, sont cachés par le bandeau. Capture : `shots/cons_029_carnet.png`. **Corrigé (f2cc132)** : le carnet ne liste que les trois jurys inscrits les plus proches, les autres en une ligne.
15. **Les planches ne suivent pas la saison.** Le potager montre des tomates mûres et des courgettes le 8 mars comme le 24 janvier. Le verger montre en même temps des arbres en fleur et des paniers de pommes, de poires et de prunes. Captures : `shots/coop_009_line_s2.png`, `shots/coop2_056_line_s48.png`, `shots/coop_007_carl_s1.png`.
16. **La fin ne termine rien.**
    - Après la dernière réplique de « Le Prix du public », on revient à la semaine en cours. Le carnet affiche toujours « Chapitre 3 · 4/4 ».
    - La barre du haut déborde alors : le bouton « Menu » est à moitié coupé au bord droit, parce que le rang « Arbre remarquable » élargit la barre.
    - **En partie corrigé (f2cc132)** : après la Finale, le carnet dit « Saisons libres » ; un rang long passe sur deux lignes. L'écran de fin reste à faire (3.3).
    - Capture : `shots/coop2_143_arret.png`. Ce qui manque est en 3.3.
17. **L'encyclopédie en dit trop, trop tôt.** Semaine 1 : « Line, Carl, Paul Itique et 31 autres » d'un coup. Janvier de l'an 2 : « La Grande Finale (événement) », plus d'un an avant qu'elle ne s'ouvre. **En partie corrigé (f2cc132)** : la Grande Finale n'entre dans l'encyclopédie qu'à son ouverture ; un lieu de la carte n'y entre qu'à sa première visite (l'Atelier dès le début), ce qui retire l'essentiel de l'avalanche de la semaine 1.
18. **L'acte en cours n'est pas nommé.** Les arrivées aux labos s'affichent « LE RÉCIT · Chapitre 2 · … » et non « Acte II ». La barre dit « Chapitre 3 » pendant toute la Grande Finale. **Corrigé (f2cc132)** : « Acte I », « Acte II », « Acte III », puis « Grande Finale » et « Saisons libres ».
19. **Des termes ne sont jamais expliqués** : « écarts-types » et « un demi-cran » (arrivée à la Coopérative et au Conservatoire), « points de gènes », « trait marqué », « curiosité ». Le rang (« Bouture », « Greffon », « Jeune arbre »…) change sans qu'on sache à quoi il sert. **En partie corrigé (f2cc132)** : Carl explique le cran (« l'écart entre une plante ordinaire et une plante qu'on remarque dans le rang ») et la curiosité ; plus d'écarts-types dans les répliques. Le carnet dit d'où vient la réputation et que le rang ne change rien d'autre ; les points de gènes étaient déjà expliqués dans l'arbre des gènes.
20. **La carte n'a pas d'étiquettes.** Les médaillons sont identiques et sans nom : on ne sait où mène un lieu qu'en le survolant (`shots/cons_011_carte.png`). Au Parc, les noms des arbres sont coupés (« Le chêne de la Fontaine · étu… », `shots/cons_018_lieu_parc.png`). **Corrigé (f2cc132)** : chaque médaillon porte son nom ; au Parc, le nom entier, sur deux lignes s'il le faut, et « ✓ » pour un arbre étudié.
21. **Le concours d'essai (Curiosités) ne ressemble pas au récit.** Il est en vert sombre, alors que l'atelier est sur parchemin. Il oppose Clairsève à Haute-Culture seule, sans Sablerive ni Montcimes. Par défaut, les deux villes présentent la même espèce, d'où deux égalités 100/100. Il annonce que Haute-Culture « gagne le prix de la région chaque année », là où le récit dit « vingt ans ». Captures : `shots/concours_essai_jury0.png`, `shots/concours_essai_jury1.png`.

## 3. Ce qui manque

1. **Un moyen de jouer le récit en continu par les crochets.** Rien ne permet d'enchaîner prologue, semaines, choix et jurys sans cliquer. `DENDRO_ATELIER_PANNEAU` saute seize semaines et `DENDRO_ATELIER_RECIT_DIR` montre les scènes hors partie. Il a fallu écrire un pilote.
2. **« Passer jusqu'au printemps » (`recit.md` §4).** L'hiver se joue semaine par semaine : 66 bilans vides sur 127 dans la partie Coopérative. **Corrigé (f2cc132)** : de novembre à février, le bilan propose « Passer jusqu'au printemps » ; on s'arrête au 1er mars, ou avant si un jury, une scène, un labo ou une demande arrive ; un seul bilan pour toutes ces semaines.
3. **Une vraie fin.** Il manque un écran de fin, le récapitulatif du parcours et du classement, et le bouton de Nouvelle saison+ (annoncé « pas encore » au §8). **Corrigé (f2cc132)** : après la scène de fin, « Fin du récit » donne le classement de la Finale, ce que Clairsève y a gagné, le parcours et l'herbier, puis « Continuer en saisons libres » ou « Nouvelle saison+ ».
4. **Des demandes après l'an 1.** `partie.json` n'en a que trois, toutes avant le 15 août de l'an 1. Le tableau reste vide pendant deux ans. Une demande manquée (« première tomate mûre avant le 15 août », première tomate mûre fin août) disparaît sans message. **Corrigé (f2cc132)** : cinq demandes pour les années 2 et 3 (« an », « des ») ; une demande manquée le dit au bilan ; le tableau n'affiche plus les demandes passées depuis deux mois.
5. **Une raison de jouer entre l'acte III et la Finale.** Voie Coopérative : 76 semaines sans objectif, avec au carnet « la Grande Finale s'ouvre au début de l'an 3 ». **En partie corrigé (f2cc132)** : l'acte III ne s'ouvre plus avant juin de l'an 2 (2.5), et des demandes arrivent aux années 2 et 3 (3.4).
6. **Un garde-fou pour le Conservatoire.** Il faudrait une aide pour l'objectif « nettement marquée » (quelles plantes croiser, quel seuil), ou une issue quand l'acte II n'est pas fini à l'an 3. **Corrigé** : l'aide du carnet (point 2.4, LOT) et le report de la Finale (4a070bd).
7. **Le carnet de l'acte I promis par `recit.md` §5.** Le doc prévoit « deux demandes » et « s'inscrire au concours d'été ». Le jeu demande une seule demande et n'a pas d'objectif d'inscription. **En partie corrigé (f2cc132)** : l'acte I demande aussi d'inscrire Clairsève à une catégorie de l'Édition d'été ; une seule demande reste demandée.
8. **Les visiteurs des serres ouvertes** (`recit.md` §5, choix A). Le seul effet visible est la ligne « Billets des serres ouvertes, +6 crédits », chaque semaine pendant deux ans et demi (254 fois au journal).
9. **Un verdict d'édition calculé.** Les scènes de verdict devraient lire le classement réel de l'édition, une fois toutes ses catégories jugées. **Corrigé (f2cc132)** : voir 2.2.
10. **L'herbier des variétés réelles et la fin « Le Conservatoire de la vallée ».** La partie Conservatoire n'a pas pu l'approcher (bloquant 1). L'herbier n'existe pas encore (`recit.md` §9).
11. **Non vérifiés faute de temps** : le Belvédère et la carte de la vallée (ouverts au troisième labo), les envies de l'Auberge au-delà de l'accueil, la fin « Le Grand Prix ».

## 4. Ce qui marche bien

- Environ 260 semaines jouées sans plantage ni erreur de script du jeu. Une semaine se calcule en 1 à 2 secondes, même à l'an 3 avec une trentaine de plantes.
- Le présentateur de scènes est lisible : planches peintes cohérentes entre elles, portraits au bord de la colonne, réponses en boutons avec leur effet chiffré (`shots/coop2_003_choix_Les_serres_ouvertes.png`, `shots/coop2_055_choix_Le_budget_de_Paul.png`).
- Le jury en conversation donne envie de jouer. La ville hôte accueille, Ève pose la question, chaque plante est décrite concrètement (« en pleine fleur (71 %) », « couronne régulière à 94 % »), puis viennent les présentations des trois rivales et les notes (`shots/coop2_044_choix_Jour_du_jury__Fruit.png`).
- Les boutons essayés un par un ont tous fait leur effet, vérifié sur l'état de la partie (parties `ui0` et `ui`, `ui_log.txt`) :
  - semer au potager (une plante de plus, une unité du temps de Line) ;
  - acheter un sachet à la grainothèque (−4 crédits) et une carte d'achat du bilan (−3 crédits, un sachet de plus) ;
  - étudier, puis croiser deux tomates fleuries dans la conversation du labo (une variété de plus) ;
  - ouvrir l'éditeur de génome sur un sachet ;
  - projeter un merisier au simulateur (« en pleine fleur 3 fois sur 8 le 29 mars ») ;
  - « Continuer » du bilan.
- L'arbre des gènes, une fois dessiné, est beau et lisible : traits trouvés et ouverts, branches par famille (`shots/ui2_016_ui_genes_1s.png`).
- Le bilan « Vendu au Marché », avec « Voir le calcul » et l'achat spécial, rend la semaine lisible (`shots/coop2_143_arret.png`, malgré le débordement).
- Le Parc des Vieux Arbres, l'accueil d'Ali Mentaire à l'Auberge et le labo en conversation (« Entrez, entrez… ») ont du caractère (`shots/cons_017_lieu_auberge.png`, `shots/cons_028_ecran_laboratoire.png`).
