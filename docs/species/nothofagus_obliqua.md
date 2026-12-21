# Nothofagus obliqua (hêtre austral roble) — fiche de traits

Jeu de référence : `data/validation/nothofagus_obliqua.ron` (115 entrées, dont 11 entrées d'absence). Génome : `data/species/nothofagus_obliqua.ron` (parti de `fagus_sylvatica.ron`, même ordre des Fagales, noix en cupule, puis rapproché d'un pionnier à croissance rapide). Faits détaillés, sources et photos libres : `docs/species/candidats/nothofagus_obliqua.md`.

Arbre caduc du centre-sud du Chili et de l'ouest de l'Argentine (33-43° S), introduit dans les îles Britanniques au début du XXe siècle. Synonymes : *Fagus obliqua*, *Lophozonia obliqua*, *L. heterocarpa* (le genre *Lophozonia* a été séparé de *Nothofagus* en 2013 ; le jeu garde *Nothofagus*, comme le Larousse). Famille des Nothofagacées, nouvelle dans le jeu avec le genre (Fagacées chez Cronquist, et encore chez Forest Research). Le seul arbre européen mesuré en peuplement est celui de l'essai de Brechfa (Galles) : 29,9 m de hauteur dominante et 42 cm de DBH moyen à 67 ans, contre 10,7 m et 22,4 cm pour le hêtre commun voisin.

## Port et architecture
- Tronc souvent fourchu, imparfaitement droit ; houppier élancé ; grosses branches presque perpendiculaires au tronc ; branches arquées (Trees and Shrubs Online, Oregon State, Medina, Larousse).
- Le moteur garde une tige dominante dans la jeunesse (dominance apicale 0,76 jusqu'à 12 ans), puis 0,53 à partir de 45 ans, avec des relais de flèche plus fréquents que chez le hêtre (0,10 par an). Largeur / hauteur 0,37 à 20 ans, 0,46 à 60 ans, 0,60 à 90 ans (graine 1, `species_probe`) : un cône élancé à 40 ans, qui s'arrondit ensuite.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur, arbres datés | 25 m à ~71 ans (Glasnevin) ; 28 m à 113 ans depuis la graine (Tortworth) ; plus de 12 m en 20-50 ans | Trees and Shrubs Online, RHS (calibré : 25,3 m à 71 ans, 28,3 m à 113 ans, 23,0 m à 50 ans) |
| hauteur maximale | 36 m (Cobden's Copse, record européen) ; jusqu'à 40 m dans l'aire, 50 m selon Salas & García (cité) ; plus de 15 m (classe « grande taille ») | Trees and Shrubs Online, Oregon State, Medina, Wikipédia, Larousse (29,2 m au plus en 200 ans) |
| diamètre | 102 cm à 113 ans (Tortworth) ; 122 cm, souche de Sunningdale plantée en 1917 (record en culture) ; jusqu'à 2 m dans l'aire | Trees and Shrubs Online, Medina (calibré : 105 cm à 113 ans, 120 cm au plus) |
| croissance | rapide ; classe de production 10-18 m³/ha/an en peuplement, 14 à Brechfa | Larousse, Forest Research, Offler & Reynolds 2026 (peuplement, non comparable) |
| houppier | plus de 8 m de large en 20-50 ans | RHS (calibré : 9,4 m à 50 ans) |
| longévité | jusqu'à 450 ans à l'état sauvage ; guère plus d'un siècle en culture | Trees and Shrubs Online (calibré : mort médiane du tronc à 130 ans, 99-148 sur 5 graines) |
| feuille | 3-8 × 1,5-4 cm, base oblique, bord doublement denté ; vert foncé, orange et rouge (ou jaune) en automne, très variable d'un arbre à l'autre | Trees and Shrubs Online, Oregon State, Medina, RHS, Larousse (5,5 × 2,8 cm ; couleurs à l'œil) |
| fleurs | petites, peu voyantes, monoïque | Medina, Oregon State (non dessinées) |
| fruits | cupule de 8-15 mm à 4 valves, 3 akènes ailés ; graine de 6,15 mg | Trees and Shrubs Online, Oregon State, Dezzotti & Ponce 2018 (noix non dessinée) |
| phénologie | débourrement précoce, aoûtement tardif (forestiers britanniques) ; « en phase » avec les feuillus du Nord (dendrologue) ; aucune date européenne | Forest Research, note 82, Trees and Shrubs Online (estimé : débourrement une dizaine de jours avant le hêtre commun) |
| lumière | essence de lumière, moins tolérante à l'ombre que le raulí ; plein soleil | Forest Research, Dezzotti & Ponce, RHS, Larousse (estimé : `shade` 0,3) |
| sol et eau | frais à modérément sec, acide, drainant ; ni tassé, ni tourbeux, ni calcaire ; supporte mieux la sécheresse que le raulí ; sol humide (Larousse) | Forest Research, RHS, Larousse (estimé : `drought` 0,5, engorgement 0,3) |
| rusticité | −15 °C (trois flocons) ; tué sous −14 °C ; grands froids mortels environ un hiver sur 50 au Royaume-Uni ; RHS H5 ; zone USDA 7 ou 8 | Larousse p. 8, Forest Research, note 82, RHS, Trees and Shrubs Online, Oregon State (non modélisé) |
| vent | ne supporte pas l'exposition au vent | Forest Research (ancrage des pilotes, estimé) |
| bois | 700 kg/m³ à 12 % d'humidité ; duramen brun rouge très durable | Medina, Trees and Shrubs Online (densité reprise telle quelle ; bois mort lent à pourrir) |

## Particularités
- **Grand froid d'hiver** : la limite principale de l'espèce en Europe de l'Ouest (des plantations tuées en 1980/81 ou 1981-82) n'existe pas dans le moteur, qui ne simule que le gel des jeunes feuilles et des fleurs. L'arbre simulé ne meurt jamais de froid.
- **Provenances** : les graines du nord de l'aire (Ñuble) gèlent plus que celles du Neuquén ; le jeu n'a qu'un génome.
- **Fruits** : les trois akènes ailés dans leur cupule ne sont pas dessinés (comme les faînes du hêtre).

## Non trouvé
Profondeur d'enracinement ; dates de débourrement, de floraison et de chute des feuilles en Europe (la seule phénologie datée vient de l'hémisphère Sud) ; âge des premières fleurs ; périodicité des bonnes années de semence ; densité basale du bois ; tolérance à l'engorgement ; angle des branches chiffré ; type de mycorhize [à sourcer]. Sources non lues : Tuley 1980, Danby & Mason 1998 (PDF scanné), Potter 1987, Salas & García 2006 ; SAG chilien et xylothèque de Tervuren (refus 403).
