# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 9 (801 a 900)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600), volet 7 (601 a 700) et volet 8 (701 a 800). Ces 100 monolithes suivants (801 a 900, lots 81 a 90) sont a construire UNIQUEMENT apres la completetion totale des volets 1 a 8, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 800 noms des volets 1 a 8 (verification mecanique faite contre les listes completes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 8 (outguardkit, modcontractkit, timeserieskit, cpuguardkit, ramwatchkit, tiermemkit, memindexkit, longmemkit, memquotakit, debriefkit, criteriakit, redactkit, contractkit, fixturekit, mockclockkit, testseedkit, protocoverkit, probekit, failoverkit, queueschedkit, runquotakit, loadlevellingkit, thermalwatchkit, powermodekit, archivelitekit, exportkit, buildkit, releasecheckkit, standardskit, debtboardkit, bilankit, visionkit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 81 (801-810) : memoire v9 — semantique et raisonnement — priorite 1 (prolongement)

### 801. semgraphkit

Contenu : SemGraph (ai/core/sem_graph.gd) : graphe semantique : concepts declares en noeuds, liens typees (est-un, partie-de, cause), traversee plafonnee par type, rapport de structure.
TOOLs : semgraph_link, semgraph_walk. Commande : /semgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memgraphkit (associations) par la semantique, traversee par heapkit, stockage par memindexkit, plafonds par memquotakit.

### 802. causalkit

Contenu : Causal (ai/core/causal.gd) : chaines causales : evenements et effets declares, propagation de confiance le long des chaines, contre-exemples declares, rapport.
TOOLs : causal_add, causal_trace. Commande : /causal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de semgraphkit (liens de cause), trace par digraphkit, sources de taskhistorykit, coherence par schemacheckkit.

### 803. counterfkit

Contenu : Counterf (ai/tools/counterf.gd) : raisonnement contrefactuel : scenario alternatif declare (si X alors Y), simulation legere des consequences, comparaison avec le deroulement reel, rapport.
TOOLs : counterf_run, counterf_compare. Commande : /counterf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenarios factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur causalkit (chaines), scenarios de debriefkit, simulation par mockclockkit, rapports dans logviewkit.

### 804. analogkit

Contenu : Analog (ai/core/analog.gd) : raisonnement par analogie : correspondances declarees entre un domaine source et un domaine cible, transfert de structure, limites du mapping, rapport.
TOOLs : analog_map, analog_apply. Commande : /analog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mappings factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de semgraphkit (correspondances), recherche par semsearch (principe), cas de debriefkit, plafonds par memquotakit.

### 805. schemakit

