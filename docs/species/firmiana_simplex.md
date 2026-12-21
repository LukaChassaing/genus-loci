# Firmiana simplex (parasol chinois) — fiche de traits

Jeu de référence : `data/validation/firmiana_simplex.ron` (104 entrées, dont 11 entrées d'absence). Génome : `data/species/firmiana_simplex.ron` (parti de `sassafras_albidum.ron`, le sassafras : arbre de lumière à croissance rapide de 9-18 m, feuilles lobées à bord entier, longévité non publiée ; feuille dessinée d'après l'érable à grandes feuilles, `acer_macrophyllum.ron`). Faits détaillés, sources et photos libres : `docs/species/candidats/firmiana_simplex.md`.

Arbre caduc du sud et de l'est de la Chine, de Taïwan, des Ryukyu et du Japon, cultivé en Europe depuis 1757 (Trees and Shrubs Online). Famille des Malvacées (APG IV ; anciennement Sterculiacées), genre *Firmiana* nouveau dans le jeu. La source principale est le guide des plantes envahissantes du sud-est des États-Unis (USDA, SRS-119), où l'arbre s'est naturalisé ; les tailles de culture viennent des fiches d'universités américaines, de la RHS et de Bean.

## Port et architecture
- Tronc unique d'ordinaire, branches fortes alternes qui ne pendent pas (USDA) ; couronne ovale dressée, irrégulière (UF IFAS), dense et arrondie (NC State) ; rameaux très épais, texture grossière.
- Le moteur garde une tige unique jusqu'à 10 ans (dominance apicale 0,72), puis 0,56 à partir de 30 ans ; charpentières basses visées à 65° de la verticale, hautes à 35°. Largeur / hauteur 0,46 à 20 ans, 0,58 à 40 ans, 0,69 à 60 ans (graine 1, `species_probe`).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 9-15 m ; 9-14 m ; 9-12 m ; jusqu'à 15 m ; jusqu'à 16 m (naturalisé) ; jusqu'à 18 m ; plus de 15 m (classe « grande taille ») ; 2,5-4 m en 5-10 ans au Royaume-Uni | UF IFAS, NC State, bcarboretum, Virginia Tech, Oregon State, PFAF, USDA, Bean, Larousse, RHS (calibré : 13,8 m à 60 ans, 14,6 m au plus) |
| diamètre | jusqu'à 60 cm ; 46 cm pour un arbre de 13,7 m à Raleigh (âge non donné) ; plus de 40 cm | USDA, UF IFAS, Wikipédia allemand (calibré : 30,7 cm à 60 ans, 42,6 cm au plus) |
| croissance | rapide (quatre sources) ; lente (Oregon State) | USDA, UF IFAS, NC State, PFAF, Oregon State (pousse maximale 0,75 m, estimée) |
| houppier | 4,5-9 m ; 6-9 m | UF IFAS, NC State (calibré : 9,4 m à 60 ans) |
| longévité | non trouvée ; ~30 ans de service en ville (Floride) | estimé : `typical_lifespan_years` 100 ; mort médiane du tronc à 98 ans (54-164 sur 5 graines) |
| feuille | palmée, 15-30 cm de long, un peu plus large ; 3-5 lobes, le plus souvent 3 peu marqués ; base en cœur, bord entier ; pétiole presque aussi long que le limbe (20-50 cm) | USDA, Bean, NC State, UF IFAS (20 × 22 cm, 3 lobes, pétiole 0,9 × le limbe) |
| couleurs | automne jaune vif | USDA, UF IFAS, NC State (pigments à l'œil) |
| fleurs | sans pétales, calice jaune-vert à crème (jaune citron au Larousse) ; panicules terminales de 25-50 cm ; fleurs mâles et femelles dans la même panicule ; mai à juillet | USDA, UF IFAS, Virginia Tech, bcarboretum, NC State, Larousse (floraison au jour 174 à Rennes) |
| fruits | 4-5 follicules foliacés de 6-8 cm par fleur, graines sur les bords, vert pâle puis fauve ; mûrs en fin d'été, sur l'arbre jusqu'en hiver | USDA, Bean, NC State, Virginia Tech, Larousse (dessinés comme des samares ; maturité au jour 253) |
| racines | grosses racines de surface ; pourriture en sol mal drainé | UF IFAS, NC State (estimé : latérales à 0,25 m, engorgement 0,2) |
| lumière | plein soleil à mi-ombre ; plein soleil (RHS, Larousse) | UF IFAS, NC State, RHS, Larousse (estimé : `shade` 0,3) |
| sol et eau | argile, sable, limon, acide à alcalin, bien drainé ; forte tolérance à la sécheresse | UF IFAS, PFAF, NC State, Larousse (estimé : `drought` 0,7 ; pas de réponse au pH) |
| rusticité | 2 °C, aucun flocon (Larousse) ; RHS H5 (−15 à −10 °C) ; zones USDA 7a-9b ; −8 °C au repos (PFAF) ; mur protecteur à Londres (Bean) | Larousse p. 8, RHS, UF IFAS, NC State, Oregon State, PFAF, LSU, Bean (non modélisé ; divergence gardée) |
| bois | densité « modérément basse » ; 290 kg/m³, MOE 6,37 GPa et MOR 54,9 MPa après traitement thermique à 210 °C ; relativement léger | Maderas 2025, Wikipédia (densité 400 kg/m³ estimée ; MOE du bois traité en proxy) |

## Particularités
- **Rusticité** : le Larousse donne un minimum de 2 °C (plante hors gel), qu'aucune autre source ne confirme ; les autres décrivent un arbre qui supporte −10 °C au repos, avec une limite vers −15 °C, et des jeunes plants plus sensibles. Le climat de Clairsève (Rennes, record −14,7 °C) reste dans cette limite ; le moteur ne modélise de toute façon ni l'endurcissement hivernal ni le gel des rameaux.
- **Fruits en forme de feuille** : le moteur n'a pas de follicule foliacé ; les cartes de samare sont le dessin le plus proche.
- **Floraison d'été** : la fenêtre de floraison des arbres force l'ouverture au jour 170 au plus tard, alors que l'arbre fleurit de mai à juillet (juillet pour PFAF).
- **Branches cassantes, semis envahissants, fleurs mâles et femelles séparées** : non représentés.
- **Déclin tôt** : avec le coût d'entretien calé (0,0090), le jeu affiche « En déclin » dès 40 ans.

## Non trouvé
Longévité naturelle ; âge des premières fleurs ; dates de débourrement et de chute des feuilles ; profondeur d'enracinement ; pH chiffré ; densité du bois non traité ; masse d'une graine ; angle des branches ; type de mycorhize (arbusculaire estimé, [à sourcer]) ; porosité des cernes (diffuse estimée, [à sourcer]) ; seuil de gel des jeunes feuilles. Sources non lues : Flora of China, Flora of North America, POWO, Missouri Botanical Garden, monumentaltrees.com, Oklahoma State, University of Tennessee.
