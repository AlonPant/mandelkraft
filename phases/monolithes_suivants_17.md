# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 17 (1601 a 1700)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300), volet 14 (1301 a 1400), volet 15 (1401 a 1500) et volet 16 (1501 a 1600). Septieme volet post-millier : ces 100 monolithes (1601 a 1700, lots 161 a 170) poursuivent le programme apres-1600 : IA locale v16 (memoire de dialogue), interface v11 (apercus et affichages), donnees v9 (dedoublonnage et rapprochement), temps reel v2 (budgets d'horloge), physique v5 (particules et fluides), reseau local v6 (messagerie interne), fichiers v7 (versions et corbeille), ergonomie v2 (pointeur et gestes), tests v11 (chaos et resilience) et gouvernance du bilan des 1700. A construire UNIQUEMENT apres la completetion totale des volets 1 a 16, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1600 noms des volets 1 a 16 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.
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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 16 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, gizmotoolkit, undosessionkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit, et les kits du volet 16 : modelfilekit, systempromptkit, fewshotbankkit, styletunekit, domainglosskit, evalsmokekit, modelrollkit, promptcheckkit, promptcostkit, tunedrillkit, tabgroupkit, tabrestorekit, viewsplitkit, paneldockkit, layoutgridkit, panelfoldkit, panelpinkit, quickswitchkit, uidumpkit, laydrillkit, schemafrozekit, fieldtypekit, nullrulekit, keyrefkit, uniquekeykit, indexplankit, datadiffkit, schemadocskit, enumvalkit, datadrillkit, tickbudgetkit, fixedstepkit, timebankkit, pausetreekit, slowmokit, fastforwardkit, timerpoolkit, deadlinekit, worldclockkit, timedrillkit, raycastkit, raybatchkit, hitmaskkit, lineofsightkit, sightocclkit, sensorgridkit, areatrigkit, sensordebugkit, sensorcalibkit, physdrillkit, agentpermkit, actionquotakit, dangerlistkit, confirmgatekit, promptwallkit, agentundokit, agentauditkit, agentsandboxkit, agentguardkit, gatedrillkit, projdumpkit, exportmanifestkit, importmanifestkit, pathnormkit, encauditkit, bomguardkit, assocmapkit, bigblobkit, fileinfokit, interopdrillkit, chordkeykit, leaderkeykit, modalkeyskit, keymapdiffkit, keyconflictkit, holdrepeatkit, keyhintkit, keymapportkit, keyprofilekit, keydrillkit, kitintegkit, kitcrosskit, ordercheckkit, sisokit, mockregistrykit, fixturesharekit, testmatrixkit, shardplankit, flakycapkit, integdrillkit, trimrevkit, kpiboardkit, decisionreplaykit, govmetricskit, stewardcalkit, chartersynckit, risktrendkit, debtburnkit, altitudekit, continuumkit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 161 (1601-1610) : IA locale v16 — memoire de dialogue

### 1601. chatjournalkit

Contenu : ChatJournal (ai/core/chat_journal.gd) : journal des conversations : tours, dates, mots-cles, rapport.
TOOLs : chatjournal_add, chatjournal_report. Commande : /chatjournal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journal, volet 9), recherche par searchhubkit (volet 14), historique par askhistorykit (voisin).

### 1602. convothreadkit

Contenu : ConvoThread (ai/core/convo_thread.gd) : fils de conversation : regroupements, sujets, clotures, rapport.
TOOLs : convothread_group, convothread_report. Commande : /convothread. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de turncachekit (caches de tours, volet 3), themes par semgraphkit (volet 9), etats par sessionkit (socle).

### 1603. askhistorykit

