# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 18 (1701 a 1800)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300), volet 14 (1301 a 1400), volet 15 (1401 a 1500), volet 16 (1501 a 1600) et volet 17 (1601 a 1700). Huitieme volet post-millier : ces 100 monolithes (1701 a 1800, lots 171 a 180) poursuivent le programme apres-1700 : IA locale v17 (syntheses et resumes), interface v12 (listes et tableaux triables), analyse v4 (statistiques descriptives), orchestration locale v7 (files et creneaux), physique v6 (debris et destruction), reseau local v7 (telemetrie et diagnostic), fichiers v8 (paquets et formats d'echange), accessibilite v3 (lecture confortable), utilitaires v5 (formats de nombres) et gouvernance du bilan des 1800. A construire UNIQUEMENT apres la completetion totale des volets 1 a 17, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1700 noms des volets 1 a 17 (verification mecanique faite contre les listes completes ; 1 candidat remplace apres collision : unitconvkit, deja construit localement, remplace par unitcastkit ; nettracekit, jadis cite par erreur au volet 17, est livre ici comme entree 1756). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 17 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, gizmotoolkit, undosessionkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit, et les kits des volets 16 et 17 : modelfilekit, systempromptkit, fewshotbankkit, styletunekit, domainglosskit, evalsmokekit, modelrollkit, promptcheckkit, promptcostkit, tunedrillkit, tabgroupkit, tabrestorekit, viewsplitkit, paneldockkit, layoutgridkit, panelfoldkit, panelpinkit, quickswitchkit, uidumpkit, laydrillkit, schemafrozekit, fieldtypekit, nullrulekit, keyrefkit, uniquekeykit, indexplankit, datadiffkit, schemadocskit, enumvalkit, datadrillkit, tickbudgetkit, fixedstepkit, timebankkit, pausetreekit, slowmokit, fastforwardkit, timerpoolkit, deadlinekit, worldclockkit, timedrillkit, raycastkit, raybatchkit, hitmaskkit, lineofsightkit, sightocclkit, sensorgridkit, areatrigkit, sensordebugkit, sensorcalibkit, physdrillkit, agentpermkit, actionquotakit, dangerlistkit, confirmgatekit, promptwallkit, agentundokit, agentauditkit, agentsandboxkit, agentguardkit, gatedrillkit, projdumpkit, exportmanifestkit, importmanifestkit, pathnormkit, encauditkit, bomguardkit, assocmapkit, bigblobkit, fileinfokit, interopdrillkit, chordkeykit, leaderkeykit, modalkeyskit, keymapdiffkit, keyconflictkit, holdrepeatkit, keyhintkit, keymapportkit, keyprofilekit, keydrillkit, kitintegkit, kitcrosskit, ordercheckkit, sisokit, mockregistrykit, fixturesharekit, testmatrixkit, shardplankit, flakycapkit, integdrillkit, trimrevkit, kpiboardkit, decisionreplaykit, govmetricskit, stewardcalkit, chartersynckit, risktrendkit, debtburnkit, altitudekit, continuumkit, chatjournalkit, convothreadkit, askhistorykit, replydraftkit, sessionrecapkit, convstatskit, tonecheckkit, longturnkit, talkbudgetkit, chatdrillkit, previewpanekit, thumbgridkit, zoompanekit, peekpanekit, minichartkit, countbadgekit, uibookmarkkit, inspectorpeekkit, tooltipdeckkit, uidrillkit, dedupefilekit, matchkeykit, mergeconfkit, dupeboardkit, fuzzykeykit, keysalvagekit, rowlineagekit, crossfilekit, diffrepairkit, reconcdrillkit, tickledgerkit, catchuplimkit, driftalertkit, realsyncmapkit, jumpauditkit, pauseframekit, waitbudgetkit, tickreplankit, slowfitkit, timereportkit, particlepoolkit, emitterkit, fluidgridkit, splashfxkit, windburstkit, smokepuffkit, sparkburstkit, fluiddebugkit, fluidbudgetkit, partidrillkit, msgqueuekit, channellistkit, pubsubminikit, syncflushkit, ackledgerkit, resendplankit, msgprioritykit, chanbudgetkit, msginspectkit, msgdrillkit, fileversionkit, versiondiffkit, trashvaultkit, undeletekit, snapshotringkit, filechainkit, renamebatchkit, trashruleskit, ageoutkit, filedrillkit, pointertunekit, clickstreakkit, dragghostkit, gesturelintkit, scrollfixkit, hoverdelaykit, pointerradialkit, cursorrevealkit, clickauditkit, pointerdrillkit, chaosplankit, faultschedulekit, crashseedkit, netfaultkit, diskfaultkit, timingchaoskit, orderchaoskit, recovergatekit, chaosreportkit, chaosdrillkit, portfoliokit, parchealthkit, archivemapkit, lessonscuratekit, riskopenkit, transitplankit, voletreviewkit, sumscorekit, summitkit, sillagekit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 171 (1701-1710) : IA locale v17 — syntheses et resumes

### 1701. summarizerkit

Contenu : Summarizer (ai/core/summarizer.gd) : resumes de documents : decoupage, points cles, longueur cible, rapports.
TOOLs : summarizer_run, summarizer_report. Commande : /summarizer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chunkerkit (decoupage en morceaux, volet 15), controle par answercheckkit (controle des reponses, volet 6), style par styletunekit (reglage de style, volet 16).

### 1702. keypointskit

Contenu : KeyPoints (ai/core/key_points.gd) : extraction de points cles : saillance, tri, verbatims, rapports.
TOOLs : keypoints_run, keypoints_report. Commande : /keypoints. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de saliencekit (scores de saillance, volet 10), pagination par pagerkit (pagination de textes, volet 5), annotations par annotkit (annotations, volet 4).

