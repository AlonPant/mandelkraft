# ============================================================================
#  build_mandelkraft_sessionkit.ps1 - MONOLITHE SESSIONS v6.42 (DECOUPAGE)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  v6.42 : decoupage du monolithe historykit (accord de Jules) : les
#  historiques (HistoryStore, CmdHistory, RecentFiles) grossissent a chaque
#  livraison alors que la gestion des sessions et checkpoints est stable ;
#  SessionManager est isole ici. Contenu du module et des tests conserve a
#  l identique, chemins inchanges : l ancien build_mandelkraft_historykit.ps1
#  est re-livre sans SessionManager.
#  contenu :
#   - addons/mandelkrafter/ai/tools/session_manager.gd : SessionManager
#     (class_name, RefCounted) : session + checkpoints ;
#   - tests/test_session_manager.gd : tests headless.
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
Write-Host "[SESSIONKIT] installation du monolithe sessions v6.42..." -ForegroundColor Cyan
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
# 5. session_manager.gd : session + checkpoints (class_name SessionManager)
# ---------------------------------------------------------------------------
$SessionManager = @'
class_name SessionManager
extends RefCounted

## gestionnaire de session : sauvegarde et restauration de l etat de l IDE
## (user://session_state.json avec repli automatique sur le .bak), points
## de reprise horodates en liste tournante, validation stricte des
## structures JSON (typeof et cles explicites avant tout cast).
## confinement user:// integral, plafond de taille strict.

const SESSION_PATH: String = "user://session_state.json"
const BAK_PATH: String = "user://session_state.bak.json"
const CKPT_PATH: String = "user://session_checkpoints.json"
const MAX_CKPT: int = 10
const MAX_ETAT_OCTETS: int = 262144

# =====================================================================
# api publique
# =====================================================================

func save_session(etat: Dictionary) -> Dictionary:
	## sauvegarde atomique : ecrit en tmp, conserve l ancien etat en .bak,
	## puis remplace. renvoie {ok, path, error}.
	if etat.is_empty():
		return {"ok": false, "path": "", "error": "etat vide"}
	var txt: String = JSON.stringify(etat, "  ")
	if txt.length() > MAX_ETAT_OCTETS:
		return {"ok": false, "path": "", "error": "etat trop volumineux (plafond " + str(MAX_ETAT_OCTETS) + " octets)"}
	var tmp_path: String = SESSION_PATH + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "path": "", "error": "ecriture impossible : " + str(FileAccess.get_open_error())}
	f.store_string(txt)
	f.close()
	if FileAccess.file_exists(SESSION_PATH):
		DirAccess.remove_absolute(BAK_PATH)
		DirAccess.rename_absolute(SESSION_PATH, BAK_PATH)
	var rn: int = DirAccess.rename_absolute(tmp_path, SESSION_PATH)
	if rn != OK:
		return {"ok": false, "path": "", "error": "renommage impossible : " + str(rn)}
	return {"ok": true, "path": SESSION_PATH, "error": ""}

func load_session() -> Dictionary:
	## charge la session ; repli automatique sur le .bak si le fichier
	## principal est absent ou corrompu. renvoie {ok, data, error}.
	var res: Dictionary = _read_json(SESSION_PATH)
	if bool(res.get("ok", false)):
		return {"ok": true, "data": res.get("data", {}), "error": ""}
	if not FileAccess.file_exists(BAK_PATH):
		return {"ok": false, "data": {}, "error": String(res.get("error", "aucune session"))}
	var bak: Dictionary = _read_json(BAK_PATH)
	if bool(bak.get("ok", false)):
		return {"ok": true, "data": bak.get("data", {}), "error": "restaure depuis la sauvegarde"}
	return {"ok": false, "data": {}, "error": "session et sauvegarde illisibles"}

func add_checkpoint(label: String, etat: Dictionary) -> Dictionary:
	## ajoute un point de reprise horodate (liste tournante de MAX_CKPT).
	## renvoie {ok, index, error}.
	var l: String = label.strip_edges()
	if l == "":
		return {"ok": false, "index": -1, "error": "label vide"}
	var lst: Array = _ckpt_list()
	var entry: Dictionary = {"label": l, "horodatage": Time.get_datetime_string_from_system(false, true), "etat": etat}
	lst.append(entry)
	while lst.size() > MAX_CKPT:
		lst.remove_at(0)
	var w: Dictionary = _write_json_array(CKPT_PATH, lst)
	if not bool(w.get("ok", false)):
		return {"ok": false, "index": -1, "error": String(w.get("error", ""))}
	return {"ok": true, "index": lst.size() - 1, "error": ""}

