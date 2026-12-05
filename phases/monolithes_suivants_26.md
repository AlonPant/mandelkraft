# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 26 (2501 a 2600)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300), volet 14 (1301 a 1400), volet 15 (1401 a 1500), volet 16 (1501 a 1600), volet 17 (1601 a 1700), volet 18 (1701 a 1800), volet 19 (1801 a 1900), volet 20 (1901 a 2000), volet 21 (2001 a 2100), volet 22 (2101 a 2200), volet 23 (2201 a 2300), volet 24 (2301 a 2400) et volet 25 (2401 a 2500). Seizieme volet post-millier : ces 100 monolithes (2501 a 2600, lots 251 a 260) poursuivent le programme apres-2600 : IA locale v25 (conversations longues), interface v20 (raccourcis et barres), fichiers v15 (corbeilles et renoncement), code v3 (revues de pairs), physique v12 (fluides et courants), tests v19 (fuzz et grain mauvais), reseau v10 (pages web), securite v15 (dernier recours), audio v13 (ecoutes) et gouvernance du bilan des 2600. A construire UNIQUEMENT apres la completetion totale des volets 1 a 25, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 2500 noms des volets 1 a 25 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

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

10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 25 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, gizmotoolkit, undosessionkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit, les kits des volets 16 et 17 : modelfilekit, systempromptkit, fewshotbankkit, styletunekit, domainglosskit, evalsmokekit, modelrollkit, promptcheckkit, promptcostkit, tunedrillkit, tabgroupkit, tabrestorekit, viewsplitkit, paneldockkit, layoutgridkit, panelfoldkit, panelpinkit, quickswitchkit, uidumpkit, laydrillkit, schemafrozekit, fieldtypekit, nullrulekit, keyrefkit, uniquekeykit, indexplankit, datadiffkit, schemadocskit, enumvalkit, datadrillkit, tickbudgetkit, fixedstepkit, timebankkit, pausetreekit, slowmokit, fastforwardkit, timerpoolkit, deadlinekit, worldclockkit, timedrillkit, raycastkit, raybatchkit, hitmaskkit, lineofsightkit, sightocclkit, sensorgridkit, areatrigkit, sensordebugkit, sensorcalibkit, physdrillkit, agentpermkit, actionquotakit, dangerlistkit, confirmgatekit, promptwallkit, agentundokit, agentauditkit, agentsandboxkit, agentguardkit, gatedrillkit, projdumpkit, exportmanifestkit, importmanifestkit, pathnormkit, encauditkit, bomguardkit, assocmapkit, bigblobkit, fileinfokit, interopdrillkit, chordkeykit, leaderkeykit, modalkeyskit, keymapdiffkit, keyconflictkit, holdrepeatkit, keyhintkit, keymapportkit, keyprofilekit, keydrillkit, kitintegkit, kitcrosskit, ordercheckkit, sisokit, mockregistrykit, fixturesharekit, testmatrixkit, shardplankit, flakycapkit, integdrillkit, trimrevkit, kpiboardkit, decisionreplaykit, govmetricskit, stewardcalkit, chartersynckit, risktrendkit, debtburnkit, altitudekit, continuumkit, chatjournalkit, convothreadkit, askhistorykit, replydraftkit, sessionrecapkit, convstatskit, tonecheckkit, longturnkit, talkbudgetkit, chatdrillkit, previewpanekit, thumbgridkit, zoompanekit, peekpanekit, minichartkit, countbadgekit, uibookmarkkit, inspectorpeekkit, tooltipdeckkit, uidrillkit, dedupefilekit, matchkeykit, mergeconfkit, dupeboardkit, fuzzykeykit, keysalvagekit, rowlineagekit, crossfilekit, diffrepairkit, reconcdrillkit, tickledgerkit, catchuplimkit, driftalertkit, realsyncmapkit, jumpauditkit, pauseframekit, waitbudgetkit, tickreplankit, slowfitkit, timereportkit, particlepoolkit, emitterkit, fluidgridkit, splashfxkit, windburstkit, smokepuffkit, sparkburstkit, fluiddebugkit, fluidbudgetkit, partidrillkit, msgqueuekit, channellistkit, pubsubminikit, syncflushkit, ackledgerkit, resendplankit, msgprioritykit, chanbudgetkit, msginspectkit, msgdrillkit, fileversionkit, versiondiffkit, trashvaultkit, undeletekit, snapshotringkit, filechainkit, renamebatchkit, trashruleskit, ageoutkit, filedrillkit, pointertunekit, clickstreakkit, dragghostkit, gesturelintkit, scrollfixkit, hoverdelaykit, pointerradialkit, cursorrevealkit, clickauditkit, pointerdrillkit, chaosplankit, faultschedulekit, crashseedkit, netfaultkit, diskfaultkit, timingchaoskit, orderchaoskit, recovergatekit, chaosreportkit, chaosdrillkit, portfoliokit, parchealthkit, archivemapkit, lessonscuratekit, riskopenkit, transitplankit, voletreviewkit, sumscorekit, summitkit, sillagekit, les kits du volet 18 : summarizerkit, keypointskit, digestmergekit, notestackkit, outlinegenkit, synthverifykit, recapbankkit, condenskit, summarylintkit, synthdrillkit, listflowkit, sortablekit, rowgroupkit, colchooserkit, cellrankkit, stickyheadkit, resizecolkit, totalrowkit, gridexportkit, griddrillkit, meanmedkit, spreadkit, quartilekit, percentilekit, corrcheckkit, trendspotkit, histogramkit, bootsamplekit, regfitkit, statdrillkit, slotplankit, prioagekit, afterchainkit, cycleweightkit, idlefillkit, jittercapkit, dropoldestkit, rungatekit, schedreportkit, scheddrillkit, debrispoolkit, fracturekit, shatterplankit, crumblekit, impactspawnkit, debrislifekit, sweepphyskit, debrisdebugkit, debrisbudgetkit, debrisdrillkit, telemetrykit, netgaugekit, rttledgerkit, flowmapkit, bandledgerkit, nettracekit, hopmeterkit, losscountkit, jitterchartkit, teledrillkit, packbuildkit, packextractkit, packlistkit, packcheckkit, packdiffkit, packindexkit, packstagingkit, packmigrakit, packledgerkit, packdrillkit, readguidekit, magnifocuskit, slowuikit, readalinekit, wordgapkit, voicehintkit, dysaidkit, textsizerkit, a11ykeykit, a11ylabkit, numshortkit, deltafmtkit, unitcastkit, percentfmtkit, moneyplainkit, bytesizekit, durfmtkit, numlocalekit, fmtlintkit, fmtdrillkit, parcmapkit, volettrendkit, planhorizonkit, auditcostkit, savoircheckkit, welcomepackkit, lastgatekit, chantiercheckkit, climaxkit, relevekit), les kits du volet 19 : thinkbookkit, workstackkit, recalltopkit, memringkit, focusramkit, turnramkit, quickrecallkit, jotramkit, workmemlintkit, workmemdrillkit, plansagkit, planlintkit, replannerkit, fallbackplankit, steprankkit, planmergekit, branchoutkit, planmockkit, plancostkit, plandrillkit, friseviewkit, tlzoomkit, laneplotkit, epochpickkit, tickscalekit, spanscrubkit, markribbonkit, eventripplekit, friselintkit, frisedrillkit, trustquotakit, grantlogkit, denyscalekit, scopefoldkit, rotauditkit, quorafencekit, sealbadgekit, sealdriftkit, permscankit, securdrillkit, rowfoldkit, colalignkit, unitscalekit, keynormkit, fuzzymergekit, crossjoinlitekit, normruleskit, nullfillkit, shapelintkit, normdrillkit, contentidxkit, extgrepkit, tagsweepkit, metarowkit, filefacetkit, idxpatchkit, staleidxkit, facetcountkit, contentdiffkit, idxdrillkit, clickseqkit, dragsimkit, keyseqsimkit, focuswalkkit, a11ysimkit, guitracekit, eventreplaykit, inputchaoskit, uimockkit, interdrillkit, calwindowkit, priowheelkit, gapfinderkit, slotfairkit, calendarlintkit, shiftswapkit, overtguardkit, quietzonekit, cronlintkit, caldrillkit, scenesnipkit, nodeclonekit, anchorhintkit, scenegridkit, scenehealthkit, prefabformkit, scriptgadgetkit, groupcommitkit, scenedocskit, scenedrillkit, govgenkit, auditfairkit, loopbankkit, goalsumkit, trendtextkit, stewarddimkit, transcheckkit, reportseedkit, ampleurkit, vigiekit), les kits du volet 20 : translflowkit, glosspickkit, tonematchkit, localelintkit, dialadaptkit, idiomcheckkit, translretrykit, semdiffkit, voicetintkit, transldrillkit, cmdbarkit, palfilterkit, aliasfindkit, recentcmdkit, cmdbudgetkit, macrobindkit, cmdwalkkit, cmdimportkit, cmdexportkit, cmddrillkit, treewatchkit, twinfindkit, hardlinkkit, sparsecopykit, junctmapkit, depthguardkit, moveauditkit, copyauditkit, namemapkit, treedrillkit, syncplankit, deltasendkit, conflictmapkit, synccheckkit, syncpausekit, peersigkit, syncmeterkit, portsetkit, localmirkit, syncdrillkit, cleanrowkit, trimsetkit, unitnormkit, datemaskkit, nullmaskkit, dupemapkit, refloopkit, qualscorekit, qualreportkit, qualdrillkit, ropephyskit, clothgridkit, pulleykit, chainsimkit, pendulumkit, springmeshkit, ropetensionkit, clothdebugkit, clothbudgetkit, ropedrillkit, framegatekit, splitbudgetkit, renderrankkit, framemeterkit, sliceplankit, framelockkit, catchupplankit, framewatchkit, ticksharekit, framedrillkit, suiteagekit, suitelintkit, flakehuntkit, slowcasekit, suitemeterkit, randorderkit, suiteportkit, dupetestkit, suiteplankit, suitedrillkit, cryptlogkit, keyhousekit, saltvaultkit, keyrenewkit, cryptplankit, keytestkit, cryptmeterkit, keycellkit, keyledgerkit, cryptdrillkit, govtrendkit, auditrollkit, debtclampkit, roadcapkit, savoirmapkit, relayplankit, gateauditkit, tempokit, pharekit, audelakit), les kits du volet 21 : memconsolkit, forgetplankit, dormancykit, recallcurvekit, spacedrepkit, memfadekit, memtrimkit, membookkit, memmeterkit, memdrillkit, delegrailkit, taskswapkit, crewplankit, dutylistkit, relaisplankit, shiftlogkit, roleladderkit, cowatchkit, delegauditkit, delegdrillkit, voicecarekit, dicteekit, punctpickkit, speechlintkit, voicepadkit, livecaptkit, speechsegkit, voicetestkit, voicetrimkit, voicedrillkit, coldtierkit, iceboxkit, iceindexkit, meltplankit, coldcostkit, frostguardkit, icecopykit, icediffkit, icetrashkit, icedrillkit, winstackkit, zonetilekit, layoutdiffkit, workspotkit, untanglekit, zonesnapkit, winledgerkit, focuszonekit, winrecyclekit, windrillkit, scatterkit, heatmapkit, boxplotkit, areachartkit, donutkit, treemapkit, sankeyminikit, legengridkit, axestrimkit, vizdrillkit, beaconkit, svcledgerkit, pinggaugekit, rotadutykit, loadwheelkit, handshakekit, pulsebeatkit, healplankit, failsetkit, discodrillkit, loadmixkit, spikecampkit, loadfeelkit, capcurvekit, stressbeltkit, loadseedkit, peakschedkit, hardloopkit, loadledgerkit, loaddrillkit, spatialmixkit, pan3dkit, reverbkit, echotrailkit, hrtffitkit, earconkit, duckmixkit, cliptrimkit, mixguardkit, mixdrillkit, govpulsekit, auditdeckkit, debtcurvekit, roadrailkit, savoirwellkit, relaycastkit, gatescorekit, stewarchkit, balisekit, capstonekit, les kits du volet 22 : schemaoutkit, outtemplkit, outstrictkit, outrepairkit, outcoercekit, fieldguardkit, outcompactkit, outexamplekit, outdiffkit, outdrillkit, autonometerkit, steplimitkit, loopcostkit, taskvelokit, stuckmeterkit, planrankkit, agentpacekit, deciscorekit, crewledgerkit, autodrillkit, glyphcachekit, richspankit, caretmarkkit, textmeterkit, wraplintkit, fontfitkit, kernhintkit, fontstackkit, glyphtestkit, fontdrillkit, dirpulsekit, debouncekit, filebatchkit, warmfolderkit, eventfunnelkit, gatedirkit, dirledgerkit, dircostkit, diralarmkit, dirprobekit, recettestepkit, recettecheckkit, rollchestkit, datachefkit, recetteportkit, shadowtabkit, drymigrkit, recettediffkit, recetteledgerkit, recettedrillkit, pathjailkit, pathtightkit, relguardkit, climbguardkit, linktrapkit, rawpathkit, pathscankit, jailauditkit, pathledgerkit, jaildrillkit, zipstreamkit, codecpatchkit, predictlitekit, chunkstreamkit, streamtapkit, deltabitkit, bitstitchkit, zipverifkit, zipledgerkit, zipdrillkit, shadowcastkit, raytracekit, ripplepoolkit, wavecavernkit, lightmeterkit, shadowmapkit, waveleakkit, shadowdebugkit, shadowquotakit, shadowdrillkit, greencopkit, redfirstkit, assertdeepkit, assertwatchkit, flipseedkit, mutcheckkit, greenwatchkit, failprobekit, greenledgerkit, greendrillkit, govscalekit, auditmixkit, debtshelfkit, roadchoicekit, savoirdiffkit, bridgemapkit, gatepickkit, stewardfairkit, clocherkit, clartekit, les kits du volet 23 : askplankit, clarifloopkit, answerpoolkit, askbudgetkit, ambigmeterkit, askrankkit, askcachekit, answerscorekit, askauditkit, askdrillkit, habitformkit, ritualsetkit, routclockkit, habitmeterkit, routauditkit, routwheelkit, habitlintkit, routslotkit, routledgerkit, routdrillkit, findtopkit, findfacetkit, findprevkit, quickfindkit, findsortkit, findnoteskit, findperfkit, findauditkit, findlintkit, finddrillkit, docplankit, docstatkit, doclintkit, tocforgekit, docdiffkit, docrelaiskit, spellminikit, docrenderkit, docledgerkit, docdrillkit, reflexsetkit, genalarmkit, reflexchainkit, reflexscopekit, alarmcadencekit, reflexlintkit, alarmdigestkit, reflexledgerkit, alarmfocuskit, reflexdrillkit, pingsetkit, pingcurvekit, pingmapkit, pingauditkit, tracertkit, pingalarmkit, pingbudgetkit, pingledgerkit, pingchaoskit, pingdrillkit, airfoilkit, liftmeterkit, glideplankit, windtunnelkit, stallguardkit, turbalertkit, flapsimkit, droneportkit, airbudgetkit, airdrillkit, covsumkit, covtrendkit, covguardkit, covholekit, covdiffkit, covledgerkit, covalarmkit, covrankkit, covbudgetkit, covdrillkit, speedrankkit, burstmeterkit, speedledgerkit, speedguardkit, throtbudgetkit, speedcurvekit, burstalarmkit, speeddiffkit, speedauditkit, speeddrillkit, govmirrorkit, auditcurvekit, debtmirrorkit, roadmeterkit, savoirpickkit, crewfieldkit, portalcheckkit, stewardpulsekit, lanternekit, berceaukit, les kits du volet 24 : suggmapkit, suggsourcekit, suggrankkit, suggcachekit, suggbudgetkit, suggfeelkit, sugglintkit, suggseedkit, suggauditkit, suggdrillkit, procboardkit, procagekit, proclinekit, procwaitkit, procfairkit, procguardkit, procledgerkit, procwalkkit, procauditkit, procdrillkit, printplankit, printcheckkit, printledgerkit, printstylekit, printfontkit, printprobekit, siteportkit, exportpresetkit, exportdiffkit, printdrillkit, filediffkit, patchbuildkit, patchapplykit, patchundokit, filepatrolkit, rawpatchkit, patchledgerkit, patchcheckkit, patchdiffkit, patchdrillkit, repoloadkit, repoindexkit, repodiffkit, repolintkit, repomapkit, repofilterkit, reposcankit, reposeedkit, repocachekit, repodrillkit, keyholekit, vaultstackkit, keyagekit, vaultauditkit, keyspreadkit, keymeterkit, vaultcheckkit, keyfamilykit, vaultledgerkit, vaultdrillkit, lockledgerkit, locksharekit, lockauditkit, lockprobekit, lockbudgetkit, lockdiffkit, openlockkit, lockalarmkit, lockdrillkit, lockgaugekit, dustsweepkit, gustlinekit, dustmeterkit, dustalarmkit, windripplekit, dustbrushkit, windbudgetkit, dustrulekit, dustdebugkit, dustdrillkit, benchcorekit, benchrigkit, benchcurvekit, benchseedkit, benchcatalogkit, benchstratkit, benchcapkit, benchalarmkit, benchledgerkit, benchdrillkit, govscorekit, auditpairkit, debtscorekit, roadspotkit, savoirringkit, crewrosterkit, gatesensekit, stewardringkit, sirenekit, lumierekit, les kits du volet 25 : turntapekit, turnspankit, turnweavekit, turncapkit, turnpilotkit, turnflushkit, turnmixkit, turnstaykit, turntagkit, turndrillkit, hotdeckkit, hotstripkit, keyquestkit, keybankkit, quicktrackkit, quickfurnkit, shortcutfactkit, riffslidekit, riffmarkkit, riffdrillkit, binshelfkit, binpageskit, trashboardkit, trashgatekit, binslicekit, trawpocketkit, binverifykit, trashseedkit, binsounderkit, trashdrillkit, peerviewkit, peermarkkit, peerclaimkit, peerscorekit, peerdraftkit, peerborrowkit, peerroundkit, peerguardkit, peerledgerkit, peerdrillkit, streamwavekit, streamcurlkit, streamfoamkit, streamtidekit, streameddykit, streamspraykit, streamsurgekit, streamjetkit, streamlifekit, streamdrillkit, fuzzsporekit, fuzzmoltkit, fuzzcometkit, fuzzblendkit, fuzzbracekit, fuzzweirkit, fuzzmanekit, fuzzthreadkit, fuzzdriftkit, fuzzdrillkit, pagedraftkit, pageflowkit, pagetagkit, pagelinkkit, pageseekkit, pageshellkit, pageclaimkit, pagewatchkit, pagestackkit, pagedrillkit, lastvowkit, lastlampkit, lastwallkit, lastbarkit, lastharborkit, lastlanternkit, lastcertkit, lastpillarkit, lastbookkit, lastdrillkit, earpostkit, earpathkit, eargridkit, earbleedkit, eargrainkit, earloomkit, earpitchkit, earvaultkit, earflarekit, eardrillkit, bilaneditkit, bilanmusekit, bilanscorekit, bilanpackkit, bilanportkit, bilanstepkit, bilanferkit, bilancielkit, bilantourkit, bilandrillkit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 251 (2501-2510) : IA locale v25 — conversations longues

