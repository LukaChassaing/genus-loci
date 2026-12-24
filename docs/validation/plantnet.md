# Banc Pl@ntNet

Vues du jeu (scripts/vues_plantnet.sh) envoyées une à une à Pl@ntNet (scripts/banc_plantnet.py). Verdict : « espèce » = première réponse ; « espèce top 5 » = dans les cinq premières ; « genre » = la première réponse est du bon genre ; « échec » sinon. Fichier détaillé : plantnet.tsv.

| organe | vues | espèce | espèce top 5 | genre | échec | espèce top 5 ou mieux |
|---|---|---|---|---|---|---|
| fleur | 79 | 0 | 0 | 0 | 79 | 0 % |
| fruit | 81 | 1 | 0 | 3 | 77 | 1 % |
| feuille | 106 | 1 | 0 | 1 | 104 | 1 % |
| port | 130 | 0 | 0 | 2 | 128 | 0 % |
| ecorce | 70 | 2 | 2 | 1 | 65 | 6 % |

## Par espèce

| espèce | fleur | fruit | feuille | port | ecorce |
|---|---|---|---|---|---|
| *Abies alba* (`abies_alba`) |  |  | échec<br>*Asparagus cochinchinensis* | échec<br>*Ginkgo biloba* | échec<br>*Euphorbia tirucalli* |
| *Acer cappadocicum* (`acer_cappadocicum`) | échec<br>*Parkinsonia aculeata* | échec<br>*Zizania latifolia* | échec<br>*Terminalia superba* | échec<br>*Ferulago galbanifera* | échec<br>*Zelkova serrata* |
| *Acer macrophyllum* (`acer_macrophyllum`) | échec<br>*Helianthus giganteus* | échec<br>*Forestiera acuminata* | échec<br>*Triadica cochinchinensis* | échec<br>*Betula pendula* | échec<br>*Swartzia panacoco* |
| *Acer platanoides* (`acer_platanoides`) | échec<br>*Helianthus giganteus* | échec<br>*Histiopteris incisa* | échec<br>*Bursera graveolens* | échec<br>*Ginkgo biloba* | échec (20)<br>*Tectona grandis* |
| *Acer pseudoplatanus* (`acer_pseudoplatanus`) | échec<br>*Diphysa americana* | échec<br>*Bursera graveolens* | échec<br>*Zizania aquatica* | échec<br>*Equisetum sylvaticum* | échec<br>*Leptobalanus apetalus* |
| *Acer rubrum* (`acer_rubrum`) | échec (18)<br>*Cordia dodecandra* | échec<br>*Bursera graveolens* | échec<br>*Bursera graveolens* | échec<br>*Betula pendula* | échec<br>*Robinia viscosa* |
| *Aesculus chinensis* (`aesculus_chinensis`) | échec<br>*Didymocheton bijugus* | échec<br>*Plerandra elegantissima* | échec<br>*Ilex mucronata* | échec<br>*Terminalia mantaly* | échec<br>*Diospyros whitei* |
| *Aesculus hippocastanum* (`aesculus_hippocastanum`) | échec<br>*Tabebuia heterophylla* | échec<br>*Cardiospermum corindum* | échec<br>*Vepris lanceolata* | échec<br>*Alnus glutinosa* | échec<br>*Lophira lanceolata* |
| *Aesculus × carnea* (`aesculus_carnea`) | échec<br>*Tabebuia heterophylla* | échec<br>*Sesbania herbacea* | échec<br>*Sesbania herbacea* | échec<br>*Terminalia mantaly* | échec<br>*Roystonea regia* |
| *Allium ampeloprasum* (`allium_ampeloprasum`) |  |  |  | échec<br>*Typha angustifolia* |  |
| *Allium cepa* (`allium_cepa`) |  |  |  | échec<br>*Juncus effusus* |  |
| *Allium sativum* (`allium_sativum`) |  |  |  | échec<br>*Dracaena bacularis* |  |
| *Alnus cordata* (`alnus_cordata`) | échec<br>*Heliotropium steudneri* | échec<br>*Vicia dumetorum* | échec<br>*Erythrina variegata* | échec<br>*Pelargonium crispum* | échec<br>*Dracaena fragrans* |
| *Alnus incana* (`alnus_incana`) | échec<br>*Limnanthes douglasii* | échec<br>*Amelanchier canadensis* | échec<br>*Gliricidia sepium* | échec<br>*Quercus palustris* | échec<br>*Zelkova serrata* |
| *Beta vulgaris* (`beta_vulgaris`) |  |  |  | échec<br>*Acorus calamus* |  |
| *Betula pendula* (`betula_pendula`) |  | échec<br>*Amelanchier canadensis* | échec<br>*Zelkova serrata* | échec<br>*Acer platanoides* | genre (7)<br>*Betula utilis* |
| *Brassica oleracea* (`brassica_oleracea`) |  |  |  | échec<br>*Nymphaea nouchali* |  |
| *Brassica rapa* (`brassica_rapa`) |  |  |  | échec<br>*Acorus calamus* |  |
| *Capsicum annuum* (`capsicum_annuum`) |  |  |  | échec<br>*Polygonatum biflorum* |  |
| *Carpinus betulus* (`carpinus_betulus`) |  | échec<br>*Juglans nigra* | échec<br>*Erythrina variegata* | échec<br>*Quercus palustris* | échec<br>*Catostemma fragrans* |
| *Carya ovata* (`carya_ovata`) |  |  | échec<br>*Ficus insipida* | échec<br>*Lophira alata* | échec<br>*Phragmites australis* |
| *Castanea sativa* (`castanea_sativa`) | échec<br>*Solanum jasminoides* | échec<br>*Ceiba pentandra* | échec<br>*Zanthoxylum armatum* | échec<br>*Quercus palustris* | échec<br>*Hesperocyparis macrocarpa* |
| *Ceiba speciosa* (`ceiba_speciosa`) | échec<br>*Sabatia stellaris* | échec<br>*Cardiospermum halicacabum* | échec<br>*Bursera graveolens* | échec<br>*Ginkgo biloba* | échec<br>*Dracaena fragrans* |
| *Celtis australis* (`celtis_australis`) |  | échec<br>*Ficus insipida* | échec<br>*Ficus insipida* | échec<br>*Quercus palustris* | échec<br>*Zelkova serrata* |
| *Cercidiphyllum japonicum* (`cercidiphyllum_japonicum`) | échec<br>*Paracarphalea kirondron* | échec<br>*Hevea brasiliensis* | échec<br>*Euphorbia schlechtendalii* | échec<br>*Swietenia mahagoni* | échec<br>*Quercus petraea* |
| *Corylus avellana* (`corylus_avellana`) | échec<br>*Artedia squamata* | échec<br>*Pteroceltis tatarinowii* | échec<br>*Astronium graveolens* | échec<br>*Polyscias fruticosa* | échec<br>*Vachellia nilotica* |
| *Cucumis melo* (`cucumis_melo`) |  |  |  | échec<br>*Oxalis latifolia* |  |
| *Cucumis sativus* (`cucumis_sativus`) |  |  |  | échec<br>*Oxalis latifolia* |  |
| *Cucurbita maxima* (`cucurbita_maxima`) |  |  |  | échec<br>*Millettia laurentii* |  |
| *Cucurbita pepo* (`cucurbita_pepo`) |  |  |  | échec<br>*Nelumbo nucifera* |  |
| *Daucus carota* (`daucus_carota`) |  |  |  | échec<br>*Acorus calamus* |  |
| *Fagus sylvatica* (`fagus_sylvatica`) |  |  | échec<br>*Erythrina variegata* | échec<br>*Pelargonium crispum* | échec<br>*Betula utilis* |
| *Firmiana simplex* (`firmiana_simplex`) | échec<br>*Potentilla recta* | échec<br>*Sesbania herbacea* | échec<br>*Ailanthus excelsa* | échec<br>*Terminalia mantaly* | échec (13)<br>*Pseudobombax ellipticum* |
| *Fragaria × ananassa* (`fragaria_ananassa`) | échec<br>*Zelkova serrata* | échec<br>*Hippomane mancinella* | échec<br>*Gliricidia sepium* | échec<br>*Ruscus aculeatus* |  |
| *Fraxinus excelsior* (`fraxinus_excelsior`) | échec<br>*Convolvulus dorycnium* | échec<br>*Pogonatherum paniceum* | échec<br>*Erythrina crista-galli* | genre (6)<br>*Fraxinus angustifolia* | échec<br>*Liriodendron tulipifera* |
| *Juglans ailantifolia* (`juglans_ailantifolia`) | échec<br>*Ficus insipida* | échec<br>*Ficus insipida* | échec<br>*Ficus insipida* | échec<br>*Fraxinus angustifolia* | échec<br>*Taxodium distichum* |
| *Juglans nigra* (`juglans_nigra`) | échec<br>*Fraxinus caroliniana* | échec<br>*Fraxinus caroliniana* | échec<br>*Erythrina crista-galli* | échec<br>*Symphonia globulifera* | échec<br>*Byrsonima altissima* |
| *Juglans regia* (`juglans_regia`) | échec<br>*Cyrtophyllum fragrans* | échec<br>*Ginkgo biloba* | échec<br>*Erythrina crista-galli* | échec<br>*Fraxinus angustifolia* | échec<br>*Liriodendron tulipifera* |
| *Lactuca sativa* (`lactuca_sativa`) |  |  |  | échec<br>*Tulipa gesneriana* |  |
| *Larix decidua* (`larix_decidua`) | échec<br>*Tabebuia rosea* | échec<br>*Delonix regia* | échec<br>*Erythrina poeppigiana* | échec<br>*Descurainia sophia* | échec<br>*Pinus pinea* |
| *Lathyrus oleraceus* (`lathyrus_oleraceus`) |  |  |  | échec (19)<br>*Cannabis sativa* |  |
| *Liquidambar styraciflua* (`liquidambar_styraciflua`) | échec<br>*Handroanthus heptaphyllus* | échec<br>*Azadirachta indica* | échec<br>*Bursera graveolens* | échec<br>*Ferulago galbanifera* | échec<br>*Byrsonima altissima* |
| *Liriodendron tulipifera* (`liriodendron_tulipifera`) | échec<br>*Bursera graveolens* | échec<br>*Bursera graveolens* | échec<br>*Terminalia superba* | échec<br>*Ginkgo biloba* | espèce (1)<br>*Liriodendron tulipifera* |
| *Malus domestica* (`malus_domestica`) | échec<br>*Tabernaemontana amygdalifolia* | échec<br>*Blighia sapida* | échec<br>*Hevea brasiliensis* | échec<br>*Acer platanoides* | échec<br>*Vachellia nilotica* |
| *Nothofagus alpina* (`nothofagus_alpina`) |  |  | échec<br>*Zelkova serrata* | échec<br>*Quercus palustris* | échec<br>*Populus × canadensis* |
| *Nothofagus obliqua* (`nothofagus_obliqua`) |  |  | échec<br>*Gliricidia sepium* | échec<br>*Ginkgo biloba* | échec<br>*Roystonea regia* |
| *Nyssa sylvatica* (`nyssa_sylvatica`) | échec<br>*Fraxinus caroliniana* | échec<br>*Prunus virginiana* | échec<br>*Fraxinus caroliniana* | échec<br>*Lindsaea microphylla* | échec<br>*Hesperocyparis macrocarpa* |
| *Ocimum basilicum* (`ocimum_basilicum`) |  |  |  | échec<br>*Adiantum peruvianum* |  |
| *Pastinaca sativa* (`pastinaca_sativa`) |  |  |  | échec<br>*Tulipa gesneriana* |  |
| *Petroselinum crispum* (`petroselinum_crispum`) |  |  |  | échec<br>*Eleocharis acicularis* |  |
| *Phaseolus vulgaris* (`phaseolus_vulgaris`) |  |  |  | échec<br>*Cyperus papyrus* |  |
| *Picea abies* (`picea_abies`) | échec<br>*Phragmites mauritianus* | échec<br>*Bassia scoparia* | échec<br>*Taxodium distichum* | échec<br>*Ginkgo biloba* | échec<br>*Diospyros melanoxylon* |
| *Pinus pinaster* (`pinus_pinaster`) | échec<br>*Acoelorraphe wrightii* | échec<br>*Asparagus flagellaris* | échec<br>*Acoelorraphe wrightii* | échec<br>*Euphorbia stricta* | espèce top 5 (3)<br>*Pinus roxburghii* |
| *Pinus sylvestris* (`pinus_sylvestris`) | échec<br>*Delonix regia* | genre<br>*Pinus strobus* | genre<br>*Pinus merkusii* | échec<br>*Fraxinus angustifolia* | espèce top 5 (3)<br>*Pinus pinea* |
| *Platanus × hispanica* (`platanus_hispanica`) | échec<br>*Tabebuia heterophylla* | échec<br>*Lyonothamnus floribundus* | échec<br>*Bursera graveolens* | échec<br>*Fraxinus angustifolia* | espèce (1)<br>*Platanus × hispanica* |
| *Populus alba* (`populus_alba`) | échec<br>*Prunus × yedoensis* | échec<br>*Asparagus officinalis* | échec<br>*Terminalia superba* | échec<br>*Swietenia mahagoni* | échec<br>*Roystonea regia* |
| *Populus maximowiczii* (`populus_maximowiczii`) | échec<br>*Verbena tweedieana* | échec<br>*Ficus insipida* | échec<br>*Erythrina variegata* | échec<br>*Acer platanoides* | échec<br>*Platymiscium pinnatum* |
| *Populus nigra* (`populus_nigra`) | échec<br>*Prunus campanulata* |  | échec<br>*Erythrina variegata* | échec<br>*Acer platanoides* | échec<br>*Sequoiadendron giganteum* |
| *Populus × canadensis* (`populus_canadensis`) | échec<br>*Paracarphalea kirondron* |  | échec<br>*Erythrina variegata* | échec<br>*Pelargonium crispum* | échec<br>*Platymiscium pinnatum* |
| *Populus × canescens* (`populus_canescens`) | échec<br>*Hoya pubicalyx* | échec<br>*Juglans olanchana* | échec<br>*Erythrina variegata* | échec<br>*Acer platanoides* | échec<br>*Pseudobombax ellipticum* |
| *Prunus avium* (`prunus_avium`) | échec<br>*Carica papaya* | échec<br>*Amelanchier canadensis* | échec<br>*Zelkova serrata* | échec<br>*Chamaecyparis obtusa* | échec (9)<br>*Zelkova serrata* |
| *Prunus domestica* (`prunus_domestica`) | échec<br>*Cecropia latiloba* | échec<br>*Robinia hispida* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* | échec<br>*Bursera simaruba* |
| *Prunus serotina* (`prunus_serotina`) | échec<br>*Tabernaemontana amygdalifolia* | échec<br>*Aegle marmelos* | échec<br>*Fraxinus sogdiana* | échec<br>*Crataegus monogyna* | échec<br>*Isoberlinia doka* |
| *Pseudotsuga menziesii* (`pseudotsuga_menziesii`) | échec<br>*Taxodium distichum* | échec<br>*Parkinsonia aculeata* | échec<br>*Glyptostrobus pensilis* | échec<br>*Ginkgo biloba* | échec<br>*Byrsonima altissima* |
| *Pterocarya × rehderiana* (`pterocarya_rehderiana`) | échec<br>*Cochlospermum gillivraei* | échec<br>*Melia azedarach* | échec<br>*Erythrina crista-galli* | échec<br>*Quercus palustris* | échec<br>*Pseudobombax ellipticum* |
| *Pyrus communis* (`pyrus_communis`) | échec<br>*Plumeria alba* | échec<br>*Erythrina variegata* | échec<br>*Erythrina variegata* | échec<br>*Populus nigra* | échec<br>*Arundo donax* |
| *Quercus alba* (`quercus_alba`) |  |  | échec<br>*Pityrocarpa obliqua* | échec<br>*Ginkgo biloba* | échec<br>*Equisetum telmateia* |
| *Quercus canariensis* (`quercus_canariensis`) |  |  | échec<br>*Terminalia superba* | échec<br>*Polyscias fruticosa* | échec<br>*Hesperocyparis macrocarpa* |
| *Quercus castaneifolia* (`quercus_castaneifolia`) |  |  | échec<br>*Zelkova serrata* | échec<br>*Ginkgo biloba* | échec<br>*Platymiscium pinnatum* |
| *Quercus coccinea* (`quercus_coccinea`) |  |  | échec<br>*Bursera graveolens* | échec<br>*Ginkgo biloba* | échec<br>*Platymiscium pinnatum* |
| *Quercus ellipsoidalis* (`quercus_ellipsoidalis`) |  |  | échec<br>*Terminalia superba* | échec<br>*Ginkgo biloba* | échec<br>*Paulownia tomentosa* |
| *Quercus frainetto* (`quercus_frainetto`) |  |  | échec<br>*Didymocheton bijugus* | échec<br>*Ginkgo biloba* | échec<br>*Lophira lanceolata* |
| *Quercus laurifolia* (`quercus_laurifolia`) |  |  | échec<br>*Zanthoxylum armatum* | genre<br>*Quercus palustris* | échec<br>*Ginkgo biloba* |
| *Quercus macranthera* (`quercus_macranthera`) |  |  | échec<br>*Didymocheton bijugus* | échec<br>*Ginkgo biloba* | échec<br>*Robinia viscosa* |
| *Quercus muehlenbergii* (`quercus_muehlenbergii`) |  |  | échec<br>*Astronium graveolens* | échec<br>*Ginkgo biloba* | échec<br>*Ceiba speciosa* |
| *Quercus nigra* (`quercus_nigra`) |  |  | échec<br>*Gliricidia sepium* | échec<br>*Ginkgo biloba* | échec<br>*Swartzia panacoco* |
| *Quercus palustris* (`quercus_palustris`) |  |  | échec<br>*Terminalia superba* | échec<br>*Pelargonium crispum* | échec<br>*Periploca aphylla* |
| *Quercus petraea* (`quercus_petraea`) |  |  | échec<br>*Magnolia fraseri* | échec<br>*Ginkgo biloba* | échec (20)<br>*Robinia viscosa* |
| *Quercus phellos* (`quercus_phellos`) |  |  | échec<br>*Ceiba pentandra* | échec<br>*Ginkgo biloba* | échec<br>*Periploca aphylla* |
| *Quercus robur* (`quercus_robur`) |  |  | échec<br>*Terminalia superba* | échec (6)<br>*Ginkgo biloba* | échec<br>*Taxodium distichum* |
| *Quercus rubra* (`quercus_rubra`) |  |  | échec<br>*Sideroxylon foetidissimum* | échec<br>*Cryptogramma crispa* | échec<br>*Robinia viscosa* |
| *Raphanus sativus* (`raphanus_sativus`) |  |  |  | échec<br>*Acorus calamus* |  |
| *Ribes nigrum* (`ribes_nigrum`) | échec<br>*Pityrocarpa obliqua* | échec<br>*Callicarpa giraldii* | échec<br>*Thalictrum occidentale* | échec<br>*Lavandula multifida* |  |
| *Ribes rubrum* (`ribes_rubrum`) | échec<br>*Pityrocarpa obliqua* | échec<br>*Licuala grandis* | échec<br>*Thalictrum occidentale* | échec<br>*Ridolfia segetum* |  |
| *Ribes uva-crispa* (`ribes_uva_crispa`) | échec<br>*Pityrocarpa obliqua* | échec<br>*Bursera filicifolia* | échec<br>*Thalictrum occidentale* | échec<br>*Pterocarpus soyauxii* |  |
| *Rosa agrestis* (`rosa_agrestis`) | échec<br>*Ficus insipida* | échec<br>*Vitex gaumeri* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rosa arvensis* (`rosa_arvensis`) | échec<br>*Ficus insipida* | échec<br>*Ilex verticillata* | échec<br>*Zelkova serrata* | échec<br>*Asparagus densiflorus* |  |
| *Rosa canina* (`rosa_canina`) | échec<br>*Bellucia grossularioides* | échec<br>*Erythrina corallodendron* | échec<br>*Gliricidia sepium* | échec<br>*Genista monspessulana* |  |
| *Rosa corymbifera* (`rosa_corymbifera`) | échec<br>*Rhabdadenia biflora* | échec<br>*Ficus tinctoria* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rosa gallica* (`rosa_gallica`) | échec<br>*Oxalis barrelieri* | échec<br>*Erythrina variegata* | échec<br>*Erythrina variegata* | échec<br>*Adiantum raddianum* |  |
| *Rosa glauca* (`rosa_glauca`) | échec<br>*Handroanthus impetiginosus* | échec<br>*Melia azedarach* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rosa majalis* (`rosa_majalis`) | échec<br>*Heterotis rotundifolia* | genre<br>*Rosa abietina* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rosa micrantha* (`rosa_micrantha`) | échec<br>*Oxalis barrelieri* | échec<br>*Erythrina variegata* | échec<br>*Astronium graveolens* | échec<br>*Polyscias fruticosa* |  |
| *Rosa pendulina* (`rosa_pendulina`) | échec<br>*Sabatia stellaris* | échec<br>*Erythrina variegata* | échec<br>*Gliricidia sepium* | échec<br>*Lygodium japonicum* |  |
| *Rosa rubiginosa* (`rosa_rubiginosa`) | échec<br>*Tabernaemontana amygdalifolia* | échec<br>*Alyxia ruscifolia* | échec<br>*Astronium graveolens* | échec<br>*Polyscias fruticosa* |  |
| *Rosa sempervirens* (`rosa_sempervirens`) | échec<br>*Rhabdadenia biflora* | échec<br>*Citrus × microcarpa* | échec<br>*Gliricidia sepium* | échec<br>*Asparagus densiflorus* |  |
| *Rosa spinosissima* (`rosa_spinosissima`) | échec<br>*Sabatia angularis* | échec<br>*Vaccinium oxycoccos* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rosa tomentosa* (`rosa_tomentosa`) | échec<br>*Tabebuia heterophylla* | échec<br>*Vitex gaumeri* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rosa villosa* (`rosa_villosa`) | échec<br>*Ficus insipida* | échec<br>*Alyxia ruscifolia* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Rubus fruticosus* (`rubus_fruticosus`) | échec<br>*Gliricidia sepium* | échec<br>*Baptisia australis* | échec<br>*Juglans nigra* | échec<br>*Urtica membranacea* |  |
| *Rubus idaeus* (`rubus_idaeus`) | échec<br>*Gliricidia sepium* | échec<br>*Erythrina × bidwillii* | échec<br>*Gliricidia sepium* | échec<br>*Lathyrus niger* |  |
| *Salvia aethiopis* (`salvia_aethiopis`) |  |  | échec<br>*Erythrina crista-galli* | échec<br>*Erythrina crista-galli* |  |
| *Salvia argentea* (`salvia_argentea`) |  |  | échec<br>*Triadica cochinchinensis* | échec<br>*Erythrina crista-galli* |  |
| *Salvia austriaca* (`salvia_austriaca`) | échec<br>*Leucas glabrata* | échec<br>*Ruscus aculeatus* | échec<br>*Phyllanthus reticulatus* | échec<br>*Leonurus cardiaca* |  |
| *Salvia fruticosa* (`salvia_fruticosa`) | échec<br>*Rhabdadenia madida* | échec<br>*Ficus virens* | échec<br>*Erythrina crista-galli* | échec<br>*Polyscias fruticosa* |  |
| *Salvia glutinosa* (`salvia_glutinosa`) | échec<br>*Eucalyptus dalrympleana* | échec<br>*Vicia dumetorum* | échec<br>*Maprounea guianensis* | échec<br>*Robinia pseudoacacia* |  |
| *Salvia lavandulifolia* (`salvia_lavandulifolia`) | échec<br>*Iris laevigata* | genre<br>*Salvia guaranitica* | échec<br>*Pogonatherum paniceum* | échec<br>*Polyscias fruticosa* |  |
| *Salvia nemorosa* (`salvia_nemorosa`) | échec<br>*Dictamnus albus* | échec<br>*Vicia dumetorum* | échec<br>*Phyllanthus reticulatus* | échec<br>*Scutellaria altissima* |  |
| *Salvia officinalis* (`salvia_officinalis`) | échec<br>*Iris laevigata* | échec<br>*Cipura paludosa* | échec<br>*Erythrina crista-galli* | échec<br>*Ceratocapnos claviculata* |  |
| *Salvia pratensis* (`salvia_pratensis`) | échec<br>*Homalanthus novoguineensis* | échec<br>*Indigofera decora* | échec<br>*Rubia cordifolia* | échec<br>*Ruscus aculeatus* |  |
| *Salvia rosmarinus* (`salvia_rosmarinus`) | échec<br>*Eremophila polyclada* | échec<br>*Foeniculum vulgare* | échec<br>*Casuarina equisetifolia* | échec<br>*Polyscias fruticosa* |  |
| *Salvia sclarea* (`salvia_sclarea`) |  |  | échec<br>*Erythrina caffra* | échec<br>*Gliricidia sepium* |  |
| *Salvia verbenaca* (`salvia_verbenaca`) | échec<br>*Lagopsis supina* | échec<br>*Weinmannia trichosperma* | échec<br>*Quercus petraea* | échec<br>*Terminalia superba* |  |
| *Salvia verticillata* (`salvia_verticillata`) | échec<br>*Lespedeza bicolor* | échec<br>*Indigofera decora* | échec<br>*Acalypha triloba* | échec<br>*Lathyrus vernus* |  |
| *Sassafras albidum* (`sassafras_albidum`) | échec<br>*Cecropia latiloba* | échec<br>*Azadirachta indica* | échec<br>*Terminalia superba* | échec<br>*Metasequoia glyptostroboides* | échec<br>*Quercus petraea* |
| *Solanum lycopersicum* (`solanum_lycopersicum`) |  |  |  | échec<br>*Ginkgo biloba* |  |
| *Solanum melongena* (`solanum_melongena`) |  |  |  | échec<br>*Polygonatum biflorum* |  |
| *Solanum tuberosum* (`solanum_tuberosum`) |  |  |  | échec<br>*Nelumbo nucifera* |  |
| *Spathodea campanulata* (`spathodea_campanulata`) | échec<br>*Senna corymbosa* | échec<br>*Ficus insipida* | échec<br>*Ficus insipida* | échec<br>*Bertholletia excelsa* | échec<br>*Dracaena fragrans* |
| *Spinacia oleracea* (`spinacia_oleracea`) |  |  |  | échec<br>*Iris × germanica* |  |
| *Styphnolobium japonicum* (`styphnolobium_japonicum`) | échec<br>*Tabebuia heterophylla* | échec<br>*Ficus insipida* | échec<br>*Ficus insipida* | échec<br>*Fraxinus angustifolia* | échec<br>*Liriodendron tulipifera* |
| *Taxus baccata* (`taxus_baccata`) | échec<br>*Ozothamnus diosmifolius* | échec<br>*Asparagus setaceus* | échec<br>*Bassia scoparia* | échec<br>*Terminalia mantaly* | échec<br>*Euphorbia tirucalli* |
| *Tilia cordata* (`tilia_cordata`) | échec<br>*Protium panamense* | échec<br>*Erythrina variegata* | échec<br>*Gliricidia sepium* | échec<br>*Pelargonium crispum* | échec<br>*Quercus petraea* |
| *Tilia oliveri* (`tilia_oliveri`) | échec<br>*Erythrina variegata* | échec<br>*Erythrina variegata* | échec<br>*Erythrina variegata* | échec<br>*Pelargonium crispum* | échec<br>*Roystonea regia* |
| *Tilia tomentosa* (`tilia_tomentosa`) | échec<br>*Prunus × yedoensis* | échec<br>*Erythrina variegata* | échec<br>*Erythrina variegata* | échec<br>*Pelargonium crispum* | échec<br>*Liriodendron tulipifera* |
| *Vaccinium corymbosum* (`vaccinium_corymbosum`) | échec<br>*Oxalis barrelieri* | échec<br>*Erythrina goldmanii* | échec<br>*Gliricidia sepium* | échec<br>*Brickellia laciniata* |  |
| *Vaccinium myrtillus* (`vaccinium_myrtillus`) | échec<br>*Citrus × junos* | échec<br>*Zelkova serrata* | échec<br>*Gliricidia sepium* | échec<br>*Polyscias fruticosa* |  |
| *Vicia lens* (`vicia_lens`) |  |  |  | échec<br>*Juniperus chinensis* |  |
| *Vitis vinifera* (`vitis_vinifera`) | échec<br>*Haematoxylum campechianum* | échec<br>*Poitea florida* | échec<br>*Haematoxylum campechianum* | échec<br>*Nephrolepis exaltata* |  |
| *Zelkova serrata* (`zelkova_serrata`) |  | espèce (1)<br>*Zelkova serrata* | espèce (1)<br>*Zelkova serrata* | échec<br>*Ginkgo biloba* | échec (18)<br>*Pradosia huberi* |

Dates : 2026-12-23, 2026-12-24. Rendu : vignette-v1. Moteur Pl@ntNet : 2026-03-20 (7.5).
