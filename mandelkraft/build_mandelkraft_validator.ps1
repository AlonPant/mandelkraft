# ============================================================================
#  build_mandelkraft_validator.ps1 - MONOLITHE VALIDATEUR v3.0
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier
#  existant sauf si -Forcer est passe.
#  v3.0 : nouvelle methode run_all_self_tests() qui enchaine l auto-test de
#  tous les modules installes dans ai/tools (futur TOOL module_test_all) ;
#  installe en plus l outil compagnon dep_check (TOOL dep_check) : scan des
#  references preload / load des scripts, signalement des references
#  manquantes et des scripts orphelins.
#  v2.0 : nouvelles verifications (plugin.cfg, autoloads dupliques,
#  fichiers .gd vides), avertissements d indentation par espaces separes
#  des problemes bloquants, validate_file() pour un fichier unique,
#  auto-test integre. retour enrichi {ok, verifications, problemes,
#  avertissements}.
#  v1.0 : creation initiale.
#  TOOL validate_project deja dispatche par agentcorekit v6.9 (interface
#  amont inchangee ; champs supplementaires ignores par l ancien dispatch).
#  BRANCHES DISPATCH pour les nouveautes (a coller dans _execute_tool) :
#    "dep_check": (même pattern avec addons/mandelkrafter/ai/tools/dep_check.gd)
#    "module_test_all": (snippet complet dans la section Integration)
#  RE-COPIER ce monolithe.
# ============================================================================
# name: "build_mandelkraft_validator-v3-0"
# title: "build_mandelkraft_validator.ps1 (v3.0)"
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

Write-Host "[VALIDATOR] installation du module validateur v3.0..." -ForegroundColor Cyan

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

# 1. project_validator.gd : TOOL validate_project (corps v3.0 :
#    run_all_self_tests() ajoute)
# ---------------------------------------------------------------------------
$ProjectValidator = @'
extends RefCounted
## project_validator : validation de la structure du projet (module validator).
## v3.0 : run_all_self_tests() execute l auto-test de tous les modules
## installes dans ai/tools. v2.0 : retour {ok, verifications, problemes :
## [{file, issue}], avertissements : [{file, issue}]}, validate_file() pour
## un fichier seul. ascii pur, typage strict.

var problemes: Array = []
var avertissements: Array = []
var verifications: int = 0

func _check(cond: bool, file: String, issue: String) -> void:
	verifications += 1
	if not cond:
		problemes.append({"file": file, "issue": issue})

func _parse_chemin(ligne: String) -> String:
	if not ligne.contains("res://"):
		return ""
	return ligne.get_slice("res://", 1).rstrip("\"").strip_edges()

func _problemes_indentation(texte: String) -> int:
	var mauvais: int = 0
	for l_v in texte.split("\n"):
		var ligne: String = String(l_v)
		if ligne.begins_with("    ") or ligne.begins_with("\t "):
			mauvais += 1
	return mauvais

func validate_project() -> Dictionary:
	problemes = []
	avertissements = []
	verifications = 0
	_check(FileAccess.file_exists("res://project.godot"), "project.godot", "fichier projet absent")
	_check(DirAccess.dir_exists_absolute("res://addons/mandelkrafter"), "addons/mandelkrafter", "dossier addon absent")
	_check(FileAccess.file_exists("res://icon.svg"), "icon.svg", "icone absente")
	_check(FileAccess.file_exists("res://addons/mandelkrafter/plugin.cfg"), "addons/mandelkrafter/plugin.cfg", "plugin.cfg absent")
	var pf: FileAccess = FileAccess.open("res://project.godot", FileAccess.READ)
	if pf == null:
		return {"ok": false, "verifications": verifications, "problemes": problemes, "avertissements": avertissements}
	var in_auto: bool = false
	var noms_auto: Dictionary = {}
	for l_v in pf.get_as_text().split("\n"):
		var ligne: String = String(l_v).strip_edges()
		if ligne.begins_with("run/main_scene") and ligne.contains("res://"):
			var scene: String = _parse_chemin(ligne)
			_check(FileAccess.file_exists("res://" + scene), "project.godot", "scene principale introuvable : " + scene)
		if ligne.begins_with("[autoload]"):
			in_auto = true
			continue
		if ligne.begins_with("["):
			in_auto = false
			continue
		if in_auto and ligne.contains("res://"):
			var nom_auto: String = ligne.get_slice("=", 0).strip_edges()
			var rel: String = _parse_chemin(ligne)
			if rel != "":
				_check(FileAccess.file_exists("res://" + rel), "project.godot", "autoload introuvable : res://" + rel)
			if noms_auto.has(nom_auto):
				problemes.append({"file": "project.godot", "issue": "autoload duplique : " + nom_auto})
			else:
				noms_auto[nom_auto] = true
	pf.close()
	_scan_dossier("res://addons/mandelkrafter")
	return {"ok": problemes.is_empty(), "verifications": verifications, "problemes": problemes, "avertissements": avertissements}

