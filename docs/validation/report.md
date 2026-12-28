# Banc de validation du moteur — branche main

Rapport généré par `dendro-validate` (ne pas éditer à la main). Régénérer :

```
cargo run --release -p dendro-validate -- --species ulmus_minor
```

Graines : [1, 2, 3, 4, 5] ; durées simulées : orme champêtre 400 ans (adulte : 300 ans), + 30 ans sur argile à gley (orme champêtre), climat 400 ans par graine ; durée du banc : 63 s. Contrôle « le banc ne change rien » : identique bit à bit (orme champêtre, graine 3, 40 ans : hauteur, DBH, 40 cernes).

## Méthode

- **Arbre isolé** sur le site de référence (climat de Rennes par défaut, sol par défaut), plusieurs graines ; on compare la **médiane** des graines et on montre leur dispersion [min–max]. Une entrée « en peuplement », d'une autre espèce ou d'un autre état du bois est ➖ non comparable : la valeur du moteur est tout de même affichée.
- **Tolérance tirée uniquement de la dispersion publiée** (`spread_kind`) : `range`/`ci95`/`quantiles` → dans la plage ; `sd` → à ± 2 sd (les fichiers saisissent min/max = valeur ± 1 sd) ; ⚠️ limite = hors plage mais à moins de 1,5 fois la demi-largeur du centre ; `single` → ℹ️ indicatif, écart relatif rapporté sans verdict ; borne unique (« ≥ 10 m ») → respectée ✅, manquée d'un facteur < 1,5 ⚠️, au-delà ❌ (convention du banc).
- **Records** (`max_record`) : le moteur (maximum sur la vie simulée, sauf mention) ne doit pas dépasser le record de plus de 10 % (❌ ; entre 0 et 10 % ⚠️), ni rester sous 50 % de la borne basse du record (⚠️). Ces deux seuils sont des conventions du banc, pas des tolérances publiées.
- **Âge de référence « adulte »** pour les tailles publiées sans âge : 150 ans (chêne), 70 ans (merisier, maturité 60-80 ans d'EUFORGEN). C'est un choix du banc.
- **Climat** : statistiques sur de longues séries (une série par graine), records = médiane des maxima de fenêtres de 80 ans (durée des séries de records de la station).
- **Phénologie** : dates moyennes sur toutes les années (à partir de 5 ans pour les feuilles), jour de l'année compté à partir de 1.
- **Nature de la valeur moteur** : *simulé* (émerge de la simulation), *paramètre* (valeur du génome lue telle quelle : le verdict juge le paramètre, pas le modèle), *constante* (du code), *par construction*. **calage** : la source a servi à régler le moteur ; un ✅ y est attendu et ne valide rien d'indépendant.
- **Confiance** = poids(source_kind) x poids(read) : primary 1,0, review 0,9, handbook 0,8, secondary 0,6, wikipedia 0,4 ; full/table 1,0, abstract 0,7, via_wikipedia 0,6, snippet 0,5. ●●● ≥ 0,85, ●●○ ≥ 0,5, ●○○ en dessous.
- Catégories : ✅ conforme, ⚠️ limite, ❌ hors plage, ℹ️ indicatif (valeur unique), ➖ non comparable (conditions), ⬜ non modélisé, ◻️ non mesurable (modélisé mais sans protocole de mesure dans le banc, ou énoncé sans critère opérationnel), ∅ entrée d'absence.
- Les règles qualitatives vérifiées par le banc énoncent leur critère dans la cellule « moteur » ; quand ce critère est un choix du banc, c'est écrit.

## Résumé par jeu de référence

| jeu | ✅ conforme | ⚠️ limite | ❌ hors plage | ℹ️ indicatif | ➖ non comparable | ⬜ non modélisé | ◻️ non mesurable | ∅ entrée d'absence | conformité pondérée | dont calage |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Orme champêtre (Ulmus minor) | 4 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 85 % | 0 |
| **total** | 4 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 85 % | 0 |

Conformité pondérée = Σ poids(✅) + ½ Σ poids(⚠️), divisé par Σ poids des entrées jugées (✅ ⚠️ ❌). « dont calage » : entrées jugées qui ne font que contrôler une source ayant servi au calage du moteur.

Entrées **indépendantes et simulées** seulement (ni calage, ni paramètre lu, ni constante) :

| sélection | ✅ conforme | ⚠️ limite | ❌ hors plage | ℹ️ indicatif | ➖ non comparable | ⬜ non modélisé | ◻️ non mesurable | ∅ entrée d'absence | conformité pondérée | dont calage |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| indépendantes, simulées | 4 | 0 | 1 | 0 | 0 | 0 | 1 | 0 | 85 % | 0 |

## Résumé par domaine

| domaine | ✅ conforme | ⚠️ limite | ❌ hors plage | ℹ️ indicatif | ➖ non comparable | ⬜ non modélisé | ◻️ non mesurable | ∅ entrée d'absence | conformité pondérée | dont calage |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Croissance et dimensions — orme champêtre | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 100 % | 0 |
| Longévité et santé — orme champêtre | 0 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | — | 0 |
| Phénologie — orme champêtre | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 100 % | 0 |
| Reproduction — orme champêtre | 0 | 0 | 1 | 0 | 0 | 0 | 0 | 0 | 0 % | 0 |

## Observations sur le moteur (rédigées le 2026-11-18, à relire après régénération)

Lecture des résultats par l'auteur du banc ; les chiffres viennent du tableau détaillé. Aucun bogue manifeste n'a été trouvé sur main (contrôle de non-perturbation : identique bit à bit).

1. **Températures : générateur WGEN, queues encore imparfaites (source primaire lue).** Tx et Tn viennent d'un générateur de type WGEN (`tempgen.rs`, Richardson 1981) calé sur la fiche de Rennes : normales mensuelles de Tn et Tx et, pour les écarts-types, comptages mensuels de jours Tn ≤ 0 °C, Tx ≥ 25 °C (sauf juillet-août) et Tx ≤ 0 °C. Ces lignes sont donc des contrôles de calage (30,2 jours de gel contre 30,1 ; Tx ≤ 0 0,84 contre 0,8 ; Tx ≥ 25 47,5 contre 43,5, juillet-août non calés). Hors calage : Tn ≤ -5 °C 4,3 jours contre 2,7 (queue froide de l'hiver plus légère qu'une gaussienne à la station), Tn ≤ -10 °C 0,27 contre 0,1, Tx ≥ 30 °C 4,7 jours contre 8,9 (Tx d'été asymétrique à droite à la station, résidus gaussiens dans le moteur) ; minimum sur 80 ans -15,0 °C contre -14,7 °C ; maximum 36,6 °C contre 40,5 °C (2022). L'ancien AR(1) (sd 2,6 °C) donnait 15 jours de gel, 0,2 jour sous -5 °C et un minimum vers -7 °C. Conséquence : fleurs de merisier gelées 2,1 % des années fleuries (0 % avant), probablement un peu trop au vu de la queue froide trop lourde. La pluie n'a pas changé (748 mm contre 691, jours ≥ 5 et ≥ 10 mm trop nombreux).
2. **Traînée à faible vent.** Cd du houppier constant à 0,4 sous 10 m/s ; les arbres modèles rigides en soufflerie donnent 0,8-1,2 à faible vitesse, en accord avec des arbres naturels (résumé lu).
3. **Peu de bois à DBH donné (masqué par les catégories ➖ et ℹ️).** Biomasse ligneuse sèche du chêne 22-26 % sous l'allométrie de Cienciala et al. 2008 aux DBH 30-50 cm, volume de tronc du merisier jusqu'à 7 cm de diamètre 34-37 % sous les tables de Pryor aux DBH 30 et 40 cm. Ces sources décrivent des arbres de peuplement ; un arbre isolé devrait porter au moins autant de bois au même DBH, pas moins. Deux sources indépendantes vont dans le même sens : défilement du tronc, longueur de la tige ou masse des branches à vérifier.
4. **Merisier.** Accroissement annuel maximal du DBH 15-18 mm/an contre ≤ 10 (Albrecht) ; floraison de 17 jours contre ~7 (Atlas) ; cerne à 1,3 m qui croît de l'âge cambial 4-6 (4,9 mm) à 12-20 (5,9 mm) quand Nocetti et al. observent un déclin dès 4-5 ans ; sur argile à gley, le DBH à 30 ans reste à 78 % de celui du sol de référence alors que Pryor ne trouve jamais le merisier sur gley dans les 50 cm (le seuil 0,7 est un critère du banc).
5. **Paramètres du génome hors des plages publiées** (le verdict juge le paramètre) : première floraison du merisier vers 7 ans contre 10-15 (Atlas, pourtant cité par le génome) ; première fructification du chêne isolé à 36 ans contre 40-50 (cinq sources, dont quatre via Wikipédia). LMA (75 g/m²) et LAI de houppier (4) sont des traits d'espèce (`lma_g_m2`, `crown_lai`), uniques pour tout le houppier : pas de feuilles d'ombre (51,9 g/m² chez Catoni et al.).
6. **Racines.** Extension latérale du chêne de 150 ans 21-23 m contre « jusqu'à 20 m » (Lucot & Bruckert, résumé) ; profondeur du merisier 1,3 m contre ~3 m sur sol facile (source de seconde main) ; fraction de racines dans les 30 premiers cm 0,83 contre 0,60 (Jackson et al., biomasse et non longueur).
7. **Phénologie du chêne** : débourrement moyen jour 112,5 à Rennes (seuils de forçage recalés avec le générateur WGEN pour garder la date déjà calée), dans la plage d'Angleterre en 2011 et au BIFoR, plus tôt que les années tardives 2012-2013 (site plus frais) ; chute et coloration conformes.
8. **Longévité émergente (`vitality.rs`, ajout du 2026-11-18).** La longévité n'est plus le paramètre `typical_lifespan_years` : c'est l'âge médian de mort du tronc sur les graines, et une série s'arrête à cette mort (les mesures aux âges suivants ne portent que sur les arbres encore debout). Le coût d'entretien `maintenance_per_m` est **calé par espèce** sur les longévités publiées : toutes les lignes de longévité sont des contrôles de calage. Les espèces qui vivent plus de 400 ans (chênes, châtaignier, tilleul, if, mélèze, sapin, douglas) : la plupart des graines vivent encore à la fin du banc (séries censurées, jugées seulement quand la borne suffit) ; quelques morts précoces au hasard (taux de fond estimé ~0,02 %/an). Les DBH maximaux sur la vie et les records ne sont pas calés : ce sont les contrôles indépendants de ce mécanisme ; voir le diff avant/après dans le rapport de la séance.

