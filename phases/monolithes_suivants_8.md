# Roadmap 100 nouveaux monolithes Mandelkraft v1.0 — volet 8 (701 a 800)

Suite des roadmaps volet 1 (1 a 100), volet 2 (101 a 200), volet 3 (201 a 300), volet 4 (301 a 400), volet 5 (401 a 500), volet 6 (501 a 600) et volet 7 (601 a 700). Ces 100 monolithes suivants (701 a 800, lots 71 a 80) sont a construire UNIQUEMENT apres la completetion totale des volets 1 a 7, au sens de la definition de completetion (9 criteres) du volet 1. Reference projet Mandelkrafter (Godot 4.7 + Ollama local). Aucun volet VCMI (exclu du projet sur demande de Jules). Aucune collision avec les 189 modules existants du dump, ni learningkit, ni les 700 noms des volets 1 a 7 (verification mecanique faite contre les listes completes).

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
10. Dependances : plusieurs monolithes de ce volet s'appuient sur ceux des volets 1 a 7 (tiermemkit, memindexkit, longmemkit, memquotakit, debriefkit, skillmapkit, criteriakit, redactkit, quotegroundkit, contractkit, fixturekit, mockclockkit, testseedkit, protocoverkit, probekit, failoverkit, queueschedkit, runquotakit, loadlevellingkit, thermalwatchkit, powermodekit, archivelitekit, exportkit, buildkit, releasecheckkit, standardskit, debtboardkit, bilankit, visionkit, etc.). Ne commencer un monolithe que lorsque ses dependances des volets precedents sont completes. La liste des dependances figure dans chaque entree.

## Lot 71 (701-710) : memoire v8 — memoire multimedia et spatiale — priorite 1 (prolongement)

### 701. imgmemkit

