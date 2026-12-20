# Prunus serotina (cerisier noir) — fiche de traits

Jeu de référence : `data/validation/prunus_serotina.ron` (122 entrées). Génome : `data/species/prunus_serotina.ron` (parti de `prunus_avium.ron`, le merisier : même genre, pionnier héliophile, tige unique, bois à pores diffus, drageonnant). Faits détaillés, sources et photos libres : `docs/species/candidats/prunus_serotina.md`.

Espèce d'Amérique du Nord orientale (de la Nouvelle-Écosse à la Floride et au Texas), plantée en Europe comme arbre d'ornement puis en forêt ; elle est aujourd'hui invasive dans les forêts sur sable d'Allemagne, des Pays-Bas, de Belgique et du nord de la France. Les meilleures données viennent de Marquis (1990, *Silvics of North America*) pour l'aire d'origine et de la revue d'Engel et al. (2024) pour l'Europe. Les sources européennes décrivent souvent des pieds buissonnants de sous-bois (Info Flora) ; le moteur simule un arbre isolé, issu de semis.

## Port et architecture
- Port étalé (Larousse) ; conique à pyramidal (NC State) ; arbre dominant de la canopée en forêt (Marquis) ; « arbre moyen au port gracieux » en Grande-Bretagne (Bean).
- Le moteur garde la tige unique du merisier (dominance apicale 0,70 jeune, 0,51 adulte) avec des charpentières un peu plus ouvertes : L/H 0,47 à 20 ans, 0,63 à 60 ans, 0,81 à 100 ans ; houppier de 17 m à 80 ans. L'arbre de 40 ans est encore ovoïde et élancé.
- Flèche cassée par le verglas puis relayée (Marquis) : perte du bourgeon terminal un peu plus fréquente que chez le merisier (0,06 par an, estimé).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; 24-30 m dans les meilleures situations ; 18-24 m cultivé ; 15-24 m ; 15-30 m ; jusqu'à 35 m | Larousse p. 59-61, Bean (TSO), NC State, Wikipédia en, Wood Database, Wikipédia de (calibré : 23,2 m à 80 ans, 25,7 m au plus) |
| hauteur en Europe | le plus souvent moins de 20 m, jusqu'à 30 m ; 9-15 m en Angleterre ; arbuste ou arbre jusqu'à 10 m (néophyte suisse) | Wikipédia de, Bean, Info Flora (non calé : voir Écarts) |
| arbres datés | 35 m et 82 cm à 135 ans (forêt, Rhénanie-du-Nord-Westphalie) ; 15 m et 45 cm à 60 ans, 30 cm à 50 ans (Booth 1896) | Engel et al. 2024 (simulé : 25,1 m et 99 cm à 135 ans, 21,8 m et 53 cm à 60 ans) |
| diamètre | 30 cm en ~30 ans en milieu ouvert ; 50-60 cm entre 50 et 80 ans ; jusqu'à 1-1,5 m ; 122 cm à 258 ans | Engel et al. 2024, Wood Database, Marquis (calibré : 30,7 cm à 30 ans, 57 cm à 65 ans, 113 cm au plus) |
| croissance en hauteur | 46 cm/an en plein soleil, certains 91 cm/an ou plus ; 1,2-2,4 m/an fertilisé ; ~20 cm/an dans le nord de la France | Marquis, Engel et al. (simulé : 79 cm/an au plus) |
| largeur du houppier | 9-18 m ; extension maximale vers 45-50 ans | NC State, Engel et al. (simulé : 17,1 m à 80 ans) |
| longévité | mortalité qui monte après 80-100 ans ; plus vieil arbre 258 ans ; graines viables encore à 180 ans | Marquis (calibré : mort médiane du tronc à 170 ans, 100-182 ans sur 5 graines) |
| première floraison | graines viables dès 10 ans (arbres isolés) ; dès ~7 ans ; 5 ans en verger à graines | Marquis, Info Flora (mesuré : 8 ans ± 1) |
| floraison | 15-20 mai à 41-42° N ; fin mai-juin en Grande-Bretagne ; mai-juin ; après les feuilles | Marquis, Bean, Info Flora, Wikipédia de (calibré : jour 139) |
| maturité des fruits | 15 août-mi-septembre (Allegheny) ; fin juillet-fin août (Europe centrale) | Marquis, Wikipédia de (mesuré : 90 jours après la floraison, jour 234) |
| récoltes | bonnes tous les 1 à 5 ans, environ un an sur deux en Pennsylvanie | Marquis (mesuré : intervalle 2 ans) |
| débourrement, chute | non datés | (estimé : jour ~105 et ~298 à Rennes) |
| feuille | limbe 5-14 × 2,5-4,4 cm, pétiole 0,6-2,5 cm ; 4-12 cm ; coriace, luisante, finement dentée ; jaune à orange en automne | Bean, Wikipédia de (Hegi), Info Flora, Larousse (mesuré : 9 × 3,5 cm) |
| fleurs | blanches, ~8 mm, en grappes de 10-15 cm | Bean, Info Flora, Larousse (mesuré : grappes de 12 cm) |
| fruits | drupe de 8-10 mm, rouge puis noire | Marquis, Info Flora, Bean, Larousse (grappes de fruits de 10 cm) |
| bois | densité basale 0,47 ; 560 kg/m³ à 12 % ; MOR 84,8 MPa et MOE 10,3 GPa à 12 % ; bois vert 55 MPa et 9,0 GPa (extrait du Wood Handbook) | Wood Database (mesuré : 470 kg/m³), Wood Handbook (estimé) |
| écorce | jeune lisse, luisante, lenticellée ; puis gris-brun foncé en plaques qui se soulèvent | NC State, Info Flora (à l'œil) |
| racines | pivot du semis perdu au stade de gaulis ; surtout dans les 60 premiers cm, plongeantes jusqu'à 0,9-1,2 m ; 2,3 m sur sable limoneux aux Pays-Bas | Marquis, Engel et al. (1,5 m, entre les deux) |
| tolérances | intolérant à l'ombre adulte, semis persistants sous couvert ; l'espèce la plus sensible à l'inondation de 39 testées ; stations sèches moins favorables | Marquis, Engel et al., Info Flora (estimé : ombre 0,20 adulte, 0,50 jeune ; engorgement 0,05 ; sécheresse 0,45) |
| rusticité | −15 °C (trois flocons) ; zone USDA 2a | Larousse p. 8 et 61, NC State |
| rejets | rejette facilement de souche (surtout avant 40-50 ans) ; drageons et repousses de fragments de racines | Marquis, Info Flora (estimé : souche 0,75, drageons 0,6) |

## Particularités
- Floraison après la sortie des feuilles (Marquis, Info Flora), contrairement au merisier : `bloom_gdd` (480) bien au-dessus de `gdd_budburst` (250). Engel et al. écrivent l'inverse en citant Marquis ; la lecture directe de Marquis a été suivie.
- Les grappes pendantes sont dessinées comme des cartes de fleurs de 12 cm ; les fruits comme une grappe de 10 cm (pas de drupe dessinée une à une).
- Le gel des boutons floraux avant l'ouverture n'est pas modélisé (seules les fleurs ouvertes gèlent) ; à Rennes, la floraison de fin mai n'est jamais gelée.
- Ni la banque de graines (3-5 ans), ni la dispersion par les oiseaux, ni le caractère invasif ne sont simulés.

## Non trouvé
Dates moyennes de débourrement et de chute des feuilles ; seuils de gel des fleurs et des jeunes feuilles ; masse du fruit ; angle d'insertion des branches ; largeur de houppier d'un vieil arbre isolé en Europe ; type de mycorhize de l'espèce (arbusculaire supposé, comme les Rosacées) ; bois vert lu dans le tableau original.
