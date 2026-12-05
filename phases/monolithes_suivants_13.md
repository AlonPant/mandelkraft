# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 13 (1201 a 1300)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000), volet 11 (1001 a 1100) et volet 12 (1101 a 1200). Troisieme volet post-millier : ces 100 monolithes (1201 a 1300, lots 121 a 130) poursuivent le programme apres-1200 confirme par Jules : accessibilite v2 (confort et assistance), localisation v3 (texte et formats), editeur de niveaux v2 (construction du monde), simulation antigravite v2 (champs et forces), plugins et extensions utilisateur, observabilite locale (tableaux de bord), IA locale v12 (agents multi-etapes), templates et demarrage de projets, performance v3 (profiling avance) et gouvernance de longevite. A construire UNIQUEMENT apres la completetion totale des volets 1 a 12, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1200 noms des volets 1 a 12 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.
## Instructions communes de developpement (valables pour les 100)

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 12 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, iosprepkit, worldenvkit, meshlodkit, texcompkit, multiselectkit, gizmotoolkit, undosessionkit, juliaanimkit, raymarchkit, audiomixkit, saveguardkit, profileportkit, ollamalifekit, modelgardenkit, inferbudgetkit, releasecertkit, goreadinesskit, zenithkit, avenirkit, criteriakit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 121 (1201-1210) : accessibilite v2 — confort et assistance

### 1201. subtitlekit

Contenu : Subtitle (ai/tools/subtitle.gd) : sous-titres : extraction des dialogues, style et position, langues, rapport de couverture.
TOOLs : subtitle_set, subtitle_report. Commande : /subtitle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sous-titres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de readaloudkit (lecture vocale) par l'ecrit, langues par i18npackkit, rendu par hudlayerkit.

### 1202. narratorkit

