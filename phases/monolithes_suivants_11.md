# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 11 (1001 a 1100)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800), volet 9 (801 a 900) et volet 10 (901 a 1000). Premier volet post-millier : ces 100 monolithes (1001 a 1100, lots 101 a 110) couvrent l'analyse apres-1000 confirmee par Jules : distribution et commercialisation, audit et correction Godot 4 du cahier des charges de finalisation (scenes et cameras, physique, shaders fractals et post-traitement, performance et signaux), outils developpeur du recoupement encore sans module dedie, migration et compatibilite, retours utilisateur et support, demarrage et boucle principale, lancement commercial. A construire UNIQUEMENT apres la completetion totale des volets 1 a 10, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 1000 noms des volets 1 a 10 (verification mecanique faite contre les listes completes ; 1 candidat remplace apres collision : shaderguardkit->shaderfailkit). Le projet reste 100 % local, gratuit, open-source (MIT/FOSS, usage commercial autorise) : la commercialisation couvre l'emballage, la distribution et le support, jamais un mecanisme de paiement ni de DRM.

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 10 (exportkit, buildkit, zipguardkit, artifactkit, exportguardkit, buildprecheckkit, buildpostcheckkit, exportgridkit, deploynotekit, buildrehearskit, shipkit, releasecheckkit, releasenoteskit, readinesskit, upgradepathkit, qualitygatekit, standardskit, licensekit, whatsnewkit, helpdockit, i18nkit, telemkit, rollbackkit, sessionkit, memkit, budgetkit, analysekit, debug, validator, themekit, cmdkit, agentcorekit, protocolkit, androidprepkit, macosprepkit, versionbumpkit, versionlockkit, finalverkit, finaldocskit, finalmetricskit, creditskit, regresssuitekit, covergapkit, evlogkit, hashguardkit, timeserieskit, trendkit, alertrulekit, incidentkit, postmortemkit, degradelibkit, probekit, criteriakit, depgraphkit, lottrackerkit, roadmapperkit, policycheckkit, hardeningkit, secretlifekit, rotakeykit, secauditkit, privacykit, logmaskkit, anonlogkit, offlinequeuekit, offlinefirstkit, watchdirkit, watchdogkit, envcheckkit, healthscorekit, coldstartkit, bootorderkit, shutseqkit, mainloopkit, frametimekit, fpsprobekit, nodebudgetkit, scenepoolkit, respreloadkit, sceneunloadkit, sceneloadkit, signaldeclkit, signalmapkit, inputcheckkit, sceneparitykit, uidcheckkit, shaderbudgetkit, shaderprecompkit, materialauditkit, viewportguardkit, vsynckit, cullauditkit, texmemkit, lightbudgetkit, zoomregionkit, focusmodekit, contextmenukit, dragdropkit, windowkit, panelayoutkit, inputkit, keybindkit, uiprofilekit, palettegenkit, paletteextractkit, colorscalekit, iconexportkit, imgquantkit, knnkit, semsearch, communitykit, statmath, ftindexkit, locexportkit, docsbuildkit, cronkit, dailydigestkit, tourpointkit, onboardkit, feedbackkit, migratekit, datamigrkit, schemaevolkit, schemacheckkit, referintkit, duprowkit, datacatalogkit, jsondiffkit, binformatkit, dataportkit, fssnapkit, backuprotakit, longpathkit, caseconflictkit, dirwatchkit, spikesimkit, ramploadkit, soakkit, queueschedkit, reqqueuekit, prioqueuekit, resumepointkit, idleschedkit, yieldkit, supervisorkit, bridgehealthkit, mockclockkit, testseedkit, fixturekit, testgenkit, testkit, goldfilekit, protocoverkit, debttrackerkit, patcherkit, distchannelkit et les voisins de ce volet). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 101 (1001-1010) : distribution et stores — mise en ligne commerciale — priorite 1 (nouveau)

### 1001. storepackkit

Contenu : StorePack (ai/tools/store_pack.gd) : empaquetage par boutique : profils de distribution (Steam, Itch.io, GOG, Epic, MS Store), regles de fichiers par canal, archives produites puis reverifiees, rapport.
TOOLs : storepack_build, storepack_check. Commande : /storepack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur exportkit (builds), zipguardkit (archives), artifactkit (artefacts), deploynotekit (notes par canal), canaux par distchannelkit.

### 1002. signexekit

