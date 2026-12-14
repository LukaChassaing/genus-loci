# Stratégie de test : tenir à 5000 plantes

Mesures du 2026-12-14, sur la machine de développement (4 cœurs), avec 83 fichiers d'espèces.

## Ce que coûtent les tests aujourd'hui

| Étape | Durée | Ce qui la fait grandir |
|---|---|---|
| Recompiler les tests du moteur après la retouche d'**un** fichier d'espèce | ~200 s | tous les fichiers sont embarqués à la compilation (`build.rs`, `include_str!`) : une retouche recompile le cœur et relie 23 binaires de test |
| Tests du moteur, binaires déjà compilés | ~180 s | voir le détail ci-dessous |
| Auto-tests Godot (`DENDRO_SELFTEST=1`) | ~10 min | font pousser des arbres pendant des décennies, et chaque arbre du registre pendant 6 ans |

Détail des tests du moteur, lancés directement, sans le surcoût de cargo :

- `mechanics` : 106 s. Les 10 tests partagent un vieux chêne qu'il faut faire pousser pendant des siècles. Ce seul arbre prend environ 80 s, et n'importe lequel des 10 tests lancé seul coûte autant.
- `ageing` : 24 s. Chaque test mesure, sur 5 graines, l'âge de mort d'**une** espèce nommée.
- `tree_hashes` : 12 s pour 22 arbres poussés 100 ans, plus 4 s pour 27 roses et sauges. Les 49 empreintes de référence sont écrites en dur dans le code.
- Les 20 autres fichiers : moins de 30 s à eux tous.

## Ce qui se passerait avec 5000 plantes

On garde la façon de faire actuelle et on multiplie par 5000 / 83 ≈ 60 :

- **Données embarquées** : ~12 Ko par espèce, soit ~58 Mo de texte compilé dans chaque binaire de test et dans le jeu. Chaque retouche d'une seule plante recompilerait tout, en bien plus que 200 s.
- **Empreintes à 100 ans** : ~0,3 s par plante sur 4 cœurs, soit **~26 min** à chaque test. Et 5000 constantes hexadécimales à tenir à la main.
- **Tests de longévité** : une fonction Rust par espèce, donc 5000 fonctions, et du code propre à une espèce, ce que la règle du projet interdit déjà.
- **Godot** : la boucle de la section 11 fait pousser chaque arbre 6 ans dans le jeu. Elle grandit avec le nombre d'espèces et ne vérifie que ce que le moteur vérifie déjà.
- **Ce qui tient** : le test qui lit tous les fichiers et fait pousser chaque espèce quelques années (0,8 s pour 83 plantes, soit ~50 s pour 5000).

## Principe

**Un test lancé à chaque commit coûte soit un prix fixe, soit très peu par plante.** Tout ce qui coûte cher par plante part dans un passage complet, lancé à part.

**Chaque fait est vérifié une seule fois, au bon étage :**

1. **Moteur, chaque commit, toutes les plantes, à bas prix.** Pour chaque plante :
   - lecture et schéma du fichier ;
   - quelques années de croissance ;
   - maillages construits.
   Une boucle générique, sans aucun nom d'espèce dans le code.
2. **Moteur, chaque commit, un jeu fixe d'archétypes.** Le comportement du moteur se vérifie sur quelques plantes représentatives : un feuillu, un conifère, un fruitier, un arbuste, une herbacée, un légume, un petit fruit. La liste est dans un fichier de données, pas en dur dans le Rust.
3. **Moteur, passage complet, à la demande ou la nuit, toutes les plantes.** Ce passage couvre :
   - les empreintes à 100 ans ;
   - les âges de mort ;
   - le banc de validation `dendro-validate` (`--compare-with` donne déjà les verdicts qui ont changé).
   Les attentes par plante sont des **données sourcées** dans `data/validation/<espèce>.ron` : une bande, une source, une seule boucle pour toutes les plantes. Les empreintes de référence vont dans un fichier régénéré seulement par une commande explicite, qui liste les plantes changées.
4. **Godot : le jeu, pas le moteur.** Les auto-tests vérifient l'interface et la colle entre le jeu et le moteur. Ils s'appuient :
   - sur des états synthétiques, comme `Hud.vitality_text({...})` le fait déjà ;
   - sur de petites parties sauvegardées (`DENDRO_LOAD`), plutôt que de faire pousser des arbres pendant 100 à 300 ans.
   Aucun âge de mort ni aucune croissance d'espèce n'y est vérifié.

   Exemple de ce que cette séparation évite : le 2026-12-14, une règle de vigueur ajoutée au moteur a fait échouer trois auto-tests Godot :
   - l'âge de mort du prunier ;
   - un pommier cadré à 100 ans alors qu'il était déjà mort ;
   - un balancement périmé.

   Tous trois venaient du calage des espèces, pas de l'interface.

Une seule commande d'entrée : `scripts/test.sh rapide|commit|complet`, avec `nice` et `ionice` à l'intérieur.

## Garde-fous du déplacement

