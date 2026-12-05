#  v6.44 : PatchKit absorbe depuis diffkit (decoupage).
#  v6.43 : writelockkit absorbe (verrous d ecriture).
#  v6.43 : sandboxkit absorbe (securite des ecritures).
# ============================================================================
#  build_mandelkraft_selfmod.ps1 - MONOLITHE EXPORT PROJETS + SELF-MOD v6.5
#  Mandelkraft : execute par build_mandelkraft_base.ps1 (liste blanche,
#  ordre alphabetique). n ecrase jamais un fichier existant.
#  Apporte (aucun fichier existant reecrit ici) :
#   - addons/mandelkrafter/ai/tools/self_mod.gd : class_name SelfMod (extends RefCounted,
#     pas un autoload) :
#     * export_project(source, dest) : empaquette un projet Godot QUELCONQUE
#       en sources non compilees (.zip via ZIPPacker, dossier cache .godot
#       ignore) : le zip se reimporte directement dans le gestionnaire de
#       projets Godot. reutilise le motif ZIPPacker deja valide dans
#       ExportManager (open APPEND_CREATE, start_file, write_file,
#       close_file, close).
#     * make_backup(target) : copie horodatee dans user://self_backup/
#       AVANT toute auto-modification d un script de l IDE.
#     * restore_last(target) : restaure la sauvegarde la plus recente
#       (retour arriere apres un patch refuse).
#   - tests/self_mod_test.gd : 4 tests headless (export zip reel avec
#     dossier .godot ignore, refus sans source, aller-retour sauvegarde /
#     restauration, refus sans chemin).
#  Branchements (dans le monolithe servers, mise a jour ciblee) :
#   - TOOL export_godot_project source=... dest=...
#   - TOOL self_apply path=... + bloc ==DEBUT== ... ==FIN== (sauvegarde
#     avant ecriture, restauration automatique si le patch est refuse)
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

Write-Host "[SELFMOD] Generation du module export de projets + auto-modification..." -ForegroundColor Cyan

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
# 1. SelfMod (addons/mandelkrafter/ai/tools/self_mod.gd)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. pur refcounted : utilisable depuis un thread du pool.
# ---------------------------------------------------------------------------
$SelfMod = @'
class_name SelfMod
extends RefCounted
## SelfMod : export de projets Godot NON compiles + auto-modification de
## l IDE avec filet de sauvegarde.
##  - export_project(source_dir, dest_zip) : empaquette l arborescence
##    source (projet Godot quelconque, sources seules) en .zip via
##    ZIPPacker ; le dossier cache .godot est ignore. le zip obtenu se
##    reimporte tel quel dans le gestionnaire de projets Godot.
##  - make_backup(target_path) : copie horodatee dans user://self_backup/
##    AVANT toute ecriture sur un script de l IDE.
##  - restore_last(target_path) : restaure la sauvegarde la plus recente
##    du fichier (retour arriere ; AICmd n ecrit un patch que si tous les
##    segments correspondent, la sauvegarde couvre les cas limites).
## pur refcounted : utilisable depuis un thread du pool. typage strict.

const SKIP_DIR: String = ".godot"
const BACKUP_DIR: String = "user://self_backup"
const MAX_DEPTH: int = 12

func export_project(source_dir: String, dest_zip: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "files": 0}
	var src: String = source_dir.strip_edges()
	var dst: String = dest_zip.strip_edges()
	if src == "" or dst == "":
		out["error"] = "source ou destination vide"
		return out
	var dir: DirAccess = DirAccess.open(src)
	if dir == null:
		out["error"] = "dossier source introuvable : " + src
		return out
	var parent: String = dst.get_base_dir()
	if parent != "":
		DirAccess.make_dir_recursive_absolute(parent)
		if not DirAccess.dir_exists_absolute(parent):
			out["error"] = "creation du dossier destination impossible : " + parent
			return out
	var zip: ZIPPacker = ZIPPacker.new()
	var err: int = zip.open(dst, ZIPPacker.APPEND_CREATE)
	if err != OK:
		out["error"] = "creation du zip impossible (" + str(err) + ") : " + dst
		return out
	var counter: Dictionary = {"files": 0}
	_walk(src, src, zip, counter, 0)
	zip.close()
	out["ok"] = true
	out["path"] = dst
	out["files"] = int(counter["files"])
	return out

func _walk(root: String, current: String, zip: ZIPPacker, counter: Dictionary, depth: int) -> void:
	if depth > MAX_DEPTH:
		return
	var dir: DirAccess = DirAccess.open(current)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			var full: String = current.path_join(entry)
			if dir.current_is_dir():
				if entry != SKIP_DIR:
					_walk(root, full, zip, counter, depth + 1)
			else:
				var rel: String = full.substr(root.length())
				if rel.begins_with("/"):
					rel = rel.substr(1)
				if zip.start_file(rel) == OK:
					var bytes: PackedByteArray = FileAccess.get_file_as_bytes(full)
					zip.write_file(bytes)
					zip.close_file()
					counter["files"] = int(counter["files"]) + 1
		entry = dir.get_next()
	dir.list_dir_end()

