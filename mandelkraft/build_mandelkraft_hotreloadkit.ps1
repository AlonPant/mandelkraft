# ============================================================
# build_mandelkraft_hotreloadkit.ps1 - v6.59 (version amelioree de v6-58)
# Monolithe hotreloadkit : HotReload (rechargement a chaud des .gd)
# Ameliorations v6-59 : tick periodique avec instantane memorise et
# anti-rebond integre, sauvegarde .bak automatique AVANT chaque
# rechargement, restauration du dernier etat, statistiques ok/echecs,
# detection par mtime ET taille (reecritures a la seconde pres),
# 10 tests.
# Genere :
#   addons/mandelkrafter/ai/tools/hot_reload.gd
#   tests/hot_reload_test.gd
# Regles : UTF-8 sans BOM, ASCII pur, tabs, typage strict, aucun walrus.
#          N ecrase jamais un fichier existant.
# ============================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Set-Location -LiteralPath $PSScriptRoot
[System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)

$TargetDir = "mandelkraft"
if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null
}
Set-Location -LiteralPath $TargetDir
[System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 {
    param([string]$Path, [string]$Content)
    $full = Join-Path (Get-Location).Path $Path
    if (Test-Path -LiteralPath $full) {
        Write-Host "[HOTRELOADKIT] fichier deja present, conserve : $Path"
        return
    }
    $dir = Split-Path -Parent $full
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[HOTRELOADKIT] ecrit : $Path"
}

$HotReload = @'
class_name HotReload
extends RefCounted

# Rechargement a chaud des scripts .gd : instantanes mtime + taille,
# detection des modifications/ajouts/suppressions, plan de
# rechargement dans l ordre des dependances, tick periodique avec
# anti-rebond integre, sauvegarde .bak avant chaque rechargement,
# restauration du dernier etat, statistiques et historique plafonne.

const PLAFOND_HISTO: int = 32

var delai_ms: int = 500
var dernier_tick_ms: int = -2147483648
var historique: Array = []
var nb_ok: int = 0
var nb_echecs: int = 0
var _snap: Dictionary = {}

func snapshot(racine: String) -> Dictionary:
	var res: Dictionary = {}
	_snapshot_rec(racine, 0, res)
	return res

func _snapshot_rec(dossier: String, profondeur: int, res: Dictionary) -> void:
	if profondeur > 6:
		return
	if not DirAccess.dir_exists_absolute(dossier):
		return
	var dir: DirAccess = DirAccess.open(dossier)
	if dir == null:
		return
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		var chemin: String = dossier.path_join(nom)
		if dir.current_is_dir():
			if not nom.begins_with("."):
				_snapshot_rec(chemin, profondeur + 1, res)
		elif nom.ends_with(".gd"):
			var taille: int = 0
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f != null:
				taille = int(f.get_length())
				f.close()
			res[chemin] = str(FileAccess.get_modified_time(chemin)) + ":" + str(taille)
		nom = dir.get_next()
	dir.list_dir_end()

func changes(snap: Dictionary, racine: String) -> Dictionary:
	var courant: Dictionary = snapshot(racine)
	var modifies: Array = []
	var ajoutes: Array = []
	var supprimes: Array = []
	var cles: Array = courant.keys()
	cles.sort()
	for i: int in range(cles.size()):
		var cle: String = String(cles[i])
		if snap.has(cle):
			if String(snap[cle]) != String(courant[cle]):
				modifies.append(cle)
		else:
			ajoutes.append(cle)
	var anciennes: Array = snap.keys()
	for i: int in range(anciennes.size()):
		var cle2: String = String(anciennes[i])
		if not courant.has(cle2):
			supprimes.append(cle2)
	return {"modifies": modifies, "ajoutes": ajoutes, "supprimes": supprimes}

func debounce_ok(dernier: int, maintenant: int, delai: int) -> bool:
	return maintenant - dernier >= delai

func tick(maintenant_ms: int, racine: String, dependances: Dictionary) -> Dictionary:
	if _snap.is_empty():
		_snap = snapshot(racine)
		dernier_tick_ms = maintenant_ms
		return {"tick": true, "premier": true, "plan": PackedStringArray()}
	if not debounce_ok(dernier_tick_ms, maintenant_ms, delai_ms):
		return {"tick": false, "plan": PackedStringArray()}
	dernier_tick_ms = maintenant_ms
	var ch: Dictionary = changes(_snap, racine)
	var ordre: PackedStringArray = plan(ch, dependances)
	_snap = snapshot(racine)
	return {"tick": true, "premier": false, "plan": ordre, "changes": ch}

func plan(ch: Dictionary, dependances: Dictionary) -> PackedStringArray:
	var modifies: Dictionary = {}
	var mods: Array = ch.get("modifies", [])
	for i: int in range(mods.size()):
		modifies[String(mods[i])] = 1
	var ajoutes: Array = ch.get("ajoutes", [])
	for i: int in range(ajoutes.size()):
		modifies[String(ajoutes[i])] = 1
	var ordre: PackedStringArray = PackedStringArray()
	var restants: Dictionary = modifies.duplicate()
	var garde: int = 0
	while restants.size() > 0 and garde < 64:
		garde += 1
		var progres: bool = false
		var cles: Array = restants.keys()
		cles.sort()
		for i: int in range(cles.size()):
			var cle: String = String(cles[i])
			if _dependances_ok(cle, ordre, modifies, dependances):
				ordre.append(cle)
				restants.erase(cle)
				progres = true
		if not progres:
			var cles2: Array = restants.keys()
			cles2.sort()
			for i: int in range(cles2.size()):
				ordre.append(String(cles2[i]))
			restants.clear()
	return ordre

func _dependances_ok(cle: String, ordre: PackedStringArray, modifies: Dictionary, dependances: Dictionary) -> bool:
	var deps: Array = dependances.get(cle, [])
	for i: int in range(deps.size()):
		var d: String = String(deps[i])
		if modifies.has(d) and not ordre.has(d):
			return false
	return true

func recharger(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		_noter(false, chemin, "fichier absent")
		return {"ok": false, "error": "fichier absent"}
	_sauvegarder_avant(chemin)
	var scr: Resource = load(chemin)
	if scr == null:
		_noter(false, chemin, "chargement echoue")
		return {"ok": false, "error": "chargement echoue"}
	if scr is GDScript:
		var g: GDScript = scr
		g.take_over_path(chemin)
		if g.reload() != OK:
			_noter(false, chemin, "rechargement refuse")
			return {"ok": false, "error": "rechargement refuse"}
	_noter(true, chemin, "")
	return {"ok": true, "chemin": chemin}

func _sauvegarder_avant(chemin: String) -> void:
	var src: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if src == null:
		return
	var contenu: String = src.get_as_text()
	src.close()
	var dst: FileAccess = FileAccess.open(chemin + ".bak", FileAccess.WRITE)
	if dst == null:
		return
	dst.store_string(contenu)
	dst.close()

func restore_dernier(chemin: String) -> Dictionary:
	var bak: String = chemin + ".bak"
	if not FileAccess.file_exists(bak):
		return {"ok": false, "error": "aucune sauvegarde"}
	var src: FileAccess = FileAccess.open(bak, FileAccess.READ)
	if src == null:
		return {"ok": false, "error": "lecture bak impossible"}
	var contenu: String = src.get_as_text()
	src.close()
	var dst: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if dst == null:
		return {"ok": false, "error": "ecriture impossible"}
	dst.store_string(contenu)
	dst.close()
	return {"ok": true, "chemin": chemin}

func _noter(ok: bool, chemin: String, erreur: String) -> void:
	if ok:
		nb_ok += 1
	else:
		nb_echecs += 1
	historique.append({"chemin": chemin, "ok": ok, "erreur": erreur, "heure": Time.get_ticks_msec()})
	while historique.size() > PLAFOND_HISTO:
		historique.pop_at(0)
'@

$HotReloadTest = @'
extends RefCounted

const DIR_ESSAI: String = "user://tmp_hotreloadkit_test/"

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR_ESSAI):
		var dir: DirAccess = DirAccess.open(DIR_ESSAI)
		dir.list_dir_begin()
		var nom: String = dir.get_next()
		while nom != "":
			if not dir.current_is_dir():
				DirAccess.remove_absolute(DIR_ESSAI + nom)
			nom = dir.get_next()
		dir.list_dir_end()
		DirAccess.remove_absolute(DIR_ESSAI)

func _ecrire(nom: String, contenu: String) -> String:
	DirAccess.make_dir_recursive_absolute(DIR_ESSAI)
	var chemin: String = DIR_ESSAI + nom
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()
	return chemin

func test_debounce() -> String:
	var hr: HotReload = HotReload.new()
	if hr.debounce_ok(1000, 1400, 500):
		return "1400 - 1000 < 500 devrait etre refuse"
	if not hr.debounce_ok(1000, 1500, 500):
		return "1500 - 1000 >= 500 devrait passer"
	return ""

func test_tick_premier_passage() -> String:
	_wipe()
	_ecrire("a.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	hr.delai_ms = 0
	var r: Dictionary = hr.tick(1000, DIR_ESSAI, {})
	if not bool(r["tick"]) or not bool(r["premier"]):
		return "premier tick devrait initialiser l instantane"
	if not PackedStringArray(r["plan"]).is_empty():
		return "premier tick ne devrait rien replanifier"
	_wipe()
	return ""

func test_tick_debounce_refuse() -> String:
	_wipe()
	_ecrire("a.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	hr.tick(1000, DIR_ESSAI, {})
	var r: Dictionary = hr.tick(1200, DIR_ESSAI, {})
	if bool(r["tick"]):
		return "tick trop tot devrait etre refuse"
	_wipe()
	return ""

func test_tick_detecte_modification() -> String:
	_wipe()
	var chemin: String = _ecrire("a.gd", "A\n")
	var hr: HotReload = HotReload.new()
	hr.delai_ms = 0
	hr.tick(1000, DIR_ESSAI, {})
	_ecrire("a.gd", "BB\n")
	var r: Dictionary = hr.tick(2000, DIR_ESSAI, {})
	var plan: PackedStringArray = r["plan"]
	if plan.size() != 1:
		return "une modification attendue, obtenues " + str(plan.size())
	if not plan.has(chemin):
		return "fichier modifie attendu dans le plan"
	_wipe()
	return ""

func test_sauvegarde_bak() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	var r: Dictionary = hr.recharger(chemin)
	if not bool(r.get("ok", false)):
		return "rechargement valide devrait reussir"
	if not FileAccess.file_exists(chemin + ".bak"):
		return "sauvegarde .bak attendue"
	var f: FileAccess = FileAccess.open(chemin + ".bak", FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if lu != "extends RefCounted\n":
		return "contenu .bak inattendu"
	_wipe()
	return ""

func test_restore_dernier() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "A\n")
	var hr: HotReload = HotReload.new()
	hr.recharger(chemin)
	_ecrire("bon.gd", "BB\n")
	var r: Dictionary = hr.restore_dernier(chemin)
	if not bool(r.get("ok", false)):
		return "restauration devrait reussir"
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if lu != "A\n":
		return "contenu restaure inattendu"
	_wipe()
	return ""

func test_recharger_valide() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "extends RefCounted\nfunc ping() -> String:\n\treturn \"pong\"\n")
	var hr: HotReload = HotReload.new()
	var r: Dictionary = hr.recharger(chemin)
	if not bool(r.get("ok", false)):
		return "rechargement valide devrait reussir : " + String(r.get("error", ""))
	if hr.nb_ok != 1:
		return "statistique ok attendue a 1"
	_wipe()
	return ""

func test_recharger_invalide() -> String:
	_wipe()
	var chemin: String = _ecrire("mauvais.gd", "func (: erreur\n")
	var hr: HotReload = HotReload.new()
	var r: Dictionary = hr.recharger(chemin)
	if bool(r.get("ok", true)):
		return "rechargement invalide devrait echouer"
	if hr.nb_echecs != 1:
		return "statistique echec attendue a 1"
	_wipe()
	return ""

func test_historique_plafond() -> String:
	_wipe()
	var chemin: String = _ecrire("bon.gd", "extends RefCounted\n")
	var hr: HotReload = HotReload.new()
	for i: int in range(40):
		hr.recharger(chemin)
	if hr.historique.size() != 32:
		return "historique attendu a 32, obtenu " + str(hr.historique.size())
	_wipe()
	return ""

func test_plan_cascade() -> String:
	var hr: HotReload = HotReload.new()
	var ch: Dictionary = {"modifies": ["res://a.gd", "res://b.gd"], "ajoutes": [], "supprimes": []}
	var deps: Dictionary = {"res://a.gd": ["res://b.gd"]}
	var ordre: PackedStringArray = hr.plan(ch, deps)
	if ordre.size() != 2:
		return "deux fichiers attendus dans le plan"
	if ordre[0] != "res://b.gd":
		return "la dependance b.gd devrait etre rechargee en premier"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/hot_reload.gd" $HotReload
Write-FileUtf8 "tests/hot_reload_test.gd" $HotReloadTest

# --- Verification standard v6.59 ---
$AllScripts = @($HotReload, $HotReloadTest)
$problemes = 0
foreach ($s in $AllScripts) {
    $nonAscii = $false
    foreach ($c in $s.ToCharArray()) {
        if ([int]$c -gt 127) { $nonAscii = $true; break }
    }
    if ($nonAscii) { $problemes++; Write-Host "[HOTRELOADKIT] non ascii detecte" }
    if ($s -match ':=') { $problemes++; Write-Host "[HOTRELOADKIT] walrus detecte" }
    $ouvrantes = 0
    $fermantes = 0
    foreach ($c in $s.ToCharArray()) {
        if ($c -eq '{') { $ouvrantes++ }
        if ($c -eq '}') { $fermantes++ }
    }
    if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[HOTRELOADKIT] accolades desequilibrees ($ouvrantes / $fermantes)" }
}
if ($problemes -gt 0) {
    Write-Host "[HOTRELOADKIT] ECHEC verification : $problemes probleme(s)"
    exit 1
}
Write-Host "[HOTRELOADKIT] v6.59 verification OK (ascii, walrus, accolades) - 10 tests"
