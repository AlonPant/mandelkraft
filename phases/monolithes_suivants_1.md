# Roadmap 100 nouveaux monolithes Mandelkraft v1.0

Reference projet Mandelkrafter (Godot 4.7 + Ollama local). 100 nouveaux monolithes build_mandelkraft_*.ps1, reunis en 10 lots de 10, ordonnes selon la priorite de finalisation confirmee par Jules : (1) limitation memoire, (2) capacite du projet a se terminer lui-meme, (3) IA, (4) exports, (5) finalisation et utilitaires. Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump ni avec learningkit.

## Instructions communes de developpement (valables pour les 100)

1. Gabarit : monolithe PowerShell build_mandelkraft_<nom>.ps1, param([switch]$Forcer), [Console]::OutputEncoding UTF8, $TargetDir, Write-FileUtf8 (cree les parents, n'ecrase jamais un fichier existant), here-strings GDScript en tabs, section Verification standard v6.59 (ascii pur, zero walrus y compris dans les chaines via ":" + "=", accolades equilibrees, exit 1 si echec), message final [NOMKIT] termine.
2. Style GDScript : class_name XKit extends RefCounted, methode run(args) -> Dictionary retournant {ok, resultat, error}, self_test() -> Dictionary, francais sans accents, typage strict avec as, const sans constructeur de packed arrays, enums nommes, plafonds bornes partout, horloge injectable ou horodatage passe en parametre, ecritures atomiques tmp puis rename, regex compilees une seule fois, jamais de lambda multi-lignes, jamais d'attente active, jamais de class_name identique a un autoload.
3. Tests : tests/<nom>_test.gd headless, sans reseau, 6 a 9 tests, harnais SceneTree sans class_name, fin par quit(0/1), chaque test retourne true en derniere ligne.
4. Integration a chaque livraison : ajout aux $AllScripts ; extension de la whitelist $KnownMonolithes de base (derniere entree sans virgule) ; TOOLs de dispatch dans agentcorekit avec garde ResourceLoader.exists et prefixes de variables uniques par branche de match ; commande /<nom> et menu dans ui ; cles fr/en dans i18nkit ; lignes TOOL dans protocolkit et uidocs ; COMMANDS dans cmdkit.
5. Ordre d'execution : chaque monolithe s'execute APRES base, en ordre alphabetique dans la chaine ; patches project.godot idempotents ancrés sur une ligne toujours presente (MissionControl).
6. Rituel avant livraison : here-strings apparies, accolades/crochets/parentheses equilibres, ascii pur, zero walrus, taille < 1 024 000 octets, canvas neuf sous nom neuf mandelkraft-<nom>-v<version>, ancien canvas efface, corps byte-exact.
7. Validation finale par Jules : copier le corps sans l'entete frontmatter, regenerer dans un dossier propre, F5 sous Godot, /tests (banc), remonter uniquement les erreurs de console pour ciblage chirurgical.
8. Completetion totale d'un monolithe = (a) monolithe passe au harnais statique, (b) tests headless verts y compris anti-toujours-vert, (c) TOOLs branches dans le dispatch et le protocole, (d) commande et menu ui, (e) cles i18n, (f) documentation uidocs et ligne TOOL, (g) whitelist de base mise a jour, (h) savoir (KNOWLEDGE.md) mis a jour, (i) validation F5 + /tests par Jules sans regression.
9. Regle de qualite : seuls les monolithes totalement testes sont integres a un monolithe deja teste ; blocs atomiques sans troncature ; mettre a jour le savoir a chaque changement des .ps1.
10. Ressources : a chaque demande, toutes les ressources inutilisees vont a l'avancee de cette roadmap.

## Lot 1 (1-10) : limitation memoire Ollama et projet — priorite 1

### 1. ramguardkit

Contenu : RamGuard (ai/core/ram_guard.gd) : budget memoire global configurable, seuil de RAM libre minimale (1 Go par defaut, reglable meme en mode editeur), lecture OS.get_memory_info() defensif (available puis free), etats NOMINAL/STRICT/CRITIQUE, signaux de changement d'etat, politique de reaction parametrable.
TOOLs : ram_status, ram_set_min. Commande : /ram. Tests : 8.
Jusqu'a completetion : (1) ecrire le monolithe et les tests, (2) brancher les 2 TOOLs et la commande, (3) cles i18n fr/en, (4) whitelist base, (5) validation Jules F5 + /tests, (6) mise a jour du savoir. Evolutions futures : hysteresis reglable, historique d'etats, integration PerfGuard en lecture seule.

### 2. ollamactlkit

Contenu : OllamaCtl (ai/net/ollama_ctl.gd) : controle du daemon Ollama : etat (127.0.0.1:11434/api/ps), dechargement de modeles (keep_alive 0), keep_alive configurable, num_parallel, kill propre du processus via pid OS.create_process, jamals OS.execute bloquant pour la gestion du processus.
TOOLs : ollama_ps, ollama_unload, ollama_keepalive. Commande : /ollamactl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests avec serveur HTTP factice injectable, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : file d'attente des requetes d'administration, mode eco automatique pilote par ramguardkit.

### 3. modelunloadkit

Contenu : ModelUnload (ai/net/model_unload.gd) : inventaire des modeles charges, dechargement LRU au-dela d'un plafond d'empreinte (<= 700 Mo par modele compact), file de chargement sequentielle, politesse de dechargement (jamais pendant une inference).
TOOLs : model_list, model_unload_lru. Commande : /models. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : coordination avec modelpickkit pour le rechargement, statistiques d'usage par modele.

### 4. memsentrykit

Contenu : MemSentry (ai/core/mem_sentry.gd) : sonde memoire haute frequence parametrable (defaut toutes les 5 s), anneau circulaire pre-alloue de mesures (RAM libre, RAM totale), detection de tendance (baisse continue), alertes plafonnees, horloge injectable.
TOOLs : mem_sentry_start, mem_sentry_report. Commande : /memsentry. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : declencheurs d'actions branches sur ramguardkit, export CSV des mesures.

### 5. swapguardkit

Contenu : SwapGuard (ai/core/swap_guard.gd) : surveillance de la pression memoire (page file, disque systeme via OS et PowerShell pont), alertes de saturation, purge des tampons internes du projet, rapport de pression.
TOOLs : swap_status, swap_purge. Commande : /swap. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests (valeurs injectees en argument, pas de dependance OS en test), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : seuils par disque, integration memsentrykit.

### 6. vramguardkit

Contenu : VramGuard (ai/core/vram_guard.gd) : budget VRAM GTX 960 2 Go : estimation d'empreinte des textures et buffers generes, plafond configurable, refus d'allocation au-dela, rapport.
TOOLs : vram_status, vram_set_budget. Commande : /vram. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (estimations pures, sans GPU), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : coordination avec imggenkit (plafond 512x512), mesurereelle si API disponible.

### 7. backgroundthrottlekit

Contenu : BackgroundThrottle (ai/core/bg_throttle.gd) : limitation des taches de fond quand l'utilisateur travaille : detection d'activite (fenetre editeur focus), pause/reprise des agents secondaires, niveaux de throttle, horloge injectable.
TOOLs : throttle_set, throttle_status. Commande : /throttle. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : profils par heure, integration background watcher de l'ui.

### 8. assetmemkit

Contenu : AssetMem (ai/tools/asset_mem.gd) : budget memoire pendant la creation d'assets : suivi par asset genere (taille estimee), purge LRU des ressources generées non enregistrees, plafond global, rapport par asset.
TOOLs : asset_mem_track, asset_mem_purge. Commande : /assetmem. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imggenkit a la creation, mise a jour reguliere pendant la creation d'assets (exigence de Jules).

### 9. memprofilekit

Contenu : MemProfile (ai/core/mem_profile.gd) : profils memoire nommes (eco, equilibre, performance, personnalises), persistance user://ia/mem_profiles.json, application a chaud des parametres (tours, keep_alive, num_parallel, fenetre de contexte), validation des valeurs.
TOOLs : memprofile_set, memprofile_apply, memprofile_list. Commande : /memprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : profil auto pilote par ramguardkit, import/export de profils.

### 10. lowmemkit

Contenu : LowMem (ai/core/low_mem.gd) : mode degrade extrem : sous seuil critique, gel des agents secondaires, reduction de la fenetre de contexte au minimum, dechargement total des modeles, journalisation, retour automatique avec hysteresis.
TOOLs : lowmem_status, lowmem_force. Commande : /lowmem. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : orchestration avec ollamactlkit et modelunloadkit, test de charge scripte.

## Lot 2 (11-20) : memoire suite et capacite d'auto-completion — priorites 1 et 2

### 11. agentramkit

Contenu : AgentRam (ai/core/agent_ram.gd) : adaptation du nombre d'agents et de workers a la RAM disponible : calcul du parallelisme maximal, verrou de sous-taches paralleles (deja esquisse dans le savoir), file d'attente des agents en attente, degradation progressive.
TOOLs : agent_ram_status, agent_ram_set. Commande : /agentram. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration MissionControl, coordination agentramkit + ramguardkit.

### 12. memreportkit

Contenu : MemReport (ai/tools/mem_report.gd) : rapports memoire periodiques verses dans log_for_ai.txt : instantane, delta depuis le precedent, top consommateurs internes (modules enregistres), recommendations texte.
TOOLs : mem_report_now, mem_report_auto. Commande : /memreport. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : rotation des rapports, graphique sparkline dans l'ui.

### 13. modelpickkit

Contenu : ModelPick (ai/core/model_pick.gd) : selection automatique du plus petit modele suffisant par tache : heuristique de complexite (longueur, nombre d'outils, type), table de correspondance complexite -> modele (qwen2.5:0.5b, qwen2.5-coder:1.5b, llama3.2:1b), repli.
TOOLs : model_pick, model_pick_rule. Commande : /modelpick. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : apprentissage des regles depuis modelbenchkit, integration routerkit.

### 14. ctxshrinkkit

Contenu : CtxShrink (ai/tools/ctx_shrink.gd) : compression agressive du contexte : resume extractif deterministe (phrases cles par score de frequences), plafond de tokens, conservation du prompt systeme et des 3 derniers echanges, jamais d'appel reseau.
TOOLs : ctx_shrink. Commande : /ctxshrink. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : resume par petit modele local en option, integration budgetkit/ContextCompactor.

### 15. selffinishkit

Contenu : SelfFinish (ai/core/self_finish.gd) : capacite du projet a se terminer lui-meme : checklist de completetion par tache (criteres executables), etat d'avancement persistant user://ia/self_finish.json, definition de « fini » (tests verts, TOOLs branches, docs a jour), verdict FINAL.
TOOLs : selffinish_status, selffinish_check. Commande : /selffinish. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit et doneloopkit, rapport de completetion global.

### 16. roadmapkit

Contenu : Roadmap (ai/core/roadmap.gd) : feuille de route interne lisible par l'agent : etapes, statuts (a_faire, en_cours, fait, bloque), dependances, criteres de completetion, persistance JSON, tri topologique des etapes pretes.
TOOLs : roadmap_add, roadmap_next, roadmap_done, roadmap_list. Commande : /roadmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : import de cette roadmap 100 monolithes, integration missionkit.

### 17. doneloopkit

Contenu : DoneLoop (ai/core/done_loop.gd) : boucle de verification de completetion : criteres d'acceptation executables, execution sequentielle, verdict OK/INCOMPLET avec liste des criteres echoues, plafond de cycles.
TOOLs : doneloop_run, doneloop_add_criterion. Commande : /doneloop. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration acceptancekit, branchement sur ProofLoop.

### 18. selfcheckkit

Contenu : SelfCheck (ai/tools/self_check.gd) : auto-audit du projet : inventaire des fichiers generes, coherence des autoloads declares vs presents, marqueurs de version, detection d'obsolescence (marqueur absent), rapport JSON.
TOOLs : selfcheck_run. Commande : /selfcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : fusion avec updatekit (UpdateChecker), planification periodique.

### 19. replankit

Contenu : Replan (ai/core/replan.gd) : re-planification automatique apres echec : lecture de l'etat reel (fichiers, tests), generation d'un nouveau plan d'etapes atomiques, conservation de l'historique des plans echoues, plafond de replans.
TOOLs : replan_run. Commande : /replan. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ProofLoop et roadmapkit, strategie alternative forcee apres 3 echecs.

### 20. closereportkit

Contenu : CloseReport (ai/tools/close_report.gd) : rapport de cloture de mission (graceful shutdown) : resume, fichiers touches, tests passes/echoues, restes a faire, ecriture atomique dans log_for_ai.txt, genere aussi a la fermeture/plantage de la scene ou de l'editeur.
TOOLs : close_report_write. Commande : /closereport. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : branchement sur les signaux de fermeture (NOTIFICATION_WM_CLOSE_REQUEST), integration crashdumpkit.

## Lot 3 (21-30) : auto-completion suite — priorite 2

### 21. logforaikit

Contenu : LogForAI (ai/tools/log_for_ai.gd) : generation et mise a jour de logs/log_for_ai.txt centralise : sections horodatees (etat projet, dernieres erreurs, tests, memoire, decisions), format borne et parseable, ecriture atomique, rotation.
TOOLs : logforai_write, logforai_read. Commande : /logforai. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : abonnement aux evenements AgentEventBus, exigence Jules : genere a la fermeture/plantage.

### 22. crashdumpkit

Contenu : CrashDump (ai/tools/crash_dump.gd) : capture d'etat au plantage : arbre de scene (noms et types), variables cles enregistrees, dernier patch applique, derniers logs, ecriture user://crash_dumps/<timestamp>.json, plafond de dumps conserves.
TOOLs : crashdump_list, crashdump_read. Commande : /crashdump. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration CrashShield (debug), reinjection automatique dans le contexte de l'agent.

### 23. selftestkit

Contenu : SelfTest (ai/tools/self_test.gd) : banc meta : decouverte de tous les modules avec self_test, execution sequentielle plafonnee, rapport global JSON {module, ok, tests, echecs}, code de sortie correct.
TOOLs : selftest_run. Commande : /selftest. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration au banc /tests existant, execution partielle par lot.

### 24. versionlockkit

Contenu : VersionLock (ai/tools/version_lock.gd) : marqueurs de version centralises de tous les fichiers generes (en-tete ## v6.xx), detection de derive (marqueur absent ou incoherent), rapport d'obsolescence, base pour l'anti-regression.
TOOLs : versionlock_scan, versionlock_report. Commande : /versionlock. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : fusion avec updatekit et selfcheckkit, mise a jour automatique des marqueurs.

### 25. idempotkit

Contenu : Idempot (ai/tools/idempot.gd) : verification d'idempotence des monolithes : empreinte des fichiers avant/apres double execution, rapport des ecarts (un monolithe relance deux fois ne doit rien changer hors premier passage).
TOOLs : idempot_check. Commande : /idempot. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration au rituel de livraison, verification par lot.

### 26. diffselfkit

Contenu : DiffSelf (ai/tools/diff_self.gd) : auto-diff du projet avant/apres mission : instantane des empreintes (fichier, md5), comparaison, rapport des fichiers ajoutes/modifies/supprimes, integration diffkit pour le detail.
TOOLs : diffself_snapshot, diffself_compare. Commande : /diffself. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : branchement automatique en debut/fin de mission, integration closereportkit.

### 27. selfpatchkit

Contenu : SelfPatch (ai/core/self_patch.gd) : application de correctifs a lui-meme : pont vers SelfMod (sauvegarde + rollback automatique), validation ParseGuard avant ecriture, banc de tests immediat apres patch, rollback si echec.
TOOLs : selfpatch_apply. Commande : /selfpatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration self_apply du dispatch, politique de patches autorises.

### 28. taskdecompkit

Contenu : TaskDecomp (ai/core/task_decomp.gd) : decomposition automatique de tache en sous-taches atomiques : regles de decoupage (fichiers, fonctions, tests), criteres par sous-tache, ordre de dependance, sortie JSON pour MissionControl.
TOOLs : taskdecomp_run. Commande : /taskdecomp. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit, boucle avec replankit.

### 29. estikit

Contenu : Esti (ai/tools/esti.gd) : estimation de charge par tache : metriques historiques (tours, erreurs, duree par type de tache), projection simple, intervalle min/max, persistance des statistiques.
TOOLs : esti_estimate, esti_record. Commande : /esti. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : calibration automatique depuis les missions reelles, integration schedkit.

### 30. acceptancekit

Contenu : Acceptance (ai/tools/acceptance.gd) : criteres d'acceptation formels : format ascii type Gherkin simplifie (ETANT DONNE / QUAND / ALORS), parseur, evaluation par predicats enregistres, rapport.
TOOLs : acceptance_add, acceptance_run. Commande : /acceptance. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration doneloopkit, execution par le banc headless.

## Lot 4 (31-40) : IA — rotation de fournisseurs — priorite 3

### 31. providerpoolkit

Contenu : ProviderPool (ai/net/provider_pool.gd) : pool de fournisseurs IA gratuits sans compte (Groq, Together, HuggingFace Inference, OpenRouter Free Tier, DuckDuckGo AI Proxy) : etats READY/COOLDOWN par fournisseur, timestamps de deblocage, endpoints et parametres en configuration, aucune cle obligatoire.
TOOLs : pool_status, pool_set. Commande : /pool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ratelimitkit et failoverswitchkit, ajout de fournisseurs par configuration.

### 32. ratelimitkit

Contenu : RateLimit (ai/net/rate_limit.gd) : detection d'atteinte de limite : HTTP 429, lecture de l'en-tete Retry-After, parse du JSON d'erreur pour cooldowns, calcul du temps d'attente, mise en cooldown du fournisseur.
TOOLs : ratelimit_report, ratelimit_signal. Commande : /ratelimit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reponses factices injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration providerpoolkit, statistiques de limites par fournisseur.

### 33. cooldownkit

Contenu : Cooldown (ai/net/cooldown.gd) : planificateur de cooldowns : backoff exponentiel avec jitter selon la formule T_wait = min(T_max, T_base x 2^k + random(0, phi)), horloge injectable, RNG injectable pour tests deterministes, etats par fournisseur.
TOOLs : cooldown_status, cooldown_reset. Commande : /cooldown. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration providerpoolkit, parametrage T_base/T_max/phi par fournisseur.

### 34. failoverswitchkit

Contenu : FailoverSwitch (ai/net/failover_switch.gd) : bascule automatique entre fournisseurs : ordre de preference, reprise de la tache en cours (replay du prompt), bascule immediate si tous en cooldown vers Ollama local, journal des bascules.
TOOLs : failover_set_order, failover_status. Commande : /failover. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration routerkit et providerpoolkit, test de bout en bout sans reseau.

### 35. sagaconnectkit

Contenu : SagaConnect (ai/net/saga_connect.gd) : durcissement du connecteur Saga : lecture de la cle (/saga ou SAGA_API_KEY, jamais journalisee), verification du routage begins_with("gemini") intact (hote generativelanguage.googleapis.com et modeles gemini-... JAMAIS renommes), gestion des erreurs, test de connectivite.
TOOLs : saga_test, saga_status. Commande : /sagatest. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (sans reseau, client injecte), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration SagaClient existant, Quotas.

### 36. modeselectkit

Contenu : ModeSelect (ai/core/mode_select.gd) : heuristiques de complexite de tache : longueur du prompt, nombre d'outils requis estime, historique d'echecs, score de complexite 0-100, recommandation de mode (eco/equilibre/performance) et de modele.
TOOLs : modeselect_score. Commande : /modeselect. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration modelpickkit et memprofilekit.

### 37. thinkmodeskit

Contenu : ThinkModes (ai/core/think_modes.gd) : catalogue des modes de reflexion en tables : 8 standards (codeur, analyste, creatif, verificateur, explorateur, synthetiseur, debatteur, architecte) et avances (cascade, miroir, hologramme, fractale, recuit, grappe/Graph of Thoughts, MCTS, bayes), parametres par mode, selection et description.
TOOLs : thinkmodes_list, thinkmodes_set. Commande : /think. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : branchement sur le prompt systeme, modes composites.

### 38. ragchunkkit

Contenu : RagChunk (ai/tools/rag_chunk.gd) : chunking semantique du code : decoupage par fonctions/classes (bornes AST simples), taille de chunk bornee, chevauchement parametrable, sortie JSON stable.
TOOLs : ragchunk_index. Commande : /ragchunk. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ragindexkit, invalidation lors des modifications.

### 39. embedflatkit

Contenu : EmbedFlat (ai/tools/embed_flat.gd) : embeddings deterministes sans reseau : hashing trick sur n-grammes de tokens, vecteur PackedFloat32Array dimension fixe (256), normalisation, similarite cosinus pure.
TOOLs : embed_vec, embed_sim. Commande : /embed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (determinisme verifie), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ragindexkit et knnkit, dimension parametrable.

### 40. ragindexkit

Contenu : RagIndex (ai/tools/rag_index.gd) : index vectoriel persistant : stockage user://ia/rag_index.json, ajout/recherche k plus proches, invalidation par empreinte de fichier lors des modifications, plafonds bornes.
TOOLs : rag_search, rag_rebuild. Commande : /rag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration semsearch, embedflatkit, ragchunkkit ; TOOL sem_search etendu.

## Lot 5 (41-50) : IA — robustesse du moteur — priorite 3

### 41. promptdiffkit

Contenu : PromptDiff (ai/tools/prompt_diff.gd) : versionnage des prompts systeme : empreinte par role, verification d'invariance (contenu, casse, espaces) pour le KV-cache, diff entre versions, alerte si un prompt change entre deux tours.
TOOLs : promptdiff_check, promptdiff_history. Commande : /promptdiff. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration promptkit, garde automatique en production.

### 42. tokencountkit

Contenu : TokenCount (ai/tools/token_count.gd) : compteur de tokens ~4 caracteres/token : par message, par fenetre, par budget, estimation plafonnee, mode precis par mots pour les petits modeles.
TOOLs : tokencount. Commande : /tokens. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration budgetkit, affichage dans l'ui de chat.

### 43. benchsuitekit

Contenu : BenchSuite (ai/tools/bench_suite.gd) : benchmarks comparatifs de modeles locaux : taches standardises (traduction de consigne en TOOLs, resume, correction), metriques (latence, longueur, validite du format), rapport compare.
TOOLs : benchsuite_run, benchsuite_report. Commande : /benchsuite. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (client injecte, sans reseau), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration modelbenchkit, base pour modelpickkit.

### 44. replyguardkit

Contenu : ReplyGuard (ai/core/reply_guard.gd) : detection des reponses vides ou tronquees : criteres (longueur, presence de verdict, balise [FIN] prematuree), re-prompt structure parametrable, plafond de relances, compteur pour le garde-fou 5 reponses vides.
TOOLs : replyguard_check. Commande : /replyguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentcorekit (garde-fou existant), messages de re-prompt i18n.

### 45. toolcallkit

Contenu : ToolCall (ai/tools/tool_call.gd) : parseur robuste d'appels d'outils : formats tolérés (JSON, cle=valeur, blocs ==DEBUT==/==FIN==), correction des erreurs courantes (guillemets, virgules trainantes), validation des arguments connus, rejet explicite.
TOOLs : toolcall_parse. Commande : /toolcall. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration protocolkit et json_inplace (zerokit).

### 46. agentcoachkit

Contenu : AgentCoach (ai/core/agent_coach.gd) : conseils automatiques au modele : rappels de protocole courts (un outil par tour, verdict attendu), declenches par les echecs observes (budget d'erreurs, tours sans outil), injection bornee (plafond de caracteres).
TOOLs : agentcoach_tip. Commande : /coach. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration AgentMetrics, regles de coaching parametrables.

### 47. halluciguardkit

Contenu : HalluciGuard (ai/tools/halluci_guard.gd) : verification de coherence des reponses : chemins cites existent-ils, symboles cites presents (list_symbols), TOOLs cites connus du protocole, rapport des incoherences.
TOOLs : halluciguard_check. Commande : /halluci. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentcorekit et semsearch, verification des references de lignes.

### 48. multimodelkit

Contenu : MultiModel (ai/core/multi_model.gd) : consensus multi-modeles plafonne : meme prompt envoye a 2-3 modeles locaux, comparaison des verdicts, vote simple, rapport de divergence, plafond de cout memoire (un modele a la fois, sequentiel).
TOOLs : multimodel_consensus. Commande : /consensus. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (clients injectes), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ollamactlkit (chargement sequentiel), arbitrage AgentArbitrator.

### 49. streamresumekit

Contenu : StreamResume (ai/net/stream_resume.gd) : reprise de flux interrompu : journal des morceaux recus (offsets), reprise par offset, detection de troncature, plafond de tentatives, compatible pattern HTTPClient poll.
TOOLs : streamresume_status. Commande : /stream. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (flux factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration SagaStream et OllamaClient, delai d'inactivite 600 s.

### 50. offlinecheckkit

Contenu : OfflineCheck (ai/net/offline_check.gd) : verification de disponibilite reseau : sondes legeres plafonnees, etat EN_LIGNE/HORS_LIGNE, bascule 100 % local annoncee, horloge injectable, aucun appel pendant les tests.
TOOLs : offlinecheck_status. Commande : /offline. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration failoverswitchkit, periode de grace parametrable.

## Lot 6 (51-60) : exports de projet — priorite 4

### 51. exportauditkit

Contenu : ExportAudit (ai/tools/export_audit.gd) : verification des exports : presence et taille des artefacts par preset (windows, linux, web, macos, project), seuils d'anomalie, rapport JSON, integration exportkit.
TOOLs : exportaudit_run. Commande : /exportaudit. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : lancement headless du binaire windows si present, integration exportmatrixkit.

### 52. distrokit

Contenu : Distro (ai/tools/distro.gd) : preparation des paquets de distribution dans export/platforms/ (Steam, Itch.io, GOG, Epic, MS Store, stores mobiles) : metadonnees par plateforme, checklists ascii, generation de fichiers de description, aucune dependance externe.
TOOLs : distro_init, distro_check. Commande : /distro. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : gabarits par plateforme, integration versionstampkit.

### 53. iconexportkit

Contenu : IconExport (ai/tools/icon_export.gd) : generation d'icones et splash pour les exports : tailles standard (16, 32, 48, 64, 128, 256), formats PackedByteArray vers PNG (Image.create_from_data), source depuis imggenkit ou couleur pleine.
TOOLs : iconexport_run. Commande : /iconexport. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imggenkit, export_presets.cfg icon paths.

### 54. versionstampkit

Contenu : VersionStamp (ai/tools/version_stamp.gd) : estampillage des builds : fichier BUILD_INFO (version, date, empreinte des fichiers), formats semver (semverkit), ecriture atomique, lecture.
TOOLs : versionstamp_write, versionstamp_read. Commande : /buildinfo. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration buildkit et semverkit, horodatage injectable.

### 55. buildlogkit

Contenu : BuildLog (ai/tools/build_log.gd) : changelog automatique par build : diff des fichiers modifies depuis le dernier stamp (diffselfkit), categories (ajout, correction, feature), rendu markdown ascii, persistance.
TOOLs : buildlog_generate. Commande : /buildlog. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration whatsnewkit, versionstampkit, diffselfkit.

### 56. portablekit

Contenu : Portable (ai/tools/portable.gd) : export « Godot Project » durci : zip non compile (ZIPPacker, supprimer le fichier avant open), verification d'arborescence complete, README genere, project.godot verrouille (config/features 4.7), auto-verifie.
TOOLs : portable_export. Commande : /portable. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration exportkit (export_godot_project), verification par reimport headless.

### 57. webexportkit

Contenu : WebExport (ai/tools/web_export.gd) : verifications specifiques Web (HTML5/PWA/WebGL) : taille totale plafonnee, presence des fichiers requis, metadonnees PWA, rapport, gl_compatibility exige.
TOOLs : webexport_check. Commande : /webexport. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration exportauditkit, budget memoire navigateur.

### 58. androidprepkit

Contenu : AndroidPrep (ai/tools/android_prep.gd) : preparation Android sans compilation : checklist toolchain (SDK, JDK interdit hors verification de presence, templates), permissions, orientation, rapport de preparabilite.
TOOLs : androidprep_check. Commande : /androidprep. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration GABE (Godot 4.7), exportmatrixkit.

### 59. macosprepkit

Contenu : MacosPrep (ai/tools/macos_prep.gd) : preparation macOS sans compilation : structure .app documentee, entitlements checklist, codesigning documente (jamais execute), verification de compilabilite sur l'hote uniquement.
TOOLs : macosprep_check. Commande : /macosprep. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration exportmatrixkit.

### 60. exportmatrixkit

Contenu : ExportMatrix (ai/tools/export_matrix.gd) : matrice d'exports : quel preset, quelles verifications (exportauditkit, webexportkit, portablekit), statuts, tableau ascii rendu, persistance de l'etat.
TOOLs : exportmatrix_show, exportmatrix_set. Commande : /exportmatrix. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration buildkit, tablekit pour le rendu.

## Lot 7 (61-70) : socle zero-allocation restant — priorite 5

### 61. waitfreekit

Contenu : WaitFree (ai/core/wait_free.gd) : files sans attente avancees : MPSC simulee par CAS sur PackedInt32Array, barrieres acquire/release documentees, padding 64 octets anti false sharing, plafonds bornes, tests de concurrentisme simules deterministes.
TOOLs : waitfree_stats. Commande : /waitfree. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration mpsckit et zerokit (SpscQueue), usage AgentThreadPool.

### 62. binlogkit

Contenu : BinLog (ai/core/bin_log.gd) : ring logger binaire : enregistrements fixes (timestamp, niveau, code, longueur, donnees), vidage asynchrone par lots vers fichier, plafond memoire, lecture/reconstruction.
TOOLs : binlog_write, binlog_flush, binlog_read. Commande : /binlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration logringkit, ecriture atomique tmp puis rename.

### 63. tcpmuxkit

Contenu : TcpMux (ai/core/tcp_mux.gd) : multiplexeur TCP non bloquant : StreamPeerTCP en poll(), canaux multiples par identifiant, trames longueur+payload, plafond de clients, sans attente active.
TOOLs : tcpmux_status, tcpmux_send. Commande : /tcpmux. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pairs factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration muxkit et netkit.

### 64. strpoolkit

Contenu : StrPool (ai/core/str_pool.gd) : pool de chaines internées : table de correspondance hash -> StringName, deduplication, statistiques de gains, plafond d'entrees.
TOOLs : strpool_stats. Commande : /strpool. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memkit, usage dans les gros parcours de fichiers.

### 65. objpoolkit

Contenu : ObjPool (ai/core/obj_pool.gd) : pool d'objets generique : fabriques enregistrees par type, acquisition/liberation, plafonds, reset a la liberation, statistiques.
TOOLs : objpool_stats. Commande : /objpool. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration perf (LazyCache/ObjectPool de heavykit), usage HTTPRequest.

### 66. deltapackkit

Contenu : DeltaPack (ai/core/delta_pack.gd) : serialisation delta avancee : dirty bits par champ, XOR 64 bits (base DeltaSer), dictionnaire de valeurs repetees, plafonds, decode borne.
TOOLs : deltapack_encode, deltapack_decode. Commande : /deltapack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration soclekit (DeltaSer), usage netkit.

### 67. arenapoolkit

Contenu : ArenaPool (ai/core/arena_pool.gd) : gestionnaire multi-arenes : buckets par taille (petit, moyen, gros), MemArena multiples (zerokit), comptabilite d'occupation, reset par bucket, plafond global.
TOOLs : arenapool_stats. Commande : /arenapool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration zerokit (MemArena), garde ResourceLoader.exists.

### 68. flatgraphkit

Contenu : FlatGraph (ai/core/flat_graph.gd) : graphe en tables plates : noeuds et aretes en PackedInt32Array, ajout/suppression, parcours en profondeur iteratif, detection de cycle, plafonds 4096 noeuds.
TOOLs : flatgraph_ops. Commande : /flatgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration digraphkit (TopoSort), map_deps du dispatch.

### 69. bitsetkit

Contenu : Bitset (ai/core/bitset.gd) : bitsets compacts sur PackedInt32Array : set/clear/test, operations ensemblistes (union, intersection, difference, XOR), popcount, plafond d'octets.
TOOLs : bitset_ops. Commande : /bitset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration bitkit, usage deltapackkit (dirty bits).

### 70. vecmathkit

Contenu : VecMath (ai/core/vec_math.gd) : operations vectorisees manuelles sur PackedFloat32Array : dot, normalize, lerp de blocs, somme, produit sur place, plafonds, aucune allocation hors resultat.
TOOLs : vecmath_ops. Commande : /vecmath. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration embedflatkit et knnkit, attention : veckit historique fusionne dans analysekit (pas de collision de nom).

## Lot 8 (71-80) : infrastructures manquantes — priorite 5

### 71. gitstatkit

Contenu : GitStat (ai/tools/git_stat.gd) : lecture locale de l'etat d'un depot git sans dependance externe : parse de .git/HEAD, refs, logs/HEAD (historique recent), statut approximatif, lecture seule, jamais d'ecriture dans .git.
TOOLs : gitstat_status, gitstat_log. Commande : /gitstat. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (depot factice dans user://), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diffselfkit, historique des missions.

### 72. dbminikit

Contenu : DbMini (ai/core/db_mini.gd) : mini base embarquee : tables en JSON, colonnes typees, requetes simples (select where, insert, update, delete), index par cle, ecriture atomique, plafonds lignes.
TOOLs : dbmini_query. Commande : /dbmini. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : remplacement progressif des JSON ad hoc (souvenirs, index), migration des donnees existantes.

### 73. gdsapikit

Contenu : GdsApi (ai/core/gds_api.gd) : mini serveur de langage GDScript : extraction de symboles (fonctions, classes, variables) par parse de texte, completion par prefixe, documentation par commentaire ## adjacent, plafonds.
TOOLs : gdsapi_symbols, gdsapi_complete. Commande : /gdsapi. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration GDSParser (debug) et list_symbols du dispatch.

### 74. synckit

Contenu : Sync (ai/tools/sync.gd) : synchronisation entre dossiers locaux : comparaison par empreintes, plan de synchronisation (copier, supprimer, conflit), execution atomique, journal, plafonds.
TOOLs : sync_plan, sync_apply. Commande : /sync. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dossiers user://), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration dirkit (fusionne dans navkit) et diffselfkit, sauvegarde vers F:.

### 75. migratekit

Contenu : Migrate (ai/tools/migrate.gd) : migrations de version de projet : detection de version (marqueurs), scripts de migration declares (project.godot, autoloads, schemas JSON), execution ordonnee avec sauvegarde prealable, rollback.
TOOLs : migrate_run, migrate_status. Commande : /migrate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : migration 4.7.dev5 -> 4.7 stable quand confirmee (ZIPPacker.start_file, OptimizedTranslation.generate), integration updatekit.

### 76. feedbackkit

Contenu : Feedback (ai/tools/feedback.gd) : retour utilisateur structure : formulaire ascii (categorie, severite, description), validation, stockage user://ia/feedback.json, export lisible, aucune donnee sensible.
TOOLs : feedback_add, feedback_list. Commande : /feedback. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ui (panneau), synthese periodique dans log_for_ai.

### 77. mainloopkit

Contenu : MainLoop (ai/core/main_loop.gd) : controleur de boucle principale : FrameBudget par frame (ms), priorisation des taches (UI, agents, fond), degradation du rythme sous charge, horloge injectable.
TOOLs : mainloop_status, mainloop_set_budget. Commande : /mainloop. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration perf et backgroundthrottlekit.

### 78. refactorkit

Contenu : Refactor (ai/core/refactor.gd) : moteur de refactoring semantique : renommage sur multi-fichiers via bornes de symboles, verification d'unicite, plan de modification, application atomique avec banc de tests immediat, rollback.
TOOLs : refactor_rename, refactor_plan. Commande : /refactor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gdsapikit et selfpatchkit, extraction de fonction.

### 79. editorcmdkit

Contenu : EditorCmd (ai/core/editor_cmd.gd) : commandes d'editeur scriptees : encapsulation EditorInterface (scenes ouvertes, docks, selection), gardes ResourceLoader.exists, journalisation, jamais d'appel depuis un thread.
TOOLs : editorcmd_run. Commande : /editorcmd. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (interface factice injectee), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration editorplugin, dock Mandelkraft.

### 80. testfuzzkit

Contenu : TestFuzz (ai/tools/test_fuzz.gd) : fuzzing de proprietes : generateurs deterministes d'entrees (RNG amorce), invariants declares, execution plafonnee, rapport de contre-exemple minimal, shrinking simple.
TOOLs : testfuzz_run. Commande : /fuzz. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration randkit et testkit, invariants sur les modules de la roadmap.

## Lot 9 (81-90) : utilitaires texte et donnees — priorite 5

### 81. setkit

Contenu : SetOps (ai/tools/set_ops.gd) : operations ensemblistes sur Array tries : union, intersection, difference, sous-ensemble, deduplication stable, plafonds.
TOOLs : setops. Commande : /setops. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage interne des index (semsearch, ragindexkit).

### 82. priokit

Contenu : PrioQueue (ai/core/prio_queue.gd) : file de priorite binaire : push/pop O(log n), comparateur parametrable, mise a jour de priorite, plafond, tests deterministes.
TOOLs : prioqueue_ops. Commande : /prio. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration schedkit et heapkit.

### 83. regexkit

Contenu : RegexMini (ai/tools/regex_mini.gd) : mini-moteur de regex en sous-ensemble ascii : classes, quantificateurs, groupes, ancres, compile vers automate, plafond de taille de motif, pour tests et validation sans RegEx natif.
TOOLs : regexmini_match. Commande : /regexmini. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration regextest, cache de compilation plafonne 32.

### 84. utf8kit

Contenu : Utf8 (ai/tools/utf8_tool.gd) : manipulation UTF-8 manuelle sur PackedByteArray : decode/encode, longueur en points de code, validation, troncature sure (jamais au milieu d'une sequence), complement de rfind(10).
TOOLs : utf8_ops. Commande : /utf8. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration json_inplace (zerokit) et streamresumekit.

### 85. csvdiffkit

Contenu : CsvDiff (ai/tools/csv_diff.gd) : diff de fichiers CSV : parse machine a etats (csvkit historique), comparaison par cle, lignes ajoutees/supprimees/modifiees, rendu tableau.
TOOLs : csvdiff_run. Commande : /csvdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diffkit et tablekit.

### 86. inikit

Contenu : IniKit (ai/tools/ini_tool.gd) : lecture/ecriture INI/ConfigFile avec commentaires preserves : parse ligne a ligne, modification ciblée de cle, ecriture atomique, validation.
TOOLs : ini_get, ini_set. Commande : /ini. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration preferences.cfg (PrefsKit historique) et export_presets.cfg (lecture seule).

### 87. envfilekit

Contenu : EnvFile (ai/tools/env_file.gd) : lecture de fichiers .env et variables d'environnement : parse cle=valeur, masquage des valeurs sensibles dans les rapports (jamais journalisees en clair), injection OS.set_environment.
TOOLs : envfile_read, envfile_set. Commande : /envfile. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration SAGA_API_KEY (sagaconnectkit), redactkit historique.

### 88. alarmit

Contenu : Alarm (ai/core/alarm.gd) : minuteurs nommes : creation avec duree, expiration verifiee par horloge injectable, rappels plafonnes, persistance legere.
TOOLs : alarm_set, alarm_check. Commande : /alarm. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration schedkit et cooldownkit.

### 89. stopwatchkit

Contenu : Stopwatch (ai/tools/stopwatch.gd) : chronometres multiples : start/stop/laps par nom, rapport, integration PerfMark (debug), plafond de chronometres.
TOOLs : stopwatch_ops. Commande : /chrono. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration perf et benchsuitekit.

### 90. proptestkit

Contenu : PropTest (ai/tools/prop_test.gd) : proprietes de test : declarations de proprietes (pour toute entree valide, invariant), generateurs deterministes, execution plafonnee, rapport.
TOOLs : proptest_run. Commande : /proptest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testfuzzkit et acceptancekit.

## Lot 10 (91-100) : confort et presentation — priorite 5

### 91. asciiartkit

Contenu : AsciiArt (ai/ui/ascii_art.gd) : rendu ascii : barres de progression, jauges, histogrammes, sparklines etendues (base sparkkit), plafonds de largeur.
TOOLs : asciiart_bar, asciiart_gauge. Commande : /asciiart. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration sparkkit et ui.

### 92. ansikit

Contenu : Ansi (ai/tools/ansi.gd) : codes ANSI pour la console PowerShell : couleurs, styles, construction par constantes ascii, desactivation detectee, jamais dans les .gd generes (ascii pur).
TOOLs : ansi_wrap. Commande : /ansi. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration des messages des monolithes (Write-Host).

### 93. scratchkit

Contenu : Scratch (ai/tools/scratch.gd) : blocs-notes temporaires de textes : creation par nom, lecture, ecriture, expiration (purge > 24 h), plafond de blocs, persistance user://ia/scratch/.
TOOLs : scratch_write, scratch_read, scratch_list. Commande : /scratch. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memkit, usage pendant les missions multi-agents.

### 94. wordfreqkit

Contenu : WordFreq (ai/tools/word_freq.gd) : frequences de mots : tokenisation ascii, stop words fr/en, top N, cooccurrences simples, plafonds.
TOOLs : wordfreq_run. Commande : /wordfreq. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ctxshrinkkit (resume extractif) et wordcountkit.

### 95. sentimkit

Contenu : Sentim (ai/tools/sentim.gd) : analyse lexicale de sentiment simple : lexiques ascii fr/en (positif/negatif), score par phrase et par texte, plafonds, deterministe.
TOOLs : sentim_score. Commande : /sentim. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration feedbackkit, tri des retours utilisateurs.

### 96. translitkit

Contenu : Translit (ai/tools/translit.gd) : translitteration ascii : accents -> ascii (via pliage), ligatures, caracteres speciaux, tables SOURCE/TARGET de meme longueur, complement de slugkit et spellkit.
TOOLs : translit_fold. Commande : /translit. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (tables en echappements unicode), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration i18nkit et slugkit.

### 97. numfmtkit

Contenu : NumFmt (ai/tools/num_fmt.gd) : formatage de nombres : milliers, pourcentages, octets (Ko/Mo/Go), durees (s/min/h), locales fr/en, deterministe.
TOOLs : numfmt_format. Commande : /numfmt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration unitconvkit, memreportkit et ui.

### 98. tabulatekit

Contenu : Tabulate (ai/tools/tabulate.gd) : rendu de tableaux depuis JSON : alignement ascii, formats markdown/table simple, troncature de colonnes, plafonds.
TOOLs : tabulate_render. Commande : /tabulate. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tablekit et exportmatrixkit.

### 99. treeprintkit

Contenu : TreePrint (ai/tools/tree_print.gd) : rendu d'arborescences ascii : depuis list_files/list_tree (agentcorekit), profondeur plafonnee, tri, exclusions ignorekit.
TOOLs : treeprint_render. Commande : /treeprint. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration log_for_ai (logforaikit), rapports de mission.

### 100. helpsearchkit

Contenu : HelpSearch (ai/tools/help_search.gd) : recherche plein texte dans HelpDoc et TooltipDoc : index inverse simple (mot -> entrees), recherche multi-mots ET, plafonds, mise a jour a l'ajout.
TOOLs : helpsearch_query. Commande : /helpsearch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration helpdockit, TOOL help_add existant.

## Ordre d'assemblage recommande

Lots 1-2 (memoire, auto-completion) d'abord, puis lot 3, puis lots 4-5 (IA), puis lot 6 (exports), puis lots 7-10. A chaque lot : livrer les 10 monolithes testes, brancher, valider F5 + /tests chez Jules, mettre a jour le savoir, puis passer au lot suivant. La completetion totale des 100 est atteinte quand les 100 monolithes satisfont la definition de completetion (section Instructions communes, point 8) et que le banc global /tests passe sans regression.