# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 7 (601 a 700)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500) et volet 6 (501 a 600). Ces 100 monolithes suivants (601 a 700, lots 61 a 70) sont a construire UNIQUEMENT apres la completetion totale des volets 1 a 6, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 600 noms des volets 1 a 6 (verification mecanique faite contre les listes completes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 6 (tiermemkit, evictkit, memauditkit, memquotakit, freshrankkit, roadmapperkit, taskgraphkit, planboardkit, depsortkit, wipguardkit, runquotakit, heartbeatkit, stallwatchkit, resumepointkit, exemplarkit, semcachekit, turncachekit, ftindexkit, semsearch, dupcodekit, treecomparekit, bigdirkit, endpointhealthkit, offlinequeuekit, payloadcompactkit, uidcheckkit, scenemetricskit, inputcheckkit, autoloadorderkit, glossarykit, onboardkit, agentonboardkit, cogloadkit, agenttaskboardkit, levkit, rngkit, unitconvkit, backlogkit, ongoingkit, consolidkit, maintrelaykit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 61 (601-610) : memoire v7 — persistance longue — priorite 1 (prolongement)

### 601. longmemkit

Contenu : LongMem (ai/core/long_mem.gd) : memoire long terme structuree : entrees par themes declares (decisions, faits, preferences, lecons), consultation par theme et par periode, plafonds.
TOOLs : longmem_add, longmem_query. Commande : /longmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memkit (sessions) par le long terme, themes alignes sur debriefkit, index par memindexkit.

### 602. memverskit

