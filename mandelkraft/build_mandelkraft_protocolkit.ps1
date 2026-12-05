
#  v6.44 : re-livraison a l identique du corps v6.41 (monolithe absent du dossier de Jules).
#  v6.56 : alignement (fusion de la branche v6.46) : 5 nouvelles lignes TOOL
#  (binds_manage, mbench_run, mermaid_gen, fsm_simulate, radix_convert) ;
#  mentions randkit / uuidkit corrigees en hexkit ; description unit_conv
#  elargie aux nouveaux domaines. RE-COPIER ce monolithe.
#  v6.41 : 5 nouvelles lignes TOOL (help_query, tooltip_set, test_report,
#  enet_status, chunk_wrap) inserees avant TOOL write_file ; note v6.41.

#  v6.41 : 5 nouvelles lignes TOOL (help_query, tooltip_set, test_report, enet_status, chunk_wrap).
# ============================================================================
#  build_mandelkraft_protocolkit.ps1 - MONOLITHE PROTOCOLE AGENT v6.40
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  decoupage v6.40 : le moteur agentique (agentcorekit) grossit a chaque
#  version (nouveaux TOOLs, routage, garde-fous) alors que le texte du
#  protocole d outils est stable : le const PROTOCOL est extrait ici dans un
#  fichier dedie, reference par ai_agent_manager.gd (ToolProtocol.PROTOCOL).
#  contenu :
#   - addons/mandelkrafter/servers/agent/tool_protocol.gd : ToolProtocol (class_name, RefCounted) :
#     texte du protocole d outils injecte dans les 3 phases de l agent.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path
Write-Host "[PROTOCOLKIT] installation du protocole agent v6.40..." -ForegroundColor Cyan
function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}
$ToolProtocol = @'
class_name ToolProtocol
extends RefCounted

## texte du protocole d outils de l agent mandelkraft.
## extrait du monolithe agentcorekit en v6.40 (decoupage : le protocole est
## stable, le moteur grossit). reference : ToolProtocol.PROTOCOL.
## typage strict, ascii sans accents.