func make_backup(target_path: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "backup": ""}
	var target: String = target_path.strip_edges()
	if target == "":
		out["error"] = "chemin cible vide"
		return out
	# confinement v6.8.1 : la cible doit rester dans les racines autorisees
	# (module liveops ; sans lui, comportement historique conserve).
	var guard_path: String = "res://addons/mandelkrafter/ai/tools/path_guard.gd"
	if ResourceLoader.exists(guard_path):
		var guard: RefCounted = load(guard_path).new()
		var g_res: Dictionary = guard.call("check_write", target, PackedStringArray(["res://", "user://ia/"]))
		if not bool(g_res.get("ok", false)):
			out["error"] = String(g_res.get("error", ""))
			return out
	var original: PackedByteArray = FileAccess.get_file_as_bytes(target)
	if original.size() == 0:
		out["error"] = "fichier cible introuvable ou vide : " + target
		return out
	DirAccess.make_dir_recursive_absolute(BACKUP_DIR)
	if not DirAccess.dir_exists_absolute(BACKUP_DIR):
		out["error"] = "creation du dossier de sauvegarde impossible"
		return out
	var stamp: String = Time.get_datetime_string_from_system()
	stamp = stamp.replace(":", "").replace("-", "").replace("T", "_")
	var base: String = target.get_file()
	var backup_path: String = BACKUP_DIR + "/" + base + "_" + stamp + ".bak"
	var wf: FileAccess = FileAccess.open(backup_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture de la sauvegarde impossible : " + backup_path
		return out
	wf.store_buffer(original)
	wf.close()
	out["ok"] = true
	out["backup"] = backup_path
	return out

func restore_last(target_path: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "backup": ""}
	var target: String = target_path.strip_edges()
	if target == "":
		out["error"] = "chemin cible vide"
		return out
	var base: String = target.get_file()
	var dir: DirAccess = DirAccess.open(BACKUP_DIR)
	if dir == null:
		out["error"] = "aucune sauvegarde disponible"
		return out
	var best: String = ""
	var best_stamp: String = ""
	var prefix: String = base + "_"
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if entry != "." and entry != ".." and not dir.current_is_dir():
			if entry.begins_with(prefix) and entry.ends_with(".bak"):
				var stamp: String = entry.substr(prefix.length(), entry.length() - prefix.length() - 4)
				if stamp > best_stamp:
					best_stamp = stamp
					best = BACKUP_DIR + "/" + entry
		entry = dir.get_next()
	dir.list_dir_end()
	if best == "":
		out["error"] = "aucune sauvegarde trouvee pour : " + base
		return out
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(best)
	var wf: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if wf == null:
		out["error"] = "restauration impossible (ecriture refusee) : " + target
		return out
	wf.store_buffer(bytes)
	wf.close()
	out["ok"] = true
	out["backup"] = best
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/self_mod.gd" $SelfMod

# ---------------------------------------------------------------------------
# 2. tests/self_mod_test.gd : 4 tests headless (aucun reseau, dossier
#    temporaire user:// nettoye a chaque test).
# ---------------------------------------------------------------------------
$SelfModTest = @'
extends RefCounted
## tests de SelfMod : export zip d un projet non compile (dossier .godot
## ignore) + aller-retour sauvegarde / restauration. aucun reseau.

const TMP_DIR: String = "user://tmp_selfmod_test/"

func _clean() -> void:
	DirAccess.remove_absolute(TMP_DIR + "projet/project.godot")
	DirAccess.remove_absolute(TMP_DIR + "projet/scripts/main.gd")
	DirAccess.remove_absolute(TMP_DIR + "projet/.godot/cache.txt")
	DirAccess.remove_absolute(TMP_DIR + "projet/.godot")
	DirAccess.remove_absolute(TMP_DIR + "projet/scripts")
	DirAccess.remove_absolute(TMP_DIR + "projet")
	DirAccess.remove_absolute(TMP_DIR + "sortie/out.zip")
	DirAccess.remove_absolute(TMP_DIR + "sortie")
	DirAccess.remove_absolute(TMP_DIR)

func _setup() -> void:
	_clean()
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "projet/scripts")
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "projet/.godot")
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "sortie")
	var f1: FileAccess = FileAccess.open(TMP_DIR + "projet/project.godot", FileAccess.WRITE)
	f1.store_string("config_version=5\n")
	f1.close()
	var f2: FileAccess = FileAccess.open(TMP_DIR + "projet/scripts/main.gd", FileAccess.WRITE)
	f2.store_string("extends Node\n")
	f2.close()
	var f3: FileAccess = FileAccess.open(TMP_DIR + "projet/.godot/cache.txt", FileAccess.WRITE)
	f3.store_string("cache")
	f3.close()

func test_export_zip() -> String:
	_setup()
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var r: Dictionary = m.call("export_project", TMP_DIR + "projet", TMP_DIR + "sortie/out.zip")
	var ok_flag: bool = bool(r.get("ok", false))
	var files: int = int(r.get("files", 0))
	var exists: bool = FileAccess.file_exists(TMP_DIR + "sortie/out.zip")
	_clean()
	if not ok_flag:
		return "export attendu ok : " + String(r.get("error", ""))
	if files != 2:
		return "2 fichiers attendus dans le zip (dossier .godot ignore), obtenu : " + str(files)
	if not exists:
		return "le zip devrait exister sur le disque"
	return ""

