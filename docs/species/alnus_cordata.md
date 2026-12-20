# Alnus cordata (aulne à feuilles en cœur) — fiche de traits

Jeu de référence : `data/validation/alnus_cordata.ron` (98 entrées). Génome : `data/species/alnus_cordata.ron` (parti de `betula_pendula.ron`, même famille, pionnier de lumière à vie courte, avec la disposition des champs de `liriodendron_tulipifera.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/alnus_cordata.md`.

Bétulacée endémique du sud de l'Italie (Apennins), de Corse et du nord-ouest de l'Albanie, plantée ailleurs en Europe de l'Ouest en alignement, en brise-vent et en forêt. Le génome se cale sur l'*European Atlas of Forest Tree Species* (Caudullo & Mauri 2016), la fiche EUFORGEN (Ducci & Tani 2009), Forest Research, Trees and Shrubs Online et le Larousse. La seule courbe de croissance mesurée (Bobinac et al. 2020) vient d'une plantation serbe très productive : elle borne le jeune arbre sans le caler.

## Port et architecture
- Tronc droit, couronne pyramidale, compacte et dense (atlas) ; dressée, ovale à largement colonnaire (Trees and Shrubs Online) ; arbre conique à croissance rapide (Larousse).
- Le moteur garde une tige dominante (dominance apicale 0,85 jusqu'à 10 ans, 0,62 adulte) : houppier étroit, largeur/hauteur 0,23 à 20 ans, 0,27 à 50 ans (6,7 m de large ; 4-8 m selon la RHS et Ebben).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; jusqu'à 25 m, rarement 30 m en forêt ; jusqu'à 28 m planté en Grande-Bretagne ; 10-15 m et plus de 12 m au jardin | Larousse, atlas, EUFORGEN, Forest Research, Ebben, RHS (calibré : 24,5 m à 50 ans, 26,4 m au plus) |
| records | 31,5 m (Stourhead), 29,5 m (Westonbirt) ; arbre sauvage de 25 m et 3,32 m de tour ; tour de 3,46 m (Sittingbourne) | Trees and Shrubs Online (simulé : 26,4 m, tour de 3,36 m au plus) |
| croissance jeune | environ 4 m à 5 ans ; plus de 5 m à 6 ans ; plus de 15 m en 20 ans ; environ 12 m en 20 ans en site maritime exposé | Temperate Plants Database, Bobinac et al. citant Mitchell et Shaw (calibré : 4,4 m à 5 ans, 5,4 m à 6 ans, 16 m à 20 ans) |
| plantation serbe | hauteur dominante 15 m à 11 ans et 21 m à 16 ans ; diamètre dominant 32 et 59 cm ; 1,22 m/an et 4,4 cm/an de 11 à 16 ans | Bobinac et al. 2020 (simulé : 10 m et 15 cm à 11 ans, 13,6 m et 26 cm à 16 ans) |
| diamètre | 70-80 cm ; plus de 65 cm ; 70-100 cm | atlas, EUFORGEN, Wikipédia (calibré : 73 cm à 50 ans, environ 1,07 m au plus) |
| longévité | 60-100 ans | Forest Research (calibré : médiane 79 ans, morts entre 69 et 97 ans) |
| première floraison | 10-12 ans | atlas, EUFORGEN (mesuré : 11 ans ; le moteur fleurit à 12 ans) |
| floraison | chatons de février à avril ; février-mars ; fin janvier-début février en Serbie | atlas, Trees and Shrubs Online, Ebben, Bobinac et al. (calibré : pleine floraison au jour 60 à Rennes) |
| saison feuillée | feuilles d'avril à décembre ; débourrement relativement tardif ; vertes jusqu'à fin novembre-mi-décembre | atlas, EUFORGEN, Bobinac et al. (estimé et calibré : débourrement au jour 108, chute au jour 336) |
| fruits | cône ligneux de 1,5-4 cm, le plus gros du genre ; graines libérées dès septembre-octobre, ou cônes mûrs l'hiver ; vieux cônes gardés un an | atlas, Trees and Shrubs Online, EUFORGEN (calibré : maturité au jour 279) |
| chatons | mâles de 7-10 cm, pourpre pâle puis dorés ; femelles dressés au-dessus des mâles | atlas, Trees and Shrubs Online (mesuré : carte de 8,5 cm) |
| feuille | 5-12 cm, en cœur, long pétiole, vert foncé luisant, bord denté ; limbe 2-11 × 1,5-6 cm, pétiole 2-4 cm | atlas, Trees and Shrubs Online, Larousse (mesuré : 7,5 × 5,5 cm, pétiole 0,4 du limbe) |
| bois | brun clair à brun rougeâtre, grain fin, cernes larges, plus lourd que le peuplier hybride ; densité non trouvée | atlas, EUFORGEN (estimé : 450 kg/m³) |
| écorce | brun-gris, lisse puis boursouflée et fissurée | atlas, Ebben (à l'œil) |
| tolérances | héliophile, pionnier de lumière ; plus résistant à la sécheresse que les autres aulnes ; moins lié aux rives ; argile déconseillée ou tolérée selon la source | atlas, Forest Research, EUFORGEN, Temperate Plants Database (estimé : ombre 0,3, sécheresse 0,5, engorgement 0,5) |
| rusticité | −15 °C (trois flocons) ; environ −25 °C ; cote RHS H6 ; zone USDA 5-7 | Larousse p. 8, Forest Research, RHS, Trees and Shrubs Online |
| racines | système superficiel à racines fines ; nodosités à *Frankia alni* ; profondeur non trouvée | Ebben, atlas (estimé : 2 m) |
| rejets | repart très vite des souches ; recépage pas toujours fiable | EUFORGEN, Forest Research (estimé : 0,6) |

## Particularités
- L'aulne fixe l'azote de l'air grâce aux nodosités de ses racines (actinomycète *Frankia alni*) et enrichit le sol de ses voisins : le moteur n'a pas cette symbiose (il ne connaît que les mycorhizes), le génome porte une ectomycorhize comme les autres Bétulacées.
- Les cônes ligneux restent sur l'arbre jusqu'à un an : le cycle annuel du moteur les efface le 31 décembre.
- Les chatons mâles se forment au début de l'été et attendent tout l'hiver : seule leur ouverture, en février-mars, est dessinée.
- Les feuilles tombent presque vertes en décembre : pas de couleur d'automne marquée.

## Non trouvé
Dates de débourrement et de chute en jour de l'année ; seuils de gel des jeunes feuilles et des fleurs ; profondeur d'enracinement ; densité et mécanique du bois ; masse d'un cône ; courbe hauteur-âge d'arbre isolé ; largeur de couronne d'un vieil arbre isolé.