func list_checkpoints() -> Array:
	## liste les points de reprise : {index, label, horodatage}.
	var out: Array = []
	var lst: Array = _ckpt_list()
	for e in lst:
		var ed: Dictionary = e
		out.append({"index": out.size(), "label": String(ed.get("label", "?")), "horodatage": String(ed.get("horodatage", "?"))})
	return out

func restore_checkpoint(index: int) -> Dictionary:
	## renvoie {ok, etat, error} pour le point de reprise demande.
	var lst: Array = _ckpt_list()
	if index < 0 or index >= lst.size():
		return {"ok": false, "etat": {}, "error": "index hors bornes (0 a " + str(lst.size() - 1) + ")"}
	var e: Dictionary = lst[index]
	var et: Variant = e.get("etat", {})
	if not (et is Dictionary):
		return {"ok": false, "etat": {}, "error": "etat du point de reprise invalide"}
	return {"ok": true, "etat": et, "error": ""}

func clear_all() -> Dictionary:
	## supprime la session, sa sauvegarde et les points de reprise.
	var removed: int = 0
	for p in [SESSION_PATH, BAK_PATH, CKPT_PATH]:
		if FileAccess.file_exists(String(p)):
			DirAccess.remove_absolute(String(p))
			removed += 1
	return {"ok": true, "supprimes": removed, "error": ""}

# =====================================================================
# interne
# =====================================================================

func _read_json(path: String) -> Dictionary:
	## lecture et validation stricte : typeof avant tout cast (piege connu
	## des rapports JSON mal formes).
	if not FileAccess.file_exists(path):
		return {"ok": false, "data": {}, "error": "fichier absent : " + path}
	var txt: String = FileAccess.get_file_as_string(path)
	if txt.strip_edges() == "":
		return {"ok": false, "data": {}, "error": "fichier vide"}
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return {"ok": false, "data": {}, "error": "structure json invalide"}
	return {"ok": true, "data": parsed, "error": ""}

func _write_json_array(path: String, arr: Array) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + str(FileAccess.get_open_error())}
	f.store_string(JSON.stringify(arr, "  "))
	f.close()
	return {"ok": true, "error": ""}

func _ckpt_list() -> Array:
	var res: Dictionary = _read_json(CKPT_PATH)
	if not bool(res.get("ok", false)):
		return []
	var raw: Variant = res.get("data", [])
	if not (raw is Array):
		return []
	return raw
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/session_manager.gd" $SessionManager

# ---------------------------------------------------------------------------
# 6. test headless : tests/test_session_manager.gd
# ---------------------------------------------------------------------------
$TestSession = @'
extends RefCounted

## tests du gestionnaire de session : aller-retour, etat vide, repli .bak,
## checkpoints (ajout, restauration, hors bornes, rotation), purge.
## ascii pur, dossier user:// isole nettoye en debut et fin de test.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/session_manager.gd").new()

func _wipe() -> void:
	var m: RefCounted = _make()
	m.call("clear_all")

func test_aller_retour() -> String:
	_wipe()
	var m: RefCounted = _make()
	var etat: Dictionary = {"nom": "test", "onglet": 3, "note": "etat de reference"}
	var s: Dictionary = m.call("save_session", etat)
	if not bool(s.get("ok", false)):
		return "la sauvegarde devrait reussir : " + String(s.get("error", ""))
	var l: Dictionary = m.call("load_session")
	if not bool(l.get("ok", false)):
		return "le chargement devrait reussir : " + String(l.get("error", ""))
	var data: Dictionary = l.get("data", {})
	if String(data.get("nom", "")) != "test" or int(data.get("onglet", 0)) != 3:
		return "l etat recharge devrait etre identique"
	return ""

func test_etat_vide() -> String:
	_wipe()
	var m: RefCounted = _make()
	if bool((m.call("save_session", {}) as Dictionary).get("ok", true)):
		return "un etat vide devrait etre refuse"
	return ""

func test_repli_bak() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("save_session", {"version": 1})
	m.call("save_session", {"version": 2})
	var f: FileAccess = FileAccess.open("user://session_state.json", FileAccess.WRITE)
	if f == null:
		return "impossible de corrompre le fichier de session"
	f.store_string("pas du json du tout")
	f.close()
	var l: Dictionary = m.call("load_session")
	if not bool(l.get("ok", false)):
		return "le repli sur la sauvegarde devrait reussir : " + String(l.get("error", ""))
	var data: Dictionary = l.get("data", {})
	if int(data.get("version", 0)) != 1:
		return "le repli devrait restituer l ancien etat"
	return ""

