# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 6 (501 a 600)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400) et volet 5 (401 a 500). Ces 100 monolithes suivants (501 a 600, lots 51 a 60) sont a construire UNIQUEMENT apres la completetion totale des volets 1 a 5, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 500 noms des volets 1 a 5 (verification mecanique faite contre les listes completes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 5 (slabkit, lrukit, footprintkit, memreportkit, snapshotkit, goalstackkit, stratkit, fewshotkit, verifierkit, safetygatekit, permrolekit, writewallkit, logmaskkit, lzminikit, jsondiffkit, walminikit, themekit, keybindkit, fixturekit, goldfilekit, protocoverkit, cronkit, pipelinekit, batchkit, schedkit, archeokit, postmortemkit, statscenterkit, epiloguekit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 51 (501-510) : memoire v6 — hierarchie et fraicheur — priorite 1 (prolongement)

### 501. tiermemkit

Contenu : TierMem (ai/core/tier_mem.gd) : hierarchie memoire a trois niveaux (chaud, tiede, froid) : promotion a la demande, relegation automatique par inactivite, comptabilite par niveau, plafonds.
TOOLs : tiermem_status, tiermem_set. Commande : /tiermem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (niveaux factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : integration slabkit et lrukit, relegation pilotee par idlefreekit, niveaux par domaine de footprintkit.

### 502. freshrankkit

Contenu : FreshRank (ai/core/fresh_rank.gd) : fraicheur des souvenirs : score de recence decroissant (demi-vie parametrable), reclassement des entrees de memoire, purge des entrees perimees, rapport.
TOOLs : freshrank_scan, freshrank_set. Commande : /freshrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horodatages injectes), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : integration memkit et historykit, score combine avec trustscorekit, purge executee par idlefreekit.

### 503. evictkit

