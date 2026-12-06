# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe qualificationkit
# Module cible : addons/mandelkrafter/ai/tools/qualification.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_qualificationkit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 491/500 qualificationkit : Qualification (GOUVERNANCE FINALE ET EPILOGUE)
# dossier de qualification : par monolithe, preuves rassemblees (tests, verdicts, empreintes, validation Jules), dossier versionne, rapport de conformite, plafonds.
# TOOLs : qualification_build, qualification_show, qualification_export, qualification_import, aide, reset, version (7 TOOL(s))
# (v1-2) qualification_export / qualification_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : verifychainkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "qualification_build":
#       var ql_path: String = "res://addons/mandelkrafter/ai/tools/qualification.gd"
#       if not ResourceLoader.exists(ql_path):
#           return "ERROR: module qualificationkit absent (executez build_mandelkraft_qualificationkit.ps1)."
#       var ql_inst: RefCounted = load(ql_path).new()
#       var ql_res: Dictionary = ql_inst.call("run", args)
#       if not bool(ql_res.get("ok", false)):
#           return "ERROR: " + String(ql_res.get("error", ""))
#       return "OK: " + String(ql_res.get("resultat", ""))
#   "qualification_show":
#       var ql2_path: String = "res://addons/mandelkrafter/ai/tools/qualification.gd"
#       if not ResourceLoader.exists(ql2_path):
#           return "ERROR: module qualificationkit absent (executez build_mandelkraft_qualificationkit.ps1)."
#       var ql2_inst: RefCounted = load(ql2_path).new()
#       var ql2_res: Dictionary = ql2_inst.call("run", args)
#       if not bool(ql2_res.get("ok", false)):
#           return "ERROR: " + String(ql2_res.get("error", ""))
#       return "OK: " + String(ql2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Qualification = @'
# addons/mandelkrafter/ai/tools/qualification.gd - classe Qualification - Kit 491 qualificationkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# qualification : preuves par monolithe (tests, verdict, empreinte), dossier versionne, conformite.
class_name Qualification
extends RefCounted

const MARQUEUR: String = "qualificationkit-v1-2"

const PREUVES_REQUISES: int = 3
const PLAFOND_DOSSIERS: int = 64

var chemin_fichier: String = "user://ia/qualificationkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dossiers: Dictionary = {}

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

func _t_qualification_build(args: Dictionary) -> Dictionary:
	## rassemble les preuves d un monolithe : nom, tests (nb), verdict, empreinte, jules (bool).
	var nom: String = str(args.get("monolithe", ""))
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "monolithe manquant"}
	var dossier: Dictionary = {
		"tests": int(args.get("tests", 0)),
		"verdict": str(args.get("verdict", "")),
		"empreinte": str(args.get("empreinte", "")),
		"jules": bool(args.get("jules", false)),
		"date": _horodatage()
	}
	if dossiers.size() >= PLAFOND_DOSSIERS and not dossiers.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond de dossiers atteint"}
	dossiers[nom] = dossier
	_sauver()
	return {"ok": true, "resultat": "dossier " + nom + " enregistre", "error": ""}

