#  v6.45 : correction : en-tete YAML commente (lignes 6-9), ligne de changelog commentee (ligne 41), 32 virgules manquantes ajoutees dans les dictionnaires fr/en de LocalText, cle path dupliquee supprimee (fr et en). RE-COPIER ce monolithe.

#  v6.44 : 5 cles fr + 5 cles en ajoutees (macro, share, logview,
#  focus, onboard) pour les 5 nouveaux monolithes v6.44.

#  v6.43 : 5 cles fr + 5 cles en ajoutees (auth, binds, plugins,
#  updates, mbench) pour les 5 nouveaux monolithes v6.43.
# name: "build_mandelkraft_i18nkit-v6-42"
# title: "build_mandelkraft_i18nkit.ps1 (v6.42)"
# type: "code"
# language: "powershell"

#  v6.42 : 5 cles fr + 5 cles en ajoutees (sandbox, locks, ctx,
#  ttsq, pointer) pour les 5 nouveaux monolithes v6.42.


#  v6.39 : 5 nouvelles cles de traduction fr / en : rand, hex, uuid, table,
#  v6.41 : DECOUPAGE : SpellCheck demenage dans le nouveau monolithe
#  build_mandelkraft_spellkit.ps1 (contenu byte-exact, chemins inchanges) ;
#  5 nouvelles cles de traduction fr / en : helpdoc, tooltip, testrep, enet,
#  chunk (5 nouveaux monolithes v6.41).
#  semver (5 nouveaux monolithes v6.39).
# ============================================================================
#  build_mandelkraft_i18nkit.ps1 - MONOLITHE I18N v6.31 (DECOUPAGE)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  v6.31 : decoupage du monolithe helpkit (accord de Jules) : le dictionnaire
#  LocalText grossit a chaque version (nouvelles cles fr / en a chaque
#  livraison) alors que l aide en ligne (HelpDoc, TooltipDoc) est stable ;
#  LocalText est isole ici. Contenu du module et des tests conserve a
#  l identique ; chemin du fichier inchange
#  (addons/mandelkrafter/ai/core/local_text.gd) : HelpDoc, TooltipDoc,
#  LangPack (langkit) et tous les appelants t() / t2() continuent de
#  fonctionner sans modification. L ancien build_mandelkraft_helpkit.ps1
#  est re-livre sans LocalText.
#  contenu :
#   - addons/mandelkrafter/ai/core/local_text.gd : LocalText (class_name,
#     RefCounted) : dictionnaire fr / en, t() et t2(), repli fr, branchement
#     optionnel sur LangPack (monolithe langkit) ;
#   - tests/local_text_test.gd : 7 tests headless (aucun disque).
#  v6.38 : 5 nouvelles cles de traduction fr / en : color, pass, unit, wc,
#  slug (5 nouveaux monolithes v6.38).
#  v6.37 : 5 nouvelles cles de traduction fr / en : recent, calc, json,
#  b64, time (5 nouveaux monolithes v6.37) ; puis v6.36 : grep, todo, loc, quick, alias.
#  v6.35 : 5 nouvelles cles de traduction fr / en : backup, dirdiff,
#  journal, stats, tpl (5 nouveaux monolithes v6.35).
#  v6.34 : fusion du monolithe spellcheck (accord de Jules) : meme domaine
#  langue et texte (LocalText traduit l interface, SpellCheck corrige
#  l orthographe des textes saisis). Contenu du module et des tests conserve
#  a l identique ; chemin de spell_check.gd inchange : TOOLs spell_check et
#  spell_add, commande /spell inchanges. L ancien
#  build_mandelkraft_spellcheck.ps1 doit etre SUPPRIME du dossier generateur.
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