## Écarts majeurs

Triés par gravité = poids de confiance x distance (demi-largeurs de plage au-delà du bord pour ❌, écart relatif pour ℹ️), divisée par deux pour les paramètres, constantes et règles dont le critère est un choix du banc. Les valeurs uniques (ℹ️) n'ont pas de tolérance publiée : elles figurent ici dès que l'écart relatif dépasse 30 % (seuil de tri du banc, pas une tolérance).

| # | jeu | entrée | publié | moteur | verdict | écart | confiance | nature | remarque |
|---:|---|---|---|---|---|---:|---|---|---|
| 1 | ulmus_minor | `en_wiki_first_fruit` âge de la première floraison simulée | 10.0–10.0 years (range) | 11.0 [11.0–12.0] | ❌ hors plage | +10 % | ●○○ 0.24 (wikipedia/via_wikipedia) | simulé | hors plage (999999999999.0 demi-largeurs au-delà du bord) ; piloté par le paramètre first_flowering_age_years = 10 (± 1 an) |

## Sources divergentes

Même jeu et même observable, verdicts opposés (au moins un ✅ et un ❌) : la divergence entre sources est montrée telle quelle.

Aucune.

## Ce que le moteur ne modélise pas encore


### Non mesuré par le banc

- âge médian de mort du tronc, émergent (0/5 graines mortes en 400 ans) : médiane > 400 ans (censurée), sous la longévité publiée : run trop court pour conclure : `de_wiki_longevity`