func validate_file(path: String) -> Dictionary:
	problemes = []
	avertissements = []
	verifications = 0
	if not FileAccess.file_exists(path):
		return {"ok": false, "verifications": 1, "problemes": [{"file": path, "issue": "fichier absent"}], "avertissements": []}
	verifier_script(path)
	return {"ok": problemes.is_empty(), "verifications": verifications, "problemes": problemes, "avertissements": avertissements}

func verifier_script(chemin: String) -> void:
	verifications += 1
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		problemes.append({"file": chemin, "issue": "lecture impossible"})
		return
	var txt: String = f.get_as_text()
	f.close()
	if txt.strip_edges() == "":
		problemes.append({"file": chemin, "issue": "fichier vide"})
	var bad: int = 0
	for octet in txt.to_utf8_buffer():
		if octet > 127:
			bad += 1
	if bad > 0:
		problemes.append({"file": chemin, "issue": str(bad) + " octet(s) non ascii"})
	var mauvaise_indent: int = _problemes_indentation(txt)
	if mauvaise_indent > 0:
		avertissements.append({"file": chemin, "issue": str(mauvaise_indent) + " ligne(s) indentee(s) par espaces"})

func _scan_dossier(dossier: String) -> void:
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.begins_with("."):
			nom = d.get_next()
			continue
		var chemin: String = dossier.path_join(nom)
		if d.current_is_dir():
			_scan_dossier(chemin)
		elif nom.ends_with(".gd"):
			verifier_script(chemin)
		nom = d.get_next()
	d.list_dir_end()

