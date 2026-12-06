# ============================================================================
#  v6.54 : dispatch des TOOLs distants branche sur AIAgentManager.
#  _execute_tool quand la methode existe (branchement defensif,
#  actif des que le socle livre le vrai manager).
#  v6.53 : reseau : signal refus_journalise branche sur la console
#  ([net] REFUS pair N : motif) et outil_resultat sur [net] outil ;
#  sous-commandes /net outils, /net outil <nom>, /net max <n>, /net debit
#  <n> ; usage /net mis a jour (3 affichages).
#  v6.52 : corrections : (1) mandelkrafter.gd : PackedStringArray.join()
#  n existe pas (join est une methode de String) : 6 sites parts.slice(n).join
#  remplaces par " ".join(parts.slice(n)) ; (2) commande /json : JsonPath.get
#  renomme get_valeur (signature du parent Object.get). RE-COPIER ce monolithe.
# ============================================================================


#  v6.48 : extension : UiToast (messages transitoires : expiration horodatee,
#  plafond 5, durees bornees, purge a la lecture) + 7 tests headless.
#  verification etendue a UiToast.
#  v6.47 : extension : UiPrefs (preferences d interface persistees dans
#  user://ia/ui_prefs.json) + 7 tests headless ; verification REELLE du
#  monolithe ajoutee (ascii, walrus, accolades) : le message final la
#  pretendait depuis v6.40 sans l executer.
#  v6.45 : correction : en-tete YAML commente (lignes 6-9 parses comme du code PowerShell). RE-COPIER ce monolithe.

#  v6.44 : 5 nouvelles commandes (/macro /share /logview /focus /onboard),
#  menus 113 a 117, cmd_by_idx etendu, placeholder etendu.

#  v6.43 : 5 nouvelles commandes (/auth /binds /plugins /updates /mbench),
#  menus 108 a 112, cmd_by_idx etendu, placeholder etendu.
# name: "build_mandelkraft_ui-v6-42"
# title: "build_mandelkraft_ui.ps1 (v6.42)"
# type: "code"
# language: "powershell"

#  v6.42 : 5 nouvelles commandes /sandbox /locks /ctx /ttsq /pointer,
#  menus 103 a 107, cmd_by_idx etendu, placeholder etendu, note v6.42.

#  v6.41 : 5 nouvelles commandes /helpdoc /tooltip /testrep /enet /chunk,
#  menus 98 a 102, cmd_by_idx etendu, placeholder etendu, note v6.41.

#  v6.41 : 5 nouvelles commandes (/helpdoc /tooltip /testrep /enet /chunk), menus 98-102.
# ============================================================================
#  build_mandelkraft_ui.ps1 - MONOLITHE INTERFACE IDE v6
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  v6 : tout le contenu v5 conserve (onglets agent, editeur, apercu, export,
#  flux du modele limite a 500 caracteres, commandes v5) + nouvelles briques :
#   - onglet mission : objectif, lancement/stop, tree des agents en temps reel
#   - onglet memoire : souvenirs durables, contexte permanent, edition directe
#   - editeur : comparateur de differences cote a cote (original vs actuel)
#   - commandes : /mission, /missionstop, /mem, /saga, /tests, /ws,
#     /symbols, /deps, /rename (plus /export /stop /model /turns /files /ollama)
#  v6.7 (tout le contenu v6.4 conserve, aucune regression) :
#   - barre de menus en haut de fenetre (MenuBar : Outils / Aide)
#   - barre d etat en bas : progression de la tache + estimation de duree
#     min / max / moyenne (PrefsKit.record_turn a chaque fin de tache)
#   - /prefs : panneau de preferences persistees (police, tours, perf, tts)
#   - /debug : fenetre de diagnostic (DebugKit : audit statique + memoire)
#   - /spell : correcteur orthographique (SpellCheck, dictionnaire francais
#     integre + personnel persistant)
#   - /patchvis : previsualisation coloree d un patch unifie standard
#     (PatchKit.preview + DiffView, aucune ecriture ; TOOL apply_unified
#     applique avec sauvegarde prealable et refus integral)
#   - /plan : plan de taches persistant (TaskBoard) partage avec l agent
#     via TOOLs plan_set / plan_list / plan_done
#   - /snip : bibliotheque de snippets reutilisables (SnipVault) partagee
#     avec l agent via TOOLs snip_add / snip_get / snip_list / snip_search
#   - _setup_prefs : application des preferences au demarrage
#   - /hist : historique persistant des commandes (CmdHistory) : fleches
#     haut/bas pour naviguer, Tab pour completer, /hist clear pour vider
#   - marqueur d obsolescence main.gd : /snip -> /hist (v6.7)
#  v6.8 (tout le contenu v6.7 conserve, aucune regression) :
#   - couche mandelkraft branchee (monolithe mandelkraft, tout optionnel,
#     retombee native sans lui) :
#     * /store : etat global (CoreStore, 11e autoload, signal
#       state_changed journalise dans la console) ;
#     * /undo et /redo : piles d annulation / retablissement globales
#       (UndoRedoMgr, command pattern, plafond 50) ;
#     * /watch : surveillance des .gd du projet (CodeWatcher, Timer 2 s,
#       debounce 500 ms, aucun thread OS ; /watch off pour arreter) ;
#     * /detach : console detachable dans une fenetre native (DockManager,
#       reparenting, retour a la place d origine a la fermeture) ;
#     * Tab etendu : completion par AutoCompleter (commandes internes +
#       historique + sources fournies), retombee sur l historique seule
#       sans le monolithe mandelkraft ;
#   - items de menu Outils id 12 a 15, placeholder enrichi
#   - marqueur d obsolescence main.gd : /hist -> /undo (v6.8)
#  v6.9 (tout le contenu v6.8 conserve, aucune regression) :
#   - /tour : visite guidee de l IDE (TourGuide : surbrillance du noeud
#     cible, bulle explicative, suivant / precedent / terminer)
#   - /memhyg : hygiene memoire (MemHygiene : purge des sauvegardes .bak
#     et .tmp de plus de 24 h, fenetre glissante d historique 8 tours,
#     ring buffer de logs, dereferencement des structures volumineuses,
#     rapport RAM / objets / noeuds ; contrainte 1 Go libre)
#   - /scaffold : generateur de gabarits (ScaffoldGen : node, ref, autoload,
#     scene .tscn ; validation des parametres, refus d ecrasement,
#     verification syntaxique avec annulation atomique)
#   - /validate : validateur de projet (ProjectValidator : conformite
#     project.godot, unicite et existence des autoloads, JSON valides,
#     references des scenes .tscn ; lecture seule)
#   - items de menu Outils id 16 a 19
#   - marqueur d obsolescence main.gd : /undo -> /tour (v6.9)
#  v6.10 (tout le contenu v6.9 conserve, aucune regression) :
#   - /net : reseau (NetPeer du monolithe netkit : /net server <jeton>,
#     /net join <jeton>, /net get res://chemin, /net off ; auth par jeton,
#     transfert par blocs, reception dans user://net_inbox/)
#   - /sem : recherche semantique locale (SemanticIndex du monolithe
#     semsearch : decoupage des .gd par fonction, score TF-IDF, index
#     incrementiel par mtime, plafonds RAM stricts)
#   - purge memoire silencieuse au demarrage (_setup_memhyg : .bak et
#     .tmp de plus de 24 h supprimes via MemHygiene si present)
#   - items de menu Outils id 20 et 21
#   - marqueur d obsolescence main.gd : /tour -> /net (v6.10)
#  v6.11 (tout le contenu v6.10 conserve, aucune regression) :
#   - /find : recherche floue des commandes de l IDE (FuzzyFinder du
#     monolithe fuzzykit : score de sous-sequence, bonus consecutif et
#     debut de mot, index des 29 commandes + registre dynamique)
#   - /session : session de l IDE (SessionManager du monolithe sessionkit :
#     /session save, /session load, /session list, /session restore <n> ;
#     sauvegarde automatique de l etat a la fermeture de la fenetre)
#   - items de menu Outils id 22 et 23
#   - marqueur d obsolescence main.gd : /net -> /find (v6.11)
#  v6.12 (tout le contenu v6.11 conserve, aucune regression) :
#   - /heavy : etat du pool de travaux lourds (HeavyRunner du monolithe
#     heavykit : instance partagee, delegation des calculs de differences
#     au pool de threads, resultats en fenetre, jamais de blocage du fil
#     principal)
#   - graphe vivant : /graph branche le ReasoningGraph sur le canal mission
#     du bus d evenements (listen_bus via has_method, retombee silencieuse)
#   - item de menu Outils id 24
#   - marqueur d obsolescence main.gd : /find -> /heavy (v6.12)
#  v6.13 (tout le contenu v6.12 conserve, aucune regression) :
#   - /vec : recherche vectorielle locale (VectorIndex du monolithe veckit :
#     hachage de signature 256 dimensions, similarite cosinus, index
#     persiste dans user://ia/vec_index.json, sans reseau ni modele)
#   - item de menu Outils id 25
#   - marqueur d obsolescence main.gd : /heavy -> /vec (v6.13)
#  v6.14 (tout le contenu v6.13 conserve, aucune regression) :
#   - onglets secondaires a chargement paresseux (apercu, export, mission,
#     memoire : contenu construit a la premiere activation seulement,
#     demarrage plus rapide, moins de noeuds en memoire des l ouverture)
#   - /boot : sequence de demarrage (BootstrapManager du monolithe bootkit :
#     etapes chronometrees, rapport, point de controle horodate), lancee
#     silencieusement au demarrage (_setup_bootkit) et sur demande
#   - item de menu Outils id 26
#   - marqueur d obsolescence main.gd : /vec -> /boot (v6.14)
#  v6.18 (tout le contenu v6.14 conserve, aucune regression) :
#   - /diffview ameliore : si le comparateur DiffView du monolithe diffview
#     (diff_view.gd, methode setup_texts) est present et qu un code est
#     affiche, ouverture d une fenetre coloree cote a cote (original vs
#     actuel, 900x600) au lieu du comparateur naif historique
#   - marqueur d obsolescence main.gd : /boot -> _open_diffview_fenetre
#     (v6.18)
#  v6.19 (tout le contenu v6.18 conserve, aucune regression) :
#   - /telem : instantane de telemetrie en fenetre (Telemetry du monolithe
#     telemkit, instance partagee : metriques fps et ram_mo relevees
#     automatiquement toutes les 60 images dans _process, _setup_telem
#     au demarrage) ;
#   - item de menu Outils id 27
#   - marqueur d obsolescence main.gd : _open_diffview_fenetre ->
#     _setup_telem (v6.19)
#  v6.20 (tout le contenu v6.19 conserve, aucune regression) :
#   - /assets : actifs des projets du workspace (AssetLinker du monolithe
#     assetkit : fenetre de liste avec empreintes, /assets <projet>) ;
#   - /proof : etat de la boucle de preuve (ProofLoop du monolithe rollbackkit,
#     instance partagee : essais, preuves, empreintes en alternative) ;
#   - /heart : battement de coeur reseau (NetHeartbeat du monolithe
#     healthkit (fusion v6.34), instance partagee : pairs surveilles, vivants, muets) ;
#   - items de menu Outils id 28 a 30
#   - marqueur d obsolescence main.gd : _setup_telem -> _setup_proof
#     (v6.20)
#  v6.21 (tout le contenu v6.20 conserve, aucune regression) :
#   - _setup_prompts au demarrage : bibliotheque de prompts versionnes
#     (PromptLibrary du monolithe promptkit, instance partagee) ;
#   - /prompts : roles versionnes de la bibliotheque de prompts ;
#   - /tools : catalogue des outils de l agent avec leurs arguments
#     (ToolRegistry du monolithe toolregistry, instance partagee) ;
#   - /vault : coffre chiffre AES 256 des donnees sensibles (CryptoKit du
#     monolithe cryptkit : noms des secrets, jamais les valeurs) ;
#   - items de menu Outils id 31 a 33
#   - marqueur d obsolescence main.gd : _setup_proof -> _setup_prompts
#     (v6.21)
#  v6.22 (tout le contenu v6.21 conserve, aucune regression) :
#   - _setup_bench au demarrage : banc de performances partage (BenchmarkSuite
#     du monolithe perf, instance partagee) ;
#   - _setup_theme au demarrage : theme applique depuis les preferences
#     persistantes (ThemeManager du monolithe themekit + cle theme de prefs) ;
#   - /bench : rapport du banc de performances (mesures min / moyenne / max) ;
#   - /theme <nom> : applique un theme a l interface (sombre, clair,
#     contraste ou personnalise) et le persiste dans les preferences ;
#   - /doc : extraction de la documentation des scripts (DocExtractor du
#     monolithe docgenkit : classes, methodes, signaux, commentaires) ;
#   - items de menu Outils id 34 a 36
#   - marqueur d obsolescence main.gd : _setup_prompts -> _setup_bench
#     (v6.22)
#  v6.23 (tout le contenu v6.22 conserve, aucune regression) :
#   - _setup_purge au demarrage : purge automatique des sauvegardes .bak de
#     plus de 24 h (BakPurger du monolithe memkit depuis v6.33, res:// et user://ia) ;
#   - /purge [age_h] : purge des .bak avec rapport (fichiers, octets) ;
#   - /iso <mission> <chemin> : verification du confinement strict du
#     sandbox de mission (WorkspaceGuard du monolithe multiagent (fusion v6.35)) ;
#   - /webhook : webhooks de sante des deploiements (HealthWebhooks du
#     monolithe notifykit (fusion v6.33) : liste, /webhook add, /webhook notify) ;
#   - /detach persiste desormais la disposition des fenetres (DockManager
#     v6.23 : save_layout / apply_layout) ;
#   - items de menu Outils id 37 a 39
#   - marqueur d obsolescence main.gd : _setup_bench -> _setup_purge
#     (v6.23)
#  v6.24 (tout le contenu v6.23 conserve, aucune regression) :
#   - _setup_lint au demarrage : instance du GdLinter prete pour l analyse
#     statique des scripts avant ecriture (monolithe lintkit) ;
#   - /lint [fichier] : analyse statique d un script (typage, indentation,
#     walrus, pieges connus) ou du dossier addons/mandelkrafter/ai ;
#   - /tokens <texte> : estimation du nombre de tokens et verification du
#     budget de contexte (TokenBudget du monolithe tokenkit) ;
#   - /vram : empreinte VRAM estimee des modeles du catalogue et modeles
#     retenus dans le budget de 1840 Mo (VramBudget du monolithe budgetkit) ;
#   - items de menu Outils id 40 a 44
#  v6.26 (tout le contenu v6.25 conserve, aucune regression) :
#   - /history : versions horodatees des fichiers (historykit) ;
#   - /csv : parse et serialize CSV machine a etats (csvkit) ;
#   - /quota : quotas d appels fenetre glissante (quotakit) ;
#   - /marks : signets annotes chemin + ligne + note (bookmarkkit) ;
#   - /metrics : metriques d activite de l IDE (telemkit, fusion v6.33) ;
#   - items de menu Outils id 45 a 49
#  v6.27 (tout le contenu v6.26 conserve, aucune regression) :
#   - /schema : validation de schemas JSON + versions obsoletes (schemakit) ;
#   - /fsm : machine a etats finis des missions (fsmkit) ;
#   - /build : builds de production headless --export-release (buildkit) ;
#   - /imports : cache des metadonnees d importation (importkit) ;
#   - /crash : garde d etat critique + detection de gel (crashkit) ;
#  v6.40 (tout le contenu v6.38 conserve, aucune regression) : 5 nouvelles
#     commandes /rand (aleatoire deterministe, randkit), /hex (dump hexadecimal,
#     hexkit), /uuid (identifiants, uuidkit), /table (tableaux texte, tablekit),
#     /semver (versions, semverkit) ; menus Outils 88 a 92, cmd_by_idx etendu,
#     placeholder etendu ; messages modules renommes apres fusions v6.40.
#  v6.38 (tout le contenu v6.37 conserve, aucune regression) : 5 nouvelles
#     commandes /color (contraste WCAG, colorkit), /pass (jeton deterministe,
#     passkit), /unit (conversions d unites, unitconvkit), /wc (comptage de
#     texte, wordcountkit), /slug (nommage sur, slugkit) ; menus Outils 83
#     a 87, cmd_by_idx etendu, placeholder etendu.
#  v6.37 (tout le contenu v6.36 conserve, aucune regression) : 5 nouvelles
#     commandes /recent, /calc, /json, /b64, /time (modules recentkit,
#     calcit, jsonpathkit, base64kit, timetrackkit) ; menus Outils 78 a 82,
#     cmd_by_idx etendu, placeholder etendu.
#  v6.36 (tout le contenu v6.35 conserve, aucune regression) : 5 nouvelles
#     commandes : /grep (recherche regex, grepkit), /todo (marqueurs TODO /
#     FIXME, todokit), /loc (statistiques de code, loccountkit), /quick
#     (ouverture rapide, quickopenkit), /alias (alias de commandes,
#     aliaskit) ; menus Outils 73 a 77, placeholder etendu, expansion des
#     alias appliquee dans la console avant l envoi.
#  v6.35 (tout le contenu v6.34 conserve, aucune regression) : 5 nouvelles
#     commandes : /backup (sauvegardes horodatees avec rotation, backupkit),
#     /dirdiff (comparaison de deux arborescences, dirkit), /journal (journal
#     de bord avec tags, journalkit), /stats (mesures et percentiles,
#     statkit), /tpl (gabarits a variables, templatekit) ; menus Outils
#     68 a 72, placeholder etendu.
#  v6.34 (tout le contenu v6.33 conserve, aucune regression) : fusions
#     accordees par Jules : heartkit -> healthkit, spellcheck -> i18nkit,
#     taskboard -> schedkit, benchmarkkit -> perf, dockit -> docgenkit,
#     snippets -> promptkit (messages de module absent renommes, commandes
#     et menus inchanges : /heart, /spell, /plan, /bench, /doc, /snip).
#  v6.33 (tout le contenu v6.32 conserve, aucune regression) : fusions
#     accordees par Jules : metricskit -> telemkit, purgekit -> memkit,
#     webhookkit -> notifykit, backoffkit -> routerkit, keybindkit ->
#     themekit (messages de module absent renommes, commandes et menus
#     inchanges) ; decoupage llmkit (connecteurs de modeles, chemins
#     inchanges). Aucune nouvelle commande.
#  v6.32 (tout le contenu v6.31 conserve, aucune regression) : fusions
#     accordees par Jules : memhyg -> memkit, vramkit -> budgetkit,
#     hashkit -> cryptkit, proofkit -> rollbackkit (modules et tests
#     inchanges, seuls les noms de monolithes changent) ; decoupage
#     testkit (banc de tests, chemins inchanges).
#   - items de menu Outils id 50 a 54, tick du CrashShield dans _process.
#  v6.31 (tout le contenu v6.30 conserve, aucune regression) : fusions
#     diff + diffview = diffkit, memory + searchmem = memkit, image +
#     assetkit = imagekit ; decoupages cmdkit, accountkit, i18nkit ;
#     nouveaux changelogkit, mermaidkit, backoffkit ; 3 commandes
#     nouvelles : /changelog (journal des livraisons), /mermaid (export
#     mermaid d un bilan), /backoff (plan de replis exponentiels) ;
#     menus 65 a 67.
#  v6.30 (tout le contenu v6.29 conserve, aucune regression) :
#   - /fmt : formattage GDScript avant ecriture (fmtkit) ;
#   - /docgen : documentation markdown de reference (docgenkit) ;
#   - /clip : historique de presse-papiers partage editeur / agent
#     (clipkit) ;
#   - fusions accordees : lintkit + astkit + parseguard -> analysekit,
#     tokenkit + contextkit -> budgetkit (messages de module absents mis a
#     jour, commandes /lint /ast /tokens inchangees) ;
#   - items de menu Outils id 62 a 64.
#  v6.29 (tout le contenu v6.28 conserve, aucune regression) :
#   - /notif : notifications priorisees de l agent (notifykit) ;
#   - /keys : raccourcis clavier reassignables avec refus de conflit
#     (themekit, fusion v6.33) ;
#   - items de menu Outils id 60 et 61.
#  v6.28 (tout le contenu v6.27 conserve, aucune regression) :
#   - /env : diagnostic d environnement machine + projet (envcheck) ;
#   - /pack : empaquetage ZIP d un dossier avec manifeste (packmod) ;
#   - /rollback : instantanes et retour arriere apres 3 echecs (rollbackkit) ;
#   - /shaders : pre-compilation des shaders au demarrage (shaderwarm) ;
#   - /accounts : comptes multi-utilisateurs du hub ENet (netkit) ;
#   - items de menu Outils id 55 a 59.
#  v6.25 (tout le contenu v6.24 conserve, aucune regression) :
#   - /models : catalogue des modeles Gemini (SagaClient.list_models) ;
#     nommage : societe et modeles = Gemini, Saga = connecteur du projet ;
#   - /ast <fichier> : analyse structurelle GDScript avant ecriture
#     (arbre d indentations, mots-cles identifiants, typage, membres
#     dupliques ; monolithe astkit) ;
#   - marqueur d obsolescence main.gd : _setup_purge -> _setup_lint
#     (v6.24)
#  v6.24 RESTRUCTURATION EN ADDON (tout le contenu v6.23 conserve, aucune
#  regression fonctionnelle) :
#   - l interface complete (ancien main.gd) devient
#     addons/mandelkrafter/mandelkrafter.gd, avec sa scene
#     addons/mandelkrafter/mandelkrafter.tscn et son mandelkrafter.uid ;
#   - les nouveaux main.gd / main.tscn / main.uid sont un chargeur
#     minimal qui instancie l addon (rien d autre) ;
#   - tous les modules du projet migrent de addons/mandelkrafter/ai/... vers
#     addons/mandelkrafter/ai/... (migration appliquee a tous les
#     monolithes du kit v6.24) ;
#   - _lazy_swap differe l echange des onglets par call_deferred (piege
#     rencontre : remove_child/add_child pendant tab_changed levaient
#     "Parent node is busy" et crashaient le moteur) ;
#   - marqueur d obsolescence : mandelkrafter.gd remplace si la methode
#     _setup_lint (v6.24) est absente.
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

Write-Host "[UI] Generation de l interface principale v6.40 (addon mandelkrafter + chargeur main, docs)..." -ForegroundColor Cyan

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

# ---------------------------------------------------------------------------
# 1. mandelkrafter.gd v6.24 : interface complete construite en code,
#    typage strict (livree dans l addon addons/mandelkrafter)
# ---------------------------------------------------------------------------
$MainGd = @'
extends Control
## Mandelkraft IDE v6 : interface agentique complete, construite entierement
## en code (aucune dependance a des chemins de noeuds dans la scene).
## onglets : agent (console + flux), editeur (+ differences), apercu (shader),
## export (4 presets + projet zip), mission (multi-agents), memoire durable.
## typage strict, ascii sans accents.

const ACCENT: Color = Color(1.0, 0.55, 0.15)
const SOFT: Color = Color(1.0, 1.0, 1.0, 0.62)
const BG: Color = Color(0.07, 0.08, 0.11)
const STREAM_MAX_CHARS: int = 500
const SCAN_DEPTH: int = 8

var tabs: TabContainer
var status_lbl: Label
var turn_lbl: Label
var model_opt: OptionButton
var prompt_edit: LineEdit
var agent_out: RichTextLabel
var models: PackedStringArray = PackedStringArray()
var stream_len: int = 0

var prefs: Object = null
var progress_bar: ProgressBar
var eta_lbl: Label
var _task_start_msec: int = 0

var file_list: ItemList
var code_edit: CodeEdit
var code_path: String = ""
var code_status: Label
var _files: PackedStringArray = PackedStringArray()
var _original_text: String = ""
var diff_box: HSplitContainer
var diff_left: TextEdit
var diff_right: TextEdit

var shader_edit: TextEdit
var preview_rect: ColorRect
var shader_status: Label

var export_out: RichTextLabel

var mission_objective: LineEdit
var mission_tree: Tree
var mission_out: RichTextLabel

# v6.14 : onglets secondaires a chargement paresseux (le contenu n est
# construit qu a la premiere activation de l onglet) + BootstrapManager.
const LAZY_TABS: Dictionary = {"apercu": "_build_preview_tab", "export": "_build_export_tab", "mission": "_build_mission_tab", "memoire": "_build_memory_tab"}
var lazy_built: Dictionary = {}
var boot: RefCounted = null

var mem_list: ItemList
var mem_key_edit: LineEdit
var mem_edit: TextEdit
var ctx_edit: TextEdit
var perf: Node = null
var cmd_hist: Object = null
var hist_nav: bool = false
var hist_draft: String = ""
var undo_mgr: Object = null
var auto_comp: Object = null
var code_watch: Object = null
var watch_timer: Timer = null
var watch_active: bool = false
var watch_snap: Dictionary = {}
var dock_mgr: Object = null
var net_peer: Node = null
var tele: RefCounted = null
var _tele_frames: int = 0
var crash_shield: RefCounted = null
var proof: RefCounted = null
var heart: RefCounted = null
var prompts: RefCounted = null
var bench: RefCounted = null
var purger: RefCounted = null
var linter: RefCounted = null
var budget_ctx: RefCounted = null

func _ready() -> void:
	_build_ui()
	_connect_autoloads()
	_scan()
	_refresh_memories()
	_setup_perf()
	_setup_prefs()
	_setup_history()
	_setup_mandelkraft()
	_setup_memhyg()
	_setup_bootkit()
	_setup_telem()
	_setup_crash()
	_setup_proof()
	_setup_heart()
	_setup_prompts()
	_setup_bench()
	_setup_theme()
	_setup_purge()
	_setup_lint()
	print("[Mandelkraft] IDE v6.24 initialise (missions multi-agents, cloud, memoire, tests, menus, snippets, historique, etat global, visite guidee, hygiene memoire, gabarits, validation, reseau, recherche semantique, recherche de commandes, session, travaux lourds, index vectoriel, demarrage sequence, onglets paresseux, diff coloree, telemetrie, actifs de workspace, boucle de preuve, battement de coeur, prompts versionnes, registre des outils, coffre chiffre, banc de performances, themes, theme au demarrage, purge des sauvegardes, isolation des missions, analyse statique, budget de contexte, budget VRAM).")

func _process(delta: float) -> void:
	## releve telemetrique automatique : fps et ram disponible toutes les
	## 60 images (ecriture O(1) dans le tampon circulaire partage) ;
	## v6.27 : tick du CrashShield a CHAQUE image (detection de gel du fil
	## principal, snapshot automatique de l etat critique en cas de gel).
	if crash_shield != null:
		var t_crash: Dictionary = crash_shield.call("tick", delta)
		if bool(t_crash.get("gel", false)):
			_log("[crash] gel du fil principal detecte (" + str(delta) + " s), etat critique capture.")
	if tele == null:
		return
	_tele_frames += 1
	if _tele_frames % 60 != 0:
		return
	var ram_info: Dictionary = OS.get_memory_info()
	var ram_dispo: int = int(ram_info.get("available", 0))
	if ram_dispo <= 0:
		ram_dispo = int(ram_info.get("free", 0))
	tele.call("record", "fps", float(Engine.get_frames_per_second()))
	tele.call("record", "ram_mo", float(ram_dispo) / 1048576.0)

func _setup_telem() -> void:
	## telemetrie partagee (monolithe telemkit) : instance unique shared(),
	## metriques fps et ram_mo declarees a la creation du module.
	var tm_path: String = "res://addons/mandelkrafter/ai/core/telemetry.gd"
	if not ResourceLoader.exists(tm_path):
		return
	tele = load(tm_path).call("shared")

func _setup_crash() -> void:
	## garde d etat critique (monolithe crashkit v6.27) : detection de gel
	## du fil principal, fournisseurs d etat critique, snapshot atomique.
	var cs_path: String = "res://addons/mandelkrafter/ai/core/crash_shield.gd"
	if not ResourceLoader.exists(cs_path):
		return
	crash_shield = load(cs_path).new()
	crash_shield.call("set_provider", "ide", Callable(self, "_etat_critique_ide"))

func _etat_critique_ide() -> Dictionary:
	## fournisseur d etat critique de l interface (serialisable en JSON).
	return {"fps": Engine.get_frames_per_second(), "tours_affiches": turn_lbl.text}

func _setup_proof() -> void:
	## boucle de preuve partagee (monolithe rollbackkit) : historique des essais
	## du banc, detection des boucles d auto-correction.
	var pl_path: String = "res://addons/mandelkrafter/ai/core/proof_loop.gd"
	if not ResourceLoader.exists(pl_path):
		return
	proof = load(pl_path).call("shared")

func _setup_heart() -> void:
	## battement de coeur partage (monolithe healthkit) : surveillance des
	## pairs du reseau, detection de rupture par delai.
	var nh_path: String = "res://addons/mandelkrafter/ai/net/net_heartbeat.gd"
	if not ResourceLoader.exists(nh_path):
		return
	heart = load(nh_path).call("shared")

func _setup_prompts() -> void:
	## bibliotheque de prompts versionnee (monolithe promptkit) : consignes
	## systeme des roles d agents, versionnage automatique.
	var pk_path: String = "res://addons/mandelkrafter/ai/core/prompt_library.gd"
	if not ResourceLoader.exists(pk_path):
		return
	prompts = load(pk_path).call("shared")

func _setup_bench() -> void:
	## banc de performances partage (monolithe perf) : mesures
	## min / moyenne / max, refus automatique pendant une activite lourde.
	var bs_path: String = "res://addons/mandelkrafter/ai/core/benchmark_suite.gd"
	if not ResourceLoader.exists(bs_path):
		return
	bench = load(bs_path).call("shared")

func _setup_theme() -> void:
	## theme de l interface applique au demarrage (monolithe themekit +
	## preferences persistantes : cle theme, valeurs bornees par prefs).
	var tm_path: String = "res://addons/mandelkrafter/ai/ui/theme_manager.gd"
	if not ResourceLoader.exists(tm_path):
		return
	var tm: RefCounted = load(tm_path).call("shared")
	tm.call("load_customs")
	var pk_path: String = "res://addons/mandelkrafter/ai/core/prefs_kit.gd"
	if not ResourceLoader.exists(pk_path):
		return
	var prefs_kit: RefCounted = load(pk_path).new()
	var prefs: Dictionary = prefs_kit.call("load_prefs")
	var nom_theme: String = str(prefs.get("theme", "sombre"))
	var r_th: Dictionary = tm.call("apply", self, nom_theme)
	if bool(r_th.get("ok", false)):
		_log("[theme] theme " + nom_theme + " applique au demarrage.")

func _setup_purge() -> void:
	## v6.23 : purge automatique des sauvegardes .bak de plus de 24 h au
	## demarrage (monolithe memkit, fusion v6.33) : projet et dossier de configuration.
	var bp_path: String = "res://addons/mandelkrafter/ai/tools/bak_purger.gd"
	if not ResourceLoader.exists(bp_path):
		return
	purger = load(bp_path).new()
	var r_res: Dictionary = purger.call("purge_older_than", "res://", 86400, false)
	if bool(r_res.get("ok", false)):
		var n_res: int = (r_res.get("purges", []) as Array).size()
		if n_res > 0:
			_log("[purge] " + str(n_res) + " sauvegarde(s) purgee(s) dans le projet.")
	var r_user: Dictionary = purger.call("purge_older_than", "user://ia", 86400, false)
	if bool(r_user.get("ok", false)):
		var n_user: int = (r_user.get("purges", []) as Array).size()
		if n_user > 0:
			_log("[purge] " + str(n_user) + " sauvegarde(s) purgee(s) dans user://ia.")

func _setup_lint() -> void:
	## v6.24 : instance de l analyse statique prete au demarrage (monolithe
	## lintkit) et budget de contexte partage (monolithe tokenkit).
	var gl_path: String = "res://addons/mandelkrafter/ai/tools/gd_linter.gd"
	if ResourceLoader.exists(gl_path):
		linter = load(gl_path).new()
	var tk_path: String = "res://addons/mandelkrafter/ai/core/token_budget.gd"
	if ResourceLoader.exists(tk_path):
		budget_ctx = load(tk_path).new()

# =====================================================================
# construction de l interface
# =====================================================================

func _build_ui() -> void:
	var bg: ColorRect = ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root: VBoxContainer = VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	# barre de menus (v6.5)
	var mb: MenuBar = MenuBar.new()
	root.add_child(mb)
	var m_outils: PopupMenu = PopupMenu.new()
	m_outils.name = "Outils"
	mb.add_child(m_outils)
	m_outils.add_item("banc de tests (/tests)", 1)
	m_outils.add_item("graphe de raisonnement (/graph)", 2)
	m_outils.add_item("mode de ressources (/perf)", 3)
	m_outils.add_item("image procedurale (/img)", 4)
	m_outils.add_item("diagnostic (/debug)", 5)
	m_outils.add_item("orthographe (/spell)", 6)
	m_outils.add_item("preferences (/prefs)", 7)
	m_outils.add_item("patch unifie (/patchvis)", 8)
	m_outils.add_item("plan de taches (/plan)", 9)
	m_outils.add_item("snippets (/snip)", 10)
	m_outils.add_item("historique (/hist)", 11)
	m_outils.add_item("etat global (/store)", 12)
	m_outils.add_item("annuler (/undo)", 13)
	m_outils.add_item("retablir (/redo)", 14)
	m_outils.add_item("surveillance des scripts (/watch)", 15)
	m_outils.add_item("visite guidee (/tour)", 16)
	m_outils.add_item("hygiene memoire (/memhyg)", 17)
	m_outils.add_item("gabarits (/scaffold)", 18)
	m_outils.add_item("validation du projet (/validate)", 19)
	m_outils.add_item("reseau (/net)", 20)
	m_outils.add_item("recherche semantique (/sem)", 21)
	m_outils.add_item("recherche de commandes (/find)", 22)
	m_outils.add_item("session (/session)", 23)
	m_outils.add_item("travaux lourds (/heavy)", 24)
	m_outils.add_item("index vectoriel (/vec)", 25)
	m_outils.add_item("demarrage (/boot)", 26)
	m_outils.add_item("telemetrie (/telem)", 27)
	m_outils.add_item("actifs du workspace (/assets)", 28)
	m_outils.add_item("boucle de preuve (/proof)", 29)
	m_outils.add_item("battement de coeur (/heart)", 30)
	m_outils.add_item("prompts versionnes (/prompts)", 31)
	m_outils.add_item("registre des outils (/tools)", 32)
	m_outils.add_item("coffre chiffre (/vault)", 33)
	m_outils.add_item("banc de performances (/bench)", 34)
	m_outils.add_item("theme de l interface (/theme)", 35)
	m_outils.add_item("documentation des scripts (/doc)", 36)
	m_outils.add_item("purge des sauvegardes (/purge)", 37)
	m_outils.add_item("isolation des missions (/iso)", 38)
	m_outils.add_item("webhooks de sante (/webhook)", 39)
	m_outils.add_item("analyse statique (/lint)", 40)
	m_outils.add_item("budget de contexte (/tokens)", 41)
	m_outils.add_item("budget VRAM (/vram)", 42)
	m_outils.add_item("modeles Gemini (/models)", 43)
	m_outils.add_item("structure gdscript (/ast)", 44)
	m_outils.add_item("versions de fichiers (/history)", 45)
	m_outils.add_item("tableurs csv (/csv)", 46)
	m_outils.add_item("quotas d appels (/quota)", 47)
	m_outils.add_item("signets annotes (/marks)", 48)
	m_outils.add_item("metriques d activite (/metrics)", 49)
	m_outils.add_item("schemas json (/schema)", 50)
	m_outils.add_item("etats de mission (/fsm)", 51)
	m_outils.add_item("build de production (/build)", 52)
	m_outils.add_item("cache d importation (/imports)", 53)
	m_outils.add_item("etat critique (/crash)", 54)
	m_outils.add_item("environnement (/env)", 55)
	m_outils.add_item("paquet de mod (/pack)", 56)
	m_outils.add_item("rollback (/rollback)", 57)
	m_outils.add_item("shaders (/shaders)", 58)
	m_outils.add_item("comptes reseau (/accounts)", 59)
	m_outils.add_item("notifications (/notif)", 60)
	m_outils.add_item("raccourcis clavier (/keys)", 61)
	m_outils.add_item("journal des livraisons (/changelog)", 65)
	m_outils.add_item("export mermaid (/mermaid)", 66)
	m_outils.add_item("replis reseau (/backoff)", 67)
	m_outils.add_item("sauvegardes (/backup)", 68)
	m_outils.add_item("comparaison dossiers (/dirdiff)", 69)
	m_outils.add_item("journal de bord (/journal)", 70)
	m_outils.add_item("statistiques (/stats)", 71)
	m_outils.add_item("gabarits (/tpl)", 72)
	m_outils.add_item("recherche regex (/grep)", 73)
	m_outils.add_item("marqueurs de travail (/todo)", 74)
	m_outils.add_item("statistiques de code (/loc)", 75)
	m_outils.add_item("ouverture rapide (/quick)", 76)
	m_outils.add_item("alias de commandes (/alias)", 77)
	m_outils.add_item("fichiers recents (/recent)", 78)
	m_outils.add_item("calculatrice (/calc)", 79)
	m_outils.add_item("lecture json (/json)", 80)
	m_outils.add_item("base64 (/b64)", 81)
	m_outils.add_item("temps passe (/time)", 82)
	m_outils.add_item("contraste couleurs (/color)", 83)
	m_outils.add_item("jeton securise (/pass)", 84)
	m_outils.add_item("conversions unites (/unit)", 85)
	m_outils.add_item("comptage texte (/wc)", 86)
	m_outils.add_item("slug nommage (/slug)", 87)
	m_outils.add_item("aleatoire (/rand)", 88)
	m_outils.add_item("dump hexadecimal (/hex)", 89)
	m_outils.add_item("identifiants (/uuid)", 90)
	m_outils.add_item("tableaux texte (/table)", 91)
	m_outils.add_item("versions semver (/semver)", 92)
	m_outils.add_item("aide vivante (/helpdoc)", 98)
	m_outils.add_item("infobulles (/tooltip)", 99)
	m_outils.add_item("verdict banc (/testrep)", 100)
	m_outils.add_item("hub ENet (/enet)", 101)
	m_outils.add_item("blocs base64 (/chunk)", 102)
	m_outils.add_item("sandbox chemins (/sandbox)", 103)
	m_outils.add_item("verrous (/locks)", 104)
	m_outils.add_item("contexte (/ctx)", 105)
	m_outils.add_item("file vocale (/ttsq)", 106)
	m_outils.add_item("pointeur tour (/pointer)", 107)
	m_outils.add_item("authentification (/auth)", 108)
	m_outils.add_item("raccourcis (/binds)", 109)
	m_outils.add_item("plugins (/plugins)", 110)
	m_outils.add_item("mises a jour (/updates)", 111)
	m_outils.add_item("banc modeles (/mbench)", 112)
	m_outils.add_item("macros (/macro)", 113)
	m_outils.add_item("paquets (/share)", 114)
	m_outils.add_item("journal (/logview)", 115)
	m_outils.add_item("concentration (/focus)", 116)
	m_outils.add_item("premier demarrage (/onboard)", 117)
	m_outils.index_pressed.connect(_on_menu_outils)
	var m_aide: PopupMenu = PopupMenu.new()
	m_aide.name = "Aide"
	mb.add_child(m_aide)
	m_aide.add_item("documentation de l agent (ai_context.md)", 1)
	m_aide.add_item("README du projet", 2)
	m_aide.index_pressed.connect(_on_menu_aide)
	# entete
	var row: HBoxContainer = HBoxContainer.new()
	root.add_child(row)
	var title: Label = Label.new()
	title.text = "MANDELKRAFT IDE v6 - MISSION CONTROL"
	title.add_theme_color_override("font_color", ACCENT)
	row.add_child(title)
	status_lbl = Label.new()
	status_lbl.text = "initialisation..."
	status_lbl.add_theme_color_override("font_color", SOFT)
	status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(status_lbl)
	turn_lbl = Label.new()
	turn_lbl.text = "agent : 0 tour"
	turn_lbl.add_theme_color_override("font_color", SOFT)
	row.add_child(turn_lbl)
	# barre de commande
	var row2: HBoxContainer = HBoxContainer.new()
	root.add_child(row2)
	model_opt = OptionButton.new()
	model_opt.tooltip_text = "modele actif (les noms gemini-... partent en cloud)"
	model_opt.item_selected.connect(func(idx): _apply_model(str(models[idx])))
	row2.add_child(model_opt)
	prompt_edit = LineEdit.new()
	prompt_edit.placeholder_text = "objectif de tache, ou /mission, /tests, /ws, /symbols, /deps, /rename, /saga, /export, /model, /turns, /files, /ollama, /graph, /perf, /img, /diffview, /debug, /spell, /prefs, /patchvis, /plan, /snip, /hist, /store, /undo, /redo, /watch, /detach, /tour, /memhyg, /scaffold, /validate, /net, /sem, /find, /session, /heavy, /vec, /boot, /telem, /assets, /proof, /heart, /prompts, /tools, /vault, /bench, /theme, /doc, /purge, /iso, /webhook, /lint, /tokens, /vram, /models, /ast, /history, /csv, /quota, /marks, /metrics, /schema, /fsm, /build, /imports, /crash, /env, /pack, /rollback, /shaders, /accounts, /notif, /keys, /fmt, /docgen, /clip, /changelog, /mermaid, /backoff, /backup, /dirdiff, /journal, /stats, /tpl, /grep, /todo, /loc, /quick, /alias, /recent, /calc, /json, /b64, /time, /color, /pass, /unit, /wc, /slug, /rand, /hex, /uuid, /table, /semver, /md, /path, /cron, /num, /uniq, /helpdoc, /tooltip, /testrep, /enet, /chunk, /sandbox, /locks, /ctx, /ttsq, /pointer, /auth, /binds, /plugins, /updates, /mbench, /macro, /share, /logview, /focus, /onboard, /stop"
	prompt_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prompt_edit.text_submitted.connect(func(_t): _send())
	row2.add_child(prompt_edit)
	var send_btn: Button = Button.new()
	send_btn.text = "executer"
	send_btn.pressed.connect(_send)
	row2.add_child(send_btn)
	# onglets
	tabs = TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)
	_build_agent_tab()
	_build_editor_tab()
	_lazy_add("apercu")
	_lazy_add("export")
	_lazy_add("mission")
	_lazy_add("memoire")
	tabs.tab_changed.connect(_on_tab_changed)
	# barre d etat (v6.5) : progression + estimation de duree
	var status_row: HBoxContainer = HBoxContainer.new()
	root.add_child(status_row)
	progress_bar = ProgressBar.new()
	progress_bar.show_percentage = false
	progress_bar.custom_minimum_size = Vector2(220, 14)
	progress_bar.min_value = 0.0
	progress_bar.max_value = 1.0
	progress_bar.value = 0.0
	status_row.add_child(progress_bar)
	eta_lbl = Label.new()
	eta_lbl.text = "duree : aucune estimation"
	eta_lbl.add_theme_color_override("font_color", SOFT)
	eta_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_row.add_child(eta_lbl)

