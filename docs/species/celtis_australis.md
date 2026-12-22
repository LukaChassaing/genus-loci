# Celtis australis (micocoulier de Provence) — fiche de traits

Jeu de référence : `data/validation/celtis_australis.ron` (149 entrées, dont 10 entrées d'absence). Génome : `data/species/celtis_australis.ron` (parti de `quercus_robur.ron`, faute de Cannabacée ou d'Ulmacée dans le jeu, puis rendu plus petit, plus tolérant à la sécheresse, plus exigeant en lumière, à rameaux distiques et retombants). Faits détaillés, sources et photos libres : `docs/species/candidats/celtis_australis.md`.

Arbre caduc du pourtour méditerranéen, du Maroc et de la péninsule Ibérique au Caucase, surtout en arbres isolés ou en petits groupes (ravins, bords de rivière, lisières de champs) ; très planté en alignement dans le Midi et à Paris. Famille des Cannabacées (classification APG IV ; Ulmacées chez Cronquist), genre *Celtis* ajouté au jeu avec cette espèce.

## Port et architecture
- Dôme bas, couronne large, régulière et dense, longues branches arquées ; rameaux souvent pendants ; feuilles sur deux rangs comme l'orme ; tronc vertical, évasé à la base (atlas, inventaire espagnol, Van den Berk, Nîmes). « Difficile à flécher » en pépinière (Paris).
- Le moteur garde une tige dominante jusqu'à 8 ans (dominance apicale 0,68), puis 0,50 à partir de 25 ans ; rameaux à 100° de la verticale (retombants), feuilles distiques (180°). Largeur / hauteur 0,46 à 20 ans, 0,81 à 40 ans, 1,1-1,2 de 100 à 300 ans : un houppier aussi large que haut. Capture d'été à 40 ans : houppier large et irrégulier, tronc gris lisse.

