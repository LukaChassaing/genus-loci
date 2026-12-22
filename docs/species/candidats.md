# Plantes candidates

Plantes relevées dans les livres du propriétaire, qui n'ont pas encore de génome dans `data/species` (celles qui en ont reçu un depuis sont marquées « dans le jeu »). Chacune a son fichier d'informations dans `docs/species/candidats/<id>.md`, avec deux états en tête : `recherche_avancee` et `implementation`. Elle devient une espèce du jeu en trois temps :
1. Les faits du livre, transposés des photos.
2. La recherche avancée : faits chiffrés sourcés et photos libres trouvés sur le web, puis l'état passe à « faite ».
3. L'implémentation selon `ADDING_A_SPECIES.md` : un fichier de génome et un fichier de références, puis l'état passe à « faite » avec le commit.

Les faits du livre et leur page sont aussi dans `docs/sources.md`.

**Avant de créer une plante, chercher si elle est déjà connue** : `scripts/plante.py chercher "<nom latin ou français>"`.
- Le nom est ramené à « genre espèce ». Une forme (f.), une variété (var.), une sous-espèce (subsp.), un cultivar entre apostrophes ou un hybride (×) retrouvent donc leur espèce.
- La commande lit les espèces du jeu, leurs références sourcées, les candidates (et leurs `synonymes`), les tableaux ci-dessous et les sources.
- Si la plante est connue, on complète les fichiers listés au lieu d'en créer un nouveau.

`scripts/plante.py liste` donne toutes les plantes connues et leurs états.

