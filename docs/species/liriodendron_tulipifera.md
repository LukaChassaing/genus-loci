# Liriodendron tulipifera (tulipier de Virginie) — fiche de traits

Jeu de référence : `data/validation/liriodendron_tulipifera.ron` (123 entrées). Génome : `data/species/liriodendron_tulipifera.ron` (parti de `fraxinus_excelsior.ron`, grand feuillu de lumière à croissance rapide et à vie de 200 ans). Faits détaillés, sources et photos libres : `docs/species/candidats/liriodendron_tulipifera.md`.

Magnoliacée de l'est de l'Amérique du Nord (sud de la Nouvelle-Angleterre et de l'Ontario jusqu'à la Floride et à la Louisiane), plantée en Europe dans les parcs depuis le XVIIe siècle et à l'essai en forêt en Allemagne. Le génome se cale sur la monographie *Silvics of North America* (Beck 1990), la fiche forestière de la NW-FVA (2026), les arbres plantés et mesurés des îles Britanniques et de France (Trees and Shrubs Online) et le Larousse. Les tables hauteur-âge publiées décrivent des peuplements serrés : elles bornent l'arbre isolé du jeu sans le caler.

## Port et architecture
- Tronc droit et continu jusqu'au sommet, houppier conique qui s'élargit avec l'âge, en général plus haut que large (NW-FVA, Trees and Shrubs Online) ; port étalé à l'âge adulte (Larousse).
- Le moteur donne une tige très dominante dans la jeunesse (dominance apicale 0,85 jusqu'à 14 ans, 0,52 adulte) : largeur/hauteur 0,25 à 20 ans, 0,41 à 60 ans, 0,65 à 150 ans (23,6 m de large ; 15-25 m pour un arbre de plus de 30 m selon KPU).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; 30,5-45,7 m à maturité, jusqu'à ~61 m (aire d'origine) ; 30-40 m usuels | Larousse p. 59 et 61, Beck 1990, NW-FVA (calibré : 35,7 m à 150 ans, 37,2 m au plus) |
| croissance jeune | 3-5,5 m à 5 ans en pleine lumière ; un semis de 11 ans de 15,2 m ; rejets 1,4 m/an ; 30-60 cm/an en moyenne sur 40-50 ans (Allemagne) | Beck 1990, NW-FVA (calibré : 4,2 m à 5 ans, 10,1 m à 11 ans, 1,09 m/an au plus) |
| table de peuplement | indice 30 m : 18,6 m et 25 cm à 20 ans, 27,1 m à 40 ans, 36,9 m et 51 cm à 100 ans (hauteur dominante) | Beck 1990, tableau 1 (non comparable : simulé 17,4 m à 20 ans, 25,7 m à 40 ans, 32,9 m à 100 ans) |
| arbres plantés | Waltham Abbey 29 m et 86 cm à au moins ~100 ans (1745) ; Sarrot 49,6 m, Meise 46,4 m, Killerton 37,7 m ; DBH 2,36 m à ~261 ans (The Hirsel), 2,94 m à ~251 ans (Golden Grove), 3,05 m (Esher Place) | Trees and Shrubs Online (simulé : 32,9 m et 89 cm à 100 ans) |
| diamètre | 0,6-1,5 m à maturité ; 2,4-3,7 m pour les vieux arbres des meilleures stations ; en général sous 1,5 m en Europe centrale | Beck 1990, NW-FVA (calibré : 1,25 m à 150 ans, 1,59 m au plus) |
| longévité | 200-250 ans, quelques arbres 300 ans ; 200-300 ans, isolément 500 ans | Beck 1990, NW-FVA (calibré : médiane 210 ans, morts entre 192 et 239 ans) |
| première floraison | 12-13 ans en arbre isolé, 15-20 ans, 20-25 ans en peuplement | NW-FVA, Beck 1990 (mesuré : 13 ans ; le moteur fleurit à 14 ans) |
| floraison | fin mai à mi-juin ; fin de printemps ; juin-juillet ; mi-été ; après les feuilles | KPU, Trees and Shrubs Online, NW-FVA, Larousse (calibré : pleine floraison au jour 152 à Rennes) |
| débourrement | précoce (gelées tardives en Europe centrale) ; aucune date trouvée | NW-FVA (estimé : jour 100 à Rennes) |
| fruits | cône dressé de samares, 3-9 cm selon la source ; mûr d'août à octobre (aire d'origine), d'octobre à janvier (Europe centrale) | Trees and Shrubs Online, NW-FVA, KPU, Beck 1990 (calibré : jour 276) |
| feuille | limbe 5-15 × 5-18 cm, tronqué au sommet, une paire de lobes de chaque côté, pétiole 4-16 cm ; vert foncé, jaune d'or en automne | Trees and Shrubs Online, KPU, Larousse (mesuré : 12 × 12 cm, 4 lobes, pétiole 0,7 du limbe) |
| masse surfacique | 91 g/m² au sommet, 81 en bas à l'extérieur, 50 à l'ombre | Sack et al. 2006 (mesuré : 85 g/m², une seule valeur pour le houppier) |
| bois | densité basale 0,40 ; 455 kg/m³ à 12 % ; pores diffus ; peu durable | The Wood Database, NW-FVA (mesuré : 400 kg/m³) |
| écorce | grise et fissurée après ~25 ans, plus brune en crêtes qui s'écaillent chez les vieux arbres | Trees and Shrubs Online (à l'œil) |
| tolérances | ombre 2,07, sécheresse 2,6, engorgement 1,3 sur 5 ; intolérant à l'ombre ; semis tués par 4 jours d'inondation d'été | Niinemets & Valladares 2006, Beck 1990 (mesuré : 0,41 / 0,52 / 0,26) |
| rusticité | −15 °C (trois flocons) ; cote RHS H6 (−20 à −15 °C) ; zone USDA 4-5, H7 ; zone 5 | Larousse p. 8 et 61, RHS, Trees and Shrubs Online, KPU |
| racines | pivot juvénile rapide, puis système profond à racines plongeantes et cœur, bonne stabilité ; profondeur non trouvée | Beck 1990, NW-FVA (estimé : 2,5 m) |
| mycorhizes | arbusculaires (*Glomus*, *Rhizophagus*) | NW-FVA (mesuré) |
| rejets | rejette vigoureusement du collet, même de grosses souches ; peu de gourmands | Beck 1990, NW-FVA (estimé : rejets 0,85, gourmands 0,25) |

## Particularités
- La feuille tronquée à quatre lobes est dessinée par la texture générique à lobes (sans l'échancrure du sommet).
- La fleur est d'une seule couleur (vert jaunâtre) : la bande orange de la base des tépales n'est pas dessinée.
- Le cône dressé de samares est dessiné comme un bouquet de samares générique ; les axes des cônes qui restent sur l'arbre tout l'hiver sont effacés le 31 décembre (cycle annuel du moteur).
- Le moteur n'a qu'une masse surfacique pour tout le houppier : pas de feuilles d'ombre plus grandes et plus fines.
- L'écotype de la plaine côtière (lobes arrondis, feuilles rouge cuivré, supporte des submersions) n'est pas représenté.

## Non trouvé
Dates de débourrement, de floraison et de chute des feuilles en jour de l'année ; seuils de gel des jeunes feuilles et des fleurs ; profondeur d'enracinement ; courbe hauteur-âge et diamètre-âge d'arbre isolé (seulement des peuplements et des arbres datés) ; mécanique du bois vert ; masse d'un cône ; angle de phyllotaxie.
