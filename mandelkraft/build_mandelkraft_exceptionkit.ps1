# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe exceptionkit
# Module cible : addons/mandelkrafter/ai/core/exception.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_exceptionkit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 415/500 exceptionkit : Exception (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# exceptions declarees : cas limites documentes, comportement attendu, tests associes, couverture.
# TOOLs : exception_declare, exception_check, exception_tester, exception_report, exception_export, exception_import, aide, reset, version (9 TOOL(s))
# (v1-2) exception_export / exception_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : contractkit, regresscasekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "exception_check":
#       var ex_path: String = "res://addons/mandelkrafter/ai/core/exception.gd"
#       if not ResourceLoader.exists(ex_path):
#           return "ERROR: module exceptionkit absent (executez build_mandelkraft_exceptionkit.ps1)."
#       var ex_inst: RefCounted = load(ex_path).new()
#       var ex_res: Dictionary = ex_inst.call("run", args)
#       if not bool(ex_res.get("ok", false)):
#           return "ERROR: " + String(ex_res.get("error", ""))
#       return "OK: " + String(ex_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Exception = @'
# addons/mandelkrafter/ai/core/exception.gd - classe Exception - Kit 415 exceptionkit - lot 42 - AUTONOMIE V5 - v1-2
# exceptions declarees : cas limites + comportement attendu + etat de test + couverture.
class_name Exception
extends RefCounted

const MARQUEUR: String = "exceptionkit-v1-2"

const PLAFOND_EXCEPTIONS: int = 128

var chemin_fichier: String = "user://ia/exceptionkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var exceptions: Dictionary = {}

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

func _t_exception_declare(args: Dictionary) -> Dictionary:
	## declare une exception : id + module + cas + comportement attendu.
	var eid: String = str(args.get("id", "")).strip_edges()
	var module: String = str(args.get("module", "")).strip_edges()
	var cas: String = str(args.get("cas", "")).strip_edges()
	var attendu: String = str(args.get("attendu", "")).strip_edges()
	if eid == "" or module == "" or cas == "" or attendu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id, module, cas et attendu requis"}
	if exceptions.size() >= PLAFOND_EXCEPTIONS and not exceptions.has(eid):
		return {"ok": false, "resultat": "", "error": "plafond exceptions atteint"}
	exceptions[eid] = {"module": module, "cas": cas, "attendu": attendu, "testee": false, "resultat_test": ""}
	_sauver()
	return {"ok": true, "resultat": "exception declaree : " + eid, "error": ""}

func _t_exception_check(args: Dictionary) -> Dictionary:
	## verifie une entree contre les exceptions d un module : renvoie l exception si le cas correspond.
	var module: String = str(args.get("module", "")).strip_edges()
	var entree: String = str(args.get("entree", "")).strip_edges()
	if module == "" or entree == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "module et entree requis"}
	var cles: Array = exceptions.keys()
	cles.sort()
	for c: String in cles:
		var e: Dictionary = exceptions[c] as Dictionary
		if str(e.get("module", "")) == module and entree.contains(str(e.get("cas", ""))):
			return {"ok": true, "resultat": "exception " + c + " : " + str(e.get("attendu", "")), "error": "", "id": c}
	return {"ok": true, "resultat": "aucune exception applicable", "error": ""}

func _t_exception_tester(args: Dictionary) -> Dictionary:
	## marque une exception comme testee avec son resultat.
	var eid: String = str(args.get("id", "")).strip_edges()
	var resultat: String = str(args.get("resultat", "")).strip_edges()
	if eid == "" or not exceptions.has(eid):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id inconnu : " + eid}
	var e: Dictionary = exceptions[eid] as Dictionary
	e["testee"] = true
	e["resultat_test"] = resultat
	exceptions[eid] = e
	_sauver()
	return {"ok": true, "resultat": "exception " + eid + " testee : " + resultat, "error": ""}

func _t_exception_report(args: Dictionary) -> Dictionary:
	## couverture : exceptions testees vs total, liste des non testees.
	var total: int = exceptions.size()
	var testees: int = 0
	var non_testees: Array = []
	var cles: Array = exceptions.keys()
	cles.sort()
	for c: String in cles:
		var e: Dictionary = exceptions[c] as Dictionary
		if bool(e.get("testee", false)):
			testees += 1
		else:
			non_testees.append(c)
	var texte: String = "couverture : " + str(testees) + "/" + str(total) + " testee(s)"
	if not non_testees.is_empty():
		texte += " - non testees : " + ", ".join(non_testees)
	return {"ok": true, "resultat": texte, "error": ""}

