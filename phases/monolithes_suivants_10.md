Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 10 (901 a 1000)
Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700), volet 8 (701 a 800) et volet 9 (801 a 900). Ces 100 derniers monolithes (901 a 1000, lots 91 a 100) sont a construire UNIQUEMENT apres la completetion totale des volets 1 a 9, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 900 noms des volets 1 a 9 (verification mecanique faite contre les listes completes).
Instructions communes de developpement (valables pour les 100)
Identiques au volet 1, rappel condense :
1. Gabarit : monolithe PowerShell build_mandelkraft_<nom>.ps1, param([switch]$Forcer), [Console]::OutputEncoding UTF8, $TargetDir, Write-FileUtf8 (cree les parents, n'ecrase jamais un fichier existant), here-strings GDScript en tabs, section Verification standard (ascii pur, zero walrus y compris dans les chaines via ":" + "=", accolades equilibrees, exit 1 si echec), message final [NOMKIT] termine.
2. Style GDScript : class_name XKit extends RefCounted, methode run(args) -> Dictionary retournant {ok, resultat, error}, self_test() -> Dictionary, francais sans accents, typage strict avec as, const sans constructeur de packed arrays, enums nommes, plafonds bornes partout, horloge injectable ou horodatage passe en parametre, ecritures atomiques tmp puis rename, regex compilees une seule fois, jamais de lambda multi-lignes, jamais d'attente active, jamais de class_name identique a un autoload.
3. Tests : tests/<nom>_test.gd headless, sans reseau, 6 a 9 tests, harnais SceneTree sans class_name, fin par quit(0/1), chaque test retourne true en derniere ligne.
4. Integration a chaque livraison : ajout aux $AllScripts ; depuis la base v6.57 (socle pur, plus de whitelist ni d'etape [3/3]), le chainage est automatique par install_mandelkraft.ps1 v2.0 (script de base : execute TOUS les build_mandelkraft*.ps1 presents, ordre alphabetique, processus separes, entree standard fermee) : l'etape (4) des entrees consiste a verifier la presence du monolithe dans le dossier du kit et son passage vert par l'installateur ; TOOLs de dispatch dans agentcorekit avec garde ResourceLoader.exists et prefixes de variables uniques par branche de match ; commande /<nom> et menu dans ui ; cles fr/en dans i18nkit ; lignes TOOL dans protocolkit et uidocs ; COMMANDS dans cmdkit.
5. Ordre d'execution : chaque monolithe s'execute APRES base, en ordre alphabetique dans la chaine de l'installateur ; patches project.godot idempotents ancre sur une ligne toujours presente (MissionControl).
6. Rituel avant livraison : here-strings apparies, accolades/crochets/parentheses equilibrees, ascii pur, zero walrus, taille < 1 024 000 octets, canvas neuf sous nom neuf mandelkraft-<nom>-v<version>, ancien canvas efface, corps byte-exact.
7. Validation finale par Jules : copier le corps sans l'entete frontmatter, regenerer dans un dossier propre, F5 sous Godot, /tests (banc), remonter uniquement les erreurs de console pour ciblage chirurgical.
8. Completetion totale d'un monolithe = les 9 criteres du volet 1 (harnais statique, tests headless verts y compris anti-toujours-vert, TOOLs branches, commande et menu ui, cles i18n, documentation uidocs et ligne TOOL, presence dans le dossier du kit et chainage installateur, savoir mis a jour, validation F5 + /tests par Jules sans regression).
9. Regle de qualite : seuls les monolithes totalement testes sont integres a un monolithe deja teste ; blocs atomiques sans troncature ; mettre a jour le savoir a chaque changement des .ps1.
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 9 (outguardkit, modcontractkit, timeserieskit, cpuguardkit, ramwatchkit, semgraphkit, memquerykit, memdecaykit, evalpackkit, evlogkit, hashchainkit, graphstorekit, pathfindkit, screenreadkit, soakkit, leakchasekit, batterymodekit, energymeterkit, scenepoolkit, docsynckit, panoramakit, docufondkit, tiermemkit, memindexkit, longmemkit, memquotakit, debriefkit, criteriakit, redactkit, contractkit, fixturekit, mockclockkit, testseedkit, protocoverkit, probekit, failoverkit, queueschedkit, runquotakit, loadlevellingkit, archivelitekit, exportkit, releasecheckkit, standardskit, debtboardkit, bilankit, visionkit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.
Lot 91 (901-910) : memoire v10 — anticipation et proactivite — priorite 1 (prolongement)
901. memanticipkit
Contenu : MemAnticip (ai/core/mem_anticip.gd) : anticipation memoire : besoins futurs declares a partir de l'usage passe, prechargement des souvenirs probables, plafonds, rapport.
TOOLs : memanticip_plan, memanticip_prewarm. Commande : /memanticip. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (besoins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memprewarmkit (mecanique) par la prediction, series par timeserieskit, plafonds par memquotakit, sources de memstatskit.
902. mempredictkit
Contenu : MemPredict (ai/core/mem_predict.gd) : prediction d'usage memoire : series d'acces declarees, tendance simple, besoins estimes par periode, seuils, rapport.
TOOLs : mempredict_run, mempredict_report. Commande : /mempredict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statmath (statistiques) par la prediction memoire, series par timeserieskit, tendances par trendkit (principe), seuils par probekit (principe).
903. memprewarmkit
Contenu : MemPrewarm (ai/core/mem_prewarm.gd) : prechauffage memoire : souvenirs probables charges par avance, criteres de declenchement declares, plafonds, journal, rapport.
TOOLs : memprewarm_run, memprewarm_status. Commande : /memprewarm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (prechauffages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de warmupkit (volet 6) par la memoire, criteres par criteriakit, plafonds par memquotakit, journal par evlogkit.
904. memaffinitykit
Contenu : MemAffinity (ai/core/mem_affinity.gd) : affinite de souvenirs : co-acces declares, groupes de souvenirs souvent utilises ensemble, prechargement par groupe, rapport.
TOOLs : memaffinity_scan, memaffinity_group. Commande : /memaffinity. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (groupes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memclusterkit (groupes) par les co-acces, liens par memgraphkit, plafonds par memquotakit, acces par memindexkit.
905. memclusterkit
Contenu : MemCluster (ai/core/mem_cluster.gd) : regroupement de souvenirs : clusters par proximite declaree, etiquettes de cluster, evolution entre revisions, rapport.
TOOLs : memcluster_build, memcluster_track. Commande : /memcluster. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (clusters factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de knnkit (voisinage) par les clusters, etiquettes par memtagkit, proximite par semgraphkit (principe), evolution par graphdiffkit (principe).
906. memtimelinekit
Contenu : MemTimeline (ai/core/mem_timeline.gd) : frise de souvenirs : chronologie declaree par periode, zoom par granularite, reperes, resultats plafonnes, rapport.
TOOLs : memtimeline_build, memtimeline_zoom. Commande : /memtimeline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (frises factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datekit (dates) par la frise, sources de memindexkit et longmemkit, reperes par timemarkkit (principe), affichage par diagramkit (principe).
907. memsnapshotkit
Contenu : MemSnapshot (ai/core/mem_snapshot.gd) : instantanes memoire : etat complet declare a un instant, empreinte, stockage plafonne, restauration preparee, rapport.
TOOLs : memsnapshot_take, memsnapshot_list. Commande : /memsnapshot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instantanes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fssnapkit (fichiers) par la memoire, empreintes par crckit, restauration par memrestorekit, plafonds par memquotakit.
908. memrestorekit
Contenu : MemRestore (ai/core/mem_restore.gd) : restauration memoire : reprise depuis un instantane declare, verification de coherence, journal, plafonds, rapport.
TOOLs : memrestore_run, memrestore_check. Commande : /memrestore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (restaurations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memsnapshotkit (instantanes) par la reprise, coherence par schemacheckkit, journal par decisionlogkit, annulation par rollbackkit.
909. memdiffkit
Contenu : MemDiff (ai/tools/mem_diff.gd) : differences de memoire : comparaison de deux instantanes (souvenirs ajoutes, retires, modifies), causes, rapport.
TOOLs : memdiff_run, memdiff_report. Commande : /memdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comparaisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diffkit (texte) par la memoire, instantanes de memsnapshotkit, causes vers debriefkit, journal par decisionlogkit.
910. memstatskit
Contenu : MemStats (ai/core/mem_stats.gd) : statistiques memoire : repartitions declarees (tailles, ages, acces), tendances, plafonds, rapport.
TOOLs : memstats_run, memstats_report. Commande : /memstats. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (repartitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statmath (statistiques) par la memoire, ages par memdecaykit, acces par memindexkit, rapports dans kpireportkit.
Lot 92 (911-920) : autonomie v10 — supervision et regulation — priorite 2
911. supervisorkit
Contenu : Supervisor (ai/core/supervisor.gd) : superviseur d'agents : suivi declare des agents actifs, derapages detectes, interventions, journal, rapport.
TOOLs : supervisor_watch, supervisor_intervene. Commande : /supervisor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (suivis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentcorekit (dispatch) par la supervision, derapages par loopguardkit, interventions par overrunkit, journal par evlogkit.
912. taskwatchkit
Contenu : TaskWatch (ai/core/task_watch.gd) : surveillance de taches : taches en cours declarees, durees, blocages, depassements, alertes, rapport.
TOOLs : taskwatch_scan, taskwatch_alert. Commande : /taskwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (surveillances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stallwatchkit (stalls) par les durees, blocages vers blockerkit, alertes par alertrulekit, historique par taskhistorykit.
913. workloadkit
Contenu : Workload (ai/core/workload.gd) : charge de travail : charge declaree par agent et par file, cumuls plafonnes, repartition, rapport.
TOOLs : workload_measure, workload_report. Commande : /workload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentloadkit (charge agent) par les files, cumuls par statmath, repartition par balancekit, plafonds par runquotakit.
914. balancekit
Contenu : Balance (ai/core/balance.gd) : equilibre de charge : transferts declares entre agents, criteres, effets mesures, journal, rapport.
TOOLs : balance_transfer, balance_check. Commande : /balance. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transferts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadlevellingkit (niveau) par les transferts, criteres par criteriakit, mesures par workloadkit, journal par decisionlogkit.
915. paceguardkit
Contenu : PaceGuard (ai/core/pace_guard.gd) : garde de rythme : cadence declaree par agent, deviations, rappels, seuils, rapport.
TOOLs : paceguard_set, paceguard_check. Commande : /paceguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cadences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reviewcadencekit (revues) par les agents, deviations par statmath, seuils par probekit (principe), rappels vers debtboardkit.
916. stallrecoverkit
Contenu : StallRecover (ai/core/stall_recover.gd) : reprise apres blocage : blocages detectes, strategies declarees (relance, replanification, abandon), journal, rapport.
TOOLs : stallrecover_detect, stallrecover_recover. Commande : /stallrecover. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (blocages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stallwatchkit (detection) par la reprise, relance par retryplankit (principe), replanification par planbkit (principe), journal par evlogkit.
917. loopguardkit
Contenu : LoopGuard (ai/core/loop_guard.gd) : garde anti-boucle : cycles detectes dans les actions declarees, seuils, interruption, journal, rapport.
TOOLs : loopguard_scan, loopguard_break. Commande : /loopguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de digraphkit (cycles) par les actions, seuils par criteriakit (principe), interruption par preemptkit, journal par evlogkit.
918. overrunkit
Contenu : Overrun (ai/core/overrun.gd) : depassements : budgets (temps, tours, jetons) declares, depassements mesures, causes, rapport.
TOOLs : overrun_track, overrun_report. Commande : /overrun. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (depassements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (budgets) par les depassements, jetons par costtrackkit, temps par timeboxkit (principe), causes vers debtboardkit.
919. spendguardkit
Contenu : SpendGuard (ai/core/spend_guard.gd) : garde de depense : plafonds de depense declares (jetons, temps), blocage au seuil, journal, rapport.
TOOLs : spendguard_set, spendguard_gate. Commande : /spendguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de costtrackkit (suivi) par le blocage, plafonds par runquotakit (principe), journal par evlogkit, rapports dans kpireportkit.
920. delegtrackkit
Contenu : DelegTrack (ai/core/deleg_track.gd) : suivi de delegation : delegations declarees (tache, agent, echeance), avancement, resultats, rapport.
TOOLs : delegtrack_declare, delegtrack_follow. Commande : /delegtrack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (delegations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de delegkit (delegation) par le suivi, echeances par datekit, avancement par progresskit, resultats vers debriefkit.
Lot 93 (921-930) : IA v10 — attention et budget de contexte — priorite 2
921. attnfocuskit
Contenu : AttnFocus (ai/core/attn_focus.gd) : focus d'attention : elements saillants declares, ponderation par pertinence, fenetre d'attention plafonnee, rapport.
TOOLs : attnfocus_set, attnfocus_pick. Commande : /attnfocus. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fenetres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ctxrankkit (classement) par la fenetre, saillance par saliencekit, plafonds par ctxbudgetkit, selection par ctxfocuskit.
922. workmemkit
Contenu : WorkMem (ai/core/work_mem.gd) : memoire de travail : elements actifs declares, capacite plafonnee, rotation a l'entree, rapport.
TOOLs : workmem_push, workmem_rot. Commande : /workmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rotations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tiermemkit (niveaux) par le niveau actif, rotation par ringkit (principe), plafonds par memquotakit, evicted vers memdecaykit.
923. ctxfocuskit
Contenu : CtxFocus (ai/core/ctx_focus.gd) : focus de contexte : selection declaree des passages utiles, score de pertinence, plafonds, rapport.
TOOLs : ctxfocus_select, ctxfocus_score. Commande : /ctxfocus. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (selections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ctxslimkit (reduction) par la selection, scores par scorecardkit (principe), budget par ctxbudgetkit, pertinence par ftindexkit (principe).
924. saliencekit
Contenu : Salience (ai/core/salience.gd) : saillance : marqueurs declares d'importance (recence, repetition, demande explicite), classement, seuils, rapport.
TOOLs : salience_mark, salience_rank. Commande : /salience. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (marqueurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de freshrankkit (recence) par les marqueurs, repetition par statmath, classement par heapkit, seuils par criteriakit (principe).
925. promptbudgetkit
Contenu : PromptBudget (ai/core/prompt_budget.gd) : budget de prompt : plafond declare par prompt, compression des parties secondaires, respect verifie, rapport.
TOOLs : promptbudget_set, promptbudget_fit. Commande : /promptbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lengthfitkit (longueur) par le budget, compression par payloadcompactkit (principe), jetons par tokentallykit, respect par releasecheckkit (principe).
926. tokentallykit
Contenu : TokenTally (ai/core/token_tally.gd) : comptage de jetons : estimation declaree par message et par contexte, cumuls plafonnes, rapport.
TOOLs : tokentally_count, tokentally_report. Commande : /tokentally. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comptages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de costtrackkit (couts) par le comptage fin, cumuls par statmath, plafonds par runquotakit (principe), rapports dans kpireportkit.
927. multitaskkit
Contenu : MultiTask (ai/core/multitask.gd) : taches paralleles : taches simultanees declarees, contextes separes, interference mesuree, rapport.
TOOLs : multitask_start, multitask_report. Commande : /multitask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paralleles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de taskgraphkit (graphe) par le parallele, contextes par ctxmapkit (principe), interference par statmath, files par queueschedkit.
928. taskswitchkit
Contenu : TaskSwitch (ai/core/task_switch.gd) : commutation de taches : transitions declarees, cout de reprise (rechargement de contexte), journal, rapport.
TOOLs : taskswitch_switch, taskswitch_cost. Commande : /taskswitch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de interruptkit (interruptions) par le cout de reprise, rechargement par ctxstitchkit (principe), journal par decisionlogkit, mesures par telemkit.
929. interruptkit
Contenu : Interrupt (ai/core/interrupt.gd) : interruptions : demandes urgentes declarees, suspension propre de la tache courante, reprise tracee, rapport.
TOOLs : interrupt_raise, interrupt_resume. Commande : /interrupt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (interruptions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jobpausekit (pauses) par l'urgence, suspension par resumepointkit (principe), urgence par criteriakit (principe), trace par decisionlogkit.
930. refocuskit
Contenu : Refocus (ai/core/refocus.gd) : recentrage : perte de cap detectee, rappel de l'objectif declare, reprise au bon point, journal, rapport.
TOOLs : refocus_check, refocus_apply. Commande : /refocus. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recentrages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de compasskit (cap) par la reprise, objectifs de goalrefkit, detection par loopguardkit (principe), journal par decisionlogkit.
Lot 94 (931-940) : securite v7 — durcissement et conformite — priorite 2
931. hardeningkit
Contenu : Hardening (ai/core/hardening.gd) : durcissement : regles declarees (options, permissions, surfaces), application, verification, rapport.
TOOLs : hardening_apply, hardening_check. Commande : /hardening. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de safebootkit (demarrage) par les regles, verification par policycheckkit, surfaces par accessmapkit, rapport dans govsreportkit.
932. baselinekit
Contenu : Baseline (ai/core/baseline.gd) : configuration de reference : etat de reference declare, derivation detectee, remise en conformite, rapport.
TOOLs : baseline_capture, baseline_diff. Commande : /baseline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fssnapkit (fichiers) par la configuration, derivation par diffkit, remise par hardeningkit, empreintes par crckit.
933. compliancekit
Contenu : Compliance (ai/core/compliance.gd) : conformite : exigences declarees (regles internes), preuves, ecarts, plan de mise en conformite, rapport.
TOOLs : compliance_check, compliance_plan. Commande : /compliance. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exigences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de criteriakit (criteres) par les exigences, preuves par evidencekit, ecarts vers debtboardkit, rapports dans govsreportkit.
934. policycheckkit
Contenu : PolicyCheck (ai/tools/policy_check.gd) : controle de politiques : politiques declarees, verification d'une action ou d'un etat, refus motive, journal, rapport.
TOOLs : policycheck_run, policycheck_explain. Commande : /policycheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (politiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policykit (politiques) par la verification, refus par safetyrailkit, motifs par agentexplainkit (principe), journal par evlogkit.
935. leastprivkit
Contenu : LeastPriv (ai/core/least_priv.gd) : moindre privilege : droits declares par role, droits inutilises detectes, reduction proposee, rapport.
TOOLs : leastpriv_audit, leastpriv_reduce. Commande : /leastpriv. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (droits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de permrolekit (roles) par l'audit, usage par accessmapkit, reduction par hardeningkit, rapports dans govsreportkit.
936. isolationkit
Contenu : Isolation (ai/core/isolation.gd) : isolation : frontieres declarees entre composants, controles de passage, violations, rapport.
TOOLs : isolation_define, isolation_check. Commande : /isolation. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (frontieres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netisolationkit (reseau) par les composants, controles par policycheckkit, violations vers incidentkit, rapport dans govsreportkit.
937. rotasecretkit
Contenu : RotaSecret (ai/core/rota_secret.gd) : rotation de secrets : calendrier declare, rotation executee, verification, journal, rapport.
TOOLs : rotasecret_rotate, rotasecret_verify. Commande : /rotasecret. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rotations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rotakeykit (cles) par les secrets, calendrier par reviewcadencekit (principe), coffre par vaultkit, journal par evlogkit.
938. auditprepkit
Contenu : AuditPrep (ai/tools/audit_prep.gd) : preparation d'audit : pieces declarees (journaux, preuves, configurations), checklist, lacunes, rapport.
TOOLs : auditprep_collect, auditprep_gaps. Commande : /auditprep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pieces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits) par la preparation, preuves par evidencekit, journaux par evlogkit, configurations par baselinekit.
939. conformkit
Contenu : Conform (ai/core/conform.gd) : declaration de conformite : statut par exigence declaree, date, responsable, historique, rapport.
TOOLs : conform_declare, conform_history. Commande : /conform. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (statuts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de compliancekit (exigences) par les declarations, dates par datekit, historique par taskhistorykit, rapports dans govsreportkit.
940. safetyrailkit
Contenu : SafetyRail (ai/core/safety_rail.gd) : garde-fous : limites declarees (actions interdites, plafonds), interception, journal des blocages, rapport.
TOOLs : safetyrail_set, safetyrail_guard. Commande : /safetyrail. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (limites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de outguardkit (sorties) par les actions, limites par selflimitkit (principe), blocages par writewallkit (principe), journal par evlogkit.
Lot 95 (941-950) : donnees v7 — qualite des donnees — priorite 2
941. dataqualkit
Contenu : DataQual (ai/core/data_qual.gd) : qualite des donnees : dimensions declarees (completude, unicite, validite), scores, derives, rapport.
TOOLs : dataqual_score, dataqual_trend. Commande : /dataqual. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemacheckkit (schemas) par la qualite, derives par statmath, unicite par duprowkit, rapports dans kpireportkit.
942. dataprofilekit
Contenu : DataProfile (ai/tools/data_profile.gd) : profil de donnees : colonnes et champs declares, types, valeurs extremes, repartitions, rapport.
TOOLs : dataprofile_run, dataprofile_report. Commande : /dataprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datadictkit (dictionnaire) par le profil, extremes par outlierkit, repartitions par statmath, types par schemacheckkit.
943. outlierkit
Contenu : Outlier (ai/core/outlier.gd) : valeurs aberrantes : detection par ecart declare, candidats, confirmation, traitement, rapport.
TOOLs : outlier_scan, outlier_treat. Commande : /outlier. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (candidats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de peakhuntkit (pics de series) par les donnees, ecart par statmath, confirmation par criteriakit (principe), traitement par nullcheckkit (principe).
944. nullcheckkit
Contenu : NullCheck (ai/core/null_check.gd) : valeurs manquantes : champs declares, taux de manquants, imputation simple, journal, rapport.
TOOLs : nullcheck_scan, nullcheck_impute. Commande : /nullcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (manquants factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dataqualkit (completude) par l'imputation, taux par statmath, journal par evlogkit, champs par datadictkit (principe).
945. rangecheckkit
Contenu : RangeCheck (ai/core/range_check.gd) : bornes de valeurs : plages declarees par champ, violations, correction ou rejet, journal, rapport.
TOOLs : rangecheck_set, rangecheck_scan. Commande : /rangecheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de criteriakit (criteres) par les plages, violations par outlierkit (principe), rejet par validator (principe), journal par evlogkit.
946. referintkit
Contenu : ReferInt (ai/core/refer_int.gd) : integrite referentielle : liens declares entre tables et collections, orphelins detectes, reparation, rapport.
TOOLs : referint_scan, referint_repair. Commande : /referint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (liens factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphstorekit (liens) par l'integrite, orphelins par orphanfilekit (principe), reparation par rollbackkit (principe), liens par nodelinkkit (principe).
947. datacatalogkit
Contenu : DataCatalog (ai/core/data_catalog.gd) : catalogue de donnees : ensembles declares (source, schema, proprietaire, fraicheur), recherche, rapport.
TOOLs : datacatalog_add, datacatalog_search. Commande : /datacatalog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (catalogues factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datadictkit (dictionnaire) par le catalogue, recherche par ftindexkit (principe), fraicheur par datekit, schemas par schemacheckkit.
948. duprowkit
Contenu : DupRow (ai/tools/dup_row.gd) : doublons de lignes : detection par cle et par ressemblance declaree, fusion ou rejet, journal, rapport.
TOOLs : duprow_scan, duprow_merge. Commande : /duprow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (doublons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filededupkit (fichiers) par les lignes, ressemblance par difftextkit (principe), fusion par mergekit (principe), journal par evlogkit.
949. schemaevolkit
Contenu : SchemaEvol (ai/core/schema_evol.gd) : evolution de schema : changements declares (champs, types), migrations simples, compatibilite, rapport.
TOOLs : schemaevol_declare, schemaevol_migrate. Commande : /schemaevol. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (migrations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemacheckkit (verification) par l'evolution, migrations par datamigrkit (principe), compatibilite par compatshieldkit (principe), journal par decisionlogkit.
950. dataglosskit
Contenu : DataGloss (ai/core/data_gloss.gd) : glossaire de donnees : termes metier declares, definitions, correspondances de champs, rapport.
TOOLs : datagloss_add, datagloss_map. Commande : /datagloss. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (glossaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glossarykit (glossaire general) par les donnees, correspondances par datadictkit (principe), revision par glossrevkit (principe), cles par i18nkit.
Lot 96 (951-960) : interface v7 — personnalisation et mise en page — priorite 3
951. layoutpresetkit
Contenu : LayoutPreset (ai/core/layout_preset.gd) : prereglages de mise en page : dispositions declarees nommees, application, restauration, rapport.
TOOLs : layoutpreset_save, layoutpreset_apply. Commande : /layoutpreset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dispositions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelayoutkit (panneaux) par les prereglages, restauration par rollbackkit (principe), preference par sessionkit, rapport par uidocs (principe).
952. uiprofilekit
Contenu : UiProfile (ai/core/ui_profile.gd) : profils d'interface : profils declares (lecture, edition, demonstration), bascule, preference, rapport.
TOOLs : uiprofile_set, uiprofile_switch. Commande : /uiprofile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de themekit (theme) par les profils, bascule par powermodekit (principe), preference par sessionkit, panneaux par panelayoutkit.
953. densitykit
Contenu : Density (ai/core/density.gd) : densite d'affichage : niveaux declares (compact, confort), espacements, preference persistee, rapport.
TOOLs : density_set, density_report. Commande : /density. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (niveaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fontscalekit (taille) par les espacements, niveaux par compactmodekit, preference par sessionkit, audits par a11ykit.
954. compactmodekit
Contenu : CompactMode (ai/core/compact_mode.gd) : mode compact : reduction declaree (marges, details), elements essentiels conserves, preference, rapport.
TOOLs : compactmode_on, compactmode_off. Commande : /compactmode. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reductions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de densitykit (espacements) par le mode, essentiels par criteriakit (principe), preference par sessionkit, panneaux par panelayoutkit.
955. layoutlockkit
Contenu : LayoutLock (ai/core/layout_lock.gd) : verrouillage de disposition : disposition figee declaree, modifications bloquees, deverrouillage trace, rapport.
TOOLs : layoutlock_on, layoutlock_off. Commande : /layoutlock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verrous factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de layoutpresetkit (prereglages) par le verrou, trace par decisionlogkit, panneaux par panelayoutkit, droits par permrolekit (principe).
956. widgetorderkit
Contenu : WidgetOrder (ai/core/widget_order.gd) : ordre des widgets : arrangement declare, memorisation, remise a defaut, rapport.
TOOLs : widgetorder_set, widgetorder_reset. Commande : /widgetorder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arrangements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelayoutkit (panneaux) par les widgets, memorisation par sessionkit, defaut par baselinekit (principe), ordre de tabulation par keynavkit.
957. panelprefkit
Contenu : PanelPref (ai/core/panel_pref.gd) : preferences de panneaux : panneaux declares (visibles, ancres, tailles), memorisation, rapport.
TOOLs : panelpref_set, panelpref_list. Commande : /panelpref. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (preferences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pinpanelkit (epingles) par les preferences, ancres par panelayoutkit, memorisation par sessionkit, presets par layoutpresetkit.
958. quickslotkit
Contenu : QuickSlot (ai/core/quick_slot.gd) : emplacements rapides : slots declares (actions, fichiers, vues), assignation, raccourcis, rapport.
TOOLs : quickslot_assign, quickslot_run. Commande : /quickslot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (slots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bookmarkkit (favoris) par les slots, raccourcis par keybindkit, actions par cmdkit (principe), plafonds par contractkit (principe).
959. gesturemapkit
Contenu : GestureMap (ai/core/gesture_map.gd) : carte des gestes : gestes declares (souris, stylet), actions associees, conflits detectes, rapport.
TOOLs : gesturemap_set, gesturemap_check. Commande : /gesturemap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gestes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputmapkit (entrees) par les gestes, conflits par shortcutmapkit (principe), actions par cmdkit (principe), documentation par uidocs.
960. uisoundkit
Contenu : UiSound (ai/core/ui_sound.gd) : sons d'interface : evenements declares (succes, erreur, focus), volumes, activation, rapport.
TOOLs : uisound_set, uisound_toggle. Commande : /uisound. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sfxkit (effets) par l'interface, buses par audioroutekit, evenements par evlogkit (principe), volumes par sessionkit (principe).
Lot 97 (961-970) : tests v8 — non-regression et couverture — priorite 3
961. covergapkit
Contenu : CoverGap (ai/tools/cover_gap.gd) : lacunes de couverture : zones declarees peu couvertes, priorisation, plan de tests, rapport.
TOOLs : covergap_scan, covergap_plan. Commande : /covergap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lacunes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de covermapkit (carte) par les lacunes, priorisation par priorityrefkit, plan vers testprioritykit, rapports dans testreportkit.
962. regresssuitekit
Contenu : RegressSuite (ai/core/regress_suite.gd) : suite de non-regression : selection declaree des tests critiques, execution ordonnee, rapport.
TOOLs : regresssuite_build, regresssuite_run. Commande : /regresssuite. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (suites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de regresscasekit (cas) par la suite, ordre par testorderkit (principe), selection par testprioritykit, rapports dans testreportkit.
963. snapshottestkit
Contenu : SnapshotTest (ai/tools/snapshot_test.gd) : tests par instantanes : sorties referencees declarees, comparaison, acceptation des ecarts, rapport.
TOOLs : snapshottest_capture, snapshottest_compare. Commande : /snapshottest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instantanes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goldfilekit (fichiers or) par les sorties, comparaison par diffkit, acceptation par decisionlogkit, empreintes par crckit.
964. assertkit
Contenu : Assert (ai/core/assert.gd) : assertions partagees : verifications declarees reutilisables (types, plages, invariants), messages clairs, rapport.
TOOLs : assert_check, assert_list. Commande : /assert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verifications factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (harnais) par les assertions, types par schemacheckkit (principe), plages par rangecheckkit (principe), invariants par contractkit (principe).
965. flaketrendkit
Contenu : FlakeTrend (ai/core/flake_trend.gd) : tendance d'instabilite : tests instables declares, frequence, candidats au quarantine, rapport.
TOOLs : flaketrend_track, flaketrend_report. Commande : /flaketrend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tendances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de flakycatchkit (detection) par la tendance, frequence par statmath, quarantine par quarantkit (principe), series par timeserieskit.
966. testprioritykit
Contenu : TestPriority (ai/core/test_priority.gd) : priorite des tests : classement declare (risque, historique, duree), selection a chaque tour, rapport.
TOOLs : testpriority_rank, testpriority_pick. Commande : /testpriority. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (classements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de priorityrefkit (arbitrage) par les tests, risque par riskregkit (principe), historique par taskhistorykit, duree par timeboxkit (principe).
967. smokeregkit
Contenu : SmokeReg (ai/tools/smoke_reg.gd) : registre de smoke tests : scenarios rapides declares, execution, blocage de livraison en cas d'echec, rapport.
TOOLs : smokereg_run, smokereg_gate. Commande : /smokereg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de canarykit (canaris) par le registre, blocage par releasecheckkit (principe), scenarios de fixturekit (principe), rapports dans testreportkit.
968. nightlykit
Contenu : Nightly (ai/core/nightly.gd) : taches nocturnes : suites planifiees la nuit, creneaux declares, resultats au matin, rapport.
TOOLs : nightly_plan, nightly_report. Commande : /nightly. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (creneaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nightwindowkit (fenetre) et nightgridkit (grille) par les suites, planification par cronkit (principe), resultats vers testreportkit, journal par evlogkit.
969. testquotakit
Contenu : TestQuota (ai/core/test_quota.gd) : quota de tests : plafonds declares (nombre, duree), selection dans le quota, respect, rapport.
TOOLs : testquota_set, testquota_fit. Commande : /testquota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de runquotakit (quotas) par les tests, selection par testprioritykit, plafonds par contractkit (principe), respect par releasecheckkit (principe).
970. mutationtestkit
Contenu : MutationTest (ai/tools/mutation_test.gd) : tests de mutation : mutations simples declarees, survie des mutants, lacunes des tests, rapport.
TOOLs : mutationtest_run, mutationtest_report. Commande : /mutationtest. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (mutations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testgenkit (generation) par les mutations, lacunes par covergapkit, mutations par patchserieskit (principe), rapports dans testreportkit.
Lot 98 (971-980) : orchestration locale v6 — files et priorites — priorite 3
971. queuefairkit
Contenu : QueueFair (ai/core/queue_fair.gd) : file equitable : partage declare entre categories, anti-famine, garde-fous, rapport.
TOOLs : queuefair_set, queuefair_check. Commande : /queuefair. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (partages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queueschedkit (files) par l'equite, categories par fileclasskit (principe), garde-fous par safetyrailkit (principe), mesures par statmath.
972. fairsharekit
Contenu : FairShare (ai/core/fair_share.gd) : parts equitables : quotas declares par categorie, ajustement dynamique plafonne, rapport.
TOOLs : fairshare_set, fairshare_adjust. Commande : /fairshare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queuefairkit (partage) par l'ajustement, quotas par runquotakit (principe), ajustement par statmath (principe), plafonds par contractkit (principe).
973. queuecapkit
Contenu : QueueCap (ai/core/queue_cap.gd) : capacite des files : plafonds declares par file, debordement (rejet, deversement), journal, rapport.
TOOLs : queuecap_set, queuecap_overflow. Commande : /queuecap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queueschedkit (files) par la capacite, deversement par offlinequeuekit (principe), rejet par backpressurekit (principe), journal par evlogkit.
974. batchschedkit
Contenu : BatchSched (ai/core/batch_sched.gd) : ordonnancement par lots : regroupement declare, creneaux, ordre, rapport.
TOOLs : batchsched_group, batchsched_run. Commande : /batchsched. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de batchinferkit (inference) par l'ordonnancement, creneaux par nightgridkit (principe), ordre par depsortkit (principe), regroupement par ecoqueuekit (principe).
975. depgraphkit
Contenu : DepGraph (ai/core/dep_graph.gd) : graphe de dependances : dependances declarees entre taches, ordre valide, cycles detectes, rapport.
TOOLs : depgraph_build, depgraph_order. Commande : /depgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de depsortkit (tri) par le graphe, cycles par loopguardkit (principe), stockage par graphstorekit (principe), ordre par resdepkit (principe).
976. retrycapkit
Contenu : RetryCap (ai/core/retry_cap.gd) : plafond de relances : politiques declarees (essais, delais), abandon motive, journal, rapport.
TOOLs : retrycap_set, retrycap_gate. Commande : /retrycap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (politiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retryplankit (plan) par le plafond, abandon vers deadletterkit, delais par datekit (principe), journal par evlogkit.
977. deadletterkit
Contenu : DeadLetter (ai/core/dead_letter.gd) : file des lettres mortes : taches en echec definitif declarees, inspection, reprise manuelle, rapport.
TOOLs : deadletter_list, deadletter_requeue. Commande : /deadletter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de retrycapkit (abandons) par la file, inspection par logviewkit (principe), reprise par resumepointkit (principe), echecs vers incidentkit.
978. taskagekit
Contenu : TaskAge (ai/core/task_age.gd) : age des taches : anciennete declaree par tache, alertes par seuils, epuration, rapport.
TOOLs : taskage_scan, taskage_prune. Commande : /taskage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backlogkit (file) par l'anciennete, seuils par criteriakit (principe), epuration par logretentionkit (principe), alertes par alertrulekit.
979. preemptkit
Contenu : Preempt (ai/core/preempt.gd) : preemption : regles declarees d'interruption des taches basses, sauvegarde d'etat, reprise, rapport.
TOOLs : preempt_set, preempt_run. Commande : /preempt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de interruptkit (interruptions) par les regles, sauvegarde par resumepointkit (principe), priorites par priorityrefkit (principe), journal par evlogkit.
980. yieldkit
Contenu : Yield (ai/core/yield.gd) : cessions de tour : points de cession declares, partage du temps plafonne, equite, rapport.
TOOLs : yield_set, yield_check. Commande : /yield. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cessions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeslicekit (tranches) par les cessions, equite par queuefairkit (principe), plafonds par runquotakit (principe), mesures par telemkit.
Lot 99 (981-990) : Godot specifique v6 — rendu et affichage — priorite 3
981. viewportguardkit
Contenu : ViewportGuard (ai/core/viewport_guard.gd) : garde de viewport : limites declarees (tailles, nombre), violations, corrections, rapport.
TOOLs : viewportguard_set, viewportguard_check. Commande : /viewportguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (limites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de windowkit (fenetres) par les viewports, violations vers incidentkit (principe), corrections par hardeningkit (principe), rapport par uidocs (principe).
982. cullauditkit
Contenu : CullAudit (ai/tools/cull_audit.gd) : audit d'elimination : objets visibles vs elimines declares, inefficacites, recommandations, rapport.
TOOLs : cullaudit_run, cullaudit_report. Commande : /cullaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenemetricskit (metriques) par l'elimination, recommandations vers debtboardkit, scenes par scenekit, rapports dans testreportkit.
983. lightbudgetkit
Contenu : LightBudget (ai/core/light_budget.gd) : budget de lumieres : plafond declare par scene, depassements, reduction, rapport.
TOOLs : lightbudget_set, lightbudget_check. Commande : /lightbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenebudgetkit (budgets) par les lumieres, depassements par overrunkit (principe), reduction par hardeningkit (principe), scenes par scenekit.
984. shaderbudgetkit
Contenu : ShaderBudget (ai/core/shader_budget.gd) : budget de shaders : complexite declaree par scene, variants, plafonds, rapport.
TOOLs : shaderbudget_set, shaderbudget_check. Commande : /shaderbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de shaderguardkit (garde) par le budget, variants par statmath (principe), scenes par scenekit, plafonds par contractkit (principe).
985. materialauditkit
Contenu : MaterialAudit (ai/tools/material_audit.gd) : audit des materiaux : inventaire declare, doublons, non utilises, rapport.
TOOLs : materialaudit_run, materialaudit_report. Commande : /materialaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de assetreport (assets) par les materiaux, doublons par duprowkit (principe), non utilises par deadcodekit (principe), rapports dans testreportkit.
986. texmemkit
Contenu : TexMem (ai/core/tex_mem.gd) : memoire de textures : occupation declaree, plafonds, compression, eviction, rapport.
TOOLs : texmem_measure, texmem_evict. Commande : /texmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de texstreamkit (flux) par la memoire, eviction par lrukit (principe), compression par lzminikit (principe), plafonds par memquotakit (principe).
987. viewportscalekit
Contenu : ViewportScale (ai/core/viewport_scale.gd) : echelle de viewport : resolution dynamique declaree, seuils de perf, adaptation, rapport.
TOOLs : viewportscale_set, viewportscale_adapt. Commande : /viewportscale. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fpsprobekit (mesures) par l'adaptation, seuils par probekit (principe), resolution par dpiscalekit (principe), preference par sessionkit.
988. dpiscalekit
Contenu : DpiScale (ai/core/dpi_scale.gd) : mise a l'echelle DPI : densites declarees, interfaces adaptees, preference, rapport.
TOOLs : dpiscale_set, dpiscale_apply. Commande : /dpiscale. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (densites factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fontscalekit (polices) par la densite, interfaces par uiprofilekit (principe), preference par sessionkit, audits par a11ykit.
989. safeareakit
Contenu : SafeArea (ai/core/safe_area.gd) : zones sures : marges declarees (encoches, bordures), contenu protege, verification, rapport.
TOOLs : safearea_set, safearea_check. Commande : /safearea. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (marges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelayoutkit (panneaux) par les marges, contenu protege par focusringkit (principe), verification par schemacheckkit (principe), rapports dans uidocs.
990. vsynckit
Contenu : VSync (ai/core/vsync.gd) : synchronisation verticale : modes declares, dechirements detectes, compromis, rapport.
TOOLs : vsync_set, vsync_report. Commande : /vsync. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (modes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de frametimekit (temps de frame) par la synchronisation, dechirements par fpsprobekit (principe), compromis par criteriakit (principe), rapports dans kpireportkit.
Lot 100 (991-1000) : gouvernance — bilan 1000 et cloture du millier — priorite 4
991. finalauditkit
Contenu : FinalAudit (ai/tools/final_audit.gd) : audit final du millier : verification declaree des 1000 (presence, tests, TOOLs, commandes, standards), lacunes, rapport.
TOOLs : finalaudit_run, finalaudit_report. Commande : /finalaudit. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de govauditkit (audits) par le millier, presence par lottrackerkit (principe), lacunes vers debtboardkit, rapports dans govsreportkit.
992. finalarchivekit
Contenu : FinalArchive (ai/tools/final_archive.gd) : archive finale : ensemble declare des livrables, empreintes, index, plafonds, rapport.
TOOLs : finalarchive_build, finalarchive_index. Commande : /finalarchive. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (archives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de archivelitekit (archives) par la finalite, empreintes par crckit, index par ftindexkit (principe), plafonds par contractkit (principe).
993. finalmetricskit
Contenu : FinalMetrics (ai/core/final_metrics.gd) : metriques finales : indicateurs cumules declares (tailles, tests, TOOLs, durees), tendances, rapport.
TOOLs : finalmetrics_collect, finalmetrics_report. Commande : /finalmetrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (indicateurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de kpireportkit (indicateurs) par le cumul final, tendances par statmath, series par timeserieskit, sources de agentmetricskit (principe).
994. finaldocskit
Contenu : FinalDocs (ai/tools/final_docs.gd) : documentation finale : documents declares (guides, references), coherence, lacunes, rapport.
TOOLs : finaldocs_check, finaldocs_report. Commande : /finaldocs. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docsync (principe docsynckit) par la finalite, coherence par doclint (principe), lacunes vers debtboardkit, references par userguidekit.
995. finallessonskit
Contenu : FinalLessons (ai/core/final_lessons.gd) : lecons finales : synthese declaree des lecons des volets 1 a 10, portee, transmission, rapport.
TOOLs : finallessons_build, finallessons_share. Commande : /finallessons. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (syntheses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lessonsbankkit (banque) par la synthese, sources de retroskit et debriefkit, portee par criteriakit (principe), transmission par transmissionkit.
996. creditskit
Contenu : Credits (ai/core/credits.gd) : credits du projet : contributions declarees (modules, lots, versions), consultation, rapport.
TOOLs : credits_show, credits_report. Commande : /credits. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (contributions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de manifestkit (manifeste) par les credits, sources de lottrackerkit (principe), versions par semverkit (principe), consultation par helpkit (principe).
997. finalverkit
Contenu : FinalVer (ai/core/final_ver.gd) : version finale : etat declare du projet au terme du millier (versions, compatibilites), historique, rapport.
TOOLs : finalver_declare, finalver_history. Commande : /finalver. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de semverkit (versions) par la finalite, compatibilites par compatshieldkit (principe), historique par whatsnewkit, journal par decisionlogkit.
998. nextgenkit
Contenu : NextGen (ai/core/next_gen.gd) : generation suivante : ouvertures declarees apres les 1000 (axes, conditions, priorites), rapport.
TOOLs : nextgen_declare, nextgen_rank. Commande : /nextgen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ouvertures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de futureproofkit (perennite) par les ouvertures, axes par visionkit, conditions par criteriakit, priorites par priorityrefkit.
999. sommetkit
Contenu : Sommet (ai/tools/sommet.gd) : sommet des 1000 : bilan complet des 1000 monolithes (lots 91 a 100 inclus) : inventaire declare (presence, tests, TOOLs, commandes, standards), couverture par lot, dettes restantes, rapport unique.
TOOLs : sommet_run, sommet_report. Commande : /sommet. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rollupkit (300), epiloguekit (500), consolidkit (600), bilankit (700), recapkit (800) et panoramakit (900) par le bilan 1000, dettes vers debtboardkit, indicateurs dans kpireportkit, transmission par transmissionkit.
1000. transmissionkit
Contenu : Transmission (ai/core/transmission.gd) : transmission finale : passation declaree du projet (etat, acquis, ouvertures, supports), consultation, rafraichissement, plafonds.
TOOLs : transmission_build, transmission_show. Commande : /transmission. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (passations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de legacykit (800) et docufondkit (900) par la passation finale, supports par transferkit, acquis de sommetkit, ouvertures par nextgenkit.