**Vérifier que les photos libres montrent bien la plante** : `scripts/verifier_photos.py [<id>…]` envoie chaque photo Commons citée dans une fiche à Pl@ntNet (compte gratuit, 500 requêtes par jour, clé dans `PLANTNET_API_KEY` ou `~/.config/dendrologia/plantnet.key`, jamais dans le dépôt) et range le verdict dans `docs/species/photos_verifiees.tsv` : ok, à regarder (hybride rattaché à un parent, port d'hiver…), incertain (score faible, souvent un arbre vu de loin), autre plante, pas de plante. Les trois derniers se tranchent à l'œil avant d'utiliser la photo ; une photo écartée est retirée de sa fiche et notée « retirée (verdict) » dans le tableau ; `--essai` liste ce qui serait envoyé sans rien envoyer.

## Arbres de grande taille, *Larousse des plantes & fleurs de jardin*, p. 60-61 (2026-12-20)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Aesculus hippocastanum* | marronnier d'Inde | panicules blanches au printemps, fruits épineux ; **dans le jeu** (`aesculus_hippocastanum`, 2026-12-20) |
| *Aesculus* × *carnea* | marronnier à fleurs rouges | hybride ; cultivar ‘Briotii’ ; **dans le jeu** (`aesculus_carnea`, 2026-12-20) |
| *Aesculus chinensis* | marronnier de Chine | croissance lente, fleurs à mi-été ; **dans le jeu** (`aesculus_chinensis`, 2026-12-20) |
| *Acer macrophyllum* | érable macrophylle | très grandes feuilles lobées ; **dans le jeu** (`acer_macrophyllum`, 2026-12-20) |
| *Acer platanoides* | érable plane | cultivar pourpre ‘Crimson King’ ; **dans le jeu** (`acer_platanoides`, 2026-12-20) |
| *Populus maximowiczii* | peuplier de Maximowicz | port conique, croissance rapide ; **dans le jeu** (`populus_maximowiczii`, 2026-12-20) |
| *Populus alba* | peuplier blanc | feuilles blanches dessous ; **dans le jeu** (`populus_alba`, 2026-12-20) |
| *Populus* × *canescens* | peuplier grisard | hybride, port subconique ; **dans le jeu** (`populus_canescens`, 2026-12-20) |
| *Populus* × *canadensis* | peuplier du Canada | hybride ; cultivar ‘Robusta’ ; **dans le jeu** (`populus_canadensis`, 2026-12-20) |
| *Prunus serotina* | cerisier noir | grappes blanches parfumées, fruits noirs ; **dans le jeu** (`prunus_serotina`, 2026-12-20) |
| *Liriodendron tulipifera* | tulipier de Virginie | fleurs en tulipe à mi-été ; **dans le jeu** (`liriodendron_tulipifera`, 2026-12-20) |
| *Brachychiton acerifolius* | arbre-flamme | non rustique (minimum 7-10 °C) : hors du climat du jeu ; **écartée** (2026-12-20, gèlerait chaque hiver ; fichier d'informations et recherche avancée gardés pour une future serre) |

## Arbres de grande taille, intérêt estival, *Larousse*, pages suivant la p. 61 (2026-12-20)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Alnus cordata* | aulne à feuilles en cœur | conique, croissance rapide, sol humide ; **dans le jeu** (`alnus_cordata`, 2026-12-20) |
| *Alnus incana* | aulne blanc | régions froides et humides, sols pauvres ; **dans le jeu** (`alnus_incana`, 2026-12-20) |
| *Quercus canariensis* | chêne zéen | feuilles semi-caduques gardées jusqu'à la fin de l'hiver ; **dans le jeu** (`quercus_canariensis`, 2026-12-20) |
| *Quercus macranthera* | chêne macranthera | très branchu, feuilles profondément lobées ; **dans le jeu** (`quercus_macranthera`, 2026-12-22) |
| *Populus nigra* | peuplier noir | cultivar ‘Italica’, le peuplier d'Italie en colonne ; **dans le jeu** (`populus_nigra`, espèce sauvage au houppier large, 2026-12-20) |
| *Acer cappadocicum* | érable de Cappadoce | sous-espèce *lobelii*, silhouette étroite ; **dans le jeu** (`acer_cappadocicum`, type au houppier large, 2026-12-20) |

## Arbres de grande taille, intérêt estival, *Larousse*, p. 62-63 (2026-12-20)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Tilia oliveri* | tilleul d'Oliver | feuilles en cœur blanc argenté dessous, fleurs parfumées en été ; **dans le jeu** (`tilia_oliveri`, 2026-12-22) |
| *Juglans nigra* | noyer noir | croissance rapide, nombreuses folioles, noix comestibles ; AGM ; **dans le jeu** (`juglans_nigra`, 2026-12-22) |
| *Quercus muehlenbergii* | chêne de Muhlenberg | cime arrondie, feuilles fortement dentées ; **dans le jeu** (`quercus_muehlenbergii`, 2026-12-22) |
| *Celtis australis* | micocoulier de Provence | feuilles dentées, petits fruits noir-pourpre ; **dans le jeu** (`celtis_australis`, 2026-12-22) |
| *Platanus* × *hispanica* | platane commun | hybride, écorce en plaques, fruits sphériques pendants ; toxique, AGM ; **dans le jeu** (`platanus_hispanica`, 2026-12-22) |
| *Nothofagus alpina* | hêtre austral raulí | conique, croissance rapide, couleurs d'automne ; le « × » du livre est une erreur (espèce, pas hybride : RHS, POWO) ; **dans le jeu** (`nothofagus_alpina`, 2026-12-22) |

## Arbres de grande taille, intérêt estival, *Larousse*, p. 64-65 (2026-12-21)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Sassafras albidum* | sassafras | feuilles aromatiques de formes variées (ovales à lobées), jaunes ou rouges en automne ; sol acide ; **dans le jeu** (`sassafras_albidum`, 2026-12-21) |
| *Nothofagus obliqua* | hêtre austral roble | élégant, croissance rapide, branches arquées, orange et rouge en automne ; sol humide ; **dans le jeu** (`nothofagus_obliqua`, 2026-12-21) |
| *Firmiana simplex* | parasol chinois | grandes feuilles lobées, fleurs jaune citron, fruits papyracés en forme de feuille ; minimum 2 °C selon le livre ; **dans le jeu** (`firmiana_simplex`, 2026-12-21) |
| *Quercus castaneifolia* | chêne à feuilles de châtaignier | feuilles fortement dentées, luisantes, grises dessous ; **dans le jeu** (`quercus_castaneifolia`, 2026-12-21) |
| *Juglans ailantifolia* | noyer du Japon | fiche de la variété *cordiformis* ; longs chatons mâles vert-jaune en début d'été ; **dans le jeu** (`juglans_ailantifolia`, 2026-12-21) |
| *Quercus nigra* | chêne d'eau (« chêne nigra » dans le livre) | feuillage vert vif gardé jusqu'au cœur de l'hiver ; **dans le jeu** (`quercus_nigra`, 2026-12-21) |
| *Tilia tomentosa* | tilleul argenté | fiche du cultivar ‘Petiolaris’ (espèce non écrite dans le livre) : branches pendantes, feuilles argentées dessous, fleurs très parfumées ; toxique, AGM ; **dans le jeu** (`tilia_tomentosa`, 2026-12-21) |
| *Quercus frainetto* | chêne de Hongrie | croissance rapide, large cime en dôme, grandes feuilles profondément lobées ; **dans le jeu** (`quercus_frainetto`, 2026-12-21) |
| *Quercus palustris* | chêne des marais | branches minces pendantes au bout, écarlate en automne ; AGM ; **dans le jeu** (`quercus_palustris`, 2026-12-21) |
| *Carya ovata* | caryer ovale (« noyer blanc d'Amérique » dans le livre) | écorce grise en plaques, 5 folioles étroites, jaune d'or en automne ; AGM ; **dans le jeu** (`carya_ovata`, 2026-12-21) |
| *Quercus rubra* | chêne rouge d'Amérique | croissance rapide, grandes feuilles lobées rouge brunâtre en automne ; AGM ; **dans le jeu** (`quercus_rubra`, 2026-12-21) |
| *Quercus laurifolia* | chêne laurier (« chêne laurifolia » dans le livre) | feuilles étroites lustrées gardées tard dans l'année ; **dans le jeu** (`quercus_laurifolia`, 2026-12-21) |
| *Pterocarya* × *rehderiana* | ptérocaryer de Rehder | hybride, croissance très rapide, longs chatons de fruits ailés ; sol humide ; **dans le jeu** (`pterocarya_rehderiana`, 2026-12-21) |

## Arbres de grande taille, intérêt automnal, *Larousse*, p. 66-67 (2026-12-22)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Ceiba speciosa* | faux kapokier (Promesse de fleurs ; « *Chorisia speciosa* » dans le livre) | tronc et branches hérissés d'épines coniques, fleurs roses à rouge bourgogne à la chute des feuilles ; minimum 15 °C selon le livre (p. 66), environ −5 °C pour un adulte selon les autres sources (serre chauffée) ; **dans le jeu** (`ceiba_speciosa`, 2026-12-22) |
| *Liquidambar styraciflua* | copalme d'Amérique | rameaux à crêtes de liège, feuilles lobées pourpres, rouges ou orange vif en automne ; sol humide ; **dans le jeu** (`liquidambar_styraciflua`, 2026-12-22) |
| *Quercus ellipsoidalis* | chêne ellipsoïdal (« chêne ellipsoïdalis » dans le livre) | feuilles brillantes profondément lobées, rouge pourpre sombre en automne ; **dans le jeu** (`quercus_ellipsoidalis`, 2026-12-22) |
| *Acer rubrum* | érable rouge (« plaine rouge » dans le livre) | rouge vif en automne, plus beau en sol acide ou neutre ; minuscules fleurs rouges sur bois nu au printemps ; cultivars ‘Scanlon’ et ‘Schlesingeri’ dans les variétés réelles ; **dans le jeu** (`acer_rubrum`, 2026-12-22) |
| *Quercus coccinea* | chêne écarlate | lobes très découpés en pointes fines, rouge vif en automne pendant plusieurs semaines ; **dans le jeu** (`quercus_coccinea`, 2026-12-22) |
| *Cercidiphyllum japonicum* | arbre au caramel (OEPP) | feuilles bronze, puis vertes, jaunes puis pourpres en automne ; feuilles tombées à odeur de sucre brûlé ; sol humide, AGM ; **dans le jeu** (`cercidiphyllum_japonicum`, 2026-12-22) |
| *Spathodea campanulata* | tulipier du Gabon (EPPO, GISD, PIER) | persistant, 9 à 19 folioles, fleurs en tulipe écarlates ou rouge orangé par vagues ; minimum 16-18 °C selon le livre, jamais de gel selon les autres sources (serre chauffée) ; **dans le jeu** (`spathodea_campanulata`, 2026-12-22) |
| *Quercus phellos* | chêne saule | feuilles étroites comme celles des saules, jaunes puis brunes en automne ; AGM ; **dans le jeu** (`quercus_phellos`, 2026-12-22) |
| *Zelkova serrata* | zelkova du Japon (OEPP) | feuilles fortement dentées à pointe fine, jaunes ou orange en automne ; AGM (p. 67) ; **dans le jeu** (`zelkova_serrata`, 2026-12-22) |
| *Nyssa sylvatica* | tupélo | port en cône large, jaune, orange et rouge vifs en automne ; sol humide, AGM ; **dans le jeu** (`nyssa_sylvatica`, 2026-12-22) |
| *Quercus alba* | chêne blanc d'Amérique | feuilles profondément lobées, pourpre rougeâtre en automne ; **dans le jeu** (`quercus_alba`, 2026-12-22) |
| *Styphnolobium japonicum* | sophora du Japon, arbre des pagodes (« *Sophora japonica* » dans le livre) | fiche du cultivar ‘Violacea’ : panicules de fleurs blanches lavées de lilas en fin d'été ; croissance rapide ; **dans le jeu** (`styphnolobium_japonicum`, 2026-12-22) |

## Arbres de grande taille, intérêt hivernal / toute l'année, *Larousse*, p. 68-69 [page à vérifier] (2026-12-22)

Couleur « vert » à partir de la colonne de *Ficus benghalensis* ; le haut des deux premières colonnes (*E. dalrympleana*, *B. papyrifera*, *B. ermanii*, *E. gunnii*, *F. elastica* ‘Doescheri’) n'est pas visible, leur couleur reste à lire [à vérifier]. Le numéro de page n'est pas visible non plus : déduit de la section précédente (p. 66-67), huit fiches sur la page de gauche (p. 68), huit sur celle de droite (p. 69).

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Eucalyptus dalrympleana* | (aucun dans le livre, à sourcer) | persistant, écorce blanc crème puis gris rosé qui pèle, feuilles longues et pendantes ; deux flocons, AGM |
| *Betula ermanii* | bouleau d'Erman (à sourcer ; « bouleau ermanii » dans le livre) | écorce blanc rosé qui pèle, à larges lenticelles ; belle couleur d'automne |
| *Ficus benghalensis* | figuier des banians (« figuier des Banyans » dans le livre) | persistant, racines adventives qui deviennent des troncs (un seul tronc simulé : pas représentable fidèlement) ; toxique ; minimum 15-18 °C selon le livre |
| *Eucalyptus coccifera* | (aucun dans le livre, à sourcer) | persistant, écorce gris-bleu et blanche qui pèle, feuilles aromatiques gris bleuté ; deux flocons, AGM |
| *Eucalyptus gunnii* | gommier cidre (à sourcer) | conique, persistant, feuilles jeunes bleu argenté et adultes bleu-vert ; deux flocons, AGM |
| *Betula papyrifera* | bouleau à canots | écorce blanche luisante qui s'exfolie, chatons jaunâtres, jaune clair en automne |
| *Ficus elastica* | caoutchouc | fiche du cultivar ‘Doescheri’ : feuilles persistantes coriaces panachées ; toxique, AGM ; minimum 10 °C selon le livre |
| *Archontophoenix alexandrae* | palmier d'Alexandra (à sourcer) | palmier aux palmes en plumes arquées ; hors du modèle d'arbre ramifié ; minimum 15 °C selon le livre |
| *Quercus* × *turneri* | chêne × turneri (nom du livre) | hybride (parents à sourcer), semi-persistant, feuilles lobées coriaces tombées juste avant les nouvelles |
| *Nothofagus dombeyi* | hêtre austral coigüe (à sourcer) | persistant, conique, pousses retombantes, feuilles fortement dentées ; sol humide, deux flocons |
| *Quercus suber* | chêne-liège | persistant, écorce épaisse de liège, feuilles grisâtres dessous ; deux flocons |
| *Washingtonia robusta* | palmier du Mexique (à sourcer) | palmier à croissance rapide, palmes en éventail, drupes noires ; hors du modèle d'arbre ramifié ; minimum 10 °C selon le livre |
| *Macadamia integrifolia* | noyer du Queensland | persistant, noix brunes comestibles, feuilles en verticilles ; sol humide ; minimum 10-13 °C selon le livre |
| *Syagrus romanzoffiana* | palmier de la reine (à sourcer ; « cocos » dans le livre) | palmier aux palmes en plume, gros amas de fleurs jaunes ; hors du modèle d'arbre ramifié ; minimum 18 °C selon le livre |
| *Quercus* × *hispanica* | chêne × hispanica (calqué sur le latin, à sourcer) | fiche du cultivar ‘Lucombeana’ : hybride (parents à sourcer), semi-persistant, feuilles dentées grises dessous ; AGM |

## Variétés réelles d'espèces déjà dans le jeu

Elles serviront de repères aux variétés que le joueur ou la joueuse obtient (« votre création existe déjà »), quand le jeu aura un herbier des variétés réelles.

| Variété | Espèce du jeu | Ce qui change |
|---|---|---|
| *Fagus sylvatica* f. *atropunicea*, hêtre pourpre | `fagus_sylvatica` | feuilles pourpres |
| *Castanea sativa* ‘Albomarginata’ | `castanea_sativa` | feuilles bordées de blanc |
| *Carpinus betulus* ‘Fastigiata’ | `carpinus_betulus` | port en flamme (p. 58) |
| *Malus* ‘Katherine’ | `malus_domestica` (genre) | fleurs doubles, petits fruits jaunes lavés de rouge (p. 59) |
| *Fagus sylvatica* f. *pendula*, hêtre pleureur | `fagus_sylvatica` | port pleureur (trait « port pleureur » du jeu), feuilles jaunes et brun orangé en automne |
| *Quercus robur* f. *fastigiata*, chêne pyramidal | `quercus_robur` | port dressé en colonne, dense (trait « port colonnaire » du jeu) |
| *Populus* × *canadensis* ‘Serotina de Selys’ | `populus_canadensis` | port érigé, croissance rapide, feuilles vert pâle puis vert-gris, chatons rouges |
| *Populus nigra* ‘Italica’, peuplier d'Italie | `populus_nigra` | port colonnaire (trait « port colonnaire » du jeu) : colonne étroite, branches dressées ; clone mâle (chatons rouges), croissance très rapide, perd ses branches dès 40-50 ans |
| *Acer cappadocicum* subsp. *lobelii*, érable de Lobel | `acer_cappadocicum` | port colonnaire (trait « port colonnaire » du jeu) : silhouette étroite, la plupart des arbres cultivés fastigiés, houppier de 4-8 m ; feuilles à 5 lobes ; endémique du sud de l'Italie, souvent traité comme espèce (*Acer lobelii*) |
| *Juglans regia* (fiche du Larousse) | `juglans_regia` | jeunes feuilles aromatiques pourpre bronzé, noix comestibles |
| *Quercus petraea* ‘Columna’ | `quercus_petraea` | port colonnaire (trait « port colonnaire » du jeu) : dressé et étroit ; feuilles lobées à bord ondulé, coriaces, d'abord teintées de bronze puis vert sombre (p. 64-65) |
| *Populus alba* ‘Raket’ | `populus_alba` | port colonnaire (trait « port colonnaire » du jeu) : dressé et étroit ; feuilles souvent lobées, vert sombre, blanches dessous, jaunes en automne ; sol humide (p. 64-65) |
| *Liriodendron tulipifera* ‘Aureomarginatum’ | `liriodendron_tulipifera` | feuilles vert foncé bordées de jaune ; fleurs en coupe blanc verdâtre teinté d'orange en été ; sol acide, AGM (p. 64-65) |
| *Fagus sylvatica* (fiche du Larousse, p. 64-65) | `fagus_sylvatica` | port étalé ; jeunes feuilles vert pâle, puis vert moyen à sombre, jaune profond et brun orangé en automne quand les faînes tombent ; AGM |
| *Acer pseudoplatanus* f. *erythrocarpum* | `acer_pseudoplatanus` | vigoureux, port étalé ; ailes des jeunes fruits rouge vif en automne (p. 66-67) |
| *Acer platanoides* ‘Palmatifidum’ | `acer_platanoides` | vigoureux, port étalé ; feuilles vert pâle très découpées en lobes étroits, jaunes ou orange en automne ; petites fleurs jaunes à mi-printemps (p. 66-67) |
| *Prunus avium* (fiche du Larousse, p. 67) | `prunus_avium` | port étalé, écorce rayée de bandes rouges ; fleurs blanches au printemps, fruits rouge foncé, feuilles vert foncé qui rougissent en automne ; toxique, AGM |
| *Acer rubrum* ‘Scanlon’ | `acer_rubrum` | port dressé, étroit ; rouge éclatant en automne, surtout en sol acide ou neutre ; fleurs rouges en bouquets sur bois nu au printemps (p. 66-67) |
| *Acer rubrum* ‘Schlesingeri’ | `acer_rubrum` | cime arrondie ; rouge foncé dès le début de l'automne (p. 66-67) |
| *Styphnolobium japonicum* ‘Violacea’ (« *Sophora japonica* ‘Violacea’ » dans le livre) | `styphnolobium_japonicum` | fleurs blanches lavées de lilas, de la fin de l'été au début de l'automne (p. 66-67) |
| *Betula pendula* ‘Tristis’ (« bouleau lacinié pleureur » dans le livre) | `betula_pendula` | port pleureur (trait « port pleureur » du jeu) : arbre frêle, branchettes pendantes, écorce blanche ; feuilles ovales crantées (pas laciniées sur la fiche malgré le nom), dorées en automne ; AGM (p. 69 [page à vérifier]) |
| *Ficus elastica* ‘Doescheri’ (« caoutchouc ‘Doescheri’ » dans le livre) | `ficus_elastica` (candidate) | feuilles vert foncé panachées de vert-gris, de jaune et de blanc ; minimum 10 °C (p. 68 [page à vérifier]) |
| *Quercus* × *hispanica* ‘Lucombeana’ (« chêne ‘Lucombeana’ » dans le livre) | `quercus_hispanica` (candidate) | semi-persistant, port étalé, feuilles dentées brillantes, vert sombre dessus et grises dessous ; AGM (p. 69 [page à vérifier]) |