func _lazy_add(nom: String) -> void:
	## onglet secondaire : un receveur vide est cree immediatement, le
	## contenu reel n est construit qu a la premiere activation (demarrage
	## plus rapide, moins de noeuds en memoire des l ouverture).
	var ph: VBoxContainer = VBoxContainer.new()
	ph.name = nom
	tabs.add_child(ph)

func _on_tab_changed(idx: int) -> void:
	_ensure_tab(tabs.get_tab_title(idx))

func _ensure_tab(nom: String) -> void:
	## construit le contenu d un onglet paresseux a sa premiere utilisation.
	if not LAZY_TABS.has(nom):
		return
	if bool(lazy_built.get(nom, false)):
		return
	lazy_built[nom] = true
	var methode: String = str(LAZY_TABS[nom])
	if has_method(methode):
		call(methode)

func _lazy_swap(nom: String, node: Control) -> void:
	## v6.24 : echange DIFFERE - pendant tab_changed le parent est occupe,
	## remove_child/add_child immediats echouaient ("Parent node is busy
	## adding/removing children") et pouvaient crasher le moteur ; le
	## report par call_deferred execute l echange hors du signal.
	call_deferred("_lazy_swap_differe", nom, node)

func _lazy_swap_differe(nom: String, node: Control) -> void:
	## remplace le receveur vide par le contenu reel, a la meme place.
	var ph: Node = tabs.get_node_or_null(nom)
	if ph == null:
		tabs.add_child(node)
		return
	var pos: int = ph.get_index()
	tabs.remove_child(ph)
	ph.free()
	tabs.add_child(node)
	tabs.move_child(node, pos)

func _build_agent_tab() -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "agent"
	tabs.add_child(box)
	agent_out = RichTextLabel.new()
	agent_out.scroll_following = true
	agent_out.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(agent_out)
	agent_out.append_text("[systeme] mandelkraft v6 pret. l agent planifie, execute, puis se verifie avec le banc de tests.\n")
	agent_out.append_text("[systeme] le flux du modele est affiche en direct (limite a " + str(STREAM_MAX_CHARS) + " caracteres par tour).\n")

func _build_editor_tab() -> void:
	var split: HSplitContainer = HSplitContainer.new()
	split.name = "editeur"
	tabs.add_child(split)
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(260, 0)
	split.add_child(left)
	var flabel: Label = Label.new()
	flabel.text = "fichiers du projet (res://)"
	flabel.add_theme_color_override("font_color", SOFT)
	left.add_child(flabel)
	file_list = ItemList.new()
	file_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	file_list.item_selected.connect(_on_file_picked)
	left.add_child(file_list)
	var frow: HBoxContainer = HBoxContainer.new()
	left.add_child(frow)
	var scan_btn: Button = Button.new()
	scan_btn.text = "actualiser"
	scan_btn.pressed.connect(_scan)
	frow.add_child(scan_btn)
	var verify_btn: Button = Button.new()
	verify_btn.text = "verifier"
	verify_btn.tooltip_text = "validation headless du fichier ouvert"
	verify_btn.pressed.connect(_on_verify_pressed)
	frow.add_child(verify_btn)
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(right)
	code_status = Label.new()
	code_status.text = "aucun fichier ouvert"
	code_status.add_theme_color_override("font_color", SOFT)
	right.add_child(code_status)
	code_edit = CodeEdit.new()
	code_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	code_edit.syntax_highlighter = _make_highlighter()
	right.add_child(code_edit)
	var erow: HBoxContainer = HBoxContainer.new()
	right.add_child(erow)
	var save_btn: Button = Button.new()
	save_btn.text = "enregistrer"
	save_btn.pressed.connect(_on_save_pressed)
	erow.add_child(save_btn)
	var diff_btn: Button = Button.new()
	diff_btn.text = "differences"
	diff_btn.tooltip_text = "compare le fichier ouvert (original) avec le contenu actuel de l editeur"
	diff_btn.pressed.connect(_on_toggle_diff)
	erow.add_child(diff_btn)
	diff_box = HSplitContainer.new()
	diff_box.visible = false
	diff_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(diff_box)
	diff_left = TextEdit.new()
	diff_left.editable = false
	diff_left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_box.add_child(diff_left)
	diff_right = TextEdit.new()
	diff_right.editable = false
	diff_right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	diff_box.add_child(diff_right)

func _build_preview_tab() -> void:
	var split: HSplitContainer = HSplitContainer.new()
	split.name = "apercu"
	_lazy_swap("apercu", split)
	var left: VBoxContainer = VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(left)
	var slabel: Label = Label.new()
	slabel.text = "shader (canvas_item) en direct"
	slabel.add_theme_color_override("font_color", SOFT)
	left.add_child(slabel)
	shader_edit = TextEdit.new()
	shader_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shader_edit.text = "shader_type canvas_item;\n\nvoid fragment() {\n\tCOLOR = vec4(UV.x, UV.y, 0.5, 1.0);\n}"
	left.add_child(shader_edit)
	var apply_btn: Button = Button.new()
	apply_btn.text = "appliquer le shader"
	apply_btn.pressed.connect(_on_shader_apply)
	left.add_child(apply_btn)
	shader_status = Label.new()
	shader_status.text = "aucun rendu"
	shader_status.add_theme_color_override("font_color", SOFT)
	left.add_child(shader_status)
	preview_rect = ColorRect.new()
	preview_rect.color = Color(0.05, 0.05, 0.08)
	preview_rect.custom_minimum_size = Vector2(400, 0)
	preview_rect.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(preview_rect)

func _build_export_tab() -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "export"
	_lazy_swap("export", box)
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	var presets: Array = [
		{"slug": "windows", "label": "windows (.exe)"},
		{"slug": "linux", "label": "linux (.x86_64)"},
		{"slug": "web", "label": "web (index.html)"},
		{"slug": "macos", "label": "macos (.zip)"},
		{"slug": "project", "label": "projet source (.zip)"}
	]
	for p in presets:
		var pd: Dictionary = p
		var b: Button = Button.new()
		b.text = str(pd["label"])
		b.pressed.connect(_on_export_pressed.bind(str(pd["slug"])))
		row.add_child(b)
	var hint: Label = Label.new()
	hint.text = "le preset projet source empaquette l integralite du projet en zip independant ouvrable dans godot."
	hint.add_theme_color_override("font_color", SOFT)
	box.add_child(hint)
	export_out = RichTextLabel.new()
	export_out.scroll_following = true
	export_out.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(export_out)

func _build_mission_tab() -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.name = "mission"
	_lazy_swap("mission", box)
	var row: HBoxContainer = HBoxContainer.new()
	box.add_child(row)
	mission_objective = LineEdit.new()
	mission_objective.placeholder_text = "objectif de la mission multi-agents : l architecte decoupe, les codeurs travaillent en parallele, le testeur valide"
	mission_objective.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mission_objective.text_submitted.connect(func(_t): _on_mission_pressed())
	row.add_child(mission_objective)
	var launch_btn: Button = Button.new()
	launch_btn.text = "lancer la mission"
	launch_btn.pressed.connect(_on_mission_pressed)
	row.add_child(launch_btn)
	var mstop_btn: Button = Button.new()
	mstop_btn.text = "stop"
	mstop_btn.pressed.connect(_on_mission_stop)
	row.add_child(mstop_btn)
	mission_tree = Tree.new()
	mission_tree.custom_minimum_size = Vector2(0, 170)
	mission_tree.hide_root = true
	mission_tree.columns = 2
	box.add_child(mission_tree)
	mission_out = RichTextLabel.new()
	mission_out.scroll_following = true
	mission_out.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(mission_out)

func _build_memory_tab() -> void:
	var split: HSplitContainer = HSplitContainer.new()
	split.name = "memoire"
	_lazy_swap("memoire", split)
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size = Vector2(280, 0)
	split.add_child(left)
	var mlabel: Label = Label.new()
	mlabel.text = "souvenirs durables (user://ia/souvenirs/)"
	mlabel.add_theme_color_override("font_color", SOFT)
	left.add_child(mlabel)
	mem_list = ItemList.new()
	mem_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mem_list.item_selected.connect(_on_mem_picked)
	left.add_child(mem_list)
	var mref_btn: Button = Button.new()
	mref_btn.text = "actualiser"
	mref_btn.pressed.connect(_refresh_memories)
	left.add_child(mref_btn)
	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.add_child(right)
	mem_key_edit = LineEdit.new()
	mem_key_edit.placeholder_text = "cle du souvenir (ex : conventions_projet)"
	right.add_child(mem_key_edit)
	mem_edit = TextEdit.new()
	mem_edit.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(mem_edit)
	var row: HBoxContainer = HBoxContainer.new()
	right.add_child(row)
	var msave_btn: Button = Button.new()
	msave_btn.text = "enregistrer le souvenir"
	msave_btn.pressed.connect(_on_mem_save)
	row.add_child(msave_btn)
	var mdel_btn: Button = Button.new()
	mdel_btn.text = "supprimer"
	mdel_btn.pressed.connect(_on_mem_delete)
	row.add_child(mdel_btn)
	var cp_label: Label = Label.new()
	cp_label.text = "contexte permanent : injecte au debut de chaque tache et mission"
	cp_label.add_theme_color_override("font_color", SOFT)
	right.add_child(cp_label)
	ctx_edit = TextEdit.new()
	ctx_edit.custom_minimum_size = Vector2(0, 100)
	right.add_child(ctx_edit)
	var cpsave_btn: Button = Button.new()
	cpsave_btn.text = "appliquer le contexte permanent"
	cpsave_btn.pressed.connect(_on_ctx_save)
	right.add_child(cpsave_btn)
	var mem_node: Node = get_node_or_null("/root/AIMemoryStore")
	if mem_node != null:
		ctx_edit.text = str(mem_node.get_permanent_context())
	_refresh_memories()

# =====================================================================
# liaison des autoloads
# =====================================================================

func _connect_autoloads() -> void:
	var mgr: Node = get_node("/root/AIAgentManager")
	var ocl: Node = get_node("/root/OllamaClient")
	mgr.task_started.connect(_on_task_started)
	mgr.task_step_updated.connect(_on_step)
	mgr.tool_executed.connect(func(_id, tool, res): _log("outil " + str(tool) + " -> " + str(res).substr(0, 200)))
	mgr.task_finished.connect(_on_task_finished)
	ocl.models_listed.connect(_on_models)
	ocl.state_changed.connect(_on_state)
	ocl.token_received.connect(_on_token)
	var exp: Node = get_node("/root/ExportManager")
	exp.export_finished.connect(func(preset, ok, out): _log("[export] " + str(preset) + ("" if bool(ok) else " : ECHEC") + "\n" + str(out).substr(0, 800)))
	var mc: Node = get_node_or_null("/root/MissionControl")
	if mc != null:
		mc.mission_started.connect(_on_mission_started)
		mc.worker_update.connect(_on_worker_update)
		mc.worker_finished.connect(_on_worker_finished)
		mc.mission_finished.connect(_on_mission_finished)
	var gc: Node = get_node_or_null("/root/SagaClient")
	if gc != null:
		gc.state_changed.connect(_on_saga_state)
		gc.token_received.connect(_on_token)
	var mem: Node = get_node_or_null("/root/AIMemoryStore")
	if mem != null and ctx_edit != null:
		ctx_edit.text = mem.get_permanent_context()

func _on_step(_id: String, _turn: int, msg: String) -> void:
	turn_lbl.text = msg
	stream_len = 0

func _on_token(_id: String, chunk: String) -> void:
	if stream_len >= STREAM_MAX_CHARS:
		return
	var remaining: int = STREAM_MAX_CHARS - stream_len
	agent_out.append_text(chunk.substr(0, remaining))
	stream_len += chunk.length()
	if stream_len >= STREAM_MAX_CHARS:
		agent_out.append_text(" ...[flux limite a " + str(STREAM_MAX_CHARS) + " caracteres]")

func _on_task_started(id: String) -> void:
	_log("[tache] demarree : " + id)
	_task_start_msec = Time.get_ticks_msec()
	progress_bar.value = 0.5
	eta_lbl.text = "duree : tache en cours..."

func _on_task_finished(id: String, res: String) -> void:
	_log("\n[systeme] tache terminee (" + id + ") : " + res.substr(0, 600) + "\n")
	progress_bar.value = 0.0
	if _task_start_msec > 0:
		var duree_s: float = float(Time.get_ticks_msec() - _task_start_msec) / 1000.0
		_task_start_msec = 0
		if prefs != null:
			prefs.call("record_turn", duree_s)
			var est: Dictionary = prefs.call("estimate")
			eta_lbl.text = "duree : derniere " + str(int(duree_s)) + " s, estimation min ~" + str(int(float(est.get("min", 0.0)))) + " s / max ~" + str(int(float(est.get("max", 0.0)))) + " s"
		else:
			eta_lbl.text = "duree : derniere " + str(int(duree_s)) + " s (module preferences absent)"

func _on_models(names: PackedStringArray) -> void:
	models = names
	model_opt.clear()
	for n in names:
		model_opt.add_item(str(n))
	if names.size() > 0:
		var mgr: Node = get_node("/root/AIAgentManager")
		if str(mgr.get("model")) == "":
			_apply_model(str(names[0]))

func _on_state(alive: bool, detail: String) -> void:
	if alive:
		status_lbl.text = detail
	else:
		status_lbl.text = "ollama : " + detail

func _on_saga_state(active: bool, detail: String) -> void:
	if active:
		_log("[saga] " + detail)
	else:
		_log("[saga] " + detail)