Contenu : ImgMem (ai/core/img_mem.gd) : memoire d'images : vignettes plafonnees des images traitees, recherche par description declaree, retention, rapport.
TOOLs : imgmem_add, imgmem_search. Commande : /imgmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (vignettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : images de imggenkit, recherche par ftindexkit (principe), plafonds par memquotakit.

### 702. soundmemkit

Contenu : SoundMem (ai/core/sound_mem.gd) : memoire de sons : empreintes courtes declarees (duree, intensite), recherche par criteres, retention plafonnee, rapport.
TOOLs : soundmem_add, soundmem_search. Commande : /soundmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (empreintes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sons de audiokit et sfxkit, plafonds par memquotakit, consultation dans logviewkit (principe).

### 703. posmemkit

Contenu : PosMem (ai/core/pos_mem.gd) : memoire spatiale : positions et zones declarees (fenetres, panneaux, points d'interet), rappel a la demande, plafonds.
TOOLs : posmem_save, posmem_recall. Commande : /posmem. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (positions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de spatialkit (geometrie) par la memoire, zones par pinpanelkit (principe), persistance par sessionkit.

### 704. memgraphkit

Contenu : MemGraph (ai/core/mem_graph.gd) : graphe d'associations : liens declares entre souvenirs (cause, suite, contraire), traversee plafonnee, chemins les plus forts, rapport.
TOOLs : memgraph_link, memgraph_walk. Commande : /memgraph. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (graphes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de digraphkit (algorithme) par la memoire, traversee par heapkit (file de priorite), liens depuis debriefkit.

### 705. memreplaykit

Contenu : MemReplay (ai/tools/mem_replay.gd) : rejeu de souvenirs : sequence declaree d'evenements passes rejouee pas a pas (horodatages, etats), verification de coherence, rapport.
TOOLs : memreplay_run, memreplay_check. Commande : /memreplay. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ctxreplaykit (contexte) par la memoire, sources de taskhistorykit, coherence par schemacheckkit.

### 706. memtagkit

Contenu : MemTag (ai/core/mem_tag.gd) : etiquettes de souvenirs : taxonomie declaree (themes, types, projets), application manuelle ou suggeree, filtrage, rapport de repartition.
TOOLs : memtag_add, memtag_filter. Commande : /memtag. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etiquettes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de memindexkit (mots clefs) par la taxonomie, suggestions par knnkit (principe), taxonomie dans standardskit.

### 707. memscorekit

Contenu : MemScore (ai/core/mem_score.gd) : score d'importance : facteurs declares (usage, recence, lien avec decisions), score par souvenir, reclassement plafonne, rapport.
TOOLs : memscore_set, memscore_report. Commande : /memscore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scores factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de freshrankkit (recence seule) par le score compose, usage par usagestatkit, reclassement par idlefreekit.

### 708. memcoolkit

Contenu : MemCool (ai/core/mem_cool.gd) : refroidissement progressif : passage declare chaud -> tiede -> froid selon inactivite, actions par niveau (compression, archivage), rapport.
TOOLs : memcool_set, memcool_status. Commande : /memcool. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (niveaux factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de tiermemkit (niveaux) par la transition, compression par compressmemkit, archivage par memarchkit.

### 709. memarchkit

Contenu : MemArch (ai/core/mem_arch.gd) : archivage des souvenirs froids : paquets horodates declares, retenus plafonnes, restauration verifiee, journal.
TOOLs : memarch_pack, memarch_restore. Commande : /memarch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de coldstorekit (donnees) par les souvenirs, paquets par binpack (principe), restauration par restoretestkit (principe).

### 710. memstorykit

Contenu : MemStory (ai/tools/mem_story.gd) : recit de session : reconstruction narrative declaree des evenements d'une session (etapes, decisions, resultats), plafonds, export.
TOOLs : memstory_build, memstory_export. Commande : /memstory. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (recits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de taskhistorykit et crewlogkit, complement de debriefkit (bilan) par le recit, export par dataportkit.

## Lot 72 (711-720) : autonomie v8 — apprentissage par l'experience — priorite 2 (prolongement)

### 711. ritualkit

Contenu : Ritual (ai/core/ritual.gd) : routines detectees : sequences d'actions repetees detectees (fenetre declaree), proposition de routine jamais imposee, validation, journal.
TOOLs : ritual_scan, ritual_save. Commande : /ritual. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de habitkit (volet 4) par la detection, execution par macrokit, validation par consentkit.

### 712. exploopkit

Contenu : ExpLoop (ai/core/exp_loop.gd) : boucle d'experience : essai declare, mesure, lecon extraite, ajustement du parametre cible, historique plafonne, rapport.
TOOLs : exploop_run, exploop_report. Commande : /exploop. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (cycles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de promptevolvekit (prompts) par les parametres generaux, mesures par metricstorekit, lecons vers debriefkit.

### 713. drillkit

Contenu : Drill (ai/tools/drill.gd) : exercices repetes : epreuve declaree rejouee pour renforcer une competence, scores suivis, progression, plafonds.
TOOLs : drill_run, drill_scores. Commande : /drill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (epreuves factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : competences par skillmapkit, scores dans skillbenchkit, complement de oomdrillkit et netdrillkit (drills techniques).

### 714. mimickit

Contenu : Mimic (ai/core/mimic.gd) : imitation : reprise declaree d'une sequence ayant reussi (adaptation des parametres declares), verification avant application, journal.
TOOLs : mimic_copy, mimic_run. Commande : /mimic. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sequences factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de successpatternkit et walkthroughkit, verification par criteriakit, complement de exemplarkit (exemples) par les sequences.

### 715. explorekit

Contenu : Explore (ai/core/explore.gd) : exploration declaree : zones inconnues du projet (modules non testes, options non explorees), budget plafonne, comptes rendus, rapport.
TOOLs : explore_run, explore_report. Commande : /explore. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de blindspotkit (angles morts) par l'exploration active, budget par budgetkit, resultats vers mistakekit (principe).

### 716. mistakekit

Contenu : Mistake (ai/core/mistake.gd) : registre des erreurs : erreurs passees declarees avec cause et lecon, consultation avant une tache similaire, themes recurrents, plafonds.
TOOLs : mistake_add, mistake_recall. Commande : /mistakes. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (erreurs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de postmortemkit (incidents) par le registre courant, themes par feedbacklogkit (principe), consultation dans clarifykit.

### 717. skillbenchkit

Contenu : SkillBench (ai/tools/skill_bench.gd) : banc de competences : epreuves declarees par competence, scores horodates, comparaison dans le temps, rapport.
TOOLs : skillbench_run, skillbench_report. Commande : /skillbench. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (epreuves factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de modelbenchkit (modeles) par les competences, niveaux par masterykit, scores vers skillmapkit.

### 718. habitguardkit

Contenu : HabitGuard (ai/core/habit_guard.gd) : garde-fous des routines : une routine jamais imposee sans validation, plafond d'impact declare, revue periodique des routines actives, rapport.
TOOLs : habitguard_review, habitguard_set. Commande : /habitguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (routines factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ritualkit (detection) par la garde, revues par reviewcadencekit, validation par consentkit.

### 719. progresskit

Contenu : Progress (ai/core/progress.gd) : suivi de progression : par competence et par objectif declare, pas d'avancement horodates, historique plafonne, rapport.
TOOLs : progress_show, progress_mark. Commande : /progress. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (pas factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de milestonekit (jalons) par la progression fine, objectifs par roadmapperkit, affichage dans kpireportkit.

### 720. masterykit

Contenu : Mastery (ai/core/mastery.gd) : niveaux de maitrise : seuils declares par competence (debutant, courant, expert), promotion sur scores verifies, historique, rapport.
TOOLs : mastery_set, mastery_status. Commande : /mastery. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (niveaux factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : scores de skillbenchkit, complement de skillmapkit (carte) par les niveaux, seuils dans standardskit.

## Lot 73 (721-730) : IA v8 — verrouillage des sorties — priorite 3 (prolongement)

### 721. outguardkit

Contenu : OutGuard (ai/core/out_guard.gd) : garde des sorties : verifications declares avant affichage d'une reponse IA (format, motifs interdits, longueur), verdict, journal.
TOOLs : outguard_check, outguard_set. Commande : /outguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sorties factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de safetygatekit (entrees) par les sorties, regles par outpolicykit, motifs par outmaskkit.

### 722. outformatkit

Contenu : OutFormat (ai/core/out_format.gd) : formats de sortie : gabarits declares (champs, ordre, styles), verification de conformite, rapport, plafonds.
TOOLs : outformat_check, outformat_set. Commande : /outformat. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (gabarits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de answercheckkit (contrat de reponse) par les gabarits, schemas par schemacheckkit (principe), gabarits dans standardskit.

### 723. outtrimkit

Contenu : OutTrim (ai/core/out_trim.gd) : troncature propre : frontieres declares (phrase, paragraphe, bloc), suffixes declares, jamais de coupure en plein mot, rapport.
TOOLs : outtrim_trim, outtrim_set. Commande : /outtrim. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (textes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de lengthfitkit (budget) par la troncature, largeur par linewrapkit (principe), plafonds par ctxbudgetkit.

### 724. outsignaturekit

Contenu : OutSignature (ai/core/out_signature.gd) : signature des sorties : modele, horodatage, graine et version declares apposes sur chaque sortie, verification de la signature, journal.
TOOLs : outsignature_apply, outsignature_verify. Commande : /outsign. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (signatures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : completude par versionstampkit, hachage par binpack (principe), complement de provenancekit (volet 5) par les sorties IA.

### 725. outauditkit

Contenu : OutAudit (ai/tools/out_audit.gd) : audit des sorties : echantillon declare de sorties passees, criteres declares (format, ton, ancrage), score, rapport.
TOOLs : outaudit_run, outaudit_report. Commande : /outaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echantillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de a11yauditkit (interface) et ctxauditkit (contexte) par les sorties, criteres par outpolicykit, rapport dans kpireportkit.

### 726. outfallbackkit

Contenu : OutFallback (ai/core/out_fallback.gd) : sorties de repli : messages declares quand l'IA echoue ou depasse un delai (jamais de silence), choix du message par cause, journal.
TOOLs : outfallback_set, outfallback_pick. Commande : /outfallback. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echecs factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de degradelibkit (modes) par les messages, causes par toolerrorcodekit, journal dans connlogkit.

### 727. outmaskkit

Contenu : OutMask (ai/core/out_mask.gd) : masquage dans les sorties IA : motifs declares masques (cles, chemins, noms) avant affichage, comptes rendus de masquage, plafonds.
TOOLs : outmask_apply, outmask_rules. Commande : /outmask. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sorties factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de redactkit (sorties generales) par le flux IA, motifs partages avec leakscankit, journal dans audittrailkit.

### 728. outsamplekit

Contenu : OutSample (ai/core/out_sample.gd) : echantillons de calibration : exemples declares de sorties bonnes et mauvaises par type de tache, injection plafonnee, rapport de couverture.
TOOLs : outsample_add, outsample_pick. Commande : /outsample. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (echantillons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de exemplarkit (few-shot) par les contre-exemples, couverture par protocoverkit (principe), usage par ctxrankkit.

### 729. outpolicykit

Contenu : OutPolicy (ai/core/out_policy.gd) : politiques de sortie : interdits, ton, longueur et format declares par contexte, application verifiee, journal des refus.
TOOLs : outpolicy_set, outpolicy_check. Commande : /outpolicy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (politiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de policykit (regles generales) par les sorties, consomme par outguardkit, politiques dans standardskit.

### 730. outverifykit

Contenu : OutVerify (ai/tools/out_verify.gd) : verification finale : somme de controles declares (format, motifs, ancrage, signature) en un verdict unique, journal des verdicts, plafonds.
TOOLs : outverify_run, outverify_report. Commande : /outverify. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (controles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : controles de outformatkit, outmaskkit, quotegroundkit et outsignaturekit, complement de releasecheckkit (version) par la sortie.

## Lot 74 (731-740) : securite v5 — secrets et sessions — priorite 3 (prolongement)

### 731. secretlifekit

Contenu : SecretLife (ai/core/secret_life.gd) : cycle de vie des secrets : creation, usage, expiration declares, alertes d'anciennete, journal des usages, plafonds.
TOOLs : secretlife_status, secretlife_expire. Commande : /secretlife. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : stockage par vaultkit, rotation par rotakeykit, complement de secretlifekit pour les jetons cloud saga.

### 732. sessionguardkit

Contenu : SessionGuard (ai/core/session_guard.gd) : garde de session : duree declaree, expiration, revalidation declaree, journal des sessions, plafonds.
TOOLs : sessionguard_set, sessionguard_check. Commande : /sessionguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (sessions factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de sessionkit (preferences) par la securite, journal dans authlogkit, revalidation par consentkit.

### 733. tokenbucketkit

Contenu : TokenBucket (ai/core/token_bucket.gd) : budget d'appels : jetons declares par fenetre (nombre d'appels par service), refill declare, refus documente au-dela, journal.
TOOLs : tokenbucket_set, tokenbucket_status. Commande : /tokenbucket. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (buckets factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de budgetkit (couts) par le nombre d'appels, refill par horloge injectable, journal dans connlogkit.

### 734. passpolicykit

Contenu : PassPolicy (ai/core/pass_policy.gd) : politique de mots de passe locaux : longueur minimale, renouvellement declares, verification de conformite, jamais de stockage en clair, journal.
TOOLs : passpolicy_set, passpolicy_check. Commande : /passpolicy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (politiques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : stockage par vaultkit et cryptkit, complement de authkit (authentification) par la politique, regles dans standardskit.

### 735. keyescrowkit

Contenu : KeyEscrow (ai/core/key_escrow.gd) : sauvegarde de secours des cles : enveloppes declarees chiffrees, restauration verifiee par epreuve, journal, plafonds.
TOOLs : keyescrow_seal, keyescrow_open. Commande : /keyescrow. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (enveloppes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : chiffrement par cryptkit, complement de vaultkit (stockage) par le secours, restauration par restoretestkit (principe).

### 736. authlogkit

Contenu : AuthLog (ai/tools/auth_log.gd) : journal d'authentification : tentatives horodatees (succes, echecs, origine declaree), alertes d'echecs repetes, historique plafonne.
TOOLs : authlog_show, authlog_alerts. Commande : /authlog. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tentatives factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de audittrailkit (actions) par l'authentification, alertes vers healthkit, consultation par logviewkit.

### 737. devicetrustkit

Contenu : DeviceTrust (ai/core/device_trust.gd) : appareils de confiance : empreintes declarees, validation humaine a l'ajout, retrait declare, journal.
TOOLs : devicetrust_add, devicetrust_list. Commande : /devicetrust. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (empreintes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de confinekit (domaines) par les appareils, validation par consentkit, journal dans authlogkit.

### 738. dataexitkit

Contenu : DataExit (ai/tools/data_exit.gd) : garde des sorties de donnees : verification declaree avant tout paquet sortant du projet (contenu, motifs, destination declaree), verdict, journal.
TOOLs : dataexit_check, dataexit_report. Commande : /dataexit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paquets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de leakscankit (motifs) par la destination, exports de exportkit et dataportkit, verdicts dans audittrailkit.

### 739. privacyzonekit

Contenu : PrivacyZone (ai/core/privacy_zone.gd) : zones privees : dossiers declares jamais indexes, jamais exportes, jamais listes dans les rapports, verification du respect, journal.
TOOLs : privacyzone_set, privacyzone_check. Commande : /privacy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zones factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : respecte par ftindexkit et semsearch (garde), complement de privacykit (principes) par les zones, verification par dirwatchkit (principe).

### 740. breachdrillkit

Contenu : BreachDrill (ai/tools/breach_drill.gd) : exercice de fuite : simulation declaree d'une fuite (fichier sensible dans un export), detection par les gardes, reponse chronometree, rapport.
TOOLs : breachdrill_run, breachdrill_report. Commande : /breachdrill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (simulations factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netdrillkit (panne) et oomdrillkit (memoire) par la securite, detection par leakscankit et dataexitkit, rapports dans kpireportkit.

## Lot 75 (741-750) : donnees v5 — series temporelles — priorite 4 (prolongement)

### 741. timeserieskit

Contenu : TimeSeries (ai/tools/time_series.gd) : series temporelles : points horodates plafonnes, consultation par plage, agregats simples, export, plafonds.
TOOLs : timeseries_add, timeseries_range. Commande : /timeseries. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : base de aggwindowkit et trendkit, stockage par metricstorekit, export par seriesiokit.

### 742. aggwindowkit

Contenu : AggWindow (ai/tools/agg_window.gd) : agregation par fenetres : fenetres declares (taille, pas), somme, moyenne, min, max par fenetre, rapport, plafonds.
TOOLs : aggwindow_run, aggwindow_report. Commande : /agg. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fenetres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : entrees de timeserieskit, complement de telemkit (telemetrie) par l'agregation, resultats dans kpireportkit.

### 743. trendkit

Contenu : Trend (ai/tools/trend.gd) : tendances : pente simple declaree sur une fenetre, seuils d'alerte, tendance par mesure, rapport.
TOOLs : trend_calc, trend_report. Commande : /trend. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : entrees de timeserieskit, alertes par alertrulekit, complement de driftwatchkit (derive IA) par les mesures generales.

### 744. peakhuntkit

Contenu : PeakHunt (ai/tools/peak_hunt.gd) : recherche de pics : seuils declares, pics listes avec contextes, rapport, plafonds.
TOOLs : peakhunt_scan, peakhunt_report. Commande : /peakhunt. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : entrees de timeserieskit, complement de peakguardkit (reaction) par la detection, pics dans kpireportkit.

### 745. gapfillkit

Contenu : GapFill (ai/tools/gap_fill.gd) : trous de serie : detection des manques, interpolation declaree plafonnee (lineaire, constante), rapport des interpolations.
TOOLs : gapfill_scan, gapfill_fill. Commande : /gapfill. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series a trous factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : entrees de timeserieskit, complement de offlinequeuekit (files) par les trous, jamais d'invention de donnees hors interpolation declaree.

### 746. seriesiokit

Contenu : SeriesIO (ai/tools/series_io.gd) : import/export de series : formats declares (JSON, CSV, colonnes), conversion verifiee, plafonds, rapport.
TOOLs : seriesio_export, seriesio_import. Commande : /seriesio. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (conversions factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : formats par ndjsonkit et csvflowkit, complement de dataportkit (general) par les series, verification par schemacheckkit.

### 747. downsampkit

Contenu : DownSamp (ai/tools/down_samp.gd) : sous-echantillonnage : pas declares, methodes declares (premier, dernier, moyenne), plafonds, rapport de reduction.
TOOLs : downsamp_run, downsamp_report. Commande : /downsamp. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : entrees de timeserieskit, complement de payloadcompactkit (reseau) par les series, affichage dans logviewkit (principe).

### 748. seriesshiftkit

Contenu : SeriesShift (ai/tools/series_shift.gd) : comparaison decalee : une serie comparee a elle-meme decalee d'un pas declare, correlations simples declarees, rapport.
TOOLs : seriesshift_run, seriesshift_report. Commande : /seriesshift. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : entrees de timeserieskit, complement de trendkit (pente) par le decalage, plafonds par budgetkit.

### 749. metricstorekit

Contenu : MetricStore (ai/core/metric_store.gd) : magasin de mesures : mesures declares enregistrees (nom, valeur, horodatage), retention declaree, consultation, plafonds.
TOOLs : metricstore_put, metricstore_get. Commande : /metrics. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de usagestatkit (usage) et telemkit par le magasin, retention par memprunekit (principe), consomme par kpireportkit.

### 750. alertrulekit

Contenu : AlertRule (ai/core/alert_rule.gd) : regles d'alerte : conditions declares sur les mesures (seuil, tendance), silences declares, declenchements journalises, plafonds.
TOOLs : alertrule_set, alertrule_check. Commande : /alertrule. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : mesures de metricstorekit, complement de healthkit (sante) par les regles, declenchements visibles dans logviewkit.

## Lot 76 (751-760) : interface v5 — aide visuelle et annotations — priorite 4 (prolongement)

### 751. highlightkit

Contenu : Highlight (ai/ui/highlight.gd) : surlignage : couleurs et motifs declares, surlignages persistes par fichier, liste plafonnee, effacement declare.
TOOLs : highlight_add, highlight_clear. Commande : /highlight. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (surlignages factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de annotkit (annotations) par le surlignage, couleurs par colorkit et colorscalekit, persistance par sessionkit.

### 752. marginnotekit

Contenu : MarginNote (ai/ui/margin_note.gd) : notes en marge : notes ancrees par ligne declaree, plafond par fichier, liste, export.
TOOLs : marginnote_add, marginnote_list. Commande : /marginnote. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (notes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de notekit (notes generales) par l'ancrage ligne, export par dataportkit, plafonds par memquotakit.

### 753. badgekit

Contenu : Badge (ai/ui/badge.gd) : badges d'etat : badges declares (couleurs, compteurs) par panneau, mise a jour plafonnee, liste, rapport.
TOOLs : badge_set, badge_show. Commande : /badge. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (badges factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ui (UiToast) par les badges, etats de healthkit et heartbeatkit, conventions dans standardskit.

### 754. tiptextkit

Contenu : TipText (ai/ui/tip_text.gd) : infobulles : textes declares par element, delais d'affichage declares, plafond de longueur, desactivation declaree.
TOOLs : tiptext_set, tiptext_toggle. Commande : /tips. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (infobulles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de helpdockit (aide dock) par les infobulles, textes par i18nkit, conventions dans uicopykit.

### 755. legendkit

Contenu : Legend (ai/ui/legend.gd) : legendes : conventions de couleurs et symboles declares, panneau de legende, verification de coherence, rapport.
TOOLs : legend_show, legend_set. Commande : /legend. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (legendes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de colorkit (couleurs) par la legende, coherence avec badgekit et highlightkit, conventions dans standardskit.

### 756. overlaykit

Contenu : Overlay (ai/ui/overlay.gd) : calques d'aide : affichage temporaire declare (guides, mesures, grilles), plafond de calques, fermeture declaree, journal.
TOOLs : overlay_show, overlay_close. Commande : /overlay. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (calques factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de focusringkit (focus) par les calques, jamais de modale bloquante, conventions dans standardskit.

### 757. tourpointkit

Contenu : TourPoint (ai/ui/tour_point.gd) : points de visite : sequence declaree de zones de l'interface (etapes, textes), progression suivie, reprise, plafonds.
TOOLs : tourpoint_start, tourpoint_next. Commande : /tour. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parcours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de firststepskit (parcours agent) par la visite utilisateur, textes par i18nkit, progression dans progresskit.

### 758. statuslinekit

Contenu : StatusLine (ai/ui/status_line.gd) : ligne d'etat : segments declares (service, tache, budget), rafraichissement plafonne, ordre declare, rapport.
TOOLs : statusline_set, statusline_show. Commande : /statusline. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (segments factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : segments de probekit, tokenbucketkit et queueschedkit, complement de ui (statut ollama) par la personnalisation.

### 759. quickrefkit

Contenu : QuickRef (ai/ui/quick_ref.gd) : reference rapide : raccourcis et commandes courantes declares, panneau plafonne, recherche par prefixe, export.
TOOLs : quickref_show, quickref_search. Commande : /quickref. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (references factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de cmdkit et keybindkit, complement de helpkit (aide) par la reference rapide, export par dataportkit.

### 760. focusringkit

Contenu : FocusRing (ai/ui/focus_ring.gd) : anneau de focus : mise en evidence declaree de l'element actif (couleur, epaisseur), navigation au clavier suivie, desactivation declaree.
TOOLs : focusring_set, focusring_toggle. Commande : /focusring. Tests : 7.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : accessibilite par a11ykit et contrastkit, complement de keybindkit (raccourcis) par le retour visuel, conventions dans standardskit.

## Lot 77 (761-770) : tests v6 — contrats entre modules — priorite 5 (prolongement)

### 761. modcontractkit

Contenu : ModContract (ai/tools/mod_contract.gd) : contrats entre modules : signatures declarees (entrees, sorties, erreurs), verification croisee, ruptures detectees, rapport.
TOOLs : modcontract_declare, modcontract_check. Commande : /modcontract. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (contrats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de contractkit (contrats de donnees) par les modules, ruptures vers sigcheckkit, rapport dans kpireportkit.

### 762. crosscheckkit

Contenu : CrossCheck (ai/tools/cross_check.gd) : verifications croisees : deux modules testes ensemble sur un scenario declare, resultats compares aux attendus, rapport, plafonds.
TOOLs : crosscheck_run, crosscheck_report. Commande : /crosscheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (scenarios factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de mainpathkit (chemin nominal) par les paires, scenarios de fixturegenkit, resultats dans testledgerkit.

### 763. roundtripkit

Contenu : RoundTrip (ai/tools/round_trip.gd) : aller-retours : serialize puis deserialize declares, egalite verifiee, ecarts listes, rapport, plafonds.
TOOLs : roundtrip_run, roundtrip_report. Commande : /roundtrip. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (objets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : formats de binserkit, jsonkit et binpack, complement de compatshieldkit (comportements) par les donnees.

### 764. mockmatrixkit

Contenu : MockMatrix (ai/tools/mock_matrix.gd) : matrice de mocks : services factices declares par module, coherence des reponses factices, rapport, plafonds.
TOOLs : mockmatrix_build, mockmatrix_check. Commande : /mockmatrix. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mocks factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de netmockkit (reseau) par la matrice, coherence par schemacheckkit, usage par crosscheckkit.

### 765. faultinjectkit

Contenu : FaultInject (ai/tools/fault_inject.gd) : injection de fautes : erreurs simulees declares aux bornes (fichier absent, reponse vide, delai depasse), comportement verifie, rapport.
TOOLs : faultinject_run, faultinject_report. Commande : /faultinject. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (fautes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de redteamkit (scenarios) par les bornes systematiques, resultats dans testledgerkit, rapport dans kpireportkit.

### 766. sigcheckkit

Contenu : SigCheck (ai/tools/sig_check.gd) : signatures publiques : methodes publiques declarees des modules, changements cassants detectes entre versions, rapport.
TOOLs : sigcheck_scan, sigcheck_report. Commande : /sigcheck. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (signatures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de gdscript_symbol_map (symboles) par les ruptures, historique par versionstampkit, rapport dans govsreportkit.

### 767. apitourkit

Contenu : ApiTour (ai/tools/api_tour.gd) : tour d'API : chaque methode publique declaree appelee au moins une fois en test, couverture par module, rapport des oublis.
TOOLs : apitour_run, apitour_report. Commande : /apitour. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (tours factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de protocoverkit (protocole) par les methodes, symboles par gdscript_symbol_map, couverture dans covermapkit.

### 768. dualrunkit

Contenu : DualRun (ai/tools/dual_run.gd) : double execution : ancienne et nouvelle implementations comparees sur jeux declares, ecarts listes, verdict, plafonds.
TOOLs : dualrun_run, dualrun_report. Commande : /dualrun. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (paires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de regresscasekit (cas de regression) par la comparaison, jeux de fixturegenkit, verdicts dans testledgerkit.

### 769. compatshieldkit

Contenu : CompatShield (ai/tools/compat_shield.gd) : garde de compatibilite : comportements declares figes par tests (sorties, formats), rupture detectee, rapport.
TOOLs : compatshield_freeze, compatshield_check. Commande : /compatshield. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comportements factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de roundtripkit (donnees) par les comportements, figeages dans standardskit, ruptures dans govsreportkit.

### 770. testledgerkit

Contenu : TestLedger (ai/tools/test_ledger.gd) : registre des tests : inventaire declare (module, tests, statut, age du dernier passage), rapport, plafonds.
TOOLs : testledger_show, testledger_update. Commande : /testledger. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de testreportkit (campagne) par le registre durable, ages par horloge injectable, synthesis dans kpireportkit.

## Lot 78 (771-780) : orchestration locale v4 — ressources machine — priorite 5 (prolongement)

### 771. cpuguardkit

Contenu : CpuGuard (ai/core/cpu_guard.gd) : garde CPU : seuils declares, report des taches lourdes au-dela, fenetres declarees, rapport.
TOOLs : cpuguard_set, cpuguard_status. Commande : /cpuguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de thermalwatchkit (temperature) par la charge, report par loadlevellingkit, seuils dans standardskit.

### 772. ramwatchkit

Contenu : RamWatch (ai/core/ram_watch.gd) : garde RAM : seuils declares, purge d'urgence declaree (caches, index), alertes, rapport.
TOOLs : ramwatch_set, ramwatch_status. Commande : /ramwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de ramledgerkit (comptabilite) par la garde, purge par idlefreekit, alertes par alertrulekit.

### 773. diskguardkit

Contenu : DiskGuard (ai/core/disk_guard.gd) : garde disque : espace libre minimal declare, alertes, purge ciblee declaree (archives, instantanes), rapport.
TOOLs : diskguard_set, diskguard_status. Commande : /diskguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures injectees), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de diskusage TOOL de v6.46 par la garde, purge par memarchkit et archivelitekit, alertes par alertrulekit.

### 774. vramwatchkit

Contenu : VramWatch (ai/core/vram_watch.gd) : garde VRAM : budget declare, alertes de depassement, conseils declares (reduire la resolution, decharger), rapport.
TOOLs : vramwatch_set, vramwatch_status. Commande : /vramwatch. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (budgets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de footprintkit (budget global) par la VRAM, machine gtx 960 2 go (savoir), alertes par alertrulekit.

### 775. ecoshiftkit

Contenu : EcoShift (ai/core/eco_shift.gd) : modes d'alimentation : modes declares (eco, normal, performance), transitions declarees, effets sur les plafonds, journal.
TOOLs : ecoshift_set, ecoshift_status. Commande : /ecoshift. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (modes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de powermodekit (profil) par les transitions, plafonds ajustes pour cpuguardkit et vramwatchkit, journal dans connlogkit.

### 776. loadforecastkit

Contenu : LoadForecast (ai/core/load_forecast.gd) : prevision de charge : moyenne glissante declaree, prevision a court terme plafonnee, conseils de report, rapport.
TOOLs : loadforecast_run, loadforecast_report. Commande : /loadforecast. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (series factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : mesures de metricstorekit, complement de loadlevellingkit (plan) par la prevision, jamais de prediction non bornee.

### 777. jobpausekit

Contenu : JobPause (ai/core/job_pause.gd) : pause et reprise des taches de fond : etats declares (en cours, en pause, arrete), sauvegarde avant pause, reprise verifiee, journal.
TOOLs : jobpause_pause, jobpause_resume. Commande : /jobpause. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de resumepointkit (points) par la commande, sauvegarde atomique, journal dans crewlogkit.

### 778. reservecapkit

Contenu : ReserveCap (ai/core/reserve_cap.gd) : capacite reservee : part declaree des ressources gardee pour l'interface (jamais tout aux agents), verification, rapport.
TOOLs : reservecap_set, reservecap_status. Commande : /reservecap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (parts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de runquotakit (quotas agents) par la reserve interface, coherence avec cpuguardkit et ramwatchkit, seuils dans standardskit.

### 779. busyguardkit

Contenu : BusyGuard (ai/core/busy_guard.gd) : garde d'occupation : refus declare de nouvelle tache lourde si la machine est occupee (seuils declares), file d'attente, rapport.
TOOLs : busyguard_check, busyguard_set. Commande : /busyguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etats factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de wipguardkit (limite logique) par la charge machine, files par queueschedkit, seuils de loadforecastkit.

### 780. loadreportkit

Contenu : LoadReport (ai/tools/load_report.gd) : rapport de charge : synthese declaree (CPU, RAM, disque, VRAM, files), tendances, conseils, export plafonne.
TOOLs : loadreport_run, loadreport_export. Commande : /loadreport. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (mesures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de cpuguardkit, ramwatchkit, diskguardkit, vramwatchkit et queueschedkit, complement de memreportkit (memoire) par la charge globale.

## Lot 79 (781-790) : Godot specifique v4 — export et build — priorite 5 (prolongement)

### 781. exportguardkit

Contenu : ExportGuard (ai/tools/export_guard.gd) : garde des presets d'export : coherence declares (chemins, plateformes, filtres), verification avant export, rapport.
TOOLs : exportguard_check, exportguard_report. Commande : /exportguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (presets factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : presets de export_presets.cfg (base v6.57), complement de exportkit (execution) par la garde, verdicts dans testledgerkit.

### 782. buildprecheckkit

Contenu : BuildPreCheck (ai/tools/build_precheck.gd) : pre-verification de build : dependances declarees presentes, fichiers critiques, verdict avant lancement, rapport.
TOOLs : buildprecheck_run, buildprecheck_report. Commande : /buildpre. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (verifications factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de releasecheckkit (version) par le build, dependances par resdepkit, verdicts dans artifactkit.

### 783. buildpostcheckkit

Contenu : BuildPostCheck (ai/tools/build_postcheck.gd) : post-verification de build : artefacts presents, tailles declares, lancement factice declare, verdict, rapport.
TOOLs : buildpostcheck_run, buildpostcheck_report. Commande : /buildpost. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (artefacts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de buildprecheckkit (avant) par l'apres, artefacts dans artifactkit, verdicts dans testledgerkit.

### 784. artifactkit

Contenu : Artifact (ai/core/artifact.gd) : registre des artefacts : builds horodates (fichier, taille, empreinte), retention declaree, consultation, plafonds.
TOOLs : artifact_register, artifact_list. Commande : /artifact. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (registres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : empreintes par binpack (principe), retention par archpolicykit, complement de buildkit (execution) par le registre.

### 785. zipguardkit

Contenu : ZipGuard (ai/tools/zip_guard.gd) : garde des zips : verification declaree d'integrite et de contenu attendu (fichiers, tailles), verdict, rapport.
TOOLs : zipguard_check, zipguard_report. Commande : /zipguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (zips factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : zips de exportkit (preset project) et buildkit, verification d'integrite par empreinte, verdicts dans artifactkit.

### 786. exportgridkit

Contenu : ExportGrid (ai/tools/export_grid.gd) : grille d'exports : presets declares x statuts (derrier passage, verdict), vue unique, rapport, plafonds.
TOOLs : exportgrid_show, exportgrid_update. Commande : /exportgrid. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (grilles factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : presets de export_presets.cfg, statuts de artifactkit, vue unique des presets et verdicts, synthese dans kpireportkit.

### 787. buildcachekit

Contenu : BuildCache (ai/core/build_cache.gd) : cache de build : empreintes declarees des entrees, reutilisation des sorties valides, invalidation declaree, plafonds.
TOOLs : buildcache_get, buildcache_invalidate. Commande : /buildcache. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (caches factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : empreintes par binpack (principe), complement de cachekit (ressources) par le build, eviction par evictkit (principe).

### 788. deploynotekit

Contenu : DeployNote (ai/tools/deploy_note.gd) : notes de deploiement : etapes declares par cible (windows, linux, web, macos), verification par etape, journal, plafonds.
TOOLs : deploynote_plan, deploynote_check. Commande : /deploynote. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (etapes factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : cibles de export_presets.cfg, complement de upgradepathkit (migrations) par le deploiement, journal dans crewlogkit.

### 789. buildrehearskit

Contenu : BuildRehears (ai/tools/build_rehears.gd) : repetition de build : essai complet declare en bac a sable (dossier temporaire plafonne), rapport d'ecarts, verdict.
TOOLs : buildrehears_run, buildrehears_report. Commande : /buildrehears. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (essais factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de canarykit (test limite) par l'essai complet, dossier temporaire plafonne et purgere a la fin, verdicts dans artifactkit.

### 790. shipkit

Contenu : Ship (ai/tools/ship.gd) : prise de version : procedure declaree de cloture d'une version (verifications, artefacts, notes, archive), verdict final, journal.
TOOLs : ship_run, ship_report. Commande : /ship. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (procedures factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : verifications de releasecheckkit et buildpostcheckkit, notes de releasenoteskit, archive par archivelitekit, cloture journalisee dans crewlogkit.

## Lot 80 (791-800) : gouvernance — bilan 800 et heritage — priorite 5 (cloture)

### 791. heritagekit

Contenu : Heritage (ai/core/heritage.gd) : heritage : document declare de ce qui est transmis (conventions, decisions, dettes, standards), consultation, mise a jour declaree, plafonds.
TOOLs : heritage_show, heritage_update. Commande : /heritage. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : sources de standardskit, decisionlogkit et debtboardkit, complement de archeokit (bilan) par la transmission, consultation dans helpkit.

### 792. successorkit

Contenu : Successor (ai/core/successor.gd) : plan de succession : qui reprend quoi (domaines, criteres de reprise, lectures declarees), verification de reprise, journal.
TOOLs : successor_plan, successor_check. Commande : /successor. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (plans factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de handoverkit (passation de tache) par la succession de projet, lectures par userguidekit, verification par firststepskit (principe).

### 793. archpolicykit

Contenu : ArchPolicy (ai/core/arch_policy.gd) : politique d'archivage : quoi archiver, quand, combien de temps (regles declares), application verifiee, rapport, plafonds.
TOOLs : archpolicy_set, archpolicy_check. Commande : /archpolicy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (regles factices, horloge injectable), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : execution par archivelitekit et memarchkit, complement de coldstorekit (froid) par la politique, regles dans standardskit.

### 794. govauditkit

Contenu : GovAudit (ai/tools/gov_audit.gd) : audit de gouvernance : conformite declaree aux standards (nommage, style, seuils, securite), ecarts listes, score, rapport periodique.
TOOLs : govaudit_run, govaudit_report. Commande : /govaudit. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (audits factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : standards de standardskit, complement de a11yauditkit (interface) par la gouvernance, cadence par reviewcadencekit, rapport dans kpireportkit.

### 795. roadmapguardkit

Contenu : RoadmapGuard (ai/core/roadmap_guard.gd) : garde de roadmap : suivi des volets (avancement declare, monolithes finis, restants), ecarts signales, rapport.
TOOLs : roadmapguard_status, roadmapguard_report. Commande : /roadmapguard. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (suivis factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de roadmapperkit (plan) par la garde des volets, statuts par lottrackerkit, rapport dans kpireportkit.

### 796. lottrackerkit

Contenu : LotTracker (ai/core/lot_tracker.gd) : suivi des lots : statut par lot (a faire, en cours, fini), monolithes finis et restants, historique declare, rapport.
TOOLs : lottracker_show, lottracker_mark. Commande : /lottracker. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (statuts factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de roadmapguardkit (volets) par les lots, sources de consolidkit et bilankit, vue dans kpireportkit.

### 797. knowledgesynckit

Contenu : KnowledgeSync (ai/core/knowledge_sync.gd) : synchronisation du savoir : comparaison declaree entre le savoir (documents) et l'etat reel des monolithes, desynchronisations signalees, rapport.
TOOLs : knowledgesync_check, knowledgesync_report. Commande : /ksync. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (comparaisons factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de knowledgesnapshotkit (volet 5) par la verification, inventaire par consolidkit (principe), rapports dans govsreportkit.

### 798. transitionkit

Contenu : Transition (ai/core/transition.gd) : transition de phase : criteres declares de passage d'une ere a l'autre (volets, versions), verification, journal des transitions.
TOOLs : transition_declare, transition_check. Commande : /transition. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (criteres factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de maintrelaykit (relais) par les criteres, historique par decisionlogkit, verification par readinesskit.

### 799. recapkit

Contenu : Recap (ai/tools/recap.gd) : recapitulatif des 800 : inventaire declare (presence, tests, TOOLs, commandes, standards), couverture par lot, dettes, rapport unique.
TOOLs : recap_run, recap_report. Commande : /recap. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (inventaires factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : complement de rollupkit (300), epiloguekit (500), consolidkit (600) et bilankit (700) par le bilan 800, dettes vers debtboardkit, indicateurs dans kpireportkit.

### 800. legacykit

Contenu : Legacy (ai/core/legacy.gd) : heritage final : point de depart declare pour la suite du projet (etat, acquis, ouvertures), consultation, rafraichissement declare, plafonds.
TOOLs : legacy_show, legacy_refresh. Commande : /legacy. Tests : 8.
Jusqu'a completetion : (1) monolithe + tests (documents factices), (2) TOOLs + commande, (3) i18n, (4) chainage, (5) validation Jules, (6) savoir. Evolutions : relais de visionkit (700) et heritagekit (791), complement de maintrelaykit (600) par le point de depart, rafraichissement par reviewcadencekit.