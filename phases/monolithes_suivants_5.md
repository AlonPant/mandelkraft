# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 5 (401 a 500)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300) et volet 4 (301 a 400). Ces 100 monolithes suivants (401 a 500, lots 41 a 50) sont a construire UNIQUEMENT apres la completetion totale des volets 1 a 4, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 400 noms des volets 1 a 4 (verification mecanique faite contre les six listes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 4 (memsentrykit, footprintkit, evalsuitekit, snapshotkit, ftindexkit, humanloopkit, usagestatkit, cronkit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 41 (401-410) : memoire v5 — flux, slabs et pics — priorite 1 (prolongement)

### 401. streamloadkit

Contenu : StreamLoad (ai/core/stream_load.gd) : chargement en flux des gros fichiers : lecture par tranches plafonnees, traitement tranche par tranche, jamais de chargement complet d'un fichier depassant un seuil, rapport de consommation.
TOOLs : streamload_read, streamload_set. Commande : /streamload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices par tranches), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions futures : integration jsonlkit et csvstreamkit, iobudgetkit.

### 402. lazypackkit

Contenu : LazyPack (ai/core/lazy_pack.gd) : ressources chargees partiellement : lecture des en-tetes et metadonnees sans contenu, chargement differe a la demande, registre des ressources partielles, plafonds.
TOOLs : lazypack_probe, lazypack_load. Commande : /lazypack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ressources factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lazyinitkit et sceneunloadkit, garde ResourceLoader.exists.

### 403. compressmemkit