Write-Host "[I18NKIT] installation du module i18n + correcteur v6.39..." -ForegroundColor Cyan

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
# 1. LocalText (addons/mandelkrafter/ai/core/local_text.gd) : class_name RefCounted.
#    typage strict, ascii, tabs.
# ---------------------------------------------------------------------------
$LocalText = @'
class_name LocalText
extends RefCounted
## LocalText : dictionnaire de traduction fr / en de l interface.
##  - t(cle) : texte de la langue active, la cle si inconnue ;
##  - t2(cle, detail) : message localise + detail libre concatene ;
##  - set_langue : fr ou en (autre langue refusee) ;
##  - available : langues couvertes.
## couvre l interface, les rapports d erreurs et les messages systeme.
## typage strict, ascii.

const FR: Dictionary = {
	"executer": "executer la tache ou la commande saisie",
	"actualiser": "recharger la liste depuis le disque",
	"verifier": "validation headless du fichier ouvert",
	"enregistrer": "ecrire le fichier ou le souvenir sur le disque",
	"differences": "comparer l original et le contenu actuel de l editeur",
	"tests": "banc de tests headless (97 tests et plus)",
	"mission": "mission multi-agents : architecte, codeurs, testeur",
	"mem": "souvenirs durables et contexte permanent",
	"saga": "cle du connecteur cloud (modeles gemini-)",
	"perf": "mode de ressources : eco, equilibre, performance, auto",
	"img": "generation d images procedurales avec apercu",
	"diffview": "vue de differences coloree cote a cote",
	"debug": "diagnostic : audit du code et memoire",
	"spell": "correcteur orthographique des commentaires",
	"prefs": "preferences persistantes de l IDE",
	"patchvis": "previsualisation coloree d un patch unifie",
	"plan": "plan de taches partage avec l agent",
	"snip": "bibliotheque de snippets reutilisables",
	"hist": "historique des commandes (fleches et Tab)",
	"store": "etat global partage (registre cle-valeur)",
	"undo": "annuler la derniere modification",
	"redo": "retablir la derniere annulation",
	"watch": "surveiller les scripts du projet en continu",
	"detach": "detacher la console dans une fenetre",
	"ws": "espace de travail isole pour les ecritures",
	"err_module": "module absent : executez le monolithe correspondant",
	"err_write": "ecriture refusee (fichier invalide ou hors projet)",
	"err_patch": "patch refuse : segment ancien introuvable",
	"err_reseau": "erreur reseau : connexion interrompue",
	"err_json": "structure json invalide",
	"err_ram": "memoire disponible insuffisante : mode eco active",
	"err_ollama": "modele local injoignable : nouvelle tentative en cours",
	"err_backup": "restauration depuis la sauvegarde effectuee",
	"sys_demarrage": "environnement pret",
	"sys_sauvegarde": "etat sauvegarde",
	"sys_indexation": "indexation du projet terminee",
	"sys_maj": "mise a jour terminee",
	"telem": "metriques de l IDE : instantane de telemetrie",
	"sched": "ordonnanceur de taches : file par priorite",
	"assets": "actifs des projets du workspace : images liees et empreintes",
	"proof": "boucle de preuve : essais du banc, preuves, alternatives",
	"heart": "battement de coeur reseau : pairs surveilles et ruptures",
	"prompts": "bibliotheque de prompts versionnes par role d agent",
	"tools": "registre des outils : catalogue et validation des arguments",
	"arbitre": "arbitre de consensus : comparaison des propositions d agents",
	"vault": "coffre chiffre AES 256 : secrets jamais en clair sur le disque",
	"bench": "banc de performances : mesures min / moyenne / max par banc",
	"theme": "themes de l interface : sombre, clair, contraste et personnalises",
	"route": "routeur de modeles : chaine par tache, degradation par charge, repli",
	"doc": "extraction de documentation : classes, methodes et commentaires des scripts",
	"purge": "purge des sauvegardes .bak de plus de 24 heures, projet et configuration",
	"iso": "isolation stricte des missions : chaque mission est confinee dans son sandbox",
	"webhook": "webhooks de sante : notification externe des evenements de deploiement",
	"lint": "analyse statique des scripts avant ecriture : typage, indentation, pieges connus",
	"tokens": "budget de contexte : estimation des tokens et troncature par blocs",
	"vram": "budget VRAM : empreinte video estimee des modeles locaux avant chargement",
	"models": "catalogue des modeles Gemini du connecteur saga : /models liste, /model <nom> bascule",
	"ast": "analyse structurelle gdscript avant ecriture : arbre d indentations, typage, membres dupliques",
	"history": "versions horodatees des fichiers ecrits par l IDE : /history <fichier> liste, restauration via TOOL history_restore",
	"csv": "tableurs csv : /csv <fichier> [delimiteur] parse, TOOL csv_serialize produit du csv cite",
	"quota": "quotas d appels fenetre glissante (60 s et 3600 s) par categorie : /quota liste les etats",
	"marks": "signets annotes fichier + ligne + note : /marks liste, TOOL bookmark_add cree, bookmark_search cherche",
	"metrics": "metriques d activite de l IDE : compteurs par evenement, top 10, /metrics affiche",
	"schema": "validation de schemas JSON nommes + detection des versions obsoletes : /schema affiche, TOOL schema_check valide un objet ou un fichier",
	"fsm": "machine a etats finis des missions (idle, planification, code, test, valide, echec, arret) : /fsm affiche l etat et l historique",
	"build": "builds de production headless via export_presets.cfg : /build liste les presets, /build <preset> <dest> lance le build",
	"imports": "cache des metadonnees d importation + preload asynchrone : /imports affiche le cache et les ressources desynchronisees",
	"crash": "garde d etat critique + detection de gel du fil principal : /crash affiche le rapport et les anomalies enregistrees",
	"env": "diagnostic d environnement de la machine et du projet : /env lance toutes les verifications et affiche le bilan",
	"pack": "empaquetage d un dossier en zip avec manifeste et empreintes : /pack <dossier> <zip> <nom>, TOOL mod_pack",
	"rollback": "retour arriere apres 3 essais identiques en echec (pont proofloop) : /rollback affiche les instantanes, TOOL rollback_snapshot avant modification",
	"shaders": "pre-compilation des shaders au demarrage : /shaders lance le chargement anticipe et affiche l avancement",
	"accounts": "comptes multi-utilisateurs du hub ENet (sel + empreinte salee, jamais de mot de passe en clair) : /accounts liste, TOOL account_register cree",
	"notif": "notifications priorisees de l agent (info, avertissement, erreur ; file plafonnee a 128, dedoublonnage de la non-lue identique consecutive) : /notif liste, TOOL notify_send emet, TOOL notify_list filtre",
	"keys": "raccourcis clavier reassignables de l IDE (conflit refuse, persistance user://ia/keybinds.json) : /keys liste, /keys <action> <raccourci> reassigne, TOOL keybind_set",
	"fmt": "formattage GDScript avant ecriture (indentation 4 espaces -> 1 tabulation, fins de ligne, lignes vides, fin de fichier ; blocs de chaine triple preserves) : /fmt <fichier>, /fmt dir <dossier>, TOOL fmt_source",
	"docgen": "generation d une documentation markdown de reference des .gd (class_name, extends, membres + commentaires ## attaches) : /docgen [racine], TOOL docgen_generate",
	"clip": "historique de presse-papiers partage editeur / agent (dedoublonnage consecutif, plafond 64, troncature 4000) : /clip liste, TOOL clip_push ajoute, TOOL clip_list filtre",
	"changelog": "journal des livraisons du projet (version validee, persistance atomique user://ia/changelog.json, plafond 256 entrees) : /changelog liste, TOOL changelog_add ajoute, TOOL changelog_list filtre",
	"mermaid": "export mermaid pur d un bilan de tests ou d un graphe noeuds / aretes (noeuds rectangles, aucune accolade en sortie) : /mermaid apercu, TOOL mermaid_export exporte",
	"backoff": "replis exponentiels purs (aucun reseau) : delai initial 500 ms, facteur 2, plafond 30000 ms, jitter deterministe : /backoff affiche le plan, TOOL backoff_plan calcule",
	"backup": "sauvegardes horodatees avec rotation (10 snapshots, exclusions .godot, .git, .bak, .tmp) : /backup cree, /backup list liste, /backup restore stamp dest restaure",
	"dirdiff": "comparaison de deux arborescences (ajouts, suppressions, modifies par taille puis empreinte sha256) : /dirdiff chemin_a chemin_b",
	"journal": "journal de bord horodate (plafond 256 entrees, tags, export markdown) : /journal liste, /journal add texte, /journal tag t, /journal chercher mot",
	"stats": "agregateur de mesures (series plafonnees a 512, min, max, moyenne, p50, p90, p95) : /stats [cle], /stats rec cle valeur",
	"tpl": "gabarits a variables {{cle}} (variable manquante = refus integral) : /tpl liste, /tpl nom [cle=val;...]",
	"grep": "recherche par expression reguliere dans les fichiers texte du projet (plafond 200 resultats) : /grep motif [dossier]",
	"todo": "marqueurs de travail en attente (TODO, FIXME, NOTE, HACK, XXX) : /todo [marque]",
	"loc": "statistiques de lignes de code par extension (code, commentaires, vides) : /loc [dossier]",
	"quick": "ouverture rapide par fragment de nom (index du projet, top 20) : /quick fragment [dossier]",
	"recent": "fichiers recemment ouverts (plafond 50, plus recent en tete) : /recent",
	"calc": "calculatrice arithmetique sure (pas d eval) : /calc expression",
	"json": "lecture pointee d un fichier JSON : /json fichier chemin.pointe",
	"b64": "encodage et decodage base64 : /b64 enc texte, /b64 dec base64",
	"time": "temps passe par tache (sessions horodatees) : /time, /time tache, /time stop",
	"color": "contraste et lisibilite de couleurs (WCAG) : /color hex_a hex_b",
	"pass": "jeton securise deterministe par graine : /pass [longueur]",
	"unit": "conversions d unites (octets, durees) : /unit valeur de vers",
	"wc": "comptage mots / lignes / caracteres d un fichier : /wc fichier",
	"slug": "slug ascii sur pour noms de fichiers : /slug texte",
	"helpdoc": "aide vivante : /helpdoc [cle | add cle texte]",
	"tooltip": "infobulles localisees : /tooltip chemin fr [en] | apply",
	"testrep": "verdict du banc headless : /testrep sortie_json",
	"enet": "hub reseau ENet : /enet [server port | client hote | stop]",
	"chunk": "blocs base64 : /chunk decoupe texte | reassemble json",
	"sandbox": "isolation chemins : /sandbox verifie un chemin [mission]",
	"locks": "verrous ecriture : /locks etat des verrous",
	"ctx": "anti-derive : /ctx <objectif> compacte le contexte",
	"ttsq": "file vocale : /ttsq <segment> | /ttsq purge",
	"pointer": "visite guidee : /pointer pointeur lumineux",
	"auth": "authentification : /auth definir <pin> | /auth verifier <pin>",
	"binds": "raccourcis : /binds liste | /binds definir <action> <touches>",
	"plugins": "plugins : /plugins liste | /plugins activer <nom> on|off",
	"updates": "mises a jour : /updates etat des marqueurs de version",
	"mbench": "banc modeles : /mbench rapport | /mbench purger",
	"macro": "macros : /macro liste | /macro <nom> rejouer",
	"share": "paquets : /share liste | /share verifier <nom>",
	"logview": "journal : /logview <mot> | /logview purger",
	"focus": "concentration : /focus <tours> | /focus off",
	"onboard": "premier demarrage : /onboard rapport | /onboard cocher <etape>",
	"md": "rendu markdown minimal vers texte : /md texte",
	"path": "normalisation de chemin : /path chemin [base]",
	"cron": "prochaines occurrences crontab : /cron regle [nb]",
	"num": "formatage de nombres : /num nombre mode [dec]",
	"uniq": "dedoublonnage de lignes : /uniq texte [casse] [tri]",
	"rand": "valeur aleatoire deterministe par graine : /rand [mini maxi]",
	"hex": "dump hexadecimal lisible d un texte : /hex texte",
	"uuid": "identifiant unique deterministe : /uuid [lot]",
	"table": "tableau texte monospace : /table col1,col2 val1a|val1b;...",
	"semver": "comparaison de versions semver : /semver a b",
	"alias": "alias de commandes persistants (un seul niveau d expansion) : /alias liste, /alias nom expansion..."
}