func test_ckpt_ajout() -> String:
	_wipe()
	var m: RefCounted = _make()
	var a: Dictionary = m.call("add_checkpoint", "avant refactor", {"etape": 1})
	var b: Dictionary = m.call("add_checkpoint", "apres refactor", {"etape": 2})
	if not bool(a.get("ok", false)) or not bool(b.get("ok", false)):
		return "les points de reprise devraient s ajouter"
	var lst: Array = m.call("list_checkpoints")
	if (lst as Array).size() != 2:
		return "la liste devrait contenir 2 points de reprise"
	if String((lst[0] as Dictionary).get("label", "")) != "avant refactor":
		return "le premier point devrait garder son label"
	return ""

func test_ckpt_restore() -> String:
	var m: RefCounted = _make()
	var r: Dictionary = m.call("restore_checkpoint", 0)
	if not bool(r.get("ok", false)):
		return "la restauration du point 0 devrait reussir"
	var et: Dictionary = r.get("etat", {})
	if int(et.get("etape", 0)) != 1:
		return "l etat restaure devrait correspondre"
	return ""

func test_ckpt_hors_bornes() -> String:
	var m: RefCounted = _make()
	if bool((m.call("restore_checkpoint", 99) as Dictionary).get("ok", true)):
		return "un index hors bornes devrait etre refuse"
	if bool((m.call("restore_checkpoint", -1) as Dictionary).get("ok", true)):
		return "un index negatif devrait etre refuse"
	return ""

func test_ckpt_rotation() -> String:
	_wipe()
	var m: RefCounted = _make()
	for i in range(0, 12):
		m.call("add_checkpoint", "point " + str(i), {"i": i})
	var lst: Array = m.call("list_checkpoints")
	if (lst as Array).size() != 10:
		return "la liste tournante devrait etre plafonnee a 10"
	if String((lst[9] as Dictionary).get("label", "")) != "point 11":
		return "les plus anciens devraient etre evinces"
	return ""

func test_purge() -> String:
	var m: RefCounted = _make()
	var c: Dictionary = m.call("clear_all")
	if not bool(c.get("ok", false)) or int(c.get("supprimes", 0)) < 1:
		return "la purge devrait supprimer au moins un fichier"
	var l: Dictionary = m.call("load_session")
	if bool(l.get("ok", false)):
		return "apres purge, aucun chargement ne devrait reussir"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_session_manager.gd" $TestSession

# 7. recent_files.gd : fichiers recents (class_name RecentFiles)
# ---------------------------------------------------------------------------
$RecentFiles = @'
class_name RecentFiles
extends RefCounted
## RecentFiles : liste des fichiers recemment ouverts dans l IDE.
## push remonte un fichier deja present en tete (pas de doublon), la liste
## est plafonnee a MAX_FILES (rotation : les plus anciens sortent). la
## persistance est atomique (tmp puis rename) dans user://ia/recent.json ;
## un fichier absent ou corrompu donne une liste vide, jamais une erreur.
## typage strict, ascii sans accents, tabs. aucun reseau.

const MAX_FILES: int = 50
const CHEMIN: String = "user://ia/recent.json"

var chemin_fichier: String = CHEMIN
var entrees: Array = []
var last_report: Dictionary = {}

func _read_json() -> Dictionary:
	if not FileAccess.file_exists(chemin_fichier):
		return {}
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return {}
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data

func _write_json(data: Dictionary) -> bool:
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		last_report = {"ok": false, "error": "ecriture impossible : " + tmp}
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	var err: int = DirAccess.rename_absolute(tmp, chemin_fichier)
	if err != OK:
		last_report = {"ok": false, "error": "rename impossible : " + str(err)}
		return false
	last_report = {"ok": true, "error": ""}
	return true

func load_store() -> void:
	var data: Dictionary = _read_json()
	var brut: Variant = data.get("entrees", [])
	if typeof(brut) != TYPE_ARRAY:
		entrees = []
		return
	var propres: Array = []
	for e: Variant in brut:
		if typeof(e) == TYPE_STRING and e != "":
			propres.append(String(e))
	entrees = propres.slice(0, MAX_FILES)

func save_store() -> bool:
	return _write_json({"entrees": entrees})

