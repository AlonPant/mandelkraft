# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 12 (1101 a 1200)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900), volet 10 (901 a 1000) et volet 11 (1001 a 1100). Second volet post-millier : ces 100 monolithes (1101 a 1200, lots 111 a 120) poursuivent le programme apres-1000 confirme par Jules : distribution v2 (stores mobiles et web), interface et HUD avance, memoire et ressources 3D, experience interactive (objets, forces et groupes), shaders fractals v2 (animation et variantes), audio et retours sensoriels, donnees utilisateur v2, IA locale v11 (Ollama et petits modeles), qualite de release v2 et gouvernance de maintenance. A construire UNIQUEMENT apres la completetion totale des volets 1 a 11, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1100 noms des volets 1 a 11 (verification mecanique faite contre les listes completes, zero candidat remplace). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : jamais de mecanisme de paiement ni de DRM.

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 11 (androidprepkit, macosprepkit, exportkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, platportkit, webexportkit, productpagekit, storeassetkit, uploadcheckkit, distchannelkit, packverkit, signexekit, eulakit, distrehearskit, betachannelkit, feedbacklokit, perfregkit, qualitygatekit, thermalwatchkit, frametimekit, keybindkit, inputuikit, hudlayerkit, layoutlockkit, panelayoutkit, windowkit, dpiscalekit, inputkit, contextmenukit, quickactionkit, statusbarkit, uisoundkit, themekit, colorscalekit, parampanelkit, sessionkit, uiprofilekit, materialauditkit, lightbudgetkit, cullauditkit, drawcallauditkit, nodebudgetkit, standardskit, sceneunloadkit, unloadwatchkit, resrefauditkit, vramwatchkit, budgetkit, timeserieskit, alertrulekit, degradelibkit, imgquantkit, gravfieldkit, gravzonekit, gravdebugkit, physbudgetkit, physstepkit, physreplaykit, draginertkit, pickpreciskit, multiselectkit, snapgridkit, camrigkit, zoomdynamkit, fractallookit, fractaloptkit, fractalcookkit, shaderbudgetkit, shadercompkit, shaderfailkit, shaderhotkit, shaderframekit, shaderprecompkit, palettizekit, juliaanimkit, mandelzoomkit, orbittrapkit, raymarchkit, animshaderkit, shaderlibkit, audioroutekit, audiomixkit, sfxpoolkit, mockclockkit, TTSService, AgentEventBus, uifeedbackkit, backuprotakit, dataverifykit, restoretestkit, portablekit, treecomparekit, cfgmergkit, allocquotakit, privacykit, privacyzonekit, policycheckkit, auditprepkit, datacatalogkit, locexportkit, securewipekit, triggerkit, migrrollbackkit, statmath, watchdogkit, bridgehealthkit, evlogkit, modelcardkit, hashguardkit, compatmatrixkit, modelunloadkit, modeselectkit, ctxslimkit, ctxrankkit, ctxbudgetkit, tokentallykit, diffselfkit, batchinferkit, batchschedkit, costtrackkit, qualitytrendkit, env_report, launchcheckkit, smoketestkit, smokeregkit, nightlykit, flaketrendkit, testkit, loadstepkit, cpuguardkit, ramwatchkit, testfuzzkit, fuzzlitekit, crashuserkit, riskmapkit, reprokit, incidentkit, readinesskit, i18npackkit, finallessonskit, postmortemkit, nextstepskit, maintkit, reviewcadencekit, riskregkit, govauditkit, debttrackerkit, covergapkit, docsbuildkit, schemaversionkit, usageexamplekit, exportauditkit, projectreportkit, deprecationkit, releaseplankit, versionlockkit, patcherkit, compatgodotkit, apogeekit, nextgenkit, transmissionkit, criteriakit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 111 (1101-1110) : distribution v2 — stores mobiles et web

### 1101. iosprepkit

Contenu : IosPrep (ai/tools/ios_prep.gd) : preparation iOS : pre-requis de toolchain, certificats declares localement, provisioning documente, rapport de pre-requis.
TOOLs : iosprep_check, iosprep_report. Commande : /iosprep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pre-requis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'androidprepkit (Android) et macosprepkit (macOS), cibles par exportgridkit, controles par buildprecheckkit.

### 1102. mobileexportkit

Contenu : MobileExport (ai/tools/mobile_export.gd) : exports mobiles : presets Android/iOS verifies, permissions declarees, tailles de paquets, rapport.
TOOLs : mobileexport_run, mobileexport_report. Commande : /mobileexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (presets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur exportkit, exportguardkit et buildpostcheckkit, portabilite par platportkit, paquets par packverkit.

### 1103. pwapackkit

Contenu : PwaPack (ai/tools/pwa_pack.gd) : paquet PWA : manifeste web, icone, service worker minimal, mode hors ligne declare, rapport.
TOOLs : pwapack_build, pwapack_check. Commande : /pwapack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (manifestes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de webexportkit (export web) par le paquet PWA, assets par storeassetkit, controles par webglguardkit.

### 1104. webglguardkit

Contenu : WebglGuard (ai/tools/webgl_guard.gd) : garde web : limites du rendu web, replis declares, audit des shaders pour le web, tailles de paquets.
TOOLs : webglguard_audit, webglguard_report. Commande : /webglguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (limites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de shadercompkit (compatibilite) par le web, budgets par shaderbudgetkit, replis par shaderfailkit.

### 1105. touchmapkit

Contenu : TouchMap (ai/core/touch_map.gd) : cartographie tactile : gestes par action, zones mortes, conflits arbitres, rapport.
TOOLs : touchmap_set, touchmap_report. Commande : /touchmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de touchgesturekit (gestes) par la cartographie, raccourcis sur le principe de keybindkit, priorites par inputuikit.

### 1106. mobileperfkit

Contenu : MobilePerf (ai/tools/mobile_perf.gd) : performance mobile : budget FPS par profil d'appareil declare, degradations, thermique, rapport.
TOOLs : mobileperf_run, mobileperf_set. Commande : /mobileperf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement des profils PerfGuard par le mobile, mesures par frametimekit, thermique sur le principe de thermalwatchkit, seuils par perfregkit.

### 1107. storemetakit

Contenu : StoreMeta (ai/tools/store_meta.gd) : metadonnees de fiche : titres, descriptions, mots-cles, classifications par boutique, export.
TOOLs : storemeta_set, storemeta_export. Commande : /storemeta. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fiches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de productpagekit (fiche) par les champs de boutiques, langues par i18npackkit, conformite par uploadcheckkit.

### 1108. storepitchkit

Contenu : StorePitch (ai/tools/store_pitch.gd) : pitch de boutique : accroches courtes, points forts, captures d'appui, variantes comparees localement.
TOOLs : storepitch_build, storepitch_compare. Commande : /storepitch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pitchs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de storemetakit (metadonnees) par le pitch, textes verifies par spellkit, variantes sur le principe d'abpromptkit.

### 1109. betachannelkit

Contenu : BetaChannel (ai/tools/beta_channel.gd) : canal beta : liste locale de testeurs (fichier), paquets beta, retours lies, rapport.
TOOLs : betachannel_set, betachannel_report. Commande : /betachannel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de distchannelkit (canaux) par le canal beta, paquets par packverkit, retours par feedbacklokit.

### 1110. mobiledrillkit

Contenu : MobileDrill (ai/tools/mobile_drill.gd) : exercices mobiles : stress sur profils d'appareil simules, verdicts, rapport.
TOOLs : mobiledrill_run. Commande : /mobiledrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de userloadkit (charge locale) par les profils mobiles, seuils par perfregkit, verdicts sur le modele de qualitygatekit.

## Lot 112 (1111-1120) : interface et HUD avance

### 1111. menuctxkit

Contenu : MenuCtx (ai/tools/menu_ctx.gd) : menus contextuels v2 : menus par type d'objet, sous-menus, raccourcis affiches, memoire des derniers usages.
TOOLs : menuctx_set, menuctx_report. Commande : /menuctx. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (menus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contextmenukit (v1) par la profondeur, raccourcis par keybindkit, usages sur le principe d'usagestatkit.

### 1112. hudlockkit

Contenu : HudLock (ai/core/hud_lock.gd) : verrouillage d'ancrage : zones interdites, alignements, sauvegarde des ancrages, retour au defaut.
TOOLs : hudlock_set, hudlock_reset. Commande : /hudlock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ancrages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de layoutlockkit (mise en page) par le HUD de jeu, ancrages par hudlayerkit, persistence par sessionkit.

### 1113. resizpanelkit

Contenu : ResizPanel (ai/core/resiz_panel.gd) : redimensionnement : poignees, limites minimales, memorisation par panneau, rapport.
TOOLs : resizpanel_set, resizpanel_report. Commande : /resizpanel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (panneaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelayoutkit (disposition) par le redimensionnement, limites declarees, persistence par uiprofilekit.

### 1114. multimonkit

Contenu : Multimon (ai/core/multimon.gd) : multi-ecrans : placement des fenetres detachees par ecran, densite par ecran, memorisation.
TOOLs : multimon_set, multimon_report. Commande : /multimon. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ecrans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de windowkit (fenetres) et dpiscalekit (densite) par le multi-ecrans, positions par sessionkit, detection par env_report.

### 1115. gamepaduikit

Contenu : GamepadUI (ai/core/gamepad_ui.gd) : navigation a la manette : focus des boutons, ordre de tabulation, actions mappees, rapport.
TOOLs : gamepadui_map, gamepadui_report. Commande : /gamepadui. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (manettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputkit (entrees) par la manette, actions par keybindkit, cadences sur le principe d'inputloopkit.

### 1116. touchgesturekit

Contenu : TouchGesture (ai/core/touch_gesture.gd) : gestes tactiles avances : pincer, rotation a deux doigts, glisser long, reconnaissance plafonnee.
TOOLs : touchgesture_set, touchgesture_report. Commande : /touchgesture. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gestes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de touchmapkit (carte) par la reconnaissance, seuils reglables, conflits arbitres par inputuikit.

### 1117. hudthemekit

Contenu : HudTheme (ai/tools/hud_theme.gd) : themes du HUD : couleurs, opacite, tailles, presets clair/sombre, coherence generale.
TOOLs : hudtheme_set, hudtheme_preset. Commande : /hudtheme. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (themes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (preferences generales) par le HUD, couleurs par colorscalekit, presets par parampanelkit.

### 1118. radialmenukit

Contenu : RadialMenu (ai/core/radial_menu.gd) : menu radial : actions radiales personnalisables, activation par geste ou touche, apercu.
TOOLs : radialmenu_set, radialmenu_preview. Commande : /radialmenu. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (menus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de menuctxkit (menus) par le radial, actions sur le principe de quickactionkit, activation par touchgesturekit.

### 1119. minihudkit

Contenu : MiniHud (ai/core/mini_hud.gd) : HUD compact : informations essentielles en bandeau, mode jeu plein ecran, bascule rapide.
TOOLs : minihud_set, minihud_toggle. Commande : /minihud. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bandeaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hudlayerkit (HUD) par le compact, mode sur le principe de focusmodekit, contenu sur le principe de statusbarkit.

### 1120. uifeedbackkit

Contenu : UiFeedback (ai/core/ui_feedback.gd) : retours visuels d'action : surbrillance, tremblement, pulsation, durees plafonnees.
TOOLs : uifeedback_set, uifeedback_report. Commande : /uifeedback. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (effets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'uisoundkit (sons d'interface) par le visuel, animations bornees, sons par uisoundkit.

## Lot 113 (1121-1130) : memoire, ressources et monde 3D

### 1121. worldenvkit

Contenu : WorldEnv (ai/core/world_env.gd) : environnement : presets d'ambiance (couleurs, brouillard, ciel), transitions douces, plafonds.
TOOLs : worldenv_set, worldenv_preset. Commande : /worldenv. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (presets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de materialauditkit (materiaux) par l'environnement, presets par parampanelkit, transitions par interpolations bornees.

### 1122. lightauditkit

Contenu : LightAudit (ai/tools/light_audit.gd) : audit des lumieres : nombre, portees, recouvrements, couts estimes, recommandations.
TOOLs : lightaudit_run. Commande : /lightaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lumieres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lightbudgetkit (budget) par l'audit detaille, couts sur le principe de framegapkit, regles par standardskit.

### 1123. shadowbudgetkit

Contenu : ShadowBudget (ai/tools/shadow_budget.gd) : budget des ombres : resolutions, distances, lumieres ombreuses plafonnees, degradations.
TOOLs : shadowbudget_set, shadowbudget_report. Commande : /shadowbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lightauditkit (audit) par le budget, degradation sur le principe de degradelibkit, mesures par shaderframekit.

### 1124. meshlodkit

Contenu : MeshLod (ai/core/mesh_lod.gd) : LOD de maillages : seuils de distance, chaines de LOD declarees, audit des manques.
TOOLs : meshlod_set, meshlod_audit. Commande : /meshlod. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cullauditkit (culling) par les LOD, generation par meshdecimkit, regles par standardskit.

### 1125. meshmergkit

Contenu : MeshMerg (ai/tools/mesh_merg.gd) : fusion de maillages statiques : regroupement par materiau, gains estimes, rapport avant/apres.
TOOLs : meshmerg_run. Commande : /meshmerg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de drawcallauditkit (draw calls) par la fusion, maillages sur le principe de meshdecimkit, gains sur le principe de perfregkit.

### 1126. texcompkit

Contenu : TexComp (ai/tools/tex_comp.gd) : compression de textures : formats GPU declares, choix par usage, gains memoire, rapport.
TOOLs : texcomp_run, texcomp_report. Commande : /texcomp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : realise la cible aspirante des specs zero-allocation, complement d'imgquantkit (quantification) par les formats GPU, memoire par vramledgerkit.

### 1127. rescyclekit

Contenu : ResCycle (ai/core/res_cycle.gd) : cycle de vie des ressources : chargement, utilisation, liberation, etats consultables, fuites.
TOOLs : rescycle_track, rescycle_report. Commande : /rescycle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sceneunloadkit (scenes) et unloadwatchkit (surveillance) par le cycle general, etats sur le principe de sessionkit, audit par resrefauditkit.

### 1128. vramledgerkit

Contenu : VramLedger (ai/tools/vram_ledger.gd) : registre VRAM : allocations declarees par ressource, plafonds, alertes, historique.
TOOLs : vramledger_add, vramledger_report. Commande : /vramledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de vramwatchkit (surveillance) par le registre, plafonds sur le principe de budgetkit, historique par timeserieskit, alertes par alertrulekit.

### 1129. meshdecimkit

Contenu : MeshDecim (ai/tools/mesh_decim.gd) : decimation de maillages : reduction de polygones parametree, preservation des formes cles, apercu, rapport.
TOOLs : meshdecim_run, meshdecim_preview. Commande : /meshdecim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reductions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alimente meshlodkit (LOD), seuils par qualite declaree, comparaisons sur le principe de meshmergkit, mesures par framegapkit.

### 1130. skylightkit

Contenu : SkyLight (ai/core/sky_light.gd) : ciel et lumiere globale : presets de ciel, cycles jour/nuit simples, coherence des ambiances.
TOOLs : skylight_set, skylight_cycle. Commande : /skylight. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ciels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de worldenvkit (environnement) par le ciel, cycles sur le principe d'animshaderkit, presets par parampanelkit.

## Lot 114 (1131-1140) : experience interactive — objets, forces et groupes

### 1131. multiselectkit

Contenu : Multiselect (ai/core/multiselect.gd) : selection multiple : rectangle, lasso, ajout et retrait, groupes nommes, rapport.
TOOLs : multiselect_mode, multiselect_group. Commande : /multiselect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (selections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pickpreciskit (selection unitaire) par le multiple, groupes sur le principe de groupforcekit, affichage par uifeedbackkit.

### 1132. groupforcekit

Contenu : GroupForce (ai/core/group_force.gd) : forces de groupe : ressorts, liens rigides, aimants et repulseurs entre groupes, plafonds.
TOOLs : groupforce_add, groupforce_set. Commande : /groupforce. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (liens factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravfieldkit (champs) par les liens, plafonds par physbudgetkit, determinisme par physstepkit.

### 1133. snapgridkit

Contenu : SnapGrid (ai/core/snap_grid.gd) : aimantation : grilles reglables, pas d'aimantation, activation par modificateur, apercu de grille.
TOOLs : snapgrid_set, snapgrid_preview. Commande : /snapgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tileautokit (tuiles) par l'aimantation libre, reglages par parampanelkit, apercu sur le principe de gravdebugkit.

### 1134. orbittoolkit

Contenu : OrbitTool (ai/core/orbit_tool.gd) : orbite : camera orbitale autour d'un objet, distances bornees, inertie reglable.
TOOLs : orbittool_set, orbittool_focus. Commande : /orbittool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (orbites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de camrigkit (rig) par l'orbite, zoom par zoomdynamkit, cibles par pickpreciskit.

### 1135. inspectobjkit

Contenu : InspectObj (ai/tools/inspect_obj.gd) : inspecteur d'objet en jeu : proprietes vivantes, edition sure, historique des changements.
TOOLs : inspectobj_open, inspectobj_edit. Commande : /inspectobj. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (objets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de list_symbols (code) par les objets, edition par ecritures atomiques, historique par sessionkit, securite par validguardkit.

### 1136. gizmotoolkit

Contenu : GizmoTool (ai/core/gizmo_tool.gd) : gizmos : fleches de deplacement, rotations, echelles, aimantation aux gizmos, retour visuel.
TOOLs : gizmotool_set, gizmotool_mode. Commande : /gizmotool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gizmos factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'inspectobjkit (inspection) par la manipulation, aimantation par snapgridkit, forces par draginertkit.

### 1137. objectspawnkit

Contenu : ObjectSpawn (ai/core/object_spawn.gd) : apparition d'objets : gabarits d'objets, densites, zones d'apparition, plafonds, rapport.
TOOLs : objectspawn_add, objectspawn_stats. Commande : /objectspawn. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scaffold (gabarits de code) par les objets, gabarits declares, plafonds par physbudgetkit, zones sur le principe de gravzonekit.

### 1138. physcraftkit

Contenu : PhysCraft (ai/core/phys_craft.gd) : assemblage par jointures : articulations, charnieres, ruptures sous seuil declare, rapport.
TOOLs : physcraft_join, physcraft_report. Commande : /physcraft. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jointures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physkit (simulation) par les jointures, seuils par physbudgetkit, replays par physreplaykit.

### 1139. undosessionkit

Contenu : UndoSession (ai/core/undo_session.gd) : undo/redo de session : pile d'actions du mode jeu, groupes d'actions, plafond memoire.
TOOLs : undosession_push, undosession_undo. Commande : /undosession. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (piles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de l'Undo/Redo global (Command Pattern de l'interface) par le mode jeu, piles sur le principe de dequekit, plafonds par budgetkit.

### 1140. actionreplaykit

Contenu : ActionReplay (ai/tools/action_replay.gd) : replay des actions utilisateur : sequence d'actions enregistree, rejeu pas a pas, comparaison d'etats.
TOOLs : actionreplay_rec, actionreplay_play. Commande : /actionreplay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (replays factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physreplaykit (physique) par les actions, enregistrement sur le principe de sessionreplaykit, etats sur le principe de vers_dico (binserkit).

## Lot 115 (1141-1150) : shaders fractals v2 — animation et variantes

### 1141. juliaanimkit

Contenu : JuliaAnim (ai/core/julia_anim.gd) : animation de Julia : parametre complexe anime par courbe, boucles, transitions, apercu.
TOOLs : juliaanim_set, juliaanim_preview. Commande : /juliaanim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (courbes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fractalcookkit (recettes) par l'animation, courbes sur le principe d'animshaderkit, apercu par parampanelkit.

### 1142. mandelzoomkit

Contenu : MandelZoom (ai/core/mandel_zoom.gd) : zoom profond : precision etendue declaree, reperes d'echelle, degradation controlee au-dela du flou.
TOOLs : mandelzoom_set, mandelzoom_report. Commande : /mandelzoom. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zooms factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fractallookit (LOD) par la profondeur, zoom par zoomdynamkit, budgets par shaderbudgetkit.

### 1143. orbittrapkit

Contenu : OrbitTrap (ai/core/orbit_trap.gd) : orbit traps : coloration par orbites, variantes declarees, presets, apercu.
TOOLs : orbittrap_set, orbittrap_preset. Commande : /orbittrap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (traps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de palettizekit (palettes) par les traps, presets par fractalcookkit, couleurs par colorscalekit.

### 1144. fractal3dkit

Contenu : Fractal3D (ai/core/fractal_3d.gd) : fractals volumiques : raymarching declare, plafonds de pas, qualite adaptee.
TOOLs : fractal3d_set, fractal3d_report. Commande : /fractal3d. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (volumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : depend de raymarchkit (moteur), budgets par shaderbudgetkit, LOD sur le principe de fractallookit.

### 1145. raymarchkit

Contenu : Raymarch (ai/core/raymarch.gd) : raymarching : moteur de pas borne, precision reglable, mesures de cout.
TOOLs : raymarch_set, raymarch_report. Commande : /raymarch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : socle de fractal3dkit, mesures par shaderframekit, plafonds par shaderbudgetkit, replis par shaderfailkit.

### 1146. animshaderkit

Contenu : AnimShader (ai/core/anim_shader.gd) : parametres animes : courbes de valeurs, vitesses, boucles, application aux shaders.
TOOLs : animshader_set, animshader_report. Commande : /animshader. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (courbes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de shaderhotkit (rechargement) par l'animation, courbes declarees, horloge injectable, presets par parampanelkit.

### 1147. shaderlibkit

Contenu : ShaderLib (ai/tools/shader_lib.gd) : bibliotheque de fragments : morceaux de shaders nommes, inclusion verifiee, versionnage.
TOOLs : shaderlib_add, shaderlib_check. Commande : /shaderlib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fragments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement des snip (fragments GDScript) par les shaders, versions sur le principe de versionstampkit, validation par shadercompkit.

### 1148. noiseextkit

Contenu : NoiseExt (ai/tools/noise_ext.gd) : extensions de bruit GPU : voronoi et trames en shader, parametres, apercu.
TOOLs : noiseext_set, noiseext_preview. Commande : /noiseext. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bruits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement GPU d'imggenkit (CPU, v6.54), parametres par parampanelkit, usages par fractalcookkit.

### 1149. shaderdebugkit

Contenu : ShaderDebug (ai/tools/shader_debug.gd) : debug de shader : sondes de valeurs, variantes de test, comparaison cote a cote.
TOOLs : shaderdebug_probe, shaderdebug_compare. Commande : /shaderdebug. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravdebugkit (visualisation de champs) par les shaders, variantes par shaderlibkit, mesures par shaderframekit.

### 1150. fractalcookkit

Contenu : FractalCook (ai/tools/fractal_cook.gd) : recettes fractales : parametres completes exportables en JSON, partage local, bibliotheque.
TOOLs : fractalcook_save, fractalcook_load. Commande : /fractalcook. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complete juliaanimkit, mandelzoomkit et orbittrapkit, format versionne sur le principe de schemaversionkit, partage sur le principe de localsynckit.

## Lot 116 (1151-1160) : audio, voix et retours sensoriels

### 1151. audiomixkit

Contenu : AudioMix (ai/core/audio_mix.gd) : mixage : buses par categorie (musique, effets, voix, interface), volumes, sourdine, presets.
TOOLs : audiomix_set, audiomix_preset. Commande : /audiomix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (buses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'audioroutekit (routage) par le mixage, presets par parampanelkit, persistence par sessionkit.

### 1152. sfxpoolkit

Contenu : SfxPool (ai/core/sfx_pool.gd) : pool d'effets sonores : lecteurs pre-alloues, priorites, vols de voix plafonnes, statistiques.
TOOLs : sfxpool_play, sfxpool_stats. Commande : /sfxpool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pools factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'objpoolkit (pool general) par les lecteurs audio, priorites sur le principe de prioqueuekit, statistiques sur le principe de statmath.

### 1153. musiccrosskit

Contenu : MusicCross (ai/core/music_cross.gd) : enchainements musicaux : transitions sans coupure, calage sur tempo declare, boucles.
TOOLs : musiccross_set, musiccross_report. Commande : /musiccross. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'audiomixkit (mixage) par les transitions, tempo declare, horloge par mockclockkit (tests).

### 1154. ttsmoodkit

Contenu : TtsMood (ai/tools/tts_mood.gd) : prosodie des annonces : tons declares par severite, vitesses, pauses, apercu.
TOOLs : ttsmood_set, ttsmood_preview. Commande : /ttsmood. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de TTSService (file) par la prosodie, severite par categories declarees, apercu par devprofilekit.

### 1155. hapticvibkit

Contenu : HapticVib (ai/core/haptic_vib.gd) : vibrations : motifs par evenement, intensites plafonnees, cibles manette et mobile.
TOOLs : hapticvib_set, hapticvib_report. Commande : /hapticvib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (motifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'uisoundkit (sons) par le tactile, motifs declares, evenements par AgentEventBus.

### 1156. audioocclkit

Contenu : AudioOccl (ai/core/audio_occl.gd) : occlusion audio simple : obstacles declares, filtres passe-bas, cout plafonne.
TOOLs : audiooccl_set, audiooccl_report. Commande : /audiooccl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (obstacles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de soundspacekit (spatialisation) par l'occlusion, obstacles sur le principe de gravzonekit (zones), mesures par audiodrillkit.

### 1157. soundspacekit

Contenu : SoundSpace (ai/core/sound_space.gd) : spatialisation : positions 2D/3D, attenuation, auditeurs multiples declares.
TOOLs : soundspace_set, soundspace_report. Commande : /soundspace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (positions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'audioroutekit (routage) par la spatialisation, positions par les objets, audit par audiodrillkit.

### 1158. audiooptkit

Contenu : AudioOpt (ai/tools/audio_opt.gd) : optimisation audio : formats, taux d'echantillonnage, chargement differe, memoire plafonnee.
TOOLs : audioopt_run, audioopt_report. Commande : /audioopt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : compression sur le principe de lzminikit, chargement sur le principe de rescyclekit, memoire sur le principe de budgetkit.

### 1159. voicecmdkit

Contenu : VoiceCmd (ai/tools/voice_cmd.gd) : commandes vocales locales : dictionnaire de commandes, reconnaissance locale optionnelle, repli clavier.
TOOLs : voicecmd_set, voicecmd_report. Commande : /voicecmd. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dictionnaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de TTSService (sortie) par l'entree, dictionnaire declare, repli sur le principe d'offlinefirstkit, confidentialite par privacyoptkit.

### 1160. audiodrillkit

Contenu : AudioDrill (ai/tools/audio_drill.gd) : banc audio : latence, coupures, saturation, verdicts par bus.
TOOLs : audiodrill_run. Commande : /audiodrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bancs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (banc) par l'audio, mesures sur le principe d'audiomixkit, verdicts sur le modele de qualitygatekit.

## Lot 117 (1161-1170) : donnees utilisateur v2 — sauvegardes et profils

### 1161. saveguardkit

Contenu : SaveGuard (ai/tools/save_guard.gd) : sauvegardes utilisateur : versions, rotation plafonnee, integrite verifiee, restauration guidee.
TOOLs : saveguard_backup, saveguard_restore. Commande : /saveguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sauvegardes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotation) par les sauvegardes utilisateur, integrite sur le principe de dataverifykit, restauration sur le principe de restoretestkit.

### 1162. profileportkit

Contenu : ProfilePort (ai/tools/profile_port.gd) : portage de profil : export et import entre installations, selection de contenu, rapport.
TOOLs : profileport_export, profileport_import. Commande : /profileport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de portablekit (portabilite) par les profils, export sur le principe de datadumpkit, conflits par saveconflictkit.

### 1163. localsynckit

Contenu : LocalSync (ai/tools/local_sync.gd) : synchronisation locale : dossier partage ou cle USB, differences, fusion guidee, jamais de reseau.
TOOLs : localsync_diff, localsync_merge. Commande : /localsync. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (synchronisations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement du principe d'offlinefirstkit par la synchronisation locale, differences par treecomparekit, fusion sur le principe de cfgmergkit.

### 1164. userquotakit

Contenu : UserQuota (ai/tools/user_quota.gd) : quotas utilisateur : plafonds par dossier, alertes, purge assistee.
TOOLs : userquota_set, userquota_report. Commande : /userquota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'allocquotakit (quotas memoire) par l'espace disque, alertes par alertrulekit, purge par userpurgekit.

### 1165. privacyoptkit

Contenu : PrivacyOpt (ai/tools/privacy_opt.gd) : options de confidentialite : donnees gardees localement, refus declares, rapport de conformite.
TOOLs : privacyopt_set, privacyopt_report. Commande : /privacyopt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (options factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de privacykit et privacyzonekit (principes) par les options, conformite sur le principe de policycheckkit, rapport sur le principe d'auditprepkit.

### 1166. datadumpkit

Contenu : DataDump (ai/tools/data_dump.gd) : export complet des donnees : tout ce qui concerne l'utilisateur, format lisible, archive unique.
TOOLs : datadump_run. Commande : /datadump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de locexportkit (exports) par l'exhaustivite, archive sur le principe de packverkit, inventaire sur le principe de datacatalogkit.

### 1167. userpurgekit

Contenu : UserPurge (ai/tools/user_purge.gd) : purge securisee : suppression verifiee des donnees choisies, ecrasement, rapport.
TOOLs : userpurge_run. Commande : /userpurge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (purges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de securewipekit (principe) par les donnees utilisateur, selection sur le principe de datadumpkit, verification par dataverifykit.

### 1168. saveconflictkit

Contenu : SaveConflict (ai/tools/save_conflict.gd) : conflits de sauvegarde : detection, comparaison cote a cote, choix guide, journal.
TOOLs : saveconflict_scan, saveconflict_resolve. Commande : /saveconflict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conflits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de localsynckit (synchronisation) par les conflits, comparaison sur le principe d'uidiffkit, journal par evlogkit.

### 1169. autosavekit

Contenu : Autosave (ai/core/autosave.gd) : sauvegarde automatique : declencheurs declares (temps, actions), plafonds, rapport.
TOOLs : autosave_set, autosave_report. Commande : /autosave. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (declencheurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de saveguardkit (sauvegardes) par l'automatique, declencheurs sur le principe de triggerkit, plafonds par userquotakit.

### 1170. saveinspectkit

Contenu : SaveInspect (ai/tools/save_inspect.gd) : inspecteur de sauvegardes : contenu, taille, age, restauration partielle, rapport.
TOOLs : saveinspect_list, saveinspect_peek. Commande : /saveinspect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inspections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de saveguardkit (sauvegardes) par l'inspection, restauration sur le principe de migrrollbackkit, metriques sur le principe de statmath.

## Lot 118 (1171-1180) : IA locale v11 — Ollama et petits modeles

### 1171. ollamalifekit

Contenu : OllamaLife (ai/tools/ollama_life.gd) : cycle de vie d'Ollama : demarrage, arret propre, mise a jour locale verifiee, rapport.
TOOLs : ollamalife_start, ollamalife_stop. Commande : /ollamalife. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement du watchdog Ollama (relance) par le cycle complet, processus sur le principe d'orchestrator, journal par evlogkit.

### 1172. modelgardenkit

Contenu : ModelGarden (ai/tools/model_garden.gd) : jardin de modeles : catalogue local (modeles, empreintes, tailles, compatibilites), recommandations.
TOOLs : modelgarden_add, modelgarden_suggest. Commande : /modelgarden. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (catalogues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelcardkit (fiches) par le catalogue, empreintes sur le principe de hashguardkit, compatibilites sur le principe de compatmatrixkit.

### 1173. ctxcarverkit

Contenu : CtxCarver (ai/core/ctx_carver.gd) : decoupe fine du contexte : segments ponderes, priorites par segment, plafonds, rapport.
TOOLs : ctxcarver_set, ctxcarver_report. Commande : /ctxcarver. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (segments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ctxslimkit (fenetre) et ctxrankkit (rang) par la decoupe, budgets sur le principe de ctxbudgetkit, mesures par tokentallykit.

### 1174. q4packkit

Contenu : Q4Pack (ai/tools/q4_pack.gd) : packs de modeles compacts : profils Q4_K_M preconfigures (llama3.2:1b, qwen2.5-coder:1.5b, qwen2.5:0.5b), empreintes plafonnees, verification.
TOOLs : q4pack_apply, q4pack_verify. Commande : /q4pack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (packs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : applique la spec Ollama (empreinte <= 700 Mo), catalogue par modelgardenkit, dechargement sur le principe de modelunloadkit.

### 1175. kvreusekit

Contenu : KvReuse (ai/tools/kv_reuse.gd) : reutilisation du cache KV : prompt systeme fige verifie, detection des ruptures de cache, rapport.
TOOLs : kvreuse_check, kvreuse_report. Commande : /kvreuse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verifications factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : applique la regle du prompt invariant, complement de ctxcarverkit (decoupe) par la stabilite, comparaison sur le principe de diffselfkit.

### 1176. localbatchkit

Contenu : LocalBatch (ai/tools/local_batch.gd) : lots d'inference locaux : taches groupees planifiees, plafonds, priorites, rapport.
TOOLs : localbatch_run, localbatch_report. Commande : /localbatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement du principe de batchinferkit par la planification locale, files sur le principe de batchschedkit, budget par inferbudgetkit.

### 1177. modelswapkit

Contenu : ModelSwap (ai/core/model_swap.gd) : echange a chaud : bascule de modele entre taches, dechargement, verification de disponibilite.
TOOLs : modelswap_to, modelswap_report. Commande : /modelswap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bascules factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelunloadkit (dechargement) et modeselectkit (selection) par la bascule, disponibilite sur le principe de bridgehealthkit, budget par inferbudgetkit.

### 1178. outgradekit

Contenu : OutGrade (ai/tools/out_grade.gd) : notation des sorties : grilles declarees, scores plafonnes, tendances, rapport.
TOOLs : outgrade_score, outgrade_report. Commande : /outgrade. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'evalpackkit (evaluation) par la notation continue, grilles declarees, tendances sur le principe de qualitytrendkit.

### 1179. ollamadiagkit

Contenu : OllamaDiag (ai/tools/ollama_diag.gd) : diagnostic Ollama avance : journaux, versions, couches GPU declarees, anomalies listees.
TOOLs : ollamadiag_run. Commande : /ollamadiag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (diagnostics factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'env_report (environnement) par Ollama, journaux sur le principe de logs_read, rapports sur le principe de diagbundlekit.

### 1180. inferbudgetkit

Contenu : InferBudget (ai/tools/infer_budget.gd) : budget d'inference : tokens par seconde cibles, plafonds par tache, alertes, historique.
TOOLs : inferbudget_set, inferbudget_report. Commande : /inferbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de costtrackkit (couts) par le local, plafonds sur le principe de budgetkit, historique par timeserieskit, alertes par alertrulekit.

## Lot 119 (1181-1190) : qualite de release v2

### 1181. releasecertkit

Contenu : ReleaseCert (ai/tools/release_cert.gd) : certification de release : checklist normative complete, preuves liees, verdict signe.
TOOLs : releasecert_run. Commande : /releasecert. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (checklists factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de launchcheckkit (porte) par la certification, preuves sur le principe d'evidencekit, signature sur le principe de signexekit.

### 1182. smokefullkit

Contenu : SmokeFull (ai/tools/smoke_full.gd) : smoke complet : parcours critiques par plateforme, verdicts, durees.
TOOLs : smokefull_run. Commande : /smokefull. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de smoketestkit (smoke) et smokeregkit (registre) par le multi-plateforme, plateformes par exportgridkit, verdicts sur le modele de qualitygatekit.

### 1183. nightreportkit

Contenu : NightReport (ai/tools/night_report.gd) : rapport des nuits : resultats des tests de nuit, tendances, regressions nouvelles.
TOOLs : nightreport_build. Commande : /nightreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nightlykit (nuits) par le rapport, tendances par regresstrendkit, regressions sur le principe de flaketrendkit.

### 1184. compatgodotkit

Contenu : CompatGodot (ai/tools/compat_godot.gd) : compatibilite Godot 4.x : verdicts par version declaree, degradations, matrice.
TOOLs : compatgodot_run. Commande : /compatgodot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de compatmatrixkit (matrice) par le moteur, cible 4.7, tests sur le principe de testkit.

### 1185. userloadkit

Contenu : UserLoad (ai/tools/user_load.gd) : charge multi-instances : instances locales simulees, ressources mesurees, seuils.
TOOLs : userload_run. Commande : /userload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadstepkit (paliers) par les instances, ressources sur les principes de cpuguardkit et ramwatchkit, seuils par perfregkit.

### 1186. fuzzgdkit

Contenu : FuzzGd (ai/tools/fuzz_gd.gd) : fuzzing GDScript : entrees malformes generees, crashs detectes, corpus plafonne.
TOOLs : fuzzgd_run, fuzzgd_report. Commande : /fuzzgd. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (corpus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testfuzzkit et fuzzlitekit (principes) par GDScript, corpus sur le principe de fixturekit, crashs sur le principe de crashuserkit.

### 1187. regresstrendkit

Contenu : RegressTrend (ai/tools/regress_trend.gd) : tendances de non-regression : historique des verdicts, modules fragiles, alertes.
TOOLs : regresstrend_run. Commande : /regresstrend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (historiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de flaketrendkit (flocons) par les regressions, historique sur le principe de timeserieskit, fragilite sur le principe de riskmapkit.

### 1188. bugtriagekit

Contenu : BugTriage (ai/tools/bug_triage.gd) : triage des bugs : severite, reproduction, pile de triage, rapports.
TOOLs : bugtriage_add, bugtriage_report. Commande : /bugtriage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bugs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'incidentkit (incidents) par le triage, reproduction sur le principe de reprokit, severite par regles declarees.

### 1189. goreadinesskit

Contenu : GoReadiness (ai/tools/go_readiness.gd) : prete-a-sortir : somme des verdicts (tests, performance, compatibilite, docs), verdict final.
TOOLs : goreadiness_run. Commande : /goreadiness. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (verdicts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : agrege releasecertkit, smokefullkit, perfregkit, compatgodotkit et i18npackkit, verdict sur le modele de readinesskit.

### 1190. rellessonskit

Contenu : RelLessons (ai/tools/rel_lessons.gd) : lecons de release : bilan par publication, causes, actions, bibliotheque de lecons.
TOOLs : rellessons_add, rellessons_report. Commande : /rellessons. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de finallessonskit (lecons du millier) par les releases, causes sur le principe de postmortemkit, actions sur le principe de nextstepskit.

## Lot 120 (1191-1200) : gouvernance — bilan 1200, maintenance et avenir

### 1191. maintplankit

Contenu : MaintPlan (ai/tools/maint_plan.gd) : plan de maintenance : cadences par zone, points de vigilance, responsables declares.
TOOLs : maintplan_set, maintplan_report. Commande : /maintplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de maintkit (maintenance) par le plan, cadences sur le principe de reviewcadencekit, vigilance sur le principe de riskregkit.

### 1192. ltsbranchkit

Contenu : LtsBranch (ai/tools/lts_branch.gd) : branche LTS : regles de gel, reports de correctifs declares, verdicts de compatibilite.
TOOLs : ltsbranch_set, ltsbranch_check. Commande : /ltsbranch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de versionlockkit (verrou) par la branche, reports sur le principe de patcherkit, compatibilite par compatgodotkit.

### 1193. deprecplankit

Contenu : DeprecPlan (ai/tools/deprec_plan.gd) : plan de deprecation : modules anciens, fenetres de retrait, messages, rapport.
TOOLs : deprecplan_set, deprecplan_report. Commande : /deprecplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement du principe de deprecationkit par le plan, fenetres sur le principe de releaseplankit, messages sur le principe d'uifeedbackkit.

### 1194. annualauditkit

Contenu : AnnualAudit (ai/tools/annual_audit.gd) : audit annuel : sante du projet, dette, couverture, verdicts.
TOOLs : annualaudit_run. Commande : /annualaudit. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audit de gouvernance) par l'annuel, dette par debttrackerkit, couverture par covergapkit.

### 1195. doccommunitykit

Contenu : DocCommunity (ai/tools/doc_community.gd) : documentation communautaire : wiki local exportable, contributions guidees, versions.
TOOLs : doccommunity_build, doccommunity_export. Commande : /doccommunity. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (wikis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsbuildkit (builds de docs) par la communaute, contributions par contribguidekit, versions sur le principe de schemaversionkit.

### 1196. contribguidekit

Contenu : ContribGuide (ai/tools/contrib_guide.gd) : guide du contributeur : conventions, checklist de contribution, exemples, export.
TOOLs : contribguide_build, contribguide_export. Commande : /contribguide. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (guides factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de standardskit (standards) par le guide, exemples sur le principe d'usageexamplekit, export sur le principe de docsbuildkit.

### 1197. brandguardkit

Contenu : BrandGuard (ai/tools/brand_guard.gd) : garde des noms : balayage des livrables contre les marques tierces, pseudonymes neutres, rapport.
TOOLs : brandguard_scan. Commande : /brandguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (balayages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : applique la contrainte non negociable (aucune marque tierce, jamais le nom du concept de reference), balayage par regex plafonnees, rapport sur le principe d'exportauditkit.

### 1198. licauditkit

Contenu : LicAudit (ai/tools/lic_audit.gd) : audit des licences tierces : inventaire des dependances, compatibilites, obligations, rapport.
TOOLs : licaudit_run. Commande : /licaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de licensekit (en-tetes) par les tiers, inventaire sur le principe de datacatalogkit, compatibilites declarees, rapport sur le modele de projectreportkit.

### 1199. zenithkit

Contenu : Zenith (ai/tools/zenith.gd) : bilan des 1200 : inventaire des 1200 monolithes de roadmap, taux de completetion, dettes restantes, rapport de cloture du volet 12.
TOOLs : zenith_run. Commande : /zenith. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : suite d'apogeekit (1100), metriques sur le principe de finalmetricskit, dettes par debttrackerkit, perspective par avenirkit.

### 1200. avenirkit

Contenu : Avenir (ai/tools/avenir.gd) : l'apres-1200 : feuille de route des prochaines generations, criteres de reprise, passation.
TOOLs : avenir_run. Commande : /avenir. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (feuilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cloture du volet 12 apres zenithkit (bilan), suite de nextgenkit (prochaine generation) et transmissionkit (passation), criteres par criteriakit.