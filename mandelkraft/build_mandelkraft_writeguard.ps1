# ============================================================================
#  build_mandelkraft_writeguard.ps1 - MONOLITHE PROTECTION ECRITURE v1.1
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v1.1 : ecritures atomiques (tmp + rename) des JSON.
#  v1.0 : TOOL write_guard : liste de fichiers proteges en ecriture
#  (proteger, liberer, lister, est_protege, verif), persistance dans
#  user://ia/write_guard.json. L agent doit appeler verif avant tout
#  write_file / apply_patch sur un chemin sensible ; la branche dispatch
#  est donc a coller AU DEBUT des branches write_file et apply_patch.
#  TOOL compagnon guard_audit : rapport des protections (liste, doublons,
#  chemins inexistants).
#  BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool) :
#    "write_guard":
#        var wg_path: String = "res://addons/mandelkrafter/ai/tools/write_guard.gd"
#        if not ResourceLoader.exists(wg_path):
#            return "ERROR: module writeguard absent (executez build_mandelkraft_writeguard.ps1)."
#        var wg: RefCounted = load(wg_path).new()
#        var wg_res: Dictionary = wg.call("run", args)
#        if not bool(wg_res.get("ok", false)):
#            return "ERROR: " + String(wg_res.get("error", ""))
#        return "OK: " + String(wg_res.get("resultat", ""))
#    "guard_audit": (même pattern avec addons/mandelkrafter/ai/tools/guard_audit.gd)
#  ET, dans les branches "write_file" et "apply_patch", AVANT le traitement :
#    var wgv: RefCounted = load("res://addons/mandelkrafter/ai/tools/write_guard.gd").new() if ResourceLoader.exists("res://addons/mandelkrafter/ai/tools/write_guard.gd") else null
#    if wgv != null:
#        var wgv_res: Dictionary = wgv.call("verif", path)
#        if not bool(wgv_res.get("ok", true)):
#            return "ERROR: ecriture refusee par write_guard : " + String(wgv_res.get("error", ""))
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_writeguard-v1-1"
# title: "build_mandelkraft_writeguard.ps1 (v1.1)"
# type: "code"
# language: "powershell"

param([switch]$Forcer)
Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[WRITEGUARD] installation du module protection ecriture v1.0..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        if (-not $Forcer) {
            Write-Host "deja present, conserve : $Path (utilisez -Forcer pour remplacer)" -ForegroundColor DarkGray
            return
        }
        Write-Host "remplace : $Path" -ForegroundColor Yellow
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# 1. write_guard.gd : TOOL write_guard
# ---------------------------------------------------------------------------
$WriteGuard = @'
extends RefCounted
## write_guard : fichiers proteges en ecriture (module writeguard).
## v1.0 : actions proteger, liberer, lister, est_protege, verif.
## persistance user://ia/write_guard.json (liste, plafond 100).
## verif(chemin) renvoie ok=false si le chemin est protege : a appeler
## avant tout write_file / apply_patch. ascii pur, typage strict.

const FICHIER: String = "user://ia/write_guard.json"
const PLAFOND: int = 100

func _charger() -> PackedStringArray:
	if not FileAccess.file_exists(FICHIER):
		return PackedStringArray()
	var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	var res: PackedStringArray = PackedStringArray()
	if donnees is Array:
		for v in donnees as Array:
			if v is String:
				res.append(String(v))
	return res

