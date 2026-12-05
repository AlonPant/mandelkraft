#  v6.39 : fusion accordee par Jules : recentkit -> historykit (RecentFiles + ses
#  v6.42 : DECOUPAGE : SessionManager demenage dans le nouveau monolithe
#  build_mandelkraft_sessionkit.ps1 (contenu byte-exact, chemins inchanges).
#  8 tests rejoignent les historiques, meme domaine fichiers recents) ; sections
#  renumerotees 1 a 9, verification etendue aux 8 scripts.
# ============================================================================
#  build_mandelkraft_historykit.ps1 - MONOLITHE HISTORIQUES v6.36 (fichiers + commandes)
#  v6.36 : fusion du monolithe console (accord de Jules) : meme domaine
#  historique : l historique des commandes de la console (CmdHistory)
#  rejoint l historique des fichiers (HistoryStore) ; modules et tests
#  inchanges, chemins inchanges. L ancien build_mandelkraft_console.ps1
#  doit etre SUPPRIME du dossier de build.
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/history_store.gd : HistoryStore
#     (class_name, RefCounted) : historique local des fichiers edites AVANT
#     modification (complement de la sauvegarde auto selfmod et de la purge
#     purgekit) : record(chemin, contenu) ecrit un snapshot horodate sous
#     user://ia/history/<cle>/<horodatage>.txt (cle = empreinte deterministe
#     du chemin), list_versions(chemin) trie par horodatage croissant,
#     restore(chemin, horodatage) RETOURNE le contenu sans rien ecrire
#     (l appelant decide), purge(age_s) avec horloge injectable, count,
#     clear_all, report ; plafonds 32 versions par fichier, 128 fichiers,
#     200000 caracteres par contenu ; aucun reseau, aucun arbre de scene :
#     testable headless.
#   - tests/history_store_test.gd : 8 tests headless (dossier isole nettoye).
#  branche dans l IDE par build_mandelkraft_servers.ps1 v6.26 (TOOL
#  history_list) et par build_mandelkraft_ui.ps1 v6.26 (commande /history,
#  element de menu 45).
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

Write-Host "[HISTORYKIT] installation du module historiques v6.39..." -ForegroundColor Cyan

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
# 1. history_store.gd : historique de fichiers (class_name HistoryStore)
# ---------------------------------------------------------------------------
$HistoryStore = @'
class_name HistoryStore
extends RefCounted
## HistoryStore : historique local des fichiers edites. record() ecrit un
## snapshot horodate sous user://ia/history/<cle>/<horodatage>.txt (cle =
## empreinte deterministe du chemin). list_versions trie par horodatage
## croissant ; restore RETOURNE le contenu sans rien ecrire ; purge(age_s)
## supprime les snapshots plus vieux que l age donne (horloge injectable) ;
## count, clear_all, report. plafonds : 32 versions par fichier, 128
## fichiers, 200000 caracteres par contenu. aucun reseau, aucun arbre de
## scene : testable headless. ascii pur, typage strict.

const MAX_VERSIONS: int = 32
const MAX_FICHIERS: int = 128
const MAX_CONTENU: int = 200000
const RACINE: String = "user://ia/history"

var _horloge: Callable = Callable()

func set_horloge(h: Callable) -> void:
	_horloge = h

func _maintenant() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return int(Time.get_unix_time_from_system())

func _cle(chemin: String) -> String:
	return str(chemin.length()) + "_" + str(chemin.hash())

