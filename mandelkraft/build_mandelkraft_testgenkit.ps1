# ============================================================
# build_mandelkraft_testgenkit.ps1 - v6.59 (version amelioree de v6-58)
# Monolithe testgenkit : TestGen (squelettes de tests *_test.gd)
# Ameliorations v6-59 : extraction des parametres de chaque fonction,
# detection de class_name avec repli sur le nom de fichier,
# scan_dossier (un squelette par .gd, cibles existantes sautees,
# fichiers de tests exclus), 10 tests.
# Genere :
#   addons/mandelkrafter/ai/tools/test_gen.gd
#   tests/test_gen_test.gd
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
        Write-Host "[TESTGENKIT] fichier deja present, conserve : $Path"
        return
    }
    $dir = Split-Path -Parent $full
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[TESTGENKIT] ecrit : $Path"
}

$TestGen = @'
class_name TestGen
extends RefCounted

# Generation de squelettes de tests pour le banc (extends RefCounted,
# methodes test_ renvoyant "" ou un message). Extraction des fonctions
# par regex compilee une fois (nom, marqueur statique, parametres),
# detection de class_name avec repli sur le nom de fichier,
# scan_dossier generant un squelette par .gd source, cibles existantes
# sautees, fichiers de tests exclus, ecriture atomique sans ecrasement.

const EXCLUES: Array = ["_init", "_ready", "_process", "_notification", "_enter_tree", "_exit_tree"]

var _re_func: RegEx = RegEx.create_from_string("(?m)^[ \\t]*(static[ \\t]+)?func[ \\t]+([A-Za-z_][A-Za-z0-9_]*)[ \\t]*\\(([^)]*)\\)")
var _re_classe: RegEx = RegEx.create_from_string("(?m)^class_name[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")

func extraire_fonctions(source: String, inclure_privees: bool) -> Dictionary:
	var noms: Array = []
	var statiques: Dictionary = {}
	var params: Dictionary = {}
	var matches: Array = _re_func.search_all(source)
	for i: int in range(matches.size()):
		var m: RegExMatch = matches[i]
		var nom: String = m.get_string(2)
		var est_statique: bool = m.get_string(1) != ""
		if not inclure_privees and nom.begins_with("_"):
			continue
		if EXCLUES.has(nom):
			continue
		noms.append(nom)
		if est_statique:
			statiques[nom] = 1
		params[nom] = m.get_string(3).strip_edges()
	return {"noms": noms, "statiques": statiques, "params": params}

func extraire_class_name(source: String) -> String:
	var m: RegExMatch = _re_classe.search(source)
	if m == null:
		return ""
	return m.get_string(1)

func gen_squelette(nom_classe: String, fonctions: Dictionary) -> String:
	var noms: Array = fonctions.get("noms", [])
	var statiques: Dictionary = fonctions.get("statiques", {})
	var params: Dictionary = fonctions.get("params", {})
	var lignes: Array = []
	lignes.append("extends RefCounted")
	lignes.append("")
	lignes.append("# Squelette genere pour " + nom_classe + " : completer chaque test.")
	lignes.append("")
	for i: int in range(noms.size()):
		var nom: String = String(noms[i])
		var marqueur: String = ""
		if statiques.has(nom):
			marqueur = " (statique)"
		var p: String = String(params.get(nom, ""))
		lignes.append("func test_" + nom + "() -> String:")
		lignes.append("\t# " + nom + marqueur + " params : " + p)
		lignes.append("\treturn \"TODO " + nom + "\"")
		lignes.append("")
	return "\n".join(PackedStringArray(lignes))

func gen_fichier(chemin: String, source: String, nom_classe: String, inclure_privees: bool) -> Dictionary:
	if FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier existant, ecrasement refuse"}
	if not chemin.ends_with(".gd"):
		return {"ok": false, "error": "extension .gd obligatoire"}
	if nom_classe.is_empty():
		return {"ok": false, "error": "nom de classe requis"}
	var fonctions: Dictionary = extraire_fonctions(source, inclure_privees)
	var texte: String = gen_squelette(nom_classe, fonctions)
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture tmp impossible"}
	f.store_string(texte)
	f.close()
	var err: int = DirAccess.rename_absolute(tmp, chemin)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return {"ok": false, "error": "rename echoue"}
	var noms: Array = fonctions.get("noms", [])
	return {"ok": true, "chemin": chemin, "tests": noms.size()}

func scan_dossier(racine_scan: String, sortie_dir: String, inclure_privees: bool) -> Dictionary:
	var res: Dictionary = {"generes": 0, "sautes": 0, "erreurs": []}
	_scan_rec(racine_scan, 0, sortie_dir, inclure_privees, res)
	return res

