# Arc potager : provenance des valeurs des génomes de culture

Fichier généré par `docs/potager/outils/genomes.py` (ne pas éditer à la main). Une ligne par valeur **non lue telle quelle** (conversion, calibration, proxy, estimé) des 25 génomes au modèle de couvert ; les valeurs lues renvoient à leur entrée dans le RON.

| Espèce | Champ | Valeur | Statut | Provenance |
|---|---|---|---|---|
| allium_ampeloprasum | `sowing_doy` | 152 | conversion | [dewiki_transplanting] conv: plantation au 1er juin, dans les plages [civam_transplanting] |
| allium_ampeloprasum | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| allium_ampeloprasum | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (rangs de 30 cm, 13 cm sur le rang) |
| allium_ampeloprasum | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| allium_ampeloprasum | `tdmin_c` | 1.7 | proxy | proxy : seuil de germination de l'oignon [allium_cepa:harrington_germ_min], aucune valeur pour le poireau |
| allium_ampeloprasum | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| allium_ampeloprasum | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| allium_ampeloprasum | `tcmin_c` | 1.7 | proxy | proxy : tdmin |
| allium_ampeloprasum | `tcopt_c` | (12.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| allium_ampeloprasum | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| allium_ampeloprasum | `tmin_c` | 1.7 | proxy | proxy : oignon |
| allium_ampeloprasum | `topt_c` | 23.9 | proxy | proxy : oignon |
| allium_ampeloprasum | `tmax_c` | 35.0 | proxy | proxy : oignon |
| allium_ampeloprasum | `gdd` | 91.5 | proxy | proxy : oignon (calage sur [allium_cepa:harrington_emergence_20c]) |
| allium_ampeloprasum | `stlevlax` | 1522.7 | estimé | estimé : 60 % du cycle calé (indice foliaire maximal) |
| allium_ampeloprasum | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| allium_ampeloprasum | `stlevdrp` | 761.4 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé) |
| allium_ampeloprasum | `stdrpmat` | 1765.7 | calibration | calib : cycle du semis à la récolte calé sur [frwiki_planting_to_harvest] (180 j, climat de Rennes ; outil crop_calib) |
| allium_ampeloprasum | `kc_ini` | 0.7 | proxy | proxy : [allium_cepa:fao56_kc_ini] |
| allium_ampeloprasum | `kc_mid` | 1.05 | proxy | proxy : [allium_cepa:fao56_kc_mid] |
| allium_ampeloprasum | `kc_end` | 0.75 | proxy | proxy : [allium_cepa:fao56_kc_end] |
| allium_ampeloprasum | `depletion_p` | 0.3 | proxy | proxy : [allium_cepa:fao56_depletion_p] |
| allium_ampeloprasum | `root_depth_max_m` | 0.45 | proxy | proxy : oignon [allium_cepa:fao56_root_depth] conv: milieu de 0,3-0,6 m |
| allium_ampeloprasum | `height_max_m` | 0.7 | conversion | [dewiki_height] conv: milieu de 60-80 cm |
| allium_ampeloprasum | `cover_max` | 0.6 | estimé | estimé : couverture du sol du couvert complet (feuillage dressé) |
| allium_ampeloprasum | `irmax` | 0.8 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| allium_ampeloprasum | `vitircarb_per_day` | 0.01 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| allium_ampeloprasum | `rue_equiv_g_m2_day` | 63.1 | calibration | calib : rendement [frwiki_yield_france_2017] (outil calage.py) |
| allium_cepa | `vernalisation.ampfroid_c` | 4.0 | estimé | estimé : demi-amplitude de la plage vernalisante |
| allium_cepa | `vernalisation.jvc_days` | 14.0 | conversion | [dewiki_vernalisation] conv: « au moins deux semaines » |
| allium_cepa | `sowing_doy` | 91 | conversion | [fao56_cycle] conv: semis d'avril de la FAO, dans les plages [dewiki_sowing] et [civam_sowing] |
| allium_cepa | `density_per_m2` | 40.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (25 x 10 cm) |
| allium_cepa | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| allium_cepa | `tdmin_c` | 1.7 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| allium_cepa | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| allium_cepa | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| allium_cepa | `tcmin_c` | 1.7 | proxy | proxy : tdmin |
| allium_cepa | `tcopt_c` | (12.0, 24.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| allium_cepa | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| allium_cepa | `gdd` | 91.5 | calibration | calib : levée en 5 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| allium_cepa | `stlevlax` | 1140.0 | estimé | estimé : 55 % du cycle calé (indice foliaire maximal) |
| allium_cepa | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| allium_cepa | `stlevdrp` | 1276.0 | calibration | calib : bulbaison 12-18 semaines après le semis [enwiki_bulbing_weeks] (milieu, 105 j ; outil crop_calib) |
| allium_cepa | `stdrpmat` | 789.9 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| allium_cepa | `root_depth_max_m` | 0.45 | conversion | [fao56_root_depth] conv: milieu de 0.3-0.6 m |
| allium_cepa | `cover_max` | 0.5 | estimé | estimé : couverture du sol du couvert complet (feuilles tubulaires) |
| allium_cepa | `irmax` | 0.8 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| allium_cepa | `vitircarb_per_day` | 0.015 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| allium_cepa | `rue_equiv_g_m2_day` | 107.99 | calibration | calib : rendement [frwiki_yield_france_2017] (outil calage.py) |
| allium_cepa | `to_flower_gdd` | 500.0 | estimé | estimé |
| allium_cepa | `to_seed_gdd` | 600.0 | estimé | estimé |
| allium_cepa | `stalk_height_m` | 1.0 | estimé | estimé : hampe florale |
| allium_cepa | `vernalisation_after_gdd` | 400.0 | estimé | estimé : phase juvénile avant que le froid compte |
| allium_sativum | `sowing_doy` | 305 | conversion | [civam_sowing] conv: 1er novembre, dans la plage octobre-novembre |
| allium_sativum | `transplant` | true | choix | caïeux plantés : la levée n'est pas simulée (simplification) |
| allium_sativum | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| allium_sativum | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (25 x 15 cm) |
| allium_sativum | `sowing_depth_m` | 0.04 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| allium_sativum | `tdmin_c` | 1.7 | proxy | proxy : oignon [allium_cepa:harrington_germ_min] |
| allium_sativum | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| allium_sativum | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| allium_sativum | `tcmin_c` | 1.7 | proxy | proxy : tdmin |
| allium_sativum | `tcopt_c` | (10.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| allium_sativum | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| allium_sativum | `tmin_c` | 1.7 | proxy | proxy : oignon |
| allium_sativum | `topt_c` | 23.9 | proxy | proxy : oignon |
| allium_sativum | `tmax_c` | 35.0 | proxy | proxy : oignon |
| allium_sativum | `gdd` | 91.5 | proxy | proxy : oignon |
| allium_sativum | `stlevlax` | 880.3 | estimé | estimé : 55 % du cycle calé (indice foliaire maximal) |
| allium_sativum | `stlevflo` | 0.0 | choix | hampe non simulée |
| allium_sativum | `stlevdrp` | 720.3 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (45 % du cycle calé) |
| allium_sativum | `stdrpmat` | 877.1 | calibration | calib : cycle du semis à la récolte calé sur [civam_harvest] (210 j, climat de Rennes ; outil crop_calib) |
| allium_sativum | `root_depth_max_m` | 0.4 | conversion | [fao56_root_depth] conv: milieu de 0.3-0.5 m |
| allium_sativum | `cover_max` | 0.4 | estimé | estimé : couverture du sol du couvert complet (feuilles étroites) |
| allium_sativum | `irmax` | 0.7 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| allium_sativum | `vitircarb_per_day` | 0.015 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| allium_sativum | `rue_equiv_g_m2_day` | 107.986 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| beta_vulgaris | `sowing_doy` | 105 | conversion | [fao56_cycle] conv: mi-avril (semis d'avril-mai de la FAO), dans la plage [civam_sowing] |
| beta_vulgaris | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (30 x 13 cm) |
| beta_vulgaris | `sowing_depth_m` | 0.02 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| beta_vulgaris | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| beta_vulgaris | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| beta_vulgaris | `tcopt_c` | (14.0, 24.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| beta_vulgaris | `gdd` | 93.6 | calibration | calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| beta_vulgaris | `stlevlax` | 344.4 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| beta_vulgaris | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| beta_vulgaris | `stlevdrp` | 206.7 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé) |
| beta_vulgaris | `stdrpmat` | 476.0 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| beta_vulgaris | `root_depth_max_m` | 0.8 | conversion | [fao56_root_depth] conv: milieu de 0.6-1.0 m |
| beta_vulgaris | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| beta_vulgaris | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| beta_vulgaris | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| beta_vulgaris | `rue_equiv_g_m2_day` | 95.007 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| brassica_oleracea | `sowing_doy` | 121 | conversion | [civam_transplanting] conv: plantation au 1er mai, dans la plage mars-août |
| brassica_oleracea | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| brassica_oleracea | `density_per_m2` | 2.8 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (60 x 60 cm) |
| brassica_oleracea | `sowing_depth_m` | 0.02 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| brassica_oleracea | `tdmin_c` | 4.4 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| brassica_oleracea | `tdmax_c` | 24.0 | conversion | [enwiki_growth_temp] conv: borne haute de la meilleure croissance |
| brassica_oleracea | `tcxstop_c` | 30.0 | estimé | estimé : arrêt du développement 6 °C au-dessus de tdmax (aucune valeur lue) |
| brassica_oleracea | `tcopt_c` | (12.0, 20.0) | estimé | estimé : plateau de croissance (aucun optimum lu) dans la plage 4-24 °C [enwiki_growth_temp] |
| brassica_oleracea | `topt_c` | 29.4 | proxy | proxy : optimum de germination du navet (Brassica rapa), absent pour le chou |
| brassica_oleracea | `gdd` | 93.6 | calibration | calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| brassica_oleracea | `stlevlax` | 1143.5 | estimé | estimé : 55 % du cycle calé (indice foliaire maximal) |
| brassica_oleracea | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| brassica_oleracea | `stlevdrp` | 935.6 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (45 % du cycle calé) |
| brassica_oleracea | `stdrpmat` | 1135.3 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| brassica_oleracea | `root_depth_max_m` | 0.65 | conversion | [fao56_root_depth] conv: milieu de 0,5-0,8 m |
| brassica_oleracea | `cover_max` | 0.95 | estimé | estimé : couverture du sol du couvert complet |
| brassica_oleracea | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| brassica_oleracea | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| brassica_oleracea | `rue_equiv_g_m2_day` | 63.102 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| brassica_rapa | `sowing_doy` | 91 | estimé | estimé : semis de printemps (aucune date française lue pour le navet) |
| brassica_rapa | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| brassica_rapa | `sowing_depth_m` | 0.015 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| brassica_rapa | `tdmin_c` | 4.4 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| brassica_rapa | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| brassica_rapa | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| brassica_rapa | `tcmin_c` | 4.4 | proxy | proxy : tdmin |
| brassica_rapa | `tcopt_c` | (12.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| brassica_rapa | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| brassica_rapa | `gdd` | 31.2 | calibration | calib : levée en 2 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| brassica_rapa | `stlevlax` | 324.2 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| brassica_rapa | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| brassica_rapa | `stlevdrp` | 194.5 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé) |
| brassica_rapa | `stdrpmat` | 447.7 | calibration | calib : cycle du semis à la récolte calé sur [dewiki_sowing_to_harvest] (75 j, climat de Rennes ; outil crop_calib) |
| brassica_rapa | `root_depth_max_m` | 0.75 | conversion | [fao56_root_depth] conv: milieu de 0.5-1.0 m |
| brassica_rapa | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| brassica_rapa | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| brassica_rapa | `vitircarb_per_day` | 0.015 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| brassica_rapa | `rue_equiv_g_m2_day` | 95.007 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| capsicum_annuum | `sowing_doy` | 152 | conversion | [civam_transplanting] conv: plantation au 1er juin |
| capsicum_annuum | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| capsicum_annuum | `density_per_m2` | 3.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| capsicum_annuum | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| capsicum_annuum | `tdmin_c` | 10.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tdmin] |
| capsicum_annuum | `tdmax_c` | 30.0 | proxy | proxy : tomate |
| capsicum_annuum | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| capsicum_annuum | `tcmin_c` | 10.0 | proxy | proxy : tomate |
| capsicum_annuum | `tcopt_c` | (16.0, 28.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| capsicum_annuum | `tcmax_c` | 33.0 | proxy | proxy : tomate |
| capsicum_annuum | `gdd` | 52.8 | calibration | calib : levée en 12 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| capsicum_annuum | `stlevlax` | 499.8 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| capsicum_annuum | `stlevflo` | 270.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_lev_flo] |
| capsicum_annuum | `stlevdrp` | 300.0 | proxy | proxy : tomate |
| capsicum_annuum | `stdrpmat` | 694.8 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| capsicum_annuum | `root_depth_max_m` | 0.75 | conversion | [fao56_root_depth] conv: milieu de 0.5-1.0 m |
| capsicum_annuum | `cover_max` | 0.8 | estimé | estimé : couverture du sol du couvert complet |
| capsicum_annuum | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| capsicum_annuum | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| capsicum_annuum | `rue_equiv_g_m2_day` | 125.854 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| capsicum_annuum | `dureefruit_gdd` | 655.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_dureefruit] |
| capsicum_annuum | `nboite` | 6 | estimé | estimé : nombre de compartiments |
| capsicum_annuum | `afruitpot` | 0.4 | proxy | proxy : tomate (afruitpot 0,4) [solanum_lycopersicum:stics_nbinflo] |
| capsicum_annuum | `nbinflo` | 6.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_nbinflo] |
| capsicum_annuum | `mass_g` | 150.0 | estimé | estimé : poivron carré (aucune masse lue) |
| capsicum_annuum | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| capsicum_annuum | `t10_c` | 0.0 | proxy | proxy : tomate |
| capsicum_annuum | `t90_c` | -4.0 | proxy | proxy : tomate |
| capsicum_annuum | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| cucumis_melo | `sowing_doy` | 135 | conversion | [fao56_cycle] conv: plantation de mai de la FAO (mi-mai) ; aucune date française lue |
| cucumis_melo | `transplant` | true | estimé | estimé : planté (plants élevés sous abri) |
| cucumis_melo | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| cucumis_melo | `density_per_m2` | 1.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| cucumis_melo | `sowing_depth_m` | 0.02 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| cucumis_melo | `tdmin_c` | 10.0 | proxy | proxy : courgette (tomate) |
| cucumis_melo | `tdmax_c` | 32.0 | estimé | estimé |
| cucumis_melo | `tcxstop_c` | 38.0 | estimé | estimé |
| cucumis_melo | `tcmin_c` | 10.0 | proxy | proxy : tdmin |
| cucumis_melo | `tcopt_c` | (22.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucumis_melo | `tcmax_c` | 38.0 | estimé | estimé |
| cucumis_melo | `gdd` | 35.2 | calibration | calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| cucumis_melo | `stlevlax` | 425.8 | estimé | estimé : 45 % du cycle calé (indice foliaire maximal) |
| cucumis_melo | `stlevflo` | 331.2 | estimé | estimé : début du remplissage de l'floraison, part du cycle (35 % du cycle calé) |
| cucumis_melo | `stlevdrp` | 359.6 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (38 % du cycle calé) |
| cucumis_melo | `stdrpmat` | 580.7 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| cucumis_melo | `root_depth_max_m` | 1.15 | conversion | [fao56_root_depth] conv: milieu de 0.8-1.5 m |
| cucumis_melo | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| cucumis_melo | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucumis_melo | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucumis_melo | `rue_equiv_g_m2_day` | 125.854 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| cucumis_melo | `dureefruit_gdd` | 450.0 | estimé | estimé : du fruit noué au melon mûr (aucune durée lue) |
| cucumis_melo | `nboite` | 4 | estimé | estimé |
| cucumis_melo | `afruitpot` | 0.01 | estimé | estimé : deux à trois melons par pied (connaissance générale) |
| cucumis_melo | `nbinflo` | 2.0 | estimé | estimé |
| cucumis_melo | `mass_g` | 1200.0 | estimé | estimé : melon charentais ; le melon d'hiver pèse 1,5-3 kg [dewiki_winter_melon_mass] |
| cucumis_melo | `set_temp_c` | (18.0, 32.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucumis_melo | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| cucumis_melo | `t10_c` | 0.0 | proxy | proxy : tomate |
| cucumis_melo | `t90_c` | -4.0 | proxy | proxy : tomate |
| cucumis_melo | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| cucumis_sativus | `sowing_doy` | 152 | conversion | [civam_transplanting] conv: plantation au 1er juin (FAO : juin-août) |
| cucumis_sativus | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| cucumis_sativus | `density_per_m2` | 2.5 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| cucumis_sativus | `sowing_depth_m` | 0.02 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| cucumis_sativus | `tdmin_c` | 10.0 | proxy | proxy : courgette (tomate) |
| cucumis_sativus | `tdmax_c` | 32.0 | estimé | estimé |
| cucumis_sativus | `tcxstop_c` | 38.0 | estimé | estimé |
| cucumis_sativus | `tcmin_c` | 10.0 | proxy | proxy : tdmin |
| cucumis_sativus | `tcopt_c` | (20.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucumis_sativus | `tcmax_c` | 38.0 | estimé | estimé |
| cucumis_sativus | `gdd` | 26.4 | calibration | calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| cucumis_sativus | `stlevlax` | 393.6 | estimé | estimé : 45 % du cycle calé (indice foliaire maximal) |
| cucumis_sativus | `stlevflo` | 262.4 | estimé | estimé : début du remplissage de l'floraison, part du cycle (30 % du cycle calé) |
| cucumis_sativus | `stlevdrp` | 279.9 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (32 % du cycle calé) |
| cucumis_sativus | `stdrpmat` | 591.5 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| cucumis_sativus | `root_depth_max_m` | 0.95 | conversion | [fao56_root_depth] conv: milieu de 0.7-1.2 m |
| cucumis_sativus | `height_max_m` | 1.5 | estimé | estimé : palissé (la FAO donne 0,3 m au sol [fao56_height]) |
| cucumis_sativus | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| cucumis_sativus | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucumis_sativus | `vitircarb_per_day` | 0.015 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucumis_sativus | `rue_equiv_g_m2_day` | 64.54 | calibration | calib : rendement [dewiki_yield_usa_2023] (outil calage.py) |
| cucumis_sativus | `dureefruit_gdd` | 150.0 | estimé | estimé : concombre cueilli vert (aucune durée lue) |
| cucumis_sativus | `nboite` | 6 | estimé | estimé : nombre de compartiments |
| cucumis_sativus | `afruitpot` | 0.02 | estimé | estimé |
| cucumis_sativus | `nbinflo` | 4.0 | estimé | estimé |
| cucumis_sativus | `mass_g` | 300.0 | estimé | estimé : concombre de 25 cm |
| cucumis_sativus | `set_temp_c` | (18.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucumis_sativus | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| cucumis_sativus | `t10_c` | 0.0 | proxy | proxy : tomate |
| cucumis_sativus | `t90_c` | -4.0 | proxy | proxy : tomate |
| cucumis_sativus | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| cucurbita_maxima | `sowing_doy` | 152 | conversion | [fao56_cycle] conv: semis de juin de la FAO (1er juin) ; aucune date française lue |
| cucurbita_maxima | `density_per_m2` | 0.5 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (2 m2 par pied) |
| cucurbita_maxima | `sowing_depth_m` | 0.03 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| cucurbita_maxima | `tdmin_c` | 10.0 | proxy | proxy : courgette (tomate) |
| cucurbita_maxima | `tdmax_c` | 32.0 | estimé | estimé |
| cucurbita_maxima | `tcxstop_c` | 38.0 | estimé | estimé |
| cucurbita_maxima | `tcmin_c` | 10.0 | proxy | proxy : tdmin |
| cucurbita_maxima | `tcopt_c` | (20.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucurbita_maxima | `tcmax_c` | 38.0 | estimé | estimé |
| cucurbita_maxima | `gdd` | 40.0 | estimé | estimé : proxy courgette |
| cucurbita_maxima | `stlevlax` | 333.2 | estimé | estimé : 45 % du cycle calé (indice foliaire maximal) |
| cucurbita_maxima | `stlevflo` | 259.2 | estimé | estimé : début du remplissage de l'floraison, part du cycle (35 % du cycle calé) |
| cucurbita_maxima | `stlevdrp` | 281.4 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (38 % du cycle calé) |
| cucurbita_maxima | `stdrpmat` | 453.3 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| cucurbita_maxima | `root_depth_max_m` | 1.25 | conversion | [fao56_root_depth] conv: milieu de 1.0-1.5 m |
| cucurbita_maxima | `cover_max` | 0.95 | estimé | estimé : couverture du sol du couvert complet |
| cucurbita_maxima | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucurbita_maxima | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucurbita_maxima | `rue_equiv_g_m2_day` | 125.854 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| cucurbita_maxima | `dureefruit_gdd` | 400.0 | estimé | estimé : fruit de garde mûri sur pied (aucune durée lue) |
| cucurbita_maxima | `nboite` | 3 | estimé | estimé |
| cucurbita_maxima | `afruitpot` | 0.004 | estimé | estimé : un à deux potirons par pied (connaissance générale) |
| cucurbita_maxima | `nbinflo` | 2.0 | estimé | estimé |
| cucurbita_maxima | `mass_g` | 5000.0 | estimé | estimé : potiron de 5 kg, dans la plage « < 1 kg à > 200 kg » [frwiki_fruit_mass] |
| cucurbita_maxima | `set_temp_c` | (18.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucurbita_maxima | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| cucurbita_maxima | `t10_c` | 0.0 | proxy | proxy : tomate |
| cucurbita_maxima | `t90_c` | -4.0 | proxy | proxy : tomate |
| cucurbita_maxima | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| cucurbita_pepo | `sowing_doy` | 120 | conversion | [frwiki_sowing] conv: fin avril, dernier jour de la plage (la FAO sème en mai-juin [fao56_cycle]) |
| cucurbita_pepo | `density_per_m2` | 1.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (1 m2 par pied) |
| cucurbita_pepo | `sowing_depth_m` | 0.03 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| cucurbita_pepo | `tdmin_c` | 10.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tdmin] (plante de saison chaude ; aucun seuil lu pour les cucurbitacées) |
| cucurbita_pepo | `tdmax_c` | 32.0 | estimé | estimé |
| cucurbita_pepo | `tcxstop_c` | 38.0 | estimé | estimé |
| cucurbita_pepo | `tcmin_c` | 10.0 | proxy | proxy : tdmin |
| cucurbita_pepo | `tcopt_c` | (20.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucurbita_pepo | `tcmax_c` | 38.0 | estimé | estimé |
| cucurbita_pepo | `gdd` | 40.0 | estimé | estimé : aucune durée de levée lue (proxy de l'ordre du concombre) |
| cucurbita_pepo | `stlevlax` | 124.5 | estimé | estimé : 45 % du cycle calé (indice foliaire maximal) |
| cucurbita_pepo | `stlevflo` | 83.0 | estimé | estimé : début du remplissage de l'floraison, part du cycle (30 % du cycle calé) |
| cucurbita_pepo | `stlevdrp` | 88.5 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (32 % du cycle calé) |
| cucurbita_pepo | `stdrpmat` | 183.0 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| cucurbita_pepo | `root_depth_max_m` | 0.8 | conversion | [fao56_root_depth] conv: milieu de 0.6-1.0 m |
| cucurbita_pepo | `cover_max` | 0.9 | estimé | estimé : couverture du sol du couvert complet |
| cucurbita_pepo | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucurbita_pepo | `vitircarb_per_day` | 0.015 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| cucurbita_pepo | `rue_equiv_g_m2_day` | 125.854 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| cucurbita_pepo | `dureefruit_gdd` | 100.0 | estimé | estimé : courgette cueillie jeune, une semaine après la floraison (aucune durée lue) |
| cucurbita_pepo | `nboite` | 6 | estimé | estimé : nombre de compartiments |
| cucurbita_pepo | `afruitpot` | 0.02 | estimé | estimé |
| cucurbita_pepo | `nbinflo` | 3.0 | estimé | estimé |
| cucurbita_pepo | `mass_g` | 250.0 | estimé | estimé : courgette cueillie à 20 cm |
| cucurbita_pepo | `set_temp_c` | (18.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| cucurbita_pepo | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| cucurbita_pepo | `t10_c` | 0.0 | proxy | proxy : tomate |
| cucurbita_pepo | `t90_c` | -4.0 | proxy | proxy : tomate |
| cucurbita_pepo | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| daucus_carota | `vernalisation.tfroid_c` | 5.5 | conversion | [dewiki_vernalisation] conv: milieu de 1-10 °C |
| daucus_carota | `vernalisation.ampfroid_c` | 4.5 | conversion | [dewiki_vernalisation] conv: demi-largeur de 1-10 °C |
| daucus_carota | `vernalisation.jvc_days` | 40.0 | estimé | estimé : aucun nombre de jours lu |
| daucus_carota | `sowing_doy` | 75 | conversion | [fao56_cycle] conv: mi-mars (semis de février-mars de la FAO), dans la plage [civam_sowing] |
| daucus_carota | `density_per_m2` | 80.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (rangs de 25 cm, 5 cm sur le rang) |
| daucus_carota | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| daucus_carota | `tdmin_c` | 4.4 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| daucus_carota | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| daucus_carota | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| daucus_carota | `tcmin_c` | 4.4 | proxy | proxy : tdmin |
| daucus_carota | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| daucus_carota | `gdd` | 109.2 | calibration | calib : levée en 7 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| daucus_carota | `stlevlax` | 757.9 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| daucus_carota | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| daucus_carota | `stlevdrp` | 454.7 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé) |
| daucus_carota | `stdrpmat` | 1054.8 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| daucus_carota | `root_depth_max_m` | 0.75 | conversion | [fao56_root_depth] conv: milieu de 0.5-1.0 m |
| daucus_carota | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| daucus_carota | `irmax` | 0.75 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| daucus_carota | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| daucus_carota | `rue_equiv_g_m2_day` | 80.13 | calibration | calib : rendement [frwiki_yield_france_2017] (outil calage.py) |
| daucus_carota | `to_flower_gdd` | 600.0 | estimé | estimé |
| daucus_carota | `to_seed_gdd` | 700.0 | estimé | estimé |
| daucus_carota | `stalk_height_m` | 1.2 | estimé | estimé : hampe florale |
| daucus_carota | `vernalisation_after_gdd` | 600.0 | estimé | estimé : phase juvénile [dewiki_vernalisation] (« après la phase juvénile », durée non lue) |
| lactuca_sativa | `sowing_doy` | 91 | conversion | [fao56_cycle] conv: semis d'avril de la FAO (1er avril), dans la plage [civam_sowing] |
| lactuca_sativa | `density_per_m2` | 11.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (30 x 30 cm) |
| lactuca_sativa | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| lactuca_sativa | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| lactuca_sativa | `tcmin_c` | 3.5 | proxy | proxy : tdmin [stics_tdmin] |
| lactuca_sativa | `tcopt_c` | (12.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| lactuca_sativa | `tcmax_c` | 30.0 | proxy | proxy : tdmax [stics_tdmax] |
| lactuca_sativa | `gdd` | 54.9 | calibration | calib : levée en 3 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| lactuca_sativa | `stlevflo` | 0.0 | choix | pas de floraison dans le cycle récolté |
| lactuca_sativa | `stlevdrp` | 0.0 | choix | organe récolté : la plante entière, depuis la levée |
| lactuca_sativa | `stdrpmat` | 696.4 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| lactuca_sativa | `root_depth_max_m` | 0.4 | conversion | [fao56_root_depth] conv: milieu de 0,3-0,5 m |
| lactuca_sativa | `cover_max` | 0.9 | estimé | estimé : couverture du sol du couvert complet |
| lactuca_sativa | `irmax` | 1.0 | choix | la tête entière est récoltée (estimé) |
| lactuca_sativa | `vitircarb_per_day` | 1.0 | estimé | estimé : sans objet (récolte de la plante entière) |
| lactuca_sativa | `rue_equiv_g_m2_day` | 63.102 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| lactuca_sativa | `tdebgel_c` | 0.0 | estimé | estimé : début des dégâts 1 °C au-dessus de t10 |
| lathyrus_oleraceus | `sowing_doy` | 121 | conversion | [fao56_cycle] conv: semis de mai de la FAO (1er mai), dans la plage [civam_sowing], sol à 10 °C au moins [enwiki_sowing_soil_temp] |
| lathyrus_oleraceus | `density_per_m2` | 80.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| lathyrus_oleraceus | `sowing_depth_m` | 0.04 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| lathyrus_oleraceus | `tcxstop_c` | 30.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| lathyrus_oleraceus | `tcmin_c` | 0.0 | proxy | proxy : tdmin |
| lathyrus_oleraceus | `gdd` | 109.2 | calibration | calib : levée en 7 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| lathyrus_oleraceus | `stlevlax` | 729.4 | estimé | estimé : 55 % du cycle calé (indice foliaire maximal) |
| lathyrus_oleraceus | `stlevdrp` | 780.0 | estimé | estimé : début du remplissage des graines 100 °C·j après la floraison |
| lathyrus_oleraceus | `stdrpmat` | 534.5 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| lathyrus_oleraceus | `root_depth_max_m` | 0.8 | conversion | [fao56_root_depth] conv: milieu de 0.6-1.0 m |
| lathyrus_oleraceus | `cover_max` | 0.9 | estimé | estimé : couverture du sol du couvert complet |
| lathyrus_oleraceus | `rue_equiv_g_m2_day` | 14.11 | calibration | calib : rendement [frwiki_yield_france_2006] (outil calage.py) |
| lathyrus_oleraceus | `residue_share` | 0.3 | estimé | estimé : part de l'azote laissée par les pailles et racines |
| lathyrus_oleraceus | `fixmax_kg_ha_day` | 5.0 | estimé | estimé : fixation journalière maximale (aucune valeur STICS lue) |
| lathyrus_oleraceus | `start_gdd` | 150.0 | estimé | estimé : nodosités actives après la levée |
| lathyrus_oleraceus | `end_gdd` | 1100.0 | estimé | estimé : sénescence des nodosités au remplissage |
| lathyrus_oleraceus | `inhibition_n_kg_ha` | 100.0 | estimé | estimé : azote minéral qui inhibe la fixation (fxn, forme stylisée) |
| ocimum_basilicum | `sowing_doy` | 146 | conversion | [frwiki_transplanting] conv: milieu de la plage 21-31 mai |
| ocimum_basilicum | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| ocimum_basilicum | `density_per_m2` | 16.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (25 x 25 cm) |
| ocimum_basilicum | `sowing_depth_m` | 0.005 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| ocimum_basilicum | `tdmin_c` | 12.0 | proxy | proxy : seuil de croissance [dewiki_growth_min] |
| ocimum_basilicum | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| ocimum_basilicum | `tcxstop_c` | 38.0 | estimé | estimé |
| ocimum_basilicum | `tcopt_c` | (20.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| ocimum_basilicum | `tcmax_c` | 38.0 | estimé | estimé |
| ocimum_basilicum | `tmin_c` | 11.5 | conversion | [enwiki_germination_min] conv: milieu de 9,8-13,2 °C |
| ocimum_basilicum | `topt_c` | 36.8 | conversion | [enwiki_germination_opt] conv: milieu de 34,5-39 °C |
| ocimum_basilicum | `tmax_c` | 42.0 | estimé | estimé |
| ocimum_basilicum | `gdd` | 80.0 | estimé | estimé : aucune durée de levée lue |
| ocimum_basilicum | `stlevlax` | 300.0 | estimé | estimé : 60 % du cycle calé (indice foliaire maximal) |
| ocimum_basilicum | `stlevflo` | 0.0 | choix | pincé avant floraison (non simulée) |
| ocimum_basilicum | `stlevdrp` | 0.0 | choix | feuilles récoltées |
| ocimum_basilicum | `stdrpmat` | 500.0 | estimé | estimé : aucune durée de cycle lue |
| ocimum_basilicum | `kc_ini` | 0.7 | proxy | proxy : [lactuca_sativa:fao56_kc_ini] |
| ocimum_basilicum | `kc_mid` | 1.0 | proxy | proxy : [lactuca_sativa:fao56_kc_mid] |
| ocimum_basilicum | `kc_end` | 0.95 | proxy | proxy : [lactuca_sativa:fao56_kc_end] |
| ocimum_basilicum | `depletion_p` | 0.3 | proxy | proxy : [lactuca_sativa:fao56_depletion_p] |
| ocimum_basilicum | `root_depth_max_m` | 0.4 | proxy | proxy : laitue |
| ocimum_basilicum | `height_max_m` | 0.4 | conversion | [frwiki_height] conv: milieu de 20-60 cm |
| ocimum_basilicum | `cover_max` | 0.8 | estimé | estimé : couverture du sol du couvert complet |
| ocimum_basilicum | `irmax` | 0.6 | estimé | estimé |
| ocimum_basilicum | `vitircarb_per_day` | 1.0 | choix | sans objet |
| ocimum_basilicum | `rue_equiv_g_m2_day` | 63.102 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| ocimum_basilicum | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| ocimum_basilicum | `t10_c` | 0.0 | proxy | proxy : tomate |
| ocimum_basilicum | `t90_c` | -4.0 | proxy | proxy : tomate |
| ocimum_basilicum | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| pastinaca_sativa | `sowing_doy` | 75 | conversion | [civam_sowing] conv: mi-mars, dans les plages [civam_sowing] et [frwiki_sowing] |
| pastinaca_sativa | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| pastinaca_sativa | `sowing_depth_m` | 0.015 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| pastinaca_sativa | `tdmin_c` | 1.7 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| pastinaca_sativa | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| pastinaca_sativa | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| pastinaca_sativa | `tcmin_c` | 1.7 | proxy | proxy : tdmin |
| pastinaca_sativa | `tcopt_c` | (12.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| pastinaca_sativa | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| pastinaca_sativa | `gdd` | 232.4 | calibration | calib : levée en 14 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| pastinaca_sativa | `stlevlax` | 624.5 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| pastinaca_sativa | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| pastinaca_sativa | `stlevdrp` | 374.7 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé) |
| pastinaca_sativa | `stdrpmat` | 866.5 | calibration | calib : cycle du semis à la récolte calé sur [frwiki_sowing] (120 j, climat de Rennes ; outil crop_calib) |
| pastinaca_sativa | `root_depth_max_m` | 0.75 | conversion | [fao56_root_depth] conv: milieu de 0.5-1.0 m |
| pastinaca_sativa | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| pastinaca_sativa | `irmax` | 0.75 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| pastinaca_sativa | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| pastinaca_sativa | `rue_equiv_g_m2_day` | 109.88 | calibration | calib : rendement [dewiki_yield] (outil calage.py) |
| petroselinum_crispum | `sowing_doy` | 91 | conversion | [civam_sowing] conv: 1er avril, début de la plage |
| petroselinum_crispum | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| petroselinum_crispum | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| petroselinum_crispum | `tdmin_c` | 4.4 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| petroselinum_crispum | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| petroselinum_crispum | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| petroselinum_crispum | `tcmin_c` | 4.4 | proxy | proxy : tdmin |
| petroselinum_crispum | `tcopt_c` | (12.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| petroselinum_crispum | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| petroselinum_crispum | `gdd` | 218.4 | calibration | calib : levée en 14 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| petroselinum_crispum | `stlevlax` | 420.0 | estimé | estimé : 60 % du cycle calé (indice foliaire maximal) |
| petroselinum_crispum | `stlevflo` | 0.0 | choix | pas de floraison la 1re année |
| petroselinum_crispum | `stlevdrp` | 0.0 | choix | feuilles récoltées depuis la levée |
| petroselinum_crispum | `stdrpmat` | 700.0 | estimé | estimé : aucune durée de cycle lue (le persil se récolte toute l'année [civam_harvest]) |
| petroselinum_crispum | `kc_ini` | 0.7 | proxy | proxy : [lactuca_sativa:fao56_kc_ini] |
| petroselinum_crispum | `kc_mid` | 1.0 | proxy | proxy : [lactuca_sativa:fao56_kc_mid] |
| petroselinum_crispum | `kc_end` | 0.95 | proxy | proxy : [lactuca_sativa:fao56_kc_end] |
| petroselinum_crispum | `depletion_p` | 0.3 | proxy | proxy : [lactuca_sativa:fao56_depletion_p] |
| petroselinum_crispum | `root_depth_max_m` | 0.4 | proxy | proxy : laitue [lactuca_sativa:fao56_root_depth] |
| petroselinum_crispum | `height_max_m` | 0.3 | conversion | [dewiki_height] conv: bas de la plage 30-90 cm (hauteur des feuilles, la hampe monte plus haut) |
| petroselinum_crispum | `cover_max` | 0.8 | estimé | estimé : couverture du sol du couvert complet |
| petroselinum_crispum | `irmax` | 0.8 | estimé | estimé : part des feuilles coupées |
| petroselinum_crispum | `vitircarb_per_day` | 1.0 | choix | sans objet |
| petroselinum_crispum | `rue_equiv_g_m2_day` | 63.102 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| petroselinum_crispum | `tdebgel_c` | -4.0 | estimé | estimé |
| petroselinum_crispum | `t90_c` | -10.0 | estimé | estimé |
| petroselinum_crispum | `tletale_c` | -12.0 | estimé | estimé |
| phaseolus_vulgaris | `sowing_doy` | 135 | conversion | [frwiki_sowing_temp] conv: mi-mai, dans la plage [civam_sowing] |
| phaseolus_vulgaris | `density_per_m2` | 25.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| phaseolus_vulgaris | `sowing_depth_m` | 0.03 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| phaseolus_vulgaris | `tdmin_c` | 10.0 | estimé | estimé : base de développement des légumineuses de saison chaude (aucune valeur STICS lue) |
| phaseolus_vulgaris | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| phaseolus_vulgaris | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| phaseolus_vulgaris | `tcmin_c` | 10.0 | proxy | proxy : tdmin |
| phaseolus_vulgaris | `tcopt_c` | (18.0, 28.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| phaseolus_vulgaris | `tcmax_c` | 35.0 | estimé | estimé |
| phaseolus_vulgaris | `gdd` | 48.4 | calibration | calib : levée en 11 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| phaseolus_vulgaris | `stlevlax` | 186.4 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| phaseolus_vulgaris | `stlevflo` | 167.8 | estimé | estimé : début du remplissage de l'floraison, part du cycle (45 % du cycle calé) |
| phaseolus_vulgaris | `stlevdrp` | 205.1 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (55 % du cycle calé) |
| phaseolus_vulgaris | `stdrpmat` | 162.6 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| phaseolus_vulgaris | `root_depth_max_m` | 0.6 | conversion | [fao56_root_depth] conv: milieu de 0.5-0.7 m |
| phaseolus_vulgaris | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| phaseolus_vulgaris | `irmax` | 0.5 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| phaseolus_vulgaris | `vitircarb_per_day` | 0.02 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| phaseolus_vulgaris | `rue_equiv_g_m2_day` | 86.01 | calibration | calib : rendement [frwiki_yield_green_dwarf] (outil calage.py) |
| phaseolus_vulgaris | `t10_c` | -1.5 | estimé | estimé |
| phaseolus_vulgaris | `t90_c` | -4.0 | proxy | proxy : tomate |
| phaseolus_vulgaris | `tletale_c` | -5.0 | proxy | proxy : tomate |
| phaseolus_vulgaris | `demand_kg_ha` | 150.0 | estimé | estimé : besoin plus faible que le pois (rendement plus faible) ; aucune valeur lue |
| phaseolus_vulgaris | `residue_share` | 0.3 | estimé | estimé |
| phaseolus_vulgaris | `fixmax_kg_ha_day` | 5.0 | estimé | estimé : fixation journalière maximale (aucune valeur STICS lue) |
| phaseolus_vulgaris | `start_gdd` | 100.0 | estimé | estimé |
| phaseolus_vulgaris | `end_gdd` | 700.0 | estimé | estimé |
| phaseolus_vulgaris | `inhibition_n_kg_ha` | 100.0 | estimé | estimé : azote minéral qui inhibe la fixation (fxn, forme stylisée) |
| raphanus_sativus | `sowing_doy` | 75 | conversion | [fao56_cycle] conv: mi-mars (semis de mars-avril de la FAO), dans la plage [civam_sowing] |
| raphanus_sativus | `density_per_m2` | 100.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (rangs de 20 cm, 5 cm sur le rang) |
| raphanus_sativus | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| raphanus_sativus | `tdmin_c` | 4.4 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| raphanus_sativus | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| raphanus_sativus | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| raphanus_sativus | `tcmin_c` | 4.4 | proxy | proxy : tdmin |
| raphanus_sativus | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| raphanus_sativus | `gdd` | 62.4 | calibration | calib : levée en 4 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| raphanus_sativus | `stlevlax` | 88.0 | estimé | estimé : 60 % du cycle calé (indice foliaire maximal) |
| raphanus_sativus | `stlevflo` | 0.0 | choix | récolté avant la montée |
| raphanus_sativus | `stlevdrp` | 44.0 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (30 % du cycle calé) |
| raphanus_sativus | `stdrpmat` | 99.5 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| raphanus_sativus | `root_depth_max_m` | 0.4 | conversion | [fao56_root_depth] conv: milieu de 0.3-0.5 m |
| raphanus_sativus | `cover_max` | 0.8 | estimé | estimé : couverture du sol du couvert complet |
| raphanus_sativus | `irmax` | 0.5 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| raphanus_sativus | `vitircarb_per_day` | 0.03 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| raphanus_sativus | `rue_equiv_g_m2_day` | 95.007 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| solanum_lycopersicum | `sowing_doy` | 121 | conversion | [frwiki_transplanting] et [civam_transplanting] conv: plantation au 1er mai |
| solanum_lycopersicum | `transplant_dev_gdd` | 0.0 | choix | STICS compte depuis la plantation (ilev) [stics_lev_flo] |
| solanum_lycopersicum | `density_per_m2` | 2.5 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (80 x 50 cm) |
| solanum_lycopersicum | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| solanum_lycopersicum | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| solanum_lycopersicum | `gdd` | 80.0 | calibration | calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| solanum_lycopersicum | `stlevlax` | 538.6 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| solanum_lycopersicum | `stdrpmat` | 771.7 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| solanum_lycopersicum | `kc_end` | 0.8 | conversion | [fao56_kc_end] conv: milieu de 0.7-0.9 |
| solanum_lycopersicum | `root_depth_max_m` | 1.1 | conversion | [fao56_root_depth] conv: milieu de 0.7-1.5 m |
| solanum_lycopersicum | `cover_max` | 0.85 | estimé | estimé : couverture du sol du couvert complet |
| solanum_lycopersicum | `irmax` | 0.7 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| solanum_lycopersicum | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| solanum_lycopersicum | `rue_equiv_g_m2_day` | 220.82 | calibration | calib : rendement [frwiki_yield_south_europe] (outil calage.py) |
| solanum_lycopersicum | `nboite` | 6 | estimé | estimé : nombre de compartiments |
| solanum_lycopersicum | `mass_g` | 100.0 | estimé | estimé : tomate ronde moyenne (aucune masse lue) |
| solanum_lycopersicum | `set_temp_c` | (15.0, 25.0) | proxy | proxy : optimum de croissance [frwiki_growth_temp_opt] |
| solanum_melongena | `sowing_doy` | 152 | conversion | [civam_transplanting] conv: plantation au 1er juin ; minimale à 10 °C [frwiki_transplant_min_temp] |
| solanum_melongena | `transplant_dev_gdd` | 0.0 | choix | le développement est compté depuis la plantation |
| solanum_melongena | `density_per_m2` | 2.5 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| solanum_melongena | `sowing_depth_m` | 0.01 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| solanum_melongena | `tdmax_c` | 30.0 | proxy | proxy : tomate |
| solanum_melongena | `tcopt_c` | (22.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| solanum_melongena | `gdd` | 35.2 | calibration | calib : levée en 8 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| solanum_melongena | `stlevlax` | 489.7 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| solanum_melongena | `stlevflo` | 270.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_lev_flo] |
| solanum_melongena | `stlevdrp` | 300.0 | proxy | proxy : tomate |
| solanum_melongena | `stdrpmat` | 674.6 | calibration | calib : cycle du semis à la récolte calé sur [civam_harvest] (121 j, climat de Rennes ; outil crop_calib) |
| solanum_melongena | `root_depth_max_m` | 0.95 | conversion | [fao56_root_depth] conv: milieu de 0.7-1.2 m |
| solanum_melongena | `cover_max` | 0.8 | estimé | estimé : couverture du sol du couvert complet |
| solanum_melongena | `irmax` | 0.6 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| solanum_melongena | `vitircarb_per_day` | 0.012 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| solanum_melongena | `rue_equiv_g_m2_day` | 92.2 | calibration | calib : rendement [frwiki_yield_france] (outil calage.py) |
| solanum_melongena | `dureefruit_gdd` | 655.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_dureefruit] |
| solanum_melongena | `nboite` | 6 | estimé | estimé : nombre de compartiments |
| solanum_melongena | `afruitpot` | 0.4 | proxy | proxy : tomate (afruitpot 0,4) [solanum_lycopersicum:stics_nbinflo] |
| solanum_melongena | `nbinflo` | 6.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_nbinflo] |
| solanum_melongena | `mass_g` | 250.0 | estimé | estimé : aubergine moyenne (aucune masse lue) |
| solanum_melongena | `set_temp_c` | (18.0, 30.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| solanum_melongena | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| solanum_melongena | `t10_c` | 0.0 | proxy | proxy : tomate |
| solanum_melongena | `t90_c` | -4.0 | proxy | proxy : tomate |
| solanum_melongena | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| solanum_tuberosum | `sowing_doy` | 91 | conversion | [fao56_cycle] conv: plantation d'avril de la FAO (1er avril), dans la plage [civam_transplanting] |
| solanum_tuberosum | `density_per_m2` | 4.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue (75 x 33 cm) |
| solanum_tuberosum | `sowing_depth_m` | 0.08 | estimé | estimé : profondeur de semis usuelle (connaissance générale) (tubercule de semence) |
| solanum_tuberosum | `tcxstop_c` | 30.0 | proxy | proxy : arrêt de croissance au-delà de 30 °C [dewiki_growth_limits] |
| solanum_tuberosum | `tmin_c` | 2.0 | proxy | proxy : base de développement [stics_tdmin] (croissance des germes ; planter en sol à 8 °C au moins [dewiki_planting_soil_temp]) |
| solanum_tuberosum | `topt_c` | 18.0 | proxy | proxy : optimum de croissance [dewiki_growth_temp_opt] |
| solanum_tuberosum | `gdd` | 150.0 | estimé | estimé : levée des tubercules de semence (aucune durée lue) |
| solanum_tuberosum | `stlevlax` | 938.0 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| solanum_tuberosum | `stlevflo` | 0.0 | choix | floraison non simulée |
| solanum_tuberosum | `stdrpmat` | 1412.7 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| solanum_tuberosum | `root_depth_max_m` | 0.5 | conversion | [fao56_root_depth] conv: milieu de 0.4-0.6 m |
| solanum_tuberosum | `cover_max` | 0.95 | estimé | estimé : couverture du sol du couvert complet |
| solanum_tuberosum | `rue_equiv_g_m2_day` | 58.35 | calibration | calib : rendement [dewiki_yield_germany] (outil calage.py) |
| solanum_tuberosum | `soil_limits_c` | (10.0, 30.0) | proxy | proxy : limites de croissance de la plante [dewiki_growth_limits] |
| solanum_tuberosum | `tdebgel_c` | 0.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_frost_veg] |
| solanum_tuberosum | `t10_c` | 0.0 | proxy | proxy : tomate |
| solanum_tuberosum | `t90_c` | -4.0 | proxy | proxy : tomate |
| solanum_tuberosum | `tletale_c` | -5.0 | proxy | proxy : tomate [solanum_lycopersicum:stics_tletale] |
| spinacia_oleracea | `sowing_doy` | 60 | conversion | [civam_sowing] conv: 1er mars, dans la plage février-avril |
| spinacia_oleracea | `density_per_m2` | 30.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| spinacia_oleracea | `sowing_depth_m` | 0.02 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| spinacia_oleracea | `tdmin_c` | 1.7 | proxy | proxy : température minimale de germination (Harrington), faute de seuil de développement publié [harrington_germ_min] |
| spinacia_oleracea | `tdmax_c` | 30.0 | estimé | estimé : tdmax de la laitue et de la tomate dans STICS (30 °C), aucune valeur lue pour l'espèce |
| spinacia_oleracea | `tcxstop_c` | 35.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| spinacia_oleracea | `tcmin_c` | 1.7 | proxy | proxy : tdmin |
| spinacia_oleracea | `tcopt_c` | (10.0, 20.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| spinacia_oleracea | `tcmax_c` | 30.0 | proxy | proxy : tdmax |
| spinacia_oleracea | `gdd` | 109.8 | calibration | calib : levée en 6 j à 20 °C [harrington_emergence_20c] : (min(20, topt) - tmin) x jours |
| spinacia_oleracea | `stlevlax` | 465.8 | estimé | estimé : 60 % du cycle calé (indice foliaire maximal) |
| spinacia_oleracea | `stlevflo` | 0.0 | choix | pas de floraison dans le cycle récolté |
| spinacia_oleracea | `stlevdrp` | 0.0 | choix | plante entière récoltée |
| spinacia_oleracea | `stdrpmat` | 768.1 | calibration | calib : cycle du semis à la récolte calé sur [civam_harvest] (90 j, climat de Rennes ; outil crop_calib) |
| spinacia_oleracea | `root_depth_max_m` | 0.4 | conversion | [fao56_root_depth] conv: milieu de 0,3-0,5 m |
| spinacia_oleracea | `cover_max` | 0.9 | estimé | estimé : couverture du sol du couvert complet |
| spinacia_oleracea | `irmax` | 1.0 | choix | rosette entière récoltée (estimé) |
| spinacia_oleracea | `vitircarb_per_day` | 1.0 | choix | sans objet |
| spinacia_oleracea | `rue_equiv_g_m2_day` | 63.102 | proxy | proxy : moyenne des efficiences calées des espèces au même organe récolté (feuilles et pommes : le poireau) ; aucun rendement lu pour l'espèce (outil calage.py) |
| vicia_faba | `density_per_m2` | 20.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| vicia_faba | `sowing_depth_m` | 0.05 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| vicia_faba | `tdmin_c` | 2.5 | proxy | proxy : germination dès 2-3 °C [dewiki_germination_min] |
| vicia_faba | `tdmax_c` | 25.0 | proxy | proxy : pois [lathyrus_oleraceus:stics_tdmax] |
| vicia_faba | `tcxstop_c` | 30.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| vicia_faba | `tcmin_c` | 2.5 | proxy | proxy : tdmin |
| vicia_faba | `tcmax_c` | 30.0 | estimé | estimé |
| vicia_faba | `tmin_c` | 2.5 | conversion | [dewiki_germination_min] conv: milieu de 2-3 °C |
| vicia_faba | `topt_c` | 20.0 | estimé | estimé |
| vicia_faba | `tmax_c` | 30.0 | estimé | estimé |
| vicia_faba | `gdd` | 150.0 | estimé | estimé : aucune durée de levée lue |
| vicia_faba | `stlevlax` | 461.3 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| vicia_faba | `stlevflo` | 507.4 | estimé | estimé : début du remplissage de l'floraison, part du cycle (55 % du cycle calé) |
| vicia_faba | `stlevdrp` | 599.7 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (65 % du cycle calé) |
| vicia_faba | `stdrpmat` | 317.8 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle_autumn] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| vicia_faba | `root_depth_max_m` | 0.6 | conversion | [fao56_root_depth] conv: milieu de 0.5-0.7 m |
| vicia_faba | `cover_max` | 0.9 | estimé | estimé : couverture du sol du couvert complet |
| vicia_faba | `irmax` | 0.5 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| vicia_faba | `vitircarb_per_day` | 0.02 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| vicia_faba | `rue_equiv_g_m2_day` | 29.96 | calibration | calib : rendement [dewiki_seed_yield] (outil calage.py) |
| vicia_faba | `tdebgel_c` | -4.0 | proxy | proxy : pois [lathyrus_oleraceus:frwiki_flower_frost], fève « bonne résistance au gel » [dewiki_vernalisation] |
| vicia_faba | `t10_c` | -5.0 | proxy | proxy : pois |
| vicia_faba | `t90_c` | -8.0 | estimé | estimé |
| vicia_faba | `tletale_c` | -15.0 | estimé | estimé |
| vicia_faba | `demand_kg_ha` | 250.0 | proxy | proxy : pois [lathyrus_oleraceus:frwiki_n_need] |
| vicia_faba | `residue_share` | 0.45 | calibration | calib : reliquat jusqu'à 125 kg N/ha [dewiki_n_residual] (borne haute) |
| vicia_faba | `fixmax_kg_ha_day` | 5.0 | estimé | estimé : fixation journalière maximale (aucune valeur STICS lue) |
| vicia_faba | `tempnod_c` | (0.0, 15.0, 25.0, 35.0) | proxy | proxy : pois [lathyrus_oleraceus:stics_tempnod] |
| vicia_faba | `start_gdd` | 150.0 | estimé | estimé |
| vicia_faba | `end_gdd` | 1200.0 | estimé | estimé |
| vicia_faba | `inhibition_n_kg_ha` | 100.0 | estimé | estimé : azote minéral qui inhibe la fixation (fxn, forme stylisée) |
| vicia_lens | `sowing_doy` | 91 | conversion | [fao56_cycle] conv: semis d'avril de la FAO |
| vicia_lens | `density_per_m2` | 150.0 | estimé | estimé : densité de plantation usuelle au jardin (connaissance générale), aucune source lue |
| vicia_lens | `sowing_depth_m` | 0.03 | estimé | estimé : profondeur de semis usuelle (connaissance générale) |
| vicia_lens | `tdmin_c` | 0.0 | proxy | proxy : pois [lathyrus_oleraceus:stics_tdmin] |
| vicia_lens | `tdmax_c` | 25.0 | proxy | proxy : pois |
| vicia_lens | `tcxstop_c` | 30.0 | estimé | estimé : arrêt du développement 5 °C au-dessus de tdmax (aucune valeur lue) |
| vicia_lens | `tcmin_c` | 0.0 | proxy | proxy : pois |
| vicia_lens | `tcopt_c` | (15.0, 22.0) | estimé | estimé : plateau de croissance (aucun optimum lu) |
| vicia_lens | `tcmax_c` | 30.0 | estimé | estimé |
| vicia_lens | `tmin_c` | 4.4 | proxy | proxy : pois [lathyrus_oleraceus:harrington_germ_min] |
| vicia_lens | `topt_c` | 23.9 | proxy | proxy : pois |
| vicia_lens | `tmax_c` | 29.4 | proxy | proxy : pois |
| vicia_lens | `gdd` | 130.0 | proxy | proxy : pois (calage du pois) |
| vicia_lens | `stlevlax` | 1090.6 | estimé | estimé : 50 % du cycle calé (indice foliaire maximal) |
| vicia_lens | `stlevflo` | 1090.6 | estimé | estimé : début du remplissage de l'floraison, part du cycle (50 % du cycle calé) |
| vicia_lens | `stlevdrp` | 1308.7 | estimé | estimé : début du remplissage de l'organe récolté, part du cycle (60 % du cycle calé) |
| vicia_lens | `stdrpmat` | 862.9 | calibration | calib : cycle du semis à la récolte calé sur [fao56_cycle] (durée de l'entrée, climat de Rennes ; outil crop_calib) |
| vicia_lens | `root_depth_max_m` | 0.7 | conversion | [fao56_root_depth] conv: milieu de 0.6-0.8 m |
| vicia_lens | `cover_max` | 0.8 | estimé | estimé : couverture du sol du couvert complet |
| vicia_lens | `irmax` | 0.4 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| vicia_lens | `vitircarb_per_day` | 0.015 | estimé | estimé : indice de récolte et sa vitesse (aucune valeur STICS lue pour l'espèce) |
| vicia_lens | `rue_equiv_g_m2_day` | 4.8 | calibration | calib : rendement [frwiki_yield] (outil calage.py) |
| vicia_lens | `demand_kg_ha` | 120.0 | estimé | estimé : proportionné au rendement, plus faible que le pois ; aucune valeur lue |
| vicia_lens | `residue_share` | 0.3 | estimé | estimé |
| vicia_lens | `fixmax_kg_ha_day` | 5.0 | estimé | estimé : fixation journalière maximale (aucune valeur STICS lue) |
| vicia_lens | `tempnod_c` | (0.0, 15.0, 25.0, 35.0) | proxy | proxy : pois [lathyrus_oleraceus:stics_tempnod] |
| vicia_lens | `start_gdd` | 150.0 | estimé | estimé |
| vicia_lens | `end_gdd` | 1100.0 | estimé | estimé |
| vicia_lens | `inhibition_n_kg_ha` | 100.0 | estimé | estimé : azote minéral qui inhibe la fixation (fxn, forme stylisée) |
