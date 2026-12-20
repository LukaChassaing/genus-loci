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
| *Quercus macranthera* | chêne macranthera | très branchu, feuilles profondément lobées |
| *Populus nigra* | peuplier noir | cultivar ‘Italica’, le peuplier d'Italie en colonne ; **dans le jeu** (`populus_nigra`, espèce sauvage au houppier large, 2026-12-20) |
| *Acer cappadocicum* | érable de Cappadoce | sous-espèce *lobelii*, silhouette étroite ; **dans le jeu** (`acer_cappadocicum`, type au houppier large, 2026-12-20) |

## Arbres de grande taille, intérêt estival, *Larousse*, p. 62-63 (2026-12-20)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Tilia oliveri* | tilleul d'Oliver | feuilles en cœur blanc argenté dessous, fleurs parfumées en été |
| *Juglans nigra* | noyer noir | croissance rapide, nombreuses folioles, noix comestibles ; AGM |
| *Quercus muehlenbergii* | chêne de Muhlenberg | cime arrondie, feuilles fortement dentées |
| *Celtis australis* | micocoulier de Provence | feuilles dentées, petits fruits noir-pourpre |
| *Platanus* × *hispanica* | platane commun | hybride, écorce en plaques, fruits sphériques pendants ; toxique, AGM |
| *Nothofagus alpina* | hêtre austral raulí | conique, croissance rapide, couleurs d'automne ; le « × » du livre est une erreur (espèce, pas hybride : RHS, POWO) |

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
