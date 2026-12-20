# Acer cappadocicum (érable de Cappadoce) — fiche de traits

Jeu de référence : `data/validation/acer_cappadocicum.ron` (85 entrées). Génome : `data/species/acer_cappadocicum.ron` (parti de `acer_platanoides.ron`, même genre et même section, latex laiteux). Faits détaillés, sources et photos libres : `docs/species/candidats/acer_cappadocicum.md`.

Espèce de Turquie, du Caucase, du nord de l'Iran, de l'Himalaya et du sud-ouest de la Chine, introduite en Europe en 1838 (TSO). Elle n'a ni fiche dans l'atlas européen du JRC, ni page EUFORGEN, ni note dans Niinemets & Valladares 2006 : les données viennent de Trees and Shrubs Online, de fiches horticoles (RHS, NC State), de pépinières néerlandaises (Ebben, Van den Berk), d'un relevé d'arbre (Trees DB) et de Wikipédia. Le génome suit le type au houppier large et arrondi. Le Larousse montre la sous-espèce *lobelii* (érable de Lobel, sud de l'Italie), étroite et souvent fastigiée en culture : elle est notée comme variété réelle dans `docs/species/candidats.md` (trait « port colonnaire »), sans génome propre.

## Port et architecture
- Houppier large et arrondi, étalé (Wikipédia, RHS) ; ovoïde large, semi-ouvert, très ramifié, bas-branchu et irrégulier avec l'âge (Ebben, Van den Berk).
- Feuilles et rameaux opposés (NC State) : le moteur les approche par une divergence de 90°, comme les autres érables du jeu.
- Drageons nombreux sur beaucoup d'arbres cultivés, trait rare chez les érables (Mitchell, cité par Wikipédia ; TSO, NC State) : `root_suckering` 0,7. Le moteur ne fait rejeter les racines qu'après la mort du tronc.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; jusqu'à 25 (30) m ; 20-30 m ; environ 20 m ; 10-18 m ; 7,6-9,1 m en jardin et 18-24 m dans l'aire naturelle | Larousse p. 59, TSO, Wikipédia, Ebben, RHS, ufu, Van den Berk, NC State (calibré : 16,6 m à 31 ans, 22,6 m à 90 ans, 24,6 m au plus) |
| arbres mesurés | 25,5 m et 69 cm de diamètre (parc, New York, 2020) ; champion de *lobelii* 26 m et 91 cm (Westonbirt, 2014) ; 'Mitchell's Gold' 15 m à 31 ans | Trees DB, TSO (The Tree Register) |
| diamètre | aucune courbe diamètre-âge | (calibré : 49 cm à 90 ans, 76 cm au plus) |
| houppier | 9-12 m ; 7-11 m ; plus de 8 m ; 6,1-7,6 m en jardin ; *lobelii* 4-8 m | Ebben, Van den Berk, RHS, NC State (calibré : 12,4 m à 90 ans) |
| longévité | **non trouvée** | proxy érable plane, 120-200 ans (calibré : médiane 179 ans ; ne valide rien) |
| floraison | mai, avec les feuilles qui s'ouvrent ; avril-mai en Italie (*lobelii*) ; avril en Caroline du Nord | TSO, Ebben, Van den Berk, université du Molise, NC State (calibré : jour 125) |
| débourrement | aucune date ; feuilles qui s'ouvrent avec les fleurs | TSO (calibré avec la floraison, `gdd_budburst` = `bloom_gdd`) |
| fruits | samare double de 3-6 (7) cm, ailes presque à l'horizontale ; mûre en septembre-octobre | TSO, Wikipédia (jour 280) |
| feuille | 4-10 × 6-20 cm, plus large que longue, (5-)7 lobes entiers, pétiole de 3-12 cm à latex laiteux ; 8-14 cm, 5 ou 7 lobes | TSO, Van den Berk, NC State, Wikipédia (mesuré : 9 × 13 cm, 7 lobes, sans dents) |
| couleur d'automne | jaune clair, doré ou foncé ; jaune à rouge bordeaux en Caroline du Nord | TSO, Ebben, Van den Berk, Larousse, NC State (pigments à l'œil) |
| fleurs | jaunâtres, peu voyantes, en corymbes de 15-30 fleurs, 6-7 cm ; andromonoïque | TSO, Wikipédia, Van den Berk (`flower_display` 0,35) |
| écorce | gris-vert et lisse, finement sillonnée sur le vieil arbre ; rameaux verts jusqu'à la 3e année | TSO, Wikipédia, NC State (couleurs à l'œil) |
| bois | tendre à moyennement dur, grain fin ; **densité non trouvée** | Gamble 1972 cité par ufu (densité et mécanique : proxy érable plane) |
| racines | **aucune donnée** | profondeur estimée 3 m, système proxy érable plane |
| tolérances | soleil ou mi-ombre ; tolérant à la sécheresse une fois installé ; sol drainé ; peu tolérant au vent | RHS, ufu, NC State, Ebben, Van den Berk, Larousse (toutes estimées, aucune note chiffrée) |
| rusticité | −15 °C (trois flocons) ; H6 (−20 à −15 °C) ; −20 °C ; zone 6 (−23,3 à −17,8 °C) | Larousse p. 8, RHS, ufu, Van den Berk |
| altitude | jusqu'à 3 000 m ; 1 500-3 000 m ; 0-2 000 m | TSO, ufu, Ebben |

## Particularités
- Sexualité : andromonoïque (TSO, ufu) ou « monoïque » (NC State) ; le moteur ne distingue pas les sexes.
- Couleur des samares : vert pâle (Ebben, Van den Berk) ou « rouge vif » (NC State) ; dessinées vert pâle.
- Plante peu tolérante au vent (casse de branches en site exposé, Ebben) : non confronté au moteur.

## Non trouvé
Longévité ; âge des premières fleurs ; dates chiffrées de débourrement et de chute des feuilles ; seuils de gel des jeunes feuilles et des fleurs ; profondeur d'enracinement ; densité et mécanique du bois ; pousse annuelle maximale ; courbes hauteur-âge et diamètre-âge ; masse des graines ; type de mycorhize vérifié pour l'espèce.