- **Aucune bande ne s'élargit en changeant de place.** Pour chaque attente déplacée vers les données, on tient un tableau avant / après : même minimum, même maximum, même source.
- **Chaque test sorti du passage de chaque commit est accepté explicitement par l'utilisateur** : c'est de la couverture en moins à chaque commit.
- **Chaque étape est mise à l'épreuve.** Après chaque étape, on casse une chose exprès, par exemple une plante sortie de sa bande, et on vérifie que le nouveau dispositif échoue.

## Ce qui est en place (2026-12-14)

### Espèces lues au lancement

Le moteur lit `data/species` au premier usage du registre (`Genome::species_dir`), au lieu de compiler les fichiers dans chaque binaire. Le dossier est choisi dans cet ordre :
1. `Genome::set_species_dir` ;
2. la variable `DENDRO_SPECIES_DIR` ;
3. par défaut, le dossier du dépôt.

Un jeu exporté lit le dossier `data/species` placé à côté de son exécutable (`docs/build.md`).

Seul le chêne reste embarqué : il fournit les blocs par défaut d'un génome qui ne les écrit pas.

- **Retoucher une plante** : la recompilation des tests passe de ~200 s à 0,05 s.
- **Retoucher le chêne** : elle recompile encore le moteur (durée non mesurée proprement).
- **Les plantes elles-mêmes ne changent pas** : les 49 empreintes déjà connues sont identiques bit à bit avant et après.

### Empreintes dans un fichier

Les valeurs de référence sont dans `crates/dendro-core/tests/golden/hashes_100y.tsv`, une ligne par plante. Elles couvrent maintenant 58 plantes au lieu de 49 ; seules les planches du potager restent hors du fichier. On les régénère avec `DENDRO_BLESS=1`, et la commande liste les plantes changées.

- **À chaque commit** : un archétype par catégorie du registre, à coût fixe.
- **Au passage complet** : toutes les plantes.

### Âges de mort

Les 8 tests d'âge de mort d'`ageing.rs` sont marqués `#[ignore]` et tournent au passage complet. Leurs bandes ne changent pas. Les tests de mécanisme restent à chaque commit :
- mort sur pied puis effondrement ;
- rejets de souche ;
- déterminisme ;
- scolytes.

### Mécanique

Les 10 tests de mécanique sur arbres simulés partagent un banc d'essai coûteux : chaque feuillu du registre, poussé 150 ans sur trois graines, soit ~104 s aujourd'hui. Ce coût grandit avec le nombre de plantes. Ces tests passent au passage complet, accepté le 2026-12-14.

Chaque commit garde :
- les cas analytiques (poutres, mât au vent, fréquence propre) ;
- un chêne de 30 ans, sur une graine, vérifié en cohérence seulement (`young_tree_snapshot_is_consistent`) : modèle construit, valeurs finies, calcul déterministe, arbre intact.

La mécanique de chaque commit passe de ~106 s à 0,35 s. Tous les tests du moteur de chaque commit, binaires compilés : **48 s**.

### Banc de validation

`dendro-validate --fail-on-worse` fait échouer la commande quand un verdict se dégrade par rapport au rapport publié (`docs/validation/report.tsv`). C'est le garde-fou du passage complet. Pour une nouvelle plante, les valeurs publiées s'écrivent dans `data/validation/<plante>.ron`, sans code par espèce.

### Godot

Les quatre boucles qui faisaient pousser chaque espèce prennent maintenant une plante par catégorie (la première du registre). Ce sont les arbres, les arbustes et herbacées, les légumes et les petits fruits.

La mort du tronc n'attend plus le déclin naturel d'un prunier, qui prend 25 à 50 ans de jeu. Un point d'entrée de test (`TreeSim.test_trunk_dies`) fait mourir le tronc au jour simulé suivant, par le chemin d'une mort naturelle. Le test vérifie la réaction du jeu : pause du défilement, textes, tronc sur pied puis effondré.

Les auto-tests passent en ~1 min. Il reste le cadrage des arbres de 200 et 300 ans, ~20 s : un coût fixe, qui ne grandit pas avec le nombre de plantes.

### Entrée unique

`scripts/test.sh rapide|commit|complet|mesures`. Les trois premiers tournent en basse priorité ; `mesures` lance les mesures de temps une à une, sans basse priorité.

### Mises à l'épreuve, toutes réussies

- **Poirier modifié de 0,01 sans recompiler** : le passage complet nomme le poirier, et lui seul.
- **Prunier poussé hors de sa durée de vie** : le test d'âge de mort échoue (médiane 24 ans, bande 30-50), et le banc signale `fr_wiki_longevity_franc: conforme → hors plage`.

## Reste à faire

- **Code propre à une espèce** dans `cherry.rs`, `pilots.rs` et `pruning.rs`. Ces tests sont à coût fixe, mais leurs bandes gagneraient à rejoindre `data/validation`. Une migration se fait bande par bande, avec un tableau avant / après : même minimum, même maximum, même source.
- **Lecture de toutes les plantes à chaque lancement.** À 5000 plantes, ce serait ~58 Mo de texte. Il faudra une lecture paresseuse, plante par plante, ou un index.
