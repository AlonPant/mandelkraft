Mandelkraft


Vue d'ensemble

Projet : Mandelkrafter ("Mandelkraft"), un IDE Godot 4.7 autonome (clone de Google Antigravity), écrit en GDScript strictement typé. Le propriétaire du projet est Jules ; l'utilisateur y travaille avec des agents IA.

Génération : le projet est construit par des monolithes PowerShell build_mandelkraft_*.ps1 (115 fichiers dans la version v6.59 de novembre 2026) qui installent les fichiers .gd dans le répertoire cible mandelkraft/ (addon res://addons/mandelkrafter/). Un monolithe n'écrase jamais un fichier existant, encodage UTF-8 sans BOM.


Chaene d'outils PowerShell (ordre d'usage, codes de sortie)

1. _mandelkraft_extractor.ps1 : reconstitue les 18925 monolithes depuis les 100 parts projet_mandelkraft_part_*.txt (index : projet_mandelkraft_index_global.txt). Code 0 OK, 1 erreurs.
2. _corriger_mandelkraft.ps1 (+ _corriger_mandelkraft.bat) : correctif des familles de monolithes (phases A-E, idempotent). Code 0 OK, 1 defaut bloquant, 2 prerequis manquant.
3. _install_mandelkraft.ps1 : installateur universel (socle build_mandelkraft_base.ps1 puis chainage alphabetique de tous les monolithes, phase 2 scnegen en dernier) ; installe le projet dans mandelkraft/mandelkraft ; banniere PROJET ASSEMBLE et code 0 seulement si zero echec. Options : -Auto (completion sans question), -PasserScnegen, -ArretPremiereErreur.
4. _valider_mandelkraft.ps1 (+ _valider_mandelkraft.bat) : harnais de validation finale (integrite corpus, structure des monolithes, unicite class_name, chemins, socle 8 autoloads, tests). Rapport : _mandelkraft_validation_rapport.txt. Codes : 0 OK, 1 defauts, 2 prerequis manquant.
5. _mandelkraft_fusion.ps1 : reconstruit les 100 parts et l'index global depuis les monolithes.
6. _combine_txt.ps1 / _combine_log.ps1 / patch_mandelkraft_end.ps1 : outillage annexe (combinaison de parts, fin de parts).

Details des 6 agents de correction : rapports_agents/Agent 1.md a Agent 6.md.


Architecture agentique

Mandelkrafter

Projet de travail de l'utilisateur. Cette conversation se déroule dans le projet « Mandelkrafter ».

Détails connus





Projet Godot 4.7 + Ollama local (clone Antigravity). Construction par monolithes PowerShell build_mandelkraft_<nom>.ps1 livrés en fichiers texte au format blocs [START/build_mandelkraft_<nom>.ps1] … [build_mandelkraft_<nom>.ps1/END] (références : projet_mandelkraft_part_1.txt et part_2.txt dans la bibliothèque du projet).



VCMI exclu du projet sur demande de Jules. Validation finale de chaque monolithe par Jules (F5 sous Godot + /tests).



Roadmap complète du volet 5 (monolithes 401-500, lots 41-50) re-uploadée dans monolithes_suivants_5.md (59 055 octets, bibliothèque du projet) : elle couvre toute la ligne 401-500, y compris 443-500. Le .txt antérieur reste tronqué à 442 ; le .md fait foi.



Livré : lot 41 (401-410, mémoire v5) v1-0 puis v1-1 — streamloadkit, lazypackkit, compressmemkit, slabkit, peakguardkit, idlefreekit, footprintkit, memregresskit, gcpressurekit, loadlevellingkit. Livré : lot 42 (411-420, autonomie v5) v1-1 — redteamkit, trustscorekit, streakkit, policykit, exceptionkit, degradelibkit, timeoutlibkit, escalationkit, blindspotkit, assumptionkit. Livré : lot 43 (421-430, IA v5) v1-1 — promptevolvekit, feedbackweightkit, contextreusekit, modelrecipekit, successpatternkit, selfcritiquekit, confusionkit, driftwatchkit, queryrewritkit, biasguardkit. Livré : lot 44 (431-440, protocole/outils v2) v1-1 — tooldiffkit, toolechokit, toolperfkit, toolaliaskit, toolversionkit, protocolsimkit, toolgraphkit, toolresultkit, toolerrorcodekit, toolinspectkit. Livré : lot 45 (441-450, réseau local v3) v1-1 — netdiagkit, offlinequeuekit, endpointhealthkit, payloadcompactkit, netisolationkit, latencysimkit, netconfigkit, downloadguardkit, connpoolkit, offlinefirstkit. Livré : lot 46 (451-460, fichiers et arborescence v3) v1-1 — treecomparekit, fileclasskit, longpathkit, caseconflictkit, symlinkguardkit, filelockdetectkit, dupcodekit, bigdirkit, moveplankit, fshealthkit. Livré : lot 47 (461-470, Godot v2) v1-1. Livré : lot 48 (471-480, agents v2) v1-1 — agentonboardkit, agentetiquettekit, agentfatiguekit, agentshiftkit, agenttaskboardkit, agentmetricskit, agentquietkit, agentexplainkit, agentconflictkit, agentshadowkit. Livré : lot 49 (481-490, utilitaires) v1-1 — cbviskit, minifykit, regexbuilderkit, dotexportkit, mermaidgenkit, jsonpathkit, hashidkit, pagerkit, timeboxkit, colorscalekit. Livré : lot 50 (491-500, gouvernance finale et epilogue) v1-1 — qualificationkit, provenancekit, lineagekit, faqgenkit, visionrefreshkit, principleskit, statscenterkit, settingscenterkit, knowledgesnapshotkit, epiloguekit. VOLET 5 TERMINÉ : 100/100 monolithes (401-500) livrés.