func _sauver(liste: PackedStringArray) -> bool:
	var parent: String = FICHIER.get_base_dir()
	DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = FICHIER + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	var tableau: Array = []
	for v in liste:
		tableau.append(String(v))
	f.store_string(JSON.stringify(tableau))
	f.close()
	if not DirAccess.rename_absolute(tmp, FICHIER):
		DirAccess.remove_absolute(tmp)
		return false
	return true

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "lister"))
	match action:
		"lister":
			var liste: PackedStringArray = _charger()
			var lignes: PackedStringArray = PackedStringArray()
			lignes.append(str(liste.size()) + " fichier(s) protege(s)")
			for i in range(liste.size()):
				lignes.append("  " + str(i + 1) + ". " + liste[i])
			return {"ok": true, "proteges": Array(liste), "resultat": "\n".join(lignes)}
		"proteger":
			var chemin: String = String(args.get("path", ""))
			if chemin == "":
				return {"ok": false, "error": "argument path manquant"}
			var liste: PackedStringArray = _charger()
			if liste.has(chemin):
				return {"ok": true, "resultat": "deja protege : " + chemin}
			if liste.size() >= PLAFOND:
				return {"ok": false, "error": "plafond de " + str(PLAFOND) + " protections atteint"}
			liste.append(chemin)
			if not _sauver(liste):
				return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
			return {"ok": true, "resultat": "fichier protege : " + chemin}
		"liberer":
			var chemin_l: String = String(args.get("path", ""))
			if chemin_l == "":
				return {"ok": false, "error": "argument path manquant"}
			var liste: PackedStringArray = _charger()
			if not liste.has(chemin_l):
				return {"ok": true, "resultat": "n etait pas protege : " + chemin_l}
			var nouvelle: PackedStringArray = PackedStringArray()
			for v in liste:
				if String(v) != chemin_l:
					nouvelle.append(String(v))
			if not _sauver(nouvelle):
				return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
			return {"ok": true, "resultat": "protection levee : " + chemin_l}
		"est_protege":
			var chemin_e: String = String(args.get("path", ""))
			if chemin_e == "":
				return {"ok": false, "error": "argument path manquant"}
			var est: bool = _charger().has(chemin_e)
			return {"ok": true, "protege": est, "resultat": chemin_e + " : " + ("protege" if est else "non protege")}
		_:
			return {"ok": false, "error": "action inconnue : " + action + " (proteger, liberer, lister, est_protege)"}