const EN: Dictionary = {
	"executer": "run the typed task or command",
	"actualiser": "reload the list from disk",
	"verifier": "headless validation of the open file",
	"enregistrer": "write the file or memory to disk",
	"differences": "compare original with current editor content",
	"tests": "headless test bench (97 tests and more)",
	"mission": "multi-agent mission: architect, coders, tester",
	"mem": "durable memories and permanent context",
	"saga": "cloud connector key (gemini- models)",
	"perf": "resource mode: eco, balanced, performance, auto",
	"img": "procedural image generation with preview",
	"diffview": "colored side-by-side diff view",
	"debug": "diagnostics: code audit and memory",
	"spell": "spell checker for comments",
	"prefs": "persistent IDE preferences",
	"patchvis": "colored preview of a unified patch",
	"plan": "task plan shared with the agent",
	"snip": "reusable snippet library",
	"hist": "command history (arrows and Tab)",
	"store": "shared global state (key-value registry)",
	"undo": "undo the last change",
	"redo": "redo the last undo",
	"watch": "watch project scripts continuously",
	"detach": "detach the console into a window",
	"ws": "isolated workspace for writes",
	"err_module": "missing module: run the matching monolith",
	"err_write": "write refused (invalid file or outside project)",
	"err_patch": "patch refused: old segment not found",
	"err_reseau": "network error: connection lost",
	"err_json": "invalid json structure",
	"err_ram": "low memory: eco mode enabled",
	"err_ollama": "local model unreachable: retrying",
	"err_backup": "restored from backup",
	"sys_demarrage": "environment ready",
	"sys_sauvegarde": "state saved",
	"sys_indexation": "project indexing done",
	"sys_maj": "update complete",
	"telem": "IDE metrics: telemetry snapshot",
	"sched": "task scheduler: priority queue",
	"assets": "workspace project assets: linked images and hashes",
	"proof": "proof loop: test runs, proofs, alternatives",
	"heart": "network heartbeat: watched peers and ruptures",
	"prompts": "versioned prompt library per agent role",
	"tools": "tool registry: catalog and argument validation",
	"arbitre": "consensus arbitrator: agent proposal comparison",
	"vault": "AES 256 encrypted vault: plaintext never on disk",
	"bench": "benchmark suite: min / average / max per bench",
	"theme": "interface themes: dark, light, contrast and custom ones",
	"route": "model router: chain per task, load degradation, fallback",
	"doc": "documentation extraction: classes, methods and script comments",
	"purge": "purge of .bak backups older than 24 hours, project and configuration",
	"iso": "strict mission isolation: each mission is confined to its sandbox",
	"webhook": "health webhooks: external notification of deployment events",
	"lint": "static analysis of scripts before writing: typing, indentation, known traps",
	"tokens": "context budget: token estimation and block-wise truncation",
	"vram": "VRAM budget: estimated video memory footprint of local models",
	"models": "Gemini model catalog of the saga connector: /models lists, /model <name> switches",
	"ast": "gdscript structural analysis before writing: indentation tree, typing, duplicate members",
	"history": "timestamped file versions written by the IDE: /history <file> lists, restore via TOOL history_restore",
	"csv": "csv sheets: /csv <file> [delimiter] parses, TOOL csv_serialize produces quoted csv",
	"quota": "sliding-window call quotas (60 s and 3600 s) per category: /quota lists states",
	"marks": "annotated bookmarks file + line + note: /marks lists, TOOL bookmark_add creates, bookmark_search searches",
	"metrics": "IDE activity metrics: counters per event, top 10, /metrics displays",
	"schema": "validation of named JSON schemas + obsolete version detection: /schema displays, TOOL schema_check validates an object or a file",
	"fsm": "finite state machine of missions (idle, planification, code, test, valide, echec, arret): /fsm displays state and history",
	"build": "headless production builds via export_presets.cfg: /build lists presets, /build <preset> <dest> runs the build",
	"imports": "import metadata cache + async preload: /imports displays the cache and out-of-sync resources",
	"crash": "critical state guard + main thread freeze detection: /crash displays the report and recorded anomalies",
	"env": "machine and project environment diagnostic: /env runs every check and displays the report",
	"pack": "folder packaging into a zip with manifest and hashes: /pack <folder> <zip> <name>, TOOL mod_pack",
	"rollback": "rollback after 3 identical failed attempts (proofloop bridge): /rollback displays snapshots, TOOL rollback_snapshot before edits",
	"shaders": "shader pre-compilation at startup: /shaders starts the warmup and displays progress",
	"accounts": "multi-user accounts of the ENet hub (salt + salted hash, never a plain password): /accounts lists, TOOL account_register creates",
	"notif": "prioritized agent notifications (info, warning, error; queue capped at 128, consecutive identical unread deduplicated): /notif lists, TOOL notify_send emits, TOOL notify_list filters",
	"keys": "reassignable IDE keyboard shortcuts (conflict refused, persisted to user://ia/keybinds.json): /keys lists, /keys <action> <shortcut> rebinds, TOOL keybind_set",
	"fmt": "GDScript formatting before writing (4 spaces -> 1 tab indentation, line ends, blank lines, file end; triple-quoted blocks preserved): /fmt <file>, /fmt dir <folder>, TOOL fmt_source",
	"docgen": "markdown reference documentation generation from .gd files (class_name, extends, members + attached ## comments): /docgen [root], TOOL docgen_generate",
	"clip": "shared editor / agent clipboard history (consecutive dedup, cap 64, truncation 4000): /clip lists, TOOL clip_push adds, TOOL clip_list filters",
	"changelog": "project delivery journal (validated version, atomic persistence to user://ia/changelog.json, cap 256 entries): /changelog lists, TOOL changelog_add adds, TOOL changelog_list filters",
	"mermaid": "pure mermaid export of a test report or a nodes / edges graph (rectangle nodes, no braces in output): /mermaid previews, TOOL mermaid_export exports",
	"backoff": "pure exponential backoff (no network): 500 ms initial delay, factor 2, 30000 ms cap, deterministic jitter: /backoff shows the plan, TOOL backoff_plan computes",
	"backup": "timestamped backups with rotation (10 snapshots, .godot/.git/.bak/.tmp excluded): /backup creates, /backup list lists, /backup restore stamp dest restores",
	"dirdiff": "comparison of two directory trees (additions, deletions, modified by size then sha256 digest): /dirdiff path_a path_b",
	"journal": "timestamped journal (cap 256 entries, tags, markdown export): /journal lists, /journal add text, /journal tag t, /journal chercher word",
	"stats": "measurement aggregator (series capped at 512, min, max, mean, p50, p90, p95): /stats [key], /stats rec key value",
	"tpl": "templates with {{key}} variables (missing variable = full refusal): /tpl lists, /tpl name [key=val;...]",
	"grep": "regular expression search across the project text files (200 results cap): /grep pattern [folder]",
	"todo": "pending work markers (TODO, FIXME, NOTE, HACK, XXX): /todo [marker]",
	"loc": "lines of code statistics per extension (code, comments, blank): /loc [folder]",
	"quick": "quick open by name fragment (project index, top 20): /quick fragment [folder]",
	"recent": "recently opened files (cap 50, newest first): /recent",
	"calc": "safe arithmetic calculator (no eval): /calc expression",
	"json": "pointed read of a JSON file: /json file dotted.path",
	"b64": "base64 encoding and decoding: /b64 enc text, /b64 dec base64",
	"time": "time spent per task (timestamped sessions): /time, /time task, /time stop",
	"color": "color contrast and readability (WCAG): /color hex_a hex_b",
	"pass": "deterministic secure token per seed: /pass [length]",
	"unit": "unit conversions (bytes, durations): /unit value from to",
	"wc": "word / line / character count of a file: /wc file",
	"slug": "safe ascii slug for file names: /slug text",
	"helpdoc": "living help: /helpdoc [key | add key text]",
	"tooltip": "localized tooltips: /tooltip path fr [en] | apply",
	"testrep": "headless bench verdict: /testrep json_output",
	"enet": "ENet network hub: /enet [server port | client host | stop]",
	"chunk": "base64 chunks: /chunk cut text | reassemble json",
	"md": "minimal markdown to plain text: /md text",
	"sandbox": "path isolation: /sandbox checks a path [mission]",
	"locks": "write locks: /locks lock state",
	"ctx": "anti-drift: /ctx <goal> compacts context",
	"ttsq": "speech queue: /ttsq <segment> | /ttsq purge",
	"pointer": "guided tour: /pointer light pointer",
	"auth": "authentication: /auth set <pin> | /auth check <pin>",
	"binds": "keybinds: /binds list | /binds set <action> <keys>",
	"plugins": "plugins: /plugins list | /plugins enable <name> on|off",
	"updates": "updates: /updates version marker state",
	"mbench": "model bench: /mbench report | /mbench purge",
	"macro": "macros: /macro list | /macro <name> replay",
	"share": "packs: /share list | /share check <name>",
	"logview": "journal: /logview <word> | /logview purge",
	"focus": "focus mode: /focus <turns> | /focus off",
	"onboard": "onboarding: /onboard report | /onboard check <step>",
	"path": "path normalization: /path path [base]",
	"cron": "next crontab occurrences: /cron rule [nb]",
	"num": "safe number formatting: /num number mode [dec]",
	"uniq": "line deduplication: /uniq text [case] [sort]",
	"rand": "deterministic random value per seed: /rand [min max]",
	"hex": "readable hexadecimal dump of text: /hex text",
	"uuid": "deterministic unique identifier: /uuid [batch]",
	"table": "monospace text table: /table col1,col2 val1a|val1b;...",
	"semver": "semver comparison: /semver a b",
	"alias": "persistent command aliases (single expansion level): /alias lists, /alias name expansion..."
}