const ACTIONS: Array = ["exception_declare", "exception_check", "exception_tester", "exception_report", "exception_export", "exception_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"exception_declare": "_t_exception_declare", "exception_check": "_t_exception_check", "exception_tester": "_t_exception_tester", "exception_report": "_t_exception_report", "exception_export": "_t_exception_export", "exception_import": "_t_exception_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "exceptionkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	exceptions.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Exception v1-2")
	lignes.append("exceptions : " + str(exceptions.size()) + "/" + str(PLAFOND_EXCEPTIONS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_exception_declare({"id": "x1", "module": "m", "cas": "vide", "attendu": "refus"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declare en echec")
	var r2: Dictionary = _t_exception_declare({"id": "", "module": "m", "cas": "a", "attendu": "b"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("id vide accepte")
	var r3: Dictionary = _t_exception_report({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("report en echec")
	var rex: Dictionary = _t_exception_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Exception = Exception.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "exceptions": exceptions, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("exceptions") and typeof(d["exceptions"]) == TYPE_DICTIONARY:
		exceptions = d["exceptions"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_exception_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_exception_import(args: Dictionary) -> Dictionary:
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

$ExceptionTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declare_et_check(): echecs += 1
	if not test_check_sans_exception(): echecs += 1
	if not test_tester_et_couverture(): echecs += 1
	if not test_tester_id_inconnu(): echecs += 1
	if not test_declare_incomplet(): echecs += 1
	if not test_module_separe(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[EXCEPTIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[EXCEPTIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_exceptionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Exception:
	return Exception.new("user://t_exceptionkit/etat.json", Callable())

func test_declare_et_check() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "fichier absent", "attendu": "erreur controllee"})
	var r: Dictionary = k.run({"action": "exception_check", "module": "io", "entree": "lecture fichier absent ici"})
	if str(r.get("id", "")) != "e1":
		return false
	return true

func test_check_sans_exception() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "fichier absent", "attendu": "erreur"})
	var r: Dictionary = k.run({"action": "exception_check", "module": "io", "entree": "cas normal"})
	if not str(r.get("resultat", "")).contains("aucune exception"):
		return false
	return true

func test_tester_et_couverture() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "a", "attendu": "b"})
	k.run({"action": "exception_declare", "id": "e2", "module": "io", "cas": "c", "attendu": "d"})
	k.run({"action": "exception_tester", "id": "e1", "resultat": "ok"})
	var r: Dictionary = k.run({"action": "exception_report"})
	if not str(r.get("resultat", "")).contains("1/2"):
		return false
	if not str(r.get("resultat", "")).contains("e2"):
		return false
	return true

func test_tester_id_inconnu() -> bool:
	var k: Exception = _k()
	var r: Dictionary = k.run({"action": "exception_tester", "id": "zz", "resultat": "ok"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_declare_incomplet() -> bool:
	var k: Exception = _k()
	var r: Dictionary = k.run({"action": "exception_declare", "id": "e1", "module": "", "cas": "a", "attendu": "b"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_module_separe() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "a", "attendu": "b"})
	var r: Dictionary = k.run({"action": "exception_check", "module": "net", "entree": "a"})
	if not str(r.get("resultat", "")).contains("aucune exception"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_exceptionkit/persist.json"
	var k1: Exception = Exception.new(chemin_etat, Callable())
	k1.run({"action": "exception_declare", "id": "e1", "module": "m", "cas": "c", "attendu": "a"})
	var k2: Exception = Exception.new(chemin_etat, Callable())
	if not k2.exceptions.has("e1"):
		return false
	return true

func test_self_test() -> bool:
	var k: Exception = Exception.new("user://t_exceptionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Exception = Exception.new("user://t_exceptionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "exception_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Exception = Exception.new("user://t_exceptionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "exception_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "exception_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Exception = Exception.new("user://t_exceptionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "exception_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "exception_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/exception.gd" $Exception
Write-FileUtf8 "tests/exceptionkit_test.gd" $ExceptionTest

$AllScripts = @($Exception, $ExceptionTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EXCEPTIONKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[EXCEPTIONKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[EXCEPTIONKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[EXCEPTIONKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[EXCEPTIONKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[EXCEPTIONKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EXCEPTIONKIT] v1-2 termine : module + test + verification OK - 10 tests"
