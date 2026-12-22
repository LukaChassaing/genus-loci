# Retours d'une deuxième partie solo du mode récit (2026-12-22, b)

Trois parties entières du mode Récit (l'atelier de Clairsève), rejouées après les corrections 4a070bd et f2cc132, pour vérifier en vrai les points du premier rapport (`retours_partie_solo_2026-12-22.md`) et relever ce qui ne va pas ou manque encore. Le code du jeu et ses données n'ont pas été touchés.

## Corrigé depuis (eff712e)

- « Passer jusqu'au printemps » s'arrêtait au bout d'une semaine avec les serres ouvertes : la ligne des billets est reconnue où qu'elle soit dans la phrase.
- Acte III : ses trois objectifs chiffrés ne comptent que ce qui est obtenu depuis l'ouverture du Jardin (« depuis_labo ») ; le carnet dit la vraie date d'ouverture de la Finale (repoussée comprise).
- Carnet de l'acte I : avant le choix B, il annonce « le labo de la Coopérative ou le labo du Conservatoire » ; la date d'ouverture tombe sur une fin de semaine ; la scène du labo cite l'objectif d'inscription et conseille de croiser des plantes qui fleurissent vite. Le carnet défile au lieu de passer sous la barre du bas.
- Fin « L'an prochain » : Line ne dit « Pas de médaille » que s'il n'y en a aucune à la Finale. Germaine dit le vrai nombre de variétés. L'herbier de l'écran de fin ne compte plus les graines gardées.
- Verdicts : une égalité en tête nomme toutes les villes ex aequo, par catégorie et au total. Un jury à 0 point partout est noté « aucun point » au journal.
- La Finale ne prend plus d'inscriptions avant d'être ouverte.
- Textes : plus de « trois météos sur huit » ni de « jury de juin » ; Ève ne dit plus « Vous avez un an » ; l'aide du carnet arrondit vers le bas.
- Auberge : un arbre fruitier en fleur est un arbre (plus de fraisier) ; les envies ont leur saison ; quand aucune plante de l'atelier ne répond à une envie, Ali laisse un sachet ou un plant d'une espèce qui convient ; un passage d'Ali n'est plus écrit deux fois au journal.
- Encyclopédie : une plante n'y entre que semée ou plantée ; le bandeau passe à gauche quand le panneau latéral est ouvert.

Restent : le merisier comme seule plante croisable en mars (le conseil de la scène du labo l'atténue), la modification au Jardin qui ne prévient pas de la curiosité, l'usage de la réputation, les recettes qui se répètent, la date du jury du verger.

## Le parcours joué

**Comment.** Le pilote de la première partie a été repris et adapté :
- `/tmp/claude-1000/-home-lkcs-code-dendrologia/aca234c1-4ad4-4c7f-bac8-15c7df8c9d52/scratchpad/partie_solo2/pilote.gd`, lancé par `boot.gd` dans le même dossier : `PILOTE=<pilote.gd> nice -n 10 godot --path godot -s <boot.gd>`.
- Il joue comme un joueur ou une joueuse occasionnelle : il ouvre le carnet chaque semaine et le lit, s'inscrit à tous les concours ouverts, présente au jury la plante la mieux mesurée, croise le couple que l'aide du carnet nomme dès que les deux ont fleuri, appuie sur « Passer jusqu'au printemps » quand le bilan le propose, et clique « Continuer en saisons libres » sur l'écran de fin.
- Il va aussi à l'Auberge : il s'y présente, lit les envies d'Ali, sème une espèce connue qui y répond quand aucune n'est en terre, et note pour chaque envie les plantes candidates et si elles sont en fleur.
- Nouvelles variables : `AUBERGE=1`, `CROISE_PEU=1` (un seul croisement en acte I, aucun croisement hors aide en acte II), `NOEDIT=1`.
- Le pilote signale aussi les cas où un jury et une scène sont ouverts en même temps, et journalise les cartes d'achat du bilan et les entrées nouvelles de l'encyclopédie (parties `cons` et `c777`).
- La sauvegarde du propriétaire n'a pas été touchée : `cmp` avec la copie de `backup/` après chaque partie, toujours identique.

Dans tout ce document, `shots/` désigne `/tmp/claude-1000/-home-lkcs-code-dendrologia/aca234c1-4ad4-4c7f-bac8-15c7df8c9d52/scratchpad/partie_solo2/shots/`. Les journaux (`*_log.txt`) sont dans le dossier parent. Les numéros de ligne cités renvoient à ces journaux.

**Les parties.**
1. **Voie de la Coopérative** (`coop`, graine météo 4242, partie neuve). Choix A « ouvrir », B Coopérative, C « la serre », D « audace ». 137 semaines, du 1er mars de l'an 1 au 16 octobre de l'an 3. La partie va jusqu'à la fin « L'an prochain » et l'écran « Fin du récit ». Le pilote de cette partie n'avait pas encore l'Auberge ni le relevé de l'encyclopédie.
2. **Voie du Conservatoire** (`cons`, graine 4242, partie neuve). Choix A « ouvrir », C « le verger », D « fidèle », Parc et Auberge joués. 137 semaines, jusqu'à la fin « Le Conservatoire de la vallée ».
3. **Voie du Conservatoire, autre météo** (`c777`, graine 777, partie neuve, `CROISE_PEU=1`, `TOUR=1`). Choix A « garder fermé », C « le verger », D « fidèle ». 241 semaines, du 1er mars de l'an 1 au 14 octobre de l'an 5. La Grande Finale est repoussée deux fois, puis jouée à l'an 5, avec la fin « Le Conservatoire de la vallée ».
4. **Le simulateur sur une planche récoltée** (`ui`, reprise de `coop_avant_Acte_II_·_Deux_lettr.json`, 6 septembre de l'an 1, `UI=1`, laitue n°13).

**Limites.**
- Le pilote modifie un sachet à chaque semaine où il le peut, à 20 crédits la modification : c'est lui qui vide la caisse à l'an 3 (point 2.6).
- En `c777`, il n'a semé aucune variété modifiée pendant un an : ses zones étaient pleines de variétés qu'il n'arrache pas. L'acte II s'y est donc éternisé par sa faute, pas celle du jeu.
- Le pilote s'inscrit aux concours par `contest_signup`, sans passer par l'Arène sur la carte. Le chemin « à l'Arène, sur la carte » de l'objectif d'inscription n'est donc pas vérifié au clic.

---

## 1. Bloquants

1. **Un acte I peut durer deux ans si le seul croisement est fait sur les merisiers.**
   - Partie `c777`. En mars, seuls les merisiers de départ fleurissent. Le premier croisement (5 avril de l'an 1, ligne 238) donne « Merisier Clairsève n°2 ». L'objectif « Réussir un croisement » est coché.
   - Reste « Faire fleurir une variété obtenue ». Un merisier semé met deux ans à fleurir : la variété ne fleurit qu'au printemps de l'an 3 (ligne 1543, « une variété obtenue fleurit, Merisier Clairsève n°2 (pied n°20) »).
   - Entre-temps, le carnet affiche « Acte I · 4/5 » pendant un an et demi, sans un mot sur l'attente (`shots/c777_122_carnet_s81.png`, 12 septembre de l'an 2). Rien ne dit qu'un arbre ne fleurit pas l'année de son semis, ni qu'un croisement de sauges ou de fraisiers fleurit dans la saison.
   - Conséquences : les deux lettres n'arrivent que le 3 avril de l'an 3 (ligne 1522). La Grande Finale est repoussée à l'an 4, puis à l'an 5 (lignes 1458 et 2510). « L'hiver rude » se joue le 3 avril (ligne 1551).
   - Le pilote ne croisait volontairement qu'une fois en acte I. C'est le geste d'un joueur ou d'une joueuse qui suit le carnet : l'objectif « croisement » est coché, rien n'invite à en refaire un.
   - Les parties `coop` et `cons` n'ont pas ce problème : le pilote y croisait chaque espèce fleurie, et un fraisier croisé fleurit dans la saison.
   - Ce n'est pas un plantage : le récit va au bout, deux ans plus tard, grâce au report de la Finale. Mais le joueur ou la joueuse voit « Acte I · 4/5 » pendant dix-huit mois sans explication, et la plupart arrêteraient là.

Aucun des trois bloquants du premier rapport ne se reproduit (voir la section 5). Aucune erreur de script du jeu en environ 520 semaines jouées : les seules lignes `ERROR` de la sortie de Godot sont des fuites de ressources à la fermeture.

## 2. Ce qui ne va pas

1. **« Passer jusqu'au printemps » ne passe qu'une semaine quand les serres sont ouvertes.**
   - Parties `coop` et `cons` (choix A « ouvrir ») : chaque saut s'arrête au bout d'une semaine. Exemples : `coop_log.txt` ligne 1036 (« SAUT : 1 semaines, arrêt le 15 novembre »), 1063, 1095… ; `cons_log.txt`, 18 sauts d'une semaine.
   - Le joueur ou la joueuse rappuie donc chaque semaine, comme avant. `shots/coop_086_saut_hiver_40.png` montre un bilan d'une seule semaine.
   - Cause : `winter_skip_stops` laisse passer les lignes qui commencent par « Billets ». Or la ligne des billets commence par la date (« 29 novembre : Billets des serres ouvertes, +6 crédits. »), donc chaque semaine arrête le saut.
   - Avec les serres fermées (`c777`), le saut marche : 15, 12, 6, 5 semaines d'un coup (`shots/c777_092_saut_hiver_52.png`).
2. **La fin « L'an prochain » dit « Pas de médaille cette fois » à une Clairsève qui en a gagné trois.**
   - Partie `coop`, 2 octobre de l'an 3. Ève : « Sablerive remporte la Grande Finale. Clairsève termine quatrième. » Line : « Pas de médaille cette fois. »
   - L'écran de fin, juste après, dit « Clairsève à la Grande Finale : 3 médailles et le prix du thème » (`shots/coop_190_scene_L'an_prochain.png`, `shots/coop_191_fin_du_recit.png`).
   - Dans `recit.json`, la réplique de Line ne dépend que de `prix_public: false`.
3. **La fin du Conservatoire compte des variétés modifiées comme « retrouvées ».**
   - Germaine : « Huit variétés retrouvées, avec leurs graines. Certaines n'avaient pas été semées depuis cinquante ans. » Le texte est fixe.
   - Partie `cons`, `cons_fin.json` : `varietes_fideles` vaut 61, dont 5 variétés anciennes du Parc seulement ; le reste est fait de variétés croisées ou modifiées à l'éditeur. La condition de la fin (`varietes` ≥ 8 dans `recit.fins`) les compte toutes. Partie `c777` : 5 anciennes aussi.
   - La fin « fidèle au vivant » est donc atteinte avec des variétés obtenues à l'éditeur de génome, et le texte cite un nombre qui n'est pas celui de la partie.
4. **L'acte III est rempli dès le jour où il s'ouvre.**
   - Dans les trois parties, les quatre objectifs du Jardin des Hespérides sont cochés à la première ouverture du carnet : trois variétés modifiées, deux crans, une médaille, et le choix D juste répondu (`coop_log.txt` ligne 1676 ; `cons_log.txt`, premier carnet de l'acte III).
   - Du 6 juin de l'an 2 au 6 mars de l'an 3, le carnet n'a donc rien à viser. Il dit pourtant « Quand tout est coché, la Grande Finale s'ouvre au début de l'an 3 » alors que tout est coché.
   - En `c777`, il dit encore « au début de l'an 3 » pendant l'an 4 et l'an 5, Finale repoussée (11 fois au journal).
5. **Le carnet de l'acte I nomme la Coopérative avant le choix.**
   - Dès la semaine 1 et jusqu'au choix B : « Quand tout est coché, le labo de la Coopérative ouvre à la fin de la semaine (pas avant le 2 septembre) », puis « Tout est coché. Le labo de la Coopérative ouvre le 2 septembre ».
   - Le joueur ou la joueuse qui choisira le Conservatoire lit donc 14 fois une promesse fausse (`cons_log.txt`). Captures : `shots/coop_008_carnet_s1.png`, `shots/c777_122_carnet_s81.png`.
   - La date est aussi fausse d'une semaine : le labo s'ouvre le 6 septembre, à la fin de la semaine qui contient le 2 septembre.
6. **Rien ne prévient, avant de payer une modification, qu'elle sortira de l'espèce.**
   - Au Jardin, une modification coûte 20 crédits. Beaucoup de celles du pilote ont donné une curiosité sans graines : « Trop loin de l'espèce, Tomate Clairsève n°114 est une curiosité de laboratoire : elle rejoint la vitrine du labo, sans graines » (`coop_log.txt` ligne 2194). Le joueur ou la joueuse ne l'apprend qu'après avoir payé.
   - Conséquence, due surtout au pilote qui modifie deux fois par semaine : la caisse se vide à l'an 3. Partie `coop` : de 380 crédits (octobre de l'an 1) à moins de 25 de la semaine 104 à la fin. Partie `cons` : de 469 à moins de 30.
   - La réputation monte à 935 (`coop`), 875 (`cons`) et 1295 (`c777`) sans autre usage que le titre de rang (le carnet le dit désormais).
7. **Le gain du bilan vole encore une seconde sur le titre de la scène qui suit.**
   - « +20 » sur le titre « Le verdict de l'été » (`shots/coop_071_scene_Le_verdict_de_l'été.png`) ; « +10 » sur « L'hiver rude » (`shots/coop_087_saut_hiver_42.png`) ; « +6 » sur « L'an prochain » (`shots/coop_190_scene_L'an_prochain.png`) et sur le titre de « Fin du récit » (`shots/coop_191_fin_du_recit.png`).
   - Ce sont les gains du bilan qui vient de se fermer (billets, ventes). La correction empêche bien un gain de naître pendant une scène (`_refresh_credits` teste `_recit_busy()`), mais un gain né juste avant reste 1,7 seconde à l'écran. Le pilote capture très vite ; un joueur ou une joueuse le voit passer sur le titre au moment où la scène s'ouvre, puis il disparaît.
8. **Le bandeau de l'encyclopédie couvre le panneau du Parc.**
   - Au Parc, le bandeau « Nouveau dans l'encyclopédie · La Grainothèque (lieu) » cache le titre du panneau, « Le Parc des Vieux Arbres » (`shots/c777_020_lieu_parc.png`).
   - Sur la carte, il couvre le coin haut droit (`shots/c777_013_carte.png`).
9. **Le carnet descend encore sous la barre du bas.** Avec trois jurys, cinq objectifs et le texte du rang, la fin du carnet passe derrière la barre des lieux (`shots/c777_122_carnet_s81.png`).
10. **La Floraison du verger se juge toujours après la floraison.**
    - An 1 (`coop`) : les trois arbres inscrits sont « déjà défleuri » ou « encore en boutons » le 26 avril (ligne 184 et suivantes).
    - An 2 : les quatre villes marquent 0, et le journal dit « Clairsève 0, Haute-Culture 0, Sablerive 0, Montcimes 0 : première place » (`coop_log.txt` ligne 1435, `cons_log.txt` ligne 1569). Une première place à 0 point, sans médaille ni gain, est dite « première place ».
11. **Des scènes disent encore ce qui n'est pas.**
    - « Le labo de l'Atelier » (1er mars) annonce les objectifs de l'acte : « étudier deux plantes, réussir un croisement, faire fleurir une variété obtenue, accomplir une demande ». L'inscription à l'Édition d'été, cinquième objectif du carnet, n'y est pas (`cons_log.txt` ligne 43).
    - « L'hiver rude » : « Dans trois d'entre elles, il gèle fin avril » est écrit en dur dans `recit.json`, quelles que soient les huit météos projetées.
    - « Le budget de Paul » : Line dit « Les tomates seraient mûres pour le jury de juin ». Le jury des tomates est le 8 septembre.
    - « Le gel de Montcimes » : Simon demande si l'on a regardé le gel au simulateur, Carl répond « On a présenté ce qui serait en fleur après le gel ». La catégorie gagnée était « Jeunes plants », et le simulateur n'avait pas servi (`coop_log.txt` ligne 1586).
    - « Le verdict de l'été » porte l'étiquette « ACTE I » alors qu'il se joue le 13 septembre, en acte II (`shots/coop_071_scene_Le_verdict_de_l'été.png`).
    - « Le thème de l'année » (6 juin de l'an 2) : Ève dit « Vous avez un an ». Le jury du thème de l'Édition d'été de l'an 2 tombe seize jours plus tard, le 22 juin.
    - Fête des semis : « Laquelle présentez-vous face à Les jardins familiaux ? » (au lieu de « aux jardins familiaux ») ; « Médaille d'or pour Clairsève » à 100 contre 100.
12. **L'aide du carnet arrondit au seuil.**
    - `c777` : « … plus pâle, vers le blanc au milieu à 1,5 (trait « Couleur des fleurs »). C'est encore trop peu : croise-les… ». Le milieu vaut un peu moins de 1,5, mais l'arrondi affiche le seuil.
    - Le joueur ou la joueuse lit « il faut 1,5 » puis « 1,5, c'est trop peu ».
13. **L'herbier de l'écran de fin compte les graines gardées.**
    - « Dans l'herbier : 156 variétés, dont 94 obtenues au labo » (`coop`), « 158 variétés, dont 98 » (`cons`).
    - Les 55 à 62 autres sont des sachets de graines gardées (« Graines de Fraisier n°43 »), que le carnet ne compte pas comme variétés obtenues.
    - Les noms de ces sachets portent aussi le numéro du pied : « Graines de Tomate Clairsève n°64 (pied n°87) ».
14. **On s'inscrit à la Grande Finale un an avant qu'elle n'existe.**
    - `c777`, 21 février de l'an 2, en plein acte I : « inscription « Floraison du verger » (La Grande Finale) : ok » (ligne 889).
    - Le carnet liste ensuite « La Grande Finale, Floraison du verger : jury le 26 avril » (`shots/c777_122_carnet_s81.png`). Ce jury n'a pas eu lieu, puisque la Finale a été repoussée deux fois.
    - L'encyclopédie, elle, attend l'ouverture de la Finale pour en parler.
15. **L'encyclopédie annonce encore 27 entrées la première semaine.** Le relevé en compte 33 (`cons_log.txt` ligne 78), mais six viennent des lieux que le pilote visite dès la semaine 1 (Parc, Hôtel de ville, Line, Carl, Auberge, Ali) : celles-là suivent la correction. Restent quinze espèces de plantes, trois savoirs, l'Édition d'été, la Fête des semis, Haute-Culture, le grand concours…
16. **Une égalité à trois est lue comme la victoire d'une seule ville.** « Le gel de Montcimes » (`coop_log.txt` ligne 1586) : Ève donne « Floraison de printemps : Haute-Culture » et « Toutes les plantes · La plus fleurie : Haute-Culture ». Le journal donne Haute-Culture, Sablerive et Montcimes à 100 tous les trois dans ces deux catégories.

### L'Auberge (point 3.11 du premier rapport, joué cette fois)

Joué dans `cons` et `c777` : visite la semaine 1, puis toutes les trois semaines.
- **Ce qui marche.** Ali se présente (« Avec plaisir. »), le journal le note. Il dit ses deux envies, la date limite et les espèces de la grainothèque qui conviennent. Il passe à la fin de chaque semaine, et la ligne « Ali est passé prendre … (+45 crédits, +20 réputation). Nouvelle recette : … » arrive au bilan. Le carnet de recettes s'ouvre. Capture : `shots/cons_056_auberge_s24.png`.
- **Bilan des deux parties.** `cons` : 5 envies servies, 11 manquées en 137 semaines. `c777` : 7 servies, 12 manquées en 241 semaines.

Ce qui ne va pas :
1. **Un fraisier compte comme « arbre fruitier ».**
   - L'envie « un arbre fruitier en fleur, pour un repas sous les branches » liste « fraisier, pommier, merisier, prunier et poirier » (`cons_log.txt` ligne 52).
   - Elle est servie deux fois par un fraisier : « Nouvelle recette : Déjeuner sous le fraisier en fleur » (16 et 23 mai de l'an 2, `cons_log.txt` lignes 1717 et suivantes).
   - Cause : `envie_species` n'écarte que les espèces de planche, et le fraisier n'en est pas une pour le moteur (déjà relevé au point 2.10 du premier rapport pour le port pleureur).
2. **La première envie se sert toute seule.** L'envie « arbre fruitier en fleur », tirée le 1er mars, est servie le 29 mars par le merisier de départ, sans rien faire (`cons_log.txt` ligne 159). Même chose avec la graine 777.
3. **Les envies ne tiennent pas compte de la saison.**
   - Une envie dure 16 semaines et se tire à tout moment. Des fleurs jaunes demandées le 25 juillet expirent le 15 novembre ; un « arbre fruitier en fleur » demandé à l'automne expire le 16 janvier (`cons_log.txt` ligne 2488).
   - En `c777`, la courgette n°17 n'est jamais en fleur aux visites, et l'envie expire.
4. **Les fleurs blanches ne se servent pas.**
   - Basilic, oignon et radis sont inconnus au départ. Ali dit seulement « Et 3 autres plantes que vous n'avez pas encore », sans dire lesquelles ni comment les avoir. Seul le plant surprise, tiré au hasard, en apporte une.
   - En `c777`, 29 visites ont relevé « fleurs_blanches : aucun en terre ». L'envie revient sans cesse et expire chaque fois.
5. **Les recettes se répètent.** `c777` : « Déjeuner sous le merisier en fleur » trois fois, « Confiture de pétales de rosier de France » et « Salade aux fleurs de sauge des prés » deux fois chacune. Le carnet de recettes ne grossit pas vraiment.
6. **Chaque passage d'Ali est écrit deux fois au journal**, une fois daté, une fois sans date (`cons_log.txt` lignes 159 et 161, 2627 et 2629).
7. **Ali dit « Dans votre grainothèque »** pour des espèces qui sont des plantes en terre (merisier, poirier), pas des sachets. Le premier jour, il parle aussi de « tout le monde que l'Arène attire » alors qu'aucun jury n'a eu lieu.

## 3. Ce qui manque

1. **Prévenir qu'un arbre croisé ne fleurira pas cette année** (bloquant 1). Il faudrait une ligne sous « Faire fleurir une variété obtenue » : quelle variété obtenue est en terre et quand elle devrait fleurir (le simulateur le sait), ou le conseil de croiser une plante de la saison.
2. **Un objectif d'acte III qui reste à faire en arrivant** (point 2.4). Par exemple un objectif lié au thème de l'année ou à la Finale, que l'acte II ne remplit pas d'avance.
3. **Prévenir avant une modification qui sort de l'espèce** (point 2.6), avec son prix.
4. **Un usage de la réputation** (déjà relevé au point 2.7 du premier rapport).
5. **Des envies d'Ali qui suivent la saison**, et une piste pour les espèces inconnues (où les trouver).
6. **Non vérifiés** :
   - le bouton « Nouvelle saison+ » : `new_game_plus` réécrit la sauvegarde courante, donc non pressé ;
   - le Belvédère et la carte de la vallée ;
   - la fin « Le Grand Prix » : Clairsève finit quatrième des trois Finales jouées ;
   - le prix du public gagné ;
   - le chemin d'inscription par l'Arène au clic ;
   - la planche des zones selon la saison (point 2.15 du premier rapport, non marqué corrigé).

## 4. Ce qui marche bien

- **Les trois parties vont au bout**, avec la scène de fin puis l'écran « Fin du récit » : classement, médailles, parcours A à D, herbier, et les boutons « Continuer en saisons libres » et « Nouvelle saison+ » (`shots/coop_191_fin_du_recit.png`, `shots/cons_201_fin_du_recit.png`). Ensuite, la barre dit « Saisons libres · 4/4 » et le bouton Menu tient (`shots/coop_192_arret.png`).
- **Le rythme des actes suit le calendrier** : acte II le 6 septembre de l'an 1, acte III le 6 juin de l'an 2, Finale le 6 mars de l'an 3 (`coop`, `cons`). Pendant l'attente, le carnet dit « Tout est coché. Le labo du Jardin des Hespérides ouvre le 2 juin… ».
- **Le report de la Finale marche.** En `c777`, elle est repoussée à l'an 4 puis à l'an 5, avec une ligne claire au bilan. Les années repoussées rejouent les éditions de saison, avec leurs verdicts (Montcimes, Sablerive). Aucun jury de Finale n'a lieu avant l'an 5. La Finale s'ouvre le 4 mars de l'an 5, et la fin suit.
- **Les verdicts lisent le vrai palmarès.** Les trois verdicts de `coop` correspondent aux jurys du journal, de même pour `cons` et `c777`, sauf les égalités à trois, données à une seule ville (2.16).
- **L'aide du carnet mène à l'objectif.** En `c777`, elle nomme d'abord deux sauges (milieu 1,3, « encore trop peu »), puis les fraisiers. Le croisement conseillé de « Fraisier Clairsève n°38 (pied n°53) × Fraisier n°59 » (ligne 2055) coche l'objectif « nettement marquée ».
- **Le saut d'hiver, serres fermées** : un seul bilan pour 15 semaines, qui s'arrête bien sur un jury, une demande ou une scène.
- **L'économie des deux premières années** respire : 300 à 470 crédits, plant surprise à 30 achetable (`shots/coop_086_saut_hiver_40.png`).
- **La carte et le Parc sont lisibles** : noms des lieux sur la carte, noms entiers et « ✓ » au Parc (`shots/c777_013_carte.png`, `shots/c777_020_lieu_parc.png`).
- **L'Auberge a du caractère** : planche, portrait, envies dites en phrases concrètes. Le jeu de collecte marche dès qu'une espèce connue convient.
- Environ 520 semaines jouées sans erreur de script ; une semaine se calcule en 1 à 3 secondes, 19 secondes pour celle qui ouvre la Finale.

## 5. Les points du premier rapport marqués corrigés

| Point | Verdict | Preuve |
|---|---|---|
| 1.1 Finale sans acte III | **vérifié** | `c777` : « La Grande Finale est repoussée à l'an 4 » (ligne 1458), puis « à l'an 5 » (ligne 2510) ; éditions de saison rejouées ; Finale le 4 mars de l'an 5 (ligne 3427), fin le 30 septembre. `cons` atteint l'acte III le 6 juin de l'an 2 (ligne 1793). Reste le texte du carnet « au début de l'an 3 » (2.4). |
| 1.2 Scène sur le jury | **vérifié** | Aucune ligne « jury ET scène ouverts ensemble » en `cons` et `c777`. En `coop`, la capture du premier jury montre la question d'Ève (`shots/coop_023_choix_Jour_du_jury__Flora.png`), et le verdict se joue le 13 septembre. |
| 1.3 Simulateur sur la laitue | **vérifié** | `ui_log.txt` ligne 60 : bouton « Laitue n°13 (récoltée) », puis « Planche récoltée le 28 juin : il n'y pousse plus rien. Semez-la de nouveau pour projeter. » |
| 2.1 Fin contraire au classement | **vérifié**, mais nouveau défaut | Ève : « Sablerive remporte la Grande Finale. Clairsève termine quatrième. » C'est juste. Mais Line dit « Pas de médaille » (2.2). |
| 2.2 Verdicts écrits d'avance | **vérifié** | `coop` lignes 825, 969, 1586 : palmarès conformes aux jurys du journal ; plus de « meilleure greffe » ni de lignée inventée. Restent les égalités à trois (2.16), l'étiquette « ACTE I » et la réplique de Carl sur le gel (2.11). |
| 2.3 Thème annoncé ≠ joué | **vérifié** | Ève annonce « l'arbre le plus régulier », celui jugé ensuite ; question du jury : « Le jury mesure : la couronne la plus régulière tout autour du tronc » (`coop_log.txt` ligne 1759). |
| 2.4 Objectif « nettement marquée » non guidé | **vérifié** (avec 2.12) | `c777` : l'aide nomme le couple et le seuil ; le croisement conseillé coche l'objectif. En `coop` et `cons`, l'objectif était déjà rempli en arrivant (fraisier croisé en acte I). |
| 2.5 Rythme des actes | **vérifié** pour les dates ; **pas corrigé en vrai** pour l'acte III | Acte II le 6 septembre de l'an 1, acte III le 6 juin de l'an 2. Mais l'acte III est rempli le jour de son ouverture (2.4) : 9 mois sans objectif. |
| 2.6 Scènes dans le désordre ou fausses | **vérifié** | Fête des semis le 29 mars (`coop_log.txt` ligne 113), serres ouvertes après le jury du 26 avril, Carl présente tous les lieux (ligne 32), Rose sans tomates, « les quatre villes ». D'autres textes faux restent (2.11). |
| 2.7 Économie | **vérifié en partie** | Plant surprise à 30 (`shots/coop_086_saut_hiver_40.png`) ; plantes gardées seulement les 4 semaines avant le jury (« gardees » vide hors de cette fenêtre) ; 0 point rapporte « +0 crédits, +0 réputation ». La réputation reste sans usage ; une modification payée peut ne rien donner (2.6). |
| 2.8 Jurys incohérents | **vérifié en partie** | Égalité à 0 avec Haute-Culture : « troisième place » (`coop_log.txt` ligne 210). Le jury du verger reste trop tard ; « première place » à 0 point partout (2.10). |
| 2.9 Deux numéros | **vérifié** | « Merisier Clairsève n°1 (pied n°19) ». Les sachets de graines gardées portent encore « (pied n°87) » (2.13). |
| 2.10 Libellés contradictoires | **vérifié** | « plus étalé (trait « Port colonnaire ») » (`coop_log.txt` ligne 135), « un peu moins vigoureuse » (`ui_log.txt` ligne 53). |
| 2.11 Graines du Parc hors saison | **vérifié** | `cons` : pin le 15 mars, hêtre, poirier et pommier le 6 septembre, chêne le 20 septembre (lignes 146, 885-887, 988). |
| 2.12 Choix A annonce ≠ don | **vérifié** | `c777` ligne 313 : « Vous recevez 2 plants de rosier de France et 2 plants de sauge sclarée, et le trait Fleur double », comme l'option. |
| 2.13 Fenêtres qui se recouvrent | **vérifié en partie** | Le bilan tient à l'écran, « Continuer » visible (`shots/coop_086_saut_hiver_40.png`) ; le bandeau ne couvre plus le carnet (`shots/coop_008_carnet_s1.png`). Gains : aucun ne naît pendant une scène, mais celui du bilan passe encore 1,7 s sur le titre de la scène suivante (2.7). **Pas corrigé en vrai** : bandeau sur le panneau du Parc (2.8). |
| 2.14 Carnet noyé | **vérifié en partie** | Trois jurys puis « Et 6 autres jurys plus tard ». Mais le carnet passe encore sous la barre du bas (2.9). |
| 2.16 La fin ne termine rien | **vérifié** | Écran « Fin du récit », puis « Saisons libres · 4/4 », barre du haut entière (`shots/coop_192_arret.png`). |
| 2.17 Encyclopédie trop tôt | **vérifié en partie** | La Grande Finale entre le 6 mars de l'an 3, à son ouverture (`cons`) ; les lieux entrent à leur première visite. Encore 27 entrées hors lieux visités en semaine 1 (2.15). |
| 2.18 Acte non nommé | **vérifié** | « Acte II · Deux lettres », « CARNET D'OBJECTIFS · GRANDE FINALE », « SAISONS LIBRES ». |
| 2.19 Termes non expliqués | **vérifié** | Carl explique le cran à l'arrivée au labo ; le carnet dit d'où vient la réputation et que le rang ne change rien d'autre. |
| 2.20 Carte sans étiquettes | **vérifié** | `shots/c777_013_carte.png`, `shots/c777_020_lieu_parc.png`. |
| 3.2 Passer jusqu'au printemps | **pas corrigé en vrai** avec les serres ouvertes ; **vérifié** avec les serres fermées | Voir 2.1 : un saut d'une semaine à chaque fois (`coop`, `cons`), contre 15 et 12 semaines en `c777`. |
| 3.3 Une vraie fin | **vérifié** | Écran de fin dans les trois parties ; « Nouvelle saison+ » présent mais non pressé. |
| 3.4 Demandes après l'an 1 | **vérifié** | `coop` : demandes des années 2 et 3 accomplies ou « Demande manquée : … » au bilan (lignes 1431, 1503, 1896, 2456, 2570). |
| 3.5 Raison de jouer avant la Finale | **en partie** | Demandes et éditions de l'an 2 occupent l'attente, mais l'acte III n'a aucun objectif ouvert (2.4). |
| 3.6 Garde-fou du Conservatoire | **vérifié** | Aide du carnet (`c777`) et report de la Finale (`c777`). |
| 3.7 Carnet de l'acte I | **vérifié** | Objectif « Inscrire Clairsève à une catégorie de l'Édition d'été » ; la scène d'ouverture ne le mentionne pas (2.11). |
| 3.9 Verdict calculé | **vérifié** | Voir 2.2. |
