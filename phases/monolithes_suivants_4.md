# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 4 (301 a 400)

Suite des roadmaps volet 1 (1 a 100, lots 1 a 10), volet 2 (101 a 200, lots 11 a 20) et volet 3 (201 a 300, lots 21 a 30). Ces 100 monolithes suivants (301 a 400, lots 31 a 40) sont a construire UNIQUEMENT apres la completetion totale des volets 1, 2 et 3, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 300 noms des volets 1 a 3 (verification mecanique faite contre les cinq listes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 3 (memsentrykit, ramguardkit, cronkit, snapshotkit, ftindexkit, humanloopkit, usagestatkit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 31 (301-310) : memoire v4 — comptabilite et degradation maitrisee — priorite 1 (prolongement)

### 301. ramledgerkit

Contenu : RamLedger (ai/core/ram_ledger.gd) : comptabilite memoire par module : chaque module declare son empreinte (buffers, caches, modeles), total verifie contre les mesures reelles, ecart explique, rapport par module, plafonds.
TOOLs : ramledger_report, ramledger_declare. Commande : /ramledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (declarations factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions futures : integration memorchkit (decisions par module), alerte d'ecart declaration/mesure.

### 302. allocquotakit

Contenu : AllocQuota (ai/core/alloc_quota.gd) : quotas d'allocation par module : plafond memoire declare par module, refus ou degradation au-dela, statistiques de refus, revision des quotas, complement de cachebudgetkit (caches) par les allocations de travail.
TOOLs : allocquota_set, allocquota_status. Commande : /allocquota. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ramguardkit (quotas dynamiques), ramledgerkit.

### 303. backpressurekit

Contenu : Backpressure (ai/core/backpressure.gd) : contre-pression : les producteurs (agents, sondes, indexations) ralentissent quand les consommateurs (files, E/S, reseau) saturent, signaux de pression par file, plafonds, aucune attente active.
TOOLs : backpressure_status, backpressure_set. Commande : /backpressure. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration iobudgetkit et netthrottlekit, integration missionkit (AgentThreadPool).

### 304. loadshedkit

Contenu : LoadShed (ai/core/load_shed.gd) : delestage ordonne : sous pression, abandon des taches de moindre priorite (indexation, stats, fond) avant les taches critiques, ordre declare, journal des delestages, retour progressif.
TOOLs : loadshed_status, loadshed_set. Commande : /loadshed. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (taches factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration memorchkit et lowmemkit, priorites par powermodekit.

### 305. oomdrillkit

Contenu : OomDrill (ai/tools/oom_drill.gd) : exercice de panne memoire simulee : injection d'un faux seuil critique, verification de la chaine de reaction (lowmemkit, memfreezekit, loadshedkit), rapport de l'exercice, jamais de vraie saturation.
TOOLs : oomdrill_run. Commande : /oomdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reaction factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration chaoskit (scenario nomme), exercice periodique via maintkit.

### 306. memzoneskit

Contenu : MemZones (ai/core/mem_zones.gd) : zones memoire etiquetees : allocations regroupees par zone (mission, index, ui, fond), budget par zone, purge par zone, rapport, complement de memzones pour la comptabilite fine.
TOOLs : memzones_status, memzones_purge. Commande : /memzones. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration allocquotakit, purge automatique par memorchkit.

### 307. diskcachekit

Contenu : DiskCache (ai/core/disk_cache.gd) : cache disque gere : entrees par cle et empreinte, LRU sur disque plafonne en octets, ecriture atomique, lecture defensive, statistiques, complement des caches RAM.
TOOLs : diskcache_get, diskcache_put, diskcache_stats. Commande : /diskcache. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (dossier factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cleanroomkit (purge), usage par embedcachekit et turncachekit.

### 308. coldstorekit

Contenu : ColdStore (ai/core/cold_store.gd) : stockage froid : donnees rarement consultees (anciens journaux, vieux snapshots d'index) compresses et deplaces, index de localisation, restauration a la demande, plafonds.
TOOLs : coldstore_move, coldstore_restore. Commande : /coldstore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration lzminikit (compression), backuprotakit.

### 309. pageguardkit

Contenu : PageGuard (ai/core/page_guard.gd) : protection des donnees critiques : registre des donnees a rechargement prioritaire (preferences, etat de mission, whitelist), detection d'eviction, rechargement immediat, rapport, plafonds.
TOOLs : pageguard_register, pageguard_status. Commande : /pageguard. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (registre factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration selfrepairkit (si corruption), memorchkit.

### 310. serialcostkit

Contenu : SerialCost (ai/tools/serial_cost.gd) : cout des serialisations : mesure du temps et de la taille des conversions (JSON, binaire, delta), classement des points chauds, recommandation (format plus leger, plafonner), plafonds.
TOOLs : serialcost_report. Commande : /serialcost. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration binformatkit et deltapackkit, top 10 dans memreportkit.

## Lot 32 (311-320) : autonomie v4 — metacognition et methodes — priorite 2 (prolongement)

### 311. selfmodelkit

Contenu : SelfModel (ai/core/self_model.gd) : modele de soi du projet : capacites declarees (taches que le projet sait faire, avec preuves skilltreekit), limites declarees (taches hors de portee), refus motive des taches hors capacite, mise a jour apres chaque mission.
TOOLs : selfmodel_can, selfmodel_declare. Commande : /selfmodel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration skilltreekit et selflimitkit, refus consultable par l'utilisateur.

### 312. stratkit

Contenu : Strat (ai/core/strat.gd) : bibliotheque de strategies de resolution : strategies declarees par type de probleme (incrementale, prototype, big-bang, contournement), choix motive, bilan post-mission, score par strategie, plafonds.
TOOLs : strat_pick, strat_report. Commande : /strat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration metaplankit et agentjournalkit, strategies apprises des echecs.

### 313. failureatlaskit

Contenu : FailureAtlas (ai/core/failure_atlas.gd) : atlas des echecs : patterns d'echec recurrents (sequence d'erreurs typique, contexte commun), detection precoce (le pattern commence), contre-mesures declarees, plafonds.
TOOLs : failureatlas_scan, failureatlas_check. Commande : /failureatlas. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (histoires d'echec factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration errclasskit et replankit, alerte precoce via agentcoachkit.

### 314. attentionkit

Contenu : Attention (ai/core/attention.gd) : allocation d'attention : quel fichier, symbole ou tache l'agent explore, budget d'attention par mission, detection de dispersion (trop de cibles), rapport, plafonds.
TOOLs : attention_focus, attention_report. Commande : /attention. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cogloadkit et agentxraykit, conseils via agentcoachkit.

### 315. cogloadkit

Contenu : CogLoad (ai/core/cog_load.gd) : limitation de complexite par tour : taille maximale du plan actif, profondeur d'imbrication des sous-taches, nombre de criteres actifs, refus de complexification au-dela, plafonds.
TOOLs : cogload_status, cogload_set. Commande : /cogload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration goalstackkit et taskdecompkit, degradation declaree.

### 316. habitkit

Contenu : Habit (ai/core/habit.gd) : routines apprises : detection de sequences d'outils repetees (meme ordre, N fois), proposition de macro ou de pipeline, jamais de creation automatique, plafonds.
TOOLs : habit_scan, habit_list. Commande : /habits. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration pipelinekit (proposition de pipeline), macrokit (proposition de macro).

### 317. anticipationkit

Contenu : Anticipation (ai/core/anticipation.gd) : preparation proactive : avant une etape, prechargement plafonne des fichiers et TOOLs probables (d'apres l'historique et le plan), mesure des gains, jamais de prechargement pendant une charge critique.
TOOLs : anticipation_set, anticipation_stats. Commande : /anticipation. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testmapkit et gdsapikit, desactivation par powermodekit.

### 318. metaplankit

Contenu : MetaPlan (ai/core/meta_plan.gd) : plan de plans : avant une mission complexe, choix de la methode globale (incrementale, prototype, contournement), criteres de changement de methode, revision plafonnee, journal.
TOOLs : metaplan_choose, metaplan_review. Commande : /metaplan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration stratkit et replankit.

### 319. selflimitkit

Contenu : SelfLimit (ai/core/self_limit.gd) : limites verrouillees : liste declaree d'actions que l'agent ne fera jamais sans validation humaine explicite (suppression de savoir, modification de base.ps1, reseau non declare), liste protegee par empreinte, journal des tentatives.
TOOLs : selflimit_list, selflimit_check. Commande : /selflimit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration guardrailkit et humanloopkit, protection par hashguardkit.

### 320. skillgapkit

Contenu : SkillGap (ai/core/skill_gap.gd) : ecarts de competences : taches echouees -> competences manquantes -> plan d'acquisition (monolithes a construire, missions d'entrainement), suivi des gaps combles, plafonds.
TOOLs : skillgap_report, skillgap_plan. Commande : /skillgap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration skilltreekit et roadmapkit, alimentation prioritizekit.

## Lot 33 (321-330) : generation de code v2 — priorite 3 (prolongement)

### 321. codegenkit

Contenu : CodeGen (ai/tools/code_gen.gd) : generation de code guidee par gabarits : squelettes GDScript conformes aux conventions du projet (class_name, run(), self_test(), typage), gabarits declares, substitution validee, plafonds.
TOOLs : codegen_scaffold, codegen_list. Commande : /codegen. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration scaffold et convlintkit, gabarits par type de module.

### 322. apisignkit

Contenu : ApiSign (ai/tools/api_sign.gd) : verification de signatures d'API : appels compares aux declarations (nom, arite, types declares), appels inconnus, rapport par fichier, complement de analysekit.
TOOLs : apisign_check. Commande : /apisign. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (codes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gdsapikit et staticdepkit, garde avant selfpatchkit.

### 323. testfirstkit

Contenu : TestFirst (ai/core/test_first.gd) : developpement test d'abord : generation des tests a partir des criteres d'acceptation AVANT le code, verification que le code nouvellement ecrit fait passer les tests, rapport de progression.
TOOLs : testfirst_plan, testfirst_check. Commande : /testfirst. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration acceptancekit et testgenkit, mode par defaut des nouveaux monolithes.

### 324. patchserieskit

Contenu : PatchSeries (ai/core/patch_series.gd) : series de patches ordonnes : decoupage d'un gros changement en patches atomiques independents, ordre declare, verification apres chaque patch, reprise au patch en echec, plafonds.
TOOLs : patchseries_plan, patchseries_apply. Commande : /patchseries. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (patches factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration selfpatchkit et verifychainkit, rollback par patch.

### 325. codewalkkit

Contenu : CodeWalk (ai/tools/code_walk.gd) : visite guidee d'un fichier : explication structure generee deterministe (sections, fonctions, dependances, points d'entree), plafonds, sans appel reseau.
TOOLs : codewalk_render. Commande : /codewalk. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration gdsapikit et docgraphkit, aide a l'arrivee sur un module inconnu.

### 326. usageexamplekit

Contenu : UsageExample (ai/tools/usage_example.gd) : exemples d'usage extraits du code existant : pour un symbole, recherche des sites d'appel reels, extraction d'exemples plafonnee, classement par clarte.
TOOLs : usageexample_find. Commande : /usage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration staticdepkit et ftindexkit, alimentation fewshotkit.

### 327. patternmatchkit

Contenu : PatternMatch (ai/tools/pattern_match.gd) : detection de patterns de code : anti-patterns declares (allocation en boucle, attente active, lambda multi-lignes, walrus), idiomes attendus, rapport par fichier, plafonds.
TOOLs : patternmatch_scan. Commande : /patternmatch. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration convlintkit et reviewkit, regles issues des savoirs.

### 328. importtidykit

Contenu : ImportTidy (ai/tools/import_tidy.gd) : nettoyage des imports et preloads : inutilises, doublons, ordre, chemins relatifs vs res://, correction validee, plafonds.
TOOLs : importtidy_scan, importtidy_fix. Commande : /imports. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit (validation), staticdepkit (coherence du graphe).

### 329. doccommentkit

Contenu : DocComment (ai/tools/doc_comment.gd) : generation de commentaires ## : a partir du code (nom, parametres, retour), propositions plafonnees, jamais de commentaire invente sur la logique non visible, validation humaine.
TOOLs : doccomment_suggest. Commande : /doccomment. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration doccovkit et humanloopkit, complement de docgenkit.

### 330. merge3kit

Contenu : Merge3 (ai/tools/merge_3.gd) : fusion a trois voies : base, notre version, leur version (deux instantanes snapshotkit), conflits detectes par plages, resolution proposee ligne a ligne, application validee, plafonds.
TOOLs : merge3_run. Commande : /merge3. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (trois versions factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diffkit et snapshotkit, resolution assistee par l'agent sous validation.

## Lot 34 (331-340) : IA v4 — petits modeles et formats garantis — priorite 3 (prolongement)

### 331. tinytaskkit

Contenu : TinyTask (ai/core/tiny_task.gd) : taches confiees aux micro-modeles (0.5b-1b) : classification, extraction de champs, resume court, verdict binaire ; routage par capacite declaree (modelcardkit), repli vers modele plus grand, plafonds.
TOOLs : tinytask_run, tinytask_set. Commande : /tinytask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (clients injectes), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration modelpickkit et modelcardkit, limitation memoire respectee (un modele a la fois).

### 332. structuredoutkit

Contenu : StructuredOut (ai/core/structured_out.gd) : sorties structurees garanties : gabarits de reponse declares (JSON attendu), reparation des JSON quasi valides (json_inplace), validation schema, re-prompt si non conforme, plafonds.
TOOLs : structuredout_parse, structuredout_validate. Commande : /structuredout. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (reponses factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration jsonschemakit et toolcallkit, gabarits par TOOL.

### 333. vocabclampkit

Contenu : VocabClamp (ai/core/vocab_clamp.gd) : vocabulaire contraint : listes fermees pour les verdicts et enums attendus, mapping des synonymes observes vers la valeur canonique, rejet explicite du hors liste, plafonds.
TOOLs : vocabclamp_map, vocabclamp_check. Commande : /vocabclamp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (listes de test), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration structuredoutkit et thinkmodeskit, listes par contexte.

### 334. streamparsekit

Contenu : StreamParse (ai/net/stream_parse.gd) : parse incrementalement des flux : extraction des evenements des qu'ils sont complets, tampon plafonne, detection de troncature, complement de streamresumekit (reprise) par le parse.
TOOLs : streamparse_feed. Commande : /streamparse. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (flux factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration SagaStream et OllamaClient, affichage progressif dans l'ui.

### 335. batchinferkit

Contenu : BatchInfer (ai/core/batch_infer.gd) : inference par lots : regroupement des petites requetes non urgentes, file plafonnee, execution sequentielle, rapport de gains, jamais de regroupement des requetes interactives.
TOOLs : batchinfer_enqueue, batchinfer_flush. Commande : /batchinfer. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (clients injectes), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ollamactlkit (chargement unique), memorchkit (fenetre d'execution).

### 336. quantadviskit

Contenu : QuantAdvis (ai/tools/quant_advis.gd) : conseil de quantification : pour un modele et une RAM mesuree, recommandation de niveau de quantification documente (Q4_K_M, Q5, Q8), empreinte estimee, compromis qualite documente, jamais de telechargement automatique.
TOOLs : quantadvis_recommend. Commande : /quant. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (tables injectees), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration modelcardkit et ramguardkit, mise a jour apres bench.

### 337. formatlockkit

Contenu : FormatLock (ai/core/format_lock.gd) : verrou de format : gabarit de reponse strict par contexte (verdict, TOOL, rapport), verification de conformite, re-prompt structure plafonne, compteur pour les garde-fous.
TOOLs : formatlock_check, formatlock_set. Commande : /formatlock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration replyguardkit et structuredoutkit, gabarits versionnes.

### 338. embedcachekit

Contenu : EmbedCache (ai/tools/embed_cache.gd) : cache d'embeddings : vecteur conserve par empreinte de texte, invalidation a la modification, plafond d'entrees et d'octets, statistiques de hits, persistance.
TOOLs : embedcache_get, embedcache_stats. Commande : /embedcache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (determinisme verifie), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration embedflatkit et diskcachekit, invalidation via watchdirkit.

### 339. temperaturekit

Contenu : Temperature (ai/core/temperature.gd) : profils de sampling : temperature, top_p par type de tache (code deterministe bas, brainstorm haut), presets nommes, application et verification, plafonds.
TOOLs : temperature_set, temperature_profile. Commande : /temp. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (presets factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration thinkmodeskit et memprofilekit, profil par modele.

### 340. stopseqkit

Contenu : StopSeq (ai/core/stop_seq.gd) : sequences d'arret : gestion des stop tokens par contexte, detection de fuite de gabarit (balises visibles dans la reponse), nettoyage, rapport, plafonds.
TOOLs : stopseq_check, stopseq_set. Commande : /stopseq. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (reponses factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration replyguardkit et formatlockkit, balises du protocole.

## Lot 35 (341-350) : securite v3 — roles et murs — priorite 5

### 341. permrolekit

Contenu : PermRole (ai/core/perm_role.gd) : roles et permissions : roles declares (utilisateur, agent principal, agent de fond), matrice role -> TOOL autorise, verification dans le dispatch, journal des refus, plafonds.
TOOLs : permrole_grant, permrole_check. Commande : /permrole. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (matrice factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration guardrailkit et agentcommkit, roles par mission.

### 342. writewallkit

Contenu : WriteWall (ai/core/write_wall.gd) : mur d'ecriture : zones de disque autorisees par role (projet, user://, exports), refus journalises des ecritures hors zone, complement de writeguard (integrite) par l'autorisation.
TOOLs : writewall_check, writewall_set. Commande : /writewall. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chemins factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration permrolekit et secauditkit, exceptions declarees.

### 343. netwallkit

Contenu : NetWall (ai/core/net_wall.gd) : mur reseau : endpoints autorises par role (Ollama local, fournisseurs declares), refus journalises, complement de offlinecheckkit (disponibilite) par l'autorisation.
TOOLs : netwall_check, netwall_set. Commande : /netwall. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (URL factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration providerpoolkit et proxylocalkit, liste versionnee.

### 344. procwallkit

Contenu : ProcWall (ai/core/proc_wall.gd) : mur processus : executables et arguments autorises par role, refus journalises, complement de guardrailkit (actions) par les processus.
TOOLs : procwall_check, procwall_set. Commande : /procwall. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (commandes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration proclimitkit, liste issue des savoirs (PowerShell, Godot).

### 345. inputsanikit

Contenu : InputSani (ai/core/input_sani.gd) : assainissement des entrees : chemins (anti-traversee), arguments de commandes, chaines injectees dans des gabarits, valeurs plafonnees, rapport des nettoyages.
TOOLs : inputsani_clean. Commande : /inputsani. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (cas d'attaque factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration argvalidkit et toolcallkit, garde dans le dispatch.

### 346. logmaskkit

Contenu : LogMask (ai/tools/log_mask.gd) : masquage systematique des logs : secrets (cles SAGA_API_KEY, fournisseurs), chemins personnels, patterns declares, masquage avant ecriture, verification des logs existants, plafonds.
TOOLs : logmask_scan, logmask_apply. Commande : /logmask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration envfilekit et safetygatekit, masquage dans logforaikit.

### 347. sessionsealkit

Contenu : SessionSeal (ai/core/session_seal.gd) : sceau de session : empreinte de la chaine de verification (verifychainkit) et des fichiers touches, detection de manipulation posterieure, sceau horodate, plafonds.
TOOLs : sessionseal_seal, sessionseal_verify. Commande : /seal. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration verifychainkit et signcheckkit, sceau dans closereportkit.

### 348. forensickit

Contenu : Forensic (ai/tools/forensic.gd) : forensique legere : apres incident, reconstruction de la chronologie depuis les logs plafonnes (journaux, traces, crashdumps), ligne de temps, hypotheses, rapport, lecture seule.
TOOLs : forensic_rebuild. Commande : /forensic. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (logs factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration tracekit et postmortemkit, chronologie dans postmortemkit.

### 349. privacykit

Contenu : Privacy (ai/tools/privacy.gd) : donnees personnelles locales : detection dans les fichiers generes (noms, chemins utilisateur, adresses), rapport, purge validee par l'utilisateur, complement de secauditkit (secrets) par les donnees personnelles.
TOOLs : privacy_scan, privacy_purge. Commande : /privacy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (corpus factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration distcheckkit (controle avant distribution), humanloopkit (validation).

### 350. securewipekit

Contenu : SecureWipe (ai/tools/secure_wipe.gd) : effacement sur : ecrasement avant suppression des fichiers sensibles (caches de cles, journaux masques), verification de l'effacement, plafonds, jamais sur un fichier du projet sans validation.
TOOLs : securewipe_run. Commande : /securewipe. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration humanloopkit, purge des caches de turncachekit et embedcachekit.

## Lot 36 (351-360) : donnees v3 — formats et magasins — priorite 5

### 351. binformatkit

Contenu : BinFormat (ai/core/bin_format.gd) : format binaire maison versionne : en-tete (magie, version, longueur), checksum (crckit), lecture defensive, ecriture atomique, schema declare, plafonds.
TOOLs : binformat_pack, binformat_unpack. Commande : /binformat. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (octets factices, corruption simulee), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage par binlogkit et blobstorekit, versionnage declare.

### 352. csvstreamkit

Contenu : CsvStream (ai/tools/csv_stream.gd) : CSV en flux : lecture/ecriture ligne a ligne plafonnee, delimiteurs et echappements, fichiers volumineux traites par lots, complement de csvdiffkit (diff) par le flux.
TOOLs : csvstream_read, csvstream_write. Commande : /csvstream. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration locexportkit et iobudgetkit, export des rapports.

### 353. yamlkit

Contenu : Yaml (ai/tools/yaml_tool.gd) : sous-ensemble YAML : mappings, listes, scalaires, indentation fixe, parse et ecriture, mapping vers/depuis JSON, rejet explicite du hors sous-ensemble, plafonds.
TOOLs : yaml_parse, yaml_write. Commande : /yaml. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage pour les gabarits de configuration, complement jsonkit.

### 354. tomlkit

Contenu : Toml (ai/tools/toml_tool.gd) : sous-ensemble TOML : sections, cles, valeurs scalaires, tableaux simples, parse et ecriture de project.godot et export_presets.cfg en lecture defensive, rejet du hors sous-ensemble, plafonds.
TOOLs : toml_parse, toml_write. Commande : /toml. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (fragments project.godot factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : remplacement progressif des patches par ligne ancre, integration migratekit.

### 355. msgpackkit

Contenu : MsgPack (ai/core/msg_pack.gd) : MessagePack simplifie : types plafonnes (nil, bool, int, str, array, map), encodage/decodage borne, complement de binserkit pour les echanges compacts.
TOOLs : msgpack_pack, msgpack_unpack. Commande : /msgpack. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (valeurs factices, bornes verifiees), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage par ipcfilekit et tcpmuxkit, compatibilite verifiee.

### 356. lzminikit

Contenu : LzMini (ai/core/lz_mini.gd) : mini LZ77 : compression/decompression plafonnee (fenetre bornee), format simple versionne, ratio mesure, determinisme, complement de runlenkit.
TOOLs : lzmini_pack, lzmini_unpack. Commande : /lzmini. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (donnees factices, corruption simulee), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage par coldstorekit et patcherkit, plafonds de ratio declare.

### 357. jsondiffkit

Contenu : JsonDiff (ai/tools/json_diff.gd) : diff structurel de JSON : chemins ajoutes/supprimes/modifies, patch minimal (operations), application du patch, verification, plafonds.
TOOLs : jsondiff_diff, jsondiff_apply. Commande : /jsondiff. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration datamigkit et jsonschemakit, patchs des persistances.

### 358. blobstorekit

Contenu : BlobStore (ai/core/blob_store.gd) : magasin de blobs par contenu : stockage deduplique par empreinte, references comptees, GC plafonne, integrite verifiee, statistiques.
TOOLs : blobstore_put, blobstore_get, blobstore_gc. Commande : /blobstore. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (dossier factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diskcachekit et snapshotkit, base des instantanes dedupliques.

### 359. walminikit

Contenu : WalMini (ai/core/wal_mini.gd) : write-ahead log minimal : journal avant ecriture, replay ordonne, point de controle, troncature plafonnee, verification d'integrite, complement des ecritures atomiques.
TOOLs : walmini_append, walmini_replay. Commande : /walmini. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (journal factice, crash simule), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : usage par dbminikit et blobstorekit, integration resumetaskkit.

### 360. datadictkit

Contenu : DataDict (ai/tools/data_dict.gd) : dictionnaire de donnees : catalogue des champs persistes du projet (fichier, champ, type, module proprietaire, version de schema), detection des champs non documentes, rapport, plafonds.
TOOLs : datadict_scan, datadict_report. Commande : /datadict. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (persistances factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration jsonschemakit et datamigkit, documentation dans handbookkit.

## Lot 37 (361-370) : ui v3 — composition et interaction — priorite 5

### 361. uiflowkit

Contenu : UiFlow (ai/ui/ui_flow.gd) : flux d'ecrans : navigation declaree (ecrans, transitions, retour), historique plafonne, etats de flux persistants, complement de windowkit.
TOOLs : uiflow_goto, uiflow_back. Commande : /uiflow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphe de flux factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration wizardkit, navigation clavier coherente.

### 362. formkit

Contenu : Form (ai/ui/form_tool.gd) : formulaires declaratifs : champs (texte, nombre, choix), validation par regles, valeurs par defaut, soumission structuree, plafonds.
TOOLs : form_build, form_validate. Commande : /form. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (formulaires factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration feedbackkit et jsonschemakit (validation), preferences.

### 363. wizardkit

Contenu : Wizard (ai/ui/wizard.gd) : assistants multi-etapes : etapes declarees, validation par etape, reprise ou l'utilisateur s'est arrete, annulation propre, plafonds.
TOOLs : wizard_start, wizard_status. Commande : /wizard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration uiflowkit et resumetaskkit, assistants d'onboarding.

### 364. searchpanelkit

Contenu : SearchPanel (ai/ui/search_panel.gd) : panneau de recherche unifie : requete (queryparsekit), resultats hybrides (rankfusekit), facettes, historique, plafonds d'affichage.
TOOLs : searchpanel_open. Commande : /searchpanel. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resultats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration ftindexkit, semsearch et quickjumpkit, raccourci global.

### 365. uilogkit

Contenu : UiLog (ai/ui/ui_log.gd) : journal des interactions ui : commandes, ouvertures de panneaux, erreurs d'interface, file plafonnee, export, pour le diagnostic utilisateur.
TOOLs : uilog_read, uilog_export. Commande : /uilog. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration diagpackkit (collecte), usagestatkit (frequences).

### 366. responsivekit

Contenu : Responsive (ai/ui/responsive.gd) : adaptation aux tailles de fenetre : points de rupture declares, reorganisation declarative des panneaux, regles de priorite d'affichage, plafonds.
TOOLs : responsive_set, responsive_status. Commande : /responsive. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (tailles factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration panelayoutkit et zenmodekit, profils par ecran.

### 367. contextmenukit

Contenu : ContextMenu (ai/ui/context_menu.gd) : menus contextuels declaratifs : par zone (editeur, arbre de fichiers, resultats), actions filtrees par contexte, raccourcis affiches, plafonds.
TOOLs : contextmenu_register. Commande : /contextmenu. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (contextes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration menubarkit et cmdkit, actions coherentes entre menu et commandes.

### 368. dragdropkit

Contenu : DragDrop (ai/ui/drag_drop.gd) : glisser-deposer : zones declaratives (fichiers, textes), validation des depots, actions declarees, journal, plafonds.
TOOLs : dragdrop_register. Commande : /dragdrop. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (depots factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration importtidykit, depot de fichiers dans le chat.

### 369. placeholderkit

Contenu : Placeholder (ai/ui/placeholder.gd) : etats vides : pour chaque panneau, message et actions proposees quand il est vide (pas de resultats, pas de fichiers, premiere utilisation), cles i18n, plafonds.
TOOLs : placeholder_set. Commande : /placeholder. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration onboardkit et uitipskit, actions contextuelles.

### 370. uicopykit

Contenu : UiCopy (ai/ui/ui_copy.gd) : registre des textes d'interface : libelles centraux, ton et terminologie coherents, detection des libelles hors registre dans l'ui, complement d'i18nkit (traduction) par la coherence.
TOOLs : uicopy_check, uicopy_add. Commande : /uicopy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registre factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration glossarykit et doccovkit, revue des libelles par lot.

## Lot 38 (371-380) : collaboration homme-machine v2 — priorite 5

### 371. quickaskkit

Contenu : QuickAsk (ai/ui/quick_ask.gd) : questions rapides : choix multiples declares, valeur par defaut, expiration, reponse structuree, historique plafonne, complement de humanloopkit (approbations) par les choix.
TOOLs : quickask_ask. Commande : /quickask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (questions factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration prioritizekit et curiositykit, questions en file.

### 372. todokit

Contenu : Todo (ai/ui/todo_tool.gd) : liste de taches de l'utilisateur : ajout, completion, priorite, echeance simple, tri, persistance, plafonds.
TOOLs : todo_add, todo_done, todo_list. Commande : /todo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration roadmapkit (taches -> etapes), dailydigestkit.

### 373. dailydigestkit

Contenu : DailyDigest (ai/tools/daily_digest.gd) : resume quotidien : avancee du projet, erreurs de la veille, taches en attente, suggestions, genere par cronkit a heure declaree, ecriture atomique, plafonds.
TOOLs : dailydigest_generate, dailydigest_set. Commande : /digest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable, sources factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cronkit, healthscorekit et closereportkit, notification toastkit.

### 374. annotkit

Contenu : Annot (ai/tools/annot.gd) : annotations sur les fichiers : notes horodatees attachees par chemin et ligne, listing par fichier, purge plafonnee, jamais de modification du fichier annote.
TOOLs : annot_add, annot_list. Commande : /annot. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration reviewkit (constats), invalidation si le fichier change (hashguardkit).

### 375. bookmarkkit

Contenu : Bookmark (ai/ui/bookmark.gd) : signets de code : positions nommees (fichier, ligne), saut, listing, plafonds, persistance.
TOOLs : bookmark_add, bookmark_goto. Commande : /bookmark. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (positions factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration editorcmdkit et workspacekit, signets par mission.

### 376. helpcontextkit

Contenu : HelpContext (ai/ui/help_context.gd) : aide contextuelle : selon le panneau actif, affiche la section pertinente de l'aide (helpkit, uidocs), navigation, plafonds.
TOOLs : helpcontext_show. Commande : /helpctx. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (contextes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration helpsearchkit et helpdockit, aide par commande.

### 377. quickactionkit

Contenu : QuickAction (ai/ui/quick_action.gd) : actions rapides : boutons configurables par l'utilisateur (commande, arguments declares), barre d'actions, plafonds, persistance.
TOOLs : quickaction_add, quickaction_list. Commande : /quickaction. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (actions factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration cmdkit et guardrailkit (actions autorisees), partage de configurations.

### 378. pomodorokit

Contenu : Pomodoro (ai/ui/pomodoro.gd) : sessions de travail : minuteries (travail, pause), statistiques de focus, historique plafonne, complement de focuskit.
TOOLs : pomodoro_start, pomodoro_stats. Commande : /pomodoro. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration backgroundthrottlekit (mode pause), worklogkit.

### 379. worklogkit

Contenu : WorkLog (ai/tools/work_log.gd) : journal de travail : sessions, taches accomplies, temps passe, export, plafonds, persistance.
TOOLs : worklog_add, worklog_report. Commande : /worklog. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration pomodorokit et milestonekit, bilan mensuel.

### 380. shortcutcoachkit

Contenu : ShortcutCoach (ai/ui/shortcut_coach.gd) : coach de raccourcis : detection des actions repetees par menu, suggestion du raccourci existant, rappels plafonnes, desactivable.
TOOLs : shortcutcoach_report. Commande : /shortcutcoach. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (usages factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration keybindkit et usagestatkit, suggestions dans uitipskit.

## Lot 39 (381-390) : tests v4 — validation systematique — priorite 5

### 381. testshardkit

Contenu : TestShard (ai/tools/test_shard.gd) : partitionnement du banc : decoupe des tests en shards plafonnes, execution sequentielle ou parallele plafonnee, agregation des resultats, rapport par shard.
TOOLs : testshard_run, testshard_report. Commande : /testshard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (shards factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testbudgetkit (repartition equitable), banc global plus rapide.

### 382. testorderkit

Contenu : TestOrder (ai/tools/test_order.gd) : detection d'ordre-dependance : execution des tests dans plusieurs ordres declares, comparaison des resultats, liste des tests dependants d'ordre, rapport.
TOOLs : testorder_check. Commande : /testorder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ordres factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration flakykit, correction guidee des tests suspects.

### 383. reprokit

Contenu : Repro (ai/tools/repro.gd) : paquet de reproduction : pour un bug declare, paquet minimal reproductible (etapes, fixtures, fichiers factices, commande), verification que le paquet reproduit, export.
TOOLs : repro_make, repro_verify. Commande : /repro. Tests : 9.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration fixturekit et regresscasekit, paquet joint aux post-mortems.

### 384. bisectkit

Contenu : Bisect (ai/tools/bisect.gd) : bissection : recherche du changement fautif par dichotomie sur les instantanes (snapshotkit), test automatique plafonne a chaque pas, resultat : instantane fautif, rapport.
TOOLs : bisect_run. Commande : /bisect. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instantanes factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration snapshotkit et goldfilekit, bissection assistee par l'agent.

### 385. testreportkit

Contenu : TestReport (ai/tools/test_report.gd) : rapport de tests unifie : tous les bancs (tests, selftest, mutant, chaos), historique, tendances, export, plafonds.
TOOLs : testreport_generate. Commande : /testreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration selftestkit et healthscorekit, rapport dans dailydigestkit.

### 386. smoketestkit

Contenu : SmokeTest (ai/tools/smoke_test.gd) : tests de fumee : sous-ensemble critique rapide (demarrage, dispatch, un TOOL par domaine), execution apres chaque livraison, verdict rapide, plafond de duree.
TOOLs : smoketest_run. Commande : /smoke. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tests factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testmapkit (selection), qualitygatekit (porte).

### 387. canarykit

Contenu : Canary (ai/tools/canary.gd) : canari : execution periodique legere (cronkit) d'un echantillon de tests et de sondes, detection precoce des regressions, alerte toastkit, plafonds.
TOOLs : canary_run, canary_set. Commande : /canary. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration maintkit et healthscorekit, canari par domaine.

### 388. envmatrixkit

Contenu : EnvMatrix (ai/tools/env_matrix.gd) : matrice d'environnements de test : fenetre, editeur, headless ; statuts par environnement et par module, differences detectees, rapport, plafonds.
TOOLs : envmatrix_run, envmatrix_show. Commande : /envmatrix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (resultats factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration testkit, detection des comportements differents headless/editeur.

### 389. testfreezekit

Contenu : TestFreeze (ai/tools/test_freeze.gd) : gel de tests : test desactive temporairement avec motif et date d'expiration declarees, rappel avant expiration, rapport des gels, jamais de gel sans motif.
TOOLs : testfreeze_add, testfreeze_list. Commande : /testfreeze. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration flakykit (gels automatiques proposes), humanloopkit (validation).

### 390. testcleanupkit

Contenu : TestCleanup (ai/tools/test_cleanup.gd) : garantie de nettoyage des tests : verification qu'un test ne laisse rien derriere lui (fichiers, verrous, caches), rapport par test, correction guidee, plafonds.
TOOLs : testcleanup_check. Commande : /testcleanup. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (systeme de fichiers factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration fixturekit (nettoyage garanti), hygiene du banc.

## Lot 40 (391-400) : perennite et cloture du volet — priorite 5

### 391. restartkit

Contenu : Restart (ai/tools/restart.gd) : reprise apres interruption : etat du projet au dernier arret, ce qui a change depuis, quoi faire en premier (etapes proposees), rapport, complement de sessionkit.
TOOLs : restart_brief. Commande : /restart. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration closereportkit et roadmapkit, brief au demarrage.

### 392. archeokit

Contenu : Archeo (ai/tools/archeo.gd) : archeologie du projet : historique d'un fichier depuis les instantanes (apparition, modifications, taille), ligne de temps, rapport, lecture seule.
TOOLs : archeo_file, archeo_timeline. Commande : /archeo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (instantanes factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration snapshotkit et bisectkit, historique des decisions (adrkit).

### 393. projectreportkit

Contenu : ProjectReport (ai/tools/project_report.gd) : rapport de projet : etat complet (modules, tests, sante, dette, risques), metriques, historique des versions, export, plafonds.
TOOLs : projectreport_generate. Commande : /projectreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sources factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration healthscorekit, growthkit et debttrackerkit, rapport periodique via cronkit.

### 394. futureproofkit

Contenu : FutureProof (ai/tools/future_proof.gd) : perennite : verification de compilabilite avec les versions documentees de Godot (4.7 stable, suivantes annoncees), inventaire des API a risque (deprecations annoncees), checklist de migration anticipee, rapport.
TOOLs : futureproof_check. Commande : /futureproof. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaire factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration migratekit et versionlockkit, veille documentaire declaree.

### 395. minimalcorekit

Contenu : MinimalCore (ai/tools/minimal_core.gd) : noyau minimal : definition du sous-ensemble indispensable (base, agentcorekit, ui, i18nkit, protocolkit), verification que le noyau demarre et passe ses tests sans les extensions, rapport des dependances du noyau.
TOOLs : minimalcore_check. Commande : /minimalcore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (noyau factice), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration staticdepkit (dependances du noyau), garde de non-regression du noyau.

### 396. restoretestkit

Contenu : RestoreTest (ai/tools/restore_test.gd) : test de restauration : verification periodique qu'une sauvegarde se restaure reellement (restauration dans un dossier factice, comparaison par empreintes), rapport, plafonds.
TOOLs : restoretest_run. Commande : /restoretest. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (archives factices), (2) TOOL + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration backuprotakit et maintkit (test periodique), alerte si echec.

### 397. disasterkit

Contenu : Disaster (ai/tools/disaster.gd) : plan de sinistre : scenarios declares (disque plein, Ollama casse, projet corrompu, pont mort), procedures ascii par scenario, exercices periodiques, rapport, lecture seule pour les procedures.
TOOLs : disaster_plan, disaster_drill. Commande : /disaster. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenarios factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration oomdrillkit et chaoskit, exercices via maintkit.

### 398. roadmaparchivekit

Contenu : RoadmapArchive (ai/tools/roadmap_archive.gd) : archivage des roadmaps : volets accomplis, verdict par monolithe, lecons extraites, statistiques (delais, echecs), export, complement de rollupkit (etat courant) par l'archive.
TOOLs : roadmaparchive_archive, roadmaparchive_read. Commande : /roadmaparchive. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration retrokit et lessonskit, archive consultable par l'agent.

### 399. ongoingkit

Contenu : Ongoing (ai/core/ongoing.gd) : regime de croisiere : apres la fin des roadmaps, definition du rythme de maintenance (taches recurrentes, seuils d'alerte, revues periodiques), plan declare, plafonds.
TOOLs : ongoing_define, ongoing_status. Commande : /ongoing. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plan factice), (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration maintkit et cronkit, transition declaree volets -> maintenance.

### 400. backlogkit

Contenu : Backlog (ai/core/backlog.gd) : arriere-plan d'idees : idees non planifiees (source : curiositykit, retrokit, utilisateur), revue periodique, promotion vers roadmap apres validation, plafonds.
TOOLs : backlog_add, backlog_review, backlog_promote. Commande : /backlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests, (2) TOOLs + commande, (3) i18n, (4) whitelist, (5) validation Jules, (6) savoir. Evolutions : integration prioritizekit (arbitrage), roadmapkit (promotion), boucle d'amelioration continue.

## Ordre d'assemblage recommande

Precondition : completetion totale des volets 1 a 3 (monolithes 1 a 300). Ensuite : lot 31 (memoire v4) d'abord, puis lot 32 (autonomie v4), puis lots 33-34 (generation de code et IA v4), puis lot 35 (securite v3), puis lots 36-37 (donnees et ui), puis lot 38 (collaboration homme-machine), puis lot 39 (tests v4), puis lot 40 (perennite et cloture). A chaque lot : livrer les 10 monolithes testes, brancher, valider F5 + /tests chez Jules, mettre a jour le savoir, puis passer au lot suivant. La completetion totale du volet 4 est atteinte quand les 100 monolithes satisfont la definition de completetion (9 criteres du volet 1) et que le banc global /tests passe sans regression. Apres le volet 4, les 400 monolithes sont consolides par rollupkit (volet 3, 298), les portes de qualite sont verrouillees par qualitygatekit (299), et finalcheckkit (volet 2, 199) reste la porte de sortie finale : il evalue le projet face aux priorites 1 a 5. Le volet 4 se termine par la transition declaree vers le regime de croisiere (ongoingkit, 399) et le backlog (backlogkit, 400) prend le relais des roadmaps pour les evolutions futures.