Contenu : Narrator (ai/tools/narrator.gd) : narration d'interface : description des menus et actions, file d'attente des annonces, vitesse, rapport.
TOOLs : narrator_say, narrator_report. Commande : /narrator. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (annonces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de screenreadkit et readaloudkit par la narration contextuelle, voies par audioroutekit, reglages par parampanelkit.

### 1203. touchtargetkit

Contenu : TouchTarget (ai/core/touch_target.gd) : tailles de cible : zones minimales par action, marges entre cibles, audit des petits boutons, rapport.
TOOLs : touchtarget_audit, touchtarget_set. Commande : /touchtarget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cibles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de touchgesturekit (gestes) par la taille des cibles, mise en page par panelayoutkit, densite par densitykit.

### 1204. highcontrastkit

Contenu : HighContrast (ai/tools/high_contrast.gd) : theme a contraste eleve : palettes validees, bordures marquees, focus visible, rapport de contraste.
TOOLs : highcontrast_set, highcontrast_report. Commande : /highcontrast. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contrastkit (reglages) par un theme complet, palettes par colorscalekit, focus par focusringkit.

### 1205. onehandkit

Contenu : OneHand (ai/core/one_hand.gd) : mode une main : portee des actions, zones de pouce, remap propose, rapport.
TOOLs : onehand_set, onehand_report. Commande : /onehand. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (raccourcis) par l'ergonomie tactile, gestes par touchgesturekit, cartes par touchmapkit.

### 1206. autopausekit

Contenu : Autopause (ai/core/auto_pause.gd) : pause automatique : perte de focus, casque deconnecte, inactivite declaree, reprise confirmee, rapport.
TOOLs : autopause_set, autopause_report. Commande : /autopause. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focuslockkit (attention) par la pause, evenements par AgentEventBus, journal par evlogkit.

### 1207. a11yprofilekit

Contenu : A11yProfile (ai/core/a11y_profile.gd) : profils d'accessibilite : presets confort, vision, motricite, auditifs, export et partage local.
TOOLs : a11yprofile_set, a11yprofile_export. Commande : /a11yprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : rassemble les reglages de colblindkit, dysfontkit, resteyekit et motionlesskit en profils, stockage par uiprofilekit, export par profileportkit.

### 1208. assistaimkit

Contenu : AssistAim (ai/core/assist_aim.gd) : assistance de visee : aimantage reglable, ralentissement pres de la cible, plafonds, rapport.
TOOLs : assistaim_set, assistaim_report. Commande : /assistaim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reglages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pickpreciskit (precision de picking) par la visee assistee, entree par inputkit, mesures par frametimekit.

### 1209. photosenskit

Contenu : Photosens (ai/tools/photosens.gd) : photosensibilite : audit des flashs et clignotements, seuils de frequence, lissage propose, rapport.
TOOLs : photosens_audit, photosens_set. Commande : /photosens. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (effets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de motionlesskit (mouvement) par la lumiere, effets par postchainkit, budgets par shaderbudgetkit.

### 1210. a11ydrillkit

Contenu : A11yDrill (ai/tools/a11y_drill.gd) : drill accessibilite : parcours clavier seul, lecteur seul, contraste eleve, rapport d'ecarts.
TOOLs : a11ydrill_run, a11ydrill_report. Commande : /a11ydrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de mobiledrillkit et audiodrillkit, parcours par walkthroughkit, ecarts par riskmapkit.

## Lot 122 (1211-1220) : localisation v3 — texte et formats

### 1211. pluralrulekit

Contenu : PluralRule (ai/tools/plural_rule.gd) : pluriels : regles par langue, categories, test des cles, rapport.
TOOLs : pluralrule_set, pluralrule_test. Commande : /pluralrule. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de i18nkit (cles fr/en) par les pluriels, langues par i18npackkit, glossaire par glossarykit.

### 1212. datefmtkit

Contenu : DateFmt (ai/tools/date_fmt.gd) : dates et heures : formats par langue, fuseaux affiches, durees relatives, rapport.
TOOLs : datefmt_set, datefmt_report. Commande : /datefmt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de numstylekit (nombres) par les dates, horloge injectable selon les conventions, tests par mockclockkit.

### 1213. rtlguardkit

Contenu : RtlGuard (ai/tools/rtl_guard.gd) : ecritures de droite a gauche : miroir des mises en page, melanges de directions, audit, rapport.
TOOLs : rtlguard_audit, rtlguard_set. Commande : /rtlguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mises en page factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de responsivekit (mises en page) par le miroir, panneaux par panelayoutkit, audit par layoutlockkit.

### 1214. fontsubsetkit

Contenu : FontSubset (ai/tools/font_subset.gd) : sous-ensembles de polices : caracteres reels utilises, tailles de fichiers, rapport.
TOOLs : fontsubset_build, fontsubset_report. Commande : /fontsubset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dysfontkit (lisibilite) par le poids des polices, tailles par packverkit, polices declarees par standardskit.

### 1215. translmemkit

Contenu : TranslMem (ai/tools/transl_mem.gd) : memoire de traduction : segments traduits, correspondances exactes et partielles, reutilisation locale, rapport.
TOOLs : translmem_add, translmem_lookup. Commande : /translmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (segments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glossarykit (glossaire) par la memoire de segments, recherche par ftindexkit, stockage local user:// selon les conventions.

### 1216. pseudolockit

Contenu : Pseudolock (ai/tools/pseudolock.gd) : pseudo-localisation : chaines allongees, accents factices, marqueurs, detection des chaines non passees par i18nkit, rapport.
TOOLs : pseudolock_run, pseudolock_report. Commande : /pseudolock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de i18nkit par la detection des chaines dures, audit par locqauditkit (voisin), garde par utfguardkit.

### 1217. locqauditkit

Contenu : LocQAudit (ai/tools/locq_audit.gd) : audit de localisation : cles manquantes, non traduites, trop longues, incoherentes, rapport.
TOOLs : locqaudit_run, locqaudit_report. Commande : /locqaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de i18npackkit (paquets) par la qualite, incoherences par glossarykit, longueur par pseudolockit (voisin).

### 1218. termbasekit

Contenu : Termbase (ai/tools/term_base.gd) : base de termes : termes du domaine, interdits, preferes, controle des traductions, rapport.
TOOLs : termbase_set, termbase_check. Commande : /termbase. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (termes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glossarykit (glossaire general) par les termes du projet, controle par spellkit, partage par locexportkit.

### 1219. locafmtkit

Contenu : LocaFmt (ai/tools/loca_fmt.gd) : formats localises : nombres, listes, unites, rapports.
TOOLs : locafmt_set, locafmt_report. Commande : /locafmt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de numstylekit (nombres) et datefmtkit (voisin, dates) par les listes et unites, affichage par uicopykit.

### 1220. locadrillkit

Contenu : LocaDrill (ai/tools/loca_drill.gd) : drill localisation : langue longue, ecriture de droite a gauche, pluriels massifs, jeux de caracteres, rapport d'ecarts.
TOOLs : locadrill_run, locadrill_report. Commande : /locadrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de mobiledrillkit et a11ydrillkit (voisin), jeux par fixturekit, ecarts par riskmapkit.

## Lot 123 (1221-1230) : editeur de niveaux v2 — construction du monde

### 1221. tilemapkit

Contenu : Tilemap (ai/tools/tilemap.gd) : tuiles : palettes de tuiles, autotuiles, collisions par couche, rapport.
TOOLs : tilemap_set, tilemap_report. Commande : /tilemap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de snapgridkit (grille) par le pavage, palettes par palettizekit, assets par atlaspackkit.

### 1222. terrainsculptkit

Contenu : TerrainSculpt (ai/tools/terrain_sculpt.gd) : terrain : sculpture par pinceaux, hauteurs, couches de textures, rapport.
TOOLs : terrainsculpt_sculpt, terrainsculpt_report. Commande : /terrainsculpt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reliefs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de noise2dkit (bruit) par la sculpture, textures par texcompkit, detail par meshlodkit.

### 1223. propplacerkit

Contenu : PropPlacer (ai/tools/prop_placer.gd) : props : placement par pinceaux, densite, seeds, variations, rapport.
TOOLs : propplacer_place, propplacer_report. Commande : /propplacer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (placements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de objectspawnkit (apparition) par le placement decoratif, grain par noise2dkit, budgets par nodebudgetkit.

### 1224. levelgridkit

Contenu : LevelGrid (ai/core/level_grid.gd) : grille de niveau : cellules, connexions, zones logiques, validation, rapport.
TOOLs : levelgrid_set, levelgrid_check. Commande : /levelgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de snapgridkit (aimantation) par la logique de grille, zones par gravzonekit, validation par leveltestkit (voisin).

### 1225. spawnmarkerkit

Contenu : SpawnMarker (ai/tools/spawn_marker.gd) : marqueurs : points d'apparition, conditions, plafonds, rapport.
TOOLs : spawnmarker_set, spawnmarker_report. Commande : /spawnmarker. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (marqueurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de objectspawnkit (appareils) par les marqueurs, conditions par triggerkit, plafonds par nodebudgetkit.

### 1226. navmeshkit

Contenu : Navmesh (ai/tools/navmesh.gd) : navigation : maillage de navigation, couts, zones interdites, rapport.
TOOLs : navmesh_build, navmesh_report. Commande : /navmesh. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (maillages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pathfindkit (traces de graphes) par la navigation 3D, graphes par graphstorekit, visualisation sur le principe de gravdebugkit.

### 1227. leveltestkit

Contenu : LevelTest (ai/tools/level_test.gd) : test de niveau : parcours automatique, checkpoints, temps cibles, rapport.
TOOLs : leveltest_run, leveltest_report. Commande : /leveltest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenecleankit (proprete) par le test de jouabilite, parcours par actionreplaykit, budgets par scenebudgetkit.

### 1228. biomedrawkit

Contenu : BiomeDraw (ai/tools/biome_draw.gd) : biomes : zones climatiques, transitions, palettes, grain, rapport.
TOOLs : biomedraw_set, biomedraw_report. Commande : /biomedraw. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (biomes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de noise2dkit (bruit) par les biomes, palettes par palettizekit, rendu par worldenvkit.

### 1229. levelversionkit

Contenu : LevelVersion (ai/tools/level_version.gd) : versions de niveau : instantanes, differences de cellules, retour arriere, rapport.
TOOLs : levelversion_save, levelversion_diff. Commande : /levelversion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de undosessionkit (annulation) par l'historique long, differences par treecomparekit, stockage par coldstorekit.

### 1230. leveldrillkit

Contenu : LevelDrill (ai/tools/level_drill.gd) : drill niveaux : generation massive, validation de grilles, temps de chargement, rapport.
TOOLs : leveldrill_run, leveldrill_report. Commande : /leveldrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (generations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit et mobiledrillkit, chargement par sceneloadkit, budgets par scenebudgetkit.

## Lot 124 (1231-1240) : simulation antigravite v2 — champs et forces

### 1231. gravpaintkit

Contenu : GravPaint (ai/tools/grav_paint.gd) : peinture de gravite : pinceaux de champs, intensites, fusion, rapport.
TOOLs : gravpaint_paint, gravpaint_report. Commande : /gravpaint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pinceaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravfieldkit (champs) par l'edition, zones par gravzonekit, debug par gravdebugkit.

### 1232. gravitywellkit

Contenu : GravityWell (ai/core/gravity_well.gd) : puits de gravite : attracteurs ponctuels, orbites, plafonds de force, rapport.
TOOLs : gravitywell_set, gravitywell_report. Commande : /gravitywell. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (puits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravfieldkit (champs continus) par les puits, attracteurs du cahier des charges, budgets par physbudgetkit.

### 1233. orbitstabkit

Contenu : OrbitStab (ai/core/orbit_stab.gd) : stabilite d'orbite : integration, derive, corrections douces, rapport.
TOOLs : orbitstab_run, orbitstab_report. Commande : /orbitstab. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (orbites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physstepkit (pas de simulation) par l'orbite, mesures par frametimekit, rejeux par physreplaykit.

### 1234. masseditkit

Contenu : MassEdit (ai/tools/mass_edit.gd) : masses : edition en lot, centre de masse, equilibre, rapport.
TOOLs : massedit_set, massedit_report. Commande : /massedit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (masses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rigidauditkit (audit des corps) par l'edition de masse, budgets par physbudgetkit, annulation par undosessionkit.

### 1235. thrustmodelkit

Contenu : ThrustModel (ai/core/thrust_model.gd) : poussee : impulsions, carburant declare, couples, rapport.
TOOLs : thrustmodel_set, thrustmodel_report. Commande : /thrustmodel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (impulsions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de draginertkit (inertie) par la poussee, mouvement dans _physics_process selon le cahier des charges, budgets par physbudgetkit.

### 1236. tidalforcekit

Contenu : TidalForce (ai/core/tidal_force.gd) : forces de maree : gradients, seuils de rupture, effets visuels, rapport.
TOOLs : tidalforce_set, tidalforce_report. Commande : /tidalforce. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gradients factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravitywellkit (voisin, puits) par les gradients, champs par gravfieldkit, effets par gravdistortkit.

### 1237. dampingfieldkit

Contenu : DampingField (ai/core/damping_field.gd) : amortissement : zones visqueuses, freinage doux, plafonds, rapport.
TOOLs : dampingfield_set, dampingfield_report. Commande : /dampingfield. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravzonekit (zones) par l'amortissement, pas de simulation par physstepkit, budgets par physbudgetkit.

### 1238. fieldblendkit

Contenu : FieldBlend (ai/tools/field_blend.gd) : melange de champs : ponderations, transitions, priorites, rapport.
TOOLs : fieldblend_set, fieldblend_report. Commande : /fieldblend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (melanges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravpaintkit (voisin, pinceaux) par la fusion, priorites par prioqueuekit, debug par gravdebugkit.

### 1239. escapevelkit

Contenu : EscapeVel (ai/tools/escape_vel.gd) : vitesse de liberation : calculs par puits, seuils, tests de sortie, rapport.
TOOLs : escapevel_calc, escapevel_report. Commande : /escapevel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravitywellkit (voisin, puits) par les seuils de sortie, calculs par statmath, tests par leveltestkit (voisin).

### 1240. gravdrillkit

Contenu : GravDrill (ai/tools/grav_drill.gd) : drill antigravite : scenes de charge, milliers de corps, chutes de FPS, rapport.
TOOLs : gravdrill_run, gravdrill_report. Commande : /gravdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physreplaykit (rejeux) par la charge, drills sur le principe de loopdrillkit, budgets par physbudgetkit.

## Lot 125 (1241-1250) : plugins et extensions utilisateur

### 1241. pluginloaderkit

Contenu : PluginLoader (ai/tools/plugin_loader.gd) : chargeur de plugins : decouverte locale, chargement differe, erreurs isolees, rapport.
TOOLs : pluginloader_load, pluginloader_report. Commande : /pluginloader. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plugins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentcorekit (TOOLs internes) par les plugins externes, gardes par ResourceLoader.exists selon les conventions, journal par evlogkit.

### 1242. plugpermkit

Contenu : PlugPerm (ai/tools/plug_perm.gd) : permissions de plugins : capacites declarees, consentement, revocation, rapport.
TOOLs : plugperm_set, plugperm_report. Commande : /plugperm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (permissions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de permrolekit (roles) par les plugins, murs par writewallkit et netwallkit, consentement par consentkit.

### 1243. plugapikit

Contenu : PlugApi (ai/tools/plug_api.gd) : API de plugins : surface stable, versionnee, erreurs codees, rapport.
TOOLs : plugapi_desc, plugapi_check. Commande : /plugapi. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (surfaces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de protocolkit (protocole interne) par l'API de plugins, versions par toolversionkit, erreurs par toolerrorcodekit.

### 1244. plugregistrykit

Contenu : PlugRegistry (ai/tools/plug_registry.gd) : registre local : catalogue installe, signatures, dependances, rapport.
TOOLs : plugregistry_add, plugregistry_report. Commande : /plugregistry. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (catalogues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pluginloaderkit (voisin, chargement) par le registre, integrite par hashguardkit, dependances par depgraphkit.

### 1245. plugversionkit

Contenu : PlugVersion (ai/tools/plug_version.gd) : versions de plugins : compatibilite, migrations, retour arriere, rapport.
TOOLs : plugversion_set, plugversion_migrate. Commande : /plugversion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de versionlockkit (verrou projet) par les plugins, matrices par compatmatrixkit, migrations par migrunnerkit.

### 1246. plugconflictkit

Contenu : PlugConflict (ai/tools/plug_conflict.gd) : conflits de plugins : doublons de TOOLs, collisions de noms, arbitrage, rapport.
TOOLs : plugconflict_scan, plugconflict_report. Commande : /plugconflict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conflits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de toolaliaskit (alias) par l'arbitrage, detection par tooldiffkit, regles par agentruleskit.

### 1247. plugsandboxkit

Contenu : PlugSandbox (ai/tools/plug_sandbox.gd) : bac a sable : quotas de plugins, interdictions, plafonds de temps, rapport.
TOOLs : plugsandbox_set, plugsandbox_report. Commande : /plugsandbox. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de isolationkit (isolation) par les plugins, quotas par allocquotakit, plafonds par timeboxkit.

### 1248. plugguidekit

Contenu : PlugGuide (ai/tools/plug_guide.gd) : guide de plugins : gabarits, checklist de qualite, exemples, rapport.
TOOLs : plugguide_build, plugguide_report. Commande : /plugguide. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (guides factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contribguidekit (contribution) par le guide de plugins, gabarits par usageexamplekit, docs par docsbuildkit.

### 1249. plugtemplatekit

Contenu : PlugTemplate (ai/tools/plug_template.gd) : gabarits de plugins : squelettes, tests inclus, conventions, rapport.
TOOLs : plugtemplate_new, plugtemplate_report. Commande : /plugtemplate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (squelettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de workspacetplkit (espaces de travail) par les plugins, squelettes sur le principe de refsmakit, tests par testkit.

### 1250. plugdrillkit

Contenu : PlugDrill (ai/tools/plug_drill.gd) : drill plugins : plugins factices, crash isole, quotas franchis, rapport.
TOOLs : plugdrill_run, plugdrill_report. Commande : /plugdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pannes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit et mobiledrillkit, pannes par faultinjectkit, rapports par nightreportkit.

## Lot 126 (1251-1260) : observabilite locale — tableaux de bord

### 1251. metricdashkit

Contenu : MetricDash (ai/tools/metric_dash.gd) : tableau de metriques : tuiles, seuils, couleurs d'alerte, rafraichissement, rapport.
TOOLs : metricdash_set, metricdash_report. Commande : /metricdash. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tuiles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statscenterkit (statistiques) par le tableau, series par timeserieskit, seuils par alertrulekit.

### 1252. logquerykit

Contenu : LogQuery (ai/tools/log_query.gd) : requetes de journal : filtres, plages, compteurs, export, rapport.
TOOLs : logquery_run, logquery_export. Commande : /logquery. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (requetes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (evenements) par la requete, masquage par logmaskkit, retention par logretentionkit.

### 1253. traceflowkit

Contenu : TraceFlow (ai/tools/trace_flow.gd) : traces : spans par tache, durees, parents, goulots, rapport.
TOOLs : traceflow_start, traceflow_report. Commande : /traceflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loopmetricskit (boucle) par les traces, durees par spankit, goulots par hotspotkit (voisin).

### 1254. healthboardkit

Contenu : HealthBoard (ai/tools/health_board.gd) : sante du systeme : voyants par domaine, historique, alertes, rapport.
TOOLs : healthboard_set, healthboard_report. Commande : /healthboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (voyants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de healthscorekit (score) par le tableau, score par healthscorekit, alertes par alertrulekit.

### 1255. counterregkit

Contenu : CounterReg (ai/core/counter_reg.gd) : compteurs : registre central, unites, plafonds, export, rapport.
TOOLs : counterreg_add, counterreg_export. Commande : /counterreg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (compteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (budgets) par les compteurs, series par metricstorekit, export par datadumpkit.

### 1256. eventcorrelkit

Contenu : EventCorrel (ai/tools/event_correl.gd) : correlation d'evenements : fenetres, motifs, causes probables, rapport.
TOOLs : eventcorrel_run, eventcorrel_report. Commande : /eventcorrel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (correlations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evlogkit (journal) par la correlation, fenetres par aggwindowkit, causes par incidentkit.

### 1257. usageboardkit

Contenu : UsageBoard (ai/tools/usage_board.gd) : usage local : fonctionnalites appelees, frequences, tendances, rapport.
TOOLs : usageboard_set, usageboard_report. Commande : /usageboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (usages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statscenterkit (stats) par l'usage, tendances par trendkit, respect de la vie privee par privacykit.

### 1258. perfboardkit

Contenu : PerfBoard (ai/tools/perf_board.gd) : tableau de performance : FPS, memoire, disque, VRAM, rapport.
TOOLs : perfboard_set, perfboard_report. Commande : /perfboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (mesures) par le tableau, gardes par cpuguardkit et ramwatchkit, VRAM par vramwatchkit.

### 1259. alertboardkit

Contenu : AlertBoard (ai/tools/alert_board.gd) : tableau d'alertes : file, severites, acquittement, historique, rapport.
TOOLs : alertboard_set, alertboard_report. Commande : /alertboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (alertes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de alertrulekit (regles) par le suivi, severites par riskmapkit, historique par timeserieskit.

### 1260. obsdrillkit

Contenu : ObsDrill (ai/tools/obs_drill.gd) : drill observabilite : pannes simulees, alertes attendues, delais de detection, rapport.
TOOLs : obsdrill_run, obsdrill_report. Commande : /obsdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pannes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de netdrillkit et breachdrillkit, pannes par faultinjectkit, detection par watchdogkit.

## Lot 127 (1261-1270) : IA locale v12 — agents multi-etapes

### 1261. agentplankit

Contenu : AgentPlan (ai/core/agent_plan.gd) : plans d'agent : etapes, preconditions, livrables, points de controle, rapport.
TOOLs : agentplan_set, agentplan_report. Commande : /agentplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goalstackkit (objectifs) par les plans executables, etapes par subtaskkit, controle par criteriakit.

### 1262. subgoalkit

Contenu : SubGoal (ai/core/sub_goal.gd) : sous-objectifs : decoupe, dependances, plafonds, rapport.
TOOLs : subgoal_split, subgoal_report. Commande : /subgoal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (decoupes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goalstackkit (pile) par la decoupe, dependances par depgraphkit, plafonds par wipguardkit.

### 1263. stepverifkit

Contenu : StepVerif (ai/core/step_verif.gd) : verification d'etape : criteres de sortie, preuves, refus de passer, rapport.
TOOLs : stepverif_check, stepverif_report. Commande : /stepverif. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de verifierkit (sorties de modele) par les etapes, criteres par criteriakit, preuves par evidencekit.

### 1264. backtrackkit

Contenu : Backtrack (ai/core/backtrack.gd) : retour arriere d'agent : points de reprise, etats sauvegardes, plafond de tentatives, rapport.
TOOLs : backtrack_mark, backtrack_restore. Commande : /backtrack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reprises factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retrydiverskit (reessais) par la remontee d'etats, points par resumepointkit, plafonds par retrycapkit.

### 1265. agentscratchkit

Contenu : AgentScratch (ai/core/agent_scratch.gd) : brouillon d'agent : notes de travail, purge automatique, plafonds, rapport.
TOOLs : agentscratch_note, agentscratch_purge. Commande : /agentscratch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (notes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scratchpadkit (notes) par le brouillon d'agent, purge par userpurgekit, plafonds par ctxbudgetkit.

### 1266. toolseqkit

Contenu : ToolSeq (ai/core/tool_seq.gd) : sequences d'outils : chaines declarees, reessais, echeances, rapport.
TOOLs : toolseq_set, toolseq_run. Commande : /toolseq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de toolgraphkit (graphe) par les sequences lineaires, echeances par timeoutlibkit, reessais par retrycapkit.

### 1267. agentpausekit

Contenu : AgentPause (ai/core/agent_pause.gd) : pause d'agent : points de pause, reprise confirmee, etat fige, rapport.
TOOLs : agentpause_set, agentpause_resume. Commande : /agentpause. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pauses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de interruptkit (interruptions) par la pause propre, etat par memsnapshotkit, reprise par resumepointkit.

### 1268. stepguardkit

Contenu : StepGuard (ai/core/step_guard.gd) : garde d'etapes : budgets par etape, boucles detectees, coupure, rapport.
TOOLs : stepguard_set, stepguard_check. Commande : /stepguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gardes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loopguardkit (boucles) par les etapes, budgets par promptbudgetkit, coupure par paceguardkit.

### 1269. agenttracekit

Contenu : AgentTrace (ai/tools/agent_trace.gd) : trace d'agent : decisions, outils appeles, durees, export, rapport.
TOOLs : agenttrace_start, agenttrace_export. Commande : /agenttrace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crewlogkit (equipes) par la trace individuelle, export par datadumpkit, durees par traceflowkit (voisin).

### 1270. agentdrillkit

Contenu : AgentDrill (ai/tools/agent_drill.gd) : drill d'agents : taches factices, echecs injectes, reprises, rapport.
TOOLs : agentdrill_run, agentdrill_report. Commande : /agentdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (taches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit et netdrillkit, echecs par faultinjectkit, reprises par stallrecoverkit.

## Lot 128 (1271-1280) : templates et demarrage de projets

### 1271. projtemplatekit

Contenu : ProjTemplate (ai/tools/proj_template.gd) : gabarits de projet : arborescences, autoloads, presets, rapport.
TOOLs : projtemplate_new, projtemplate_report. Commande : /projtemplate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de workspacetplkit (espaces de travail) par les projets, socle par la base v6.57, presets par exportkit.

### 1272. starterpackkit

Contenu : StarterPack (ai/tools/starter_pack.gd) : pack de demarrage : scene de base, camera, HUD minimal, rapport.
TOOLs : starterpack_build, starterpack_report. Commande : /starterpack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (packs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenehierarkit (hierarchies) par le pack, HUD par hudlayerkit, camera par camrigkit.

### 1273. templatelibkit

Contenu : TemplateLib (ai/tools/template_lib.gd) : bibliotheque de gabarits : catalogue local, tags, recherche, rapport.
TOOLs : templatelib_add, templatelib_search. Commande : /templatelib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (catalogues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de projtemplatekit (voisin, gabarits) par le catalogue, recherche par ftindexkit, tags sur le principe de memtagkit.

### 1274. scaffoldkit

Contenu : Scaffold (ai/tools/scaffold.gd) : echafaudage : generation d'un kit vide conforme, tests inclus, rapport.
TOOLs : scaffold_new, scaffold_check. Commande : /scaffold. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (squelettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de refsmakit (referentiels) par l'echafaudage, conventions des instructions communes, tests par testkit.

### 1275. initwizardkit

Contenu : InitWizard (ai/tools/init_wizard.gd) : assistant d'initialisation : questions locales, choix de gabarit, resume, rapport.
TOOLs : initwizard_run, initwizard_report. Commande : /initwizard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (assistants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de wizardkit (assistants) par l'initialisation, gabarits par projtemplatekit (voisin), validation par buildprecheckkit.

### 1276. samplebankkit

Contenu : SampleBank (ai/tools/sample_bank.gd) : banque d'exemples : mini-scenes, scripts types, licences, rapport.
TOOLs : samplebank_add, samplebank_report. Commande : /samplebank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exemples factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de usageexamplekit (exemples d'usage) par les scenes, licences par licensekit, catalogue par templatelibkit (voisin).

### 1277. demoprojectkit

Contenu : DemoProject (ai/tools/demo_project.gd) : projet de demonstration : scene fractale, antigravite, HUD, rapport.
TOOLs : demoproject_build, demoproject_report. Commande : /demoproject. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : vitrine du projet, antigravite par gravzonekit et gravfieldkit, fractales par fractallookit, HUD par hudlayerkit.

### 1278. starterdocskit

Contenu : StarterDocs (ai/tools/starter_docs.gd) : docs de demarrage : premier lancement, premiers pas, depannage, rapport.
TOOLs : starterdocs_build, starterdocs_report. Commande : /starterdocs. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (docs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de userguidekit (guide) par le demarrage, docs par docsbuildkit, faq par supportfaqkit.

### 1279. tplversionkit

Contenu : TplVersion (ai/tools/tpl_version.gd) : versions de gabarits : changelog, compatibilite, migration, rapport.
TOOLs : tplversion_set, tplversion_migrate. Commande : /tplversion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemaversionkit (schemas) par les gabarits, migrations par migrunnerkit, compatibilite par compatmatrixkit.

### 1280. tpldrillkit

Contenu : TplDrill (ai/tools/tpl_drill.gd) : drill gabarits : generation massive, conformite, temps, rapport.
TOOLs : tpldrill_run, tpldrill_report. Commande : /tpldrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (generations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : drills sur le principe de loopdrillkit, conformite par standardskit, temps par measurekit.

## Lot 129 (1281-1290) : performance v3 — profiling avance

### 1281. profmarkkit

Contenu : ProfMark (ai/tools/prof_mark.gd) : marques de profil : zones nommees, cumuls, percentiles, rapport.
TOOLs : profmark_mark, profmark_report. Commande : /profmark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (frames) par les zones, percentiles par statmath, series par timeserieskit.

### 1282. hotspotkit

Contenu : HotSpot (ai/tools/hotspot.gd) : points chauds : fonctions les plus couteuses, tendances, suspects, rapport.
TOOLs : hotspot_rank, hotspot_report. Commande : /hotspot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (classements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cyclokit (complexite) par le cout reel, tendances par regresstrendkit, suspects par riskmapkit.

### 1283. alloclivekit

Contenu : AllocLive (ai/tools/alloc_live.gd) : allocations a chaud : pointes par frame, coupables, plafonds, rapport.
TOOLs : alloclive_watch, alloclive_report. Commande : /alloclive. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pointes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de allocspikekit (pointes) par le suivi continu, coupables par gdmemauditkit, plafonds par allocquotakit.

### 1284. gctracekit

Contenu : GcTrace (ai/tools/gc_trace.gd) : traces de collecte : pressions, pauses, cycles, rapport.
TOOLs : gctrace_start, gctrace_report. Commande : /gctrace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gcpressurekit (pression) par la trace, pauses par framegapkit, budgets par budgetkit.

### 1285. drawbatchkit

Contenu : DrawBatch (ai/tools/draw_batch.gd) : lotissement de dessin : fusions proposees, gains estimes, rapport.
TOOLs : drawbatch_plan, drawbatch_report. Commande : /drawbatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de drawcallauditkit (audit) par le lotissement, fusions par meshmergkit, validation par perfregkit.

### 1286. syncpointkit

Contenu : SyncPoint (ai/core/sync_point.gd) : points de synchronisation : attentes explicites, mesures, plafonds, rapport.
TOOLs : syncpoint_set, syncpoint_report. Commande : /syncpoint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (points factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de threadauditkit (fils) par les points, jamais d'attente active selon les conventions, mesures par traceflowkit (voisin).

### 1287. threadparkkit

Contenu : ThreadPark (ai/core/thread_park.gd) : mise en veille de fils : fils au repos, reveil par evenement, plafonds, rapport.
TOOLs : threadpark_set, threadpark_report. Commande : /threadpark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de idleschedkit (repos) par les fils, evenements par triggerkit, budgets par energymeterkit.

### 1288. ioprofilekit

Contenu : IoProfile (ai/tools/io_profile.gd) : profil d'entrees-sorties : lectures, ecritures, tailles, goulots, rapport.
TOOLs : ioprofile_run, ioprofile_report. Commande : /ioprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diskguardkit (gardes) par le profil, gros fichiers par heavyfilekit, cache par buildcachekit.

### 1289. netprofilekit

Contenu : NetProfile (ai/tools/net_profile.gd) : profil reseau local : pont 8765, Ollama 11434, latences, volumes, rapport.
TOOLs : netprofile_run, netprofile_report. Commande : /netprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de latencysimkit (simulation) par la mesure, sante par endpointhealthkit, volumes par payloadcompactkit.

### 1290. perfdrillkit

Contenu : PerfDrill (ai/tools/perf_drill.gd) : drill performance : scenarios de charge, seuils, regressions, rapport.
TOOLs : perfdrill_run, perfdrill_report. Commande : /perfdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perfregkit (regressions) par les drills, charges par ramploadkit, seuils par alertrulekit.

## Lot 130 (1291-1300) : gouvernance — longevite et bilan 1300

### 1291. stewardkit

Contenu : Steward (ai/tools/steward.gd) : intendance : routines de maintenance, calendrier, responsables declares, rapport.
TOOLs : steward_set, steward_report. Commande : /steward. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (routines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de maintkit (maintenance) par la routine, cadence par reviewcadencekit, planning par maintplankit.

### 1292. successionkit

Contenu : Succession (ai/tools/succession.gd) : succession : passation des roles, documents de reprise, tests de reprise, rapport.
TOOLs : succession_plan, succession_test. Commande : /succession. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (passations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de successorkit (successeurs) par la procedure, passation par handoverkit, reprise par restoretestkit.

### 1293. charterevkit

Contenu : CharterEv (ai/tools/charter_ev.gd) : evolution de la charte : revisions, votes locaux, historique, rapport.
TOOLs : charterev_propose, charterev_report. Commande : /charterev. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (revisions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de chartekit (charte) par les revisions, historique par decisionlogkit, principes par principleskit.

### 1294. auditcyclekit

Contenu : AuditCycle (ai/tools/audit_cycle.gd) : cycle d'audit : perimetre, preuves, constats, plan d'action, rapport.
TOOLs : auditcycle_run, auditcycle_report. Commande : /auditcycle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits) par le cycle, constats par debttrackerkit, actions par agenttaskboardkit.

### 1295. openroadkit

Contenu : OpenRoad (ai/tools/open_road.gd) : feuille de route ouverte : propositions locales, arbitrage, priorites, rapport.
TOOLs : openroad_propose, openroad_report. Commande : /openroad. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (propositions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de roadmapguardkit (garde-fous) par l'ouverture, propositions par feedbacklogkit, arbitrage par votequorumkit.

### 1296. councilkit

Contenu : Council (ai/tools/council.gd) : conseil local : decisions collegiales, ordre du jour, proces-verbal, rapport.
TOOLs : council_meet, council_report. Commande : /council. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (seances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de consensuskit (consensus) par l'instance, debats par debatekit, verbal par decisionlogkit.

### 1297. guardiankit

Contenu : Guardian (ai/tools/guardian.gd) : gardien : veille des regles non negociables, alertes de derive, rapport.
TOOLs : guardian_watch, guardian_report. Commande : /guardian. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (veilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de safetyrailkit (rails) par la veille, regles par policycheckkit, derive par driftwatchkit.

### 1298. trustcenterkit

Contenu : TrustCenter (ai/tools/trust_center.gd) : centre de confiance : preuves de qualite, historique des releases, transparence, rapport.
TOOLs : trustcenter_set, trustcenter_report. Commande : /trustcenter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (preuves factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de trustscorekit (score) par le centre, preuves par evidencekit, releases par releasenoteskit.

### 1299. apexkit

Contenu : Apex (ai/tools/apex.gd) : bilan des 1300 : recapitulatif des treize volets, couvertures, dettes, rapport.
TOOLs : apex_report, apex_export. Commande : /apex. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cloture du volet 13, suite des bilans sommetkit (999), apogeekit (1099) et zenithkit (1199), transmission vers avenirkit (1200) et longevitekit (1300).

### 1300. longevitekit

Contenu : Longevite (ai/tools/longevite.gd) : longevite : plan de survie du projet a cinq ans, dependances critiques, releves, rapport.
TOOLs : longevite_plan, longevite_report. Commande : /longevite. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de duraplankit (durabilite machine) par la durabilite du projet, releves par successionkit (voisin), cap par compasskit.