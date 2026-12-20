# Plantes candidates

Plantes relevées dans les livres du propriétaire, qui n'ont pas encore de génome dans `data/species`. Chacune a son fichier d'informations dans `docs/species/candidats/<id>.md`, avec deux états en tête : `recherche_avancee` et `implementation`. Elle devient une espèce du jeu en trois temps :
1. Les faits du livre, transposés des photos.
2. La recherche avancée : faits chiffrés sourcés et photos libres trouvés sur le web, puis l'état passe à « faite ».
3. L'implémentation selon `ADDING_A_SPECIES.md` : un fichier de génome et un fichier de références, puis l'état passe à « faite » avec le commit.

Les faits du livre et leur page sont aussi dans `docs/sources.md`.

## Arbres de grande taille, *Larousse des plantes & fleurs de jardin*, p. 60-61 (2026-12-20)

| Plante | Nom français | Ce qui la distingue |
|---|---|---|
| *Aesculus hippocastanum* | marronnier d'Inde | panicules blanches au printemps, fruits épineux |
| *Aesculus* × *carnea* | marronnier à fleurs rouges | hybride ; cultivar ‘Briotii’ |
| *Aesculus chinensis* | marronnier de Chine | croissance lente, fleurs à mi-été |
| *Acer macrophyllum* | érable macrophylle | très grandes feuilles lobées |
| *Acer platanoides* | érable plane | cultivar pourpre ‘Crimson King’ |
| *Populus maximowiczii* | peuplier de Maximowicz | port conique, croissance rapide |
| *Populus alba* | peuplier blanc | feuilles blanches dessous |
| *Populus* × *canescens* | peuplier grisard | hybride, port subconique |
| *Populus* × *canadensis* | peuplier du Canada | hybride ; cultivar ‘Robusta’ |
| *Prunus serotina* | cerisier noir | grappes blanches parfumées, fruits noirs |
| *Liriodendron tulipifera* | tulipier de Virginie | fleurs en tulipe à mi-été |
| *Brachychiton acerifolius* | arbre-flamme | non rustique (minimum 7-10 °C) : hors du climat du jeu |

## Variétés réelles d'espèces déjà dans le jeu

Elles serviront de repères aux variétés que le joueur ou la joueuse obtient (« votre création existe déjà »), quand le jeu aura un herbier des variétés réelles.

| Variété | Espèce du jeu | Ce qui change |
|---|---|---|
| *Fagus sylvatica* f. *atropunicea*, hêtre pourpre | `fagus_sylvatica` | feuilles pourpres |
| *Castanea sativa* ‘Albomarginata’ | `castanea_sativa` | feuilles bordées de blanc |
| *Carpinus betulus* ‘Fastigiata’ | `carpinus_betulus` | port en flamme (p. 58) |
| *Malus* ‘Katherine’ | `malus_domestica` (genre) | fleurs doubles, petits fruits jaunes lavés de rouge (p. 59) |