func _apply_model(name: String) -> void:
	var mgr: Node = get_node("/root/AIAgentManager")
	mgr.set("model", name)
	if not name.to_lower().begins_with("gemini"):
		get_node("/root/OllamaClient").set("default_model", name)
	_log("[systeme] modele actif : " + name + ("" if not name.to_lower().begins_with("gemini") else " (cloud, api Gemini via le connecteur saga)"))

# =====================================================================
# editeur : fichiers, verification, differences
# =====================================================================

func _scan() -> void:
	file_list.clear()
	_files = PackedStringArray()
	_collect("res://", 0)
	for f in _files:
		file_list.add_item(str(f))
		file_list.set_item_metadata(file_list.item_count - 1, str(f))

func _collect(dir_path: String, depth: int) -> void:
	if depth > SCAN_DEPTH:
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var entries: Array = []
	var file_name: String = dir.get_next()
	while file_name != "":
		if not file_name.begins_with("."):
			entries.append({"n": file_name, "d": dir.current_is_dir()})
		file_name = dir.get_next()
	dir.list_dir_end()
	entries.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["n"]) < str(b["n"]))
	for e in entries:
		var ed: Dictionary = e
		var full: String = dir_path.path_join(str(ed["n"]))
		if bool(ed["d"]):
			_collect(full, depth + 1)
		else:
			_files.append(full)

func _on_file_picked(idx: int) -> void:
	var meta: Variant = file_list.get_item_metadata(idx)
	if typeof(meta) != TYPE_STRING:
		return
	var path: String = str(meta)
	var content: String = AICmd.read_file(path)
	if content.begins_with("ERROR"):
		code_status.text = content
		return
	code_edit.text = content
	_original_text = content
	code_path = path
	code_status.text = "ouvert : " + path
	if diff_box.visible:
		_update_diff()

func _on_save_pressed() -> void:
	if code_path == "":
		code_status.text = "ouvrez d abord un fichier dans la liste de gauche."
		return
	code_status.text = AICmd.write_file(code_path, code_edit.text)
	if diff_box.visible:
		_update_diff()

func _on_verify_pressed() -> void:
	if code_path == "":
		code_status.text = "ouvrez d abord un fichier dans la liste de gauche."
		return
	var res: String = AICmd.check_script(code_path)
	code_status.text = "verifie : " + code_path + (" : OK" if res.begins_with("OK") else " : INVALIDE (voir console)")
	_log(res.substr(0, 600))

func _on_toggle_diff() -> void:
	# v6.18 : le bouton differences ouvre la vue coloree DiffView quand le
	# module est present et qu un fichier est ouvert (retombee historique :
	# comparateur integre naive).
	var dv_path: String = "res://addons/mandelkrafter/ai/ui/diff_view.gd"
	if ResourceLoader.exists(dv_path) and code_path != "":
		_open_diffview_fenetre()
		return
	diff_box.visible = not diff_box.visible
	if diff_box.visible:
		_update_diff()

func _open_diffview_fenetre() -> void:
	## ouvre la fenetre de differences colorees (module diffview) entre le
	## contenu original du fichier ouvert et le contenu actuel de l
	## editeur, sans fichier temporaire (setup_texts v6.18).
	var dv_script: GDScript = load("res://addons/mandelkrafter/ai/ui/diff_view.gd")
	var dv: Control = dv_script.new()
	var dw: Window = Window.new()
	dw.title = "differences colorees : " + code_path
	dw.size = Vector2i(900, 600)
	dw.add_child(dv)
	dv.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dw)
	dw.popup_centered()
	var dv_res: Dictionary = dv.call("setup_texts", _original_text, code_edit.text)
	if bool(dv_res.get("ok", false)):
		_log("[diffview] " + str(dv_res.get("common", 0)) + " ligne(s) commune(s), +" + str(dv_res.get("added", 0)) + " ajout(s), -" + str(dv_res.get("removed", 0)) + " suppression(s)")
	else:
		_log("[diffview] ERROR: " + str(dv_res.get("error", "")))

func _update_diff() -> void:
	diff_left.text = _original_text
	diff_right.text = code_edit.text
	var a: PackedStringArray = _original_text.split("\n")
	var b: PackedStringArray = code_edit.text.split("\n")
	var same: int = 0
	var n: int = mini(a.size(), b.size())
	for i in range(0, n):
		if a[i] == b[i]:
			same += 1
	var total: int = maxi(a.size(), b.size())
	var changed: int = total - same
	var engine_path: String = "res://addons/mandelkrafter/ai/tools/diff_engine.gd"
	if ResourceLoader.exists(engine_path):
		var engine_script: GDScript = load(engine_path)
		var engine: RefCounted = engine_script.new()
		var st: Dictionary = engine.call("stats", _original_text, code_edit.text)
		var ajouts: int = int(st.get("ajouts", 0))
		var suppressions: int = int(st.get("suppressions", 0))
		changed = ajouts + suppressions
		var unified: String = str(engine.call("unified", _original_text, code_edit.text, code_path, 3))
		_log("[diff unifie] " + str(ajouts) + " ajout(s), " + str(suppressions) + " suppression(s).")
		_log(unified.substr(0, 1500))
	code_status.text = "differences : " + str(changed) + " ligne(s) modifiee(s) sur " + str(total) + " (" + code_path + ")"

func _make_highlighter() -> CodeHighlighter:
	var h: CodeHighlighter = CodeHighlighter.new()
	h.function_color = Color(0.55, 0.75, 1.0)
	h.number_color = Color(1.0, 0.7, 0.4)
	h.symbol_color = ACCENT
	var kws: PackedStringArray = PackedStringArray(["func", "var", "const", "if", "elif", "else", "for", "while", "return", "extends", "class_name", "signal", "match", "static", "enum", "await", "not", "and", "or", "in", "is", "true", "false", "null", "self", "super", "pass", "break", "continue"])
	for k in kws:
		h.add_keyword_color(str(k), ACCENT)
	h.add_color_region("\"", "\"", Color(0.75, 0.9, 0.6), false)
	h.add_color_region("#", "", Color(0.45, 0.5, 0.55), true)
	return h

func _setup_perf() -> void:
	## branche le garde-fou de ressources (module optionnel). sans le
	## monolithe perf, l ide demarre avec les valeurs natives (60 tours,
	## parallelisme 1, garde 5m) : aucun blocage, aucun changement.
	var perf_path: String = "res://addons/mandelkrafter/ai/core/perf_guard.gd"
	if not ResourceLoader.exists(perf_path):
		return
	var perf_script: GDScript = load(perf_path)
	perf = perf_script.new()
	add_child(perf)
	perf.connect("perf_event", _on_perf_event)
	_log(str(perf.call("set_mode", "equilibre")))

func _on_perf_event(msg: String) -> void:
	_log("[perf] " + msg)

func _show_image_preview(img_path: String) -> void:
	## fenetre d apercu d une image generee (module img optionnel).
	var img: Image = Image.load_from_file(img_path)
	if img == null:
		_log("[img] apercu impossible : " + img_path)
		return
	var tex: ImageTexture = ImageTexture.create_from_image(img)
	var rect: TextureRect = TextureRect.new()
	rect.texture = tex
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var w: Window = Window.new()
	w.title = "image generee"
	w.size = Vector2i(520, 520)
	w.add_child(rect)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(w)
	w.popup_centered()

# =====================================================================
# v6.5 : menus, barre d etat, preferences, diagnostic, orthographe
# =====================================================================

func _on_menu_outils(idx: int) -> void:
	## menu Outils : relance une commande existante via la barre de commande.
	var cmd_by_idx: Dictionary = {1: "/tests", 2: "/graph", 3: "/perf", 4: "/img", 5: "/debug", 6: "/spell", 7: "/prefs", 8: "/patchvis", 9: "/plan", 10: "/snip", 11: "/hist", 12: "/store", 13: "/undo", 14: "/redo", 15: "/watch", 16: "/tour", 17: "/memhyg", 18: "/scaffold", 19: "/validate", 20: "/net", 21: "/sem", 22: "/find", 23: "/session", 24: "/heavy", 25: "/vec", 26: "/boot", 27: "/telem", 28: "/assets", 29: "/proof", 30: "/heart", 31: "/prompts", 32: "/tools", 33: "/vault", 34: "/bench", 35: "/theme", 36: "/doc", 37: "/purge", 38: "/iso", 39: "/webhook", 40: "/lint", 41: "/tokens", 42: "/vram", 43: "/models", 44: "/ast", 45: "/history", 46: "/csv", 47: "/quota", 48: "/marks", 49: "/metrics", 50: "/schema", 51: "/fsm", 52: "/build", 53: "/imports", 54: "/crash", 55: "/env", 56: "/pack", 57: "/rollback", 58: "/shaders", 59: "/accounts", 60: "/notif", 61: "/keys", 62: "/fmt", 63: "/docgen", 64: "/clip", 65: "/changelog", 66: "/mermaid", 67: "/backoff", 68: "/backup", 69: "/dirdiff", 70: "/journal", 71: "/stats", 72: "/tpl", 73: "/grep", 74: "/todo", 75: "/loc", 76: "/quick", 77: "/alias", 78: "/recent", 79: "/calc", 80: "/json", 81: "/b64", 82: "/time", 83: "/color", 84: "/pass", 85: "/unit", 86: "/wc", 87: "/slug", 88: "/rand", 89: "/hex", 90: "/uuid", 91: "/table", 92: "/semver", 93: "/md", 94: "/path", 95: "/cron", 96: "/num", 97: "/uniq", 98: "/helpdoc", 99: "/tooltip", 100: "/testrep", 101: "/enet", 102: "/chunk", 103: "/sandbox", 104: "/locks", 105: "/ctx", 106: "/ttsq", 107: "/pointer", 108: "/auth", 109: "/binds", 110: "/plugins", 111: "/updates", 112: "/mbench", 113: "/macro", 114: "/share", 115: "/logview", 116: "/focus", 117: "/onboard"}
	var cmd: String = str(cmd_by_idx.get(idx, ""))
	if cmd == "":
		return
	prompt_edit.text = cmd
	_send()

func _on_menu_aide(idx: int) -> void:
	## menu Aide : affiche la documentation embarquee.
	var target: String = "res://ai_context.md"
	if idx == 2:
		target = "res://README.md"
	if FileAccess.file_exists(target):
		_log("--- " + target + " ---\n" + FileAccess.get_file_as_string(target).substr(0, 3000))
	else:
		_log("[aide] fichier introuvable : " + target)

func _show_text_window(title: String, content: String) -> void:
	## fenetre de texte simple : rendu SANS bbcode (add_text seul, aucune
	## injection possible par le contenu affiche).
	var w: Window = Window.new()
	w.title = title
	w.size = Vector2i(760, 520)
	var rt: RichTextLabel = RichTextLabel.new()
	rt.bbcode_enabled = false
	w.add_child(rt)
	rt.set_anchors_preset(Control.PRESET_FULL_RECT)
	rt.add_text(content)
	add_child(w)
	w.popup_centered()

func _setup_history() -> void:
	## charge l historique de commandes (module optionnel) et branche les
	## fleches haut / bas et la completion Tab sur la ligne de commande.
	## sans le monolithe console : aucun blocage, comportement natif.
	var ch_path: String = "res://addons/mandelkrafter/ai/ui/cmd_history.gd"
	if not ResourceLoader.exists(ch_path):
		return
	cmd_hist = load(ch_path).new()
	prompt_edit.gui_input.connect(_on_prompt_input)

func _on_prompt_input(event: InputEvent) -> void:
	var key: InputEventKey = event as InputEventKey
	if key == null or not key.pressed or cmd_hist == null:
		return
	if key.keycode == KEY_UP:
		if not hist_nav:
			hist_nav = true
			hist_draft = prompt_edit.text
			cmd_hist.call("nav_start", hist_draft)
		var p: String = str(cmd_hist.call("prev"))
		if p != "":
			prompt_edit.text = p
			prompt_edit.caret_column = prompt_edit.text.length()
	elif key.keycode == KEY_DOWN and hist_nav:
		var nxt: String = str(cmd_hist.call("next"))
		prompt_edit.text = nxt
		prompt_edit.caret_column = prompt_edit.text.length()
		if not bool(cmd_hist.call("is_navigating")):
			hist_nav = false
	elif key.keycode == KEY_TAB:
		var sugg: Array = []
		if auto_comp != null:
			var extra: Array = []
			if cmd_hist != null:
				extra = cmd_hist.call("list_entries")
			sugg = auto_comp.call("suggest", prompt_edit.text, extra)
		elif cmd_hist != null:
			sugg = cmd_hist.call("complete", prompt_edit.text)
		if sugg.size() > 0:
			prompt_edit.text = str(sugg[0])
			prompt_edit.caret_column = prompt_edit.text.length()

# =====================================================================
# v6.8 : couche mandelkraft (etat global, undo/redo, watcher, docking)
# =====================================================================

func _setup_mandelkraft() -> void:
	## charge les modules mandelkraft (tous optionnels, aucun blocage
	## sans le monolithe) : CoreStore est un autoload, les autres sont
	## des class_name instancies localement.
	var cs: Node = get_node_or_null("/root/CoreStore")
	if cs != null:
		cs.connect("state_changed", _on_state_changed)
	var ur_path: String = "res://addons/mandelkrafter/ai/tools/undo_redo_mgr.gd"
	if ResourceLoader.exists(ur_path):
		undo_mgr = load(ur_path).new()
	var ac_path: String = "res://addons/mandelkrafter/ai/tools/autocompleter.gd"
	if ResourceLoader.exists(ac_path):
		auto_comp = load(ac_path).new()
	var cw_path: String = "res://addons/mandelkrafter/ai/core/code_watcher.gd"
	if ResourceLoader.exists(cw_path):
		code_watch = load(cw_path).new()
	var dm_path: String = "res://addons/mandelkrafter/ai/ui/dock_manager.gd"
	if ResourceLoader.exists(dm_path):
		dock_mgr = load(dm_path).new()
	watch_timer = Timer.new()
	watch_timer.wait_time = 2.0
	watch_timer.timeout.connect(_on_watch_tick)
	add_child(watch_timer)

func _on_state_changed(cle: String, valeur: Variant) -> void:
	_log("[store] " + cle + " = " + str(valeur))

func _on_watch_tick() -> void:
	## surveillance non bloquante : instantane / changements sur le fil
	## principal (aucun thread OS), debounce 500 ms gere par le module.
	if not watch_active or code_watch == null:
		return
	var ch: Array = code_watch.call("changes", watch_snap, "res://")
	if ch.is_empty():
		return
	watch_snap = code_watch.call("snapshot", "res://")
	var rep: String = "[watch] " + str(ch.size()) + " changement(s) detecte(s) :"
	for c in ch:
		rep += "\n- " + str(c)
	_log(rep)

func _on_dock_close(w: Window) -> void:
	## retour du panneau detache a sa place d origine (connexion par
	## .bind(), jamais de lambda multi-lignes).
	if dock_mgr != null:
		dock_mgr.call("reattach", w)
	w.queue_free()

func _on_tour_finished() -> void:
	## fin de la visite guidee (TourGuide).
	_log("[tour] visite terminee.")

func _setup_memhyg() -> void:
	## purge silencieuse au demarrage : sauvegardes .bak et fichiers .tmp de
	## plus de 24 h (module memkit ; contrainte 1 Go libre).
	var mh_path: String = "res://addons/mandelkrafter/ai/core/mem_hygiene.gd"
	if not ResourceLoader.exists(mh_path):
		return
	var mh: RefCounted = load(mh_path).new()
	var fp: Dictionary = mh.call("full_pass")
	var purged: int = int((fp.get("bak", {}) as Dictionary).get("supprimes", 0)) + int((fp.get("tmp", {}) as Dictionary).get("supprimes", 0))
	if purged > 0:
		_log("[memhyg] purge de demarrage : " + str(purged) + " fichier(s) de plus de 24 h supprime(s).")

func _setup_bootkit() -> void:
	## sequence de demarrage v6.14 : etapes de diagnostic executees une par
	## une avec chronometrage, point de controle horodate (BootstrapManager
	## du monolithe bootkit, SessionManager injecte si present).
	var bm_path: String = "res://addons/mandelkrafter/ai/core/bootstrap_manager.gd"
	if not ResourceLoader.exists(bm_path):
		return
	boot = load(bm_path).new()
	var sm_path: String = "res://addons/mandelkrafter/ai/core/session_manager.gd"
	if ResourceLoader.exists(sm_path):
		boot.set("session", load(sm_path).new())
	boot.call("register_step", "modules", Callable(self, "_boot_check_modules"))
	boot.call("register_step", "session", Callable(self, "_boot_check_session"))
	var echecs: int = int(boot.call("run"))
	_log("[boot] demarrage : " + str(int(boot.call("step_count"))) + " etapes, " + str(echecs) + " echec(s).")

func _boot_check_modules() -> String:
	## verifie la presence des modules optionnels du kit (diagnostic).
	var attendus: Array = ["res://addons/mandelkrafter/ai/core/heavy_runner.gd", "res://addons/mandelkrafter/ai/core/vec_index.gd", "res://addons/mandelkrafter/ai/tools/sem_index.gd", "res://addons/mandelkrafter/ai/core/session_manager.gd"]
	var manquants: PackedStringArray = PackedStringArray()
	for p: String in attendus:
		if not ResourceLoader.exists(p):
			manquants.append(p)
	if manquants.is_empty():
		return ""
	return "modules absents : " + ", ".join(manquants)

func _boot_check_session() -> String:
	## point de controle horodate du demarrage (SessionManager si present).
	if boot == null:
		return "bootstrap absent"
	var stamp: String = str(boot.call("checkpoint", "demarrage IDE"))
	if stamp.contains("(checkpoint refuse)"):
		return "checkpoint refuse par le gestionnaire de session"
	return ""

func _ensure_net_peer() -> void:
	## instancie le pair reseau une seule fois (module netkit).
	if net_peer != null:
		return
	var np_path: String = "res://addons/mandelkrafter/ai/net/net_peer.gd"
	if not ResourceLoader.exists(np_path):
		return
	var np_script: GDScript = load(np_path)
	net_peer = np_script.new()
	add_child(net_peer)
	net_peer.set("heartbeat", heart)
	net_peer.connect("fichier_recu", _on_net_fichier)
	net_peer.connect("erreur_net", _on_net_erreur)
	net_peer.connect("peer_authentifie", _on_net_authentifie)
	net_peer.connect("peer_parti", _on_net_parti)
	net_peer.connect("refus_journalise", _on_net_refus)
	net_peer.connect("outil_resultat", _on_net_outil)
	var mgr: Node = get_node_or_null("/root/AIAgentManager")
	if mgr != null and mgr.has_method("_execute_tool"):
		net_peer.set("dispatch_outils", Callable(mgr, "_execute_tool"))

func _on_net_authentifie(id: int) -> void:
	## v6.20 : le pair authentifie est surveille par le battement de coeur.
	if heart != null:
		heart.call("register_peer", str(id))
		heart.call("mark_ping", str(id))
	_log("[net] pair authentifie : " + str(id) + " (surveillance par battement de coeur).")

func _on_net_parti(id: int) -> void:
	## v6.20 : le pair parti quitte la surveillance.
	if heart != null:
		heart.call("unregister_peer", str(id))
	_log("[net] pair parti : " + str(id) + ".")

func _on_net_fichier(chemin: String, destination: String) -> void:
	## reception d un fichier transfere par blocs (NetPeer).
	_log("[net] fichier recu : " + chemin + " -> " + destination)

func _on_net_erreur(message: String) -> void:
	## erreur reseau (NetPeer).
	_log("[net] erreur : " + message)

func _on_net_refus(peer: int, motif: String) -> void:
	## v6.57 : trace de securite : chaque refus decide par le serveur est
	## journalise ici (login, outil, debit, plafond de clients).
	_log("[net] REFUS pair " + str(peer) + " : " + str(motif))

func _on_net_outil(tag: String, ok: bool, charge: String) -> void:
	## v6.57 : resultat d un TOOL distant execute par le serveur
	## (charge = JSON pour dictionnaires/tableaux, str() sinon).
	if ok:
		_log("[net] outil \"" + str(tag) + "\" ok : " + str(charge))
	else:
		_log("[net] outil \"" + str(tag) + "\" refuse : " + str(charge))

func _notification(what: int) -> void:
	## capture de la fermeture : sauvegarde de l etat de session avant sortie
	## (module sessionkit ; capture des exceptions et fin anormale, feuille
	## de route BootstrapManager).
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_session_on_exit()

func _save_session_on_exit() -> void:
	## sauvegarde silencieuse de l etat minimal de session a la fermeture.
	var sm_path: String = "res://addons/mandelkrafter/ai/core/session_manager.gd"
	if not ResourceLoader.exists(sm_path):
		return
	var sm: RefCounted = load(sm_path).new()
	var onglet: String = ""
	var cur: Node = tabs.get_current_tab_control()
	if cur != null:
		onglet = str(cur.name)
	var etat: Dictionary = {"fermeture": Time.get_datetime_string_from_system(false, true), "onglet": onglet, "version": 611}
	sm.call("save_session", etat)

func _setup_prefs() -> void:
	## charge les preferences persistantes (module optionnel) et les
	## applique : police de la console, plafond de tours, mode perf.
	## sans le monolithe prefs : valeurs natives, aucun blocage.
	var prefs_path: String = "res://addons/mandelkrafter/ai/core/prefs_kit.gd"
	if not ResourceLoader.exists(prefs_path):
		_log("[prefs] module absent : preferences natives (police 14, 60 tours, equilibre).")
		return
	var prefs_script: GDScript = load(prefs_path)
	prefs = prefs_script.new()
	var current: Dictionary = prefs.call("load_prefs")
	agent_out.add_theme_font_size_override("normal_font_size", int(current.get("taille_police", 14)))
	var mgr: Node = get_node("/root/AIAgentManager")
	mgr.call("set_max_turns", int(current.get("tours_defaut", 60)))
	if perf != null:
		perf.call("set_mode", str(current.get("mode_perf", "equilibre")))
	_log("[prefs] preferences chargees (police " + str(int(current.get("taille_police", 14))) + ", tours " + str(int(current.get("tours_defaut", 60))) + ", perf " + str(current.get("mode_perf", "equilibre")) + ").")

func _open_prefs_panel() -> void:
	## panneau de preferences (fenetre integree) : police, tours, mode
	## perf, synthese vocale. bouton enregistrer -> _save_prefs (pas de
	## lambda multi-lignes : connexion par bind, regle anti-regression).
	if prefs == null:
		_log("[prefs] module absent : executez build_mandelkraft_themekit.ps1 (preferences natives conservees).")
		return
	var current: Dictionary = prefs.call("load_prefs")
	var w: Window = Window.new()
	w.title = "preferences de l IDE"
	w.size = Vector2i(460, 300)
	var box: VBoxContainer = VBoxContainer.new()
	w.add_child(box)
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	var l1: Label = Label.new()
	l1.text = "taille de police de la console (10-28) :"
	box.add_child(l1)
	var font_spin: SpinBox = SpinBox.new()
	font_spin.min_value = 10.0
	font_spin.max_value = 28.0
	font_spin.step = 1.0
	font_spin.value = float(int(current.get("taille_police", 14)))
	box.add_child(font_spin)
	var l2: Label = Label.new()
	l2.text = "plafond de tours de l agent (10-15250) :"
	box.add_child(l2)
	var turns_spin: SpinBox = SpinBox.new()
	turns_spin.min_value = 10.0
	turns_spin.max_value = 15250.0
	turns_spin.step = 10.0
	turns_spin.value = float(int(current.get("tours_defaut", 60)))
	box.add_child(turns_spin)
	var l3: Label = Label.new()
	l3.text = "mode de ressources au demarrage :"
	box.add_child(l3)
	var perf_opt: OptionButton = OptionButton.new()
	perf_opt.add_item("eco")
	perf_opt.add_item("equilibre")
	perf_opt.add_item("performance")
	var modes: PackedStringArray = PackedStringArray(["eco", "equilibre", "performance"])
	var sel: int = modes.find(str(current.get("mode_perf", "equilibre")))
	if sel >= 0:
		perf_opt.select(sel)
	box.add_child(perf_opt)
	var tts_check: CheckBox = CheckBox.new()
	tts_check.text = "synthese vocale activee"
	tts_check.button_pressed = bool(current.get("tts_active", false))
	box.add_child(tts_check)
	var save_btn: Button = Button.new()
	save_btn.text = "enregistrer"
	save_btn.pressed.connect(_save_prefs.bind(w, font_spin, turns_spin, perf_opt, tts_check))
	box.add_child(save_btn)
	add_child(w)
	w.popup_centered()

func _save_prefs(w: Window, font_spin: SpinBox, turns_spin: SpinBox, perf_opt: OptionButton, tts_check: CheckBox) -> void:
	## enregistre les preferences, les applique a chaud puis ferme le panneau.
	if prefs == null:
		return
	var modes: PackedStringArray = PackedStringArray(["eco", "equilibre", "performance"])
	var np: Dictionary = {"taille_police": int(font_spin.value), "tours_defaut": int(turns_spin.value), "mode_perf": str(modes[perf_opt.selected]), "tts_active": bool(tts_check.button_pressed)}
	var sr: Dictionary = prefs.call("save_prefs", np)
	if not bool(sr.get("ok", false)):
		_log("[prefs] ERROR: " + str(sr.get("error", "")))
		return
	agent_out.add_theme_font_size_override("normal_font_size", int(font_spin.value))
	get_node("/root/AIAgentManager").call("set_max_turns", int(turns_spin.value))
	if perf != null:
		perf.call("set_mode", str(modes[perf_opt.selected]))
	_log("[prefs] preferences enregistrees.")
	w.queue_free()

# =====================================================================
# apercu shader et export
# =====================================================================

func _on_shader_apply() -> void:
	var sh: Shader = Shader.new()
	sh.code = shader_edit.text
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = sh
	preview_rect.material = mat
	shader_status.text = "shader applique (type canvas_item attendu ; les erreurs de compilation apparaissent dans la console)"

func _on_export_pressed(slug: String) -> void:
	export_out.append_text("\n[export] " + slug + " en cours...\n")
	var exp: Node = get_node_or_null("/root/ExportManager")
	if exp == null:
		export_out.append_text("ERROR: export manager absent.\n")
		return
	var res: String = str(exp.export_by_slug(slug))
	export_out.append_text(res.substr(0, 3000) + "\n")

# =====================================================================
# mission multi-agents
# =====================================================================

func _on_mission_pressed() -> void:
	var obj: String = mission_objective.text.strip_edges()
	if obj == "":
		mission_out.append_text("[mission] objectif manquant.\n")
		return
	mission_objective.text = ""
	var mc: Node = get_node_or_null("/root/MissionControl")
	if mc == null:
		_log("ERROR: mission control absent.")
		return
	_log(str(mc.launch_mission(obj)))

func _on_mission_stop() -> void:
	var mc: Node = get_node_or_null("/root/MissionControl")
	if mc != null:
		mc.stop_mission()
		_log("[mission] arret demande.")

func _on_mission_started(id: String, objective: String) -> void:
	_ensure_tab("mission")
	mission_tree.clear()
	var root: TreeItem = mission_tree.create_item()
	root.set_text(0, id)
	root.set_text(1, objective)
	var msg: String = "[mission] " + id + " demarree : " + objective + "\n"
	mission_out.append_text(msg)
	_log(msg)

func _tree_item(name: String) -> TreeItem:
	var root: TreeItem = mission_tree.get_root()
	if root == null:
		return null
	var child: TreeItem = root.get_first_child()
	while child != null:
		if child.get_text(0) == name:
			return child
		child = child.get_next()
	return root.create_child()

func _on_worker_update(_id: String, wname: String, msg: String) -> void:
	_ensure_tab("mission")
	var it: TreeItem = _tree_item(wname)
	if it != null:
		it.set_text(0, wname)
		it.set_text(1, msg)

func _on_worker_finished(_id: String, wname: String, result: String) -> void:
	_ensure_tab("mission")
	var it: TreeItem = _tree_item(wname)
	if it != null:
		it.set_text(1, "termine")
	mission_out.append_text("[mission] " + wname + " termine : " + result.substr(0, 400) + "\n")

func _on_mission_finished(_id: String, report: String) -> void:
	_ensure_tab("mission")
	mission_out.append_text("\n" + report + "\n")
	_log("[mission] mission terminee, bilan complet dans l onglet mission et dans la memoire (bilans_taches).")

# =====================================================================
# memoire persistante
# =====================================================================

