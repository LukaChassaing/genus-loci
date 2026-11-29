# Matrice des résultats de la tranche verticale (lot 0)

Date : 2026-11-29. Statut : **sortie du moteur**, produite par l'exemple Rust `crates/dendro-core/examples/story_matrix.rs`, qui lit `godot/story/canon.json` (le même fichier que le jeu). Rien dans ce document n'est écrit à la main, sauf les commentaires.

```bash
cargo run -p dendro-core --release --example story_matrix -- --replay-check --scan-g 30:40
```

## Ce que la matrice a appris, et ce qui a changé

1. **La coutume canonique de la conception tuait la ragosse.** Avec le canon tel qu'écrit au §3.5 (étêtage seul à 2,5 m en 1827, émonde tous les 9 ans), la ligne L0 meurt en 1868 (graine 1801) : chaque émonde ôte tout le feuillage, la vigueur tombe à 0,1-0,2, et le tirage de mortalité du moteur finit par tuer le tronc (la souche rejette). Sur 31 graines et cinq cycles (9 à 13 ans), la plupart des lignes meurent avant 1910 environ ; celles qui vivent sont soit déracinées par la tempête de 1987, soit trop solides pour la plage de rafales prévue (30 à 40 m/s).
   - C'est un **écart connu du moteur**, à signaler et non à corriger ici : un vrai têtard vit des siècles (Read 2000, déjà cité non lu dans `sources.md`) [à sourcer].
2. **Le geste de 1827 est maintenant celui de l'outil de taille** (« Têtard » du HUD) : on dégage le fût jusqu'à 2,4 m (`raise`), puis on étête à 2,5 m (`top`). C'est la pratique d'une tête d'émonde, et ce n'est pas un réglage du moteur : c'est une entrée. Avec ce geste, plusieurs graines donnent un arbre qui traverse 1987 et tombe en 2026.
3. **Graine 27, cycle de 9 ans (inchangé), G = 39 m/s (140 km/h).** Pour cette ligne, la vitesse critique de déracinement la veille de la tempête est de 35 m/s ; de 36 à 40 m/s le résultat est toujours `deracine`, de 33 à 35 m/s `branches`, en dessous `intact`. G = 39 laisse 3 m/s de marge au-dessus du premier G qui déracine, et reste dans la plage prévue. La graine 1801 n'est plus celle de L0 : partout où la conception dit « graine 1801 », il faut lire « graine du canon (27) ».
4. **1987** : la ligne L0 perd sa cime (`kind` 1) le 15 octobre 1987, et reste debout et vivante. Le récit le dit (« La cime casse »).
5. **Le cerne de 1976** (sécheresse imposée) mesure 1,29 mm contre 1,55 mm en moyenne sur 1966-1975 : un rapport de 0,83. C'est le plus étroit depuis 1970, mais **pas un arrêt de croissance** : le texte de P4 qui disait « il n'a presque pas grandi » a été remplacé par une comparaison chiffrée.
6. **Sol saturé.** `get_soil_water()` est la réserve utile relative, plafonnée à la capacité au champ : elle ne voit pas l'engorgement. L'ancrage du moteur, lui, lit la part des racines dans des couches saturées (`WET_SOIL_FACTOR`, `mechanics.rs`). Elle est maintenant exposée par `get_mechanics()` (`saturated_root_fraction`) et c'est elle que lit `rel.sol_sature` (seuil de récit : 10 % des racines). Pour L0 elle vaut 0 : le texte des ornières dit donc que la terre n'a pas lâché la première.
7. **Rejeu après un retour en arrière : confirmé.** Pour les 28 lignes, trois hachages d'état sont identiques : le calcul scripté, le rejeu du journal depuis la graine (`Simulation::replayed`), et un retour au 9 février 1827 suivi d'une avance. Les tempêtes et les sécheresses du journal se rejouent comme les coupes ; la traversée de C4 (rechargement de 2026, retour au jour de la coupe, rejeu sous les yeux du joueur) est donc tenue.

## Calibrations de récit fixées

| Calibration | Valeur | Où |
|---|---|---|
| G, rafale de la tempête de 2026 | 39 m/s | `canon.json` |
| Graine de toutes les lignes | 27 | `canon.json` |
| Geste « étêter » de 1827 | `25:40:raise:2.4` puis `25:40:top:2.5` | `canon.json` |
| Sol saturé | part des racines en couches saturées ≥ 0,10 | `releve.gd` (`SATURE_RACINES`) |
| Cerne retenu | largeur < 0,5 × médiane des dix précédents | `releve.gd` (`CERNE_RETENU`) ; L0 retient 54 années |
| Vigueur en 1827 (C3) | ≥ 0,7 « vigoureux », < 0,4 « il peine » | `c3_talus_1827.json` |
| Stress moyen 1802-1826 (C3, argile) | < 0,1 | `c3_talus_1827.json` |