func test_export_refus_source_vide() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var r: Dictionary = m.call("export_project", "", TMP_DIR + "sortie/out.zip")
	_clean()
	if bool(r.get("ok", false)):
		return "un export sans source doit etre refuse"
	if String(r.get("error", "")) == "":
		return "une erreur explicite est attendue"
	return ""

func test_backup_roundtrip() -> String:
	_setup()
	var target: String = TMP_DIR + "projet/scripts/main.gd"
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var b: Dictionary = m.call("make_backup", target)
	if not bool(b.get("ok", false)):
		_clean()
		return "sauvegarde attendue ok : " + String(b.get("error", ""))
	var wf: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	wf.store_string("extends Node2D\n")
	wf.close()
	var r: Dictionary = m.call("restore_last", target)
	var content: String = FileAccess.get_file_as_string(target)
	_clean()
	if not bool(r.get("ok", false)):
		return "restauration attendue ok : " + String(r.get("error", ""))
	if content != "extends Node\n":
		return "le contenu restaure devrait etre le contenu original"
	return ""

func test_backup_chemin_vide() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var r: Dictionary = m.call("make_backup", "")
	if bool(r.get("ok", false)):
		return "une sauvegarde sans chemin doit etre refusee"
	if String(r.get("error", "")) == "":
		return "une erreur explicite est attendue"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/self_mod_test.gd" $SelfModTest

Write-Host "[SELFMOD] Module pret (self_mod.gd + 4 tests ; TOOLs export_godot_project et self_apply branches par le monolithe servers)." -ForegroundColor Green