## Candidats à des tests bloquants

Entrées ✅ dont la valeur est simulée (pas un paramètre ni une constante), indépendantes du calage, de confiance ≥ 0,7, à plage publiée (ni valeur unique, ni record : la règle des records est une convention du banc). « marge » = distance au bord le plus proche en part de la demi-largeur ; les entrées de marge < 20 % sont écartées (test fragile). Les dates de débourrement comparent une moyenne climatique de Rennes à des années précises d'un site plus frais : à garder comme garde-fou large, pas comme calage.

| jeu | entrée | publié | moteur | marge | confiance |
|---|---|---|---|---:|---:|

## Climat simulé, mois par mois

Médiane [min–max] des 5 séries de 400 ans. Normales de Rennes-St Jacques 1991-2020 (fiche Météo-France lue, notes des entrées `rennes_*`) pour comparaison.

| mois | T moyenne °C | normale | Tx-Tn °C | pluie mm | normale |
|---|---:|---:|---:|---:|---:|
| janv. | 6.3 [6.1–6.5] | 6.2 | 6.2 [6.1–6.2] | 81.0 [78.4–82.7] | 66.6 |
| févr. | 6.5 [6.4–6.7] | — | 7.4 [7.4–7.5] | 67.2 [65.6–67.9] | 51.6 |
| mars | 8.9 [8.8–9.0] | — | 8.7 [8.7–8.8] | 65.7 [63.9–66.9] | 48.9 |
| avril | 11.0 [10.9–11.1] | — | 10.0 [10.0–10.0] | 54.7 [52.1–56.4] | 51.2 |
| mai | 14.3 [14.3–14.4] | — | 10.1 [10.0–10.1] | 48.6 [47.9–49.3] | 58.1 |
| juin | 17.4 [17.3–17.4] | — | 10.6 [10.6–10.6] | 41.3 [40.3–43.6] | 50.9 |
| juil. | 19.3 [19.2–19.5] | 19.2 | 11.2 [11.2–11.3] | 44.6 [41.9–45.0] | 44.0 |
| août | 19.3 [19.2–19.4] | 19.3 | 11.0 [11.0–11.0] | 50.1 [48.3–51.3] | 43.5 |
| sept. | 16.7 [16.6–16.7] | — | 10.5 [10.4–10.6] | 61.4 [60.2–62.1] | — |
| oct. | 13.2 [13.1–13.3] | — | 8.0 [7.8–8.0] | 74.8 [71.9–75.0] | 73.1 |
| nov. | 9.1 [9.0–9.2] | — | 6.7 [6.7–6.8] | 78.6 [76.4–79.2] | 73.2 |
| déc. | 6.6 [6.6–6.8] | — | 6.2 [6.1–6.3] | 83.7 [82.3–86.3] | 73.3 |