## Traits du génome
| Trait | Valeur publiée | Source / statut |
|---|---|---|
| hauteur | 15-20 m, exceptionnellement 25-30 m ; 15-21 m ; 20-25 m ; jusqu'à 20, 25 ou 30 m ; 10-15 m en ville ; plus de 15 m (classe « grande taille ») | atlas, Bean, FILMED, Info Flora, Agroforestree, inventaire espagnol, Van den Berk, Larousse (calibré : 18,8 m à 300 ans, 20,3 m au plus en 400 ans) |
| hauteur selon la station | rarement plus de 20-25 m en peuplement sec ; jusqu'à 40 m isolé en sol frais | *Foresta* (record, non atteint) |
| diamètre | circonférence de 3 m, exceptionnellement 6 m ; jusqu'à 60 cm ; jusqu'à 80 cm ; Fox-Amphoux 5 m de tour vers 463 ans | atlas, Agroforestree, Bean, Wikipédia (calibré : 101 cm à 300 ans, 118 cm à 400 ans) |
| croissance | « élevée », « rapide » ; « moyenne » ; jeunes plants « lents » ; « lente » (1898) ; pousse d'été jusqu'à 1,2-1,5 m chez un jeune arbre | atlas, Paris, Plants For A Future, Agroforestree, Nîmes, Trees and Shrubs Online (12,9 m à 20 ans) |
| cernes | 1,03-2,26 mm en moyenne selon le site (arbres spontanés, Espagne) ; bois à zone poreuse | Camarero et al. 2024 (environ 2,4 mm à 1,3 m sur 144 ans, arbre isolé) |
| houppier | 10-12 m (ville) ; envergure 10 m (Paris) ; aucune largeur publiée pour un vieil arbre isolé | Van den Berk, Paris (11,5 m à 40 ans, 22,7 m à 300 ans) |
| longévité | jusqu'à 1 000 ans ; plus de 600 ans ; plus de 200 ans ; arbres de 450-460 ans | atlas, Bean, *Foresta*, Paris, Wikipédia (aucun tronc mort en 400 ans) |
| feuille | lancéolée, 5-15 cm, base asymétrique, longue pointe ; 20-30 dents par côté ; pétiole 0,6-2 cm ; vert foncé, rêche ; jaune pâle en automne | atlas, Info Flora, Trees and Shrubs Online, Paris, Larousse (10 × 3,5 cm, dentée 0,8) |
| fleurs | petites, verdâtres, sans pétales, andromonoïques, pollinisées par le vent ; avril (mars à mai selon la région) | atlas, Nîmes, Info Flora (non dessinées ; pleine floraison au jour 113) |
| fruits | drupe de 6-12 mm, verte puis jaunâtre, noir-pourpre, noir bleuté ou rouge foncé à maturité, longue queue de 2-2,5 cm ; mûre en septembre, gardée jusqu'en hiver | atlas, inventaire espagnol, Larousse, Van den Berk, Nîmes (1 cm, noir-pourpre, mûre au jour 260) |
| lumière | héliophile ; L = 3 (Landolt) ; aime le soleil | atlas, Info Flora, Larousse (estimé : `shade` 0,25) |
| sécheresse | très résistant ; moins sensible que le térébinthe ; F = 2 ; « défavorisé par la sécheresse » ; recherche une relative fraîcheur | Paris, Plants For A Future, Camarero, Info Flora, Agroforestree, inventaire espagnol (estimé : `drought` 0,75) |
| sol | calcaire ou siliceux ; indifférent ; sol rocheux pauvre ; alluvions de bord de rivière ; bien drainé ; R = 3 (pH 4,5-7,5) | *Foresta*, inventaire espagnol, atlas, Larousse, Info Flora (réponse au pH 5,5-8,3 estimée ; engorgement 0,35) |
| racines | puissantes, tiennent les talus ; long pivot ; profondes et étalées ; superficielles traçantes (Paris) | *Foresta*, Nîmes, Plants For A Future, Paris (estimé : pivot fort, 4 m) |
| rusticité | −15 °C (trois flocons ; RHS 1956) ; −10 à −14 °C ; zone 6b ou 7b ; souffre des gelées tardives | Larousse p. 8, Paris, Van den Berk, Wikipédia, atlas (non modélisé) |
| rejets | bons rejets de souche, taillis recépé tous les 4-6 ans, têtard ; drageons oui (atlas) ou non (Paris) | atlas, *Foresta*, Agroforestree, Paris (rejets 0,85, drageons 0,15) |
| mycorhize | arbusculaire (*Glomus*, *Sclerocystis*) | Agroforestree |
| bois | gris blanchâtre, lourd, élastique, durable ; densité moyenne à élevée ; 0,5-0,6 sec (extrait non vérifié) | atlas, *Foresta*, Valence (estimé : 550 kg/m³) |

## Particularités
- **Taille selon la station** : arbre de 10-15 m en ville, 15-20 m en général, jusqu'à 40 m pour des arbres isolés en sol frais. Le moteur simule un arbre isolé du climat de Rennes : 18,8 m à 300 ans.
- **Froid d'hiver** : l'arbre en repos supporte −10 à −15 °C selon les sources, et les gels répétés tuent souvent les jeunes arbres en Grande-Bretagne ; le moteur ne simule que le gel des jeunes feuilles et des fleurs.
- **Fruits d'hiver** : les drupes restent sur l'arbre jusqu'aux gelées ; dans le jeu elles disparaissent le 31 décembre.
- **Calcaire** : rendu par la réponse au pH (pas de pénalité jusqu'à pH 8,3) ; le banc ne la vérifie pas.

## Non trouvé
Date de débourrement et somme de températures ; date de chute des feuilles ; âge des premières fleurs ; profondeur racinaire mesurée ; densité basale de laboratoire ; courbe hauteur-âge et DBH-âge d'arbres isolés ; masse du fruit entier ; seuil de gel des jeunes feuilles et des fleurs ; tolérance à l'ombre des jeunes plants ; largeur de houppier d'un vieil arbre isolé.