Contenu : AskHistory (ai/core/ask_history.gd) : historique des questions : doublons, recurrences, tendances, rapport.
TOOLs : askhistory_list, askhistory_report. Commande : /askhistory. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (historiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de recentlistkit (recents, volet 14), doublons par dedupefilekit (voisin), recurrence par convothreadkit (voisin).

### 1604. replydraftkit

Contenu : ReplyDraft (ai/core/reply_draft.gd) : brouillons de reponses : versions, comparaison, choix, rapport.
TOOLs : replydraft_save, replydraft_pick. Commande : /replydraft. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (brouillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de promptdraftkit (brouillons de prompts, volet 14), ecart par diffselfkit (volet 1), versions par systempromptkit (volet 16).

### 1605. sessionrecapkit

Contenu : SessionRecap (ai/core/session_recap.gd) : recapitulatifs de session : points, decisions, suites, rapport.
TOOLs : sessionrecap_run, sessionrecap_report. Commande : /sessionrecap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recaps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debriefkit (bilans, volet 6), reperes par donemarkkit (volet 7), suites par nextstepskit (volet 7).

### 1606. convstatskit

Contenu : ConvStats (ai/tools/conv_stats.gd) : statistiques de conversation : tours, longueurs, temps de reponse, rapport.
TOOLs : convstats_run, convstats_report. Commande : /convstats. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (stats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de metricdashkit (tableaux, volet 13), series par timeserieskit (volet 8), poids par promptcostkit (volet 16).

### 1607. tonecheckkit

Contenu : ToneCheck (ai/tools/tone_check.gd) : controle du ton des reponses : marqueurs, calibrage, ecarts, rapport.
TOOLs : tonecheck_run, tonecheck_report. Commande : /tonecheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de standardskit (regles, volet 8), styles par styletunekit (volet 16), derive par qualitytrendkit (volet 9).

### 1608. longturnkit

Contenu : LongTurn (ai/tools/long_turn.gd) : reponses longues : segments, plafonds, resumes de secours, rapport.
TOOLs : longturn_frame, longturn_report. Commande : /longturn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (segments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lengthfitkit (longueurs, volet 6), decoupage par chunkerkit (volet 15), plafonds par ctxbudgetkit (volet 7).

### 1609. talkbudgetkit

Contenu : TalkBudget (ai/core/talk_budget.gd) : budget de tour de parole : quotas, priorites, depassements, rapport.
TOOLs : talkbudget_set, talkbudget_report. Commande : /talkbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de allocquotakit (quotas, volet 4), plafonds par ctxbudgetkit (volet 7), comptes par tokentallykit (volet 10).

### 1610. chatdrillkit

Contenu : ChatDrill (ai/tools/chat_drill.gd) : drill des conversations : scenarios, cas limites, incoherences, rapport.
TOOLs : chatdrill_run, chatdrill_report. Commande : /chatdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), risques par riskmapkit (volet 3), derive par evalsmokekit (volet 16).

## Lot 162 (1611-1620) : interface v11 — apercus et affichages

### 1611. previewpanekit

Contenu : PreviewPane (ui/core/preview_pane.gd) : panneau d'apercu : fichiers, vues rapides, caches plafonnes, rapport.
TOOLs : previewpane_open, previewpane_report. Commande : /previewpane. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (apercus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glancekit (coups d'oeil, volet 6), chargement par lazypackkit (volet 5), surveillance par nodebudgetkit (volet 2).

### 1612. thumbgridkit

Contenu : ThumbGrid (ui/core/thumb_grid.gd) : grilles de miniatures : tailles, chargement differe, plafonds, rapport.
TOOLs : thumbgrid_set, thumbgrid_report. Commande : /thumbgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (miniatures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : chargement par lazypackkit (volet 5), budget par diskledgerkit (volet 14), vram par texmemkit (volet 10).

### 1613. zoompanekit

Contenu : ZoomPane (ui/core/zoom_pane.gd) : zoom de consultation : niveaux, ancrage, limites, rapport.
TOOLs : zoompane_set, zoompane_report. Commande : /zoompane. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zooms factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de zoomdynamkit (zoom de scene, volet 11), echelles par dpiscalekit (volet 10), regions par zoomregionkit (volet 9).

### 1614. peekpanekit

Contenu : PeekPane (ui/core/peek_pane.gd) : coup d'oeil au survol : delais, plafonds, fermetures, rapport.
TOOLs : peekpane_open, peekpane_report. Commande : /peekpane. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (survols factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : delais par hoverdelaykit (voisin), apercus par previewpanekit (voisin), confort par resteyekit (volet 9).

### 1615. minichartkit

Contenu : MiniChart (ui/tools/mini_chart.gd) : micro-graphes embarques : series, pas, plafonds, rapport.
TOOLs : minichart_set, minichart_report. Commande : /minichart. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartlinekit (courbes, volet 14), sparklines par sparklinekit (volet 14), series par timeserieskit (volet 8).

### 1616. countbadgekit

Contenu : CountBadge (ui/core/count_badge.gd) : comptes en badges : seuils, couleurs, plafonds, rapport.
TOOLs : countbadge_set, countbadge_report. Commande : /countbadge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (badges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de badgekit (badges, volet 8), alertes par alertrulekit (volet 8), couleurs par colorscalekit (volet 5).

### 1617. uibookmarkkit

Contenu : UiBookmark (ui/core/ui_bookmark.gd) : marque-pages d'interface : vues, etats, retours, rapport.
TOOLs : uibookmark_add, uibookmark_jump. Commande : /uibookmark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (marques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bookmarkkit (documents, volet 4), etats par sessionkit (socle), navigation par fastnavkit (volet 6).

### 1618. inspectorpeekkit

Contenu : InspectorPeek (ui/tools/inspector_peek.gd) : inspection rapide : proprietes, valeurs, copies, rapport.
TOOLs : inspectorpeek_open, inspectorpeek_report. Commande : /inspectorpeek. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inspections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inspectobjkit (inspection de scene, volet 12), dumps par uidumpkit (volet 16), chemins par resrefauditkit (volet 11).

### 1619. tooltipdeckkit

Contenu : TooltipDeck (ui/core/tooltip_deck.gd) : jeu d'infobulles : textes, delais, placements, rapport.
TOOLs : tooltipdeck_set, tooltipdeck_report. Commande : /tooltipdeck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bulles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tiptextkit (textes, volet 8), aide par keyhintkit (volet 16), traductions par i18npackkit (volet 11).

### 1620. uidrillkit

Contenu : UiDrill (ui/tools/ui_drill.gd) : drill d'interface : petites largeurs, contrastes, apercus, rapport.
TOOLs : uidrill_run, uidrill_report. Commande : /uidrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de laydrillkit (mise en page, volet 16), testkit (socle), couverture par covergapkit (volet 10).

## Lot 163 (1621-1630) : donnees v9 — dedoublonnage et rapprochement

### 1621. dedupefilekit

Contenu : DedupeFile (data/core/dedupe_file.gd) : dedoublonnage de fichiers : empreintes, doublons, groupes, rapport.
TOOLs : dedupefile_scan, dedupefile_report. Commande : /dedupefile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (groupes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filededupkit (contenus, volet 7), empreintes par hashguardkit (volet 2), medias par dupmediakit (volet 14).

### 1622. matchkeykit

Contenu : MatchKey (data/core/match_key.gd) : cles de rapprochement : normalisations, regles, correspondances, rapport.
TOOLs : matchkey_set, matchkey_run. Commande : /matchkey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de uniquekeykit (unicite, volet 16), termes par termbasekit (volet 13), schema par schemafrozekit (volet 16).

### 1623. mergeconfkit

Contenu : MergeConf (data/core/merge_conf.gd) : fusion de doublons : champs, conflits, resolutions, rapport.
TOOLs : mergeconf_run, mergeconf_report. Commande : /mergeconf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cfgmergkit (configurations, volet 11), ecart par datadiffkit (volet 16), arbitrage par merge3kit (volet 4).

### 1624. dupeboardkit

Contenu : DupeBoard (data/tools/dupe_board.gd) : tableau des doublons : listes, decisions, suppressions, rapports.
TOOLs : dupeboard_build, dupeboard_report. Commande : /dupeboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datagridkit (tableaux, volet 14), audit par auditprepkit (volet 10), resultats par chartexportkit (volet 14).

### 1625. fuzzykeykit

Contenu : FuzzyKey (data/core/fuzzy_key.gd) : cles approchees : distances tolerees, faux amis, plafonds, rapport.
TOOLs : fuzzykey_set, fuzzykey_run. Commande : /fuzzykey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (distances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fuzzyfindkit (recherche, volet 14), normalisations par matchkeykit (voisin), bruit par testfuzzkit (volet 1).

### 1626. keysalvagekit

Contenu : KeySalvage (data/core/key_salvage.gd) : reparation des cles : orphelins, rattachements, recuperations, rapport.
TOOLs : keysalvage_find, keysalvage_fix. Commande : /keysalvage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reparations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keyrefkit (references, volet 16), corrections par diffrepairkit (voisin), inventaire par datacatalogkit (volet 10).

### 1627. rowlineagekit

Contenu : RowLineage (data/core/row_lineage.gd) : lignage des lignes : provenances, transformations, tracabilite, rapport.
TOOLs : rowlineage_trace, rowlineage_report. Commande : /rowlineage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lignages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de provenancekit (provenances, volet 5), lignage par lineagekit (volet 5), journal par evlogkit (volet 9).

### 1628. crossfilekit

Contenu : CrossFile (data/tools/cross_file.gd) : croisements entre fichiers : champs communs, correspondances, rapport.
TOOLs : crossfile_run, crossfile_report. Commande : /crossfile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (croisements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (arbres, volet 5), empreintes par hashguardkit (volet 2), tableaux par datagridkit (volet 14).

### 1629. diffrepairkit

Contenu : DiffRepair (data/tools/diff_repair.gd) : reparation des ecarts : comparaisons, corrections proposees, applications, rapport.
TOOLs : diffrepair_plan, diffrepair_apply. Commande : /diffrepair. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reparations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datadiffkit (ecarts, volet 16), patchs par patchserieskit (volet 4), resolutions par mergeconfkit (voisin).

### 1630. reconcdrillkit

Contenu : ReconcDrill (data/tools/reconc_drill.gd) : drill de rapprochement : jeux de doublons, cas limites, incoherences, rapport.
TOOLs : reconcdrill_run, reconcdrill_report. Commande : /reconcdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), bruit par testfuzzkit (volet 1), risques par riskmapkit (volet 3).

## Lot 164 (1631-1640) : temps reel v2 — budgets d'horloge

### 1631. tickledgerkit

Contenu : TickLedger (core/time/tick_ledger.gd) : registre des ticks : consommations, budgets, depassements, rapport.
TOOLs : tickledger_run, tickledger_report. Commande : /tickledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : series par timeserieskit (volet 8), budget par tickbudgetkit (volet 16), journal par evlogkit (volet 9).

### 1632. catchuplimkit

Contenu : CatchupLim (core/time/catchup_lim.gd) : rattrapage plafonne : retards, remises a niveau, plafonds, rapport.
TOOLs : catchuplim_set, catchuplim_report. Commande : /catchuplim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rattrapages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rejeux par physreplaykit (volet 11), avance rapide par fastforwardkit (volet 16), pas fixe par fixedstepkit (volet 16).

### 1633. driftalertkit

Contenu : DriftAlert (core/time/drift_alert.gd) : alertes de derive : seuils, horloges, signalements, rapport.
TOOLs : driftalert_set, driftalert_report. Commande : /driftalert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (alertes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : regles par alertrulekit (volet 8), horloges par worldclockkit (volet 16), tendances par qualitytrendkit (volet 9).

### 1634. realsyncmapkit

Contenu : RealSyncMap (core/time/real_sync_map.gd) : correspondances temps reel/simule : taux, calages, plafonds, rapport.
TOOLs : realsyncmap_set, realsyncmap_report. Commande : /realsyncmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (calages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : horloges par mockclockkit (volet 6), cadences par frametimekit (volet 9), pas fixe par fixedstepkit (volet 16).

### 1635. jumpauditkit

Contenu : JumpAudit (core/time/jump_audit.gd) : audits de sauts d'horloge : causes, amplitudes, corrections, rapport.
TOOLs : jumpaudit_run, jumpaudit_report. Commande : /jumpaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sauts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : horloge du monde par worldclockkit (volet 16), incidents par incidentkit (volet 9), audits par govauditkit (volet 8).

### 1636. pauseframekit

Contenu : PauseFrame (core/time/pause_frame.gd) : gels de rendu : pauses, reprises, conservation, rapport.
TOOLs : pauseframe_set, pauseframe_resume. Commande : /pauseframe. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : pauses par pausetreekit (volet 16), confort par autopausekit (volet 13), etats par sessionkit (socle).

### 1637. waitbudgetkit

Contenu : WaitBudget (core/time/wait_budget.gd) : budgets d'attente : delais, plafonds, depassements, rapport.
TOOLs : waitbudget_set, waitbudget_report. Commande : /waitbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (attentes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : banques de temps par timebankkit (volet 16), surveillance par watchdogkit (volet 2), budgets par budgetkit (socle).

### 1638. tickreplankit

Contenu : TickReplan (core/time/tick_replan.gd) : replanification des ticks : charges, redressements, plafonds, rapport.
TOOLs : tickreplan_run, tickreplan_report. Commande : /tickreplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : plans par agentplankit (volet 13), budget par tickbudgetkit (volet 16), pas fixe par fixedstepkit (volet 16).

### 1639. slowfitkit

Contenu : SlowFit (core/time/slow_fit.gd) : calage des ralentis : courbes, plafonds, replis, rapport.
TOOLs : slowfit_set, slowfit_report. Commande : /slowfit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ralentis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : ralenti par slowmokit (volet 16), thermique par thermalwatchkit (volet 3), budget par tickbudgetkit (volet 16).

### 1640. timereportkit

Contenu : TimeReport (core/time/time_report.gd) : rapports de temps : cumuls, repartitions, derive, rapport.
TOOLs : timereport_build, timereport_report. Commande : /timereport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rapports par projectreportkit (volet 4), series par timeserieskit (volet 8), derive par driftalertkit (voisin).

## Lot 165 (1641-1650) : physique v5 — particules et fluides

### 1641. particlepoolkit

Contenu : ParticlePool (physics/core/particle_pool.gd) : pools de particules : plafonds, recyclage, budgets, rapport.
TOOLs : particlepool_set, particlepool_report. Commande : /particlepool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pools factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nodepoolkit (noeuds, volet 9), budget par physbudgetkit (volet 11), scenes par scenepoolkit (volet 9).

### 1642. emitterkit

Contenu : Emitter (physics/core/emitter.gd) : emetteurs de particules : sources, cadences, debits, plafonds, rapport.
TOOLs : emitter_set, emitter_report. Commande : /emitter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (emetteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cadences par frametimekit (volet 9), plafonds par tickbudgetkit (volet 16), pools par particlepoolkit (voisin).

### 1643. fluidgridkit

Contenu : FluidGrid (physics/core/fluid_grid.gd) : grilles de fluides : mailles, pressions, limites, rapport.
TOOLs : fluidgrid_set, fluidgrid_report. Commande : /fluidgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fluides factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de waterflowkit (ecoulements, volet 14), budget par physbudgetkit (volet 11), debug par fluiddebugkit (voisin).

### 1644. splashfxkit

Contenu : SplashFx (physics/core/splash_fx.gd) : eclaboussures : impacts, formes, budgets, rapport.
TOOLs : splashfx_spawn, splashfx_report. Commande : /splashfx. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (impacts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de impactfxkit (impacts, volet 15), fluides par fluidgridkit (voisin), budget par physbudgetkit (volet 11).

### 1645. windburstkit

Contenu : WindBurst (physics/core/wind_burst.gd) : poussees de vent : rafales, portees, chutes, rapport.
TOOLs : windburst_spawn, windburst_report. Commande : /windburst. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rafales factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de windfieldkit (champs de vent, volet 14), gravites par gravfieldkit (volet 11), budget par physbudgetkit (volet 11).

### 1646. smokepuffkit

Contenu : SmokePuff (physics/core/smoke_puff.gd) : panaches de fumee : volumes, dissipations, budgets, rapport.
TOOLs : smokepuff_spawn, smokepuff_report. Commande : /smokepuff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (panaches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de smokesimkit (simulations, volet 14), particules par particlepoolkit (voisin), plafonds par tickbudgetkit (volet 16).

### 1647. sparkburstkit

Contenu : SparkBurst (physics/core/spark_burst.gd) : gerbes d'etincelles : plafonds, budgets, rapports.
TOOLs : sparkburst_spawn, sparkburst_report. Commande : /sparkburst. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gerbes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : budgets par physbudgetkit (volet 11), debug par fluiddebugkit (voisin), pools par particlepoolkit (voisin).

### 1648. fluiddebugkit

Contenu : FluidDebug (physics/tools/fluid_debug.gd) : debug des fluides : cellules, flux, anomalies, rapport.
TOOLs : fluiddebug_run, fluiddebug_report. Commande : /fluiddebug. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (debug factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : lectures par uidumpkit (volet 16), anomalies par riskmapkit (volet 3), calage par fluidbudgetkit (voisin).

### 1649. fluidbudgetkit

Contenu : FluidBudget (physics/tools/fluid_budget.gd) : budget des fluides : couts, plafonds, ajustements, rapport.
TOOLs : fluidbudget_set, fluidbudget_report. Commande : /fluidbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (socle), plafonds par tickbudgetkit (volet 16), collecte par physbudgetkit (volet 11).

### 1650. partidrillkit

Contenu : PartiDrill (physics/tools/parti_drill.gd) : drill de particules : densites, cadences, cas limites, rapport.
TOOLs : partidrill_run, partidrill_report. Commande : /partidrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), regressions par perfregkit (volet 11), budgets par physbudgetkit (volet 11).

## Lot 166 (1651-1660) : reseau local v6 — messagerie interne

### 1651. msgqueuekit

Contenu : MsgQueue (net/core/msg_queue.gd) : files de messages internes : files, priorites, plafonds, rapport.
TOOLs : msgqueue_push, msgqueue_report. Commande : /msgqueue. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queuefairkit (equitabilite, volet 10), pertes par deadletterkit (volet 10), isolation par netisolationkit (volet 5).

### 1652. channellistkit

Contenu : ChannelList (net/core/channel_list.gd) : registre des canaux : noms, etats, abonnements, rapport.
TOOLs : channellist_list, channellist_report. Commande : /channellist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (canaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de serviceregkit (services, volet 15), files par msgqueuekit (voisin), ponts par bridgehealthkit (volet 3).

### 1653. pubsubminikit

Contenu : PubsubMini (net/core/pubsub_mini.gd) : publication-abonnement minimal : sujets, abonnes, filtrages, rapport.
TOOLs : pubsubmini_pub, pubsubmini_sub. Commande : /pubsubmini. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pubsub factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de AgentEventBus (evenements, socle), files par msgqueuekit (voisin), canaux par channellistkit (voisin).

### 1654. syncflushkit

Contenu : SyncFlush (net/core/sync_flush.gd) : vidanges synchronisees : seuils, plafonds, horaires, rapport.
TOOLs : syncflush_run, syncflush_report. Commande : /syncflush. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vidanges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : repos par idlefreekit (volet 5), plafonds par queuecapkit (volet 10), horloges par mockclockkit (volet 6).

### 1655. ackledgerkit

Contenu : AckLedger (net/core/ack_ledger.gd) : registre des acquittements : envoyes, recus, perdus, rapport.
TOOLs : ackledger_run, ackledger_report. Commande : /ackledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (acquittements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : pertes par deadletterkit (volet 10), journal par evlogkit (volet 9), empreintes par hashchainkit (volet 9).

### 1656. resendplankit

Contenu : ResendPlan (net/core/resend_plan.gd) : plan des renvois : politiques, plafonds, renvois, rapport.
TOOLs : resendplan_set, resendplan_report. Commande : /resendplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (renvois factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retrycapkit (retries, volet 10), replis par backoffnetkit (volet 15), bridages par throttlekit (volet 7).

### 1657. msgprioritykit

Contenu : MsgPriority (net/core/msg_priority.gd) : priorites de messages : niveaux, ages, depassements, rapport.
TOOLs : msgpriority_set, msgpriority_report. Commande : /msgpriority. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (priorites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de preemptkit (preemption, volet 10), files par msgqueuekit (voisin), ages par taskagekit (volet 10).

### 1658. chanbudgetkit

Contenu : ChanBudget (net/core/chan_budget.gd) : budget des canaux : debits, plafonds, alertes, rapport.
TOOLs : chanbudget_set, chanbudget_report. Commande : /chanbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : regles par alertrulekit (volet 8), mesures par bandwatchkit (volet 15), budgets par budgetkit (socle).

### 1659. msginspectkit

Contenu : MsgInspect (net/tools/msg_inspect.gd) : inspection des messages : contenus, tailles, cycles, rapport.
TOOLs : msginspect_run, msginspect_report. Commande : /msginspect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inspections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : dumps par uidumpkit (volet 16), traces par traceflowkit (volet 13), masques par logmaskkit (volet 4).

### 1660. msgdrillkit

Contenu : MsgDrill (net/tools/msg_drill.gd) : drill de messagerie : engorgements, pertes, cas limites, rapport.
TOOLs : msgdrill_run, msgdrill_report. Commande : /msgdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), resilience par netdrillkit (volet 7), stress par spikesimkit (volet 9).

## Lot 167 (1661-1670) : fichiers v7 — versions et corbeille

### 1661. fileversionkit

Contenu : FileVersion (fs/core/file_version.gd) : versions de fichiers : historiques, instantanes, differences, rapport.
TOOLs : fileversion_save, fileversion_report. Commande : /fileversion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (arbres, volet 5), instantanes par snapshotdiffkit (volet 14), ecart par datadiffkit (volet 16).

### 1662. versiondiffkit

Contenu : VersionDiff (fs/core/version_diff.gd) : differences entre versions : lignes, blocs, bilans, rapport.
TOOLs : versiondiff_run, versiondiff_report. Commande : /versiondiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ecarts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de difftextkit (textes, volet 6), donnees par datadiffkit (volet 16), historiques par fileversionkit (voisin).

### 1663. trashvaultkit

Contenu : TrashVault (fs/core/trash_vault.gd) : corbeille securisee : entrees, durees, restauration, rapport.
TOOLs : trashvault_open, trashvault_restore. Commande : /trashvault. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corbeilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trashkit (corbeille simple, volet 7), chiffrement par backupcryptkit (volet 14), nettoyages par tmpcleankit (volet 14).

### 1664. undeletekit

Contenu : Undelete (fs/core/undelete.gd) : recuperation d'effaces : traces, recuperations limitees, plafonds, rapport.
TOOLs : undelete_scan, undelete_restore. Commande : /undelete. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recuperations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (restaurations, volet 4), preuves par evidencekit (volet 9), corbeille par trashvaultkit (voisin).

### 1665. snapshotringkit

Contenu : SnapshotRing (fs/core/snapshot_ring.gd) : anneau d'instantanes : rotations, capacites, plafonds, rapport.
TOOLs : snapshotring_add, snapshotring_report. Commande : /snapshotring. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (anneaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mediarotakit (rotations, volet 14), durees par ageoutkit (voisin), ecart par snapshotdiffkit (volet 14).

### 1666. filechainkit

Contenu : FileChain (fs/core/file_chain.gd) : chaines de traitements de fichiers : etapes, ordre, reprises, rapport.
TOOLs : filechain_run, filechain_report. Commande : /filechain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pipelinekit (canaux, volet 3), ordre par ordercheckkit (volet 16), reprises par resumepointkit (volet 6).

### 1667. renamebatchkit

Contenu : RenameBatch (fs/core/rename_batch.gd) : renommages par lots : modeles, controles, annulation, rapport.
TOOLs : renamebatch_plan, renamebatch_run. Commande : /renamebatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (renommages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de renamevarkit (code, volet 15), securite par pathnormkit (volet 16), annulation par undosessionkit (volet 12).

### 1668. trashruleskit

Contenu : TrashRules (fs/core/trash_rules.gd) : regles de corbeille : seuils, exclusions, cadences, rapport.
TOOLs : trashrules_set, trashrules_report. Commande : /trashrules. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policycheckkit (politiques, volet 10), cadences par nightlykit (volet 10), corbeille par trashvaultkit (voisin).

### 1669. ageoutkit

Contenu : AgeOut (fs/core/age_out.gd) : sorties de parc par anciennete : criteres, gels, suppressions, rapport.
TOOLs : ageout_run, ageout_report. Commande : /ageout. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sorties factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fileagekit (ages, volet 14), chemins par pathnormkit (volet 16), archives par backuprotakit (volet 2).

### 1670. filedrillkit

Contenu : FileDrill (fs/tools/file_drill.gd) : drill de fichiers : concurrences, gros volumes, cas limites, rapport.
TOOLs : filedrill_run, filedrill_report. Commande : /filedrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fsdrillkit (arborescences, volet 14), testkit (socle), couverture par covergapkit (volet 10).

## Lot 168 (1671-1680) : ergonomie v2 — pointeur et gestes

### 1671. pointertunekit

Contenu : PointerTune (input/core/pointer_tune.gd) : reglages du pointeur : vitesses, accelerations, courbes, rapport.
TOOLs : pointertune_set, pointertune_report. Commande : /pointertune. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reglages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputkit (entrees, volet 2), cadences par inputlagkit (volet 9), cibles par touchtargetkit (volet 13).

### 1672. clickstreakkit

Contenu : ClickStreak (input/core/click_streak.gd) : series de clics : comptes, delais, plafonds, rapport.
TOOLs : clickstreak_run, clickstreak_report. Commande : /clickstreak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cadences par frametimekit (volet 9), anti-fatigue par resteyekit (volet 9), delais par hoverdelaykit (voisin).

### 1673. dragghostkit

Contenu : DragGhost (input/core/drag_ghost.gd) : fantomes de glisser-deposer : fantomes, apercus, retours, rapport.
TOOLs : dragghost_set, dragghost_report. Commande : /dragghost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fantomes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dragdropkit (depots, volet 4), cinetique par draginertkit (volet 11), apercus par previewpanekit (voisin).

### 1674. gesturelintkit

Contenu : GestureLint (input/tools/gesture_lint.gd) : controle des gestes : schemas, conflits, corrections, rapport.
TOOLs : gesturelint_run, gesturelint_report. Commande : /gesturelint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gestes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gesturemapkit (cartographies, volet 10), conflits par keyconflictkit (volet 16), toucher par touchgesturekit (volet 12).

### 1675. scrollfixkit

Contenu : ScrollFix (input/core/scroll_fix.gd) : corrections de defilement : amplitudes, lissages, plafonds, rapport.
TOOLs : scrollfix_set, scrollfix_report. Commande : /scrollfix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (defilements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : synchronisation par viewsplitkit (volet 16), indicateurs par statusbarkit (volet 2), ajustements par panelfoldkit (volet 16).

### 1676. hoverdelaykit

Contenu : HoverDelay (input/core/hover_delay.gd) : delais de survol : declencheurs, courbes, plafonds, rapport.
TOOLs : hoverdelay_set, hoverdelay_report. Commande : /hoverdelay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (delais factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : declencheurs par areatrigkit (volet 16), confort par resteyekit (volet 9), survols par peekpanekit (voisin).

### 1677. pointerradialkit

Contenu : PointerRadial (input/core/pointer_radial.gd) : menus radiaux au pointeur : secteurs, raccourcis, plafonds, rapport.
TOOLs : pointerradial_open, pointerradial_set. Commande : /pointerradial. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (menus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de radialmenukit (menus radiaux, volet 12), actions par quickactionkit (volet 4), gestes par gesturelintkit (voisin).

### 1678. cursorrevealkit

Contenu : CursorReveal (input/core/cursor_reveal.gd) : retrouvailles du curseur : signaux visuels, delais, plafonds, rapport.
TOOLs : cursorreveal_set, cursorreveal_report. Commande : /cursorreveal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reveils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focusringkit (anneaux, volet 8), surlignage par highlightkit (volet 8), curseurs par cursorkit (volet 7).

### 1679. clickauditkit

Contenu : ClickAudit (input/tools/click_audit.gd) : audit des clics : zones, cibles, stats, rapport.
TOOLs : clickaudit_run, clickaudit_report. Commande : /clickaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11yauditkit (accessibilite, volet 2), cibles par touchtargetkit (volet 13), lectures par uidumpkit (volet 16).

### 1680. pointerdrillkit

Contenu : PointerDrill (input/tools/pointer_drill.gd) : drill du pointeur : cas limites, cadences, trajectoires, rapport.
TOOLs : pointerdrill_run, pointerdrill_report. Commande : /pointerdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), regressions par perfregkit (volet 11), gestes par gesturelintkit (voisin).

## Lot 169 (1681-1690) : tests v11 — chaos et resilience

### 1681. chaosplankit

Contenu : ChaosPlan (tests/core/chaos_plan.gd) : plans de chaos : scenarios, doses, cadences, rapport.
TOOLs : chaosplan_build, chaosplan_report. Commande : /chaosplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de faultinjectkit (pannes uniques, volet 7), plans par agentplankit (volet 13), doses par runquotakit (volet 6).

### 1682. faultschedulekit

Contenu : FaultSchedule (tests/core/fault_schedule.gd) : calendrier de pannes : creneaux, types, plafonds, rapport.
TOOLs : faultschedule_set, faultschedule_run. Commande : /faultschedule. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (calendriers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cadences par nightlykit (volet 10), creneaux par nightgridkit (volet 9), fenetres par nightwindowkit (volet 6).

### 1683. crashseedkit

Contenu : CrashSeed (tests/core/crash_seed.gd) : amorces de crash : causes simples, profils, plafonds, rapport.
TOOLs : crashseed_plant, crashseed_report. Commande : /crashseed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (amorces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crashuserkit (retours utilisateurs, volet 11), incidents par incidentkit (volet 9), reprises par restartkit (volet 4).

### 1684. netfaultkit

Contenu : NetFault (tests/core/net_fault.gd) : pannes reseau simulees : pertes, retards, reprises, rapport.
TOOLs : netfault_set, netfault_report. Commande : /netfault. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pannes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netsimkit (reseau simule, volet 15), latences par latencysimkit (volet 5), bascules par failoverkit (volet 7).

### 1685. diskfaultkit

Contenu : DiskFault (tests/core/disk_fault.gd) : pannes disque simulees : echecs d'ecriture, quotas, reprises, rapport.
TOOLs : diskfault_set, diskfault_report. Commande : /diskfault. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echecs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : garde disque par diskguardkit (volet 8), reprises par migrrollbackkit (volet 11), quotas par allocquotakit (volet 4).

### 1686. timingchaoskit

Contenu : TimingChaos (tests/core/timing_chaos.gd) : chaos d'horloges : derives, sauts, plafonds, rapport.
TOOLs : timingchaos_set, timingchaos_report. Commande : /timingchaos. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaos factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills par timedrillkit (volet 16), horloges par mockclockkit (volet 6), derive par driftalertkit (voisin).

### 1687. orderchaoskit

Contenu : OrderChaos (tests/core/order_chaos.gd) : inversions d'ordre : melanges de dependances, frontieres, rapport.
TOOLs : orderchaos_run, orderchaos_report. Commande : /orderchaos. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (melanges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : ordre par ordercheckkit (volet 16), graphes par depgraphkit (volet 10), cycles par riskmapkit (volet 3).

### 1688. recovergatekit

Contenu : RecoverGate (tests/core/recover_gate.gd) : portes de reprise : conditions, verifications, deblocages, rapport.
TOOLs : recovergate_set, recovergate_check. Commande : /recovergate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : preparation par readinesskit (volet 11), arrets par stoporderkit (volet 11), chaines par filechainkit (voisin).

### 1689. chaosreportkit

Contenu : ChaosReport (tests/tools/chaos_report.gd) : rapports de chaos : essais, resistances, bilans, rapport.
TOOLs : chaosreport_build, chaosreport_report. Commande : /chaosreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rapports par projectreportkit (volet 4), series par timeserieskit (volet 8), export par chartexportkit (volet 14).

### 1690. chaosdrillkit

Contenu : ChaosDrill (tests/tools/chaos_drill.gd) : drill general de chaos : exercices combines, bilans, rapport.
TOOLs : chaosdrill_run, chaosdrill_report. Commande : /chaosdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), couverture par covergapkit (volet 10), drills par integdrillkit (volet 16).

## Lot 170 (1691-1700) : gouvernance — bilan des 1700

### 1691. portfoliokit

Contenu : Portfolio (gov/core/portfolio.gd) : portefeuille des monolithes : categories, etats, poids, rapport.
TOOLs : portfolio_build, portfolio_report. Commande : /portfolio. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portefeuilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datacatalogkit (catalogues, volet 10), inventaires par lottrackerkit (volet 8), tableaux par datagridkit (volet 14).

### 1692. parchealthkit

Contenu : ParcHealth (gov/core/parc_health.gd) : sante du parc : inactivites, dettes, scores, rapport.
TOOLs : parchealth_run, parchealth_report. Commande : /parchealth. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sante factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de healthreportkit (sante utilisateur, volet 11), scores par healthscorekit (volet 3), dettes par debttrackerkit (volet 3).

### 1693. archivemapkit

Contenu : ArchiveMap (gov/core/archive_map.gd) : carte des archives : emplacements, contenus, rotations, rapport.
TOOLs : archivemap_build, archivemap_report. Commande : /archivemap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de archivelitekit (archives, volet 6), longues durees par archivelongkit (volet 15), rotations par mediarotakit (volet 14).

### 1694. lessonscuratekit

Contenu : LessonsCurate (gov/core/lessons_curate.gd) : curation des lecons : lecons retenues, doublons, epurations, rapport.
TOOLs : lessonscurate_run, lessonscurate_report. Commande : /lessonscurate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (curation factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lessonsbankkit (banques, volet 9), memoires par memolearnkit (volet 15), analyse par postmortemkit (volet 3).

### 1695. riskopenkit

Contenu : RiskOpen (gov/core/risk_open.gd) : risques ouverts : registres, echeances, titulaires, rapport.
TOOLs : riskopen_list, riskopen_report. Commande : /riskopen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de riskregkit (registres, volet 8), tableaux par riskboardkit (volet 15), echeances par deadlinekit (volet 16).

### 1696. transitplankit

Contenu : TransitPlan (gov/core/transit_plan.gd) : plan de transmission : contenus, destinataires, calendriers, rapport.
TOOLs : transitplan_build, transitplan_report. Commande : /transitplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de transmissionkit (passages, volet 10), passation par passationkit (volet 15), horloges par mockclockkit (volet 6).

### 1697. voletreviewkit

Contenu : VoletReview (gov/core/volet_review.gd) : revues de volet : criteres, completion, ecarts, rapport.
TOOLs : voletreview_run, voletreview_report. Commande : /voletreview. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (revues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : criteres par criteriakit (volet 7), cadences par reviewcadencekit (volet 8), audits par govauditkit (volet 8).

### 1698. sumscorekit

Contenu : SumScore (gov/core/sum_score.gd) : scores de synthese : criteres, poids, ecarts, rapport.
TOOLs : sumscore_run, sumscore_report. Commande : /sumscore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scorecardkit (cartes, volet 9), tableaux par kpiboardkit (volet 16), poids par parchealthkit (voisin).

### 1699. summitkit

Contenu : Summit (gov/tools/summit.gd) : bilan des 1700 : panorama, couverture, suites ouvertes, rapport.
TOOLs : summit_build, summit_report. Commande : /summit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sommetkit (bilan des 1000, volet 10), panoramas par panoramakit (volet 9), sommets par apexkit (volet 13).

### 1700. sillagekit

Contenu : Sillage (gov/tools/sillage.gd) : continuite apres 1700 : ouvertures, relais, transmissions, rapport.
TOOLs : sillage_run, sillage_report. Commande : /sillage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (relais factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de avenirkit (avenir, volet 12), longevite par longevitekit (volet 13), continuite par continuumkit (volet 16).