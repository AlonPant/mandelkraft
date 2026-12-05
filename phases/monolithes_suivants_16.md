# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 16 (1501 a 1600)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100), volet 12 (1101 a 1200), volet 13 (1201 a 1300), volet 14 (1301 a 1400) et volet 15 (1401 a 1500). Sixieme volet post-millier : ces 100 monolithes (1501 a 1600, lots 151 a 160) poursuivent le programme apres-1500 confirme par Jules : IA locale v15 (adaptation des modeles en local), interface v10 (onglets et mise en page), donnees v8 (schemas et contrats), temps reel et horloges, physique v4 (rayons et capteurs), securite des agents, fichiers v6 (formats de projet et interop), ergonomie clavier, tests v10 (integration des kits) et gouvernance du bilan des 1600. A construire UNIQUEMENT apres la completetion totale des volets 1 a 15, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1500 noms des volets 1 a 15 : verification mecanique faite contre les listes completes, deux candidats remplaces (promptlintkit deja attribue au volet 2, remplace par promptcheckkit ; splitviewkit deja attribue au volet 3, remplace par viewsplitkit). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 15 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, multiselectkit, gizmotoolkit, undosessionkit, juliaanimkit, raymarchkit, audiomixkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, subtitlekit, a11yprofilekit, pluralrulekit, translmemkit, tilemapkit, navmeshkit, gravpaintkit, gravitywellkit, pluginloaderkit, plugpermkit, metricdashkit, logquerykit, traceflowkit, agentplankit, stepverifkit, projtemplatekit, scaffoldkit, profmarkkit, hotspotkit, apexkit, longevitekit, searchhubkit, chartlinekit, gltfvalkit, weathersimkit, inferretrykit, notifcenterkit, diskledgerkit, backupverifykit, invariantkit, pinnaclekit, perennitekit, criteriakit, bracketmatchkit, codeoutlinekit, symboljumpkit, renamevarkit, codeformatkit, multicursorkit, fixsuggestkit, codegrepkit, guttermarkkit, editdrillkit, breakpointkit, watchvarkit, stepdebugkit, condbreakkit, stackwalkkit, heapdumpkit, errtracekit, dbgrecordkit, dbgreportkit, dbgdrillkit, serviceregkit, pingmeshkit, bandwatchkit, socketleakkit, reconnectkit, msgframingkit, serdeskit, backoffnetkit, loopbackkit, netsimkit, darkmodekit, iconpackkit, accentcolorkit, thememixkit, themeswapkit, spacingkit, animuikit, motionprefkit, fontpairkit, styledrillkit, vehicledrivekit, wheelphyskit, hoverphyskit, ropechainkit, jointlimitkit, buoyphyskit, ragdollkit, impactfxkit, speedlimitkit, vehicledrillkit, chunkerkit, embedstorekit, retrievalkit, rerankkit, citetrackkit, docfeedkit, hybridrankkit, corpuscuratekit, ragreportkit, ragdrillkit, depauditkit, vulnlintkit, pindepkit, sbomkit, depdiffkit, vendorlockkit, depriskkit, supplycheckkit, depdocskit, depdrillkit, tutostepkit, coachmarkkit, guidedtourkit, hintbubblekit, learnpathkit, tutoreckit, tutoplaykit, hintbudgetkit, firstdaykit, tutodrillkit, simplifykit, nestdepthkit, longfunckit, paramcountkit, logicdupkit, deadbranchkit, todoburnkit, complexmapkit, refactplankit, simpldrillkit, govcalkit, policyrevkit, riskboardkit, lotauditkit, voletplankit, archivelongkit, memolearnkit, trustrenewkit, culminkit, passationkit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.


## Lot 151 (1501-1510) : IA locale v15 — adaptation locale des modeles

### 1501. modelfilekit

Contenu : ModelFile (ai/core/model_file.gd) : lecture et validation des fichiers de definition de modele : directives, parametres, doublons, erreurs de syntaxe, rapport.
TOOLs : modelfile_parse, modelfile_report. Commande : /modelfile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelcardkit (fiches, volet 2), variations par modelgardenkit (volet 13), poids par inferbudgetkit (volet 13).

### 1502. systempromptkit