# ============================================================================
#  build_mandelkraft_sandboxkit.ps1 - MONOLITHE SANDBOX v6.42 (NOUVEAU)
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/sandbox.gd : Sandbox (class_name,
#     RefCounted) : isolation stricte des chemins des agents. Normalisation
#     d un chemin candidat, refus des chemins absolus arbitraires, refus de
#     toute sortie du dossier racine autorise (workspace ou sous-projet de
#     mission), passthrough res://workspace/ et user://ia/. Pur calcul,
#     aucun fichier, aucun reseau.
#   - tests/sandbox_test.gd : 8 tests headless.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[SANDBOXKIT] installation du monolithe sandbox v6.42..." -ForegroundColor Cyan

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

$Sandbox = @'
class_name Sandbox
extends RefCounted

## isolation stricte des chemins des agents mandelkraft.
## normalise un chemin candidat et refuse tout ce qui sort des racines
## autorisees. pur calcul, aucun fichier, aucun reseau.
## typage strict, ascii sans accents.

const RACINES: Array = [
	"res://workspace/",
	"user://ia/"
]

func normalise(chemin: String) -> String:
	var c: String = chemin.strip_edges()
	c = c.replace("\\\\", "/")
	while c.contains("//"):
		c = c.replace("//", "/")
	return c

func autorise(chemin: String) -> bool:
	var c: String = normalise(chemin)
	if c == "":
		return false
	if c.contains(".."):
		return false
	if c.begins_with("res://workspace/") or c == "res://workspace":
		return true
	if c.begins_with("user://ia/") or c == "user://ia":
		return true
	if c.begins_with("res://") and c.contains("subproject_lab/"):
		return true
	return false

func verifie(chemin: String) -> Dictionary:
	var c: String = normalise(chemin)
	if autorise(c):
		return {"ok": true, "chemin": c}
	return {"ok": false, "erreur": "chemin hors sandbox : " + c}

func verifie_mission(chemin: String, mission_id: String) -> Dictionary:
	var c: String = normalise(chemin)
	var racine: String = "res://workspace/subproject_lab/" + mission_id + "/"
	if mission_id == "" or not c.begins_with(racine):
		return {"ok": false, "erreur": "hors mission " + mission_id + " : " + c}
	return {"ok": true, "chemin": c}

func report(r: Dictionary) -> String:
	if bool(r.get("ok", false)):
		return "sandbox : " + String(r.get("chemin", ""))
	return "sandbox : REFUS " + String(r.get("erreur", "?"))
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/sandbox.gd" $Sandbox

$SandboxTest = @'
extends RefCounted

## tests headless du module sandboxkit (Sandbox). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/sandbox.gd").new()

func test_workspace_ok() -> String:
	var t: RefCounted = _tool()
	if not t.call("autorise", "res://workspace/subproject_lab/m1/x.gd"):
		return "workspace : autorise attendu"
	return ""

func test_ia_ok() -> String:
	var t: RefCounted = _tool()
	if not t.call("autorise", "user://ia/souvenirs/a.json"):
		return "user://ia : autorise attendu"
	return ""

func test_refus_res() -> String:
	var t: RefCounted = _tool()
	if t.call("autorise", "res://main.gd"):
		return "res:// hors workspace : refus attendu"
	return ""

func test_refus_absolu() -> String:
	var t: RefCounted = _tool()
	if t.call("autorise", "C:/Windows/system32/x.dll"):
		return "chemin absolu : refus attendu"
	if t.call("autorise", "/etc/passwd"):
		return "chemin unix absolu : refus attendu"
	return ""

func test_refus_remontee() -> String:
	var t: RefCounted = _tool()
	if t.call("autorise", "res://workspace/../main.gd"):
		return "remontee .. : refus attendue"
	return ""

func test_normalise() -> String:
	var t: RefCounted = _tool()
	if String(t.call("normalise", "res://workspace//a//b.gd")) != "res://workspace/a/b.gd":
		return "normalise : doubles slashes attendus fondus"
	return ""

func test_mission() -> String:
	var t: RefCounted = _tool()
	var ok: Dictionary = t.call("verifie_mission", "res://workspace/subproject_lab/m7/x.gd", "m7")
	if not bool(ok.get("ok", false)):
		return "mission : autorise attendu"
	var ko: Dictionary = t.call("verifie_mission", "res://workspace/subproject_lab/m8/x.gd", "m7")
	if bool(ko.get("ok", true)):
		return "mission : autre mission refusee attendue"
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var ok: Dictionary = t.call("verifie", "res://workspace/a.gd")
	if not String(t.call("report", ok)).begins_with("sandbox : res://"):
		return "report ok : inattendu"
	var ko: Dictionary = t.call("verifie", "res://main.gd")
	if not String(t.call("report", ko)).begins_with("sandbox : REFUS"):
		return "report refus : inattendu"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/sandbox_test.gd" $SandboxTest


# ============================================================================
#  build_mandelkraft_writelockkit.ps1 - MONOLITHE VERROUS D ECRITURE v6.42
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/core/write_lock.gd : WriteLock (class_name,
#     RefCounted) : verrous d ecriture centralises pour les agents
#     concurrents. acquire / release par chemin, Mutex interne, detection de
#     double acquisition, proprietaire memorise, purge des verrous d un
#     proprietaire. Pur calcul, aucun fichier, aucun reseau.
#   - tests/write_lock_test.gd : 8 tests headless.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[WRITELOCKKIT] installation du monolitre verrous v6.42..." -ForegroundColor Cyan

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

$WriteLock = @'
class_name WriteLock
extends RefCounted

## verrous d ecriture centralises pour les agents concurrents de mandelkraft.
## acquire / release par chemin, Mutex interne, proprietaire memorise.
## pur calcul, aucun fichier, aucun reseau. typage strict, ascii.

var _mutex: Mutex = Mutex.new()
var _detenus: Dictionary = {}

func acquire(chemin: String, proprietaire: String) -> String:
	if chemin == "" or proprietaire == "":
		return "REFUS chemin ou proprietaire vide"
	_mutex.lock()
	if _detenus.has(chemin):
		var titulaire: String = String(_detenus[chemin])
		_mutex.unlock()
		if titulaire == proprietaire:
			return "REFUS deja detenu par " + titulaire
		return "REFUS detenu par " + titulaire
	_detenus[chemin] = proprietaire
	_mutex.unlock()
	return "OK"

func release(chemin: String, proprietaire: String) -> String:
	_mutex.lock()
	if not _detenus.has(chemin):
		_mutex.unlock()
		return "REFUS non verrouille"
	if String(_detenus[chemin]) != proprietaire:
		var titulaire: String = String(_detenus[chemin])
		_mutex.unlock()
		return "REFUS detenu par " + titulaire
	_detenus.erase(chemin)
	_mutex.unlock()
	return "OK"

func release_tout(proprietaire: String) -> int:
	var n: int = 0
	_mutex.lock()
	for c in _detenus.keys():
		if String(_detenus[c]) == proprietaire:
			_detenus.erase(c)
			n += 1
	_mutex.unlock()
	return n

func titulaire(chemin: String) -> String:
	_mutex.lock()
	var t: String = String(_detenus.get(chemin, ""))
	_mutex.unlock()
	return t

func summary() -> String:
	_mutex.lock()
	var n: int = _detenus.size()
	_mutex.unlock()
	return "verrous : " + str(n) + " detenu(s)"
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/write_lock.gd" $WriteLock

$WriteLockTest = @'
extends RefCounted

## tests headless du module writelockkit (WriteLock). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/write_lock.gd").new()

func test_acquire_release() -> String:
	var t: RefCounted = _tool()
	if t.call("acquire", "res://workspace/a.gd", "agent1") != "OK":
		return "acquire : OK attendu"
	if t.call("release", "res://workspace/a.gd", "agent1") != "OK":
		return "release : OK attendu"
	return ""

func test_double_acquire() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/b.gd", "agent1")
	var r: String = t.call("acquire", "res://workspace/b.gd", "agent1")
	if not r.begins_with("REFUS deja detenu"):
		return "double acquire : refus attendu"
	return ""

func test_conflit() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/c.gd", "agent1")
	var r: String = t.call("acquire", "res://workspace/c.gd", "agent2")
	if not r.begins_with("REFUS detenu par agent1"):
		return "conflit : refus attendu"
	return ""

func test_release_autrui() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/d.gd", "agent1")
	var r: String = t.call("release", "res://workspace/d.gd", "agent2")
	if not r.begins_with("REFUS detenu par agent1"):
		return "release autrui : refus attendu"
	return ""

func test_release_non_verrouille() -> String:
	var t: RefCounted = _tool()
	if not t.call("release", "res://workspace/e.gd", "agent1").begins_with("REFUS non verrouille"):
		return "release sans verrou : refus attendu"
	return ""

func test_release_tout() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/f1.gd", "agent9")

t.call("acquire", "res://workspace/f2.gd", "agent9")
	t.call("acquire", "res://workspace/f3.gd", "agent8")
	var n: int = t.call("release_tout", "agent9")
	if n != 2:
		return "release_tout : 2 attendus, obtenu " + str(n)
	if String(t.call("titulaire", "res://workspace/f3.gd")) != "agent8":
		return "release_tout : verrou d autrui conserve attendu"
	return ""

func test_titulaire() -> String:
	var t: RefCounted = _tool()
	t.call("acquire", "res://workspace/g.gd", "agent3")
	if String(t.call("titulaire", "res://workspace/g.gd")) != "agent3":
		return "titulaire : agent3 attendu"
	if t.call("titulaire", "res://workspace/h.gd") != "":
		return "titulaire : chaine vide attendue"
	return ""

func test_args_vides() -> String:
	var t: RefCounted = _tool()
	if not t.call("acquire", "", "agent1").begins_with("REFUS"):
		return "chemin vide : refus attendu"
	if not t.call("acquire", "res://workspace/i.gd", "").begins_with("REFUS"):
		return "proprietaire vide : refus attendu"
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/write_lock_test.gd" $WriteLockTest

# 5. PatchKit (addons/mandelkrafter/ai/tools/patch_kit.gd)
#    class_name extends RefCounted (pas un autoload). typage strict, ascii,
#    tabs. dependances injectables pour les tests headless.
# ---------------------------------------------------------------------------
$PatchKit = @'
class_name PatchKit
extends RefCounted
## PatchKit : application et previsualisation de patchs unifies standard
## (format @@ -a,b +c,d @@, produit par DiffEngine.unified et par les
## outils externes git diff).
##  - apply_unified(path, patch_texte) : contexte de chaque hunk verifie
##    par DiffEngine (refus integral en cas d ecart, jamais de modification
##    partielle), sauvegarde horodatee AVANT ecriture si SelfMod est
##    present, ecriture du resultat seulement si le patch est accepte.
##  - preview(path, patch_texte) : texte patche calcule SANS aucune
##    ecriture + stats {added, removed, common} pour la vue DiffView.
## dependances injectables pour les tests headless (le harnais -s ne
## charge pas les autoloads et les autres monolithes peuvent etre absents) :
## var engine (DiffEngine) et var selfmod (SelfMod), typees Object.
## typage strict, ascii.

var engine: Object = null
var selfmod: Object = null

func _resolve_engine() -> String:
	if engine != null:
		return ""
	var engine_path: String = "res://addons/mandelkrafter/ai/tools/diff_engine.gd"
	if not ResourceLoader.exists(engine_path):
		return "moteur de diff absent (executez build_mandelkraft_diffkit.ps1)."
	engine = load(engine_path).new()
	return ""

func _resolve_selfmod() -> void:
	if selfmod != null:
		return
	var selfmod_path: String = "res://addons/mandelkrafter/ai/tools/self_mod.gd"
	if ResourceLoader.exists(selfmod_path):
		selfmod = load(selfmod_path).new()

func apply_unified(path: String, patch_texte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "backup": "", "added": 0, "removed": 0}
	var target: String = path.strip_edges()
	if target == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(target):
		out["error"] = "fichier introuvable : " + target
		return out
	if patch_texte.strip_edges() == "":
		out["error"] = "patch vide"
		return out
	var err: String = _resolve_engine()
	if err != "":
		out["error"] = err
		return out
	var original: String = FileAccess.get_file_as_string(target)
	var applied: Dictionary = engine.call("apply_unified", original, patch_texte)
	if not bool(applied.get("ok", false)):
		out["error"] = String(applied.get("erreur", "patch refuse"))
		return out
	_resolve_selfmod()
	if selfmod != null:
		var bak: Dictionary = selfmod.call("make_backup", target)
		if bool(bak.get("ok", false)):
			out["backup"] = String(bak.get("backup", ""))
	var stats: Dictionary = engine.call("stats", original, String(applied.get("texte", "")))
	var wf: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture impossible : " + target
		return out
	wf.store_string(String(applied.get("texte", "")))
	wf.close()
	out["ok"] = true
	out["path"] = target
	out["added"] = int(stats.get("added", 0))
	out["removed"] = int(stats.get("removed", 0))
	return out

func preview(path: String, patch_texte: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "texte": "", "added": 0, "removed": 0, "common": 0}
	var target: String = path.strip_edges()
	if target == "":
		out["error"] = "chemin vide"
		return out
	if not FileAccess.file_exists(target):
		out["error"] = "fichier introuvable : " + target
		return out
	var err: String = _resolve_engine()
	if err != "":
		out["error"] = err
		return out
	var original: String = FileAccess.get_file_as_string(target)
	var applied: Dictionary = engine.call("apply_unified", original, patch_texte)
	if not bool(applied.get("ok", false)):
		out["error"] = String(applied.get("erreur", "patch refuse"))
		return out
	var patched: String = String(applied.get("texte", ""))
	var stats: Dictionary = engine.call("stats", original, patched)
	out["ok"] = true
	out["path"] = target
	out["texte"] = patched
	out["added"] = int(stats.get("added", 0))
	out["removed"] = int(stats.get("removed", 0))
	out["common"] = int(stats.get("common", 0))
	return out
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/patch_kit.gd" $PatchKit

# ---------------------------------------------------------------------------
# 6. tests/patch_kit_test.gd : 4 tests headless (moteur et selfmod injectes,
#    fichiers temporaires user:// nettoyes, aucun reseau, aucun autoload).
# ---------------------------------------------------------------------------
$PatchKitTest = @'
extends RefCounted
## tests de PatchKit : application valide, refus sans ecriture si le
## contexte differe, previsualisation sans ecriture, sauvegarde prealable.
## moteur DiffEngine et faux SelfMod injectes (aucun autoload).

const TMP_FILE: String = "user://tmp_patch_kit_test.gd"
const ORIGINAL: String = "var a: int = 1\nvar b: int = 2\nvar c: int = 3\n"
const VALID_PATCH: String = "@@ -1,3 +1,3 @@\n var a: int = 1\n-var b: int = 2\n+var b: int = 20\n var c: int = 3\n"
const BAD_PATCH: String = "@@ -1,3 +1,3 @@\n var a: int = 1\n-var zzz: int = 999\n+var b: int = 20\n var c: int = 3\n"

func _fresh() -> RefCounted:
	var pk: RefCounted = load("res://addons/mandelkrafter/ai/tools/patch_kit.gd").new()
	pk.set("engine", load("res://addons/mandelkrafter/ai/tools/diff_engine.gd").new())
	var wf: FileAccess = FileAccess.open(TMP_FILE, FileAccess.WRITE)
	wf.store_string(ORIGINAL)
	wf.close()
	return pk

func _clean() -> void:
	DirAccess.remove_absolute(TMP_FILE)

func test_apply_unified_valide() -> String:
	var pk: RefCounted = _fresh()
	var r: Dictionary = pk.call("apply_unified", TMP_FILE, VALID_PATCH)
	if not bool(r.get("ok", false)):
		_clean()
		return "patch valide attendu ok : " + String(r.get("error", ""))
	var content: String = FileAccess.get_file_as_string(TMP_FILE)
	_clean()
	if not content.contains("var b: int = 20"):
		return "la ligne modifiee devrait etre ecrite"
	return ""

func test_refus_sans_ecriture() -> String:
	var pk: RefCounted = _fresh()
	var r: Dictionary = pk.call("apply_unified", TMP_FILE, BAD_PATCH)
	if bool(r.get("ok", false)):
		_clean()
		return "un patch au contexte faux devrait etre refuse"
	var content: String = FileAccess.get_file_as_string(TMP_FILE)
	_clean()
	if content != ORIGINAL:
		return "le fichier devrait rester intact apres un refus"
	return ""

func test_preview_sans_ecriture() -> String:
	var pk: RefCounted = _fresh()
	var p: Dictionary = pk.call("preview", TMP_FILE, VALID_PATCH)
	var content: String = FileAccess.get_file_as_string(TMP_FILE)
	_clean()
	if not bool(p.get("ok", false)):
		return "previsualisation attendue ok : " + String(p.get("error", ""))
	if content != ORIGINAL:
		return "la previsualisation ne devrait rien ecrire"
	if int(p.get("added", -1)) != 1 or int(p.get("removed", -1)) != 1:
		return "stats attendues +1/-1, obtenu : " + str(p)
	if not String(p.get("texte", "")).contains("var b: int = 20"):
		return "le texte patche devrait contenir la modification"
	return ""

func test_sauvegarde_prealable() -> String:
	var pk: RefCounted = _fresh()
	var src: String = "extends RefCounted\nvar last_target: String = \"\"\nfunc make_backup(target: String) -> Dictionary:\n\tlast_target = target\n\treturn {\"ok\": true, \"backup\": \"user://fake.bak\"}\n"
	var g: GDScript = GDScript.new()
	g.source_code = src
	g.reload()
	var selfmod: RefCounted = g.new()
	pk.set("selfmod", selfmod)
	var r: Dictionary = pk.call("apply_unified", TMP_FILE, VALID_PATCH)
	_clean()
	if not bool(r.get("ok", false)):
		return "application attendue ok : " + String(r.get("error", ""))
	if String(r.get("backup", "")) != "user://fake.bak":
		return "la sauvegarde prealable devrait etre signalee : " + str(r)
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/patch_kit_test.gd" $PatchKitTest
# ---------------------------------------------------------------------------
# 1. delta_serializer.gd : serialisation delta (class_name DeltaSerializer)
# ---------------------------------------------------------------------------
$DeltaSer = @'
class_name DeltaSerializer
extends RefCounted

## serialisation delta des modifications de projet : instantanes par
## empreinte de contenu (chemin relatif -> sha256), delta entre deux
## instantanes (ajouts, suppressions, modifications), persistance
## atomique des deltas user://ia/deltas/delta_<tag>.json (tmp puis
## rename), plafond 32 deltas avec rotation par tag lexicographique.
## contrainte 1 Go libre : seuls les changements d etat sont stockes,
## jamais l arborescence complete.

const MAX_DELTAS: int = 32
const SKIP_DIRS: Array = [".godot", ".git", "workspace"]
const MAX_DEPTH: int = 6

var deltas_dir: String = "user://ia/deltas"

func snapshot(root: String) -> Dictionary:
	## instantane {chemin relatif: empreinte sha256} des fichiers suivis
	## (.gd, .json, .tscn, .cfg) sous root. dossier absent = instantane
	## vide (jamais d erreur bloquante).
	var out: Dictionary = {}
	_scan(root, root, out, 0)
	return out

func _scan(base: String, dir: String, out: Dictionary, depth: int) -> void:
	## parcours pur, sans thread OS, profondeur bornee.
	if depth > MAX_DEPTH:
		return
	var d: DirAccess = DirAccess.open(dir)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom != "." and nom != "..":
			var chemin: String = dir.path_join(nom)
			if d.current_is_dir():
				if not SKIP_DIRS.has(nom):
					_scan(base, chemin, out, depth + 1)
			elif _is_tracked(nom):
				var empreinte: String = FileAccess.get_sha256(chemin)
				if empreinte != "":
					out[String(chemin.trim_prefix(base))] = empreinte
		nom = d.get_next()
	d.list_dir_end()

func _is_tracked(nom: String) -> bool:
	## extensions suivies par les instantanes.
	return nom.ends_with(".gd") or nom.ends_with(".json") or nom.ends_with(".tscn") or nom.ends_with(".cfg")

func delta(ancien: Dictionary, nouveau: Dictionary) -> Dictionary:
	## delta entre deux instantanes : added (present ici seul), removed
	## (present la seul), changed (empreinte differente).
	var added: Array = []
	var removed: Array = []
	var changed: Array = []
	for cle in nouveau.keys():
		if not ancien.has(cle):
			added.append(cle)
		elif String(ancien[cle]) != String(nouveau[cle]):
			changed.append(cle)
	for cle in ancien.keys():
		if not nouveau.has(cle):
			removed.append(cle)
	return {"added": added, "removed": removed, "changed": changed}

func save_delta(tag: String, snap: Dictionary, del: Dictionary) -> Dictionary:
	## persiste un delta horodate (ecriture atomique tmp puis rename,
	## plafond MAX_DELTAS avec rotation par tag lexicographique).
	var t: String = tag.strip_edges()
	if t == "" or t.contains("/") or t.contains("\\") or t.contains(".."):
		return {"ok": false, "error": "tag invalide (vide ou chemin)"}
	_ensure_dir()
	var payload: Dictionary = {"tag": t, "date": Time.get_datetime_string_from_system(false, true), "added": del.get("added", []), "removed": del.get("removed", []), "changed": del.get("changed", []), "snap": snap}
	var final: String = deltas_dir.path_join("delta_" + t + ".json")
	var tmp: String = final + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible"}
	f.store_string(JSON.stringify(payload))
	f.close()
	if FileAccess.file_exists(final):
		DirAccess.remove_absolute(final)
	if DirAccess.rename_absolute(tmp, final) != OK:
		return {"ok": false, "error": "renommage atomique impossible"}
	_rotate()
	return {"ok": true, "path": final}

func load_delta(tag: String) -> Dictionary:
	## charge un delta persiste (validation typeof avant tout cast :
	## fichier corrompu = erreur explicite, jamais de crash).
	var final: String = deltas_dir.path_join("delta_" + tag.strip_edges() + ".json")
	if not FileAccess.file_exists(final):
		return {"ok": false, "error": "delta inconnu : " + tag}
	var f: FileAccess = FileAccess.open(final, FileAccess.READ)
	if f == null:
		return {"ok": false, "error": "lecture impossible"}
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return {"ok": false, "error": "delta corrompu"}
	return {"ok": true, "delta": data}

func list_deltas() -> Array:
	## tags des deltas persistes, tries par ordre lexicographique
	## croissant (les plus anciens d abord).
	var out: Array = []
	var d: DirAccess = DirAccess.open(deltas_dir)
	if d == null:
		return out
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.begins_with("delta_") and nom.ends_with(".json"):
			out.append(nom.trim_prefix("delta_").trim_suffix(".json"))
		nom = d.get_next()
	d.list_dir_end()
	out.sort()
	return out

func count() -> int:
	## nombre de deltas persistes.
	return list_deltas().size()

func remove_delta(tag: String) -> bool:
	## supprime un delta persiste. inconnu = false.
	var final: String = deltas_dir.path_join("delta_" + tag.strip_edges() + ".json")
	if not FileAccess.file_exists(final):
		return false
	DirAccess.remove_absolute(final)
	return true

func _rotate() -> void:
	## rotation : les tags les plus anciens (ordre lexicographique) partent
	## d abord au-dela du plafond.
	var tags: Array = list_deltas()
	while tags.size() > MAX_DELTAS:
		remove_delta(String(tags[0]))
		tags.pop_at(0)

func _ensure_dir() -> void:
	## cree le dossier des deltas si absent.
	if not DirAccess.dir_exists_absolute(deltas_dir):
		DirAccess.make_dir_recursive_absolute(deltas_dir)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/core/delta_serializer.gd" $DeltaSer

# ---------------------------------------------------------------------------
# 2. test_delta_serializer.gd : 6 tests headless
# ---------------------------------------------------------------------------
$TestDelta = @'
extends RefCounted

## tests du DeltaSerializer : instantane + delta complet, tag invalide,
## aller-retour persistance, delta inconnu, rotation du plafond,
## suppression. dossier dedie user://tmp_deltakit_test/, purge a chaque
## test.

const TMP_DIR: String = "user://tmp_deltakit_test"

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/core/delta_serializer.gd").new()
	k.set("deltas_dir", TMP_DIR + "/deltas")
	_purge()
	return k

func _purge() -> void:
	if DirAccess.dir_exists_absolute(TMP_DIR):
		DirAccess.remove_absolute(TMP_DIR)

func _write(nom: String, contenu: String) -> void:
	var chemin: String = TMP_DIR + "/projet/" + nom
	var parent: String = chemin.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f != null:
		f.store_string(contenu)
		f.close()

func test_snapshot_et_delta() -> String:
	var k: RefCounted = _make_kit()
	_write("a.gd", "un")
	_write("b.json", "deux")
	var avant: Dictionary = k.call("snapshot", TMP_DIR + "/projet")
	if avant.size() != 2:
		return "l instantane initial devrait contenir 2 fichiers"
	_write("a.gd", "un modifie")
	_write("c.gd", "trois")
	DirAccess.remove_absolute(TMP_DIR + "/projet/b.json")
	var apres: Dictionary = k.call("snapshot", TMP_DIR + "/projet")
	var del: Dictionary = k.call("delta", avant, apres)
	if (del.get("added", []) as Array).size() != 1:
		return "le delta devrait compter 1 ajout (c.gd)"
	if (del.get("removed", []) as Array).size() != 1:
		return "le delta devrait compter 1 suppression (b.json)"
	if (del.get("changed", []) as Array).size() != 1:
		return "le delta devrait compter 1 modification (a.gd)"
	_purge()
	return ""

func test_tag_invalide() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("save_delta", "", {}, {})
	if bool(r.get("ok", true)):
		return "un tag vide devrait etre refuse"
	var r2: Dictionary = k.call("save_delta", "../sneak", {}, {})
	if bool(r2.get("ok", true)):
		return "un tag avec remontee de chemin devrait etre refuse"
	_purge()
	return ""

func test_aller_retour() -> String:
	var k: RefCounted = _make_kit()
	var snap: Dictionary = {"a.gd": "AAAA"}
	var del: Dictionary = {"added": ["a.gd"], "removed": [], "changed": []}
	var r: Dictionary = k.call("save_delta", "essai", snap, del)
	if not bool(r.get("ok", false)):
		return "la sauvegarde d un delta valide devrait aboutir"
	var l: Dictionary = k.call("load_delta", "essai")
	if not bool(l.get("ok", false)):
		return "le delta enregistre devrait etre rechargeable"
	var d: Dictionary = l.get("delta", {})
	if String(d.get("tag", "")) != "essai":
		return "le delta recharge devrait conserver son tag"
	if (d.get("added", []) as Array).size() != 1:
		return "le delta recharge devrait conserver sa liste added"
	if (d.get("snap", {}) as Dictionary).size() != 1:
		return "le delta recharge devrait conserver son instantane"
	_purge()
	return ""

func test_inconnu() -> String:
	var k: RefCounted = _make_kit()
	var l: Dictionary = k.call("load_delta", "nimporte")
	if bool(l.get("ok", true)):
		return "un delta inconnu devrait rendre une erreur"
	if not String(l.get("error", "")).contains("inconnu"):
		return "l erreur devrait nommer le probleme"
	_purge()
	return ""

func test_rotation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 34:
		var tag: String = "t" + str(i)
		if i < 10:
			tag = "t0" + str(i)
		var r: Dictionary = k.call("save_delta", tag, {}, {})
		if not bool(r.get("ok", false)):
			return "le delta " + tag + " devrait etre enregistre"
		i += 1
	if int(k.call("count")) != 32:
		return "le plafond de 32 deltas devrait etre respecte"
	var tags: Array = k.call("list_deltas")
	if String(tags[0]) != "t02":
		return "la rotation devrait retirer les tags les plus anciens d abord (t02 reste premier)"
	_purge()
	return ""

func test_suppression() -> String:
	var k: RefCounted = _make_kit()
	k.call("save_delta", "cible", {}, {})
	if not bool(k.call("remove_delta", "cible")):
		return "la suppression d un delta existant devrait reussir"
	if bool(k.call("remove_delta", "cible")):
		return "la suppression d un delta deja supprime devrait echouer"
	if int(k.call("count")) != 0:
		return "le dossier devrait etre vide apres suppression"
	_purge()
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_delta_serializer.gd" $TestDelta

# ---------------------------------------------------------------------------
# 3. verification du monolithe
$AllScripts = @($SelfMod, $SelfModTest, $Sandbox, $SandboxTest, $WriteLock, $WriteLockTest, $PatchKit, $PatchKitTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    throw "[SELFMOD] ascii : $AsciiBad caractere(s) non ascii"
}
$WalrusBad = 0
foreach ($s in $AllScripts) {
    $WalrusBad += ([regex]::Matches($s, ":=" )).Count
}
if ($WalrusBad -gt 0) {
    throw "[SELFMOD] walrus := detecte : $WalrusBad"
}
Write-Host "[SELFMOD] verification du monolithe OK" -ForegroundColor Green