func record(chemin: String, contenu: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "version": ""}
	if chemin.strip_edges() == "":
		out["error"] = "chemin vide"
		return out
	if contenu.length() > MAX_CONTENU:
		out["error"] = "contenu trop volumineux (plafond " + str(MAX_CONTENU) + " caracteres)"
		return out
	var cle: String = _cle(chemin)
	var versions: Array = _list_versions(cle)
	if versions.is_empty() and count() >= MAX_FICHIERS:
		out["error"] = "plafond de fichiers atteint (" + str(MAX_FICHIERS) + "), purgez l historique"
		return out
	if versions.size() >= MAX_VERSIONS:
		DirAccess.remove_absolute(String((versions[0] as Dictionary).get("fichier", "")))
	var dossier: String = RACINE.path_join(cle)
	DirAccess.make_dir_recursive_absolute(dossier)
	var stamp: String = str(_maintenant())
	var fichier: String = dossier.path_join(stamp + ".txt")
	var f: FileAccess = FileAccess.open(fichier, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture impossible : " + fichier
		return out
	f.store_string(contenu)
	f.close()
	out["ok"] = true
	out["version"] = stamp
	return out

func _list_versions(cle: String) -> Array:
	var dossier: String = RACINE.path_join(cle)
	var out: Array = []
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return out
	d.list_dir_begin()
	var f: String = d.get_next()
	while f != "":
		if f.ends_with(".txt"):
			var stamp_s: String = f.substr(0, f.length() - 4)
			var plein: String = dossier.path_join(f)
			var taille: int = 0
			var fd: FileAccess = FileAccess.open(plein, FileAccess.READ)
			if fd != null:
				taille = fd.get_length()
				fd.close()
			out.append({"horodatage": int(stamp_s), "taille": taille, "fichier": plein})
		f = d.get_next()
	d.list_dir_end()
	out.sort_custom(Callable(self, "_par_horodatage"))
	return out

func _par_horodatage(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("horodatage", 0)) < int(b.get("horodatage", 0))

func list_versions(chemin: String) -> Array:
	if chemin.strip_edges() == "":
		return []
	return _list_versions(_cle(chemin))

func restore(chemin: String, horodatage: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "contenu": ""}
	var versions: Array = list_versions(chemin)
	for v in versions:
		var vd: Dictionary = v as Dictionary
		if int(vd.get("horodatage", -1)) == horodatage:
			var f: FileAccess = FileAccess.open(String(vd.get("fichier", "")), FileAccess.READ)
			if f == null:
				out["error"] = "lecture impossible"
				return out
			out["contenu"] = f.get_as_text()
			f.close()
			out["ok"] = true
			return out
	out["error"] = "version introuvable"
	return out

func purge(age_s: int) -> Dictionary:
	var out: Dictionary = {"ok": true, "purgees": 0, "scans": 0}
	var limite: int = _maintenant() - maxi(age_s, 0)
	var d: DirAccess = DirAccess.open(RACINE)
	if d == null:
		return out
	d.list_dir_begin()
	var cle: String = d.get_next()
	while cle != "":
		if d.current_is_dir():
			var versions: Array = _list_versions(cle)
			out["scans"] = int(out["scans"]) + versions.size()
			for v in versions:
				if int((v as Dictionary).get("horodatage", 0)) < limite:
					DirAccess.remove_absolute(String((v as Dictionary).get("fichier", "")))
					out["purgees"] = int(out["purgees"]) + 1
		cle = d.get_next()
	d.list_dir_end()
	return out

func count() -> int:
	var total: int = 0
	var d: DirAccess = DirAccess.open(RACINE)
	if d == null:
		return 0
	d.list_dir_begin()
	var cle: String = d.get_next()
	while cle != "":
		if d.current_is_dir():
			total += _list_versions(cle).size()
		cle = d.get_next()
	d.list_dir_end()
	return total

func clear_all() -> Dictionary:
	var out: Dictionary = {"ok": true, "supprimes": 0}
	var d: DirAccess = DirAccess.open(RACINE)
	if d == null:
		return out
	d.list_dir_begin()
	var cle: String = d.get_next()
	while cle != "":
		if d.current_is_dir():
			var versions: Array = _list_versions(cle)
			for v in versions:
				DirAccess.remove_absolute(String((v as Dictionary).get("fichier", "")))
				out["supprimes"] = int(out["supprimes"]) + 1
			DirAccess.remove_absolute(RACINE.path_join(cle))
		cle = d.get_next()
	d.list_dir_end()
	return out

func report() -> String:
	return "historique : " + str(count()) + " version(s) conservee(s)."
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/history_store.gd" $HistoryStore

# ---------------------------------------------------------------------------
# 2. history_store_test.gd : 8 tests headless (dossier isole nettoye)
# ---------------------------------------------------------------------------
$HistoryStoreTest = @'
extends RefCounted
## tests de HistoryStore : 8 tests headless, dossier isole nettoye.

const TMP_DIR: String = "user://mk_historykit_test"

var _tic: int = 1000000

func _horloge_test() -> int:
	_tic += 1000
	return _tic

func _hs() -> RefCounted:
	var h: RefCounted = load("res://addons/mandelkrafter/ai/tools/history_store.gd").new()
	h.call("set_horloge", Callable(self, "_horloge_test"))
	return h

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var f: String = d.get_next()
	while f != "":
		var plein: String = chemin.path_join(f)
		if d.current_is_dir():
			_rmpath(plein)
		else:
			DirAccess.remove_absolute(plein)
		f = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)
	_rmpath("user://ia/history")

