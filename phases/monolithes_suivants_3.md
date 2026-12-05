# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 3 (201 a 300)

Suite des roadmaps volet 1 (monolithes 1 a 100, lots 1 a 10) et volet 2 (monolithes 101 a 200, lots 11 a 20). Ces 100 monolithes suivants (201 a 300, lots 21 a 30) sont a construire UNIQUEMENT apres la completetion totale des volets 1 et 2, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 200 noms des volets 1 et 2 (verification mecanique faite contre les quatre listes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 et 2 (memsentrykit, roadmapkit, doneloopkit, lessonskit, agentjournalkit, cronkit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 21 (201-210) : materiel, demarrage et arret — priorite 1 (prolongement)

### 201. thermalwatchkit

Contenu : ThermalWatch (ai/core/thermal_watch.gd) : surveillance thermique de la machine (CPU, GTX 960) via pont PowerShell lecture seule : temperatures, seuils d'alerte, degradation des taches de fond au-dela, rapport, valeurs injectees en argument pour les tests.
TOOLs : thermal_status, thermal_set. Commande : /thermal. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (valeurs injectees, sans sonde reelle), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions futures : integration memorchkit et backgroundthrottlekit, profil thermique par saison.

### 202. powermodekit

Contenu : PowerMode (ai/core/power_mode.gd) : modes d'energie du projet (performance, equilibre, eco) : application coordonnee des plafonds (tours, workers, frequence des sondes, prechauffage), persistance du mode, transitions annoncees dans l'ui.
TOOLs : powermode_set, powermode_status. Commande : /powermode. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : mode auto pilote par thermalwatchkit et ramguardkit, profil par heure.

### 203. ramforecastkit

Contenu : RamForecast (ai/core/ram_forecast.gd) : prediction de RAM libre a court terme : regression lineaire simple sur l'anneau de memsentrykit, horizon plafonne (5 a 60 s), intervalle d'incertitude, alerte de franchissement prevu de seuil, horloge injectable.
TOOLs : ramforecast_now, ramforecast_set. Commande : /forecast. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memorchkit (decisions anticipees), precision mesuree contre le reel.

### 204. coldstartkit

Contenu : ColdStart (ai/core/cold_start.gd) : optimisation du demarrage : mesure du temps d'initialisation par autoload et sous-systeme, rapport ordonne des lenteurs, recommandations (defer, alleger), comparaison entre sessions, plafonds.
TOOLs : coldstart_report, coldstart_compare. Commande : /coldstart. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lazyinitkit, objectif de temps de demarrage declare.

### 205. lazyinitkit

Contenu : LazyInit (ai/core/lazy_init.gd) : initialisation paresseuse des sous-systemes : registre des services a chargement differe, chargement a la premiere demande, garde anti-double-init, statistiques de declenchement, plafonds.
TOOLs : lazyinit_register, lazyinit_stats. Commande : /lazyinit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : application aux modules non critiques, integration coldstartkit.

### 206. shutseqkit

Contenu : ShutSeq (ai/core/shut_seq.gd) : sequence d'arret ordonnee : registre des sous-systemes avec ordre et delai maximal d'arret, arret en cascade, arret force au-dela du delai, rapport d'arret, integration closereportkit.
TOOLs : shutseq_run, shutseq_status. Commande : /shutseq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : branchement sur NOTIFICATION_WM_CLOSE_REQUEST, arret d'urgence lowmemkit.

### 207. singleinstkit

Contenu : SingleInst (ai/core/single_inst.gd) : instance unique du projet : fichier de verrou avec pid, detection d'une instance deja lancee, prise de controle propre (message a la premiere instance), liberation garantie a la fermeture.
TOOLs : singleinst_check. Commande : /singleinst. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (verrou factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ipcfilekit (dialogue entre instances), verrou par profil.

### 208. portpickkit

Contenu : PortPick (ai/core/port_pick.gd) : choix et verification des ports du projet (pont 8765, ENet 8080, Ollama 11434, llama.cpp 8079) : detection d'occupation, repli declare, registre des ports utilises, rapport, jamais de conflit silencieux.
TOOLs : portpick_scan, portpick_set. Commande : /ports. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etat des ports injecte), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration orchestration-locale (ports documentes), bridgehealthkit.

### 209. envcheckkit

Contenu : EnvCheck (ai/tools/env_check.gd) : verification de l'environnement au demarrage : presence et version de Godot 4.7, PowerShell, Ollama actif, ports attendus, GPU detecte, espace disque, rapport GO/NO-GO motive, lecture seule.
TOOLs : envcheck_run. Commande : /envcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resultats injectes), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diagpackkit (collecte automatique), correction guidee par errdictkit.

### 210. bootreportkit

Contenu : BootReport (ai/tools/boot_report.gd) : rapport de demarrage : ordre reel des autoloads, erreurs de demarrage, temps par etape, etat des sous-systemes a la fin du boot, ecriture atomique, complement de coldstartkit (mesure) par le bilan complet.
TOOLs : bootreport_write, bootreport_read. Commande : /bootreport. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration logforaikit (section demarrage), envoi dans diagpackkit.

## Lot 22 (211-220) : autonomie v3 — competence et gouvernance locale — priorite 2 (prolongement)

### 211. goalstackkit

Contenu : GoalStack (ai/core/goal_stack.gd) : pile d'objectifs imbriques : objectifs et sous-objectifs, contexte de reprise, abandon propre d'une branche, coherence avec roadmapkit (les feuilles deviennent des etapes), plafonds.
TOOLs : goalstack_push, goalstack_pop, goalstack_show. Commande : /goals. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit et autopilotkit, objectifs long terme persistants.

### 212. curiositykit

Contenu : Curiosity (ai/core/curiosity.gd) : exploration dirigee : detection d'opportunites d'amelioration non demandees (code mort, tests manquants, docs absentes, incoherences), file d'initiatives plafonnee et priorisee, soumises a validation humaine.
TOOLs : curiosity_scan, curiosity_list. Commande : /curiosity. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit (validation), integration lessonskit (initiatives deja refusees non reproposees).

### 213. skilltreekit

Contenu : SkillTree (ai/core/skill_tree.gd) : competences acquises du projet : catalogue de competences (taches que le projet sait faire seul), preuves par competence (missions reussies), niveaux, prerequis, mise a jour apres chaque mission.
TOOLs : skilltree_show, skilltree_prove. Commande : /skills. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentjournalkit (preuves), modelpickkit (competence -> modele).

### 214. calibkit

Contenu : Calib (ai/core/calib.gd) : calibration de confiance : auto-evaluation de confiance par reponse de l'agent, comparaison au resultat reel (verdict, tests), courbe de calibration par tranche, recommandation de re-verification pour les tranches sur-confiantes.
TOOLs : calib_record, calib_report. Commande : /calib. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration verifychainkit (verification forcee), integration doneloopkit.

### 215. agentruleskit

Contenu : AgentRules (ai/core/agent_rules.gd) : regles permanentes des agents (equivalent local d'un fichier de regles) : regles declarees par l'utilisateur, prioritees, injectees au debut de chaque mission, versionnees, plafond de taille d'injection.
TOOLs : agentrules_add, agentrules_list, agentrules_remove. Commande : /rules. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration promptkit et turnpackkit (injection stable), regles par type de mission.

### 216. reviewkit

Contenu : Review (ai/tools/review.gd) : revue de code assistee locale : checklist de revue declaree, application a un fichier ou un lot, constats classes (bloquant, conseil, mineur), verdict, journal, jamais de modification directe.
TOOLs : review_run, review_checklist. Commande : /review. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration convlintkit et analysekit, revue obligatoire avant selfpatchkit.

### 217. riskmapkit

Contenu : RiskMap (ai/tools/risk_map.gd) : cartographie des risques : score de fragilite par module (erreurs recentes via errclasskit, tests instables via flakykit, taille, dependances via staticdepkit), top des modules a surveiller, rapport.
TOOLs : riskmap_show, riskmap_refresh. Commande : /riskmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration mutantkit (cibles de mutation prioritaires), priorisation des revues reviewkit.

### 218. debttrackerkit

Contenu : DebtTracker (ai/tools/debt_tracker.gd) : dette technique declaree : entrees (module, description, cout estime, severite), suivi dans le temps, remboursements enregistres, rapport par lot, plafonds.
TOOLs : debttracker_add, debttracker_report. Commande : /debt. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit (remboursements comme etapes), retrokit.

### 219. healthscorekit

Contenu : HealthScore (ai/tools/health_score.gd) : score de sante global du projet : agregation ponderee (tests verts, couverture, dette, risques, memoire, performance), score 0-100 par domaine, historique, rapport, ponderations configurables.
TOOLs : healthscore_run, healthscore_set. Commande : /healthscore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration statusbarkit (indicateur permanent), finalcheckkit.

### 220. maintkit

Contenu : Maint (ai/core/maint.gd) : maintenance periodique : taches planifiees (reindexations, purges, verifications d'integrite, rotation des journaux), execution via cronkit, journal des executions, plafonds, jamais pendant une mission active.
TOOLs : maint_list, maint_run. Commande : /maint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cronkit et cleanroomkit, fenetre de maintenance declaree.

## Lot 23 (221-230) : IA v3 — strategie de reponse et reseau maitrise — priorite 3 (prolongement)

### 221. fewshotkit

Contenu : FewShot (ai/tools/few_shot.gd) : banque d'exemples : paires entree/sortie reussies par type de tache, selection des k exemples les plus pertinents (embedflatkit), injection plafonnee, deduplication, mise a jour apres succes.
TOOLs : fewshot_add, fewshot_pick. Commande : /fewshot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lessonskit et ctxselectkit, exemples par role de thinkmodeskit.

### 222. verifierkit

Contenu : Verifier (ai/core/verifier.gd) : verificateur independant : pour chaque livrable de l'agent, un second passage dedie verifie (format, criteres, incoherences) avec un prompt different, verdict INDEPENDANT, rapport des ecarts, plafond de cout.
TOOLs : verifier_check. Commande : /verifier. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (client injecte), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration multimodelkit et doneloopkit, verificateur par petit modele local.

### 223. selfconsistkit

Contenu : SelfConsist (ai/core/self_consist.gd) : auto-coherence : N echantillons plafonnes (2-4) de la meme question, vote majoritaire par similarite, rapport de divergence, declenchement reserve aux questions critiques, budget global.
TOOLs : selfconsist_run. Commande : /selfconsist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (clients injectes), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration multimodelkit et embedflatkit (similarite), declenchement par calibkit.

### 224. debatekit

Contenu : Debate (ai/core/debate.gd) : debat structure : deux roles (defenseur, critique) echangent un nombre plafonne de tours sur une decision, arbitrage final par regles ou troisieme role, transcription, verdict motive.
TOOLs : debate_run. Commande : /debate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (clients injectes), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration thinkmodeskit (roles), quorumkit (decisions sensibles).

### 225. promptdistillkit

Contenu : PromptDistill (ai/tools/prompt_distill.gd) : distillation de prompts : reduction d'un prompt long en version courte equivalente (regles de suppression : redondances, politesses, exemples multiples), verification de conservation des consignes cles, gains mesures.
TOOLs : promptdistill_run. Commande : /distill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (purement lexical, sans reseau), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tokencountkit (gains en tokens), evalsuitekit (equivalence verifiee).

### 226. turncachekit

Contenu : TurnCache (ai/core/turn_cache.gd) : cache de reponses par empreinte de prompt : reponse conservee pour un prompt identique (meme contexte, meme modele, meme parametres), invalidation par changement de contexte, plafond d'entrees, statistiques de hits.
TOOLs : turncache_stats, turncache_clear. Commande : /turncache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (empreintes deterministes), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration turnpackkit (empreinte), garde anti-cache pour les taches non deterministes.

### 227. netthrottlekit

Contenu : NetThrottle (ai/net/net_throttle.gd) : limitation de bande passante des appels IA : debit maximal par fournisseur, file d'attente plafonnee, priorites (mission avant fond), statistiques, aucune attente active.
TOOLs : netthrottle_set, netthrottle_stats. Commande : /netthrottle. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (debit factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration iobudgetkit (meme modele pour le reseau), providerpoolkit.

### 228. proxylocalkit

Contenu : ProxyLocal (ai/net/proxy_local.gd) : proxy local journalise des appels IA : point d'entree unique, journal borne par appel (endpoint, taille, duree, code), masquage des cles, rejeu hors ligne d'un appel pour test, plafonds.
TOOLs : proxylocal_log, proxylocal_replay. Commande : /proxy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transport factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration routerkit et providerpoolkit, base pour netmockkit.

### 229. netmockkit

Contenu : NetMock (ai/tools/net_mock.gd) : serveur HTTP factice pour les tests headless : scenarios declares (reponse ok, 429 avec Retry-After, timeout, troncature), ports locaux, determinisme, plafonds, jamais en production.
TOOLs : netmock_start, netmock_scenario. Commande : /netmock. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ratelimitkit et failoverswitchkit (tests de bascule), scenarios partages entre modules.

### 230. safetygatekit

Contenu : SafetyGate (ai/core/safety_gate.gd) : filtre de securite des reponses : detection de secrets accidentels (cles, chemins personnels), d'instructions dangereuses retranscrites, de contenu hors perimetre, masquage ou blocage, journal, plafonds.
TOOLs : safetygate_check. Commande : /safety. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration envfilekit et cryptkit (masquage), branchement dans le moteur avant affichage.

## Lot 24 (231-240) : texte v2 et i18n avance — priorite 5

### 231. langdetectkit

Contenu : LangDetect (ai/tools/lang_detect.gd) : detection de langue fr/en : scores par listes de mots frequents et n-grammes, confiance, langue mixte detectee, plafonds, deterministe, sans reseau.
TOOLs : langdetect_detect. Commande : /langdetect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus fr/en de test), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration i18nkit (routage des reponses), promptlintkit (langue melangee).

### 232. stemmerkit

Contenu : Stemmer (ai/tools/stemmer.gd) : racinisation legere fr/en : regles de suffixes declarees, table de exceptions, forme canonique, plafonds, deterministe, pour l'indexation et la recherche.
TOOLs : stemmer_stem. Commande : /stem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas fr/en), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ftindexkit et helpsearchkit, wordfreqkit.

### 233. glossarykit

Contenu : Glossary (ai/tools/glossary.gd) : glossaire fr/en du projet : termes techniques, traductions officielles (TOOLs, verdicts, panneaux), detection des traductions divergentes dans i18nkit, export, plafonds.
TOOLs : glossary_add, glossary_check. Commande : /glossary. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration i18nkit et locexportkit, coherence des prompts bilingues.

### 234. pluralkit

Contenu : Plural (ai/tools/plural.gd) : pluriels et formats : regles fr/en (pluriel simple, accord), selection de forme par quantite, interpolation sure des valeurs, complement d'i18nkit.
TOOLs : plural_form. Commande : /plural. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration i18nkit (cles de pluriel), numfmtkit.

### 235. numparsekit

Contenu : NumParse (ai/tools/num_parse.gd) : analyse de nombres localises : formats fr (espace des milliers, virgule decimale) et en, pourcentages, unites simples, valeurs invalides explicites, complement de numfmtkit (qui formate, celui-ci analyse).
TOOLs : numparse_parse. Commande : /numparse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration csvdiffkit et tabulatekit, lecture des rapports utilisateur.

### 236. dateparsekit

Contenu : DateParse (ai/tools/date_parse.gd) : analyse de dates en langue naturelle fr/en : formats numeriques, « demain », « dans 3 jours », « la semaine derniere », horloge injectable, sorties ISO, plafonds.
TOOLs : dateparse_parse. Commande : /dateparse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cronkit (expression de planification), alarmit et schedkit.

### 237. textnormkit

Contenu : TextNorm (ai/tools/text_norm.gd) : normalisation de texte : espaces multiples, guillemets typographiques -> ascii, tirets, fins de ligne, pliage unicode complementaire de translitkit, modes conservateurs, plafonds.
TOOLs : textnorm_run. Commande : /textnorm. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration textkit, pretraitement avant indexation (ftindexkit).

### 238. textwrapkit

Contenu : TextWrap (ai/tools/text_wrap.gd) : retour a la ligne intelligent : largeur cible, coupure aux espaces, mots insecables plafonnes, listes et blocs de code respectes, complement de bbcodekit.
TOOLs : textwrap_wrap. Commande : /textwrap. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tabulatekit et rapports ascii, log_for_ai.

### 239. readgradekit

Contenu : ReadGrade (ai/tools/read_grade.gd) : lisibilite : longueur des phrases, mots rares ou longs, proportion de voix passive detectable, score adapte fr/en, suggestions plafonnees, deterministe.
TOOLs : readgrade_score. Commande : /readgrade. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (corpus de test), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration docgenkit et handbookkit, documentation plus lisible.

### 240. abbrevkit

Contenu : Abbrev (ai/tools/abbrev.gd) : abbreviations et acronymes : base fr/en du projet (TOOLs, modules, termes), expansion et contraction, detection des ambiguites, plafonds.
TOOLs : abbrev_expand. Commande : /abbrev. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration glossarykit et helpsearchkit, saisie abregee dans cmdkit.

## Lot 25 (241-250) : indexation et recherche avancees — priorite 5

### 241. ftindexkit

Contenu : FtIndex (ai/tools/ft_index.gd) : index plein texte generalise du projet : index inverse (terme -> fichiers/positions), tokenisation ascii, stemmerkit optionnel, mise a jour par empreinte, persistance plafonnee, complement de helpsearchkit (qui couvre l'aide seulement).
TOOLs : ftindex_build, ftindex_search. Commande : /ftindex. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration semsearch (lexical + semantique), invalidation via watchdirkit.

### 242. queryparsekit

Contenu : QueryParse (ai/tools/query_parse.gd) : parse de requetes : mots, phrases entre guillemets, exclusions (-mot), champs (fichier:, type:), erreurs de syntaxe explicites, AST plafonne.
TOOLs : queryparse_parse. Commande : /queryparse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ftindexkit et semsearch, barre de recherche de l'ui.

### 243. rankfusekit

Contenu : RankFuse (ai/tools/rank_fuse.gd) : fusion de classements : reciprocal rank fusion simple entre resultats lexicaux (ftindexkit) et semantiques (ragindexkit), ponderations configurees, plafonds, determinisme.
TOOLs : rankfuse_merge. Commande : /rankfuse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration semsearch (recherche hybride), evalsuitekit (qualite de recherche mesuree).

### 244. aliasindexkit

Contenu : AliasIndex (ai/tools/alias_index.gd) : alias et synonymes pour la recherche : paires declarees (terme -> alias), expansion de requete plafonnee, base fr/en, complement de stemmerkit.
TOOLs : aliasindex_add, aliasindex_expand. Commande : /alias. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ftindexkit et glossarykit, apprentissage des alias utilises.

### 245. facetkit

Contenu : Facet (ai/tools/facet.gd) : facettes sur les resultats : comptage par type, dossier, date, module, tri, plafonds, utile pour naviguer les rapports et l'index.
TOOLs : facet_count. Commande : /facet. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ui (filtres de recherche), usagestatkit.

### 246. snippetextractkit

Contenu : SnippetExtract (ai/tools/snippet_extract.gd) : extraction d'extraits pertinents : fenetre autour de la correspondance, bornes de fonctions (gdsapikit), surlignage logique par positions, plafonds.
TOOLs : snippetextract_get. Commande : /snipx. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ftindexkit et ctxselectkit, affichage des resultats de recherche.

### 247. savedsearchkit

Contenu : SavedSearch (ai/tools/saved_search.gd) : recherches sauvegardees : nom, requete, filtres, re-execution, partage dans les rapports, plafonds, persistance.
TOOLs : savedsearch_save, savedsearch_run. Commande : /savedsearch. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration queryparsekit et ui, recherches de diagnostic predefinies.

### 248. docgraphkit

Contenu : DocGraph (ai/tools/doc_graph.gd) : graphe de references entre documents : mentions de fichiers dans la doc et les commentaires, liens, orphelins, rapport, complement de staticdepkit (code) par les documents.
TOOLs : docgraph_build. Commande : /docgraph. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration flatgraphkit, docsbuildkit (liens croises).

### 249. indexstatkit

Contenu : IndexStat (ai/tools/index_stat.gd) : statistiques des index : taille, fraicheur (derniere mise a jour), taux de reussite des recherches, index a reindexer, rapport plafonne.
TOOLs : indexstat_report. Commande : /indexstat. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (index factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration maintkit (reindexation planifiee), indexstat dans statusbarkit.

### 250. typocorrectkit

Contenu : TypoCorrect (ai/tools/typo_correct.gd) : correction de requetes : distance levee bornee contre le vocabulaire de l'index, suggestion « vouliez-vous dire », plafonds, deterministe.
TOOLs : typocorrect_suggest. Commande : /typo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ftindexkit et spellcheckkit, recherche tolerante aux fautes.

## Lot 26 (251-260) : creation d'assets v2 — priorite 5

### 251. imgbatchkit

Contenu : ImgBatch (ai/tools/img_batch.gd) : traitement par lots d'images : redimensionnement, conversion de format, renommage declare, chaines d'operations, plafonds, rapport par image, complement d'imggenkit.
TOOLs : imgbatch_run. Commande : /imgbatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (images factices en memoire), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration iconexportkit (chaines d'icones), iobudgetkit (debit).

### 252. atlaspackkit

Contenu : AtlasPack (ai/tools/atlas_pack.gd) : atlas de sprites : packing simple (tri par taille, lignes), marge configurable, fichier de coordonnees JSON, plafonds, rapport d'occupation.
TOOLs : atlaspack_build. Commande : /atlas. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (packing pur sur tailles), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imgbatchkit, import Godot (atlas documente).

### 253. spritegridkit

Contenu : SpriteGrid (ai/tools/sprite_grid.gd) : decoupe de grille de sprites : taille de case, marges, detection de cases vides, export des coordonnees, plafonds.
TOOLs : spritegrid_cut. Commande : /spritegrid. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration atlaspackkit, complement de sheetkit.

### 254. paletteextractkit

Contenu : PaletteExtract (ai/tools/palette_extract.gd) : extraction de palette depuis une image : quantification simple, k couleurs dominantes plafonne, export compatible colorkit et palettegenkit, deterministe.
TOOLs : paletteextract_run. Commande : /paletteextract. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (pixels factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imgquantkit, themekit (themes depuis une image).

### 255. ditherkit

Contenu : Dither (ai/tools/dither.gd) : tramage ordonne (Bayer 2x2/4x4) et seuillage : reduction de couleurs avec palette imposee, niveaux plafonnes, deterministe, complement d'imggenkit.
TOOLs : dither_apply. Commande : /dither. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (matrices factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imgquantkit, style retro declare.

### 256. noise2kit

Contenu : Noise2D (ai/tools/noise_2d.gd) : bruits 2D en pur GDScript : value noise et perlin simplifie, fBm plafonne, graine, sortie PackedFloat32Array, deterministe, complement des trames d'imggenkit.
TOOLs : noise2_gen. Commande : /noise2. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (determinisme et bornes), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imggenkit (textures procedurales), sdf2dkit.

### 257. sdf2dkit

Contenu : Sdf2D (ai/tools/sdf_2d.gd) : formes SDF 2D : cercle, rectangle, union, soustraction, rendu en PackedByteArray (niveaux de gris), plafonds de taille, deterministe.
TOOLs : sdf2d_render. Commande : /sdf2d. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (distances exactes sur cas simples), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration imggenkit et iconexportkit, masques pour imgbatchkit.

### 258. wavgenkit

Contenu : WavGen (ai/tools/wav_gen.gd) : generation de sons simples : sinus, bruit, enveloppes ADSR simples, export WAV (entete + PCM), plafonds de duree et de frequence, deterministe.
TOOLs : wavgen_render. Commande : /wavgen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echantillons factices, entete validee), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration sfxkit et audiokit, sons d'interface generes localement.

### 259. tileautokit

Contenu : TileAuto (ai/tools/tile_auto.gd) : autotiling : regles de voisinage simples (4 et 8 voisins), selection de tuile par masque, tables declarees, plafonds, deterministe.
TOOLs : tileauto_pick. Commande : /tileauto. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (masques de voisinage), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gridkit, scenegenkit (terrains simples).

### 260. imgquantkit

Contenu : ImgQuant (ai/tools/img_quant.gd) : quantification de couleurs : median cut simplifie plafonne, palette imposee ou extraite, distances RGB, deterministe, complement de ditherkit.
TOOLs : imgquant_run. Commande : /imgquant. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (images factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration texturememkit (allegement), paletteextractkit.

## Lot 27 (261-270) : editeur v2 — confort de travail code — priorite 5

### 261. tabkit

Contenu : Tab (ai/ui/tab_tool.gd) : onglets de fichiers dans l'ui : ouverture, fermeture, ordre, onglets epingles, historique de navigation, persistance de la session, plafonds.
TOOLs : tab_open, tab_list. Commande : /tabs. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etat d'onglets factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration editorcmdkit et workspacekit, restauration au demarrage.

### 262. workspacekit

Contenu : Workspace (ai/ui/workspace.gd) : espace de travail nomme : ensemble de fichiers ouverts, panneaux visibles, disposition, sauvegarde/restauration par nom, plafonds, complement de panelayoutkit.
TOOLs : workspace_save, workspace_load. Commande : /workspace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etat factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tabkit et zenmodekit, workspace par mission.

### 263. minimapkit

Contenu : MiniMap (ai/ui/minimap.gd) : minimap de fichier : rendu ascii simplifie (densite de lignes, fonctions, marqueurs d'erreurs), navigation ciblee, plafonds, complement de l'editeur Godot.
TOOLs : minimap_render. Commande : /minimap. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (fichier factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gdsapikit (symboles), panneau dedie.

### 264. splitviewkit

Contenu : SplitView (ai/ui/split_view.gd) : vues partagees : comparaison de deux fichiers cote a cote (diffkit), synchronisation de defilement simple, disposition persistante, plafonds.
TOOLs : splitview_open. Commande : /split. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etat factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diffkit et panelayoutkit, revue reviewkit cote a cote.

### 265. inlinehintkit

Contenu : InlineHint (ai/ui/inline_hint.gd) : indices inline : types inferes, valeurs de constantes, compteurs de references (staticdepkit), affichage plafonne, jamais de modification de fichier.
TOOLs : inlinehint_show. Commande : /hints. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (analyse factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gdsapikit et staticdepkit, activation par panneau.

### 266. codelenskit

Contenu : CodeLens (ai/ui/code_lens.gd) : actions contextuelles au-dessus des fonctions : executer le test associe (testmapkit), references (staticdepkit), TODO count, affichage plafonne.
TOOLs : codelens_show. Commande : /codelens. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (contexte factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testmapkit et editorplugin, actions cliquables.

### 267. codefoldkit

Contenu : CodeFold (ai/ui/code_fold.gd) : regions pliables : detection des blocs (fonctions, classes, regions declarees), etat de pliage persistant par fichier, plafonds.
TOOLs : codefold_regions. Commande : /fold. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (blocs factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration editorplugin, pliage par defaut declare.

### 268. bracketnavkit

Contenu : BracketNav (ai/ui/bracket_nav.gd) : navigation d'appariement : blocs apparies, selection du bloc englobant, saut au debut/fin, detection des desequilibres, plafonds.
TOOLs : bracketnav_goto. Commande : /bracket. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cas equilibres et desequilibres), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration analysekit, aide au ciblage des patches.

### 269. whitespacekit

Contenu : Whitespace (ai/tools/whitespace.gd) : espaces et tabulations : rapport par fichier (melanges, fins de ligne, espaces en fin), conversion tabs<->espaces avec garde de contenu, jamais automatique sans validation.
TOOLs : whitespace_report, whitespace_fix. Commande : /whitespace. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit (validation), convlintkit (regle projet : tabs).

### 270. encodfixkit

Contenu : EncodFix (ai/tools/encodfix.gd) : detection et reparation d'encodage : BOM, CRLF/LF, double-encodage detectable, caracteres non ascii, rapport par fichier, correction validee par l'utilisateur, jamais d'ecriture sans confirmation.
TOOLs : encodfix_scan, encodfix_fix. Commande : /encodfix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (octets factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration utf8kit et humanloopkit, garde ascii pur automatisee.

## Lot 28 (271-280) : orchestration locale v2 — processus et planification — priorite 5

### 271. cronkit

Contenu : Cron (ai/core/cron.gd) : planificateur local : expressions simples (intervalles, heures fixes, jours), taches declarees, execution plafonnee, horloge injectable, persistance, jamais d'attente active.
TOOLs : cron_add, cron_list, cron_remove. Commande : /cron. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration maintkit et backuprotakit, taches de fond plafonnees par powermodekit.

### 272. triggerkit

Contenu : Trigger (ai/core/trigger.gd) : regles evenement -> action : declencheurs declares (fichier modifie, test echoue, seuil memoire), actions autorisees liste, anti-reboucle, journal, plafonds.
TOOLs : trigger_add, trigger_list. Commande : /trigger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration missionkit (AgentEventBus) et guardrailkit (actions autorisees).

### 273. pipelinekit

Contenu : Pipeline (ai/core/pipeline.gd) : pipelines de taches declaratifs : etapes ordonnees, conditions, continuation sur echec declaree, journal par etape, plafonds, complement de schedkit (file) par les chaines declaratives.
TOOLs : pipeline_run, pipeline_status. Commande : /pipeline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration releasekit (release comme pipeline), cronkit (pipelines planifies).

### 274. toastkit

Contenu : Toast (ai/ui/toast.gd) : notifications locales : messages courts classes (info, succes, avertissement, erreur), file plafonnee, duree parametrable, actions optionnelles, jamais bloquant.
TOOLs : toast_show, toast_list. Commande : /toast. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (file factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration healthkit (source d'evenements), humanloopkit (notifications de demandes).

### 275. jobledgerkit

Contenu : JobLedger (ai/tools/job_ledger.gd) : historique des jobs du pont PowerShell : chaque job (commande, duree, code de sortie, taille de sortie), statistiques, relance d'un job, plafonds, persistance.
TOOLs : jobledger_list, jobledger_rerun. Commande : /jobs. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jobs factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration orchestrator et telemkit, correlation avec errclasskit.

### 276. proclimitkit

Contenu : ProcLimit (ai/core/proc_limit.gd) : limitation des processus externes : nombre maximal concurrent, file d'attente priorisee, timeout par processus, arret propre, statistiques, complement de orchestrator.
TOOLs : proclimit_set, proclimit_status. Commande : /proclimit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (processus factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentramkit (budget global), guardrailkit (processus autorises).

### 277. stdoutparsekit

Contenu : StdoutParse (ai/tools/stdout_parse.gd) : parse robuste des sorties de processus : encodages possibles, melange stdout/stderr, lignes tres longues, codes de sortie, extraction structuree (JSON embarque), plafonds.
TOOLs : stdoutparse_run. Commande : /stdoutparse. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (sorties factices corrompues), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration jobledgerkit et errclasskit, fiabilite du pont renforcee.

### 278. bridgehealthkit

Contenu : BridgeHealth (ai/net/bridge_health.gd) : sante du pont Godot-PowerShell : heartbeat plafonne, latence, pertes detectees, reprise apres coupure, rapport, jamais d'attente active.
TOOLs : bridgehealth_status. Commande : /bridgehealth. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (transport factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration orchestration-locale (ports 8765) et portpickkit, alertes via toastkit.

### 279. ipcfilekit

Contenu : IpcFile (ai/core/ipc_file.gd) : IPC par fichiers : echanges structures plafonnes entre processus (messages horodates, accus de reception), atomicite, purge des messages expires, complement de singleinstkit.
TOOLs : ipcfile_send, ipcfile_poll. Commande : /ipc. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (boites factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration iobudgetkit, dialogue editeur <-> agents headless.

### 280. resumetaskkit

Contenu : ResumeTask (ai/core/resume_task.gd) : reprise de tache longue : etat persistant par etapes (checkpoint apres chaque etape atomique), reprise au point d'arret, verification de coherence avant reprise, plafonds.
TOOLs : resumetask_save, resumetask_resume. Commande : /resume. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration sessionkit et shutseqkit, pipelines longs de pipelinekit.

## Lot 29 (281-290) : tests v3 et fiabilite — priorite 5

### 281. goldfilekit

Contenu : GoldFile (ai/tools/gold_file.gd) : tests golden files : sorties de reference horodatees (fichiers attendus), comparaison par empreinte, mise a jour maitrisee de la reference (validation explicite), plafonds.
TOOLs : goldfile_check, goldfile_accept. Commande : /goldfile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testkit et diffselfkit, reference des rendus ascii (tabulatekit).

### 282. uidiffkit

Contenu : UiDiff (ai/tools/ui_diff.gd) : regression visuelle logique : empreintes de structure d'ui (panneaux, textes cles, ordre) au lieu de pixels, comparaison entre versions, rapport des differences, plafonds.
TOOLs : uidiff_capture, uidiff_compare. Commande : /uidiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (structures factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration uisnapshotkit, garde contre les regressions d'interface.

### 283. protocoverkit

Contenu : ProtoCover (ai/tools/proto_cover.gd) : couverture du protocole : pour chaque TOOL declare, verification du dispatch, de la ligne protocolkit, de uidocs, de la commande, des cles i18n ; rapport des TOOLs incomplets, plafonds.
TOOLs : protocover_run. Commande : /protocover. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (protocole factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration toolcallkit et doccovkit, critere de completetion automatise par lot.

### 284. testmapkit

Contenu : TestMap (ai/tools/test_map.gd) : mapping fichiers -> tests : quel test couvre quel fichier (convention de nommage + declarations), tests a relancer apres modification, rapport de couverture par fichier, plafonds.
TOOLs : testmap_for, testmap_refresh. Commande : /testmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mapping factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration codelenskit et selftestkit, relance ciblee apres selfpatchkit.

### 285. testbudgetkit

Contenu : TestBudget (ai/tools/test_budget.gd) : budget de temps du banc de tests : duree par test, tests lents identifies, budget global declare, mode rapide (sous-ensemble prioritaire), rapport.
TOOLs : testbudget_report, testbudget_set. Commande : /testbudget. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (durees injectees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testkit et frameprofkit, objectif de duree du banc.

### 286. assertlibkit

Contenu : AssertLib (ai/tools/assert_lib.gd) : bibliotheque d'assertions riches pour le harnais : egalite avec diff, plages, types, messages exploitables, comptage, complement du harnais standard.
TOOLs : assertlib_check. Commande : /assert. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : adoption progressive dans les tests des nouveaux monolithes, integration fixturekit.

### 287. fixturekit

Contenu : Fixture (ai/tools/fixture.gd) : fabrique de fixtures deterministes : projets factices, arbres de fichiers, JSON, images factices, graine declaree, nettoyage garanti, plafonds.
TOOLs : fixture_make, fixture_clean. Commande : /fixture. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage par les tests des lots 21-30, integration randkit.

### 288. mockgenkit

Contenu : MockGen (ai/tools/mock_gen.gd) : generation de mocks : a partir d'une interface declaree (methodes, signatures), mock deterministe avec reponses scriptees, verification des appels, plafonds.
TOOLs : mockgen_make. Commande : /mockgen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (interfaces factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration netmockkit (mocks HTTP), fixturekit.

### 289. contractkit

Contenu : Contract (ai/core/contract.gd) : tests de contrat entre modules : preconditions/postconditions declarees par interface, verification aux points d'appel en mode test, rapport des ruptures de contrat, plafonds.
TOOLs : contract_define, contract_check. Commande : /contract. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (contrats factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration argvalidkit et selftestkit, contrats des TOOLs du protocole.

### 290. regresscasekit

Contenu : RegressCase (ai/tools/regress_case.gd) : cas de regression : chaque bug corrige devient un cas enregistre (entree, resultat attendu, reference au correctif), execution par lot, rapport, jamais de cas perdu.
TOOLs : regresscase_add, regresscase_run. Commande : /regress. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration quickfixkit et errdictkit, banque de cas alimentee par les missions.

## Lot 30 (291-300) : gouvernance et cloture finale — priorite 5

### 291. adrkit

Contenu : Adr (ai/tools/adr.gd) : registre des decisions d'architecture : entrees numero, date, contexte, decision, alternatives ecartees, consequences, recherche, plafonds, complement de handbookkit.
TOOLs : adr_add, adr_list. Commande : /adr. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit (decisions liees aux lots), docsbuildkit.

### 292. growthkit

Contenu : Growth (ai/tools/growth.gd) : croissance du projet : fichiers, lignes, modules, tests par version, deltas entre releases, courbes ascii, plafonds, persistance.
TOOLs : growth_report. Commande : /growth. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (inventaires injectes), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration versionstampkit et sparkkit, rapport dans whatsnewkit.

### 293. archmapkit

Contenu : ArchMap (ai/tools/arch_map.gd) : carte d'architecture generee : modules par couche (ai/core, ai/net, ai/tools, ai/ui), dependances principales (staticdepkit), diagramme ascii/mermaid plafonne, rapport.
TOOLs : archmap_render. Commande : /archmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphe factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration staticdepkit et docgraphkit, carte dans handbookkit.

### 294. retrokit

Contenu : Retro (ai/core/retro.gd) : retrospective de version : ce qui a bien fonctionne, ce qui a echoue, actions proposees, vote simple, suivi des actions, alimente lessonskit, plafonds.
TOOLs : retro_run, retro_actions. Commande : /retro. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration agentjournalkit et milestonekit, retro a chaque release.

### 295. milestonekit

Contenu : Milestone (ai/core/milestone.gd) : jalons : definition, criteres executables, date cible, verdict, historique des jalons, complement de roadmapkit (etapes) par les jalons de plus haut niveau.
TOOLs : milestone_add, milestone_check. Commande : /milestone. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration doneloopkit et finalcheckkit, jalons des volets de roadmap.

### 296. prioritizekit

Contenu : Prioritize (ai/tools/prioritize.gd) : arbitrage des priorites : candidats (features, corrections), scores impact/effort declares, tri, matrice ascii, recommandation, jamais de decision automatique.
TOOLs : prioritize_rank. Commande : /prioritize. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration curiositykit (candidats) et humanloopkit (decision humaine).

### 297. deprecationkit

Contenu : Deprecation (ai/tools/deprecation.gd) : deprecation controlee : marquage des modules ou TOOLs a retirer, periode de grace, rapport d'usage (usagestatkit) avant retrait, retrait valide par l'utilisateur, journal.
TOOLs : deprecation_mark, deprecation_report. Commande : /deprecate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration usagestatkit et humanloopkit, nettoyage entre les volets.

### 298. rollupkit

Contenu : Rollup (ai/tools/rollup.gd) : consolidation des roadmaps : etat reel par monolithe des volets 1 a 3 (fichiers presents, marqueurs de version, tests), verdict par lot, rapport global, base de finalcheckkit.
TOOLs : rollup_run. Commande : /rollup. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration versionlockkit et selfcheckkit, rollup apres chaque lot.

### 299. qualitygatekit

Contenu : QualityGate (ai/core/quality_gate.gd) : portes de qualite : ensembles de criteres bloquants par phase (avant patch, avant release, avant lot suivant), verdict GO/NO-GO reutilisable, journal des passages, plafonds.
TOOLs : qualitygate_define, qualitygate_check. Commande : /gate. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration doneloopkit et releasekit, portes obligatoires du rituel.

### 300. postmortemkit

Contenu : Postmortem (ai/tools/postmortem.gd) : post-mortem d'incident : chronologie, impact, cause racine, actions correctives et preventives, format ascii, recherche, complement de crashdumpkit (capture) par l'analyse, plafonds.
TOOLs : postmortem_new, postmortem_list. Commande : /postmortem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration closereportkit et errdictkit, post-mortem obligatoire pour tout plantage non explique.

## Ordre d'assemblage recommande

Precondition : completetion totale des volets 1 et 2 (monolithes 1 a 200). Ensuite : lot 21 (materiel, demarrage, arret) d'abord, puis lot 22 (autonomie v3), puis lot 23 (IA v3), puis lots 24-25 (texte et recherche), puis lot 26 (assets v2), puis lot 27 (editeur v2), puis lot 28 (orchestration locale v2), puis lot 29 (tests v3), puis lot 30 (gouvernance et cloture). A chaque lot : livrer les 10 monolithes testes, brancher, valider F5 + /tests chez Jules, mettre a jour le savoir, puis passer au lot suivant. La completetion totale du volet 3 est atteinte quand les 100 monolithes satisfont la definition de completetion (9 criteres du volet 1) et que le banc global /tests passe sans regression. Apres le volet 3, rollupkit (298) consolide l'etat reel des 300 monolithes, qualitygatekit (299) verrouille les portes de qualite, et finalcheckkit (volet 2, 199) reste la porte de sortie finale : il evalue le projet face aux priorites 1 a 5 et liste ce qui reste avant de declarer Mandelkraft finalise.