func _t_qualification_show(args: Dictionary) -> Dictionary:
	## rapport de conformite d un dossier : preuves presentes ou manquantes.
	var nom: String = str(args.get("monolithe", ""))
	if not dossiers.has(nom):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "dossier inconnu"}
	var d: Dictionary = dossiers[nom]
	var manquantes: Array = []
	if int(d.get("tests", 0)) <= 0:
		manquantes.append("tests")
	if str(d.get("verdict", "")) == "":
		manquantes.append("verdict")
	if str(d.get("empreinte", "")) == "":
		manquantes.append("empreinte")
	if not bool(d.get("jules", false)):
		manquantes.append("jules")
	var lignes: Array = []
	lignes.append("dossier : " + nom)
	lignes.append("preuves manquantes : " + (", ".join(manquantes) if manquantes.size() > 0 else "aucune"))
	var conforme: bool = manquantes.is_empty()
	lignes.append("conformite : " + ("OK" if conforme else "INCOMPLETE"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "conforme": conforme}

const ACTIONS: Array = ["qualification_build", "qualification_show", "qualification_export", "qualification_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"qualification_build": "_t_qualification_build", "qualification_show": "_t_qualification_show", "qualification_export": "_t_qualification_export", "qualification_import": "_t_qualification_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "qualificationkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dossiers.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Qualification v1-2")
	lignes.append("dossiers : " + str(dossiers.size()) + "/" + str(PLAFOND_DOSSIERS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_qualification_build({"monolithe": "m1", "tests": 10, "verdict": "OK", "empreinte": "abc123", "jules": true})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("dossier attendu")
	var r2: Dictionary = _t_qualification_show({"monolithe": "m1"})
	if not bool(r2.get("ok", false)) or not bool(r2.get("conforme", false)):
		echecs += 1
		notes.append("conformite attendue")
	var r3: Dictionary = _t_qualification_show({"monolithe": "zz"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("dossier inconnu accepte")
	var rex: Dictionary = _t_qualification_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Qualification = Qualification.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dossiers": dossiers, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("dossiers") and typeof(d["dossiers"]) == TYPE_DICTIONARY:
		dossiers = d["dossiers"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_qualification_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_qualification_import(args: Dictionary) -> Dictionary:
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

$QualificationTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_dossier_complet(): echecs += 1
	if not test_dossier_incomplet(): echecs += 1
	if not test_dossier_inconnu(): echecs += 1
	if not test_monolithe_manquant(): echecs += 1
	if not test_liste_manquantes(): echecs += 1
	if not test_maj_dossier(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[QUALIFICATIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[QUALIFICATIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_qualificationkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Qualification:
	return Qualification.new("user://t_qualificationkit/etat.json", Callable())

func test_dossier_complet() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m", "tests": 10, "verdict": "OK", "empreinte": "e1", "jules": true})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_dossier_incomplet() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m", "tests": 0, "verdict": "", "empreinte": "", "jules": false})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if bool(r.get("conforme", true)):
		return false
	return true

func test_dossier_inconnu() -> bool:
	var k: Qualification = _k()
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_monolithe_manquant() -> bool:
	var k: Qualification = _k()
	var r: Dictionary = k.run({"action": "qualification_build", "monolithe": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_liste_manquantes() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m"})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if not str(r.get("resultat", "")).contains("tests") or not str(r.get("resultat", "")).contains("jules"):
		return false
	return true

func test_maj_dossier() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m"})
	k.run({"action": "qualification_build", "monolithe": "m", "tests": 10, "verdict": "OK", "empreinte": "e", "jules": true})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_qualificationkit/persist.json"
	var k1: Qualification = Qualification.new(chemin_etat, Callable())
	k1.run({"action": "qualification_build", "monolithe": "m", "tests": 10})
	var k2: Qualification = Qualification.new(chemin_etat, Callable())
	if not k2.dossiers.has("m"):
		return false
	return true

func test_self_test() -> bool:
	var k: Qualification = Qualification.new("user://t_qualificationkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Qualification = Qualification.new("user://t_qualificationkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "qualification_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Qualification = Qualification.new("user://t_qualificationkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "qualification_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "qualification_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Qualification = Qualification.new("user://t_qualificationkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "qualification_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "qualification_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/qualification.gd" $Qualification
Write-FileUtf8 "tests/qualificationkit_test.gd" $QualificationTest

$AllScripts = @($Qualification, $QualificationTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[QUALIFICATIONKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[QUALIFICATIONKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[QUALIFICATIONKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[QUALIFICATIONKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[QUALIFICATIONKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[QUALIFICATIONKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[QUALIFICATIONKIT] v1-2 termine : module + test + verification OK - 10 tests"