## Classes d'état atteintes

- Atteintes par les 27 lignes : `deracine` (en 2026 ou dès 1987), `cime_cassee`, `intact`, `mort_abattu_rejets`, `mort_abattu`, `mort_rejets`, `mort_effondre`.
- **Non atteintes** par la matrice : `tronc_casse`, `branches` (sauf L0 à G = 33-35), `mort_sur_pied`. Leur texte reste au §4 et dans `c5_champ_soir.json`, pour la taille libre (`libre`), que la matrice ne couvre pas.
- Le merisier étêté meurt vers 1850 sur les trois sols ; le merisier laissé libre sur l'argile est le plus haut arbre de la matrice en 2026 (25 m).
- Beaucoup de lignes `laisse` sont déracinées par la tempête de 1987 : la tempête de 2026 n'y frappe qu'un tronc couché (classe `deracine`, `rel.annee_deracinement == 1987`).

## Sortie de l'outil

Les colonnes « recoupes/têtes » et « rejets » sont lues **après** la tempête de 2026 : un arbre déraciné n'a plus de tête. Le jeu lit les recoupes la veille (`rel.recoupes` vaut 15 pour L0). La ligne `L0, G = 30` montre l'état de la veille à une rafale sans dégât. La colonne « Mort » est l'année civile de la mort (`death_age` du moteur est l'âge, soit l'indice de l'année + 1).

Contrôle du classement : un tronc cassé n'est pas une mort. `STORY_STEM_PROBE=15` casse le fût d'un châtaignier de 15 ans à 30 m/s : `death_age` reste vide et le tronc vit.

Canon : godot/story/canon.json, G = 39.0 m/s (140 km/h), graine 27, seuil du cerne retenu 0.5

