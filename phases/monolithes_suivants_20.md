# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 20 (1901 a 2000)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300), volet 14 (1301 a 1400), volet 15 (1401 a 1500), volet 16 (1501 a 1600), volet 17 (1601 a 1700) et volet 18 (1701 a 1800) ainsi que le volet 19 (1801 a 1900). Dixieme volet post-millier : ces 100 monolithes (1901 a 2000, lots 191 a 200) poursuivent le programme apres-1900 : IA locale v19 (traduction et ton), interface v14 (palette de commandes), fichiers v10 (arbres, jumeaux et deplacements), reseau local v8 (synchronisation locale), donnees v11 (qualite et nettoyage), physique v7 (cordes, tissus et chaines), temps reel v3 (priorites de rendu), tests v13 (entretien des suites), securite v10 (journal chiffre) et gouvernance du bilan des 2000. A construire UNIQUEMENT apres la completetion totale des volets 1 a 19, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1900 noms des volets 1 a 19 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 19 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, gizmotoolkit, undosessionkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit, les kits des volets 16 et 17 : modelfilekit, systempromptkit, fewshotbankkit, styletunekit, domainglosskit, evalsmokekit, modelrollkit, promptcheckkit, promptcostkit, tunedrillkit, tabgroupkit, tabrestorekit, viewsplitkit, paneldockkit, layoutgridkit, panelfoldkit, panelpinkit, quickswitchkit, uidumpkit, laydrillkit, schemafrozekit, fieldtypekit, nullrulekit, keyrefkit, uniquekeykit, indexplankit, datadiffkit, schemadocskit, enumvalkit, datadrillkit, tickbudgetkit, fixedstepkit, timebankkit, pausetreekit, slowmokit, fastforwardkit, timerpoolkit, deadlinekit, worldclockkit, timedrillkit, raycastkit, raybatchkit, hitmaskkit, lineofsightkit, sightocclkit, sensorgridkit, areatrigkit, sensordebugkit, sensorcalibkit, physdrillkit, agentpermkit, actionquotakit, dangerlistkit, confirmgatekit, promptwallkit, agentundokit, agentauditkit, agentsandboxkit, agentguardkit, gatedrillkit, projdumpkit, exportmanifestkit, importmanifestkit, pathnormkit, encauditkit, bomguardkit, assocmapkit, bigblobkit, fileinfokit, interopdrillkit, chordkeykit, leaderkeykit, modalkeyskit, keymapdiffkit, keyconflictkit, holdrepeatkit, keyhintkit, keymapportkit, keyprofilekit, keydrillkit, kitintegkit, kitcrosskit, ordercheckkit, sisokit, mockregistrykit, fixturesharekit, testmatrixkit, shardplankit, flakycapkit, integdrillkit, trimrevkit, kpiboardkit, decisionreplaykit, govmetricskit, stewardcalkit, chartersynckit, risktrendkit, debtburnkit, altitudekit, continuumkit, chatjournalkit, convothreadkit, askhistorykit, replydraftkit, sessionrecapkit, convstatskit, tonecheckkit, longturnkit, talkbudgetkit, chatdrillkit, previewpanekit, thumbgridkit, zoompanekit, peekpanekit, minichartkit, countbadgekit, uibookmarkkit, inspectorpeekkit, tooltipdeckkit, uidrillkit, dedupefilekit, matchkeykit, mergeconfkit, dupeboardkit, fuzzykeykit, keysalvagekit, rowlineagekit, crossfilekit, diffrepairkit, reconcdrillkit, tickledgerkit, catchuplimkit, driftalertkit, realsyncmapkit, jumpauditkit, pauseframekit, waitbudgetkit, tickreplankit, slowfitkit, timereportkit, particlepoolkit, emitterkit, fluidgridkit, splashfxkit, windburstkit, smokepuffkit, sparkburstkit, fluiddebugkit, fluidbudgetkit, partidrillkit, msgqueuekit, channellistkit, pubsubminikit, syncflushkit, ackledgerkit, resendplankit, msgprioritykit, chanbudgetkit, msginspectkit, msgdrillkit, fileversionkit, versiondiffkit, trashvaultkit, undeletekit, snapshotringkit, filechainkit, renamebatchkit, trashruleskit, ageoutkit, filedrillkit, pointertunekit, clickstreakkit, dragghostkit, gesturelintkit, scrollfixkit, hoverdelaykit, pointerradialkit, cursorrevealkit, clickauditkit, pointerdrillkit, chaosplankit, faultschedulekit, crashseedkit, netfaultkit, diskfaultkit, timingchaoskit, orderchaoskit, recovergatekit, chaosreportkit, chaosdrillkit, portfoliokit, parchealthkit, archivemapkit, lessonscuratekit, riskopenkit, transitplankit, voletreviewkit, sumscorekit, summitkit, sillagekit, les kits du volet 18 : summarizerkit, keypointskit, digestmergekit, notestackkit, outlinegenkit, synthverifykit, recapbankkit, condenskit, summarylintkit, synthdrillkit, listflowkit, sortablekit, rowgroupkit, colchooserkit, cellrankkit, stickyheadkit, resizecolkit, totalrowkit, gridexportkit, griddrillkit, meanmedkit, spreadkit, quartilekit, percentilekit, corrcheckkit, trendspotkit, histogramkit, bootsamplekit, regfitkit, statdrillkit, slotplankit, prioagekit, afterchainkit, cycleweightkit, idlefillkit, jittercapkit, dropoldestkit, rungatekit, schedreportkit, scheddrillkit, debrispoolkit, fracturekit, shatterplankit, crumblekit, impactspawnkit, debrislifekit, sweepphyskit, debrisdebugkit, debrisbudgetkit, debrisdrillkit, telemetrykit, netgaugekit, rttledgerkit, flowmapkit, bandledgerkit, nettracekit, hopmeterkit, losscountkit, jitterchartkit, teledrillkit, packbuildkit, packextractkit, packlistkit, packcheckkit, packdiffkit, packindexkit, packstagingkit, packmigrakit, packledgerkit, packdrillkit, readguidekit, magnifocuskit, slowuikit, readalinekit, wordgapkit, voicehintkit, dysaidkit, textsizerkit, a11ykeykit, a11ylabkit, numshortkit, deltafmtkit, unitcastkit, percentfmtkit, moneyplainkit, bytesizekit, durfmtkit, numlocalekit, fmtlintkit, fmtdrillkit, parcmapkit, volettrendkit, planhorizonkit, auditcostkit, savoircheckkit, welcomepackkit, lastgatekit, chantiercheckkit, climaxkit, relevekit), les kits du volet 19 : thinkbookkit, workstackkit, recalltopkit, memringkit, focusramkit, turnramkit, quickrecallkit, jotramkit, workmemlintkit, workmemdrillkit, plansagkit, planlintkit, replannerkit, fallbackplankit, steprankkit, planmergekit, branchoutkit, planmockkit, plancostkit, plandrillkit, friseviewkit, tlzoomkit, laneplotkit, epochpickkit, tickscalekit, spanscrubkit, markribbonkit, eventripplekit, friselintkit, frisedrillkit, trustquotakit, grantlogkit, denyscalekit, scopefoldkit, rotauditkit, quorafencekit, sealbadgekit, sealdriftkit, permscankit, securdrillkit, rowfoldkit, colalignkit, unitscalekit, keynormkit, fuzzymergekit, crossjoinlitekit, normruleskit, nullfillkit, shapelintkit, normdrillkit, contentidxkit, extgrepkit, tagsweepkit, metarowkit, filefacetkit, idxpatchkit, staleidxkit, facetcountkit, contentdiffkit, idxdrillkit, clickseqkit, dragsimkit, keyseqsimkit, focuswalkkit, a11ysimkit, guitracekit, eventreplaykit, inputchaoskit, uimockkit, interdrillkit, calwindowkit, priowheelkit, gapfinderkit, slotfairkit, calendarlintkit, shiftswapkit, overtguardkit, quietzonekit, cronlintkit, caldrillkit, scenesnipkit, nodeclonekit, anchorhintkit, scenegridkit, scenehealthkit, prefabformkit, scriptgadgetkit, groupcommitkit, scenedocskit, scenedrillkit, govgenkit, auditfairkit, loopbankkit, goalsumkit, trendtextkit, stewarddimkit, transcheckkit, reportseedkit, ampleurkit, vigiekit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 191 (1901-1910) : IA locale v19 — traduction et ton

