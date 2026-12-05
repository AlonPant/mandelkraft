# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 23 (2201 a 2300)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300), volet 14 (1301 a 1400), volet 15 (1401 a 1500), volet 16 (1501 a 1600), volet 17 (1601 a 1700), volet 18 (1701 a 1800), volet 19 (1801 a 1900), volet 20 (1901 a 2000) et volet 21 (2001 a 2100), volet 22 (2101 a 2200). Treizieme volet post-millier : ces 100 monolithes (2201 a 2300, lots 221 a 230) poursuivent le programme apres-2300 : IA locale v22 (questions de clarification), autonomie v15 (habitudes et routines), interface v17 (recherche rapide), documentation v2 (documents), alertes v3 (reflexes), reseau local v11 (ping), physique v9 (aeronautique), tests v16 (couverture v2), performance v3 (vitesse) et gouvernance du bilan des 2300. A construire UNIQUEMENT apres la completetion totale des volets 1 a 22, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 2200 noms des volets 1 a 22 (verification mecanique faite contre les listes completes, un candidat remplace (covergapkit deja pris au volet 10, remplace par covholekit)). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 22 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, gizmotoolkit, undosessionkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit, les kits des volets 16 et 17 : modelfilekit, systempromptkit, fewshotbankkit, styletunekit, domainglosskit, evalsmokekit, modelrollkit, promptcheckkit, promptcostkit, tunedrillkit, tabgroupkit, tabrestorekit, viewsplitkit, paneldockkit, layoutgridkit, panelfoldkit, panelpinkit, quickswitchkit, uidumpkit, laydrillkit, schemafrozekit, fieldtypekit, nullrulekit, keyrefkit, uniquekeykit, indexplankit, datadiffkit, schemadocskit, enumvalkit, datadrillkit, tickbudgetkit, fixedstepkit, timebankkit, pausetreekit, slowmokit, fastforwardkit, timerpoolkit, deadlinekit, worldclockkit, timedrillkit, raycastkit, raybatchkit, hitmaskkit, lineofsightkit, sightocclkit, sensorgridkit, areatrigkit, sensordebugkit, sensorcalibkit, physdrillkit, agentpermkit, actionquotakit, dangerlistkit, confirmgatekit, promptwallkit, agentundokit, agentauditkit, agentsandboxkit, agentguardkit, gatedrillkit, projdumpkit, exportmanifestkit, importmanifestkit, pathnormkit, encauditkit, bomguardkit, assocmapkit, bigblobkit, fileinfokit, interopdrillkit, chordkeykit, leaderkeykit, modalkeyskit, keymapdiffkit, keyconflictkit, holdrepeatkit, keyhintkit, keymapportkit, keyprofilekit, keydrillkit, kitintegkit, kitcrosskit, ordercheckkit, sisokit, mockregistrykit, fixturesharekit, testmatrixkit, shardplankit, flakycapkit, integdrillkit, trimrevkit, kpiboardkit, decisionreplaykit, govmetricskit, stewardcalkit, chartersynckit, risktrendkit, debtburnkit, altitudekit, continuumkit, chatjournalkit, convothreadkit, askhistorykit, replydraftkit, sessionrecapkit, convstatskit, tonecheckkit, longturnkit, talkbudgetkit, chatdrillkit, previewpanekit, thumbgridkit, zoompanekit, peekpanekit, minichartkit, countbadgekit, uibookmarkkit, inspectorpeekkit, tooltipdeckkit, uidrillkit, dedupefilekit, matchkeykit, mergeconfkit, dupeboardkit, fuzzykeykit, keysalvagekit, rowlineagekit, crossfilekit, diffrepairkit, reconcdrillkit, tickledgerkit, catchuplimkit, driftalertkit, realsyncmapkit, jumpauditkit, pauseframekit, waitbudgetkit, tickreplankit, slowfitkit, timereportkit, particlepoolkit, emitterkit, fluidgridkit, splashfxkit, windburstkit, smokepuffkit, sparkburstkit, fluiddebugkit, fluidbudgetkit, partidrillkit, msgqueuekit, channellistkit, pubsubminikit, syncflushkit, ackledgerkit, resendplankit, msgprioritykit, chanbudgetkit, msginspectkit, msgdrillkit, fileversionkit, versiondiffkit, trashvaultkit, undeletekit, snapshotringkit, filechainkit, renamebatchkit, trashruleskit, ageoutkit, filedrillkit, pointertunekit, clickstreakkit, dragghostkit, gesturelintkit, scrollfixkit, hoverdelaykit, pointerradialkit, cursorrevealkit, clickauditkit, pointerdrillkit, chaosplankit, faultschedulekit, crashseedkit, netfaultkit, diskfaultkit, timingchaoskit, orderchaoskit, recovergatekit, chaosreportkit, chaosdrillkit, portfoliokit, parchealthkit, archivemapkit, lessonscuratekit, riskopenkit, transitplankit, voletreviewkit, sumscorekit, summitkit, sillagekit, les kits du volet 18 : summarizerkit, keypointskit, digestmergekit, notestackkit, outlinegenkit, synthverifykit, recapbankkit, condenskit, summarylintkit, synthdrillkit, listflowkit, sortablekit, rowgroupkit, colchooserkit, cellrankkit, stickyheadkit, resizecolkit, totalrowkit, gridexportkit, griddrillkit, meanmedkit, spreadkit, quartilekit, percentilekit, corrcheckkit, trendspotkit, histogramkit, bootsamplekit, regfitkit, statdrillkit, slotplankit, prioagekit, afterchainkit, cycleweightkit, idlefillkit, jittercapkit, dropoldestkit, rungatekit, schedreportkit, scheddrillkit, debrispoolkit, fracturekit, shatterplankit, crumblekit, impactspawnkit, debrislifekit, sweepphyskit, debrisdebugkit, debrisbudgetkit, debrisdrillkit, telemetrykit, netgaugekit, rttledgerkit, flowmapkit, bandledgerkit, nettracekit, hopmeterkit, losscountkit, jitterchartkit, teledrillkit, packbuildkit, packextractkit, packlistkit, packcheckkit, packdiffkit, packindexkit, packstagingkit, packmigrakit, packledgerkit, packdrillkit, readguidekit, magnifocuskit, slowuikit, readalinekit, wordgapkit, voicehintkit, dysaidkit, textsizerkit, a11ykeykit, a11ylabkit, numshortkit, deltafmtkit, unitcastkit, percentfmtkit, moneyplainkit, bytesizekit, durfmtkit, numlocalekit, fmtlintkit, fmtdrillkit, parcmapkit, volettrendkit, planhorizonkit, auditcostkit, savoircheckkit, welcomepackkit, lastgatekit, chantiercheckkit, climaxkit, relevekit), les kits du volet 19 : thinkbookkit, workstackkit, recalltopkit, memringkit, focusramkit, turnramkit, quickrecallkit, jotramkit, workmemlintkit, workmemdrillkit, plansagkit, planlintkit, replannerkit, fallbackplankit, steprankkit, planmergekit, branchoutkit, planmockkit, plancostkit, plandrillkit, friseviewkit, tlzoomkit, laneplotkit, epochpickkit, tickscalekit, spanscrubkit, markribbonkit, eventripplekit, friselintkit, frisedrillkit, trustquotakit, grantlogkit, denyscalekit, scopefoldkit, rotauditkit, quorafencekit, sealbadgekit, sealdriftkit, permscankit, securdrillkit, rowfoldkit, colalignkit, unitscalekit, keynormkit, fuzzymergekit, crossjoinlitekit, normruleskit, nullfillkit, shapelintkit, normdrillkit, contentidxkit, extgrepkit, tagsweepkit, metarowkit, filefacetkit, idxpatchkit, staleidxkit, facetcountkit, contentdiffkit, idxdrillkit, clickseqkit, dragsimkit, keyseqsimkit, focuswalkkit, a11ysimkit, guitracekit, eventreplaykit, inputchaoskit, uimockkit, interdrillkit, calwindowkit, priowheelkit, gapfinderkit, slotfairkit, calendarlintkit, shiftswapkit, overtguardkit, quietzonekit, cronlintkit, caldrillkit, scenesnipkit, nodeclonekit, anchorhintkit, scenegridkit, scenehealthkit, prefabformkit, scriptgadgetkit, groupcommitkit, scenedocskit, scenedrillkit, govgenkit, auditfairkit, loopbankkit, goalsumkit, trendtextkit, stewarddimkit, transcheckkit, reportseedkit, ampleurkit, vigiekit), les kits du volet 20 : translflowkit, glosspickkit, tonematchkit, localelintkit, dialadaptkit, idiomcheckkit, translretrykit, semdiffkit, voicetintkit, transldrillkit, cmdbarkit, palfilterkit, aliasfindkit, recentcmdkit, cmdbudgetkit, macrobindkit, cmdwalkkit, cmdimportkit, cmdexportkit, cmddrillkit, treewatchkit, twinfindkit, hardlinkkit, sparsecopykit, junctmapkit, depthguardkit, moveauditkit, copyauditkit, namemapkit, treedrillkit, syncplankit, deltasendkit, conflictmapkit, synccheckkit, syncpausekit, peersigkit, syncmeterkit, portsetkit, localmirkit, syncdrillkit, cleanrowkit, trimsetkit, unitnormkit, datemaskkit, nullmaskkit, dupemapkit, refloopkit, qualscorekit, qualreportkit, qualdrillkit, ropephyskit, clothgridkit, pulleykit, chainsimkit, pendulumkit, springmeshkit, ropetensionkit, clothdebugkit, clothbudgetkit, ropedrillkit, framegatekit, splitbudgetkit, renderrankkit, framemeterkit, sliceplankit, framelockkit, catchupplankit, framewatchkit, ticksharekit, framedrillkit, suiteagekit, suitelintkit, flakehuntkit, slowcasekit, suitemeterkit, randorderkit, suiteportkit, dupetestkit, suiteplankit, suitedrillkit, cryptlogkit, keyhousekit, saltvaultkit, keyrenewkit, cryptplankit, keytestkit, cryptmeterkit, keycellkit, keyledgerkit, cryptdrillkit, govtrendkit, auditrollkit, debtclampkit, roadcapkit, savoirmapkit, relayplankit, gateauditkit, tempokit, pharekit, audelakit), les kits du volet 21 : memconsolkit, forgetplankit, dormancykit, recallcurvekit, spacedrepkit, memfadekit, memtrimkit, membookkit, memmeterkit, memdrillkit, delegrailkit, taskswapkit, crewplankit, dutylistkit, relaisplankit, shiftlogkit, roleladderkit, cowatchkit, delegauditkit, delegdrillkit, voicecarekit, dicteekit, punctpickkit, speechlintkit, voicepadkit, livecaptkit, speechsegkit, voicetestkit, voicetrimkit, voicedrillkit, coldtierkit, iceboxkit, iceindexkit, meltplankit, coldcostkit, frostguardkit, icecopykit, icediffkit, icetrashkit, icedrillkit, winstackkit, zonetilekit, layoutdiffkit, workspotkit, untanglekit, zonesnapkit, winledgerkit, focuszonekit, winrecyclekit, windrillkit, scatterkit, heatmapkit, boxplotkit, areachartkit, donutkit, treemapkit, sankeyminikit, legengridkit, axestrimkit, vizdrillkit, beaconkit, svcledgerkit, pinggaugekit, rotadutykit, loadwheelkit, handshakekit, pulsebeatkit, healplankit, failsetkit, discodrillkit, loadmixkit, spikecampkit, loadfeelkit, capcurvekit, stressbeltkit, loadseedkit, peakschedkit, hardloopkit, loadledgerkit, loaddrillkit, spatialmixkit, pan3dkit, reverbkit, echotrailkit, hrtffitkit, earconkit, duckmixkit, cliptrimkit, mixguardkit, mixdrillkit, govpulsekit, auditdeckkit, debtcurvekit, roadrailkit, savoirwellkit, relaycastkit, gatescorekit, stewarchkit, balisekit, capstonekit, les kits du volet 22 : schemaoutkit, outtemplkit, outstrictkit, outrepairkit, outcoercekit, fieldguardkit, outcompactkit, outexamplekit, outdiffkit, outdrillkit, autonometerkit, steplimitkit, loopcostkit, taskvelokit, stuckmeterkit, planrankkit, agentpacekit, deciscorekit, crewledgerkit, autodrillkit, glyphcachekit, richspankit, caretmarkkit, textmeterkit, wraplintkit, fontfitkit, kernhintkit, fontstackkit, glyphtestkit, fontdrillkit, dirpulsekit, debouncekit, filebatchkit, warmfolderkit, eventfunnelkit, gatedirkit, dirledgerkit, dircostkit, diralarmkit, dirprobekit, recettestepkit, recettecheckkit, rollchestkit, datachefkit, recetteportkit, shadowtabkit, drymigrkit, recettediffkit, recetteledgerkit, recettedrillkit, pathjailkit, pathtightkit, relguardkit, climbguardkit, linktrapkit, rawpathkit, pathscankit, jailauditkit, pathledgerkit, jaildrillkit, zipstreamkit, codecpatchkit, predictlitekit, chunkstreamkit, streamtapkit, deltabitkit, bitstitchkit, zipverifkit, zipledgerkit, zipdrillkit, shadowcastkit, raytracekit, ripplepoolkit, wavecavernkit, lightmeterkit, shadowmapkit, waveleakkit, shadowdebugkit, shadowquotakit, shadowdrillkit, greencopkit, redfirstkit, assertdeepkit, assertwatchkit, flipseedkit, mutcheckkit, greenwatchkit, failprobekit, greenledgerkit, greendrillkit, govscalekit, auditmixkit, debtshelfkit, roadchoicekit, savoirdiffkit, bridgemapkit, gatepickkit, stewardfairkit, clocherkit, clartekit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 221 (2201-2210) : IA locale v22 — questions de clarification