Contenu : CompressMem (ai/core/compress_mem.gd) : compression en memoire des donnees froides internes : buffers compresses (lzminikit), decompression a la demande plafonnee, statistiques de gains, plafonds.
TOOLs : compressmem_stats, compressmem_set. Commande : /compressmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (buffers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration coldstorekit et memzoneskit, seuils pilotes par ramguardkit.

### 404. slabkit

Contenu : Slab (ai/core/slab.gd) : allocateur par classes de tailles : slabs pre-alloues par classe (petit, moyen, gros), comptabilite d'occupation par classe, defragmentation logique declaree, plafonds.
TOOLs : slab_stats, slab_set. Commande : /slab. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (classes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration arenapoolkit et slotpoolkit, usage par agentcommkit.

### 405. peakguardkit

Contenu : PeakGuard (ai/core/peak_guard.gd) : garde de pic : detection des grosses operations d'allocation, lissage par tranches dans le temps, report des operations non urgentes, rapport des pics evites.
TOOLs : peakguard_status, peakguard_set. Commande : /peakguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration loadlevellingkit et iobudgetkit, integration imgbatchkit (gros traitements).

### 406. idlefreekit

Contenu : IdleFree (ai/core/idle_free.gd) : liberation pendant les temps morts : file d'operations de purge (caches, index, tampons) executees quand l'interface est inactive, plafond par frame, horloge injectable.
TOOLs : idlefree_enqueue, idlefree_stats. Commande : /idlefree. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration backgroundthrottlekit et mainloopkit, purge complete pendant les pauses pomodorokit.

### 407. footprintkit

Contenu : Footprint (ai/core/footprint.gd) : empreinte cible globale : budget memoire total du projet declare (RAM + VRAM), repartition par domaine, suivi de la consommation reelle vs cible, alertes, rapport.
TOOLs : footprint_set, footprint_status. Commande : /footprint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ramledgerkit et vramguardkit, cible par powermodekit.

### 408. memregresskit

Contenu : MemRegress (ai/tools/mem_regress.gd) : regression memoire : empreinte mesuree par version (instantanes), comparaison entre versions, alerte de hausse au-dela d'un seuil, rapport, complement de benchregkit (temps) par la memoire.
TOOLs : memregress_compare, memregress_report. Commande : /memregress. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration versionstampkit et leakhuntkit, porte de sortie releasekit.

### 409. gcpressurekit

Contenu : GcPressure (ai/core/gc_pressure.gd) : pression de collecte : frequence et cout des collectes mesures, correlation avec les sites chauds (allocwatchkit), recommandations de reduction, rapport, plafonds.
TOOLs : gcpressure_report. Commande : /gcpressure. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gcadvisorkit et slabkit, top 10 dans memreportkit.

### 410. loadlevellingkit

Contenu : LoadLevelling (ai/core/load_levelling.gd) : nivellement de charge : plan d'etalement des grosses operations dans le temps (fenetres declarees, debit maximal), respect du plan, rapport d'ecart, complement de peakguardkit (reaction) par la planification.
TOOLs : loadlevelling_plan, loadlevelling_status. Commande : /loadlevel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cronkit et iobudgetkit, plans par powermodekit.

## Lot 42 (411-420) : autonomie v5 — confiance et modes degrades — priorite 2 (prolongement)

### 411. redteamkit

Contenu : RedTeam (ai/tools/red_team.gd) : equipe rouge interne : scenarios declares de tentative de mise en echec (entrees hostiles, sequences absurdes, ressources abusees), execution plafonnee, rapport des faiblesses, jamais de dommage reel.
TOOLs : redteam_run, redteam_report. Commande : /redteam. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenarios factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration chaoskit et inputsanikit, scenarios enrichis par failureatlaskit.

### 412. trustscorekit

Contenu : TrustScore (ai/core/trust_score.gd) : score de confiance utilisateur : taux d'approbation des actions de l'agent, tendances, facteurs (erreurs, corrections humaines), rapport, complement de calibkit (auto-evaluation) par la validation humaine.
TOOLs : trustscore_report. Commande : /trustscore. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (decisions factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit et usagestatkit, seuil de confiance pour autopilotkit.

### 413. streakkit

Contenu : Streak (ai/core/streak.gd) : series de fiabilite : missions reussies d'affilee, interruptions, taux de succes par type de tache, historique plafonne, rapport.
TOOLs : streak_report. Commande : /streak. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (historique factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentjournalkit et healthscorekit, statistiques par strategie (stratkit).

### 414. policykit

Contenu : Policy (ai/core/policy.gd) : politiques declaratives : regles de decision reutilisables (si condition alors action, plafonds), versionnees, appliquees aux points de decision declares, journal des applications.
TOOLs : policy_add, policy_list, policy_check. Commande : /policy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (politiques factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentruleskit (regles utilisateur) et guardrailkit, politiques par domaine.

### 415. exceptionkit

Contenu : Exception (ai/core/exception.gd) : exceptions declarees : cas limites documentes (entree inhabituelle, etat rare), comportement attendu declare, tests associes, rapport de couverture des exceptions.
TOOLs : exception_declare, exception_check. Commande : /exception. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration contractkit et regresscasekit, exceptions alimentees par les incidents.

### 416. degradelibkit

Contenu : DegradeLib (ai/core/degrade_lib.gd) : bibliotheque de degradations : pour chaque service, mode degrade declare (fonctionnalite reduite, alternative), declenchement, annonce utilisateur, retour normal, plafonds.
TOOLs : degradelib_declare, degradelib_status. Commande : /degrade. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (services factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lowmemkit et offlinefirstkit, degradations testees par chaoskit.

### 417. timeoutlibkit

Contenu : TimeoutLib (ai/core/timeout_lib.gd) : bibliotheque de timeouts : delai declare par type d'operation, revision centrale, detection des operations systematiquement trop longues, rapport, horloge injectable.
TOOLs : timeoutlib_get, timeoutlib_report. Commande : /timeouts. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration netconfigkit et jobledgerkit, timeouts coherents entre modules.

### 418. escalationkit

Contenu : Escalation (ai/core/escalation.gd) : escalade : niveaux declares (agent, quorum, humain), criteres de montee de niveau, delais, journal, complement de quorumkit et humanloopkit par la politique d'escalade.
TOOLs : escalation_define, escalation_raise. Commande : /escalation. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (niveaux factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration quorumkit et humanloopkit, escalade automatique par failureatlaskit.

### 419. blindspotkit

Contenu : BlindSpot (ai/tools/blind_spot.gd) : angles morts : zones du projet peu visitees par les agents (fichiers jamais lus, modules sans mission recente), rapport, propositions d'exploration plafonnees.
TOOLs : blindspot_scan. Commande : /blindspot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration curiositykit et usagestatkit, exploration planifiee par maintkit.

### 420. assumptionkit

Contenu : Assumption (ai/core/assumption.gd) : registre des hypotheses : hypotheses faites par l'agent (etat du fichier, comportement d'une API), verification declaree, invalidation, impact des hypotheses fausses, plafonds.
TOOLs : assumption_add, assumption_check. Commande : /assumption. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration verifychainkit et lessonskit, hypotheses verifiees avant les patches sensibles.

## Lot 43 (421-430) : IA v5 — amelioration continue locale — priorite 3 (prolongement)

### 421. promptevolvekit

Contenu : PromptEvolve (ai/tools/prompt_evolve.gd) : evolution guidee des prompts : mutations controlees declarees (reformulation, ordre des sections), tests par evalsuitekit, adoption seulement si gain mesure et valide, historique plafonne.
TOOLs : promptevolve_propose, promptevolve_test. Commande : /promptevolve. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mutations factices, client injecte), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration evalsuitekit et promptabkit, humanloopkit (adoption validee).

### 422. feedbackweightkit

Contenu : FeedbackWeight (ai/core/feedback_weight.gd) : ponderation des lecons : lecons confirmees par de nouveaux succes montent, infirmees descendent, decroissance temporelle declaree, tri par poids, plafonds.
TOOLs : feedbackweight_update, feedbackweight_list. Commande : /weights. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (historique factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lessonskit et ctxselectkit, injection triee par poids.

### 423. contextreusekit

Contenu : ContextReuse (ai/core/context_reuse.gd) : gabarits de contexte : par type de tache, gabarit declare (sections, ordre, plafonds), empreinte, reutilisation mesuree, complement de turnpackkit (construction) par les gabarits.
TOOLs : contextreuse_save, contextreuse_apply. Commande : /ctxreuse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ctxselectkit et contextreuse dans turnpackkit, gabarits par role.

### 424. modelrecipekit

Contenu : ModelRecipe (ai/core/model_recipe.gd) : recettes par tache : modele + sampling + prompt + outils declares comme recette versionnee, testee par evalsuitekit, selection par type de tache, plafonds.
TOOLs : modelrecipe_save, modelrecipe_pick. Commande : /recipe. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recettes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration modelcardkit, temperaturekit et memprofilekit, recettes par role swarmkit.

### 425. successpatternkit

Contenu : SuccessPattern (ai/core/success_pattern.gd) : patterns de succes : sequences et configurations qui reussissent, detection, replication proposee (jamais automatique), plafonds.
TOOLs : successpattern_scan, successpattern_list. Commande : /success. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration habitkit et agentjournalkit, replication via modelrecipekit.

### 426. selfcritiquekit

Contenu : SelfCritique (ai/core/self_critique.gd) : auto-critique structuree : grille de critique declaree (format, criteres, incoherences, plafonds), application a chaque livrable, actions proposees, journal.
TOOLs : selfcritique_run. Commande : /selfcritique. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (livrables factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration verifierkit et reviewkit, grille alimentee par les incidents.

### 427. confusionkit

Contenu : Confusion (ai/tools/confusion.gd) : matrice de confusion des classifications du projet : verdicts predits vs resultats reels, taux par classe, classes confondues, rapport, plafonds.
TOOLs : confusion_record, confusion_report. Commande : /confusion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (predictions factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration errclasskit et calibkit, alimentation modelpickkit.

### 428. driftwatchkit

Contenu : DriftWatch (ai/core/drift_watch.gd) : derive des reponses : metriques stables suivies dans le temps (longueur, format, verdicts), alerte de derive, comparaison par periode, plafonds.
TOOLs : driftwatch_track, driftwatch_report. Commande : /drift. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration evalsuitekit et benchregkit, derive apres changement de modele ou de version Ollama.

### 429. queryrewritkit

Contenu : QueryRewrit (ai/tools/query_rewrit.gd) : reecriture de requetes : reformulations declarees (expansion, simplification, correction), test par resultats obtenus, adoption mesuree, plafonds.
TOOLs : queryrewrit_rewrite, queryrewrit_stats. Commande : /queryrewrit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (requetes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration queryparsekit et typocorrectkit, reecriture pour la recherche hybride.

### 430. biasguardkit

Contenu : BiasGuard (ai/core/bias_guard.gd) : biais detectables : reponses trop longues, trop confiantes, repetitives, bilingue melange, metriques et alertes, rapport periodique, plafonds.
TOOLs : biasguard_check, biasguard_report. Commande : /biasguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reponses factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration calibkit et replyguardkit, rapport dans driftwatchkit.

## Lot 44 (431-440) : protocole et outils v2 — priorite 3 (prolongement)

### 431. tooldiffkit

Contenu : ToolDiff (ai/tools/tool_diff.gd) : diff du protocole : TOOLs ajoutes/retires/modifies entre deux versions declarees, rapport, detection d'incoherence (TOOL sans dispatch), plafonds.
TOOLs : tooldiff_compare. Commande : /tooldiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (protocoles factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration protocoverkit et versionlockkit, diff a chaque release.

### 432. toolechokit

Contenu : ToolEcho (ai/tools/tool_echo.gd) : echo de test d'un TOOL : appel simule avec arguments d'exemple declares, verification de la reponse (format, plafonds), sans effet reel, rapport.
TOOLs : toolecho_call. Commande : /toolecho. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (TOOLs factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration dryrunkit et protocolsimkit, echo de tous les TOOLs en lot.

### 433. toolperfkit

Contenu : ToolPerf (ai/tools/tool_perf.gd) : performance par TOOL : durees par appel, top des TOOLs lents, tendances, plafonds, complement de frameprofkit (frames) par les TOOLs.
TOOLs : toolperf_report. Commande : /toolperf. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tracekit et benchregkit, alerte de regression par TOOL.

### 434. toolaliaskit

Contenu : ToolAlias (ai/tools/tool_alias.gd) : alias de TOOLs : noms courts declares, mapping vers le nom canonique, detection d'ambiguite, plafonds, complement de cmdkit.
TOOLs : toolalias_add, toolalias_resolve. Commande : /toolalias. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (alias factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration toolrouterkit et cmdsuggestkit, alias appris des usages.

### 435. toolversionkit

Contenu : ToolVersion (ai/tools/tool_version.gd) : versionnage des TOOLs : signature (arguments declares), changelog par TOOL, compatibilite entre versions, rapport, plafonds.
TOOLs : toolversion_show, toolversion_bump. Commande : /toolversion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (signatures factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tooldiffkit et semverkit, compatibilite verifiee au demarrage.

### 436. protocolsimkit

Contenu : ProtocolSim (ai/tools/protocol_sim.gd) : simulateur de session complete : client factice qui joue le protocole de bout en bout (connexion, TOOLs, verdicts, arret), scenarios declares, rapport de conformite.
TOOLs : protocolsim_run. Commande : /protocolsim. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sessions factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration netmockkit et evalsuitekit, scenarios de regression du protocole.

### 437. toolgraphkit

Contenu : ToolGraph (ai/tools/tool_graph.gd) : graphe d'appels entre TOOLs : sequences observees, TOOLs appeles ensemble, dependances, rapport, complement de staticdepkit (code) par les usages.
TOOLs : toolgraph_build. Commande : /toolgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration flatgraphkit et habitkit, visualisation mermaidgenkit.

### 438. toolresultkit

Contenu : ToolResult (ai/core/tool_result.gd) : normes de resultat : format standard du Dictionary de retour declare par domaine, verification de conformite, rapport des non-conformites, plafonds.
TOOLs : toolresult_check. Commande : /toolresult. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resultats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration argvalidkit et structuredoutkit, normes documentees dans uidocs.

### 439. toolerrorcodekit

Contenu : ToolErrorCode (ai/tools/tool_error_code.gd) : codes d'erreur standardises : catalogue declare par TOOL (code, message fr/en, remede), verification de l'usage, rapport, complement d'errdictkit (erreurs Godot) par les erreurs des TOOLs.
TOOLs : toolerrorcode_add, toolerrorcode_lookup. Commande : /toolerr. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (catalogue factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration errdictkit et quickfixkit, codes uniques par domaine.

### 440. toolinspectkit

Contenu : ToolInspect (ai/tools/tool_inspect.gd) : inspecteur d'appels : dernier appel par TOOL (arguments, resultat, duree), historique plafonne, replay hors effet, rapport.
TOOLs : toolinspect_show, toolinspect_replay. Commande : /toolinspect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (appels factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tracekit et jobledgerkit, inspection dans le panneau de diagnostic.

## Lot 45 (441-450) : reseau local v3 — fiabilite et sobriete — priorite 5

### 441. netdiagkit

Contenu : NetDiag (ai/tools/net_diag.gd) : diagnostic reseau local : ports declares, latences mesurees plafonnees, pertes detectees, rapport, complement de portpickkit (choix) par le diagnostic.
TOOLs : netdiag_run. Commande : /netdiag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration bridgehealthkit et endpointhealthkit, diagnostic dans diagpackkit.

### 442. offlinequeuekit

Contenu : OfflineQueue (ai/net/offline_queue.gd) : file hors ligne : requetes IA mises en attente hors connexion, priorites, reprise au retour (offlinecheckkit), plafonds, journal.
TOOLs : offlinequeue_enqueue, offlinequeue_flush. Commande : /offlinequeue. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (connectivite factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration offlinecheckkit et batchinferkit, bascule annoncee par toastkit.

### 443. endpointhealthkit

Contenu : EndpointHealth (ai/net/endpoint_health.gd) : sante par endpoint : disponibilite, latence, taux d'erreur, historique plafonne, statuts, complement de providerpoolkit (cooldown) par la sante long terme.
TOOLs : endpointhealth_status, endpointhealth_report. Commande : /endpoints. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration netdiagkit et failoverswitchkit, sante dans le choix du fournisseur.

### 444. payloadcompactkit

Contenu : PayloadCompact (ai/net/payload_compact.gd) : compactage des charges utiles : deduplication du contexte repete, champs abreges declares, gains mesures, compatibilite verifiee, plafonds.
TOOLs : payloadcompact_pack, payloadcompact_stats. Commande : /payload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration promptdistillkit et turnpackkit, gains dans tokencountkit.

### 445. netisolationkit

Contenu : NetIsolation (ai/core/net_isolation.gd) : mode isole : verification qu'aucun appel ne sort en mode local strict, instrumentation des points d'appel, test periodique, rapport, complement d'offlinecheckkit (etat) par la garantie.
TOOLs : netisolation_check. Commande : /isolation. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (points d'appel factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration netwallkit, mode isole declare par powermodekit.

### 446. latencysimkit

Contenu : LatencySim (ai/tools/latency_sim.gd) : simulateur de latence : delais injectes declares (fixe, variable, coupures), scenarios de test des timeouts et reprises, plafonds, determinisme.
TOOLs : latencysim_run. Commande : /latencysim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (delais factices, horloge injectable), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration timeoutlibkit et streamresumekit, scenarios partages avec chaoskit.

### 447. netconfigkit

Contenu : NetConfig (ai/core/net_config.gd) : configuration reseau centralisee : endpoints, ports, timeouts, delais declares en un seul endroit, validation, distribution aux modules, plafonds.
TOOLs : netconfig_get, netconfig_set, netconfig_validate. Commande : /netconfig. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (config factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration portpickkit et timeoutlibkit, source unique pour orchestration-locale.

### 448. downloadguardkit

Contenu : DownloadGuard (ai/net/download_guard.gd) : garde des telechargements : liste blanche d'hotes declares (Ollama registry), taille maximale declaree, validation avant telechargement, journal, plafonds.
TOOLs : downloadguard_check. Commande : /downloadguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (URL factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration netwallkit et modelcardkit (modeles declares), telechargement jamais automatique.

### 449. connpoolkit

Contenu : ConnPool (ai/net/conn_pool.gd) : pool de connexions : HTTPClient reutilisables plafonnes par hote, sante des connexions, statistiques, complement de connpool pour reduire les couts d'etablissement.
TOOLs : connpool_stats, connpool_set. Commande : /connpool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pool factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration objpoolkit et providerpoolkit, plafonds par netconfigkit.

### 450. offlinefirstkit

Contenu : OfflineFirst (ai/tools/offline_first.gd) : conception hors ligne d'abord : pour chaque fonctionnalite declaree, chemin hors ligne declare (local, degrade ou refuse), rapport de couverture hors ligne, plafonds.
TOOLs : offlinefirst_audit. Commande : /offlinefirst. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fonctionnalites factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration degradelibkit et netisolationkit, audit dans distcheckkit.

## Lot 46 (451-460) : fichiers et arborescence v3 — priorite 5

### 451. treecomparekit

Contenu : TreeCompare (ai/tools/tree_compare.gd) : comparaison de deux arbres : differences par empreinte (ajoutes, supprimes, modifies), rapport plafonne, complement de diffselfkit (projet) par la comparaison generique.
TOOLs : treecompare_run. Commande : /treecompare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arbres factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration snapshotkit et merge3kit, comparaison avant/apres mission.

### 452. fileclasskit

Contenu : FileClass (ai/tools/file_class.gd) : classification des fichiers : type, role declare, module proprietaire, regles de classification, rapport par categorie, plafonds.
TOOLs : fileclass_scan, fileclass_report. Commande : /fileclass. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arborescence factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration datadictkit et bigdirkit, base pour cleanroomkit.

### 453. longpathkit

Contenu : LongPath (ai/tools/long_path.gd) : chemins longs Windows : detection des depassements de limite, rapport par fichier, raccourcissement propose (jamais automatique), plafonds.
TOOLs : longpath_scan. Commande : /longpath. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration moveplankit (raccourcissement planifie), convlintkit.

### 454. caseconflictkit

Contenu : CaseConflict (ai/tools/case_conflict.gd) : conflits de casse : fichiers ne differant que par la casse dans un meme dossier, rapport, resolution proposee, jamais de renommage automatique.
TOOLs : caseconflict_scan. Commande : /caseconflict. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (noms factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit (resolution), convlintkit (regle de casse).

### 455. symlinkguardkit

Contenu : SymlinkGuard (ai/tools/symlink_guard.gd) : liens symboliques : inventaire, detection de boucles, liens hors projet, rapport, lecture seule.
TOOLs : symlinkguard_scan. Commande : /symlinks. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (liens factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration secauditkit, garde dans les parcours recursifs (plafonds de profondeur).

### 456. filelockdetectkit

Contenu : FileLockDetect (ai/tools/file_lock_detect.gd) : detection de fichiers verrouilles : fichiers non lisibles ou non ecrivables (processus externe), rapport, conseils, complement de writeguard (integrite) par les verrous.
TOOLs : filelockdetect_scan. Commande : /filelocks. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration jobledgerkit (processus suspectes), diagnostic dans diagpackkit.

### 457. dupcodekit

Contenu : DupCode (ai/tools/dup_code.gd) : code duplique : blocs identiques ou quasi identiques entre fichiers (normalisation legere), rapport par paires, taille des doublons, plafonds.
TOOLs : dupcode_scan. Commande : /dupcode. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration refactorkit (extraction de fonction), debttrackerkit (entrees automatiques proposees).

### 458. bigdirkit

Contenu : BigDir (ai/tools/big_dir.gd) : dossiers tres peuples : detection, statistiques, recommandation de sous-dossiers declaree, jamais de reorganisation automatique, plafonds.
TOOLs : bigdir_scan. Commande : /bigdir. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (arbres factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration moveplankit et bigfilekit, rapport dans projectreportkit.

### 459. moveplankit

Contenu : MovePlan (ai/tools/move_plan.gd) : plan de deplacement : reorganisation declaree (fichier -> destination), simulation complete (references mises a jour declarees), application validee par etapes, rollback.
TOOLs : moveplan_plan, moveplan_apply. Commande : /moveplan. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration staticdepkit (references), humanloopkit (validation), resumetaskkit (reprise).

### 460. fshealthkit

Contenu : FsHealth (ai/tools/fs_health.gd) : sante du disque : espace libre par volume, erreurs de lecture detectees, temps d'acces mesures plafonnes, rapport, complement de swapguardkit (pression) par la sante disque.
TOOLs : fshealth_check. Commande : /fshealth. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration envcheckkit et disasterkit, alertes via toastkit.

## Lot 47 (461-470) : Godot specifique v2 — coherence du projet — priorite 5

### 461. sceneparitykit

Contenu : SceneParity (ai/tools/scene_parity.gd) : coherence scene-script : noeuds references par les scripts existent, signaux connectes valides, chemins de noeuds corrects, rapport par scene, plafonds.
TOOLs : sceneparity_check. Commande : /sceneparity. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration scenekit et scriptattachkit, garde avant chaque livraison.

### 462. respathcheckkit

Contenu : ResPathCheck (ai/tools/res_path_check.gd) : chemins de ressources : references res:// valides, ressources manquantes, references cassees, rapport, complement de respathcheck pour la coherence des chargements.
TOOLs : respathcheck_scan. Commande : /respath. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration moveplankit (references mises a jour), ResourceLoader.exists.

### 463. uidcheckkit

Contenu : UidCheck (ai/tools/uid_check.gd) : UIDs Godot : unicite, references coherentes, orphelins, rapport, plafonds.
TOOLs : uidcheck_scan. Commande : /uidcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers .uid factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration respathcheckkit, garde avant export.

### 464. autoloadorderkit

Contenu : AutoloadOrder (ai/tools/autoload_order.gd) : ordre des autoloads : dependances declares entre autoloads, ordre reel dans project.godot, incoherences detectees, rapport.
TOOLs : autoloadorder_check. Commande : /autoloadorder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tomlkit (lecture project.godot), staticdepkit.

### 465. scenemetricskit

Contenu : SceneMetrics (ai/tools/scene_metrics.gd) : metriques statiques des scenes : noeuds, ressources embarquees, taille, profondeur, rapport par scene, plafonds.
TOOLs : scenemetrics_report. Commande : /scenemetrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration analysekit (metriques scripts) et tscnkit, seuils declares.

### 466. inputcheckkit

Contenu : InputCheck (ai/tools/input_check.gd) : actions d'entree : actions declarees vs utilisees, doublons de touches, orphelins, rapport, complement de keybindkit (gestion) par l'audit.
TOOLs : inputcheck_audit. Commande : /inputcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (declarations factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration keybindkit et menubarkit (raccourcis coherents).

### 467. projectsettingskit

Contenu : ProjectSettings (ai/tools/project_settings_audit.gd) : audit de project.godot : cles inconnues, valeurs par defaut inutiles, sections orphelines, rapport, lecture seule.
TOOLs : projectsettings_audit. Commande : /projsettings. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fragments factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tomlkit et migratekit, audit avant chaque release.

### 468. classnameregkit

Contenu : ClassNameReg (ai/tools/classname_reg.gd) : registre des class_name : unicite globale, collisions avec les autoloads, conventions de nommage, rapport, complement de convlintkit.
TOOLs : classnamereg_scan. Commande : /classnames. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration classnamereg dans convlintkit, garde avant livraison.

### 469. scriptattachkit

Contenu : ScriptAttach (ai/tools/script_attach.gd) : scripts attaches aux noeuds : validite des attaches, scripts orphelins (jamais attaches), noeuds sans script attendu, rapport, plafonds.
TOOLs : scriptattach_scan. Commande : /scriptattach. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration sceneparitykit, rapport dans selfcheckkit.

### 470. signaldeclkit

Contenu : SignalDecl (ai/tools/signal_decl.gd) : declarations de signaux : conventions de nommage, signaux declares jamais emis, emissions sans declaration, rapport, plafonds.
TOOLs : signaldecl_scan. Commande : /signaldecl. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration signalkit et analysekit, conventions documentees.

## Lot 48 (471-480) : experience des agents v2 — priorite 5

### 471. agentonboardkit

Contenu : AgentOnboard (ai/core/agent_onboard.gd) : brief d'arrivee d'un agent : paquet d'accueil minimal (etat projet, conventions, tache en cours, plafonds), construction depuis les savoirs et roadmapkit, mesure de la taille du brief.
TOOLs : agentonboard_brief. Commande : /agentbrief. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration handoffkit et restartkit, brief par role (swarmkit).

### 472. agentetiquettekit

Contenu : AgentEtiquette (ai/core/agent_etiquette.gd) : etiquettes de communication : regles declarees (format des messages, ton, longueur, langue), verification des messages de l'agent, rapport, plafonds.
TOOLs : agentetiquette_check, agentetiquette_set. Commande : /etiquette. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (messages factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration uicopykit et agentetiquette dans turnpackkit, regles par contexte.

### 473. agentfatiguekit

Contenu : AgentFatigue (ai/core/agent_fatigue.gd) : fatigue simulee : degradation mesuree apres N tours (erreurs, longueur, verdicts), pause recommandee, reprise, plafonds, horloge injectable.
TOOLs : agentfatigue_track, agentfatigue_report. Commande : /fatigue. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration calibkit et agentcoachkit, pauses pilotees par autopilotkit.

### 474. agentshiftkit

Contenu : AgentShift (ai/core/agent_shift.gd) : equipes et rotations : shifts declares (fenetres horaires, plafonds par shift), rotation des agents de fond, journal des shifts, complement de backgroundthrottlekit.
TOOLs : agentshift_define, agentshift_status. Commande : /shifts. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cronkit et agentramkit, shifts par powermodekit.

### 475. agenttaskboardkit

Contenu : AgentTaskBoard (ai/ui/agent_taskboard.gd) : tableau des taches des agents : statuts visibles, affectations, progres, plafonds d'affichage, complement de agentxraykit (etat interne) par la vue d'ensemble.
TOOLs : agenttaskboard_show. Commande : /taskboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (taches factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration swarmkit et roadmapkit, panneau dedie.

### 476. agentmetricskit

Contenu : AgentMetrics (ai/tools/agent_metrics.gd) : metriques par agent : tours, outils appelles, erreurs, succes, duree, comparaison entre agents, historique plafonne, rapport.
TOOLs : agentmetrics_report. Commande : /agentmetrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (metriques factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tracekit et confusionkit, alimentation trustscorekit.

### 477. agentquietkit

Contenu : AgentQuiet (ai/ui/agent_quiet.gd) : mode silencieux : reduction des messages non essentiels de l'agent (progres, rappels), reglages par categorie, restauration, plafonds.
TOOLs : agentquiet_set, agentquiet_status. Commande : /quiet. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (categories factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration zenmodekit et toastkit, profils de silence.

### 478. agentexplainkit

Contenu : AgentExplain (ai/core/agent_explain.gd) : explications a l'utilisateur : pourquoi cette action (decision, outil, fichier), format court declare, plafonds, complement de agentetiquettekit (forme) par le fond.
TOOLs : agentexplain_why. Commande : /why. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (decisions factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration adrkit et tracekit, explications dans le journal des missions.

### 479. agentconflictkit

Contenu : AgentConflict (ai/core/agent_conflict.gd) : conflits entre agents : meme fichier vise, verrous declares, arbitrage (priorite, ordre), journal des conflits, complement de lockmgrkit (volet 3? verifie) par l'arbitrage multi-agents.
TOOLs : agentconflict_check, agentconflict_resolve. Commande : /agentconflict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conflits factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration swarmkit et quorumkit, prevention par agenttaskboardkit.

### 480. agentshadowkit

Contenu : AgentShadow (ai/core/agent_shadow.gd) : mode ombre : un agent observe sans agir et propose ce qu'il aurait fait, comparaison avec l'action reelle, rapport d'ecarts, plafonds.
TOOLs : agentshadow_start, agentshadow_report. Commande : /shadow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (actions factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentshadow avec promptabkit (comparaison de methodes), evalsuitekit.

## Lot 49 (481-490) : utilitaires v2 — priorite 5

### 481. cbviskit

Contenu : CbVis (ai/tools/cb_vis.gd) : simulation daltonienne des palettes : visions declarees (protanopie, deuteranopie, tritanopie), rapport de lisibilite par palette, complement d'a11yauditkit.
TOOLs : cbvis_check. Commande : /cbvis. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration palettegenkit et colorkit, audit dans distcheckkit.

### 482. minifykit

Contenu : Minify (ai/tools/minify.gd) : minification des .gd generes : espaces, commentaires optionnels, gains mesures, jamais par defaut (lisibilite d'abord), rapport, plafonds.
TOOLs : minify_run. Commande : /minify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration langkit, usage declare pour les exports compacts.

### 483. regexbuilderkit

Contenu : RegexBuilder (ai/tools/regex_builder.gd) : constructeur de regex assiste : motifs courants declares (nombre, chemin, date), explication pas a pas, test sur exemples, plafonds.
TOOLs : regexbuilder_build, regexbuilder_test. Commande : /regexbuild. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (motifs factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration regexmini et regextest, bibliotheque de motifs du projet.

### 484. dotexportkit

Contenu : DotExport (ai/tools/dot_export.gd) : export de graphes en DOT ascii : noeuds, aretes, attributs simples, depuis flatgraphkit et staticdepkit, plafonds.
TOOLs : dotexport_render. Commande : /dotexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration archmapkit, rendu externe documente.

### 485. mermaidgenkit

Contenu : MermaidGen (ai/tools/mermaid_gen.gd) : generation de diagrammes Mermaid depuis les donnees du projet : graphes de dependances, flux, sequences simples, plafonds.
TOOLs : mermaidgen_render. Commande : /mermaidgen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (donnees factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration archmapkit et docgraphkit, diagrammes dans la documentation.

### 486. jsonpathkit

Contenu : JsonPath (ai/tools/json_path.gd) : requetes JSON par chemins : syntaxe simple declaree (cles, indices, jokers), extraction plafonnee, erreurs explicites, complement de jsonkit.
TOOLs : jsonpath_query. Commande : /jsonpath. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration jsondiffkit et dbminikit, requetes dans les rapports.

### 487. hashidkit

Contenu : HashId (ai/tools/hash_id.gd) : identifiants courts lisibles : empreinte tronquee + prefixe par type (fichier, mission, TOOL), unicite verifiee, plafonds.
TOOLs : hashid_make. Commande : /hashid. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage dans les journaux et traces, complement de uuidkit.

### 488. pagerkit

Contenu : Pager (ai/ui/pager.gd) : pager de textes longs : navigation par pages, recherche dans le texte, marque-pages simple, plafonds.
TOOLs : pager_open, pager_search. Commande : /pager. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration logviewkit et handbookkit, lecture des rapports longs.

### 489. timeboxkit

Contenu : TimeBox (ai/core/time_box.gd) : boites de temps : budget de temps declare par tache, alerte de depassement, bilan, complement de budgetguardkit (tours/tokens) par le temps humain.
TOOLs : timebox_set, timebox_status. Commande : /timebox. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration estikit (estimations) et pomodorokit, boites par mission.

### 490. colorscalekit

Contenu : ColorScale (ai/tools/color_scale.gd) : echelles de couleurs continues : interpolation entre bornes, echantillonnage plafonne, sortie hex, pour les rapports et jauges, deterministe.
TOOLs : colorscale_sample. Commande : /colorscale. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (interpolations factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration colorkit et sparkkit, jauges d'asciiartkit.

## Lot 50 (491-500) : gouvernance finale et epilogue — priorite 5

### 491. qualificationkit

Contenu : Qualification (ai/tools/qualification.gd) : dossier de qualification : par monolithe, preuves rassemblees (tests, verdicts, empreintes, validation Jules), dossier versionne, rapport de conformite, plafonds.
TOOLs : qualification_build, qualification_show. Commande : /qualification. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (preuves factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration verifychainkit et sessionsealkit, dossier dans les releases.

### 492. provenancekit

Contenu : Provenance (ai/tools/provenance.gd) : provenance des fichiers : quel monolithe, quelle version, quelle mission a cree ou modifie chaque fichier, registre declare, rapport par fichier, plafonds.
TOOLs : provenance_lookup, provenance_report. Commande : /provenance. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration archeokit et diffselfkit, registre tenu par les livraisons.

### 493. lineagekit

Contenu : Lineage (ai/tools/lineage.gd) : lignee des modules : quel monolithe a besoin de quel autre (dependances de creation declarees), graphe, ordres de chargement valides, rapport.
TOOLs : lineage_build. Commande : /lineage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration flatgraphkit et archmapkit, lignee dans handbookkit.

### 494. faqgenkit

Contenu : FaqGen (ai/tools/faq_gen.gd) : FAQ generee : questions frequentes depuis errdictkit, lessonskit et les post-mortems, reponses courtes, export, plafonds.
TOOLs : faqgen_build. Commande : /faq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration helpkit et docsbuildkit, FAQ dans la documentation.

### 495. visionrefreshkit

Contenu : VisionRefresh (ai/tools/vision_refresh.gd) : rafraichissement de la vision : relecture des objectifs du projet (savoirs), ecarts constates, rapport, propositions plafonnees, complement de finalcheckkit (verdict) par l'analyse des objectifs.
TOOLs : visionrefresh_run. Commande : /vision. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (objectifs factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration backlogkit et prioritizekit, revue par jalon.

### 496. principleskit

Contenu : Principles (ai/core/principles.gd) : principes du projet : liste courte verrouillee (100 % local, aucune marque, ascii pur, plafonds partout), verification de conformite des livraisons, rapport, complement de convlintkit (style) par les principes.
TOOLs : principles_check, principles_list. Commande : /principles. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (principes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration qualitygatekit (porte), principes dans handbookkit.

### 497. statscenterkit

Contenu : StatsCenter (ai/tools/stats_center.gd) : centre de statistiques : agregation de tous les compteurs (usagestatkit, telemkit, agentmetricskit, toolperfkit), tableau de bord texte, export, plafonds.
TOOLs : statscenter_show, statscenter_export. Commande : /statscenter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration sparkkit et tabulatekit, tableau de bord dans l'ui.

### 498. settingscenterkit

Contenu : SettingsCenter (ai/tools/settings_center.gd) : centre de reglages : inventaire de tous les reglages des modules declares, recherche, modification validee par l'utilisateur, journal des changements, plafonds.
TOOLs : settingscenter_list, settingscenter_set. Commande : /settingscenter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reglages factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration formkit (modification guidee), guardrailkit (reglages sensibles).

### 499. knowledgesnapshotkit

Contenu : KnowledgeSnapshot (ai/tools/knowledge_snapshot.gd) : instantane des savoirs : export versionne complet des savoirs du projet a une date, empreinte, comparaison entre instantanes, plafonds.
TOOLs : knowledgesnapshot_make, knowledgesnapshot_diff. Commande : /knowledgesnap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration snapshotkit et knowledgesnapshot dans les releases, historique des savoirs.

### 500. epiloguekit

Contenu : Epilogue (ai/tools/epilogue.gd) : epilogue de la roadmap 500 : bilan des cinq volets (500 monolithes), verdict par priorite (memoire, autonomie, IA, exports, finalisation), lecons extraites, rapport final pour Jules, complement de rollupkit (etat) par le bilan historique.
TOOLs : epilogue_build. Commande : /epilogue. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmaparchivekit et projectreportkit, transition declaree vers le regime de croisiere (ongoingkit).

## Ordre d'assemblage recommande

Precondition : completetion totale des volets 1 a 4 (monolithes 1 a 400). Ensuite : lot 41 (memoire v5) d'abord, puis lot 42 (autonomie v5), puis lots 43-44 (IA v5 et protocole v2), puis lot 45 (reseau local v3), puis lots 46-47 (fichiers et Godot specifique), puis lot 48 (experience des agents), puis lot 49 (utilitaires v2), puis lot 50 (gouvernance finale et epilogue). A chaque lot : livrer les 10 monolithes testes, brancher, valider F5 + /tests chez Jules, mettre a jour le savoir, puis passer au lot suivant. La completetion totale du volet 5 est atteinte quand les 100 monolithes satisfont la definition de completetion (9 criteres du volet 1) et que le banc global /tests passe sans regression. Apres le volet 5 : epiloguekit (500) dresse le bilan des cinq volets, rollupkit (volet 3, 298) et qualitygatekit (299) consolident et verrouillent, finalcheckkit (volet 2, 199) reste la porte de sortie finale, et le regime de croisiere (ongoingkit, volet 4, 399) avec le backlog (backlogkit, 400) prennent le relais des roadmaps pour les evolutions futures.