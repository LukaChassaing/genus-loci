# Populus nigra (peuplier noir) — fiche de traits

Jeu de référence : `data/validation/populus_nigra.ron` (102 entrées). Génome : `data/species/populus_nigra.ron` (parti de `populus_canadensis.ron`, hybride dont *P. nigra* est un parent). Faits détaillés, sources et photos libres : `docs/species/candidats/populus_nigra.md`.

Espèce sauvage des forêts alluviales d'Europe, d'Afrique du Nord et d'Asie occidentale : pionnière de lumière à croissance rapide, dioïque, qui se régénère sur les bancs de sédiments nus laissés par les crues. Le génome suit l'espèce type, au houppier large (var. *nigra* et var. *betulifolia*, la forme indigène des îles Britanniques). Le Larousse décrit le cultivar ‘Italica’ (peuplier d'Italie), clone mâle en colonne étroite : il est noté comme variété réelle dans `docs/species/candidats.md` (trait « port colonnaire »), sans génome propre.

## Port et architecture
- Houppier largement ovoïde (Flora of China), en large pyramide à presque rond, à grosses branches, 15-20 m d'étalement pour 25-30 m de haut (Van den Berk) ; var. *betulifolia* aux branches basses pendantes et aux branches hautes qui montent irrégulièrement (Bean).
- Le moteur donne une tige dominante jeune (dominance apicale 0,80 jusqu'à 10 ans) puis un houppier qui s'élargit (0,46 à partir de 28 ans), consignes des charpentières 80° / 38° : L/H 0,28-0,34 à 20 ans, 0,39-0,50 à 40 ans, 0,69-0,75 à 90 ans (houppier de 22 m).

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | plus de 15 m (classe « grande taille ») ; jusqu'à 40 m ; jusqu'à 30 m ; 25-30 m ; 20-30 m, rarement 40 ; plus de 30 m en bonne station ; 20-25 m ; 100 pieds ou plus | Larousse p. 59, atlas JRC, Flora of China, Van den Berk, Wikipédia en, de et fr, IUCN UK, Bean (calibré : 30,0 m à 90 ans, 34,8 m au plus) |
| croissance jeune | ~15,8 m et ~37 cm à 10 ans (un arbre planté, Great Yeldham) ; pousses de 1 m « pas rares » | Bean (TSO), Wikipédia de (simulé : 10,0 m et 11 cm à 10 ans ; pousse maximale 1,3 m) |
| records britanniques (var. *betulifolia*) | 18,9-37,8 m, DBH 1,46-2,35 m (âges inconnus) | Bean, conversions par nous (simulé : 34,8 m et 1,90 m au plus) |
| DBH | jusqu'à 2 m ; 1,5-1,8 m ; en général jusqu'à 1,5 m, plus de 3 m exceptionnellement ; plus de 2 m, rarement plus de 3 m ; plantation polonaise : jusqu'à 50 cm à 40 ans | atlas JRC, Bean, Wikipédia en et de, Kozakiewicz et al. 2019 (calibré : ~1,32 m à 90 ans, 1,90 m au plus) |
| étalement | 15-20 m ; 4-8 m (clone femelle de jardin) | Van den Berk, RHS (simulé : 22 m à 90 ans) |
| longévité | en général 100 ans, parfois 300-400 ; certains au-delà de 400 ; 100-150 ans ; ~200 ans | atlas JRC, EUFORGEN, Wikipédia de et fr (estimé : 150 ans ; calibré : médiane 145 ans) |
| première floraison | 10-15 ans ; 8-10 ans | EUFORGEN, Lefebvre et al. 2020 (mesuré : 9 ans ± 1, médiane simulée 10) |
| floraison | mars-avril, 1 à 3 semaines avant les feuilles ; chatons rouges à mi-printemps (‘Italica’) | EUFORGEN, Lefebvre et al., atlas JRC, Larousse (calibré : jour 86 à Rennes) |
| débourrement et chute | bourgeons ouverts du 20 mars au 18 avril, 50 % des feuilles restantes du 9 septembre au 26 octobre, arbres nus le 4 novembre (Bosnie centrale, 2019) | Memišević Hodžić & Ballian 2024 (calibré : débourrement jour 101, chute jour 278) |
| feuille | losangique à deltoïde, 5-10 × 4-8 cm, crénelée-dentée, pétiole aplati aussi long que le limbe ; 5-11,4 cm, pétiole 1,9-5,7 cm ; vert vif (Larousse), vert foncé brillant | Flora of China, Bean, Wikipédia en, Larousse, Van den Berk (mesuré : 7,5 × 6,5 cm, pétiole 0,6 × le limbe) |
| chatons | mâles 5-12 cm selon la source, anthères rouge pourpré ; femelles vert jaunâtre ; chatons fructifères 5-10 cm, capsules 5-7 mm à 2 valves | Flora of China, Bean, Wikipédia fr et de, Van den Berk (mesuré : 8 cm ; dessin : chatons rouges, aucun fruit) |
| graines | coton blanc, mûres en mai ; 0,69-0,80 mg ; viabilité courte, pas de dormance | Lefebvre et al., Universidad de Valladolid, EUFORGEN (mesuré : 0,8 mg ; maturité calibrée au jour 142) |
| bois | 384-392 kg/m³ à 12 % (plantation de 40 ans) ; 450 (410-560) kg/m³ sec à l'air ; bois tendre, peu solide | Kozakiewicz et al. 2019, atlas JRC (densité basale estimée à 375 kg/m³) |
| écorce | brun foncé à noire, très fissurée ; gris terne, sillonnée ; broussins (var. *betulifolia*) | atlas JRC, Flora of China, Bean (à l'œil) |
| tolérances | ombre 2,46, sécheresse 2,2, engorgement 3,7 sur 5 ; héliophile ; supporte les inondations | Niinemets & Valladares 2006 (mesuré : 0,49 / 0,44 / 0,74), EUFORGEN, Van den Berk |
| rusticité | −15 °C (trois flocons) ; H7 (au-dessous de −20 °C) ; zone 4 | Larousse p. 8, RHS, Van den Berk |
| rejets | taillis facile ; colonise par graines, boutures de tiges et fragments de racines | atlas JRC, EUFORGEN (estimé : rejets 0,8, drageons 0,15) |

## Particularités
- Espèce dioïque : le génome est mâle (chatons rouges dessinés). Les arbres femelles et leurs capsules à coton ne sont pas dessinés.
- La régénération par graine sur les sédiments mouillés des crues et le bouturage naturel par fragments emportés par l'eau ne sont pas simulés ; seule la souche rejette après la mort du tronc.
- La croissance du jeune arbre de Great Yeldham (15,8 m et 37 cm à 10 ans) est bien plus rapide que dans le moteur (10 m et 11 cm).
- Le houppier simulé à 90 ans (22 m) est un peu plus large que les 15-20 m de Van den Berk.

## Non trouvé
Profondeur d'enracinement ; seuils de gel des jeunes feuilles et des fleurs ; degrés-jours de débourrement ; dates de débourrement et de chute en Europe de l'Ouest ; densité basale et mécanique du bois vert ; courbe hauteur-âge d'arbre isolé ; angle des branches ; type de mycorhize.