var langue: String = "fr"
static var _pack_script: GDScript = null

func _lang_pack() -> RefCounted:
	## pont langkit (v6.19) : quand le monolithe langkit est present,
	## LangPack fait autorite (bases fr/en + packs chargeables) ; LocalText
	## reste autonome sinon (aucune dependance obligatoire). le script est
	## resolu UNE SEULE fois puis mis en cache statique.
	if _pack_script == null:
		var p: String = "res://addons/mandelkrafter/ai/core/lang_pack.gd"
		if ResourceLoader.exists(p):
			_pack_script = load(p) as GDScript
	if _pack_script != null:
		return _pack_script.new()
	return null

func set_langue(l: String) -> bool:
	var v: String = l.strip_edges().to_lower()
	var pack: RefCounted = _lang_pack()
	if pack != null:
		var eff: String = String(pack.call("set_langue", v))
		if eff != v:
			return false
		langue = v
		return true
	if v != "fr" and v != "en":
		return false
	langue = v
	return true

func t(cle: String) -> String:
	var pack: RefCounted = _lang_pack()
	if pack != null and bool(pack.call("has_key", cle)):
		return String(pack.call("t", cle))
	var dico: Dictionary = FR
	if langue == "en":
		dico = EN
	if dico.has(cle):
		return String(dico[cle])
	return cle

