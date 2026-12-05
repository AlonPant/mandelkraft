# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 15 (1401 a 1500)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300) et volet 14 (1301 a 1400). Cinquieme volet post-millier : ces 100 monolithes (1401 a 1500, lots 141 a 150) poursuivent le programme apres-1400 confirme par Jules : editeur de code v3 (edition assistee), debogage v2 (inspection et rejeux), reseau local v5 (pont et services), interface v9 (themes et apparence), physique v3 (vehicules et mouvement), IA locale v14 (RAG local), securite v8 (hygiene des dependances), tutoriels integres et prise en main, analyse v3 (simplification du code) et gouvernance du bilan 1500. A construire UNIQUEMENT apres la completetion totale des volets 1 a 14, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1400 noms des volets 1 a 14 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.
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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 14 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, multiselectkit, gizmotoolkit, undosessionkit, juliaanimkit, raymarchkit, audiomixkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.



## Lot 141 (1401-1410) : editeur de code v3 — edition assistee

### 1401. bracketmatchkit

Contenu : BracketMatch (ai/core/bracket_match.gd) : appariement : paires d'accolades, portees, erreurs d'appariement, rapport.
TOOLs : bracketmatch_check, bracketmatch_report. Commande : /bracketmatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement des controles d'accolades du rituel de livraison par l'edition, portees par textfoldkit (volet 7), audit par stylelintkit (volet 7).

### 1402. codeoutlinekit

Contenu : CodeOutline (ai/tools/code_outline.gd) : plan de code : fonctions, classes, signaux, navigation, rapport.
TOOLs : codeoutline_build, codeoutline_report. Commande : /codeoutline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de codelenskit (lentilles, volet 3) par le plan, symboles par symboljumpkit (voisin), graphe par importgraphkit (volet 7).

### 1403. symboljumpkit

Contenu : SymbolJump (ai/tools/symbol_jump.gd) : saut aux symboles : declarations, usages, retour, historique, rapport.
TOOLs : symboljump_goto, symboljump_back. Commande : /symboljump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sauts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fastnavkit (navigation, volet 6) par les symboles, usages par apiusekit (volet 7), historique par recentlistkit (volet 14).

### 1404. renamevarkit