### 1901. translflowkit

Contenu : TranslFlow (ai/loc/translflow.gd) : chaine de traduction : arcades, conserves, essais, rapports.
TOOLs : translflow_run, translflow_report. Commande : /translflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (essais factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de translmemkit (memoire de traduction, volet 13), rapports par domainglosskit (glossaires de domaine, volet 16), panorama par translmemkit (memoire de traduction, volet 13)

### 1902. glosspickkit

Contenu : GlossPick (ai/loc/glosspick.gd) : choix de glossaires : domaines, priorites, import.
TOOLs : glosspick_sync, glosspick_report. Commande : /glosspick. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (glossaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de domainglosskit (glossaires de domaine, volet 16), appui par tonecheckkit (verifications de ton, volet 17), panorama par translmemkit (memoire de traduction, volet 13)

### 1903. tonematchkit

Contenu : ToneMatch (ai/loc/tonematch.gd) : accord du ton : registres, echelles, calage.
TOOLs : tonematch_plan, tonematch_report. Commande : /tonematch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tonecheckkit (verifications de ton, volet 17), reperes par translmemkit (memoire de traduction, volet 13), panorama par translmemkit (memoire de traduction, volet 13)

### 1904. localelintkit

Contenu : LocaleLint (ai/loc/localelint.gd) : verifications de locale : cles, dates, formats.
TOOLs : localelint_set, localelint_report. Commande : /localelint. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de domainglosskit (glossaires de domaine, volet 16), controle par translmemkit (memoire de traduction, volet 13), panorama par translmemkit (memoire de traduction, volet 13)

### 1905. dialadaptkit

Contenu : DialAdapt (ai/loc/dialadapt.gd) : adaptation de dialogues : longueur, registre, personne.
TOOLs : dialadapt_run, dialadapt_report. Commande : /dialadapt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dialogues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tonecheckkit (verifications de ton, volet 17), habillage par domainglosskit (glossaires de domaine, volet 16), panorama par translmemkit (memoire de traduction, volet 13)

### 1906. idiomcheckkit

Contenu : IdiomCheck (ai/loc/idiomcheck.gd) : controle des idiomes : proverbes, sens, remplacements.
TOOLs : idiomcheck_sync, idiomcheck_report. Commande : /idiomcheck. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (idiomes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de translmemkit (memoire de traduction, volet 13), verification par tonecheckkit (verifications de ton, volet 17), panorama par translmemkit (memoire de traduction, volet 13)

### 1907. translretrykit

Contenu : TranslRetry (ai/loc/translretry.gd) : reprises de traduction : essais conserves, budget, rejeus.
TOOLs : translretry_plan, translretry_report. Commande : /translretry. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rejeus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de domainglosskit (glossaires de domaine, volet 16), relais par tonecheckkit (verifications de ton, volet 17), panorama par translmemkit (memoire de traduction, volet 13)

### 1908. semdiffkit

Contenu : SemDiff (ai/loc/semdiff.gd) : differences de seme entre versions : sens, pertes.
TOOLs : semdiff_set, semdiff_report. Commande : /semdiff. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tonecheckkit (verifications de ton, volet 17), filet par domainglosskit (glossaires de domaine, volet 16), panorama par translmemkit (memoire de traduction, volet 13)

### 1909. voicetintkit

Contenu : VoiceTint (ai/loc/voicetint.gd) : teinte de voix : signatures, profils, calage.
TOOLs : voicetint_run, voicetint_report. Commande : /voicetint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de translmemkit (memoire de traduction, volet 13), rapports par tonecheckkit (verifications de ton, volet 17), panorama par translmemkit (memoire de traduction, volet 13)

### 1910. transldrillkit

Contenu : TranslDrill (ai/loc/transldrill.gd) : banc de traduction : corpus, arcades, panoramas.
TOOLs : transldrill_sync, transldrill_report. Commande : /transldrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (corpus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tonecheckkit (verifications de ton, volet 17), appui par translmemkit (memoire de traduction, volet 13), panorama par translmemkit (memoire de traduction, volet 13). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 192 (1911-1920) : interface v14 — palette de commandes

### 1911. cmdbarkit

Contenu : CmdBar (ui/cmd/cmdbar.gd) : barre de commandes : saisie, historique, suggestions.
TOOLs : cmdbar_plan, cmdbar_report. Commande : /cmdbar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (commandes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), reperes par keyhintkit (rappels de touches, volet 16), panorama par quickactionkit (actions rapides, volet 4)

### 1912. palfilterkit

Contenu : PalFilter (ui/cmd/palfilter.gd) : palette filtree : commandes, correspondances, parametres.
TOOLs : palfilter_set, palfilter_report. Commande : /palfilter. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keyhintkit (rappels de touches, volet 16), controle par statusbarkit (barre d'etat, volet 2), panorama par quickactionkit (actions rapides, volet 4)

### 1913. aliasfindkit

Contenu : AliasFind (ui/cmd/aliasfind.gd) : recherche d'alias : noms, abreges, synonymes.
TOOLs : aliasfind_run, aliasfind_report. Commande : /aliasfind. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (alias factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statusbarkit (barre d'etat, volet 2), habillage par quickactionkit (actions rapides, volet 4), panorama par quickactionkit (actions rapides, volet 4)

### 1914. recentcmdkit

Contenu : RecentCmd (ui/cmd/recentcmd.gd) : commandes recentes : pile, reprise, epinglage.
TOOLs : recentcmd_sync, recentcmd_report. Commande : /recentcmd. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (piles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), verification par statusbarkit (barre d'etat, volet 2), panorama par quickactionkit (actions rapides, volet 4)

### 1915. cmdbudgetkit

Contenu : CmdBudget (ui/cmd/cmdbudget.gd) : budget de commandes : quotas, alertes, rapports.
TOOLs : cmdbudget_plan, cmdbudget_report. Commande : /cmdbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statusbarkit (barre d'etat, volet 2), relais par keyhintkit (rappels de touches, volet 16), panorama par quickactionkit (actions rapides, volet 4)

### 1916. macrobindkit

Contenu : MacroBind (ui/cmd/macrobind.gd) : macro-raccourcis : sequences, arrets, partages.
TOOLs : macrobind_set, macrobind_report. Commande : /macrobind. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keyhintkit (rappels de touches, volet 16), filet par quickactionkit (actions rapides, volet 4), panorama par quickactionkit (actions rapides, volet 4)

### 1917. cmdwalkkit

Contenu : CmdWalk (ui/cmd/cmdwalk.gd) : parcours de commandes : etapes, fiches, retoques.
TOOLs : cmdwalk_run, cmdwalk_report. Commande : /cmdwalk. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statusbarkit (barre d'etat, volet 2), rapports par quickactionkit (actions rapides, volet 4), panorama par quickactionkit (actions rapides, volet 4)

### 1918. cmdimportkit

Contenu : CmdImport (ui/cmd/cmdimport.gd) : import de commandes : paquets, validations, rapports.
TOOLs : cmdimport_sync, cmdimport_report. Commande : /cmdimport. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keyhintkit (rappels de touches, volet 16), appui par statusbarkit (barre d'etat, volet 2), panorama par quickactionkit (actions rapides, volet 4)

### 1919. cmdexportkit

Contenu : CmdExport (ui/cmd/cmdexport.gd) : export de commandes : formats, verifies, rapports.
TOOLs : cmdexport_plan, cmdexport_report. Commande : /cmdexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions rapides, volet 4), reperes par keyhintkit (rappels de touches, volet 16), panorama par quickactionkit (actions rapides, volet 4)

### 1920. cmddrillkit

Contenu : CmdDrill (ui/cmd/cmddrill.gd) : drill de commandes : familles, pannes, charges.
TOOLs : cmddrill_set, cmddrill_report. Commande : /cmddrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keyhintkit (rappels de touches, volet 16), controle par quickactionkit (actions rapides, volet 4), panorama par quickactionkit (actions rapides, volet 4). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 193 (1921-1930) : fichiers v10 — arbres, jumeaux et deplacements

### 1921. treewatchkit

Contenu : TreeWatch (io/tree/treewatch.gd) : surveillance d'arbres : evenements, debits, rapports.
TOOLs : treewatch_run, treewatch_report. Commande : /treewatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (comparaisons d'arbres, volet 5), habillage par filechainkit (chaines de fichiers, volet 17), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1922. twinfindkit

Contenu : TwinFind (io/tree/twinfind.gd) : fichiers jumeaux : empreintes, doublons, corrivites.
TOOLs : twinfind_sync, twinfind_report. Commande : /twinfind. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (empreintes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fileinfokit (fiches de fichiers, volet 16), verification par treecomparekit (comparaisons d'arbres, volet 5), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1923. hardlinkkit

Contenu : HardLink (io/tree/hardlink.gd) : liens materiels : comptages, securite, rapports.
TOOLs : hardlink_plan, hardlink_report. Commande : /hardlink. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (liens factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filechainkit (chaines de fichiers, volet 17), relais par fileinfokit (fiches de fichiers, volet 16), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1924. sparsecopykit

Contenu : SparseCopy (io/tree/sparsecopy.gd) : copies creuses : blocs, trous, controles.
TOOLs : sparsecopy_set, sparsecopy_report. Commande : /sparsecopy. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (blocs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (comparaisons d'arbres, volet 5), filet par fileinfokit (fiches de fichiers, volet 16), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1925. junctmapkit

Contenu : JunctMap (io/tree/junctmap.gd) : carte des jonctions : points, cibles, cycles.
TOOLs : junctmap_run, junctmap_report. Commande : /junctmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jonctions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filechainkit (chaines de fichiers, volet 17), rapports par treecomparekit (comparaisons d'arbres, volet 5), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1926. depthguardkit

Contenu : DepthGuard (io/tree/depthguard.gd) : garde de profondeur : arborescences, seuils, rapports.
TOOLs : depthguard_sync, depthguard_report. Commande : /depthguard. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fileinfokit (fiches de fichiers, volet 16), appui par filechainkit (chaines de fichiers, volet 17), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1927. moveauditkit

Contenu : MoveAudit (io/tree/moveaudit.gd) : audits de deplacements : sources, cibles, annulations.
TOOLs : moveaudit_plan, moveaudit_report. Commande : /moveaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (deplacements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (comparaisons d'arbres, volet 5), reperes par fileinfokit (fiches de fichiers, volet 16), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1928. copyauditkit

Contenu : CopyAudit (io/tree/copyaudit.gd) : audits de copies : quantites, ovules, controlloles.
TOOLs : copyaudit_set, copyaudit_report. Commande : /copyaudit. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (quantites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fileinfokit (fiches de fichiers, volet 16), controle par filechainkit (chaines de fichiers, volet 17), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1929. namemapkit

Contenu : NameMap (io/tree/namemap.gd) : cartes de noms : encodages, collisions, corrections.
TOOLs : namemap_run, namemap_report. Commande : /namemap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (collisions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filechainkit (chaines de fichiers, volet 17), habillage par treecomparekit (comparaisons d'arbres, volet 5), panorama par treecomparekit (comparaisons d'arbres, volet 5)

### 1930. treedrillkit

Contenu : TreeDrill (io/tree/treedrill.gd) : drill d'arbres : familles, pannes, charges.
TOOLs : treedrill_sync, treedrill_report. Commande : /treedrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (comparaisons d'arbres, volet 5), verification par filechainkit (chaines de fichiers, volet 17), panorama par treecomparekit (comparaisons d'arbres, volet 5). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 194 (1931-1940) : reseau local v8 — synchronisation locale

### 1931. syncplankit

Contenu : SyncPlan (net/sync/syncplan.gd) : plans de synchronisation : paires, fenetres, quotas.
TOOLs : syncplan_plan, syncplan_report. Commande : /syncplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotation de sauvegardes, volet 2), relais par dataverifykit (verification de donnees, volet 11), panorama par dataverifykit (verification de donnees, volet 11)

### 1932. deltasendkit

Contenu : DeltaSend (net/sync/deltasend.gd) : envois de deltas : paquets, signatures, reprises.
TOOLs : deltasend_set, deltasend_report. Commande : /deltasend. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hashguardkit (gardes d'empreintes, volet 2), filet par backuprotakit (rotation de sauvegardes, volet 2), panorama par dataverifykit (verification de donnees, volet 11)

### 1933. conflictmapkit

Contenu : ConflictMap (net/sync/conflictmap.gd) : carte des conflits : versions, choix, traces.
TOOLs : conflictmap_run, conflictmap_report. Commande : /conflictmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conflits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (verification de donnees, volet 11), rapports par backuprotakit (rotation de sauvegardes, volet 2), panorama par dataverifykit (verification de donnees, volet 11)

### 1934. synccheckkit

Contenu : SyncCheck (net/sync/synccheck.gd) : controles de synchronisation : sommes, cles, rapports.
TOOLs : synccheck_sync, synccheck_report. Commande : /synccheck. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sommes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (verification de donnees, volet 11), appui par hashguardkit (gardes d'empreintes, volet 2), panorama par dataverifykit (verification de donnees, volet 11)

### 1935. syncpausekit

Contenu : SyncPause (net/sync/syncpause.gd) : pauses de synchronisation : raisons, durees, reprises.
TOOLs : syncpause_plan, syncpause_report. Commande : /syncpause. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pauses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotation de sauvegardes, volet 2), reperes par dataverifykit (verification de donnees, volet 11), panorama par dataverifykit (verification de donnees, volet 11)

### 1936. peersigkit

Contenu : PeerSig (net/sync/peersig.gd) : signatures de pairs : cles, rotations, revocations.
TOOLs : peersig_set, peersig_report. Commande : /peersig. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hashguardkit (gardes d'empreintes, volet 2), controle par backuprotakit (rotation de sauvegardes, volet 2), panorama par dataverifykit (verification de donnees, volet 11)

### 1937. syncmeterkit

Contenu : SyncMeter (net/sync/syncmeter.gd) : jauges de synchronisation : debits, retards, alertes.
TOOLs : syncmeter_run, syncmeter_report. Commande : /syncmeter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (debits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (verification de donnees, volet 11), habillage par hashguardkit (gardes d'empreintes, volet 2), panorama par dataverifykit (verification de donnees, volet 11)

### 1938. portsetkit

Contenu : PortSet (net/sync/portset.gd) : ensembles de ports : plages, conflits, politiques.
TOOLs : portset_sync, portset_report. Commande : /portset. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (plages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotation de sauvegardes, volet 2), verification par dataverifykit (verification de donnees, volet 11), panorama par dataverifykit (verification de donnees, volet 11)

### 1939. localmirkit

Contenu : LocalMir (net/sync/localmir.gd) : miroirs locaux : cibles, cycles, purges.
TOOLs : localmir_plan, localmir_report. Commande : /localmir. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (miroirs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hashguardkit (gardes d'empreintes, volet 2), relais par dataverifykit (verification de donnees, volet 11), panorama par dataverifykit (verification de donnees, volet 11)

### 1940. syncdrillkit

Contenu : SyncDrill (net/sync/syncdrill.gd) : drill de synchronisation : familles, pannes, charges.
TOOLs : syncdrill_set, syncdrill_report. Commande : /syncdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (verification de donnees, volet 11), filet par backuprotakit (rotation de sauvegardes, volet 2), panorama par dataverifykit (verification de donnees, volet 11). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 195 (1941-1950) : donnees v11 — qualite et nettoyage

### 1941. cleanrowkit

Contenu : CleanRow (data/quality/cleanrow.gd) : nettoyage de lignes : blancs, cassees, doublons.
TOOLs : cleanrow_run, cleanrow_report. Commande : /cleanrow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lignes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de normruleskit (regles de normalisation, volet 19), rapports par datadrillkit (drills de donnees, volet 16), panorama par normruleskit (regles de normalisation, volet 19)

### 1942. trimsetkit

Contenu : TrimSet (data/quality/trimset.gd) : ensembles de rognures : motifs, formulations, rapports.
TOOLs : trimset_sync, trimset_report. Commande : /trimset. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (motifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dedupefilekit (dedoublonnage de fichiers, volet 17), appui par normruleskit (regles de normalisation, volet 19), panorama par normruleskit (regles de normalisation, volet 19)

### 1943. unitnormkit

Contenu : UnitNorm (data/quality/unitnorm.gd) : normalisation d'unites : conversions, plafonds, rapports.
TOOLs : unitnorm_plan, unitnorm_report. Commande : /unitnorm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de normruleskit (regles de normalisation, volet 19), reperes par dedupefilekit (dedoublonnage de fichiers, volet 17), panorama par normruleskit (regles de normalisation, volet 19)

### 1944. datemaskkit

Contenu : DateMask (data/quality/datemask.gd) : masques de dates : formats, ambiguities, corrections.
TOOLs : datemask_set, datemask_report. Commande : /datemask. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dedupefilekit (dedoublonnage de fichiers, volet 17), controle par normruleskit (regles de normalisation, volet 19), panorama par normruleskit (regles de normalisation, volet 19)

### 1945. nullmaskkit

Contenu : NullMask (data/quality/nullmask.gd) : masques de nuls : sentinelless, imputations, rapports.
TOOLs : nullmask_run, nullmask_report. Commande : /nullmask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sentinelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de normruleskit (regles de normalisation, volet 19), habillage par datadrillkit (drills de donnees, volet 16), panorama par normruleskit (regles de normalisation, volet 19)

### 1946. dupemapkit

Contenu : DupeMap (data/quality/dupemap.gd) : cartes de doublons : cles candidates, scores, fusions.
TOOLs : dupemap_sync, dupemap_report. Commande : /dupemap. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (doublons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dedupefilekit (dedoublonnage de fichiers, volet 17), verification par normruleskit (regles de normalisation, volet 19), panorama par normruleskit (regles de normalisation, volet 19)

### 1947. refloopkit

Contenu : RefLoop (data/quality/refloop.gd) : boucles de references : cycles, ruptures, rapports.
TOOLs : refloop_plan, refloop_report. Commande : /refloop. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datadrillkit (drills de donnees, volet 16), relais par dedupefilekit (dedoublonnage de fichiers, volet 17), panorama par normruleskit (regles de normalisation, volet 19)

### 1948. qualscorekit

Contenu : QualScore (data/quality/qualscore.gd) : scores de qualite : grilles, seuils, tendances.
TOOLs : qualscore_set, qualscore_report. Commande : /qualscore. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de normruleskit (regles de normalisation, volet 19), filet par dedupefilekit (dedoublonnage de fichiers, volet 17), panorama par normruleskit (regles de normalisation, volet 19)

### 1949. qualreportkit

Contenu : QualReport (data/quality/qualreport.gd) : rapports de qualite : resumes, tableaux, parts.
TOOLs : qualreport_run, qualreport_report. Commande : /qualreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dedupefilekit (dedoublonnage de fichiers, volet 17), rapports par datadrillkit (drills de donnees, volet 16), panorama par normruleskit (regles de normalisation, volet 19)

### 1950. qualdrillkit

Contenu : QualDrill (data/quality/qualdrill.gd) : drill de qualite : familles, pannes, charges.
TOOLs : qualdrill_sync, qualdrill_report. Commande : /qualdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de normruleskit (regles de normalisation, volet 19), appui par dedupefilekit (dedoublonnage de fichiers, volet 17), panorama par normruleskit (regles de normalisation, volet 19). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 196 (1951-1960) : physique v7 — cordes, tissus et chaines

### 1951. ropephyskit

Contenu : RopePhys (physics/rope/ropephys.gd) : physique de cordes : noeuds, tensions, rapports.
TOOLs : ropephys_plan, ropephys_report. Commande : /ropephys. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (noeuds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de physique, volet 11), reperes par physbudgetkit (budgets de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1952. clothgridkit

Contenu : ClothGrid (physics/rope/clothgrid.gd) : grilles de tissu : mailles, contraintes, plages.
TOOLs : clothgrid_set, clothgrid_report. Commande : /clothgrid. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (mailles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physbudgetkit (budgets de physique, volet 11), controle par physstepkit (pas de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1953. pulleykit

Contenu : Pulley (physics/rope/pulley.gd) : poulies : renvois, charges, frottements.
TOOLs : pulley_run, pulley_report. Commande : /pulley. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (renvois factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de physique, volet 11), habillage par physbudgetkit (budgets de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1954. chainsimkit

Contenu : ChainSim (physics/rope/chainsim.gd) : simulation de chaines : maillons, ruptures, seuils.
TOOLs : chainsim_sync, chainsim_report. Commande : /chainsim. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (maillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debrisdrillkit (drills de debris, volet 18), verification par physstepkit (pas de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1955. pendulumkit

Contenu : Pendulum (physics/rope/pendulum.gd) : pendules : amplitudes, amortissements, periodes.
TOOLs : pendulum_plan, pendulum_report. Commande : /pendulum. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (amplitudes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physbudgetkit (budgets de physique, volet 11), relais par debrisdrillkit (drills de debris, volet 18), panorama par physstepkit (pas de physique, volet 11)

### 1956. springmeshkit

Contenu : SpringMesh (physics/rope/springmesh.gd) : maillages de ressorts : raideurs, mousses, plages.
TOOLs : springmesh_set, springmesh_report. Commande : /springmesh. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (raideurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de physique, volet 11), filet par physbudgetkit (budgets de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1957. ropetensionkit

Contenu : RopeTension (physics/rope/ropetension.gd) : tensions de cordes : jalons, alertes, rapports.
TOOLs : ropetension_run, ropetension_report. Commande : /ropetension. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jalons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physbudgetkit (budgets de physique, volet 11), rapports par physstepkit (pas de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1958. clothdebugkit

Contenu : ClothDebug (physics/rope/clothdebug.gd) : debogage de tissus : fuites, exceptions, sondes.
TOOLs : clothdebug_sync, clothdebug_report. Commande : /clothdebug. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sondes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debrisdrillkit (drills de debris, volet 18), appui par physbudgetkit (budgets de physique, volet 11), panorama par physstepkit (pas de physique, volet 11)

### 1959. clothbudgetkit

Contenu : ClothBudget (physics/rope/clothbudget.gd) : budget de tissus : couts, plafonds, arbitages.
TOOLs : clothbudget_plan, clothbudget_report. Commande : /clothbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de physique, volet 11), reperes par debrisdrillkit (drills de debris, volet 18), panorama par physstepkit (pas de physique, volet 11)

### 1960. ropedrillkit

Contenu : RopeDrill (physics/rope/ropedrill.gd) : drill de cordes : familles, pannes, charges.
TOOLs : ropedrill_set, ropedrill_report. Commande : /ropedrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physbudgetkit (budgets de physique, volet 11), controle par physstepkit (pas de physique, volet 11), panorama par physstepkit (pas de physique, volet 11). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 197 (1961-1970) : temps reel v3 — priorites de rendu

### 1961. framegatekit

Contenu : FrameGate (core/pacing/framegate.gd) : portes de frame : admissions, priorites, rapports.
TOOLs : framegate_run, framegate_report. Commande : /framegate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (admissions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps de frame, volet 9), habillage par thermalwatchkit (surveillance thermique, volet 3), panorama par frametimekit (temps de frame, volet 9)

### 1962. splitbudgetkit

Contenu : SplitBudget (core/pacing/splitbudget.gd) : repartitions de budget : quarts, ajustements, plafonds.
TOOLs : splitbudget_sync, splitbudget_report. Commande : /splitbudget. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (quarts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeserieskit (series temporelles, volet 8), verification par frametimekit (temps de frame, volet 9), panorama par frametimekit (temps de frame, volet 9)

### 1963. renderrankkit

Contenu : RenderRank (core/pacing/renderrank.gd) : rangs de rendu : files, queues, promotions.
TOOLs : renderrank_plan, renderrank_report. Commande : /renderrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de thermalwatchkit (surveillance thermique, volet 3), relais par frametimekit (temps de frame, volet 9), panorama par frametimekit (temps de frame, volet 9)

### 1964. framemeterkit

Contenu : FrameMeter (core/pacing/framemeter.gd) : jauges de frame : a pic, moyennes, alertes.
TOOLs : framemeter_set, framemeter_report. Commande : /framemeter. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (moyennes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps de frame, volet 9), filet par timeserieskit (series temporelles, volet 8), panorama par frametimekit (temps de frame, volet 9)

### 1965. sliceplankit

Contenu : SlicePlan (core/pacing/sliceplan.gd) : plans de tranches : quanta, reports, seuils.
TOOLs : sliceplan_run, sliceplan_report. Commande : /sliceplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quanta factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeserieskit (series temporelles, volet 8), rapports par thermalwatchkit (surveillance thermique, volet 3), panorama par frametimekit (temps de frame, volet 9)

### 1966. framelockkit

Contenu : FrameLock (core/pacing/framelock.gd) : verrous de frame : champ libre, attente, liberation.
TOOLs : framelock_sync, framelock_report. Commande : /framelock. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (verrous factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps de frame, volet 9), appui par timeserieskit (series temporelles, volet 8), panorama par frametimekit (temps de frame, volet 9)

### 1967. catchupplankit

Contenu : CatchUpPlan (core/pacing/catchupplan.gd) : plans de rattrapage : retards, caps, gains.
TOOLs : catchupplan_plan, catchupplan_report. Commande : /catchupplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (retards factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de thermalwatchkit (surveillance thermique, volet 3), reperes par frametimekit (temps de frame, volet 9), panorama par frametimekit (temps de frame, volet 9)

### 1968. framewatchkit

Contenu : FrameWatch (core/pacing/framewatch.gd) : surveillance de frames : piques, plafonds, alertes.
TOOLs : framewatch_set, framewatch_report. Commande : /framewatch. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (piques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeserieskit (series temporelles, volet 8), controle par frametimekit (temps de frame, volet 9), panorama par frametimekit (temps de frame, volet 9)

### 1969. ticksharekit

Contenu : TickShare (core/pacing/tickshare.gd) : parts de tick : repartitions, conflits, arbitrages.
TOOLs : tickshare_run, tickshare_report. Commande : /tickshare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (repartitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps de frame, volet 9), habillage par thermalwatchkit (surveillance thermique, volet 3), panorama par frametimekit (temps de frame, volet 9)

### 1970. framedrillkit

Contenu : FrameDrill (core/pacing/framedrill.gd) : drill de frames : familles, pannes, charges.
TOOLs : framedrill_sync, framedrill_report. Commande : /framedrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps de frame, volet 9), verification par timeserieskit (series temporelles, volet 8), panorama par frametimekit (temps de frame, volet 9). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 198 (1971-1980) : tests v13 — entretien des suites

### 1971. suiteagekit

Contenu : SuiteAge (tests/suite/suiteage.gd) : age des suites : dernieres vertes, allergies, rapports.
TOOLs : suiteage_plan, suiteage_report. Commande : /suiteage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (tests de fuzzing, volet 1), relais par nightlykit (etats nocturnes, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1972. suitelintkit

Contenu : SuiteLint (tests/suite/suitelint.gd) : lint des suites : doublons, orphelins, renommages.
TOOLs : suitelint_set, suitelint_report. Commande : /suitelint. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (renommages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de flaketrendkit (tendances de flocons, volet 10), filet par testfuzzkit (tests de fuzzing, volet 1), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1973. flakehuntkit

Contenu : FlakeHunt (tests/suite/flakehunt.gd) : chasse aux flocons : recidives, semaies, rapports.
TOOLs : flakehunt_run, flakehunt_report. Commande : /flakehunt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recidives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (tests de fuzzing, volet 1), rapports par nightlykit (etats nocturnes, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1974. slowcasekit

Contenu : SlowCase (tests/suite/slowcase.gd) : cas lents : profils, plafonds, decoupes.
TOOLs : slowcase_sync, slowcase_report. Commande : /slowcase. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nightlykit (etats nocturnes, volet 10), appui par flaketrendkit (tendances de flocons, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1975. suitemeterkit

Contenu : SuiteMeter (tests/suite/suitemeter.gd) : jauges de suites : dures, volumes, evolutions.
TOOLs : suitemeter_plan, suitemeter_report. Commande : /suitemeter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (durees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (tests de fuzzing, volet 1), reperes par nightlykit (etats nocturnes, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1976. randorderkit

Contenu : RandOrder (tests/suite/randorder.gd) : ordres aleatoires : semaies, invariants, rapports.
TOOLs : randorder_set, randorder_report. Commande : /randorder. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de flaketrendkit (tendances de flocons, volet 10), controle par testfuzzkit (tests de fuzzing, volet 1), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1977. suiteportkit

Contenu : SuitePort (tests/suite/suiteport.gd) : portage de suites : environnements, adaptations, rapports.
TOOLs : suiteport_run, suiteport_report. Commande : /suiteport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nightlykit (etats nocturnes, volet 10), habillage par flaketrendkit (tendances de flocons, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1978. dupetestkit

Contenu : DupeTest (tests/suite/dupetest.gd) : tests dupliques : recouvrements, fusions, epurations.
TOOLs : dupetest_sync, dupetest_report. Commande : /dupetest. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (recouvrements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (tests de fuzzing, volet 1), verification par nightlykit (etats nocturnes, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1979. suiteplankit

Contenu : SuitePlan (tests/suite/suiteplan.gd) : plans de suites : campagnes, rotations, rapports.
TOOLs : suiteplan_plan, suiteplan_report. Commande : /suiteplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (campagnes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de flaketrendkit (tendances de flocons, volet 10), relais par testfuzzkit (tests de fuzzing, volet 1), panorama par testfuzzkit (tests de fuzzing, volet 1)

### 1980. suitedrillkit

Contenu : SuiteDrill (tests/suite/suitedrill.gd) : drill de suites : familles, pannes, charges.
TOOLs : suitedrill_set, suitedrill_report. Commande : /suitedrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (tests de fuzzing, volet 1), filet par nightlykit (etats nocturnes, volet 10), panorama par testfuzzkit (tests de fuzzing, volet 1). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 199 (1981-1990) : securite v10 — journal chiffre et cles

### 1981. cryptlogkit

Contenu : CryptLog (sec/crypt/cryptlog.gd) : journal chiffre : pages, cles, rotations.
TOOLs : cryptlog_run, cryptlog_report. Commande : /cryptlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de privacykit (vie privee, volet 4), rapports par policycheckkit (verifications de regles, volet 10), panorama par privacykit (vie privee, volet 4)

### 1982. keyhousekit

Contenu : KeyHouse (sec/crypt/keyhouse.gd) : coffre de cles : depot, controles, rapports.
TOOLs : keyhouse_sync, keyhouse_report. Commande : /keyhouse. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (depots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policycheckkit (verifications de regles, volet 10), appui par privacykit (vie privee, volet 4), panorama par privacykit (vie privee, volet 4)

### 1983. saltvaultkit

Contenu : SaltVault (sec/crypt/saltvault.gd) : coffre de sels : semences, rotations, stockages.
TOOLs : saltvault_plan, saltvault_report. Commande : /saltvault. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de securewipekit (effacements securises, volet 4), reperes par privacykit (vie privee, volet 4), panorama par privacykit (vie privee, volet 4)

### 1984. keyrenewkit

Contenu : KeyRenew (sec/crypt/keyrenew.gd) : renouvellement de cles : echeances, bascules, revocations.
TOOLs : keyrenew_set, keyrenew_report. Commande : /keyrenew. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (echeances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de privacykit (vie privee, volet 4), controle par securewipekit (effacements securises, volet 4), panorama par privacykit (vie privee, volet 4)

### 1985. cryptplankit

Contenu : CryptPlan (sec/crypt/cryptplan.gd) : plans de chiffrement : algorithmes, portees, seuils.
TOOLs : cryptplan_run, cryptplan_report. Commande : /cryptplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policycheckkit (verifications de regles, volet 10), habillage par privacykit (vie privee, volet 4), panorama par privacykit (vie privee, volet 4)

### 1986. keytestkit

Contenu : KeyTest (sec/crypt/keytest.gd) : tests de cles : robustesses, rejeus, rapports.
TOOLs : keytest_sync, keytest_report. Commande : /keytest. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (robustesses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de privacykit (vie privee, volet 4), verification par policycheckkit (verifications de regles, volet 10), panorama par privacykit (vie privee, volet 4)

### 1987. cryptmeterkit

Contenu : CryptMeter (sec/crypt/cryptmeter.gd) : jauges de chiffrement : volumes, retards, alertes.
TOOLs : cryptmeter_plan, cryptmeter_report. Commande : /cryptmeter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (volumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de securewipekit (effacements securises, volet 4), relais par privacykit (vie privee, volet 4), panorama par privacykit (vie privee, volet 4)

### 1988. keycellkit

Contenu : KeyCell (sec/crypt/keycell.gd) : cellules de cles : isolements, permissions, audits.
TOOLs : keycell_set, keycell_report. Commande : /keycell. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (isolements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policycheckkit (verifications de regles, volet 10), filet par securewipekit (effacements securises, volet 4), panorama par privacykit (vie privee, volet 4)

### 1989. keyledgerkit

Contenu : KeyLedger (sec/crypt/keyledger.gd) : registre de cles : histoires, signatures, preuves.
TOOLs : keyledger_run, keyledger_report. Commande : /keyledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (signatures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de privacykit (vie privee, volet 4), rapports par policycheckkit (verifications de regles, volet 10), panorama par privacykit (vie privee, volet 4)

### 1990. cryptdrillkit

Contenu : CryptDrill (sec/crypt/cryptdrill.gd) : drill de chiffrement : familles, pannes, charges.
TOOLs : cryptdrill_sync, cryptdrill_report. Commande : /cryptdrill. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de securewipekit (effacements securises, volet 4), appui par privacykit (vie privee, volet 4), panorama par privacykit (vie privee, volet 4). Regles : au moins deux scenarios par famille, un scenario de panne (fichier verrouille), un scenario de volume (haute charge)

## Lot 200 (1991-2000) : gouvernance — bilan des 2000

### 1991. govtrendkit

Contenu : GovTrend (gov/bilan/govtrend.gd) : tendances de gouvernance : scores, evolutions, alertes.
TOOLs : govtrend_plan, govtrend_report. Commande : /govtrend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (evolutions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), reperes par debttrackerkit (suivi de dette, volet 3), panorama par govauditkit (audits de gouvernance, volet 8)

### 1992. auditrollkit

Contenu : AuditRoll (gov/bilan/auditroll.gd) : cycles d'audits : rotations, bilans, archives.
TOOLs : auditroll_set, auditroll_report. Commande : /auditroll. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de projectreportkit (rapports de projet, volet 4), controle par govauditkit (audits de gouvernance, volet 8), panorama par govauditkit (audits de gouvernance, volet 8)

### 1993. debtclampkit

Contenu : DebtClamp (gov/bilan/debtclamp.gd) : maitrise de dette : plafonds, plans, arbitrations.
TOOLs : debtclamp_run, debtclamp_report. Commande : /debtclamp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debttrackerkit (suivi de dette, volet 3), habillage par projectreportkit (rapports de projet, volet 4), panorama par govauditkit (audits de gouvernance, volet 8)

### 1994. roadcapkit

Contenu : RoadCap (gov/bilan/roadcap.gd) : caps de feuille de route : jalons, arbitrations, rapports.
TOOLs : roadcap_sync, roadcap_report. Commande : /roadcap. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (jalons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), verification par debttrackerkit (suivi de dette, volet 3), panorama par govauditkit (audits de gouvernance, volet 8)

### 1995. savoirmapkit

Contenu : SavoirMap (gov/bilan/savoirmap.gd) : carte du savoir : index, aiguillages, faiblesses.
TOOLs : savoirmap_plan, savoirmap_report. Commande : /savoirmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (index factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de projectreportkit (rapports de projet, volet 4), relais par govauditkit (audits de gouvernance, volet 8), panorama par govauditkit (audits de gouvernance, volet 8)

### 1996. relayplankit

Contenu : RelayPlan (gov/bilan/relayplan.gd) : plans de relais : rotations, suspensions, reprises.
TOOLs : relayplan_set, relayplan_report. Commande : /relayplan. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (rotations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debttrackerkit (suivi de dette, volet 3), filet par govauditkit (audits de gouvernance, volet 8), panorama par govauditkit (audits de gouvernance, volet 8)

### 1997. gateauditkit

Contenu : GateAudit (gov/bilan/gateaudit.gd) : audits de portes : resultats, exemptions, rappels.
TOOLs : gateaudit_run, gateaudit_report. Commande : /gateaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exemptions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), rapports par projectreportkit (rapports de projet, volet 4), panorama par govauditkit (audits de gouvernance, volet 8)

### 1998. tempokit

Contenu : TempoKit (gov/bilan/tempo.gd) : tempo de gouvernance : cadences, rotations, rappels.
TOOLs : tempo_sync, tempo_report. Commande : /tempo. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cadences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de projectreportkit (rapports de projet, volet 4), appui par debttrackerkit (suivi de dette, volet 3), panorama par govauditkit (audits de gouvernance, volet 8)

### 1999. pharekit

Contenu : Phare (gov/bilan/phare.gd) : bilan des 2000 : scores, releves, textes.
TOOLs : phare_plan, phare_report. Commande : /phare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (releves factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits de gouvernance, volet 8), reperes par debttrackerkit (suivi de dette, volet 3), panorama par govauditkit (audits de gouvernance, volet 8)

### 2000. audelakit

Contenu : Audela (gov/bilan/audela.gd) : cap vers l'apres-2000 : enseignements, perspectives, rapports.
TOOLs : audela_set, audela_report. Commande : /audela. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (perspectives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de projectreportkit (rapports de projet, volet 4), controle par govauditkit (audits de gouvernance, volet 8), panorama par govauditkit (audits de gouvernance, volet 8)