const PROTOCOL: String = """protocole d outils - une ligne par appel, valeurs sans espaces :
TOOL read_file path=res://chemin
TOOL list_files path=res://dossier
TOOL list_tree path=res://dossier
TOOL delete_file path=res://chemin
TOOL check_script path=res://chemin
TOOL export preset=windows
TOOL export preset=linux
TOOL export preset=web
TOOL export preset=macos
TOOL export preset=project
(le preset project empaquette le projet source en zip independant ouvrable dans godot)
TOOL run_tests
(banc de tests headless de res://tests/ : un fichier *_test.gd par module, methodes test_ qui renvoient une chaine vide si elles passent ; la derniere ligne RAPPORT_JSON contient le rapport structure {total, passes, echecs, echoues} pour re-injection immediate en cas d echec)
TOOL list_symbols path=res://chemin
(symboles d un fichier gdscript : classe, fonctions, signaux, variables, constantes)
TOOL map_deps
(carte des dependances entre les fichiers gdscript du projet)
TOOL rename_symbol ancien=nom nouveau=nouveau_nom
(renomme un symbole dans tout le projet ; identifiants alphanumeriques _ uniquement)
TOOL workspace_set name=nom
TOOL workspace_list
(workspaces isoles : les chemins res:// de l agent sont reroutes vers workspace/subproject_lab/<nom> ; workspace_set sans name = retour au projet reel)
TOOL mem_note cle=nom_souvenir
==DEBUT==
texte du souvenir durable
==FIN==
(sauvegarde un souvenir persistant dans user://ia/souvenirs/)
TOOL export_godot_project source=res://dossier dest=res://chemin.zip
(empaquette un projet godot NON compile en zip de sources (dossier .godot ignore) : reimportable dans le gestionnaire de projets)
TOOL self_apply path=res://main.gd
==DEBUT==
--ANCIEN--
bloc exact a remplacer
--NOUVEAU--
bloc de remplacement
--FINPATCH--
==FIN==
(auto-modification de l IDE : sauvegarde horodatee AVANT ecriture, restauration automatique si le patch est refuse)
TOOL debug_info
(audit statique des scripts .gd du projet : caracteres non ascii, walrus, indentation ; rapport memoire / fps / pid)
TOOL spell_check path=res://fichier.gd
(orthographe des commentaires d un .gd ou du contenu d un .md, dictionnaire francais integre + personnel)
TOOL apply_unified path=res://fichier
==DEBUT==
@@ -1,3 +1,3 @@
 ligne inchangee
-ligne supprimee
+ligne ajoutee
==FIN==
(patch unifie standard : contexte de chaque hunk verifie, refus integral sans ecriture si le contexte differe, sauvegarde prealable si SelfMod est present)
TOOL plan_set objectif=nom_de_l_objectif
==DEBUT==
premiere sous-tache
deuxieme sous-tache
==FIN==
(depose le plan d implementation persistant : une tache par ligne ; l utilisateur le voit dans l onglet agent et la commande /plan)
TOOL plan_list
(lit le plan courant avec son etat [ ] / [x])
TOOL plan_done index=2 fait=1
(coche ou decoche une tache du plan, fait=0 pour decocher)
TOOL snip_add nom=nom_du_snippet tags=godot,camera
==DEBUT==
code du fragment
==FIN==
(enregistre ou met a jour un fragment de code reutilisable dans la bibliotheque persistante)
TOOL snip_get nom=nom_du_snippet
(relit le code d un fragment enregistre)
TOOL snip_list
(liste les fragments du coffre avec leurs tags)
TOOL snip_search requete=mot
(recherche par nom ou par tag, insensible a la casse)
TOOL logs_read source= lignes=60 erreurs=1
(lit les journaux de l IDE et du moteur ; sans source, toutes les sources ; erreurs=1 filtre les lignes d erreur)
TOOL batch_execute
==DEBUT==
[{"outil": "write_file", "args": {"path": "res://x.gd", "texte": "..."}}, {"outil": "apply_patch", "args": {"path": "res://y.gd", "patch": "--ANCIEN-- ... --NOUVEAU-- ... --FINPATCH--"}}]
==FIN==
(execution ATOMIQUE d un tableau JSON d operations write_file / apply_patch / delete_file : au premier echec, retour arriere complet des cibles deja modifiees)
TOOL help_add sujet=nom_du_sujet
==DEBUT==
texte d aide concis
==FIN==
(enrichit l aide vivante de l IDE : le sujet devient consultable par tous)
TOOL mem_hygiene
(passe d hygiene memoire : purge des sauvegardes .bak et .tmp de plus de 24 h, rapport RAM / objets / noeuds ; module memkit)
TOOL scaffold kind=node nom=NomClasse dossier=res://scripts/
(genere un gabarit verifie : node, ref, autoload ou scene ; refus d ecrasement, annulation atomique si le script est invalide ; module scaffold)
TOOL validate_project
(audite la structure du projet : project.godot, unicite et existence des autoloads, validite des .json, references des .tscn ; lecture seule ; module validator)
TOOL sem_search requete=mot limite=5
(recherche semantique locale dans les scripts .gd par decoupage en fonctions, score TF-IDF ; utile pour retrouver un symbole ou un exemple avant de patcher ; module semsearch)
TOOL fuzzy_search requete=mot limite=8
(recherche floue des commandes de l IDE : sous-sequence insensible a la casse, bonus consecutif et debut de mot ; utile pour decouvrir la bonne commande avant de l utiliser ; module semsearch)
TOOL session_save
(sauvegarde l etat de session de l IDE dans user://session_state.json avec repli .bak ; module sessionkit)
TOOL session_load
(recharge l etat de session de l IDE, repli automatique sur la sauvegarde si le fichier principal est corrompu ; module sessionkit)
TOOL heavy_stats
(etat du pool de travaux lourds : travaux soumis, termines, derniers resultats ; les calculs de differences sont delegates au pool de threads, jamais sur le fil principal ; module heavykit)
TOOL vec_add cle=nom_du_document
==DEBUT==
texte a memoriser (extrait de code, convention, note)
==FIN==
(vectorise le texte dans l index vectoriel 100 pour cent local (hachage 256 dimensions, cosinus) et le persiste ; module veckit)
TOOL vec_search requete=mot limite=5
(recherche par similarite dans l index vectoriel local : retrouve une note ou un extrait memorise meme sans mot exact commun ; module veckit)
TOOL async_index racine=res:// force=0
(lance l indexation semantique en ARRIERE-PLAN via le pool de threads : reponse immediate, resultat consultable ensuite par TOOL heavy_stats ; module asyncindex)
TOOL deps_async
(carte de dependances du projet calculee en ARRIERE-PLAN via le pool de threads : reponse immediate, resultat consultable ensuite par TOOL heavy_stats ; repli synchrone si le pool est absent ; module heavykit)
TOOL boot_report
(rapport de demarrage de l IDE : etapes de diagnostic chronometrees, modules optionnels du kit verifies, rapport OK / ECHEC ; module bootkit)
TOOL log_write niveau=info message=...
(bloc = message possible ; ecrit une entree horodatee dans le journal structure de l IDE : niveaux debug/info/warning/error, tampon circulaire 500 + fichier user://ia/journal.log en append ; module telemkit)
TOOL log_read niveau=warning limite=20
(dernieres entrees du journal de l IDE filtrees par niveau minimal, secrets masques avant envoi ; module telemkit)
TOOL profile_save nom=refactor tours=120 mode=performance
(bloc = objectif ; enregistre ou met a jour un profil de mission reutilisable : objectif + reglages (tours 1-15250, mode eco/equilibre/performance/auto, modele) ; module multiagent)
TOOL profile_load nom=refactor
(rend l objectif et les reglages du profil, prets a lancer la mission ; module multiagent)
TOOL profile_list
(noms des profils de mission enregistres, plafond 20 ; module multiagent)
TOOL redact
(bloc = texte possible ; masque les cles d API et les jetons longs avant tout envoi ou affichage : regle de confidentialite, aucun diagnostic ne sort sans ce masque ; module cryptkit)
TOOL ctx_check budget=1024
(bloc = texte possible ; estime le cout en tokens d un texte (4 caracteres par token) et le tronque au budget si depassement : la fenetre du modele local ne sature jamais, contrainte 1 Go libre ; module budgetkit)
TOOL delta_snap tag=etiquette racine=res://
(instantane du projet par empreintes de contenu + delta depuis l instantane precedent : ajouts, suppressions, modifications ; persiste user://ia/deltas/ avec plafond 32 ; utile pour mesurer l impact reel d une serie de patchs ; module deltakit)
TOOL hash_check chemin=res://addons/mandelkrafter/ai/core/mon_module.gd
(valide l empreinte d un module AVANT tout chargement dynamique : module modifie ou corrompu = chargement refuse, module inconnu = enregistre puis verifie ; module cryptkit)
TOOL lang_list
(liste les langues disponibles dans le pack de localisation + nombre de cles en base ; module langkit)
TOOL health_check
(rapport d etat du deploiement : RAM disponible, fps, pid, uptime, objets, noeuds, noeuds orphelins, etat du client IA local, verdict OK / ALERTE ; module healthkit)
TOOL telem_snapshot
(instantane de telemetrie : metriques en tampons circulaires partages fps / ram disponible + compteurs, moyennes par fenetre glissante ; module telemkit)
TOOL path_find depart=x,y arrivee=x,y diagonal=0|1
(bloc = grille ascii : '.' ou ' ' libre, '#' mur, chiffre = cout d entree ; rend le chemin A etoile le moins couteux, cases explorees et cout total ; utile pour tester la navigation des projets de jeu ; module navkit)
TOOL asset_link projet=<nom> nom=<actif> image=res://chemin.png
(integre une image generee dans les actifs du projet du workspace : copie confinee res://workspace/<projet>/assets/ + manifeste avec empreinte ; refus d ecrasement ; module imagekit)
TOOL asset_list projet=<nom>
(liste les actifs enregistres d un projet du workspace avec leurs empreintes ; module imagekit)
TOOL proof_note empreinte=<hache> ok=1
(bloc = empreinte possible ; ok=1 = essai prouve, sinon resultat=... journalise un echec ; 3 echecs identiques = ALERTE : changez de strategie, ne reessayez jamais le meme patch en boucle ; module rollbackkit)
TOOL heart_status
(etat du battement de coeur reseau : pairs surveilles, vivants, muets ; sauvegarde des etats conseillee si des pairs sont muets ; module healthkit)
TOOL prompt_save role=<architecte|codeur|qa|...>
(bloc = contenu ; enregistre ou met a jour la consigne systeme d un role d agent, version incrementee automatiquement : les prompts vivent dans la bibliotheque, jamais codes en dur ; module promptkit)
TOOL prompt_get role=<architecte|codeur|qa|...>
(consigne systeme versionnee d un role d agent : la version la plus recente fait autorite ; module promptkit)
TOOL prompt_list
(liste les roles de la bibliotheque de prompts avec version, taille et date ; module promptkit)
TOOL tool_list
(catalogue complet des outils disponibles avec leurs arguments requis et optionnels : consultez-le AVANT d appeler un outil dont vous n etes pas sur ; module toolregistry)
TOOL arbitrate agent=<nom> score=<0-100> | decide=1 force=0|1
(bloc = proposition ; soumet une proposition d agent a l arbitre de consensus, ou tranche avec decide=1 ; apres 3 tours sans consensus, force=1 est la seule option : jamais de debat infini ; module arbitrator)
TOOL vault_save nom=<identifiant> motdepasse=<phrase>
(bloc = valeur ; chiffre une donnee sensible (cle d API, jeton) en AES 256 : rien n est stocke en clair sur le disque ; module cryptkit)
TOOL vault_load nom=<identifiant> motdepasse=<phrase>
(dechiffre une donnee du coffre ; SENSIBLE : utilisez la valeur sans la reafficher dans les journaux ; module cryptkit)
TOOL bench_run nom=<banc> [iterations=<1-1000>]
(execute un banc de performances : min / moyenne / max en microsecondes ; REFUSE automatiquement si une activite lourde est en cours : ne jamais benchmarker pendant une ecriture de code ; module perf)
TOOL bench_report
(rapport lisible des derniers benchmarks executes ; consultez-le apres un bench_run pour comparer les mesures ; module perf)
TOOL mbench_run [action=rapport|purger]
(banc de generation des MODELES : rapport lisible classe par moyenne, purger vide l historique user://ia/bench.json ; module modelbenchkit)
TOOL theme_list
(liste les themes de l interface disponibles : sombre, clair, contraste et themes personnalises ; module themekit)
TOOL doc_extract racine=res://addons/mandelkrafter/ai [profondeur=<1-6>]
(extrait la documentation des scripts : classes, methodes, signaux et commentaires ## ; alimente la base vectorielle avec des extraits cibles au lieu du projet brut ; module docgenkit)
TOOL route_pick tache=<tache> [charge=<0-100>]
(choisit le modele adapte a la tache via la chaine enregistree ; charge 70 ou plus = degradation automatique vers le modele suivant ; les modeles en echec repetes sont ecartes ; module routerkit)
TOOL bak_purge racine=res:// [age_h=<heures>] [dry=1]
(purge les sauvegardes .bak de plus de age_h heures, 24 par defaut ; dry=1 = simulation sans suppression ; rapport : fichiers purges, octets liberes ; module memkit)
TOOL iso_check mission=<identifiant> chemin=<chemin>
(verifie et reecrit un chemin vers le sandbox strict de la mission res://workspace/<mission>/ ; refus explicites : remontee .., chemin absolu OS, user://, autre mission, project.godot, .godot ; utilisez le chemin retourne pour TOUTE ecriture de mission ; module multiagent)
TOOL webhook_set nom=<identifiant> url=<http...> events=<deploy,crash,health,mission>
(abonne un webhook de sante des deploiements a un ou plusieurs evenements separes par des virgules ; plafond 8 ; module notifykit)
TOOL webhook_notify evenement=<deploy|crash|health|mission>
(bloc = donnees ; notifie les webhooks abonnes a l evenement avec un corps JSON normalise ; sans reseau configure, les corps sont mis en file sortante ; module notifykit)
TOOL lint_source chemin=<res://...gd>
(bloc = source optionnelle ; analyse statique d un script GDScript AVANT ecriture : ascii, walrus, indentation par tabulations, declarations non typees, func sans type de retour, pieges connus CodeHighlighter et PackedByteArray ; avec un bloc, analyse la source fournie, sinon le fichier designe ; corrigez TOUS les problemes signales avant toute ecriture ; module analysekit)
TOOL token_count
(bloc = texte ou texte=<texte> ; estime le nombre de tokens d un texte et verifie qu il tient dans le budget de contexte ; en cas de depassement, tronquez par blocs semantiques avec fit_prompt ; module budgetkit)
TOOL vram_check nom=<modele> [contexte=<512-32768>] [params_mds=<milliards>] [bits=<2-16>]
(estime l empreinte VRAM d un modele local AVANT chargement : poids, cache KV, overhead, total, et compatibilite avec le budget de 1840 Mo de la carte video ; un modele inconnu est enregistre au catalogue si params_mds est fourni ; module budgetkit)
TOOL ast_check chemin=<res://...gd>
(bloc = source optionnelle ; analyse structurelle d un script GDScript AVANT ecriture : arbre d indentations, mots-cles utilises comme identifiants (var pass...), declarations var/const non typees, func sans type de retour, membres dupliques, blocs mal introduits ; avec un bloc, analyse la source fournie, sinon le fichier designe ; corrigez TOUS les problemes signales avant toute ecriture ; module astkit)
TOOL history_list chemin=<res://...>
(liste les versions horodatees enregistrees pour un fichier par l historique automatique des ecritures ; TOOL history_restore chemin=<...> horodatage=<epoch> restitue le contenu d une version SANS ecrire le fichier ; module historykit)
TOOL csv_parse delimiteur=<caractere optionnel>
(bloc = texte CSV ; analyse un CSV machine a etats : guillemets, guillemet double = echappement, retours ligne cites ; retourne les lignes et colonnes ; TOOL csv_serialize delimiteur=<caractere optionnel> avec un bloc JSON de lignes pour produire du CSV cite au besoin ; module csvkit)
TOOL quota_status categorie=<identifiant>
(etat du quota fenetre glissante d une categorie d appels (60 s et 3600 s) : autorisations restantes sans consommer ; TOOL quota_allow categorie=<identifiant> pour consommer une autorisation ; module quotakit)
TOOL bookmark_add chemin=<res://...> ligne=<numero> note=<texte>
(ajoute ou met a jour un signet annote sur un fichier et une ligne ; TOOL bookmark_list [chemin=<res://...>] liste les signets tries, filtrables par fichier ; TOOL bookmark_search mot=<texte> cherche dans les notes ; module bookmarkkit)
TOOL metrics_report
(metriques d activite de l IDE : compteurs par evenement, top 10, derniers evenements horodates ; module telemkit)
TOOL schema_check nom=<identifiant> [chemin=<res://...json>]
(valide un objet JSON contre un schema nomme enregistre : cles requises, types, cles inconnues refusees, version obsolete detectee ; avec un bloc = donnees JSON directes, sinon le fichier designe ; module schemakit)
TOOL fsm_status mission=<identifiant>
(etat de la machine a etats finis d une mission : etat courant, transitions autorisees, historique ; TOOL fsm_transition mission=<identifiant> etat=<idle|planification|code|test|valide|echec|arret> pour changer d etat, transitions non autorisees refusees ; module fsmkit)
TOOL fsm_simulate modele=<texte ou bloc> evenements=<evt1,evt2,...>
(simule un automate a etats finis decrit en texte (etats: / initial: / finaux: / lignes a --evt--> b) : chemin suivi, evenements refuses, etat final ; module automatakit)
TOOL build_presets
(liste les presets d export disponibles dans export_presets.cfg ; TOOL build_release preset=<nom> dest=<fichier> lance un build de production headless --export-release et verifie le fichier produit ; ATTENTION : bloquant, reserve aux verification de build ; module buildkit)
TOOL import_scan racine=<res://...> extensions=<.gd,.json>
(scanne les metadonnees d importation (mtime, taille) des ressources lourdes ; TOOL import_stale liste les ressources desynchronisees du disque ; TOOL import_preload chemin=<res://...> ou bloc JSON de chemins : prechargement asynchrone par l api native Godot 4, resultat par poll ; module importkit)
TOOL crash_snapshot
(capture l etat critique du projet et l ecrit en snapshot atomique ; inclut les anomalies enregistrees (gels du fil principal detectes) ; module crashkit)
TOOL env_report
(diagnostic complet d environnement : systeme, version du moteur, processeurs, memoire, espace disque libre, sonde d ecriture user://, fichiers critiques du projet ; verifications personnalisees incluses ; module debug, fusionne v6.39)
TOOL mod_pack dossier=<res://...> zip=<user://...> nom=<identifiant>
(empaquette un dossier en archive ZIP avec manifeste.json (tailles + empreintes sha256) puis verifie l archive produite ; exclusions : .godot, .git, *.bak, *.tmp, dossiers caches ; plafond 512 fichiers ; module packmod)
TOOL rollback_snapshot chemin=<res://...>
(enregistre un instantane du contenu AVANT modification ; passer le contenu courant en bloc ; TOOL rollback_restore chemin=<res://...> renvoie le contenu de l instantane le plus recent SANS ecrire, a restaurer apres 3 essais identiques en echec (pont ProofLoop) ; module rollbackkit)
TOOL shader_warm
(pre-compilation des shaders : scan des .gdshader sous res:// puis chargement anticipe asynchrone (api native Godot 4) ; rappeler le TOOL pour interroger l avancement (restants, charges, echecs) ; module shaderwarm)
TOOL account_register nom=<identifiant> motdepasse=<texte>
(enregistre un compte multi-utilisateurs du hub ENet (sel aleatoire + empreinte sha256 salee, jamais de mot de passe en clair sur disque) ; TOOL account_login nom=<identifiant> motdepasse=<texte> verifie un couple nom / mot de passe ; module accountkit)
TOOL notify_send titre=<texte> [priorite=info|avertissement|erreur] [categorie=<identifiant>] [detail=<texte>]
(emet une notification priorisee de l agent (file plafonnee a 128, detail tronque a 200, dedoublonnage de la non-lue identique consecutive) ; le detail peut aussi etre passe en bloc ; TOOL notify_list [categorie=<identifiant>] [priorite=info|avertissement|erreur] [lues=1] liste du plus recent au plus ancien (TOOL notify_read id=<entier> marque une notification lue) ; module notifykit)
TOOL keybind_set action=<identifiant> raccourci=<Ctrl+...>
(associe un raccourci clavier a une action de l IDE (normalisation Ctrl + Alt + Shift + Meta + touche, touches : lettres, chiffres, F1-F12, Enter, Space, Tab, Escape, Delete, Insert, Backspace, Home, End, PageUp, PageDown, fleches) ; CONFLIT REFUSE si le raccourci sert deja une autre action ; TOOL keybind_list liste tous les raccourcis tries par action ; module themekit)
TOOL binds_manage action=liste|definir action_cle=<identifiant> raccourci=<Ctrl+...>
(gere les raccourcis clavier persistants user://ia/keybinds.json : liste affiche les liaisons, definir associe action_cle=... a raccourci=... avec detection de conflit ; module keybindkit)
TOOL fmt_source chemin=<res://...> [ou bloc = source]
(formate une source GDScript AVANT ecriture : indentation 4 espaces -> 1 tabulation, fins de ligne nettoyees, lignes vides multiples reduites, fin de fichier normalisee ; les blocs de chaine triple ne sont jamais reformates ; sans chemin, la source est lue dans le bloc ; module fmtkit)
TOOL docgen_generate racine=<res://...> [sortie=<res://...>]
(genere une documentation markdown de reference des .gd du projet (class_name, extends, signaux, constantes, variables, methodes + commentaires ## attaches) ; sortie par defaut res://docs/api.md ; module docgenkit)
TOOL clip_push [bloc = texte]
(ajoute un bloc a l historique de presse-papiers partage editeur / agent (dedoublonnage consecutif, plafond 64, troncature 4000) ; TOOL clip_list [mot=<texte>] liste du plus recent au plus ancien ; module clipkit)
TOOL changelog_add version=<vX.YZ> titre=<texte> [bloc = detail]
(ajoute une entree au journal des livraisons du projet (version validee 1 a 32 car, titre tronque a 120, detail tronque a 500, plafond 256 entrees, persistance atomique user://ia/changelog.json) ; TOOL changelog_list [version=<vX.YZ>] liste du plus recent au plus ancien ; module journalkit, fusionne v6.39)
TOOL changelog_list [version=<vX.YZ>]
(liste les entrees du journal des livraisons, filtre optionnel par version exacte ; TOOL changelog_search existe via le motif de changelog_list cote module ; module journalkit, fusionne v6.39)
TOOL mermaid_export [bloc = graphe json ou bilan]
(exporte un graphe mermaid pur : soit un bilan de tests {total, passes, echecs} passe en bloc json, soit un graphe {noeuds, aretes} en bloc json ; noeuds rectangles, aucune accolade dans la sortie, plafonds 128 noeuds / 256 aretes ; module mermaidkit)
TOOL mermaid_gen titre=<texte> lignes=<A -> B ; B -> C> [type=flowchart|states] [ou bloc = lignes]
(genere un diagramme mermaid pur texte : flowchart TD par defaut, type=states pour un graphe d etats (state diagram-v2, etat final *), aretes dedoublonnees, identifiants echappes, plafond 200 aretes ; module diagramkit)
TOOL backoff_plan essais=<entier> [delai=<ms>] [plafond=<ms>]
(calcule un plan de replis exponentiels pur (aucun reseau) : delai initial 500 ms par defaut, facteur 2, plafond 30000 ms par defaut, plafond 32 essais ; module routerkit)
TOOL backup_now [dossier=res://] [nom=mandelkrafter]
(cree un snapshot horodate du dossier (exclusions .godot, .git, .bak, .tmp ; rotation 10 snapshots) ; TOOL backup_list nom=<nom> liste les snapshots du plus recent au plus ancien, TOOL backup_restore nom=<nom> stamp=<horodatage> dest=<chemin> restaure ; module backupkit)
TOOL dir_diff a=<chemin> b=<chemin>
(compare deux arborescences : ajouts, suppressions, fichiers modifies (par taille puis empreinte sha256 jusqu a 512 Ko) ; rapport lisible ; module dirkit)
TOOL journal_add texte=<texte> [tags=tag1,tag2]
(ajoute une entree horodatee au journal de bord (plafond 256 entrees, tags plies en minuscules, persistance atomique user://ia/journal.json) ; TOOL journal_list n=<entier> liste les dernieres entrees ; module journalkit)
TOOL stat_record cle=<nom> valeur=<nombre>
(enregistre une mesure (serie plafonnee a 512 valeurs, persistance user://ia/stats.json) ; TOOL stat_report [cle=<nom>] affiche min, max, moyenne, p50, p90, p95 et compteurs ; module statkit)
TOOL tpl_render nom=<gabarit> [vars=cle1=val1;cle2=val2]
(rend un gabarit a variables {{cle}} : variable manquante = refus integral, variable inutile signalee ; TOOL tpl_list liste les gabarits disponibles ; module templatekit)
TOOL grep_search motif=<regex> [dossier=<chemin>] [casse=0|1]
(recherche par expression reguliere dans les fichiers texte du projet (.gd, .md, .json, .cfg, .txt, .tscn, .tres) ; resultats chemin : ligne : texte, plafond 200, total exact ; module grepkit)
TOOL todo_scan [dossier=<chemin>] [marque=<TODO|FIXME|NOTE|HACK|XXX>]
(detection des marqueurs de travail en attente : commentaires des .gd, tout le .md ; items chemin : ligne : texte, plafond 500 ; module todokit)
TOOL loc_count [dossier=<chemin>]
(statistiques de lignes de code par extension : fichiers, code, commentaires, vides, total ; module loccountkit)
TOOL quick_find fragment=<texte> [dossier=<chemin>]
(ouverture rapide : index des chemins du projet puis recherche par fragment de nom, score et top 20 ; module quickopenkit)
TOOL alias_set nom=<nom> expansion=<commande>
(definit un alias de commande persistant (a-z, 0-9, _ ; un seul niveau d expansion) ; TOOL alias_list liste les alias ; module aliaskit)
TOOL alias_list
(liste les alias de commandes persistants (nom -> expansion) ; module aliaskit)
TOOL recent_list
(liste les fichiers recemment ouverts (plafond 50, plus recent en tete) ; module historykit, fusionne v6.39)
TOOL calc_eval expr=<expression>
(evalue une expression arithmetique sure (nombres, + - * / %, parentheses, moins unaire ; pas d eval) ; module calcit)
TOOL json_get fichier=<chemin> chemin=<a.b.0.c>
(lit une valeur pointee dans un fichier JSON (cles de dictionnaire et index de tableau, plafond 12 segments) ; module jsonpathkit)
TOOL b64_encode texte=<texte ou bloc>
(encode du texte en base64 (plafond 65536 caracteres) ; module cryptkit, fusionne v6.39)
TOOL b64_decode texte=<base64 ou bloc>
(decode du base64 en texte utf8 ; module cryptkit, fusionne v6.39)
TOOL time_report [tache=<nom>]
(temps passe par tache (sessions horodatees, plafond 256) ; module schedkit, fusionne v6.39)
TOOL color_contrast hex_a=<hex> hex_b=<hex>
(ratio de contraste WCAG entre deux couleurs hex et conseil de lisibilite ; module colorkit)
TOOL pass_gen graine=<int> [longueur=<int>] [majuscules=0|1] [chiffres=0|1] [symboles=0|1] [sans_ambigus=0|1]
(jeton deterministe par graine (longueur 8 a 128, alphabets au choix) ; module passkit)
TOOL unit_conv valeur=<float> de=<unite> vers=<unite> [domaine=octets|durees]
(conversion d unites : octets o-ko-mo-go-to, durees ms-s-min-h-j, longueurs mm-cm-m-km, masses mg-g-kg-t, temperatures c-f-k ; module unitconvkit)
TOOL word_count fichier=<chemin>
(comptage mots / lignes / caracteres / uniques et top des mots d un fichier texte (plafond 1 Mo) ; module wordcountkit)
TOOL slugify texte=<texte> [max_len=<int>] [sep=<car>]
(slug ascii minuscules sur pour noms de fichiers et identifiants, plafond 128 ; module slugkit)
TOOL radix_convert valeur=<nombre> [de=<2-36>] [vers=<2-36>]
(convertit un nombre entre bases 2 a 36 (chiffres a-z pour 10-36) ; TOOL radix_roman valeur=<1 a 3999> et TOOL radix_deroman valeur=<ROMAIN> pour les chiffres romains ; module radixkit)
TOOL rand_gen graine=<int> [mini=<int> maxi=<int> | choix=a,b,c | melange=1]
(valeur aleatoire DETERMINISTE par graine : entier dans bornes, choix dans liste ou melange ; module hexkit, qui genere aussi rand_tool)
TOOL hex_dump texte=<texte> [largeur=<int>]
(dump hexadecimal lisible avec offsets et colonne ascii, plafond 4096 octets ; module hexkit)
TOOL uuid_gen graine=<int> [lot=<int>]
(identifiant unique deterministe par graine, format 8-4-4-4-12, lots plafond 64 ; module hexkit, qui genere aussi uuid_tool)
TOOL table_render
(entetes=<a,b,c> puis bloc de lignes a valeurs separees par | ; rendu de tableau texte monospace ; module tablekit)
TOOL semver_cmp a=<version> b=<version>
(comparaison semver stricte (-1, 0, 1) ; TOOL semver_top liste=... pour la plus recente ; module semverkit)
TOOL md_render texte=<markdown>
(conversion markdown minimal vers texte brut (titres, gras, listes, code) ; module markdownkit)
TOOL path_norm chemin=<chemin> [base=res://dossier]
(normalisation de chemin : jointure, separateurs, extension, relatif ; module pathkit)
TOOL cron_next regle=<min heure jour mois jsemaine> [nb=<int>]
(prochaines occurrences d une regle de planification type crontab ; module cronkit)
TOOL num_format nombre=<nombre> [mode=milliers|pct|arrondi] [dec=<int>]
(formatage sur de nombres : separateurs de milliers, pourcentage, arrondi ; module numkit)
TOOL uniq_lines texte=<lignes> [casse=0|1] [compte=1] [tri=1]
(dedoublonnage de lignes, comptage d occurrences optionnel ; module uniqkit)
TOOL help_query requete=<mots> [ajout=1 cle=<cle>]
(aide vivante centralisee ; ajout=1 enregistre cle=<cle> avec le texte fourni ; monolithe helpdockit)
TOOL tooltip_set chemin=<chemin de noeud> fr=<texte> [en=<texte>]
(infobulle localisee fr / en sur un composant de l interface ; monolithe tooltipkit)
TOOL test_report sortie=<sortie du banc headless> [cle=<patch>]
(verdict JSON du banc de tests, historique des echecs, 3 essais max ; monolithe testreportkit)
TOOL enet_status
(etat du hub reseau ENet : actif, role serveur, nombre de pairs ; monolithe enethubkit)
TOOL chunk_wrap mode=decoupe|reassemble texte=<texte>|blocs=<json> [taille=<int>]
(decoupage base64 indexed avec empreinte SHA-256 ; monolithe chunkkit)
TOOL write_file path=res://chemin
==DEBUT==
contenu integral du fichier
==FIN==
pour modifier un fichier sans le reecrire (patch chirurgical, plusieurs segments possibles) :
TOOL apply_patch path=res://chemin
==DEBUT==
--ANCIEN--
bloc exact a remplacer, retours a la ligne compris
--NOUVEAU--
bloc de remplacement
--FINPATCH--
==FIN==
quand la tache est terminee et verifiee, reponds uniquement : [FIN].
attention : un [FIN] envoye sans avoir execute au moins un outil avec
succes sera refuse et la tache continuera."""
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/servers/agent/tool_protocol.gd" $ToolProtocol

# ---------------------------------------------------------------------------
# 2. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($ToolProtocol)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[PROTOCOLKIT] protocole agent v6.40 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[PROTOCOLKIT] branchements : ToolProtocol.PROTOCOL (agentcorekit), TOOLs documentes (md_render, path_norm, cron_next, num_format, uniq_lines)." -ForegroundColor Green