func _scan_rec(dossier_scan: String, profondeur: int, sortie_dir: String, inclure_privees: bool, res: Dictionary) -> void:
	if profondeur > 6:
		return
	if not DirAccess.dir_exists_absolute(dossier_scan):
		return
	var dir: DirAccess = DirAccess.open(dossier_scan)
	if dir == null:
		return
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		var chemin: String = dossier_scan.path_join(nom)
		if dir.current_is_dir():
			if not nom.begins_with("."):
				_scan_rec(chemin, profondeur + 1, sortie_dir, inclure_privees, res)
		elif nom.ends_with(".gd") and not nom.ends_with("_test.gd"):
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f == null:
				nom = dir.get_next()
				continue
			var source: String = f.get_as_text()
			f.close()
			var base: String = nom.trim_suffix(".gd")
			var cible: String = sortie_dir + base + "_gen_test.gd"
			if FileAccess.file_exists(cible):
				res["sautes"] = int(res["sautes"]) + 1
			else:
				var nom_classe: String = extraire_class_name(source)
				if nom_classe == "":
					nom_classe = base
				var r: Dictionary = gen_fichier(cible, source, nom_classe, inclure_privees)
				if bool(r.get("ok", false)):
					res["generes"] = int(res["generes"]) + 1
				else:
					res["erreurs"].append(chemin + " : " + String(r.get("error", "")))
		nom = dir.get_next()
	dir.list_dir_end()
'@

$TestGenTest = @'
extends RefCounted

const DIR_ESSAI: String = "user://tmp_testgenkit_test/"
const DIR_SRC: String = "user://tmp_testgenkit_test/src/"
const DIR_SORTIE: String = "user://tmp_testgenkit_test/out/"

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR_ESSAI):
		var dir: DirAccess = DirAccess.open(DIR_ESSAI)
		_effacer_rec(dir, DIR_ESSAI)
		DirAccess.remove_absolute(DIR_ESSAI)

func _effacer_rec(dir: DirAccess, chemin: String) -> void:
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		var plein: String = chemin + nom
		if dir.current_is_dir():
			var sous: DirAccess = DirAccess.open(plein)
			if sous != null:
				_effacer_rec(sous, plein + "/")
			DirAccess.remove_absolute(plein)
		else:
			DirAccess.remove_absolute(plein)
		nom = dir.get_next()
	dir.list_dir_end()

func _source() -> String:
	var lignes: Array = []
	lignes.append("class_name MaClasse")
	lignes.append("extends RefCounted")
	lignes.append("")
	lignes.append("func alpha(a: int, b: int) -> int:")
	lignes.append("\treturn a + b")
	lignes.append("")
	lignes.append("static func fabrique() -> RefCounted:")
	lignes.append("\treturn null")
	lignes.append("")
	lignes.append("func _privee() -> void:")
	lignes.append("\tpass")
	lignes.append("")
	return "\n".join(PackedStringArray(lignes))

func test_extrait_publiques() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions(_source(), false)
	var noms: Array = f["noms"]
	if noms.size() != 2:
		return "deux fonctions publiques attendues, obtenues " + str(noms.size())
	var params: Dictionary = f["params"]
	if String(params["alpha"]) != "a: int, b: int":
		return "parametres attendus a: int, b: int"
	return ""

func test_statique_marque() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions(_source(), false)
	var statiques: Dictionary = f["statiques"]
	if not statiques.has("fabrique"):
		return "fabrique devrait etre marquee statique"
	if statiques.has("alpha"):
		return "alpha ne devrait pas etre statique"
	return ""

func test_privees_exclues() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions(_source(), false)
	if Array(f["noms"]).has("_privee"):
		return "privee devrait etre exclue par defaut"
	var f2: Dictionary = g.extraire_fonctions(_source(), true)
	if not Array(f2["noms"]).has("_privee"):
		return "privee devrait etre incluse sur demande"
	return ""

func test_squelette_compte() -> String:
	var g: TestGen = TestGen.new()
	var texte: String = g.gen_squelette("MaClasse", g.extraire_fonctions(_source(), false))
	if texte.count("func test_") != 2:
		return "deux tests attendus dans le squelette"
	return ""

func test_nom_classe_entete() -> String:
	var g: TestGen = TestGen.new()
	var texte: String = g.gen_squelette("MaClasse", g.extraire_fonctions(_source(), false))
	if not texte.contains("MaClasse"):
		return "nom de classe attendu dans l entete"
	if not texte.contains("extends RefCounted"):
		return "extends RefCounted attendu"
	return ""

