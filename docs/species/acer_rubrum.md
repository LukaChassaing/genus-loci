# Acer rubrum (érable rouge) — fiche de traits

Jeu de référence : `data/validation/acer_rubrum.ron` (194 entrées, dont 6 entrées d'absence). Génome : `data/species/acer_rubrum.ron` (parti de `acer_platanoides.ron` : même genre, fleurs sur bois nu avant les feuilles, jeunesse rapide, vie de 150 à 200 ans). Faits détaillés, sources et photos libres : `docs/species/candidats/acer_rubrum.md`.

Un des arbres les plus répandus de l'est de l'Amérique du Nord, de Terre-Neuve et du Manitoba à la Floride et au Texas, du niveau de la mer à 900 m (1 800 m dans le sud des Appalaches), des crêtes sèches aux marais. Cultivé depuis 1656, très planté en ville. Les données viennent surtout du *Silvics of North America*, de la fiche FEIS, du *Woody Plant Seed Manual*, de Harvard Forest (phénologie) et de Trees and Shrubs Online. Le génome est l'espèce sauvage ; les cultivars ‘Scanlon’ (colonnaire) et ‘Schlesingeri’ (couleur d'automne précoce) du Larousse sont notés dans `data/taxonomy.ron`.

## Port et architecture
- Houppier ovale à pyramidal, cime arrondie, branches ascendantes (NC State) ; sphérique à conique, dense (Van den Berk) ; cime ronde (Larousse). Croissance rapide dans la jeunesse, qui ralentit après le stade perche ; maturité à 70-80 ans (Silvics).
- Feuilles et rameaux opposés : le moteur les approche par une divergence de 90°, comme les autres érables du jeu.
- Le moteur garde une tige dominante jusqu'à 10 ans (0,74), puis 0,50 à partir de 30 ans ; largeur / hauteur 0,40 à 20 ans, 0,67 à 60 ans, 0,69 à 90 ans.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | arbre adulte moyen 18-27 m ; 9-28 m ; ~30 m ; 28 m à maturité ; 15-20 (25) m en culture ; 12-21 m et 12-18 m en culture ; plus de 15 m (classe « grande taille ») | Silvics, FEIS, TSO, Woody Plant Seed Manual, Van den Berk, NC State, Morton, Larousse (calibré : 21,2 m à 90 ans, 23,4 m au plus) |
| records | 38,1 m (Armada, Michigan, 4,95 m de tour) ; 53,7 m et 1,8 m (St Clair, disparu, seconde main) ; 27 m au Royaume-Uni ; 30-32 m en Belgique | Silvics, TSO |
| croissance | semis jusqu'à 0,6 m par an, rejets 0,9 m ou plus la première année ; dominants de forêt 5,7 cm de DBH en 10 ans ; 7,5-9 cm en 10 ans dans les bas-fonds du sud | Silvics (mesuré : pousse plafonnée à 0,6 m ; 10,2 m à 20 ans) |
| diamètre | arbre adulte moyen 46-76 cm ; jusqu'à 1,6 m ; 0,6-1 m | Silvics, FEIS, Wood Database (calibré : 52,1 cm à 90 ans, 73 cm au plus) |
| houppier | 10-14 m ; 9-15 m ; 11-14 m ; plus de 8 m (culture, sans âge) | Van den Berk, NC State, Morton, RHS (calibré : 14,6 m à 90 ans) |
| longévité | vit rarement plus de 150 ans ; arbre interdaté de 300 ans (Catskills) | Silvics, Eastern OLDLIST (calibré : morts du tronc à 123-282 ans, médiane 150) |
| première floraison | 4 ans ; 4 à 10 ans | Silvics, FEIS, Woody Plant Seed Manual, TSO (mesuré : 4 ans) |
| floraison | plusieurs semaines avant les feuilles ; de janvier (Texas, Carolines) à mai (Nouvelle-Écosse) ; fleurs ouvertes au jour 107 ± 8 à Harvard Forest, 20 jours avant le débourrement du chêne rouge ; en fleurs le 5 mai au Devon | Silvics, FEIS, Harvard Forest, TSO (calibré en relatif au chêne rouge du jeu : jour 91,6) |
| débourrement | jour 127 ± 5 à Harvard Forest, 1 jour avant le chêne rouge | Harvard Forest (calibré : jour 111,3, chêne rouge du jeu 112,2) |
| chute des feuilles | 50 % colorées au jour 272, 50 % tombées au jour 282 à Harvard Forest, 19 et 22 jours avant le chêne rouge | Harvard Forest (calibré : fin de coloration au jour 288, chêne rouge 310) |
| fruits | double samare de 1,2-3 cm, rouge, rose ou jaune, brun clair à maturité ; mûre d'avril à juin avant la fin du développement des feuilles ; mi-mai à début juin au Massachusetts ; dispersée en 1 à 2 semaines | Silvics, FEIS, Woody Plant Seed Manual, TSO, NC State (calibré : mûre au jour 135 ; `fruit_persistence_days` 14) |
| graines | 50 520 graines nettoyées par kg (28 070-84 420) ; récolte presque chaque année, bonne une année sur deux ; un arbre de 30 cm porte près d'un million de graines | Woody Plant Seed Manual, Silvics, FEIS (mesuré : 0,0198 g, récolte pleine tous les 2 ans) |
| feuille | largement pentagonale, 3 à 5 lobes, 5-18 cm, dentée, dessous pâle ; pétiole 5-10 cm ; vert foncé au dessous blanchâtre | TSO, NC State, RHS (mesuré : 10 × 10,5 cm, 3 lobes) |
| couleur d'automne | rouge vif, la plus belle en sol acide ou neutre ; parfois jaune ou orange ; les arbres du nord les plus rouges | Larousse, Silvics, RHS, TSO, Van den Berk (pigments à l'œil) |
| bois | diffus-poreux ; densité basale 0,49 ; bois vert MOR 53 MPa, MOE 9,6 GPa ; non durable à périssable | Wood Handbook, Wood Database (mesuré ; densité verte : proxy de l'érable argenté) |
| racines | horizontales dans les 25 cm supérieurs, pivot qui tourne à 2-5 cm, racines ligneuses jusqu'à 25 m ; tapis de racines de surface ; « forte racine principale » (divergent) | Silvics, NC State, Van den Berk (mesuré : 0,25 m ; profondeur maximale estimée 1,5 m) |
| mycorhize | type non précisé (plants mycorhizés mieux venants) | Silvics (estimé : arbusculaire) |
| tolérances | ombre 3,44/5, semis plus tolérants ; sécheresse 1,84/5 ; engorgement 3,08/5, semis indemnes après 60 jours d'inondation | Niinemets & Valladares 2006, Silvics, FEIS |
| rusticité | −15 °C (trois flocons) ; H6 (−20 à −15 °C) ; zone 4 ; limite nord sur l'isotherme de −40 °C | Larousse p. 8, RHS, Van den Berk, Silvics (non modélisé) |
| rejets | souches qui rejettent vigoureusement 2 à 6 semaines après la coupe, cépées ; rejets surtout au collet | Silvics, FEIS (estimé : `stump_sprouting` 0,95) |

## Particularités
- **Floraison très précoce** : à Rennes la pleine floraison simulée tombe fin mars (jour 92), trois semaines avant les feuilles ; trois années sur 35 perdent plus de la moitié des fleurs au gel (seuil estimé, aucun publié).
- **Samares de printemps** : le moteur sait faire mûrir le fruit peu après la floraison (`fruit_ripening_days` 35) ; samares mûres mi-mai et tombées en deux semaines, comme dans l'aire d'origine.
- **Sexes** : espèce polygamo-dioïque (arbres tout mâles sans graines) ; chaque arbre simulé fructifie.
- **Seconde pousse après sécheresse** (Silvics) et **cépées** de rejets : non simulées.
- **Couleur d'automne selon le sol** (meilleure en sol acide, nulle sur calcaire selon Van den Berk) : non simulée.
- Aucune capture Godot faite pour cette espèce.

## Non trouvé
Date européenne de débourrement et de chute en jour de l'année ; seuil de gel des jeunes feuilles et des fleurs ; masse surfacique foliaire ; profondeur racinaire maximale ; courbe hauteur-âge et largeur de houppier d'arbres isolés datés ; humidité du bois vert de l'espèce ; type de mycorhize vérifié pour l'espèce.