Fichier unique 401-500 (demande explicite de l'utilisateur) : canvas mandelkraft-volet5-401-500 — COMPLET en v1-2 : 100/100 blocs (401-500), ~1,59 Mo, 100× « tests : 10/10 OK », 100 marqueurs v1-2, 100 charger_dico renforcés, 100 self_test renforcés, 100 en-têtes documentaires, ascii pur, sans walrus, jointures vérifiées. ⚠️ Ce canvas a été retrouvé VIDE à DEUX reprises (CANVAS.md purgé entre les tours, dossier resté en place) alors que les demi-fichiers (~0,8 Mo) et les canvas de lots (~150 Ko) persistent : suspicion de limite de taille par fichier autour de 1 Mo. Problème signalé à l'équipe plateforme. Stratégie fiable : considérer les deux demi-fichiers comme la livraison durable, et reconstruire le fichier unique au début de chaque tour qui en a besoin (concat des corps des demi-fichiers mandelkraft-volet5-401-450-v1-2 + mandelkraft-volet5-451-500-v1-2, tail -n +8 chacun, sed '/./,$!d', frontmatter 7 lignes ; découper corps puis assemblage en deux commandes à cause de la limite de 4 Mo écrits par commande). Reconstruit aussi par concat des 10 canvas de lots. Attention : cp/mv de /tmp vers le canvas échouent (« same file »), utiliser cat src > CANVAS.md ; la limite de 4 Mo écrits par commande bash impose de découper (corps puis assemblage final en deux commandes, et post-traitement de 2-3 lots par commande) ; la limite de 8 Mo du système de fichiers de session impose de purger /home/user/work/ et /tmp entre les lots.



Version v1-2 (demande explicite : « améliore tous ces 100 monolithes ») : appliquée par le post-processeur durable postprocesseur_v1-2.sh (base de connaissances, usage postprocesseur_v1-2.sh <entree_v1-1.txt> <sortie_v1-2.txt>, relançable). Améliorations par monolithe : (1) bump global v1-1 → v1-2 (MARQUEUR, messages, commentaires, chaînes métier) ; (2) charger_dico renforcé — le marqueur devient OBLIGATOIRE (if not d.has("marqueur") or String(d["marqueur"]) != MARQUEUR: return false), auparavant un dico sans marqueur était accepté ; (3) self_test renforcé — contrôle supplémentaire d'aller-retour vers_dico()/charger_dico() sur une instance vierge avec égalité profonde, compte de contrôles incrémenté dynamiquement (le lot 41 v1-1 mélangeait des self_test à 3 et 4 contrôles : le patch gère les deux) ; (4) en-tête documentaire en tête de chaque bloc (kit, module cible, garanties) inséré après [START/ ; (5) espaces en fin de ligne supprimés (sed 's/[[:blank:]]*$//') et lignes vides consécutives compressées (cat -s). Pièges découverts : grep -c retourne le code 1 quand le compte est 0 — avec set -e, toujours écrire $(grep -c ... || true) ; le bump doit être s/v1-1/v1-2/g global (des « v1-1 » sans tiret existent : messages ] v1-1 termine, commentaires .ps1 - v1-1, défauts args.get("version", "v1-1")). Les canvas v1-1 des lots restent en place comme historique ; les canvas v1-2 (mandelkraft-volet5-lot41-v1-2 à lot50-v1-2) sont la version courante.



Standard renforcé v1-1 (appliqué au lot 41) : const MARQUEUR: String = "<nom>kit-v1-1", méthodes vers_dico()/charger_dico() (validation stricte des types, refus de marqueur étranger), TOOLs <prefix>_export/<prefix>_import, un TOOL métier supplémentaire par kit, self_test enrichi, 10 tests headless (dont aller-retour d'instantané et refus d'import invalide).



Environnement : le workspace /home/user/work/ est réinitialisé entre les tours — tout doit être fait dans un seul tour, et la livraison passe obligatoirement par un canvas (seul artefact persistant). L'awk de l'environnement est minimaliste : pas de -f, et une variable non initialisée comparée à 0 est fausse (initialiser dans BEGIN).



Livraisons par canvas (layout actuel après purge demandée par l'utilisateur, aucun canvas ne s'affichait chez lui) : 5 fichiers de 20 monolithes mandelkraft-volet5-401-420-v1-2, -421-440-, -441-460-, -461-480-, -481-500- (~0,3-0,35 Mo chacun, 20 blocs, taille réputée fiable) + le fichier unique mandelkraft-volet5-401-500 (100 blocs, ~1,59 Mo, purgé entre les tours — le reconstruire depuis les 5 fichiers si besoin). Les canvas par lot (v1-0, v1-1, v1-2) et les demi-fichiers ont été supprimés lors de la purge ; les 5 fichiers de 20 sont désormais la source durable de reconstruction. Gabarit de collage : une ligne vide entre la dernière ligne du .ps1 et [...END], aucune ligne vide entre [...END] et le [START/... suivant. Frontmatter canvas : 6 lignes ---...--- PUIS une ligne vide (7 lignes avant le contenu) — piège : sed '6a\' insère un antislab littéral, utiliser printf complet ou corriger par sed '7s/^\\$//'.



Méthode générateur (demandée par l'utilisateur, à réutiliser pour chaque lot) : un script bash durable dans la base de connaissances reconstruit tout programmatiquement et est relançable après toute interruption. Générateurs en place : generateur_volet5_lot42.sh à generateur_volet5_lot50.sh (partie commune : tabify, gen_dico, templates, assemble <kit> <Classe> <prefix> <KITUP> <num> <module> <champs type:D/A/I> ; TESTLIST fixé avant chaque assemble ; section finale : nettoyage des .ps1 périmés, vérifications mécaniques ascii/walrus/here-strings/taille puis assemblage dans /home/user/work/mandelkraft_volet5_lot4N_v1-1.txt, 10 blocs START/END collés). Dérivation d'un nouveau générateur : copie du précédent + substitutions (gen45→gen46, lot45→lot46, GEN45→GEN46, plage et thème). Pièges : bash de l'environnement refuse les options (bash -n impossible, exécuter directement) ; awk minimaliste sans -f ; détection non-ASCII par LC_ALL=C grep -q '[^[:print:][:space:]]' (pas de tr -d '\0-\177') ; clé action réservée au dispatch (policykit utilise decision, trustscorekit action_faite) ; pas d'apostrophes, pas d'accents, pas de := dans le GDScript ; fragments en indentation 4 espaces convertis en tabs par tabify ; exactement 10 tests headless (7 métier dont persistence + self_test + export_import + import_invalide) ; la section finale doit rester APRÈS les kits dans le script (piège reproduit sur lots 44, 45 et 46 : après dérivation, toujours vérifier par grep -n "^# ============" et replacer la finale en fin) ; les .ps1 d'un lot précédent peuvent subsister dans le workspace, d'où le rm -f build_mandelkraft_*.ps1 en tête ; la vérification walrus du générateur doit ne porter que sur les here-strings extraits (awk "/= @'\$/{f=1;next} /^'@\$/ {f=0} f" + grep), car la ligne de self-check du template contient littéralement ':=' ; les here-strings s'ouvrent avec $Nom = @' (motif de comptage = @'$, pas ^= @'$) ; /tmp est volatil entre tours (ne pas y stocker la section finale du générateur).



Volet 13 (monolithes 1201-1500, gabarit v1.7 de Jules, 9 fichiers sources ~7,2 Mo re-uploadés 2026-11-25) : demandé « corrige et ameliore, livre par lots de 20 ou 10, en t aidant du savoir ci-joint » (le savoir = Mandelkraft_Instructions_Mistral_Work_Correction.md, 620 lignes : défauts D1-D9, règles GDScript/PowerShell §4, protocole §5). Les sources ont CRLF et 3 blocs d'en-tête (PROJECT_CONTEXT / INDEX_SUMMARY / AI_STRATEGY) hors gabarit (à couper du premier [START/build_mandelkraft_).



Défaut racine des 300 monolithes 1201-1500 (cause des 475 échecs du 2026-11-20, trouvé le 2026-11-25) : la fonction Convert-GdMarque du gabarit v1.7 — $Nettoye = $brut.Trim("r", "n") puis return $Nettoye.Replace("_T_", [char]9) — a deux effets : (a) les here-strings $GD_ENTETE_SOURCE / $GD_BLOCS_SOURCE ont TOUTES leurs lignes préfixées d'un _T_ (dont class_name, const, enum, func, commentaires) → après remplacement tout le GDScript est indenté d'une tabulation → parse error class body ; (b) le Trim supprime le NL final de chaque section et la concaténation $GD_Complet = ENTETE + BLOCS + QUEUE fusionne les lignes de jonction. Correction appliquée (niveau gabarit) : Convert-GdMarque devient 5 lignes — Trim inchangé, ajout $Nettoye = $Nettoye -replace "(?m)^_T_", "" (un seul T de tête retiré par ligne), return $Nettoye.Replace("_T_", [char]9) + "n". Les sections QUEUE/TEST utilisent des tabs réels sans T` (non affectées).



Outils durables volet 13 (base de connaissances, relançables) : correcteur_volet13.sh <src> <dst> (tr CR, remplacement textualisé du gabarit Convert-GdMarque par awk, coupure du premier [START, vérifications NS/NE, comptage NCORR=^\t\$Nettoye = \$Nettoye -replace "(?m)\^_T_", ""$ == NVG=^function Convert-GdMarque (compter uniquement les définitions, pas les appels !), ascii, walrus here-strings doubles et simples). audit_gabarit_v17.sh : équilibres accolades/parenthèses/crochets SANS contenu des chaînes "..." ni échappés (sinon fausses anomalies +2), here-strings appariés, walrus hors lignes de self-check, args nommés, fonctions dupliquées, horloge déclarée — awk avec -v sq="'" pour éviter les apostrophes dans le programme. Piège awk : programme minimaliste, minimiser les échappements exotiques (\^ dans un print awk est un échappement non défini).



Livrées volet 13 (par lots de 20, canvas type: code, language: powershell, via cat src > CANVAS.md jamais mv/cp) : mandelkraft-volet13-1201-1220-corrige à -1281-1300-corrige (5 canvas ~0,65 Mo, 20 blocs, 20/20 gabarits corrigés, ASCII pur, frontmatter 2 marqueurs ---). Restent à livrer : 1401-1500 (tranche suivante sur « continue », ~2 Mo). Quota de session 8 388 608 octets (uploads exclus, mais canvases+knowledge+work+tmp comptent) + 4 Mo écrits par commande bash (UN livreur par commande, jamais deux enchaînés). Les suppressions de canvas ont été RÉTABLIES plusieurs fois entre les tours (restauration plateforme, signalée) : au début de chaque tour, purger les canvas historiques restaurés (mandelkraft-volet5-lot4x-*, lot50-*, 401-450-v1-2, 451-500-v1-2, 401-500 vides) avant d'écrire, en gardant les 5 volet5-4xx-4xx-v1-2 et les volet13-*-corrige.



Kits 1301-1500 = socle v6.0 « volet 14 » de Jules (lot 131 et suivants), architecture DIFFÉRENTE du v1.7 (constaté le 2026-12-02) : pas de Convert-GdMarque, pas de marqueur _T_, pas de here-strings ENTETE/BLOCS ; le GDScript est inline colonne 0 dans $ContenuGD = @'...' (ici-string simple) + $DocMd = @'.... Chaque monolithe embarque SA propre vérification avant écriture : $TexteVerifie -match '[^\x00-\x7F]' -or -match ':=' -or accolades déséquilibrées -or pas de 'func self_test' et verification v11.00 : ascii, walrus ou indentation. Les 2 seules occurrences de := par kit sont ces lignes de self-check PowerShell. Le harnais v1.7 (func _h_, extends SceneTree, TOOLs _h_set/_h_report) est absent par conception : l'audit audit_gabarit_v17.sh produit des faux positifs (self_test absent, handlers absents, harnais absent, walrus 2) sur ce socle — ne pas « corriger » sur sa foi. Correction applicable : assainissement seulement (CR→LF, retrait des 3 blocs d'en-tête PROJECT_CONTEXT/INDEX_SUMMARY/AI_STRATEGY), fait par correcteur_volet13.sh (0/0 gabarits = normal ici).



Outil livreur durable : livrer_volet13.sh <source.txt> <P1> <P2> <label> — extrait les blocs P1..P2 (positions 1-based des lignes [START/ SEULEMENT : les 3 END d'en-tête précèdent le premier START et faussent un comptage incluant /END]), corrige, publie mandelkraft-volet13-<label>-corrige. Gère les fichiers de 50 kits (lots 20+20+10). Livrées 1301-1400 : 6 canvas (1301-1320, 1321-1340, 1341-1350, 1351-1370, 1371-1390, 1391-1400 ; 100 monolithes, ~2 Mo, blocs appariés, self_test présent ×3 mentions/kit, ASCII pur, zéro T).



Sources reçues le 2026-12-02 (uploads) : projet_mandelkraft_index_global.txt (index alphabétique kit → partie/lignes, sans numéros de monolithe ; la numérotation 1301+ suit l'ordre des fichiers lot_*) + projet_mandelkraft_part_1.txt à part_18.txt (~3,9 Mo chacun, biblio projet) + corpus_combine.txt (225 Ko). Non encore exploités pour le volet 13/14.

À compléter

Enrichir cette rubrique dès que l'utilisateur partage des informations durables : objectif du projet, outils, préférences de travail, documents de référence.



Autoload AIAgentManager (moteur multi-tours : plan → exécution → vérification), dispatch de TOOLs dans AIAgentManager._execute_tool.



Routage des modèles : Ollama local, ou cloud via SagaClient si le modèle commence par "gemini" (clé via /saga ou variable SAGA_API_KEY).



Mémoire permanente : AIMemoryStore, user://ia/souvenirs/ (contexte permanent, bilans de tâches).



Garde-fous : fin prématurée refusée, anti-dérive (tours sans outil), budget d'erreurs, cycles correctifs, plafond de tours (60 par défaut, max 15250).



Banc de tests : TOOL run_tests ou commande /tests (banc headless de res://tests/).



Chaque nouveau TOOL renvoie "ERROR" si le module (monolithe) correspondant n'a pas été exécuté.

Conventions de maintenance





Chaque monolithe est versionné (v6.x) avec un journal de changements en tête ; la mention « RE-COPIER ce monolithe » signale qu'il faut ré-exécuter le script.



Code GDScript : ASCII pur sans accents, indentation par tabs, pas d'inférence walrus non typée, pas de class_name sur un autoload, typage strict.



Vérifications standard en fin de chaque monolithe : non-ASCII, opérateur walrus, accolades déséquilibrées ; échec = exit 1.



Pour toute correction, se référer au monolithe source identifié dans l'index des monolithes.

Sources de vérité





Fichier de concaténation fourni par l'utilisateur (source actuelle : mandelkraft_project_full_utf8_accents.txt, 115 monolithes, délimiteurs [START/nom_fichier] ... [nom_fichier/END], index des plages de lignes dans la section INDEX_SUMMARY).



PDF « Apprentissages complets » 1-3 et « old » : références enregistrées dans Apprentissages, à consulter par extraits seulement, jamais en chargement intégral.

Journal des corrections connues





v6.52 (agentcorekit) : installation de servers/agent/ai_agent_manager.gd restaurée (absente depuis v6.45, plantage au démarrage) ; TOOLs import_preload et json_get alignés sur ImportCache.precharger() et JsonPath.get_valeur().



v6.55 (agentcorekit) : en-tête YAML commenté (les lignes name:/title:/type:/language: étaient parsées comme du code PowerShell).



v6.59 : monolithes a11ykit et suivants, seuils surchargeables par constructeur.



Audit antérieur (version v6.44) : here-string @' non fermé dans analysekit (blocs $GdLinter/$Validator imbriqués), $FoundScripts non défini et liste blanche $KnownMonolithes obsolète dans base.ps1, session_until_ms sans conversion s→ms dans authkit, doublons de déclaration var dans le match de _execute_tool (lk_path, kb_path, pl_path). Vérifier au cas par cas si la version courante les a corrigés.

Audit du 14 novembre 2026 (source : mandelkraft_project_2.txt, 102 monolithes v6.44)

Corrections appliquées et livrées (canvases « (corrige) ») :





agentcorekit : en-tête YAML commenté ; installation inconditionnelle de ai_agent_manager.gd (Write-FileUtf8 avant le contrôle d'obsolescence) ; renommage des variables en collision dans _execute_tool (lk_* → lck_* dans lock_check, pl_* → plg_* dans plugin_list) ; branche themekit v6.29 conservée comme keybind_set (signature documentée au protocole) ; branche keybindkit v6.43 renommée binds_manage ; branche modelbenchkit v6.43 renommée mbench_run (collision avec bench_run perf v6.22).



analysekit : here-strings restructurés — $GdLinter refermé avant $Validator ; corps de gd_linter.gd (anciennes lignes 580-725) réintégré dans $GdLinter ; 10 here-strings équilibrés.



authkit : session_until_ms = horloge_ms + SESSION_DEFAUT_S * 1000 (conversion s→ms, alignée sur test_session_valide).



base.ps1 : $FoundScripts défini (Get-ChildItem sur build_mandelkraft_*.ps1) et $KnownMonolithes dynamique (liste blanche statique de 53 entrées désynchronisée des 102 fichiers).



keybindkit/modelbenchkit : commentaires de branchements alignés (binds_manage, mbench_run) ; protocolkit : entrées TOOL binds_manage et TOOL mbench_run ajoutées.

Contrôles globaux passés sur les 102 monolithes : here-strings équilibrés, ASCII pur (zéro octet non ASCII), aucun walrus dans le GDScript embarqué, aucune fonction ni membre de classe dupliqué dans les blocs GDScript, plus aucune branche match dupliquée dans _execute_tool après correctifs.

Livraison v6.46 du 14 novembre 2026 (5 nouveaux monolithes, fusion, raccords)

Découverte clé : les TOOLs rand_gen, uuid_gen, lock_check, context_compact, notify_*, health_webhook pointaient vers des .gd déjà générés par d'autres monolithes (messages d'erreur obsolètes) ; seuls unit_conv.gd et slug_tool.gd étaient réellement absents. Vérifié par scan des Write-FileUtf8 : rand_tool.gd et uuid_tool.gd par hexkit, write_lock.gd par selfmod, context_compactor.gd par vaultkit, notification_center.gd et health_webhook.gd par healthkit.

5 nouveaux monolithes (v6.46, canvases) :





unitconvkit : UnitConv (tools/unit_conv.gd), domaines octets/durees/longueurs/masses/temperatures (passage par celsius), 8 tests ; branche unit_conv existante désormais fonctionnelle.



slugkit : SlugTool (tools/slug_tool.gd), slug ascii, table d'accents par codes unicode dans _init, troncature par mots, 7 tests ; branche slugify fonctionnelle.



diagramkit : MermaidGen (tools/mermaid_gen.gd), flowchart/stategraph, arêtes dédoublonnées, identifiants échappés, plafond 200 arêtes, 6 tests ; NOUVELLE branche mermaid_gen. Nom choisi pour ne pas collisionner avec le module mermaidkit déjà généré par docgenkit.



automatakit : Fsm (tools/fsm_sim.gd), automate à états finis en texte (etats:/initial:/finaux:/a --evt--> b), simulation avec chemin/refusés/état final, 7 tests ; NOUVELLE branche fsm_simulate. Nom choisi pour éviter la confusion avec le « module fsmkit » des missions (missionkit).



radixkit : RadixTool (tools/radix_tool.gd), bases 2-36, chiffres romains 1-3999, longueur en bits, 7 tests ; NOUVELLE branche radix_convert. Class_name CsvKit, NumTool, CronTool, IpTool, DiffEngine déjà pris ailleurs.

Fusion v6.46 : binpack = bitkit + crckit + runlenkit + varintkit (thème encodage/binaire pur sans allocation ; BitFlags + Crc32 + RleCodec + VarintCodec, 36 tests, vérification fusionnée). Les 4 anciens fichiers deviennent obsolètes : à supprimer du dossier des monolithes (base.ps1 découvre les scripts dynamiquement, rien d'autre à changer).

Raccommodes dans agentcorekit (v6.46) : 3 nouvelles branches avant "fin" ; messages de modules corrigés (rand_gen/uuid_gen → hexkit, lock_check → selfmod, context_compact → vaultkit). Protocolkit : entrées TOOL mermaid_gen, TOOL fsm_simulate, TOOL radix_convert ajoutées + mentions randkit/uuidkit corrigées en hexkit, description unit_conv élargie. keybindkit/modelbenchkit : commentaires alignés, étiquettes v6.46.

Contrôles passés sur les 11 fichiers livrés : here-strings équilibrés, ASCII pur hors tabs, zéro walrus GDScript, accolades équilibrées, aucune branche match dupliquée, class_name uniques (UnitConv, SlugTool, MermaidGen, Fsm, RadixTool).

Alignement v6.56 du 14 novembre 2026 (versions de Jules = source de vérité)

Jules a fourni ses versions courantes de 6 monolithes (agentcorekit v6.55, base v6.5, protocolkit v6.41 re-livré, authkit/keybindkit/modelbenchkit v6.43). Consigne : garder SES versions et y réintégrer les correctifs de l'audit. Fusion effectuée (canvases « (v6.56 aligne) ») :





agentcorekit v6.55 → v6.56 : branches keybindkit/modelbenchkit renommées binds_manage/mbench_run (doublons de patterns avec keybind_set themekit et bench_run perf) ; variables lk_*→lck_* (lock_check) et pl_*→plg_* (plugin_list) ; messages de modules corrigés (rand_gen/uuid_gen → hexkit, lock_check → selfmod, context_compact → vaultkit) ; 3 nouvelles branches mermaid_gen, fsm_simulate, radix_convert avant "fin". L'installation de ai_agent_manager.gd (v6.52) et l'en-tête YAML commenté (v6.55) étaient déjà dans sa version.



base v6.5 → v6.56 : $FoundScripts en LiteralPath + tri ; exécution inchangée (liste blanche de Jules conservée comme référence, avertissement hors-kit conservé) ; 6 monolithes ajoutés à la liste blanche (unitconvkit, slugkit, diagramkit, automatakit, radixkit, binpack) ; accents du commentaire d'en-tête retirés.



protocolkit → v6.56 : 5 entrées TOOL ajoutées, alignées sur le CODE réel des branches (binds_manage : action=liste|definir + action_cle/raccourci, PAS liste|efface|defaut ; mbench_run : action=rapport|purger, PAS nom/iterations) ; randkit/uuidkit → hexkit ; description unit_conv élargie.



authkit → v6.56 : régression réapparue (session_until_ms sans * 1000), re-corrigée.



keybindkit/modelbenchkit → v6.56 : commentaires et Write-Host alignés sur binds_manage/mbench_run.

Question fusion unitconvkit/slugkit : les commentaires de base.ps1 (v6.41) annoncent unitconvkit→calcit et slugkit→markdownkit, mais ni l'archive v6.44 ni le dispatch v6.55 ne le reflètent : aucun monolithe ne génère unit_conv.gd ni slug_tool.gd, et le dispatch v6.55 attend toujours build_mandelkraft_unitconvkit.ps1 / slugkit.ps1. Les monolithes autonomes livrés sont donc nécessaires et compatibles (signatures identiques aux appels du dispatch ; Write-FileUtf8 n'écrase jamais, donc pas de conflit si calcit/markdownkit les génèrent aussi).

Risque latent documenté (non traité, la v6.55 de Jules tourne) : une vingtaine de noms de variables sont déclarés dans plusieurs branches du match de execute_tool (bs, br_, cc_, ck_, cl_, hr_, sl_, tm, tm_path, tr_, tt_, bp_...). Sans effet si les branches match sont des portées séparées dans le Godot cible ; à surveiller si une erreur de déclaration apparaît.

Deuxième passe d'amélioration v6.56 (même jour)





5 nouveaux kits : 1 test complémentaire chacun (unitconvkit 9 : valeur négative ; slugkit 8 : troncature dure sans séparateur ; diagramkit 7 : lignes de commentaire ignorées ; automatakit 8 : séquence vide = chemin réduit à l'état initial ; radixkit 8 : valeur négative). En-têtes et Write-Host alignés sur les nouveaux comptes.



binpack : les 4 messages internes relabelés [BINPACK] (ex-BITKIT/CRCKIT/RUNLENKIT/VARINTKIT).



base v6.56 : avertissement automatique si binpack coexiste avec l'un des 4 monolithes fusionnés (double exécution inoffensive mais inutile, Write-FileUtf8 n'écrase jamais).



Contrôles repassés au vert sur les 13 fichiers après chaque passe.

Troisième passe d'amélioration v6.56 (même jour)





agentcorekit : branche mermaid_gen étendue avec option type=states (graphe d'états state diagram-v2 via MermaidGen.stategraph, sinon flowchart TD) ; 2 nouvelles branches radix_roman (valeur=1 à 3999 → RadixTool.romain) et radix_deroman (valeur=ROMAIN → RadixTool.depuis_romain) avant "fin" ; bloc d'en-tête v6.56 (5 points de journal) inséré avant le bloc v6.55 (une première insertion par sed '1r' était passée inaperçue car le fichier header était créé dans un autre répertoire courant).



protocolkit : description mermaid_gen mise à jour avec [type=flowchart|states] ; description radix_convert réécrite pour pointer vers TOOL radix_roman / TOOL radix_deroman (au lieu de « disponible côté module »). Insertions toujours APRÈS la ligne de description, jamais entre TOOL et description (corruption déjà rencontrée).



Comptes de tests vérifiés : unitconvkit 9, slugkit 8, diagramkit 7, automatakit 8, radixkit 8, binpack 36, authkit 8.



Contrôles statiques finaux repassés au vert sur les 13 fichiers : here-strings équilibrés, ASCII pur, zéro walrus GDScript, aucune branche match dupliquée dans _execute_tool, 150 entrées TOOL au protocole sans doublon. Les « TOOL sans description » signalés par un contrôle naïf ligne-suivante sont des faux positifs : format d'origine de Jules avec exemples ==DEBUT==/==FIN== imbriqués dans le protocole.

Outils de compactage de Jules (novembre 2026)





Mandelkraft_Project_Fusion.ps1 (v2.1, « recomposeur ») : concatène les build_mandelkraft_*.ps1 en projet_mandelkraft*.txt au format [START/nom_fichier] ... [nom_fichier/END], avec en-têtes PROJECT_CONTEXT / INDEX_SUMMARY / AI_STRATEGY, index de plages de lignes propre à chaque partie, découpe uniquement aux frontières de blocs, lecture robuste (BOM, UTF-8 strict, repli Windows-1252), comptage des TOOLs via occurrences de extends RefCounted, alerte sur marqueurs parasites.



Mandelkraft_Project_Extractor.ps1 (v2.2, « décomposeur ») : parse projet_mandelkraft*.txt ou mandelkraft_proj*.txt (découverte auto à côté du script et/ou dans mandelkraft\), réécrit chaque bloc .ps1 en monolithe indépendant (UTF-8 sans BOM, CRLF), ignore les blocs d'en-tête, -Forcer pour écraser ; doit être ré-exécuté après chaque nouvelle compacte pour mettre à jour les monolithes.



Livraison du 14 novembre 2026 : canvas « mandelkraft_project_v3.6.txt » (type code), 13 monolithes modifiés concaténés (8417 lignes, ~380 Ko), format compatible avec les deux scripts, index vérifié ligne à ligne (13/13 exact) et aller-retour extracteur validé (13 blocs réextraits identiques aux sources). Piège rencontré : 5 canvases se terminaient sans saut de ligne final, ce qui collait le marqueur END à la dernière ligne de contenu ; toujours vérifier la présence du \n final avant concaténation.



v2.2 du compacteur (canvas « recomposeur_mandelkraft.ps1 (v2.2) ») : la v2.1 avait déjà -TailleMaxMo (défaut 3) et la découpe en parties, mais avec une estimation grossière (~2 octets/ligne) qui pouvait dépasser la limite. La v2.2 calcule la taille exacte de chaque partie (en-tête + index + blocs, CRLF et BOM inclus), retire la ligne vide parasite que -split ajoute en fin de monolithe, accepte -TailleMaxMo 0 (illimité), vérifie en fin de course la présence des marqueurs START/END de chaque monolithe dans chaque partie (exit 1 sinon) et affiche un récapitulatif par partie. Formule d'index validée en multi-parties : en-tête = 5 + (nb+4) + 9 lignes, premier bloc à nb+19, fin = curseur + lignes + 1, suivant = fin + 2 (13/13 positions exactes sur 3 parties de test, aller-retour extracteur 13/13).

Nouvelle génération d'outils de Jules (novembre 2026) et alignement

Jules a remplacé le trio d'outils par ses versions : _install_mandelkraft.ps1 v2.0 (installateur universel qui remplace base comme point d'entrée : question de régénération, socle, puis chaînage de TOUS les monolithes en processus séparés, journal, exclusions binpack), Mandelkraft_Project_Fusion.ps1 v3.1 (fusionneur avec découpe par taille, arithmétique [long] sans pipeline, index global, exclusions) et extracteur_mandelkraft.ps1 v2.4 (flux continu multi-parties, reconstitution des blocs à cheval, journal). Améliorations livrées en canvases (versions de Jules = source de vérité) :





Fusion v3.2 (canvas) : correction d'un décalage d'une ligne dans l'index (curseur = fin + 2, pas fin + 1 : la v3.1 oubliait la ligne vide entre blocs, toutes les plages à partir de la 2e étaient fausses) ; taille de partie exacte (en-tête + index + blocs, CRLF et BOM inclus, fonction Taille-PartieParIndices en [long] sans pipeline) au lieu de la marge forfaitaire 4096 + 100/bloc ; index re-enrichi (version/titre/TOOLs, perdu en v3.1) ; nettoyage des anciennes sorties du préfixe avant écriture (sinon l'extracteur relisait des parties obsolètes en surnombre) ; vérification finale des marqueurs par partie (exit 1) ; titre du guide « D''ASSIMILATION » → « D'ASSIMILATION » (doubled apostrophes inutiles dans une chaîne double-quoted PowerShell) ; « referez-vous » au lieu de « referrez-vous ».



Extracteur v2.5 (canvas) : le BOM résiduel est retiré du contenu extrait (la v2.4 ne le retirait que pour la détection des marqueurs) ; alerte si un compact ne ferme aucun bloc .ps1 ; code de sortie 1 si erreurs (bloc perdu, non fermé, échec d'écriture), sinon 0.



Install v2.1 (canvas) : détection de l'exécutable enfant (powershell absent → pwsh) ; arrêt immédiat si l'ancien dossier projet n'a pas pu être supprimé (dossier ouvert dans Godot) ; arrêt si le socle réussit sans créer le dossier projet ; message explicite sur l'arrêt -ArretPremiereErreur ; fichier temporaire d'entrée standard supprimé sur toutes les sorties via Stop-Install.



Convention confirmée : ASCII pur même dans les commentaires des outils (des « » et un ç s'étaient glissés dans l'en-tête de la v3.1, normalisés). Piège de l'environnement d'analyse : la substitution de commande à l'intérieur de $(( )) de ce bash renvoie vide (toujours utiliser une variable intermédiaire).

Passe de renommage de Jules (16 novembre 2026)

Jules a renommé les outils : Mandelkraft_Project_Fusion.ps1 → _mandelkraft_fusion.ps1 (v3.2), extracteur_mandelkraft.ps1 → _mandelkraft_extractor.ps1 (v2.5), installateur inchangé _install_mandelkraft.ps1 v2.1 (sa version reprise telle quelle, identique au canvas v2.1 déjà livré). Ses versions = source de vérité ; améliorations livrées en canvases :





Fusion v3.3 (canvas « mandelkraft-fusion-v33 ») : nettoyage élargi aux anciens formats de compacts (<prefixe>_NN.txt v2.1 et mandelkraft_proj*.txt, motif ^(prefixe(_part_\d+|_\d+)?|mandelkraft_proj\w*)\.txt$ + prefixe_index_global.txt) : l'extracteur relisant tout projet_mandelkraft*.txt/mandelkraft_proj*.txt, des parties obsolètes oubliées entraînaient la réextraction de monolithes périmés ; message final de réextraction citant le nom renommé _mandelkraft_extractor.ps1 ; Write-Log : ligne vide sans horodatage. Le reste de la v3.2 inchangé (curseur = fin + 2, taille exacte, index enrichi, vérification finale).



Extracteur v2.6 (canvas « mandelkraft-extractor-v26 ») : détection des doublons de blocs (HashSet $Vus, compteur $Doublons au rapport final, doublon = même nom de bloc fermé deux fois) ; Write-Log ligne vide sans horodatage ; conserve BOM retiré du contenu, alerte zéro bloc, exit 1 si erreurs. Les « parenthèses déséquilibrées » au contrôle naïf viennent des messages « 1) »/« 2) » entre guillemets : faux positif.



Install v2.2 (canvas « mandelkraft-install-v22 ») : contrôle final du socle (project.godot, export_presets.cfg, mod.json doivent exister dans le dossier projet, sinon alerte rouge et exit 1 avant la bannière PROJET ASSEMBLE) ; durées horodatées (totale au résumé final, par monolithe dans le journal) ; Write-Log ligne vide sans horodatage ; conserve toute la v2.1 (détection powershell/pwsh, Stop-Install, contrôles post-suppression/post-socle).



Contrôles statiques passés sur les trois fichiers : ASCII pur, accolades équilibrées, points de contrôle ciblés vérifiés (curseur fin+2, nom renommé cité, $Vus/$Doublons, durées, fichiers cardinaux). Chaîne complète : fusion v3.3 → extracteur v2.6 → install v2.2.

Atelier relançable et passe d'inspection approfondie (16 novembre 2026)





Canvas « mandelkraft-workbench » (atelier_mandelkraft.sh, bash) : générateur d'atelier relançable après toute interruption de tour (les interruptions perdent tout ce qui n'est ni canvas ni knowledge). Une seule commande : remonte les scripts depuis les canvases (lignes 7+ du CANVAS.md, CRLF normalisés) dans /home/user/work/fixed, exécute les contrôles statiques (ASCII pur, accolades, parenthèses avec tolérance documentée pour l'extracteur, points de contrôle ciblés par script) et affiche PASS/FAIL. Pour ajouter un script : une ligne canvas|sortie dans SCRIPTS. Pièges rappelés en tête du script (substitution dans $(( )), awk sans BEGIN/-f, /home/user/work réinitialisé).



Inspection ligne à ligne de la fusion v3.3 : en-tête de partie = 18+n lignes, premier bloc à 19+n, curseur fin+2, TailleBloc cohérente avec WriteAllLines (START + lignes + END + ligne vide, +2 octets par ligne) : rien à corriger. Le « deja present, conserve » est du code mort depuis le nettoyage préalable des sorties (les fichiers sont toujours régénérés) : sans effet.



Extracteur v2.6 corrigé : le message d'erreur de découverte citait mandelkraft_project*.txt au lieu de mandelkraft_proj*.txt (motif réel). Sémantique doublons vérifiée : sans -Forcer la première occurrence gagne (fichier déjà présent, conservé), avec -Forcer la dernière gagne.



Install v2.2 corrigée : -ProjetDir était déclaré mais ignoré (paramètre mort hérité de la v2.1) ; il est désormais effectif : cible du socle = $ProjetDir s'il est fourni, sinon <KitDir>\mandelkraft.



Contrôles repassés au vert après chaque correction via l'atelier (3/3 PASS).

Livraison v6-63/v6-64 du 16 novembre 2026 (projet 586 monolithes, compact en 3 parties)

Jules a fourni la dernière version du projet sous forme d'un compact coupé en 3 parties (format fusion v3.3) : part_1 = a11yauditkit→hexkit (214 monolithes), part_2 = historykit→selfpatchkit (222), part_3 = selfrepairkit→zerokit (150), soit 586 monolithes (générations « Lot N/200 » v6-63/v6-64 mélangées aux anciennes v6.x). Il a aussi compacté les journaux de build (projet_mandelkraft_logs.txt, 200 .log, avec son index global) et fourni 5 documents d'instructions Mistral Work (cahier des charges Godot 4, instructions PowerShell et Godot 4 simples et avancées : Set-StrictMode/try-catch/$PSScriptRoot/journalisation colorée côté PS ; typage strict, signaux connect, rapport d'orphelins côté Godot ; protocole de livraison sans pseudo-code). À consulter par extraits, jamais en chargement intégral. La bibliothèque projet (doclib) ne contient que l'ancienne découpe en 2 parties (222+164 documents).

Défaut générationnel v6-63 confirmé : guillemet fermant manquant dans la constante METHODS des kits, exactement "reset": "_t_reset_etat, "version": ... (même défaut que celui corrigé à la main dans a11yauditkit v6-64) → erreur de parse GDScript au chargement de chaque module touché. 31 kits touchés dans part_2. selfrepairkit (part_3) touché aussi d'après l'extrait. À rechercher dans part_1/part_3 dès qu'elles seront accessibles.

Autres défauts trouvés dans part_2 : marqueurs START/END doublés pour learningkit (l'extracteur v2.6 le signale alors à tort comme « bloc perdu » et sort en exit 1) ; mergekit (v6.59) et merge3kit (v6-64 lot 33) sont le même module (classe Merge3, même cible merge3.gd) : mergekit doit être SUPPRIMÉ du dossier de build (précédent binpack), sinon l'ordre d'exécution décide quelle version gagne.

Livraison : canvas « mandelkraft-project-v37 » = projet_mandelkraft_corrections.txt, 32 kits (31 METHODS corrigés + learningkit aux marqueurs assainis ; mergekit exclu, déjà sain mais obsolète), format fusion, index vérifié 32/32 positions exactes, ASCII pur. part_1 et part_3 restent à corriger : réenvoi nécessaire (la projection système de fichiers des envois est plafonnée à 4 MiB cumulés et à 24 fichiers, elles ont été sautées).

Plafond de projection précisé (16 novembre 2026) : les 4 MiB sont CUMULÉS SUR TOUTE LA CONVERSATION, pas par message. Une fois le quota consommé (ici par part_2 + outils + logs), plus aucun envoi n'atterrit sur le système de fichiers, même re-senté (tentative part_3-2 : sautée aussi). Contournements : (a) ouvrir une NOUVELLE conversation et n'y uploader qu'une partie à la fois (part_3 seule = 2,3 Mo ok ; part_1 seule = 3,1 Mo ok ; les deux ensemble = 5,4 Mo, la seconde sera sautée) — les savoirs et canvases portent le contexte ; (b) ou ajouter les parties à la bibliothèque du projet (doclib, sans plafond de projection) et les traiter par grep/lectures ciblées. Confirmé depuis l'extrait de part_3 : selfrepairkit porte le défaut METHODS (v6-63), selftestkit (socle v1.2, sans const METHODS) est sain.

Tentative part_3-3 (16 novembre 2026) : sautée aussi (même plafond 4 MiB cumulés, fichier .skipped.txt confirmé). La bibliothèque doclib vérifiée par list_documents : elle contient toujours l'ANCIENNE découpe en 2 parties (part_1 = 222 monolithes 3,1 Mo, part_2 = 164 monolithes 2,27 Mo, version antérieure du projet), pas la nouvelle découpe en 3 parties ; les plages de lignes de l'ancienne découpe ne correspondent pas aux nouvelles. Seule la nouvelle part_2 (222 monolithes) est sur le système de fichiers.

Tentative part_1-3 (16 novembre 2026) : sautée aussi (même plafond). Seul un extrait de ~46 600 caractères est arrivé DANS LE CORPS DU MESSAGE (en-têtes + index complet + a11yauditkit + a11ykit + début d'abbrevkit). Vérifications faites sur cet extrait : index de part_1 complet et cohérent (214 monolithes a11yauditkit→hexkit, lignes 233→79723, contiguïté 214/214 chaque début = fin précédente + 2, aucun doublon de nom, ordre alphabétique, premier bloc à 233 = 18+214+1 conforme à la formule fusion v3.3). a11yauditkit est en v6-64 avec le correctif METHODS déjà appliqué (en-tête « CORRECTION de la constante METHODS » et ligne METHODS bien formée) ; a11ykit v6.59 et abbrevkit (socle v1.2, sans const METHODS) sains sur la portion visible. Aucune annotation v6-63 dans l'index de part_1 (les kits défectueux METHODS étaient en part_2) : le reste des 211 monolithes de part_1 reste à scanner quand le fichier sera accessible (doclib ou nouvelle conversation).

Scan des logs de build (16 novembre 2026, projet_mandelkraft_logs.txt, 200 .log) : ZERO echec, zero erreur sur les 200 monolithes construits par Jules — tous les controles internes (ascii, walrus, accolades) sont passes. Le defaut METHODS v6-63 est un defaut de GENERATION de code invisible a ces controles (ils ne testent pas le parse GDScript). Le compact des logs est sain (202 marqueurs, structure reguliere).

Reverification du canvas mandelkraft-project-v37 (16 novembre) : contenu = lignes 8+ du CANVAS.md (le frontmatter 6 lignes est suivi d'une ligne vide : premiere ligne de contenu a la ligne 8, pas 7). 35 blocs (32 kits + 3 en-tetes), index 32/32 positions exactes, 31 const METHODS tous bien formes, zero motif de defaut restant, marqueurs learningkit simples, ASCII pur, 7126 lignes de contenu.

Re-livraison (28 novembre 2026) : les 23 canvases réaffichés un par un (réenregistrement via édition minimale : saut de ligne final ajouté, contenu sinon identique, vérifié par diff contre sauvegarde ; les 5 canvases v6.56 sans saut de ligne final, défaut déjà connu, l'ont récupéré au passage). Liste complète : mandelkraft-project-v37, fusion-v33, extractor-v26, install-v22, workbench, project-v36, fusion-v32, fusion-v22, extractor-v25, install-v21, agentcorekit/analysekit/authkit/base-corrige, automatakit, binpack, diagramkit, keybindkit, modelbenchkit, protocolkit, radixkit, slugkit, unitconvkit.

Pièges nouveaux de l'environnement : le système de fichiers de session est plafonné à 8 MiB au total (pas de copie de part_2 possible, travailler en flux depuis les envois et nettoyer) ; l'awk local est strict sur l'indexation des tableaux (r[4] hors bornes même gardé, préférer le bash pur) ; les blocs extraits d'un compact incluent les marqueurs, donc fin = debut + lignes - 1 (lignes marqueurs inclus) et suivant = fin + 2.

Réception de part_1 (16 novembre 2026) : le défaut METHODS y est présent aussi

part_1 est enfin arrivée sur le système de fichiers (upload du 16 novembre 2026, 3,1 Mo, 79724 lignes, BOM + CRLF). Vérifications faites sur le fichier complet :





Index vérifié 214/214 plages exactes (chaque marqueur START à la ligne annoncée, END à la ligne de fin), aucun doublon de nom de bloc, aucun marqueur START/END doublé. Plages enregistrées dans l'index des monolithes, section « part_1 ».



L'hypothèse précédente (« les kits défectueux METHODS étaient en part_2 ») est FAUSSE : le défaut v6-63 ("reset": "_t_reset_etat, guillemet fermant manquant dans const METHODS) touche AUSSI part_1, 41 monolithes : agentcommkit, agentjournalkit, agentxraykit, allocwatchkit, argvalidkit, audiomemkit, autopilotkit, backuprotakit, benchregkit, bigfilekit, budgetguardkit, cachebudgetkit, chaoskit, cleanroomkit, clipboardkit, cmdsuggestkit, convlintkit, coverestkit, ctxselectkit, datamigkit, demobuildkit, dequekit, diagpackkit, distcheckkit, doccovkit, docsbuildkit, dryrunkit, dupfilekit, errclasskit, errdictkit, evalsuitekit, finalcheckkit, flakykit, fontkit, frameprofkit, gcadvisorkit, gdextkit, guardrailkit, handbookkit, handoffkit, hashguardkit.



Aucune autre variante de METHODS mal formée détectée (scan ": "_t_…,  sans fermeture : uniquement le motif reset/version). Total du défaut connu : 41 (part_1) + 31 (part_2) + selfrepairkit (part_3) = 73 kits à corriger.

Reste à faire : produire le correctif pour les 41 kits de part_1 (même transformation que le canvas v6.37 : ajout du guillemet fermant après _t_reset_etat), puis traiter part_3 (selfrepairkit) quand elle sera accessible ; le canvas livré « mandelkraft-project-v37 » ne couvre que part_2.

Livraison corrections part_1 (16 novembre 2026)

Canvas « mandelkraft-corrections-part1 » = projet_mandelkraft_corrections_part_1.txt : les 41 monolithes défectueux METHODS de part_1 corrigés (ajout du guillemet fermant : "reset": "_t_reset_etat",), format fusion identique aux parties de Jules (BOM + CRLF, en-têtes PROJECT_CONTEXT/INDEX_SUMMARY/AI_STRATEGY, 41 entrées d'index, premier bloc à la ligne 60 = 19+41 conforme à la formule v3.3, 426 Ko). Vérifications passées : index exact 41/41 (START et END aux lignes annoncées), zéro motif défectueux restant, 41 motifs corrigés, diff bloc à bloc 41/41 (seule la ligne METHODS diffère de l'original), ASCII pur, accolades équilibrées par bloc (les 41 lignes := signalées par un grep naïf sont les regex de contrôle walrus des monolithes eux-mêmes : faux positifs). Les 5 documents d'instructions (cahier des charges Godot 4, instructions PowerShell et Godot 4 simples/avancées) sont dans la bibliothèque projet et les uploads de la session.

Livraison en bibliothèque (doclib) impossible depuis l'environnement : mistral_mcp.create_document n'accepte le contenu direct qu'en markdown (.md) ; un .txt exige le chemin prepare/complete avec upload HTTP des octets bruts, et l'environnement n'a ni curl/wget ni accès réseau (sandbox sans I/O réseau). Route effective : canvas code + copie de son contenu dans un .txt (le contenu du canvas est le fichier intégral, sans le BOM).

Pièges d'environnement nouveaux : le tail -c +N local renvoie N octets depuis le DÉBUT au lieu de partir de l'octet N (utiliser sed "1s/^$(printf '\xef\xbb\xbf')//" pour retirer un BOM) ; sed 's/\r$//' fonctionne ; les champs d'un read sur fichier CRLF gardent le \r (IFS par défaut ne contient pas \r).

Reste à traiter : part_2 (31 kits METHODS + marqueurs learningkit + suppression mergekit, correctifs du canvas v37 PERDU avec la session précédente) et part_3 (selfrepairkit) dès ré-uploade dans la bibliothèque projet ou une conversation neuve ; la bibliothèque doclib ne contient toujours que l'ancienne découpe (2 documents).

Réception de part_3 (16 novembre 2026) : 27 kits porteurs du défaut METHODS

part_3 est arrivée sur le système de fichiers (upload du 16 novembre 2026, 2,1 Mo, 54 431 lignes, BOM + CRLF, selfrepairkit → zerokit). Vérifications faites sur le fichier complet :





Index vérifié 150/150 plages exactes (chaque marqueur START à la ligne annoncée, END à la ligne de fin), contiguïté 150/150 (chaque début = fin précédente + 2), aucun marqueur START/END doublé (contrairement à learningkit en part_2), aucun doublon de nom de bloc, aucun doublon de cible Write-FileUtf8 dans toute la partie. Plages enregistrées dans l'index des monolithes, section « part_3 ».



Le défaut v6-63 ("reset": "_t_reset_etat, guillemet fermant manquant dans const METHODS) touche 27 monolithes de part_3, et ce sont les SEULS kits à const METHODS de la partie (27 lignes METHODS, 27/27 avec nombre de guillemets impair) : selfrepairkit, sessionreplaykit, shaderprecompkit, signcheckkit, slotpoolkit, snapshotkit, soakit, spellcheckkit, staticdepkit, statusbarkit, swarmkit, texturememkit, toolrouterkit, tracekit, turnpackkit, uisnapshotkit, uitipskit, updatefeedkit, usagestatkit, verifychainkit, versionbumpkit, watchdirkit, watchdogkit, whatifkit, workstealkit, zenmodekit, zerocopykit. Aucune autre variante de METHODS mal formée détectée (scan ": "_t_…,  : uniquement le motif reset/version).



Total du défaut connu : 41 (part_1) + 31 (part_2) + 27 (part_3) = 99 kits à corriger. selftestkit (socle v1.2, sans const METHODS) confirmé sain sur le fichier complet.

Reste à faire : produire le correctif des 27 kits de part_3 (même transformation que le canvas v6.37 : ajout du guillemet fermant après _t_reset_etat) et celui des 41 kits de part_1 ; le canvas livré « mandelkraft-project-v37 » ne couvre que part_2. La bibliothèque projet (doclib) reste en lecture seule : part_3 n'est pas ajoutable dedans, elle vit sur le système de fichiers de session (non persistant) ; l'index et le présent journal sont la trace durable.

Livraison v38 du 29 novembre 2026 (export 18 parties, 2993 monolithes, génération gen4)

Jules a fourni un NOUVEL export complet du projet : 18 parties de ~3,9 Mo (fusion v3.3, limite 3,75 Mo/partie), 150 à 191 monolithes par partie, générations « v18b-NNNN - Lot N », socle « gen4 » (25 tests/kit) ; plus projet_mandelkraft_index_global.txt (2993 monolithes, sans limite) et corpus_combine.txt (225 Ko, les 200 logs de build au format de marqueurs <nom.log/START>/<END/nom.log> avec index et section JSON ; zéro échec de build réel, les « echec » sont des faux positifs offlinecheckkit). Diagnostic complet fait sur les 18 parties (source de vérité = uploads) :





Défaut générationnel v18b (79 kits) : même défaut METHODS que v6-63 ("reset": "_t_reset_etat, guillemet fermant manquant). Uniforme sur les 79 lignes défectueuses.



8 blocs Windows « (2) » : assumptionkit (p1), healthkit (p8), memstatskit (p10), ratelimitkit (p13), slowleakkit (p15), testquotakit (p16), thinkmodeskit (p16), windfieldkit (p18) ; vérifiés identiques à l'octet près à leurs originaux → SUPPRIMER du dossier de build.



mergekit (p10, v18b-1287) : doublon exact de merge3kit (p10, v18b-1286), classe Merge3, mêmes TOOLs merge3_run/merge3_bilan, chemins différents (ai/core/mergekit.gd vs ai/core/merge3kit.gd) → SUPPRIMER build_mandelkraft_mergekit.ps1.



9 collisions de class_name globales (erreur de chargement Godot) ; chaque classe n'étant référencée que par ses kits déclarants (vérifié sur les 18 parties), renommage interne sûr. Arbitrage : garde le nom le kit dont le chemin est câblé dans le dispatch de agentcorekit — diffkit (DeltaSerializer, ai/core/delta_serializer.gd par delta_snap) vs selfmod ; jsonpathkit (JsonPath, ai/tools/json_path.gd) vs jsonkit ET tablekit (qui réécrit aussi json_path.gd) ; debug (EnvCheck, ai/tools/env_check.gd) vs envcheckkit ; mermaidgenkit (MermaidGen, ai/tools/mermaid_gen.gd) vs diagramkit ; onboardkit (Onboarding, ai/tools/onboarding.gd) vs onboardingkit ; telemkit (Telemetry, ai/core/telemetry.gd) vs telemetrykit ; cryptkit (RedactKit, ai/tools/redact_kit.gd) vs redactkit ; muxkit (TcpMux, ai/net/tcp_mux.gd v6.52) vs tcpmuxkit.



Renommages appliqués : selfmod DeltaSerializer→SelfModDeltaSerializer (+ delta_serializer.gd→selfmod_delta_serializer.gd, couvre test_delta_serializer) ; tablekit JsonPath→TableJsonPath (+ json_path.gd→table_json_path.gd) ; jsonkit JsonPath→JsonLite ; diagramkit MermaidGen→DiagramGen ; onboardingkit Onboarding→OnboardingPlan ; telemetrykit Telemetry→TelemetryMonitor ; redactkit RedactKit→RedactCore ; envcheckkit EnvCheck→EnvCheckKit ; tcpmuxkit TcpMux→TcpMuxCore.



Accents « même » dans des commentaires PowerShell de 23 kits (convention ASCII pur) ; le reste du non-ASCII = BOM ligne 1 de chaque partie (normal).



Dispatch agentcorekit (part_1, 188 branches, fin « fin ») : ne câble PAS merge3_run/envcheck_run/jsonlite_run/telemetry_run/redact_redige/mermaidgen_run/onboarding_plan (branches à ajouter si ces TOOLs sont voulus) ; la branche delta_snap cite « module deltakit » inexistant (c'est diffkit).

Livraison : canvas « mandelkraft-project-v38 » = projet_mandelkraft_corrections_v38.txt, 88 monolithes corrigés (79 METHODS + 9 renommés), format fusion v3.3 (en-têtes PROJECT_CONTEXT/INDEX_SUMMARY/AI_STRATEGY, 88 entrées d'index, premier bloc à 107 = 19+88, blocs triés alphabétiquement, LF sans BOM), chaque bloc portant en ligne 2 un commentaire # corrige v38 : ... décrivant le correctif. Vérifications passées : index 88/88 débuts ET fins exacts (formule vérifiée : les blocs extraits incluent les marqueurs, fin = début + wc -l − 1, suivant = fin + 2), contiguïté 88/88, 91 START/91 END (88 + 3 en-têtes), ASCII pur 0, zéro motif METHODS défectueux restant, zéro « (2) », zéro mergekit, dernier bloc fin ligne 41723 (41724 lignes de contenu).

Pièges bash confirmés cette passe : budget ~4 Mo par commande sur les redirections/écritures (les échecs « redirection size exceeded » peuvent avoir complété le travail, toujours vérifier le disque avant de relancer) ; awk strict hors bornes ; extraction par grep -n des marqueurs puis sed -n 'S,Ep' (awk ne supporte pas print > fichier dynamique) ; join exige les deux fichiers triés sur la clé et un tri cohérent (sort -n pour les numériques) ; vérifier le canvas après écriture avec un décalage +7 (frontmatter 6 lignes + ligne vide) et un tri numérique des deux listes avant paste.

Audit complet export 98 parties du 3 décembre 2026 et livraison v39

Corpus reçu : 98 parties (~3,9 Mo chacune, fusion v3.3, BOM + CRLF) + index global + corpus_combine1/2 (logs d'extracteur). Vérifications passées : 18 619 monolithes, index global 18 619/18 619 identique aux parties (aucun monolithe manquant dans le compact), index de chaque partie exact (début ET fin vérifiés, 98/98), marqueurs START/END équilibrés partout, zéro doublon de nom de bloc (fini les « (2) »), zéro non-ASCII hors BOM, here-strings équilibrés sur les 98 parties (206/206 etc.), zéro motif _t_ malformé hors const METHODS. L'extracteur signalait 23 lots vides côté Jules (lot_101-120, 161-180, 901-980, 1001-1100, 14181-14190, 15581-15590, 18111-18120) ; les monolithes correspondants sont absents du corpus (kits 101-120, 161-180, 1001-1100, 14181-14190 introuvables dans la numérotation volet/kit) : à réextraire/recompacter côté Jules.

Défauts trouvés et corrigés (canvas « mandelkraft-corrections-v39 », 48 blocs, 29 435 lignes, 1,44 Mo, fusion v3.3, BOM + CRLF, index 48/48 exact, premier bloc à 67 = 19+48, blocs triés alphabétiquement, diff bloc à bloc 48/48 vérifié) :





Défaut générationnel v18b/v6-63 toujours présent : 47 kits avec "reset": "_t_reset_etat,  (guillemet fermant manquant dans const METHODS). Même motif unique, aucune autre variante. Liste : agentcommkit, agentjournalkit, agentxraykit, allocwatchkit, argvalidkit, audiomemkit, autopilotkit, backuprotakit, benchregkit, bigfilekit, budgetguardkit, cachebudgetkit, chaoskit, cleanroomkit, clipboardkit, cmdsuggestkit, convlintkit, coverestkit, ctxselectkit, datamigkit, demobuildkit, dequekit, diagpackkit, distcheckkit, doccovkit, docsbuildkit, dryrunkit, dupfilekit, errclasskit, errdictkit, evalsuitekit, finalcheckkit, flakykit, installerkit, iobudgetkit, jsonlkit, jsonschemakit, leakhuntkit, lessonskit, licensekit, llamabridgekit, locexportkit, memfreezekit, memorchkit, menubarkit, missionrepokit, modelcardkit. Correctif : ajout du guillemet fermant (seule ligne modifiée par bloc).



Collision class_name MermaidGen : diagramkit (v18b-1127, ai/core/diagramkit.gd) vs mermaidgenkit (v1-2, ai/tools/mermaid_gen.gd, chemin câblé dans le dispatch) ; arbitrage v38 reconduit : diagramkit renommé MermaidGen → DiagramGen partout dans le bloc (class_name, $MermaidGen, MetierMermaidGen).



mergekit (part_69, doublon fonctionnel de merge3kit, même classe Merge3, cibles ai/core/mergekit.gd + tests/mergekit_test.gd) : à SUPPRIMER du dossier de build (non inclus dans le canvas v39).

Constat structurel (non patché, par convention « TOOL renvoie ERROR si module absent ») : le dispatch d'agentcorekit (v18b-1008, 188 branches, aucune doublonne) référence 126 .gd dont 123 ne sont installés par AUCUN des 18 619 monolithes (seuls focus_mode.gd, json_path.gd, mermaid_gen.gd existent) ; les 8 autoloads du socle (ai_agent_manager.gd, ai_memory_store.gd, mission_control.gd, ollama_client.gd, saga_client.gd, tts_service.gd, export_manager.gd, ai_debogger.gd) ne sont non plus installés par aucun monolithe : ils dépendent du socle de _install_mandelkraft.ps1. Ancien message obsolète « module deltakit » dans la branche delta_snap conservé (delta_serializer.gd inexistant dans ce corpus). scnegen1kit à scnegen10kit écrivent tous le même scnegen/host_refcounted.gd mais avec un contenu identique (normalisé ScnGenN) : inoffensif.

Contrôles du canvas v39 : zéro motif défectueux restant, 95/95 const METHODS bien formées (chaque kit gen4 porte 2 lignes METHODS : métier + socle), ASCII pur hors BOM, here-strings équilibrés, saut de ligne final présent, contenu du canvas = lignes 8+ identique au fichier de travail (diff vide). Format d'index fusion v3.3 reconduit : PROJECT_CONTEXT (3 lignes + END), INDEX_SUMMARY (titre + N entrées + END), AI_STRATEGY (7 lignes + END), premier bloc à N+19, bloc suivant = fin + 2.

Pièges d'environnement de cette passe : le plafond de session est de 8 MiB sur le système de fichiers hors uploads (les 98 parties, 373 Mo, ne comptent pas) ; copier un fichier de 4 Mo fait sauter le plafond, travailler en flux et nettoyer tmp au fur et à mesure ; une commande bash est coupée à 30 s (batcher ~6-20 parties par appel) ; awk local (mawk strict) refuse print | cmd et les backreferences \1 dans sub (utiliser match/substr) ; le patch de l'index v3.3 : premier bloc à 19+N (prev_end initial = 17+N, ligne END/AI_STRATEGY), pas 7+N.




Références PDF "Apprentissages" (Mandelkraft)

Quatre documents de référence du projet, fournis par l'utilisateur. Règle de consultation établie par le propriétaire du projet : ne jamais les charger intégralement, les interroger par extraits seulement.







Document



Chemin d'accès



Statut





Apprentissages complets 1



/home/user/uploads/Mandelkraft-Apprentissages_complets_1.pdf



Référence, à consulter par extraits





Apprentissages complets 2



/home/user/uploads/Mandelkraft-Apprentissages_complets_2.pdf



Référence, à consulter par extraits





Apprentissages complets 3



/home/user/uploads/Mandelkraft-Apprentissages_complets_3.pdf



Référence, à consulter par extraits





Apprentissages old



/home/user/uploads/Mandelkraft-Apprentissages_old.pdf



Référence historique, à consulter par extraits

Notes :





Les octets des PDF ne sont pas stockés dans le système de fichiers ; le texte s'obtient par extraction à la demande (read_file sur le chemin).



Contenu non indexé volontairement : l'utilisateur a demandé que ces documents ne soient pas chargés intégralement dans le contexte. En cas de besoin, lire un extrait ciblé lors de la conversation puis citer le document.

Index des monolithes (v6.59, concatenation 115 fichiers)

Fichier source : mandelkraft_project_full_utf8_accents.txt (delimiteurs [START/nom] ... [nom/END], total 71488 lignes). Plages de lignes dans la concatenation :





build_mandelkraft_a11ykit.ps1 : 133-452



build_mandelkraft_agentcorekit.ps1 : 456-3746



build_mandelkraft_aireportkit.ps1 : 3750-4155



build_mandelkraft_airotator.ps1 : 4159-4599



build_mandelkraft_analysekit.ps1 : 4603-6569



build_mandelkraft_arenakit.ps1 : 6573-6849



build_mandelkraft_audiokit.ps1 : 6853-7169



build_mandelkraft_authkit.ps1 : 7173-7347



build_mandelkraft_base.ps1 : 7351-8015



build_mandelkraft_basenkit.ps1 : 8019-8210



build_mandelkraft_batchkit.ps1 : 8214-8503



build_mandelkraft_behakit.ps1 : 8507-8905



build_mandelkraft_binserkit.ps1 : 8909-9256



build_mandelkraft_bitkit.ps1 : 9260-9511



build_mandelkraft_blackboardkit.ps1 : 9515-9864



build_mandelkraft_bloomkit.ps1 : 9868-10133



build_mandelkraft_breakerkit.ps1 : 10137-10411



build_mandelkraft_budgetkit.ps1 : 10415-11399



build_mandelkraft_buildkit.ps1 : 11403-12479



build_mandelkraft_cachekit.ps1 : 12483-12938



build_mandelkraft_calcit.ps1 : 12942-13620



build_mandelkraft_cmdkit.ps1 : 13624-14678



build_mandelkraft_cplxkit.ps1 : 14682-14942



build_mandelkraft_crckit.ps1 : 14946-15159



build_mandelkraft_cryptkit.ps1 : 15163-16410



build_mandelkraft_datekit.ps1 : 16414-16668



build_mandelkraft_debug.ps1 : 16672-18289



build_mandelkraft_diffkit.ps1 : 18293-19687



build_mandelkraft_digraphkit.ps1 : 19691-19896



build_mandelkraft_docgenkit.ps1 : 19900-21090



build_mandelkraft_dodkit.ps1 : 21094-21460



build_mandelkraft_easekit.ps1 : 21464-21688



build_mandelkraft_editorplugin.ps1 : 21692-22308



build_mandelkraft_exportkit.ps1 : 22312-23354



build_mandelkraft_flatkit.ps1 : 23358-23822



build_mandelkraft_focuskit.ps1 : 23826-24002



build_mandelkraft_framekit.ps1 : 24006-24279



build_mandelkraft_gridkit.ps1 : 24283-24600



build_mandelkraft_healthkit.ps1 : 24604-25531



build_mandelkraft_heapkit.ps1 : 25535-25830



build_mandelkraft_helpdockit.ps1 : 25834-26345



build_mandelkraft_helpkit.ps1 : 26349-27323



build_mandelkraft_hexkit.ps1 : 27327-28042



build_mandelkraft_historykit.ps1 : 28046-28680



build_mandelkraft_hotreloadkit.ps1 : 28684-29086



build_mandelkraft_i18nkit.ps1 : 29090-29613



build_mandelkraft_imggenkit.ps1 : 29617-30093



build_mandelkraft_inputkit.ps1 : 30097-30452



build_mandelkraft_ipkit.ps1 : 30456-30711



build_mandelkraft_jsonkit.ps1 : 30715-31188



build_mandelkraft_keybindkit.ps1 : 31192-31374



build_mandelkraft_knnkit.ps1 : 31378-31716



build_mandelkraft_langkit.ps1 : 31720-32516



build_mandelkraft_levkit.ps1 : 32520-32763



build_mandelkraft_logringkit.ps1 : 32767-33047



build_mandelkraft_logviewkit.ps1 : 33051-33232



build_mandelkraft_lrukit.ps1 : 33236-33653



build_mandelkraft_macrokit.ps1 : 33657-33840



build_mandelkraft_mandelkraft.ps1 : 33844-34475



build_mandelkraft_matrixkit.ps1 : 34479-34760



build_mandelkraft_memkit.ps1 : 34764-36577



build_mandelkraft_mergekit.ps1 : 36581-36970



build_mandelkraft_missionkit.ps1 : 36974-38811



build_mandelkraft_modelbenchkit.ps1 : 38815-39020



build_mandelkraft_mpsckit.ps1 : 39024-39362



build_mandelkraft_muxkit.ps1 : 39366-39673



build_mandelkraft_navkit.ps1 : 39677-40484



build_mandelkraft_netkit.ps1 : 40488-42132



build_mandelkraft_onboardkit.ps1 : 42136-42331



build_mandelkraft_orchestrator.ps1 : 42335-42710



build_mandelkraft_perf.ps1 : 42714-43969



build_mandelkraft_physkit.ps1 : 43973-44339



build_mandelkraft_pluginkit.ps1 : 44343-44523



build_mandelkraft_promptkit.ps1 : 44527-44968



build_mandelkraft_protocolkit.ps1 : 44972-45372



build_mandelkraft_rationkit.ps1 : 45376-45615



build_mandelkraft_reqbuildkit.ps1 : 45619-45931



build_mandelkraft_reqqueuekit.ps1 : 45935-46272



build_mandelkraft_ringkit.ps1 : 46276-46522



build_mandelkraft_rngkit.ps1 : 46526-46777



build_mandelkraft_rollbackkit.ps1 : 46781-47749



build_mandelkraft_rollkit.ps1 : 47753-48020



build_mandelkraft_routerkit.ps1 : 48024-50050



build_mandelkraft_runlenkit.ps1 : 50054-50258



build_mandelkraft_scaffold.ps1 : 50262-51159



build_mandelkraft_scenekit.ps1 : 51163-51602



build_mandelkraft_schedkit.ps1 : 51606-52972



build_mandelkraft_selfmod.ps1 : 52976-54096



build_mandelkraft_semsearch.ps1 : 54100-55474



build_mandelkraft_servers.ps1 : 55478-56218



build_mandelkraft_sessionkit.ps1 : 56222-56761



build_mandelkraft_shaderkit.ps1 : 56765-57079



build_mandelkraft_sharekit.ps1 : 57083-57254



build_mandelkraft_soclekit.ps1 : 57258-57731



build_mandelkraft_spatialkit.ps1 : 57735-58037



build_mandelkraft_spellkit.ps1 : 58041-58406



build_mandelkraft_statekit.ps1 : 58410-58662



build_mandelkraft_stealkit.ps1 : 58666-58966



build_mandelkraft_tablekit.ps1 : 58970-59637



build_mandelkraft_telemkit.ps1 : 59641-61212



build_mandelkraft_testgenkit.ps1 : 61216-61584



build_mandelkraft_testkit.ps1 : 61588-62005



build_mandelkraft_themekit.ps1 : 62009-62982



build_mandelkraft_tickkit.ps1 : 62986-63286



build_mandelkraft_triekit.ps1 : 63290-63543



build_mandelkraft_tscnkit.ps1 : 63547-63931



build_mandelkraft_ui.ps1 : 63935-68211



build_mandelkraft_uidocs.ps1 : 68215-68498



build_mandelkraft_unionkit.ps1 : 68502-68728



build_mandelkraft_updatekit.ps1 : 68732-68888



build_mandelkraft_varintkit.ps1 : 68892-69141



build_mandelkraft_vaultkit.ps1 : 69145-69816



build_mandelkraft_windowkit.ps1 : 69820-70113



build_mandelkraft_wordcountkit.ps1 : 70117-70748



build_mandelkraft_zerokit.ps1 : 70752-71488

Ajouts et fusion v6.46 (14 novembre 2026, hors archive source)

Nouveaux monolithes crees (canvases, pas de plage de lignes source) :





build_mandelkraft_unitconvkit.ps1 : UnitConv, tools/unit_conv.gd + 8 tests (branche TOOL unit_conv).



build_mandelkraft_slugkit.ps1 : SlugTool, tools/slug_tool.gd + 7 tests (branche TOOL slugify).



build_mandelkraft_diagramkit.ps1 : MermaidGen, tools/mermaid_gen.gd + 6 tests (nouvelle branche TOOL mermaid_gen).



build_mandelkraft_automatakit.ps1 : Fsm, tools/fsm_sim.gd + 7 tests (nouvelle branche TOOL fsm_simulate).



build_mandelkraft_radixkit.ps1 : RadixTool, tools/radix_tool.gd + 7 tests (nouvelle branche TOOL radix_convert).

Fusion v6.46 :





build_mandelkraft_binpack.ps1 = bitkit + crckit + runlenkit + varintkit (BitFlags + Crc32 + RleCodec + VarintCodec, 36 tests, verification fusionnee). Les 4 monolithes d'origine (plages ci-dessus) sont OBSOLETES et doivent etre supprimes du dossier des monolithes.

Nouvelle decoupe en 3 parties (v6-63/v6-64, 586 monolithes) - part_1

Source : projet_mandelkraft_part_1.txt (projet 586 monolithes, generations Lot v6-63/v6-64, 214 monolithes a11yauditkit -> hexkit, 79724 lignes, BOM + CRLF). Plages de lignes dans cette partie (index verifie 214/214, marqueurs START/END en place, aucun doublon de bloc) :





build_mandelkraft_a11yauditkit.ps1 : 233-407



build_mandelkraft_a11ykit.ps1 : 409-729



build_mandelkraft_abbrevkit.ps1 : 731-1128



build_mandelkraft_acceptancekit.ps1 : 1130-1527



build_mandelkraft_adrkit.ps1 : 1529-1926



build_mandelkraft_affinekit.ps1 : 1928-2130 (v1.0 - CHIFFREMENT AFFINE - 2 TOOL(s))



build_mandelkraft_agentcoachkit.ps1 : 2132-2529



build_mandelkraft_agentcommkit.ps1 : 2531-2760



build_mandelkraft_agentcorekit.ps1 : 2762-6143



build_mandelkraft_agentjournalkit.ps1 : 6145-6385



build_mandelkraft_agentramkit.ps1 : 6387-6784



build_mandelkraft_agentruleskit.ps1 : 6786-7183



build_mandelkraft_agentxraykit.ps1 : 7185-7349



build_mandelkraft_aireportkit.ps1 : 7351-7757



build_mandelkraft_airotator.ps1 : 7759-8200 (v6.50 - AIROTATOR - 2 TOOL(s))



build_mandelkraft_alarmkit.ps1 : 8202-8599



build_mandelkraft_aliasindexkit.ps1 : 8601-8998



build_mandelkraft_allocquotakit.ps1 : 9000-9251



build_mandelkraft_allocwatchkit.ps1 : 9253-9426



build_mandelkraft_analysekit.ps1 : 9428-11395



build_mandelkraft_androidprepkit.ps1 : 11397-11794



build_mandelkraft_annotkit.ps1 : 11796-12044



build_mandelkraft_ansikit.ps1 : 12046-12443



build_mandelkraft_anticipationkit.ps1 : 12445-12689



build_mandelkraft_apisignkit.ps1 : 12691-12916



build_mandelkraft_archeokit.ps1 : 12918-13154



build_mandelkraft_archmapkit.ps1 : 13156-13553



build_mandelkraft_arenakit.ps1 : 13555-13832 (v6.50 - ARENAKIT - 2 TOOL(s))



build_mandelkraft_arenapoolkit.ps1 : 13834-14231



build_mandelkraft_argvalidkit.ps1 : 14233-14471



build_mandelkraft_asciiartkit.ps1 : 14473-14870



build_mandelkraft_assertlibkit.ps1 : 14872-15269



build_mandelkraft_assetmemkit.ps1 : 15271-15668



build_mandelkraft_assetreport.ps1 : 15670-15951 (v1.0 - INVENTAIRE - 2 TOOL(s))



build_mandelkraft_atlaspackkit.ps1 : 15953-16350



build_mandelkraft_attentionkit.ps1 : 16352-16600



build_mandelkraft_audiokit.ps1 : 16602-16919 (v6.50 - AUDIOKIT - 2 TOOL(s))



build_mandelkraft_audiomemkit.ps1 : 16921-17147



build_mandelkraft_authkit.ps1 : 17149-17328 (v6.43 - AUTHKIT - 2 TOOL(s))



build_mandelkraft_automatakit.ps1 : 17330-17531 (v6.46 - AUTOMATAKIT - 1 TOOL(s))



build_mandelkraft_autopilotkit.ps1 : 17533-17781



build_mandelkraft_backgroundthrottlekit.ps1 : 17783-18180



build_mandelkraft_backlogkit.ps1 : 18182-18458



build_mandelkraft_backpressurekit.ps1 : 18460-18701



build_mandelkraft_backuprotakit.ps1 : 18703-18924



build_mandelkraft_bannerkit.ps1 : 18926-19147 (v1.0 - AFFICHAGE ASCII - 2 TOOL(s))



build_mandelkraft_base.ps1 : 19149-19623



build_mandelkraft_base32kit.ps1 : 19625-19801 (v1.0 - BASE32 - 2 TOOL(s))



build_mandelkraft_basenkit.ps1 : 19803-19995 (v6.51 - BASENKIT - 2 TOOL(s))



build_mandelkraft_batchinferkit.ps1 : 19997-20253



build_mandelkraft_batchkit.ps1 : 20255-20545 (v6.50 - BATCHKIT - 2 TOOL(s))



build_mandelkraft_batchrename.ps1 : 20547-20853 (v1.1 - RENOMMAGE - 2 TOOL(s))



build_mandelkraft_bbcodekit.ps1 : 20855-21016 (v1.0 - BBCODE - 2 TOOL(s))



build_mandelkraft_behakit.ps1 : 21018-21417 (v6.50 - BEHAKIT - 2 TOOL(s))



build_mandelkraft_benchregkit.ps1 : 21419-21653



build_mandelkraft_benchsuitekit.ps1 : 21655-22052



build_mandelkraft_bigfilekit.ps1 : 22054-22277



build_mandelkraft_binformatkit.ps1 : 22279-22515



build_mandelkraft_binlogkit.ps1 : 22517-22914



build_mandelkraft_binpack.ps1 : 22916-23717



build_mandelkraft_binserkit.ps1 : 23719-24067 (v6.50 - BINSERKIT - 2 TOOL(s))



build_mandelkraft_bisectkit.ps1 : 24069-24287



build_mandelkraft_bitsetkit.ps1 : 24289-24686



build_mandelkraft_blackboardkit.ps1 : 24688-25038 (v6.50 - BLACKBOARDKIT - 2 TOOL(s))



build_mandelkraft_blobstorekit.ps1 : 25040-25328



build_mandelkraft_bloomkit.ps1 : 25330-25596 (v6.50 - BLOOMKIT - 2 TOOL(s))



build_mandelkraft_bookmarkkit.ps1 : 25598-25856



build_mandelkraft_bootreportkit.ps1 : 25858-26255



build_mandelkraft_bracketnavkit.ps1 : 26257-26654



build_mandelkraft_breakerkit.ps1 : 26656-26931 (v6.50 - BREAKERKIT - 2 TOOL(s))



build_mandelkraft_bridgehealthkit.ps1 : 26933-27330



build_mandelkraft_budgetguardkit.ps1 : 27332-27553



build_mandelkraft_budgetkit.ps1 : 27555-28540



build_mandelkraft_buildkit.ps1 : 28542-29619 (v6.27 - BUILDS DE PRODUCTION - 13 TOOL(s))



build_mandelkraft_buildlogkit.ps1 : 29621-30018



build_mandelkraft_cachebudgetkit.ps1 : 30020-30260



build_mandelkraft_cachekit.ps1 : 30262-30718



build_mandelkraft_calcit.ps1 : 30720-31399 (v6.37 - CALCULATRICE - 6 TOOL(s))



build_mandelkraft_calibkit.ps1 : 31401-31798



build_mandelkraft_canarykit.ps1 : 31800-32051



build_mandelkraft_chaoskit.ps1 : 32053-32223



build_mandelkraft_charmapkit.ps1 : 32225-32437 (v1.0 - CARACTERES - 2 TOOL(s))



build_mandelkraft_cipherkit.ps1 : 32439-32611 (v1.0 - CHIFFRES CLASSIQUES - 2 TOOL(s))



build_mandelkraft_cleanroomkit.ps1 : 32613-32840



build_mandelkraft_clipboardkit.ps1 : 32842-33069



build_mandelkraft_closereportkit.ps1 : 33071-33468



build_mandelkraft_cmdkit.ps1 : 33470-34525



build_mandelkraft_cmdsuggestkit.ps1 : 34527-34710



build_mandelkraft_codefoldkit.ps1 : 34712-35109



build_mandelkraft_codegenkit.ps1 : 35111-35336



build_mandelkraft_codelenskit.ps1 : 35338-35735



build_mandelkraft_codewalkkit.ps1 : 35737-35952



build_mandelkraft_cogloadkit.ps1 : 35954-36197



build_mandelkraft_coldstartkit.ps1 : 36199-36596



build_mandelkraft_coldstorekit.ps1 : 36598-36860



build_mandelkraft_collatzkit.ps1 : 36862-37020 (v1.0 - CONJECTURE DE COLLATZ - 2 TOOL(s))



build_mandelkraft_colorkit.ps1 : 37022-37451 (v3.0 - COULEURS - 2 TOOL(s))



build_mandelkraft_contextmenukit.ps1 : 37453-37714



build_mandelkraft_contractkit.ps1 : 37716-38113



build_mandelkraft_convlintkit.ps1 : 38115-38294



build_mandelkraft_cooldownkit.ps1 : 38296-38693



build_mandelkraft_coverestkit.ps1 : 38695-38878



build_mandelkraft_cplxkit.ps1 : 38880-39141 (v6.51 - CPLXKIT - 2 TOOL(s))



build_mandelkraft_crashdumpkit.ps1 : 39143-39540



build_mandelkraft_cronkit.ps1 : 39542-39939



build_mandelkraft_cryptkit.ps1 : 39941-41189



build_mandelkraft_csvdiffkit.ps1 : 41191-41588



build_mandelkraft_csvstreamkit.ps1 : 41590-41818



build_mandelkraft_ctxselectkit.ps1 : 41820-41997



build_mandelkraft_ctxshrinkkit.ps1 : 41999-42396



build_mandelkraft_curiositykit.ps1 : 42398-42795



build_mandelkraft_curvekit.ps1 : 42797-42968 (v1.0 - COURBES - 2 TOOL(s))



build_mandelkraft_dailydigestkit.ps1 : 42970-43226



build_mandelkraft_datadictkit.ps1 : 43228-43479



build_mandelkraft_datamigkit.ps1 : 43481-43709



build_mandelkraft_datekit.ps1 : 43711-43966 (v6.51 - DATEKIT - 2 TOOL(s))



build_mandelkraft_dateparsekit.ps1 : 43968-44365



build_mandelkraft_dbminikit.ps1 : 44367-44764



build_mandelkraft_debatekit.ps1 : 44766-45163



build_mandelkraft_debttrackerkit.ps1 : 45165-45562



build_mandelkraft_debug.ps1 : 45564-47182 (v6.39 - DIAGNOSTIC - 12 TOOL(s))



build_mandelkraft_deckkit.ps1 : 47184-47357 (v1.0 - JEU DE CARTES - 2 TOOL(s))



build_mandelkraft_deltapackkit.ps1 : 47359-47756



build_mandelkraft_demobuildkit.ps1 : 47758-47981



build_mandelkraft_deprecationkit.ps1 : 47983-48380



build_mandelkraft_dequekit.ps1 : 48382-48574



build_mandelkraft_diagpackkit.ps1 : 48576-48798



build_mandelkraft_diagramkit.ps1 : 48800-48990 (v6.46 - DIAGRAMKIT - 2 TOOL(s))



build_mandelkraft_diffkit.ps1 : 48992-50387



build_mandelkraft_diffselfkit.ps1 : 50389-50786



build_mandelkraft_digraphkit.ps1 : 50788-50994 (v6.51 - DIGRAPHKIT - 2 TOOL(s))



build_mandelkraft_disasterkit.ps1 : 50996-51266



build_mandelkraft_diskcachekit.ps1 : 51268-51545



build_mandelkraft_distcheckkit.ps1 : 51547-51777



build_mandelkraft_distrokit.ps1 : 51779-52176



build_mandelkraft_ditherkit.ps1 : 52178-52575



build_mandelkraft_doccommentkit.ps1 : 52577-52793



build_mandelkraft_doccovkit.ps1 : 52795-52971



build_mandelkraft_docgenkit.ps1 : 52973-54164 (v6.30 - DOCUMENTATION - 12 TOOL(s))



build_mandelkraft_docgraphkit.ps1 : 54166-54563



build_mandelkraft_doclint.ps1 : 54565-54783 (v1.0 - COUVERTURE DOCUMENTATION - 2 TOOL(s))



build_mandelkraft_docsbuildkit.ps1 : 54785-55009



build_mandelkraft_dodkit.ps1 : 55011-55378 (v6.50 - DODKIT - 2 TOOL(s))



build_mandelkraft_doneloopkit.ps1 : 55380-55777



build_mandelkraft_dragdropkit.ps1 : 55779-56032



build_mandelkraft_dryrunkit.ps1 : 56034-56277



build_mandelkraft_dupfilekit.ps1 : 56279-56508



build_mandelkraft_dusizekit.ps1 : 56510-56763 (v1.0 - OCCUPATION DISQUE - 2 TOOL(s))



build_mandelkraft_easekit.ps1 : 56765-56990 (v6.50 - EASEKIT - 2 TOOL(s))



build_mandelkraft_editorcmdkit.ps1 : 56992-57389



build_mandelkraft_editorplugin.ps1 : 57391-58008 (v6.50 - EDITORPLUGIN - 4 TOOL(s))



build_mandelkraft_embedcachekit.ps1 : 58010-58266



build_mandelkraft_embedflatkit.ps1 : 58268-58665



build_mandelkraft_emptykit.ps1 : 58667-58924 (v1.0 - NETTOYAGE - 2 TOOL(s))



build_mandelkraft_encodfixkit.ps1 : 58926-59323



build_mandelkraft_encodkit.ps1 : 59325-59611 (v1.1 - ENCODAGE - 2 TOOL(s))



build_mandelkraft_envcheckkit.ps1 : 59613-60010



build_mandelkraft_envfilekit.ps1 : 60012-60409



build_mandelkraft_envmatrixkit.ps1 : 60411-60619



build_mandelkraft_errclasskit.ps1 : 60621-60851



build_mandelkraft_errdictkit.ps1 : 60853-61079



build_mandelkraft_errkit.ps1 : 61081-61299 (v1.0 - CATALOGUE ERREURS - 2 TOOL(s))



build_mandelkraft_estikit.ps1 : 61301-61698



build_mandelkraft_evalsuitekit.ps1 : 61700-61875



build_mandelkraft_exportauditkit.ps1 : 61877-62274



build_mandelkraft_exportkit.ps1 : 62276-63319 (v6.39 - EXPORTS ET SORTIES - 7 TOOL(s))



build_mandelkraft_exportmatrixkit.ps1 : 63321-63718



build_mandelkraft_facetkit.ps1 : 63720-64117



build_mandelkraft_failoverswitchkit.ps1 : 64119-64516



build_mandelkraft_failureatlaskit.ps1 : 64518-64784



build_mandelkraft_favkit.ps1 : 64786-65059 (v1.1 - FAVORIS - 2 TOOL(s))



build_mandelkraft_feedbackkit.ps1 : 65061-65458



build_mandelkraft_fewshotkit.ps1 : 65460-65857



build_mandelkraft_fibokit.ps1 : 65859-66008 (v1.0 - FIBONACCI - 2 TOOL(s))



build_mandelkraft_finalcheckkit.ps1 : 66010-66256



build_mandelkraft_fixturekit.ps1 : 66258-66655



build_mandelkraft_flakykit.ps1 : 66657-66886



build_mandelkraft_flatgraphkit.ps1 : 66888-67285



build_mandelkraft_flatkit.ps1 : 67287-67752



build_mandelkraft_focuskit.ps1 : 67754-67931 (v6.44 - FOCUSKIT - 2 TOOL(s))



build_mandelkraft_fontkit.ps1 : 67933-68160



build_mandelkraft_forensickit.ps1 : 68162-68371



build_mandelkraft_formatlockkit.ps1 : 68373-68638



build_mandelkraft_formkit.ps1 : 68640-68927



build_mandelkraft_framekit.ps1 : 68929-69203 (v6.50 - FRAMEKIT - 2 TOOL(s))



build_mandelkraft_frameprofkit.ps1 : 69205-69429



build_mandelkraft_ftindexkit.ps1 : 69431-69828



build_mandelkraft_futureproofkit.ps1 : 69830-70039



build_mandelkraft_gcadvisorkit.ps1 : 70041-70273



build_mandelkraft_gdextkit.ps1 : 70275-70446



build_mandelkraft_gdsapikit.ps1 : 70448-70845



build_mandelkraft_geomkit.ps1 : 70847-71035 (v1.0 - GEOMETRIE 2D - 2 TOOL(s))



build_mandelkraft_gitstatkit.ps1 : 71037-71434



build_mandelkraft_glossarykit.ps1 : 71436-71833



build_mandelkraft_goalstackkit.ps1 : 71835-72232



build_mandelkraft_goldfilekit.ps1 : 72234-72631



build_mandelkraft_graykit.ps1 : 72633-72772 (v1.0 - CODE DE GRAY - 2 TOOL(s))



build_mandelkraft_gridkit.ps1 : 72774-73092 (v6.50 - GRIDKIT - 2 TOOL(s))



build_mandelkraft_growthkit.ps1 : 73094-73491



build_mandelkraft_guardrailkit.ps1 : 73493-73722



build_mandelkraft_habitkit.ps1 : 73724-73975



build_mandelkraft_halluciguardkit.ps1 : 73977-74374



build_mandelkraft_handbookkit.ps1 : 74376-74600



build_mandelkraft_handoffkit.ps1 : 74602-74840



build_mandelkraft_hanoikit.ps1 : 74842-75050 (v1.0 - TOURS DE HANOI - 2 TOOL(s))



build_mandelkraft_hashguardkit.ps1 : 75052-75289



build_mandelkraft_healthkit.ps1 : 75291-76219 (v6.18 - SANTE DES DEPLOIEMENTS - 6 TOOL(s))



build_mandelkraft_healthscorekit.ps1 : 76221-76618



build_mandelkraft_heapkit.ps1 : 76620-76916 (v6.50 - HEAPKIT - 2 TOOL(s))



build_mandelkraft_helpcontextkit.ps1 : 76918-77115



build_mandelkraft_helpdockit.ps1 : 77117-77629



build_mandelkraft_helpkit.ps1 : 77631-78606



build_mandelkraft_helpsearchkit.ps1 : 78608-79005



build_mandelkraft_hexkit.ps1 : 79007-79723 (v6.40 - HEXADECIMAL - 8 TOOL(s))

Reception de part_3 (16 novembre 2026) - selfrepairkit -> zerokit

Source : projet_mandelkraft_part_3.txt (projet 586 monolithes, generations Lot v6-63/v6-64, 150 monolithes selfrepairkit -> zerokit, 54431 lignes, BOM + CRLF). Plages de lignes dans cette partie (index verifie 150/150, contiguite 150/150, marqueurs START/END en place, aucun marqueur double, aucun doublon de bloc, aucun doublon de cible Write-FileUtf8) :





build_mandelkraft_selfrepairkit.ps1 : 169-406



build_mandelkraft_selftestkit.ps1 : 408-805



build_mandelkraft_semsearch.ps1 : 807-2182



build_mandelkraft_semverkit.ps1 : 2184-2629 (v3.2 - VERSIONS - 2 TOOL(s))



build_mandelkraft_sentimkit.ps1 : 2631-3028



build_mandelkraft_serialcostkit.ps1 : 3030-3237



build_mandelkraft_servers.ps1 : 3239-3980 (v6 - SERVEURS & IA - 1 TOOL(s))



build_mandelkraft_sessionkit.ps1 : 3982-4522



build_mandelkraft_sessionreplaykit.ps1 : 4524-4764



build_mandelkraft_sessionsealkit.ps1 : 4766-5019



build_mandelkraft_setopskit.ps1 : 5021-5418



build_mandelkraft_sfxkit.ps1 : 5420-5640 (v1.0 - SFX PROCEDURAUX - 2 TOOL(s))



build_mandelkraft_shaderkit.ps1 : 5642-5957



build_mandelkraft_shaderprecompkit.ps1 : 5959-6180



build_mandelkraft_sharekit.ps1 : 6182-6354 (v6.44 - SHAREKIT - 2 TOOL(s))



build_mandelkraft_sheetkit.ps1 : 6356-6585 (v1.0 - SPRITESHEETS - 2 TOOL(s))



build_mandelkraft_shortcutcoachkit.ps1 : 6587-6836



build_mandelkraft_shutseqkit.ps1 : 6838-7235



build_mandelkraft_signalkit.ps1 : 7237-7475 (v1.0 - CARTE DES SIGNAUX - 2 TOOL(s))



build_mandelkraft_signcheckkit.ps1 : 7477-7704



build_mandelkraft_singleinstkit.ps1 : 7706-8103



build_mandelkraft_skillgapkit.ps1 : 8105-8353



build_mandelkraft_skilltreekit.ps1 : 8355-8752



build_mandelkraft_slotpoolkit.ps1 : 8754-8932



build_mandelkraft_slugkit.ps1 : 8934-9195 (v3.0 - SLUGS - 2 TOOL(s))



build_mandelkraft_smoketestkit.ps1 : 9197-9402



build_mandelkraft_snapshotkit.ps1 : 9404-9645



build_mandelkraft_snippetextractkit.ps1 : 9647-10044



build_mandelkraft_soakit.ps1 : 10046-10271



build_mandelkraft_soclekit.ps1 : 10273-10747



build_mandelkraft_soundexkit.ps1 : 10749-10943 (v1.0 - PHONETIQUE - 2 TOOL(s))



build_mandelkraft_sparkkit.ps1 : 10945-11105 (v1.0 - MINI-GRAPHIQUES - 2 TOOL(s))



build_mandelkraft_spatialkit.ps1 : 11107-11410 (v6.50 - SPATIALKIT - 2 TOOL(s))



build_mandelkraft_spellcheckkit.ps1 : 11412-11610



build_mandelkraft_spellkit.ps1 : 11612-11978



build_mandelkraft_splitviewkit.ps1 : 11980-12377



build_mandelkraft_spritegridkit.ps1 : 12379-12776



build_mandelkraft_statekit.ps1 : 12778-13031 (v6.50 - STATEKIT - 2 TOOL(s))



build_mandelkraft_staticdepkit.ps1 : 13033-13230



build_mandelkraft_statmath.ps1 : 13232-13429 (v1.1 - DISPERSION STATISTIQUE - 2 TOOL(s))



build_mandelkraft_statusbarkit.ps1 : 13431-13653



build_mandelkraft_stdoutparsekit.ps1 : 13655-14052



build_mandelkraft_stealkit.ps1 : 14054-14355 (v6.50 - STEALKIT - 2 TOOL(s))



build_mandelkraft_stemmerkit.ps1 : 14357-14754



build_mandelkraft_stopseqkit.ps1 : 14756-15008



build_mandelkraft_stopwatchkit.ps1 : 15010-15407



build_mandelkraft_stratkit.ps1 : 15409-15653



build_mandelkraft_streamparsekit.ps1 : 15655-15872



build_mandelkraft_streamresumekit.ps1 : 15874-16271



build_mandelkraft_strpoolkit.ps1 : 16273-16670



build_mandelkraft_structuredoutkit.ps1 : 16672-16919



build_mandelkraft_swapguardkit.ps1 : 16921-17318



build_mandelkraft_swarmkit.ps1 : 17320-17541



build_mandelkraft_syllabkit.ps1 : 17543-17733 (v1.0 - SYLLABES FRANCAISES - 2 TOOL(s))



build_mandelkraft_synckit.ps1 : 17735-18132



build_mandelkraft_tabkit.ps1 : 18134-18531



build_mandelkraft_tablekit.ps1 : 18533-19201 (v6.40 - TABLEAUX TEXTE - 6 TOOL(s))



build_mandelkraft_tabulatekit.ps1 : 19203-19600



build_mandelkraft_taskdecompkit.ps1 : 19602-19999



build_mandelkraft_tcpmuxkit.ps1 : 20001-20398



build_mandelkraft_telemkit.ps1 : 20400-21972 (v6.36 - OBSERVABILITE - 18 TOOL(s))



build_mandelkraft_temperaturekit.ps1 : 21974-22232



build_mandelkraft_testbudgetkit.ps1 : 22234-22631



build_mandelkraft_testcleanupkit.ps1 : 22633-22838



build_mandelkraft_testfirstkit.ps1 : 22840-23103



build_mandelkraft_testfreezekit.ps1 : 23105-23355



build_mandelkraft_testfuzzkit.ps1 : 23357-23754



build_mandelkraft_testgenkit.ps1 : 23756-24125



build_mandelkraft_testkit.ps1 : 24127-24545



build_mandelkraft_testmapkit.ps1 : 24547-24944



build_mandelkraft_testorderkit.ps1 : 24946-25164



build_mandelkraft_testreportkit.ps1 : 25166-25424



build_mandelkraft_testshardkit.ps1 : 25426-25653



build_mandelkraft_textkit.ps1 : 25655-25830 (v1.0 - MISE EN FORME TEXTE - 2 TOOL(s))



build_mandelkraft_textnormkit.ps1 : 25832-26229



build_mandelkraft_texturememkit.ps1 : 26231-26458



build_mandelkraft_textwrapkit.ps1 : 26460-26857



build_mandelkraft_themekit.ps1 : 26859-27833 (v6.22 - THEMES DE L INTERFACE - 7 TOOL(s))



build_mandelkraft_thermalwatchkit.ps1 : 27835-28232



build_mandelkraft_thinkmodeskit.ps1 : 28234-28631



build_mandelkraft_tickkit.ps1 : 28633-28934 (v6.50 - TICKKIT - 2 TOOL(s))



build_mandelkraft_tileautokit.ps1 : 28936-29333



build_mandelkraft_tinytaskkit.ps1 : 29335-29605



build_mandelkraft_toastkit.ps1 : 29607-30004



build_mandelkraft_todokit.ps1 : 30006-30273



build_mandelkraft_tokencountkit.ps1 : 30275-30672



build_mandelkraft_tomlkit.ps1 : 30674-30911



build_mandelkraft_toolcallkit.ps1 : 30913-31310



build_mandelkraft_toolrouterkit.ps1 : 31312-31543



build_mandelkraft_tracekit.ps1 : 31545-31783



build_mandelkraft_translitkit.ps1 : 31785-32182



build_mandelkraft_treeprintkit.ps1 : 32184-32581



build_mandelkraft_triekit.ps1 : 32583-32837 (v6.51 - TRIEKIT - 2 TOOL(s))



build_mandelkraft_triggerkit.ps1 : 32839-33236



build_mandelkraft_tscnkit.ps1 : 33238-33623



build_mandelkraft_turncachekit.ps1 : 33625-34022



build_mandelkraft_turnpackkit.ps1 : 34024-34205



build_mandelkraft_typocorrectkit.ps1 : 34207-34604



build_mandelkraft_ui.ps1 : 34606-38883



build_mandelkraft_uicopykit.ps1 : 38885-39147



build_mandelkraft_uidiffkit.ps1 : 39149-39546



build_mandelkraft_uidocs.ps1 : 39548-39832 (v6.40 - DOCUMENTATION DE L INTERFACE - 0 TOOL(s))



build_mandelkraft_uiflowkit.ps1 : 39834-40094



build_mandelkraft_uilogkit.ps1 : 40096-40344



build_mandelkraft_uisnapshotkit.ps1 : 40346-40567



build_mandelkraft_uitipskit.ps1 : 40569-40783



build_mandelkraft_unionkit.ps1 : 40785-41012 (v6.51 - UNIONKIT - 2 TOOL(s))



build_mandelkraft_unitconvkit.ps1 : 41014-41296 (v3.0 - CONVERSIONS - 2 TOOL(s))



build_mandelkraft_unpackkit.ps1 : 41298-41524 (v1.0 - LECTURE ARCHIVES - 2 TOOL(s))



build_mandelkraft_updatefeedkit.ps1 : 41526-41752



build_mandelkraft_updatekit.ps1 : 41754-41911 (v6.43 - UPDATEKIT - 2 TOOL(s))



build_mandelkraft_urlkit.ps1 : 41913-42114 (v1.0 - URL - 2 TOOL(s))



build_mandelkraft_usageexamplekit.ps1 : 42116-42323



build_mandelkraft_usagestatkit.ps1 : 42325-42499



build_mandelkraft_utf8kit.ps1 : 42501-42898



build_mandelkraft_uuidkit.ps1 : 42900-43202 (v3.0 - IDENTIFIANTS - 2 TOOL(s))



build_mandelkraft_validator.ps1 : 43204-43566 (v3.0 - VALIDATEUR - 5 TOOL(s))



build_mandelkraft_vaultkit.ps1 : 43568-44240



build_mandelkraft_vecmathkit.ps1 : 44242-44639



build_mandelkraft_verifierkit.ps1 : 44641-45038



build_mandelkraft_verifychainkit.ps1 : 45040-45263



build_mandelkraft_versionbumpkit.ps1 : 45265-45504



build_mandelkraft_versionlockkit.ps1 : 45506-45903



build_mandelkraft_versionstampkit.ps1 : 45905-46302



build_mandelkraft_vocabclampkit.ps1 : 46304-46523



build_mandelkraft_vramguardkit.ps1 : 46525-46922



build_mandelkraft_waitfreekit.ps1 : 46924-47321



build_mandelkraft_walminikit.ps1 : 47323-47581



build_mandelkraft_watchdirkit.ps1 : 47583-47777



build_mandelkraft_watchdogkit.ps1 : 47779-47999



build_mandelkraft_wavgenkit.ps1 : 48001-48398



build_mandelkraft_webexportkit.ps1 : 48400-48797



build_mandelkraft_whatifkit.ps1 : 48799-48966



build_mandelkraft_whatsnewkit.ps1 : 48968-49230 (v1.1 - NOVEAUTES - 2 TOOL(s))



build_mandelkraft_whitespacekit.ps1 : 49232-49629



build_mandelkraft_windowkit.ps1 : 49631-49925 (v6.50 - WINDOWKIT - 2 TOOL(s))



build_mandelkraft_wizardkit.ps1 : 49927-50181



build_mandelkraft_wordcountkit.ps1 : 50183-50815 (v6.38 - COMPTAGE DE TEXTE - 6 TOOL(s))



build_mandelkraft_wordfreqkit.ps1 : 50817-51214



build_mandelkraft_wordplaykit.ps1 : 51216-51393 (v1.0 - JEUX DE MOTS - 2 TOOL(s))



build_mandelkraft_wordskit.ps1 : 51395-51604 (v1.0 - MOTS - 2 TOOL(s))



build_mandelkraft_worklogkit.ps1 : 51606-51854



build_mandelkraft_workspacekit.ps1 : 51856-52253



build_mandelkraft_workstealkit.ps1 : 52255-52490



build_mandelkraft_writeguard.ps1 : 52492-52791 (v1.1 - PROTECTION ECRITURE - 2 TOOL(s))



build_mandelkraft_writewallkit.ps1 : 52793-53058



build_mandelkraft_yamlkit.ps1 : 53060-53288



build_mandelkraft_zenmodekit.ps1 : 53290-53515



build_mandelkraft_zerocopykit.ps1 : 53517-53691



build_mandelkraft_zerokit.ps1 : 53693-54430