### 2201. askplankit

Contenu : AskPlan (ai/questions/askplan.gd) : plans de questions : besoins, cibles, rapports.
TOOLs : askplan_run, askplan_report. Commande : /askplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (besoins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentplankit (plans d'agent, volet 13), rapports par askhistorykit (historiques de questions, volet 17), prolongement par clarifloopkit (voisin).

### 2202. clarifloopkit

Contenu : ClarifLoop (ai/questions/clarifloop.gd) : boucles de clarification : tours, sorties, rapports.
TOOLs : clarifloop_sync, clarifloop_report. Commande : /clarifloop. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (tours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stepverifkit (verifications d'etapes, volet 13), appui par agentplankit (plans d'agent, volet 13), controles par answerpoolkit (voisin).

### 2203. answerpoolkit

Contenu : AnswerPool (ai/questions/answerpool.gd) : reserves de reponses : fonds, puits, rapports.
TOOLs : answerpool_plan, answerpool_report. Commande : /answerpool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de askhistorykit (historiques de questions, volet 17), reperes par stepverifkit (verifications d'etapes, volet 13), filets par askbudgetkit (voisin).

### 2204. askbudgetkit

Contenu : AskBudget (ai/questions/askbudget.gd) : budgets de questions : quotas, plafonds, rapports.
TOOLs : askbudget_set, askbudget_report. Commande : /askbudget. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentplankit (plans d'agent, volet 13), controle par askhistorykit (historiques de questions, volet 17), panorama par ambigmeterkit (voisin).

### 2205. ambigmeterkit

Contenu : AmbigMeter (ai/questions/ambigmeter.gd) : jauges d'ambiguite : brouillards, capteurs, rapports.
TOOLs : ambigmeter_run, ambigmeter_report. Commande : /ambigmeter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (brouillards factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stepverifkit (verifications d'etapes, volet 13), habillage par askhistorykit (historiques de questions, volet 17), verification par askrankkit (voisin).

### 2206. askrankkit

Contenu : AskRank (ai/questions/askrank.gd) : rangs de questions : priorites, classements, rapports.
TOOLs : askrank_sync, askrank_report. Commande : /askrank. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (priorites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de askhistorykit (historiques de questions, volet 17), verification par agentplankit (plans d'agent, volet 13), aides par askcachekit (voisin).

### 2207. askcachekit

Contenu : AskCache (ai/questions/askcache.gd) : caches de reponses : saisies, vidanges, rapports.
TOOLs : askcache_plan, askcache_report. Commande : /askcache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (saisies factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stepverifkit (verifications d'etapes, volet 13), relais par agentplankit (plans d'agent, volet 13), poursuite par answerscorekit (voisin).

### 2208. answerscorekit

Contenu : AnswerScore (ai/questions/answerscore.gd) : scores de reponses : notes, seuils, rapports.
TOOLs : answerscore_set, answerscore_report. Commande : /answerscore. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (notes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de askhistorykit (historiques de questions, volet 17), filet par stepverifkit (verifications d'etapes, volet 13), complements par askauditkit (voisin).

### 2209. askauditkit

Contenu : AskAudit (ai/questions/askaudit.gd) : audits de questions : traces, ecarts, rapports.
TOOLs : askaudit_run, askaudit_report. Commande : /askaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentplankit (plans d'agent, volet 13), rapports par stepverifkit (verifications d'etapes, volet 13), prolongement par askdrillkit (voisin).

### 2210. askdrillkit

Contenu : AskDrill (ai/questions/askdrill.gd) : drill de clarification : familles, pannes, charges.
TOOLs : askdrill_sync, askdrill_report. Commande : /askdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de askhistorykit (historiques de questions, volet 17), appui par agentplankit (plans d'agent, volet 13), panorama par agentplankit (plans d'agent, volet 13). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 222 (2211-2220) : autonomie v15 — habitudes et routines

### 2211. habitformkit

Contenu : HabitForm (ai/habitudes/habitform.gd) : formations d'habitudes : declencheurs, primes, rapports.
TOOLs : habitform_run, habitform_report. Commande : /habitform. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (declencheurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mockclockkit (horloges factices, volet 6), rapports par calwindowkit (fenetres de calendrier, volet 19), prolongement par ritualsetkit (voisin).

### 2212. ritualsetkit

Contenu : RitualSet (ai/habitudes/ritualset.gd) : rituels : suites, gestes, rapports.
TOOLs : ritualset_sync, ritualset_report. Commande : /ritualset. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (suites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reviewcadencekit (cadences de revue, volet 7), appui par mockclockkit (horloges factices, volet 6), controles par routclockkit (voisin).

### 2213. routclockkit

Contenu : RoutClock (ai/habitudes/routclock.gd) : horloges de routines : alarmes, avertisseurs, rapports.
TOOLs : routclock_plan, routclock_report. Commande : /routclock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (alarmes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de calwindowkit (fenetres de calendrier, volet 19), reperes par reviewcadencekit (cadences de revue, volet 7), filets par habitmeterkit (voisin).

### 2214. habitmeterkit

Contenu : HabitMeter (ai/habitudes/habitmeter.gd) : jauges d'habitudes : series, ruptures, rapports.
TOOLs : habitmeter_set, habitmeter_report. Commande : /habitmeter. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mockclockkit (horloges factices, volet 6), controle par calwindowkit (fenetres de calendrier, volet 19), panorama par routauditkit (voisin).

### 2215. routauditkit

Contenu : RoutAudit (ai/habitudes/routaudit.gd) : audits de routines : suites, oublis, rapports.
TOOLs : routaudit_run, routaudit_report. Commande : /routaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (oublis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reviewcadencekit (cadences de revue, volet 7), habillage par calwindowkit (fenetres de calendrier, volet 19), verification par routwheelkit (voisin).

### 2216. routwheelkit

Contenu : RoutWheel (ai/habitudes/routwheel.gd) : roues de routines : tours, axes, rapports.
TOOLs : routwheel_sync, routwheel_report. Commande : /routwheel. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (tours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mockclockkit (horloges factices, volet 6), verification par reviewcadencekit (cadences de revue, volet 7), aides par habitlintkit (voisin).

### 2217. habitlintkit

Contenu : HabitLint (ai/habitudes/habitlint.gd) : peluches d'habitudes : derives, corrections, rapports.
TOOLs : habitlint_plan, habitlint_report. Commande : /habitlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (derives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de calwindowkit (fenetres de calendrier, volet 19), relais par mockclockkit (horloges factices, volet 6), poursuite par routslotkit (voisin).

### 2218. routslotkit

Contenu : RoutSlot (ai/habitudes/routslot.gd) : creneaux de routines : cases, zones, rapports.
TOOLs : routslot_set, routslot_report. Commande : /routslot. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cases factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reviewcadencekit (cadences de revue, volet 7), filet par calwindowkit (fenetres de calendrier, volet 19), complements par routledgerkit (voisin).

### 2219. routledgerkit

Contenu : RoutLedger (ai/habitudes/routledger.gd) : registres de routines : suites, scores, audits.
TOOLs : routledger_run, routledger_report. Commande : /routledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mockclockkit (horloges factices, volet 6), rapports par calwindowkit (fenetres de calendrier, volet 19), prolongement par routdrillkit (voisin).

### 2220. routdrillkit

Contenu : RoutDrill (ai/habitudes/routdrill.gd) : drill de routines : familles, pannes, charges.
TOOLs : routdrill_sync, routdrill_report. Commande : /routdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reviewcadencekit (cadences de revue, volet 7), appui par mockclockkit (horloges factices, volet 6), panorama par mockclockkit (horloges factices, volet 6). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 223 (2221-2230) : interface v17 — recherche rapide

### 2221. findtopkit

Contenu : FindTop (ui/recherche/findtop.gd) : sommets de recherche : podiums, marges, rapports.
TOOLs : findtop_run, findtop_report. Commande : /findtop. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (podiums factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (carrefours de recherche, volet 14), rapports par contentidxkit (index de contenu, volet 19), prolongement par findfacetkit (voisin).

### 2222. findfacetkit

Contenu : FindFacet (ui/recherche/findfacet.gd) : facettes de recherche : faces, rognages, rapports.
TOOLs : findfacet_sync, findfacet_report. Commande : /findfacet. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (faces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filefacetkit (facettes de fichiers, volet 19), appui par contentidxkit (index de contenu, volet 19), controles par findprevkit (voisin).

### 2223. findprevkit

Contenu : FindPrev (ui/recherche/findprev.gd) : apercus de recherche : vignettes, ombres, rapports.
TOOLs : findprev_plan, findprev_report. Commande : /findprev. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vignettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (carrefours de recherche, volet 14), reperes par filefacetkit (facettes de fichiers, volet 19), filets par quickfindkit (voisin).

### 2224. quickfindkit

Contenu : QuickFind (ui/recherche/quickfind.gd) : trouvailles rapides : eclairs, molettes, rapports.
TOOLs : quickfind_set, quickfind_report. Commande : /quickfind. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (eclairs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contentidxkit (index de contenu, volet 19), controle par searchhubkit (carrefours de recherche, volet 14), panorama par findsortkit (voisin).

### 2225. findsortkit

Contenu : FindSort (ui/recherche/findsort.gd) : tris de recherche : ordres, poids, rapports.
TOOLs : findsort_run, findsort_report. Commande : /findsort. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filefacetkit (facettes de fichiers, volet 19), habillage par searchhubkit (carrefours de recherche, volet 14), verification par findnoteskit (voisin).

### 2226. findnoteskit

Contenu : FindNotes (ui/recherche/findnotes.gd) : notes de recherche : annexes, surlignages, rapports.
TOOLs : findnotes_sync, findnotes_report. Commande : /findnotes. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (annexes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contentidxkit (index de contenu, volet 19), verification par filefacetkit (facettes de fichiers, volet 19), aides par findperfkit (voisin).

### 2227. findperfkit

Contenu : FindPerf (ui/recherche/findperf.gd) : delais de recherche : chronometres, detours, rapports.
TOOLs : findperf_plan, findperf_report. Commande : /findperf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chronometres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (carrefours de recherche, volet 14), relais par contentidxkit (index de contenu, volet 19), poursuite par findauditkit (voisin).

### 2228. findauditkit

Contenu : FindAudit (ui/recherche/findaudit.gd) : audits de recherche : requetes, derives, rapports.
TOOLs : findaudit_set, findaudit_report. Commande : /findaudit. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (requetes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filefacetkit (facettes de fichiers, volet 19), filet par contentidxkit (index de contenu, volet 19), complements par findlintkit (voisin).

### 2229. findlintkit

Contenu : FindLint (ui/recherche/findlint.gd) : peluches de recherche : etranges, redresses, rapports.
TOOLs : findlint_run, findlint_report. Commande : /findlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etranges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (carrefours de recherche, volet 14), rapports par filefacetkit (facettes de fichiers, volet 19), prolongement par finddrillkit (voisin).

### 2230. finddrillkit

Contenu : FindDrill (ui/recherche/finddrill.gd) : drill de recherche : familles, pannes, charges.
TOOLs : finddrill_sync, finddrill_report. Commande : /finddrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contentidxkit (index de contenu, volet 19), appui par searchhubkit (carrefours de recherche, volet 14), panorama par searchhubkit (carrefours de recherche, volet 14). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 224 (2231-2240) : documentation v2 — documents

### 2231. docplankit

Contenu : DocPlan (io/docs/docplan.gd) : plans de docs : chapitres, chantiers, rapports.
TOOLs : docplan_run, docplan_report. Commande : /docplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chapitres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (constructions de docs, volet 2), rapports par readguidekit (guides de lecture, volet 18), prolongement par docstatkit (voisin).

### 2232. docstatkit

Contenu : DocStat (io/docs/docstat.gd) : statistiques de docs : volumes, pentes, rapports.
TOOLs : docstat_sync, docstat_report. Commande : /docstat. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (volumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de readguidekit (guides de lecture, volet 18), appui par docsbuildkit (constructions de docs, volet 2), controles par doclintkit (voisin).

### 2233. doclintkit

Contenu : DocLint (io/docs/doclint.gd) : peluches de docs : maladresses, retouches, rapports.
TOOLs : doclint_plan, doclint_report. Commande : /doclint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (maladresses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de usageexamplekit (exemples d'usage, volet 4), reperes par readguidekit (guides de lecture, volet 18), filets par tocforgekit (voisin).

### 2234. tocforgekit

Contenu : TocForge (io/docs/tocforge.gd) : forges de sommaires : entrees, niveaux, rapports.
TOOLs : tocforge_set, tocforge_report. Commande : /tocforge. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (entrees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (constructions de docs, volet 2), controle par usageexamplekit (exemples d'usage, volet 4), panorama par docdiffkit (voisin).

### 2235. docdiffkit

Contenu : DocDiff (io/docs/docdiff.gd) : differences de docs : ajouts, retraits, rapports.
TOOLs : docdiff_run, docdiff_report. Commande : /docdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (retraits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de readguidekit (guides de lecture, volet 18), habillage par docsbuildkit (constructions de docs, volet 2), verification par docrelaiskit (voisin).

### 2236. docrelaiskit

Contenu : DocRelais (io/docs/docrelais.gd) : relais de docs : passations, suites, rapports.
TOOLs : docrelais_sync, docrelais_report. Commande : /docrelais. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (passations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de usageexamplekit (exemples d'usage, volet 4), verification par readguidekit (guides de lecture, volet 18), aides par spellminikit (voisin).

### 2237. spellminikit

Contenu : SpellMini (io/docs/spellmini.gd) : controles d'orthographe : coquilles, dictionnaires, rapports.
TOOLs : spellmini_plan, spellmini_report. Commande : /spellmini. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (coquilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (constructions de docs, volet 2), relais par usageexamplekit (exemples d'usage, volet 4), poursuite par docrenderkit (voisin).

### 2238. docrenderkit

Contenu : DocRender (io/docs/docrender.gd) : rendus de docs : mises en page, voiles, rapports.
TOOLs : docrender_set, docrender_report. Commande : /docrender. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (voiles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de readguidekit (guides de lecture, volet 18), filet par docsbuildkit (constructions de docs, volet 2), complements par docledgerkit (voisin).

### 2239. docledgerkit

Contenu : DocLedger (io/docs/docledger.gd) : registres de docs : versions, provenances, audits.
TOOLs : docledger_run, docledger_report. Commande : /docledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de usageexamplekit (exemples d'usage, volet 4), rapports par readguidekit (guides de lecture, volet 18), prolongement par docdrillkit (voisin).

### 2240. docdrillkit

Contenu : DocDrill (io/docs/docdrill.gd) : drill de documentation : familles, pannes, charges.
TOOLs : docdrill_sync, docdrill_report. Commande : /docdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (constructions de docs, volet 2), appui par readguidekit (guides de lecture, volet 18), panorama par docsbuildkit (constructions de docs, volet 2). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 225 (2241-2250) : alertes v3 — reflexes

### 2241. reflexsetkit

Contenu : ReflexSet (io/alertes/reflexset.gd) : reglages reflexes : repertoires, declencheurs, rapports.
TOOLs : reflexset_run, reflexset_report. Commande : /reflexset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (repertoires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de alertrulekit (regles d'alerte, volet 8), rapports par triggerkit (declencheurs, volet 3), prolongement par genalarmkit (voisin).

### 2242. genalarmkit

Contenu : GenAlarm (io/alertes/genalarm.gd) : alarmes generalistes : sirenes, silences, rapports.
TOOLs : genalarm_sync, genalarm_report. Commande : /genalarm. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sirenes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de triggerkit (declencheurs, volet 3), appui par notifcenterkit (centres de notifications, volet 14), controles par reflexchainkit (voisin).

### 2243. reflexchainkit

Contenu : ReflexChain (io/alertes/reflexchain.gd) : chaines de reflexes : maillons, arrivages, rapports.
TOOLs : reflexchain_plan, reflexchain_report. Commande : /reflexchain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (maillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de alertrulekit (regles d'alerte, volet 8), reperes par triggerkit (declencheurs, volet 3), filets par reflexscopekit (voisin).

### 2244. reflexscopekit

Contenu : ReflexScope (io/alertes/reflexscope.gd) : periscopes de reflexes : visees, champs, rapports.
TOOLs : reflexscope_set, reflexscope_report. Commande : /reflexscope. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (visees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notifcenterkit (centres de notifications, volet 14), controle par alertrulekit (regles d'alerte, volet 8), panorama par alarmcadencekit (voisin).

### 2245. alarmcadencekit

Contenu : AlarmCadence (io/alertes/alarmcadence.gd) : cadences d'alarmes : tempos, silences, rapports.
TOOLs : alarmcadence_run, alarmcadence_report. Commande : /alarmcadence. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tempos factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de triggerkit (declencheurs, volet 3), habillage par notifcenterkit (centres de notifications, volet 14), verification par reflexlintkit (voisin).

### 2246. reflexlintkit

Contenu : ReflexLint (io/alertes/reflexlint.gd) : peluches de reflexes : faux departs, redresses, rapports.
TOOLs : reflexlint_sync, reflexlint_report. Commande : /reflexlint. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (faux departs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de alertrulekit (regles d'alerte, volet 8), verification par notifcenterkit (centres de notifications, volet 14), aides par alarmdigestkit (voisin).

### 2247. alarmdigestkit

Contenu : AlarmDigest (io/alertes/alarmdigest.gd) : digests d'alarmes : resumes, envois, rapports.
TOOLs : alarmdigest_plan, alarmdigest_report. Commande : /alarmdigest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (envois factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de triggerkit (declencheurs, volet 3), relais par alertrulekit (regles d'alerte, volet 8), poursuite par reflexledgerkit (voisin).

### 2248. reflexledgerkit

Contenu : ReflexLedger (io/alertes/reflexledger.gd) : registres de reflexes : suites, scores, audits.
TOOLs : reflexledger_set, reflexledger_report. Commande : /reflexledger. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notifcenterkit (centres de notifications, volet 14), filet par triggerkit (declencheurs, volet 3), complements par alarmfocuskit (voisin).

### 2249. alarmfocuskit

Contenu : AlarmFocus (io/alertes/alarmfocus.gd) : priorites d'alarmes : projecteurs, seuils, rapports.
TOOLs : alarmfocus_run, alarmfocus_report. Commande : /alarmfocus. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (projecteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de alertrulekit (regles d'alerte, volet 8), rapports par triggerkit (declencheurs, volet 3), prolongement par reflexdrillkit (voisin).

### 2250. reflexdrillkit

Contenu : ReflexDrill (io/alertes/reflexdrill.gd) : drill d'alertes reflexes : familles, pannes, charges.
TOOLs : reflexdrill_sync, reflexdrill_report. Commande : /reflexdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notifcenterkit (centres de notifications, volet 14), appui par alertrulekit (regles d'alerte, volet 8), panorama par alertrulekit (regles d'alerte, volet 8). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 226 (2251-2260) : reseau local v11 — ping

### 2251. pingsetkit

Contenu : PingSet (net/ping/pingset.gd) : ensembles de ping : cibles, cadences, rapports.
TOOLs : pingset_run, pingset_report. Commande : /pingset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cibles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netgaugekit (jauges de reseau, volet 18), rapports par bridgehealthkit (sante des ponts, volet 3), prolongement par pingcurvekit (voisin).

### 2252. pingcurvekit

Contenu : PingCurve (net/ping/pingcurve.gd) : courbes de ping : latences, paliers, rapports.
TOOLs : pingcurve_sync, pingcurve_report. Commande : /pingcurve. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (latences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bridgehealthkit (sante des ponts, volet 3), appui par netgaugekit (jauges de reseau, volet 18), controles par pingmapkit (voisin).

### 2253. pingmapkit

Contenu : PingMap (net/ping/pingmap.gd) : cartes de ping : reliefs, cotes, rapports.
TOOLs : pingmap_plan, pingmap_report. Commande : /pingmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reliefs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journaux d'evenements, volet 9), reperes par bridgehealthkit (sante des ponts, volet 3), filets par pingauditkit (voisin).

### 2254. pingauditkit

Contenu : PingAudit (net/ping/pingaudit.gd) : audits de ping : pertes, fantomes, rapports.
TOOLs : pingaudit_set, pingaudit_report. Commande : /pingaudit. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (pertes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netgaugekit (jauges de reseau, volet 18), controle par evlogkit (journaux d'evenements, volet 9), panorama par tracertkit (voisin).

### 2255. tracertkit

Contenu : Tracert (net/ping/tracert.gd) : traces de routes : sauts, virages, rapports.
TOOLs : tracert_run, tracert_report. Commande : /tracert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sauts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bridgehealthkit (sante des ponts, volet 3), habillage par netgaugekit (jauges de reseau, volet 18), verification par pingalarmkit (voisin).

### 2256. pingalarmkit

Contenu : PingAlarm (net/ping/pingalarm.gd) : alarmes de ping : seuils, buses, rapports.
TOOLs : pingalarm_sync, pingalarm_report. Commande : /pingalarm. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journaux d'evenements, volet 9), verification par bridgehealthkit (sante des ponts, volet 3), aides par pingbudgetkit (voisin).

### 2257. pingbudgetkit

Contenu : PingBudget (net/ping/pingbudget.gd) : budgets de ping : quotas, sondes, rapports.
TOOLs : pingbudget_plan, pingbudget_report. Commande : /pingbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netgaugekit (jauges de reseau, volet 18), relais par evlogkit (journaux d'evenements, volet 9), poursuite par pingledgerkit (voisin).

### 2258. pingledgerkit

Contenu : PingLedger (net/ping/pingledger.gd) : registres de ping : historiques, moyennes, audits.
TOOLs : pingledger_set, pingledger_report. Commande : /pingledger. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (moyennes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bridgehealthkit (sante des ponts, volet 3), filet par netgaugekit (jauges de reseau, volet 18), complements par pingchaoskit (voisin).

### 2259. pingchaoskit

Contenu : PingChaos (net/ping/pingchaos.gd) : chaos de ping : tempetes, secousses, rapports.
TOOLs : pingchaos_run, pingchaos_report. Commande : /pingchaos. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (secousses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journaux d'evenements, volet 9), rapports par bridgehealthkit (sante des ponts, volet 3), prolongement par pingdrillkit (voisin).

### 2260. pingdrillkit

Contenu : PingDrill (net/ping/pingdrill.gd) : drill de ping : familles, pannes, charges.
TOOLs : pingdrill_sync, pingdrill_report. Commande : /pingdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netgaugekit (jauges de reseau, volet 18), appui par bridgehealthkit (sante des ponts, volet 3), panorama par bridgehealthkit (sante des ponts, volet 3). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 227 (2261-2270) : physique v9 — aeronautique

### 2261. airfoilkit

Contenu : Airfoil (physics/air/airfoil.gd) : profils d'aile : portances, courbes, rapports.
TOOLs : airfoil_run, airfoil_report. Commande : /airfoil. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de weathersimkit (simulations de meteo, volet 14), rapports par physstepkit (pas de simulation, volet 11), prolongement par liftmeterkit (voisin).

### 2262. liftmeterkit

Contenu : LiftMeter (physics/air/liftmeter.gd) : jauges de portance : ascendants, plafonds, rapports.
TOOLs : liftmeter_sync, liftmeter_report. Commande : /liftmeter. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (ascendants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de simulation, volet 11), appui par weathersimkit (simulations de meteo, volet 14), controles par glideplankit (voisin).

### 2263. glideplankit

Contenu : GlidePlan (physics/air/glideplan.gd) : plans de plane : finesse, trajectoires, rapports.
TOOLs : glideplan_plan, glideplan_report. Commande : /glideplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (finesse factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de weathersimkit (simulations de meteo, volet 14), reperes par physstepkit (pas de simulation, volet 11), filets par windtunnelkit (voisin).

### 2264. windtunnelkit

Contenu : WindTunnel (physics/air/windtunnel.gd) : souffleries : courants, fumees, rapports.
TOOLs : windtunnel_set, windtunnel_report. Commande : /windtunnel. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (courants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de draginertkit (inerties, volet 11), controle par weathersimkit (simulations de meteo, volet 14), panorama par stallguardkit (voisin).

### 2265. stallguardkit

Contenu : StallGuard (physics/air/stallguard.gd) : gardes de decrochage : vigies, recouvrements, rapports.
TOOLs : stallguard_run, stallguard_report. Commande : /stallguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vigies factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de simulation, volet 11), habillage par draginertkit (inerties, volet 11), verification par turbalertkit (voisin).

### 2266. turbalertkit

Contenu : TurbAlert (physics/air/turbalert.gd) : alertes de turbulences : poches, secousses, rapports.
TOOLs : turbalert_sync, turbalert_report. Commande : /turbalert. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (poches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de weathersimkit (simulations de meteo, volet 14), verification par physstepkit (pas de simulation, volet 11), aides par flapsimkit (voisin).

### 2267. flapsimkit

Contenu : FlapSim (physics/air/flapsim.gd) : simulations de volets : becs, carburants, rapports.
TOOLs : flapsim_plan, flapsim_report. Commande : /flapsim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (becs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de draginertkit (inerties, volet 11), relais par weathersimkit (simulations de meteo, volet 14), poursuite par droneportkit (voisin).

### 2268. droneportkit

Contenu : DronePort (physics/air/droneport.gd) : aeroports de drones : pistes, hangars, rapports.
TOOLs : droneport_set, droneport_report. Commande : /droneport. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (pistes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de simulation, volet 11), filet par draginertkit (inerties, volet 11), complements par airbudgetkit (voisin).

### 2269. airbudgetkit

Contenu : AirBudget (physics/air/airbudget.gd) : budgets d'air : carburants, quotas, rapports.
TOOLs : airbudget_run, airbudget_report. Commande : /airbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (carburants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de weathersimkit (simulations de meteo, volet 14), rapports par physstepkit (pas de simulation, volet 11), prolongement par airdrillkit (voisin).

### 2270. airdrillkit

Contenu : AirDrill (physics/air/airdrill.gd) : drill aeronautique : familles, pannes, charges.
TOOLs : airdrill_sync, airdrill_report. Commande : /airdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de draginertkit (inerties, volet 11), appui par weathersimkit (simulations de meteo, volet 14), panorama par weathersimkit (simulations de meteo, volet 14). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 228 (2271-2280) : tests v16 — couverture v2

### 2271. covsumkit

Contenu : CovSum (tests/couverture/covsum.gd) : sommes de couverture : totaux, couvertures, rapports.
TOOLs : covsum_run, covsum_report. Commande : /covsum. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (totaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de covergapkit (manques de couverture, volet 10), rapports par qualitygatekit (portes de qualite, volet 3), prolongement par covtrendkit (voisin).

### 2272. covtrendkit

Contenu : CovTrend (tests/couverture/covtrend.gd) : tendances de couverture : pentes, butees, rapports.
TOOLs : covtrend_sync, covtrend_report. Commande : /covtrend. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (pentes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testmatrixkit (matrices de tests, volet 16), appui par covergapkit (manques de couverture, volet 10), controles par covguardkit (voisin).

### 2273. covguardkit

Contenu : CovGuard (tests/couverture/covguard.gd) : gardes de couverture : sentinelles, franchises, rapports.
TOOLs : covguard_plan, covguard_report. Commande : /covguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sentinelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de qualitygatekit (portes de qualite, volet 3), reperes par testmatrixkit (matrices de tests, volet 16), filets par covholekit (voisin).

### 2274. covholekit

Contenu : CovHole (tests/couverture/covhole.gd) : trous de couverture : angles morts, alertes, rapports.
TOOLs : covhole_set, covhole_report. Commande : /covhole. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (angles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de covergapkit (manques de couverture, volet 10), controle par qualitygatekit (portes de qualite, volet 3), panorama par covdiffkit (voisin).

### 2275. covdiffkit

Contenu : CovDiff (tests/couverture/covdiff.gd) : differences de couverture : gains, pertes, rapports.
TOOLs : covdiff_run, covdiff_report. Commande : /covdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gains factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testmatrixkit (matrices de tests, volet 16), habillage par covergapkit (manques de couverture, volet 10), verification par covledgerkit (voisin).

### 2276. covledgerkit

Contenu : CovLedger (tests/couverture/covledger.gd) : registres de couverture : scores, histoires, audits.
TOOLs : covledger_sync, covledger_report. Commande : /covledger. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de qualitygatekit (portes de qualite, volet 3), verification par covergapkit (manques de couverture, volet 10), aides par covalarmkit (voisin).

### 2277. covalarmkit

Contenu : CovAlarm (tests/couverture/covalarm.gd) : alarmes de couverture : cloches, seuils, rapports.
TOOLs : covalarm_plan, covalarm_report. Commande : /covalarm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cloches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de covergapkit (manques de couverture, volet 10), relais par testmatrixkit (matrices de tests, volet 16), poursuite par covrankkit (voisin).

### 2278. covrankkit

Contenu : CovRank (tests/couverture/covrank.gd) : rangs de couverture : classements, podiums, rapports.
TOOLs : covrank_set, covrank_report. Commande : /covrank. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (classements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de qualitygatekit (portes de qualite, volet 3), filet par testmatrixkit (matrices de tests, volet 16), complements par covbudgetkit (voisin).

### 2279. covbudgetkit

Contenu : CovBudget (tests/couverture/covbudget.gd) : budgets de couverture : quotas, arbitrages, rapports.
TOOLs : covbudget_run, covbudget_report. Commande : /covbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de covergapkit (manques de couverture, volet 10), rapports par qualitygatekit (portes de qualite, volet 3), prolongement par covdrillkit (voisin).

### 2280. covdrillkit

Contenu : CovDrill (tests/couverture/covdrill.gd) : drill de couverture : familles, pannes, charges.
TOOLs : covdrill_sync, covdrill_report. Commande : /covdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testmatrixkit (matrices de tests, volet 16), appui par covergapkit (manques de couverture, volet 10), panorama par covergapkit (manques de couverture, volet 10). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 229 (2281-2290) : performance v3 — vitesse

### 2281. speedrankkit

Contenu : SpeedRank (perf/vitesse/speedrank.gd) : rangs de vitesse : classements, records, rapports.
TOOLs : speedrank_run, speedrank_report. Commande : /speedrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (classements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perfregkit (regressions de performance, volet 11), rapports par hotspotkit (points chauds, volet 13), prolongement par burstmeterkit (voisin).

### 2282. burstmeterkit

Contenu : BurstMeter (perf/vitesse/burstmeter.gd) : jauges de pics : sursauts, cretes, rapports.
TOOLs : burstmeter_sync, burstmeter_report. Commande : /burstmeter. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sursauts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de profmarkkit (marqueurs de profil, volet 13), appui par perfregkit (regressions de performance, volet 11), controles par speedledgerkit (voisin).

### 2283. speedledgerkit

Contenu : SpeedLedger (perf/vitesse/speedledger.gd) : registres de vitesse : chronos, records, audits.
TOOLs : speedledger_plan, speedledger_report. Commande : /speedledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chronos factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hotspotkit (points chauds, volet 13), reperes par profmarkkit (marqueurs de profil, volet 13), filets par speedguardkit (voisin).

### 2284. speedguardkit

Contenu : SpeedGuard (perf/vitesse/speedguard.gd) : gardes de vitesse : radars, loosers, rapports.
TOOLs : speedguard_set, speedguard_report. Commande : /speedguard. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (radars factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perfregkit (regressions de performance, volet 11), controle par hotspotkit (points chauds, volet 13), panorama par throtbudgetkit (voisin).

### 2285. throtbudgetkit

Contenu : ThrotBudget (perf/vitesse/throtbudget.gd) : budgets de debit : robinets, quotas, rapports.
TOOLs : throtbudget_run, throtbudget_report. Commande : /throtbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (robinets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de profmarkkit (marqueurs de profil, volet 13), habillage par perfregkit (regressions de performance, volet 11), verification par speedcurvekit (voisin).

### 2286. speedcurvekit

Contenu : SpeedCurve (perf/vitesse/speedcurve.gd) : courbes de vitesse : accelerations, paliers, rapports.
TOOLs : speedcurve_sync, speedcurve_report. Commande : /speedcurve. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (accelerations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hotspotkit (points chauds, volet 13), verification par profmarkkit (marqueurs de profil, volet 13), aides par burstalarmkit (voisin).

### 2287. burstalarmkit

Contenu : BurstAlarm (perf/vitesse/burstalarm.gd) : alarmes de pics : claques, seuils, rapports.
TOOLs : burstalarm_plan, burstalarm_report. Commande : /burstalarm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (claques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perfregkit (regressions de performance, volet 11), relais par profmarkkit (marqueurs de profil, volet 13), poursuite par speeddiffkit (voisin).

### 2288. speeddiffkit

Contenu : SpeedDiff (perf/vitesse/speeddiff.gd) : differences de vitesse : gains, replis, rapports.
TOOLs : speeddiff_set, speeddiff_report. Commande : /speeddiff. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (replis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hotspotkit (points chauds, volet 13), filet par perfregkit (regressions de performance, volet 11), complements par speedauditkit (voisin).

### 2289. speedauditkit

Contenu : SpeedAudit (perf/vitesse/speedaudit.gd) : audits de vitesse : chronos, fouilles, rapports.
TOOLs : speedaudit_run, speedaudit_report. Commande : /speedaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fouilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de profmarkkit (marqueurs de profil, volet 13), rapports par hotspotkit (points chauds, volet 13), prolongement par speeddrillkit (voisin).

### 2290. speeddrillkit

Contenu : SpeedDrill (perf/vitesse/speeddrill.gd) : drill de vitesse : familles, pannes, charges.
TOOLs : speeddrill_sync, speeddrill_report. Commande : /speeddrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perfregkit (regressions de performance, volet 11), appui par hotspotkit (points chauds, volet 13), panorama par perfregkit (regressions de performance, volet 11). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 230 (2291-2300) : gouvernance — bilan des 2300

### 2291. govmirrorkit

Contenu : GovMirror (gov/bilan/govmirror.gd) : miroirs de gouvernance : reflets, vigies, rapports.
TOOLs : govmirror_run, govmirror_report. Commande : /govmirror. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reflets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de risktrendkit (tendances de risques, volet 16), rapports par stewardcalkit (calendriers d'intendance, volet 16), prolongement par auditcurvekit (voisin).

### 2292. auditcurvekit

Contenu : AuditCurve (gov/bilan/auditcurve.gd) : courbes d'audit : inflexions, cretes, rapports.
TOOLs : auditcurve_sync, auditcurve_report. Commande : /auditcurve. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (inflexions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debtburnkit (consommations de dette, volet 16), appui par risktrendkit (tendances de risques, volet 16), controles par debtmirrorkit (voisin).

### 2293. debtmirrorkit

Contenu : DebtMirror (gov/bilan/debtmirror.gd) : miroirs de dette : restitutions, dessous, rapports.
TOOLs : debtmirror_plan, debtmirror_report. Commande : /debtmirror. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (restitutions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stewardcalkit (calendriers d'intendance, volet 16), reperes par risktrendkit (tendances de risques, volet 16), filets par roadmeterkit (voisin).

### 2294. roadmeterkit

Contenu : RoadMeter (gov/bilan/roadmeter.gd) : metres de route : bornes, courbes, rapports.
TOOLs : roadmeter_set, roadmeter_report. Commande : /roadmeter. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (bornes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debtburnkit (consommations de dette, volet 16), controle par stewardcalkit (calendriers d'intendance, volet 16), panorama par savoirpickkit (voisin).

### 2295. savoirpickkit

Contenu : SavoirPick (gov/bilan/savoirpick.gd) : cueillettes de savoir : prunes, paniers, rapports.
TOOLs : savoirpick_run, savoirpick_report. Commande : /savoirpick. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (prunes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de risktrendkit (tendances de risques, volet 16), habillage par debtburnkit (consommations de dette, volet 16), verification par crewfieldkit (voisin).

### 2296. crewfieldkit

Contenu : CrewField (gov/bilan/crewfield.gd) : champs d'equipe : sillons, moissons, rapports.
TOOLs : crewfield_sync, crewfield_report. Commande : /crewfield. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stewardcalkit (calendriers d'intendance, volet 16), verification par risktrendkit (tendances de risques, volet 16), aides par portalcheckkit (voisin).

### 2297. portalcheckkit

Contenu : PortalCheck (gov/bilan/portalcheck.gd) : controles de portails : seuils, buses, rapports.
TOOLs : portalcheck_plan, portalcheck_report. Commande : /portalcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debtburnkit (consommations de dette, volet 16), relais par stewardcalkit (calendriers d'intendance, volet 16), poursuite par stewardpulsekit (voisin).

### 2298. stewardpulsekit

Contenu : StewardPulse (gov/bilan/stewardpulse.gd) : pouls d'intendance : battements, alertes, rapports.
TOOLs : stewardpulse_set, stewardpulse_report. Commande : /stewardpulse. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (battements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de risktrendkit (tendances de risques, volet 16), filet par debtburnkit (consommations de dette, volet 16), complements par lanternekit (voisin).

### 2299. lanternekit

Contenu : Lanterne (gov/bilan/lanterne.gd) : lanterne des 2300 : feux, trajets, rapports.
TOOLs : lanterne_run, lanterne_report. Commande : /lanterne. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (feux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stewardcalkit (calendriers d'intendance, volet 16), rapports par risktrendkit (tendances de risques, volet 16), prolongement par berceaukit (voisin).

### 2300. berceaukit

Contenu : Berceau (gov/bilan/berceau.gd) : berceau des 2300 : voutes, sommeils, rapports.
TOOLs : berceau_sync, berceau_report. Commande : /berceau. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (voutes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debtburnkit (consommations de dette, volet 16), appui par stewardcalkit (calendriers d'intendance, volet 16), panorama par risktrendkit (tendances de risques, volet 16)