### 1703. digestmergekit

Contenu : DigestMerge (ai/core/digest_merge.gd) : fusion de resumes : doublons, accords, divergences, rapports.
TOOLs : digestmerge_run, digestmerge_report. Commande : /digestmerge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recaps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dedupefilekit (dedoublonnage, volet 17), accords par consensuskit (votes majoritaires, volet 7), fusions par merge3kit (fusions a trois volets, volet 4).

### 1704. notestackkit

Contenu : NoteStack (ai/core/note_stack.gd) : pile de notes liees aux resumes : contexte, liens, rappel, rapports.
TOOLs : notestack_push, notestack_report. Commande : /notestack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (notes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scratchpadkit (brouillons volatils, volet 6), liens par semgraphkit (graphe semantique, volet 9), recents par recentlistkit (listes de recents, volet 14).

### 1705. outlinegenkit

Contenu : OutlineGen (ai/core/outline_gen.gd) : generation de plans : sections, niveaux, resume par section, rapports.
TOOLs : outlinegen_run, outlinegen_report. Commande : /outlinegen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de codeoutlinekit (plans de code, volet 15), morceaux par chunkerkit (decoupage, volet 15), reperes par checklistkit (structures de controle, volet 6).

### 1706. synthverifykit

Contenu : SynthVerify (ai/core/synth_verify.gd) : verification des syntheses : faits cites, couverture, coherence, rapports.
TOOLs : synthverify_run, synthverify_report. Commande : /synthverify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (citations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de answercheckkit (controles de reponses, volet 6), citations par citetrackkit (citations suivies, volet 15), garde-fous par inventguardkit (anti-invention, volet 6).

### 1707. recapbankkit

Contenu : RecapBank (ai/core/recap_bank.gd) : banque de recaps : index, dates d'expiration, recherche, rapports.
TOOLs : recapbank_add, recapbank_report. Commande : /recapbank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recaps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sessionrecapkit (recapitulatifs de session, volet 17), lecons par lessonsbankkit (banque de lecons, volet 9), recherche par searchhubkit (hub de recherche, volet 14).

### 1708. condenskit

Contenu : Condens (ai/tools/condens.gd) : condense de textes : cibles de longueur, compression, densite, rapports.
TOOLs : condens_run, condens_report. Commande : /condens. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tokentallykit (compte de tokens, volet 10), compression par ctxcompkit (compression de contexte, volet 14), grilles par summarylintkit (voisin).

### 1709. summarylintkit

Contenu : SummaryLint (ai/tools/summary_lint.gd) : linter de resumes : longueurs, titres, points manquants, rapports.
TOOLs : summarylint_run, summarylint_report. Commande : /summarylint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de typelintkit (lint de types, volet 7), langue par langdetectkit (detection de langue, volet 3), compteurs par convstatskit (statistiques de conversation, volet 17).

### 1710. synthdrillkit

Contenu : SynthDrill (tests/tools/synth_drill.gd) : banc de tests des syntheses : jeux de textes, grilles de notation, rapports.
TOOLs : synthdrill_run, synthdrill_report. Commande : /synthdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (jeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testdrillkit (drills de tests, volet 14), notation par selfgradekit (auto-evaluation, volet 14), jeux par seedbankkit (banque de seeds, volet 14).

## Lot 172 (1711-1720) : interface v12 — listes et tableaux triables

### 1711. listflowkit

Contenu : ListFlow (ui/core/list_flow.gd) : listes virtuelles : fenetrage, recyclage, debit, rapports.
TOOLs : listflow_run, listflow_report. Commande : /listflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lignes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nodepoolkit (pools de noeuds, volet 9), debit par framegapkit (ecarts de rendu, volet 11), dechargement par sceneunloadkit (dechargement de scenes, volet 10).

### 1712. sortablekit

Contenu : Sortable (ui/core/sortable.gd) : tris de colonnes : sens, cles multiples, stabilite, rapports.
TOOLs : sortable_set, sortable_report. Commande : /sortable. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de depsortkit (tri par dependances, volet 6), alignement par aligntextkit (alignement de texte, volet 7), apercu par previewpanekit (panneaux d'apercu, volet 17).

### 1713. rowgroupkit

Contenu : RowGroup (ui/core/row_group.gd) : groupes de lignes : seuils, sous-totaux, pliage, rapports.
TOOLs : rowgroup_set, rowgroup_report. Commande : /rowgroup. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (groupes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelfoldkit (pliage de panneaux, volet 16), sous-totaux par totalrowkit (voisin), lignage par rowlineagekit (lignage de lignes, volet 17).

### 1714. colchooserkit

Contenu : ColChooser (ui/core/col_chooser.gd) : choix de colonnes : ordre, visibilite, presets, rapports.
TOOLs : colchooser_open, colchooser_report. Commande : /colchooser. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (colonnes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelprefkit (preferences de panneaux, volet 10), presets par layoutpresetkit (presets de mise en page, volet 10), ordre par widgetorderkit (ordre des widgets, volet 10).

### 1715. cellrankkit

Contenu : CellRank (ui/core/cell_rank.gd) : rang des cellules : ordres, couleurs, seuils, rapports.
TOOLs : cellrank_set, cellrank_report. Commande : /cellrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cellules factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de colorscalekit (echelles de couleur, volet 5), marques par colormarkkit (marques de couleur, volet 14), tri par sortablekit (voisin).

### 1716. stickyheadkit

Contenu : StickyHead (ui/core/sticky_head.gd) : en-tetes fixes : ancrage, deplacement, reprise, rapports.
TOOLs : stickyhead_set, stickyhead_report. Commande : /stickyhead. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (deplacements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focuslockkit (verrous de focus, volet 9), ancres par anchorkit (ancres, volet 7), apercu par peekpanekit (panneaux d'inspection, volet 17).

### 1717. resizecolkit

Contenu : ResizeCol (ui/core/resize_col.gd) : redimensionnement de colonnes : poignees, bornes, preference, rapports.
TOOLs : resizecol_set, resizecol_report. Commande : /resizecol. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (redimensionnements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de resizpanelkit (redimensionnement de panneaux, volet 12), preferences par panelprefkit (preferences de panneaux, volet 10), mesures par measurekit (mesures, volet 6).

### 1718. totalrowkit

Contenu : TotalRow (ui/core/total_row.gd) : ligne de totaux : sommes, moyennes, formats, rapports.
TOOLs : totalrow_set, totalrow_report. Commande : /totalrow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (totaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de kpiboardkit (tableaux d'indicateurs, volet 16), formats par numstylekit (styles de nombres, volet 6), moyennes par meanmedkit (voisin).

### 1719. gridexportkit

Contenu : GridExport (ui/tools/grid_export.gd) : export du tableau : csv, lignes json, verifications, rapports.
TOOLs : gridexport_run, gridexport_report. Commande : /gridexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de csvimportkit (imports csv, volet 14), lignes par ndjsonkit (lignes json, volet 6), verification par packverkit (verification de paquets, volet 11).

### 1720. griddrillkit

Contenu : GridDrill (tests/tools/grid_drill.gd) : banc de tests des tableaux : jeux de lignes, tris extremes, rapports.
TOOLs : griddrill_run, griddrill_report. Commande : /griddrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (jeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testdrillkit (drills de tests, volet 14), profilage par perfdrillkit (drills de profiling, volet 13), jeux par seedbankkit (banque de seeds, volet 14).

## Lot 173 (1721-1730) : analyse v4 — statistiques descriptives

### 1721. meanmedkit

Contenu : MeanMed (tools/analysis/mean_med.gd) : moyenne et mediane : distributions, valeurs extremes, rapports.
TOOLs : meanmed_run, meanmed_report. Commande : /meanmed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de outlierkit (valeurs extremes, volet 10), series par timeserieskit (series temporelles, volet 8), gabarits par statmath (socle).

### 1722. spreadkit

Contenu : Spread (tools/analysis/spread.gd) : dispersion : variance, ecarts, plages, rapports.
TOOLs : spread_run, spread_report. Commande : /spread. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de peakguardkit (garde-fous de pics, volet 5), plages par rangecheckkit (controles de plage, volet 10), extremes par outlierkit (valeurs extremes, volet 10).

### 1723. quartilekit

Contenu : Quartile (tools/analysis/quartile.gd) : quartiles : coupes, boites, affichage, rapports.
TOOLs : quartile_run, quartile_report. Commande : /quartile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartbarkit (graphes en barres, volet 14), seuils par alertrulekit (regles d'alerte, volet 8), vergees par spreadkit (voisin).

### 1724. percentilekit

Contenu : Percentile (tools/analysis/percentile.gd) : percentiles : tables, interpolations, rapports.
TOOLs : percentile_run, percentile_report. Commande : /percentile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tables factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de latencybenchkit (bancs de latence, volet 9), courbes par chartlinekit (graphes en courbes, volet 14), coupes par quartilekit (voisin).

### 1725. corrcheckkit

Contenu : CorrCheck (tools/analysis/corr_check.gd) : correlations : couples, signes, pieges, rapports.
TOOLs : corrcheck_run, corrcheck_report. Commande : /corrcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (couples factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de eventcorrelkit (correlation d'evenements, volet 13), graphes par nodelinkkit (noeuds et liens, volet 9), tendances par trendspotkit (voisin).

### 1726. trendspotkit

Contenu : TrendSpot (tools/analysis/trend_spot.gd) : detection de tendances : pentes, cassures, rapports.
TOOLs : trendspot_run, trendspot_report. Commande : /trendspot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trendkit (tendances, volet 8), alertes par driftalertkit (alertes de derive, volet 17), courbes par chartlinekit (graphes en courbes, volet 14).

### 1727. histogramkit

Contenu : Histogram (tools/analysis/histogram.gd) : histogrammes : bacs, debordements, export, rapports.
TOOLs : histogram_run, histogram_report. Commande : /histogram. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bacs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartbarkit (graphes en barres, volet 14), temps reel par livechartkit (graphes temps reel, volet 14), plages par spreadkit (voisin).

### 1728. bootsamplekit

Contenu : BootSample (tools/analysis/boot_sample.gd) : bootstrap : reechantillonnage, intervalles, seed fixe, rapports.
TOOLs : bootsample_run, bootsample_report. Commande : /bootsample. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echantillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de seedbankkit (banque de seeds, volet 14), tirages par randpickkit (tirages alleatoires, volet 6), intervalles par percentilekit (voisin).

### 1729. regfitkit

Contenu : RegFit (tools/analysis/reg_fit.gd) : regression lineaire simple : pente, residus, qualite, rapports.
TOOLs : regfit_run, regfit_report. Commande : /regfit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (droites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartlinekit (graphes en courbes, volet 14), extrapolation par trendkit (tendances, volet 8), dispersions par spreadkit (voisin).

### 1730. statdrillkit

Contenu : StatDrill (tests/tools/stat_drill.gd) : banc de tests statistiques : jeux bruites, cas limites, rapports.
TOOLs : statdrill_run, statdrill_report. Commande : /statdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (jeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testdrillkit (drills de tests, volet 14), limites par edgecasekit (cas limites, volet 6), fixtures par fixturesharekit (partage de fixtures, volet 16).

## Lot 174 (1731-1740) : orchestration locale v7 — files et creneaux

### 1731. slotplankit

Contenu : SlotPlan (tools/orchestration/slot_plan.gd) : plan de creneaux : fenetres, capacite, verrous, rapports.
TOOLs : slotplan_set, slotplan_report. Commande : /slotplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (creneaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queuefairkit (files equitables, volet 10), fenetres par nightwindowkit (fenetres nocturnes, volet 6), horloges par tickbudgetkit (budgets de tick, volet 16).

### 1732. prioagekit

Contenu : PrioAge (tools/orchestration/prio_age.gd) : priorite par anciennete : vieillissement, socles, plafonds, rapports.
TOOLs : prioage_set, prioage_report. Commande : /prioage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de taskagekit (age des taches, volet 10), parts par fairsharekit (parts equitables, volet 10), quotas par allocquotakit (quotas d'allocation, volet 4).

### 1733. afterchainkit

Contenu : AfterChain (tools/orchestration/after_chain.gd) : chainage en aval : taches suivantes, conditions, rapports.
TOOLs : afterchain_set, afterchain_report. Commande : /afterchain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de depgraphkit (graphes de dependances, volet 10), ordres par depsortkit (tri topologique, volet 6), portes par rungatekit (voisin).

### 1734. cycleweightkit

Contenu : CycleWeight (tools/orchestration/cycle_weight.gd) : poids des cycles : couts, retours, plafonds, rapports.
TOOLs : cycleweight_set, cycleweight_report. Commande : /cycleweight. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de costtrackkit (suivi des couts, volet 9), estimations par estimkit (estimations, volet 6), comptes par tokentallykit (compte de tokens, volet 10).

### 1735. idlefillkit

Contenu : IdleFill (tools/orchestration/idle_fill.gd) : remplissage d'inoccupation : taches de fond, seuils, rapports.
TOOLs : idlefill_set, idlefill_report. Commande : /idlefill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (taches de fond factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de idleschedkit (ordonnanceur d'inoccupation, volet 9), boucle par idleloopkit (boucle d'inoccupation, volet 11), echantillons par mockclockkit (horloge de test, volet 6).

### 1736. jittercapkit

Contenu : JitterCap (tools/orchestration/jitter_cap.gd) : plafond de gigue : mesures, amortissement, rapports.
TOOLs : jittercap_set, jittercap_report. Commande : /jittercap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gigues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jitterkit (gigue reseau, volet 7), chaos par timingchaoskit (chaos temporel, volet 17), horloges par tickledgerkit (registres de tick, volet 17).

### 1737. dropoldestkit

Contenu : DropOldest (tools/orchestration/drop_oldest.gd) : vidange des files : quotas, choix, recouvrement, rapports.
TOOLs : dropoldest_set, dropoldest_report. Commande : /dropoldest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vidanges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queuecapkit (capacite des files, volet 10), reprises par retrycapkit (plafonds de reprise, volet 10), pertes par deadletterkit (lettres mortes, volet 10).

### 1738. rungatekit

Contenu : RunGate (tools/orchestration/run_gate.gd) : portes d'execution : permissions, journal, rapports.
TOOLs : rungate_set, rungate_report. Commande : /rungate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de recovergatekit (portes de reprise, volet 17), quotas par runquotakit (quotas d'execution, volet 6), confirmations par confirmgatekit (portes de confirmation, volet 16).

### 1739. schedreportkit

Contenu : SchedReport (tools/orchestration/sched_report.gd) : rapport d'ordonnancement : retards, charge, previsions, rapports.
TOOLs : schedreport_run, schedreport_report. Commande : /schedreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadforecastkit (prevision de charge, volet 8), journaux par worklogkit (journaux de travail, volet 4), series par timeserieskit (series temporelles, volet 8).

### 1740. scheddrillkit

Contenu : SchedDrill (tests/tools/sched_drill.gd) : banc de tests d'ordonnancement : scenarios charges, controles, rapports.
TOOLs : scheddrill_run, scheddrill_report. Commande : /scheddrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (scenarios factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadstepkit (paliers de charge, volet 6), gigue par jittercapkit (voisin), boucles par loopdrillkit (drills de boucle, volet 11).

## Lot 175 (1741-1750) : physique v6 — debris et destruction

### 1741. debrispoolkit

Contenu : DebrisPool (phys/pool/debris_pool.gd) : pool de debris : reservation, limites, recyclage, rapports.
TOOLs : debrispool_stats, debrispool_report. Commande : /debrispool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pools factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nodepoolkit (pools de noeuds, volet 9), budgets par physbudgetkit (budgets de physique, volet 11), apparitions par objectspawnkit (apparition d'objets, volet 12).

### 1742. fracturekit

Contenu : Fracture (phys/pool/fracture.gd) : fissures et casse : points de rupture, decoupage, rapports.
TOOLs : fracture_run, fracture_report. Commande : /fracture. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de temps physique, volet 11), collisions par collideauditkit (audits de collisions, volet 11), pieces par shatterplankit (voisin).

### 1743. shatterplankit

Contenu : ShatterPlan (phys/pool/shatter_plan.gd) : plans d'eclatement : pieces, limites, gabarits, rapports.
TOOLs : shatterplan_set, shatterplan_report. Commande : /shatterplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fracturekit (voisin), rayons par raycastkit (raycasts, volet 16), budgets par physbudgetkit (budgets de physique, volet 11).

### 1744. crumblekit

Contenu : Crumble (phys/pool/crumble.gd) : effondrement progressif : debris lents, poussieres, rapports.
TOOLs : crumble_run, crumble_report. Commande : /crumble. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (effondrements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de smokepuffkit (bouffees de fumee, volet 17), eclats de vent par windburstkit (bouffees de vent, volet 17), eclaboussures par splashfxkit (eclaboussures, volet 17).

### 1745. impactspawnkit

Contenu : ImpactSpawn (phys/pool/impact_spawn.gd) : impacts generatifs : debris au contact, quotas, rapports.
TOOLs : impactspawn_run, impactspawn_report. Commande : /impactspawn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (impacts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de impactfxkit (effets d'impact, volet 15), etincelles par sparkburstkit (eclats d'etincelles, volet 17), flammees par emitterkit (emetteurs, volet 17).

### 1746. debrislifekit

Contenu : DebrisLife (phys/pool/debris_life.gd) : duree de vie des debris : ages, fondus, purges, rapports.
TOOLs : debrislife_set, debrislife_report. Commande : /debrislife. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (durees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ageoutkit (mise a l'age, volet 17), recyclage par rescyclekit (recyclage de ressources, volet 12), horloges par tickreplankit (replans de tick, volet 17).

### 1747. sweepphyskit

Contenu : SweepPhys (phys/pool/sweep_phys.gd) : balayage physique : collisions larges, tri spatial, rapports.
TOOLs : sweepphys_run, sweepphys_report. Commande : /sweepphys. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (balayages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de raybatchkit (rayons par lots, volet 16), capteurs par sensorgridkit (grilles de capteurs, volet 16), masques par hitmaskkit (masques de touches, volet 16).

### 1748. debrisdebugkit

Contenu : DebrisDebug (tools/dev/debris_debug.gd) : debogage des debris : visuels, compteurs, rejeux, rapports.
TOOLs : debrisdebug_toggle, debrisdebug_report. Commande : /debrisdebug. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rejeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fluiddebugkit (debogage fluides, volet 17), rejeux par physreplaykit (rejeux physiques, volet 11), replans par pauseframekit (pauses de frame, volet 17).

### 1749. debrisbudgetkit

Contenu : DebrisBudget (phys/pool/debris_budget.gd) : budget des debris : stocks, couts, plafonds, rapports.
TOOLs : debrisbudget_set, debrisbudget_report. Commande : /debrisbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fluidbudgetkit (budgets de fluides, volet 17), registres par vramledgerkit (registres VRAM, volet 12), nodes budgets par nodebudgetkit (budgets de noeuds, volet 10).

### 1750. debrisdrillkit

Contenu : DebrisDrill (tests/tools/debris_drill.gd) : banc de tests des debris : scenes de casse, seuils, rapports.
TOOLs : debrisdrill_run, debrisdrill_report. Commande : /debrisdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physdrillkit (drills de physique, volet 16), charges par ramploadkit (charges croissantes, volet 9), budgets par debrisbudgetkit (voisin).

## Lot 176 (1751-1760) : reseau local v7 — telemetrie et diagnostic

### 1751. telemetrykit

Contenu : Telemetry (net/monitor/telemetry.gd) : telemetrie locale : compteurs, fenetres, export, rapports.
TOOLs : telemetry_run, telemetry_report. Commande : /telemetry. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (compteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journal d'evenements, volet 9), metriques ouvertes par openmetricskit (metriques ouvertes, volet 14), series par timeserieskit (series temporelles, volet 8).

### 1752. netgaugekit

Contenu : NetGauge (net/monitor/net_gauge.gd) : jauges reseau : debits, pertes, seuils, rapports.
TOOLs : netgauge_run, netgauge_report. Commande : /netgauge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jauges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bandwatchkit (surveillance de bande passante, volet 15), alarmes par alertrulekit (regles d'alerte, volet 8), registres par bandledgerkit (voisin).

### 1753. rttledgerkit

Contenu : RttLedger (net/monitor/rtt_ledger.gd) : registre de latences : pings, histogrammes, seuils, rapports.
TOOLs : rttledger_run, rttledger_report. Commande : /rttledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pings factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de latencybenchkit (bancs de latence, volet 9), boucles par loopbackkit (boucle locale, volet 15), graphes par histogramkit (voisin).

### 1754. flowmapkit

Contenu : FlowMap (net/monitor/flow_map.gd) : carte des flux : ports, routes, goulets, rapports.
TOOLs : flowmap_run, flowmap_report. Commande : /flowmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (flux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphlayoutkit (mise en page de graphes, volet 9), noeuds par nodelinkkit (noeuds et liens, volet 9), tracers par traceflowkit (traces de flux, volet 13).

### 1755. bandledgerkit

Contenu : BandLedger (net/monitor/band_ledger.gd) : registre de bande passante : quotas, pointes, rapports.
TOOLs : bandledger_run, bandledger_report. Commande : /bandledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bandwatchkit (surveillance de bande passante, volet 15), quotas par allocquotakit (quotas d'allocation, volet 4), pics par peakhuntkit (chasse aux pics, volet 8).

### 1756. nettracekit

Contenu : NetTrace (net/monitor/net_trace.gd) : traces reseau : paquets, etapes, filtres, rapports.
TOOLs : nettrace_start, nettrace_report. Commande : /nettrace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de traceflowkit (traces de flux, volet 13), erreurs par errtracekit (traces d'erreurs, volet 15), filtres par logquerykit (requetes de journal, volet 13).

### 1757. hopmeterkit

Contenu : HopMeter (net/monitor/hop_meter.gd) : mesure par sauts : sauts, temps par etape, rapports.
TOOLs : hopmeter_run, hopmeter_report. Commande : /hopmeter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sauts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de endpointhealthkit (sante des endpoints, volet 5), connexions par connlogkit (journal de connexions, volet 7), registres par rttledgerkit (voisin).

### 1758. losscountkit

Contenu : LossCount (net/monitor/loss_count.gd) : compteur de pertes : reemissions, motifs, rapports.
TOOLs : losscount_run, losscount_report. Commande : /losscount. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pertes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de offlinequeuekit (files hors ligne, volet 5), reemissions par resendplankit (plans de reemission, volet 17), pannes par netfaultkit (pannes reseau simulees, volet 17).

### 1759. jitterchartkit

Contenu : JitterChart (net/monitor/jitter_chart.gd) : graphes de gigue : courbes, pointes, seuils, rapports.
TOOLs : jitterchart_run, jitterchart_report. Commande : /jitterchart. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (courbes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de livechartkit (graphes temps reel, volet 14), gigue par jitterkit (gigue reseau, volet 7), plafonds par catchuplimkit (plafonds de rattrapage, volet 17).

### 1760. teledrillkit

Contenu : TeleDrill (tests/tools/tele_drill.gd) : banc de tests de telemetrie : charges, pannes simulees, rapports.
TOOLs : teledrill_run, teledrill_report. Commande : /teledrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netsimkit (simulation reseau, volet 15), drills par netdrillkit (drills reseau, volet 7), chaos par netfaultkit (pannes reseau simulees, volet 17).

## Lot 177 (1761-1770) : fichiers v8 — paquets et formats d'echange

### 1761. packbuildkit

Contenu : PackBuild (files/pack/pack_build.gd) : construction de paquets : manifestes, empreintes, rapports.
TOOLs : packbuild_run, packbuild_report. Commande : /packbuild. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de storepackkit (paquets de store, volet 11), formats par binformatkit (formats binaires, volet 4), empreintes par hashchainkit (chaines d'empreintes, volet 9).

### 1762. packextractkit

Contenu : PackExtract (files/pack/pack_extract.gd) : extraction de paquets : controles, restauration, rapports.
TOOLs : packextract_run, packextract_report. Commande : /packextract. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (extraction factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de archivereadkit (lecture d'archives, volet 14), verification par dataverifykit (verification des donnees, volet 11), ordre par restoreorderkit (ordre de restauration, volet 14).

### 1763. packlistkit

Contenu : PackList (files/pack/pack_list.gd) : contenu des paquets : index, tailles, roles, rapports.
TOOLs : packlist_run, packlist_report. Commande : /packlist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (contenus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datacatalogkit (catalogue de donnees, volet 10), fichiers par fileinfokit (informations de fichiers, volet 16), plafonds par packcheckkit (voisin).

### 1764. packcheckkit

Contenu : PackCheck (files/pack/pack_check.gd) : integrite des paquets : empreintes, versions, plafonds, rapports.
TOOLs : packcheck_run, packcheck_report. Commande : /packcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (controles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hashchainkit (chaines d'empreintes, volet 9), versions par schemaversionkit (versions de schemas, volet 11), guards par exportguardkit (gardes d'export, volet 8).

### 1765. packdiffkit

Contenu : PackDiff (files/pack/pack_diff.gd) : differences entre paquets : ajouts, retraits, poids, rapports.
TOOLs : packdiff_run, packdiff_report. Commande : /packdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (differences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datadiffkit (differences de donnees, volet 16), arbres par treecomparekit (comparaison d'arbres, volet 5), textes par difftextkit (differences de texte, volet 6).

### 1766. packindexkit

Contenu : PackIndex (files/pack/pack_index.gd) : index des paquets : recherche, plages, caches, rapports.
TOOLs : packindex_run, packindex_report. Commande : /packindex. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (index factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (hub de recherche, volet 14), lecture par lazypackkit (paquets paresseux, volet 5), caches par coldstorekit (stockage froid, volet 4).

### 1767. packstagingkit

Contenu : PackStaging (files/pack/pack_staging.gd) : zone de transit des paquets : etapes, retours arriere, rapports.
TOOLs : packstaging_stage, packstaging_report. Commande : /packstaging. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backupplankit (plans de sauvegarde, volet 14), plans de repli par planbkit (plan b, volet 6), versions par fileversionkit (versions de fichiers, volet 17).

### 1768. packmigrakit

Contenu : PackMigra (files/pack/pack_migra.gd) : migrations de paquets : versions, conversions, rapports.
TOOLs : packmigra_run, packmigra_report. Commande : /packmigra. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (migrations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemaversionkit (versions de schemas, volet 11), migrations par datamigrkit (migrations de donnees, volet 6), retours par migrrollbackkit (annulations de migration, volet 11).

### 1769. packledgerkit

Contenu : PackLedger (files/pack/pack_ledger.gd) : registre des paquets : historique, signatures, rapports.
TOOLs : packledger_run, packledger_report. Commande : /packledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diskledgerkit (registre disque, volet 14), evenements par evlogkit (journal d'evenements, volet 9), chaines par hashchainkit (chaines d'empreintes, volet 9).

### 1770. packdrillkit

Contenu : PackDrill (tests/tools/pack_drill.gd) : banc de tests des paquets : aller-retours, corruptions simulees, rapports.
TOOLs : packdrill_run, packdrill_report. Commande : /packdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (aller-retours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de roundtripkit (tests aller-retour, volet 8), conversions par convertdrillkit (drills de conversion, volet 14), chaos par diskfaultkit (pannes disque simulees, volet 17).

## Lot 178 (1771-1780) : accessibilite v3 — lecture confortable

### 1771. readguidekit

Contenu : ReadGuide (ui/access/read_guide.gd) : guides de lecture : rythmes, reperes, guides, rapports.
TOOLs : readguide_set, readguide_report. Commande : /readguide. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (guides factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de screenreadkit (lecture d'ecran, volet 9), sous-titres par subtitlekit (sous-titres, volet 13), fichiers par readalinekit (voisin).

### 1772. magnifocuskit

Contenu : MagniFocus (ui/access/magni_focus.gd) : loupe ciblee : zoom, suivi, plafonds, rapports.
TOOLs : magnifocus_set, magnifocus_report. Commande : /magnifocus. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zooms factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de zoomregionkit (zoom de zones, volet 9), panneaux par zoompanekit (panneaux de zoom, volet 17), suites par countbadgekit (badges de compte, volet 17).

### 1773. slowuikit

Contenu : SlowUi (ui/access/slow_ui.gd) : interface ralentie : animations etendues, pauses, rapports.
TOOLs : slowui_set, slowui_report. Commande : /slowui. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ralentissements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de slowmokit (ralenti, volet 16), animations par motionlesskit (animations coupees, volet 9), cadences par animuikit (animations d'ui, volet 15).

### 1774. readalinekit

Contenu : ReadALine (ui/access/read_a_line.gd) : lecture ligne a ligne : surlignage, rythme, rapport.
TOOLs : readaline_set, readaline_report. Commande : /readaline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lignes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de readaloudkit (lecture a voix haute, volet 9), narrateur par narratorkit (narrateur, volet 13), enveloppes par readguidekit (voisin).

### 1775. wordgapkit

Contenu : WordGap (ui/access/word_gap.gd) : espacement des mots : reglages, mesures, rapport.
TOOLs : wordgap_set, wordgap_report. Commande : /wordgap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (espacements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fontscalekit (echelle de police, volet 6), espacements par spacingkit (espacements, volet 15), tailles par textsizerkit (voisin).

### 1776. voicehintkit

Contenu : VoiceHint (ui/access/voice_hint.gd) : indices vocaux : annonces abregees, regles, rapport.
TOOLs : voicehint_set, voicehint_report. Commande : /voicehint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (annonces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ttsmoodkit (synthese vocale et humeur, volet 12), mixage par audiomixkit (mixage audio, volet 12), sorties par TTSService (socle).

### 1777. dysaidkit

Contenu : DysAid (ui/access/dys_aid.gd) : assistance dys : polices, contraste, rythme, rapport.
TOOLs : dysaid_set, dysaid_report. Commande : /dysaid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reglages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dysfontkit (polices dys, volet 9), contraste par highcontrastkit (contraste eleve, volet 13), labo par a11ylabkit (voisin).

### 1778. textsizerkit

Contenu : TextSizer (ui/access/text_sizer.gd) : taille de texte : echelons, limites, par panneau, rapport.
TOOLs : textsizer_set, textsizer_report. Commande : /textsizer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echelons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de viewportscalekit (echelle du viewport, volet 10), polices par fontpairkit (paires de polices, volet 15), echelons par fontscalekit (echelle de police, volet 6).

### 1779. a11ykeykit

Contenu : A11yKey (ui/access/a11y_key.gd) : raccourcis d'accessibilite : navigations clavier, profils, rapport.
TOOLs : a11ykey_set, a11ykey_report. Commande : /a11ykey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (raccourcis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keynavkit (navigation clavier, volet 9), une main par onehandkit (utilisateurs a une main, volet 13), accords par chordkeykit (accords de touches, volet 16).

### 1780. a11ylabkit

Contenu : A11yLab (tools/dev/a11y_lab.gd) : laboratoire d'accessibilite : audits, simulations, rapports.
TOOLs : a11ylab_run, a11ylab_report. Commande : /a11ylab. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11yauditkit (audit d'accessibilite, dump), tests d'ui par uitestkit (tests d'ui, volet 14), profils par a11yprofilekit (profils d'accessibilite, volet 13).

## Lot 179 (1781-1790) : utilitaires v5 — formats de nombres

### 1781. numshortkit

Contenu : NumShort (tools/fmt/num_short.gd) : reductions de nombres : formes courtes, plafonds, rapports.
TOOLs : numshort_run, numshort_report. Commande : /numshort. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (nombres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de numstylekit (styles de nombres, volet 6), pages par pagerkit (pagination, volet 5), formats par numlocalekit (voisin).

### 1782. deltafmtkit

Contenu : DeltaFmt (tools/fmt/delta_fmt.gd) : formats de deltas : plus et moins, couleurs, plafonds, rapports.
TOOLs : deltafmt_run, deltafmt_report. Commande : /deltafmt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (deltas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de colorscalekit (echelles de couleur, volet 5), tendances par trendkit (tendances, volet 8), nombres par numshortkit (voisin).

### 1783. unitcastkit

Contenu : UnitCast (tools/fmt/unit_cast.gd) : conversions d'unites : tables, tolerances, rapports.
TOOLs : unitcast_run, unitcast_report. Commande : /unitcast. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de measurekit (mesures, volet 6), durees par durfmtkit (voisin), troncs par bytesizekit (voisin).

### 1784. percentfmtkit

Contenu : PercentFmt (tools/fmt/percent_fmt.gd) : formats de pourcentages : arrondis, plages, styles, rapports.
TOOLs : percentfmt_run, percentfmt_report. Commande : /percentfmt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pourcentages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de numstylekit (styles de nombres, volet 6), camemberts par chartpiekit (graphes en secteurs, volet 14), plages par spreadkit (voisin).

### 1785. moneyplainkit

Contenu : MoneyPlain (tools/fmt/money_plain.gd) : montants sans symbole : formats, precision, rapports.
TOOLs : moneyplain_run, moneyplain_report. Commande : /moneyplain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (montants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de costtrackkit (suivi des couts, volet 9), quotas par allocquotakit (quotas d'allocation, volet 4), nombres par numlocalekit (voisin).

### 1786. bytesizekit

Contenu : ByteSize (tools/fmt/byte_size.gd) : tailles en octets : unites, seuils, precision, rapports.
TOOLs : bytesize_run, bytesize_report. Commande : /bytesize. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tailles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lzminikit (compression, volet 4), textures par texmemkit (memoire de textures, volet 10), registres par vramledgerkit (registres VRAM, volet 12).

### 1787. durfmtkit

Contenu : DurFmt (tools/fmt/dur_fmt.gd) : formats de durees : horloges, plages, formes compactes, rapports.
TOOLs : durfmt_run, durfmt_report. Commande : /durfmt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (durees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mockclockkit (horloge de test, volet 6), marques par timemarkkit (marques de temps, volet 7), conversions par unitcastkit (voisin).

### 1788. numlocalekit

Contenu : NumLocale (tools/fmt/num_locale.gd) : nombres localises : separateurs, conventions, rapport.
TOOLs : numlocale_set, numlocale_report. Commande : /numlocale. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conventions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datefmtkit (formats de dates, volet 13), pluriels par pluralrulekit (regles de pluriel, volet 13), cles par i18nkit (socle).

### 1789. fmtlintkit

Contenu : FmtLint (tools/fmt/fmt_lint.gd) : linter de formats : incoherences, regles, rapports.
TOOLs : fmtlint_run, fmtlint_report. Commande : /fmtlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de naminglintkit (lint de nommage, volet 7), style par stylelintkit (lint de style, volet 7), grammaire par summarylintkit (voisin).

### 1790. fmtdrillkit

Contenu : FmtDrill (tests/tools/fmt_drill.gd) : banc de tests des formats : cas bornes, arrondis, rapports.
TOOLs : fmtdrill_run, fmtdrill_report. Commande : /fmtdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de edgecasekit (cas limites, volet 6), aller-retours par roundtripkit (tests aller-retour, volet 8), regles par fmtlintkit (voisin).

## Lot 180 (1791-1800) : gouvernance — bilan des 1800

### 1791. parcmapkit

Contenu : ParcMap (gov/parc/parc_map.gd) : carte du parc de kits : etats, ages, dependances, rapports.
TOOLs : parcmap_run, parcmap_report. Commande : /parcmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de portfoliokit (portefeuille, volet 17), archives par archivemapkit (carte des archives, volet 17), graphes par importgraphkit (graphes d'imports, volet 7).

### 1792. volettrendkit

Contenu : VoletTrend (gov/parc/volet_trend.gd) : tendances des volets : rythmes, comparaisons, rapports.
TOOLs : volettrend_run, volettrend_report. Commande : /volettrend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeserieskit (series temporelles, volet 8), risques par risktrendkit (tendances de risques, volet 16), courbes par chartlinekit (graphes en courbes, volet 14).

### 1793. planhorizonkit

Contenu : PlanHorizon (gov/parc/plan_horizon.gd) : horizon de planification : caps, jalons, revisions, rapports.
TOOLs : planhorizon_set, planhorizon_report. Commande : /planhorizon. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de horizonkit (horizons, volet 9), plans de volets par voletplankit (plans de volets, volet 15), jalons par waypointkit (jalons, volet 6).

### 1794. auditcostkit

Contenu : AuditCost (gov/parc/audit_cost.gd) : cout des audits : heures, portees, plafonds, rapports.
TOOLs : auditcost_run, auditcost_report. Commande : /auditcost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (couts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lotauditkit (audits de lots, volet 15), tarifs par effortcalibkit (calibrage d'effort, volet 9), budgets par allocquotakit (quotas d'allocation, volet 4).

### 1795. savoircheckkit

Contenu : SavoirCheck (gov/parc/savoir_check.gd) : controle du savoir : entrees a jour, doublons de savoir, rapports.
TOOLs : savoircheck_run, savoircheck_report. Commande : /savoircheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de knowledgesynckit (synchronisation du savoir, volet 8), curation par lessonscuratekit (curation des lecons, volet 17), doublons par dedupefilekit (dedoublonnage, volet 17).

### 1796. welcomepackkit

Contenu : WelcomePack (gov/parc/welcome_pack.gd) : paquet d'accueil : guides, premiers pas, rapports.
TOOLs : welcomepack_run, welcomepack_report. Commande : /welcomepack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de onboardingkit (montee en main, volet 9), premier jour par firstdaykit (parcours du premier jour, volet 15), demarrage par starterpackkit (paquet de demarrage, volet 13).

### 1797. lastgatekit

Contenu : LastGate (gov/parc/last_gate.gd) : derniere porte : controles finaux, listes, rapports.
TOOLs : lastgate_run, lastgate_report. Commande : /lastgate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de finalcheckkit (controle final, volet 2), maitrice d'or par goldmasterkit (maitrise d'or, volet 11), audits par govauditkit (audits de gouvernance, volet 8).

### 1798. chantiercheckkit

Contenu : ChantierCheck (gov/parc/chantier_check.gd) : controles de chantier : taches ouvertes, dettes, rapports.
TOOLs : chantiercheck_run, chantiercheck_report. Commande : /chantiercheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chantiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debtboardkit (tableaux de dette, volet 7), focus par focusauditkit (audits de focus, volet 14), blocages par blockerkit (blocages, volet 6).

### 1799. climaxkit

Contenu : Climax (gov/bilan/climax.gd) : bilan des 1800 : scores, synthese, suites, rapports.
TOOLs : climax_run, climax_report. Commande : /climax. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sumscorekit (score cumule, volet 17), bilans par summitkit (bilan des 1700, volet 17), indicateurs par kpiboardkit (tableaux d'indicateurs, volet 16).

### 1800. relevekit

Contenu : Releve (gov/bilan/releve.gd) : releve du cap des 1800 : jalons, passations, cap, rapports.
TOOLs : releve_run, releve_report. Commande : /releve. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (releves factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sillagekit (sillage, volet 17), passations par passationkit (passations, volet 15), continuite par continuumkit (continuite, volet 16).