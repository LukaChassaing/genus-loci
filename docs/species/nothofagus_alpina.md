# Nothofagus alpina (hêtre austral raulí) — fiche de traits

Jeu de référence : `data/validation/nothofagus_alpina.ron` (97 entrées, dont 12 entrées d'absence). Génome : `data/species/nothofagus_alpina.ron` (parti de `nothofagus_obliqua.ron`, même genre, puis rendu plus droit, plus haut, plus tolérant à l'ombre et moins à la sécheresse). Faits détaillés, sources et photos libres : `docs/species/candidats/nothofagus_alpina.md`.

Arbre caduc des Andes et de la cordillère côtière du centre-sud du Chili et de la province de Neuquén en Argentine (35-42° S), introduit en Grande-Bretagne en 1910. Synonymes : *N. nervosa*, *N. procera* (nom illégitime), *Lophozonia alpina* (genre séparé en 2013, non suivi par Kew ; le jeu garde *Nothofagus*). Le Larousse écrit « *Nothofagus* × *alpina* » : c'est une erreur, la plante est une espèce (POWO, RHS) ; l'hybride naturel avec le roble s'appelle *N.* × *dodecaphleps*. Famille des Nothofagacées, déjà dans le jeu avec le roble.

## Port et architecture
- Fût droit et cylindrique, meilleure forme de tige que le roble ; arbre conique ; branches fines qui rayonnent régulièrement (Trees and Shrubs Online, Forest Research, Larousse). Aucun angle de branche ni largeur de houppier mesurés.
- Le moteur garde une tige dominante (dominance apicale 0,70 jusqu'à 12 ans, puis 0,58 à partir de 50 ans) avec peu de relais de flèche (0,05 par an, deux fois moins que le roble). Largeur / hauteur 0,37 à 20 ans, 0,34 à 40-60 ans, 0,42 à 90 ans (graine 1, `species_probe`) : un cône étroit à 40 ans, à étages de branches.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur, arbres datés | 35 m à ~70 ans, encore en croissance (Weston Park) ; 32 m à 87 ans (Mount Usher) ; 27 m, âge inconnu (Brodick) | Trees and Shrubs Online (calibré : 33,2 m à 70 ans, 35,0 m à 87 ans) |
| hauteur en plantation | 15,5 ± 1,8 m et 13,2 ± 1,0 m à 18 ans selon les voisins (Chili) | Ojeda-González et al. 2020 (13,7 m à 18 ans pour l'arbre isolé) |
| hauteur maximale | jusqu'à 40 m ; 25 m, parfois 40 en peuplement mûr ; « réputé » 50 m ; plus de 15 m (classe « grande taille ») | Trees and Shrubs Online, Bean via Plants For A Future, Wikipédia, Larousse (38,1 m au plus en 250 ans) |
| diamètre | 77 cm à ~70 ans (Weston Park) ; 147 cm à 87 ans (Mount Usher, la page écrit 1,47 cm) ; 169 cm (Brodick) ; 90 cm, parfois 250 ; plus de 2 m | Trees and Shrubs Online, Bean, Wikipédia (calibré : 82 cm à 70 ans, 97 cm à 87 ans, 166 cm au plus) |
| croissance | rapide ; classe de production 10-18 m³/ha/an en peuplement, accroissement maximal vers 30 ans | Larousse, Forest Research (peuplement, non comparable) |
| longévité | non trouvée ; « assez long-vivant pour un *Nothofagus* en culture » ; bois exploitable vers 70-90 ans au Chili | Trees and Shrubs Online (estimé : mort médiane du tronc à 181 ans, 161-202 sur 5 graines) |
| feuille | 4-10 × 1,5-4 cm ou 4-12 × 2,5-5 cm, 14-18 paires de nervures marquées, pétiole de 5-10 mm ; vert sombre, bronze au débourrement, orange (et rouge) en automne | Trees and Shrubs Online, Wikipédia, Larousse (7,5 × 3 cm ; couleurs à l'œil) |
| fleurs | 5-6 mm, monoïque, pollinisé par le vent, protandre ; anthères vert clair | Trees and Shrubs Online, García et al. 2013 (non dessinées) |
| fruits | cupule d'environ 10 mm, 2 ou 3 akènes de 5-6 mm ; grosses années de semence | Trees and Shrubs Online, Wikipédia, Forest Research (noix non dessinée ; intervalle de 3 ans estimé) |
| phénologie | débourre tôt, s'endurcit tard (Royaume-Uni) ; au Chili, débourrement à 206-301 degrés-jours base 7 °C depuis le 1er juillet | Forest Research, García et al. (estimé : dates du roble) |
| lumière | « mi-tolérant », plus que le roble ; jeunes plants modérément tolérants ; « exigeant en lumière » au Royaume-Uni ; aime le soleil | Ojeda-González (Donoso), Trees and Shrubs Online, Forest Research, Larousse (estimé : `shade` 0,42) |
| eau et sol | au moins 750 mm de pluie ; ne supporte ni la sécheresse, ni les sols tassés ou engorgés, ni le vent ; sol profond, frais, drainant, pH 5-7 ; sol humide (Larousse) | Bean, Huxley, Forest Research, Trees and Shrubs Online, Larousse (estimé : `drought` 0,35, engorgement 0,15) |
| racines | « enracinement profond », sans chiffre | Donoso via Ojeda-González (estimé : 2,5 m) |
| rusticité | −15 °C (trois flocons) ; tué sous −14 °C ; environ −10 °C en repos ; RHS H5 ; zones USDA 7-8 ; craint les cuvettes à gelée | Larousse p. 8, Forest Research, Gordon & Rowe, Trees and Shrubs Online (non modélisé) |
| bois | densité basale d'environ 500 kg/m³ (genre 460-570) ; plus léger que le hêtre commun | Richter & Dallwitz, Forest Research (densité reprise) |

## Particularités
- **Froid d'hiver** : l'arbre en repos supporte environ −10 °C et meurt sous −14 °C ; le moteur ne simule que le gel des jeunes feuilles et des fleurs, l'arbre simulé ne meurt jamais de froid.
- ***Phytophthora pseudosyringae*** : tue des arbres et des peuplements au Royaume-Uni depuis 2009 ; aucune maladie de ce type dans le moteur.
- **Plantation et arbre isolé** : à 18 ans, les arbres de plantation chiliens ont la hauteur de l'arbre simulé mais un tronc plus mince (15 cm contre 23 cm) ; le moteur simule un arbre isolé.

## Non trouvé
Longévité chiffrée ; profondeur d'enracinement ; dates de débourrement, de floraison, de chute des feuilles et de maturité des fruits en Europe ; âge des premières fleurs ; seuil de gel des jeunes feuilles et des fleurs ; masse du fruit ; largeur de houppier mesurée ; angle des branches ; type de mycorhize [à sourcer]. Sources non lues : Donoso 2013, Tuley 1980, Mason et al. 2018, Bean 1981.