Contenu : SignExec (ai/tools/sign_exec.gd) : signature de binaires : empreintes par plateforme, enveloppes de signature declarees (cle locale, outil externe optionnel), verification avant mise en ligne, rapport.
TOOLs : signexec_sign, signexec_verify. Commande : /signexec. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (enveloppes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de signcheckkit (verifications generales) par la signature d'executables, cles par distkeykit, empreintes par hashguardkit, integre a storepackkit et goldmasterkit.

### 1003. eulakit

Contenu : EulaKit (ai/tools/eula_kit.gd) : licence utilisateur final : gabarit bilingue fr/en, insertion du nom de version, verification de presence dans les builds, export texte brut.
TOOLs : eula_render, eula_check. Commande : /eula. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de licensekit (en-tetes de code) par la licence utilisateur, gabarits par scaffold (principe), verification sur le modele de lic_check, mentions par creditrollkit.

### 1004. productpagekit

Contenu : ProductPage (ai/tools/product_page.gd) : fiche produit : description bilingue, exigences materielles, nouveautes de version, captures referencees, export markdown et texte.
TOOLs : productpage_render, productpage_export. Commande : /productpage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fiches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur whatsnewkit (nouveautes), releasenoteskit (notes), uisnapshotkit (captures), export sur le modele de docsbuildkit.

### 1005. storeassetkit

Contenu : StoreAsset (outils/dist/store_asset.gd) : assets de boutique : icone, bannieres et captures aux tailles declarees par canal, recadrage et export, rapport de conformite.
TOOLs : storeasset_build, storeasset_check. Commande : /storeasset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tailles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur iconexportkit (icones), imgquantkit (poids), palettegenkit (coherence visuelle), tailles par distchannelkit.

### 1006. distchannelkit

Contenu : DistChannel (ai/tools/dist_channel.gd) : canaux de distribution : declaration des canaux (stable, beta, par boutique), fichiers obligatoires, metadonnees, versions cibles, rapport.
TOOLs : distchannel_list, distchannel_set. Commande : /distchannel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (canaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de exportgridkit (matrice d'export) par les canaux de vente, versions par versionpolicykit, metadonnees par productpagekit.

### 1007. packverkit

Contenu : PackVer (ai/tools/pack_ver.gd) : empaquetage versionne : archive par plateforme avec numero de version, empreintes, manifeste de contenu, verification d'integrite.
TOOLs : packver_build, packver_verify. Commande : /packver. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : generalise le principe de mod_pack (packmod) a la distribution, versions par finalverkit, empreintes par hashguardkit, archives par zipguardkit.

### 1008. uploadcheckkit

Contenu : UploadCheck (ai/tools/upload_check.gd) : controle avant mise en ligne : taille totale, fichiers obligatoires par canal, metadonnees completes, liste de blocage, verdict GO/NO-GO motive.
TOOLs : uploadcheck_run. Commande : /uploadcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (controles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur buildpostcheckkit (post-build) et exportguardkit (garde d'export), complete releasecheckkit pour la mise en ligne, verdict sur le modele de qualitygatekit.

### 1009. distkeykit

Contenu : DistKey (ai/tools/dist_key.gd) : secrets de distribution : cles de signature et d'acces depots stockees localement chiffrees, rotation, jamais en clair sur disque, rapport.
TOOLs : distkey_add, distkey_rotate. Commande : /distkey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (coffres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de secretlifekit (cycle de vie des secrets) par la distribution, chiffrement sur le principe de cryptkit, rotation sur le principe de rotakeykit, audit par secauditkit.

### 1010. distrehearskit

Contenu : DistRehears (ai/tools/dist_rehears.gd) : repetition de mise en ligne : parcours complet simule (pack, signature, controles, depot factice), points de blocage, rapport horodate.
TOOLs : distrehears_run. Commande : /distrehears. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de buildrehearskit (repetition de build) par la publication, chainage de storepackkit, signexekit et uploadcheckkit, journal par evlogkit.

## Lot 102 (1011-1020) : audit Godot 4 — scenes et cameras (cahier des charges de finalisation)

### 1011. scenehierarkit

Contenu : SceneHierar (ai/tools/scene_hierar.gd) : audit de hierarchie de scene : profondeur, noeuds attendus (Node2D/Node3D, CanvasLayer, WorldEnvironment), conventions de nommage, rapport.
TOOLs : scenehierar_audit. Commande : /scenehierar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sceneparitykit (parite scene/script) par la hierarchie, structure par validator, conventions par standardskit, noeuds par nodeauditkit.

### 1012. camrigkit

Contenu : CamRig (ai/core/cam_rig.gd) : rig de camera : suivi d'entite avec interpolation et amortissement reglables, zones mortes, bascule de cible sans saut.
TOOLs : camrig_attach, camrig_tune. Commande : /camrig. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de camfollowkit (suivi simple) par le rig complet, interpolation a horloge injectable, reglages par parampanelkit.

### 1013. zoomdynamkit

Contenu : ZoomDynam (ai/core/zoom_dynam.gd) : zoom dynamique : echelle continue bornee, vitesse adaptee au contenu, zoom vers le curseur, sans saccade.
TOOLs : zoomdynam_set, zoomdynam_focus. Commande : /zoomdynam. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zooms factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de zoomregionkit (zoom de zone) par le zoom continu, limites par parampanelkit, lissage par camrigkit.

### 1014. camfollowkit

Contenu : CamFollow (ai/core/cam_follow.gd) : suivi d'entites : cible principale, anticipation de trajectoire, transitions douces entre cibles, perte de cible geree.
TOOLs : camfollow_set, camfollow_next. Commande : /camfollow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (trajectoires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur camrigkit (rig), transitions par interpolations bornees, cibles par pickpreciskit, positions par posmemkit (principe).

### 1015. hudlayerkit

Contenu : HudLayer (ai/tools/hud_layer.gd) : HUD : CanvasLayer dedie, ordre des couches, menus contextuels ancre curseur, masquage propre, rapport de couches.
TOOLs : hudlayer_add, hudlayer_list. Commande : /hudlayer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (couches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de windowkit (fenetres) et panelayoutkit (panneaux) par le HUD de jeu, contextuels par contextmenukit, couches par overlaystackkit.

### 1016. parampanelkit

Contenu : ParamPanel (ai/tools/param_panel.gd) : controleurs temps reel : gravite, iterations fractales, reinitialisation ; curseurs bornes, application immediate, valeurs persistees.
TOOLs : parampanel_set, parampanel_reset. Commande : /parampanel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parametres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (preferences) par les parametres de simulation, persistence par sessionkit, bornes verifiees, panneau par uiprofilekit.

### 1017. sceneinstkit

Contenu : SceneInst (ai/core/scene_inst.gd) : instanciation propre : PackedScene chargees une fois, instances tracees, prechargement asynchrone, liberation comptable.
TOOLs : sceneinst_spawn, sceneinst_stats. Commande : /sceneinst. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenepoolkit (pool) par le cycle d'instanciation, prechargement sur le principe de respreloadkit, liberation sur le principe de sceneunloadkit, audit par freeauditkit.

### 1018. overlaystackkit

Contenu : OverlayStack (ai/core/overlay_stack.gd) : pile d'overlays : voile d'accueil, modales, bulles ; ordre, exclusivite, fermeture en chaine, etat consultable.
TOOLs : overlaystack_push, overlaystack_pop. Commande : /overlaystack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (piles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focusmodekit (mode focus) par la pile, voile d'accueil conforme aux objectifs, modales sur le principe de windowkit, etat par sessionkit.

### 1019. inputuikit

Contenu : InputUI (ai/core/input_ui.gd) : entrees d'interface : priorite souris/tactile entre HUD et monde, picking d'elements, glisser depose d'interface, conflits arbitres.
TOOLs : inputui_route, inputui_report. Commande : /inputui. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputkit (entrees generales) et inputcheckkit (audit) par l'arbitrage interface/monde, picking par pickpreciskit, raccourcis par keybindkit.

### 1020. scenecleankit

Contenu : SceneClean (ai/tools/scene_clean.gd) : nettoyage de scene : noeuds orphelins, instances hors champ a liberer, queue_free verifies, rapport avant/apres.
TOOLs : sceneclean_scan, sceneclean_run. Commande : /sceneclean. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de freeauditkit (audit) par l'action, orphelins sur le principe d'orphanfilekit, liberation sur le principe de sceneunloadkit, comptages par nodebudgetkit.

## Lot 103 (1021-1030) : audit Godot 4 — physique antigravite (cahier des charges de finalisation)

### 1021. rigidauditkit

Contenu : RigidAudit (ai/tools/rigid_audit.gd) : audit des corps rigides : masses, formes de collision, sommeil, vitesses extremes, corps problematiques listes.
TOOLs : rigidaudit_run. Commande : /rigidaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physkit (simulation) par l'audit, seuils par physbudgetkit, collisions par collideauditkit, rapports sur le modele de projectreportkit.

### 1022. gravzonekit

Contenu : GravZone (ai/core/grav_zone.gd) : zones de gravite : Area2D/Area3D avec override declare, superpositions arbitrees, transitions d'entree/sortie, rapport.
TOOLs : gravzone_add, gravzone_list. Commande : /gravzone. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physkit par les zones, champs continus par gravfieldkit, arbitrage par priorites declarees, visualisation par gravdebugkit.

### 1023. gravfieldkit

Contenu : GravField (ai/core/grav_field.gd) : champ gravitationnel : inversion, gravite zero, attracteurs et repulseurs dynamiques, forces cumulees plafonnees.
TOOLs : gravfield_set, gravfield_add. Commande : /gravfield. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (champs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gravzonekit (zones) par les champs continus, plafonds par physbudgetkit, determinisme par physstepkit, visualisation par gravdebugkit.

### 1024. draginertkit

Contenu : DragInert (ai/core/drag_inert.gd) : manipulation interactive : glisser avec inertie, lancer d'objets, vitesse au relacher bornee, reprise apres collision.
TOOLs : draginert_grab, draginert_throw. Commande : /draginert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (manipulations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dragdropkit (interface) par le monde physique, vitesses par physstepkit, selection par pickpreciskit, limites par physbudgetkit.

### 1025. pickpreciskit

Contenu : PickPrecis (ai/core/pick_precis.gd) : picking precis : selection d'objets sous le curseur, priorite par profondeur, tolerance reglable, collisions interface et environnement.
TOOLs : pickprecis_at, pickprecis_mode. Commande : /pickprecis. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (picks factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputuikit (arbitrage) par la precision, tolerance par parampanelkit, resultats plafonnes, usage par draginertkit.

### 1026. physstepkit

Contenu : PhysStep (ai/core/phys_step.gd) : physique deterministe : pas fixes, interpolation de rendu, logique de force exclusivement en _physics_process, horloge injectable.
TOOLs : physstep_config, physstep_report. Commande : /physstep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de physkit (simulation) par le determinisme, regle _physics_process du cahier des charges, replays par physreplaykit, mesures par frametimekit.

### 1027. physbudgetkit

Contenu : PhysBudget (ai/tools/phys_budget.gd) : budget physique : corps actifs plafonnes, degradation declaree (sommeil agressif, simplification), alertes, rapport.
TOOLs : physbudget_set, physbudget_report. Commande : /physbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nodebudgetkit (noeuds) par les corps, degradation sur le principe de degradelibkit, surveillance par perf, seuils sur le principe de probekit.

### 1028. collideauditkit

Contenu : CollideAudit (ai/tools/collide_audit.gd) : audit des collisions : couches et masques, paires couteuses, formes redondantes, recommandations.
TOOLs : collideaudit_run. Commande : /collideaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rigidauditkit (corps) par les paires, couts sur le principe de frameprofkit, regles par standardskit, rapports par debug.

### 1029. physreplaykit

Contenu : PhysReplay (ai/tools/phys_replay.gd) : replay physique : entrees et pas enregistres, rejeu deterministe, comparaison d'etats, reproduction de bugs.
TOOLs : physreplay_rec, physreplay_play. Commande : /physreplay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (replays factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : depend de physstepkit (determinisme), enregistrement sur le principe de sessionreplaykit, empreintes par hashguardkit, etats sur le principe de vers_dico (binserkit).

### 1030. gravdebugkit

Contenu : GravDebug (ai/tools/grav_debug.gd) : visualisation des champs : fleches de force, zones colorees, sondes de valeur, superposition activable, sans cout en release.
TOOLs : gravdebug_toggle, gravdebug_probe. Commande : /gravdebug. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (visualisations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complete gravfieldkit et gravzonekit, rendu par des noeuds de debug plafonnes, activation par devprofilekit, couleurs par colorscalekit.

## Lot 104 (1031-1040) : audit Godot 4 — shaders fractals et post-traitement (cahier des charges de finalisation)

### 1031. fractaloptkit

Contenu : FractalOpt (ai/tools/fractal_opt.gd) : optimisation des shaders fractals : resolution adaptee, iterations bornees, sortie anticipee, mesures avant/apres sans chute de FPS.
TOOLs : fractalopt_apply, fractalopt_bench. Commande : /fractalopt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de shaderbudgetkit (budget) par les fractals, mesures par shaderframekit, presets par parampanelkit, cible gl_compatibility par shadercompkit.

### 1032. fractallookit

Contenu : FractalLOD (ai/core/fractal_lod.gd) : LOD fractal : iterations adaptees au zoom, budget de pixels par region, degradation douce, rapport.
TOOLs : fractallod_set, fractallod_report. Commande : /fractallod. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (niveaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fractaloptkit (optimisation) par le niveau de detail, zoom par zoomdynamkit, budgets par shaderbudgetkit, seuils sur le principe de probekit.

### 1033. shaderpostkit

Contenu : ShaderPost (ai/tools/shader_post.gd) : post-traitement : glow, aberrations chromatiques, effets de distorsion ; intensites reglables, presets, cout mesure.
TOOLs : shaderpost_set, shaderpost_preset. Commande : /shaderpost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (effets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de postchainkit (chaine) par les effets, presets sur le principe de uiprofilekit, cout par shaderframekit, activation par parampanelkit.

### 1034. gravdistortkit

Contenu : GravDistort (ai/tools/grav_distort.gd) : distorsion gravitationnelle : deformation de l'image autour des masses, rayon et force reglables, repli sans effet si budget depasse.
TOOLs : gravdistort_set. Commande : /gravdistort. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (deformations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : depend de gravfieldkit (masses), effet par shader, budget par physbudgetkit et shaderbudgetkit, repli par shaderfailkit.

### 1035. shaderframekit

Contenu : ShaderFrame (ai/tools/shader_frame.gd) : mesure par shader : temps GPU estimes, FPS avec et sans effet, classement des couts, rapport.
TOOLs : shaderframe_run. Commande : /shaderframe. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (frames) et fpsprobekit (sondes) par le detail shader, methodes sur le principe de benchsuitekit, seuils par perfregkit.

### 1036. shadercompkit

Contenu : ShaderComp (ai/tools/shader_comp.gd) : compatibilite gl_compatibility : fonctions non supportees, replis declares, audit des .gdshader du projet.
TOOLs : shadercomp_audit. Commande : /shadercomp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de analysekit (lint GDScript) par les shaders, cible gl_compatibility imposee par les objectifs, replis par shaderfailkit, precompilation par shaderprecompkit.

### 1037. shaderhotkit

Contenu : ShaderHot (ai/tools/shader_hot.gd) : rechargement a chaud : surveillance des .gdshader, validation avant application, retour arriere si erreur, journal.
TOOLs : shaderhot_watch, shaderhot_reload. Commande : /shaderhot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rechargements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hotreloadkit (scripts) par les shaders, surveillance sur le principe de watchdirkit, validation par shadercompkit, retour sur le principe de rollbackkit.

### 1038. palettizekit

Contenu : Palettize (ai/tools/palettize.gd) : palettes de rendu fractal : jeux de couleurs declares, interpolation, application au shader, apercu.
TOOLs : palettize_set, palettize_preview. Commande : /palettize. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de palettegenkit (generation) et paletteextractkit (extraction) par l'application fractale, coherence par colorscalekit, presets par parampanelkit.

### 1039. postchainkit

Contenu : PostChain (ai/core/post_chain.gd) : chaine de post-traitement : etapes ordonnees, toggles, cout cumule, degradation par etape si budget depasse.
TOOLs : postchain_set, postchain_report. Commande : /postchain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : organise shaderpostkit et gravdistortkit, budget par shaderbudgetkit, degradation sur le principe de degradelibkit, etat par sessionkit.

### 1040. shaderfailkit

Contenu : ShaderFail (ai/tools/shader_fail.gd) : garde-fous shader : compilation surveillee, timeout, repli declare (effet desactive, scene intacte), rapports d'echec.
TOOLs : shaderfail_arm, shaderfail_report. Commande : /shaderfail. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echecs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complete shadercompkit et shaderhotkit, timeouts stricts conformes aux objectifs, journal par evlogkit, alertes par healthkit.

## Lot 105 (1041-1050) : audit Godot 4 — performance, signaux et memoire (cahier des charges de finalisation)

### 1041. freeauditkit

Contenu : FreeAudit (ai/tools/free_audit.gd) : audit des liberations : queue_free attends, instances hors champ, compteurs avant/apres, fuites de noeuds listees.
TOOLs : freeaudit_run. Commande : /freeaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (compteurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nodebudgetkit (budget) par l'audit, liberation par scenecleankit, instances par sceneinstkit, rapports periodiques par healthreportkit.

### 1042. signalauditkit

Contenu : SignalAudit (ai/tools/signal_audit.gd) : audit des signaux : connexions en double, connexions vers objets liberes, deconnexions manquantes, rapport.
TOOLs : signalaudit_run. Commande : /signalaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (connexions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de signaldeclkit (declarations) et signalmapkit (carte) par les connexions vivantes, regle connect moderne du cahier des charges, gardes par validguardkit.

### 1043. validguardkit

Contenu : ValidGuard (ai/core/valid_guard.gd) : gardes de validite : is_instance_valid systematique avant acces, helpers d'acces sur, compteur de gardes declenchees.
TOOLs : validguard_on, validguard_stats. Commande : /validguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gardes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : applique la regle du cahier des charges, complete signalauditkit (sources d'acces), usage recommande dans les modules du volet, comptages par loopmetricskit.

### 1044. autoloadcostkit

Contenu : AutoloadCost (ai/tools/autoload_cost.gd) : cout des autoloads : temps d'initialisation par autoload, ordre, dependances, alertes sur les lents.
TOOLs : autoloadcost_run. Commande : /autoloadcost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de autoloadorderkit (ordre) par le cout, mesures a horloge injectable, budget par bootbudgetkit, rapport sur le modele de projectreportkit.

### 1045. framegapkit

Contenu : FrameGap (ai/tools/frame_gap.gd) : analyse des pics de frame : goulets par phase (entree, physique, rendu, interface), histogramme, causes principales declarees.
TOOLs : framegap_run. Commande : /framegap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pics factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps) par les pics, phases par loopmetricskit, allocation par allocspikekit, seuils par perfregkit.

### 1046. gdmemauditkit

Contenu : GdMemAudit (ai/tools/gdmem_audit.gd) : audit memoire GDScript : conteneurs retenus, gros objets persistants, dereferencement manquant, rapport par module.
TOOLs : gdmemaudit_run. Commande : /gdmemaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conteneurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memprofilekit (profil) par le detail GDScript, cibles zero-allocation sur le principe de zerokit, pics par allocspikekit, plafonds par budgetkit.

### 1047. resrefauditkit

Contenu : ResRefAudit (ai/tools/resref_audit.gd) : audit des references de ressources : cycles, preloads inutiles, ressources chargees deux fois, recommandations.
TOOLs : resrefaudit_run. Commande : /resrefaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de resdepkit (dependances) par les cycles, preloads par preloadauditkit, unicite sur le principe de dedupmemkit, rapports par analysekit.

### 1048. threadauditkit

Contenu : ThreadAudit (ai/tools/thread_audit.gd) : audit des threads : appels d'interface depuis un thread, call_deferred verifies, sections critiques, rapport.
TOOLs : threadaudit_run. Commande : /threadaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (threads factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de la regle AgentThreadPool (call_deferred obligatoire) par l'audit, synchronisation sur le principe de mpsckit, verrous sur le principe de missionkit, rapports par debug.

### 1049. allocspikekit

Contenu : AllocSpike (ai/tools/alloc_spike.gd) : pics d'allocation : mesures par frame, sources declarees, alertes au depassement, historique plafonne.
TOOLs : allocspike_run. Commande : /allocspike. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pics factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gcpressurekit (pression) par les pics, mesures par framegapkit, cibles zero-allocation sur le principe de zerokit, alertes par alertrulekit.

### 1050. perfregkit

Contenu : PerfReg (ai/tools/perf_reg.gd) : regression de performance : seuils par scene et par mode, comparaison aux executions precedentes, verdict, historique.
TOOLs : perfreg_check, perfreg_history. Commande : /perfreg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de benchregkit (bancs) par les seuils de scene, mesures par shaderframekit et framegapkit, verdict sur le modele de qualitygatekit, historique par timeserieskit.

## Lot 106 (1051-1060) : outils developpeur manquants (recoupement inventaire)

### 1051. refsmakit

Contenu : RefSma (ai/tools/refsma.gd) : refactoring semantique : extraction de fonction, inlining, deplacement avec portee, verification par analyse avant/apres, retour arriere.
TOOLs : refsma_extract, refsma_inline. Commande : /refsma. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (transformations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rename_symbol et map_deps (agentcorekit) par les transformations, analyse par analysekit, securite par rollbackkit, tests par testgenkit.

### 1052. gitbridgekit

Contenu : GitBridge (ai/tools/git_bridge.gd) : integration git locale : status, diff, commit, historique court, sans dependance lourde, lecture seule par defaut.
TOOLs : gitbridge_status, gitbridge_commit. Commande : /gitbridge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (depots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gitstatkit (statistiques) par les operations, diffs sur le principe de difftextkit, securite sur le principe de PathGuard (liveops), instantanes par backuprotakit.

### 1053. sqlitelocalkit

Contenu : SqliteLocal (ai/tools/sqlite_local.gd) : persistance SQLite locale : schema declare, requetes plafonnees, transactions, migration simple, repli JSON.
TOOLs : sqlitelocal_query, sqlitelocal_migrate. Commande : /sqlitelocal. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (bases factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement des JSON user:// (memkit, sessionkit) par une base, migrations par migrunnerkit, integrite par dataverifykit, repli par blobstorekit.

### 1054. lspbridgekit

Contenu : LspBridge (ai/tools/lsp_bridge.gd) : pont serveur de langage : diagnostics, completion, definition et references via un serveur local optionnel, repli sans LSP.
TOOLs : lspbridge_diag, lspbridge_goto. Commande : /lspbridge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (diagnostics factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de list_symbols et map_deps (agentcorekit) par le protocole LSP, diagnostics par analysekit, processus cote orchestrator (PowerShell), repli sur le principe d'offlinefirstkit.

### 1055. projmigrakit

Contenu : ProjMigra (ai/tools/proj_migra.gd) : migration de projet : plan de passage de version, etapes verifiees, reprise apres interruption, rapport.
TOOLs : projmigra_plan, projmigra_run. Commande : /projmigra. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de migratekit (principe) et upgradepathkit (chemin de mise a niveau) par l'execution, moteur par migrunnerkit, sauvegarde par premigrakit, verdicts par migrtestkit.

### 1056. feedbacklokit

Contenu : FeedbackLo (ai/tools/feedback_lo.gd) : retours utilisateur structures : formulaire local, categorie et severite, pieces jointes locales plafonnees, export.
TOOLs : feedbacklo_add, feedbacklo_export. Commande : /feedbacklo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (retours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de feedbackkit (boucle interne) par l'utilisateur final, categories par taxonomie declaree, export sur le principe de locexportkit, analyse par feedbackclusterkit.

### 1057. mainloopctlkit

Contenu : MainLoopCtl (ai/core/mainloop_ctl.gd) : controle de boucle principale : cadence cible, taches par phase, degradation declaree, rapport.
TOOLs : mainloopctl_set, mainloopctl_report. Commande : /mainloopctl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cadences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mainloopkit (boucle) par le controle, phases par loopmetricskit, degradation sur le principe de degradelibkit, supervision par supervisorkit.

### 1058. bootseqkit

Contenu : BootSeq (ai/tools/boot_seq.gd) : sequence de demarrage verifiee : etapes declarees, timeouts, reprise apres echec, rapport horodate.
TOOLs : bootseq_run, bootseq_report. Commande : /bootseq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bootorderkit (ordre) et coldstartkit (demarrage a froid) par la verification, budgets par bootbudgetkit, journal sur le principe de bootreportkit, reprise sur le principe de resumepointkit.

### 1059. workspacetplkit

Contenu : WorkspaceTpl (ai/tools/workspace_tpl.gd) : gabarits de sous-projets : workspace preconfigure par type de mission, fichiers de base, regles d'ecriture, rapport.
TOOLs : workspacetpl_new, workspacetpl_list. Commande : /workspacetpl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de workspacekit (workspaces) et scaffold (gabarits) par les profils de mission, isolation par les regles existantes, gabarits versionnes par schemaversionkit.

### 1060. devprofilekit

Contenu : DevProfile (ai/tools/dev_profile.gd) : profils developpeur : verbosite, panneaux de debug actifs, journaux cibles, bascule rapide, rapport.
TOOLs : devprofile_set, devprofile_list. Commande : /devprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (preferences) par les profils de developpement, journaux par telemkit et logviewkit, visualisations par gravdebugkit, persistence par sessionkit.

## Lot 107 (1061-1070) : migration et compatibilite

### 1061. schemaversionkit

Contenu : SchemaVersion (ai/tools/schema_version.gd) : versionnage de schema : numero de version par type de fichier, registre des versions, detection a la lecture.
TOOLs : schemaversion_get, schemaversion_set. Commande : /schemaversion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemaevolkit (evolution) et schemacheckkit (controle) par le registre, socle de migrunnerkit, empreintes par hashguardkit.

### 1062. migrunnerkit

Contenu : MigRunner (ai/tools/mig_runner.gd) : moteur de migration : pas a pas declare, point de reprise, journal par pas, verdict final.
TOOLs : migrunner_run, migrunner_resume. Commande : /migrunner. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (migrations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datamigrkit (donnees) par le moteur general, plans par projmigrakit, reprise sur le principe de resumepointkit, journal par evlogkit.

### 1063. premigrakit

Contenu : PreMigra (ai/tools/pre_migra.gd) : sauvegarde pre-migration : instantane complet des fichiers cibles, plan de retour arriere, verification de l'instantane.
TOOLs : premigra_backup, premigra_verify. Commande : /premigra. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instantanes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backuprotakit (rotation) par la sauvegarde de migration, instantanes sur le principe de fssnapkit, retour par migrrollbackkit, empreintes par hashguardkit.

### 1064. compatmatrixkit

Contenu : CompatMatrix (ai/tools/compat_matrix.gd) : matrice de compatibilite : versions du moteur testees, degrades acceptes, verdicts par configuration.
TOOLs : compatmatrix_run, compatmatrix_show. Commande : /compatmatrix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (matrices factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de envmatrixkit (matrices d'environnement) par le moteur, Godot 4.7 cible, verdicts sur le modele de qualitygatekit, historique par timeserieskit.

### 1065. legacyloadkit

Contenu : LegacyLoad (ai/tools/legacy_load.gd) : lecture des anciens formats : v3 a v5 en lecture seule, conversion a la volee, jamais d'ecriture sur l'original.
TOOLs : legacyload_read, legacyload_list. Commande : /legacyload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de archeokit (archive) par la lecture, formats sur le principe de binformatkit, conversion sur le principe de dataportkit, securite par premigrakit.

### 1066. dataverifykit

Contenu : DataVerify (ai/tools/data_verify.gd) : verification d'integrite : comptages, checksums, echantillonnage, comparaison avant/apres migration, rapport.
TOOLs : dataverify_run. Commande : /dataverify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verifications factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de referintkit (references) par l'integrite globale, checksums sur le principe de hashguardkit, echantillons sur le principe de testseedkit, rapports sur le modele de projectreportkit.

### 1067. migrrollbackkit

Contenu : MigRollback (ai/tools/mig_rollback.gd) : retour arriere de migration : restauration depuis premigrakit, verification, rapport de cause.
TOOLs : migrrollback_run. Commande : /migrrollback. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (restaurations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complete premigrakit et migrunnerkit, restauration sur le principe de rollbackkit, verification par dataverifykit, cause sur le principe de postmortemkit.

### 1068. platportkit

Contenu : PlatPort (ai/tools/plat_port.gd) : portage entre plateformes : chemins, casse, separateurs, ressources specifiques, rapport de differences.
TOOLs : platport_scan, platport_fix. Commande : /platport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (portages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de androidprepkit et macosprepkit (preparation) par la portabilite du code, longs chemins sur le principe de longpathkit, casse sur le principe de caseconflictkit, cibles par exportgridkit.

### 1069. cfgmergkit

Contenu : CfgMerg (ai/tools/cfg_merg.gd) : fusion de configurations : preferences locales conservees, nouvelles cles par defaut, conflits arbitres, rapport.
TOOLs : cfgmerg_run. Commande : /cfgmerg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fusions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (preferences) par la fusion de versions, diffs sur le principe de jsondiffkit, arbitrage par regles declarees, journal par evlogkit.

### 1070. migrtestkit

Contenu : MigTest (ai/tools/mig_test.gd) : banc de tests de migration : jeux de donnees anciens, verdicts par pas, non-regression des lectures.
TOOLs : migrtest_run. Commande : /migrtest. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (bancs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (banc) par les migrations, jeux sur le principe de fixturekit, verdicts par migrunnerkit, regression sur le principe de regresssuitekit.

## Lot 108 (1071-1080) : retours utilisateur et support

### 1071. feedbackformkit

Contenu : FeedbackForm (ai/tools/feedback_form.gd) : formulaire de retour : categorie, severite, description, pieces jointes locales, envoi differe, jamais de reseau impose.
TOOLs : feedbackform_open, feedbackform_send. Commande : /feedbackform. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formulaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : interface de feedbacklokit, categories par taxonomie declaree, pieces plafonnees, file sur le principe d'offlinequeuekit, confidentialite par privacykit.

### 1072. diagbundlekit

Contenu : DiagBundle (ai/tools/diag_bundle.gd) : paquet de diagnostic : journaux filtres, env_report, empreintes de versions, anonymisation, archive unique.
TOOLs : diagbundle_build. Commande : /diagbundle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diagpackkit (paquet) par le support, anonymisation sur le principe d'anonlogkit, masquage par logmaskkit, archive sur le principe de packmod (mod_pack).

### 1073. crashuserkit

Contenu : CrashUser (ai/tools/crash_user.gd) : rapport de crash lisible : cause probable en langage simple, solutions proposees, lien vers le paquet de diagnostic.
TOOLs : crashuser_render. Commande : /crashuser. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debug (CrashShield) par la lecture utilisateur, causes sur le principe de postmortemkit, solutions par catalogue declare, paquet par diagbundlekit.

### 1074. supportfaqkit

Contenu : SupportFaq (ai/tools/support_faq.gd) : FAQ de support : entrees auto-enrichies depuis les retours, dedoublonnage, recherche, export.
TOOLs : supportfaq_add, supportfaq_search. Commande : /supportfaq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de helpdockit (aide vivante) par le support, dedoublonnage sur le principe de duprowkit, recherche sur le principe de semsearch, export sur le modele de docsbuildkit.

### 1075. firstlaunchkit

Contenu : FirstLaunch (ai/tools/first_launch.gd) : premier lancement : verification materiel, choix de mode (eco/equilibre/performance), tutoriel court, rapport.
TOOLs : firstlaunch_run. Commande : /firstlaunch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (demarrages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'onboardkit (integration) par le tout premier lancement, materiel sur le principe d'envcheckkit, modes par les profils PerfGuard, tutoriel sur le principe de tourpointkit.

### 1076. healthreportkit

Contenu : HealthReport (ai/tools/health_report.gd) : rapport de sante periodique : RAM, VRAM, disque, erreurs recentes, tendance, lisible utilisateur.
TOOLs : healthreport_run. Commande : /healthreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rapports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de healthscorekit (score) par le rapport lisible, mesures par perf et env_report, tendance sur le principe de trendkit, periode sur le principe de cronkit.

### 1077. feedbackclusterkit

Contenu : FeedbackCluster (ai/tools/feedback_cluster.gd) : regroupement des retours similaires : clusters par texte, effectifs, evolution, rapport.
TOOLs : feedbackcluster_run. Commande : /feedbackcluster. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (clusters factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de feedbacklokit (collecte) par l'analyse, similarite sur le principe de knnkit, clusters sur le principe de communitykit, effectifs sur le principe de statmath.

### 1078. roadmapuserkit

Contenu : RoadmapUser (ai/tools/roadmap_user.gd) : votes et priorites des demandes utilisateurs : comptage local, ponderation, export, alimentation de la roadmap.
TOOLs : roadmapuser_vote, roadmapuser_report. Commande : /roadmapuser. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (votes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de feedbackclusterkit (clusters) par la priorite, votes plafonnes et horodates, export sur le principe de locexportkit, lecture sur le principe de roadmapkit.

### 1079. notifdigestkit

Contenu : NotifDigest (ai/tools/notif_digest.gd) : digest des nouveautes : resume periodique des changements de version, lecture utilisateur, historique.
TOOLs : notifdigest_build. Commande : /notifdigest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (digests factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de whatsnewkit (nouveautes) et dailydigestkit (digest quotidien) par le digest de version, periode sur le principe de cronkit, export sur le modele de docsbuildkit.

### 1080. supportlogkit

Contenu : SupportLog (ai/tools/support_log.gd) : journal de support : evenements horodates, rotation, recherche, export pour assistance.
TOOLs : supportlog_add, supportlog_search. Commande : /supportlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (journaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de telemkit (telemetrie) par le support, rotation sur le principe de backuprotakit, recherche sur le principe de ftindexkit, export sur le principe de locexportkit.

## Lot 109 (1081-1090) : demarrage, boucle principale et reprise

### 1081. mainloopguardkit

Contenu : MainLoopGuard (ai/core/mainloop_guard.gd) : surveillance de la boucle : gels detectes, reprise, rapport d'incident, seuils declares.
TOOLs : mainloopguard_arm, mainloopguard_report. Commande : /mainloopguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de watchdogkit (processus) par la boucle, gels sur le principe de CrashShield (debug), seuils sur le principe de probekit, incidents sur le principe d'incidentkit.

### 1082. bootbudgetkit

Contenu : BootBudget (ai/tools/boot_budget.gd) : budget de demarrage : temps par etape, alerte au depassement, parallelisation declaree, historique.
TOOLs : bootbudget_set, bootbudget_report. Commande : /bootbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bootseqkit (sequence) par le budget, mesures par autoloadcostkit, historique par timeserieskit, alertes par alertrulekit.

### 1083. splashseqkit

Contenu : SplashSeq (ai/core/splash_seq.gd) : sequence d'accueil : progression reelle des chargements, etapes affichees, saut possible, fin propre.
TOOLs : splashseq_set, splashseq_skip. Commande : /splashseq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bootseqkit (sequence) par l'affichage, progression par bootbudgetkit, etapes par loopmetricskit, affichage par overlaystackkit.

### 1084. stoporderkit

Contenu : StopOrder (ai/tools/stop_order.gd) : ordre d'arret : dependances entre sous-systemes, arret en ordre inverse, sauvegardes avant arret, rapport.
TOOLs : stoporder_run. Commande : /stoporder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arrets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de shutseqkit (sequence d'arret) par les dependances, graphe sur le principe de depgraphkit, sauvegardes sur le principe de backuprotakit, rapport sur le principe de bootreportkit.

### 1085. idleloopkit

Contenu : IdleLoop (ai/core/idle_loop.gd) : travail en boucle inactive : taches de fond differees, plafonds de temps par frame, reprise au prochain idle.
TOOLs : idleloop_push, idleloop_stats. Commande : /idleloop. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (taches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'idleschedkit (planification) par la boucle, plafonds mesures par framegapkit, taches sur le principe de queueschedkit, pause sur le principe de yieldkit.

### 1086. wakeguardkit

Contenu : WakeGuard (ai/core/wake_guard.gd) : reprise apres veille : horloges recalees, timers verifies, reconnexion Ollama, rapport.
TOOLs : wakeguard_check. Commande : /wakeguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (veilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de watchdogkit (watchdog Ollama) par la veille, reconnexion sur le principe de bridgehealthkit, horloges par mockclockkit (tests), rapport par evlogkit.

### 1087. fpscalibkit

Contenu : FpsCalib (ai/tools/fps_calib.gd) : calibration des cadences : vsync, plafonds par mode, hysteresis, mesures de stabilite.
TOOLs : fpscalib_run, fpscalib_set. Commande : /fpscalib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (calibrages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de vsynckit (vsync) par la calibration, modes par les profils PerfGuard, mesures par frametimekit, hysteresis par les regles existantes.

### 1088. inputloopkit

Contenu : InputLoop (ai/core/input_loop.gd) : boucle d'entrees : latence mesuree, files d'evenements plafonnees, priorites, rapport.
TOOLs : inputloop_report, inputloop_tune. Commande : /inputloop. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement d'inputlagkit (latence) par la boucle, files sur le principe de reqqueuekit, priorites sur le principe de prioqueuekit, mesures par framegapkit.

### 1089. loopmetricskit

Contenu : LoopMetrics (ai/tools/loop_metrics.gd) : metriques de boucle : tours, temps par phase, historique plafonne, export.
TOOLs : loopmetrics_run, loopmetrics_export. Commande : /loopmetrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (metriques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de telemkit (telemetrie) par la boucle, phases par mainloopctlkit, historique sur le principe de timeserieskit, export sur le principe de locexportkit.

### 1090. loopdrillkit

Contenu : LoopDrill (ai/tools/loop_drill.gd) : exercices de charge : stress planifie de la boucle, seuils, verdicts, rapport.
TOOLs : loopdrill_run. Commande : /loopdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (stress factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de spikesimkit (pics) par la boucle, charge sur le principe de ramploadkit, seuils par perfregkit, verdicts sur le modele de qualitygatekit.

## Lot 110 (1091-1100) : gouvernance — lancement commercial et cloture du volet 11

### 1091. launchcheckkit

Contenu : LaunchCheck (ai/tools/launch_check.gd) : porte de lancement : toutes les cases vertes (builds par canal, licence, docs, tests, signatures), verdict GO/NO-GO motive.
TOOLs : launchcheck_run. Commande : /launchcheck. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cases factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : agrege exportguardkit, buildpostcheckkit, uploadcheckkit, signexekit, licensekit et eulakit, docs par finaldocskit, tests par regresssuitekit, verdict sur le modele de qualitygatekit.

### 1092. goldmasterkit

Contenu : GoldMaster (ai/tools/gold_master.gd) : master de lancement : archive de reference par canal, empreintes, note de version figee, inventaire exhaustif.
TOOLs : goldmaster_build, goldmaster_verify. Commande : /goldmaster. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (archives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur packverkit (paquets), signexekit (signatures), finalverkit (version), empreintes sur le principe de hashguardkit, inventaire sur le principe de packmod.

### 1093. releaseplankit

Contenu : ReleasePlan (ai/tools/release_plan.gd) : plan de release : etapes, fenetres de temps, criteres de passage, dependances, suivi.
TOOLs : releaseplan_set, releaseplan_track. Commande : /releaseplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de roadmapperkit (roadmap) par la release, criteres par criteriakit, dependances sur le principe de depgraphkit, suivi sur le principe de lottrackerkit.

### 1094. postlaunchkit

Contenu : PostLaunch (ai/tools/post_launch.gd) : surveillance post-lancement : incidents locaux, retours, hotfixes en attente, tableau de bord.
TOOLs : postlaunch_board, postlaunch_report. Commande : /postlaunch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de telemkit (telemetrie) par la periode de lancement, retours par feedbacklokit, incidents sur le principe d'incidentkit, hotfixes par hotfixflowkit.

### 1095. hotfixflowkit

Contenu : HotfixFlow (ai/tools/hotfix_flow.gd) : flux de hotfix : declaration, correctif teste, repack, republication, verification.
TOOLs : hotfixflow_open, hotfixflow_ship. Commande : /hotfixflow. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (flux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de patcherkit (patchs) par le cycle de publication, tests sur le principe de regresssuitekit, repack par packverkit, republication par uploadcheckkit.

### 1096. versionpolicykit

Contenu : VersionPolicy (ai/tools/version_policy.gd) : politique de versionnement : semver, canaux stable/beta, regles de montee, verification de conformite.
TOOLs : versionpolicy_set, versionpolicy_check. Commande : /versionpolicy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de versionbumpkit (increment) et versionlockkit (verrou) par la politique, canaux par distchannelkit, conformite sur le principe de policycheckkit.

### 1097. i18npackkit

Contenu : I18nPack (ai/tools/i18n_pack.gd) : paquet de traduction : cles fr/en completes pour la release, cles manquantes listees, export.
TOOLs : i18npack_check, i18npack_export. Commande : /i18npack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de i18nkit (traductions) par le paquet de release, cles des modules du volet, manquants sur le principe de covergapkit, export sur le principe de locexportkit.

### 1098. creditrollkit

Contenu : CreditRoll (ai/tools/credit_roll.gd) : credits complets : contributeurs, licences tierces, mentions obligatoires, ecran de credits, export texte.
TOOLs : creditroll_build, creditroll_export. Commande : /creditroll. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (credits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de creditskit (credits du millier) par l'ecran, licences par licensekit et eulakit, tiers par registre declare, export sur le modele de docsbuildkit.

### 1099. apogeekit

Contenu : Apogee (ai/tools/apogee.gd) : bilan des 1100 : inventaire des 1100 monolithes de roadmap, taux de completetion, dettes restantes, rapport de cloture du volet 11.
TOOLs : apogee_run. Commande : /apogee. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : suite des bilans consolidkit (600), bilankit (700), recapkit (800), panoramakit (900) et sommetkit (1000), metriques sur le principe de finalmetricskit, dettes par debttrackerkit.

### 1100. launchdaykit

Contenu : LaunchDay (ai/tools/launch_day.gd) : passation finale du lancement commercial : checklist du jour J, roles, messages, plan de repli, rapport de passation.
TOOLs : launchday_run. Commande : /launchday. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (checklists factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cloture du volet 11 apres apogeekit (bilan), s'appuie sur launchcheckkit (porte), goldmasterkit (master), releaseplankit (plan), passation sur le modele de transmissionkit.