func _refresh_memories() -> void:
	if mem_list == null:
		return
	var mem: Node = get_node_or_null("/root/AIMemoryStore")
	if mem == null:
		return
	mem_list.clear()
	var keys: PackedStringArray = mem.list_memories()
	for k in keys:
		mem_list.add_item(str(k))
		mem_list.set_item_metadata(mem_list.item_count - 1, str(k))

func _on_mem_picked(idx: int) -> void:
	var mem: Node = get_node_or_null("/root/AIMemoryStore")
	if mem == null:
		return
	var meta: Variant = mem_list.get_item_metadata(idx)
	if typeof(meta) != TYPE_STRING:
		return
	var key: String = str(meta)
	mem_key_edit.text = key
	var data: Dictionary = mem.load_memory(key)
	mem_edit.text = str(data.get("texte", ""))

func _on_mem_save() -> void:
	var mem: Node = get_node_or_null("/root/AIMemoryStore")
	if mem == null:
		_log("ERROR: module memoire absent.")
		return
	var key: String = mem_key_edit.text.strip_edges()
	if key == "":
		_log("[memoire] cle du souvenir manquante.")
		return
	var ok: bool = mem.save_memory(key, {"texte": mem_edit.text})
	if ok:
		_log("[memoire] souvenir enregistre : " + key)
	else:
		_log("[memoire] echec d enregistrement (cle invalide ?)")
	_refresh_memories()

func _on_mem_delete() -> void:
	var mem: Node = get_node_or_null("/root/AIMemoryStore")
	if mem == null:
		return
	var key: String = mem_key_edit.text.strip_edges()
	if key == "":
		return
	if mem.delete_memory(key):
		_log("[memoire] souvenir supprime : " + key)
	mem_edit.text = ""
	mem_key_edit.text = ""
	_refresh_memories()

func _on_ctx_save() -> void:
	var mem: Node = get_node_or_null("/root/AIMemoryStore")
	if mem == null:
		_log("ERROR: module memoire absent.")
		return
	mem.set_permanent_context(ctx_edit.text)
	_log("[memoire] contexte permanent applique : il est injecte au debut de chaque tache et de chaque mission.")

# =====================================================================
# commandes et envoi
# =====================================================================

