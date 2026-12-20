# Acer macrophyllum (érable macrophylle) — fiche de traits

Jeu de référence : `data/validation/acer_macrophyllum.ron` (51 entrées). Génome : `data/species/acer_macrophyllum.ron` (parti de `acer_pseudoplatanus.ron`, même genre). Faits détaillés, sources et photos libres : `docs/species/candidats/acer_macrophyllum.md`.

Espèce de la côte Pacifique d'Amérique du Nord (sud de l'Alaska à la Californie) : les données viennent surtout de forêts de l'Oregon, de Washington et de Colombie-Britannique, plus quelques arbres plantés en Europe (Trees and Shrubs Online).

## Port et architecture
- Arbre isolé : houppier arrondi sur un tronc court et fourchu ; en peuplement dense, fût droit dégagé sur la moitié aux deux tiers de la hauteur (Silvics, OWIC).
- Souvent en cépée de 3 à 5 tiges sur une souche (Colombie-Britannique) : le moteur ne simule qu'un tronc.
- Écorce grise à brun rougeâtre, qui fonce et se fissure avec l'âge (TSO) ; souvent chargée de mousses et de fougères (Silvics, KPU) : pas simulé.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; 15-30 m, 24-30 m en bonne station ; 22-30 m ; moins de 30 m ; arbres de forêt ~15 m | Larousse p. 59-60, OWIC, KPU, Colombie-Britannique, Silvics (calibré : 25,7 m à 120 ans) |
| records | 48 m (Californie, 2012) ; 49 m ; 38,4 m à Tervuren (Belgique) | TSO, OWIC |
| diamètre | 30-91 cm adulte ; 90-120 cm pour les grands arbres ; 50 cm pour la plupart des arbres de forêt ; record 3,4 m | OWIC, Silvics (calibré : 70 cm à 120 ans, ~100 cm au plus) |
| largeur du houppier | 15-25 m ; 27,4 m pour l'arbre de 30,8 m de 1977 | KPU, Silvics (calibré : 23 m à 120 ans) |
| croissance | plus de 0,9 m/an jeune ; 1-2 m la première saison chez des semis irrigués ; 7 m à 13 ans à Westonbirt | OWIC, Silvics, TSO (pousse plafonnée à 1 m : mesuré) |
| longévité | 200 ans ou plus ; jusqu'à 300 ans ; peu au-delà de 200 ans | Silvics, OWIC, TSO, Colombie-Britannique (calibré : médiane 210 ans) |
| première floraison | vers 10 ans | Silvics, OWIC, Colombie-Britannique (mesuré) |
| floraison | avant les feuilles, de mars à juin selon l'altitude et la latitude ; avril-mai en Grande-Bretagne | Silvics, TSO, KPU (calibré : jour 103) |
| débourrement | non publié en jour de l'année | estimé, juste après la floraison |
| fruits | samares doubles mûres en septembre-octobre, dispersées d'octobre à janvier | Silvics, TSO, KPU (jour 262) |
| chute des feuilles | à partir de fin octobre (Californie du Nord) | Gualala (source faible) |
| feuille | 5 lobes profonds, limbe 14-30 cm, pétiole aussi long que le limbe ; les plus grandes feuilles des érables | TSO, KPU, Silvics (mesuré : 22 × 25 cm) |
| couleur d'automne | jaune à brune, jamais rouge ; rouge et orange selon le Larousse | Colombie-Britannique, Wikipédia (en), Larousse (divergence ; génome jaune-brun) |
| graines | 5 200-7 900 par kg (0,13-0,19 g) ; récolte presque chaque année | Silvics (mesuré) |
| bois | densité basale 0,44 ; 750 kg/m³ vert ; 545 kg/m³ à 12 % ; MOR 73,8 MPa et MOE 10 GPa (bois sec) | OWIC, Wood Database (MOR et MOE verts : proxy, rapport vert/sec de l'érable sycomore) |
| racines | superficielles et très étalées ; profondeur non chiffrée | Silvics, Colombie-Britannique (estimé : 2 m) |
| mycorhize | arbusculaire | Colombie-Britannique |
| tolérances | ombre 4,14/5 contre « faible » chez l'adulte ; sécheresse 2/5 ; engorgement 2/5 contre « haute », mort après 2 mois d'inondation estivale | Niinemets & Valladares 2006, Colombie-Britannique, Silvics (divergences) |
| rusticité | −15 °C (trois flocons) ; zone USDA 6 ; zones 6-7 et RHS H6 | Larousse p. 8 et 60, KPU, TSO |
| rejets de souche | touffes de 5 m en 3 ans, jusqu'à 67 rejets | Silvics (estimé : `stump_sprouting` 0,9) |

## Particularités
- Sève sucrée qui coule en hiver, utilisée pour un sirop (Silvics) : `sap_bleeding` relevé (estimé).
- Litière riche en potassium et en calcium, espèce améliorante ; très sensible au bore (Silvics).
- Pourridiés et caries fréquents chez les vieux arbres, verticilliose chez les arbres d'ornement ; les arbres chargés d'épiphytes tombent plus au vent (Silvics).

## Non trouvé
Profondeur d'enracinement ; seuil de gel des jeunes feuilles et des fleurs ; dates de débourrement et de chute en jour de l'année ; courbes hauteur-âge et DBH-âge d'arbre isolé ; MOR et MOE du bois vert ; masse surfacique des feuilles et indice foliaire.
