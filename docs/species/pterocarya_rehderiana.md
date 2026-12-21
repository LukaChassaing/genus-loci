# Pterocarya × rehderiana (ptérocaryer de Rehder) — fiche de traits

Jeu de référence : `data/validation/pterocarya_rehderiana.ron` (112 entrées, dont 8 entrées d'absence). Génome : `data/species/pterocarya_rehderiana.ron` (parti de `juglans_ailantifolia.ron`, même famille, les Juglandacées : feuille composée dessinée comme une seule lame, mycorhize arbusculaire). Faits détaillés, sources et photos libres : `docs/species/candidats/pterocarya_rehderiana.md`.

Hybride né en culture de *Pterocarya stenoptera* (ptérocaryer de Chine, mère : graines de l'arboretum de Segrez reçues à l'Arnold Arboretum de Boston en 1879 et 1880) et de *P. fraxinifolia* (ptérocaryer du Caucase, pollen d'un arbre voisin) (Rubinstein & Dosmann 2020, Bean). D'autres hybrides, de mère inverse, sont nés spontanément à Borde Hill (Sussex) dans les années 1920. Les deux parents vivent loin l'un de l'autre : l'hybride n'existe pas à l'état sauvage, toutes les mesures viennent d'arbres de parcs et d'arboretums. Arbre étalé à croissance très rapide, souvent à plusieurs tiges, qui drageonne au point de former un bosquet autour d'un seul pied ; longues grappes pendantes de noix ailées vertes en été. Les deux parents sont notés dans `data/taxonomy.ron` (`hybrides`), avec le genre *Pterocarya*, nouveau dans le jeu.

## Port et architecture
- Port étalé (Larousse), couronne largement ovoïde (RHS) ; souvent deux tiges maîtresses ou plus (Arnold Arboretum, Doorn).
- Le moteur garde une tige dominante dans la jeunesse (dominance apicale 0,66 jusqu'à 10 ans), puis la laisse se diviser (0,42 à 30 ans) ; charpentières basses à 72°, hautes à 48°. Largeur / hauteur 0,31 à 20 ans, 0,79 à 60 ans, 0,91 à 90 ans (graine 1, `species_probe`). Un seul tronc est simulé.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur, arbres datés | 15,8 m 17 ans après la plantation, 22,9 m après 31 ans (Kew) ; 21,9 m après 64 ans, 22,6 m après 73 ans (Kew) ; 25,9 m après 53 ans (Birr) ; ~12 m vers 31 ans à Boston | Bean (calibré : 16,1 m à 17 ans, 20,2 m à 31 ans, 23,3 m à 64 ans, 24,0 m à 73 ans, 22,2 m à 53 ans) |
| hauteur, autres arbres | 18-26 m (Bean, âges inconnus) ; 27 m à Cardiff (champion britannique) ; presque 25 m à l'Arnold ; 32 m estimés à Barcelone ; plus de 125 pieds (38 m) dans Arnoldia (divergence) ; plus de 15 m (classe « grande taille ») | Bean, Trees and Shrubs Online, Novon, Arnoldia, Larousse (26 m à 90 ans, âge adulte du banc ; 31,7 m au plus en 200 ans) |
| diamètre | ~56 cm 17 ans après la plantation, ~80 cm après 31 ans, ~92 cm après 64 ans, ~104 cm après 73 ans (Kew) ; ~107 cm après 53 ans (Birr) ; 103 cm par tige (Arnold, ~140 ans) ; 216 cm à Cardiff | Bean (circonférences converties par nous), Novon, Trees and Shrubs Online (216 cm lus comme un diamètre, par inférence) (calibré : 91 cm à 64 ans, 104 cm à 73 ans ; 210 cm au plus en 200 ans) |
| croissance | très rapide ; plus vigoureux que ses deux parents | Larousse, Trees and Shrubs Online, Novon, Bean (pousse maximale 1,3 m, calibrée) |
| houppier | port étalé ; plus de 8 m de large en 20-50 ans ; parent *P. stenoptera* : 14-20 m et 12-21 m de large | Larousse, RHS, Ebben, NC State (24,5 m à 90 ans : plus large que le parent, arbre plus grand) |
| drageons | drageonne vigoureusement ; l'arbre d'origine formait un bosquet dès 1910 ; drageons coupés chaque année à Cardiff ; parents grands drageonneurs | Trees and Shrubs Online, Bean (mesuré, qualitatif : `root_suckering` 0,85 ; drageons du vivant du tronc non simulés) |
| longévité | non publiée ; arbres d'origine vivants à plus de 140 ans | Arnoldia, Novon (calibré : aucune mort du tronc en 200 ans, 5 graines) |
| feuille | composée pennée, rachis ailé à ailes étroites, folioles plus grandes et plus pointues que chez *P. stenoptera*, grossièrement dentées ; aucune dimension publiée ; parents : jusqu'à 60 cm (*P. fraxinifolia*), 8-25 ou 15-38 cm (*P. stenoptera*) | Trees and Shrubs Online, Bean, Novon (estimé : une seule lame de 35 × 14 cm, entre les parents) |
| couleur d'automne | jaune | Larousse, RHS (calibré à l'œil) |
| floraison | chatons verts pollinisés par le vent ; parents en fleurs en mai en Europe de l'Ouest ; chatons mâles 7-15 cm et jusqu'à 8 cm | EUFORGEN, Trees and Shrubs Online, Ebben (calibré : pleine floraison au jour 136 ; carte de 10 cm) |
| fruits | longues grappes pendantes de noix ailées dès le milieu de l'été, parmi les plus belles du genre ; ailes de 20 mm ou moins ; parent *P. stenoptera* : mûrs d'août à septembre, grappes de 30-50 cm brunes à l'automne | Arnoldia, Trees and Shrubs Online, NC State (calibré : mûrs au jour 259 ; carte de samare de 20 cm, grappe pendante non dessinée) |
| lumière | plein soleil | Larousse, RHS, NC State (estimé : `shade` 0,3) |
| eau et sol | au mieux en sol humide près des rivières ; parent *P. stenoptera* : inondation courte supportée, une certaine sécheresse une fois installé | Larousse, Trees and Shrubs Online, Ebben, NC State (estimé : engorgement 0,75, sécheresse 0,3) |
| rusticité | −15 °C (trois flocons) ; zones USDA 6-8, RHS H6 ; plus rustique que ses deux parents à Boston | Larousse p. 8, Trees and Shrubs Online, RHS, Novon (endurcissement hivernal non modélisé) |
| vent | situation abritée ; parent peu tolérant au vent ; une tige cassée par une tempête en 2020 à l'Arnold | RHS, Ebben, Arnoldia (estimé : ancrage 150 N·m/kg, racines de surface) |
| bois | densité 0,4 pour le genre (4 échantillons) ; zone semi-poreuse à pores diffus ; bois faible (parent) | DELTA, EUFORGEN (densité reprise du genre ; module et bois vert estimés) |
| racines | parent *P. stenoptera* : système étendu et traçant, racines de surface | NC State (estimé : pivot faible, profondeur 2 m, étalement 2,2 fois le rayon du houppier) |

## Particularités
- **Drageons** : le trait marquant de l'arbre (un pied devient un bosquet) n'existe dans le moteur qu'après la mort du tronc ou une coupe en taillis : `root_suckering` 0,85 fait alors rejeter la souche ; aucun drageon ne sort du sol du vivant de l'arbre.
- **Jeune arbre trop mince** : les arbres de Kew grossissaient de plus de 3 cm de diamètre par an dans leur jeunesse (56 cm 17 ans après la plantation) ; l'arbre simulé n'en fait que 21 cm à 17 ans et 43 cm à 31 ans, puis rejoint les mesures de Kew vers 64-73 ans.
- **Feuille et fruits** : la feuille composée est dessinée comme une seule lame ; les grappes pendantes de noix ailées sont dessinées comme des samares, sans la grappe.
- **Plusieurs tiges** : les vieux arbres ont souvent deux tiges ou plus ; un seul tronc est simulé.

## Non trouvé
Dates de débourrement, de floraison et de chute des feuilles de l'hybride (celles des parents servent de repère) ; âge des premières fleurs ; longévité ; profondeur d'enracinement ; masse des fruits ; seuils de gel des jeunes feuilles et des fleurs ; dimensions de la feuille de l'hybride ; densité du bois de l'hybride ; nom français confirmé (« ptérocaryer de Rehder » gardé sans source). Sources non lues : POWO (Kew) et Flora of China (efloras), refus d'accès (403).