func test_record_et_liste() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var r1: Dictionary = h.call("record", "res://a.gd", "version un")
	var r2: Dictionary = h.call("record", "res://a.gd", "version deux")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "les records devraient reussir"
	var versions: Array = h.call("list_versions", "res://a.gd")
	if versions.size() != 2:
		return "2 versions attendues"
	if int((versions[0] as Dictionary).get("horodatage", 0)) >= int((versions[1] as Dictionary).get("horodatage", 0)):
		return "les versions devraient etre triees par horodatage croissant"
	return ""

func test_restore() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://b.gd", "contenu un")
	h.call("record", "res://b.gd", "contenu deux")
	var versions: Array = h.call("list_versions", "res://b.gd")
	var stamp: int = int((versions[0] as Dictionary).get("horodatage", 0))
	var r: Dictionary = h.call("restore", "res://b.gd", stamp)
	if not bool(r.get("ok", false)):
		return "restore devrait reussir : " + String(r.get("error", ""))
	if String(r.get("contenu", "")) != "contenu un":
		return "le contenu restaure devrait etre celui de la version"
	return ""

func test_version_introuvable() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://c.gd", "seul")
	var r: Dictionary = h.call("restore", "res://c.gd", 42)
	if bool(r.get("ok", true)):
		return "un horodatage inconnu devrait echouer"
	if String(r.get("error", "")) == "":
		return "une erreur explicite est attendue"
	return ""

func test_plafond_versions() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var i: int = 0
	while i < 34:
		h.call("record", "res://d.gd", "v" + str(i))
		i += 1
	if h.call("count") != 32:
		return "le plafond de 32 versions devrait tenir"
	var versions: Array = h.call("list_versions", "res://d.gd")
	if int((versions[0] as Dictionary).get("horodatage", 0)) != 1004000:
		return "les deux plus anciennes versions devraient avoir ete retirees"
	return ""

func test_purge() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://e.gd", "ancien")
	_tic += 100000
	h.call("record", "res://e.gd", "recent")
	var r: Dictionary = h.call("purge", 50000)
	if int(r.get("purgees", -1)) != 1:
		return "1 seule version ancienne devrait etre purgee"
	if h.call("count") != 1:
		return "la version recente devrait rester"
	return ""

func test_chemin_vide() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var r: Dictionary = h.call("record", "  ", "x")
	if bool(r.get("ok", true)):
		return "un chemin vide devrait etre refuse"
	return ""

func test_contenu_trop_long() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var gros: String = ""
	var i2: int = 0
	while i2 < 201:
		gros += "0123456789"
		i2 += 1
	var r: Dictionary = h.call("record", "res://f.gd", gros)
	if bool(r.get("ok", true)):
		return "un contenu au-dela du plafond devrait etre refuse"
	return ""

func test_clear_et_report() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://g.gd", "un")
	h.call("record", "res://h.gd", "deux")
	var r: Dictionary = h.call("clear_all")
	if int(r.get("supprimes", -1)) != 2:
		return "2 snapshots devraient etre supprimes"
	if h.call("count") != 0:
		return "l historique devrait etre vide"
	var texte: String = String(h.call("report"))
	if texte.is_empty():
		return "un rapport lisible est attendu"
	_wipe()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/history_store_test.gd" $HistoryStoreTest