Contenu : Evict (ai/core/evict.gd) : politiques d'eviction declarables (LRU, LFU, taille, priorite) appliquees aux stores internes, simulation avant application, journal des evictions, plafonds.
TOOLs : evict_policy, evict_run. Commande : /evict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (stores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lrukit (politiques multiples), quotas par memquotakit, journal relu par logviewkit.

### 504. memauditkit

Contenu : MemAudit (ai/core/mem_audit.gd) : audit memoire periodique : inventaire des stores vivants, tailles, taux d'occupation, entrees orphelines, rapport horodate, comparaison entre audits.
TOOLs : memaudit_run, memaudit_diff. Commande : /memaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memreportkit et memregresskit, orphelins alimentes par leakhuntkit.

### 505. pinmemkit

Contenu : PinMem (ai/core/pin_mem.gd) : epingle memoire : declaration d'entrees non evictables (contexte permanent, bilans), liste plafonnee, verification que les politiques d'eviction les respectent, rapport.
TOOLs : pinmem_add, pinmem_list. Commande : /pinmem. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec evictkit et contextreusekit, epingles alimentees par l'onglet memoire.

### 506. memquotakit

Contenu : MemQuota (ai/core/mem_quota.gd) : quotas memoire par domaine (agent, ui, tests, index) : budgets declares, depassement refuse ou degrade, rapport de consommation par domaine.
TOOLs : memquota_set, memquota_status. Commande : /memquota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de allocquotakit (allocation) par les quotas metier, cibles de footprintkit, alertes vers peakguardkit.

### 507. warmupkit

Contenu : WarmUp (ai/core/warmup.gd) : prechauffage memoire : chargement anticipe des donnees chaudes au demarrage (index, preferences, dernieres sessions), ordre de chauffe declare, plafond de temps par etape.
TOOLs : warmup_run, warmup_plan. Commande : /warmup. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec coldstartkit et rehydrakit, plan par priorite de ftindexkit.

### 508. deltamemkit

Contenu : DeltaMem (ai/core/delta_mem.gd) : deltas d'etat en memoire : au lieu de copier un etat complet, stocker l'ecart par rapport a une base, reconstruction plafonnee, validation de coherence, rapport.
TOOLs : deltamem_pack, deltamem_unpack. Commande : /deltamem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de delta_ser.gd (soclekit) pour les etats vivants, chainage avec snapshotkit.

### 509. rehydrakit

Contenu : Rehydra (ai/core/rehydra.gd) : rehydratation au demarrage : reconstruction des stores depuis le disque en etapes verifiees, reprise sur fichier corrompu (sauvegarde .bak), rapport d'etapes, plafonds.
TOOLs : rehydra_run, rehydra_status. Commande : /rehydra. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec warmupkit et restoretestkit, sauvegardes pilotees par walminikit.

### 510. memmapkit

Contenu : MemMap (ai/core/mem_map.gd) : cartographie memoire : arbre des stores et caches par domaine avec tailles et compteurs, export texte du plan, comparaison de deux cartes, plafonds.
TOOLs : memmap_export, memmap_diff. Commande : /memmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memauditkit (inventaire) par la carte, diff alimente par jsondiffkit.

## Lot 52 (511-520) : autonomie v6 — planification longue — priorite 2 (prolongement)

### 511. roadmapperkit

Contenu : RoadMapper (ai/core/road_mapper.gd) : plan projet multi-etapes : objectif decoupe en etapes ordonnees avec criteres de sortie, suivi d'avancement, replanification declaree, rapport.
TOOLs : roadmap_create, roadmap_status. Commande : /roadmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goalstackkit (pile) par le plan, jalons suivis par waypointkit.

### 512. waypointkit

Contenu : Waypoint (ai/core/waypoint.gd) : jalons : points de controle declares avec criteres mesurables, franchissement horodate, alerte de jalon en retard, historique plafonne.
TOOLs : waypoint_add, waypoint_check. Commande : /waypoint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (jalons factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : jalons poses par roadmapperkit et missionkit, retards alimentes par healthscorekit.

### 513. depsortkit

Contenu : DepSort (ai/core/dep_sort.gd) : tri des taches par dependances : graphe declare, ordre d'execution valide (cycles refuses), niveaux de parallellisme possibles, rapport.
TOOLs : depsort_run, depsort_check. Commande : /depsort. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : applique aux taches de taskgraphkit, base de tri de digraphkit reusee, parallellisme par runquotakit.

### 514. timeslicekit

Contenu : TimeSlice (ai/core/time_slice.gd) : tranches de travail : decoupage d'une tache longue en tranches plafonnees avec point de reprise entre tranches, budget par tranche, rapport d'avancement.
TOOLs : timeslice_plan, timeslice_status. Commande : /timeslice. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec timeboxkit et resumepointkit, budgets par budgetkit.

### 515. estimkit

Contenu : Estim (ai/core/estim.gd) : estimation d'effort : estimation declaree par tache (plages optimiste/pessimiste), comparaison estime vs reel, facteurs de correction appris, rapport.
TOOLs : estim_add, estim_report. Commande : /estim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : reel mesure par effortlogkit, corrections par learningkit, rapports dans kpireportkit.

### 516. planbkit

Contenu : PlanB (ai/core/plan_b.gd) : plans de secours : pour chaque etape sensible, un plan alternatif declare avec declencheurs mesurables, bascule journalisee, retour au plan principal possible.
TOOLs : planb_declare, planb_switch. Commande : /planb. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : declencheurs par stallwatchkit, bascules alimentant failureatlaskit, complement de degradelibkit.

### 517. blockerkit

Contenu : Blocker (ai/core/blocker.gd) : blocages declares : tache bloquee avec cause, responsable de deblocage, delai d'attente plafonne, escalade automatique, rapport des blocages ouverts.
TOOLs : blocker_declare, blocker_list. Commande : /blocker. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (blocages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : escalade par escalationkit, deblocages par humanloopkit, vue dans planboardkit.

### 518. handoverkit

Contenu : Handover (ai/tools/handover.gd) : passation : dossier de reprise entre deux agents ou deux sessions (etat, decisions, restes a faire, pieges rencontres), format declare, verification de completude.
TOOLs : handover_write, handover_read. Commande : /handover. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dossiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : completude verifiee par contractkit, dossiers archives par sessionkit, complement de agentetiquettekit.

### 519. wipguardkit

Contenu : WipGuard (ai/core/wip_guard.gd) : limite de travail en cours : nombre maximal de taches simultanees par agent et par domaine, nouvelle tache refusee ou mise en file au-dela, rapport.
TOOLs : wipguard_set, wipguard_status. Commande : /wip. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de runquotakit (quotas d'execution) par la limite logique, vue dans agenttaskboardkit.

### 520. scopekit

Contenu : Scope (ai/core/scope.gd) : ajustement de perimetre : declaration de ce qui est dans et hors perimetre d'un objectif, detection de debordement (tache hors perimetre), journal des ajustements.
TOOLs : scope_set, scope_check. Commande : /scope. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (perimetres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : debordements alimentant blindspotkit et assumptionkit, perimetre affiche dans missionkit.

## Lot 53 (521-530) : IA v6 — qualite des reponses locales — priorite 3 (prolongement)

### 521. answercheckkit

Contenu : AnswerCheck (ai/tools/answer_check.gd) : verification de reponse : contrat de format declare (champs attendus, plages), coherence interne (contradictions simples), verdict ok/ko avec motifs.
TOOLs : answercheck_run, answercheck_set. Commande : /answercheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reponses factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de verifierkit (preuve) par le format, contrats partages avec structuredoutkit.

### 522. quotegroundkit

Contenu : QuoteGround (ai/tools/quote_ground.gd) : ancrage aux sources locales : chaque affirmation cle doit citer une source du projet (fichier, ligne), verification d'existence des citations, rapport de couverture.
TOOLs : quoteground_check, quoteground_report. Commande : /quotes. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (citations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources indexees par ftindexkit et semsearch, couverture dans kpireportkit.

### 523. inventguardkit

Contenu : InventGuard (ai/tools/invent_guard.gd) : detection d'inventions : references citees inexistantes (fichiers, symboles, commandes), noms proches suggerees (distance de Levenshtein bornee), rapport.
TOOLs : inventguard_scan. Commande : /inventguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOL + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : distance de levkit, symboles via gdscript_symbol_map, complement de safetygatekit.

### 524. stylefixkit

Contenu : StyleFix (ai/tools/style_fix.gd) : harmonisation du style : regles declarables (longueur de phrase, vocabulaire banni, accents), corrections suggerees jamais appliquees sans validation, rapport.
TOOLs : stylefix_check, stylefix_rules. Commande : /stylefix. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec spellkit et uicopykit, regles par langue (i18nkit).

### 525. lengthfitkit

Contenu : LengthFit (ai/tools/length_fit.gd) : ajustement de longueur : budgets de taille declares par contexte (reponse, resume, titre), mesure, condensation ou extension plafonnee, rapport.
TOOLs : lengthfit_fit, lengthfit_set. Commande : /lengthfit. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : budgets par contexte de promptkit, condensation par summarizkit si present.

### 526. retrydiverskit

Contenu : RetryDivers (ai/core/retry_divers.gd) : diversification des relances : a chaque relance, variation declaree (temperature, graine, formulation) pour eviter de retomber sur la meme reponse, journal des essais.
TOOLs : retrydivers_next, retrydivers_log. Commande : /retrydivers. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (relances factices, graine injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec temperaturekit et stopseqkit, politiques par breakerkit.

### 527. taskmodelkit

Contenu : TaskModel (ai/core/task_model.gd) : choix du modele par tache : table de routage declaree (type de tache -> modele local), repli en cas d'indisponibilite, journal des choix, complement de modelbenchkit (mesure) par la decision.
TOOLs : taskmodel_route, taskmodel_set. Commande : /taskmodel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tables factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : mesures fournies par modelbenchkit, recettes de modelrecipekit, repli par airotator.

### 528. promptverskit

Contenu : PromptVers (ai/tools/prompt_vers.gd) : versions de prompts : historique versionne des prompts systeme et outils, comparaison de deux versions, retour arriere, plafond d'historique.
TOOLs : promptvers_save, promptvers_diff. Commande : /promptvers. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (versions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : diff texte par difftextkit, gains mesures par promptevolvekit et feedbackweightkit.

### 529. exemplarkit

Contenu : Exemplar (ai/core/exemplar.gd) : banque d'exemples : selection des meilleurs exemples (few-shot) par tache selon similarite et succes passe, plafond d'exemples injectes, rapport.
TOOLs : exemplar_pick, exemplar_add. Commande : /exemplar. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (banques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : similarite par knnkit ou embedcachekit, succes par successpatternkit, complement de fewshotkit.

### 530. semcachekit

Contenu : SemCache (ai/core/sem_cache.gd) : cache semantique de reponses : reutilisation d'une reponse precedente quand la question est semantiquement proche (seuil declare), invalidation plafonnee, rapport de gains.
TOOLs : semcache_get, semcache_set. Commande : /semcache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (caches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de turncachekit (exact) et embedcachekit (vecteurs), eviction par evictkit.

## Lot 54 (531-540) : securite v4 — cloisonnement — priorite 3 (prolongement)

### 531. confinekit

Contenu : Confine (ai/core/confine.gd) : cloisonnement par domaine : chaque domaine (agent, ui, tests) declare ses acces autorises (chemins, commandes), verification avant action, violation journalisee.
TOOLs : confine_set, confine_check. Commande : /confine. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (domaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de permrolekit (roles) par le cloisonnement, murs de writewallkit et netwallkit reusees.

### 532. redactkit

Contenu : Redact (ai/tools/redact.gd) : expurgation des sorties : motifs sensibles declares (cles, chemins personnels, noms de machine), remplacement avant affichage ou export, rapport des expurgations.
TOOLs : redact_apply, redact_rules. Commande : /redact. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sorties factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de logmaskkit (journaux) par toutes les sorties, regles partagees avec privacykit.

### 533. allowlistkit

Contenu : AllowList (ai/core/allowlist.gd) : listes blanches centralisees : commandes, chemins et modeles autorises declares en un seul endroit, consultation par les autres gardes, versionnage des listes.
TOOLs : allowlist_get, allowlist_set. Commande : /allowlist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : consommee par confinekit et inputsanikit, versionnage par versionstampkit.

### 534. denylistkit

Contenu : DenyList (ai/core/denylist.gd) : listes noires centralisees : motifs interdits (commandes destructrices, chemins systeme, sites), verification rapide, journal des refus, plafonds.
TOOLs : denylist_get, denylist_check. Commande : /denylist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de allowlistkit, refuse par procwallkit et netwallkit, refus visibles dans le journal.

### 535. audittrailkit

Contenu : AuditTrail (ai/core/audit_trail.gd) : piste d'audit : journal append-only des actions sensibles (qui, quoi, quand, resultat), hachage de chainage des entrees, export plafonne, jamais de reecriture.
TOOLs : audittrail_tail, audittrail_export. Commande : /audit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : hachage par crckit ou via binpack, export relu par logviewkit, evenements de forensickit.

### 536. consentkit

Contenu : Consent (ai/core/consent.gd) : consentement : actions sensibles declarees exigeant une validation humaine explicite (liste fermee), memoire des consentements horodate, retrait possible.
TOOLs : consent_ask, consent_list. Commande : /consent. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (actions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de humanloopkit (boucle generale) par les actions sensibles, memoire liee a audittrailkit.

### 537. quarantkit

Contenu : Quarant (ai/tools/quarant.gd) : quarantaine : fichiers suspects deplaces dans un dossier clos (jamais supprimes), motif de mise en quarantaine horodate, sortie sur validation humaine, plafonds.
TOOLs : quarant_put, quarant_list. Commande : /quarant. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alimentee par caseconflictkit et sylinkguardkit, sortie par consentkit, rapport dans forensickit.

### 538. rotakeykit

Contenu : RotaKey (ai/core/rota_key.gd) : rotation des secrets locaux : cles et jetons stockes avec date de rotation conseillee, alerte d'anciennete, procedure de rotation declaree, journal.
TOOLs : rotakey_status, rotakey_rotate. Commande : /rotakey. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : stockage par vaultkit, chiffrement par cryptkit, alertes dans healthkit.

### 539. leakscankit

Contenu : LeakScan (ai/tools/leak_scan.gd) : balayage des sorties : recherche de motifs sensibles dans les exports, journaux et messages avant diffusion, verdict par fichier, rapport des fuites evitees.
TOOLs : leakscan_run. Commande : /leakscan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : motifs partages avec redactkit et logmaskkit, integre au flux de exportkit et buildkit.

### 540. safebootkit

Contenu : SafeBoot (ai/core/safe_boot.gd) : demarrage securise : verification d'integrite des fichiers critiques au lancement (tailles, hachages declares), mode degrade si anomalie, rapport de boot.
TOOLs : safeboot_check, safeboot_report. Commande : /safeboot. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (manifestes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de envcheckkit (environnement) par l'integrite, hachages via binpack, anomalies vers debug.

## Lot 55 (541-550) : donnees v4 — formats et flux — priorite 4 (prolongement)

### 541. ndjsonkit

Contenu : Ndjson (ai/tools/ndjson.gd) : JSON Lines : lecture et ecriture de fichiers JSONL ligne a ligne (une valeur par ligne), tolerance aux lignes invalides (signalees, sautees), plafonds.
TOOLs : ndjson_read, ndjson_write. Commande : /ndjson. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jsonkit (un document) par les flux, consommation par csvflowkit et dataportkit.

### 542. csvflowkit

Contenu : CsvFlow (ai/tools/csv_flow.gd) : CSV en flux : lecture par lignes avec separateur et echappement configurables, ecriture incrementale, lignes invalides signalees, plafonds.
TOOLs : csvflow_read, csvflow_write. Commande : /csvflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tablekit et sheetkit, flux consommes par colstorekit, separateurs par locale (i18nkit).

### 543. colstorekit

Contenu : ColStore (ai/tools/col_store.gd) : stockage colonne simple : colonnes stockees separement pour compresse et balayer vite, encodage par dictionnaire declare, plafonds, export.
TOOLs : colstore_build, colstore_query. Commande : /colstore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (colonnes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : encodage par dictencodkit si cree, compression par lzminikit, complement de tablekit.

### 544. schemacheckkit

Contenu : SchemaCheck (ai/tools/schema_check.gd) : schemas declares : structure attendue des donnees (champs, types, plages) decrite en JSON, validation de documents, erreurs positionnees, rapport.
TOOLs : schemacheck_run, schemacheck_declare. Commande : /schema. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (schemas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de validator et analysekit, schemas des stores du projet, contrats de contractkit.

### 545. datamigrkit

Contenu : DataMigr (ai/tools/data_migr.gd) : migrations de stores : changements de format declares (v1 -> v2) avec etapes verifiables, essai a blanc sur copie, annulation possible, journal.
TOOLs : datamigr_plan, datamigr_run. Commande : /datamigr. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (migrations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de upgradepathkit (chemins de versions), sauvegardes par walminikit, verification par schemacheckkit.

### 546. flatfilekit

Contenu : FlatFile (ai/tools/flat_file.gd) : fichiers plats a delimitre choisi : lecture et ecriture de tableaux en texte brut (delimitre, guillemet, fin de ligne configurables), plafonds.
TOOLs : flatfile_read, flatfile_write. Commande : /flatfile. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de csvflowkit (delimitres non standards), export depuis tablekit.

### 547. binindexkit

Contenu : BinIndex (ai/tools/bin_index.gd) : index binaire compact : index fixe (offsets, compteurs) pour balayage rapide de gros fichiers, construction incrementale, plafonds, verification d'integrite.
TOOLs : binindex_build, binindex_seek. Commande : /binindex. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (index factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de binpack (paquets) par l'index, integrite via crckit, consommation par streamloadkit.

### 548. deltalogkit

Contenu : DeltaLog (ai/tools/delta_log.gd) : journal de deltas : au lieu de reecrire un store, journaliser les deltas appliques, reconstruction periodique (compaction declaree), verification, plafonds.
TOOLs : deltalog_append, deltalog_compact. Commande : /deltalog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (journaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de walminikit (journal d'ecriture) par les deltas, compaction par idlefreekit.

### 549. dataportkit

Contenu : DataPort (ai/tools/data_port.gd) : import/export neutre : conversion entre formats internes et formats d'echange (JSON, JSONL, CSV), profil de conversion declare, plafonds, rapport.
TOOLs : dataport_export, dataport_import. Commande : /dataport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : s'appuie sur ndjsonkit, csvflowkit et jsonkit, exports verifies par schemacheckkit.

### 550. rowdiffkit

Contenu : RowDiff (ai/tools/row_diff.gd) : diff de tableaux : comparaison ligne a ligne et colonne par colonne de deux jeux de donnees, ajouts/suppressions/modifications listees, rapport plafonne.
TOOLs : rowdiff_run, rowdiff_report. Commande : /rowdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jsondiffkit (JSON) et diffkit (texte), entrees de dataportkit.

## Lot 56 (551-560) : interface v4 — confort de lecture — priorite 4 (prolongement)

### 551. readmodekit

Contenu : ReadMode (ai/ui/read_mode.gd) : mode lecture : largeur de colonne et interlignage ajustables par panneau, activation par commande ou raccourci, preferences persistees.
TOOLs : readmode_set, readmode_toggle. Commande : /readmode. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (parametres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : preferences par themekit et sessionkit, complement de uiflowkit.

### 552. fontscalekit

Contenu : FontScale (ai/ui/font_scale.gd) : echelle de police par panneau : taille relative declaree (0.5 a 2.0), raccourcis d'augmentation et de reduction, persistance par panneau.
TOOLs : fontscale_set, fontscale_step. Commande : /fontscale. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (echelles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cooperation avec themekit, accessibilite liee a a11ykit et a11yauditkit.

### 553. contrastkit

Contenu : Contrast (ai/ui/contrast.gd) : modes de contraste : themes a contraste eleve declares (couleurs verifiees), activation rapide, verification automatique des ratios, plafonds.
TOOLs : contrast_set, contrast_check. Commande : /contrast. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (couleurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : ratios verifies par colorscalekit, themes par themekit, audit par a11yauditkit.

### 554. linewrapkit

Contenu : LineWrap (ai/ui/line_wrap.gd) : retour a la ligne intelligent : coupure a la colonne declaree, respect des mots, prefixes de continuation, activation par panneau.
TOOLs : linewrap_set, linewrap_preview. Commande : /linewrap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de wordcountkit (mesure) par la mise en page, largeur par readmodekit.

### 555. glancekit

Contenu : Glance (ai/ui/glance.gd) : carte minimale : apercu compacte d'un fichier (densite de lignes, repères de fonctions), navigation par clic, rafraichissement plafonne.
TOOLs : glance_show, glance_jump. Commande : /glance. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : symboles par gdscript_symbol_map, complement de editorplugin et codelenskit.

### 556. breadcrumbkit

Contenu : Breadcrumb (ai/ui/breadcrumb.gd) : fil d'ariane : chemin courant affiche (projet, dossier, fichier, symbole), mise a jour a la navigation, clic sur un maillon pour remonter.
TOOLs : breadcrumb_show, breadcrumb_jump. Commande : /breadcrumb. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de workspacekit et tabkit, navigation liee a fastnavkit.

### 557. fastnavkit

Contenu : FastNav (ai/ui/fast_nav.gd) : navigation rapide : saut par prefixe (fichier, symbole, commande recents), liste filtree plafonnee, raccourcis memorises, historique.
TOOLs : fastnav_search, fastnav_jump. Commande : /fastnav. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (index factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : index de ftindexkit, filtrage flou par levkit, raccourcis par keybindkit.

### 558. pinpanelkit

Contenu : PinPanel (ai/ui/pin_panel.gd) : epingle de panneaux : dispositions sauvegardees (panneaux ouverts, tailles, positions), rappel par nom, plafond de dispositions, export.
TOOLs : pinpanel_save, pinpanel_load. Commande : /pinpanel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dispositions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de panelayoutkit (calcul) par les dispositions nommees, persistance par sessionkit.

### 559. focusmodekit

Contenu : FocusMode (ai/ui/focus_mode.gd) : mode concentration : un seul panneau visible a la fois, bascule rapide, retour a la disposition precedente, etat journalise.
TOOLs : focusmode_toggle, focusmode_status. Commande : /focusmode. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focuskit (gestion du temps) par la mise en page, cooperation avec pinpanelkit.

### 560. pastestackkit

Contenu : PasteStack (ai/ui/paste_stack.gd) : historique presse-papiers interne : pile plafonnee des copies de session, rappel des N dernieres, effacement declare, persistance optionnelle.
TOOLs : pastestack_push, pastestack_pick. Commande : /pastestack. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (piles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de snippetkit (perenne) par l'ephemere, plafonds par memquotakit.

## Lot 57 (561-570) : tests v5 — realisme des jeux d'essai — priorite 5 (prolongement)

### 561. fixturegenkit

Contenu : FixtureGen (ai/tools/fixture_gen.gd) : generateur de jeux d'essai : fichiers et structures factices parametrables (tailles, motifs, encodages), deterministe par graine, plafonds.
TOOLs : fixturegen_make, fixturegen_clean. Commande : /fixturegen. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sorties factices, graine injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de fixturekit (jeux statiques) par la generation, graines par testseedkit.

### 562. fuzzlitekit

Contenu : FuzzLite (ai/tools/fuzz_lite.gd) : fuzzing leger : entrees aleatoires bornees (longueurs, caracteres, structures) injectees aux modules declares, plantages captures, rapport, plafond d'essais.
TOOLs : fuzzlite_run, fuzzlite_report. Commande : /fuzz. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees factices, graine injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de redteamkit (scenarios) par l'aleatoire, graines par testseedkit, resultats dans regresscasekit.

### 563. mainpathkit

Contenu : MainPath (ai/tools/main_path.gd) : chemin nominal documente : pour chaque module, la sequence d'usage normale declaree et testee de bout en bout, verification que le chemin principal reste vert.
TOOLs : mainpath_run, mainpath_declare. Commande : /mainpath. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de goldfilekit (sorties attendues) par les sequences, couverture par protocoverkit.

### 564. edgecasekit

Contenu : EdgeCase (ai/tools/edge_case.gd) : cas limites systematiques : pour chaque type de donnee declare (chaine, nombre, tableau), la batterie standard (vide, un, max, max+1, unicode, nul) generee et jouee.
TOOLs : edgecase_run, edgecase_report. Commande : /edgecase. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (batteries factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de exceptionkit (cas declares) par la batterie standard, resultats dans testreportkit.

### 565. loadstepkit

Contenu : LoadStep (ai/tools/load_step.gd) : montee en charge par paliers : charge croissante declaree (nombre d'objets, frequence) avec mesure par palier, seuil de degradation, rapport.
TOOLs : loadstep_run, loadstep_report. Commande : /loadstep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de perfmark et modelbenchkit, seuils par healthscorekit, plafonds par runquotakit.

### 566. soaklitekit

Contenu : SoakLite (ai/tools/soak_lite.gd) : endurance courte : repetition plafonnee d'un scénario declare pendant une duree bornee, detection de derive (memoire, temps), rapport par tranche.
TOOLs : soaklite_run. Commande : /soak. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOL + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : derive mesuree par memregresskit et perfmark, complement de canarykit et smoketestkit.

### 567. testseedkit

Contenu : TestSeed (ai/tools/test_seed.gd) : graines deterministes : graine declaree par test, reproduction exacte d'un tirage aleatoire, journal des graines des echecs, plafonds.
TOOLs : testseed_set, testseed_replay. Commande : /testseed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tirages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : consommee par fuzzlitekit et fixturegenkit, echecs lies a flakycatchkit.

### 568. mockclockkit

Contenu : MockClock (ai/tools/mock_clock.gd) : horloge factice standard : horloge injectable avancee a la demande (pas declares), utile a tous les modules a horloge injectable, verification des attentes.
TOOLs : mockclock_set, mockclock_advance. Commande : /mockclock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (avances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : consommee par schedkit, cronkit, backoffkit et soaklitekit, jamais d'attente active.

### 569. covermapkit

Contenu : CoverMap (ai/tools/cover_map.gd) : carte de couverture : tableau module -> tests -> dernier resultat, zones non couvertes visibles, mise a jour a chaque campagne, export plafonne.
TOOLs : covermap_build, covermap_show. Commande : /covermap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de protocoverkit (protocole) par la vue d'ensemble, donnees de testreportkit, export dans kpireportkit.

### 570. flakycatchkit

Contenu : FlakyCatch (ai/tools/flaky_catch.gd) : detection d'instabilite : repetition declaree d'un test (N fois, graines variees), comparaison des resultats, score de stabilite, rapport.
TOOLs : flakycatch_run, flakycatch_report. Commande : /flaky. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (repetitions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : graines par testseedkit, complement de regresscasekit, exclusions declarees dans policykit.

## Lot 58 (571-580) : orchestration locale v3 — planification et lots — priorite 5 (prolongement)

### 571. queueschedkit

Contenu : QueueSched (ai/core/queue_sched.gd) : ordonnanceur de files : plusieurs files par priorite avec quotas de debit, vieillissement des taches, rapport de profondeur, plafonds.
TOOLs : queuesched_push, queuesched_status. Commande : /queuesched. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de reqqueuekit (requetes) par les taches internes, quotas par runquotakit.

### 572. lotrunnerkit

Contenu : LotRunner (ai/core/lot_runner.gd) : execution par lots : groupes de taches declares, execution sequentielle ou bornee, arret propre entre taches, rapport par lot.
TOOLs : lotrunner_run, lotrunner_status. Commande : /lotrun. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (lots factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de batchkit (requetes) par les taches, ordre par depsortkit, rapports dans kpireportkit.

### 573. taskgraphkit

Contenu : TaskGraph (ai/core/task_graph.gd) : graphe de taches : noeuds (taches) et aretes (dependances) avec etats (en attente, pret, en cours, fait), detection de cycles, vue texte du graphe.
TOOLs : taskgraph_add, taskgraph_show. Commande : /taskgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : ordre calcule par depsortkit, complement de digraphkit (algorithme) par le domaine taches, vue dans planboardkit.

### 574. nightwindowkit

Contenu : NightWindow (ai/core/night_window.gd) : fenetres nocturnes : grosses taches (indexation, exports, bancs) executees quand la machine est declaree inactive, fenetres horaires declarees, plafonds.
TOOLs : nightwindow_set, nightwindow_status. Commande : /nightwindow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fenetres factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : detection d'inactivite par idlefreekit, declenchement par cronkit, complement de powermodekit.

### 575. retryplankit

Contenu : RetryPlan (ai/core/retry_plan.gd) : politiques de relance planifiees : par type d'operation, nombre maximal, delais croissants declares, conditions d'abandon, journal des relances.
TOOLs : retryplan_set, retryplan_status. Commande : /retryplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de breakerkit (coupe-circuit) et backoffkit (delais) par les politiques, budgets par retrybudget.

### 576. heartbeatkit

Contenu : Heartbeat (ai/core/heartbeat.gd) : battements de vie : chaque tache de fond emet un battement periodique horodate, absence de battement = alerte, historique plafonne.
TOOLs : heartbeat_status, heartbeat_set. Commande : /heartbeat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (battements factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alertes vers stallwatchkit et healthkit, battements du pont par bridgehealthkit.

### 577. stallwatchkit

Contenu : StallWatch (ai/core/stall_watch.gd) : surveillance des blocages : tache sans progression depuis un seuil declaree bloquee, actions possibles (attendre, interrompre, escalader), journal.
TOOLs : stallwatch_scan, stallwatch_act. Commande : /stallwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : battements de heartbeatkit, escalade par escalationkit, declencheurs de planbkit.

### 578. resumepointkit

Contenu : ResumePoint (ai/core/resume_point.gd) : points de reprise : etats intermediaires sauvegardes aux bornes declarees d'une tache longue, reprise depuis le dernier point, verification de coherence, plafonds.
TOOLs : resumepoint_save, resumepoint_load. Commande : /resume. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (points factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de timeslicekit (tranches) par la persistance, ecritures atomiques, coherence par schemacheckkit.

### 579. runquotakit

Contenu : RunQuota (ai/core/run_quota.gd) : quotas d'execution : nombre maximal d'operations paralleles par domaine (agents, exports, tests), file d'attente au-dela, rapport de consommation.
TOOLs : runquota_set, runquota_status. Commande : /runquota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (quotas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de wipguardkit (limite logique) par l'execution, machine protegee par loadlevellingkit.

### 580. planboardkit

Contenu : PlanBoard (ai/core/plan_board.gd) : tableau de planification : vue unique des taches (en attente, en cours, bloques, faits) avec sources (mission, roadmap, utilisateur), tri et filtres declares.
TOOLs : planboard_show, planboard_move. Commande : /planboard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alimente par missionkit et taskgraphkit, complement de agenttaskboardkit (agents) par le plan global.

## Lot 59 (581-590) : utilitaires v3 — priorite 5 (prolongement)

### 581. measurekit

Contenu : Measure (ai/tools/measure.gd) : unites composees : conversions et calculs avec unites declares (longueur, duree, debit, taille de donnees), verification de coherence, erreurs explicites.
TOOLs : measure_convert, measure_calc. Commande : /measure. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de unitconvkit (unites simples) par les composees, affichage par numstylekit.

### 582. randpickkit

Contenu : RandPick (ai/tools/rand_pick.gd) : tirages ponderees : selection dans une liste avec poids declares, sans remise possible, determinisme par graine, plafonds.
TOOLs : randpick_run, randpick_seed. Commande : /randpick. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (tirages factices, graine injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rngkit (nombres) par les listes, graines par testseedkit.

### 583. namegenkit

Contenu : NameGen (ai/tools/name_gen.gd) : generateur de noms : noms uniques deterministes (prefixe, date, compteur, suffixe aleatoire borne), verification d'unicite dans un dossier, plafonds.
TOOLs : namegen_next, namegen_check. Commande : /namegen. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (generations factices, graine injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de slugkit (slugs) par les identifiants de fichiers, unicite par identkit.

### 584. identkit

Contenu : Ident (ai/tools/ident.gd) : identifiants courts lisibles : format declare (horodatage compact + compteur + controle), unicite locale garantie, horloge injectable, plafonds.
TOOLs : ident_new, ident_parse. Commande : /ident. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de uuidkit (uuid) par les identifiants courts, controle par crckit.

### 585. difftextkit

Contenu : DiffText (ai/tools/diff_text.gd) : diff de texte brut : comparaison ligne a ligne avec distances bornees, sorties unifiees plafonnees, complement de diffkit (fichiers) par le texte en memoire.
TOOLs : difftext_run, difftext_stats. Commande : /difftext. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : distances par levkit, affichage dans diffviewkit existant, consomme par promptverskit.

### 586. effortlogkit

Contenu : EffortLog (ai/tools/effort_log.gd) : journal d'effort : temps passe par tache declare (tranches horodatees), totaux par jour et par mission, export plafonne.
TOOLs : effortlog_start, effortlog_report. Commande : /effort. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alimente estimkit (estime vs reel), complement de worklogkit et timeboxkit.

### 587. checklistkit

Contenu : Checklist (ai/tools/checklist.gd) : listes de verification persistees : listes nommees a cases, modele de liste reutilisable, progression, plafonds, export.
TOOLs : checklist_add, checklist_toggle. Commande : /checklist. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de todokit (taches) par les verifications, modeles pour releasecheckkit et readinesskit.

### 588. scratchpadkit

Contenu : ScratchPad (ai/tools/scratch_pad.gd) : bloc-notes de session : notes ephemeres plafonnees (texte brut), effacement automatique en fin de session declare, export optionnel.
TOOLs : scratchpad_write, scratchpad_read. Commande : /scratchpad. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (notes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notekit (notes perennes) et snippetkit (code) par l'ephemere, plafonds par memquotakit.

### 589. snippetkit

Contenu : Snippet (ai/tools/snippet.gd) : extraits reutilisables : extraits de code nommes, etiquettes, insertion dans l'editeur, recherche par prefixe, plafonds.
TOOLs : snippet_add, snippet_find. Commande : /snippet. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (extraits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : recherche par ftindexkit, complement de macrokit (sequences) par le texte, insertion via editorplugin.

### 590. numstylekit

Contenu : NumStyle (ai/tools/num_style.gd) : formatage de nombres : formats declares fr/en (separateurs, decimales, tailles lisibles Ko/Mo/Go), pourcentages, durees lisibles.
TOOLs : numstyle_format, numstyle_parse. Commande : /numstyle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : locales par i18nkit, consomme par kpireportkit et memreportkit, complement de unitconvkit.

## Lot 60 (591-600) : gouvernance finale — bilan 600 et relais — priorite 5 (cloture)

### 591. releasecheckkit

Contenu : ReleaseCheck (ai/tools/release_check.gd) : criteres de liberation : liste fermee de criteres (tests verts, journal propre, exports presents, taille des fichiers), verdict par critere, rapport final.
TOOLs : releasecheck_run, releasecheck_report. Commande : /releasecheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : listes de checklistkit, complement de qualitygatekit (qualite) par la liberation, porte de sortie de chaque version.

### 592. releasenoteskit

Contenu : ReleaseNotes (ai/tools/release_notes.gd) : notes de version : generation a partir du journal et du savoir (nouveautes, corrections, modules touches), format declare, plafonds.
TOOLs : releasenotes_gen, releasenotes_show. Commande : /notes. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de whatsnewkit (dump) et changelogkit, sources de docgenkit.

### 593. archivelitekit

Contenu : ArchiveLite (ai/tools/archive_lite.gd) : archives legere : instantanes plafonnes des fichiers critiques (copies horodatees, retention declaree), restauration verifiee, journal.
TOOLs : archivelite_snap, archivelite_restore. Commande : /archive. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (copies factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de archeokit (bilan) et coldstorekit (froid) par l'instantane local, restauration testee par restoretestkit.

### 594. readinesskit

Contenu : Readiness (ai/tools/readiness.gd) : score de preparation : indicateur unique (0-100) compose de criteres declares (tests, couverture, documentation, securite), historique du score, rapport.
TOOLs : readiness_score, readiness_history. Commande : /readiness. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : criteres de releasecheckkit et covermapkit, complement de healthscorekit (sante) par la preparation, historique dans kpireportkit.

### 595. debriefkit

Contenu : Debrief (ai/tools/debrief.gd) : bilans d'apprentissage : apres chaque version ou mission, ce qui a marche, ce qui a echoue, lecons reutilisables, stockage plafonne, consultation.
TOOLs : debrief_write, debrief_list. Commande : /debrief. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bilans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de postmortemkit (incidents) par le bilan de version, lecons vers learningkit, consultation dans helpkit.

### 596. kpireportkit

Contenu : KpiReport (ai/tools/kpi_report.gd) : tableau de bord d'indicateurs : indicateurs cles declares (tests, memoire, fiabilite, usage), valeurs courantes et tendances, export texte plafonne.
TOOLs : kpireport_show, kpireport_export. Commande : /kpi. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (indicateurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de statscenterkit, readinesskit, trustscorekit et usagestatkit, formats par numstylekit.

### 597. userguidekit

Contenu : UserGuide (ai/tools/user_guide.gd) : guide utilisateur genere : a partir des commandes (cmdkit) et TOOLs (uidocs), guide structure par theme, table des matieres, plafonds.
TOOLs : userguide_gen, userguide_show. Commande : /userguide. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de helpkit (aide contextuelle) et handbookkit (manuel) par le guide genere, sources de cmdkit et uidocs.

### 598. upgradepathkit

Contenu : UpgradePath (ai/tools/upgrade_path.gd) : chemins de mise a niveau : pour chaque paire de versions declaree, les etapes de migration (fichiers, stores, configurations), verification apres etape, journal.
TOOLs : upgradepath_plan, upgradepath_run. Commande : /upgrade. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : migrations par datamigrkit, complement de updatekit (verification) par la procedure, verification par schemacheckkit.

### 599. consolidkit

Contenu : Consolid (ai/tools/consolid.gd) : consolidation des 600 : inventaire complet des monolithes (presence, tests, TOOLs, commandes), couverture par lot, dettes declarees, rapport unique.
TOOLs : consolid_run, consolid_report. Commande : /consolid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rollupkit (300) et epiloguekit (500) par le bilan 600, dettes vers backlogkit, indicateurs dans kpireportkit.

### 600. maintrelaykit

Contenu : MaintRelay (ai/core/maint_relay.gd) : relais maintenance : apres les 600, organisation de la suite (rythme des versions, criteres de reprise du developpement, veille des dettes), rapport de transition.
TOOLs : maintrelay_plan, maintrelay_status. Commande : /maintrelay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : relais de ongoingkit (399), backlogkit (400) et epiloguekit (500), complement de consolidkit (bilan) par l'organisation, criteres partages avec releasecheckkit.