func _send() -> void:
	var txt: String = prompt_edit.text.strip_edges()
	if txt == "":
		return
	if cmd_hist != null:
		cmd_hist.call("push", txt)
	hist_nav = false
	prompt_edit.text = ""
	var al_x_path: String = "res://addons/mandelkrafter/ai/core/alias_store.gd"
	## v6.36 : expansion des alias de commandes avant l envoi (monolithe aliaskit).
	if ResourceLoader.exists(al_x_path):
		var al_x: RefCounted = load(al_x_path).new()
		var al_x_exp: String = str(al_x.call("resolve", txt))
		if al_x_exp != txt:
			txt = al_x_exp
			agent_out.append_text("[alias] " + txt + "\n")
	agent_out.append_text("\n[utilisateur] " + txt + "\n")
	var parts: PackedStringArray = txt.split(" ", false)
	var cmd: String = str(parts[0]).to_lower()
	match cmd:
		"/export":
			if parts.size() > 1:
				_log("[export] " + str(parts[1]) + " en cours...")
				var exp: Node = get_node_or_null("/root/ExportManager")
				if exp != null:
					_log(str(exp.export_by_slug(str(parts[1]))).substr(0, 3000))
			else:
				_log("usage : /export <windows|linux|web|macos|project>")
		"/stop":
			get_node("/root/AIAgentManager").call("stop")
			_log("[systeme] arret demande.")
		"/model":
			if parts.size() > 1:
				_apply_model(str(parts[1]))
			else:
				_log("usage : /model <nom du modele> (gemini-... pour basculer en cloud) ; /models : liste des modeles Gemini connus")
		"/models":
			## v6.25 : catalogue des modeles Gemini. convention de nommage :
			## societe et modeles = Gemini ; Saga = connecteur du projet.
			var sc_models: Node = get_node_or_null("/root/SagaClient")
			var liste_m: Array = []
			if sc_models != null:
				liste_m = sc_models.call("list_models")
			if liste_m.is_empty():
				_log("[models] catalogue indisponible (module servers absent).")
			else:
				_log("[models] modeles Gemini connus : " + ", ".join(liste_m))
				_log("[models] usage : /model <nom> (gemini-... = cloud via le connecteur saga).")
		"/turns":
			if parts.size() > 1 and str(parts[1]).is_valid_int():
				var n: int = int(str(parts[1]))
				get_node("/root/AIAgentManager").call("set_max_turns", n)
				_log("[systeme] plafond de tours regle sur " + str(n) + ".")
			else:
				_log("usage : /turns <nombre>")
		"/files":
			tabs.current_tab = _tab_index("editeur")
			_scan()
		"/ollama":
			get_node("/root/OllamaClient").call("refresh_models")
			_log("[systeme] liste des modeles ollama demandee.")
		"/mission":
			var mobj: String = txt.substr(8).strip_edges()
			if mobj == "":
				_log("usage : /mission <objectif> (architecte, codeurs en parallele, testeur)")
			else:
				var mc: Node = get_node_or_null("/root/MissionControl")
				if mc != null:
					_ensure_tab("mission")
					mission_objective.text = mobj
					_log(str(mc.launch_mission(mobj)))
		"/missionstop":
			var mc2: Node = get_node_or_null("/root/MissionControl")
			if mc2 != null:
				mc2.stop_mission()
				_log("[mission] arret demande.")
		"/mem":
			var mem: Node = get_node_or_null("/root/AIMemoryStore")
			if mem == null:
				_log("module memoire absent.")
			else:
				var keys: PackedStringArray = mem.list_memories()
				if keys.is_empty():
					var onglet: String = ""
					_log("aucun souvenir pour le moment. onglet memoire pour en creer.")
				else:
					_log("souvenirs : " + ", ".join(keys))
		"/saga":
			if parts.size() > 1:
				var gc: Node = get_node_or_null("/root/SagaClient")
				if gc != null:
					gc.set("api_key", str(parts[1]))
					_log("[systeme] cle saga enregistree. /model gemini-2.0-flash pour basculer l agent dessus.")
			else:
				_log("usage : /saga <cle_api> (ou variable d environnement SAGA_API_KEY)")
		"/tests":
			_log("[systeme] banc de tests en cours...")
			_log(AICmd.run_tests().substr(0, 2000))
		"/ws":
			if parts.size() > 1:
				if str(parts[1]).to_lower() == "off":
					_log(AICmd.set_workspace(""))
				else:
					_log(AICmd.set_workspace(str(parts[1])))
			else:
				_log("usage : /ws <nom> ou /ws off (workspace actif : " + AICmd.active_workspace + ")")
		"/symbols":
			if parts.size() > 1:
				_log(AICmd.list_symbols(str(parts[1])).substr(0, 1500))
			else:
				_log("usage : /symbols res://chemin.gd")
		"/deps":
			_log(AICmd.map_deps().substr(0, 2500))
		"/rename":
			if parts.size() > 2:
				_log(AICmd.rename_symbol(str(parts[1]), str(parts[2])).substr(0, 1500))
			else:
				_log("usage : /rename ancien_nom nouveau_nom")
		"/graph":
			var graph_path: String = "res://addons/mandelkrafter/ai/ui/reasoning_graph.gd"
			if ResourceLoader.exists(graph_path):
				var graph_script: GDScript = load(graph_path)
				var graph: Control = graph_script.new()
				var w: Window = Window.new()
				w.title = "graphe de raisonnement"
				w.size = Vector2i(760, 560)
				w.add_child(graph)
				graph.set_anchors_preset(Control.PRESET_FULL_RECT)
				add_child(w)
				w.popup_centered()
				var vivant: bool = false
				if graph.has_method("listen_bus"):
					vivant = bool(graph.call("listen_bus"))
				var gstat: String = str(graph.call("refresh"))
				if vivant:
					_log("[graphe] " + gstat + " graphe vivant branche sur le bus (missions).")
				else:
					_log("[graphe] " + gstat + " clic sur un noeud pour le detail, glissez pour deplacer.")
			else:
				_log("[graphe] module absent : executez build_mandelkraft_graph.ps1.")
		"/perf":
			if perf == null:
				_log("[perf] module absent : executez build_mandelkraft_perf.ps1 (valeurs natives conservees, 60 tours).")
			elif parts.size() < 2:
				_log(str(perf.call("describe")))
			else:
				var perf_choice: String = str(parts[1]).to_lower()
				if perf_choice == "?" or perf_choice == "aide":
					_log(str(perf.call("describe")))
				else:
					_log("[perf] " + str(perf.call("set_mode", perf_choice)))
		"/img":
			var img_mod_path: String = "res://addons/mandelkrafter/ai/tools/image_gen.gd"
			if not ResourceLoader.exists(img_mod_path):
				_log("[img] module absent : executez build_mandelkraft_imagekit.ps1.")
			else:
				var img_out: String = AICmd.resolve_path("res://ai_works/images/img_" + str(Time.get_ticks_msec()) + ".png")
				var img_opts: Dictionary = {"path": img_out, "type": "noise", "width": 256, "height": 256, "seed": 0, "palette": "neon"}
				var ip: int = 1
				while ip < parts.size():
					var kv: PackedStringArray = str(parts[ip]).split("=", false)
					if kv.size() == 2:
						var img_key: String = str(kv[0]).to_lower()
						var img_val: String = str(kv[1])
						if img_key == "type" or img_key == "palette":
							img_opts[img_key] = img_val.to_lower()
						elif img_key == "size":
							img_opts["width"] = int(img_val)
							img_opts["height"] = int(img_val)
						elif img_key == "width" or img_key == "height" or img_key == "seed":
							img_opts[img_key] = int(img_val)
					ip += 1
				var img_script: GDScript = load(img_mod_path)
				var img_gen: RefCounted = img_script.new()
				var img_res: Dictionary = img_gen.call("generate", img_opts)
				if not bool(img_res.get("ok", false)):
					_log("[img] ERROR: " + str(img_res.get("error", "")))
				else:
					_log("[img] image generee : " + str(img_res.get("path", "")) + " (" + str(img_res.get("width", 0)) + "x" + str(img_res.get("height", 0)) + ", type " + str(img_res.get("type", "")) + ", graine " + str(img_res.get("seed", 0)) + ")")
					_show_image_preview(str(img_res.get("path", "")))
		"/diffview":
			var dv_path: String = "res://addons/mandelkrafter/ai/ui/diff_view.gd"
			if parts.size() < 3:
				_log("usage : /diffview chemin_ancien chemin_nouveau (ex : /diffview res://a.gd res://b.gd)")
			elif not ResourceLoader.exists(dv_path):
				_log("[diffview] module absent : executez build_mandelkraft_diffkit.ps1.")
			else:
				var dv_old: String = AICmd.resolve_path(str(parts[1]))
				var dv_new: String = AICmd.resolve_path(str(parts[2]))
				var dv_script: GDScript = load(dv_path)
				var dv: Control = dv_script.new()
				var dw: Window = Window.new()
				dw.title = "differences colorees"
				dw.size = Vector2i(900, 600)
				dw.add_child(dv)
				dv.set_anchors_preset(Control.PRESET_FULL_RECT)
				add_child(dw)
				dw.popup_centered()
				var dv_res: Dictionary = dv.call("setup", dv_old, dv_new)
				if bool(dv_res.get("ok", false)):
					_log("[diffview] " + str(dv_res.get("common", 0)) + " ligne(s) commune(s), +" + str(dv_res.get("added", 0)) + " ajout(s), -" + str(dv_res.get("removed", 0)) + " suppression(s)")
				else:
					_log("[diffview] ERROR: " + str(dv_res.get("error", "")))
		"/debug":
			var dk_path: String = "res://addons/mandelkrafter/ai/tools/debug_kit.gd"
			if not ResourceLoader.exists(dk_path):
				_log("[debug] module absent : executez build_mandelkraft_debug.ps1.")
			else:
				var dk: RefCounted = load(dk_path).new()
				var audit: Dictionary = dk.call("audit_dir", "res://")
				var ram: Dictionary = dk.call("ram_report")
				var rep: String = "diagnostic mandelkraft\n"
				rep += "scripts .gd verifies : " + str(int(audit.get("files", 0))) + "\n"
				var probs: Array = audit.get("problems", [])
				if probs.is_empty():
					rep += "aucun probleme detecte (ascii, walrus, indentation)\n"
				else:
					for p in probs:
						var pd: Dictionary = p
						rep += str(pd.get("file", "?")) + " : " + str(pd.get("issues", "")) + "\n"
				rep += "ram disponible : " + str(int(ram.get("disponible_mo", 0))) + " Mo, fps : " + str(int(ram.get("fps", 0))) + ", pid : " + str(int(ram.get("pid", 0)))
				_show_text_window("diagnostic", rep)
				_log("[debug] " + str(int(audit.get("files", 0))) + " script(s) verifie(s), " + str(probs.size()) + " probleme(s).")
		"/spell":
			var sp_path: String = "res://addons/mandelkrafter/ai/tools/spell_check.gd"
			if not ResourceLoader.exists(sp_path):
				_log("[spell] module absent : executez build_mandelkraft_i18nkit.ps1.")
			elif parts.size() < 2:
				_log("usage : /spell res://fichier.gd | /spell add <mot> | /spell dico")
			elif str(parts[1]).to_lower() == "add" and parts.size() > 2:
				var sp_add: RefCounted = load(sp_path).new()
				var add_res: Dictionary = sp_add.call("add_personal", str(parts[2]))
				if bool(add_res.get("ok", false)):
					_log("[spell] mot ajoute au dictionnaire personnel : " + str(add_res.get("mot", "")))
				else:
					_log("[spell] ERROR: " + str(add_res.get("error", "")))
			elif str(parts[1]).to_lower() == "dico":
				var sp_dico: RefCounted = load(sp_path).new()
				_log("[spell] " + str(sp_dico.call("perso_summary")))
			else:
				var sp: RefCounted = load(sp_path).new()
				var sp_res: Dictionary = sp.call("check_file", AICmd.resolve_path(str(parts[1])))
				if not bool(sp_res.get("ok", false)):
					_log("[spell] ERROR: " + str(sp_res.get("error", "")))
				else:
					var sp_mots: Array = sp_res.get("mots", [])
					if sp_mots.is_empty():
						_log("[spell] aucune anomalie detectee (" + str(int(sp_res.get("lignes", 0))) + " ligne(s)).")
					else:
						var sp_rep: String = "[spell] " + str(sp_mots.size()) + " mot(s) inconnu(s) :\n"
						for sm in sp_mots:
							var smd: Dictionary = sm
							var sugg: PackedStringArray = sp.call("suggest", str(smd.get("mot", "")), 3)
							var sugg_txt: String = ""
							for s in sugg:
								sugg_txt += str(s) + " "
							sp_rep += "ligne " + str(int(smd.get("ligne", 0))) + " : " + str(smd.get("mot", "")) + " (suggestions : " + sugg_txt + ")\n"
						_show_text_window("orthographe", sp_rep)
						_log("[spell] " + str(sp_mots.size()) + " mot(s) inconnu(s), details dans la fenetre.")
		"/prefs":
			_open_prefs_panel()
		"/patchvis":
			if parts.size() < 3:
				_log("usage : /patchvis res://fichier res://patch.diff (previsualisation coloree, aucune ecriture)")
			elif not ResourceLoader.exists("res://addons/mandelkrafter/ai/tools/patch_kit.gd"):
				_log("[patchvis] module absent : executez build_mandelkraft_diffkit.ps1.")
			else:
				var pv_kit: RefCounted = load("res://addons/mandelkrafter/ai/tools/patch_kit.gd").new()
				var pv_res: Dictionary = pv_kit.call("preview", AICmd.resolve_path(str(parts[1])), FileAccess.get_file_as_string(AICmd.resolve_path(str(parts[2]))))
				if not bool(pv_res.get("ok", false)):
					_log("[patchvis] ERROR: " + str(pv_res.get("error", "")))
				else:
					var pv_tmp: String = AICmd.resolve_path("user://tmp_patch_preview.txt")
					var wf: FileAccess = FileAccess.open(pv_tmp, FileAccess.WRITE)
					wf.store_string(str(pv_res.get("texte", "")))
					wf.close()
					var dv_path: String = "res://addons/mandelkrafter/ai/ui/diff_view.gd"
					if not ResourceLoader.exists(dv_path):
						_log("[patchvis] apercu colore absent (diffview) : +" + str(int(pv_res.get("added", 0))) + " / -" + str(int(pv_res.get("removed", 0))) + " / " + str(int(pv_res.get("common", 0))) + " communes")
					else:
						var pv_dv: Control = load(dv_path).new()
						var pw: Window = Window.new()
						pw.title = "previsualisation du patch unifie"
						pw.size = Vector2i(900, 600)
						pw.add_child(pv_dv)
						pv_dv.set_anchors_preset(Control.PRESET_FULL_RECT)
						add_child(pw)
						pw.popup_centered()
						var pv_view: Dictionary = pv_dv.call("setup", AICmd.resolve_path(str(parts[1])), pv_tmp)
						if bool(pv_view.get("ok", false)):
							_log("[patchvis] +" + str(int(pv_res.get("added", 0))) + " ajout(s), -" + str(int(pv_res.get("removed", 0))) + " suppression(s) - aucune ecriture effectuee (TOOL apply_unified pour appliquer)")
						else:
							_log("[patchvis] ERROR: " + str(pv_view.get("error", "")))
					DirAccess.remove_absolute(pv_tmp)
		"/plan":
			var tb_path: String = "res://addons/mandelkrafter/ai/core/task_board.gd"
			if not ResourceLoader.exists(tb_path):
				_log("[plan] module absent : executez build_mandelkraft_schedkit.ps1.")
			elif parts.size() >= 3 and str(parts[1]).to_lower() == "add":
				var tb_add: RefCounted = load(tb_path).new()
				add_res = tb_add.call("add_task", txt.substr(txt.find("add") + 4))
				if bool(add_res.get("ok", false)):
					_log("[plan] tache ajoutee (" + str(int(add_res.get("total", 0))) + " au total).")
				else:
					_log("[plan] ERROR: " + str(add_res.get("error", "")))
			elif parts.size() >= 3 and str(parts[1]).to_lower() == "done":
				var tb_done: RefCounted = load(tb_path).new()
				var done_res: Dictionary = tb_done.call("set_done", int(parts[2]), true)
				if bool(done_res.get("ok", false)):
					_log("[plan] " + str(tb_done.call("summary")))
				else:
					_log("[plan] ERROR: " + str(done_res.get("error", "")))
			elif parts.size() >= 2 and str(parts[1]).to_lower() == "clear":
				var tb_clr: RefCounted = load(tb_path).new()
				var clr_res: Dictionary = tb_clr.call("remove_done")
				if bool(clr_res.get("ok", false)):
					_log("[plan] " + str(int(clr_res.get("retirees", 0))) + " tache(s) terminee(s) retiree(s).")
				else:
					_log("[plan] ERROR: " + str(clr_res.get("error", "")))
			else:
				var tb: RefCounted = load(tb_path).new()
				var tl: Dictionary = tb.call("list_tasks")
				var tl_rep: String = "plan de taches\nobjectif : " + str(tl.get("objectif", "(aucun)")) + "\n"
				var tidx: int = 0
				for t in tl.get("taches", []):
					tidx += 1
					var td: Dictionary = t
					var tmark: String = "[ ]"
					if bool(td.get("fait", false)):
						tmark = "[x]"
					tl_rep += tmark + " " + str(tidx) + ". " + str(td.get("texte", "")) + "\n"
				if tidx == 0:
					tl_rep += "(plan vide : l agent depose sa decomposition via TOOL plan_set)"
				_show_text_window("plan de taches", tl_rep)
				_log("[plan] " + str(tb.call("summary")))
		"/snip":
			var sv_path: String = "res://addons/mandelkrafter/ai/tools/snip_vault.gd"
			if not ResourceLoader.exists(sv_path):
				_log("[snip] module absent : executez build_mandelkraft_promptkit.ps1.")
			elif parts.size() >= 3 and str(parts[1]).to_lower() == "search":
				var sv_s: RefCounted = load(sv_path).new()
				var s_res: Dictionary = sv_s.call("search", txt.substr(txt.find("search") + 7))
				if bool(s_res.get("ok", false)):
					var found: Array = s_res.get("resultats", [])
					if found.is_empty():
						_log("[snip] aucun snippet ne correspond.")
					else:
						_show_text_window("snippets - recherche", "\n".join(PackedStringArray(found)))
						_log("[snip] " + str(found.size()) + " resultat(s).")
				else:
					_log("[snip] ERROR: " + str(s_res.get("error", "")))
			elif parts.size() >= 2:
				var sv_g: RefCounted = load(sv_path).new()
				var g_res: Dictionary = sv_g.call("get_snippet", txt.substr(txt.find("snip") + 5))
				if bool(g_res.get("ok", false)):
					var sn: Dictionary = g_res.get("snippet", {})
					var sn_rep: String = "[" + str(sn.get("nom", "")) + "] tags : " + ",".join(PackedStringArray(sn.get("tags", []))) + " (" + str(sn.get("date", "")) + ")\n\n" + str(sn.get("code", ""))
					_show_text_window("snippet : " + str(sn.get("nom", "")), sn_rep)
				else:
					_log("[snip] ERROR: " + str(g_res.get("error", "")))
			else:
				var sv: RefCounted = load(sv_path).new()
				var sl: Dictionary = sv.call("list_all")
				var sl_rep: String = "bibliotheque de snippets\n"
				for it in sl.get("snippets", []):
					var itd: Dictionary = it
					sl_rep += "- " + str(itd.get("nom", "")) + " (" + str(int(itd.get("lignes", 0))) + " ligne(s), tags : " + ",".join(PackedStringArray(itd.get("tags", []))) + ")\n"
				if sl_rep.ends_with("bibliotheque de snippets\n"):
					sl_rep += "(coffre vide : TOOL snip_add nom=... tags=... + bloc de code)"
				_show_text_window("bibliotheque de snippets", sl_rep)
				_log("[snip] " + str(sl.get("snippets", []).size()) + " snippet(s).")
		"/hist":
			if cmd_hist == null:
				_log("[hist] module absent : executez build_mandelkraft_historykit.ps1.")
			elif parts.size() >= 2 and str(parts[1]).to_lower() == "clear":
				var hc_res: Dictionary = cmd_hist.call("clear")
				if bool(hc_res.get("ok", false)):
					_log("[hist] " + str(int(hc_res.get("effacees", 0))) + " entree(s) effacee(s).")
				else:
					_log("[hist] ERROR: " + str(hc_res.get("error", "")))
			else:
				var h_entries: Array = cmd_hist.call("list_entries")
				var h_rep: String = "historique des commandes (" + str(h_entries.size()) + " entree(s))\n"
				for he in h_entries:
					h_rep += "- " + str(he) + "\n"
				if h_entries.is_empty():
					h_rep += "(historique vide)"
				_show_text_window("historique des commandes", h_rep)
				_log("[hist] fleches haut/bas : naviguer, Tab : completer, /hist clear : vider.")
		"/store":
			var cs_node: Node = get_node_or_null("/root/CoreStore")
			if cs_node == null:
				_log("[store] module absent : executez build_mandelkraft_mandelkraft.ps1.")
			else:
				var st: Dictionary = cs_node.call("get_state")
				var s_rep: String = "etat global (" + str(st.size()) + " cle(s))\n"
				for k in st.keys():
					s_rep += "- " + str(k) + " = " + str(st[k]) + "\n"
				if st.is_empty():
					var etat: Dictionary = {"commande": txt, "onglet": onglet, "horodatage": Time.get_datetime_string_from_system(false, true)}
					s_rep += "(etat vide)"
				_show_text_window("etat global (CoreStore)", s_rep)
		"/undo":
			if undo_mgr == null:
				_log("[undo] module absent : executez build_mandelkraft_mandelkraft.ps1.")
			elif not bool(undo_mgr.call("can_undo")):
				_log("[undo] rien a annuler.")
			else:
				_log("[undo] annule : " + str(undo_mgr.call("undo")))
		"/redo":
			if undo_mgr == null:
				_log("[redo] module absent : executez build_mandelkraft_mandelkraft.ps1.")
			elif not bool(undo_mgr.call("can_redo")):
				_log("[redo] rien a retablir.")
			else:
				_log("[redo] retabli : " + str(undo_mgr.call("redo")))
		"/watch":
			if code_watch == null:
				_log("[watch] module absent : executez build_mandelkraft_mandelkraft.ps1.")
			elif parts.size() >= 2 and str(parts[1]).to_lower() == "off":
				watch_active = false
				watch_timer.stop()
				_log("[watch] surveillance arretree.")
			else:
				watch_snap = code_watch.call("snapshot", "res://")
				watch_active = true
				watch_timer.start()
				_log("[watch] surveillance des .gd activee (" + str(watch_snap.size()) + " fichier(s), verification toutes les 2 s).")
		"/detach":
			if dock_mgr == null:
				_log("[detach] module absent : executez build_mandelkraft_mandelkraft.ps1.")
			else:
				dw = dock_mgr.call("detach", agent_out.get_parent(), "console detachee", Vector2i(700, 420))
				if dw == null:
					_log("[detach] impossible (panneau deja detache).")
				else:
					add_child(dw)
					dw.close_requested.connect(_on_dock_close.bind(dw))
					dw.popup_centered()
					_log("[detach] console detachee : fermez la fenetre pour la rattacher.")
		"/tour":
			var tg_path: String = "res://addons/mandelkrafter/ai/ui/tour_guide.gd"
			if not ResourceLoader.exists(tg_path):
				_log("[tour] module absent : executez build_mandelkraft_helpkit.ps1, fusion v6.39.")
			else:
				_ensure_tab("apercu")
				_ensure_tab("export")
				_ensure_tab("mission")
				_ensure_tab("memoire")
				var steps: Array = [
					{"cible": prompt_edit, "titre": "barre de commande", "texte": "tapez un objectif de tache, ou une commande : /tests, /mission, /saga, /tour, /memhyg, /scaffold, /validate, /debug..."},
					{"cible": tabs.get_tab_control(_tab_index("agent")), "titre": "onglet agent", "texte": "console de l agent : planification, execution, flux du modele en direct (500 caracteres par tour), resultats des outils."},
					{"cible": tabs.get_tab_control(_tab_index("editeur")), "titre": "onglet editeur", "texte": "fichiers du projet a gauche, editeur avec coloration au centre, comparateur de differences cote a cote, verification headless."},
					{"cible": tabs.get_tab_control(_tab_index("apercu")), "titre": "onglet apercu", "texte": "shader canvas_item edite en direct avec rendu immediat."},
					{"cible": tabs.get_tab_control(_tab_index("export")), "titre": "onglet export", "texte": "cinq presets : windows, linux, web, macos et projet source (.zip)."},
					{"cible": tabs.get_tab_control(_tab_index("mission")), "titre": "onglet mission", "texte": "missions multi-agents : l architecte decoupe, les codeurs travaillent en parallele, le testeur valide. arbre des agents en temps reel."},
					{"cible": tabs.get_tab_control(_tab_index("memoire")), "titre": "onglet memoire", "texte": "souvenirs durables (user://ia/souvenirs/) et contexte permanent injecte au debut de chaque tache."},
					{"cible": progress_bar, "titre": "barre d etat", "texte": "progression de la tache et estimation de duree min / max / moyenne. menu Outils : toutes les commandes, menu Aide : documentation."}
				]
				var tg_script: GDScript = load(tg_path)
				var tg: Control = tg_script.new()
				var setup_res: Dictionary = tg.call("setup", self, steps)
				if bool(setup_res.get("ok", false)):
					add_child(tg)
					tg.call("start")
					tg.connect("tour_finished", _on_tour_finished)
					_log("[tour] visite guidee lancee (" + str(tg.call("step_count")) + " etapes).")
				else:
					tg.queue_free()
					_log("[tour] ERROR: " + str(setup_res.get("error", "")))
		"/boot":
			if boot == null:
				_log("[boot] module absent : executez build_mandelkraft_bootkit.ps1.")
			else:
				var echecs_boot: int = int(boot.call("run"))
				_log("[boot] sequence de demarrage : " + str(int(boot.call("step_count"))) + " etapes, " + str(echecs_boot) + " echec(s).")
				_show_text_window("sequence de demarrage", str(boot.call("get_report")))
		"/telem":
			if tele == null:
				_log("[telem] module absent : executez build_mandelkraft_telemkit.ps1.")
			else:
				tele.call("record", "fps", float(Engine.get_frames_per_second()))
				_show_text_window("telemetrie", str(tele.call("report")))
				_log("[telem] instantane affiche (" + str(int(tele.call("count", "fps"))) + " echantillon(s) fps).")
		"/assets":
			var al_path: String = "res://addons/mandelkrafter/ai/tools/asset_linker.gd"
			if not ResourceLoader.exists(al_path):
				_log("[assets] module absent : executez build_mandelkraft_imagekit.ps1.")
			else:
				var al: RefCounted = load(al_path).new()
				var proj_as: String = "projet_courant"
				if parts.size() > 1:
					proj_as = str(parts[1])
				var liste_as: Array = al.call("list_assets", proj_as)
				var rep_as: String = "actifs de " + proj_as + " (" + str((liste_as as Array).size()) + ") :\n"
				for e_as in liste_as:
					var ed_as: Dictionary = e_as
					rep_as += "- " + str(ed_as.get("nom", "?")) + " -> " + str(ed_as.get("fichier", "?")) + " (empreinte " + str(ed_as.get("empreinte", "")).substr(0, 12) + "...)\n"
				_show_text_window("actifs du workspace", rep_as)
				_log("[assets] " + str((liste_as as Array).size()) + " actif(s) listes pour " + proj_as + ".")
		"/proof":
			if proof == null:
				_log("[proof] module absent : executez build_mandelkraft_rollbackkit.ps1.")
			else:
				var s_pf: Dictionary = proof.call("stats")
				var rep_pf: String = "boucle de preuve\nessais : " + str(int(s_pf.get("essais", 0))) + "\nprouvees : " + str(int(s_pf.get("prouvees", 0))) + "\nechecs : " + str(int(s_pf.get("echecs", 0))) + "\nen alternative (3 echecs identiques) : " + str(int(s_pf.get("en_alternative", 0))) + "\n"
				var h_pf: Array = proof.call("history")
				var from_pf: int = maxi(0, (h_pf as Array).size() - 12)
				var i_pf: int = from_pf
				while i_pf < (h_pf as Array).size():
					var e_pf: Dictionary = h_pf[i_pf]
					var etat_pf: String = "OK"
					if not bool(e_pf.get("ok", false)):
						etat_pf = "ECHEC"
					rep_pf += "- [" + etat_pf + "] " + str(e_pf.get("empreinte", "?")).substr(0, 24) + " (" + str(e_pf.get("date", "?")) + ") " + str(e_pf.get("message", "")) + "\n"
					i_pf += 1
				_show_text_window("boucle de preuve", rep_pf)
				_log("[proof] " + str(int(s_pf.get("essais", 0))) + " essai(s), " + str(int(s_pf.get("en_alternative", 0))) + " empreinte(s) en alternative.")
		"/heart":
			if heart == null:
				_log("[heart] module absent : executez build_mandelkraft_healthkit.ps1.")
			else:
				var s_ht: Dictionary = heart.call("stats")
				var morts_ht: Array = heart.call("dead_peers")
				var rep_ht: String = "battement de coeur reseau\npairs surveilles : " + str(int(s_ht.get("pairs", 0))) + "\nvivants : " + str(int(s_ht.get("vivants", 0))) + "\nmorts : " + str(int(s_ht.get("morts", 0))) + "\ndelai de rupture : " + str(int(s_ht.get("timeout_ms", 0))) + " ms\n"
				if not (morts_ht as Array).is_empty():
					rep_ht += "ALERTE : pairs muets (sauvegarde des etats conseillee, /session save) : " + ", ".join(morts_ht) + "\n"
				_show_text_window("battement de coeur", rep_ht)
				_log("[heart] " + str(int(s_ht.get("pairs", 0))) + " pair(s) surveille(s), " + str(int(s_ht.get("morts", 0))) + " mort(s).")
		"/prompts":
			if prompts == null:
				_log("[prompts] module absent : executez build_mandelkraft_promptkit.ps1.")
			else:
				var liste_pr: Array = prompts.call("list_roles")
				var rep_pr: String = "bibliotheque de prompts versionnes (" + str((liste_pr as Array).size()) + " role(s)) :\n"
				for e_pr in liste_pr:
					var ed_pr: Dictionary = e_pr
					rep_pr += "- " + str(ed_pr.get("role", "?")) + " v" + str(int(ed_pr.get("version", 0))) + " (" + str(int(ed_pr.get("taille", 0))) + " car, " + str(ed_pr.get("date", "?")) + ")\n"
				_show_text_window("prompts versionnes", rep_pr)
				_log("[prompts] " + str((liste_pr as Array).size()) + " role(s) versionne(s).")
		"/tools":
			var tr_path: String = "res://addons/mandelkrafter/ai/core/tool_registry.gd"
			if not ResourceLoader.exists(tr_path):
				_log("[tools] module absent : executez build_mandelkraft_toolregistry.ps1.")
			else:
				var tr: RefCounted = load(tr_path).call("shared")
				_show_text_window("registre des outils", str(tr.call("catalog_for_prompt")))
				_log("[tools] catalogue affiche (" + str(int(tr.call("count"))) + " outil(s)).")
		"/vault":
			var ck_path: String = "res://addons/mandelkrafter/ai/core/crypto_kit.gd"
			if not ResourceLoader.exists(ck_path):
				_log("[vault] module absent : executez build_mandelkraft_cryptkit.ps1.")
			else:
				var ck: RefCounted = load(ck_path).call("shared")
				var noms_vk: Array = ck.call("list_secrets")
				var rep_vk: String = "coffre chiffre (AES 256, user://ia/vault/) : " + str((noms_vk as Array).size()) + " secret(s)\n"
				for n_vk in noms_vk:
					rep_vk += "- " + str(n_vk) + "\n"
				rep_vk += "les valeurs ne sont jamais stockees ni affichees en clair."
				_show_text_window("coffre chiffre", rep_vk)
				_log("[vault] " + str((noms_vk as Array).size()) + " secret(s) dans le coffre.")
		"/bench":
			if bench == null:
				_log("[bench] module absent : executez build_mandelkraft_perf.ps1.")
			elif parts.size() >= 2:
				var nom_bn: String = parts[1]
				var r_bn: Dictionary = bench.call("run", nom_bn)
				if not bool(r_bn.get("ok", false)):
					_log("[bench] ERROR: " + str(r_bn.get("error", "")))
				else:
					_show_text_window("banc de performances", str(bench.call("report")))
					_log("[bench] " + nom_bn + " : moy " + str(r_bn.get("moy_us", 0.0)) + " us.")
			else:
				_show_text_window("banc de performances", str(bench.call("report")))
				_log("[bench] rapport affiche (" + str(int(bench.call("count"))) + " banc(s) enregistre(s)).")
		"/theme":
			var tm2_path: String = "res://addons/mandelkrafter/ai/ui/theme_manager.gd"
			if not ResourceLoader.exists(tm2_path):
				_log("[theme] module absent : executez build_mandelkraft_themekit.ps1.")
			elif parts.size() < 2:
				var tm2: RefCounted = load(tm2_path).call("shared")
				_log("[theme] themes disponibles : " + ", ".join(tm2.call("list_themes")) + " (usage : /theme <nom>)")
			else:
				var tm3: RefCounted = load(tm2_path).call("shared")
				var r_th2: Dictionary = tm3.call("apply", self, parts[1])
				if not bool(r_th2.get("ok", false)):
					_log("[theme] ERROR: " + str(r_th2.get("error", "")))
				else:
					var pk2_path: String = "res://addons/mandelkrafter/ai/core/prefs_kit.gd"
					if ResourceLoader.exists(pk2_path):
						var pk2: RefCounted = load(pk2_path).new()
						pk2.call("save_prefs", {"theme": parts[1]})
					_log("[theme] theme " + parts[1] + " applique et persiste dans les preferences.")
		"/doc":
			var de2_path: String = "res://addons/mandelkrafter/ai/tools/doc_extractor.gd"
			if not ResourceLoader.exists(de2_path):
				_log("[doc] module absent : executez build_mandelkraft_docgenkit.ps1.")
			else:
				var de2: RefCounted = load(de2_path).new()
				var racine_doc: String = "res://addons/mandelkrafter/ai"
				if parts.size() >= 2:
					racine_doc = parts[1]
				var r_doc: Dictionary = de2.call("extract_dir", racine_doc, 4)
				if not bool(r_doc.get("ok", false)):
					_log("[doc] ERROR: " + str(r_doc.get("error", "")))
				else:
					var docs_doc: Dictionary = r_doc.get("docs", {})
					var rep_doc: String = "documentation extraite : " + str(int(r_doc.get("fichiers", 0))) + " fichier(s)\n"
					for ch_doc in docs_doc:
						var dd_doc: Dictionary = docs_doc[ch_doc]
						var noms_md: Array = dd_doc.get("methodes", [])
						rep_doc += "- " + str(ch_doc) + " : " + str(dd_doc.get("classe", "(sans classe)")) + ", " + str((noms_md as Array).size()) + " methode(s)\n"
					_show_text_window("documentation des scripts", rep_doc)
					_log("[doc] " + str(int(r_doc.get("fichiers", 0))) + " fichier(s) documente(s).")
		"/purge":
			var bp2_path: String = "res://addons/mandelkrafter/ai/tools/bak_purger.gd"
			if not ResourceLoader.exists(bp2_path):
				_log("[purge] module absent : executez build_mandelkraft_memkit.ps1.")
			else:
				var bp2: RefCounted = load(bp2_path).new()
				var age_pu: int = 86400
				if parts.size() >= 2:
					age_pu = clampi(int(parts[1]), 0, 8760) * 3600
				var r1_pu: Dictionary = bp2.call("purge_older_than", "res://", age_pu, false)
				var r2_pu: Dictionary = bp2.call("purge_older_than", "user://ia", age_pu, false)
				var rep_pu: String = "purge des sauvegardes .bak (age > " + str(age_pu / 3600) + " h)\n"
				rep_pu += "res:// : " + str((r1_pu.get("purges", []) as Array).size()) + " purge(s), " + str(int(r1_pu.get("liberes", 0))) + " octets\n"
				rep_pu += "user://ia : " + str((r2_pu.get("purges", []) as Array).size()) + " purge(s), " + str(int(r2_pu.get("liberes", 0))) + " octets\n"
				_show_text_window("purge des sauvegardes", rep_pu)
				_log("[purge] " + str((r1_pu.get("purges", []) as Array).size() + (r2_pu.get("purges", []) as Array).size()) + " sauvegarde(s) purgee(s).")
		"/iso":
			var wg2_path: String = "res://addons/mandelkrafter/ai/core/workspace_guard.gd"
			if not ResourceLoader.exists(wg2_path):
				_log("[iso] module absent : executez build_mandelkraft_multiagent.ps1.")
			elif parts.size() < 3:
				_log("usage : /iso <mission> <chemin> (verifie le confinement strict du sandbox de mission)")
			else:
				var wg2: RefCounted = load(wg2_path).new()
				var r_iso: Dictionary = wg2.call("check_write", parts[1], parts[2])
				if not bool(r_iso.get("ok", false)):
					_log("[iso] REFUS : " + str(r_iso.get("error", "")))
				else:
					_log("[iso] chemin confine : " + str(r_iso.get("chemin", "")))
		"/webhook":
			var hw3_path: String = "res://addons/mandelkrafter/ai/net/health_webhook.gd"
			if not ResourceLoader.exists(hw3_path):
				_log("[webhook] module absent : executez build_mandelkraft_notifykit.ps1.")
			else:
				var hw3: RefCounted = load(hw3_path).call("shared")
				if parts.size() >= 5 and parts[1] == "add":
					var events_wh: Array = parts[4].split(",", false)
					var r_wh: Dictionary = hw3.call("register", parts[2], parts[3], events_wh)
					if not bool(r_wh.get("ok", false)):
						_log("[webhook] ERROR: " + str(r_wh.get("error", "")))
					else:
						_log("[webhook] " + parts[2] + " abonne avec succes.")
				elif parts.size() >= 3 and parts[1] == "notify":
					var res_wh: Array = hw3.call("notify", parts[2], {"origine": "interface"})
					_log("[webhook] " + str((res_wh as Array).size()) + " notification(s) pour " + parts[2] + ".")
				else:
					var noms_wh: Array = hw3.call("list_webhooks")
					var rep_wh: String = "webhooks de sante des deploiements (" + str((noms_wh as Array).size()) + ")\n"
					for n_wh in noms_wh:
						rep_wh += "- " + str(n_wh) + "\n"
					rep_wh += "usage : /webhook add <nom> <url> <events> | /webhook notify <evenement>"
					_show_text_window("webhooks de sante", rep_wh)
					_log("[webhook] " + str((noms_wh as Array).size()) + " webhook(s) enregistre(s).")
		"/lint":
			## v6.24 : analyse statique d un script (monolithe lintkit).
			var gl2_path: String = "res://addons/mandelkrafter/ai/tools/gd_linter.gd"
			if not ResourceLoader.exists(gl2_path):
				_log("[lint] module absent : executez build_mandelkraft_analysekit.ps1.")
			else:
				var gl2: RefCounted = load(gl2_path).new()
				var cible_gl: String = ""
				if parts.size() >= 2:
					cible_gl = parts[1]
				if cible_gl == "":
					var r_dir_gl: Dictionary = gl2.call("lint_dir", "res://addons/mandelkrafter/ai", 6)
					_show_text_window("analyse statique addons/mandelkrafter/ai", str(gl2.call("report", r_dir_gl)))
					_log("[lint] " + str(int(r_dir_gl.get("problemes", 0))) + " probleme(s) sur " + str(int(r_dir_gl.get("fichiers", 0))) + " fichier(s).")
				else:
					var chemin_gl2: String = cible_gl
					if not chemin_gl2.begins_with("res://") and not chemin_gl2.begins_with("user://"):
						chemin_gl2 = "res://" + chemin_gl2
					var r_gl2: Dictionary = gl2.call("lint_file", chemin_gl2)
					_show_text_window("analyse statique : " + chemin_gl2, str(gl2.call("report", r_gl2)))
					if bool(r_gl2.get("ok", false)):
						_log("[lint] " + str((r_gl2.get("problemes", []) as Array).size()) + " probleme(s) dans " + chemin_gl2)
					else:
						_log("[lint] ERROR: " + str(r_gl2.get("error", "")))
		"/tokens":
			## v6.24 : estimation du budget de contexte (monolithe tokenkit).
			if budget_ctx == null:
				_log("[tokens] module absent : executez build_mandelkraft_budgetkit.ps1.")
			elif parts.size() < 2:
				_show_text_window("budget de contexte", str(budget_ctx.call("report")))
			else:
				var texte_tk2: String = txt.substr(8).strip_edges()
				var nb_tk2: int = int(budget_ctx.call("estimate_tokens", texte_tk2))
				var fit_tk2: Dictionary = budget_ctx.call("fit_prompt", texte_tk2, 4096)
				var marque_tk2: String = "tient dans le budget 4096"
				if bool(fit_tk2.get("tronque", false)):
					marque_tk2 = "DEPASSE le budget 4096 (troncature par blocs conseillee)"
				_log("[tokens] environ " + str(nb_tk2) + " token(s) : " + marque_tk2)
		"/vram":
			## v6.24 : budget VRAM des modeles locaux (monolithe budgetkit).
			var vb2_path: String = "res://addons/mandelkrafter/ai/core/vram_budget.gd"
			if not ResourceLoader.exists(vb2_path):
				_log("[vram] module absent : executez build_mandelkraft_budgetkit.ps1.")
			else:
				var vb2: RefCounted = load(vb2_path).new()
				vb2.call("register", "qwen2.5-coder:1.5b", 1.5, 4)
				vb2.call("register", "qwen2.5-coder:3b", 3.0, 4)
				vb2.call("register", "qwen2.5-coder:7b", 7.0, 8)
				_show_text_window("budget VRAM des modeles locaux", str(vb2.call("report", 2048)))
				_log("[vram] estimation pour une carte video de 2 Go (budget 1840 Mo).")
		"/ast":
			## v6.25 : analyse structurelle (arbre d indentations) d un script
			## GDScript avant ecriture (monolithe astkit).
			var ast_u_path: String = "res://addons/mandelkrafter/ai/tools/ast_checker.gd"
			if not ResourceLoader.exists(ast_u_path):
				_log("[ast] module absent : executez build_mandelkraft_analysekit.ps1.")
			else:
				var cible_ast: String = txt.substr(5).strip_edges()
				if cible_ast == "":
					_log("usage : /ast <res://chemin/fichier.gd>")
				else:
					var ast_u: RefCounted = load(ast_u_path).new()
					var r_ast_u: Dictionary = ast_u.call("check_file", cible_ast)
					_show_text_window("analyse structurelle : " + cible_ast, str(ast_u.call("report", r_ast_u)))
		"/history":
			## v6.26 : versions horodatees d un fichier (monolithe historykit).
			var hk_path: String = "res://addons/mandelkrafter/ai/tools/history_store.gd"
			if not ResourceLoader.exists(hk_path):
				_log("[history] module absent : executez build_mandelkraft_historykit.ps1.")
			else:
				var cible_hk: String = txt.substr(9).strip_edges()
				if cible_hk == "":
					_log("usage : /history <res://chemin/fichier>")
				else:
					var hk: RefCounted = load(hk_path).new()
					var hk_versions: Array = hk.call("list_versions", cible_hk)
					if hk_versions.is_empty():
						_log("[history] aucune version enregistree pour " + cible_hk + ".")
					else:
						var hk_lignes: Array = []
						for hv in hk_versions:
							var hvd: Dictionary = hv as Dictionary
							hk_lignes.append(str(int(hvd.get("horodatage", 0))) + " (" + str(int(hvd.get("taille", 0))) + " octets)")
						_log("[history] " + str(hk_versions.size()) + " version(s) : " + ", ".join(hk_lignes))
		"/csv":
			## v6.26 : parse CSV machine a etats (monolithe csvkit).
			var ck_u_path: String = "res://addons/mandelkrafter/ai/tools/csv_kit.gd"
			if not ResourceLoader.exists(ck_u_path):
				_log("[csv] module absent : executez build_mandelkraft_csvkit.ps1.")
			elif parts.size() < 2:
				_log("usage : /csv <res://chemin/fichier.csv> [delimiteur]")
			else:
				var ck_u: RefCounted = load(ck_u_path).new()
				var ck_f: FileAccess = FileAccess.open(str(parts[1]), FileAccess.READ)
				if ck_f == null:
					_log("[csv] fichier illisible : " + str(parts[1]))
				else:
					var ck_delim_u: String = ","
					if parts.size() > 2:
						ck_delim_u = str(parts[2])
					var ck_r_u: Dictionary = ck_u.call("parse", ck_f.get_as_text(), ck_delim_u)
					ck_f.close()
					if bool(ck_r_u.get("ok", false)):
						_log("[csv] " + str(int(ck_r_u.get("nb_lignes", 0))) + " ligne(s) parsees.")
						_show_text_window("csv : " + str(parts[1]), JSON.stringify(ck_r_u.get("lignes", [])))
					else:
						_log("[csv] ERROR: " + str(ck_r_u.get("error", "")))
		"/quota":
			## v6.26 : quotas d appels fenetre glissante (monolithe quotakit).
			var ql_u_path: String = "res://addons/mandelkrafter/ai/core/rate_limiter.gd"
			if not ResourceLoader.exists(ql_u_path):
				_log("[quota] module absent : executez build_mandelkraft_routerkit.ps1.")
			else:
				var ql_u: RefCounted = load(ql_u_path).new()
				var ql_cats: Array = ql_u.call("categories")
				if ql_cats.is_empty():
					_log("[quota] aucune categorie configuree (les modules enregistrent leurs quotas a l usage).")
				else:
					var ql_lignes: Array = []
					for qc in ql_cats:
						var qcd: Dictionary = ql_u.call("usage", str(qc))
						ql_lignes.append(str(qc) + " : minute " + str(int(qcd.get("minute", 0))) + "/" + str(int(qcd.get("max_minute", 0))) + ", heure " + str(int(qcd.get("heure", 0))) + "/" + str(int(qcd.get("max_heure", 0))))
					_show_text_window("quotas d appels", "\n".join(ql_lignes))
		"/marks":
			## v6.26 : signets annotes (monolithe bookmarkkit).
			var bm_u_path: String = "res://addons/mandelkrafter/ai/core/bookmark_store.gd"
			if not ResourceLoader.exists(bm_u_path):
				_log("[marks] module absent : executez build_mandelkraft_promptkit.ps1.")
			else:
				var bm_u: RefCounted = load(bm_u_path).new()
				var bm_items: Array = bm_u.call("list_all")
				if bm_items.is_empty():
					_log("[marks] aucun signet. TOOL bookmark_add pour en creer.")
				else:
					var bm_lignes: Array = []
					for bi in bm_items:
						var bid: Dictionary = bi as Dictionary
						bm_lignes.append(str(bid.get("chemin", "")) + ":" + str(int(bid.get("ligne", 0))) + " - " + str(bid.get("note", "")))
					_show_text_window("signets (" + str(bm_items.size()) + ")", "\n".join(bm_lignes))
		"/metrics":
			## v6.26 : metriques d activite de l IDE (monolithe telemkit, fusion v6.33).
			var ms_u_path: String = "res://addons/mandelkrafter/ai/core/metrics_store.gd"
			if not ResourceLoader.exists(ms_u_path):
				_log("[metrics] module absent : executez build_mandelkraft_telemkit.ps1.")
			else:
				var ms_u: RefCounted = load(ms_u_path).new()
				ms_u.call("reload")
				var ms_txt: String = str(ms_u.call("report"))
				_log("[metrics] " + ms_txt.replace(" ; ", " | "))
				_show_text_window("metriques d activite", ms_txt)
		"/schema":
			## v6.27 : validation de schemas JSON (monolithe schemakit).
			var sk_u_path: String = "res://addons/mandelkrafter/ai/tools/json_schema.gd"
			if not ResourceLoader.exists(sk_u_path):
				_log("[schema] module absent : executez build_mandelkraft_validator.ps1.")
			else:
				var sk_u: RefCounted = load(sk_u_path).new()
				var sk_txt: String = str(sk_u.call("report"))
				_log("[schema] " + sk_txt.replace(" ; ", " | "))
				_show_text_window("schemas json", sk_txt)
		"/fsm":
			## v6.27 : machine a etats finis des missions (monolithe fsmkit).
			var fk_u_path: String = "res://addons/mandelkrafter/ai/core/mission_fsm.gd"
			if not ResourceLoader.exists(fk_u_path):
				_log("[fsm] module absent : executez build_mandelkraft_missionkit.ps1.")
			else:
				var fk_u: RefCounted = load(fk_u_path).new()
				var fk_txt: String = str(fk_u.call("report"))
				_log("[fsm] " + fk_txt.replace(" ; ", " | "))
				var fk_h: Array = fk_u.call("history")
				var fk_lignes: Array = []
				for fh in fk_h:
					var fhd: Dictionary = fh as Dictionary
					fk_lignes.append(str(fhd.get("de", "")) + " -> " + str(fhd.get("vers", "")) + " (" + str(fhd.get("mission", "")) + ")")
				_show_text_window("etats de mission", fk_txt + "\n" + "\n".join(fk_lignes))
		"/build":
			## v6.27 : builds de production headless (monolithe buildkit).
			var bk_u_path: String = "res://addons/mandelkrafter/ai/tools/export_runner.gd"
			if not ResourceLoader.exists(bk_u_path):
				_log("[build] module absent : executez build_mandelkraft_buildkit.ps1.")
			else:
				var bk_u: RefCounted = load(bk_u_path).new()
				if parts.size() > 2:
					_log("[build] build headless en cours (bloquant, quelques minutes)...")
					var bk_r: Dictionary = bk_u.call("build_release", str(parts[1]), str(parts[2]))
					if bool(bk_r.get("ok", false)):
						_log("[build] OK : " + str(bk_r.get("chemin", "")) + " (" + str(int(bk_r.get("octets", 0))) + " octets, " + str(int(bk_r.get("duree_s", 0))) + " s)")
					else:
						_log("[build] ERROR: " + str(bk_r.get("error", "")))
				else:
					var bk_lp: Dictionary = bk_u.call("list_presets")
					if bool(bk_lp.get("ok", false)):
						var bk_presets: Array = bk_lp.get("presets", []) as Array
						if bk_presets.is_empty():
							_log("[build] aucun preset dans export_presets.cfg.")
						else:
							_log("[build] presets : " + ", ".join(bk_presets))
							_log("usage : /build <preset> <fichier_destination>")
					else:
						_log("[build] ERROR: " + str(bk_lp.get("error", "")))
		"/imports":
			## v6.27 : cache des metadonnees d importation (monolithe importkit).
			var ik_u_path: String = "res://addons/mandelkrafter/ai/tools/import_cache.gd"
			if not ResourceLoader.exists(ik_u_path):
				_log("[imports] module absent : executez build_mandelkraft_importkit.ps1.")
			else:
				var ik_u: RefCounted = load(ik_u_path).new()
				ik_u.call("reload")
				var ik_txt: String = str(ik_u.call("report"))
				_log("[imports] " + ik_txt.replace(" ; ", " | "))
				var ik_stale: Array = ik_u.call("stale")
				if ik_stale.is_empty():
					_log("[imports] cache synchronise avec le disque.")
				else:
					_log("[imports] " + str(ik_stale.size()) + " ressource(s) desynchronisee(s) ; TOOL import_scan pour resynchroniser.")
				_show_text_window("cache d importation", ik_txt)
		"/crash":
			## v6.27 : garde d etat critique (monolithe crashkit).
			var ck2_u_path: String = "res://addons/mandelkrafter/ai/core/crash_shield.gd"
			if not ResourceLoader.exists(ck2_u_path):
				_log("[crash] module absent : executez build_mandelkraft_crashkit.ps1.")
			else:
				var ck2_u: RefCounted = load(ck2_u_path).new()
				var ck2_txt: String = str(ck2_u.call("report"))
				_log("[crash] " + ck2_txt.replace(" ; ", " | "))
				var ck2_anos: Array = ck2_u.call("anomalies")
				var ck2_lignes: Array = [ck2_txt]
				for ca in ck2_anos:
					var cad: Dictionary = ca as Dictionary
					ck2_lignes.append("[" + str(cad.get("type", "")) + "] " + str(cad.get("detail", "")))
				_show_text_window("etat critique", "\n".join(ck2_lignes))
		"/env":
			## v6.28 : diagnostic d environnement (module debug depuis v6.39).
			var ec_u_path: String = "res://addons/mandelkrafter/ai/tools/env_check.gd"
			if not ResourceLoader.exists(ec_u_path):
				_log("[env] module absent : executez build_mandelkraft_debug.ps1, fusion v6.39.")
			else:
				var ec_u: RefCounted = load(ec_u_path).new()
				_log("[env] diagnostic en cours...")
				var ec_r: Dictionary = ec_u.call("run_all")
				var ec_txt: String = str(ec_u.call("report", ec_r))
				if not bool(ec_r.get("ok", false)):
					_log("[env] ERROR: " + str(int(ec_r.get("echecs", 0))) + " verification(s) en echec.")
				else:
					_log("[env] environnement sain (" + str((ec_r.get("checks", []) as Array).size()) + " verifications).")
				_show_text_window("environnement", ec_txt)
		"/pack":
			## v6.28 : empaquetage ZIP d un dossier (monolithe packmod).
			var pk_u_path: String = "res://addons/mandelkrafter/ai/tools/mod_packer.gd"
			if not ResourceLoader.exists(pk_u_path):
				_log("[pack] module absent : executez build_mandelkraft_buildkit.ps1.")
			elif parts.size() < 4:
				_log("[pack] usage : /pack <dossier_source> <archive.zip> <nom_mod>")
			else:
				var pk_u: RefCounted = load(pk_u_path).new()
				var pk_r: Dictionary = pk_u.call("pack", str(parts[1]), str(parts[2]), str(parts[3]))
				if bool(pk_r.get("ok", false)):
					_log("[pack] OK : " + str(parts[2]) + " (" + str(int(pk_r.get("fichiers", 0))) + " fichiers, " + str(int(pk_r.get("octets", 0))) + " octets, integrite verifiee).")
				else:
					_log("[pack] ERROR: " + str(pk_r.get("error", "")))
		"/rollback":
			## v6.28 : instantanes et retour arriere (monolithe rollbackkit).
			var rb_u_path: String = "res://addons/mandelkrafter/ai/core/rollback_store.gd"
			if not ResourceLoader.exists(rb_u_path):
				_log("[rollback] module absent : executez build_mandelkraft_rollbackkit.ps1.")
			else:
				var rb_u: RefCounted = load(rb_u_path).new()
				var rb_txt: String = str(rb_u.call("report"))
				_log("[rollback] " + rb_txt.replace(" ; ", " | "))
				_log("[rollback] usage agent : TOOL rollback_snapshot chemin=<fichier> AVANT modification, rollback_restore apres 3 essais en echec.")
				_show_text_window("rollback", rb_txt)
		"/shaders":
			## v6.28 : pre-compilation des shaders (monolithe shaderwarm).
			var sw_u_path: String = "res://addons/mandelkrafter/ai/tools/shader_warm.gd"
			if not ResourceLoader.exists(sw_u_path):
				_log("[shaders] module absent : executez build_mandelkraft_perf.ps1.")
			else:
				var sw_u: RefCounted = load(sw_u_path).new()
				var sw_r: Dictionary = sw_u.call("warm_sync")
				if not bool(sw_r.get("ok", false)):
					_log("[shaders] ERROR: " + str(sw_r.get("error", "")))
				else:
					_log("[shaders] OK : " + str(int(sw_r.get("charges", 0))) + " shader(s) pre-compile(s).")
				_show_text_window("shaders", str(sw_u.call("report")))
		"/accounts":
			## v6.28 : comptes multi-utilisateurs du hub ENet (monolithe netkit).
			var ac_u_path: String = "res://addons/mandelkrafter/ai/net/account_store.gd"
			if not ResourceLoader.exists(ac_u_path):
				_log("[accounts] module absent : executez build_mandelkraft_accountkit.ps1.")
			else:
				var ac_u: RefCounted = load(ac_u_path).new()
				var ac_liste: Array = ac_u.call("list_accounts")
				var ac_lignes: Array = [str(int(ac_u.call("count"))) + " compte(s) enregistre(s) ; jamais de mot de passe en clair sur disque (sel + empreinte salee)."]
				for a in ac_liste:
					ac_lignes.append("- " + str(a))
				_log("[accounts] " + str(ac_lignes.size() - 1) + " compte(s) liste(s).")
				_show_text_window("comptes reseau", "\n".join(ac_lignes))
		"/notif":
			## v6.29 : notifications priorisees (monolithe notifykit).
			var nt_u_path: String = "res://addons/mandelkrafter/ai/core/notification_center.gd"
			if not ResourceLoader.exists(nt_u_path):
				_log("[notif] module absent : executez build_mandelkraft_notifykit.ps1.")
			else:
				var nt_u: RefCounted = load(nt_u_path).new()
				var nt_rep: String = str(nt_u.call("report"))
				_log("[notif] " + nt_rep.replace("\n", " | "))
				var nt_lignes: Array = [nt_rep]
				var nt_items: Array = nt_u.call("list")
				for n in nt_items:
					var nd: Dictionary = n
					var lu: String = "lu" if bool(nd.get("lue", false)) else "NON LU"
					nt_lignes.append("#" + str(int(nd.get("id", 0))) + " [" + str(nd.get("priorite", "")) + "/" + lu + "] " + str(nd.get("titre", "")) + " : " + str(nd.get("detail", "")))
				_show_text_window("notifications", "\n".join(nt_lignes))
		"/keys":
			## v6.29 : raccourcis clavier reassignables (monolithe themekit, fusion v6.33).
			var kb_u_path: String = "res://addons/mandelkrafter/ai/ui/shortcut_hub.gd"
			if not ResourceLoader.exists(kb_u_path):
				_log("[keys] module absent : executez build_mandelkraft_themekit.ps1.")
			else:
				var kb_u: RefCounted = load(kb_u_path).new()
				if parts.size() >= 3:
					var kb_r: Dictionary = kb_u.call("bind", str(parts[1]).to_lower(), str(parts[2]))
					if bool(kb_r.get("ok", false)):
						_log("[keys] " + str(parts[1]).to_lower() + " = " + str(kb_r.get("raccourci", "")) + " affecte.")
					else:
						_log("[keys] ERROR: " + str(kb_r.get("error", "")))
					var kb_rep2: String = str(kb_u.call("report"))
					_show_text_window("raccourcis clavier", kb_rep2)
				else:
					var kb_rep: String = str(kb_u.call("report"))
					_log("[keys] " + kb_rep.replace("\n", " | "))
					_show_text_window("raccourcis clavier", kb_rep + "\n\nreassigner : /keys <action> <raccourci> (ex : /keys exporter Ctrl+Alt+E) ; un raccourci ne peut servir qu une seule action (conflit refuse).")
		"/fmt":
			## v6.30 : formattage GDScript (monolithe fmtkit).
			var fm_u_path: String = "res://addons/mandelkrafter/ai/tools/gd_formatter.gd"
			if not ResourceLoader.exists(fm_u_path):
				_log("[fmt] module absent : executez build_mandelkraft_fmtkit.ps1.")
			elif parts.size() < 2:
				_log("usage : /fmt <fichier.gd> (formate le fichier : indentation en tabulations, fins de ligne, lignes vides, fin de fichier) ; /fmt dir <dossier> pour un dossier complet")
			else:
				var fm_u: RefCounted = load(fm_u_path).new()
				if str(parts[1]) == "dir":
					var cible_dir: String = "res://addons/mandelkrafter"
					if parts.size() > 2:
						cible_dir = str(parts[2])
					var rd: Dictionary = fm_u.call("format_dir", cible_dir, 4)
					_log("[fmt] " + str(fm_u.call("report", rd)))
				else:
					var rf: Dictionary = fm_u.call("format_file", str(parts[1]))
					if bool(rf.get("ok", false)):
						_log("[fmt] " + str(fm_u.call("report", rf)))
					else:
						_log("[fmt] ERROR: " + str(rf.get("error", "")))
		"/docgen":
			## v6.30 : documentation generee (monolithe docgenkit).
			var dg_u_path: String = "res://addons/mandelkrafter/ai/tools/doc_gen.gd"
			if not ResourceLoader.exists(dg_u_path):
				_log("[docgen] module absent : executez build_mandelkraft_docgenkit.ps1.")
			else:
				var dg_u: RefCounted = load(dg_u_path).new()
				var racine_dg: String = "res://addons/mandelkrafter"
				if parts.size() > 1:
					racine_dg = str(parts[1])
				var rg: Dictionary = dg_u.call("generate", racine_dg, "res://docs/api.md")
				if bool(rg.get("ok", false)):
					_log("[docgen] " + str(dg_u.call("report", rg)))
				else:
					_log("[docgen] ERROR: " + str(rg.get("error", "")))
		"/clip":
			## v6.30 : presse-papiers partage (monolithe clipkit).
			var cl_u_path: String = "res://addons/mandelkrafter/ai/core/clipboard_store.gd"
			if not ResourceLoader.exists(cl_u_path):
				_log("[clip] module absent : executez build_mandelkraft_clipkit.ps1.")
			else:
				var cl_u: RefCounted = load(cl_u_path).new()
				var cl_lignes: Array = [str(cl_u.call("report"))]
				var cl_items: Array = cl_u.call("list", 20)
				for e in cl_items:
					var ed: Dictionary = e
					var marque: String = ""
					if bool(ed.get("tronque", false)):
						marque = " [tronque]"
					cl_lignes.append("#" + str(int(ed.get("id", 0))) + marque + " " + str(ed.get("texte", "")).substr(0, 160).replace("\n", " / "))
				_log("[clip] " + str(cl_items.size()) + " bloc(s) recents affiches.")
				_show_text_window("presse-papiers", "\n".join(cl_lignes))
		"/changelog":
			## v6.31 : journal des livraisons (module journalkit depuis v6.39).
			var cg_u_path: String = "res://addons/mandelkrafter/ai/core/changelog_store.gd"
			if not ResourceLoader.exists(cg_u_path):
				_log("[changelog] module absent : executez build_mandelkraft_journalkit.ps1, fusion v6.39.")
			else:
				var cg_u: RefCounted = load(cg_u_path).new()
				cg_u.call("load")
				var cg_lignes: Array = [str(cg_u.call("report"))]
				var cg_items: Array = cg_u.call("list", "")
				var cg_n: int = 0
				for e in cg_items:
					if cg_n >= 20:
						break
					ed = e
					cg_lignes.append("[" + str(ed.get("version", "")) + "] " + str(ed.get("date", "")) + " " + str(ed.get("titre", "")))
					cg_n += 1
				_log("[changelog] " + str(cg_items.size()) + " entree(s) affichees.")
				_show_text_window("journal des livraisons", "\n".join(cg_lignes))
		"/mermaid":
			## v6.31 : export mermaid (monolithe mermaidkit).
			var me_u_path: String = "res://addons/mandelkrafter/ai/tools/mermaid_export.gd"
			if not ResourceLoader.exists(me_u_path):
				_log("[mermaid] module absent : executez build_mandelkraft_docgenkit.ps1.")
			else:
				var me_u: RefCounted = load(me_u_path).new()
				var me_r: Dictionary = me_u.call("from_bilan", {"total": 0, "passes": 0, "echecs": 0})
				_log("[mermaid] " + str(me_u.call("report", 3, 2)) + " : export vide affiche, TOOL mermaid_export pour un graphe complet.")
				_show_text_window("export mermaid", str(me_r.get("mermaid", "")))
		"/backoff":
			## v6.31 : replis exponentiels (monolithe routerkit, fusion v6.33).
			bk_u_path = "res://addons/mandelkrafter/ai/net/backoff_policy.gd"
			if not ResourceLoader.exists(bk_u_path):
				_log("[backoff] module absent : executez build_mandelkraft_routerkit.ps1.")
			else:
				bk_u = load(bk_u_path).new()
				var bk_plan: Array = bk_u.call("plan", 6, 500, 30000)
				var bk_txt: Array = [str(bk_u.call("report", 6, 500, 30000))]
				var bk_ligne: String = ""
				for d in bk_plan:
					bk_ligne = bk_ligne + str(int(d)) + " ms ; "
				bk_txt.append("delais : " + bk_ligne)
				bk_txt.append("usage : TOOL backoff_plan essais=<entier> [delai=<ms>] [plafond=<ms>]")
				_log("[backoff] plan par defaut affiche.")
				_show_text_window("replis reseau", "\n".join(bk_txt))
		"/backup":
			## v6.35 : sauvegardes horodatees avec rotation (monolithe backupkit).
			var bkp_path: String = "res://addons/mandelkrafter/ai/tools/backup_rotator.gd"
			if not ResourceLoader.exists(bkp_path):
				_log("[backup] module absent : executez build_mandelkraft_backupkit.ps1.")
			else:
				var bkp: RefCounted = load(bkp_path).new()
				var bkp_nom: String = "mandelkrafter"
				if parts.size() >= 2 and parts[1] == "list":
					if parts.size() >= 3:
						bkp_nom = str(parts[2])
					var bkp_liste: Array = bkp.call("list", bkp_nom)
					if bkp_liste.is_empty():
						_log("[backup] aucune sauvegarde pour " + bkp_nom + ".")
					else:
						_show_text_window("sauvegardes de " + bkp_nom, "\n".join(PackedStringArray(bkp_liste)))
				elif parts.size() >= 4 and parts[1] == "restore":
					var bkp_r: Dictionary = bkp.call("restore", bkp_nom, str(parts[2]), str(parts[3]))
					if bool(bkp_r.get("ok", false)):
						_log("[backup] snapshot " + str(parts[2]) + " restaure vers " + str(parts[3]) + ".")
					else:
						_log("[backup] ERROR: " + str(bkp_r.get("error", "")))
				else:
					var bkp_dossier: String = "res://"
					if parts.size() >= 2:
						bkp_dossier = str(parts[1])
					var bkp_s: Dictionary = bkp.call("snapshot", bkp_dossier, bkp_nom)
					if bool(bkp_s.get("ok", false)):
						_log("[backup] snapshot " + str(bkp_s.get("stamp", "")) + " cree (" + str(int(bkp_s.get("fichiers", 0))) + " fichiers).")
					else:
						_log("[backup] ERROR: " + str(bkp_s.get("error", "")))
		"/dirdiff":
			## v6.35 : comparaison de deux arborescences (monolithe dirkit).
			var dd_u_path: String = "res://addons/mandelkrafter/ai/tools/dir_compare.gd"
			if not ResourceLoader.exists(dd_u_path):
				_log("[dirdiff] module absent : executez build_mandelkraft_dirkit.ps1.")
			elif parts.size() < 3:
				_log("usage : /dirdiff <chemin_a> <chemin_b>")
			else:
				var dd_u: RefCounted = load(dd_u_path).new()
				var dd_res: Dictionary = dd_u.call("compare", str(parts[1]), str(parts[2]))
				if bool(dd_res.get("ok", false)):
					_show_text_window("comparaison " + str(parts[1]) + " / " + str(parts[2]), str(dd_u.call("report", dd_res)))
					_log("[dirdiff] comparaison terminee.")
				else:
					_log("[dirdiff] ERROR: " + str(dd_res.get("error", "")))
		"/journal":
			## v6.35 : journal de bord horodate avec tags (monolithe journalkit).
			var jr_path: String = "res://addons/mandelkrafter/ai/core/journal_store.gd"
			if not ResourceLoader.exists(jr_path):
				_log("[journal] module absent : executez build_mandelkraft_journalkit.ps1.")
			else:
				var jr: RefCounted = load(jr_path).new()
				if parts.size() >= 3 and parts[1] == "add":
					var jr_r: Dictionary = jr.call("add", " ".join(parts.slice(2)), "")
					if bool(jr_r.get("ok", false)):
						_log("[journal] entree #" + str(int(jr_r.get("id", 0))) + " journalisee.")
					else:
						_log("[journal] ERROR: " + str(jr_r.get("error", "")))
				else:
					var jr_vue: Array = []
					var jr_titre: String = "journal (10 dernieres entrees)"
					if parts.size() >= 3 and parts[1] == "tag":
						jr_vue = jr.call("by_tag", str(parts[2]))
						jr_titre = "journal tag " + str(parts[2])
					elif parts.size() >= 3 and parts[1] == "chercher":
						jr_vue = jr.call("search", str(parts[2]))
						jr_titre = "journal recherche " + str(parts[2])
					else:
						jr_vue = jr.call("list", 10)
					var jr_txt: Array = []
					for jr_ent in jr_vue:
						var jr_e: Dictionary = jr_ent
						jr_txt.append("#" + str(int(jr_e.get("id", 0))) + " " + str(jr_e.get("texte", "")))
					if jr_txt.is_empty():
						_log("[journal] aucune entree.")
					else:
						_show_text_window(jr_titre, "\n".join(PackedStringArray(jr_txt)))
		"/stats":
			## v6.35 : agregateur de mesures et percentiles (monolithe statkit).
			var st_path: String = "res://addons/mandelkrafter/ai/tools/stat_aggregator.gd"
			if not ResourceLoader.exists(st_path):
				_log("[stats] module absent : executez build_mandelkraft_statkit.ps1.")
			else:
				st = load(st_path).new()
				if parts.size() >= 4 and parts[1] == "rec":
					var st_r: Dictionary = st.call("record", str(parts[2]), float(str(parts[3])))
					if bool(st_r.get("ok", false)):
						_log("[stats] mesure " + str(parts[2]) + " = " + str(parts[3]) + " enregistree.")
					else:
						_log("[stats] ERROR: " + str(st_r.get("error", "")))
				else:
					var st_cle: String = ""
					if parts.size() >= 2:
						st_cle = str(parts[1])
					_show_text_window("statistiques", str(st.call("report", st_cle)))
					_log("[stats] rapport affiche.")
		"/tpl":
			## v6.35 : gabarits a variables (monolithe templatekit).
			var tp_path: String = "res://addons/mandelkrafter/ai/tools/template_store.gd"
			if not ResourceLoader.exists(tp_path):
				_log("[tpl] module absent : executez build_mandelkraft_templatekit.ps1.")
			else:
				var tp: RefCounted = load(tp_path).new()
				if parts.size() < 2:
					var tp_liste: Array = tp.call("list")
					if tp_liste.is_empty():
						_log("[tpl] aucun gabarit.")
					else:
						_show_text_window("gabarits", "\n".join(PackedStringArray(tp_liste)))
				else:
					var tp_dico: Dictionary = {}
					if parts.size() >= 3:
						for tp_paire in " ".join(parts.slice(2)).split(";", false):
							var tp_kv: PackedStringArray = str(tp_paire).split("=", true, 1)
							if tp_kv.size() == 2:
								tp_dico[tp_kv[0]] = tp_kv[1]
					var tp_r: Dictionary = tp.call("render", str(parts[1]), tp_dico)
					if bool(tp_r.get("ok", false)):
						_show_text_window("gabarit " + str(parts[1]), str(tp_r.get("texte", "")))
						_log("[tpl] rendu affiche.")
					else:
						_log("[tpl] ERROR: " + str(tp_r.get("error", "")))
		"/grep":
			## v6.36 : recherche regex multi-fichiers (monolithe grepkit).
			var gr_u_path: String = "res://addons/mandelkrafter/ai/tools/grep_engine.gd"
			if not ResourceLoader.exists(gr_u_path):
				_log("[grep] module absent : executez build_mandelkraft_grepkit.ps1.")
			elif parts.size() < 2:
				_log("usage : /grep <motif> [dossier]")
			else:
				var gr_u: RefCounted = load(gr_u_path).new()
				var gr_u_dossier: String = "res://"
				if parts.size() >= 3:
					gr_u_dossier = str(parts[2])
				var gr_u_r: Dictionary = gr_u.call("search", str(parts[1]), gr_u_dossier, false)
				if bool(gr_u_r.get("ok", false)):
					_show_text_window("recherche " + str(parts[1]), str(gr_u.call("report", gr_u_r)))
					_log("[grep] " + str(int(gr_u_r.get("total", 0))) + " correspondance(s).")
				else:
					_log("[grep] ERROR: " + str(gr_u_r.get("error", "")))
		"/todo":
			## v6.36 : marqueurs de travail en attente (monolithe todokit).
			var td_u_path: String = "res://addons/mandelkrafter/ai/tools/todo_scanner.gd"
			if not ResourceLoader.exists(td_u_path):
				_log("[todo] module absent : executez build_mandelkraft_todokit.ps1.")
			else:
				var td_u: RefCounted = load(td_u_path).new()
				var td_u_marque: String = ""
				if parts.size() >= 2:
					td_u_marque = str(parts[1]).to_upper()
				var td_u_r: Dictionary = td_u.call("scan", "res://", td_u_marque)
				if bool(td_u_r.get("ok", false)):
					_show_text_window("marqueurs de travail", str(td_u.call("report", td_u_r)))
					_log("[todo] " + str(int(td_u_r.get("total", 0))) + " marqueur(s).")
				else:
					_log("[todo] ERROR: " + str(td_u_r.get("error", "")))
		"/loc":
			## v6.36 : statistiques de lignes de code (monolithe loccountkit).
			var lc_u_path: String = "res://addons/mandelkrafter/ai/tools/loc_counter.gd"
			if not ResourceLoader.exists(lc_u_path):
				_log("[loc] module absent : executez build_mandelkraft_loccountkit.ps1.")
			else:
				var lc_u: RefCounted = load(lc_u_path).new()
				var lc_u_dossier: String = "res://"
				if parts.size() >= 2:
					lc_u_dossier = str(parts[1])
				var lc_u_r: Dictionary = lc_u.call("count", lc_u_dossier)
				if bool(lc_u_r.get("ok", false)):
					_show_text_window("statistiques de code", str(lc_u.call("report", lc_u_r)))
					_log("[loc] " + str(int(lc_u_r.get("total", 0))) + " lignes dans " + str(int(lc_u_r.get("fichiers", 0))) + " fichier(s).")
				else:
					_log("[loc] ERROR: " + str(lc_u_r.get("error", "")))
		"/quick":
			## v6.36 : ouverture rapide par fragment de nom (monolithe quickopenkit).
			var qk_u_path: String = "res://addons/mandelkrafter/ai/tools/quick_open.gd"
			if not ResourceLoader.exists(qk_u_path):
				_log("[quick] module absent : executez build_mandelkraft_quickopenkit.ps1.")
			elif parts.size() < 2:
				_log("usage : /quick <fragment> [dossier]")
			else:
				var qk_u: RefCounted = load(qk_u_path).new()
				var qk_u_dossier: String = "res://"
				if parts.size() >= 3:
					qk_u_dossier = str(parts[2])
				var qk_u_ix: Dictionary = qk_u.call("index", qk_u_dossier)
				if not bool(qk_u_ix.get("ok", false)):
					_log("[quick] ERROR: " + str(qk_u_ix.get("error", "")))
				else:
					var qk_u_r: Dictionary = qk_u.call("find", str(parts[1]))
					if bool(qk_u_r.get("ok", false)):
						_show_text_window("ouverture rapide", str(qk_u.call("report", qk_u_r)))
						_log("[quick] " + str(int(qk_u_r.get("resultats", []).size())) + " chemin(s) proposes.")
					else:
						_log("[quick] ERROR: " + str(qk_u_r.get("error", "")))
		"/alias":
			## v6.36 : alias de commandes (monolithe aliaskit).
			var al_u_path: String = "res://addons/mandelkrafter/ai/core/alias_store.gd"
			if not ResourceLoader.exists(al_u_path):
				_log("[alias] module absent : executez build_mandelkraft_aliaskit.ps1.")
			elif parts.size() >= 3:
				var al_u: RefCounted = load(al_u_path).new()
				var al_u_exp: String = " ".join(parts.slice(2))
				var al_u_r: Dictionary = al_u.call("set_alias", str(parts[1]), al_u_exp)
				if bool(al_u_r.get("ok", false)):
					_log("[alias] " + str(parts[1]) + " -> " + al_u_exp + ".")
				else:
					_log("[alias] ERROR: " + str(al_u_r.get("error", "")))
			else:
				var al_u2: RefCounted = load(al_u_path).new()
				_show_text_window("alias de commandes", str(al_u2.call("report")))
				_log("[alias] " + str(int(al_u2.call("count"))) + " alias ; definition : /alias <nom> <expansion...>")
		"/recent":
			## v6.37 : fichiers recemment ouverts (module historykit depuis v6.39).
			var rc_u_path: String = "res://addons/mandelkrafter/ai/core/recent_files.gd"
			if not ResourceLoader.exists(rc_u_path):
				_log("[recent] module absent : executez build_mandelkraft_historykit.ps1, fusion v6.39.")
			else:
				var rc_u: RefCounted = load(rc_u_path).new()
				rc_u.call("load_store")
				_show_text_window("fichiers recents", str(rc_u.call("report")))
				_log("[recent] " + str(int(rc_u.call("count"))) + " fichier(s) recent(s).")
		"/calc":
			## v6.37 : calculatrice sure (monolithe calcit).
			var cc_u_path: String = "res://addons/mandelkrafter/ai/tools/calc_tool.gd"
			if not ResourceLoader.exists(cc_u_path):
				_log("[calc] module absent : executez build_mandelkraft_calcit.ps1.")
			elif parts.size() < 2:
				_log("usage : /calc <expression> (exemples : /calc 2+3*4, /calc (8-2)/3)")
			else:
				var cc_u: RefCounted = load(cc_u_path).new()
				var cc_u_r: Dictionary = cc_u.call("evaluate", " ".join(parts.slice(1)))
				if bool(cc_u_r.get("ok", false)):
					_log("[calc] " + " ".join(parts.slice(1)) + " = " + str(cc_u.call("expr_formate", float(cc_u_r.get("valeur", 0.0)))))
				else:
					_log("[calc] ERROR: " + str(cc_u_r.get("error", "")))
		"/json":
			## v6.37 : lecture pointee de JSON (monolithe jsonpathkit).
			var jp_u_path: String = "res://addons/mandelkrafter/ai/tools/json_path.gd"
			if not ResourceLoader.exists(jp_u_path):
				_log("[json] module absent : executez build_mandelkraft_jsonpathkit.ps1.")
			elif parts.size() < 3:
				_log("usage : /json <fichier> <chemin.pointe> (exemples : /json res://addons/mandelkrafter/plugin.cfg application)")
			else:
				var jp_u: RefCounted = load(jp_u_path).new()
				var jp_u_p: Dictionary = jp_u.call("parse", str(parts[1]))
				if not bool(jp_u_p.get("ok", false)):
					_log("[json] ERROR: " + str(jp_u_p.get("error", "")))
				else:
					var jp_u_r: Dictionary = jp_u.call("get_valeur", jp_u_p.get("data"), str(parts[2]))
					if bool(jp_u_r.get("ok", false)):
						_log("[json] " + str(parts[2]) + " = " + JSON.stringify(jp_u_r.get("valeur")))
					else:
						_log("[json] ERROR: " + str(jp_u_r.get("error", "")))
		"/b64":
			## v6.37 : encodage et decodage base64 (module cryptkit depuis v6.39).
			var b6_u_path: String = "res://addons/mandelkrafter/ai/tools/b64_tool.gd"
			if not ResourceLoader.exists(b6_u_path):
				_log("[b64] module absent : executez build_mandelkraft_cryptkit.ps1, fusion v6.39.")
			elif parts.size() < 3:
				_log("usage : /b64 enc <texte...> | /b64 dec <base64>")
			else:
				var b6_u: RefCounted = load(b6_u_path).new()
				var b6_u_sens: String = str(parts[1]).to_lower()
				if b6_u_sens == "enc":
					var b6_u_r: Dictionary = b6_u.call("encode_texte", " ".join(parts.slice(2)))
					if bool(b6_u_r.get("ok", false)):
						_log("[b64] " + str(b6_u_r.get("texte", "")))
					else:
						_log("[b64] ERROR: " + str(b6_u_r.get("error", "")))
				elif b6_u_sens == "dec":
					var b6_u2: Dictionary = b6_u.call("decode_texte", " ".join(parts.slice(2)))
					if bool(b6_u2.get("ok", false)):
						_log("[b64] " + str(b6_u2.get("texte", "")))
					else:
						_log("[b64] ERROR: " + str(b6_u2.get("error", "")))
				else:
					_log("usage : /b64 enc <texte...> | /b64 dec <base64>")
		"/time":
			## v6.37 : suivi du temps par tache (module schedkit depuis v6.39).
			var tt_u_path: String = "res://addons/mandelkrafter/ai/core/time_tracker.gd"
			if not ResourceLoader.exists(tt_u_path):
				_log("[time] module absent : executez build_mandelkraft_schedkit.ps1, fusion v6.39.")
			elif parts.size() >= 2 and str(parts[1]).to_lower() == "stop":
				var tt_u: RefCounted = load(tt_u_path).new()
				tt_u.call("load_store")
				var tt_u_s: Dictionary = tt_u.call("stop")
				if tt_u_s.is_empty():
					_log("[time] aucune session active.")
				else:
					tt_u.call("save_store")
					_log("[time] session close : " + str(tt_u_s.get("tache", "")) + " (" + str(int(tt_u_s.get("fin", 0)) - int(tt_u_s.get("debut", 0))) + " s).")
			elif parts.size() >= 2:
				var tt_u2: RefCounted = load(tt_u_path).new()
				tt_u2.call("load_store")
				if bool(tt_u2.call("start", " ".join(parts.slice(1)))):
					tt_u2.call("save_store")
					_log("[time] chronometre demarre : " + " ".join(parts.slice(1)) + " (arret : /time stop).")
				else:
					_log("[time] tache vide ou trop longue (max 64).")
			else:
				var tt_u3: RefCounted = load(tt_u_path).new()
				tt_u3.call("load_store")
				_show_text_window("temps passe par tache", str(tt_u3.call("report")))
		"/color":
			## v6.38 : contraste et lisibilite de couleurs (monolithe colorkit).
			cl_u_path = "res://addons/mandelkrafter/ai/tools/color_tool.gd"
			if not ResourceLoader.exists(cl_u_path):
				_log("[color] module absent : executez build_mandelkraft_colorkit.ps1.")
			elif parts.size() >= 3:
				cl_u = load(cl_u_path).new()
				_log(str(cl_u.call("report", str(parts[1]), str(parts[2]))))
			else:
				_log("[color] usage : /color <hex_a> <hex_b> (exemple : /color #ffffff #1a1a2e).")
		"/pass":
			## v6.38 : jeton deterministe par graine (monolithe passkit).
			var pg_u_path: String = "res://addons/mandelkrafter/ai/tools/pass_gen.gd"
			if not ResourceLoader.exists(pg_u_path):
				_log("[pass] module absent : executez build_mandelkraft_passkit.ps1.")
			else:
				var pg_u: RefCounted = load(pg_u_path).new()
				var pg_u_long: int = 16
				if parts.size() >= 2:
					pg_u_long = clampi(int(parts[1]), 8, 128)
				var pg_u_graine: int = int(Time.get_unix_time_from_system())
				var pg_u_r: Dictionary = pg_u.call("generate", pg_u_graine, pg_u_long)
				if bool(pg_u_r.get("ok", false)):
					_log("[pass] " + str(pg_u.call("report", pg_u_r)))
				else:
					_log("[pass] ERREUR : " + str(pg_u_r.get("error", "")))
		"/unit":
			## v6.38 : conversions d unites (monolithe unitconvkit).
			var uc_u_path: String = "res://addons/mandelkrafter/ai/tools/unit_conv.gd"
			if not ResourceLoader.exists(uc_u_path):
				_log("[unit] module absent : executez build_mandelkraft_unitconvkit.ps1.")
			elif parts.size() >= 4:
				var uc_u: RefCounted = load(uc_u_path).new()
				var uc_u_r: Dictionary = uc_u.call("convert", float(parts[1]), str(parts[2]), str(parts[3]))
				_log(str(uc_u.call("report", uc_u_r, str(parts[2]), str(parts[3]))))
			else:
				_log("[unit] usage : /unit <valeur> <de> <vers> (exemple : /unit 2048 o Ko).")
		"/wc":
			## v6.38 : comptage de texte (monolithe wordcountkit).
			var wc_u_path: String = "res://addons/mandelkrafter/ai/tools/word_count.gd"
			if not ResourceLoader.exists(wc_u_path):
				_log("[wc] module absent : executez build_mandelkraft_wordcountkit.ps1.")
			elif parts.size() >= 2:
				var wc_u: RefCounted = load(wc_u_path).new()
				var wc_u_r: Dictionary = wc_u.call("count_fichier", str(parts[1]))
				_log(str(wc_u.call("report", wc_u_r)))
			else:
				_log("[wc] usage : /wc <fichier>.")
		"/slug":
			## v6.38 : slug sur pour noms de fichiers (monolithe slugkit).
			var sl_u_path: String = "res://addons/mandelkrafter/ai/tools/slug_tool.gd"
			if not ResourceLoader.exists(sl_u_path):
				_log("[slug] module absent : executez build_mandelkraft_slugkit.ps1.")
			elif parts.size() >= 2:
				var sl_u: RefCounted = load(sl_u_path).new()
				var sl_u_r: Dictionary = sl_u.call("slugify", " ".join(parts.slice(1)))
				_log(str(sl_u.call("report", sl_u_r)))
			else:
				_log("[slug] usage : /slug <texte>.")
		"/rand":
			## v6.39 : aleatoire deterministe (monolithe randkit).
			var rd_u_path: String = "res://addons/mandelkrafter/ai/tools/rand_tool.gd"
			if not ResourceLoader.exists(rd_u_path):
				_log("[rand] module absent : executez build_mandelkraft_randkit.ps1.")
			elif parts.size() >= 2 and str(parts[1]).to_lower() == "melange":
				var rd_u: RefCounted = load(rd_u_path).new()
				var rd_u_m: Array = rd_u.call("melange", int(Time.get_unix_time_from_system()), ["a", "b", "c", "d", "e", "f", "g", "h"])
				_log("[rand] melange : " + str(rd_u_m))
			else:
				var rd_u2: RefCounted = load(rd_u_path).new()
				var rd_u_g: int = int(Time.get_unix_time_from_system())
				var rd_u_mini: int = 0
				var rd_u_maxi: int = 100
				if parts.size() >= 3:
					rd_u_mini = int(parts[1])
					rd_u_maxi = int(parts[2])
				var rd_u_r: Dictionary = rd_u2.call("int_borne", rd_u_g, rd_u_mini, rd_u_maxi)
				_log("[rand] " + str(rd_u2.call("report", rd_u_r)) + " (graine " + str(rd_u_g) + ").")
		"/hex":
			## v6.39 : dump hexadecimal (monolithe hexkit).
			var hx_u_path: String = "res://addons/mandelkrafter/ai/tools/hex_tool.gd"
			if not ResourceLoader.exists(hx_u_path):
				_log("[hex] module absent : executez build_mandelkraft_hexkit.ps1.")
			elif parts.size() >= 2:
				var hx_u: RefCounted = load(hx_u_path).new()
				var hx_u_r: Dictionary = hx_u.call("dump_hex", " ".join(parts.slice(1)))
				_log(str(hx_u.call("report", hx_u_r)))
			else:
				_log("[hex] usage : /hex <texte>.")
		"/uuid":
			## v6.39 : identifiants deterministes (monolithe uuidkit).
			var uu_u_path: String = "res://addons/mandelkrafter/ai/tools/uuid_tool.gd"
			if not ResourceLoader.exists(uu_u_path):
				_log("[uuid] module absent : executez build_mandelkraft_uuidkit.ps1.")
			else:
				var uu_u: RefCounted = load(uu_u_path).new()
				var uu_u_lot: int = 1
				if parts.size() >= 2:
					uu_u_lot = clampi(int(parts[1]), 1, 64)
				if uu_u_lot > 1:
					var uu_u_r: Dictionary = uu_u.call("genere_lot", int(Time.get_unix_time_from_system()), uu_u_lot)
					_log(str(uu_u.call("report", uu_u_r)))
				else:
					_log("[uuid] " + str(uu_u.call("genere", int(Time.get_unix_time_from_system()))))
		"/table":
			## v6.39 : tableaux texte (monolithe tablekit).
			var tb_u_path: String = "res://addons/mandelkrafter/ai/tools/table_tool.gd"
			if not ResourceLoader.exists(tb_u_path):
				_log("[table] module absent : executez build_mandelkraft_tablekit.ps1.")
			elif parts.size() >= 2:
				var tb_u: RefCounted = load(tb_u_path).new()
				var tb_u_cols: PackedStringArray = str(parts[1]).split(",", false)
				var tb_u_rows: Array = []
				if parts.size() >= 3:
					for ligne_u: String in " ".join(parts.slice(2)).split(";", false):
						tb_u_rows.append(ligne_u.split("|", false))
				var tb_u_r: Dictionary = tb_u.call("render", tb_u_cols, tb_u_rows)
				_show_text_window("tableau", str(tb_u.call("report", tb_u_r)))
			else:
				_log("[table] usage : /table col1,col2 val1a|val1b;val2a|val2b.")
		"/semver":
			## v6.39 : comparaison de versions (monolithe semverkit).
			var sv_u_path: String = "res://addons/mandelkrafter/ai/tools/semver_tool.gd"
			if not ResourceLoader.exists(sv_u_path):
				_log("[semver] module absent : executez build_mandelkraft_semverkit.ps1.")
			elif parts.size() >= 3:
				var sv_u: RefCounted = load(sv_u_path).new()
				var sv_u_r: Dictionary = sv_u.call("compare", str(parts[1]), str(parts[2]))
				_log("[semver] " + str(parts[1]) + " " + str(sv_u.call("report", sv_u_r)).replace("semver : comparaison ", "est ") + " a " + str(parts[2]))
			elif parts.size() >= 2:
				var sv_u2: RefCounted = load(sv_u_path).new()
				if bool(sv_u2.call("est_valide", str(parts[1]))):
					_log("[semver] " + str(parts[1]) + " : version valide.")
				else:
					_log("[semver] " + str(parts[1]) + " : version INVALIDE.")
			else:
				_log("[semver] usage : /semver <a> <b> ou /semver <version>.")
		"/md":
			## v6.40 : rendu markdown minimal (monolithe markdownkit).
			var md_u_txt: String = " ".join(parts.slice(1))
			var md_u_path: String = "res://addons/mandelkrafter/ai/tools/markdown_tool.gd"
			if md_u_txt == "":
				_log("[md] usage : /md <texte markdown>.")
			elif not ResourceLoader.exists(md_u_path):
				_log("[md] module absent : executez build_mandelkraft_markdownkit.ps1.")
			else:
				var md_u: RefCounted = load(md_u_path).new()
				var md_u_r: Dictionary = md_u.call("render", md_u_txt)
				if not bool(md_u_r.get("ok", false)):
					_log("[md] ERROR: " + str(md_u_r.get("error", "")))
				else:
					_show_text_window("markdown", str(md_u_r.get("out", "")))
		"/path":
			## v6.40 : normalisation de chemin (monolithe pathkit).
			var pt_u_path: String = "res://addons/mandelkrafter/ai/tools/path_tool.gd"
			if parts.size() < 2:
				_log("[path] usage : /path <chemin> [base].")
			elif not ResourceLoader.exists(pt_u_path):
				_log("[path] module absent : executez build_mandelkraft_pathkit.ps1.")
			else:
				var pt_u: RefCounted = load(pt_u_path).new()
				var pt_u_base: String = str(parts[2]) if parts.size() >= 3 else "res://"
				var pt_u_r: Dictionary = pt_u.call("norm", str(parts[1]), pt_u_base)
				_log("[path] " + str(pt_u.call("report", pt_u_r)))
		"/cron":
			## v6.40 : prochaines occurrences crontab (monolithe cronkit).
			var cr_u_path: String = "res://addons/mandelkrafter/ai/tools/cron_tool.gd"
			if parts.size() < 2:
				_log("[cron] usage : /cron <min heure jour mois jsemaine> [nb].")
			elif not ResourceLoader.exists(cr_u_path):
				_log("[cron] module absent : executez build_mandelkraft_cronkit.ps1.")
			else:
				var cr_u: RefCounted = load(cr_u_path).new()
				var cr_u_nb: int = int(parts[2]) if parts.size() >= 3 else 3
				var cr_u_r: Dictionary = cr_u.call("prochaines", str(parts[1]), cr_u_nb)
				if not bool(cr_u_r.get("ok", false)):
					_log("[cron] ERROR: " + str(cr_u_r.get("error", "")))
				else:
					_log("[cron] " + str(cr_u.call("report", cr_u_r)))
		"/num":
			## v6.40 : formatage de nombres (monolithe numkit).
			var nm_u_path: String = "res://addons/mandelkrafter/ai/tools/num_tool.gd"
			if parts.size() < 3:
				_log("[num] usage : /num <nombre> <milliers|pct|arrondi> [dec].")
			elif not ResourceLoader.exists(nm_u_path):
				_log("[num] module absent : executez build_mandelkraft_numkit.ps1.")
			else:
				var nm_u: RefCounted = load(nm_u_path).new()
				var nm_u_dec: int = int(parts[3]) if parts.size() >= 4 else 2
				var nm_u_r: Dictionary = nm_u.call("format", str(parts[1]), str(parts[2]), nm_u_dec)
				if not bool(nm_u_r.get("ok", false)):
					_log("[num] ERROR: " + str(nm_u_r.get("error", "")))
				else:
					_log("[num] " + str(nm_u.call("report", nm_u_r)))
		"/uniq":
			## v6.40 : dedoublonnage de lignes (monolithe uniqkit).
			var uq_u_path: String = "res://addons/mandelkrafter/ai/tools/uniq_tool.gd"
			if parts.size() < 2:
				_log("[uniq] usage : /uniq <texte avec \n> [casse] [tri].")
			elif not ResourceLoader.exists(uq_u_path):
				_log("[uniq] module absent : executez build_mandelkraft_uniqkit.ps1.")
			else:
				var uq_u: RefCounted = load(uq_u_path).new()
				var uq_u_txt: String = str(parts[1]).replace("\\n", "\n")
				var uq_u_casse: bool = parts.size() >= 3 and str(parts[2]) == "1"
				var uq_u_tri: bool = parts.size() >= 4 and str(parts[3]) == "1"
				var uq_u_r: Dictionary = uq_u.call("dedoublonne", uq_u_txt, uq_u_casse, false, uq_u_tri)
				if not bool(uq_u_r.get("ok", false)):
					_log("[uniq] ERROR: " + str(uq_u_r.get("error", "")))
				else:
					_show_text_window("dedoublonnage", str(uq_u_r.get("lignes", [])))
		"/helpdoc":
			## v6.41 : aide vivante (autoload HelpDoc, monolithe helpdockit).
			var hd_doc: Node = get_node_or_null("/root/HelpDoc")
			if hd_doc == null:
				_log("[helpdoc] autoload absent : executez build_mandelkraft_helpdockit.ps1.")
			elif parts.size() >= 4 and parts[1] == "add":
				_log("[helpdoc] " + str(hd_doc.call("ajouter", parts[2], " ".join(parts.slice(3)))))
			elif parts.size() >= 2:
				_show_text_window("aide : " + parts[1], str(hd_doc.call("voir", parts[1])))
			else:
				_show_text_window("aide vivante", str(hd_doc.call("summary")))
		"/tooltip":
			## v6.41 : infobulles localisees (autoload TooltipDoc, monolithe tooltipkit).
			var tt_doc: Node = get_node_or_null("/root/TooltipDoc")
			if tt_doc == null:
				_log("[tooltip] autoload absent : executez build_mandelkraft_tooltipkit.ps1.")
			elif parts.size() >= 4:
				_log("[tooltip] " + str(tt_doc.call("definir", parts[1], parts[2], parts[3])))
			elif parts.size() >= 2 and parts[1] == "apply":
				var tt_rac: Node = get_node_or_null("/root/Main")
				_log("[tooltip] " + str(tt_doc.call("appliquer", tt_rac)) + " infobulle(s) appliquee(s).")
			else:
				_log("[tooltip] " + str(tt_doc.call("summary")))
		"/testrep":
			## v6.41 : verdict du banc headless (monolithe testreportkit).
			var trp_path: String = "res://addons/mandelkrafter/ai/tools/test_report.gd"
			if parts.size() < 2:
				_log("[testrep] usage : /testrep <sortie JSON du banc>.")
			elif not ResourceLoader.exists(trp_path):
				_log("[testrep] module absent : executez build_mandelkraft_testreportkit.ps1.")
			else:
				var trp_mod: RefCounted = load(trp_path).new()
				var trp_r: Dictionary = trp_mod.call("parse", " ".join(parts.slice(1)))
				trp_mod.call("enregistrer", "ui_courant", bool(trp_r.get("ok", false)))
				_log(str(trp_mod.call("verdict_texte", trp_r)))
		"/enet":
			## v6.41 : hub reseau ENet (autoload EnetHub, monolithe enethubkit).
			var eh_hub: Node = get_node_or_null("/root/EnetHub")
			if eh_hub == null:
				_log("[enet] autoload absent : executez build_mandelkraft_enethubkit.ps1.")
			elif parts.size() >= 3 and parts[1] == "server":
				_log("[enet] " + str(eh_hub.call("demarrer_serveur", int(parts[2]), {})))
			elif parts.size() >= 3 and parts[1] == "client":
				_log("[enet] " + str(eh_hub.call("demarrer_client", parts[2], 8080)))
			elif parts.size() >= 2 and parts[1] == "stop":
				eh_hub.call("arreter")
				_log("[enet] hub arrete.")
			else:
				var eh_e: Dictionary = eh_hub.call("etat")
				_log("[enet] actif=" + str(bool(eh_e.get("actif", false))) + " serveur=" + str(bool(eh_e.get("serveur", false))) + " pairs=" + str(int(eh_e.get("pairs", 0))))
		"/chunk":
			## v6.41 : transfert par blocs base64 (monolithe chunkkit).
			ck_path = "res://addons/mandelkrafter/ai/tools/chunk_tool.gd"
			if parts.size() < 2:
				_log("[chunk] usage : /chunk decoupe <texte> | /chunk reassemble <json blocs>.")
			elif not ResourceLoader.exists(ck_path):
				_log("[chunk] module absent : executez build_mandelkraft_chunkkit.ps1.")
			else:
				var ck_mod: RefCounted = load(ck_path).new()
				if parts[1] == "decoupe" and parts.size() >= 3:
					_show_text_window("blocs", str(ck_mod.call("decoupe", " ".join(parts.slice(2)), 49152)))
				elif parts[1] == "reassemble" and parts.size() >= 3:
					var ck_d: Variant = JSON.parse_string(" ".join(parts.slice(2)))
					if ck_d is Array:
						var ck_r: Dictionary = ck_mod.call("reassemble", ck_d)
						_log(str(ck_mod.call("report", ck_r)))
					else:
						_log("[chunk] ERROR: tableau JSON attendu.")
				else:
					_log("[chunk] usage : /chunk decoupe <texte> | /chunk reassemble <json blocs>.")
		"/sandbox":
			## v6.42 : isolation des chemins (monolithe sandboxkit).
			var sb_u_path: String = "res://addons/mandelkrafter/ai/tools/sandbox.gd"
			if parts.size() < 2:
				_log("[sandbox] usage : /sandbox <chemin> [mission_id].")
			elif not ResourceLoader.exists(sb_u_path):
				_log("[sandbox] module absent : executez build_mandelkraft_sandboxkit.ps1.")
			else:
				var sb_u: RefCounted = load(sb_u_path).new()
				if parts.size() >= 3:
					_log(str(sb_u.call("report", sb_u.call("verifie_mission", parts[1], parts[2]))))
				else:
					_log(str(sb_u.call("report", sb_u.call("verifie", parts[1]))))
		"/locks":
			## v6.42 : verrous d ecriture (monolithe writelockkit).
			var lk_u_path: String = "res://addons/mandelkrafter/ai/core/write_lock.gd"
			if not ResourceLoader.exists(lk_u_path):
				_log("[locks] module absent : executez build_mandelkraft_writelockkit.ps1.")
			else:
				var lk_u: RefCounted = load(lk_u_path).new()
				_log("[locks] " + str(lk_u.call("summary")))
		"/ctx":
			## v6.42 : anti-derive (monolithe contextkit).
			cc_u_path = "res://addons/mandelkrafter/ai/tools/context_compactor.gd"
			if parts.size() < 2:
				_log("[ctx] usage : /ctx <objectif> (compaction anti-derive).")
			elif not ResourceLoader.exists(cc_u_path):
				_log("[ctx] module absent : executez build_mandelkraft_contextkit.ps1.")
			else:
				cc_u = load(cc_u_path).new()
				_show_text_window("contexte compacte", str(cc_u.call("report", cc_u.call("compacte", " ".join(parts.slice(1)), []))))
		"/ttsq":
			## v6.42 : file vocale (monolithe ttsqueuekit).
			var tq_u_path: String = "res://addons/mandelkrafter/ai/tools/tts_queue.gd"
			if not ResourceLoader.exists(tq_u_path):
				_log("[ttsq] module absent : executez build_mandelkraft_ttsqueuekit.ps1.")
			elif parts.size() >= 2 and parts[1] == "purge":
				var tq_u: RefCounted = load(tq_u_path).new()
				_log("[ttsq] " + str(tq_u.call("purger")) + " segment(s) purge(s).")
			elif parts.size() >= 2:
				var tq_u2: RefCounted = load(tq_u_path).new()
				_log("[ttsq] " + str(tq_u2.call("pousser", " ".join(parts.slice(1)))))
			else:
				_log("[ttsq] usage : /ttsq <segment> | /ttsq purge.")
		"/pointer":
			## v6.42 : pointeur de visite guidee (monolithe pointerkit).
			var tp_u_path: String = "res://addons/mandelkrafter/ai/ui/tour_pointer.gd"
			if not ResourceLoader.exists(tp_u_path):
				_log("[pointer] module absent : executez build_mandelkraft_pointerkit.ps1.")
			else:
				_log("[pointer] visite guidee : le pointeur lumineux complete TourGuide (/tour).")
		"/auth":
			## v6.43 : authentification locale (monolithe authkit).
			var au_u_path: String = "res://addons/mandelkrafter/ai/core/auth_kit.gd"
			if not ResourceLoader.exists(au_u_path):
				_log("[auth] module absent : executez build_mandelkraft_authkit.ps1.")
			elif parts.size() >= 3 and parts[1] == "definir":
				var au_u: RefCounted = load(au_u_path).new()
				var au_ur: Dictionary = au_u.call("definir_pin", parts[2])
				_log("[auth] " + str(au_ur.get("erreur", "")))
			elif parts.size() >= 3 and parts[1] == "verifier":
				var au_u2: RefCounted = load(au_u_path).new()
				var au_ur2: Dictionary = au_u2.call("verifier_pin", parts[2], Time.get_ticks_msec())
				_log("[auth] " + str(au_ur2.get("erreur", "")))
			else:
				_log("[auth] usage : /auth definir <pin> | /auth verifier <pin> | /auth etat.")
		"/binds":
			## v6.43 : raccourcis clavier (monolithe keybindkit).
			kb_u_path = "res://addons/mandelkrafter/ai/core/keybinds.gd"
			if not ResourceLoader.exists(kb_u_path):
				_log("[binds] module absent : executez build_mandelkraft_keybindkit.ps1.")
			elif parts.size() >= 4 and parts[1] == "definir":
				kb_u = load(kb_u_path).new()
				var kb_ur: Dictionary = kb_u.call("definir", parts[2], parts[3])
				_log("[binds] " + str(kb_ur.get("erreur", "")))
			else:
				var kb_u2: RefCounted = load(kb_u_path).new()
				_log("[binds] " + str(kb_u2.call("rapport")))
		"/plugins":
			## v6.43 : plugins (monolithe pluginkit).
			var pl_u_path: String = "res://addons/mandelkrafter/ai/core/plugin_loader.gd"
			if not ResourceLoader.exists(pl_u_path):
				_log("[plugins] module absent : executez build_mandelkraft_pluginkit.ps1.")
			elif parts.size() >= 4 and parts[1] == "activer":
				var pl_u: RefCounted = load(pl_u_path).new()
				var pl_ur: Dictionary = pl_u.call("activer", parts[2], parts[3] == "on")
				_log("[plugins] " + str(pl_ur.get("erreur", "")))
			else:
				var pl_u2: RefCounted = load(pl_u_path).new()
				_log("[plugins] " + str(pl_u2.call("rapport")))
		"/updates":
			## v6.43 : detection d obsolescence (monolithe updatekit).
			var up_u_path: String = "res://addons/mandelkrafter/ai/tools/update_checker.gd"
			if not ResourceLoader.exists(up_u_path):
				_log("[updates] module absent : executez build_mandelkraft_updatekit.ps1.")
			else:
				var up_u: RefCounted = load(up_u_path).new()
				_log("[updates] " + str(up_u.call("rapport")))
		"/mbench":
			## v6.43 : banc de generation (monolithe modelbenchkit).
			var mb_u_path: String = "res://addons/mandelkrafter/ai/tools/model_bench.gd"
			if not ResourceLoader.exists(mb_u_path):
				_log("[mbench] module absent : executez build_mandelkraft_modelbenchkit.ps1.")
			elif parts.size() >= 2 and parts[1] == "purger":
				var mb_u: RefCounted = load(mb_u_path).new()
				mb_u.call("purger")
				_log("[mbench] historique purge.")
			else:
				var mb_u2: RefCounted = load(mb_u_path).new()
				_log("[mbench] " + str(mb_u2.call("rapport")))
		"/macro":
			## v6.44 : macros de commandes (monolithe macrokit).
			var mc_u_path: String = "res://addons/mandelkrafter/ai/tools/macro_store.gd"
			if not ResourceLoader.exists(mc_u_path):
				_log("[macro] module absent : executez build_mandelkraft_macrokit.ps1.")
			elif parts.size() >= 2:
				var mc_u: RefCounted = load(mc_u_path).new()
				var mc_pas: Array = mc_u.call("rejeter", parts[1])
				if (mc_pas as Array).is_empty():
					_log("[macro] macro inconnue ou vide : " + parts[1])
				else:
					_log("[macro] rejeu de " + parts[1] + " : envoyez ces lignes une a une.")
					for p: String in mc_pas:
						_log("[macro] > " + p)
			else:
				var mc_u2: RefCounted = load(mc_u_path).new()
				_log("[macro] " + str(mc_u2.call("rapport")))
		"/share":
			## v6.44 : paquets de configuration (monolithe sharekit).
			var sh_u_path: String = "res://addons/mandelkrafter/ai/tools/share_pack.gd"
			if not ResourceLoader.exists(sh_u_path):
				_log("[share] module absent : executez build_mandelkraft_sharekit.ps1.")
			elif parts.size() >= 3 and parts[1] == "verifier":
				var sh_u: RefCounted = load(sh_u_path).new()
				var sh_ur: Dictionary = sh_u.call("verifier", parts[2])
				_log("[share] " + str(sh_ur.get("erreur", "")))
			else:
				var sh_u2: RefCounted = load(sh_u_path).new()
				_log("[share] " + str(sh_u2.call("rapport")))
		"/logview":
			## v6.44 : visionneuse de journal (monolithe logviewkit).
			var lv_u_path: String = "res://addons/mandelkrafter/ai/tools/log_viewer.gd"
			if not ResourceLoader.exists(lv_u_path):
				_log("[logview] module absent : executez build_mandelkraft_logviewkit.ps1.")
			elif parts.size() >= 2 and parts[1] == "purger":
				var lv_u: RefCounted = load(lv_u_path).new()
				lv_u.call("purger")
				_log("[logview] journal purge.")
			elif parts.size() >= 2:
				var lv_u2: RefCounted = load(lv_u_path).new()
				var lv_l: PackedStringArray = lv_u2.call("filtrer", parts[1])
				for l: String in (lv_l.slice(0, 20) as PackedStringArray):
					_log("[logview] " + l)
			else:
				var lv_u3: RefCounted = load(lv_u_path).new()
				_log("[logview] " + str(lv_u3.call("rapport")))
		"/focus":
			## v6.44 : mode concentration (monolithe focuskit).
			var fc_u_path: String = "res://addons/mandelkrafter/ai/core/focus_mode.gd"
			if not ResourceLoader.exists(fc_u_path):
				_log("[focus] module absent : executez build_mandelkraft_focuskit.ps1.")
			elif parts.size() >= 2 and parts[1] == "off":
				var fc_u: RefCounted = load(fc_u_path).new()
				var fc_ur: Dictionary = fc_u.call("desactiver", Time.get_ticks_msec())
				_log("[focus] " + str(fc_ur.get("erreur", "")))
			elif parts.size() >= 2:
				var fc_u2: RefCounted = load(fc_u_path).new()
				var fc_ur2: Dictionary = fc_u2.call("activer", int(parts[1]), Time.get_ticks_msec())
				_log("[focus] " + str(fc_ur2.get("erreur", "")))
			else:
				var fc_u3: RefCounted = load(fc_u_path).new()
				_log("[focus] " + str(fc_u3.call("rapport")))
		"/onboard":
			## v6.44 : parcours de premier demarrage (monolithe onboardkit).
			var ob_u_path: String = "res://addons/mandelkrafter/ai/tools/onboarding.gd"
			if not ResourceLoader.exists(ob_u_path):
				_log("[onboard] module absent : executez build_mandelkraft_onboardkit.ps1.")
			elif parts.size() >= 3 and parts[1] == "cocher":
				var ob_u: RefCounted = load(ob_u_path).new()
				var ob_ur: Dictionary = ob_u.call("cocher", " ".join(parts.slice(2)), true)
				_log("[onboard] " + str(ob_ur.get("erreur", "")))
			else:
				var ob_u2: RefCounted = load(ob_u_path).new()
				_log("[onboard] " + str(ob_u2.call("rapport")))
		"/memhyg":
			var mh_path: String = "res://addons/mandelkrafter/ai/core/mem_hygiene.gd"
			if not ResourceLoader.exists(mh_path):
				_log("[memhyg] module absent : executez build_mandelkraft_memkit.ps1.")
			else:
				var mh: RefCounted = load(mh_path).new()
				var fp: Dictionary = mh.call("full_pass")
				if not bool(fp.get("ok", false)):
					_log("[memhyg] ERROR: passage complet en echec.")
				else:
					_show_text_window("hygiene memoire", str(fp.get("resume", "")))
					_log("[memhyg] " + str(fp.get("resume", "")).replace("\n", " | "))
		"/scaffold":
			var sc_path: String = "res://addons/mandelkrafter/ai/tools/scaffold_gen.gd"
			if not ResourceLoader.exists(sc_path):
				_log("[scaffold] module absent : executez build_mandelkraft_scaffold.ps1.")
			elif parts.size() < 3:
				_log("usage : /scaffold <node|ref|autoload|scene> <NomClasse> [dossier] (defaut : res://scripts/)")
			else:
				var sg: RefCounted = load(sc_path).new()
				var sc_dir: String = "res://scripts/"
				if parts.size() > 3:
					sc_dir = str(parts[3])
				var sc_res: Dictionary = sg.call("generate", str(parts[1]).to_lower(), str(parts[2]), sc_dir)
				if bool(sc_res.get("ok", false)):
					_log("[scaffold] genere : " + str(sc_res.get("path", "")) + " (" + str(int(sc_res.get("lignes", 0))) + " lignes, verification syntaxique OK).")
				else:
					_log("[scaffold] ERROR: " + str(sc_res.get("error", "")))
		"/validate":
			var pv_path: String = "res://addons/mandelkrafter/ai/tools/project_validator.gd"
			if not ResourceLoader.exists(pv_path):
				_log("[validate] module absent : executez build_mandelkraft_validator.ps1.")
			else:
				_log("[validate] analyse du projet en cours...")
				var pv: RefCounted = load(pv_path).new()
				var vres: Dictionary = pv.call("validate_project")
				var vprobs: Array = vres.get("problemes", [])
				var vrep: String = "validation du projet\nverifications : " + str(int(vres.get("verifications", 0))) + "\n"
				if vprobs.is_empty():
					vrep += "aucun probleme detecte."
				else:
					for vp in vprobs:
						var vpd: Dictionary = vp
						vrep += "- " + str(vpd.get("file", "?")) + " : " + str(vpd.get("issue", "")) + "\n"
				_show_text_window("validation du projet", vrep)
				_log("[validate] " + str(vprobs.size()) + " probleme(s) sur " + str(int(vres.get("verifications", 0))) + " verification(s).")
		"/net":
			var np_path: String = "res://addons/mandelkrafter/ai/net/net_peer.gd"
			if not ResourceLoader.exists(np_path):
				_log("[net] module absent : executez build_mandelkraft_netkit.ps1.")
			elif parts.size() < 2:
				_log("usage : /net server <jeton> | /net join <jeton> | /net get res://chemin | /net outils | /net outil <nom> | /net max <n> | /net debit <n> | /net off")
			else:
				var sub: String = str(parts[1]).to_lower()
				if sub == "off":
					if net_peer == null:
						_log("[net] aucun reseau actif.")
					else:
						net_peer.call("stop")
						net_peer.queue_free()
						net_peer = null
						_log("[net] reseau arrete.")
				elif sub == "server" and parts.size() > 2:
					_ensure_net_peer()
					if net_peer == null:
						_log("[net] module absent : executez build_mandelkraft_netkit.ps1.")
					else:
						var sr: Dictionary = net_peer.call("start_server", str(parts[2]))
						if bool(sr.get("ok", false)):
							_log("[net] serveur en ecoute sur le port " + str(int(sr.get("port", 8080))) + " (auth par jeton).")
						else:
							_log("[net] ERROR: " + str(sr.get("error", "")))
				elif sub == "join" and parts.size() > 2:
					_ensure_net_peer()
					if net_peer == null:
						_log("[net] module absent : executez build_mandelkraft_netkit.ps1.")
					else:
						var jr: Dictionary = net_peer.call("connect_client", str(parts[2]))
						if bool(jr.get("ok", false)):
							_log("[net] connexion au serveur 127.0.0.1 (auth par jeton).")
						else:
							_log("[net] ERROR: " + str(jr.get("error", "")))
				elif sub == "get" and parts.size() > 2:
					if net_peer == null:
						_log("[net] ERROR: non connecte (/net join <jeton> d abord).")
					else:
						var gr: Dictionary = net_peer.call("request_file", str(parts[2]))
						if bool(gr.get("ok", false)):
							_log("[net] fichier demande : " + str(parts[2]) + " (reception par blocs dans user://net_inbox/).")
						else:
							_log("[net] ERROR: " + str(gr.get("error", "")))
				elif sub == "outils":
					if net_peer == null:
						_log("[net] ERROR: aucun reseau actif (/net server d abord).")
					else:
						var ol: Array = net_peer.get("outils_autorises")
						if (ol as Array).is_empty():
							_log("[net] liste blanche vide (tout est refuse) : ajoutez un outil avec /net outil <nom>.")
						else:
							var noms: String = ""
							for o: String in ol:
								noms += str(o) + " "
							_log("[net] outils autorises (" + str((ol as Array).size()) + ") : " + noms.strip_edges())
				elif sub == "outil" and parts.size() > 2:
					if net_peer == null:
						_log("[net] ERROR: aucun reseau actif (/net server d abord).")
					else:
						var n: int = int(net_peer.call("autoriser_outil", str(parts[2])))
						_log("[net] outil \"" + str(parts[2]) + "\" ajoute a la liste blanche (" + str(n) + " outil(s)).")
				elif sub == "max" and parts.size() > 2:
					if net_peer == null:
						_log("[net] ERROR: aucun reseau actif (/net server d abord).")
					elif not str(parts[2]).is_valid_int():
						_log("[net] usage : /net max <nombre de clients 1-256>")
					else:
						net_peer.set("max_clients", clampi(int(str(parts[2])), 1, 256))
						_log("[net] plafond de clients regle a " + str(int(net_peer.get("max_clients"))) + " (applique aux prochaines connexions).")
				elif sub == "debit" and parts.size() > 2:
					if net_peer == null:
						_log("[net] ERROR: aucun reseau actif (/net server d abord).")
					elif not str(parts[2]).is_valid_int():
						_log("[net] usage : /net debit <demandes par seconde 1-1000>")
					else:
						var dv: int = int(net_peer.call("regler_debit", int(str(parts[2]))))
						_log("[net] limite de debit par pair reglee a " + str(dv) + " demande(s)/seconde.")
				else:
					_log("usage : /net server <jeton> | /net join <jeton> | /net get res://chemin | /net outils | /net outil <nom> | /net max <n> | /net debit <n> | /net off")
		"/sem":
			var si_path: String = "res://addons/mandelkrafter/ai/tools/sem_index.gd"
			if not ResourceLoader.exists(si_path):
				_log("[sem] module absent : executez build_mandelkraft_semsearch.ps1.")
			elif parts.size() < 2:
				_log("usage : /sem <mots cles> (recherche semantique locale dans les scripts .gd)")
			else:
				_log("[sem] indexation incrementielle en cours...")
				var si: RefCounted = load(si_path).new()
				var ix: Dictionary = si.call("index_dir", "res://", false)
				if not bool(ix.get("ok", false)):
					_log("[sem] ERROR: " + str(ix.get("erreur", "")))
				else:
					var hits: Array = si.call("search", txt.substr(4).strip_edges(), 8)
					if (hits as Array).is_empty():
						_log("[sem] aucun resultat. " + str(si.call("summary")))
					else:
						var sem_rep: String = "recherche semantique : " + str(si.call("summary")) + "\n"
						for h in hits:
							var hd: Dictionary = h
							sem_rep += "- " + str(hd.get("file", "?")) + " :: " + str(hd.get("func", "?")) + " (ligne " + str(int(hd.get("ligne", 0))) + ", score " + str(hd.get("score", 0.0)) + ")\n  " + str(hd.get("extrait", "")) + "\n"
						_show_text_window("recherche semantique", sem_rep)
						_log("[sem] " + str((hits as Array).size()) + " resultat(s), details dans la fenetre.")
		"/find":
			var ff_path: String = "res://addons/mandelkrafter/ai/tools/fuzzy_finder.gd"
			if not ResourceLoader.exists(ff_path):
				_log("[find] module absent : executez build_mandelkraft_semsearch.ps1.")
			elif parts.size() < 2:
				_log("usage : /find <mots> (recherche floue des commandes de l IDE)")
			else:
				var ff: RefCounted = load(ff_path).new()
				var hits_f: Array = ff.call("search", txt.substr(5).strip_edges(), 12)
				if (hits_f as Array).is_empty():
					_log("[find] aucune commande correspondante.")
				else:
					var frep: String = "commandes correspondantes :\n"
					for hf in hits_f:
						var hfd: Dictionary = hf
						frep += "- " + str(hfd.get("cmd", "?")) + " (score " + str(hfd.get("score", 0.0)) + ")\n"
					_show_text_window("recherche de commandes", frep)
					_log("[find] " + str((hits_f as Array).size()) + " commande(s), details dans la fenetre.")
		"/session":
			var sm_path: String = "res://addons/mandelkrafter/ai/core/session_manager.gd"
			if not ResourceLoader.exists(sm_path):
				_log("[session] module absent : executez build_mandelkraft_historykit.ps1.")
			elif parts.size() < 2:
				_log("usage : /session save | /session load | /session list | /session restore <n>")
			else:
				var sm: RefCounted = load(sm_path).new()
				var sub_s: String = str(parts[1]).to_lower()
				if sub_s == "save":
					var cur_s: Node = tabs.get_current_tab_control()
					if cur_s != null:
						onglet = str(cur_s.name)
					var sres: Dictionary = sm.call("save_session", etat)
					if bool(sres.get("ok", false)):
						_log("[session] etat sauvegarde dans user://session_state.json.")
					else:
						_log("[session] ERROR: " + str(sres.get("error", "")))
				elif sub_s == "load":
					var lres: Dictionary = sm.call("load_session")
					if not bool(lres.get("ok", false)):
						_log("[session] ERROR: " + str(lres.get("error", "")))
					else:
						_show_text_window("session restauree", JSON.stringify(lres.get("data", {}), "  "))
						_log("[session] " + str(lres.get("error", "session chargee.")))
				elif sub_s == "list":
					var lst_s: Array = sm.call("list_checkpoints")
					if (lst_s as Array).is_empty():
						_log("[session] aucun point de reprise.")
					else:
						var crep: String = "points de reprise :\n"
						for ce in lst_s:
							var ced: Dictionary = ce
							crep += "- [" + str(int(ced.get("index", 0))) + "] " + str(ced.get("label", "?")) + " (" + str(ced.get("horodatage", "?")) + ")\n"
						_show_text_window("points de reprise", crep)
						_log("[session] " + str((lst_s as Array).size()) + " point(s) de reprise.")
				elif sub_s == "restore" and parts.size() > 2:
					var rres: Dictionary = sm.call("restore_checkpoint", int(parts[2]))
					if not bool(rres.get("ok", false)):
						_log("[session] ERROR: " + str(rres.get("error", "")))
					else:
						_show_text_window("point de reprise " + parts[2], JSON.stringify(rres.get("etat", {}), "  "))
						_log("[session] point de reprise " + parts[2] + " restaure (fenetre de details).")
				else:
					_log("usage : /session save | /session load | /session list | /session restore <n>")
		"/heavy":
			var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
			if not ResourceLoader.exists(hr_path):
				_log("[heavy] module absent : executez build_mandelkraft_heavykit.ps1.")
			else:
				var hrs: GDScript = load(hr_path)
				var hr: RefCounted = hrs.call("shared")
				var polled: int = int(hr.call("poll"))
				var hres: Array = hr.call("results")
				var hrep: String = "etat du pool de travaux lourds :\n" + str(hr.call("stats")) + "\nnouveaux resultats : " + str(polled) + "\n"
				for he in hres:
					var hed: Dictionary = he
					hrep += "- [" + str(hed.get("tag", "?")) + " #" + str(int(hed.get("id", 0))) + "] " + JSON.stringify(hed.get("result", "")) + "\n"
				_show_text_window("travaux lourds", hrep)
				_log("[heavy] " + str(hr.call("stats")))
		"/vec":
			var vi_path: String = "res://addons/mandelkrafter/ai/core/vec_index.gd"
			if not ResourceLoader.exists(vi_path):
				_log("[vec] module absent : executez build_mandelkraft_veckit.ps1.")
			elif parts.size() < 2:
				_log("usage : /vec <mots> (recherche vectorielle locale dans les notes indexees)")
			else:
				var vi: RefCounted = load(vi_path).new()
				var vl: Dictionary = vi.call("load_index")
				if int(vi.call("count")) == 0:
					_log("[vec] index vide : l agent l alimente par TOOL vec_add.")
				else:
					var vhits: Array = vi.call("search", txt.substr(4).strip_edges(), 10)
					if (vhits as Array).is_empty():
						_log("[vec] aucun document similaire (" + str(int(vi.call("count"))) + " document(s) indexes).")
					else:
						var vrep: String = "documents similaires (" + str(vl.get("error", "index charge")) + ") :\n"
						for vh in vhits:
							var vhd: Dictionary = vh
							vrep += "- " + str(vhd.get("id", "?")) + " (similarite " + str(vhd.get("score", 0.0)) + ")\n  " + str(vhd.get("extrait", "")) + "\n"
						_show_text_window("index vectoriel", vrep)
						_log("[vec] " + str((vhits as Array).size()) + " document(s), details dans la fenetre.")
		_:
			var mgr: Node = get_node("/root/AIAgentManager")
			mgr.call("add_task", "task_" + str(Time.get_ticks_msec()), txt)