(Normales mensuelles de pluie relevées dans les notes des entrées ; septembre non lu dans la note tronquée.)

## Trajectoires simulées (arbre isolé, site de référence)

Médiane [min–max] des graines.

### Orme champêtre

Mort du tronc (émergente) : 0/5 graines mortes en 400 ans, âges [], 5 vivante(s) à 400 ans ; DBH maximal sur la vie 120 [118–123] cm.

| âge | H m | DBH cm | houppier m | cerne mm (5 ans) | prof. racines m | 1re rafale critique défeuillé m/s | feuillé m/s | transpiration juillet L/j | biomasse ligneuse sèche t |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 5 | 2.6 [2.2–3.0] | 0.7 [0.6–0.7] | 0.9 [0.7–1.1] | 0.9 [0.9–1.2] | 0.7 [0.6–0.7] | — | — | 1.2 [0.7–2.5] | 0.0 [0.0–0.0] |
| 10 | 6.9 [6.7–7.3] | 4.6 [4.5–5.1] | 3.1 [2.8–3.5] | 3.9 [3.9–4.4] | 1.0 [0.9–1.0] | 34.2 [23.5–35.9] | 25.4 [15.7–30.0] | 11.1 [9.9–16.2] | 0.0 [0.0–0.0] |
| 15 | 10.5 [10.3–10.7] | 9.9 [9.5–10.2] | 4.8 [4.6–5.3] | 5.2 [4.6–5.7] | 1.1 [1.0–1.1] | 24.7 [23.4–34.8] | 18.5 [11.1–32.3] | 33.8 [28.8–45.9] | 0.0 [0.0–0.0] |
| 20 | 12.6 [12.2–12.8] | 14.3 [13.5–15.2] | 6.2 [5.9–7.5] | 4.4 [4.0–5.1] | 1.2 [1.1–1.3] | 34.5 [28.7–44.3] | 22.1 [17.0–36.0] | 57.1 [42.8–80.9] | 0.1 [0.1–0.1] |
| 25 | 13.2 [12.8–13.3] | 18.6 [18.1–20.1] | 7.9 [7.2–9.6] | 4.5 [4.2–4.9] | 1.4 [1.2–1.5] | 41.9 [35.9–50.6] | 34.0 [21.5–39.0] | 104 [71.7–169] | 0.1 [0.1–0.2] |
| 30 | 13.6 [13.2–13.7] | 22.9 [22.2–25.3] | 9.9 [9.1–11.7] | 4.2 [3.9–5.3] | 1.5 [1.3–1.5] | 43.9 [40.7–44.4] | 30.8 [28.1–33.2] | 148 [74.7–243] | 0.2 [0.2–0.3] |
| 40 | 14.4 [14.1–14.6] | 30.6 [29.5–33.0] | 13.3 [12.1–15.1] | 3.7 [3.3–3.9] | 1.7 [1.5–2.0] | 45.2 [43.5–46.2] | 27.0 [25.7–30.4] | 289 [224–339] | 0.4 [0.4–0.5] |
| 50 | 15.2 [15.0–15.4] | 37.5 [35.2–39.4] | 15.8 [15.1–16.7] | 3.2 [2.7–3.3] | 1.9 [1.7–2.0] | 46.4 [45.7–47.3] | 31.3 [28.6–34.8] | 401 [290–489] | 0.7 [0.6–0.8] |
| 60 | 16.0 [15.8–16.1] | 42.6 [40.6–45.4] | 17.0 [16.6–17.6] | 2.6 [2.4–2.8] | 2.0 [1.9–2.1] | 46.9 [46.9–47.8] | 32.8 [28.2–35.1] | 444 [391–547] | 1.0 [0.9–1.1] |
| 70 | 16.6 [16.4–16.8] | 47.5 [45.1–50.8] | 18.3 [17.7–18.7] | 2.6 [2.1–2.8] | 2.1 [2.1–2.1] | 47.6 [47.4–48.0] | 30.6 [29.5–35.1] | 564 [433–618] | 1.3 [1.1–1.5] |
| 80 | 17.1 [17.0–17.3] | 52.1 [49.7–55.2] | 19.3 [19.1–20.0] | 2.3 [1.9–2.4] | 2.1 [2.1–2.1] | 47.9 [47.8–50.6] | 35.2 [33.8–36.1] | 633 [537–708] | 1.6 [1.5–1.8] |
| 100 | 18.0 [17.9–18.1] | 60.4 [58.2–62.9] | 21.0 [20.1–22.2] | 2.0 [1.7–2.2] | 2.1 [2.1–2.1] | 49.3 [47.8–51.4] | 36.8 [30.8–38.0] | 686 [599–1184] | 2.3 [2.2–2.6] |
| 130 | 18.8 [18.7–18.8] | 69.6 [68.4–71.6] | 23.1 [21.9–24.5] | 1.5 [1.0–1.5] | 2.1 [2.1–2.6] | 49.8 [49.2–52.2] | 37.9 [27.8–39.5] | 816 [733–984] | 3.4 [3.2–3.5] |
| 144 | 19.0 [19.0–19.2] | 73.5 [72.6–74.5] | 24.2 [23.1–25.7] | 1.1 [1.0–1.6] | 2.1 [2.1–2.6] | 49.9 [49.2–50.4] | 38.7 [33.2–39.8] | 887 [700–979] | 3.9 [3.7–3.9] |
| 150 | 19.1 [19.1–19.5] | 74.8 [74.5–75.7] | 24.3 [23.2–26.0] | 1.1 [1.0–1.7] | 2.1 [2.1–2.6] | 49.8 [47.5–50.7] | 38.9 [28.6–40.4] | 1018 [874–1179] | 4.1 [3.9–4.2] |
| 200 | 19.8 [19.8–19.8] | 85.8 [83.9–87.2] | 27.3 [25.0–28.2] | 1.0 [0.8–1.2] | 2.1 [2.1–2.6] | 50.0 [49.5–53.2] | 40.1 [36.0–42.4] | 1206 [1039–1480] | 5.7 [5.5–6.0] |
| 250 | 20.4 [20.1–20.5] | 94.1 [93.3–96.1] | 28.6 [26.4–30.7] | 1.0 [0.8–1.0] | 2.1 [2.1–2.6] | 56.8 [50.3–59.2] | 44.6 [26.5–48.9] | 1405 [1167–1553] | 7.2 [6.9–7.7] |
| 300 | 20.2 [19.2–21.0] | 103 [102–105] | 29.2 [27.2–31.1] | 1.0 [0.8–1.2] | 2.1 [2.1–2.6] | 65.3 [60.1–70.1] | 52.8 [47.7–56.9] | 1398 [1164–1542] | 8.1 [7.9–9.5] |
| 350 | 19.9 [19.5–20.9] | 113 [110–114] | 27.9 [26.0–31.5] | 0.8 [0.7–1.0] | 2.1 [2.1–2.6] | 70.2 [64.1–77.1] | 56.7 [50.3–60.2] | 1444 [1003–1528] | 9.4 [9.2–11.6] |
| 400 | 20.5 [20.3–21.6] | 120 [118–123] | 27.4 [26.5–32.8] | 0.8 [0.7–0.9] | 2.1 [2.1–2.6] | 70.1 [54.5–79.9] | 53.9 [28.4–63.9] | 1457 [1290–2067] | 10.6 [10.1–13.2] |