func t2(cle: String, detail: String) -> String:
	## message localise suivi d un detail libre (evite les gabarits a
	## accolades, piege connu des chaines literales).
	var base: String = t(cle)
	if detail.strip_edges() == "":
		return base
	return base + " : " + detail.strip_edges()

func available() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray(["fr", "en"])
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/local_text.gd" $LocalText

# ---------------------------------------------------------------------------
# 2. tests/local_text_test.gd : 7 tests headless (aucun disque).
# ---------------------------------------------------------------------------
$LocalTextTest = @'
extends RefCounted
## tests de LocalText : francais par defaut, anglais, langue invalide
## refusee, cle absente renvoyee telle quelle.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/local_text.gd").new()

func test_fr_defaut() -> String:
	var m: RefCounted = _make()
	var t: String = String(m.call("t", "undo"))
	if t == "" or t == "undo":
		return "la cle undo devrait avoir un texte francais"
	return ""

func test_en() -> String:
	var m: RefCounted = _make()
	if not bool(m.call("set_langue", "en")):
		return "la langue en devrait etre acceptee"
	var t: String = String(m.call("t", "undo"))
	if t == "" or t == "undo":
		return "la cle undo devrait avoir un texte anglais"
	return ""

func test_langue_invalide() -> String:
	var m: RefCounted = _make()
	if bool(m.call("set_langue", "de")):
		return "une langue non couverte devrait etre refusee"
	if not bool(m.call("set_langue", "FR")):
		return "la casse de la langue devrait etre pliee"
	return ""