| Ligne | État 2026 | Mort | kind 1987 | Déraciné | H (m) | DBH (cm) | Collet (cm) | recoupes/têtes | rejets | cerne 1976 mm (rapport) | min 1970-2026 | cernes | retenues (dernières) | crit. déracinement/tronc/branche (m/s) | premier mode | REW / racines saturées (veille) | dégâts 2026 | hachage |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| L0, G = 30 | **intact** | — | 1 | — | 23.2 | 79.6 | 80 | 15/1 | 15 | 1.29 (0.83) | 1976 1.29 | 225 | 54 (2026 1987 1976 1964 1963 1962…) | 35/42/33 | rupture d'une charpentière 33 | 0.66 / 0.00 | 0  | `a3bfc038d6eb96ba` |
| L0 | **deracine** | 2026 rejets | 1 | 2026 | 23.2 | 79.6 | 80 | 0/0 | 0 | 1.29 (0.83) | 1976 1.29 | 225 | 54 (2026 1987 1976 1964 1963 1962…) | 35/42/33 | rupture d'une charpentière 33 | 0.66 / 0.00 | 1  | `95683e6bd1966c5a` |
| quercus_robur · brown_forest_soil · etete | **deracine** | 2026 rejets | 1 | 2026 | 23.2 | 79.6 | 80 | 0/0 | 0 | 1.29 (0.83) | 1976 1.29 | 225 | 54 (2026 1987 1976 1964 1963 1962…) | 35/42/33 | rupture d'une charpentière 33 | 0.66 / 0.00 | 1  | `95683e6bd1966c5a` |
| quercus_robur · brown_forest_soil · elague | **mort_abattu_rejets** | 1987 rejets | 3 | 1987 | 7.2 | 10.5 | 131 | 0/1 | 13 | 1.46 (0.55) | 1976 1.46 | 186 | 9 (1987 1976 1920 1919 1918 1917…) | -1/-1/-1 | aucun | 0.64 / 0.00 | 0  | `f226de13e10b3e70` |
| quercus_robur · brown_forest_soil · laisse | **deracine** | 1987 rejets | 3 | 1987 | 14.1 | 38.5 | 141 | 0/0 | 0 | 1.10 (0.46) | 1976 1.10 | 186 | 3 (1987 1976 1802…) | -1/-1/-1 | aucun | 0.68 / 0.00 | 0  | `35d318688c31c86b` |
| quercus_robur · gley_clay · etete | **cime_cassee** | — | 1 | — | 21.3 | 66.3 | 66 | 15/1 | 18 | 0.98 (0.78) | 1989 0.96 | 225 | 58 (2026 1990 1989 1988 1987 1976…) | 43/36/33 | rupture d'une charpentière 33 | 0.80 / 0.00 | 2  | `a8f38e1e87217667` |
| quercus_robur · gley_clay · elague | **mort_abattu_rejets** | 1987 rejets | 3 | 1987 | 8.2 | 14.3 | 110 | 0/1 | 10 | 2.64 (0.58) | 1982 2.63 | 186 | 8 (1987 1976 1920 1919 1918 1917…) | -1/-1/-1 | aucun | 0.82 / 0.00 | 0  | `1a93992d48eb4f37` |
| quercus_robur · gley_clay · laisse | **deracine** | 1987 rejets | 3 | 1987 | 13.5 | 32.7 | 131 | 0/0 | 0 | 1.26 (0.60) | 1976 1.26 | 186 | 3 (1987 1976 1802…) | -1/-1/-1 | aucun | 0.85 / 0.01 | 0  | `a9d38e7dde9e79e4` |
| quercus_robur · sandy_podzol · etete | **deracine** | 2026 rejets | 1 | 2026 | 20.1 | 65.5 | 65 | 0/0 | 0 | 1.18 (0.91) | 1989 1.17 | 225 | 55 (2026 1987 1976 1964 1963 1962…) | 38/37/30 | rupture d'une charpentière 30 | 0.92 / 0.00 | 1  | `d7fb26d2a1f0738a` |
| quercus_robur · sandy_podzol · elague | **mort_abattu** | 2014 rejets | 1 | — | 0.0 | 0.0 | 88 | 0/0 | 0 | 2.05 (0.56) | 2013 0.01 | 213 | 22 (2014 2013 2012 2011 2010 2009…) | -1/-1/-1 | aucun | 0.95 / 0.00 | 0  | `a5f1ae9cbb9afa5b` |
| quercus_robur · sandy_podzol · laisse | **deracine** | 1987 rejets | 3 | 1987 | 12.4 | 22.5 | 113 | 0/0 | 0 | 1.15 (0.60) | 1976 1.15 | 186 | 3 (1987 1976 1802…) | -1/-1/-1 | aucun | 0.93 / 0.00 | 0  | `ae5f87b2e08952e3` |
| castanea_sativa · brown_forest_soil · etete | **deracine** | 2026 rejets | 1 | 2026 | 21.2 | 75.0 | 75 | 0/0 | 0 | 1.25 (0.80) | 1989 0.82 | 225 | 58 (2026 1990 1989 1988 1987 1976…) | 36/25/33 | rupture du tronc 25 | 0.79 / 0.00 | 1  | `307eaa47151ff2bf` |
| castanea_sativa · brown_forest_soil · elague | **mort_abattu_rejets** | 1987 rejets | 3 | 1987 | 15.1 | 29.8 | 113 | 0/1 | 13 | 1.88 (0.50) | 1976 1.88 | 186 | 6 (1987 1976 1918 1917 1827 1802…) | -1/-1/-1 | aucun | 0.70 / 0.00 | 0  | `0ddc71350c8a07d1` |
| castanea_sativa · brown_forest_soil · laisse | **deracine** | 1987 rejets | 3 | 1987 | 15.0 | 35.6 | 116 | 0/0 | 0 | 1.24 (0.66) | 1974 1.07 | 186 | 3 (1987 1976 1802…) | -1/-1/-1 | aucun | 0.66 / 0.00 | 0  | `52751894f50d6959` |
| castanea_sativa · gley_clay · etete | **intact** | — | 1 | — | 2.5 | 39.3 | 39 | 0/0 | 0 | 0.54 (0.72) | 2023 0.00 | 225 | 62 (2026 2025 2024 2023 1993 1992…) | -1/-1/-1 | aucun | 0.84 / 0.00 | 0  | `7e65dc2fa2521366` |
| castanea_sativa · gley_clay · elague | **mort_abattu** | 2026 rejets | 1 | 2026 | 14.1 | 30.6 | 74 | 0/0 | 0 | 1.60 (0.73) | 1982 0.92 | 225 | 10 (2026 1988 1987 1982 1976 1972…) | 26/31/22 | rupture d'une charpentière 22 | 0.84 / 0.00 | 1  | `c0f5ea678631d6ac` |
| castanea_sativa · gley_clay · laisse | **deracine** | 1987 rejets | 3 | 1987 | 10.4 | 22.8 | 85 | 0/0 | 0 | 1.26 (0.63) | 1976 1.26 | 186 | 3 (1987 1976 1802…) | -1/-1/-1 | aucun | 0.84 / 0.01 | 0  | `66dff7c9a3926b2a` |
| castanea_sativa · sandy_podzol · etete | **deracine** | 1987 rejets | 3 | 1987 | 15.0 | 30.9 | 61 | 0/0 | 15 | 0.83 (0.73) | 1976 0.83 | 186 | 54 (1987 1976 1964 1963 1962 1955…) | -1/-1/-1 | aucun | 0.91 / 0.00 | 0  | `de5a1d22fc30d4e0` |
| castanea_sativa · sandy_podzol · elague | **mort_abattu_rejets** | 1987 rejets | 3 | 1987 | 15.2 | 28.3 | 85 | 0/1 | 15 | 1.66 (0.60) | 1982 1.31 | 186 | 6 (1987 1976 1918 1917 1827 1802…) | -1/-1/-1 | aucun | 0.88 / 0.00 | 0  | `47c677eda17edb8d` |
| castanea_sativa · sandy_podzol · laisse | **deracine** | 1987 rejets | 3 | 1987 | 10.9 | 27.1 | 91 | 0/0 | 0 | 1.00 (0.63) | 1974 0.83 | 186 | 3 (1987 1976 1802…) | -1/-1/-1 | aucun | 0.91 / 0.00 | 0  | `8f02e2a8c70e7e4a` |
| prunus_avium · brown_forest_soil · etete | **mort_rejets** | 1850 rejets | -1 | — | 0.0 | 0.0 | 29 | 0/0 | 0 | NaN (NaN) | -1 inf | 49 | 14 (1854 1850 1846 1845 1839 1838…) | -1/-1/-1 | aucun | 0.82 / 0.00 | 0  | `fbc49c5b604fff34` |
| prunus_avium · brown_forest_soil · elague | **mort_effondre** | 1886 | -1 | — | 0.0 | 0.0 | 69 | 0/0 | 0 | NaN (NaN) | -1 inf | 85 | 3 (1886 1827 1802…) | -1/-1/-1 | aucun | 0.78 / 0.00 | 0  | `76ee2a133b5ca250` |
| prunus_avium · brown_forest_soil · laisse | **mort_effondre** | 1886 | -1 | — | 0.0 | 0.0 | 70 | 0/0 | 0 | NaN (NaN) | -1 inf | 85 | 2 (1886 1802…) | -1/-1/-1 | aucun | 0.75 / 0.00 | 0  | `07dd6c820f13a569` |
| prunus_avium · gley_clay · etete | **mort_rejets** | 1850 rejets | -1 | — | 0.0 | 0.0 | 22 | 0/0 | 0 | NaN (NaN) | -1 inf | 49 | 16 (1854 1850 1848 1847 1846 1845…) | -1/-1/-1 | aucun | 0.95 / 0.00 | 0  | `57b953180fc5125f` |
| prunus_avium · gley_clay · elague | **mort_abattu** | 2026 rejets | 1 | 2026 | 14.3 | 36.2 | 102 | 0/0 | 0 | 3.55 (1.02) | 1999 0.58 | 225 | 22 (2026 2004 2003 2002 2001 2000…) | 33/64/41 | déracinement 33 | 0.91 / 0.00 | 1  | `9da5a628eb3e9b6b` |
| prunus_avium · gley_clay · laisse | **intact** | — | -1 | — | 25.0 | 106.5 | 106 | 0/0 | 0 | 1.16 (0.63) | 1982 1.02 | 225 | 4 (2026 1976 1815 1802…) | 62/-1/-1 | déracinement 62 | 0.89 / 0.00 | 0  | `463e365335cd132c` |
| prunus_avium · sandy_podzol · etete | **mort_rejets** | 1850 rejets | -1 | — | 0.0 | 0.0 | 22 | 0/0 | 0 | NaN (NaN) | -1 inf | 49 | 16 (1854 1850 1848 1847 1846 1845…) | -1/-1/-1 | aucun | 0.95 / 0.00 | 0  | `524e0c9fcc5ed5e2` |
| prunus_avium · sandy_podzol · elague | **mort_abattu_rejets** | — | 2 | — | 15.7 | 37.8 | 98 | 0/1 | 11 | 2.71 (0.53) | 1982 0.57 | 225 | 14 (2026 1987 1986 1982 1976 1958…) | 40/69/40 | rupture d'une charpentière 40 | 0.97 / 0.00 | 0  | `89b36922ab1c312d` |
| prunus_avium · sandy_podzol · laisse | **deracine** | 1960 rejets | 3 | 1987 | 12.4 | 27.1 | 91 | 0/0 | 0 | NaN (NaN) | -1 inf | 159 | 11 (1987 1960 1952 1951 1950 1949…) | -1/-1/-1 | aucun | 0.97 / 0.00 | 0  | `0ac592f58c312ae8` |

### Balayage de G pour L0

| G (m/s) | 30-32 | 33-35 | 36-40 |
|---|---|---|---|
| État 2026 | intact | branches | **deracine** |