Contenu : MemVers (ai/core/mem_vers.gd) : versionnage des souvenirs : chaque modification d'une entree horodatee avec motif, historique plafonne par entree, retour arriere declare, rapport.
TOOLs : memvers_history, memvers_revert. Commande : /memvers. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (historiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de audittrailkit (actions) par les donnees, diffs par jsondiffkit, plafonds par memquotakit.

### 603. dedupmemkit

Contenu : DedupMem (ai/core/dedup_mem.gd) : deduplication des souvenirs : entrees quasi identiques detectees (distance bornee), fusion proposee jamais appliquee sans validation, rapport.
TOOLs : dedupmem_scan, dedupmem_merge. Commande : /dedupmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (entrees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : distance par levkit, similarite semantique par knnkit, validation par consentkit.

### 604. memsharekit

Contenu : MemShare (ai/core/mem_share.gd) : memoire partagee entre agents : espaces declares par mission, acces concilies (tours d'ecriture), conflits signales, plafonds par espace.
TOOLs : memshare_read, memshare_write. Commande : /memshare. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (espaces factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de blackboardkit (tableau) par la memoire, conciliation par editlockkit, plafonds par memquotakit.

### 605. memcryptkit

Contenu : MemCrypt (ai/core/mem_crypt.gd) : memoire chiffree au repos : stores sensibles declares chiffres (cle locale), dechiffrement a la demande plafonne, verification d'integrite, rapport.
TOOLs : memcrypt_set, memcrypt_status. Commande : /memcrypt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (buffers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : chiffrement par cryptkit, cles par vaultkit et rotakeykit, integrite par binpack.

### 606. memportkit

Contenu : MemPort (ai/tools/mem_port.gd) : portage de memoire : export d'un espace de travail memoire vers un paquet declare, import verifie (schema, plafonds), conflits signales jamais ecrases.
TOOLs : memport_export, memport_import. Commande : /memport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : formats par dataportkit, verification par schemacheckkit, complement de sharekit (fichiers) par la memoire.

### 607. memprunekit

Contenu : MemPrune (ai/core/mem_prune.gd) : purge planifiee : regles de purge declares (age, taille, theme), simulation avant application, purge executee par tranches plafonnees, journal.
TOOLs : memprune_plan, memprune_run. Commande : /memprune. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : fraicheur par freshrankkit, execution par idlefreekit, complement de evictkit (politiques) par la planification.

### 608. memindexkit

Contenu : MemIndex (ai/core/mem_index.gd) : index de memoire : index inverse (mot clef -> entrees) reconstruit par tranches, requetes rapides plafonnees, mise a jour incrementale, rapport.
TOOLs : memindex_build, memindex_query. Commande : /memindex. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (index factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ftindexkit (fichiers) par la memoire, ngrammes par ngramkit, consommation par longmemkit.

### 609. membenchkit

Contenu : MemBench (ai/tools/mem_bench.gd) : banc de memoire : mesures declarees (lecture, ecriture, requete, reconstruction) sur stores factices de tailles parametrables, resultats horodates, comparaison.
TOOLs : membench_run, membench_report. Commande : /membench. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (bancs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelbenchkit (modeles) et perfmark (general) par la memoire, paliers par loadstepkit.

### 610. memlintkit

Contenu : MemLint (ai/tools/mem_lint.gd) : lint des stores : formats declares (champs obligatoires, tailles, types), ecarts listes avec positions, correction suggeree jamais appliquee sans validation.
TOOLs : memlint_run, memlint_rules. Commande : /memlint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (stores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : schemas par schemacheckkit, complement de memauditkit (inventaire) par la conformite, regles partagees avec memlintkit et doclint.

## Lot 62 (611-620) : autonomie v7 — cooperation multi-agents — priorite 2 (prolongement)

### 611. teamrosterkit

Contenu : TeamRoster (ai/core/team_roster.gd) : effectif : agents declares (nom, role, capacite, disponibilite), mise a jour a chaque changement, vue d'ensemble, plafonds.
TOOLs : roster_show, roster_set. Commande : /roster. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (effectifs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de missionkit (missions) par l'effectif, charge par agentloadkit, vue dans planboardkit.

### 612. taskauctionkit

Contenu : TaskAuction (ai/core/task_auction.gd) : attribution par encheres simples : une tache proposee, chaque agent declare un cout estime et une capacite, choix deterministe declare, journal.
TOOLs : auction_run, auction_log. Commande : /auction. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (encheres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : couts par estimkit, competences par skillmapkit, determinisme par graine (rngkit).

### 613. peerreviewkit

Contenu : PeerReview (ai/tools/peer_review.gd) : revue croisee : une production (code, reponse) relue par un second agent avec grille declaree, verdict et motifs, jamais de modification directe.
TOOLs : peerreview_submit, peerreview_verdict. Commande : /peerreview. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (soumissions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de selfcritiquekit (auto) par la revue croisee, grilles par criteriakit, verdicts dans trustscorekit.

### 614. consensuskit

Contenu : Consensus (ai/core/consensus.gd) : decision ponderee : options proposees, votes declares des agents (poids parametrables), regle de majorite declaree, decision journalisee.
TOOLs : consensus_run, consensus_log. Commande : /consensus. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (votes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de debatekit (debat) par la decision, seuils par votequorumkit, poids par skillmapkit.

### 615. editlockkit

Contenu : EditLock (ai/core/edit_lock.gd) : verrous d'edition : fichier ou ressource verrouille par un agent pour une duree plafonnee, demande de verrou en file, liberation declaree ou automatique.
TOOLs : editlock_acquire, editlock_release. Commande : /editlock. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verrous factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de filelockdetectkit (systeme) par la logique projet, conflits visibles dans planboardkit.

### 616. crewlogkit

Contenu : CrewLog (ai/core/crew_log.gd) : journal d'equipe : evenements de cooperation declares (attribution, verrou, revue, decision), entrees horodatees plafonnees, consultation filtree.
TOOLs : crewlog_append, crewlog_show. Commande : /crewlog. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de agentjournalkit (individuel) par l'equipe, sources de kpireportkit, consultation par logviewkit.

### 617. skillmapkit

Contenu : SkillMap (ai/core/skill_map.gd) : carte des competences : par agent, competences declarees avec niveaux mis a jour par resultats, consultation pour l'attribution, plafonds.
TOOLs : skillmap_show, skillmap_update. Commande : /skillmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : niveaux par resultats (streakkit), complement de skilltreekit (arbre utilisateur) par les agents, consomme par taskauctionkit.

### 618. delegkit

Contenu : Deleg (ai/core/deleg.gd) : delegation declaree : qui peut deleguer quoi a qui (matrice declaree), plafond de profondeur, refus explicites hors matrice, journal des delegations.
TOOLs : deleg_check, deleg_grant. Commande : /deleg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (matrices factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de permrolekit (roles) par la delegation, escalades par escalationkit, journal dans crewlogkit.

### 619. votequorumkit

Contenu : VoteQuorum (ai/core/vote_quorum.gd) : seuils de validation : pour chaque type d'action declare, nombre d'accords requis (quorum), comptage, refus documente, journal.
TOOLs : votequorum_set, votequorum_check. Commande : /quorum. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (seuils factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : consomme par consensuskit et peerreviewkit, complement de policykit (regles) par les seuils, journal dans crewlogkit.

### 620. synchrokit

Contenu : Synchro (ai/core/synchro.gd) : points de synchronisation : rendez-vous declares de l'equipe (etat partage, blocages, prochaines etapes), preparation automatique du point, compte rendu plafonne.
TOOLs : synchro_prepare, synchro_report. Commande : /synchro. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (points factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : declenchements par cronkit et schedkit, blocages par blockerkit, comptes rendus vers debriefkit.

## Lot 63 (621-630) : IA v7 — contexte et fenetres — priorite 3 (prolongement)

### 621. ctxbudgetkit

Contenu : CtxBudget (ai/core/ctx_budget.gd) : budget de contexte : repartition declaree du contexte entre sections (systeme, historique, sources, exemples), suivi de consommation, alerte de depassement.
TOOLs : ctxbudget_set, ctxbudget_status. Commande : /ctxbudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (couts) par le contexte, sections cartes par ctxmapkit, ajustement par ctxslimkit.

### 622. ctxrankkit

Contenu : CtxRank (ai/core/ctx_rank.gd) : selection du contexte pertinent : candidats scores (recence, similarite, utilite passee), top N plafonne injecte, journal des selections.
TOOLs : ctxrank_select, ctxrank_set. Commande : /ctxrank. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (candidats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : similarite par knnkit et embedcachekit, utilite par successpatternkit, complement de contextreusekit.

### 623. ctxslimkit

Contenu : CtxSlim (ai/core/ctx_slim.gd) : condensation de l'historique : tranches anciennes resumees (resume declare, plafonne), origine conservee, condensation reversible par rejeu.
TOOLs : ctxslim_condense, ctxslim_status. Commande : /ctxslim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tranches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : resumes par lengthfitkit, rejeu par ctxreplaykit, complement de permanent_context_injection.

### 624. windowrollkit

Contenu : WindowRoll (ai/core/window_roll.gd) : fenetre glissante : eviction par tranches de conversation avec ancres protegees, comptabilite de la fenetre, rapport d'eviction.
TOOLs : windowroll_set, windowroll_status. Commande : /windowroll. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fenetres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : ancres par anckorkit et pinmemkit, complement de turncachekit, eviction par evictkit.

### 625. ctxdiffkit

Contenu : CtxDiff (ai/core/ctx_diff.gd) : evolution du contexte : ce qui a change entre deux tours (sections ajoutees, retirees, modifiees), rapport compact, suivi des derives.
TOOLs : ctxdiff_show. Commande : /ctxdiff. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tours factices), (2) TOOL + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complements de difftextkit (texte) par le contexte, derives alarmees par driftwatchkit.

### 626. anckorkit

Contenu : Anchor (ai/core/anchor.gd) : ancres de contexte : passages declares jamais evictes (contraintes, decisions, criteres), liste plafonnee, verification que les fenetres les respectent.
TOOLs : anchor_add, anchor_list. Commande : /anchor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ancres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de pinmemkit (memoire) par la fenetre, respect verifie par windowrollkit, alimentation par consentkit.

### 627. ctxreplaykit

Contenu : CtxReplay (ai/tools/ctx_replay.gd) : rejeu de conversation : reconstruction d'un historique condense depuis les resumes et points d'ancrage, verification de coherence, rapport.
TOOLs : ctxreplay_run, ctxreplay_check. Commande : /ctxreplay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (historiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : consomme par ctxslimkit et windowrollkit, coherence par schemacheckkit, complement de sessionkit.

### 628. ctxstitchkit

Contenu : CtxStitch (ai/core/ctx_stitch.gd) : couture de tranches : assemblage declare de tranches de contexte longues (coutures horodatees, ordre stable), plafonds, verification d'integrite.
TOOLs : ctxstitch_build, ctxstitch_verify. Commande : /ctxstitch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tranches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ctxstitchkit pour les longues sessions, integrite par crckit, consommation par ctxbudgetkit.

### 629. ctxmapkit

Contenu : CtxMap (ai/core/ctx_map.gd) : carte du contexte courant : sections, tailles, sources et ages affiches, comparaison de deux cartes, export plafonne.
TOOLs : ctxmap_show, ctxmap_export. Commande : /ctxmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memmapkit (memoire) par le contexte, consomme par ctxbudgetkit et ctxdiffkit.

### 630. ctxauditkit

Contenu : CtxAudit (ai/tools/ctx_audit.gd) : audit du contexte : doublons, passages caducs (dates depassees), hors-sujet declares, score de qualite du contexte, rapport.
TOOLs : ctxaudit_run, ctxaudit_report. Commande : /ctxaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (contextes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : doublons par dedupmemkit (principe), caducite par freshrankkit, complement de a11yauditkit (interface) par le contexte.

## Lot 64 (631-640) : fichiers v4 — surveillance et coherence — priorite 4 (prolongement)

### 631. dirwatchkit

Contenu : DirWatch (ai/tools/dir_watch.gd) : surveillance de dossier : balayage periodique plafonne (horloge injectable), changements detectes (ajouts, suppressions, tailles), alertes declarees, rapport.
TOOLs : dirwatch_watch, dirwatch_status. Commande : /dirwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dossiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de hotreloadkit (rechargement) par la surveillance, alertes par healthkit, plafonds par iobudgetkit.

### 632. fssnapkit

Contenu : FsSnap (ai/tools/fs_snap.gd) : instantanes d'arborescence : capture declaree (chemins, tailles, horodatages) plafonnee, comparaison de deux instantanes, export, retention.
TOOLs : fssnap_take, fssnap_diff. Commande : /fssnap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (captures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de treecomparekit (comparaison directe) par les instantanes, retention par archivelitekit, diff alimente par dirwatchkit.

### 633. orphanfilekit

Contenu : OrphanFile (ai/tools/orphan_file.gd) : fichiers orphelins : fichiers presents mais non references par le projet (scenes, scripts, ressources), detection declaree, rapport, jamais de suppression directe.
TOOLs : orphanfile_scan, orphanfile_report. Commande : /orphan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (projets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : references par resdepkit, quarantaine par quarantkit, complement de ignorekit.

### 634. naminglintkit

Contenu : NamingLint (ai/tools/naming_lint.gd) : conventions de nommage : regles declares (prefixes, casse, suffixes) pour fichiers et noeuds, ecarts listes avec positions, rapport.
TOOLs : naminglint_run, naminglint_rules. Commande : /naminglint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (noms factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de doclint (documentation) par le nommage, casse par caseconvkit, regles dans standardskit.

### 635. utfguardkit

Contenu : UtfGuard (ai/tools/utf_guard.gd) : encodages : detection des encodages declares (BOM, non UTF-8), conversion suggeree jamais appliquee sans validation, rapport par fichier.
TOOLs : utfguard_scan, utfguard_convert. Commande : /utfguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices multi-encodages), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de encodfixkit (correction ciblee) par le balayage, BOM connus de l'extracteur v2.4, conversion par writeguard.

### 636. lineendkit

Contenu : LineEnd (ai/tools/line_end.gd) : fins de ligne : detection LF/CRLF/CR par fichier, normalisation declaree (cible par type de fichier), rapport, jamais d'ecriture sans validation.
TOOLs : lineend_scan, lineend_fix. Commande : /lineend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de utfguardkit (encodage) par les fins de ligne, cibles declarees dans standardskit, ecriture par writeguard.

### 637. heavyfilekit

Contenu : HeavyFile (ai/tools/heavy_file.gd) : gros fichiers : seuils declares, rapport des fichiers lourds par dossier, conseils de fractionnement declares, suivi d'evolution.
TOOLs : heavyfile_scan, heavyfile_report. Commande : /heavyfile. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de bigdirkit (dossiers) par les fichiers, fractionnement par streamloadkit, suivi par memregresskit (principe).

### 638. filededupkit

Contenu : FileDedup (ai/tools/file_dedup.gd) : fichiers dupliques : detection par hachage declare, groupes de doublons, conservation proposee jamais appliquee sans validation, rapport.
TOOLs : filededup_scan, filededup_report. Commande : /filededup. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : hachage par binpack, complement de dupcodekit (code) par les fichiers, suppression par trashkit.

### 639. fspermkit

Contenu : FsPerm (ai/tools/fs_perm.gd) : permissions et attributs : lecture seule, dates, attributs declares, rapport des anomalies (fichier non modifiable attendu modifiable), suivi.
TOOLs : fsperm_scan, fsperm_report. Commande : /fsperm. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (attributs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de writeguard (protection d'ecriture) par le diagnostic, anomalies vers healthkit, suivi par filelockdetectkit.

### 640. trashkit

Contenu : Trash (ai/core/trash.gd) : corbeille interne : suppression douce (deplacement vers dossier clos horodate), restauration verifiee, retention declaree plafonnee, journal.
TOOLs : trash_put, trash_restore. Commande : /trash. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (deplacements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de securewipekit (effacement final) par la suppression douce, retention par memprunekit (principe), restauration par restoretestkit (principe).

## Lot 65 (641-650) : reseau local v4 — resilience — priorite 5 (prolongement)

### 641. failoverkit

Contenu : FailOver (ai/core/fail_over.gd) : bascule de service : points de terminaison declares par ordre de preference, bascule sur echec verifie, retour au principal possible, journal.
TOOLs : failover_set, failover_status. Commande : /failover. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (services factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sante par probekit et endpointhealthkit, complement de failoverkit pour ollama et llama.cpp, journal dans connlogkit.

### 642. probekit

Contenu : Probe (ai/core/probe.gd) : sondes periodiques : services locaux declares (ollama, pont, ports), sondes plafonnees a intervalles declares, historique court, alertes.
TOOLs : probe_set, probe_status. Commande : /probe. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sondes factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de endpointhealthkit (bilan) par la periodicite, alertes vers heartbeatkit, declencheurs de failoverkit.

### 643. throttlekit

Contenu : Throttle (ai/core/throttle.gd) : limitation de debit : debit maximal declare vers chaque service local, mise en file au-dela, respect verifie, rapport.
TOOLs : throttle_set, throttle_status. Commande : /throttle. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (debits factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de loadlevellingkit (charge globale) par le reseau, files par queueschedkit, jamais d'attente active.

### 644. jitterkit

Contenu : Jitter (ai/tools/jitter.gd) : gigue et latence locale : mesures declarees par service (min, médian, max sur fenetre plafonnee), historique court, rapport, alerte de derive.
TOOLs : jitter_measure, jitter_report. Commande : /jitter. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de latencysimkit (simulation) par la mesure reelle, derives vers driftwatchkit (principe), rapports dans kpireportkit.

### 645. hostsfilekit

Contenu : HostsFile (ai/tools/hosts_file.gd) : noms locaux : correspondances nom -> adresse declarees pour les services du projet, resolution locale verifiee, rapport des noms morts.
TOOLs : hostsfile_set, hostsfile_check. Commande : /hosts. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (correspondances factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netconfigkit (configuration) par les noms, consommation par failoverkit et probekit.

### 646. portguardkit

Contenu : PortGuard (ai/tools/port_guard.gd) : ports du projet : ports declares (11434, 8765, 8079, 8080), detection de conflits avant demarrage, rapport, conseils declares.
TOOLs : portguard_check, portguard_report. Commande : /portguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (ports factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de procwallkit (processus) par les ports, conflits vers envcheckkit, ports documentes dans orchestration-locale.

### 647. netdegradekit

Contenu : NetDegrade (ai/core/net_degrade.gd) : modes degrades reseau : hors-ligne declare, mode file (actions differees), mode reduit (sans services distants), transitions journalisees.
TOOLs : netdegrade_set, netdegrade_status. Commande : /netdegrade. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (modes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de offlinefirstkit (principe) par les modes, files par offlinequeuekit, declencheurs par probekit.

### 648. connlogkit

Contenu : ConnLog (ai/tools/conn_log.gd) : journal des connexions : connexions aux services locaux horodatees (service, resultat, duree), historique plafonne, consultation filtree.
TOOLs : connlog_show, connlog_stats. Commande : /connlog. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (evenements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de telemkit (telemetrie) par les connexions, consultation par logviewkit, statistiques dans kpireportkit.

### 649. echocheckkit

Contenu : EchoCheck (ai/tools/echo_check.gd) : echo de verification : requete minimale declaree par service, comparaison de la reponse attendue, verdict rapide, plafonds.
TOOLs : echocheck_run, echocheck_set. Commande : /echocheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echos factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de probekit (periodique) par la verification profonde, consomme par failoverkit, toolechokit (protocole) pour les TOOLs.

### 650. netdrillkit

Contenu : NetDrill (ai/tools/net_drill.gd) : exercices de panne : simulation declaree d'un service hors-ligne (sans toucher au reeel), comportement du projet verifie (files, modes degrades), rapport.
TOOLs : netdrill_run, netdrill_report. Commande : /netdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (simulations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de oomdrillkit (memoire) par le reseau, netmockkit (simulation IA) pour les mocks, resultats dans kpireportkit.

## Lot 66 (651-660) : Godot specifique v3 — scenes et ressources — priorite 5 (prolongement)

### 651. nodeauditkit

Contenu : NodeAudit (ai/tools/node_audit.gd) : audit des arbres : profondeurs, nombres de noeuds, noms doublons, noeuds vides declarees, rapport par scene, plafonds.
TOOLs : nodeaudit_run, nodeaudit_report. Commande : /nodeaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (arbres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenemetricskit (mesures) par l'arbre, budgets par scenebudgetkit, conventions par naminglintkit.

### 652. signalmapkit

Contenu : SignalMap (ai/tools/signal_map.gd) : carte des signaux : emetteurs et receveurs declares, signaux sans receveur, receveurs sans emetteur, rapport, plafonds.
TOOLs : signalmap_build, signalmap_show. Commande : /signalmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cartes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de signalkit (bus) par la carte, orphelins vers orphanfilekit (principe), vue texte dans uidocs.

### 653. resdepkit

Contenu : ResDep (ai/tools/res_dep.gd) : dependances de ressources : graphe scene -> ressources declare, cycles detectes, profondeurs, rapport, plafonds.
TOOLs : resdep_build, resdep_show. Commande : /resdep. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de importgraphkit (scripts) par les ressources, cycles par digraphkit (principe), export dans docgenkit.

### 654. preloadauditkit

Contenu : PreloadAudit (ai/tools/preload_audit.gd) : audit des chargements : preload et load declares, chemins valides verifies, doublons de chargement, rapport, plafonds.
TOOLs : preloadaudit_run, preloadaudit_report. Commande : /preloadaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chargements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complements de respathcheckkit (chemins) et lazyinitkit (differé), garde ResourceLoader.exists, doublons par filededupkit (principe).

### 655. scenebudgetkit

Contenu : SceneBudget (ai/tools/scene_budget.gd) : budgets par scene : noeuds, scripts, ressources declares par scene, depassements signales, rapport, plafonds.
TOOLs : scenebudget_set, scenebudget_report. Commande : /scenebudget. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenemetricskit (mesures) par les budgets, cibles dans standardskit, depassements vers healthkit.

### 656. bootorderkit

Contenu : BootOrder (ai/core/boot_order.gd) : ordre de demarrage : sequence declaree des services du projet (autoloads, ponts, stores), verification de l'ordre reel, ecarts signales, rapport.
TOOLs : bootorder_declare, bootorder_check. Commande : /bootorder. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de autoloadorderkit (autoloads) par les services, demarrage par safebootkit et envcheckkit, ordre documente dans uidocs.

### 657. importguardkit

Contenu : ImportGuard (ai/tools/import_guard.gd) : coherence des imports : fichiers .import declares coherents avec leurs sources, ressources a reimporter detectees, rapport, jamais d'ecriture sans validation.
TOOLs : importguard_scan, importguard_report. Commande : /importguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de uidcheckkit (uid) par les .import, coherence par schemacheckkit, anomalies vers dirwatchkit.

### 658. shaderguardkit

Contenu : ShaderGuard (ai/tools/shader_guard.gd) : shaders : balayage declare des fichiers shader, motifs d'erreur connus, declarations non supportees en gl_compatibility signalees, rapport.
TOOLs : shaderguard_scan, shaderguard_report. Commande : /shaderguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de shaderkit (creation) par la garde, compatibilite gl_compatibility de project.godot, previsualisation par shader_preview.

### 659. inputmapkit

Contenu : InputMap (ai/tools/input_map.gd) : carte des entrees : actions declarees, conflits de raccourcis detectes, actions sans affectation, rapport, plafonds.
TOOLs : inputmap_audit, inputmap_report. Commande : /inputmap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (actions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de inputcheckkit (entrees runtime) par la carte, raccourcis par keybindkit et shortcutcoachkit, conventions dans standardskit.

### 660. sceneloadkit

Contenu : SceneLoad (ai/tools/scene_load.gd) : temps de chargement : mesure declaree du chargement des scenes (factice en test, reelle en usage), seuils, rapport, plafonds.
TOOLs : sceneload_measure, sceneload_report. Commande : /sceneload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de scenemetricskit (structure) par le temps, seuils par scenebudgetkit, mesures dans kpireportkit.

## Lot 67 (661-670) : experience des agents v3 — comprehension des taches — priorite 5 (prolongement)

### 661. taskbriefkit

Contenu : TaskBrief (ai/core/task_brief.gd) : brief standardise : objectif, contraintes, criteres de sortie, ressources declarees pour chaque tache, format commun aux agents, plafonds.
TOOLs : taskbrief_write, taskbrief_read. Commande : /brief. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (briefs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de handoverkit (passation) par le brief initial, criteres par criteriakit, briefs dans taskhistorykit.

### 662. clarifykit

Contenu : Clarify (ai/core/clarify.gd) : questions de clarification : ambiguites detectees dans un brief (termes non definis, criteres absents), liste bornee de questions, journal des reponses.
TOOLs : clarify_ask, clarify_resolve. Commande : /clarify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (briefs ambigus factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de assumptionkit (hypothèses) par les questions, reponses par humanloopkit, glossaire par jargonkit.

### 663. criteriakit

Contenu : Criteriakit (ai/core/criteria.gd) : criteres d'acceptation : criteres declares mesurables pour une tache, verification a la fin, verdict par critere, journal.
TOOLs : criteria_declare, criteria_check. Commande : /criteria. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contractkit (contrats de donnees) par les criteres de tache, verdicts dans donemarkkit, grilles de peerreviewkit.

### 664. walkthroughkit

Contenu : Walkthrough (ai/tools/walkthrough.gd) : demonstration pas a pas : sequence declaree d'une tache reussie (etapes, commandes, resultats attendus), reutilisable comme reference, plafonds.
TOOLs : walkthrough_record, walkthrough_play. Commande : /walkthrough. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mainpathkit (chemin nominal teste) par la demonstration documentee, source pour exemplarkit, consultation dans helpkit.

### 665. jargonkit

Contenu : Jargon (ai/tools/jargon.gd) : jargon du projet : termes declares avec definitions courtes, detection des termes non definis dans un texte, consultation, plafonds.
TOOLs : jargon_define, jargon_check. Commande : /jargon. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (termes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glossarykit (glossaire general) par le projet, detection par ngramkit, alimente clarifykit.

### 666. firststepskit

Contenu : FirstSteps (ai/core/first_steps.gd) : premiers pas : parcours guide declare d'un nouvel agent dans le projet (etapes, verifications, lectures), progression suivie, plafonds.
TOOLs : firststeps_start, firststeps_status. Commande : /firststeps. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de onboardkit et agentonboardkit par le parcours guide, lectures par uidocs, progression dans kpireportkit.

### 667. subtaskkit

Contenu : SubTask (ai/core/sub_task.gd) : decoupage standard : regles declares de decoupage d'une tache en sous-taches bornees (taille, criteres), verification du decoupage, rapport.
TOOLs : subtask_split, subtask_check. Commande : /subtask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (decoupages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de taskgraphkit (graphe) par les regles, ordre par depsortkit, decoupages de missionkit.

### 668. donemarkkit

Contenu : DoneMark (ai/core/done_mark.gd) : marque de fin : une tache est close seulement si tous ses criteres verifies (criteriakit), refus de cloture documente, journal des clotures.
TOOLs : donemark_check, donemark_close. Commande : /donemark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : criteres par criteriakit, complement de qualitygatekit (qualite) par la cloture, journal dans crewlogkit.

### 669. taskhistorykit

Contenu : TaskHistory (ai/tools/task_history.gd) : historique complet d'une tache : brief, actions, resultats, criteres, lecons, timeline horodatee plafonnee, export.
TOOLs : taskhistory_show, taskhistory_export. Commande : /taskhistory. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (timelines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de historykit (global) par la tache, sources de debriefkit et kpireportkit, export par dataportkit.

### 670. agentloadkit

Contenu : AgentLoad (ai/core/agent_load.gd) : charge par agent : taches en cours, capacite restante declaree, equilibrage suggere jamais impose, rapport, plafonds.
TOOLs : agentload_show, agentload_rebalance. Commande : /agentload. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (charges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cogloadkit (cognitive) par la charge de taches, effectif par teamrosterkit, capacite par runquotakit.

## Lot 68 (671-680) : analyse v2 — mesures de code — priorite 5 (prolongement)

### 671. cyclokit

Contenu : Cyclo (ai/tools/cyclo.gd) : complexite cyclomatique approximee : branches et boucles comptees par fonction GDScript, seuils declares, fonctions complexes listees, rapport.
TOOLs : cyclo_scan, cyclo_report. Commande : /cyclo. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fonctions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gdsmetrics (dump) par la complexite, seuils dans standardskit, rapport dans kpireportkit.

### 672. deadcodekit

Contenu : DeadCode (ai/tools/dead_code.gd) : code mort candidat : fonctions jamais referencees dans le projet (recherche declaree), liste proposee jamais supprimee sans validation, rapport.
TOOLs : deadcode_scan, deadcode_report. Commande : /deadcode. Tests : 8.
Jusqu'a compl�etion : (1) monolithe + tests (projets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : references par importgraphkit et resdepkit, suppression par trashkit, complement de analyskit (dump).

### 673. todoscankit

Contenu : TodoScan (ai/tools/todo_scan.gd) : balayage des TODO et FIXME : occurrences avec ages declares, tri par anciennete, rapport, plafonds.
TOOLs : todoscan_run, todoscan_report. Commande : /todoscan. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : ages par horloge injectable, alimente debtboardkit, complement de logscan TOOL de v6.46.

### 674. apiusekit

Contenu : ApiUse (ai/tools/api_use.gd) : usage des API Godot : appels declares rares ou deprecies detectes, alternatives suggerees declarees, rapport, plafonds.
TOOLs : apiuse_scan, apiuse_report. Commande : /apiuse. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (appels factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de migration 4.6->4.7 (savoir socle-godot), alternatives documentees dans uidocs, rapport dans kpireportkit.

### 675. stylelintkit

Contenu : StyleLint (ai/tools/style_lint.gd) : style GDScript : conventions declares (nommage, ordre des declarations, longueur de ligne), ecarts listes avec positions, rapport.
TOOLs : stylelint_run, stylelint_rules. Commande : /stylelint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : conventions du savoir (style de code), complement de doclint (documentation) par le style, regles dans standardskit.

### 676. typelintkit

Contenu : TypeLint (ai/tools/type_lint.gd) : typage : fonctions sans types declares, variables non typees, conversions implicites candidates, rapport, plafonds.
TOOLs : typelint_scan, typelint_report. Commande : /typelint. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : regle du savoir (typage strict avec as), complement de stylelintkit, seuils dans standardskit.

### 677. awaitscankit

Contenu : AwaitScan (ai/tools/await_scan.gd) : attentes : await mal encadres declares, attentes actives candidates (boucles de sommeil), signaux preferes suggerees, rapport.
TOOLs : awaitscan_run, awaitscan_report. Commande : /awaitscan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : regle du savoir (jamais d'attente active), complement de backoffkit (delais) par la detection, rapport dans kpireportkit.

### 678. constpoolkit

Contenu : ConstPool (ai/tools/const_pool.gd) : constantes dupliquees : valeurs declarees presentes dans plusieurs fichiers, candidats de mutualisation proposes, rapport, jamais de modification directe.
TOOLs : constpool_scan, constpool_report. Commande : /constpool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (constantes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de dupcodekit (code) par les constantes, mutualisation dans zerokit (principe), rapport dans debtboardkit.

### 679. funcsizekit

Contenu : FuncSize (ai/tools/func_size.gd) : taille des fonctions : nombre de lignes declare par fonction, seuils, fonctions longues listees, rapport.
TOOLs : funcsize_scan, funcsize_report. Commande : /funcsize. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (fonctions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de cyclokit (complexite) par la taille, seuils dans standardskit, rapport dans kpireportkit.

### 680. importgraphkit

Contenu : ImportGraph (ai/tools/import_graph.gd) : graphe d'imports : dependances entre scripts GDScript declarees, cycles detectes, scripts les plus dependus, rapport.
TOOLs : importgraph_build, importgraph_show. Commande : /importgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de resdepkit (ressources) par les scripts, cycles par digraphkit (principe), export dans docgenkit.

## Lot 69 (681-690) : utilitaires v4 — priorite 5 (prolongement)

### 681. spankit

Contenu : Span (ai/tools/span.gd) : intervalles : unions, intersections, trous et fusion d'intervalles declares, verification de couverture, plafonds.
TOOLs : span_merge, span_cover. Commande : /span. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (intervalles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rangecalc absent, utilisation par covermapkit (plages), plafonds par budgetkit.

### 682. bitfieldkit

Contenu : BitField (ai/tools/bit_field.gd) : champs de bits declares : drapeaux nommes dans un entier, lecture, ecriture, verification, description declaree, plafonds.
TOOLs : bitfield_get, bitfield_set. Commande : /bitfield. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (drapeaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de binpack (paquets) par les drapeaux nommes, descriptions documentees dans uidocs.

### 683. cursorkit

Contenu : Cursor (ai/tools/cursor.gd) : curseur de texte : positions, deplacements declares (mot, ligne, borne), selections bornees, verification, plafonds.
TOOLs : cursor_move, cursor_select. Commande : /cursor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de linewrapkit (mise en page) par la navigation, utilisation par editorplugin.

### 684. textfoldkit

Contenu : TextFold (ai/tools/text_fold.gd) : pliage de texte : sections declarees (niveaux, bornes), pliage et depliage, carte des plis, plafonds.
TOOLs : textfold_fold, textfold_map. Commande : /textfold. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (sections factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de glancekit (apercu) par les plis, utilisation par editorplugin, sections par textfoldkit.

### 685. indentkit

Contenu : Indent (ai/tools/indent.gd) : normalisation d'indentation : tabs/espaces declares, largeur declaree, conversion proposee jamais appliquee sans validation, rapport.
TOOLs : indent_scan, indent_fix. Commande : /indent. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fichiers factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : regle du savoir (here-strings GDScript en tabs), complement de lineendkit (fins de ligne), ecriture par writeguard.

### 686. caseconvkit

Contenu : CaseConv (ai/tools/case_conv.gd) : conversions de casse : camel, snake, kebab, avec exceptions declares (sigles, chiffres), aller-retour verifies, plafonds.
TOOLs : caseconv_convert, caseconv_check. Commande : /caseconv. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de slugkit (slugs) par les casses, utilisation par naminglintkit, exceptions dans standardskit.

### 687. aligntextkit

Contenu : AlignText (ai/tools/align_text.gd) : alignement de colonnes : colonnes declarees (separateur, largeur, alignement), rendu plafonne, verification, rapport.
TOOLs : aligntext_render, aligntext_check. Commande : /aligntext. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tableaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tablekit (donnees) par le rendu texte, largeur par readmodekit, utilisation par kpireportkit.

### 688. escapekit

Contenu : Escape (ai/tools/escape.gd) : echappements : echappement et desechappement declares par format (JSON, regex, glob, shell), aller-retour verifies, plafonds.
TOOLs : escape_encode, escape_decode. Commande : /escape. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (chaines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de jsonkit (JSON) par les autres formats, utilisation par regextest et cmdkit, formats documentes dans uidocs.

### 689. dicekit

Contenu : Dice (ai/tools/dice.gd) : distributions simples : de a N faces, piece, pondere numerique, graine injectable, series deterministes, plafonds.
TOOLs : dice_roll, dice_series. Commande : /dice. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tirages factices, graine injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rngkit (nombres) et randpickkit (listes) par les distributions, graines par testseedkit.

### 690. timemarkkit

Contenu : TimeMark (ai/tools/time_mark.gd) : marques de temps : formats declares (compact, lisible, ISO), parse valide, ecarts lisibles (il y a X minutes), horloge injectable.
TOOLs : timemark_format, timemark_diff. Commande : /timemark. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de datekit (calendrier) par les formats, utilisation par connlogkit et crewlogkit, locales par i18nkit.

## Lot 70 (691-700) : gouvernance — bilan 700 et vision — priorite 5 (cloture)

### 691. govsreportkit

Contenu : GovReport (ai/tools/gov_report.gd) : rapport de gouvernance : conformite declaree (standards, regles), dettes ouvertes, risques courants, synthese unique, plafonds.
TOOLs : govsreport_run, govsreport_show. Commande : /govreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (donnees factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de standardskit, debtboardkit et riskregkit, complement de projectreportkit (volet 4), export dans kpireportkit.

### 692. riskregkit

Contenu : RiskReg (ai/core/risk_reg.gd) : registre des risques : risques declares avec probabilite et impact qualitatifs (echelles declarees), suivi des mitigations, revue periodique, plafonds.
TOOLs : riskreg_add, riskreg_review. Commande : /riskreg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alimente govsreportkit, revues par reviewcadencekit, complement de failureatlaskit (echecs passes) par les risques futurs.

### 693. debtboardkit

Contenu : DebtBoard (ai/core/debt_board.gd) : tableau des dettes techniques : dettes declares (source, motif, cout estime), priorites, ages, resolution suivie, plafonds.
TOOLs : debtboard_add, debtboard_show. Commande : /debt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (dettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : alimente par todoscankit et constpoolkit, complement de backlogkit (evolutions) par les dettes, synthese dans govsreportkit.

### 694. standardskit

Contenu : Standards (ai/core/standards.gd) : standards du projet : conventions declares (nommage, style, seuils, formats) consultables par tous les modules, versionnage des standards, rapport d'ecarts.
TOOLs : standards_get, standards_set. Commande : /standards. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (standards factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : consomme par naminglintkit, stylelintkit, scenebudgetkit et cyclokit, complement de principleskit (volet 5) par les standards techniques.

### 695. reviewcadencekit

Contenu : ReviewCadence (ai/core/review_cadence.gd) : cadences de revue : revues declares (code, securite, dettes, risques) a intervalles declares, echeances suivies, rappels, plafonds.
TOOLs : reviewcadence_set, reviewcadence_due. Commande : /cadence. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echeances factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : declenchements par cronkit, revues de riskregkit et debtboardkit, complement de dailydigestkit (digest) par les cadences.

### 696. decisionlogkit

Contenu : DecisionLog (ai/core/decision_log.gd) : journal des decisions : contexte, options considerees, choix retenu, motifs, consequences declarees, consultation par periode, plafonds.
TOOLs : decisionlog_add, decisionlog_show. Commande : /decisions. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (decisions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de adrkit (volet 3) par le journal continu, alimente debriefkit et visionkit, consultation par helpkit.

### 697. feedbacklogkit

Contenu : FeedbackLog (ai/core/feedback_log.gd) : journal des retours : retours utilisateur horodatees (theme, verdict, action suivie), themes recurrents, suivi des actions, plafonds.
TOOLs : feedbacklog_add, feedbacklog_themes. Commande : /feedback. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (retours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de feedbackweightkit (pondere IA) par le journal humain, alimente visionkit et nextstepskit, themes dans kpireportkit.

### 698. nextstepskit

Contenu : NextSteps (ai/core/next_steps.gd) : prochaines etapes : file courte declaree (trois a cinq etapes maximum), priorites, echeances declarees, revision periodique, rapport.
TOOLs : nextsteps_set, nextsteps_show. Commande : /nextsteps. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (files factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de backlogkit (long terme) par la file courte, alimente par feedbacklogkit et debtboardkit, revision par reviewcadencekit.

### 699. bilankit

Contenu : Bilan (ai/tools/bilan.gd) : bilan des 700 : inventaire complet des monolithes (presence, tests, TOOLs, commandes, standards), couverture par lot, dettes declarees, rapport unique.
TOOLs : bilan_run, bilan_report. Commande : /bilan. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rollupkit (300), epiloguekit (500) et consolidkit (600) par le bilan 700, dettes vers debtboardkit, indicateurs dans kpireportkit.

### 700. visionkit

Contenu : Vision (ai/core/vision.gd) : vision long terme : document vivant declare (objectifs, priorites, horizons), rafraichi periodiquement depuis les retours et les bilans, consultation, plafonds.
TOOLs : vision_show, vision_refresh. Commande : /vision. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de visionrefreshkit (volet 5) par le document vivant, sources de feedbacklogkit, debriefkit et bilankit, relais de maintrelaykit.