### 2501. turntapekit

Contenu : TurnTape (ai/tours/turntape.gd) : archives de conversations : cassettes, passages, rapports.
TOOLs : turntape_run, turntape_report. Commande : /turntape. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cassettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de longturnkit (dialogues longs, volet 17), rapports par talkbudgetkit (budgets de parole, volet 17), prolongement par turnspankit (voisin).

### 2502. turnspankit

Contenu : TurnSpan (ai/tours/turnspan.gd) : portees de tours : amplitudes, limites, rapports.
TOOLs : turnspan_sync, turnspan_report. Commande : /turnspan. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (amplitudes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de talkbudgetkit (budgets de parole, volet 17), appui par convothreadkit (fils de conversation, volet 17), controles par turnweavekit (voisin).

### 2503. turnweavekit

Contenu : TurnWeave (ai/tours/turnweave.gd) : tissages de fils : trames, noeuds, cloisons.
TOOLs : turnweave_plan, turnweave_report. Commande : /turnweave. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (trames factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de convothreadkit (fils de conversation, volet 17), reperes par longturnkit (dialogues longs, volet 17), filets par turncapkit (voisin).

### 2504. turncapkit

Contenu : TurnCap (ai/tours/turncap.gd) : plafonds de contexte : plafonds, garde-fous, alertes.
TOOLs : turncap_set, turncap_report. Commande : /turncap. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de longturnkit (dialogues longs, volet 17), controle par talkbudgetkit (budgets de parole, volet 17), panorama par turnpilotkit (voisin).

### 2505. turnpilotkit

Contenu : TurnPilot (ai/tours/turnpilot.gd) : pilotage de conversations : gouvernails, caps, rapports.
TOOLs : turnpilot_run, turnpilot_report. Commande : /turnpilot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gouvernails factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de talkbudgetkit (budgets de parole, volet 17), habillage par convothreadkit (fils de conversation, volet 17), verification par turnflushkit (voisin).

### 2506. turnflushkit

Contenu : TurnFlush (ai/tours/turnflush.gd) : purges d historique : purges, residus, rapports.
TOOLs : turnflush_sync, turnflush_report. Commande : /turnflush. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (purges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de convothreadkit (fils de conversation, volet 17), verification par longturnkit (dialogues longs, volet 17), aides par turnmixkit (voisin).

### 2507. turnmixkit

Contenu : TurnMix (ai/tours/turnmix.gd) : melanges de fils : dosages, saveurs, rapports.
TOOLs : turnmix_plan, turnmix_report. Commande : /turnmix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dosages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de longturnkit (dialogues longs, volet 17), relais par talkbudgetkit (budgets de parole, volet 17), poursuite par turnstaykit (voisin).

### 2508. turnstaykit

Contenu : TurnStay (ai/tours/turnstay.gd) : relances amiables : relances, suites, rapports.
TOOLs : turnstay_set, turnstay_report. Commande : /turnstay. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (relances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de talkbudgetkit (budgets de parole, volet 17), filet par convothreadkit (fils de conversation, volet 17), complements par turntagkit (voisin).

### 2509. turntagkit

Contenu : TurnTag (ai/tours/turntag.gd) : etiquettes de tours : marqueurs, categories, dossiers.
TOOLs : turntag_run, turntag_report. Commande : /turntag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (marqueurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de convothreadkit (fils de conversation, volet 17), rapports par longturnkit (dialogues longs, volet 17), prolongement par turndrillkit (voisin).

### 2510. turndrillkit

Contenu : TurnDrill (ai/tours/turndrill.gd) : drill des conversations longues : familles, pannes, charges.
TOOLs : turndrill_sync, turndrill_report. Commande : /turndrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de talkbudgetkit (budgets de parole, volet 17), appui par convothreadkit (fils de conversation, volet 17), panorama par longturnkit (dialogues longs, volet 17). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 252 (2511-2520) : interface v20 — raccourcis et barres

### 2511. hotdeckkit

Contenu : HotDeck (ui/racc/hotdeck.gd) : palettes d actions : boutons, plateaux, rapports.
TOOLs : hotdeck_run, hotdeck_report. Commande : /hotdeck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (boutons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (touches rebindes, volet 4), rapports par quickactionkit (actions rapides, volet 4), prolongement par hotstripkit (voisin).

### 2512. hotstripkit

Contenu : HotStrip (ui/racc/hotstrip.gd) : rubans de raccourcis : boutons, segments, rubans.
TOOLs : hotstrip_sync, hotstrip_report. Commande : /hotstrip. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (segments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), appui par macrobindkit (macros de touches, volet 20), controles par keyquestkit (voisin).

### 2513. keyquestkit

Contenu : KeyQuest (ui/racc/keyquest.gd) : enigmes de raccourcis : devinettes, indices, rapports.
TOOLs : keyquest_plan, keyquest_report. Commande : /keyquest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (devinettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de macrobindkit (macros de touches, volet 20), reperes par keybindkit (touches rebindes, volet 4), filets par keybankkit (voisin).

### 2514. keybankkit

Contenu : KeyBank (ui/racc/keybank.gd) : bancs de touches : registres, casiers, trappes.
TOOLs : keybank_set, keybank_report. Commande : /keybank. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (touches rebindes, volet 4), controle par quickactionkit (actions rapides, volet 4), panorama par quicktrackkit (voisin).

### 2515. quicktrackkit

Contenu : QuickTrack (ui/racc/quicktrack.gd) : pistes d actions : sillages, coches, releves.
TOOLs : quicktrack_run, quicktrack_report. Commande : /quicktrack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sillages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), habillage par macrobindkit (macros de touches, volet 20), verification par quickfurnkit (voisin).

### 2516. quickfurnkit

Contenu : QuickFurn (ui/racc/quickfurn.gd) : fournaises d actions : braises, cycles, jalons.
TOOLs : quickfurn_sync, quickfurn_report. Commande : /quickfurn. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (braises factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de macrobindkit (macros de touches, volet 20), verification par keybindkit (touches rebindes, volet 4), aides par shortcutfactkit (voisin).

### 2517. shortcutfactkit

Contenu : ShortcutFact (ui/racc/shortcutfact.gd) : fabriques de raccourcis : presses, moules, rapports.
TOOLs : shortcutfact_plan, shortcutfact_report. Commande : /shortcutfact. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (presses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (touches rebindes, volet 4), relais par quickactionkit (actions rapides, volet 4), poursuite par riffslidekit (voisin).

### 2518. riffslidekit

Contenu : RiffSlide (ui/racc/riffslide.gd) : glissades de riffs : pentes, vitesses, rapports.
TOOLs : riffslide_set, riffslide_report. Commande : /riffslide. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (pentes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), filet par macrobindkit (macros de touches, volet 20), complements par riffmarkkit (voisin).

### 2519. riffmarkkit

Contenu : RiffMark (ui/racc/riffmark.gd) : marques de riffs : balises, encres, rapports.
TOOLs : riffmark_run, riffmark_report. Commande : /riffmark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (balises factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de macrobindkit (macros de touches, volet 20), rapports par keybindkit (touches rebindes, volet 4), prolongement par riffdrillkit (voisin).

### 2520. riffdrillkit

Contenu : RiffDrill (ui/racc/riffdrill.gd) : drill des raccourcis : familles, pannes, charges.
TOOLs : riffdrill_sync, riffdrill_report. Commande : /riffdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), appui par macrobindkit (macros de touches, volet 20), panorama par keybindkit (touches rebindes, volet 4). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 253 (2521-2530) : fichiers v15 — corbeilles et renoncement

### 2521. binshelfkit

Contenu : BinShelf (files/corbin/binshelf.gd) : etageres de corbeille : bacs, casiers, rapports.
TOOLs : binshelf_run, binshelf_report. Commande : /binshelf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bacs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trashvaultkit (coffres de corbeille, volet 16), rapports par undeletekit (restaurations de fichiers, volet 16), prolongement par binpageskit (voisin).

### 2522. binpageskit

Contenu : BinPages (files/corbin/binpages.gd) : pages de corbeille : folios, annotations, rapports.
TOOLs : binpages_sync, binpages_report. Commande : /binpages. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (folios factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de undeletekit (restaurations de fichiers, volet 16), appui par snapshotringkit (anneaux d instantanes, volet 16), controles par trashboardkit (voisin).

### 2523. trashboardkit

Contenu : TrashBoard (files/corbin/trashboard.gd) : tableaux de corbeille : colonnes, epingles, rapports.
TOOLs : trashboard_plan, trashboard_report. Commande : /trashboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (colonnes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de snapshotringkit (anneaux d instantanes, volet 16), reperes par trashvaultkit (coffres de corbeille, volet 16), filets par trashgatekit (voisin).

### 2524. trashgatekit

Contenu : TrashGate (files/corbin/trashgate.gd) : herse de corbeille : barreaux, passages, rapports.
TOOLs : trashgate_set, trashgate_report. Commande : /trashgate. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (barreaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trashvaultkit (coffres de corbeille, volet 16), controle par undeletekit (restaurations de fichiers, volet 16), panorama par binslicekit (voisin).

### 2525. binslicekit

Contenu : BinSlice (files/corbin/binslice.gd) : tranches de corbeille : lame, quotas, rapports.
TOOLs : binslice_run, binslice_report. Commande : /binslice. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lame factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de undeletekit (restaurations de fichiers, volet 16), habillage par snapshotringkit (anneaux d instantanes, volet 16), verification par trawpocketkit (voisin).

### 2526. trawpocketkit

Contenu : TrawPocket (files/corbin/trawpocket.gd) : poches de corbeille : toile, fermoirs, rapports.
TOOLs : trawpocket_sync, trawpocket_report. Commande : /trawpocket. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (toile factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de snapshotringkit (anneaux d instantanes, volet 16), verification par trashvaultkit (coffres de corbeille, volet 16), aides par binverifykit (voisin).

### 2527. binverifykit

Contenu : BinVerify (files/corbin/binverify.gd) : concordances de corbeille : doubles, totaux, rapports.
TOOLs : binverify_plan, binverify_report. Commande : /binverify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (totaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trashvaultkit (coffres de corbeille, volet 16), relais par undeletekit (restaurations de fichiers, volet 16), poursuite par trashseedkit (voisin).

### 2528. trashseedkit

Contenu : TrashSeed (files/corbin/trashseed.gd) : semis de corbeille : graines, planches, rapports.
TOOLs : trashseed_set, trashseed_report. Commande : /trashseed. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (graines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de undeletekit (restaurations de fichiers, volet 16), filet par snapshotringkit (anneaux d instantanes, volet 16), complements par binsounderkit (voisin).

### 2529. binsounderkit

Contenu : BinSounder (files/corbin/binsounder.gd) : sondes de corbeille : plombs, cordes, rapports.
TOOLs : binsounder_run, binsounder_report. Commande : /binsounder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plombs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de snapshotringkit (anneaux d instantanes, volet 16), rapports par trashvaultkit (coffres de corbeille, volet 16), prolongement par trashdrillkit (voisin).

### 2530. trashdrillkit

Contenu : TrashDrill (files/corbin/trashdrill.gd) : drill des corbeilles : familles, pannes, charges.
TOOLs : trashdrill_sync, trashdrill_report. Commande : /trashdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de undeletekit (restaurations de fichiers, volet 16), appui par snapshotringkit (anneaux d instantanes, volet 16), panorama par trashvaultkit (coffres de corbeille, volet 16). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 254 (2531-2540) : code v3 — revues de pairs

### 2531. peerviewkit

Contenu : PeerView (code/revue/peerview.gd) : visieres de revue : fentes, visages, rapports.
TOOLs : peerview_run, peerview_report. Commande : /peerview. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fentes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rowlineagekit (lignages de lignes, volet 16), rapports par crossfilekit (envois entre fichiers, volet 16), prolongement par peermarkkit (voisin).

### 2532. peermarkkit

Contenu : PeerMark (code/revue/peermark.gd) : annotations de revue : marges, encres, rapports.
TOOLs : peermark_sync, peermark_report. Commande : /peermark. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (marges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crossfilekit (envois entre fichiers, volet 16), appui par diffrepairkit (reparations de diffs, volet 16), controles par peerclaimkit (voisin).

### 2533. peerclaimkit

Contenu : PeerClaim (code/revue/peerclaim.gd) : revendications de revue : titres, terrains, rapports.
TOOLs : peerclaim_plan, peerclaim_report. Commande : /peerclaim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (titres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diffrepairkit (reparations de diffs, volet 16), reperes par rowlineagekit (lignages de lignes, volet 16), filets par peerscorekit (voisin).

### 2534. peerscorekit

Contenu : PeerScore (code/revue/peerscore.gd) : points de revue : cotes, barres, delais.
TOOLs : peerscore_set, peerscore_report. Commande : /peerscore. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cotes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rowlineagekit (lignages de lignes, volet 16), controle par crossfilekit (envois entre fichiers, volet 16), panorama par peerdraftkit (voisin).

### 2535. peerdraftkit

Contenu : PeerDraft (code/revue/peerdraft.gd) : brouillons de revue : ratures, pages, entetes.
TOOLs : peerdraft_run, peerdraft_report. Commande : /peerdraft. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ratures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crossfilekit (envois entre fichiers, volet 16), habillage par diffrepairkit (reparations de diffs, volet 16), verification par peerborrowkit (voisin).

### 2536. peerborrowkit

Contenu : PeerBorrow (code/revue/peerborrow.gd) : emprunts de revue : cautions, prets, rajouts.
TOOLs : peerborrow_sync, peerborrow_report. Commande : /peerborrow. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cautions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diffrepairkit (reparations de diffs, volet 16), verification par rowlineagekit (lignages de lignes, volet 16), aides par peerroundkit (voisin).

### 2537. peerroundkit

Contenu : PeerRound (code/revue/peerround.gd) : tours de revue : cercles, relais, pivots.
TOOLs : peerround_plan, peerround_report. Commande : /peerround. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cercles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rowlineagekit (lignages de lignes, volet 16), relais par crossfilekit (envois entre fichiers, volet 16), poursuite par peerguardkit (voisin).

### 2538. peerguardkit

Contenu : PeerGuard (code/revue/peerguard.gd) : gardes de revue : rones, lanternes, tours.
TOOLs : peerguard_set, peerguard_report. Commande : /peerguard. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (rones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crossfilekit (envois entre fichiers, volet 16), filet par diffrepairkit (reparations de diffs, volet 16), complements par peerledgerkit (voisin).

### 2539. peerledgerkit

Contenu : PeerLedger (code/revue/peerledger.gd) : registres de revue : pages, scelles, tampons.
TOOLs : peerledger_run, peerledger_report. Commande : /peerledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diffrepairkit (reparations de diffs, volet 16), rapports par rowlineagekit (lignages de lignes, volet 16), prolongement par peerdrillkit (voisin).

### 2540. peerdrillkit

Contenu : PeerDrill (code/revue/peerdrill.gd) : drill des revues : familles, pannes, charges.
TOOLs : peerdrill_sync, peerdrill_report. Commande : /peerdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crossfilekit (envois entre fichiers, volet 16), appui par diffrepairkit (reparations de diffs, volet 16), panorama par rowlineagekit (lignages de lignes, volet 16). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 255 (2541-2550) : physique v12 — fluides et courants

### 2541. streamwavekit

Contenu : StreamWave (physjeux/fluid2/streamwave.gd) : ondulations de fluide : rides, vagues, rapports.
TOOLs : streamwave_run, streamwave_report. Commande : /streamwave. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rides factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ropephyskit (cordeages, volet 20), rapports par clothgridkit (grilles de tissu, volet 20), prolongement par streamcurlkit (voisin).

### 2542. streamcurlkit

Contenu : StreamCurl (physjeux/fluid2/streamcurl.gd) : tourbillons de fluide : spirales, remous, tourbillons.
TOOLs : streamcurl_sync, streamcurl_report. Commande : /streamcurl. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (spirales factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de clothgridkit (grilles de tissu, volet 20), appui par splashfxkit (eclaboussures, volet 14), controles par streamfoamkit (voisin).

### 2543. streamfoamkit

Contenu : StreamFoam (physjeux/fluid2/streamfoam.gd) : ecumes de fluide : ecumes, bulles, rapports.
TOOLs : streamfoam_plan, streamfoam_report. Commande : /streamfoam. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ecumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de splashfxkit (eclaboussures, volet 14), reperes par ropephyskit (cordeages, volet 20), filets par streamtidekit (voisin).

### 2544. streamtidekit

Contenu : StreamTide (physjeux/fluid2/streamtide.gd) : marees de fluide : reflux, horaires, rapports.
TOOLs : streamtide_set, streamtide_report. Commande : /streamtide. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (reflux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ropephyskit (cordeages, volet 20), controle par clothgridkit (grilles de tissu, volet 20), panorama par streameddykit (voisin).

### 2545. streameddykit

Contenu : StreamEddy (physjeux/fluid2/streameddy.gd) : remous de fluide : gouffres, calmes, rapports.
TOOLs : streameddy_run, streameddy_report. Commande : /streameddy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gouffres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de clothgridkit (grilles de tissu, volet 20), habillage par splashfxkit (eclaboussures, volet 14), verification par streamspraykit (voisin).

### 2546. streamspraykit

Contenu : StreamSpray (physjeux/fluid2/streamspray.gd) : embruns de fluide : gouttelettes, brumes, rapports.
TOOLs : streamspray_sync, streamspray_report. Commande : /streamspray. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (gouttelettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de splashfxkit (eclaboussures, volet 14), verification par ropephyskit (cordeages, volet 20), aides par streamsurgekit (voisin).

### 2547. streamsurgekit

Contenu : StreamSurge (physjeux/fluid2/streamsurge.gd) : houles de fluide : houlons, creux, alertes.
TOOLs : streamsurge_plan, streamsurge_report. Commande : /streamsurge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (houlons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ropephyskit (cordeages, volet 20), relais par clothgridkit (grilles de tissu, volet 20), poursuite par streamjetkit (voisin).

### 2548. streamjetkit

Contenu : StreamJet (physjeux/fluid2/streamjet.gd) : jets de fluide : impulsion, buses, rapports.
TOOLs : streamjet_set, streamjet_report. Commande : /streamjet. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (impulsion factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de clothgridkit (grilles de tissu, volet 20), filet par splashfxkit (eclaboussures, volet 14), complements par streamlifekit (voisin).

### 2549. streamlifekit

Contenu : StreamLife (physjeux/fluid2/streamlife.gd) : vivacites de fluide : courant, circuits, puces.
TOOLs : streamlife_run, streamlife_report. Commande : /streamlife. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (courant factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de splashfxkit (eclaboussures, volet 14), rapports par ropephyskit (cordeages, volet 20), prolongement par streamdrillkit (voisin).

### 2550. streamdrillkit

Contenu : StreamDrill (physjeux/fluid2/streamdrill.gd) : drill des fluides : familles, pannes, charges.
TOOLs : streamdrill_sync, streamdrill_report. Commande : /streamdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de clothgridkit (grilles de tissu, volet 20), appui par splashfxkit (eclaboussures, volet 14), panorama par ropephyskit (cordeages, volet 20). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 256 (2551-2560) : tests v19 — fuzz et grain mauvais

### 2551. fuzzsporekit

Contenu : FuzzSpore (tests/fuzz2/fuzzspore.gd) : germes de fuzz : spores, incubes, rapports.
TOOLs : fuzzspore_run, fuzzspore_report. Commande : /fuzzspore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (spores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (fuzz des tests, volet 1), rapports par fuzzlitekit (fuzz leger, volet 6), prolongement par fuzzmoltkit (voisin).

### 2552. fuzzmoltkit

Contenu : FuzzMolt (tests/fuzz2/fuzzmolt.gd) : mues de fuzz : depouilles, traces, rapports.
TOOLs : fuzzmolt_sync, fuzzmolt_report. Commande : /fuzzmolt. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (depouilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fuzzlitekit (fuzz leger, volet 6), appui par crashseedkit (semences de plantons, volet 17), controles par fuzzcometkit (voisin).

### 2553. fuzzcometkit

Contenu : FuzzComet (tests/fuzz2/fuzzcomet.gd) : cometes de fuzz : queues, periodes, rapports.
TOOLs : fuzzcomet_plan, fuzzcomet_report. Commande : /fuzzcomet. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (queues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crashseedkit (semences de plantons, volet 17), reperes par testfuzzkit (fuzz des tests, volet 1), filets par fuzzblendkit (voisin).

### 2554. fuzzblendkit

Contenu : FuzzBlend (tests/fuzz2/fuzzblend.gd) : melanges de fuzz : teintes, dosages, rapports.
TOOLs : fuzzblend_set, fuzzblend_report. Commande : /fuzzblend. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (teintes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (fuzz des tests, volet 1), controle par fuzzlitekit (fuzz leger, volet 6), panorama par fuzzbracekit (voisin).

### 2555. fuzzbracekit

Contenu : FuzzBrace (tests/fuzz2/fuzzbrace.gd) : brides de fuzz : brides, etriers, rapports.
TOOLs : fuzzbrace_run, fuzzbrace_report. Commande : /fuzzbrace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (brides factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fuzzlitekit (fuzz leger, volet 6), habillage par crashseedkit (semences de plantons, volet 17), verification par fuzzweirkit (voisin).

### 2556. fuzzweirkit

Contenu : FuzzWeir (tests/fuzz2/fuzzweir.gd) : barrages de fuzz : deversoirs, planches, rapports.
TOOLs : fuzzweir_sync, fuzzweir_report. Commande : /fuzzweir. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (deversoirs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crashseedkit (semences de plantons, volet 17), verification par testfuzzkit (fuzz des tests, volet 1), aides par fuzzmanekit (voisin).

### 2557. fuzzmanekit

Contenu : FuzzMane (tests/fuzz2/fuzzmane.gd) : manes de fuzz : fantomes, pairs, rapports.
TOOLs : fuzzmane_plan, fuzzmane_report. Commande : /fuzzmane. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fantomes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (fuzz des tests, volet 1), relais par fuzzlitekit (fuzz leger, volet 6), poursuite par fuzzthreadkit (voisin).

### 2558. fuzzthreadkit

Contenu : FuzzThread (tests/fuzz2/fuzzthread.gd) : fils de fuzz : fils, maille, rapports.
TOOLs : fuzzthread_set, fuzzthread_report. Commande : /fuzzthread. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (maille factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fuzzlitekit (fuzz leger, volet 6), filet par crashseedkit (semences de plantons, volet 17), complements par fuzzdriftkit (voisin).

### 2559. fuzzdriftkit

Contenu : FuzzDrift (tests/fuzz2/fuzzdrift.gd) : derives de fuzz : derive, capeaux, palettes.
TOOLs : fuzzdrift_run, fuzzdrift_report. Commande : /fuzzdrift. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (derive factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crashseedkit (semences de plantons, volet 17), rapports par testfuzzkit (fuzz des tests, volet 1), prolongement par fuzzdrillkit (voisin).

### 2560. fuzzdrillkit

Contenu : FuzzDrill (tests/fuzz2/fuzzdrill.gd) : drill des fuzz : familles, pannes, charges.
TOOLs : fuzzdrill_sync, fuzzdrill_report. Commande : /fuzzdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fuzzlitekit (fuzz leger, volet 6), appui par crashseedkit (semences de plantons, volet 17), panorama par testfuzzkit (fuzz des tests, volet 1). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 257 (2561-2570) : reseau v10 — pages web

### 2561. pagedraftkit

Contenu : PageDraft (reseau/pages/pagedraft.gd) : brouillons de pages : esquisses, rayures, rapports.
TOOLs : pagedraft_run, pagedraft_report. Commande : /pagedraft. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (esquisses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de webexportkit (exports web, volet 1), rapports par pagerkit (paginateurs, volet 5), prolongement par pageflowkit (voisin).

### 2562. pageflowkit

Contenu : PageFlow (reseau/pages/pageflow.gd) : jaillissements de pages : envolees, flots, rapports.
TOOLs : pageflow_sync, pageflow_report. Commande : /pageflow. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (flots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pagerkit (paginateurs, volet 5), appui par pageguardkit (gardes de pages, volet 3), controles par pagetagkit (voisin).

### 2563. pagetagkit

Contenu : PageTag (reseau/pages/pagetag.gd) : etiquettes de pages : punaises, categories, lots.
TOOLs : pagetag_plan, pagetag_report. Commande : /pagetag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (punaises factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pageguardkit (gardes de pages, volet 3), reperes par webexportkit (exports web, volet 1), filets par pagelinkkit (voisin).

### 2564. pagelinkkit

Contenu : PageLink (reseau/pages/pagelink.gd) : enchainements de pages : passes, liens, traces.
TOOLs : pagelink_set, pagelink_report. Commande : /pagelink. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (passes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de webexportkit (exports web, volet 1), controle par pagerkit (paginateurs, volet 5), panorama par pageseekkit (voisin).

### 2565. pageseekkit

Contenu : PageSeek (reseau/pages/pageseek.gd) : recherches de pages : cherches, adresses, rapports.
TOOLs : pageseek_run, pageseek_report. Commande : /pageseek. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cherches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pagerkit (paginateurs, volet 5), habillage par pageguardkit (gardes de pages, volet 3), verification par pageshellkit (voisin).

### 2566. pageshellkit

Contenu : PageShell (reseau/pages/pageshell.gd) : coquilles de pages : coquillages, mues, rapports.
TOOLs : pageshell_sync, pageshell_report. Commande : /pageshell. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (coquillages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pageguardkit (gardes de pages, volet 3), verification par webexportkit (exports web, volet 1), aides par pageclaimkit (voisin).

### 2567. pageclaimkit

Contenu : PageClaim (reseau/pages/pageclaim.gd) : titres de pages : actes, proprietes, arpentage.
TOOLs : pageclaim_plan, pageclaim_report. Commande : /pageclaim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (actes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de webexportkit (exports web, volet 1), relais par pagerkit (paginateurs, volet 5), poursuite par pagewatchkit (voisin).

### 2568. pagewatchkit

Contenu : PageWatch (reseau/pages/pagewatch.gd) : vigies de pages : longues-vues, creneaux, rapports.
TOOLs : pagewatch_set, pagewatch_report. Commande : /pagewatch. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (creneaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pagerkit (paginateurs, volet 5), filet par pageguardkit (gardes de pages, volet 3), complements par pagestackkit (voisin).

### 2569. pagestackkit

Contenu : PageStack (reseau/pages/pagestack.gd) : piles de pages : calages, epaisseurs, reports.
TOOLs : pagestack_run, pagestack_report. Commande : /pagestack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (calages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pageguardkit (gardes de pages, volet 3), rapports par webexportkit (exports web, volet 1), prolongement par pagedrillkit (voisin).

### 2570. pagedrillkit

Contenu : PageDrill (reseau/pages/pagedrill.gd) : drill des pages : familles, pannes, charges.
TOOLs : pagedrill_sync, pagedrill_report. Commande : /pagedrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pagerkit (paginateurs, volet 5), appui par pageguardkit (gardes de pages, volet 3), panorama par webexportkit (exports web, volet 1). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 258 (2571-2580) : securite v15 — dernier recours

### 2571. lastvowkit

Contenu : LastVow (sec/savefin/lastvow.gd) : voeux du dernier recours : promesses, temoins, rapports.
TOOLs : lastvow_run, lastvow_report. Commande : /lastvow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (promesses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotations de sauvegardes, volet 2), rapports par restoretestkit (repetitions de restauration, volet 4), prolongement par lastlampkit (voisin).

### 2572. lastlampkit

Contenu : LastLamp (sec/savefin/lastlamp.gd) : lanternes de veille : meches, feux, rapports.
TOOLs : lastlamp_sync, lastlamp_report. Commande : /lastlamp. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (meches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (repetitions de restauration, volet 4), appui par sirenekit (sirenes d alerte, volet 24), controles par lastwallkit (voisin).

### 2573. lastwallkit

Contenu : LastWall (sec/savefin/lastwall.gd) : murs du dernier recours : murailles, merlons, rapports.
TOOLs : lastwall_plan, lastwall_report. Commande : /lastwall. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (murailles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sirenekit (sirenes d alerte, volet 24), reperes par backuprotakit (rotations de sauvegardes, volet 2), filets par lastbarkit (voisin).

### 2574. lastbarkit

Contenu : LastBar (sec/savefin/lastbar.gd) : barres d arret : buttoirs, taquets, rapports.
TOOLs : lastbar_set, lastbar_report. Commande : /lastbar. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (buttoirs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotations de sauvegardes, volet 2), controle par restoretestkit (repetitions de restauration, volet 4), panorama par lastharborkit (voisin).

### 2575. lastharborkit

Contenu : LastHarbor (sec/savefin/lastharbor.gd) : ports d asile : abris, catways, rapports.
TOOLs : lastharbor_run, lastharbor_report. Commande : /lastharbor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (abris factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (repetitions de restauration, volet 4), habillage par sirenekit (sirenes d alerte, volet 24), verification par lastlanternkit (voisin).

### 2576. lastlanternkit

Contenu : LastLantern (sec/savefin/lastlantern.gd) : lanternes fantomes : flammes, courbes, rapports.
TOOLs : lastlantern_sync, lastlantern_report. Commande : /lastlantern. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (flammes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sirenekit (sirenes d alerte, volet 24), verification par backuprotakit (rotations de sauvegardes, volet 2), aides par lastcertkit (voisin).

### 2577. lastcertkit

Contenu : LastCert (sec/savefin/lastcert.gd) : attestations de dernier recours : certificats, broderies, scelles.
TOOLs : lastcert_plan, lastcert_report. Commande : /lastcert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (certificats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotations de sauvegardes, volet 2), relais par restoretestkit (repetitions de restauration, volet 4), poursuite par lastpillarkit (voisin).

### 2578. lastpillarkit

Contenu : LastPillar (sec/savefin/lastpillar.gd) : piliers du dernier recours : chapiteaux, socles, rapports.
TOOLs : lastpillar_set, lastpillar_report. Commande : /lastpillar. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (chapiteaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (repetitions de restauration, volet 4), filet par sirenekit (sirenes d alerte, volet 24), complements par lastbookkit (voisin).

### 2579. lastbookkit

Contenu : LastBook (sec/savefin/lastbook.gd) : livres du dernier recours : couvrures, pages, exlibris.
TOOLs : lastbook_run, lastbook_report. Commande : /lastbook. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (couvrures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sirenekit (sirenes d alerte, volet 24), rapports par backuprotakit (rotations de sauvegardes, volet 2), prolongement par lastdrillkit (voisin).

### 2580. lastdrillkit

Contenu : LastDrill (sec/savefin/lastdrill.gd) : drill du dernier recours : familles, pannes, charges.
TOOLs : lastdrill_sync, lastdrill_report. Commande : /lastdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (repetitions de restauration, volet 4), appui par sirenekit (sirenes d alerte, volet 24), panorama par backuprotakit (rotations de sauvegardes, volet 2). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 259 (2581-2590) : audio v13 — ecoutes

### 2581. earpostkit

Contenu : EarPost (audio/ecouts/earpost.gd) : postes d ecoute : casques, cabines, rapports.
TOOLs : earpost_run, earpost_report. Commande : /earpost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (casques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de audiomixkit (melanges audio, volet 12), rapports par duckmixkit (murduissements, volet 21), prolongement par earpathkit (voisin).

### 2582. earpathkit

Contenu : EarPath (audio/ecouts/earpath.gd) : cheminements d onde : trajets, detours, rapports.
TOOLs : earpath_sync, earpath_report. Commande : /earpath. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (trajets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de duckmixkit (murduissements, volet 21), appui par mixdrillkit (drills de mixage, volet 21), controles par eargridkit (voisin).

### 2583. eargridkit

Contenu : EarGrid (audio/ecouts/eargrid.gd) : grilles d ecoute : cases, mailles, rapports.
TOOLs : eargrid_plan, eargrid_report. Commande : /eargrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cases factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mixdrillkit (drills de mixage, volet 21), reperes par audiomixkit (melanges audio, volet 12), filets par earbleedkit (voisin).

### 2584. earbleedkit

Contenu : EarBleed (audio/ecouts/earbleed.gd) : fuites d ecoute : eclats, chuchotis, rapports.
TOOLs : earbleed_set, earbleed_report. Commande : /earbleed. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (chuchotis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de audiomixkit (melanges audio, volet 12), controle par duckmixkit (murduissements, volet 21), panorama par eargrainkit (voisin).

### 2585. eargrainkit

Contenu : EarGrain (audio/ecouts/eargrain.gd) : grains d ecoute : rugosites, poncage, rapports.
TOOLs : eargrain_run, eargrain_report. Commande : /eargrain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rugosites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de duckmixkit (murduissements, volet 21), habillage par mixdrillkit (drills de mixage, volet 21), verification par earloomkit (voisin).

### 2586. earloomkit

Contenu : EarLoom (audio/ecouts/earloom.gd) : metiers d ecoute : fils, trames, rapports.
TOOLs : earloom_sync, earloom_report. Commande : /earloom. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (metiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mixdrillkit (drills de mixage, volet 21), verification par audiomixkit (melanges audio, volet 12), aides par earpitchkit (voisin).

### 2587. earpitchkit

Contenu : EarPitch (audio/ecouts/earpitch.gd) : tessitures d ecoute : aigus, graves, rapports.
TOOLs : earpitch_plan, earpitch_report. Commande : /earpitch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tessitures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de audiomixkit (melanges audio, volet 12), relais par duckmixkit (murduissements, volet 21), poursuite par earvaultkit (voisin).

### 2588. earvaultkit

Contenu : EarVault (audio/ecouts/earvault.gd) : coffres d ecoute : voutes, cles, rapports.
TOOLs : earvault_set, earvault_report. Commande : /earvault. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (voutes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de duckmixkit (murduissements, volet 21), filet par mixdrillkit (drills de mixage, volet 21), complements par earflarekit (voisin).

### 2589. earflarekit

Contenu : EarFlare (audio/ecouts/earflare.gd) : embrasements d ecoute : bengales, signaux, rapports.
TOOLs : earflare_run, earflare_report. Commande : /earflare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bengales factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mixdrillkit (drills de mixage, volet 21), rapports par audiomixkit (melanges audio, volet 12), prolongement par eardrillkit (voisin).

### 2590. eardrillkit

Contenu : EarDrill (audio/ecouts/eardrill.gd) : drill des ecoutes : familles, pannes, charges.
TOOLs : eardrill_sync, eardrill_report. Commande : /eardrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de duckmixkit (murduissements, volet 21), appui par mixdrillkit (drills de mixage, volet 21), panorama par audiomixkit (melanges audio, volet 12). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 260 (2591-2600) : gouvernance — bilan des 2600

### 2591. bilaneditkit

Contenu : BilanEdit (gov/bilan2600/bilanedit.gd) : retouches de bilan : lustres, vernis, rapports.
TOOLs : bilanedit_run, bilanedit_report. Commande : /bilanedit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lustres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bilankit (bilans, volet 7), rapports par govauditkit (audits de gouvernance, volet 8), prolongement par bilanmusekit (voisin).

### 2592. bilanmusekit

Contenu : BilanMuse (gov/bilan2600/bilanmuse.gd) : musees de bilan : galeries, cartels, rapports.
TOOLs : bilanmuse_sync, bilanmuse_report. Commande : /bilanmuse. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (galeries factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), appui par auditcurvekit (courbes d audit, volet 23), controles par bilanscorekit (voisin).

### 2593. bilanscorekit

Contenu : BilanScore (gov/bilan2600/bilanscore.gd) : partitions de bilan : portees, mesures, rapports.
TOOLs : bilanscore_plan, bilanscore_report. Commande : /bilanscore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de auditcurvekit (courbes d audit, volet 23), reperes par bilankit (bilans, volet 7), filets par bilanpackkit (voisin).

### 2594. bilanpackkit

Contenu : BilanPack (gov/bilan2600/bilanpack.gd) : colis de bilan : emballages, bordereaux, rapports.
TOOLs : bilanpack_set, bilanpack_report. Commande : /bilanpack. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (emballages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bilankit (bilans, volet 7), controle par govauditkit (audits de gouvernance, volet 8), panorama par bilanportkit (voisin).

### 2595. bilanportkit

Contenu : BilanPort (gov/bilan2600/bilanport.gd) : ports de bilan : cales, amarres, rapports.
TOOLs : bilanport_run, bilanport_report. Commande : /bilanport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cales factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), habillage par auditcurvekit (courbes d audit, volet 23), verification par bilanstepkit (voisin).

### 2596. bilanstepkit

Contenu : BilanStep (gov/bilan2600/bilanstep.gd) : pas de bilan : semelles, empreintes, traces.
TOOLs : bilanstep_sync, bilanstep_report. Commande : /bilanstep. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (semelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de auditcurvekit (courbes d audit, volet 23), verification par bilankit (bilans, volet 7), aides par bilanferkit (voisin).

### 2597. bilanferkit

Contenu : BilanFer (gov/bilan2600/bilanfer.gd) : fers de bilan : fers a cheval, forges, rapports.
TOOLs : bilanfer_plan, bilanfer_report. Commande : /bilanfer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fers a cheval factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bilankit (bilans, volet 7), relais par govauditkit (audits de gouvernance, volet 8), poursuite par bilancielkit (voisin).

### 2598. bilancielkit

Contenu : BilanCiel (gov/bilan2600/bilanciel.gd) : ciels de bilan : horizons, nuages, courses.
TOOLs : bilanciel_set, bilanciel_report. Commande : /bilanciel. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (horizons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), filet par auditcurvekit (courbes d audit, volet 23), complements par bilantourkit (voisin).

### 2599. bilantourkit

Contenu : BilanTour (gov/bilan2600/bilantour.gd) : tours de garde du bilan : guets, reveilles, racontes.
TOOLs : bilantour_run, bilantour_report. Commande : /bilantour. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (guets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de auditcurvekit (courbes d audit, volet 23), rapports par bilankit (bilans, volet 7), prolongement par bilandrillkit (voisin).

### 2600. bilandrillkit

Contenu : BilanDrill (gov/bilan2600/bilandrill.gd) : drill du bilan des 2600 : familles, pannes, charges.
TOOLs : bilandrill_sync, bilandrill_report. Commande : /bilandrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), appui par auditcurvekit (courbes d audit, volet 23), panorama par bilankit (bilans, volet 7)