Phénologie (jour de l'année moyen [min–max des graines], écart-type interannuel) : débourrement 102 [101–103] (σ 11.8 [11.3–12.1]) ; début de coloration 275 [274–275] ; fin de coloration 321 [321–322] ; arbre nu 342 [342–343] ; pleine floraison 71.8 [71.1–73.2] (σ 9.8 [9.4–10.3]) ; maturité des fruits 157 [156–158] ; première floraison à 11.0 [11.0–12.0] ans.


## Vent : climat, oscillation, tempêtes demandées

Le vent quotidien ne casse rien (seules les tempêtes demandées cassent ou déracinent, décision de l'utilisateur du 2026-11-19) ; il nourrit l'acclimatation de la tige.

### Climat de vent (5 séries de 400 ans)

| statistique | moteur | Rennes-St Jacques |
|---|---:|---:|
| vent moyen (m/s) | 3.55 [3.53–3.55] | 3,6 |
| vent moyen janvier | 3.90 [3.87–3.95] | 3,9 |
| vent moyen août | 3.27 [3.24–3.27] | 3,2 |
| jours rafale ≥ 16 m/s | 41.39 [41.01–42.43] | 41,7 |
| jours rafale ≥ 28 m/s | 0.67 [0.55–0.70] | 0,6 |
| rafale max. sur 45 ans | 39.31 [38.01–41.38] | 38 (1987) |
| rafale max. d'octobre, 45 ans | 30.23 [26.77–31.63] | 38 |
| rafale max. de décembre, 45 ans | 34.99 [32.43–36.39] | 35 |
| rafale max. de juillet, 45 ans | 24.73 [23.19–26.64] | 23 |

Maxima mensuels de rafale sur 45 ans (médiane des fenêtres) : 34.6 ; 32.6 ; 32.5 ; 30.9 ; 28.7 ; 26.1 ; 24.7 ; 26.1 ; 28.2 ; 30.2 ; 30.7 ; 35.0.

### Oscillation et tempêtes demandées (copie de l'arbre, rafale à 10 m depuis l'OSO)

Médianes des graines vivantes. Vitesses critiques (premier mode, m/s) avec facteur dynamique et grandes flèches. Tempêtes : dégâts par graine (`stem` tronc cassé, `top` cime cassée, `limb` charpentière, `uproot` déracinement, `—` rien) ; hiver = défeuillé (aiguilles des persistants), été = mi-juillet de l'année suivante.

| espèce | âge | f0 feuillé Hz | f0 défeuillé Hz | gain hiver % | 1re ruine hors feuilles | 1re ruine en feuilles | 35 m/s hiver | 38 m/s hiver | 35 m/s été |
|---|---:|---:|---:|---:|---:|---:|---|---|---|
| ulmus_minor | 20 | 0.38 | 0.59 | 55.49 | 34.52 | 22.10 | —, —, top, —, top | —, —, top, —, top | top+limb, stem, top, —, stem |
| ulmus_minor | 60 | 0.74 | 0.96 | 26.92 | 46.93 | 32.82 | —, —, —, —, — | —, —, —, —, — | limb+top, uproot, —, uproot, uproot |
| ulmus_minor | 100 | 0.82 | 0.99 | 20.82 | 49.28 | 36.77 | —, —, —, —, — | —, —, —, —, — | top, top, —, —, top |
| ulmus_minor | 150 | 0.87 | 1.02 | 18.86 | 49.79 | 38.86 | —, —, —, —, — | —, —, —, —, — | —, —, —, —, top |

### Acclimatation de la tige au vent (chêne, 40 ans)

Avec : H 16.94 m, DBH 32.8 cm, H/D 51.7, diamètre de la tige à mi-hauteur / DBH 0.571. Sans (`set_wind_acclimation_enabled(false)`) : H 16.94 m, DBH 32.8 cm, H/D 51.7, 0.458.


## Tableau détaillé

### Orme champêtre (Ulmus minor)

| entrée | observable | conditions | publié | moteur médiane [min–max graines] | verdict | nature | source | lecture (poids) |
|---|---|---|---|---|---|---|---|---|
| `en_wiki_height` | height_m |  | ≤ 30.0 m (range) | 20.2 [19.2–21.0] — hauteur à 300 ans (âge de référence « adulte » du banc) | ✅ conforme (-33 %) — borne ≤ 30 respectée | simulé | Wikipedia (en), « Ulmus minor ». | wikipedia/via_wikipedia ●○○ (0.24) |
| `de_wiki_height` | height_m |  | ≤ 35.0 m (range) | 20.2 [19.2–21.0] — hauteur à 300 ans (âge de référence « adulte » du banc) | ✅ conforme (-42 %) — borne ≤ 35 respectée | simulé | Wikipedia (de), « Feld-Ulme ». | wikipedia/via_wikipedia ●○○ (0.24) |
| `de_wiki_longevity` | longevity_years |  | ≥ 500 years (range) | — | ◻️ non mesurable — âge médian de mort du tronc, émergent (0/5 graines mortes en 400 ans) : médiane > 400 ans (censurée), sous la longévité publiée : run trop court pour conclure | — | Wikipedia (de), « Feld-Ulme ». | wikipedia/via_wikipedia ●○○ (0.24) |
| `en_wiki_first_fruit` | age_first_flowering_years |  | 10.0–10.0 years (range) | 11.0 [11.0–12.0] — âge de la première floraison simulée | ❌ hors plage (+10 %) — hors plage (999999999999.0 demi-largeurs au-delà du bord) ; piloté par le paramètre first_flowering_age_years = 10 (± 1 an) | simulé | Wikipedia (en), « Ulmus minor ». | wikipedia/via_wikipedia ●○○ (0.24) |
| `futura_flowering` | flowering_doy |  | 60.0–90.0 doy (range) | 71.8 [71.1–73.2] — pleine floraison (30 % de la floraison), jour moyen des années fleuries | ✅ conforme (-4 %) — dans la plage publiée | simulé | Futura Sciences, « Orme champêtre ». | secondary/full ●●○ (0.60) |
| `de_wiki_ripening` | fruit_maturity_doy |  | 121–181 doy (range) | 157 [156–158] — maturité des fruits (jour moyen) | ✅ conforme (+4 %) — dans la plage publiée | simulé | Wikipedia (de), « Feld-Ulme ». | wikipedia/via_wikipedia ●○○ (0.24) |