Contenu : SystemPrompt (ai/core/system_prompt.gd) : bibliotheque de prompts systeme : modeles, variables, versions, comparaison, rapport.
TOOLs : systemprompt_list, systemprompt_set. Commande : /systemprompt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (prompts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de protocolkit (socle), cles par i18npackkit (volet 11), controle par promptcheckkit (voisin).

### 1503. fewshotbankkit

Contenu : FewshotBank (ai/core/fewshot_bank.gd) : banque d'exemples : categories, pertinence, selection, taille, rapport.
TOOLs : fewshotbank_list, fewshotbank_pick. Commande : /fewshotbank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exemples factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : classement par ctxrankkit (volet 7), plafond par ctxbudgetkit (volet 7), recherche par searchhubkit (volet 14).

### 1504. styletunekit

Contenu : StyleTune (ai/tools/style_tune.gd) : reglages de style des reponses : ton, detail, longueur, contraintes de format, rapport.
TOOLs : styletune_set, styletune_report. Commande : /styletune. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reglages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modeselectkit (profils, volet 1), versions par systempromptkit (voisin), ecart par diffselfkit (volet 1).

### 1505. domainglosskit

Contenu : DomainGloss (ai/tools/domain_gloss.gd) : glossaire de domaine du projet : termes, definitions, injection dans les prompts, plafonds, rapport.
TOOLs : domaingloss_add, domaingloss_inject. Commande : /domaingloss. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (termes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de standardskit (regles, volet 8), plafond par ctxslimkit (volet 7), usages par usageexamplekit (volet 4).

### 1506. evalsmokekit

Contenu : EvalSmoke (ai/tools/eval_smoke.gd) : evaluations eclair des reglages : petit jeu de cas, seuils, derive entre versions, rapport.
TOOLs : evalsmoke_run, evalsmoke_report. Commande : /evalsmoke. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : derive par qualitytrendkit (volet 9), cadences par nightlykit (volet 10), ecart par diffselfkit (volet 1).

### 1507. modelrollkit

Contenu : ModelRoll (ai/tools/model_roll.gd) : bascule de modele par tache : roles, profils, repli, verification, rapport.
TOOLs : modelroll_set, modelroll_run. Commande : /modelroll. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bascules factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modeselectkit (selection, volet 1), cycles par modelgardenkit (volet 13), budget par inferbudgetkit (volet 13).

### 1508. promptcheckkit

Contenu : PromptCheck (ai/tools/prompt_check.gd) : controle des prompts : longueur, ambiguites, doublons, schema de reponse, rapport.
TOOLs : promptcheck_run, promptcheck_report. Commande : /promptcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (controles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de standardskit (regles, volet 8), poids par promptcostkit (voisin), derive par qualitytrendkit (volet 9).

### 1509. promptcostkit

Contenu : PromptCost (ai/tools/prompt_cost.gd) : poids des prompts : tokens estimes, plafonds, gains par compaction, rapport.
TOOLs : promptcost_eval, promptcost_report. Commande : /promptcost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (poids factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tokentallykit (comptes, volet 10), compaction par ctxslimkit (volet 7), budgets par inferbudgetkit (volet 13).

### 1510. tunedrillkit

Contenu : TuneDrill (ai/tools/tune_drill.gd) : drill des reglages de prompts : cas limites, conflits de parametres, incoherences, rapport.
TOOLs : tunedrill_run, tunedrill_report. Commande : /tunedrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de riskmapkit (risques, volet 3), ecart par datadiffkit (voisin), derive par qualitytrendkit (volet 9).

## Lot 152 (1511-1520) : interface v10 — onglets et mise en page

### 1511. tabgroupkit

Contenu : TabGroup (ui/core/tab_group.gd) : groupes d'onglets : regroupement, couleurs, pliage, persistance, rapport.
TOOLs : tabgroup_set, tabgroup_report. Commande : /tabgroup. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (onglets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions, volet 4), mise en page par panelayoutkit (socle), etat par sessionkit (socle).

### 1512. tabrestorekit

Contenu : TabRestore (ui/core/tab_restore.gd) : restauration des onglets : historique, instantanes, restauration choisie, rapport.
TOOLs : tabrestore_save, tabrestore_load. Commande : /tabrestore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (restaurations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de recentlistkit (historique, volet 14), instantanes par backuprotakit (volet 2), etat par sessionkit (socle).

### 1513. viewsplitkit

Contenu : ViewSplit (ui/core/view_split.gd) : vues scindees : fractionnement, groupes, synchronisation de defilement, plafonds, rapport.
TOOLs : viewsplit_open, viewsplit_close. Commande : /viewsplit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de splitviewkit (vues simples, volet 3), verrouillage par layoutlockkit (volet 10), etat par sessionkit (socle).

### 1514. paneldockkit

Contenu : PanelDock (ui/core/panel_dock.gd) : ancrage des panneaux : zones, flottants, aires d'accroche, rapport.
TOOLs : paneldock_dock, paneldock_float. Commande : /paneldock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ancrages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelayoutkit (socle), verrouillage par layoutlockkit (volet 10), echelles par dpiscalekit (volet 10).

### 1515. layoutgridkit

Contenu : LayoutGrid (ui/core/layout_grid.gd) : grilles de mise en page : colonnes, marges, alignement, densite, rapport.
TOOLs : layoutgrid_set, layoutgrid_report. Commande : /layoutgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (socle), couleurs par colorscalekit (volet 5), surveillance par nodebudgetkit (volet 2).

### 1516. panelfoldkit

Contenu : PanelFold (ui/core/panel_fold.gd) : pliage des panneaux : etats, raccourcis, conservation, rapport.
TOOLs : panelfold_set, panelfold_report. Commande : /panelfold. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (socle), etats par sessionkit (socle), verrouillage par layoutlockkit (volet 10).

### 1517. panelpinkit

Contenu : PanelPin (ui/core/panel_pin.gd) : epingles de panneaux : priorite d'affichage, zones fixees, conservation, rapport.
TOOLs : panelpin_set, panelpin_remove. Commande : /panelpin. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (epingles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de paneldockkit (ancrage, voisin), ordre par panelfoldkit (voisin), etat par sessionkit (socle).

### 1518. quickswitchkit

Contenu : QuickSwitch (ui/tools/quick_switch.gd) : bascule rapide : piles de vues, recherche floue, raccourcis, rapport.
TOOLs : quickswitch_next, quickswitch_open. Commande : /quickswitch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (basculeries factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fastnavkit (navigation, volet 6), commandes par quickactionkit (volet 4), etat par sessionkit (socle).

### 1519. uidumpkit

Contenu : UiDump (ui/tools/ui_dump.gd) : dump de l'arbre d'interface : noeuds, styles, tailles, export texte, rapport.
TOOLs : uidump_tree, uidump_report. Commande : /uidump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dumps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de standardskit (conventions, volet 8), audit par a11yauditkit (volet 2), noeuds controles par nodebudgetkit (volet 2).

### 1520. laydrillkit

Contenu : LayDrill (ui/tools/lay_drill.gd) : drill de mise en page : petites largeurs, densite, collisions, aires superposees, rapport.
TOOLs : laydrill_run, laydrill_report. Commande : /laydrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), regressions par perfregkit (volet 11), couverture par covergapkit (volet 10).

## Lot 153 (1521-1530) : donnees v8 — schemas et contrats

### 1521. schemafrozekit

Contenu : SchemaFreeze (data/core/schema_freeze.gd) : gel des schemas : immuabilite, versions, exceptions exposees, rapport.
TOOLs : schemafreeze_set, schemafreeze_report. Commande : /schemafreeze. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemaversionkit (versions, volet 11), traces par timeserieskit (volet 8), verification par dataverifykit (volet 11).

### 1522. fieldtypekit

Contenu : FieldType (data/core/field_type.gd) : types de champs : declarations, coercions, rejets, rapport.
TOOLs : fieldtype_decl, fieldtype_check. Commande : /fieldtype. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (types factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (verification, volet 11), gel par schemafrozekit (voisin), ecarts par riskmapkit (volet 3).

### 1523. nullrulekit

Contenu : NullRule (data/core/null_rule.gd) : regles de nullite : champs requis, valeurs par defaut, autorisations, rapport.
TOOLs : nullrule_set, nullrule_check. Commande : /nullrule. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataverifykit (verification, volet 11), contrats par schemafrozekit (voisin), alertes par alertrulekit (volet 8).

### 1524. keyrefkit

Contenu : KeyRef (data/core/key_ref.gd) : cles etrangeres : references croisees, orphelins, verification, rapport.
TOOLs : keyref_link, keyref_check. Commande : /keyref. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de uniquekeykit (unicite, voisin), import verifie par importmanifestkit (voisin), inventaire par datacatalogkit (volet 10).

### 1525. uniquekeykit

Contenu : UniqueKey (data/core/unique_key.gd) : cles uniques : unicite, collisions de cles, resolution, rapport.
TOOLs : uniquekey_decl, uniquekey_check. Commande : /uniquekey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keyrefkit (references, voisin), import verifie par importmanifestkit (voisin), inventaire par datacatalogkit (volet 10).

### 1526. indexplankit

Contenu : IndexPlan (data/core/index_plan.gd) : plan de creation d'index : champs indexes, cout, densite, rapport.
TOOLs : indexplan_draft, indexplan_report. Commande : /indexplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de searchhubkit (recherche, volet 14), cout par budgetkit (socle), gel par schemafrozekit (voisin).

### 1527. datadiffkit

Contenu : DataDiff (data/tools/data_diff.gd) : differences de donnees : ensembles, contenus, ecart de cles, rapport.
TOOLs : datadiff_run, datadiff_report. Commande : /datadiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (diffs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (arbres, volet 5), configurations par cfgmergkit (volet 11), schemas par schemafrozekit (voisin).

### 1528. schemadocskit

Contenu : SchemaDocs (data/tools/schema_docs.gd) : documentation des schemas : champs, regles, exemples, export, rapport.
TOOLs : schemadocs_gen, schemadocs_report. Commande : /schemadocs. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (docs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (construction, volet 2), exemples par usageexamplekit (volet 4), versions par schemaversionkit (volet 11).

### 1529. enumvalkit

Contenu : EnumVal (data/tools/enum_val.gd) : validation des enumerations : domaines, valeurs, rejets, rapport.
TOOLs : enumval_decl, enumval_check. Commande : /enumval. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (valeur limites), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fieldtypekit (types, voisin), alertes par alertrulekit (volet 8), verification par dataverifykit (volet 11).

### 1530. datadrillkit

Contenu : DataDrill (data/tools/data_drill.gd) : drill des contrats de donnees : cas limites, donnees corrompues, incoherences, rapport.
TOOLs : datadrill_run, datadrill_report. Commande : /datadrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit (bruit, volet 1), risques par riskmapkit (volet 3), schemas par schemafrozekit (voisin).

## Lot 154 (1531-1540) : temps reel — horloges et cadences

### 1531. tickbudgetkit

Contenu : TickBudget (core/time/tick_budget.gd) : budget des ticks : couts par systeme, plafond, ajustement, rapport.
TOOLs : tickbudget_set, tickbudget_report. Commande : /tickbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (socle), cadences par frametimekit (volet 9), physique par physbudgetkit (volet 11).

### 1532. fixedstepkit

Contenu : FixedStep (core/time/fixed_step.gd) : pas de simulation fixe : accumulation, repli, derive, rapport.
TOOLs : fixedstep_set, fixedstep_report. Commande : /fixedstep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas physiques, volet 11), rejeux par physreplaykit (volet 11), horloge par mockclockkit (volet 6).

### 1533. timebankkit

Contenu : TimeBank (core/time/time_bank.gd) : banque de temps : budgets par tache, credits, debits, rapport.
TOOLs : timebank_alloc, timebank_report. Commande : /timebank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (banques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (socle), horloge par mockclockkit (volet 6), plafonds par allocquotakit (volet 4).

### 1534. pausetreekit

Contenu : PauseTree (core/time/pause_tree.gd) : arbre de pauses : groupes, niveaux, reprise, rapport.
TOOLs : pausetree_set, pausetree_resume. Commande : /pausetree. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pauses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de AgentEventBus (evenements, socle), etats par sessionkit (socle), verification par dataverifykit (volet 11).

### 1535. slowmokit

Contenu : SlowMo (core/time/slowmo.gd) : ralenti : facteurs, courbes, repli, rapport.
TOOLs : slowmo_set, slowmo_report. Commande : /slowmo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (factors factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : horloges par mockclockkit (volet 6), pas fixe par fixedstepkit (voisin), budget par tickbudgetkit (voisin).

### 1536. fastforwardkit

Contenu : FastForward (core/time/fast_forward.gd) : avance rapide : facteurs, plafonds, evenements rattrapes, rapport.
TOOLs : fastforward_set, fastforward_report. Commande : /fastforward. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (avances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rejeux par physreplaykit (volet 11), evenements par AgentEventBus (socle), budget par tickbudgetkit (voisin).

### 1537. timerpoolkit

Contenu : TimerPool (core/time/timer_pool.gd) : pool de minuteurs : reservations, priorites, plafonds, rapport.
TOOLs : timerpool_alloc, timerpool_report. Commande : /timerpool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pools factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : reservations par timebankkit (voisin), budget par tickbudgetkit (voisin), horloge par mockclockkit (volet 6).

### 1538. deadlinekit

Contenu : Deadline (core/time/deadline.gd) : echeances : engagements, depassements, rappels, rapport.
TOOLs : deadline_set, deadline_report. Commande : /deadline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echeances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rappels par notifcenterkit (volet 14), alertes par alertrulekit (volet 8), cadences par frametimekit (volet 9).

### 1539. worldclockkit

Contenu : WorldClock (core/time/world_clock.gd) : horloge du monde : cycles, saisons, zones, rapport.
TOOLs : worldclock_set, worldclock_report. Commande : /worldclock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : meteo par weathersimkit (volet 14), horloge par mockclockkit (volet 6), pas fixe par fixedstepkit (voisin).

### 1540. timedrillkit

Contenu : TimeDrill (core/time/time_drill.gd) : drill des horloges : derive, sauts, repetitions, rapport.
TOOLs : timedrill_run, timedrill_report. Commande : /timedrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), derive par qualitytrendkit (volet 9), budgets par tickbudgetkit (voisin).

## Lot 155 (1541-1550) : physique v4 — rayons et capteurs

### 1541. raycastkit

Contenu : Raycast (physics/core/raycast.gd) : rayons : lancers, cibles, distances, rapport.
TOOLs : raycast_fire, raycast_report. Commande : /raycast. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rayons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pickpreciskit (selection longue portee, volet 11), maille par navmeshkit (volet 13), budget par physbudgetkit (volet 11).

### 1542. raybatchkit

Contenu : RayBatch (physics/core/ray_batch.gd) : lots de rayons : priorites, plafonds, cadences, rapport.
TOOLs : raybatch_run, raybatch_report. Commande : /raybatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de raycastkit (rayons simples, voisin), budget par physbudgetkit (volet 11), cadences par frametimekit (volet 9).

### 1543. hitmaskkit

Contenu : HitMask (physics/core/hit_mask.gd) : masques de collision : filtres, cibles, exceptions, rapport.
TOOLs : hitmask_set, hitmask_report. Commande : /hitmask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (masques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pickpreciskit (selection, volet 11), calibrage par sensorcalibkit (voisin), filtres testes par testfuzzkit (volet 1).

### 1544. lineofsightkit

Contenu : LineOfSight (physics/core/line_of_sight.gd) : lignes de vue : geometrie, blocages, distances, rapport.
TOOLs : lineofsight_check, lineofsight_report. Commande : /lineofsight. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de navmeshkit (zones de passage, volet 13), occlusion par sightocclkit (voisin), rayons par raycastkit (voisin).

### 1545. sightocclkit

Contenu : SightOccl (physics/core/sight_occl.gd) : occlusion de vue : volumes, tolerances, cas limites, rapport.
TOOLs : sightoccl_check, sightoccl_report. Commande : /sightoccl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (occlusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lineofsightkit (lignes de vue, voisin), budget par physbudgetkit (volet 11), rayons par raybatchkit (voisin).

### 1546. sensorgridkit

Contenu : SensorGrid (physics/core/sensor_grid.gd) : grille de capteurs : mailles, zones, activations, rapport.
TOOLs : sensorgrid_set, sensorgrid_report. Commande : /sensorgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de navmeshkit (maillage, volet 13), budget par physbudgetkit (volet 11), declencheurs par areatrigkit (voisin).

### 1547. areatrigkit

Contenu : AreaTrig (physics/core/area_trig.gd) : declencheurs de zone : geometries, filtres, evenements, rapport.
TOOLs : areatrig_set, areatrig_report. Commande : /areatrig. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : evenements par AgentEventBus (socle), journal par evlogkit (volet 9), capteurs par sensorgridkit (voisin).

### 1548. sensordebugkit

Contenu : SensorDebug (physics/tools/sensor_debug.gd) : debug des capteurs : lectures, anomalies, vues, rapport.
TOOLs : sensordebug_run, sensordebug_report. Commande : /sensordebug. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lectures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : lectures brutes par uidumpkit (voisin), anomalies par riskmapkit (volet 3), calibrage par sensorcalibkit (voisin).

### 1549. sensorcalibkit

Contenu : SensorCalib (physics/tools/sensor_calib.gd) : calibration des capteurs : decalages, tolerances, essais, rapport.
TOOLs : sensorcalib_run, sensorcalib_report. Commande : /sensorcalib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (essais factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : tolerances par sightocclkit (voisin), essais par testfuzzkit (volet 1), budget par physbudgetkit (volet 11).

### 1550. physdrillkit

Contenu : PhysDrill (physics/tools/phys_drill.gd) : drill physique : rayons, capteurs, cas limites, rapport.
TOOLs : physdrill_run, physdrill_report. Commande : /physdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), regressions par perfregkit (volet 11), budget par physbudgetkit (volet 11).


## Lot 156 (1551-1560) : securite des agents — permissions et garde-fous

### 1551. agentpermkit

Contenu : AgentPerm (ai/safety/agent_perm.gd) : permissions des agents : roles, portees, refus, rapport.
TOOLs : agentperm_set, agentperm_check. Commande : /agentperm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (permissions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policycheckkit (politiques, volet 10), plans par agentplankit (volet 13), etapes par stepverifkit (volet 13).

### 1552. actionquotakit

Contenu : ActionQuota (ai/safety/action_quota.gd) : quotas d'actions : fenetres, plafonds, depassements, rapport.
TOOLs : actionquota_set, actionquota_report. Commande : /actionquota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de allocquotakit (ressources, volet 4), surveillance par ramwatchkit (volet 8), alertes par alertrulekit (volet 8).

### 1553. dangerlistkit

Contenu : DangerList (ai/safety/danger_list.gd) : liste des actions dangereuses : categories, seuils, blocages, rapport.
TOOLs : dangerlist_set, dangerlist_check. Commande : /dangerlist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de degradelibkit (degradation, volet 5), escalade par alertrulekit (volet 8), journal par evlogkit (volet 9).

### 1554. confirmgatekit

Contenu : ConfirmGate (ai/safety/confirm_gate.gd) : portes de confirmation : demandes, decisions, rejeux, rapport.
TOOLs : confirmgate_set, confirmgate_check. Commande : /confirmgate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dangerlistkit (actions dangereuses, voisin), journal par evlogkit (volet 9), rejeux par decisionreplaykit (voisin).

### 1555. promptwallkit

Contenu : PromptWall (ai/safety/prompt_wall.gd) : pare-feu de prompts : filtres, refus, tentatives, rapport.
TOOLs : promptwall_set, promptwall_check. Commande : /promptwall. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (filtres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de privacykit (confidentialite, volet 4), audit par auditprepkit (volet 10), controle par promptcheckkit (voisin).

### 1556. agentundokit

Contenu : AgentUndo (ai/safety/agent_undo.gd) : annulation des actions d'agent : piles, portees, verification, rapport.
TOOLs : agentundo_push, agentundo_run. Commande : /agentundo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (annulations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de undosessionkit (sessions, volet 13), verification par treecomparekit (volet 5), etapes par stepverifkit (volet 13).

### 1557. agentauditkit

Contenu : AgentAudit (ai/safety/agent_audit.gd) : audit des actions d'agent : traces, horodatages, refus, rapport.
TOOLs : agentaudit_run, agentaudit_report. Commande : /agentaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (gouvernance, volet 8), journal par evlogkit (volet 9), decisions par decisionreplaykit (voisin).

### 1558. agentsandboxkit

Contenu : AgentSandbox (ai/safety/agent_sandbox.gd) : bac a sable des agents : environnements restreints, limites, sorties, rapport.
TOOLs : agentsandbox_open, agentsandbox_report. Commande : /agentsandbox. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bacs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de freeauditkit (audit, volet 11), verification par policycheckkit (volet 10), sorties par fileinfokit (voisin).

### 1559. agentguardkit

Contenu : AgentGuard (ai/safety/agent_guard.gd) : garde-fous des agents : plafonds, boucles, refus, rapport.
TOOLs : agentguard_set, agentguard_check. Commande : /agentguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gardes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de watchdogkit (surveillance, volet 2), incidents par incidentkit (volet 9), quotas par actionquotakit (voisin).

### 1560. gatedrillkit

Contenu : GateDrill (ai/safety/gate_drill.gd) : drill des garde-fous : tentatives, contournements, blocages, rapport.
TOOLs : gatedrill_run, gatedrill_report. Commande : /gatedrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), preparation par readinesskit (volet 11), tentatives par testfuzzkit (volet 1).

## Lot 157 (1561-1570) : fichiers v6 — formats de projet et interop

### 1561. projdumpkit

Contenu : ProjDump (fs/core/proj_dump.gd) : export du projet : structure, ressources, metadonnees, rapport.
TOOLs : projdump_run, projdump_report. Commande : /projdump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de portablekit (portabilite, volet 1), inventaire par datacatalogkit (volet 10), rapports par projectreportkit (volet 4).

### 1562. exportmanifestkit

Contenu : ExportManifest (fs/core/export_manifest.gd) : manifestes d'export : contenus, empreintes, versions, verification, rapport.
TOOLs : exportmanifest_build, exportmanifest_check. Commande : /exportmanifest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (manifestes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de packverkit (paquets, volet 11), empreintes par hashguardkit (volet 2), versions par schemaversionkit (volet 11).

### 1563. importmanifestkit

Contenu : ImportManifest (fs/core/import_manifest.gd) : manifestes d'import : contenus attendus, ecarts, rejets, rapport.
TOOLs : importmanifest_check, importmanifest_apply. Commande : /importmanifest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (imports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de restoretestkit (restaurations, volet 4), verification par dataverifykit (volet 11), types par fieldtypekit (voisin).

### 1564. pathnormkit

Contenu : PathNorm (fs/core/path_norm.gd) : normalisation des chemins : separateurs, chemins relatifs, doublons, rapport.
TOOLs : pathnorm_run, pathnorm_report. Commande : /pathnorm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (arbres, volet 5), audits par encauditkit (voisin), import verifie par importmanifestkit (voisin).

### 1565. encauditkit

Contenu : EncAudit (fs/core/enc_audit.gd) : audit des encodages : detection, conversions, pertes, rapport.
TOOLs : encaudit_run, encaudit_report. Commande : /encaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (encodages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de conventions par standardskit (volet 8), verification par dataverifykit (volet 11), garde par bomguardkit (voisin).

### 1566. bomguardkit

Contenu : BomGuard (fs/core/bom_guard.gd) : garde des marques d'ordre des octets : detection, corrections, tolerances, rapport.
TOOLs : bomguard_check, bomguard_strip. Commande : /bomguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (garde factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : encodages par encauditkit (voisin), conventions par standardskit (volet 8), verification par dataverifykit (volet 11).

### 1567. assocmapkit

Contenu : AssocMap (fs/core/assoc_map.gd) : associations de fichiers : mappages, ouvertures, coherence, rapport.
TOOLs : assocmap_set, assocmap_report. Commande : /assocmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (associations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contextmenukit (menus contextuels, volet 4), coherence par standardskit (volet 8), export par projdumpkit (voisin).

### 1568. bigblobkit

Contenu : BigBlob (fs/tools/big_blob.gd) : grands binaires : detection, plafonds, emplacements, rapport.
TOOLs : bigblob_scan, bigblob_report. Commande : /bigblob. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (binaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (socle), inventaire par datacatalogkit (volet 10), performance par perfregkit (volet 11).

### 1569. fileinfokit

Contenu : FileInfo (fs/tools/file_info.gd) : informations de fichiers : types, tailles, dates, empreintes, rapport.
TOOLs : fileinfo_scan, fileinfo_report. Commande : /fileinfo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (informations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : empreintes par hashguardkit (volet 2), inventaire par datacatalogkit (volet 10), encodages par encauditkit (voisin).

### 1570. interopdrillkit

Contenu : InteropDrill (fs/tools/interop_drill.gd) : drill d'interoperabilite : formats melanges, pertes, conversions, rapport.
TOOLs : interopdrill_run, interopdrill_report. Commande : /interopdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (interops factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), verification par dataverifykit (volet 11), risques par riskmapkit (volet 3).

## Lot 158 (1571-1580) : ergonomie clavier — accords, modes et profils

### 1571. chordkeykit

Contenu : ChordKey (input/core/chord_key.gd) : accords de touches : sequences, delais, conflits, rapport.
TOOLs : chordkey_set, chordkey_report. Commande : /chordkey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (accords factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (socle), conflits par keyconflictkit (voisin), profils par keyprofilekit (voisin).

### 1572. leaderkeykit

Contenu : LeaderKey (input/core/leader_key.gd) : touches de commande : prefixes, sequences, aide, rapport.
TOOLs : leaderkey_set, leaderkey_report. Commande : /leaderkey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de quickactionkit (actions, volet 4), aide par keyhintkit (voisin), liaisons par keybindkit (socle).

### 1573. modalkeyskit

Contenu : ModalKeys (input/core/modal_keys.gd) : modes clavier : modes, transitions, indicateurs, rapport.
TOOLs : modalkeys_set, modalkeys_report. Commande : /modalkeys. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (modes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contextmenukit (contextes, volet 4), indicateurs par statusbarkit (socle), conflits par keyconflictkit (voisin).

### 1574. keymapdiffkit

Contenu : KeymapDiff (input/tools/keymap_diff.gd) : differences de plans de touches : liaisons, ecarts, fusion, rapport.
TOOLs : keymapdiff_run, keymapdiff_report. Commande : /keymapdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (diffs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de difftextkit (textes, volet 6), fusion par cfgmergkit (volet 11), liaisons par keybindkit (socle).

### 1575. keyconflictkit

Contenu : KeyConflict (input/tools/key_conflict.gd) : conflits de touches : liaisons multiples, resolutions, rapport.
TOOLs : keyconflict_scan, keyconflict_report. Commande : /keyconflict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conflits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (socle), accords par chordkeykit (voisin), modes par modalkeyskit (voisin).

### 1576. holdrepeatkit

Contenu : HoldRepeat (input/core/hold_repeat.gd) : repetitions a la touche tenue : delais, courbes, plafonds, rapport.
TOOLs : holdrepeat_set, holdrepeat_report. Commande : /holdrepeat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (repetitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cadences par frametimekit (volet 9), plafonds par tickbudgetkit (voisin), liaisons par keybindkit (socle).

### 1577. keyhintkit

Contenu : KeyHint (input/tools/key_hint.gd) : indicateurs de touches : bulles, visibilite, aires, rapport.
TOOLs : keyhint_set, keyhint_report. Commande : /keyhint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (indicateurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11yprofilekit (profils d'accessibilite, volet 13), audit par a11yauditkit (volet 2), modes par modalkeyskit (voisin).

### 1578. keymapportkit

Contenu : KeymapPort (input/tools/keymap_port.gd) : portage de plans de touches : import, conversion, pertes, rapport.
TOOLs : keymapport_run, keymapport_report. Commande : /keymapport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de profileportkit (portages, volet 13), pertes par interopdrillkit (voisin), verification par dataverifykit (volet 11).

### 1579. keyprofilekit

Contenu : KeyProfile (input/core/key_profile.gd) : profils de clavier : contextes, bascules, conservation, rapport.
TOOLs : keyprofile_set, keyprofile_report. Commande : /keyprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de uiprofilekit (profils d'interface, volet 10), etats par sessionkit (socle), portage par keymapportkit (voisin).

### 1580. keydrillkit

Contenu : KeyDrill (input/tools/key_drill.gd) : drill clavier : sequences, cadences, conflits, rapport.
TOOLs : keydrill_run, keydrill_report. Commande : /keydrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), conflits par keyconflictkit (voisin), regressions par perfregkit (volet 11).

## Lot 159 (1581-1590) : tests v10 — integration des kits

### 1581. kitintegkit

Contenu : KitInteg (tests/core/kit_integ.gd) : integration des kits : interfaces, contrats, verification de chainage, rapport.
TOOLs : kitinteg_run, kitinteg_report. Commande : /kitinteg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (integrations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (socle), contrats par standardskit (volet 8), couverture par covergapkit (volet 10).

### 1582. kitcrosskit

Contenu : KitCross (tests/core/kit_cross.gd) : tests croises entre kits : paires, parcours, conflits, rapport.
TOOLs : kitcross_run, kitcross_report. Commande : /kitcross. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (croisements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : charge par loadstepkit (volet 6), couverture par covergapkit (volet 10), risques par riskmapkit (volet 3).

### 1583. ordercheckkit

Contenu : OrderCheck (tests/core/order_check.gd) : ordre d'execution : graphes de dependances, cycles, inversions, rapport.
TOOLs : ordercheck_run, ordercheck_report. Commande : /ordercheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : verification par rapport a la chaine de l'installateur, cycles par riskmapkit (volet 3), etapes par stepverifkit (volet 13).

### 1584. sisokit

Contenu : Siso (tests/core/siso.gd) : tests en espace isole : dossiers temporaires, sorties, nettoyage, rapport.
TOOLs : siso_open, siso_close. Commande : /siso. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (espaces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : fumees par smoketestkit (volet 4), registres par smokeregkit (volet 10), isolement verifie par policycheckkit (volet 10).

### 1585. mockregistrykit

Contenu : MockRegistry (tests/core/mock_registry.gd) : registre des objets factices : inventaire, doublons, coherence, rapport.
TOOLs : mockregistry_add, mockregistry_report. Commande : /mockregistry. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : horloges factices par mockclockkit (volet 6), coherence par standardskit (volet 8), plafonds par flakycapkit (voisin).

### 1586. fixturesharekit

Contenu : FixtureShare (tests/tools/fixture_share.gd) : banque partagee de donnees factices : categories, usages, versions, rapport.
TOOLs : fixtureshare_add, fixtureshare_list. Commande : /fixtureshare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (banques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : gabarits par standardskit (volet 8), versions par schemaversionkit (volet 11), stocks par datacatalogkit (volet 10).

### 1587. testmatrixkit

Contenu : TestMatrix (tests/tools/test_matrix.gd) : matrice de tests : kits, parcours, trous, rapport.
TOOLs : testmatrix_build, testmatrix_report. Commande : /testmatrix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (matrices factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : couverture par covergapkit (volet 10), derive par qualitytrendkit (volet 9), croises par kitcrosskit (voisin).

### 1588. shardplankit

Contenu : ShardPlan (tests/tools/shard_plan.gd) : plan de repartition des tests : groupes, plafonds, equilibrage, rapport.
TOOLs : shardplan_build, shardplan_report. Commande : /shardplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : charge par loadstepkit (volet 6), cadences par nightlykit (volet 10), budgets par budgetkit (socle).

### 1589. flakycapkit

Contenu : FlakyCap (tests/tools/flaky_cap.gd) : plafond d'instabilite : tests volages, quotas, exclusions, rapport.
TOOLs : flakycap_set, flakycap_report. Commande : /flakycap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de flaketrendkit (tendances, volet 10), derive par qualitytrendkit (volet 9), alertes par alertrulekit (volet 8).

### 1590. integdrillkit

Contenu : IntegDrill (tests/tools/integ_drill.gd) : drill d'integration : parcours multi-kits, cas limites, rapport.
TOOLs : integdrill_run, integdrill_report. Commande : /integdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drills factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : fumees par smoketestkit (volet 4), registres par smokeregkit (volet 10), croises par kitcrosskit (voisin).

## Lot 160 (1591-1600) : gouvernance — bilan des 1600

### 1591. trimrevkit

Contenu : TrimRev (gov/core/trim_rev.gd) : revues d'epuration : monolithes inactifs, doublons, suppressions, rapport.
TOOLs : trimrev_run, trimrev_report. Commande : /trimrev. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (revues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de maintkit (maintenance, volet 3), dette par debttrackerkit (volet 3), audits par govauditkit (volet 8).

### 1592. kpiboardkit

Contenu : KpiBoard (gov/core/kpi_board.gd) : tableau des indicateurs : metriques, jauges, seuils, rapport.
TOOLs : kpiboard_set, kpiboard_report. Commande : /kpiboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : metriques par metricdashkit (volet 13), series par timeserieskit (volet 8), alertes par alertrulekit (volet 8).

### 1593. decisionreplaykit

Contenu : DecisionReplay (gov/core/decision_replay.gd) : rejeu des decisions : contexte, options, criteres, rapport.
TOOLs : decisionreplay_run, decisionreplay_report. Commande : /decisionreplay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rejeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rejeux physiques par physreplaykit (volet 11), etapes par stepverifkit (volet 13), criteres par criteriakit (volet 7).

### 1594. govmetricskit

Contenu : GovMetrics (gov/core/gov_metrics.gd) : metriques de gouvernance : cadences, conformite, ecarts, rapport.
TOOLs : govmetrics_run, govmetrics_report. Commande : /govmetrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (metriques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : conformite par criteriakit (volet 7), audits par govauditkit (volet 8), series par timeserieskit (volet 8).

### 1595. stewardcalkit

Contenu : StewardCal (gov/core/steward_cal.gd) : calendrier de gardiennage : roulements, missions, rappels, rapport.
TOOLs : stewardcal_set, stewardcal_report. Commande : /stewardcal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (calendriers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cadences par reviewcadencekit (volet 8), rappels par notifcenterkit (volet 14), horloges par mockclockkit (volet 6).

### 1596. chartersynckit

Contenu : CharterSync (gov/tools/charter_sync.gd) : synchronisation de la charte : clauses, amendements, diffusion, rapport.
TOOLs : chartersync_run, chartersync_report. Commande : /chartersync. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (synchronisations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : regles par standardskit (volet 8), versions par schemaversionkit (volet 11), conformite par criteriakit (volet 7).

### 1597. risktrendkit

Contenu : RiskTrend (gov/tools/risk_trend.gd) : tendances des risques : registres, scores, derive, rapport.
TOOLs : risktrend_run, risktrend_report. Commande : /risktrend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tendances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : registres par riskregkit (volet 8), etats par riskmapkit (volet 3), derive par qualitytrendkit (volet 9).

### 1598. debtburnkit

Contenu : DebtBurn (gov/tools/debt_burn.gd) : reduction de la dette technique : plans, quotas, progression, rapport.
TOOLs : debtburn_set, debtburn_report. Commande : /debtburn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reductions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : dette par debttrackerkit (volet 3), budgets par budgetkit (socle), cadences par reviewcadencekit (volet 8).

### 1599. altitudekit

Contenu : Altitude (gov/tools/altitude.gd) : panorama des 1600 monolithes : repartition, couverture, cumuls, rapport.
TOOLs : altitude_build, altitude_report. Commande : /altitude. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (panoramas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rapports par projectreportkit (volet 4), sommets par apexkit (volet 13), criteres par criteriakit (volet 7).

### 1600. continuumkit

Contenu : Continuum (gov/tools/continuum.gd) : continuite du savoir : archivage, transmission, suites ouvertes, rapport.
TOOLs : continuum_run, continuum_report. Commande : /continuum. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (continuite factice), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de transmissionkit (transmission, volet 10), suites par nextgenkit (volet 10), archives par backuprotakit (volet 2).