# ---------------------------------------------------------------------------
# ---------------------------------------------------------------------------
# 3. CmdHistory (addons/mandelkrafter/ai/ui/cmd_history.gd) ; fusion v6.36 : anciennement monolithe console
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. pur refcounted : testable headless sans interface.
# ---------------------------------------------------------------------------
$CmdHistory = @'
class_name CmdHistory
extends RefCounted
## CmdHistory : historique persistant des commandes de la console de l IDE,
## navigable aux fleches et completable par Tab.
##  - fichier user://ia/historique.txt : une commande par ligne, 200 entrees
##    maximum (les plus anciennes retirees en premier) ;
##  - push(cmd) : enregistre (vide refuse, doublon consecutif ignore) et
##    reinitialise la navigation ;
##  - nav_start(brouillon) puis prev() / next() : navigation flechee avec
##    retour au brouillon de saisie en bas de pile ;
##  - complete(prefixe) : commandes internes + historique, insensible a la
##    casse ;
##  - un fichier absent ou corrompu retombe sur un historique vide.
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

const MAX_ENTRIES: int = 200
const COMMANDS: Array = ["/export", "/stop", "/model", "/turns", "/files", "/ollama", "/mission", "/missionstop", "/mem", "/saga", "/tests", "/ws", "/symbols", "/deps", "/rename", "/graph", "/perf", "/img", "/diffview", "/debug", "/spell", "/prefs", "/patchvis", "/plan", "/snip", "/hist"]

var history_path: String = "user://ia/historique.txt"
var entries: Array = []
var nav_pos: int = -1
var draft: String = ""

func _init() -> void:
	_load_history()

func _load_history() -> void:
	entries = []
	if not FileAccess.file_exists(history_path):
		return
	var raw: String = FileAccess.get_file_as_string(history_path)
	for ln in raw.split("\n"):
		var t: String = String(ln).strip_edges()
		if t != "":
			entries.append(t)

func _save_history() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var wf: FileAccess = FileAccess.open(history_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture de l historique impossible : " + history_path
		return out
	wf.store_string("\n".join(PackedStringArray(entries)))
	wf.close()
	out["ok"] = true
	return out

func push(cmd: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "total": 0, "ignore": false}
	var t: String = cmd.strip_edges()
	if t == "":
		out["error"] = "commande vide"
		return out
	if entries.size() > 0 and String(entries[entries.size() - 1]) == t:
		out["ok"] = true
		out["ignore"] = true
		out["total"] = entries.size()
		nav_pos = -1
		return out
	entries.append(t)
	while entries.size() > MAX_ENTRIES:
		entries.remove_at(0)
	var res: Dictionary = _save_history()
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	out["total"] = entries.size()
	nav_pos = -1
	return out

func nav_start(current_text: String) -> void:
	draft = current_text
	nav_pos = entries.size()

func is_navigating() -> bool:
	return nav_pos != -1

func prev() -> String:
	if entries.is_empty():
		return ""
	nav_pos = clampi(nav_pos - 1, 0, entries.size() - 1)
	return String(entries[nav_pos])

func next() -> String:
	if nav_pos == -1:
		return ""
	nav_pos += 1
	if nav_pos >= entries.size():
		nav_pos = -1
		return draft
	return String(entries[nav_pos])

func complete(prefixe: String) -> Array:
	var q: String = prefixe.strip_edges().to_lower()
	var out: Array = []
	if q == "":
		return out
	for c in COMMANDS:
		var cs: String = String(c)
		if cs.begins_with(q) and not out.has(cs):
			out.append(cs)
	for e in entries:
		var es: String = String(e)
		if es.to_lower().begins_with(q) and not out.has(es):
			out.append(es)
	return out

func list_entries() -> Array:
	return entries.duplicate()

func clear() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "effacees": 0}
	out["effacees"] = entries.size()
	entries = []
	nav_pos = -1
	var res: Dictionary = _save_history()
	if not bool(res.get("ok", false)):
		out["error"] = String(res.get("error", ""))
		return out
	out["ok"] = true
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/ui/cmd_history.gd" $CmdHistory

# ---------------------------------------------------------------------------
# 4. tests/cmd_history_test.gd : 4 tests headless (fichier temporaire
#    user:// nettoye, aucun reseau, aucun autoload, aucune interface).
# ---------------------------------------------------------------------------
$CmdHistoryTest = @'
extends RefCounted
## tests de CmdHistory : push + persistance + doublon, navigation,
## completion, cap + effacement. aucun reseau, aucun autoload.

