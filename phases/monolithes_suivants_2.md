# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 2 (101 a 200)

Suite de la roadmap volet 1 (canvas mandelkraft-roadmap-100-monolithes, monolithes 1 a 100, lots 1 a 10). Ces 100 monolithes suivants (101 a 200, lots 11 a 20) sont a construire UNIQUEMENT apres la completetion totale du volet 1, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 100 noms du volet 1 (verification faite contre les trois listes).

## Instructions communes de developpement (valables pour les 100)

Identiques au volet 1, rappel condense :

1. Gabarit : monolithe PowerShell build_mandelkraft_<nom>.ps1, param([switch]$Forcer), [Console]::OutputEncoding UTF8, $TargetDir, Write-FileUtf8 (cree les parents, n'ecrase jamais un fichier existant), here-strings GDScript en tabs, section Verification standard v6.59 (ascii pur, zero walrus y compris dans les chaines via ":" + "=", accolades equilibrees, exit 1 si echec), message final [NOMKIT] termine.
2. Style GDScript : class_name XKit extends RefCounted, methode run(args) -> Dictionary retournant {ok, resultat, error}, self_test() -> Dictionary, francais sans accents, typage strict avec as, const sans constructeur de packed arrays, enums nommes, plafonds bornes partout, horloge injectable ou horodatage passe en parametre, ecritures atomiques tmp puis rename, regex compilees une seule fois, jamais de lambda multi-lignes, jamais d'attente active, jamais de class_name identique a un autoload.
3. Tests : tests/<nom>_test.gd headless, sans reseau, 6 a 9 tests, harnais SceneTree sans class_name, fin par quit(0/1), chaque test retourne true en derniere ligne.
4. Integration a chaque livraison : ajout aux $AllScripts ; extension de la whitelist $KnownMonolithes de base (derniere entree sans virgule) ; TOOLs de dispatch dans agentcorekit avec garde ResourceLoader.exists et prefixes de variables uniques par branche de match ; commande /<nom> et menu dans ui ; cles fr/en dans i18nkit ; lignes TOOL dans protocolkit et uidocs ; COMMANDS dans cmdkit.
5. Ordre d'execution : chaque monolithe s'execute APRES base, en ordre alphabetique dans la chaine ; patches project.godot idempotents ancre sur une ligne toujours presente (MissionControl).
6. Rituel avant livraison : here-strings apparies, accolades/crochets/parentheses equilibrees, ascii pur, zero walrus, taille < 1 024 000 octets, canvas neuf sous nom neuf mandelkraft-<nom>-v<version>, ancien canvas efface, corps byte-exact.
7. Validation finale par Jules : copier le corps sans l'entete frontmatter, regenerer dans un dossier propre, F5 sous Godot, /tests (banc), remonter uniquement les erreurs de console pour ciblage chirurgical.
8. Completetion totale d'un monolithe = les 9 criteres du volet 1 (harnais statique, tests headless verts y compris anti-toujours-vert, TOOLs branches, commande et menu ui, cles i18n, documentation uidocs et ligne TOOL, whitelist de base, savoir mis a jour, validation F5 + /tests par Jules sans regression).
9. Regle de qualite : seuls les monolithes totalement testes sont integres a un monolithe deja teste ; blocs atomiques sans troncature ; mettre a jour le savoir a chaque changement des .ps1.
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux du volet 1 (ramguardkit, memsentrykit, roadmapkit, doneloopkit, providerpoolkit, etc.). Ne commencer un monolithe que lorsque ses dependances du volet 1 sont completes. La liste des dependances figure dans chaque entree.

## Lot 11 (101-110) : memoire v2 — orchestration et fuite — priorite 1 (prolongement)

### 101. memorchkit

Contenu : MemOrch (ai/core/mem_orch.gd) : orchestrateur memoire central : agrège ramguardkit, memsentrykit, vramguardkit, assetmemkit, swapguardkit en une vue unique, politique de reaction priorisee (une seule decision par cycle), tableau de bord texte, persistance de l'etat. Dependances volet 1 : ramguardkit, memsentrykit.
TOOLs : memorch_status, memorch_decide. Commande : /memorch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions futures : modes de politique (conservateur, agressif), integration lowmemkit.

### 102. leakhuntkit

Contenu : LeakHunt (ai/core/leak_hunt.gd) : detection de fuites memoire : snapshots periodiques d'empreinte par ressource enregistree, croissance anormale (pente sur fenetre glissante), liste des suspects, rapport compare entre snapshots, horloge injectable.
TOOLs : leakhunt_start, leakhunt_report. Commande : /leakhunt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : correlation avec memreportkit, purge automatique conseillee via memorchkit.

### 103. cachebudgetkit

Contenu : CacheBudget (ai/core/cache_budget.gd) : budget global des caches internes : registre des caches (cachekit, lrukit, perf LazyCache, ragindexkit), plafond partage, eviction coordonnee en cas de depassement, statistiques par cache.
TOOLs : cachebudget_status, cachebudget_set. Commande : /cachebudget. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (caches factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : priorites par cache, integration memorchkit.

### 104. iobudgetkit

Contenu : IoBudget (ai/core/io_budget.gd) : budget d'E/S disque : file d'ecriture asynchrone plafonnee, debit maximal par seconde, priorites (persistance critique avant rapports), statistiques, aucune attente active.
TOOLs : iobudget_status, iobudget_set. Commande : /iobudget. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (disque factice injecte), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration binlogkit et logforaikit, mode eco disque.

### 105. texturememkit

Contenu : TextureMem (ai/core/texture_mem.gd) : budget memoire des textures : inventaire par taille et format, plafond configurable, eviction des textures non vues depuis N secondes, estimation des gains de compression (S3TC/BC1-BC3 documente, application si supportee).
TOOLs : texturemem_status, texturemem_purge. Commande : /texturemem. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (inventaire injecte, sans GPU), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration vramguardkit, compression effective a l'import.

### 106. audiomemkit

Contenu : AudioMem (ai/core/audio_mem.gd) : budget memoire audio : streaming vs chargement complet par son, plafond, eviction LRU des sons non joues, inventaire sfxkit/audiokit, rapport.
TOOLs : audiomem_status, audiomem_purge. Commande : /audiomem. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration audiokit et sfxkit, priorite des sons d'interface.

### 107. sceneunloadkit

Contenu : SceneUnload (ai/core/scene_unload.gd) : dechargement des scenes et ressources inutilisees : suivi des PackedScene chargees, liberation des non referencees depuis N minutes, garde anti-liberation d'une scene ouverte, plafond, rapport.
TOOLs : sceneunload_scan, sceneunload_free. Commande : /sceneunload. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (registre factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration editorcmdkit (scenes ouvertes de l'editeur), integration memorchkit.

### 108. nodebudgetkit

Contenu : NodeBudget (ai/core/node_budget.gd) : budget de noeuds : comptage par type et par categorie (ui, agents, decor), plafonds par categorie, alerte de croissance, rapport d'arbre plafonne en profondeur.
TOOLs : nodebudget_status, nodebudget_set. Commande : /nodebudget. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (arbre factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration crashdumpkit (arbre au plantage), ui (indicateur).

### 109. gcadvisorkit

Contenu : GcAdvisor (ai/core/gc_advisor.gd) : conseiller d'allocation : sites d'allocation instrumentes (compteurs declares), fenetres de mesure, detection des sites chauds, recommandations texte (pooler, pre-allouer, reutiliser), rapport plafonne.
TOOLs : gcadvisor_report, gcadvisor_reset. Commande : /gcadvisor. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration zerokit et objpoolkit, top 10 des sites chauds dans memreportkit.

### 110. memfreezekit

Contenu : MemFreeze (ai/core/mem_freeze.gd) : gel/restauration de l'etat des agents : serialisation de l'etat logique des agents secondaires (files, compteurs, contextes), liberation de la RAM associee, reprise a l'identique, plafond de gels conserves.
TOOLs : memfreeze_freeze, memfreeze_thaw. Commande : /memfreeze. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (agents factices serialisables), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lowmemkit (gel automatique en sous seuil critique), handoffkit.

## Lot 12 (111-120) : autonomie v2 — le projet se termine et se corrige lui-meme — priorite 2 (prolongement)

### 111. agentjournalkit

Contenu : AgentJournal (ai/core/agent_journal.gd) : journal d'apprentissage des missions : pour chaque mission, ce qui a marche, ce qui a echoue, decisions cles, duree, tours ; format JSON borne, append atomique, lecture par periode.
TOOLs : agentjournal_add, agentjournal_read. Commande : /journal. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : complement de learningkit (magasin de lecons vs journal brut), export pour lessonskit.

### 112. lessonskit

Contenu : Lessons (ai/core/lessons.gd) : extraction de lecons : distillation de regles (pieges, patterns, corrections) depuis agentjournalkit, deduplication, score de confiance par usage reussi, injection contextuelle plafonnee dans les prompts.
TOOLs : lessons_extract, lessons_inject. Commande : /lessons. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration promptkit (injection), liaison learningkit.

### 113. missionrepokit

Contenu : MissionRepo (ai/core/mission_repo.gd) : depot de missions reutilisables : templates de missions parametres, historique d'execution par template, clonage, validation des parametres, plafonds.
TOOLs : missionrepo_list, missionrepo_run. Commande : /missionrepo. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration missionkit (MissionControl), import/export de templates.

### 114. autopilotkit

Contenu : Autopilot (ai/core/autopilot.gd) : mode pilote automatique : enchainement des etapes pretes de roadmapkit sans intervention, points de controle executes par doneloopkit, arret propre et demande de validation humaine en cas de blocage ou d'ambiguite, plafond d'etapes par session.
TOOLs : autopilot_start, autopilot_stop, autopilot_status. Commande : /autopilot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit, integration guardrailkit.

### 115. guardrailkit

Contenu : Guardrail (ai/core/guardrail.gd) : garde-fous d'autonomie : liste d'actions interdites ou a valider (suppression hors projet, ecriture hors arborescence, processus externe non liste, reseau non autorise), validation avant execution, journal des refus, configuration.
TOOLs : guardrail_check, guardrail_set. Commande : /guardrail. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : branchement dans le dispatch agentcorekit avant chaque TOOL sensible, integration secauditkit.

### 116. budgetguardkit

Contenu : BudgetGuard (ai/core/budget_guard.gd) : garde-fous budgetaires : plafonds de tours, de tokens, de temps par mission et par sous-tache, compteurs, declenchement d'arret propre avec closereportkit, rapports de consommation.
TOOLs : budgetguard_status, budgetguard_set. Commande : /budgetguard. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tokencountkit et estikit, alertes avant atteinte.

### 117. verifychainkit

Contenu : VerifyChain (ai/core/verify_chain.gd) : chaine de verification : chaque etape critique suivie d'une verification executable enregistree (preuve horodatee, empreinte des fichiers touches), chaine ininterruptible, export de la preuve pour closereportkit.
TOOLs : verifychain_link, verifychain_verify. Commande : /verifychain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ProofLoop et doneloopkit, verification de la chaine complete en fin de mission.

### 118. selfrepairkit

Contenu : SelfRepair (ai/core/self_repair.gd) : auto-reparation des fichiers du projet : detection de corruption (empreinte attendue vs reelle), regenereration depuis le monolithe source (liste de correspondance fichier -> monolithe), verification post-reparation, rapport, jamais de suppression.
TOOLs : selfrepair_scan, selfrepair_fix. Commande : /selfrepair. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration versionlockkit et idempotkit, reparation automatique au demarrage si corruption detectee.

### 119. watchdogkit

Contenu : Watchdog (ai/core/watchdog.gd) : chien de garde : detection des agents bloques (aucun progres depuis N secondes, horloge injectable), interruption propre, relance plafonnee, escalade vers humanloopkit, journal.
TOOLs : watchdog_status, watchdog_set. Commande : /watchdog. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration missionkit (AgentThreadPool), integration backgroundthrottlekit.

### 120. handoffkit

Contenu : Handoff (ai/core/handoff.gd) : passation entre agents ou sessions : paquet de contexte structuré (etat, decisions, restes a faire, fichiers touches, criteres restants), ecriture atomique, reprise guidee, plafond de taille.
TOOLs : handoff_write, handoff_read. Commande : /handoff. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration closereportkit et roadmapkit, format compatible log_for_ai.

## Lot 13 (121-130) : IA v2 — qualite et controle — priorite 3 (prolongement)

### 121. evalsuitekit

Contenu : EvalSuite (ai/tools/eval_suite.gd) : suite d'evaluations de l'agent : taches standardisees bout-en-bout (traduire une consigne en TOOLs, corriger un fichier factice, resumer), scoring automatique deterministe, comparaison entre versions de prompts, rapport.
TOOLs : evalsuite_run, evalsuite_report. Commande : /evalsuite. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (client injecte, sans reseau), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration benchsuitekit, base de regression des prompts.

### 122. promptabkit

Contenu : PromptAB (ai/tools/prompt_ab.gd) : tests A/B de prompts : variantes declarees, execution alternee plafonnee sur les evals, metriques par variante, choix du vainqueur par score, journal, jamais en production sans validation.
TOOLs : promptab_run, promptab_result. Commande : /promptab. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration evalsuitekit et promptdiffkit.

### 123. ctxselectkit

Contenu : CtxSelect (ai/tools/ctx_select.gd) : selection du contexte pertinent par tache : scoring des fichiers et extraits candidats (pertinence lexicale, fraicheur, taille), selection plafonnee, ordre d'injection stable, complement de ctxshrinkkit.
TOOLs : ctxselect_pick. Commande : /ctxselect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ragindexkit et semsearch, budget de tokens par section.

### 124. toolrouterkit

Contenu : ToolRouter (ai/core/tool_router.gd) : routage intelligent des TOOLs : table intention -> outil (mots-cles, exemples), suggestion du meilleur outil pour une demande, apprentissage des choix reussis, plafonds, rapport de couverture de la table.
TOOLs : toolrouter_suggest, toolrouter_learn. Commande : /toolrouter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration protocolkit et cmdkit, suggestions dans l'ui de chat.

### 125. argvalidkit

Contenu : ArgValid (ai/core/arg_valid.gd) : validation stricte des arguments d'outils : schemas declares par TOOL (types, champs requis, plages, enums), messages d'erreur exploitables par le modele (attendu vs recu), rapport de couverture des schemas.
TOOLs : argvalid_check, argvalid_schema. Commande : /argvalid. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration toolcallkit et protocolkit, generation automatique des schemas depuis les dispatchs.

### 126. retrystratkit

Contenu : RetryStrat (ai/core/retry_strat.gd) : strategies de relance differenciees : par type d'erreur (reseau, format, semantique, budget), budgets de relance distincts, delais, journal des relances, plafonds globaux.
TOOLs : retrystrat_decide, retrystrat_stats. Commande : /retrystrat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cooldownkit et replyguardkit, integration routerkit.

### 127. ollamatunekit

Contenu : OllamaTune (ai/core/ollama_tune.gd) : reglage fin d'Ollama : parametres par modele (num_thread, num_gpu, context length, keep_alive), profils nommes, application via l'API, verification de la prise en compte, persistance.
TOOLs : ollamatune_set, ollamatune_show. Commande : /ollamatune. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (client injecte), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memprofilekit et ollamactlkit, profils pilotes par ramguardkit.

### 128. turnpackkit

Contenu : TurnPack (ai/core/turn_pack.gd) : construction deterministe du message envoye par tour : ordre stable des sections (systeme, contexte, outils, consigne), empreinte du pack, detection de variation non justifiee entre tours (stabilite du KV-cache), complement de promptdiffkit.
TOOLs : turnpack_build, turnpack_diff. Commande : /turnpack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ctxselectkit et promptkit, garde automatique dans le moteur.

### 129. errclasskit

Contenu : ErrClass (ai/tools/err_class.gd) : classification des erreurs de l'agent : taxonomie (syntaxe, logique, API, ressource, reseau, format), comptage par classe, tendances par session, rapport pour agentcoachkit et lessonskit.
TOOLs : errclass_add, errclass_report. Commande : /errclass. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration errkit et agentcoachkit, declenchement de conseils par classe dominante.

### 130. tracekit

Contenu : Trace (ai/tools/trace.gd) : traces d'execution structurées des missions : spans (debut, fin, parent, nom, statut), arbre de spans, durees, export JSON plafonne, lecture par span, horloge injectable.
TOOLs : trace_start, trace_end, trace_dump. Commande : /trace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration perf et telemkit, corrélation avec memreportkit.

## Lot 14 (131-140) : IA v2 — connecteurs locaux et multi-agents — priorite 3 (prolongement)

### 131. llamabridgekit

Contenu : LlamaBridge (ai/net/llama_bridge.gd) : pont llama.cpp optionnel (port 8079) : etat, sante, format de requetes compatible, bascule Ollama/llama.cpp, jamais de demarrage automatique du processus, repli Ollama si indisponible.
TOOLs : llamabridge_status, llamabridge_ping. Commande : /llamabridge. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (serveur factice injecte, sans reseau), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration servers et routerkit, failoverswitchkit etendu.

### 132. agentcommkit

Contenu : AgentComm (ai/core/agent_comm.gd) : communication inter-agents : boites aux lettres par agent, messages structures (de, a, type, charge utile), lecture non bloquante, plafonds de file, journal, aucune attente active.
TOOLs : agentcomm_send, agentcomm_recv. Commande : /agentcomm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration missionkit (AgentEventBus), usage par swarmkit.

### 133. workstealkit

Contenu : WorkSteal (ai/core/work_steal.gd) : vol de travail entre workers : files locales par worker, reequilibrage quand une file est vide et une autre longue, plafonds, determinisme de test (ordre de vol decide), statistiques.
TOOLs : worksteal_stats, worksteal_set. Commande : /worksteal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (workers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration mpsckit et missionkit (AgentThreadPool), agentramkit.

### 134. quorumkit

Contenu : Quorum (ai/core/quorum.gd) : decisions par quorum : pour les actions sensibles, N agents doivent valider (vote pour/contre avec motif), decompte, journal des decisions, expiration des votes, plafond.
TOOLs : quorum_open, quorum_vote, quorum_result. Commande : /quorum. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration guardrailkit et multimodelkit, actions soumissibles au quorum depuis le dispatch.

### 135. agentxraykit

Contenu : AgentXray (ai/tools/agent_xray.gd) : introspection des agents : etat interne expose (file courante, budget restant, dernier outil appele, dernier verdict), vue par agent et globale, plafonds, lecture seule.
TOOLs : agentxray_show. Commande : /xray. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentcorekit et ui (panneau de diagnostic), watchdogkit.

### 136. swarmkit

Contenu : Swarm (ai/core/swarm.gd) : orchestration multi-agents legere : roles (planificateur, executant, verificateur), affectation des taches par role, supervision des progres, repli mono-agent si sous-effectif, plafonds.
TOOLs : swarm_start, swarm_status. Commande : /swarm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (agents factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration missionkit et agentcommkit, agentramkit (adaptation de l'effectif).

### 137. humanloopkit

Contenu : HumanLoop (ai/core/human_loop.gd) : points de validation humaine : demandes d'approbation structurees (action, contexte, risque), attente non bloquante (file + notification ui), expiration parametrable, journal des decisions humaines.
TOOLs : humanloop_ask, humanloop_answer, humanloop_pending. Commande : /humanloop. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ui (boite de validation), autopilotkit et guardrailkit.

### 138. modelcardkit

Contenu : ModelCard (ai/tools/model_card.gd) : fiches des modeles locaux : capacites declarees, taille disque, temps de chargement mesure, empreinte RAM observee, usages recommandes, mise a jour apres chaque bench (benchsuitekit, modelbenchkit), lecture par modelpickkit.
TOOLs : modelcard_show, modelcard_update. Commande : /modelcard. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration modelpickkit et memprofilekit, export compare.

### 139. promptlintkit

Contenu : PromptLint (ai/tools/prompt_lint.gd) : lint des prompts utilisateur et systeme : longueur, repetitions, instructions contradictoires detectables (double negation, consignes opposees), langue melangee, suggestions, rapport plafonne.
TOOLs : promptlint_check. Commande : /promptlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration promptkit, lint automatique des prompts systeme avant livraison.

### 140. sessionreplaykit

Contenu : SessionReplay (ai/tools/session_replay.gd) : relecture de session : enregistrement des tours (prompt, reponse, outils appelles, verdicts), lecture pas a pas, filtrage par plage, export, plafond d'enregistrement et de conservation.
TOOLs : sessionreplay_record, sessionreplay_play. Commande : /replay. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration historykit et sessionkit, alimentation evalsuitekit.

## Lot 15 (141-150) : exports v2 et distribution — priorite 4 (prolongement)

### 141. updatefeedkit

Contenu : UpdateFeed (ai/tools/update_feed.gd) : canal de mise a jour local sans serveur : generation d'un flux de versions (fichier JSON + empreintes par fichier), verification cote client, telechargement par copie de dossier partage, signature par empreinte.
TOOLs : updatefeed_publish, updatefeed_check. Commande : /updatefeed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (flux factice dans user://), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration updatekit et versionstampkit, mise a jour incrementielle via patcherkit.

### 142. patcherkit

Contenu : Patcher (ai/tools/patcher.gd) : correctifs incrementiels de distribution : delta entre deux builds par empreinte de fichier (diffselfkit), paquet de patch minimal (fichiers ajoutes/modifies/supprimes), application verifiee, rollback.
TOOLs : patcher_make, patcher_apply. Commande : /patcher. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (builds factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diffselfkit et updatefeedkit, compression du paquet.

### 143. signcheckkit

Contenu : SignCheck (ai/tools/sign_check.gd) : integrite des livrables : empreintes SHA-256 des artefacts, fichier MANIFEST avec empreintes, verification avant installation, detection de fichier corrompu ou manquant, rapport.
TOOLs : signcheck_make, signcheck_verify. Commande : /signcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration exportauditkit et updatefeedkit, chaine de confiance build -> distribution.

### 144. installerkit

Contenu : Installer (ai/tools/installer.gd) : generation d'un installeur simple Windows : script de copie, raccourcis, desinstallation propre, checklist de verification, sans dependance payante ni Java, gabarit ascii documente.
TOOLs : installer_make. Commande : /installer. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (gabarit genere en memoire), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration signcheckkit, gabarit portable (zip auto-extractible documente).

### 145. snapshotkit

Contenu : Snapshot (ai/tools/snapshot.gd) : instantanes de version du projet : archive horodatee du dossier projet (hors ignores ignorekit), retention plafonnee, restauration guidee avec confirmation, verification d'integrite.
TOOLs : snapshot_make, snapshot_list, snapshot_restore. Commande : /snapshot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dossier factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration backuprotakit et rollbackkit, snapshot automatique avant selfpatchkit.

### 146. demobuildkit

Contenu : DemoBuild (ai/tools/demo_build.gd) : build de demonstration : sous-ensemble du projet (scenes de demo, assets alleges), preset dedie, exclusions declarees, verifications exportauditkit, rapport de taille.
TOOLs : demobuild_make. Commande : /demobuild. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration exportkit et exportauditkit, scenes de demo generiques.

### 147. locexportkit

Contenu : LocExport (ai/tools/loc_export.gd) : export/import des traductions : format CSV ascii (cle, fr, en), verification de completude par langue, detection des cles orphelines, fusion sans ecrasement, complement d'i18nkit.
TOOLs : locexport_export, locexport_import. Commande : /locexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration i18nkit et csvdiffkit, audit de completude dans distcheckkit.

### 148. docsbuildkit

Contenu : DocsBuild (ai/tools/docs_build.gd) : generation du paquet documentation : uidocs + helpkit + whatsnewkit -> dossier docs/ statique (markdown ascii), index genere, liens croises simples, plafonds, regeneration idempotente.
TOOLs : docsbuild_run. Commande : /docsbuild. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration docgenkit et uidocs, paquet doc embarque dans les exports.

### 149. releasekit

Contenu : Release (ai/tools/release.gd) : orchestrateur de release : sequence stamp (versionstampkit) -> changelog (buildlogkit) -> exports (exportkit) -> audits (exportauditkit) -> manifest (signcheckkit) -> archive (snapshotkit), points d'arret entre etapes, rapport final, reprise apres interruption.
TOOLs : release_run, release_status. Commande : /release. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit (release comme roadmap), distcheckkit en porte de sortie.

### 150. distcheckkit

Contenu : DistCheck (ai/tools/dist_check.gd) : controle final avant distribution : checklist complete (licences, credits, absence de donnees personnelles, absence de secrets, taille des artefacts, marqueurs de version), verdict GO/NO-GO motive, rapport.
TOOLs : distcheck_run. Commande : /distcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration licensekit et secauditkit, porte de sortie obligatoire de releasekit.

## Lot 16 (151-160) : zero-allocation v2 et performance — priorite 5 (prolongement)

### 151. gdextkit

Contenu : GdExt (ai/core/gd_ext.gd) : squelette de pont GDExtension (C++/Rust) : detection de la presence de la bibliotheque, chargement defensif, repli pur GDScript si absente, contrat d'interface documente (fonctions attendues, types), jamais de compilation automatique.
TOOLs : gdext_status, gdext_probe. Commande : /gdext. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (sans bibliotheque presente), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : premier pont reel documente (hotpath identifie par hotpathkit), garde ResourceLoader.exists.

### 152. shaderprecompkit

Contenu : ShaderPrecomp (ai/core/shader_precomp.gd) : shaders pre-compiles : cache des variantes compilees, prechauffage au demarrage plafonne (budget temps), rapport de compilation, invalidation par empreinte du source.
TOOLs : shaderprecomp_warm, shaderprecomp_status. Commande : /shaderprecomp. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (cache factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration shaderkit, prechauffage pilote par mainloopkit.

### 153. soakit

Contenu : Soak (ai/tools/soak.gd) : soak test : charge prolongee scriptée (agents factices, E/S, reseau factice), metriques periodiques (RAM, files, latences), detection de derive memoire (pente), rapport final, plafond de duree.
TOOLs : soak_run, soak_report. Commande : /soak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charge factice, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memsentrykit et leakhuntkit, scenario de charge parametrable.

### 154. frameprofkit

Contenu : FrameProf (ai/core/frame_prof.gd) : profilage par frame : marqueurs de sections nommees, cout par section et par frame, top couts sur fenetre glissante, plafond d'echantillons, export, complement de PerfMark.
TOOLs : frameprof_mark, frameprof_report. Commande : /frameprof. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration perf et mainloopkit, sparkline dans l'ui.

### 155. allocwatchkit

Contenu : AllocWatch (ai/core/alloc_watch.gd) : traque d'allocations chaudes : compteurs par site instrumente, deltas par fenetre de temps, alerte de croissance, rapport des sites, plafonds, complement de gcadvisorkit.
TOOLs : allocwatch_report, allocwatch_reset. Commande : /allocwatch. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration zerokit et objpoolkit, integration soakit.

### 156. hotpathkit

Contenu : HotPath (ai/core/hot_path.gd) : identification des chemins chauds : compteurs d'appel par fonction instrumentee, tri decroissant, ratio temps/appel, recommandation (fusion, allocation zero, deplacement vers pont natif), rapport plafonne.
TOOLs : hotpath_report, hotpath_reset. Commande : /hotpath. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration frameprofkit et gdextkit, top 10 dans memreportkit.

### 157. packedopkit

Contenu : PackedOp (ai/core/packed_op.gd) : operations sur packed arrays en place : echange de blocs, rotation, partitionnement par predicat, fusion de deux tranches triees, remplissage, sans allocation hors retour demande.
TOOLs : packedop_ops. Commande : /packedop. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (determinisme et absence d'allocation verifiees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration vecmathkit et bitsetkit, usage dans soclekit.

### 158. dequekit

Contenu : Deque (ai/core/deque.gd) : deque circulaire generique sur PackedInt32Array/PackedFloat32Array : push/pop aux deux bouts, fenetre glissante, iteration par index, plafonds, croissance bornee.
TOOLs : deque_ops. Commande : /deque. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ringkit et memsentrykit (anneaux), agentcommkit (files).

### 159. slotpoolkit

Contenu : SlotPool (ai/core/slot_pool.gd) : allocation par slots indexes generationnels : handles stables (index + generation), liberation, detection d'usage apres liberation, comptabilite, plafonds.
TOOLs : slotpool_stats. Commande : /slotpool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration objpoolkit et arenapoolkit, usage par swarmkit (handles d'agents).

### 160. zerocopykit

Contenu : ZeroCopy (ai/core/zero_copy.gd) : conventions de passage de donnees sans copie : interfaces in-place documentees (complement de json_inplace zerokit), empreinte avant/apres pour prouver l'absence de copie, gardes anti-modification non souhaitee, plafonds.
TOOLs : zerocopy_check. Commande : /zerocopy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration zerokit et deltapackkit, audit des gros parcours de fichiers.

## Lot 17 (161-170) : interface et ergonomie — priorite 5 (aspirations confirmees)

### 161. menubarkit

Contenu : MenuBar (ai/ui/menu_bar.gd) : menu haut de fenetre : Fichier/Edition/Affichage/Aide, actions cablées aux TOOLs et commandes existantes, raccourcis coherents avec keybindkit, sous-menus recents, i18n complet, jamais de doublon de raccourci.
TOOLs : menubar_register. Commande : /menubar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (actions factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ui et menubarkit<->cmdkit, preferences de menu.

### 162. statusbarkit

Contenu : StatusBar (ai/ui/status_bar.gd) : barre d'etat persistante : RAM libre, etat Ollama, agent actif, budget restant, taches de fond, indicateurs cliquables (ouvrent le panneau correspondant), rafraichissement plafonne.
TOOLs : statusbar_set. Commande : /statusbar. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (sources injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memorchkit et ollamactlkit, budgetguardkit.

### 163. quickjumpkit

Contenu : QuickJump (ai/ui/quick_jump.gd) : navigation rapide : aller a un fichier, un symbole (gdsapikit), un fichier recent, recherche fuzzy plafonnee, historique, raccourci unique, plafonds de resultats.
TOOLs : quickjump_search. Commande : /quickjump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gdsapikit et historykit, complement de semsearch (navigation vs recherche semantique).

### 164. spellcheckkit

Contenu : SpellCheck (ai/tools/spell_check.gd) : correcteur orthographique dedie pour les champs de l'ui : dictionnaires fr/en ascii compacts (listes de formes frequentes), detection par distance levee bornee, soulignement logique (liste de positions), suggestions plafonnees, dictionnaire utilisateur persistant.
TOOLs : spellcheck_check, spellcheck_add. Commande : /spellcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dictionnaires de test), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : complement de spellkit (base), integration ui (champs de saisie), dictionnaire du projet.

### 165. palettegenkit

Contenu : PaletteGen (ai/ui/palette_gen.gd) : generation de themes : palette de base (couleur d'accent) -> theme complet (fond, texte, etats), verification de contraste simplifiee (ratio minimal), export compatible themekit, apercu texte.
TOOLs : palettegen_make. Commande : /palettegen. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (calculs purs), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration themekit et colorkit, themes nommes persistants.

### 166. zenmodekit

Contenu : ZenMode (ai/ui/zen_mode.gd) : mode sans distraction : masquage des panneaux secondaires, largeur de colonne reglable, raccourci unique d'entree/sortie, restauration exacte de la disposition precedente, persistance de l'etat.
TOOLs : zenmode_toggle. Commande : /zen. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etat de panneaux factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration panelayoutkit et focuskit, profils zen nommes.

### 167. uisnapshotkit

Contenu : UiSnapshot (ai/tools/ui_snapshot.gd) : captures d'ecran de l'ui : viewport -> PNG horodate (Image.save_png), galerie plafonnee, export de dossier, annotation texte, usage dans les rapports de bug.
TOOLs : uisnapshot_take, uisnapshot_list. Commande : /snapshotui. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diagpackkit (capture jointe au diagnostic), feedbackkit.

### 168. uitipskit

Contenu : UiTips (ai/ui/ui_tips.gd) : astuces rotatives pour l'utilisateur : base d'astuces fr/en (commandes, raccourcis, fonctionnalites), rotation par session, jamais deux fois la meme d'affilee, desactivable, plafonds.
TOOLs : uitips_next, uitips_set. Commande : /tips. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration onboardkit et helpkit, astuces contextuelles (apres une erreur connue).

### 169. a11yauditkit

Contenu : A11yAudit (ai/tools/a11y_audit.gd) : audit d'accessibilite de l'ui : contrastes (ratio minimal), tailles de police minimales, navigation clavier (ordre de focus declare), textes tronques, rapport par panneau, complement d'a11ykit.
TOOLs : a11yaudit_run. Commande : /a11yaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arbre ui factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration a11ykit et palettegenkit, audit dans distcheckkit.

### 170. cmdsuggestkit

Contenu : CmdSuggest (ai/ui/cmd_suggest.gd) : suggestion de commandes : historique cmdkit + frequences, autocompletion des arguments connus (argvalidkit), suggestions plafonnees, apprentissage local, jamais de reseau.
TOOLs : cmdsuggest_for. Commande : /cmdsuggest. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cmdkit et usagestatkit, integration ui (palette).

## Lot 18 (171-180) : donnees, stockage et robustesse — priorite 5

### 171. backuprotakit

Contenu : BackupRota (ai/tools/backup_rota.gd) : rotation de sauvegardes : schemas grand-pere/pere/fils, plafond d'espace declare, verification d'integrite des archives, restauration guidee, journal des rotations.
TOOLs : backuprota_run, backuprota_status. Commande : /backuprota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dossiers factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration snapshotkit, destination configurable (F: documente).

### 172. hashguardkit

Contenu : HashGuard (ai/tools/hash_guard.gd) : surveillance d'integrite de l'arborescence : baseline d'empreintes, detection des modifications non declarees, rapport par dossier, complement de writeguard (ecriture) et diffselfkit (missions).
TOOLs : hashguard_baseline, hashguard_check. Commande : /hashguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration secauditkit et selfrepairkit, baseline dans les releases.

### 173. cleanroomkit

Contenu : CleanRoom (ai/tools/clean_room.gd) : nettoyage sur : fichiers temporaires orphelins (.tmp sans original), caches expires, dossiers vides, liste complete AVANT toute suppression, suppression jamais automatique (validation humaine), garde ignorekit.
TOOLs : cleanroom_scan, cleanroom_apply. Commande : /cleanroom. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arborescence factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit (validation), iobudgetkit.

### 174. dupfilekit

Contenu : DupFile (ai/tools/dup_file.gd) : detection de fichiers dupliques : empreintes par contenu, groupes de doublons, taille recuperable, action recommandee (garder le plus recent), jamais de suppression automatique.
TOOLs : dupfile_scan. Commande : /dupfile. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration bigfilekit et cleanroomkit, rapport dans memreportkit.

### 175. bigfilekit

Contenu : BigFile (ai/tools/big_file.gd) : analyse des gros fichiers : top par taille, evolution depuis l'inventaire precedent, alerte de seuil, recommandation (deduplication, compression, deplacement), plafonds.
TOOLs : bigfile_scan. Commande : /bigfile. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration dupfilekit et dusizekit, budget disque global.

### 176. watchdirkit

Contenu : WatchDir (ai/core/watch_dir.gd) : surveillance de dossier : detection de changements par polling plafonne (intervalle parametrable, aucune attente active), file d'evenements plafonnee, abonnes par motif, horloge injectable.
TOOLs : watchdir_add, watchdir_events. Commande : /watchdir. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (systeme de fichiers factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration hotreloadkit, invalidation de ragindexkit a la modification.

### 177. jsonlkit

Contenu : Jsonl (ai/tools/jsonl.gd) : JSON Lines : lecture/ecriture en flux plafonne (N lignes a la fois), append atomique, balayage de queue (tail), filtres par champ, complement de jsonkit pour les journaux.
TOOLs : jsonl_append, jsonl_tail, jsonl_filter. Commande : /jsonl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : format des journaux d'agentjournalkit et tracekit, rotation.

### 178. jsonschemakit

Contenu : JsonSchema (ai/tools/json_schema.gd) : validation de schemas JSON declaratifs : types, champs requis, plages, enums, tailles de tableaux, messages d'erreur precis, schemas nommes persistants, utilisation par dbminikit et les persistances.
TOOLs : jsonschema_check, jsonschema_add. Commande : /jsonschema. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration jsonkit et argvalidkit, schemas des fichiers user:// documentes.

### 179. datamigkit

Contenu : DataMig (ai/tools/data_mig.gd) : migrations des donnees persistees (JSON user://) : versions de schema declarees, transformations ordonnees, sauvegarde avant migration, rollback, verification post-migration, complement de migratekit (qui couvre le projet, pas les donnees).
TOOLs : datamig_run, datamig_status. Commande : /datamig. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (donnees factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration migratekit et jsonschemakit, migration automatique au demarrage.

### 180. usagestatkit

Contenu : UsageStat (ai/tools/usage_stat.gd) : statistiques d'usage local : compteurs d'utilisation des commandes et TOOLs, top, tendances par session, persistance, export, 100 % local, aucune donnee envoyee.
TOOLs : usagestat_report, usagestat_reset. Commande : /usagestat. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cmdkit et toolrouterkit (frequences), ui (panneau).

## Lot 19 (181-190) : qualite, tests et securite — priorite 5

### 181. mutantkit

Contenu : Mutant (ai/tools/mutant.gd) : tests de mutation legers : modification controlee d'une ligne d'un module cible (operateur arithmetique, condition), verification qu'au moins un test echoue, score de mutation plafonne (N mutants max), rapport, restauration garantie.
TOOLs : mutant_run, mutant_report. Commande : /mutant. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (modules factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testkit et coverestkit, mutants sur les modules critiques de la roadmap.

### 182. coverestkit

Contenu : CoverEst (ai/tools/cover_est.gd) : estimation de couverture : instrumentation legere des fonctions appelees pendant les tests (registre declare), rapport des fonctions jamais executees, ratio par module, plafonds.
TOOLs : coverest_report. Commande : /coverest. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testkit et selftestkit, objectif de couverture par lot.

### 183. staticdepkit

Contenu : StaticDep (ai/tools/static_dep.gd) : graphe de dependances statiques des .gd : preloads, appels, references d'autoloads, detection de cycles, dependances orphelines, rapport, complement de DepScan (analysekit).
TOOLs : staticdep_graph, staticdep_cycles. Commande : /staticdep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration flatgraphkit, audit avant chaque release.

### 184. convlintkit

Contenu : ConvLint (ai/tools/conv_lint.gd) : verification des conventions du projet dans les .gd generes : en-tete de version, typage, const, accents interdits, walrus interdit, taille de fichier, class_name vs autoload, rapport par fichier, complement de analysekit (regles projet, pas regles generales).
TOOLs : convlint_run. Commande : /convlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration versionlockkit, porte d'entree de selfcheckkit.

### 185. secauditkit

Contenu : SecAudit (ai/tools/sec_audit.gd) : audit de securite local : chemins d'ecriture hors arborescence projet, secrets en clair dans les fichiers generes, executions de processus non listees, appels reseau non declares, rapport, lecture seule.
TOOLs : secaudit_run. Commande : /secaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration guardrailkit et envfilekit (masquage), audit dans distcheckkit.

### 186. dryrunkit

Contenu : DryRun (ai/core/dry_run.gd) : mode repetition generale : exécution simulee des actions destructrices (journal des operations prevues sans aucun effet), comparaison avant application reelle, integration au dispatch (drapeau dry par TOOL), rapport.
TOOLs : dryrun_set, dryrun_journal. Commande : /dryrun. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration guardrailkit et cleanroomkit, drapeau dry global.

### 187. chaoskit

Contenu : Chaos (ai/tools/chaos.gd) : tests de chaos : injection controlee de pannes (fichier manquant, JSON corrompu, reponse tronquee, timeout simule), verification de la degradation propre (pas de plantage, message d'erreur), plafonds, rapport.
TOOLs : chaos_run. Commande : /chaos. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pannes simulees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration failoverswitchkit et selfrepairkit, scenarios de panne nommes.

### 188. benchregkit

Contenu : BenchReg (ai/tools/bench_reg.gd) : regression de performance : empreintes de temps des benchmarks (perf, benchsuitekit), comparaison aux runs precedents, alerte de regression au-dela d'un seuil, persistance des runs, rapport.
TOOLs : benchreg_run, benchreg_compare. Commande : /benchreg. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration perf et frameprofkit, porte de sortie de releasekit.

### 189. flakykit

Contenu : Flaky (ai/tools/flaky.gd) : detection de tests instables : repetition plafonnee des tests (N passes), statistiques de passage, liste des tests suspects (resultat variable), rapport, horloge injectable.
TOOLs : flaky_run, flaky_report. Commande : /flaky. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testkit et selftestkit, exclusion temporaire documentee des tests suspects.

### 190. doccovkit

Contenu : DocCov (ai/tools/doc_cov.gd) : couverture de documentation : fonctions publiques sans commentaire ##, TOOLs sans ligne uidocs, commandes sans aide, cles i18n sans usage, rapport par module, complement de doclint.
TOOLs : doccov_report. Commande : /doccov. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration uidocs et docgenkit, critere de completetion automatise.

## Lot 20 (191-200) : finalisation, divers et cloture — priorite 5

### 191. licensekit

Contenu : License (ai/tools/license.gd) : gestion des licences et credits : inventaire des licences des assets et polices embarques, fichier CREDITS genere (markdown ascii), verification de conformite (aucune marque, aucun outil payant), rapport.
TOOLs : license_scan, license_credits. Commande : /license. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration distcheckkit (credit obligatoire), export avec les builds.

### 192. fontkit

Contenu : Font (ai/ui/font_tool.gd) : gestion des polices : inventaire, fallback declare, tailles minimales lisibles, prechargement plafonne, couverture des glyphes fr/en, rapport, complement de themekit.
TOOLs : fontkit_status, fontkit_set. Commande : /fonts. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests (metriques injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration a11yauditkit (tailles minimales), palettegenkit.

### 193. clipboardkit

Contenu : Clipboard (ai/tools/clipboard.gd) : presse-papiers avance : historique plafonne d'entrees texte, collage sur, purge, formats texte seul, jamais de contenu sensible conserve (masquage des cles detectees).
TOOLs : clipboard_history, clipboard_paste. Commande : /clipboard. Tests : 6.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ui (menu Edition du menubarkit), purge a la fermeture.

### 194. diagpackkit

Contenu : DiagPack (ai/tools/diag_pack.gd) : paquet de diagnostic en un clic : collecte (versions, logs, memreport, crashdumps, selfcheck, uisnapshot), masquage des donnees sensibles, archive zip, chemin de sortie, rapport de contenu.
TOOLs : diagpack_make. Commande : /diagpack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration closereportkit et secauditkit (masquage), usage par le cycle de test de Jules.

### 195. quickfixkit

Contenu : QuickFix (ai/tools/quick_fix.gd) : correctifs rapides suggérés : parse des erreurs de console, correspondance avec une base de correctifs connus (regles declarees, issues des savoirs), application proposee puis appliquee apres validation, journal.
TOOLs : quickfix_suggest, quickfix_apply. Commande : /quickfix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (erreurs factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration errdictkit et humanloopkit, base de regles enrichie par lessonskit.

### 196. errdictkit

Contenu : ErrDict (ai/tools/err_dict.gd) : dictionnaire des erreurs : base des erreurs Godot et PowerShell courantes rencontrees dans le projet (issues des savoirs), explication fr/en, cause probable, action recommandee, recherche par mots-cles, plafonds.
TOOLs : errdict_lookup, errdict_add. Commande : /errdict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (base de test), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration quickfixkit et errclasskit, alimentation depuis les missions reelles.

### 197. whatifkit

Contenu : WhatIf (ai/tools/what_if.gd) : simulateur de scenarios de configuration : applique virtuellement un profil (memoire, modele, budget) et predit les effets (plafonds atteints, temps estimes, modeles charges) d'apres les metriques connues, sans toucher au reel, rapport compare.
TOOLs : whatif_sim. Commande : /whatif. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (metriques injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memprofilekit et modelcardkit, recommandation du meilleur scenario.

### 198. versionbumpkit

Contenu : VersionBump (ai/tools/version_bump.gd) : montee de version assistee : bump semver (semverkit), mise a jour des marqueurs de version des fichiers touches, BUILD_INFO (versionstampkit), entree whatsnewkit, verification de coherence globale, rapport.
TOOLs : versionbump_run. Commande : /versionbump. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration versionlockkit et releasekit, bump automatique en fin de lot.

### 199. finalcheckkit

Contenu : FinalCheck (ai/tools/final_check.gd) : checklist de finalisation globale du projet Mandelkraft : evaluation par priorite (memoire, autonomie, IA, exports, finalisation), criteres executables par priorite, verdict par priorite et global, rapport pour Jules.
TOOLs : finalcheck_run. Commande : /finalcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration doneloopkit (execution des criteres), finalcheck comme porte de sortie de la roadmap complete.

### 200. handbookkit

Contenu : Handbook (ai/tools/handbook.gd) : manuel du projet : guide d'utilisation et d'extension genere (architecture, conventions, comment ajouter un monolithe, comment ajouter un TOOL, depannage), markdown ascii, generation depuis uidocs et les savoirs, regeneration idempotente.
TOOLs : handbook_build. Commande : /handbook. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration docsbuildkit et handbook dans les exports, mise a jour a chaque release.

## Ordre d'assemblage recommande

Precondition : completetion totale du volet 1 (monolithes 1 a 100). Ensuite : lot 11 (memoire v2) d'abord, puis lot 12 (autonomie v2), puis lots 13-14 (IA v2), puis lot 15 (exports v2), puis lots 16-20. A chaque lot : livrer les 10 monolithes testes, brancher, valider F5 + /tests chez Jules, mettre a jour le savoir, puis passer au lot suivant. La completetion totale du volet 2 est atteinte quand les 100 monolithes satisfont la definition de completetion (9 criteres du volet 1) et que le banc global /tests passe sans regression. Apres le volet 2, finalcheckkit (199) sert de porte de sortie : il evalue l'etat reel du projet face aux priorites 1 a 5 et liste ce qui reste avant de declarer Mandelkraft finalise.