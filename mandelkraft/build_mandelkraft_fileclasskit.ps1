# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe fileclasskit
# Module cible : addons/mandelkrafter/ai/tools/file_class.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_fileclasskit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 452/500 fileclasskit : FileClass (FICHIERS ET ARBORESCENCE V3)
# classification des fichiers : type, role declare, module proprietaire, regles de classification, rapport par categorie, plafonds.
# TOOLs : fileclass_scan, fileclass_report, fileclass_export, fileclass_import, aide, reset, version (7 TOOL(s))
# (v1-2) fileclass_export / fileclass_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : datadictkit, bigdirkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "fileclass_report":
#       var fc_path: String = "res://addons/mandelkrafter/ai/tools/file_class.gd"
#       if not ResourceLoader.exists(fc_path):
#           return "ERROR: module fileclasskit absent (executez build_mandelkraft_fileclasskit.ps1)."
#       var fc_inst: RefCounted = load(fc_path).new()
#       var fc_res: Dictionary = fc_inst.call("run", args)
#       if not bool(fc_res.get("ok", false)):
#           return "ERROR: " + String(fc_res.get("error", ""))
#       return "OK: " + String(fc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FileClass = @'
# addons/mandelkrafter/ai/tools/file_class.gd - classe FileClass - Kit 452 fileclasskit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# classification : regles extension -> categorie, scan declare, rapport par categorie.
class_name FileClass
extends RefCounted

const MARQUEUR: String = "fileclasskit-v1-2"

const PLAFOND_FICHIERS: int = 512

var chemin_fichier: String = "user://ia/fileclasskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var classes: Dictionary = {}

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_fileclass_scan(args: Dictionary) -> Dictionary:
	## classifie une liste de chemins declares selon les regles d extension.
	var chemins: Array = args.get("chemins", [])
	if chemins.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemins manquants"}
	var compteur: int = 0
	for c in chemins:
		if compteur >= PLAFOND_FICHIERS:
			break
		var chemin: String = str(c)
		var categorie: String = _classer(chemin)
		classes[chemin] = categorie
		compteur += 1
	_sauver()
	return {"ok": true, "resultat": str(compteur) + " fichier(s) classifie(s)", "error": ""}

func _classer(chemin: String) -> String:
	var base: String = chemin.get_file()
	var point: int = base.rfind(".")
	var ext: String = base.substr(point + 1).to_lower() if point >= 0 else ""
	if ext == "gd":
		return "code"
	if ext == "tscn" or ext == "tres":
		return "scene"
	if ext == "png" or ext == "jpg" or ext == "svg":
		return "asset"
	if ext == "md" or ext == "txt":
		return "doc"
	if ext == "json" or ext == "cfg" or ext == "ini":
		return "config"
	return "autre"

func _t_fileclass_report(args: Dictionary) -> Dictionary:
	## rapport par categorie (compteurs tries).
	if classes.is_empty():
		return {"ok": true, "resultat": "aucun fichier classifie", "error": ""}
	var compte: Dictionary = {}
	for c: String in classes:
		var cat: String = str(classes[c])
		compte[cat] = int(compte.get(cat, 0)) + 1
	var cles: Array = compte.keys()
	cles.sort()
	var lignes: Array = []
	for c: String in cles:
		lignes.append(c + " : " + str(compte[c]))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["fileclass_scan", "fileclass_report", "fileclass_export", "fileclass_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"fileclass_scan": "_t_fileclass_scan", "fileclass_report": "_t_fileclass_report", "fileclass_export": "_t_fileclass_export", "fileclass_import": "_t_fileclass_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "fileclasskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	classes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FileClass v1-2")
	lignes.append("fichiers : " + str(classes.size()) + "/" + str(PLAFOND_FICHIERS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_fileclass_scan({"chemins": ["a.gd", "b.tscn", "c.md"]})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("scan en echec")
	var r2: Dictionary = _t_fileclass_scan({"chemins": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("scan vide accepte")
	var r3: Dictionary = _t_fileclass_report({})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("code : 1"):
		echecs += 1
		notes.append("rapport attendu")
	var rex: Dictionary = _t_fileclass_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FileClass = FileClass.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "classes": classes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("classes") and typeof(d["classes"]) == TYPE_DICTIONARY:
		classes = d["classes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_fileclass_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_fileclass_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK

'@

$FileClassTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_code(): echecs += 1
	if not test_scene(): echecs += 1
	if not test_asset(): echecs += 1
	if not test_doc_et_config(): echecs += 1
	if not test_autre(): echecs += 1
	if not test_scan_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FILECLASSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FILECLASSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_fileclasskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FileClass:
	return FileClass.new("user://t_fileclasskit/etat.json", Callable())

func test_code() -> bool:
	var k: FileClass = _k()
	if k._classer("scripts/joueur.gd") != "code":
		return false
	return true

func test_scene() -> bool:
	var k: FileClass = _k()
	if k._classer("scenes/joueur.tscn") != "scene":
		return false
	return true

func test_asset() -> bool:
	var k: FileClass = _k()
	if k._classer("art/logo.png") != "asset":
		return false
	return true

func test_doc_et_config() -> bool:
	var k: FileClass = _k()
	if k._classer("lisezmoi.md") != "doc" or k._classer("prefs.json") != "config":
		return false
	return true

func test_autre() -> bool:
	var k: FileClass = _k()
	if k._classer("donnees.bin") != "autre":
		return false
	return true

func test_scan_plafond() -> bool:
	var k: FileClass = _k()
	var chemins: Array = []
	for i: int in range(600):
		chemins.append("f" + str(i) + ".gd")
	k.run({"action": "fileclass_scan", "chemins": chemins})
	if k.classes.size() != FileClass.PLAFOND_FICHIERS:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_fileclasskit/persist.json"
	var k1: FileClass = FileClass.new(chemin_etat, Callable())
	k1.run({"action": "fileclass_scan", "chemins": ["a.gd"]})
	var k2: FileClass = FileClass.new(chemin_etat, Callable())
	if not k2.classes.has("a.gd"):
		return false
	return true

func test_self_test() -> bool:
	var k: FileClass = FileClass.new("user://t_fileclasskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FileClass = FileClass.new("user://t_fileclasskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "fileclass_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FileClass = FileClass.new("user://t_fileclasskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "fileclass_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "fileclass_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FileClass = FileClass.new("user://t_fileclasskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "fileclass_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "fileclass_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/file_class.gd" $FileClass
Write-FileUtf8 "tests/fileclasskit_test.gd" $FileClassTest

$AllScripts = @($FileClass, $FileClassTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FILECLASSKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FILECLASSKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[FILECLASSKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[FILECLASSKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[FILECLASSKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[FILECLASSKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FILECLASSKIT] v1-2 termine : module + test + verification OK - 10 tests"