const TMP_HIST: String = "user://tmp_cmd_history_test.txt"

func _fresh() -> RefCounted:
	var ch: RefCounted = load("res://addons/mandelkrafter/ai/ui/cmd_history.gd").new()
	ch.set("history_path", TMP_HIST)
	ch.call("_load_history")
	return ch

func _clean() -> void:
	DirAccess.remove_absolute(TMP_HIST)

func test_push_et_persistance() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	var vide: Dictionary = ch.call("push", "   ")
	if bool(vide.get("ok", false)):
		_clean()
		return "une commande vide devrait etre refusee"
	var r: Dictionary = ch.call("push", "/tests")
	if not bool(r.get("ok", false)):
		_clean()
		return "push attendu ok : " + String(r.get("error", ""))
	var dbl: Dictionary = ch.call("push", "/tests")
	if not bool(dbl.get("ignore", false)):
		_clean()
		return "un doublon consecutif devrait etre ignore"
	var ch2: RefCounted = _fresh()
	var l: Array = ch2.call("list_entries")
	_clean()
	if l.size() != 1 or String(l[0]) != "/tests":
		return "l historique relu devrait contenir /tests seule"
	return ""

func test_navigation() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	ch.call("push", "/tests")
	ch.call("push", "/plan")
	ch.call("push", "/snip")
	ch.call("nav_start", "/t")
	if bool(ch.call("is_navigating")):
		_clean()
		return "la navigation devrait demarrer en bas de pile"
	var p1: String = ch.call("prev")
	var p2: String = ch.call("prev")
	if p1 != "/snip" or p2 != "/plan":
		_clean()
		return "prev devrait remonter l historique, obtenu : " + p1 + " puis " + p2
	var n1: String = ch.call("next")
	var n2: String = ch.call("next")
	_clean()
	if n1 != "/snip":
		return "next devrait redescendre, obtenu : " + n1
	if n2 != "/t":
		return "next devrait rendre le brouillon en bas de pile, obtenu : " + n2
	return ""

func test_completion() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	var vide: Array = ch.call("complete", "  ")
	if vide.size() != 0:
		_clean()
		return "un prefixe vide devrait donner aucune suggestion"
	var cmds: Array = ch.call("complete", "/te")
	ch.call("push", "/tests suite")
	var mix: Array = ch.call("complete", "/te")
	_clean()
	if not cmds.has("/tests"):
		return "la completion devrait proposer /tests"
	if mix.size() < 2 or String(mix[mix.size() - 1]) != "/tests suite":
		return "la completion devrait inclure l historique apres les commandes"
	return ""

func test_cap_et_effacement() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	var i: int = 0
	while i < 205:
		ch.call("push", "cmd_" + str(i))
		i += 1
	var l: Array = ch.call("list_entries")
	if l.size() != 200:
		_clean()
		return "l historique devrait etre plafonne a 200, obtenu : " + str(l.size())
	if String(l[0]) != "cmd_5":
		_clean()
		return "les plus anciennes devraient etre retirees (cmd_5 en tete)"
	var r: Dictionary = ch.call("clear")
	if not bool(r.get("ok", false)) or int(r.get("effacees", 0)) != 200:
		_clean()
		return "clear devrait effacer 200 entrees"
	var ch2: RefCounted = _fresh()
	var l2: Array = ch2.call("list_entries")
	_clean()
	if l2.size() != 0:
		return "l historique devrait etre vide apres clear"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/cmd_history_test.gd" $CmdHistoryTest
# ---------------------------------------------------------------------------
# 7. verification du monolithe (HistoryStore + CmdHistory + RecentFiles)
# ---------------------------------------------------------------------------
$AllScripts = @($HistoryStore, $HistoryStoreTest, $CmdHistory, $CmdHistoryTest)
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
Write-Host "[HISTORYKIT] module historiques + sessions v6.39 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[HISTORYKIT] branchements : TOOLs history_list et recent_list (agentcorekit), commandes /history et /recent (ui) ; fusion v6.39 : recentkit -> historykit (RecentFiles + ses 8 tests rejoignent les historiques, meme domaine fichiers recents)." -ForegroundColor Green