func _tab_index(tab_name: String) -> int:
	for i in range(0, tabs.get_tab_count()):
		var c: Node = tabs.get_tab_control(i)
		if c != null and c.name == tab_name:
			return i
	return 0

func _log(msg: String) -> void:
	agent_out.append_text(msg + "\n")
'@
# ---------------------------------------------------------------------------
# 1.b v6.24 : RESTRUCTURATION EN ADDON - toute l interface vit desormais
#     dans addons/mandelkrafter (mandelkrafter.gd + mandelkrafter.tscn +
#     mandelkrafter.uid) ; main.gd / main.tscn / main.uid ne sont plus
#     qu un chargeur minimal qui instancie l addon. tous les autres
#     modules du projet vivent dans addons/mandelkrafter/ai/...
# ---------------------------------------------------------------------------
$AddonDir = "$TargetDir/addons/mandelkrafter"
if (-not (Test-Path -LiteralPath $AddonDir)) {
    New-Item -ItemType Directory -Path $AddonDir -Force | Out-Null
}
# mandelkrafter.gd : piege rencontre : un fichier ancien (v3, sans les
# commandes v6/v6.5/v6.8/v6.9/v6.10/v6.11/v6.12/v6.13/v6.14/v6.18/v6.19/
# v6.20/v6.21 : /tests, /mission, /graph, /perf, /img, /diffview, /debug,
# /spell, /prefs, /store, /undo, /watch, /tour, /memhyg, /scaffold,
# /validate, /net, /sem, /find, /session, /heavy, /vec, /boot, /telem,
# /assets, /proof, /heart, /prompts, /tools, /vault...) peut rester
# conserve par l anti-regression apres une mise a jour du kit. si le
# fichier existant ne contient pas la methode _setup_lint (marqueur
# v6.24), il est remplace par la version courante ; sinon conservation
# habituelle.
$MkGdPath = "$AddonDir\mandelkrafter.gd"
$MkGdPath = $MkGdPath.Replace('\','/')
if ((Test-Path -LiteralPath $MkGdPath) -and -not ([System.IO.File]::ReadAllText($MkGdPath).Contains("_setup_lint"))) {
    Write-Host "obsolete, mise a jour v6.24 : $MkGdPath" -ForegroundColor Yellow
    $__DirE = Split-Path -Parent $MkGdPath; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($MainGd -and -not $MainGd.EndsWith("`n")) { $MainGd = $MainGd + "`n" }; [System.IO.File]::WriteAllText($MkGdPath, $MainGd, $Utf8NoBom)
} else {
    Write-FileUtf8 $MkGdPath $MainGd
}
# ---------------------------------------------------------------------------
# 2. ui_prefs.gd : preferences de l interface persistees
#    (class_name UiPrefs)
# ---------------------------------------------------------------------------
$UiPrefs = @'
class_name UiPrefs
extends RefCounted
## UiPrefs : preferences de l interface persistees dans
## user://ia/ui_prefs.json (dimensions de fenetre, panneau ouvert,
## langue, theme). set_pref/get_pref typees (bool, int, float, String),
## save_prefs/load_prefs, plafond MAX_CLES cles, cles bornees
## ([a-z0-9_]). ascii pur, typage strict, tabs, aucun reseau :
## testable headless.

const CHEMIN: String = "user://ia/ui_prefs.json"
const MAX_CLES: int = 64
const CLE_MAX: int = 32

var _valeurs: Dictionary = {}

func _cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > CLE_MAX:
		return false
	for i: int in range(cle.length()):
		var c: int = cle.unicode_at(i)
		var est_chiffre: bool = c >= 48 and c <= 57
		var est_min: bool = c >= 97 and c <= 122
		var est_soul: bool = c == 95
		if not (est_chiffre or est_min or est_soul):
			return false
	return true

func set_pref(cle: String, valeur: Variant) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	if not _cle_valide(cle):
		out["error"] = "cle invalide ([a-z0-9_] " + str(CLE_MAX) + " caracteres max)"
		return out
	var t: int = typeof(valeur)
	if t != TYPE_BOOL and t != TYPE_INT and t != TYPE_FLOAT and t != TYPE_STRING:
		out["error"] = "type non persistable (bool, int, float ou String attendu)"
		return out
	if _valeurs.size() >= MAX_CLES and not _valeurs.has(cle):
		out["error"] = "plafond de cles atteint (" + str(MAX_CLES) + ")"
		return out
	_valeurs[cle] = valeur
	out["ok"] = true
	return out

func get_pref(cle: String, defaut: Variant = null) -> Variant:
	if _valeurs.has(cle):
		return _valeurs[cle]
	return defaut

func save_prefs() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "cles": 0}
	var dir: DirAccess = DirAccess.open("user://")
	if dir != null and not dir.dir_exists("ia"):
		dir.make_dir("ia")
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture impossible : " + CHEMIN
		return out
	f.store_string(JSON.stringify(_valeurs))
	f.close()
	out["ok"] = true
	out["cles"] = _valeurs.size()
	return out