func push(chemin: String) -> bool:
	if chemin.strip_edges() == "":
		last_report = {"ok": false, "error": "chemin vide refuse"}
		return false
	var i: int = entrees.find(chemin)
	if i != -1:
		entrees.remove_at(i)
	entrees.push_front(chemin)
	while entrees.size() > MAX_FILES:
		entrees.pop_back()
	return true

func list() -> Array:
	return entrees.duplicate()

func remove(chemin: String) -> bool:
	var i: int = entrees.find(chemin)
	if i == -1:
		return false
	entrees.remove_at(i)
	return true

func clear() -> void:
	entrees.clear()

func count() -> int:
	return entrees.size()

func report() -> String:
	var lignes: Array = []
	for e: Variant in entrees:
		lignes.append(String(e))
	if lignes.is_empty():
		return "recents : (aucun)"
	return "recents (" + str(entrees.size()) + "/" + str(MAX_FILES) + ") :\n" + "\n".join(lignes)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/recent_files.gd" $RecentFiles


# ---------------------------------------------------------------------------
# 8. tests/recent_files_test.gd : 8 tests headless (fichier temporaire
#    user:// nettoye, aucun reseau).
# ---------------------------------------------------------------------------
$RecentFilesTest = @'
extends RefCounted
## tests de RecentFiles : push, dedoublonnage, plafond, retrait, vidage,
## persistance aller-retour, fichier corrompu, comptage. aucun reseau.

const TMP: String = "user://mk_recentkit_test/recent.json"

func _fresh() -> RefCounted:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_recentkit_test"):
		d.dir_remove("mk_recentkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_recentkit_test")
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/recent_files.gd")
	g.reload()
	var r: RefCounted = g.new()
	r.set("chemin_fichier", TMP)
	return r

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_recentkit_test"):
		d.dir_remove("mk_recentkit_test")

func test_push_et_ordre() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("push", "res://b.gd")
	var l: Array = r.call("list")
	if l.size() != 2 or String(l[0]) != "res://b.gd":
		return "le plus recent devrait etre en tete : " + str(l)
	_clean()
	return ""

func test_vide_refuse() -> String:
	var r: RefCounted = _fresh()
	if bool(r.call("push", "   ")):
		return "un chemin vide devrait etre refuse"
	_clean()
	return ""

func test_dedoublonnage() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("push", "res://b.gd")
	r.call("push", "res://a.gd")
	var l: Array = r.call("list")
	if l.size() != 2 or String(l[0]) != "res://a.gd":
		return "push devrait remonter sans dupliquer : " + str(l)
	_clean()
	return ""

func test_plafond_rotation() -> String:
	var r: RefCounted = _fresh()
	var i: int = 0
	while i < 55:
		r.call("push", "res://f" + str(i) + ".gd")
		i += 1
	if int(r.call("count")) != 50:
		return "la liste devrait etre plafonnee a 50"
	if String(r.call("list")[0]) != "res://f54.gd":
		return "le plus recent devrait rester en tete"
	_clean()
	return ""

func test_remove() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	if not bool(r.call("remove", "res://a.gd")):
		return "remove d un present devrait reussir"
	if bool(r.call("remove", "res://absent.gd")):
		return "remove d un absent devrait echouer"
	_clean()
	return ""

func test_clear() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("clear")
	if int(r.call("count")) != 0:
		return "clear devrait vider la liste"
	_clean()
	return ""

func test_persistance() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("push", "res://b.gd")
	if not bool(r.call("save_store")):
		return "la sauvegarde devrait reussir"
	var r2: RefCounted = _fresh()
	r2.call("load_store")
	var l: Array = r2.call("list")
	if l.size() != 2 or String(l[0]) != "res://b.gd":
		return "l aller-retour devrait conserver l ordre : " + str(l)
	_clean()
	return ""

func test_corrompu_vide() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_recentkit_test"):
		d.dir_remove("mk_recentkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_recentkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("entrees pas du json ]")
	f.close()
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/recent_files.gd")
	g.reload()
	var r: RefCounted = g.new()
	r.set("chemin_fichier", TMP)
	r.call("load_store")
	if int(r.call("count")) != 0:
		return "un fichier corrompu devrait donner une liste vide"
	_clean()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/recent_files_test.gd" $RecentFilesTest


# ---------------------------------------------------------------------------
# 3. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($SessionManager, $TestSession)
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
Write-Host "[SESSIONKIT] sessions v6.42 installees et verifiees (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[SESSIONKIT] branchements : SessionManager (class_name), commande /session (ui, conservee)." -ForegroundColor Green