Contenu : RenameVar (ai/tools/rename_var.gd) : renommage sur : occurrences, portees, apercu des differences, annulation, rapport.
TOOLs : renamevar_run, renamevar_undo. Commande : /renamevar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (renommages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : apercu par difftextkit (volet 6), annulation par undosessionkit (volet 12), securite par freeauditkit (volet 11).

### 1405. codeformatkit

Contenu : CodeFormat (ai/tools/code_format.gd) : formatage : indentation, largeur, style declare, rapport d'ecarts.
TOOLs : codeformat_run, codeformat_report. Commande : /codeformat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de indentkit (indentation, volet 7) par le formatage complet, style par stylelintkit (volet 7), ecarts par riskmapkit (volet 11).

### 1406. multicursorkit

Contenu : MultiCursor (ai/core/multi_cursor.gd) : curseurs multiples : selections, editions synchronisees, plafonds, rapport.
TOOLs : multicursor_set, multicursor_report. Commande : /multicursor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (curseurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cursorkit (curseur, volet 7) par les curseurs multiples, plafonds bornes selon les conventions, tests par editdrillkit (voisin).

### 1407. fixsuggestkit

Contenu : FixSuggest (ai/tools/fix_suggest.gd) : corrections rapides : diagnostics, correctifs proposes, application confirmee, rapport.
TOOLs : fixsuggest_list, fixsuggest_apply. Commande : /fixsuggest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (correctifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de typelintkit (types, volet 7) par les correctifs, diagnostics par awaitscankit (volet 7) et stylelintkit (volet 7), journal par evlogkit.

### 1408. codegrepkit

Contenu : CodeGrep (ai/tools/code_grep.gd) : grep de code : motifs, portees, contexte, export, rapport.
TOOLs : codegrep_run, codegrep_export. Commande : /codegrep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (motifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (volet 14, hub) par le code, motifs par regexminikit, contexte par scopesearchkit (volet 14).

### 1409. guttermarkkit

Contenu : GutterMark (ai/tools/gutter_mark.gd) : marges de signets : marqueurs, erreurs, tests, couleurs, rapport.
TOOLs : guttermark_set, guttermark_report. Commande : /guttermark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (marqueurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de marginnotekit (notes, volet 8) par les signets techniques, couleurs par colormarkkit (volet 14), erreurs par errtracekit (voisin).

### 1410. editdrillkit

Contenu : EditDrill (ai/tools/edit_drill.gd) : drill d'edition : fichiers massifs, editions enchainees, pertes, rapport.
TOOLs : editdrill_run, editdrill_report. Commande : /editdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et searchdrillkit (volet 14), pertes par faultinjectkit, sauvegardes par autosavekit (volet 12).

## Lot 142 (1411-1420) : debogage v2 — inspection et rejeux

### 1411. breakpointkit

Contenu : Breakpoint (ai/core/breakpoint.gd) : points d'arret : conditions, compteurs, plafonds, rapport.
TOOLs : breakpoint_set, breakpoint_report. Commande : /breakpoint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arrets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debug et CrashShield (anti-crash) par l'inspection, conditions par triggerkit (volet 3), journal par evlogkit.

### 1412. watchvarkit

Contenu : WatchVar (ai/core/watch_var.gd) : espions : variables surveillees, historique de valeurs, seuils, rapport.
TOOLs : watchvar_add, watchvar_report. Commande : /watchvar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (espions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de breakpointkit (voisin) par les valeurs, historique par timeserieskit (volet 8), seuils par alertrulekit (volet 8).

### 1413. stepdebugkit

Contenu : StepDebug (ai/core/step_debug.gd) : pas a pas : avance, entrees, sorties, plafonds, rapport.
TOOLs : stepdebug_step, stepdebug_report. Commande : /stepdebug. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de breakpointkit (voisin) par le pas a pas, jamais d'attente active selon les conventions, traces par traceflowkit (volet 14).

### 1414. condbreakkit

Contenu : CondBreak (ai/core/cond_break.gd) : arrets conditionnels : expressions simples, quotas d'arrets, rapport.
TOOLs : condbreak_set, condbreak_report. Commande : /condbreak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conditions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de breakpointkit (voisin) par les conditions, expressions par jsonpathkit (volet 5), quotas par runquotakit (volet 6).

### 1415. stackwalkkit

Contenu : StackWalk (ai/tools/stack_walk.gd) : piles d'appels : profondeurs, cycles, points chauds, rapport.
TOOLs : stackwalk_walk, stackwalk_report. Commande : /stackwalk. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (piles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hotspotkit (volet 13, cout) par la structure, cycles par importgraphkit (volet 7), profondeurs par nestdepthkit (voisin).

### 1416. heapdumpkit

Contenu : HeapDump (ai/tools/heap_dump.gd) : instantanes de tas : objets, references, croissances, rapport.
TOOLs : heapdump_take, heapdump_diff. Commande : /heapdump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instantanes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gdmemauditkit (audit memoire, volet 11) par les instantanes, croissances par leakchasekit (volet 9), comparaisons par snapshotdiffkit (volet 14).

### 1417. errtracekit

Contenu : ErrTrace (ai/tools/err_trace.gd) : traces d'erreurs : origines, propagations, regroupements, rapport.
TOOLs : errtrace_trace, errtrace_report. Commande : /errtrace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journal) par les origines, regroupements par eventcorrelkit (volet 14), propagations par importgraphkit (volet 7).

### 1418. dbgrecordkit

Contenu : DbgRecord (ai/tools/dbg_record.gd) : enregistrement de session : evenements, rejeux locaux, plafonds, rapport.
TOOLs : dbgrecord_start, dbgrecord_replay. Commande : /dbgrecord. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (enregistrements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de actionreplaykit (rejeux, volet 12) par le debogage, evenements par evlogkit, plafonds par userquotakit (volet 12).

### 1419. dbgreportkit

Contenu : DbgReport (ai/tools/dbg_report.gd) : rapports de debogage : sessions, causes, correctifs, rapport.
TOOLs : dbgreport_build, dbgreport_report. Commande : /dbgreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diagbundlekit (diagnostics, volet 11) par le debogage, causes par incidentkit (volet 9), correctifs par patchserieskit (volet 4).

### 1420. dbgdrillkit

Contenu : DbgDrill (ai/tools/dbg_drill.gd) : drill de debogage : pannes injectees, detection, temps, rapport.
TOOLs : dbgdrill_run, dbgdrill_report. Commande : /dbgdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pannes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et obsdrillkit (volet 14), pannes par faultinjectkit, temps par measurekit (volet 6).

## Lot 143 (1421-1430) : reseau local v5 — pont et services

### 1421. serviceregkit

Contenu : ServiceReg (ai/tools/service_reg.gd) : registre de services : pont 8765, Ollama 11434, llama.cpp 8079, etats, rapport.
TOOLs : servicereg_list, servicereg_report. Commande : /servicereg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bridgehealthkit (sante du pont, volet 3) par le registre, sante par endpointhealthkit (volet 5), journal par evlogkit.

### 1422. pingmeshkit

Contenu : PingMesh (ai/tools/ping_mesh.gd) : maillage de pings : sondes, latences, pertes, rapport.
TOOLs : pingmesh_run, pingmesh_report. Commande : /pingmesh. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netdiagkit (diagnostic, volet 5) par le maillage, latences par latencysimkit (volet 5), mesures par profmarkkit (volet 13).

### 1423. bandwatchkit

Contenu : BandWatch (ai/tools/band_watch.gd) : bande passante locale : volumes, pointes, plafonds, rapport.
TOOLs : bandwatch_watch, bandwatch_report. Commande : /bandwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (volumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de payloadcompactkit (compactage, volet 5) par la mesure, pointes sur le principe d'allocspikekit (volet 11), plafonds par userquotakit (volet 12).

### 1424. socketleakkit

Contenu : SocketLeak (ai/tools/socket_leak.gd) : fuites de sockets : descripteurs ouverts, croissances, rapport.
TOOLs : socketleak_scan, socketleak_report. Commande : /socketleak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fuites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de leakchasekit (fuites, volet 9) par les sockets, descripteurs par fshealthkit (volet 5), croissances par trendkit (volet 8).

### 1425. reconnectkit

Contenu : Reconnect (ai/core/reconnect.gd) : reconnexions : politiques, attentes progressives, plafonds, rapport.
TOOLs : reconnect_set, reconnect_report. Commande : /reconnect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reconnexions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de failoverkit (bascules, volet 7) par la reconnexion, attentes par timeoutlibkit (volet 5), plafonds par retrycapkit (volet 10).

### 1426. msgframingkit

Contenu : MsgFraming (ai/core/msg_framing.gd) : trames de messages : delimiteurs, tailles, integrite, rapport.
TOOLs : msgframing_set, msgframing_check. Commande : /msgframing. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (trames factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de payloadcompactkit (volet 5) par le cadrage, integrite par hashguardkit (volet 11), tailles par packverkit (volet 11).

### 1427. serdeskit

Contenu : SerDes (ai/tools/serdes.gd) : serialisation : formats declares, allers-retours, erreurs, rapport.
TOOLs : serdes_roundtrip, serdes_report. Commande : /serdes. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (allers-retours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de binformatkit (binaire, volet 4) par les allers-retours, tests par roundtripkit (volet 8), formats par formatdetectkit (volet 14).

### 1428. backoffnetkit

Contenu : BackoffNet (ai/core/backoff_net.gd) : attentes reseau : reessais, paliers, plafonds, rapport.
TOOLs : backoffnet_set, backoffnet_report. Commande : /backoffnet. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paliers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retrycapkit (plafonds, volet 10) par les paliers, jamais d'attente active selon les conventions, journal par evlogkit.

### 1429. loopbackkit

Contenu : Loopback (ai/tools/loopback.gd) : boucle locale : tests sans reseau, services factices, rapport.
TOOLs : loopback_run, loopback_report. Commande : /loopback. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (boucles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netmockkit (mocks reseau, volet 3) par la boucle locale, mocks par netmockkit, tests par testkit (volet 11).

### 1430. netsimkit

Contenu : NetSim (ai/tools/net_sim.gd) : simulation reseau : latences, pertes, coupures, rapport.
TOOLs : netsim_run, netsim_report. Commande : /netsim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (simulations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de latencysimkit (latences, volet 5) par les coupures, pertes par faultinjectkit, drills par netdrillkit (volet 7).

## Lot 144 (1431-1440) : interface v9 — themes et apparence

### 1431. darkmodekit

Contenu : DarkMode (ai/tools/dark_mode.gd) : mode sombre : palettes, contrastes verifies, bascule, rapport.
TOOLs : darkmode_set, darkmode_report. Commande : /darkmode. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (themes) par le sombre, contrastes par contrastkit (volet 6), palettes par colorscalekit (volet 5).

### 1432. iconpackkit

Contenu : IconPack (ai/tools/icon_pack.gd) : packs d'icones : inventaire, tailles, coherence, rapport.
TOOLs : iconpack_audit, iconpack_report. Commande : /iconpack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (themes) par les icones, coherence par standardskit (volet 8), assets par atlaspackkit (volet 3).

### 1433. accentcolorkit

Contenu : AccentColor (ai/tools/accent_color.gd) : couleur d'accent : choix locaux, derivees, accessibilite, rapport.
TOOLs : accentcolor_set, accentcolor_report. Commande : /accentcolor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (couleurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de colorscalekit (echelles, volet 5) par l'accent, derivees par colorscalekit, accessibilite par colblindkit (volet 9).

### 1434. thememixkit

Contenu : ThemeMix (ai/tools/theme_mix.gd) : melange de themes : variables partagees, priorites, conflits, rapport.
TOOLs : thememix_set, thememix_report. Commande : /thememix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (melanges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hudthemekit (HUD, volet 12) par le melange, conflits sur le principe de plugconflictkit (volet 13), priorites par prioqueuekit.

### 1435. themeswapkit

Contenu : ThemeSwap (ai/tools/theme_swap.gd) : changement de theme a chaud : transitions, etats, plafonds, rapport.
TOOLs : themeswap_run, themeswap_report. Commande : /themeswap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bascules factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (themes) par la bascule, transitions par animuikit (voisin), etats par sessionkit (volet 12).

### 1436. spacingkit

Contenu : Spacing (ai/tools/spacing.gd) : espacements : echelle d'espacement, marges, coherence, rapport.
TOOLs : spacing_set, spacing_report. Commande : /spacing. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de densitykit (densite, volet 10) par les espacements, mise en page par panelayoutkit (volet 12), coherence par standardskit (volet 8).

### 1437. animuikit

Contenu : AnimUi (ai/tools/anim_ui.gd) : animations d'interface : durees, courbes, budgets, rapport.
TOOLs : animui_set, animui_report. Commande : /animui. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (animations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (themes) par le mouvement, budgets par nodebudgetkit, preferences par motionprefkit (voisin).

### 1438. motionprefkit

Contenu : MotionPref (ai/core/motion_pref.gd) : preference de mouvement : reduction, desactivation, exceptions, rapport.
TOOLs : motionpref_set, motionpref_report. Commande : /motionpref. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (preferences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de motionlesskit (sans mouvement, volet 9) par les preferences, animations par animuikit (voisin), profils par a11yprofilekit (volet 13).

### 1439. fontpairkit

Contenu : FontPair (ai/tools/font_pair.gd) : paires de polices : titres et textes, lisibilite, poids, rapport.
TOOLs : fontpair_set, fontpair_report. Commande : /fontpair. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dysfontkit (lisibilite, volet 9) par les paires, tailles par fontscalekit (volet 6), poids par fontsubsetkit (volet 13).

### 1440. styledrillkit

Contenu : StyleDrill (ai/tools/style_drill.gd) : drill de style : themes massifs, incoherences detectees, rapport.
TOOLs : styledrill_run, styledrill_report. Commande : /styledrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et tpldrillkit (volet 13), incoherences par standardskit (volet 8), ecarts par riskmapkit (volet 11).

## Lot 145 (1441-1450) : physique v3 — vehicules et mouvement

### 1441. vehicledrivekit

Contenu : VehicleDrive (ai/core/vehicle_drive.gd) : conduite : moteurs declares, directions, freinages, rapport.
TOOLs : vehicledrive_set, vehicledrive_report. Commande : /vehicledrive. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vehicules factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physcraftkit (pilotage, volet 12) par les vehicules, mouvement dans _physics_process selon le cahier des charges, budgets par physbudgetkit (volet 11).

### 1442. wheelphyskit

Contenu : WheelPhys (ai/core/wheel_phys.gd) : roues : adhesions, glisses, suspensions, rapport.
TOOLs : wheelphys_set, wheelphys_report. Commande : /wheelphys. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (roues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de vehicledrivekit (voisin, conduite) par les roues, corps par rigidauditkit (volet 11), mesures par frametimekit (volet 9).

### 1443. hoverphyskit

Contenu : HoverPhys (ai/core/hover_phys.gd) : sustentation : coussins, altitudes, stabilites, rapport.
TOOLs : hoverphys_set, hoverphys_report. Commande : /hoverphys. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sustentations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravfieldkit (champs, volet 11) par la sustentation, pas de simulation par physstepkit (volet 11), budgets par physbudgetkit (volet 11).

### 1444. ropechainkit

Contenu : RopeChain (ai/core/rope_chain.gd) : cordes et chaines : maillons, tensions, ruptures, plafonds, rapport.
TOOLs : ropechain_set, ropechain_report. Commande : /ropechain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cordes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jointlimitkit (voisin, articulations) par les cordes, corps par physstepkit (volet 11), plafonds par nodebudgetkit.

### 1445. jointlimitkit

Contenu : JointLimit (ai/core/joint_limit.gd) : articulations : limites, couples, ruptures, rapport.
TOOLs : jointlimit_set, jointlimit_report. Commande : /jointlimit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (articulations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rigidauditkit (corps, volet 11) par les articulations, budgets par physbudgetkit (volet 11), rejeux par physreplaykit (volet 11).

### 1446. buoyphyskit

Contenu : BuoyPhys (ai/core/buoy_phys.gd) : flottabilite : volumes, densites, flots, rapport.
TOOLs : buoyphys_set, buoyphys_report. Commande : /buoyphys. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (flottabilites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de waterflowkit (eau, volet 14) par la flottabilite, corps par physstepkit (volet 11), budgets par physbudgetkit (volet 11).

### 1447. ragdollkit

Contenu : Ragdoll (ai/core/ragdoll.gd) : corps souples : articulations, plafonds, replis, rapport.
TOOLs : ragdoll_set, ragdoll_report. Commande : /ragdoll. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jointlimitkit (voisin) par les corps souples, plafonds par nodebudgetkit, replis par degradelibkit (volet 5).

### 1448. impactfxkit

Contenu : ImpactFx (ai/tools/impact_fx.gd) : effets d'impact : seuils, sons, particules, budgets, rapport.
TOOLs : impactfx_set, impactfx_report. Commande : /impactfx. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (impacts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de collideauditkit (collisions, volet 11) par les effets, sons par uisoundkit (volet 10), particules par smokesimkit (volet 14).

### 1449. speedlimitkit

Contenu : SpeedLimit (ai/core/speed_limit.gd) : limites de vitesse : plafonds par zone, alertes, rapport.
TOOLs : speedlimit_set, speedlimit_report. Commande : /speedlimit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de draginertkit (inertie, volet 11) par les plafonds, zones par gravzonekit (volet 11), alertes par alertrulekit (volet 8).

### 1450. vehicledrillkit

Contenu : VehicleDrill (ai/tools/vehicle_drill.gd) : drill vehicules : circuits, charges, chutes de FPS, rapport.
TOOLs : vehicledrill_run, vehicledrill_report. Commande : /vehicledrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (circuits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physreplaykit (rejeux, volet 11) par les circuits, drills sur le principe de gravdrillkit (volet 13), budgets par physbudgetkit (volet 11).

## Lot 146 (1451-1460) : IA locale v14 — RAG local

### 1451. chunkerkit

Contenu : Chunker (ai/tools/chunker.gd) : decoupage : segments de documents, tailles, chevauchements, rapport.
TOOLs : chunker_run, chunker_report. Commande : /chunker. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (segments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ftindexkit (index, volet 3) par les segments, plafonds par ctxbudgetkit (volet 7), tailles par ctxcarverkit (volet 12).

### 1452. embedstorekit

Contenu : EmbedStore (ai/tools/embed_store.gd) : magasin d'embeddings : vecteurs locaux, metadonnees, plafonds, rapport.
TOOLs : embedstore_add, embedstore_report. Commande : /embedstore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (magasins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de embedcachekit (cache, volet 4) par le magasin, stockage par coldstorekit (volet 4), plafonds par userquotakit (volet 12).

### 1453. retrievalkit

Contenu : Retrieval (ai/core/retrieval.gd) : recuperation : requetes, voisins les plus proches, plafonds, rapport.
TOOLs : retrieval_query, retrieval_report. Commande : /retrieval. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recuperations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de embedstorekit (voisin, magasin) par la recuperation, classement par rankfusekit (volet 3), budgets par inferbudgetkit (volet 12).

### 1454. rerankkit

Contenu : Rerank (ai/core/rerank.gd) : reclassement : candidats, scores, plafonds, rapport.
TOOLs : rerank_run, rerank_report. Commande : /rerank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reclassements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rankfusekit (fusion, volet 3) par le reclassement, scores par scorecardkit (volet 9), budgets par inferbudgetkit (volet 12).

### 1455. citetrackkit

Contenu : CiteTrack (ai/core/cite_track.gd) : citations : sources des reponses, verifications, rapport.
TOOLs : citetrack_track, citetrack_report. Commande : /citetrack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (citations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quotegroundkit (citations, volet 6) par le suivi, sources par lineagekit (volet 5), verifications par inventguardkit (volet 6).

### 1456. docfeedkit

Contenu : DocFeed (ai/tools/doc_feed.gd) : alimentation documentaire : dossiers surveilles, mises a jour d'index, rapport.
TOOLs : docfeed_watch, docfeed_report. Commande : /docfeed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (flux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dirwatchkit (surveillance, volet 7) par les documents, index par ftindexkit (volet 3), plafonds par runquotakit (volet 6).

### 1457. hybridrankkit

Contenu : HybridRank (ai/tools/hybrid_rank.gd) : classement hybride : mots-cles et vecteurs, fusions, poids, rapport.
TOOLs : hybridrank_run, hybridrank_report. Commande : /hybridrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rankfusekit (fusion, volet 3) par l'hybride, poids par indexmergekit (volet 14), validation par searchperfkit (volet 14).

### 1458. corpuscuratekit

Contenu : CorpusCurate (ai/tools/corpus_curate.gd) : curation de corpus : doublons, perimes, qualite, rapport.
TOOLs : corpuscurate_run, corpuscurate_report. Commande : /corpuscurate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataqualkit (qualite, volet 10) par le corpus, doublons par filededupkit (volet 7), perimes sur le principe de stalecachekit (volet 14).

### 1459. ragreportkit

Contenu : RagReport (ai/tools/rag_report.gd) : rapports de recuperation : couvertures, sources, latences, rapport.
TOOLs : ragreport_build, ragreport_report. Commande : /ragreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retrievalkit (voisin) par le reporting, latences par profmarkkit (volet 13), couvertures par covergapkit (volet 10).

### 1460. ragdrillkit

Contenu : RagDrill (ai/tools/rag_drill.gd) : drill de recuperation : corpus massifs, requetes tordues, qualite, rapport.
TOOLs : ragdrill_run, ragdrill_report. Commande : /ragdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de searchdrillkit (volet 14) et llmdrillkit (volet 14), corpus par fixturekit (volet 3), qualite par selfgradekit (volet 14).

## Lot 147 (1461-1470) : securite v8 — hygiene des dependances

### 1461. depauditkit

Contenu : DepAudit (ai/tools/dep_audit.gd) : audit des dependances : inventaire, versions, licences, rapport.
TOOLs : depaudit_run, depaudit_report. Commande : /depaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de depgraphkit (graphe, volet 10) par l'audit, licences par licauditkit (volet 12), versions par versionlockkit (volet 11).

### 1462. vulnlintkit

Contenu : VulnLint (ai/tools/vuln_lint.gd) : motifs a risque : schemas connus localement, occurrences, rapport.
TOOLs : vulnlint_run, vulnlint_report. Commande : /vulnlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (motifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputsanikit (assainissement, volet 4) par les motifs, occurrences par codegrepkit (voisin), regles par policycheckkit (volet 10).

### 1463. pindepkit

Contenu : PinDep (ai/tools/pin_dep.gd) : epinglage de dependances : versions fixes, derives, rapport.
TOOLs : pindep_set, pindep_report. Commande : /pindep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (epinglages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de versionlockkit (verrou, volet 11) par les dependances, derives par driftwatchkit (volet 9), matrices par compatmatrixkit (volet 11).

### 1464. sbomkit

Contenu : Sbom (ai/tools/sbom.gd) : nomenclature : inventaire exporte, empreintes, provenance, rapport.
TOOLs : sbom_build, sbom_report. Commande : /sbom. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (nomenclatures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de depauditkit (voisin, audit) par la nomenclature, empreintes par hashguardkit (volet 11), provenance par provenancekit (volet 5).

### 1465. depdiffkit

Contenu : DepDiff (ai/tools/dep_diff.gd) : differences de dependances : ajouts, retraits, montees de version, rapport.
TOOLs : depdiff_run, depdiff_report. Commande : /depdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (differences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de depgraphkit (graphe, volet 10) par les differences, comparaisons par treecomparekit (volet 5), risques par depriskkit (voisin).

### 1466. vendorlockkit

Contenu : VendorLock (ai/tools/vendor_lock.gd) : vendorisation : copies locales declarees, mises a jour maitrisees, rapport.
TOOLs : vendorlock_set, vendorlock_report. Commande : /vendorlock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (copies factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pindepkit (voisin, epinglage) par les copies, integrite par hashguardkit (volet 11), docs par depdocskit (voisin).

### 1467. depriskkit

Contenu : DepRisk (ai/tools/dep_risk.gd) : risques de dependances : scores, abandon, taille, rapport.
TOOLs : deprisk_score, deprisk_report. Commande : /deprisk. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de riskmapkit (cartes, volet 11) par les dependances, scores par trustscorekit (volet 5), suivi par timeserieskit (volet 8).

### 1468. supplycheckkit

Contenu : SupplyCheck (ai/tools/supply_check.gd) : chaine d'approvisionnement : origines, signatures, garde, rapport.
TOOLs : supplycheck_run, supplycheck_report. Commande : /supplycheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de provenancekit (provenance, volet 5) par la chaine, signatures par hashchainkit (volet 9), garde par policycheckkit (volet 10).

### 1469. depdocskit

Contenu : DepDocs (ai/tools/dep_docs.gd) : docs des dependances : fiches, usages, limites, rapport.
TOOLs : depdocs_build, depdocs_report. Commande : /depdocs. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fiches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (docs, volet 10) par les dependances, usages par usageexamplekit (volet 11), fiches sur le principe de modelcardkit (volet 11).

### 1470. depdrillkit

Contenu : DepDrill (ai/tools/dep_drill.gd) : drill dependances : montees de version simulees, ruptures, retours arriere, rapport.
TOOLs : depdrill_run, depdrill_report. Commande : /depdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (montees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et recoverydrillkit (volet 14), ruptures par faultinjectkit, retours par migrrollbackkit (volet 11).

## Lot 148 (1471-1480) : tutoriels integres et prise en main

### 1471. tutostepkit

Contenu : TutoStep (ai/tools/tuto_step.gd) : etapes de tutoriel : sequences, validations, reprises, rapport.
TOOLs : tutostep_set, tutostep_report. Commande : /tutostep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de firststepskit (premiers pas, volet 7) par les etapes, validations par criteriakit (volet 7), reprises par resumepointkit (volet 6).

### 1472. coachmarkkit

Contenu : CoachMark (ai/tools/coach_mark.gd) : reperes pedagogiques : surbrillances, bulles, frequences, plafonds, rapport.
TOOLs : coachmark_set, coachmark_report. Commande : /coachmark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reperes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tourpointkit (points de visite, volet 8) par les reperes, bulles par hintbubblekit (voisin), plafonds par hintbudgetkit (voisin).

### 1473. guidedtourkit

Contenu : GuidedTour (ai/tools/guided_tour.gd) : visites guidees : parcours, pauses, sorties, rapport.
TOOLs : guidedtour_run, guidedtour_report. Commande : /guidedtour. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (visites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de walkthroughkit (parcours, volet 7) par les visites, pauses par autopausekit (volet 13), etapes par tutostepkit (voisin).

### 1474. hintbubblekit

Contenu : HintBubble (ai/tools/hint_bubble.gd) : bulles d'aide : declenchements, durees, plafonds, rapport.
TOOLs : hintbubble_set, hintbubble_report. Commande : /hintbubble. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bulles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tiptextkit (info-bulles, volet 8) par les bulles, declenchements par triggerkit (volet 3), plafonds par hintbudgetkit (voisin).

### 1475. learnpathkit

Contenu : LearnPath (ai/tools/learn_path.gd) : parcours d'apprentissage : progressions, jalons, niveaux, rapport.
TOOLs : learnpath_set, learnpath_report. Commande : /learnpath. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de skilltreekit (arbre de competences, volet 3) par les parcours, jalons par waypointkit (volet 6), progressions par progresskit (volet 8).

### 1476. tutoreckit

Contenu : TutoRec (ai/tools/tuto_rec.gd) : enregistrement de tutoriels : actions captees, scripts de rejeu, rapport.
TOOLs : tutorec_start, tutorec_export. Commande : /tutorec. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (enregistrements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de actionreplaykit (rejeux, volet 12) par la capture, actions par inputloopkit (volet 11), rejeux par actionreplaykit (volet 12).

### 1477. tutoplaykit

Contenu : TutoPlay (ai/tools/tuto_play.gd) : lecture de tutoriels : vitesses, pauses, verifications, rapport.
TOOLs : tutoplay_run, tutoplay_report. Commande : /tutoplay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lectures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tutoreckit (voisin, enregistrement) par la lecture, verifications par criteriakit (volet 7), vitesses sur le principe de timeslicekit (volet 6).

### 1478. hintbudgetkit

Contenu : HintBudget (ai/core/hint_budget.gd) : budget d'aides : quotas par session, silences, rapport.
TOOLs : hintbudget_set, hintbudget_report. Commande : /hintbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de runquotakit (quotas, volet 6) par les aides, silences par agentquietkit (volet 5), suivi par counterregkit (volet 14).

### 1479. firstdaykit

Contenu : FirstDay (ai/tools/first_day.gd) : premier jour : parcours de bienvenue, objectifs du jour, rapport.
TOOLs : firstday_run, firstday_report. Commande : /firstday. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de firstlaunchkit (premier lancement, volet 11) par le premier jour, objectifs par goalstackkit (volet 3), accueil par onboardingkit (volet 9).

### 1480. tutodrillkit

Contenu : TutoDrill (ai/tools/tuto_drill.gd) : drill tutoriels : parcours massifs, blocages detectes, rapport.
TOOLs : tutodrill_run, tutodrill_report. Commande : /tutodrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit (volet 11) et a11ydrillkit (volet 13), blocages par stallwatchkit (volet 6), rapports par nightreportkit (volet 12).

## Lot 149 (1481-1490) : analyse v3 — simplification du code

### 1481. simplifykit

Contenu : Simplify (ai/tools/simplify.gd) : simplification : complexites, propositions, gains estimes, rapport.
TOOLs : simplify_run, simplify_report. Commande : /simplify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (propositions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cyclokit (complexite, volet 7) par les propositions, gains par hotspotkit (volet 13), plans par refactplankit (voisin).

### 1482. nestdepthkit

Contenu : NestDepth (ai/tools/nest_depth.gd) : imbrication de code : profondeurs, extractions proposees, rapport.
TOOLs : nestdepth_scan, nestdepth_report. Commande : /nestdepth. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profondeurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cyclokit (volet 7) par la profondeur, extractions par refsmakit (volet 11), fichiers sur le principe de deepnestkit (volet 14).

### 1483. longfunckit

Contenu : LongFunc (ai/tools/long_func.gd) : fonctions longues : seuils, decoupages proposes, rapport.
TOOLs : longfunc_scan, longfunc_report. Commande : /longfunc. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de funcsizekit (tailles, volet 7) par les seuils, decoupages par refsmakit (volet 11), suivi par debttrackerkit (volet 11).

### 1484. paramcountkit

Contenu : ParamCount (ai/tools/param_count.gd) : listes de parametres : longueurs, regroupements proposes, rapport.
TOOLs : paramcount_scan, paramcount_report. Commande : /paramcount. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de funcsizekit (volet 7) par les parametres, regroupements par refsmakit (volet 11), ecarts par riskmapkit (volet 11).

### 1485. logicdupkit

Contenu : LogicDup (ai/tools/logic_dup.gd) : logique dupliquee : motifs, facteurs, mutualisations proposees, rapport.
TOOLs : logicdup_scan, logicdup_report. Commande : /logicdup. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (motifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dupcodekit (code duplique, volet 5) par la logique, motifs sur le principe d'eventcorrelkit (volet 14), mutualisations par refsmakit (volet 11).

### 1486. deadbranchkit

Contenu : DeadBranch (ai/tools/dead_branch.gd) : branches mortes : conditions, inatteignables, suppressions proposees, rapport.
TOOLs : deadbranch_scan, deadbranch_report. Commande : /deadbranch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (branches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de deadcodekit (code mort, volet 7) par les branches, conditions sur le principe de rangecheckkit (volet 10), journal par evlogkit.

### 1487. todoburnkit

Contenu : TodoBurn (ai/tools/todo_burn.gd) : consommation des TODO : inventaire, ages, tendances, rapport.
TOOLs : todoburn_scan, todoburn_report. Commande : /todoburn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de todoscankit (inventaire, volet 7) par les tendances, ages par fileagekit (volet 14), tendances par trendkit (volet 8).

### 1488. complexmapkit

Contenu : ComplexMap (ai/tools/complex_map.gd) : carte de complexite : modules, points chauds, evolutions, rapport.
TOOLs : complexmap_build, complexmap_report. Commande : /complexmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de importgraphkit (graphe, volet 7) par la complexite, points chauds par hotspotkit (volet 13), evolutions par timeserieskit (volet 8).

### 1489. refactplankit

Contenu : RefactPlan (ai/tools/refact_plan.gd) : plans de refactoring : chantiers, ordres, plafonds, rapport.
TOOLs : refactplan_set, refactplan_report. Commande : /refactplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chantiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de refsmakit (referentiels, volet 11) par les chantiers, ordres par depsortkit (volet 6), plafonds par wipguardkit (volet 6).

### 1490. simpldrillkit

Contenu : SimplDrill (ai/tools/simpl_drill.gd) : drill de simplification : avant et apres, mesures, non-regressions, rapport.
TOOLs : simpldrill_run, simpldrill_report. Commande : /simpldrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de refactplankit (voisin, chantiers) par les mesures, non-regressions par regresssuitekit (volet 10), mesures par measurekit (volet 6).

## Lot 150 (1491-1500) : gouvernance — bilan 1500 et releves

### 1491. govcalkit

Contenu : GovCal (ai/tools/gov_cal.gd) : calendrier de gouvernance : revues, audits, echeances, rapport.
TOOLs : govcal_set, govcal_report. Commande : /govcal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (calendriers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reviewcadencekit (cadences, volet 7) par le calendrier, echeances par cronkit (volet 3), rapports par kpireportkit (volet 6).

### 1492. policyrevkit

Contenu : PolicyRev (ai/tools/policy_rev.gd) : revision des politiques : politiques perimees, revisions, votes locaux, rapport.
TOOLs : policyrev_review, policyrev_report. Commande : /policyrev. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (revisions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policycheckkit (controles, volet 10) par les revisions, votes par votequorumkit (volet 7), historique par decisionlogkit (volet 7).

### 1493. riskboardkit

Contenu : RiskBoard (ai/tools/risk_board.gd) : tableau des risques : registre, severites, suivis, rapport.
TOOLs : riskboard_set, riskboard_report. Commande : /riskboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de riskregkit (registre, volet 7) par le tableau, severites par riskmapkit (volet 11), suivis par timeserieskit (volet 8).

### 1494. lotauditkit

Contenu : LotAudit (ai/tools/lot_audit.gd) : audit des lots : avancement, dettes, ecarts, rapport.
TOOLs : lotaudit_run, lotaudit_report. Commande : /lotaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lottrackerkit (suivi, volet 8) par l'audit, dettes par debttrackerkit (volet 11), ecarts par focusauditkit (volet 14).

### 1495. voletplankit

Contenu : VoletPlan (ai/tools/volet_plan.gd) : plan des volets suivants : themes candidats, arbitrages, rapport.
TOOLs : voletplan_draft, voletplan_report. Commande : /voletplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de openroadkit (route ouverte, volet 14) par les volets, candidats par feedbacklogkit (volet 7), arbitrages par councilkit (volet 14).

### 1496. archivelongkit

Contenu : ArchiveLong (ai/tools/archive_long.gd) : archives longues : cycles d'archivage, supports, releves, rapport.
TOOLs : archivelong_plan, archivelong_report. Commande : /archivelong. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de archeokit (archeologie, volet 4) par les cycles, supports par mediarotakit (volet 14), releves par backupplankit (volet 14).

### 1497. memolearnkit

Contenu : MemoLearn (ai/tools/memo_learn.gd) : memoire des lecons : lecons consignees, relectures, reutilisations, rapport.
TOOLs : memolearn_add, memolearn_report. Commande : /memolearn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lecons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lessonsbankkit (banque, volet 9) par les relectures, reutilisations par learningkit, cadences par reviewcadencekit (volet 7).

### 1498. trustrenewkit

Contenu : TrustRenew (ai/tools/trust_renew.gd) : renouvellement de la confiance : preuves recentes, perimes, rapports.
TOOLs : trustrenew_run, trustrenew_report. Commande : /trustrenew. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (preuves factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trustcenterkit (centre, volet 14) par le renouvellement, preuves par evidencekit (volet 9), perimes sur le principe de stalecachekit (volet 14).

### 1499. culminkit

Contenu : Culmin (ai/tools/culmin.gd) : bilan des 1500 : recapitulatif des quinze volets, couvertures, dettes, rapport.
TOOLs : culmin_report, culmin_export. Commande : /culmin. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cloture du volet 15, suite des bilans sommetkit (999), apogeekit (1099), zenithkit (1199), apexkit (1300) et pinnaclekit (1400), transmission vers passationkit (1500).

### 1500. passationkit

Contenu : Passation (ai/tools/passation.gd) : passation du cap des 1500 : releves de responsabilite, tests de reprise, rapport.
TOOLs : passation_plan, passation_test. Commande : /passation. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (passations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de handoverkit (passations, volet 6) par le cap, releves par successionkit (volet 13), reprise par restoretestkit (volet 4).