func load_prefs() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "cles": 0}
	if not FileAccess.file_exists(CHEMIN):
		out["error"] = "aucune preference sauvegardee"
		return out
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if f == null:
		out["error"] = "lecture impossible : " + CHEMIN
		return out
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(donnees) != TYPE_DICTIONARY:
		out["error"] = "fichier de preferences corrompu"
		return out
	_valeurs = donnees as Dictionary
	out["ok"] = true
	out["cles"] = _valeurs.size()
	return out

func count() -> int:
	return _valeurs.size()

func clear_prefs() -> void:
	_valeurs.clear()
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/ui_prefs.gd" $UiPrefs

# ---------------------------------------------------------------------------
# 3. ui_prefs_test.gd : 7 tests headless
# ---------------------------------------------------------------------------
$UiPrefsTest = @'
extends RefCounted
## tests headless de UiPrefs. dossier d essai user://mk_uiprefs_test/
## nettoye recursivement.

const TMP: String = "user://mk_uiprefs_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = chemin + "/" + nom
		if d.current_is_dir():
			_rmpath(plein)
		else:
			d.remove(nom)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _up() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/ui_prefs.gd").new()

func test_set_get_typees() -> String:
	_wipe()
	var up: RefCounted = _up()
	up.call("set_pref", "panneau", "memoire")
	up.call("set_pref", "largeur", 1280)
	up.call("set_pref", "zoom", 1.5)
	up.call("set_pref", "accords", true)
	if str(up.call("get_pref", "panneau", "")) != "memoire":
		return "valeur String attendue"
	if int(up.call("get_pref", "largeur", 0)) != 1280:
		return "valeur int attendue"
	if absf(float(up.call("get_pref", "zoom", 0.0)) - 1.5) > 0.001:
		return "valeur float attendue"
	if not bool(up.call("get_pref", "accords", false)):
		return "valeur bool attendue"
	return ""