func test_source_vide() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions("", false)
	if Array(f["noms"]).size() != 0:
		return "source vide devrait donner aucune fonction"
	var texte: String = g.gen_squelette("Vide", f)
	if texte.count("func test_") != 0:
		return "squelette vide attendu"
	return ""

func test_gen_fichier_roundtrip() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(DIR_SORTIE)
	var g: TestGen = TestGen.new()
	var cible: String = DIR_SORTIE + "maclasse_test.gd"
	var r: Dictionary = g.gen_fichier(cible, _source(), "MaClasse", false)
	if not bool(r.get("ok", false)):
		return "gen_fichier devrait reussir : " + String(r.get("error", ""))
	if int(r["tests"]) != 2:
		return "deux tests attendus"
	var f: FileAccess = FileAccess.open(cible, FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if not lu.contains("func test_alpha"):
		return "test_alpha attendu dans le fichier"
	var r2: Dictionary = g.gen_fichier(cible, _source(), "MaClasse", false)
	if bool(r2.get("ok", true)):
		return "ecrasement devrait etre refuse"
	_wipe()
	return ""

func test_scan_dossier() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(DIR_SRC)
	DirAccess.make_dir_recursive_absolute(DIR_SORTIE)
	_ecrire_src("outil.gd", "class_name Outil\nextends RefCounted\nfunc lancer() -> void:\n\tpass\n")
	_ecrire_src("autre.gd", "extends RefCounted\nfunc rouler() -> void:\n\tpass\n")
	var g: TestGen = TestGen.new()
	var r: Dictionary = g.scan_dossier(DIR_SRC, DIR_SORTIE, false)
	if int(r["generes"]) != 2:
		return "deux squelettes attendus, obtenus " + str(int(r["generes"]))
	var f: FileAccess = FileAccess.open(DIR_SORTIE + "outil_gen_test.gd", FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if not lu.contains("Outil"):
		return "class_name attendu dans le squelette de outil"
	_wipe()
	return ""

func test_scan_skip_existant() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(DIR_SRC)
	DirAccess.make_dir_recursive_absolute(DIR_SORTIE)
	_ecrire_src("outil.gd", "class_name Outil\nextends RefCounted\nfunc lancer() -> void:\n\tpass\n")
	_ecrire_src("autre.gd", "extends RefCounted\nfunc rouler() -> void:\n\tpass\n")
	_ecrire_sortie("autre_gen_test.gd", "extends RefCounted\n")
	var g: TestGen = TestGen.new()
	var r: Dictionary = g.scan_dossier(DIR_SRC, DIR_SORTIE, false)
	if int(r["generes"]) != 1 or int(r["sautes"]) != 1:
		return "un genere et un saute attendus"
	_wipe()
	return ""

func test_class_name() -> String:
	var g: TestGen = TestGen.new()
	if g.extraire_class_name("class_name MaClasse\nextends Node\n") != "MaClasse":
		return "MaClasse attendu"
	if g.extraire_class_name("extends Node\n") != "":
		return "vide attendu sans class_name"
	return ""

func _ecrire_src(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(DIR_SRC + nom, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _ecrire_sortie(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(DIR_SORTIE + nom, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/test_gen.gd" $TestGen
Write-FileUtf8 "tests/test_gen_test.gd" $TestGenTest

# --- Verification standard v6.59 ---
$AllScripts = @($TestGen, $TestGenTest)
$problemes = 0
foreach ($s in $AllScripts) {
    $nonAscii = $false
    foreach ($c in $s.ToCharArray()) {
        if ([int]$c -gt 127) { $nonAscii = $true; break }
    }
    if ($nonAscii) { $problemes++; Write-Host "[TESTGENKIT] non ascii detecte" }
    if ($s -match ':=') { $problemes++; Write-Host "[TESTGENKIT] walrus detecte" }
    $ouvrantes = 0
    $fermantes = 0
    foreach ($c in $s.ToCharArray()) {
        if ($c -eq '{') { $ouvrantes++ }
        if ($c -eq '}') { $fermantes++ }
    }
    if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[TESTGENKIT] accolades desequilibrees ($ouvrantes / $fermantes)" }
}
if ($problemes -gt 0) {
    Write-Host "[TESTGENKIT] ECHEC verification : $problemes probleme(s)"
    exit 1
}
Write-Host "[TESTGENKIT] v6.59 verification OK (ascii, walrus, accolades) - 10 tests"