func run_all_self_tests() -> Dictionary:
	var dossier: String = "res://addons/mandelkrafter/ai/tools"
	var modules: PackedStringArray = PackedStringArray()
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return {"ok": false, "modules": [], "echecs": 1, "resultat": "dossier introuvable : " + dossier}
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.ends_with(".gd"):
			modules.append(dossier.path_join(nom))
		nom = d.get_next()
	d.list_dir_end()
	modules.sort()
	var resultats: Array = []
	var echecs: int = 0
	for m_v in modules:
		var chemin: String = String(m_v)
		var module: Variant = load(chemin).new()
		if module == null or not (module as Object).has_method("self_test"):
			resultats.append({"module": chemin.get_file(), "ok": false, "resultat": "auto-test absent"})
			echecs += 1
			continue
		var res: Dictionary = (module as Object).call("self_test")
		var ok_m: bool = bool(res.get("ok", false))
		if not ok_m:
			echecs += 1
		resultats.append({"module": chemin.get_file(), "ok": ok_m, "resultat": String(res.get("resultat", "")), "notes": res.get("notes", [])})
	var total: int = modules.size()
	return {"ok": echecs == 0, "modules": resultats, "echecs": echecs, "resultat": str(total - echecs) + "/" + str(total) + " modules OK"}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if _parse_chemin("AIAgentManager=\"*res://addons/mandelkrafter/servers/agent/ai_agent_manager.gd\"") != "addons/mandelkrafter/servers/agent/ai_agent_manager.gd":
		echecs += 1
		notes.append("parse_chemin : extraction incorrecte")
	if _problemes_indentation("func a():\n    return 1") != 1:
		echecs += 1
		notes.append("indentation : ligne a espaces non detectee")
	problemes = []
	verifications = 0
	_check(false, "x.gd", "test")
	if problemes.size() != 1 or verifications != 1:
		echecs += 1
		notes.append("check : compteurs incorrects")
	var avant: int = problemes.size()
	_scan_dossier("res://dossier_absent_zk/")
	if problemes.size() != avant:
		echecs += 1
		notes.append("scan : dossier absent mal gere")
	var vp: Dictionary = validate_project()
	if not vp.has("verifications") or not vp.has("problemes") or not vp.has("avertissements"):
		echecs += 1
		notes.append("validate_project : retour incomplet")
	if not has_method("run_all_self_tests"):
		echecs += 1
		notes.append("run_all_self_tests : methode absente")
	return {"ok": echecs == 0, "tests": 6, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(6 - echecs) + "/6 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/project_validator.gd" $ProjectValidator

# 2. dep_check.gd : TOOL dep_check (compagnon v3.0)
# ---------------------------------------------------------------------------
$DepCheck = @'
extends RefCounted
## dep_check : controle des dependances de scripts (module validator).
## v3.0 : scan recursif des fichiers .gd, extraction des references
## preload("res://...") et load("res://...") (user:// accepte aussi),
## signalement des references manquantes et des scripts orphelins (jamais
## references par un preload / load ; heuristic : class_name et scenes non
## pris en compte). ascii pur, typage strict.

const REGEX_REF: String = "(?:preload|load)\\([\"']((?:res|user)://[^\"']+)[\"']\\)"
const DOSSIERS_IGNORES: Array = [".godot", ".tmp", "backup", "zk_dep_test"]

func _scanner(dossier: String, scripts: PackedStringArray, references: Dictionary) -> void:
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.begins_with("."):
			nom = d.get_next()
			continue
		var chemin: String = dossier.path_join(nom)
		if d.current_is_dir():
			var ignore: bool = false
			for ig_v in DOSSIERS_IGNORES:
				if nom == String(ig_v):
					ignore = true
					break
			if not ignore:
				_scanner(chemin, scripts, references)
		elif nom.ends_with(".gd"):
			scripts.append(chemin)
			_extraire(chemin, references)
		nom = d.get_next()
	d.list_dir_end()

func _extraire(chemin: String, references: Dictionary) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var txt: String = f.get_as_text()
	f.close()
	var reg: RegEx = RegEx.create_from_string(REGEX_REF)
	var m: RegExMatch = reg.search(txt)
	while m != null:
		var ref: String = m.get_string(1)
		if not references.has(ref):
			references[ref] = []
		(references[ref] as Array).append(chemin)
		m = reg.search(txt, m.get_end())

func run(args: Dictionary) -> Dictionary:
	var racine: String = String(args.get("racine", "res://"))
	var chercher_orphelins: bool = String(args.get("orphelins", "1")) == "1"
	var scripts: PackedStringArray = PackedStringArray()
	var references: Dictionary = {}
	_scanner(racine, scripts, references)
	var manquantes: Array = []
	for ref_v in references.keys():
		var ref: String = String(ref_v)
		if not FileAccess.file_exists(ref) and not DirAccess.dir_exists_absolute(ref):
			for src_v in references[ref]:
				manquantes.append({"file": String(src_v), "ref": ref})
	var orphelins: PackedStringArray = PackedStringArray()
	if chercher_orphelins:
		for s_v in scripts:
			var s: String = String(s_v)
			if not references.has(s):
				orphelins.append(s)
	var txt: String = str(scripts.size()) + " script(s) scanne(s)"
	if manquantes.size() > 0:
		txt += ", " + str(manquantes.size()) + " reference(s) manquante(s)"
	if orphelins.size() > 0:
		txt += ", " + str(orphelins.size()) + " script(s) orphelin(s)"
	if manquantes.is_empty() and orphelins.is_empty():
		txt += ", aucune anomalie"
	return {"ok": manquantes.is_empty(), "scannes": scripts.size(), "manquantes": manquantes, "orphelins": orphelins, "resultat": txt}

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var dossier_t: String = "user://zk_dep_test"
	DirAccess.make_dir_recursive_absolute(dossier_t)
	var fa: FileAccess = FileAccess.open(dossier_t + "/a.gd", FileAccess.WRITE)
	if fa != null:
		fa.store_string("extends RefCounted\nvar b = load(\"" + dossier_t + "/b.gd\")\nvar y = load(\"user://zk_absent_zk.gd\")\n")
		fa.close()
	var fb: FileAccess = FileAccess.open(dossier_t + "/b.gd", FileAccess.WRITE)
	if fb != null:
		fb.store_string("extends RefCounted\n")
		fb.close()
	var fc: FileAccess = FileAccess.open(dossier_t + "/c.gd", FileAccess.WRITE)
	if fc != null:
		fc.store_string("extends RefCounted\n")
		fc.close()
	if fa == null or fb == null or fc == null:
		return {"ok": false, "tests": 4, "echecs": 1, "notes": PackedStringArray(["preparation des fichiers de test impossible"]), "resultat": "ECHEC : environnement user:// indisponible"}
	var r1: Dictionary = run({"racine": dossier_t, "orphelins": "1"})
	if int(r1.get("scannes", 0)) != 3:
		echecs += 1
		notes.append("scan : nombre de scripts incorrect")
	var manq: Array = r1.get("manquantes", [])
	if manq.size() != 1 or String((manq[0] as Dictionary).get("ref", "")) != "user://zk_absent_zk.gd":
		echecs += 1
		notes.append("manquantes : reference absente mal signalee")
	var orph: PackedStringArray = r1.get("orphelins", []) as PackedStringArray
	if not orph.has(dossier_t + "/c.gd") or orph.has(dossier_t + "/b.gd"):
		echecs += 1
		notes.append("orphelins : c.gd attendu, b.gd reference")
	var r2: Dictionary = run({"racine": dossier_t, "orphelins": "0"})
	if ((r2.get("orphelins", []) as PackedStringArray).size()) != 0:
		echecs += 1
		notes.append("orphelins : option desactivee ignoree")
	var r3: Dictionary = run({"racine": "user://zk_dossier_absent_zk"})
	if int(r3.get("scannes", -1)) != 0 or not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("racine absente : retour incorrect")
	DirAccess.remove_absolute(dossier_t + "/a.gd")
	DirAccess.remove_absolute(dossier_t + "/b.gd")
	DirAccess.remove_absolute(dossier_t + "/c.gd")
	DirAccess.remove_absolute(dossier_t)
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}
'@

Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/dep_check.gd" $DepCheck

Write-Host "[VALIDATOR] termine." -ForegroundColor Cyan