func test_cle_invalide() -> String:
	_wipe()
	var up: RefCounted = _up()
	var r1: Dictionary = up.call("set_pref", "MAUVAIS Nom", 1)
	if bool(r1.get("ok", true)):
		return "une cle invalide devrait etre refusee"
	var r2: Dictionary = up.call("set_pref", "", 1)
	if bool(r2.get("ok", true)):
		return "une cle vide devrait etre refusee"
	return ""

func test_type_invalide() -> String:
	_wipe()
	var up: RefCounted = _up()
	var r: Dictionary = up.call("set_pref", "objet", {"x": 1})
	if bool(r.get("ok", true)):
		return "un type non persistable devrait etre refuse"
	return ""

func test_defaut() -> String:
	_wipe()
	var up: RefCounted = _up()
	if str(up.call("get_pref", "inconnue", "defaut")) != "defaut":
		return "la valeur par defaut devrait etre rendue pour une cle inconnue"
	return ""

func test_sauver_charger() -> String:
	_wipe()
	var up: RefCounted = _up()
	up.call("set_pref", "panneau", "tests")
	up.call("set_pref", "largeur", 800)
	var s: Dictionary = up.call("save_prefs")
	if not bool(s.get("ok", false)):
		return "sauvegarde refusee : " + str(s.get("error", ""))
	if int(s.get("cles", -1)) != 2:
		return "2 cles attendues a la sauvegarde"
	var up2: RefCounted = _up()
	var l: Dictionary = up2.call("load_prefs")
	if not bool(l.get("ok", false)):
		return "chargement refuse : " + str(l.get("error", ""))
	if str(up2.call("get_pref", "panneau", "")) != "tests":
		return "la preference devrait survivre au cycle sauver/charger"
	if int(up2.call("get_pref", "largeur", 0)) != 800:
		return "la preference entiere devrait survivre au cycle"
	return ""

func test_fichier_corrompu() -> String:
	_wipe()
	var up: RefCounted = _up()
	var f: FileAccess = FileAccess.open(TMP + "/x.json", FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	DirAccess.make_dir_recursive_absolute("user://ia")
	var f2: FileAccess = FileAccess.open("user://ia/ui_prefs.json", FileAccess.WRITE)
	f2.store_string("pas du json ]]")
	f2.close()
	var l: Dictionary = up.call("load_prefs")
	if bool(l.get("ok", true)):
		return "un fichier corrompu devrait echouer"
	if not str(l.get("error", "")).contains("corrompu"):
		return "le message devrait signaler la corruption"
	return ""

func test_plafond() -> String:
	_wipe()
	var up: RefCounted = _up()
	for i: int in range(64):
		var r: Dictionary = up.call("set_pref", "cle_" + str(i), i)
		if not bool(r.get("ok", false)):
			return "la cle " + str(i) + " devrait etre acceptee"
	var r64: Dictionary = up.call("set_pref", "cle_64", 64)
	if bool(r64.get("ok", true)):
		return "le plafond de 64 cles devrait s appliquer"
	var maj: Dictionary = up.call("set_pref", "cle_0", 100)
	if not bool(maj.get("ok", false)):
		return "mettre a jour une cle existante devrait rester possible"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/ui_prefs_test.gd" $UiPrefsTest

# ---------------------------------------------------------------------------
# 5. ui_toast.gd : messages transitoires (class_name UiToast)
# ---------------------------------------------------------------------------
$UiToast = @'
class_name UiToast
extends RefCounted
## UiToast : messages transitoires de l interface. push(texte,
## duree_s, maintenant_s) ajoute un message horodate par son instant
## d expiration ; actifs(now) renvoie les messages non expires
## (texte, reste_s) et purge les autres ; au-dela de PLAFOND, le
## plus ancien est evince. durees bornees (DUREE_MIN, DUREE_MAX).
## horodatage passe en parametre : testable headless. ascii pur,
## typage strict, tabs, aucun reseau.

const PLAFOND: int = 5
const DUREE_MIN: float = 1.0
const DUREE_MAX: float = 30.0

var _messages: Array = []

func push(texte: String, duree_s: float, maintenant_s: float) -> void:
	if texte.strip_edges() == "":
		return
	var d: float = clampf(duree_s, DUREE_MIN, DUREE_MAX)
	(_messages as Array).append({"texte": texte, "expire": maintenant_s + d})
	while (_messages as Array).size() > PLAFOND:
		(_messages as Array).pop_at(0)

func actifs(maintenant_s: float) -> Array:
	var out: Array = []
	var vivants: Array = []
	for m in (_messages as Array):
		var md: Dictionary = m
		var expire: float = float(md.get("expire", 0.0))
		if expire > maintenant_s:
			(vivants as Array).append(md)
			(out as Array).append({"texte": str(md.get("texte", "")), "reste_s": expire - maintenant_s})
	_messages = vivants
	return out

func vide() -> bool:
	return (_messages as Array).is_empty()
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/ui_toast.gd" $UiToast

# ---------------------------------------------------------------------------
# 6. ui_toast_test.gd : 7 tests headless
# ---------------------------------------------------------------------------
$UiToastTest = @'
extends RefCounted
## tests headless de UiToast. aucun fichier, aucun reseau.

func _ut() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/ui_toast.gd").new()

func test_push_et_actifs() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "sauvegarde ok", 5.0, 100.0)
	var a: Array = ut.call("actifs", 101.0)
	if a.size() != 1:
		return "1 message actif attendu"
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "sauvegarde ok":
		return "le texte du message devrait etre conserve"
	if float(m.get("reste_s", 0.0)) < 3.9 or float(m.get("reste_s", 0.0)) > 4.1:
		return "reste attendu : environ 4 secondes"
	return ""

func test_expiration_purge() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "bref", 2.0, 100.0)
	ut.call("push", "long", 20.0, 101.0)
	var a: Array = ut.call("actifs", 103.0)
	if a.size() != 1:
		return "le message expire devrait etre purge"
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "long":
		return "le message long devrait rester actif"
	return ""

func test_duree_bornee() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "trop long", 500.0, 0.0)
	var a: Array = ut.call("actifs", 1.0)
	var m: Dictionary = a[0] as Dictionary
	if float(m.get("reste_s", 0.0)) > 30.1:
		return "la duree devrait etre plafonnee a DUREE_MAX"
	ut.call("push", "trop court", 0.01, 0.0)
	var b: Array = ut.call("actifs", 0.5)
	if b.size() != 2:
		return "les deux messages devraient etre actifs"
	var court: Dictionary = b[1] as Dictionary
	if str(court.get("texte", "")) != "trop court":
		return "le message court devrait etre le dernier"
	if float(court.get("reste_s", 0.0)) < 0.4 or float(court.get("reste_s", 0.0)) > 0.6:
		return "la duree devrait etre relevee a DUREE_MIN (reste d environ 0,5 s)"
	return ""

func test_plafond_evine_ancien() -> String:
	var ut: RefCounted = _ut()
	for i in range(7):
		ut.call("push", "m" + str(i), 60.0, float(i))
	var a: Array = ut.call("actifs", 0.5)
	if a.size() != 5:
		return "le plafond devrait limiter a 5 messages"
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "m2":
		return "les plus anciens devraient etre evines (m2 attendu)"
	return ""

func test_texte_vide_ignore() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "   ", 5.0, 0.0)
	if not bool(ut.call("vide")):
		return "un texte vide devrait etre ignore"
	return ""

func test_vide() -> String:
	var ut: RefCounted = _ut()
	if not bool(ut.call("vide")):
		return "un UiToast neuf devrait etre vide"
	ut.call("push", "x", 1.0, 0.0)
	ut.call("actifs", 100.0)
	if not bool(ut.call("vide")):
		return "apres purge, le toast devrait etre vide"
	return ""

func test_ordre_chronologique() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "premier", 10.0, 0.0)
	ut.call("push", "second", 10.0, 1.0)
	var a: Array = ut.call("actifs", 2.0)
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "premier":
		return "l ordre d arrivee devrait etre conserve"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/ui_toast_test.gd" $UiToastTest


# ---------------------------------------------------------------------------
# 4. verification reelle du monolithe (ascii, walrus, accolades)
#    v6.47 : le message final pretendait une verification jamais
#    executee ; elle est maintenant reelle et fatale en cas d echec.
# ---------------------------------------------------------------------------
$AllScripts = @($MainGd, $UiPrefs, $UiPrefsTest, $UiToast, $UiToastTest)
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

Write-Host "[UI] Interface v6.52 installee et verifiee (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[UI] nouveautes v6.40 : /md, /path, /cron, /num, /uniq ; documents de l interface deplaces dans build_mandelkraft_uidocs.ps1." -ForegroundColor Green
