# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 14 (1301 a 1400)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200) et volet 13 (1201 a 1300). Quatrieme volet post-millier : ces 100 monolithes (1301 a 1400, lots 131 a 140) poursuivent le programme apres-1300 confirme par Jules : recherche et indexation v2, graphiques et data-viz integres, import/export de formats v2, simulation procedurale v2 (monde vivant), IA locale v13 (robustesse et reprise), interface v8 (notifications et fils d'activite), fichiers v5 (arborescence et nettoyage), sauvegarde et reprise v3, tests v9 (validation visuelle et par proprietes) et gouvernance de transparence. A construire UNIQUEMENT apres la completetion totale des volets 1 a 13, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1300 noms des volets 1 a 13 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

Identiques au volet 1, rappel condense :

1. Gabarit : monolithe PowerShell build_mandelkraft_<nom>.ps1, param([switch]$Forcer), [Console]::OutputEncoding UTF8, $TargetDir, Write-FileUtf8 (cree les parents, n'ecrase jamais un fichier existant), here-strings GDScript en tabs, section Verification standard (ascii pur, zero walrus y compris dans les chaines via ":" + "=", accolades equilibrees, exit 1 si echec), message final [NOMKIT] termine.
2. Style GDScript : class_name XKit extends RefCounted, methode run(args) -> Dictionary retournant {ok, resultat, error}, self_test() -> Dictionary, francais sans accents, typage strict avec as, const sans constructeur de packed arrays, enums nommes, plafonds bornes partout, horloge injectable ou horodatage passe en parametre, ecritures atomiques tmp puis rename, regex compilees une seule fois, jamais de lambda multi-lignes, jamais d'attente active, jamais de class_name identique a un autoload.
3. Tests : tests/<nom>_test.gd headless, sans reseau, 6 a 9 tests, harnais SceneTree sans class_name, fin par quit(0/1), chaque test retourne true en derniere ligne.
4. Integration a chaque livraison : ajout aux $AllScripts ; depuis la base v6.57 (socle pur, plus de whitelist ni d'etape [3/3]), le chainage est automatique par _install_mandelkraft.ps1 v2.0 (script de base : execute TOUS les build_mandelkraft_*.ps1 presents, ordre alphabetique, processus separes, entree standard fermee) : l'etape (4) des entrees consiste a verifier la presence du monolithe dans le dossier du kit et son passage vert par l'installateur ; TOOLs de dispatch dans agentcorekit avec garde ResourceLoader.exists et prefixes de variables uniques par branche de match ; commande /<nom> et menu dans ui ; cles fr/en dans i18nkit ; lignes TOOL dans protocolkit et uidocs ; COMMANDS dans cmdkit.
5. Ordre d'execution : chaque monolithe s'execute APRES base, en ordre alphabetique dans la chaine de l'installateur ; patches project.godot idempotents ancre sur une ligne toujours presente (MissionControl).
6. Rituel avant livraison : here-strings apparies, accolades/crochets/parentheses equilibrees, ascii pur, zero walrus, taille < 1 024 000 octets, canvas neuf sous nom neuf mandelkraft-<nom>-v<version>, ancien canvas efface, corps byte-exact.
7. Validation finale par Jules : copier le corps sans l'entete frontmatter, regenerer dans un dossier propre, F5 sous Godot, /tests (banc), remonter uniquement les erreurs de console pour ciblage chirurgical.
8. Completetion totale d'un monolithe = les 9 criteres du volet 1 (harnais statique, tests headless verts y compris anti-toujours-vert, TOOLs branches, commande et menu ui, cles i18n, documentation uidocs et ligne TOOL, presence dans le dossier du kit et chainage installateur, savoir mis a jour, validation F5 + /tests par Jules sans regression).
9. Regle de qualite : seuls les monolithes totalement testes sont integres a un monolithe deja teste ; blocs atomiques sans troncature ; mettre a jour le savoir a chaque changement des .ps1.
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 13 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, multiselectkit, gizmotoolkit, undosessionkit, juliaanimkit, raymarchkit, audiomixkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, criteriakit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.


## Lot 131 (1301-1310) : recherche et indexation v2

### 1301. searchhubkit

Contenu : SearchHub (ai/tools/search_hub.gd) : hub de recherche : une seule boite pour fichiers, symboles, cles, reglages, rapport.
TOOLs : searchhub_open, searchhub_report. Commande : /searchhub. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (hub factice), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchpanelkit (panneau) par le hub unifie, index par ftindexkit, rang par rankfusekit.

### 1302. indexmergekit

Contenu : IndexMerge (ai/tools/index_merge.gd) : fusion d'index : plusieurs index locaux, deduplication, poids, rapport.
TOOLs : indexmerge_run, indexmerge_report. Commande : /indexmerge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ftindexkit (index texte) par la fusion, deduplication sur le principe de dedupmemkit, poids par rankfusekit.

### 1303. fuzzyfindkit

Contenu : FuzzyFind (ai/tools/fuzzy_find.gd) : recherche approximative : tolerance de frappe, classement, plafonds, rapport.
TOOLs : fuzzyfind_find, fuzzyfind_report. Commande : /fuzzyfind. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tolerances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (voisin, hub) par la tolerance, distances par statmath, classement par rankfusekit.

### 1304. scopesearchkit

Contenu : ScopeSearch (ai/tools/scope_search.gd) : portees de recherche : projet, dossier, kit, selection, rapport.
TOOLs : scopesearch_set, scopesearch_run. Commande : /scopesearch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (voisin) par les portees, perimetres par workspacekit, selection par multiselectkit (volet 12).

### 1305. searchsynkit

Contenu : SearchSyn (ai/tools/search_syn.gd) : synonymes : dictionnaire local, expansion de requete, desambiguisation, rapport.
TOOLs : searchsyn_set, searchsyn_expand. Commande : /searchsyn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dictionnaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glossarykit (glossaire) par les synonymes, expansion sur le principe de queryrewritkit, langue par langdetectkit.

### 1306. recentlistkit

Contenu : RecentList (ai/core/recent_list.gd) : recents : fichiers et commandes recents, epuration, plafonds, rapport.
TOOLs : recentlist_add, recentlist_report. Commande : /recentlist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fastnavkit (navigation) par les recents, epuration par userpurgekit (volet 12), affichage par quickrefkit.

### 1307. searchsavekit

Contenu : SearchSave (ai/tools/search_save.gd) : recherches sauvegardees : requetes nommees, parametres, partage local, rapport.
TOOLs : searchsave_save, searchsave_run. Commande : /searchsave. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (requetes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (voisin) par la persistence, stockage user:// selon les conventions, partage par profileportkit (volet 12).

### 1308. searchperfkit

Contenu : SearchPerf (ai/tools/search_perf.gd) : performance de recherche : latences, tailles d'index, seuils, rapport.
TOOLs : searchperf_run, searchperf_report. Commande : /searchperf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de profmarkkit (volet 13, zones) par la recherche, seuils par alertrulekit, budgets par budgetkit.

### 1309. indexrebuildkit

Contenu : IndexRebuild (ai/tools/index_rebuild.gd) : reconstruction d'index : reconstruction incrementale, verification, plafonds, rapport.
TOOLs : indexrebuild_run, indexrebuild_verify. Commande : /indexrebuild. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reconstructions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ftindexkit (index) par la reconstruction, verification par dataverifykit (volet 11), plafonds par runquotakit.

### 1310. searchdrillkit

Contenu : SearchDrill (ai/tools/search_drill.gd) : drill recherche : corpus massif, requetes tordues, temps cibles, rapport.
TOOLs : searchdrill_run, searchdrill_report. Commande : /searchdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et tpldrillkit (volet 13), corpus par fixturekit, temps par measurekit.

## Lot 132 (1311-1320) : graphiques et data-viz integres

### 1311. chartlinekit

Contenu : ChartLine (ai/tools/chart_line.gd) : courbes : series temporelles, axes, seuils, export, rapport.
TOOLs : chartline_plot, chartline_export. Commande : /chartline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (courbes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeserieskit (series) par le rendu, seuils par alertrulekit, export par datadumpkit (volet 12).

### 1312. chartbarkit

Contenu : ChartBar (ai/tools/chart_bar.gd) : barres : categories, empilements, tri, export, rapport.
TOOLs : chartbar_plot, chartbar_export. Commande : /chartbar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (barres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de metricdashkit (volet 13, tuiles) par les barres, tri par rankfusekit, export par datadumpkit (volet 12).

### 1313. chartpiekit

Contenu : ChartPie (ai/tools/chart_pie.gd) : camemberts : proportions, legendes, plafonds de tranches, export, rapport.
TOOLs : chartpie_plot, chartpie_export. Commande : /chartpie. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (proportions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de metricdashkit (volet 13, tuiles) par les proportions, legendes par legendkit, export par datadumpkit (volet 12).

### 1314. sparklinekit

Contenu : Sparkline (ai/tools/sparkline.gd) : micro-courbes : tendances inline, plafonds, couleurs, rapport.
TOOLs : sparkline_plot, sparkline_report. Commande : /sparkline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tendances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trendkit (tendances) par le rendu inline, couleurs par colorscalekit, emplacement par statusbarkit.

### 1315. axesscalekit

Contenu : AxesScale (ai/core/axes_scale.gd) : echelles d'axes : lineaire, logarithmique, bornes, graduations, rapport.
TOOLs : axesscale_set, axesscale_report. Commande : /axesscale. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartlinekit (voisin, courbes) par les echelles, calculs par statmath, graduations par numstylekit.

### 1316. datagridkit

Contenu : DataGrid (ai/tools/data_grid.gd) : tableaux de donnees : colonnes, tri, filtres, pagination, rapport.
TOOLs : datagrid_set, datagrid_export. Commande : /datagrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de formkit (formulaires) par les tableaux, pagination par pagerkit, export par csvflowkit.

### 1317. colormarkkit

Contenu : ColorMark (ai/tools/color_mark.gd) : marqueurs de couleur : codes par etat, accessibilite, legendes, rapport.
TOOLs : colormark_set, colormark_report. Commande : /colormark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (codes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de colorscalekit (echelles) par les marqueurs, accessibilite par colblindkit, legendes par legendkit.

### 1318. chartexportkit

Contenu : ChartExport (ai/tools/chart_export.gd) : export de graphiques : images, donnees brutes, tailles, rapport.
TOOLs : chartexport_run, chartexport_report. Commande : /chartexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartlinekit (voisin) par l'export, images par imgquantkit, donnees par datadumpkit (volet 12).

### 1319. livechartkit

Contenu : LiveChart (ai/tools/live_chart.gd) : graphiques temps reel : flux, fenetres glissantes, plafonds, rapport.
TOOLs : livechart_start, livechart_report. Commande : /livechart. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (flux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartlinekit (voisin) par le temps reel, fenetres par aggwindowkit, plafonds par backpressurekit.

### 1320. chartdrillkit

Contenu : ChartDrill (ai/tools/chart_drill.gd) : drill graphiques : series massives, rafraichissements, fuites, rapport.
TOOLs : chartdrill_run, chartdrill_report. Commande : /chartdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et perfdrillkit (volet 13), fuites par leakchasekit, budgets par budgetkit.

## Lot 133 (1321-1330) : import/export de formats v2

### 1321. gltfvalkit

Contenu : GltfVal (ai/tools/gltf_val.gd) : validation glTF : schemas, textures, maillages, rapport.
TOOLs : gltfval_check, gltfval_report. Commande : /gltfval. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de importguardkit (garde d'import) par la validation, ressources par resdepkit, tailles par packverkit.

### 1322. objlintkit

Contenu : ObjLint (ai/tools/obj_lint.gd) : lint OBJ : geometrie, normales, tailles, rapport.
TOOLs : objlint_run, objlint_report. Commande : /objlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (geometries factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de importguardkit (garde d'import) par l'OBJ, maillages par meshlodkit (volet 12), audit par meshdecimkit (volet 12).

### 1323. csvimportkit

Contenu : CsvImport (ai/tools/csv_import.gd) : import CSV : dialectes, en-tetes, types, erreurs, rapport.
TOOLs : csvimport_run, csvimport_report. Commande : /csvimport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (imports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de csvflowkit (flux) par l'import, types par schemacheckkit, erreurs par rangecheckkit (volet 10).

### 1324. audioconvkit

Contenu : AudioConv (ai/tools/audio_conv.gd) : conversion audio : formats, frequences, canaux, tailles, rapport.
TOOLs : audioconv_run, audioconv_report. Commande : /audioconv. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de wavgenkit (generation) par la conversion, routes par audioroutekit, tailles par packverkit.

### 1325. imageconvkit

Contenu : ImageConv (ai/tools/image_conv.gd) : conversion d'images : formats, compression, mipmaps, tailles, rapport.
TOOLs : imageconv_run, imageconv_report. Commande : /imageconv. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de imgquantkit (quantification) par la conversion, compression par texcompkit (volet 12), atlas par atlaspackkit.

### 1326. archivereadkit

Contenu : ArchiveRead (ai/tools/archive_read.gd) : lecture d'archives : zip et tar locaux, listing, extraction sure, rapport.
TOOLs : archiveread_list, archiveread_extract. Commande : /archiveread. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (archives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de zipguardkit (garde zip) par la lecture, securite par inputsanikit, tailles par packverkit.

### 1327. batchconvertkit

Contenu : BatchConvert (ai/tools/batch_convert.gd) : conversion en lot : files, reprises, plafonds, rapport.
TOOLs : batchconvert_run, batchconvert_report. Commande : /batchconvert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de imageconvkit (voisin) et audioconvkit (voisin) par les lots, files par queuefairkit, reprises par resumepointkit.

### 1328. formatdetectkit

Contenu : FormatDetect (ai/tools/format_detect.gd) : detection de format : signatures, coherence d'extension, rapport.
TOOLs : formatdetect_run, formatdetect_report. Commande : /formatdetect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (signatures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fileclasskit (classification) par les signatures, preuves sur le principe de hashguardkit (volet 11), extensions par fileclasskit.

### 1329. mimetypekit

Contenu : Mimetype (ai/tools/mimetype.gd) : types MIME : table locale, correspondances, garde, rapport.
TOOLs : mimetype_set, mimetype_check. Commande : /mimetype. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tables factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de formatdetectkit (voisin) par les types MIME, garde sur le principe d'uploadcheckkit (volet 11), correspondances par formatdetectkit (voisin).

### 1330. convertdrillkit

Contenu : ConvertDrill (ai/tools/convert_drill.gd) : drill conversion : fichiers massifs, formats melanges, interruptions, rapport.
TOOLs : convertdrill_run, convertdrill_report. Commande : /convertdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et leveldrillkit (volet 13), pannes par faultinjectkit, budgets par ioprofilekit (volet 13).

## Lot 134 (1331-1340) : simulation procedurale v2 — monde vivant

### 1331. weathersimkit

Contenu : WeatherSim (ai/core/weather_sim.gd) : meteo : etats, transitions, effets sur la scene, rapport.
TOOLs : weathersim_set, weathersim_report. Commande : /weathersim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de noise2dkit (bruit) par la meteo, effets par worldenvkit (volet 12), budgets par nodebudgetkit.

### 1332. daycyclekit

Contenu : DayCycle (ai/core/day_cycle.gd) : cycle jour-nuit : horloge du monde, lumieres, transitions, rapport.
TOOLs : daycycle_set, daycycle_report. Commande : /daycycle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de skylightkit (volet 12, ciel) par le cycle, lumieres par lightbudgetkit, horloge injectable selon les conventions.

### 1333. seasonwheelkit

Contenu : SeasonWheel (ai/core/season_wheel.gd) : saisons : roue des saisons, palettes, populations, rapport.
TOOLs : seasonwheel_set, seasonwheel_report. Commande : /seasonwheel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (saisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de daycyclekit (voisin, jours) par les saisons, palettes par palettizekit, biomes par biomedrawkit (volet 13).

### 1334. windfieldkit

Contenu : WindField (ai/core/wind_field.gd) : vent : champs de vent, rafales, effets sur les corps, rapport.
TOOLs : windfield_set, windfield_report. Commande : /windfield. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (champs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravfieldkit (champs de gravite) par le vent, corps par physstepkit, visualisation sur le principe de gravdebugkit.

### 1335. ecosystemkit

Contenu : Ecosystem (ai/core/ecosystem.gd) : ecosysteme : populations, ressources, equilibres, plafonds, rapport.
TOOLs : ecosystem_set, ecosystem_report. Commande : /ecosystem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (populations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de growthsimkit (voisin, croissance) par les populations, plafonds par nodebudgetkit, suivi par timeserieskit.

### 1336. growthsimkit

Contenu : GrowthSim (ai/core/growth_sim.gd) : croissance : plantes et structures, stades, graines, rapport.
TOOLs : growthsim_set, growthsim_report. Commande : /growthsim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (croissances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de noise2dkit (bruit) par la croissance, graines sur le principe de testseedkit, rendu par worldenvkit (volet 12).

### 1337. crowdflowkit

Contenu : CrowdFlow (ai/core/crowd_flow.gd) : foules : flux de personnages, densites, goulots, plafonds, rapport.
TOOLs : crowdflow_sim, crowdflow_report. Commande : /crowdflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (foules factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de navmeshkit (volet 13, navigation) par les foules, densites par nodebudgetkit, goulots par hotspotkit (volet 13).

### 1338. waterflowkit

Contenu : WaterFlow (ai/core/water_flow.gd) : eau : ecoulements, niveaux, debords, rapport.
TOOLs : waterflow_sim, waterflow_report. Commande : /waterflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ecoulements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravfieldkit (champs) par l'eau, zones par gravzonekit, budgets par physbudgetkit.

### 1339. smokesimkit

Contenu : SmokeSim (ai/core/smoke_sim.gd) : fumee et particules : emetteurs, budgets, replis, rapport.
TOOLs : smokesim_set, smokesim_report. Commande : /smokesim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (emetteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de postchainkit (post-traitement) par les particules, budgets par shaderbudgetkit, replis par degradelibkit.

### 1340. simdrillkit

Contenu : SimDrill (ai/tools/sim_drill.gd) : drill simulation : mondes massifs, pas longs, derive, rapport.
TOOLs : simdrill_run, simdrill_report. Commande : /simdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mondes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physreplaykit (rejeux) par la derive, drills sur le principe de gravdrillkit (volet 13), budgets par physbudgetkit.

## Lot 135 (1341-1350) : IA locale v13 — robustesse et reprise

### 1341. inferretrykit

Contenu : InferRetry (ai/core/infer_retry.gd) : reessais d'inference : erreurs Ollama, attentes progressives, plafonds, rapport.
TOOLs : inferretry_set, inferretry_report. Commande : /inferretry. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (erreurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retrydiverskit (reessais generaux) par l'inference, sante par ollamalifekit (volet 12), plafonds par retrycapkit.

### 1342. streamguardkit

Contenu : StreamGuard (ai/core/stream_guard.gd) : garde de flux : flux tronques, echeances, reprise, rapport.
TOOLs : streamguard_set, streamguard_report. Commande : /streamguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (flux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de streamparsekit (parsing de flux) par la garde, echeances par timeoutlibkit, reprise par resumepointkit.

### 1343. ctxcompkit

Contenu : CtxComp (ai/core/ctx_comp.gd) : compression de contexte : resumes, priorites, pertes acceptees, rapport.
TOOLs : ctxcomp_run, ctxcomp_report. Commande : /ctxcomp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (compressions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ctxslimkit (amaigrissement) par la compression, priorites par ctxrankkit, budgets par ctxbudgetkit.

### 1344. tokencachekit

Contenu : TokenCache (ai/core/token_cache.gd) : cache de tokens : comptages reutilises, invalidation, plafonds, rapport.
TOOLs : tokencache_get, tokencache_clear. Commande : /tokencache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (caches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tokentallykit (comptage) par le cache, reutilisation par kvreusekit (volet 12), invalidation sur le principe de semcachekit.

### 1345. modelwarmkit

Contenu : ModelWarm (ai/tools/model_warm.gd) : prechauffage de modeles : chargements anticipes, plafonds memoire, rapport.
TOOLs : modelwarm_run, modelwarm_report. Commande : /modelwarm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (prechauffages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelswapkit (echange, volet 12) par le prechauffage, anticipation par memprewarmkit (volet 10), budgets par inferbudgetkit (volet 12).

### 1346. promptdraftkit

Contenu : PromptDraft (ai/tools/prompt_draft.gd) : brouillons de prompts : versions, comparaisons locales, notes, rapport.
TOOLs : promptdraft_save, promptdraft_compare. Commande : /promptdraft. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (brouillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de promptverskit (versions) par le brouillon, comparaisons par abpromptkit, notes par scratchpadkit.

### 1347. selfgradekit

Contenu : SelfGrade (ai/core/self_grade.gd) : auto-notation : grilles de qualite, seuils, historique, rapport.
TOOLs : selfgrade_run, selfgrade_report. Commande : /selfgrade. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de healthscorekit (score systeme) par la qualite des reponses, grilles par scorecardkit (volet 9), historique par timeserieskit.

### 1348. policydrillkit

Contenu : PolicyDrill (ai/tools/policy_drill.gd) : drill de politiques : cas limites, refus attendus, contournements, rapport.
TOOLs : policydrill_run, policydrill_report. Commande : /policydrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de safetygatekit (barriere) par les drills, regles par policycheckkit, pannes par faultinjectkit.

### 1349. modedriftkit

Contenu : ModeDrift (ai/tools/mode_drift.gd) : derive de mode : sorties hors mode, detection, rappels, rapport.
TOOLs : modedrift_watch, modedrift_report. Commande : /modedrift. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (derives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de driftwatchkit (derive) par les modes, detection par modeselectkit, rappels par outguardkit (volet 9).

### 1350. llmdrillkit

Contenu : LlmDrill (ai/tools/llm_drill.gd) : drill de modeles : suites de cas, modeles compares, scores, rapport.
TOOLs : llmdrill_run, llmdrill_report. Commande : /llmdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (suites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelarenakit (arene, volet 9) par les drills, suites par goldensetkit (volet 9), scores par scorecardkit (volet 9).

## Lot 136 (1351-1360) : interface v8 — notifications et fils d'activite

### 1351. notifcenterkit

Contenu : NotifCenter (ai/tools/notif_center.gd) : centre de notifications : file, severites, reglages, rapport.
TOOLs : notifcenter_open, notifcenter_set. Commande : /notifcenter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (notifications factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notifdigestkit (digests, volet 11) par le centre, severites par riskmapkit, reglages par parampanelkit.

### 1352. toastqueuekit

Contenu : ToastQueue (ai/core/toast_queue.gd) : toasts : file, durees, plafonds, rapport.
TOOLs : toastqueue_push, toastqueue_report. Commande : /toastqueue. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de overlaykit (calques) par les toasts, sons par uisoundkit, plafonds par runquotakit.

### 1353. activityfeedkit

Contenu : ActivityFeed (ai/tools/activity_feed.gd) : fil d'activite : evenements, filtres, epuration, rapport.
TOOLs : activityfeed_show, activityfeed_report. Commande : /activityfeed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journal) par le fil lisible, filtres par logquerykit (volet 13), epuration par logretentionkit.

### 1354. unreadmarkkit

Contenu : UnreadMark (ai/core/unread_mark.gd) : non-lus : compteurs, marqueurs, remise a zero, rapport.
TOOLs : unreadmark_count, unreadmark_reset. Commande : /unreadmark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (compteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de badgekit (badges) par les non-lus, compteurs par counterregkit (volet 13), affichage par statusbarkit.

### 1355. notifruleskit

Contenu : NotifRules (ai/tools/notif_rules.gd) : regles de notification : conditions, regroupements, silences, rapport.
TOOLs : notifrules_set, notifrules_report. Commande : /notifrules. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de alertrulekit (regles d'alerte) par les notifications, regroupements par eventcorrelkit (volet 13), silences par agentquietkit (volet 5).

### 1356. notifmutekit

Contenu : NotifMute (ai/tools/notif_mute.gd) : silence des notifications : plages, canaux, exceptions, rapport.
TOOLs : notifmute_set, notifmute_report. Commande : /notifmute. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (silences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notifruleskit (voisin, regles) par le silence, plages par nightwindowkit (volet 6), exceptions par allowlistkit (volet 6).

### 1357. notifhistorykit

Contenu : NotifHistory (ai/tools/notif_history.gd) : historique de notifications : retention, recherche, export, rapport.
TOOLs : notifhistory_show, notifhistory_export. Commande : /notifhistory. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (historiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notifcenterkit (voisin) par l'historique, recherche par ftindexkit, retention par logretentionkit.

### 1358. feedfilterkit

Contenu : FeedFilter (ai/tools/feed_filter.gd) : filtres de fil : mots-cles, types, priorites, rapport.
TOOLs : feedfilter_set, feedfilter_report. Commande : /feedfilter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (filtres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de activityfeedkit (voisin, fil) par les filtres, mots-cles sur le principe de glossarykit, priorites par prioqueuekit.

### 1359. feedpinkit

Contenu : FeedPin (ai/tools/feed_pin.gd) : epingles de fil : elements fixes, ordre, plafonds, rapport.
TOOLs : feedpin_add, feedpin_report. Commande : /feedpin. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (epingles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pinpanelkit (panneaux) par les epingles, ordre par widgetorderkit (volet 10), plafonds par nodebudgetkit.

### 1360. notifdrillkit

Contenu : NotifDrill (ai/tools/notif_drill.gd) : drill notifications : tempetes d'evenements, files saturees, rapport.
TOOLs : notifdrill_run, notifdrill_report. Commande : /notifdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tempetes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et obsdrillkit (volet 13), tempetes par spikesimkit (volet 9), budgets par nodebudgetkit.

## Lot 137 (1361-1370) : fichiers v5 — arborescence et nettoyage

### 1361. diskledgerkit

Contenu : DiskLedger (ai/tools/disk_ledger.gd) : grand livre disque : tailles par dossier, evolutions, plafonds, rapport.
TOOLs : diskledger_report, diskledger_set. Commande : /diskledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grands livres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diskguardkit (gardes) par le grand livre, evolutions par timeserieskit, plafonds par userquotakit (volet 12).

### 1362. emptydirkit

Contenu : EmptyDir (ai/tools/empty_dir.gd) : dossiers vides : detection, securite, suppression proposee, rapport.
TOOLs : emptydir_scan, emptydir_report. Commande : /emptydir. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dossiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (comparaisons) par les dossiers vides, suppression sur le principe de securewipekit, rapport par fshealthkit.

### 1363. deepnestkit

Contenu : DeepNest (ai/tools/deep_nest.gd) : imbrication : profondeurs excessives, aplatissement propose, chemins, rapport.
TOOLs : deepnest_scan, deepnest_report. Commande : /deepnest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profondeurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de longpathkit (chemins longs) par la profondeur, aplatissement par moveplankit, garde par fshealthkit.

### 1364. tmpcleankit

Contenu : TmpClean (ai/tools/tmp_clean.gd) : nettoyage temporaire : fichiers temporaires, age, securite, rapport.
TOOLs : tmpclean_scan, tmpclean_purge. Commande : /tmpclean. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (nettoyages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trashkit (corbeille) par les temporaires, age par fileagekit (voisin), securite par securewipekit.

### 1365. stalecachekit

Contenu : StaleCache (ai/tools/stale_cache.gd) : caches perimes : detection, invalidation, tailles, rapport.
TOOLs : stalecache_scan, stalecache_clear. Commande : /stalecache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (caches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de buildcachekit (cache de build) par les perimes, invalidation sur le principe de semcachekit, tailles par packverkit.

### 1366. dupmediakit

Contenu : DupMedia (ai/tools/dup_media.gd) : doublons de medias : empreintes, tailles, fusion proposee, rapport.
TOOLs : dupmedia_scan, dupmedia_report. Commande : /dupmedia. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (doublons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filededupkit (doublons de fichiers) par les medias, empreintes sur le principe de hashguardkit (volet 11), references par resrefauditkit (volet 11).

### 1367. fileagekit

Contenu : FileAge (ai/tools/file_age.gd) : age des fichiers : dernier acces, archivage propose, rapport.
TOOLs : fileage_scan, fileage_report. Commande : /fileage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de coldstorekit (stockage froid) par l'age, archivage par archivelitekit (volet 6), horloge injectable selon les conventions.

### 1368. hotfolderkit

Contenu : HotFolder (ai/tools/hot_folder.gd) : dossiers surveilles : arrivees, actions declarees, plafonds, rapport.
TOOLs : hotfolder_watch, hotfolder_report. Commande : /hotfolder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (surveillances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dirwatchkit (surveillance) par les actions, declenchements par triggerkit, plafonds par runquotakit.

### 1369. mountcheckkit

Contenu : MountCheck (ai/tools/mount_check.gd) : montages : volumes disponibles, permissions, capacites, rapport.
TOOLs : mountcheck_scan, mountcheck_report. Commande : /mountcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (volumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fshealthkit (sante) par les montages, capacites par diskledgerkit (voisin), permissions par fspermkit (volet 7).

### 1370. fsdrillkit

Contenu : FsDrill (ai/tools/fs_drill.gd) : drill systeme de fichiers : arbres massifs, pannes disque, reprises, rapport.
TOOLs : fsdrill_run, fsdrill_report. Commande : /fsdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pannes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de netdrillkit (volet 7) et backupdrillkit (voisin), pannes par faultinjectkit, sante par fshealthkit.

## Lot 138 (1371-1380) : sauvegarde et reprise v3

### 1371. snapshotdiffkit

Contenu : SnapshotDiff (ai/tools/snapshot_diff.gd) : differences d'instantanes : arborescences, ajouts, suppressions, rapport.
TOOLs : snapshotdiff_run, snapshotdiff_report. Commande : /snapshotdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (differences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fssnapkit (instantanes) par les differences, comparaisons par treecomparekit, stockage par coldstorekit.

### 1372. backupverifykit

Contenu : BackupVerify (ai/tools/backup_verify.gd) : verification de sauvegardes : restauration partielle, empreintes, rapport.
TOOLs : backupverify_run, backupverify_report. Commande : /backupverify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verifications factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (donnees, volet 11) par les sauvegardes, empreintes par hashguardkit (volet 11), restauration par restoretestkit.

### 1373. recoverydrillkit

Contenu : RecoveryDrill (ai/tools/recovery_drill.gd) : drill de recuperation : sinistres simules, delais, ecarts, rapport.
TOOLs : recoverydrill_run, recoverydrill_report. Commande : /recoverydrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sinistres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de disasterkit (sinistres) par les drills, pannes par faultinjectkit, delais par measurekit.

### 1374. coldcopykit

Contenu : ColdCopy (ai/tools/cold_copy.gd) : copies froides : copies hors ligne declarees, verification, rapport.
TOOLs : coldcopy_run, coldcopy_verify. Commande : /coldcopy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (copies factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de coldstorekit (stockage froid) par la copie, verification par backupverifykit (voisin), rotation par backuprotakit.

### 1375. backupplankit

Contenu : BackupPlan (ai/tools/backup_plan.gd) : plan de sauvegarde : perimetres, cadences, retention, rapport.
TOOLs : backupplan_set, backupplan_report. Commande : /backupplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de disasterkit (plans de sinistre) par la sauvegarde, cadences par reviewcadencekit, retention par retentionkit (voisin).

### 1376. retentionkit

Contenu : Retention (ai/tools/retention.gd) : retention : durees par type, purges programrees, exceptions, rapport.
TOOLs : retention_set, retention_purge. Commande : /retention. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (durees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement des journaux (evlogkit et masquage par logmaskkit) par tous les types, purges par userpurgekit (volet 12), exceptions par allowlistkit (volet 6).

### 1377. backupcryptkit

Contenu : BackupCrypt (ai/tools/backup_crypt.gd) : chiffrement de sauvegardes : cles locales, rotation, verification, rapport.
TOOLs : backupcrypt_lock, backupcrypt_verify. Commande : /backupcrypt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chiffrements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memcryptkit (memoire) par les sauvegardes, cles par rotakeykit (volet 6), verification par backupverifykit (voisin).

### 1378. restoreorderkit

Contenu : RestoreOrder (ai/tools/restore_order.gd) : ordre de restauration : dependances, etapes, points de controle, rapport.
TOOLs : restoreorder_plan, restoreorder_run. Commande : /restoreorder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (tests) par l'ordre, dependances par depgraphkit, etapes par subtaskkit.

### 1379. mediarotakit

Contenu : MediaRota (ai/tools/media_rota.gd) : rotation de supports : supports declares, cycles, usure, rapport.
TOOLs : mediarota_set, mediarota_report. Commande : /mediarota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (supports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotation de sauvegardes) par les supports, cycles par reviewcadencekit, usure par duraplankit (volet 13).

### 1380. backupdrillkit

Contenu : BackupDrill (ai/tools/backup_drill.gd) : drill sauvegarde : sauvegardes completes, restaurations chronometrees, ecarts, rapport.
TOOLs : backupdrill_run, backupdrill_report. Commande : /backupdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (tests) par les drills chronometres, chronos par measurekit, ecarts par riskmapkit.

## Lot 139 (1381-1390) : tests v9 — validation visuelle et par proprietes

### 1381. invariantkit

Contenu : Invariant (ai/tools/invariant.gd) : tests par proprietes : invariants, generateurs, plafonds, rapport.
TOOLs : invariant_run, invariant_report. Commande : /invariant. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (invariants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (fuzzing) par les invariants, generateurs par randpickkit (volet 6), plafonds par runquotakit.

### 1382. shrinkcasekit

Contenu : ShrinkCase (ai/tools/shrink_case.gd) : reduction de cas : cas d'echec minimal, etapes, rapport.
TOOLs : shrinkcase_run, shrinkcase_report. Commande : /shrinkcase. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reductions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reprokit (reproduction) par la reduction, etapes par bisectkit (volet 4), rapport par nightreportkit (volet 12).

### 1383. goldenimagekit

Contenu : GoldenImage (ai/tools/golden_image.gd) : images de reference : captures, comparaisons, tolerance, rapport.
TOOLs : goldenimage_capture, goldenimage_compare. Commande : /goldenimage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goldfilekit (fichiers or) par les images, captures par actionreplaykit (volet 12), tolerance par pixelcompkit (voisin).

### 1384. pixelcompkit

Contenu : PixelComp (ai/tools/pixel_comp.gd) : comparaison de pixels : differences, seuils, cartes de chaleur, rapport.
TOOLs : pixelcomp_run, pixelcomp_report. Commande : /pixelcomp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comparaisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goldenimagekit (voisin, references) par la comparaison, cartes sur le principe de palettizekit, seuils par alertrulekit.

### 1385. uitestkit

Contenu : UiTest (ai/tools/ui_test.gd) : tests d'interface : parcours declaratifs, elements cibles, rapport.
TOOLs : uitest_run, uitest_report. Commande : /uitest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de walkthroughkit (parcours) par les tests, elements par inputuikit, parcours par walkthroughkit.

### 1386. scenecomparekit

Contenu : SceneCompare (ai/tools/scene_compare.gd) : comparaison de scenes : hierarchies, proprietes, ecarts, rapport.
TOOLs : scenecompare_run, scenecompare_report. Commande : /scenecompare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comparaisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sceneparitykit (parite) par la comparaison, hierarchies par scenehierarkit (volet 11), ecarts par riskmapkit.

### 1387. edgegenkit

Contenu : EdgeGen (ai/tools/edge_gen.gd) : generation de cas limites : bornes, vides, extremes, rapport.
TOOLs : edgegen_run, edgegen_report. Commande : /edgegen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de edgecasekit (cas limites) par la generation, bornes par rangecheckkit (volet 10), generation par randpickkit (volet 6).

### 1388. testoraclekit

Contenu : TestOracle (ai/tools/test_oracle.gd) : oracles de test : resultats attendus, sources de verite, rapport.
TOOLs : testoracle_set, testoracle_check. Commande : /testoracle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (oracles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contractkit (contrats) par les oracles, verite par goldfilekit (volet 3), ecarts par diffselfkit (volet 11).

### 1389. seedbankkit

Contenu : SeedBank (ai/tools/seed_bank.gd) : banque de graines : graines de tests, reproductions, partage local, rapport.
TOOLs : seedbank_add, seedbank_get. Commande : /seedbank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testseedkit (graines) par la banque, reproduction par reprokit, partage par profileportkit (volet 12).

### 1390. testdrillkit

Contenu : TestDrill (ai/tools/test_drill.gd) : drill de tests : batteries massives, temps, flocons, rapport.
TOOLs : testdrill_run, testdrill_report. Commande : /testdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (batteries factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nightlykit (nuits) par les drills, flocons par flakycatchkit (volet 6), temps par measurekit.

## Lot 140 (1391-1400) : gouvernance — transparence et bilan 1400

### 1391. openmetricskit

Contenu : OpenMetrics (ai/tools/open_metrics.gd) : metriques ouvertes : indicateurs du projet, definitions, export, rapport.
TOOLs : openmetrics_set, openmetrics_export. Commande : /openmetrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (indicateurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statscenterkit (stats) par l'ouverture, definitions par dataglosskit (volet 10), export par datadumpkit (volet 12).

### 1392. openauditkit

Contenu : OpenAudit (ai/tools/open_audit.gd) : audit ouvert : perimetres, preuves, rapports lisibles, rapport.
TOOLs : openaudit_run, openaudit_report. Commande : /openaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits) par l'ouverture, preuves par evidencekit (volet 9), cycles par auditcyclekit (volet 13).

### 1393. openreportkit

Contenu : OpenReport (ai/tools/open_report.gd) : rapports ouverts : rapports periodiques, gabarits, historique, rapport.
TOOLs : openreport_build, openreport_report. Commande : /openreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de kpireportkit (indicateurs) par l'ouverture, gabarits par projtemplatekit (volet 13), historique par timeserieskit.

### 1394. conductkit

Contenu : Conduct (ai/tools/conduct.gd) : code de conduite : regles, signalements locaux, arbitrages, rapport.
TOOLs : conduct_set, conduct_report. Commande : /conduct. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contribguidekit (contribution, volet 12) par la conduite, signalements par incidentkit (volet 9), arbitrages par votequorumkit (volet 7).

### 1395. sustainkit

Contenu : Sustain (ai/tools/sustain.gd) : soutenabilite : rythme de livraison, charges, plafonds, rapport.
TOOLs : sustain_set, sustain_report. Commande : /sustain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rythmes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de duraplankit (volet 13, durabilite machine) par le rythme de projet, charges par agentloadkit (volet 7), plafonds par paceguardkit (volet 10).

### 1396. renewalkit

Contenu : Renewal (ai/tools/renewal.gd) : renouvellement : objectifs perimes, revision, relance, rapport.
TOOLs : renewal_review, renewal_report. Commande : /renewal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (revisions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de visionrefreshkit (vision) par le renouvellement, revision par planreviewkit (volet 9), relance par restartkit (volet 4).

### 1397. scopeguardkit

Contenu : ScopeGuard (ai/tools/scope_guard.gd) : garde du perimetre : hors-perimetre detectes, arbitrages, rapport.
TOOLs : scopeguard_watch, scopeguard_report. Commande : /scopeguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (perimetres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scopekit (perimetres, volet 6) par la garde, detection par driftwatchkit (volet 9), arbitrages par decisionlogkit (volet 7).

### 1398. focusauditkit

Contenu : FocusAudit (ai/tools/focus_audit.gd) : audit du focus : priorites reelles et declarees, ecarts, rapport.
TOOLs : focusaudit_run, focusaudit_report. Commande : /focusaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de priorityrefkit (priorites, volet 9) par l'audit, ecarts par riskmapkit, priorites par priorityrefkit (volet 9).

### 1399. pinnaclekit

Contenu : Pinnacle (ai/tools/pinnacle.gd) : bilan des 1400 : recapitulatif des quatorze volets, couvertures, dettes, rapport.
TOOLs : pinnacle_report, pinnacle_export. Commande : /pinnacle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cloture du volet 14, suite des bilans sommetkit (999), apogeekit (1099), zenithkit (1199) et apexkit (1300), transmission vers perennitekit (1400).

### 1400. perennitekit

Contenu : Perennite (ai/tools/perennite.gd) : perennite : cap a long terme du projet, releves, promesses tenues, rapport.
TOOLs : perennite_plan, perennite_report. Commande : /perennite. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de longevitekit (volet 13, plan de survie) par le cap, releves par successionkit (volet 13), promesses par principleskit (volet 5).