func test_cle_absente() -> String:
	var m: RefCounted = _make()
	var t: String = String(m.call("t", "cle_absente_zzz"))
	if t != "cle_absente_zzz":
		return "une cle absente devrait renvoyer la cle"
	return ""

func test_cles_erreurs() -> String:
	var m: RefCounted = _make()
	var t: String = String(m.call("t", "err_module"))
	if t == "" or t == "err_module":
		return "la cle err_module devrait avoir un texte francais"
	if not bool(m.call("set_langue", "en")):
		return "la langue en devrait etre acceptee"
	var te: String = String(m.call("t", "err_module"))
	if te == t:
		return "la cle err_module devrait changer selon la langue"
	return ""

func test_t2() -> String:
	var m: RefCounted = _make()
	var s: String = String(m.call("t2", "err_json", "ligne 12"))
	if not s.contains("structure json invalide") or not s.contains("ligne 12"):
		return "t2 devrait concatener message localise et detail"
	var s2: String = String(m.call("t2", "sys_demarrage", ""))
	if s2.contains(" : "):
		return "t2 sans detail ne devrait pas ajouter de separateur"
	return ""

func test_pont_langpack() -> String:
	## v6.19 : avec le monolithe langkit present, LangPack fait autorite ;
	## le pont ne doit casser AUCUNE cle locale (meme texte final, que le
	## pont soit actif ou non) et refuser une langue inconnue.
	var m: RefCounted = _make()
	if not bool(m.call("set_langue", "en")):
		return "la langue en devrait etre acceptee (pont langkit actif ou non)"
	var te: String = String(m.call("t", "executer"))
	if te != "run the typed task or command":
		return "la cle executer devrait rester servie en anglais via le pont : " + te
	if bool(m.call("set_langue", "de")):
		return "une langue inconnue devrait etre refusee"
	var tf: String = String(m.call("t", "telem"))
	if tf == "telem":
		return "la nouvelle cle telem devrait etre servie"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/local_text_test.gd" $LocalTextTest

# ---------------------------------------------------------------------------
# 5. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($LocalText, $LocalTextTest)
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
Write-Host "[I18NKIT] modules i18n v6.41 installes et verifies (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[I18NKIT] branchements : HelpDoc et TooltipDoc (helpkit), LangPack (langkit), t() / t2() dans toute l interface, SpellCheck deplace dans le monolithe spellkit v6.41 (commande /spell conservee)." -ForegroundColor Green
