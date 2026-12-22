# Styphnolobium japonicum (sophora du Japon, arbre des pagodes) — fiche de traits

Jeu de référence : `data/validation/styphnolobium_japonicum.ron` (213 entrées, dont 12 entrées d'absence). Génome : `data/species/styphnolobium_japonicum.ron` (parti de `juglans_nigra.ron`, le noyer noir : feuille composée pennée dessinée comme un seul limbe long, couronne large et basse en isolé, mycorhize arbusculaire ; changé : arbre plus petit à couronne ronde sur des charpentières basses, tronc court et sinueux, feuille de 20 cm à folioles entières, débourrement tardif calé sur *Firmiana*, grandes panicules blanc crème en été, gousses en chapelet, racines superficielles qui drageonnent). Aucune autre Fabacée ligneuse dans le jeu (pas de robinier). Faits détaillés, sources et photos libres : `docs/species/candidats/styphnolobium_japonicum.md`.

Arbre caduc de Chine (et de Corée selon certaines sources), pas du Japon malgré son nom ; arbre de rue et de temple en Chine, planté en alignement en Europe (plus de 5 % des arbres de Paris). Introduit en France en 1747 : l'arbre du Jardin des Plantes, issu des graines envoyées de Chine par le père d'Incarville à Bernard de Jussieu, vit encore. *Sophora japonica* L. dans le Larousse et beaucoup de livres ; nom accepté *Styphnolobium japonicum* (L.) Schott (Trees and Shrubs Online, RHS, GBIF), genre séparé de *Sophora* notamment parce qu'il ne forme pas de nodosités. Famille des Fabacées, sous-famille des Papilionoïdées (APG IV ; *Fabaceae* aussi chez Cronquist, qui limite ce nom aux Papilionoïdées), genre *Styphnolobium* ajouté au jeu avec cette espèce. Le cultivar ‘Violacea’ du Larousse est dans `rangs` de `data/taxonomy.ron`.

## Port et architecture
- Rond et ramifié bas en isolé, tronc net en plantation serrée (Trees and Shrubs Online) ; tronc court, houppier large (Agroforestree) ; tronc sinueux et coudé, couronne ronde puis en éventail (Van den Berk) ; ovoïde, irrégulier et étalé, difficile à former sur une flèche, branches cassantes (Ville de Paris, NC State).
- Le moteur garde une jeunesse à tige dominante (0,68, piège de la fourche sous 1,3 m) puis une couronne décurrente (0,47), des charpentières étalées (consignes 62° et 40°), des pertes de bourgeon terminal fréquentes (0,12 : pas de vrai bourgeon terminal) ; largeur / hauteur 0,58 à 20 ans, 0,99 à 60 ans, 1,16 à 150 ans.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 15-24 m ; 15 m, parfois 30 m ; 15-23 m ; 15-20 m ; 25 m ; 3-20 m ; plus de 15 m | Trees and Shrubs Online, Agroforestree, NC State, Van den Berk, Ville de Paris, Cambridge, RHS, Isely, Larousse (calibré : 16,7 m à 44 ans, 17,5 m à 55 ans, 20,7 m à 150 ans, âge adulte du banc, 22,2 m au plus) |
| arbres datés | Anglesey Abbey (planté en 1929) : 14,6 m et 56 cm à 44 ans, 18,3 m et 70 cm à 55 ans ; Jardin des Plantes (1747) : 19 m et 112 cm vers 279 ans, sénescent | Trees and Shrubs Online, MNHN (simulé : 40,7 et 49,8 cm à 44 et 55 ans ; 22,1 m et 146 cm à 279 ans) |
| records | Syon House 26,8 m et 158 cm (1982) ; Linton Park 25,9 m ; Kew 25 m (2022) ; St Albans 170 cm (2014) | Trees and Shrubs Online (simulé : 22,2 m et 166 cm au plus en 350 ans) |
| houppier | 15-23 m, à peu près égal à la hauteur ; 14-18 m ; 15 m ; plus de 8 m | NC State, Van den Berk, Ville de Paris, RHS (calibré : 20,7 m à 150 ans) |
| longévité | arbre de 1747 vivant et sénescent ; arbre de Kew de 1760 décrépit ; arbres de Pékin de plus de 400 ans (âges administratifs) ; « < 100 ans » (classe du guide de Paris, contredite) | MNHN, Trees and Shrubs Online, Guangming Online, Ville de Paris (calibré : morts du tronc à 145, 246, 349, 367 et 369 ans, médiane 349, exemple `ageing`) |
| débourrement | première feuille le 19 avril en moyenne dans l'est de la Chine (22-49° N), un jour avant *Firmiana*, neuf jours après le noyer commun | Wang et al. 2015 (calibré : jour 122,5 à Rennes contre 123,1 pour le *Firmiana* du jeu) |
| floraison | juillet (Paris, Van den Berk) ; juillet-août ; fin d'été ; août-septembre en Chine ; à partir de septembre en Grande-Bretagne | Ville de Paris, Van den Berk, NC State, Virginia Tech, Illinois, Isely, Agroforestree, Trees and Shrubs Online (fenêtre des arbres : début forcé au jour 171, fin juin ; écart) |
| premières fleurs | 10-15 ans ; jusqu'à 10 ans, belle floraison à 30-40 ans ; 3-4 ans à 30 ans ; vers 30 ans ; 30-40 ans ; arbre de 1747 : 30 ans après la plantation | Van den Berk, NC State, Agroforestree, RHS, Trees and Shrubs Online, Jardin des Plantes (estimé : 20 ans) |
| fruits | gousse en chapelet, 2,5-6 (10) cm, charnue et verte puis noire ; 3-12 cm ; 5-9 cm ; 7,5-20 cm ; reste l'hiver ; septembre-décembre à Paris, octobre-novembre en Chine | Isely, Agroforestree, Trees and Shrubs Online, NC State, Virginia Tech, Ville de Paris (calibré : mûrs au jour 291 ; effacés le 31 décembre) |
| feuille | composée imparipennée, 15-25 cm, 7-17 folioles de 1,5-6 cm à bord entier | Trees and Shrubs Online, Agroforestree, NC State, Van den Berk, Isely, Virginia Tech (mesuré : un limbe de 20 × 8 cm, sans lobe ni dent) |
| couleurs | vert vif ; jaune pâle et bref en automne, vert tard dans la saison ; fleurs blanc crème | NC State, Ville de Paris, Van den Berk (pigments à l'œil) |
| écorce | vert-brun foncé jeune, puis grise et côtelée comme le frêne ; gris-brun à sillons brun-rouge ; rameaux verts à lenticelles claires | Trees and Shrubs Online, Agroforestree, NC State, Virginia Tech, Van den Berk (à l'œil) |
| bois | durable et tenace ; densité et porosité non trouvées | Agroforestree, Cambridge (estimé : 560 kg/m³, zone poreuse) |
| racines | superficielles, traçantes, puissantes ; drageonne | Ville de Paris (estimé : pivot faible, 2 m au plus ; drageons 0,3) |
| nodosités | aucune (espèce non nodulante) | Foster et al. 2000, Illinois (rien à modéliser : pas de fixation d'azote dans le moteur) |
| mycorhize | non trouvée | (estimé : arbusculaire) |
| tolérances | ombre 3/5, sécheresse 2,75/5, engorgement 1,53/5 ; très résistant à la sécheresse et à la chaleur ; supporte revêtement, sel et pollution | Niinemets & Valladares 2006, Ville de Paris, NC State, Van den Berk (mesuré : 0,60 ; 0,55 ; 0,31) |
| rusticité | −15 °C (Larousse) ; H5 (−15 à −10 °C) ; −10 à −14 °C (Paris) ; zone 6a (−23 °C) ; zones 4a-8b ; −25 °C sauf jeune | Larousse p. 8, RHS, Ville de Paris, Van den Berk, Illinois, NC State, Agroforestree (non modélisé ; plante rustique, pas de serre) |

## Particularités
- **Floraison de fin d'été** : la fenêtre de floraison des arbres (`bloom_window_doy` par défaut, gardée pour tous les arbres) force le début au jour 170 (0-based) au plus tard ; le sophora fleurit dans le jeu fin juin et début juillet (pleine floraison au jour 178), en avance d'une à huit semaines selon les sources.
- **Gousses persistantes** : elles restent l'hiver sur l'arbre ; le cycle du moteur efface tous les fruits le 31 décembre, et la gousse est dessinée comme un petit groupe de fruits ronds.
- **Feuille composée** : dessinée comme un seul limbe de 20 cm.
- **Pas de nodosités** : sans conséquence dans le moteur, qui ne simule pas la fixation d'azote.
- **Longévité bimodale** : deux graines sur cinq meurent vers 145 ans, les autres vers 350 ans ; la réponse au coût d'entretien est très raide.
- Aucune capture Godot faite pour cette espèce.

## Non trouvé
Dates européennes de débourrement et de chute ; seuil de gel des jeunes feuilles et des fleurs ; profondeur racinaire ; densité, porosité et résistances du bois (pas de fiche dans la Wood Database) ; masse des graines (aucune donnée dans le *Woody Plant Seed Manual*) ; mycorhizes ; masse surfacique foliaire ; âge mesuré par carottage d'un vieil arbre ; Flora of China et POWO (non lisibles).