Contenu : Schema (ai/core/schema.gd) : schemas mentaux : structures declarees (slots, contraintes, valeurs par defaut), instanciation, detection de violation, rapport.
TOOLs : schema_define, schema_check. Commande : /schema. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (schemas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schemacheckkit (verification ponctuelle) par les schemas persistants, contraintes par criteriakit, stockage par memindexkit.

### 806. genmemkit

Contenu : GenMem (ai/core/gen_mem.gd) : memoire generative : resumes declares de souvenirs anciens par niveaux de detail, regeneration a la demande, plafonds par niveau, rapport.
TOOLs : genmem_summarize, genmem_read. Commande : /genmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resumes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tiermemkit (niveaux) par les resumes, sources de longmemkit, plafonds par memquotakit, revision par reviewcadencekit.

### 807. memdecaykit

Contenu : MemDecay (ai/core/mem_decay.gd) : decroissance memoirelle : score d'activite par souvenir, decroissance temporelle a horloge injectable, archivage automatique plafonne sous seuil, rapport.
TOOLs : memdecay_scan, memdecay_archive. Commande : /memdecay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memquotakit (plafonds) par la decroissance, acces par memindexkit, archives par archivelitekit, horodatage par datekit.

### 808. memconfkit

Contenu : MemConf (ai/core/mem_conf.gd) : conflits de souvenirs : detection de contradictions entre souvenirs declares, resolution explicite (garder, fusionner, privileger le recent), journal des decisions, rapport.
TOOLs : memconf_scan, memconf_resolve. Commande : /memconf. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (contradictions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memauditkit (controles) par les conflits, resolution par memmergkit, journal par decisionlogkit, comparaison par diffkit.

### 809. memmergkit

Contenu : MemMerge (ai/core/mem_merge.gd) : fusion de souvenirs : doublons proches declares, fusion conservee (sources, dates, trace), annulation plafonnee, rapport.
TOOLs : memmerge_scan, memmerge_apply. Commande : /memmerge. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (doublons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dedupmemkit (detection) par la fusion, proche voisin par knnkit (principe), annulation par rollbackkit, plafonds par memquotakit.

### 810. memquerykit

Contenu : MemQuery (ai/tools/mem_query.gd) : langage de requete memoire : filtres composes declares (theme, date, score, source), tri, pagination, resultats plafonnes, rapport.
TOOLs : memquery_run, memquery_plan. Commande : /memquery. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (requetes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur memindexkit (index) et ftindexkit (texte), filtres par reqbuildkit (principe), pagination par sheetkit (principe), plafonds par memquotakit.

## Lot 82 (811-820) : autonomie v9 — planification long terme — priorite 2

### 811. horizonkit

Contenu : Horizon (ai/core/horizon.gd) : horizon de planification : objectifs long terme declares, decoupage en paliers dates, revue periodique, ajustement de l'horizon, rapport.
TOOLs : horizon_set, horizon_review. Commande : /horizon. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paliers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goalstackkit (pile courte) par le long terme, revue par reviewcadencekit, dates par datekit, suivi par plandriftkit.

### 812. goalrefkit

Contenu : GoalRef (ai/core/goal_ref.gd) : raffinement d'objectifs : objectif abstrait declare, decoupage en sous-objectifs mesurables, criteres de succes, arbre plafonne, rapport.
TOOLs : goalref_refine, goalref_check. Commande : /goalref. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arbres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goalstackkit (pile) par le raffinement, criteres par criteriakit, arbre par digraphkit, plafonds par contractkit.

### 813. planreviewkit

Contenu : PlanReview (ai/tools/plan_review.gd) : revue de plan : verification declaree (coherence, dependances, ressources), ecarts constates, recommandations ordonnees, rapport.
TOOLs : planreview_run, planreport. Commande : /planreview. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de metaplankit (meta) par la revue, dependances par depsortkit, ecarts par plandriftkit, recommandations vers debtboardkit.

### 814. stagelistkit

Contenu : StageList (ai/core/stage_list.gd) : liste d'etapes longues : etapes ordonnees avec jalons declares, avancement, blocages, replanification locale, rapport.
TOOLs : stagelist_set, stagelist_track. Commande : /stagelist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backlogkit (file) par les jalons, blocages vers blockerkit, avancement dans progresskit, historique par taskhistorykit.

### 815. phasekit

Contenu : Phase (ai/core/phase.gd) : gestion de phases : phases declarees (entree, sortie, criteres), transitions journalisees, phase courante, interdiction de saut, rapport.
TOOLs : phase_define, phase_advance. Commande : /phase. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de stagelistkit (etapes) par les criteres de phase, criteres par criteriakit, journal par decisionlogkit, verification par readinesskit.

### 816. backlogrevkit

Contenu : BacklogRev (ai/tools/backlog_rev.gd) : revision de backlog : tri declare (valeur, cout, risque), depriorisation, archivage des obsoletes, rapport de revision.
TOOLs : backlogrev_sort, backlogrev_prune. Commande : /backlogrev. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (backlogs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backlogkit (file) par la revision, tri par heapkit, archivage par archivelitekit, risques par outguardkit (principe).

### 817. priorityrefkit

Contenu : PriorityRef (ai/core/priority_ref.gd) : arbitrage de priorites : matrice declaree (impact, effort, urgence), score pondere, classement, journal des arbitrages, rapport.
TOOLs : priorityref_score, priorityref_rank. Commande : /priorityref. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (matrices factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de heapkit (tri simple) par la matrice, ponderations par criteriakit, journal par decisionlogkit, classement par heapkit.

### 818. effortcalibkit

Contenu : EffortCalib (ai/core/effort_calib.gd) : calibration d'effort : estimations passees vs reelles declarees, facteurs de correction par categorie, application aux nouvelles estimations, rapport.
TOOLs : effortcalib_feed, effortcalib_apply. Commande : /effortcalib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (estimations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de estimkit (estimation) par la calibration, donnees de effortlogkit, categories par skillmapkit, rapports dans kpireportkit.

### 819. slippagekit

Contenu : Slippage (ai/core/slippage.gd) : suivi de derive : ecarts calendaires declares, causes, mesures correctives, alertes par seuils, historique, rapport.
TOOLs : slippage_track, slippage_alert. Commande : /slippage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ecarts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de plandriftkit (plan) par le calendrier, dates par datekit, alertes par seuils (principe alertrulekit), causes vers debtboardkit.

### 820. plandriftkit

Contenu : PlanDrift (ai/core/plan_drift.gd) : derive de plan : comparaison du plan initial et du realise (jalons, perimetre), ecart cumule, causes, rapport.
TOOLs : plandrift_compare, plandrift_report. Commande : /plandrift. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comparaisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de planreviewkit (revue ponctuelle) par la derive cumulee, comparaison par diffkit, jalons de stagelistkit, rapports dans kpireportkit.
## Lot 83 (821-830) : IA v9 — evaluation et comparaison de modeles — priorite 2

### 821. modelarenakit

Contenu : ModelArena (ai/tools/model_arena.gd) : arene de modeles : taches d'evaluation declarees, modeles Ollama locaux affrontes, resultats classes par score, historique des arenes, rapport.
TOOLs : modelarena_run, modelarena_rank. Commande : /modelarena. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (arenes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelbenchkit (banc simple) par le classement, cas de evalpackkit, notation par scorecardkit, rapports dans kpireportkit.

### 822. evalpackkit

Contenu : EvalPack (ai/core/eval_pack.gd) : paquet d'evaluation : ensemble declare de cas (entree, sortie attendue, critere), versionne, import et export, plafonds, rapport.
TOOLs : evalpack_load, evalpack_run. Commande : /evalpack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testkit (tests unitaires) par les cas de modele, version par semverkit, export par exportkit, rejeu par evalregresskit.

### 823. goldensetkit

Contenu : GoldenSet (ai/core/golden_set.gd) : ensemble de reference : reponses de reference validees, couverture par categorie declaree, ajout controle, plafonds, rapport de couverture.
TOOLs : goldenset_add, goldenset_cover. Commande : /goldenset. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ensembles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evalpackkit (cas) par les reponses validees, categories par skillmapkit, validation par criteriakit, plafonds par memquotakit.

### 824. scorecardkit

Contenu : Scorecard (ai/core/scorecard.gd) : fiche de score : criteres ponderes declares, notation d'une reponse, justification texte, historique par modele, rapport.
TOOLs : scorecard_rate, scorecard_history. Commande : /scorecard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (notations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memscorekit (memoire) par les reponses, ponderations par criteriakit, historique par taskhistorykit, tendances par qualitytrendkit.

### 825. modelduelkit

Contenu : ModelDuel (ai/tools/model_duel.gd) : duel de modeles : meme prompt envoye a deux modeles locaux, comparaison cote a cote, vote declare, journal des duels, rapport.
TOOLs : modelduel_run, modelduel_vote. Commande : /modelduel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (duels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelarenakit (classement global) par le duel direct, journal par decisionlogkit, scores par scorecardkit, latence par latencybenchkit.

### 826. abpromptkit

Contenu : ABPrompt (ai/tools/ab_prompt.gd) : test A/B de prompts : variantes declarees, assignation alternee, metriques (longueur, latence, score), verdict, rapport.
TOOLs : abprompt_run, abprompt_verdict. Commande : /abprompt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (variantes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de promptevolvekit (evolution) par la comparaison, variantes de promptverskit, metriques par telemkit, verdict vers decisionlogkit.

### 827. costtrackkit

Contenu : CostTrack (ai/core/cost_track.gd) : suivi de couts locaux : jetons et temps par modele et par tache declares, cumuls plafonnes, budget declare, alertes par seuils, rapport.
TOOLs : costtrack_add, costtrack_report. Commande : /costtrack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cumuls factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (budget general) par les jetons, alertes par seuils (principe alertrulekit), series par timeserieskit, rapports dans kpireportkit.

### 828. latencybenchkit

Contenu : LatencyBench (ai/tools/latency_bench.gd) : banc de latence : mesures declarees (premier jeton, total) par modele, percentiles, historique, comparaison entre modeles, rapport.
TOOLs : latencybench_run, latencybench_report. Commande : /latencybench. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perf (perf generales) par la latence modele, statistiques par statmath, historique par taskhistorykit, comparaison par modelbenchkit (principe).

### 829. qualitytrendkit

Contenu : QualityTrend (ai/core/quality_trend.gd) : tendance qualite : scores periodiques par modele declares, courbes, detection de regression lente, seuils, rapport.
TOOLs : qualitytrend_add, qualitytrend_trend. Commande : /qualitytrend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scorecardkit (fiche) par la tendance, series par timeserieskit, regression par evalregresskit, seuils par probekit (principe).

### 830. evalregresskit

Contenu : EvalRegress (ai/tools/eval_regress.gd) : regression d'evaluation : rejeu d'un paquet sur un modele mis a jour, differences des scores, seuils d'alerte, journal, rapport.
TOOLs : evalregress_run, evalregress_diff. Commande : /evalregress. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rejeux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de evalpackkit (paquet) par le rejeu, differences par diffkit, seuils par releasecheckkit (principe), journal par decisionlogkit.

## Lot 84 (831-840) : securite v6 — journalisation et preuves — priorite 2

### 831. evlogkit

Contenu : EvLog (ai/core/ev_log.gd) : journal d'evenements securise : evenements horodates en append-only, rotation plafonnee, filtres de lecture, export, rapport.
TOOLs : evlog_add, evlog_read. Commande : /evlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (journaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de logringkit (anneau general) par l'append-only, rotation par logretentionkit, integrite par hashchainkit, lecture par logviewkit.

### 832. hashchainkit

Contenu : HashChain (ai/core/hash_chain.gd) : chaine de hachage : chaque entree liee a la precedente par empreinte, verification d'integrite de la chaine, point de rupture localise, rapport.
TOOLs : hashchain_append, hashchain_verify. Commande : /hashchain. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de crckit (empreinte simple) par la chaine, s'appuie sur cipherkit (principe), scellement par seallogkit, journal par evlogkit.

### 833. tamperguardkit

Contenu : TamperGuard (ai/core/tamper_guard.gd) : garde anti-falsification : empreintes des fichiers sensibles declares, verification periodique a horloge injectable, alerte en cas d'ecart, journal, rapport.
TOOLs : tamperguard_scan, tamperguard_check. Commande : /tamperguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (empreintes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sigcheckkit (signatures) par la surveillance, empreintes par crckit, alertes par outguardkit (principe), journal par evlogkit.

### 834. evidencekit

Contenu : Evidence (ai/core/evidence.gd) : pieces a conviction : captures declarees (etat, extrait, horodatage), scellement par empreinte, consultation, chaine de conservation, rapport.
TOOLs : evidence_seal, evidence_read. Commande : /evidence. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (captures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de provenancekit (provenance) par le scellement, empreintes par crckit, chaine par hashchainkit, consultation par logviewkit.

### 835. seallogkit

Contenu : SealLog (ai/core/seal_log.gd) : journal scelle : periode scellee par empreinte declaree, verification, ouverture tracee, refus d'ecriture sur periode scellee, rapport.
TOOLs : seallog_seal, seallog_unseal. Commande : /seallog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sceaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hashchainkit (chaine) par les periodes, empreintes par crckit, ecriture protegee par writeguard, journal par evlogkit.

### 836. logretentionkit

Contenu : LogRetention (ai/core/log_retention.gd) : retention des journaux : durees declarees par categorie, purge plafonnee a horloge injectable, journal des purges, rapport.
TOOLs : logretention_set, logretention_purge. Commande : /logretention. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (purges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de logringkit (rotation) par les durees, categories par fileclasskit (principe), journal par evlogkit, purge par securewipekit (principe).

### 837. accessmapkit

Contenu : AccessMap (ai/core/access_map.gd) : cartographie des acces : matrice declaree (roles, ressources), detection d'acces non prevu, journal des acces, rapport.
TOOLs : accessmap_define, accessmap_check. Commande : /accessmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (matrices factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de authkit (authentification) par la cartographie, roles par permrolekit (principe), journal par evlogkit, ecarts par govauditkit (principe).

### 838. anonlogkit

Contenu : AnonLog (ai/core/anon_log.gd) : anonymisation de journaux : champs sensibles masques par regles declarees, pseudonymes reversibles par coffre, verification de couverture, rapport.
TOOLs : anonlog_mask, anonlog_reveal. Commande : /anonlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (masques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de logmaskkit (masquage ponctuel) par les regles persistantes, coffre par vaultkit, regles par redactkit (principe), journal par evlogkit.

### 839. incidentkit

Contenu : Incident (ai/core/incident.gd) : gestion d'incidents : declaration, gravite, statut, chronologie horodatee, resolution, lecons, rapport.
TOOLs : incident_declare, incident_track. Commande : /incident. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (incidents factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de errkit (erreurs) par le cycle de vie, chronologie par taskhistorykit, reponse par irplaybookkit, lecons vers lessonsbankkit.

### 840. irplaybookkit

Contenu : IRPlaybook (ai/core/ir_playbook.gd) : playbooks de reponse : procedes declares par type d'incident, etapes ordonnees, execution suivie, resultats, rapport.
TOOLs : irplaybook_load, irplaybook_run. Commande : /irplaybook. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (playbooks factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de incidentkit (cycle) par les procedes, etapes par stagelistkit (principe), suivi par taskhistorykit, lecons vers debriefkit.
## Lot 85 (841-850) : donnees v6 — graphes et relations — priorite 2

### 841. graphstorekit

Contenu : GraphStore (ai/core/graph_store.gd) : stockage de graphe : noeuds et liens persistes, index par type, transactions simples, plafonds, rapport.
TOOLs : graphstore_save, graphstore_load. Commande : /graphstore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de digraphkit (algorithme) par le stockage, ecritures par writeguard, plafonds par memquotakit, index par memindexkit (principe).

### 842. nodelinkkit

Contenu : NodeLink (ai/core/node_link.gd) : edition noeuds-liens : ajout, suppression et modification declarees, undo plafonne, verifications de coherence, rapport.
TOOLs : nodelink_edit, nodelink_undo. Commande : /nodelink. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (editions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphstorekit (stockage) par l'edition, undo par rollbackkit, coherence par schemacheckkit (principe), journal par decisionlogkit.

### 843. edgeweightkit

Contenu : EdgeWeight (ai/core/edge_weight.gd) : ponderation des liens : poids declares, normalisation, seuils, recalcul en cascade plafonne, rapport.
TOOLs : edgeweight_set, edgeweight_norm. Commande : /edgeweight. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (poids factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphstorekit (liens) par les poids, statistiques par statmath, seuils par criteriakit (principe), utilisation par pathfindkit.

### 844. pathfindkit

Contenu : PathFind (ai/core/path_find.gd) : recherche de chemins : plus courts chemins (Dijkstra, A* simple), criteres de poids declares, plafonds de profondeur, rapport.
TOOLs : pathfind_shortest, pathfind_reach. Commande : /pathfind. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de digraphkit (structures) par les chemins, poids de edgeweightkit, files par heapkit, plafonds par contractkit (principe).

### 845. graphquerykit

Contenu : GraphQuery (ai/tools/graph_query.gd) : requetes de graphe : motifs declares (noeuds, liens, profondeur), correspondances, pagination, resultats plafonnes, rapport.
TOOLs : graphquery_run, graphquery_plan. Commande : /graphquery. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (requetes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphstorekit (stockage) par les requetes, motifs par reqbuildkit (principe), pagination par sheetkit (principe), index par memindexkit (principe).

### 846. graphlayoutkit

Contenu : GraphLayout (ai/core/graph_layout.gd) : mise en page de graphe : disposition force simple et deterministe, plafonds d'iterations, export de coordonnees, rapport.
TOOLs : graphlayout_run, graphlayout_export. Commande : /graphlayout. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dispositions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diagramkit (diagrammes) par les graphes, determinisme par rngkit (graine), export par graphexportkit, affichage par uidocs (principe).

### 847. graphrankkit

Contenu : GraphRank (ai/core/graph_rank.gd) : classement de graphe : importance des noeuds (degre, PageRank simple), top N plafonne, historique des classements, rapport.
TOOLs : graphrank_run, graphrank_top. Commande : /graphrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (classements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphstorekit (graphe) par l'importance, iteration par loadlevellingkit (principe), top N par heapkit, historique par taskhistorykit.

### 848. communitykit

Contenu : Community (ai/core/community.gd) : communautes : detection de groupes par densite de liens declares, etiquetage, evolution entre versions, rapport.
TOOLs : community_detect, community_track. Commande : /community. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (groupes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de graphrankkit (noeuds) par les groupes, densite par statmath, evolution par graphdiffkit, etiquettes par memtagkit (principe).

### 849. graphdiffkit

Contenu : GraphDiff (ai/tools/graph_diff.gd) : differences de graphes : comparaison de deux versions (noeuds et liens ajoutes, retires, modifies), rapport.
TOOLs : graphdiff_run, graphdiff_report. Commande : /graphdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comparaisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diffkit (texte) par les graphes, versions par semverkit (principe), stockage par graphstorekit, journal par decisionlogkit.

### 850. graphexportkit

Contenu : GraphExport (ai/tools/graph_export.gd) : export de graphe : formats declares (json, csv, dot), filtrage par type, plafonds de taille, rapport.
TOOLs : graphexport_run, graphexport_preview. Commande : /graphexport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (exports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de exportkit (export general) par les graphes, formats par binserkit (principe), filtres par reqbuildkit (principe), source par graphstorekit.

## Lot 86 (851-860) : interface v6 — accessibilite et confort — priorite 3

### 851. screenreadkit

Contenu : ScreenRead (ai/core/screen_read.gd) : lecture d'ecran : description textuelle declaree de l'interface (panneaux, focus, etats), ordre de lecture, preparation vocale, rapport.
TOOLs : screenread_describe, screenread_order. Commande : /screenread. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (descriptions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11ykit (audits) par la description, panneaux par panelayoutkit, lecture par readaloudkit, cles par i18nkit.

### 852. keynavkit

Contenu : KeyNav (ai/core/key_nav.gd) : navigation clavier : ordre de tabulation declare, focus visible, boucles evitees, raccourcis de deplacement, rapport.
TOOLs : keynav_order, keynav_focus. Commande : /keynav. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11ykit (audits) par la navigation, raccourcis par keybindkit, carte par shortcutmapkit, focus par focuskit.

### 853. shortcutmapkit

Contenu : ShortcutMap (ai/core/shortcut_map.gd) : carte des raccourcis : inventaire declare, conflits detectes, personnalisation plafonnee, export, rapport.
TOOLs : shortcutmap_list, shortcutmap_set. Commande : /shortcutmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de keybindkit (liaisons) par la carte, conflits par difftextkit (principe), export par exportkit, conseils par shortcutcoachkit.

### 854. resteyekit

Contenu : RestEye (ai/core/rest_eye.gd) : repos des yeux : rappels periodiques (regle 20-20-20) a horloge injectable, suspension en pleine concentration, journal des pauses, rapport.
TOOLs : resteye_enable, resteye_log. Commande : /resteye. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (rappels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focusmodekit (concentration) par les pauses, coordination par focuslockkit, journal par evlogkit, cadence par reviewcadencekit (principe).

### 855. motionlesskit

Contenu : Motionless (ai/core/motionless.gd) : mode sans mouvement : reduction des animations declarees, transitions remplacees par des etats, preference persistee, rapport.
TOOLs : motionless_enable, motionless_list. Commande : /motionless. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11ykit (audits) par le mode, courbes par easekit (principe), theme par themekit, preference par sessionkit.

### 856. colblindkit

Contenu : ColBlind (ai/core/col_blind.gd) : daltonisme : palettes adaptees declarees (protanopie, deuteranopie, tritanopie), simulation, verification de contraste, rapport.
TOOLs : colblind_apply, colblind_check. Commande : /colblind. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (palettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de colorkit (couleurs) par l'adaptation, contraste par contrastkit, palettes par paletkit, audits par a11ykit.

### 857. zoomregionkit

Contenu : ZoomRegion (ai/core/zoom_region.gd) : zoom de region : grossissement d'une zone declaree, suivi du focus, raccourcis, plafonds de facteur, rapport.
TOOLs : zoomregion_set, zoomregion_follow. Commande : /zoomregion. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11ykit (audits) par le zoom, focus par focuskit, raccourcis par keybindkit, zones par pinpanelkit (principe).

### 858. readaloudkit

Contenu : ReadAloud (ai/core/read_aloud.gd) : lecture a voix haute : texte lu par synthese locale declaree, file d'attente plafonnee, vitesse, pause et reprise, rapport.
TOOLs : readaloud_say, readaloud_queue. Commande : /readaloud. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de screenreadkit (description) par la voix, audio par audiokit et sfxkit, file par reqqueuekit (principe), textes par textkit.

### 859. dysfontkit

Contenu : DysFont (ai/core/dys_font.gd) : police adaptee dyslexie : police et espacement declares, substitution globale, preference persistee, verification de lisibilite, rapport.
TOOLs : dysfont_apply, dysfont_toggle. Commande : /dysfont. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (substitutions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fontscalekit (taille) par la police, espacement par linewrapkit (principe), preference par sessionkit, audits par a11ykit.

### 860. focuslockkit

Contenu : FocusLock (ai/core/focus_lock.gd) : verrou de focus : mode concentration (notifications suspendues, cible unique declaree), duree plafonnee, sortie tracee, rapport.
TOOLs : focuslock_on, focuslock_off. Commande : /focuslock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sessions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focusmodekit (mode) par le verrou, notifications par alertrulekit (principe), trace par decisionlogkit, pomodoro par pomodorokit.

## Lot 87 (861-870) : tests v7 — longues durees et charges — priorite 3

### 861. soakkit

Contenu : Soak (ai/tools/soak.gd) : test de trempage : charge nominale declaree pendant une longue duree, metriques periodiques (memoire, latence, erreurs), seuils, rapport.
TOOLs : soak_run, soak_report. Commande : /soak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadstepkit (paliers) par la duree, metriques par telemkit, seuils par probekit, version legere par soaklitekit.

### 862. endurancekit

Contenu : Endurance (ai/tools/endurance.gd) : test d'endurance : cycles repetes declares (ouverture, action, fermeture), usure mesuree (memoire, fichiers), plafonds de cycles, rapport.
TOOLs : endurance_run, endurance_wear. Commande : /endurance. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de soakkit (charge fixe) par les cycles, usure par statmath, fichiers par diskcachekit (principe), rapports dans testreportkit.

### 863. ramploadkit

Contenu : RampLoad (ai/tools/ramp_load.gd) : montee en charge : charge croissante par paliers declares, point de rupture, metriques par palier, rapport.
TOOLs : rampload_run, rampload_report. Commande : /rampload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paliers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadstepkit (paliers) par le point de rupture, metriques par telemkit, files par backpressurekit (principe), rapports dans testreportkit.

### 864. spikesimkit

Contenu : SpikeSim (ai/tools/spike_sim.gd) : simulation de pics : charges brusques declarees, reaction (latence, files), retablissement mesure, rapport.
TOOLs : spikesim_run, spikesim_recover. Commande : /spikesim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pics factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ramploadkit (montee) par les pics, files par backpressurekit (principe), retablissement par failoverkit (principe), metriques par telemkit.

### 865. longrunwatchkit

Contenu : LongRunWatch (ai/core/long_run_watch.gd) : surveillance longue duree : sondes periodiques declarees, historique compresse plafonne, alertes par seuils, rapport.
TOOLs : longrunwatch_add, longrunwatch_report. Commande : /longrunwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de probekit (sondes) par la duree, compression par runlenkit, series par timeserieskit, alertes par outguardkit (principe).

### 866. leakchasekit

Contenu : LeakChase (ai/tools/leak_chase.gd) : chasse aux fuites : croissance memoire suspecte detectee, correlation avec les actions declarees, candidates de fuite, rapport.
TOOLs : leakchase_scan, leakchase_correlate. Commande : /leakchase. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (courbes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ramwatchkit (surveillance) par la correlation, tendance par statmath, actions par taskhistorykit, fuites lentes par slowleakkit.

### 867. fatiguestatkit

Contenu : FatigueStat (ai/core/fatigue_stat.gd) : statistiques de fatigue : degradation des performances sur longue duree, tendances par tranche, seuils, rapport.
TOOLs : fatiguestat_feed, fatiguestat_trend. Commande : /fatiguestat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tranches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de statmath (statistiques) par la fatigue, tranches par timeserieskit, seuils par criteriakit (principe), rapports dans kpireportkit.

### 868. uptimekit

Contenu : Uptime (ai/core/uptime.gd) : temps de fonctionnement : sessions, redemarrages, disponibilite declaree, historique plafonne, rapport.
TOOLs : uptime_track, uptime_report. Commande : /uptime. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sessions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de healthkit (sante) par la disponibilite, sessions par sessionkit, historique par taskhistorykit, redemarrages par restartkit.

### 869. slowleakkit

Contenu : SlowLeak (ai/core/slow_leak.gd) : fuites lentes : derive memoire tres lente detectee par regression sur longues series, seuils, candidats, rapport.
TOOLs : slowleak_scan, slowleak_report. Commande : /slowleak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de leakchasekit (fuites rapides) par la lenteur, regression par statmath, series par timeserieskit, memoire par ramwatchkit.

### 870. marathontestkit

Contenu : MarathonTest (ai/tools/marathon_test.gd) : test marathon : scenario complet rejoue en boucle plafonnee, etats compares entre tours, derive detectee, rapport.
TOOLs : marathontest_run, marathontest_diff. Commande : /marathontest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (boucles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de soakkit (charge) par le scenario, comparaison par diffkit, scenarios de fixturekit, derive par fatiguestatkit.
## Lot 88 (871-880) : orchestration locale v5 — energie et durabilite — priorite 3

### 871. batterymodekit

Contenu : BatteryMode (ai/core/battery_mode.gd) : mode sur batterie : detection declaree, reduction automatique (rafraichissements, modeles actifs), preference persistee, rapport.
TOOLs : batterymode_detect, batterymode_apply. Commande : /batterymode. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de powermodekit (profils) par la batterie, mesures par energymeterkit, profils par energysaverkit, preference par sessionkit.

### 872. energymeterkit

Contenu : EnergyMeter (ai/core/energy_meter.gd) : compteur d'energie : consommation estimee par activite declaree, cumuls plafonnes, periodes, rapport.
TOOLs : energymeter_add, energymeter_report. Commande : /energymeter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cumuls factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de telemkit (telemetrie) par l'energie, series par timeserieskit, budget par wattbudgetkit, rapports dans kpireportkit.

### 873. energysaverkit

Contenu : EnergySaver (ai/core/energy_saver.gd) : economiseur : profils declares (eco, equilibre, performance), application, retours d'effet, preference, rapport.
TOOLs : energysaver_set, energysaver_status. Commande : /energysaver. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (profils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de powermodekit (profils) par l'energie, mesures par energymeterkit, reduction par ecoqueuekit, preference par sessionkit.

### 874. thermalbudgetkit

Contenu : ThermalBudget (ai/core/thermal_budget.gd) : budget thermique : plafond de chaleur declare, ralentissement progressif des taches, journal, rapport.
TOOLs : thermalbudget_set, thermalbudget_throttle. Commande : /thermalbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de thermalwatchkit (surveillance) par le budget, ralentissement par cooloffkit, mesures par energymeterkit, journal par evlogkit.

### 875. idleschedkit

Contenu : IdleSched (ai/core/idle_sched.gd) : ordonnancement au repos : taches differees executees quand la machine est inactive, criteres declarees, journal, rapport.
TOOLs : idlesched_queue, idlesched_run. Commande : /idlesched. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de schedkit (ordonnancement) par l'inactivite, files par queueschedkit, creneaux par nightgridkit, journal par evlogkit.

### 876. nightgridkit

Contenu : NightGrid (ai/core/night_grid.gd) : grille de nuit : taches lourdes planifiees la nuit, creneaux declares, reprise apres interruption, journal, rapport.
TOOLs : nightgrid_plan, nightgrid_resume. Commande : /nightgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (creneaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de nightwindowkit (fenetre) par la grille, reprise par resumepointkit (principe), files par queueschedkit, journal par evlogkit.

### 877. wattbudgetkit

Contenu : WattBudget (ai/core/watt_budget.gd) : budget de puissance : plafond de puissance declare, file d'attente des taches gourmandes, respect verifie, rapport.
TOOLs : wattbudget_set, wattbudget_gate. Commande : /wattbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plafonds factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (budget general) par la puissance, files par ecoqueuekit, mesures par energymeterkit, plafonds par runquotakit (principe).

### 878. ecoqueuekit

Contenu : EcoQueue (ai/core/eco_queue.gd) : file eco : regroupement des taches pour reduire les rechauffements, lots declares, ordre optimise, rapport.
TOOLs : ecoqueue_add, ecoqueue_flush. Commande : /ecoqueue. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de queueschedkit (files) par le regroupement, lots par batchkit (principe), refroidissement par cooloffkit, mesures par energymeterkit.

### 879. cooloffkit

Contenu : CoolOff (ai/core/cool_off.gd) : periode de refroidissement : pause automatique apres effort soutenu, reprise par seuil declare, journal, rapport.
TOOLs : cooloff_start, cooloff_resume. Commande : /cooloff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pauses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de thermalbudgetkit (budget) par la pause, seuils par criteriakit (principe), reprise par resumepointkit (principe), journal par evlogkit.

### 880. duraplankit

Contenu : DuraPlan (ai/core/dura_plan.gd) : plan de durabilite : duree de vie des composants estimee, charge repartie dans le temps, recommandations, rapport.
TOOLs : duraplan_set, duraplan_advise. Commande : /duraplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de thermalbudgetkit (chaleur) par l'usure, repartition par loadlevellingkit (principe), mesures par energymeterkit, recommandations vers debtboardkit.

## Lot 89 (881-890) : Godot specifique v5 — runtime et ressources — priorite 3

### 881. scenepoolkit

Contenu : ScenePool (ai/core/scene_pool.gd) : pool de scenes : instances reutilisees par type declare, acquisition, restitution, plafonds, rapport d'usage.
TOOLs : scenepool_acquire, scenepool_release. Commande : /scenepool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pools factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenekit (scenes) par le pool, noeuds par nodepoolkit, plafonds par contractkit (principe), mesures par scenemetricskit.

### 882. nodepoolkit

Contenu : NodePool (ai/core/node_pool.gd) : pool de noeuds : noeuds generiques reutilises, cycle de vie declare, plafonds, rapport d'usage.
TOOLs : nodepool_acquire, nodepool_release. Commande : /nodepool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pools factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenepoolkit (scenes) par les noeuds, cycle de vie par statekit (principe), plafonds par contractkit (principe), audits par nodeauditkit.

### 883. texstreamkit

Contenu : TexStream (ai/core/tex_stream.gd) : streaming de textures : chargement par bandes declarees, priorite, eviction plafonnee, rapport.
TOOLs : texstream_request, texstream_evict. Commande : /texstream. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bandes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de imagekit (images) par le flux, eviction par lrukit (principe), priorites par heapkit, budget par scenebudgetkit (principe).

### 884. audioroutekit

Contenu : AudioRoute (ai/core/audio_route.gd) : routage audio : buses declarees, priorites, coupures propres, journal, rapport.
TOOLs : audioroute_set, audioroute_mute. Commande : /audioroute. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (buses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de audiokit (audio) et sfxkit (effets) par le routage, priorites par heapkit (principe), journal par evlogkit, lecture par readaloudkit.

### 885. inputlagkit

Contenu : InputLag (ai/core/input_lag.gd) : mesure de latence d'entree : delais declares entre saisie et effet, percentiles, historique plafonne, rapport.
TOOLs : inputlag_measure, inputlag_report. Commande : /inputlag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (delais factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputkit (entrees) par la latence, statistiques par statmath, series par timeserieskit, seuils par probekit (principe).

### 886. fpsprobekit

Contenu : FpsProbe (ai/core/fps_probe.gd) : sonde de FPS : mesures periodiques, min, moyenne et maximum, gels detectes, historique plafonne, rapport.
TOOLs : fpsprobe_start, fpsprobe_report. Commande : /fpsprobe. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perf (perf generales) par les FPS, statistiques par statmath, gels par frametimekit, series par timeserieskit.

### 887. frametimekit

Contenu : FrameTime (ai/core/frame_time.gd) : temps de frame : distribution des durees, valeurs aberrantes, correlation avec les scenes declarees, rapport.
TOOLs : frametime_record, frametime_report. Commande : /frametime. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (distributions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fpsprobekit (FPS) par la distribution, statistiques par statmath, scenes par scenekit, budgets par scenebudgetkit (principe).

### 888. drawcallauditkit

Contenu : DrawCallAudit (ai/tools/drawcall_audit.gd) : audit des draw calls : comptage par scene declaree, valeurs aberrantes, recommandations, rapport.
TOOLs : drawcallaudit_run, drawcallaudit_report. Commande : /drawcallaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comptages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perf (perf generales) par les draw calls, scenes par scenekit, recommandations vers debtboardkit, rapports dans testreportkit.

### 889. respreloadkit

Contenu : ResPreload (ai/core/res_preload.gd) : prechargement de ressources : listes declarees par scene, chargement differe, progression, plafonds, rapport.
TOOLs : respreload_queue, respreload_status. Commande : /respreload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de resdepkit (dependances) par le prechargement, files par reqqueuekit (principe), plafonds par contractkit (principe), audits par preloadauditkit.

### 890. unloadwatchkit

Contenu : UnloadWatch (ai/core/unload_watch.gd) : surveillance de dechargement : ressources non liberees detectees, seuils, candidats, rapport.
TOOLs : unloadwatch_scan, unloadwatch_report. Commande : /unloadwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ramwatchkit (memoire) par les ressources, seuils par probekit (principe), candidats vers debtboardkit, fuites par leakchasekit.

## Lot 90 (891-900) : gouvernance — bilan 900 et transmission — priorite 4

### 891. docsynckit

Contenu : DocSync (ai/tools/doc_sync.gd) : synchronisation de documentation : documents vs code declares, ecarts detectes, rappels de mise a jour, rapport.
TOOLs : docsync_scan, docsync_report. Commande : /docsync. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ecarts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docgenkit (generation) par la synchronisation, ecarts par difftextkit, documents par doclint (principe), rapports dans govsreportkit.

### 892. glossrevkit

Contenu : GlossRev (ai/core/gloss_rev.gd) : revision du glossaire : termes nouveaux declares, definitions, harmonisation, historique des revisions, rapport.
TOOLs : glossrev_add, glossrev_review. Commande : /glossrev. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (glossaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glossarykit (glossaire) par la revision, historique par taskhistorykit, harmonisation par standardskit, cles par i18nkit.

### 893. onboardingkit

Contenu : Onboarding (ai/core/onboarding.gd) : parcours d'integration : etapes declarees pour un nouveau contributeur, progression, blocages, rapport.
TOOLs : onboarding_plan, onboarding_track. Commande : /onboarding. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de onboardkit (integration) par le suivi, etapes par stagelistkit (principe), blocages vers blockerkit, supports par transferkit.

### 894. transferkit

Contenu : Transfer (ai/core/transfer.gd) : transfert de connaissances : sessions declarees (sujet, support, audience), supports archives plafonnes, rapport.
TOOLs : transfer_declare, transfer_archive. Commande : /transfer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sessions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de handoverkit (passation) par les sessions, archives par archivelitekit, sujets par lessonsbankkit, audiences par skillmapkit (principe).

### 895. retroskit

Contenu : Retros (ai/core/retros.gd) : retropectives : cadence declaree, points (bien, mieux, actions), suivi des actions, historique plafonne, rapport.
TOOLs : retros_run, retros_track. Commande : /retros. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (retros factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debriefkit (debriefs) par la cadence, actions vers debtboardkit, suivi par reviewcadencekit, lecons vers lessonsbankkit.

### 896. lessonsbankkit

Contenu : LessonsBank (ai/core/lessons_bank.gd) : banque de lecons : lecons declarees (contexte, lecon, portee), recherche, revue periodique, plafonds, rapport.
TOOLs : lessonsbank_add, lessonsbank_search. Commande : /lessonsbank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lecons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mistakekit (erreurs) par les lecons, recherche par ftindexkit (principe), revue par reviewcadencekit, sources de retroskit.

### 897. chartekit

Contenu : Charte (ai/core/charte.gd) : charte du projet : principes declares (qualite, securite, style), consultation, version, conformite declaree, rapport.
TOOLs : charte_show, charte_check. Commande : /charte. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (principes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de principleskit (principes) par la version, conformite par govauditkit (principe), standards par standardskit, verification par releasecheckkit.

### 898. compasskit

Contenu : Compass (ai/core/compass.gd) : boussole strategique : cap declare (objectifs, non-objectifs), revue periodique, ecarts detectes, rapport.
TOOLs : compass_set, compass_review. Commande : /compass. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (caps factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de visionkit (vision) par le cap, revue par reviewcadencekit, ecarts par plandriftkit (principe), objectifs par goalrefkit.

### 899. panoramakit

Contenu : Panorama (ai/tools/panorama.gd) : panorama des 900 : bilan complet des 900 monolithes (lots 81 a 90 inclus) : inventaire declare (presence, tests, TOOLs, commandes, standards), couverture par lot, dettes restantes, rapport unique.
TOOLs : panorama_run, panorama_report. Commande : /panorama. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de recapkit (800) et bilankit (700) par le bilan 900, dettes vers debtboardkit, indicateurs dans kpireportkit, transmission par docufondkit.

### 900. docufondkit

Contenu : DocuFond (ai/core/docu_fond.gd) : document de fond : synthese de reference du projet Mandelkrafter (architecture, conventions, historique v6 a v9, volets 1 a 9), sections declarees, export, rapport.
TOOLs : docufond_build, docufond_export. Commande : /docufond. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de docgenkit (generation) par la synthese, sources de panoramakit et legacykit, export par exportkit, historique par whatsnewkit.