## verif : appel direct (sans args) depuis les branches write_file /
## apply_patch du dispatch. ok=false si le chemin est protege.
func verif(chemin: String) -> Dictionary:
	if chemin == "":
		return {"ok": false, "error": "chemin vide"}
	if _charger().has(chemin):
		return {"ok": false, "error": "fichier protege : " + chemin}
	return {"ok": true, "resultat": "ecriture autorisee"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	DirAccess.remove_absolute(FICHIER)
	var p1: Dictionary = run({"action": "proteger", "path": "res://project.godot"})
	if not bool(p1.get("ok", false)):
		echecs += 1
		notes.append("proteger : echec")
	var v1: Dictionary = verif("res://project.godot")
	if bool(v1.get("ok", true)):
		echecs += 1
		notes.append("verif : refus attendu")
	var v2: Dictionary = verif("res://main.gd")
	if not bool(v2.get("ok", false)):
		echecs += 1
		notes.append("verif : autorisation attendue")
	var l1: Dictionary = run({"action": "liberer", "path": "res://project.godot"})
	if not bool(l1.get("ok", false)):
		echecs += 1
		notes.append("liberer : echec")
	var v3: Dictionary = verif("res://project.godot")
	if not bool(v3.get("ok", false)):
		echecs += 1
		notes.append("verif : autorisation attendue apres liberation")
	DirAccess.remove_absolute(FICHIER)
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/write_guard.gd" $WriteGuard

# 2. guard_audit.gd : TOOL guard_audit (compagnon)
# ---------------------------------------------------------------------------
$GuardAudit = @'
extends RefCounted
## guard_audit : rapport des protections (module writeguard).
## v1.0 : charge la liste protegee, distingue les chemins existants des
## inexistants, detecte les doublons, propose un nettoyage (action
## purger_inexistants). ascii pur, typage strict.

const FICHIER: String = "user://ia/write_guard.json"

func _charger() -> PackedStringArray:
	if not FileAccess.file_exists(FICHIER):
		return PackedStringArray()
	var donnees: Variant = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	var res: PackedStringArray = PackedStringArray()
	if donnees is Array:
		for v in donnees as Array:
			if v is String:
				res.append(String(v))
	return res

func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "rapport"))
	var liste: PackedStringArray = _charger()
	var existants: PackedStringArray = PackedStringArray()
	var inexistants: PackedStringArray = PackedStringArray()
	var doublons: PackedStringArray = PackedStringArray()
	var vus: Dictionary = {}
	for v in liste:
		var c: String = String(v)
		if vus.has(c):
			doublons.append(c)
			continue
		vus[c] = true
		if FileAccess.file_exists(c) or DirAccess.dir_exists_absolute(c):
			existants.append(c)
		else:
			inexistants.append(c)
	if action == "purger_inexistants":
		if inexistants.is_empty() and doublons.is_empty():
			return {"ok": true, "purges": 0, "resultat": "rien a purger"}
		var nouvelle: PackedStringArray = PackedStringArray()
		for v in liste:
			var c: String = String(v)
			if not inexistants.has(c) and not nouvelle.has(c):
				nouvelle.append(c)
		var parent: String = FICHIER.get_base_dir()
		DirAccess.make_dir_recursive_absolute(parent)
		var tmp_p: String = FICHIER + ".tmp"
		var f: FileAccess = FileAccess.open(tmp_p, FileAccess.WRITE)
		if f == null:
			return {"ok": false, "error": "sauvegarde impossible : " + FICHIER}
		var tableau: Array = []
		for v in nouvelle:
			tableau.append(String(v))
		f.store_string(JSON.stringify(tableau))
		f.close()
		if not DirAccess.rename_absolute(tmp_p, FICHIER):
			DirAccess.remove_absolute(tmp_p)
			return {"ok": false, "error": "renommage impossible : " + FICHIER}
		return {"ok": true, "purges": inexistants.size() + doublons.size(), "resultat": str(inexistants.size() + doublons.size()) + " entree(s) purgee(s)"}
	var lignes: PackedStringArray = PackedStringArray()
	lignes.append(str(liste.size()) + " protection(s) : " + str(existants.size()) + " existante(s), " + str(inexistants.size()) + " inexistante(s), " + str(doublons.size()) + " doublon(s)")
	for v in existants:
		lignes.append("  OK       " + String(v))
	for v in inexistants:
		lignes.append("  ABSENT   " + String(v))
	for v in doublons:
		lignes.append("  DOUBLON  " + String(v))
	return {"ok": true, "existants": Array(existants), "inexistants": Array(inexistants), "doublons": Array(doublons), "resultat": "\n".join(lignes)}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var tmp: String = "user://zk_guard_audit_test.gd"
	DirAccess.remove_absolute(FICHIER)
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f != null:
		f.store_string("extends Node")
		f.close()
	var gf: FileAccess = FileAccess.open(FICHIER, FileAccess.WRITE)
	if gf != null:
		gf.store_string(JSON.stringify([tmp, tmp, "res://zk_absent_xyz.gd"]))
		gf.close()
	var r: Dictionary = run({})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("rapport : echec")
	else:
		if (r.get("doublons", []) as Array).size() != 1:
			echecs += 1
			notes.append("rapport : 1 doublon attendu")
		if (r.get("inexistants", []) as Array).size() != 1:
			echecs += 1
			notes.append("rapport : 1 inexistant attendu")
	var p: Dictionary = run({"action": "purger_inexistants"})
	if not bool(p.get("ok", false)) or int(p.get("purges", 0)) != 2:
		echecs += 1
		notes.append("purger : 2 purges attendues")
	var r2: Dictionary = run({})
	if (r2.get("existants", []) as Array).size() != 1:
		echecs += 1
		notes.append("apres purge : 1 existant attendu")
	DirAccess.remove_absolute(tmp)
	DirAccess.remove_absolute(FICHIER)
	return {"ok": echecs == 0, "tests": 3, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(3 - echecs) + "/3 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/guard_audit.gd" $GuardAudit

Write-Host "[WRITEGUARD] termine." -ForegroundColor Cyan
