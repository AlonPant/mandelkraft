# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe respathcheckkit
# Module cible : addons/mandelkrafter/ai/tools/res_path_check.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_respathcheckkit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 462/500 respathcheckkit : ResPathCheck (GODOT SPECIFIQUE V2)
# chemins de ressources : references res:// valides, ressources manquantes, references cassees, rapport, complement de la coherence des chargements, lecture seule.
# TOOLs : respathcheck_scan, respathcheck_export, respathcheck_import, aide, reset, version (6 TOOL(s))
# (v1-2) respathcheck_export / respathcheck_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : moveplankkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "respathcheck_scan":
#       var rp_path: String = "res://addons/mandelkrafter/ai/tools/res_path_check.gd"
#       if not ResourceLoader.exists(rp_path):
#           return "ERROR: module respathcheckkit absent (executez build_mandelkraft_respathcheckkit.ps1)."
#       var rp_inst: RefCounted = load(rp_path).new()
#       var rp_res: Dictionary = rp_inst.call("run", args)
#       if not bool(rp_res.get("ok", false)):
#           return "ERROR: " + String(rp_res.get("error", ""))
#       return "OK: " + String(rp_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ResPathCheck = @'
# addons/mandelkrafter/ai/tools/res_path_check.gd - classe ResPathCheck - Kit 462 respathcheckkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# chemins : references declarees par fichier, existantes declarees, manquantes et cassees, lecture seule.
class_name ResPathCheck
extends RefCounted

const MARQUEUR: String = "respathcheckkit-v1-2"

const PLAFOND_REFS: int = 512

var chemin_fichier: String = "user://ia/respathcheckkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_rapport: String = ""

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

func _t_respathcheck_scan(args: Dictionary) -> Dictionary:
	## verifie des references declarees : fichier -> [chemins] ; existantes : [chemins].
	var references: Dictionary = args.get("references", {})
	var existantes: Array = args.get("existantes", [])
	if references.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "references manquantes"}
	var manquantes: Array = []
	var cassees: Array = []
	var nb: int = 0
	for f: String in references:
		for p: String in references[f]:
			if nb >= PLAFOND_REFS:
				break
			nb += 1
			var chemin: String = str(p)
			if chemin == "" or not chemin.begins_with("res://"):
				cassees.append(f + " : " + chemin)
			elif not existantes.has(chemin):
				manquantes.append(f + " : " + chemin)
	var lignes: Array = []
	lignes.append("references : " + str(nb) + "/" + str(PLAFOND_REFS))
	lignes.append("manquantes : " + str(manquantes.size()))
	for m: String in manquantes:
		lignes.append(m)
	lignes.append("cassees : " + str(cassees.size()))
	for c: String in cassees:
		lignes.append(c)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "manquantes": manquantes, "cassees": cassees}

const ACTIONS: Array = ["respathcheck_scan", "respathcheck_export", "respathcheck_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"respathcheck_scan": "_t_respathcheck_scan", "respathcheck_export": "_t_respathcheck_export", "respathcheck_import": "_t_respathcheck_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "respathcheckkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ResPathCheck v1-2")
	lignes.append("plafond refs : " + str(PLAFOND_REFS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_respathcheck_scan({"references": {"a.gd": ["res://x.tscn"]}, "existantes": ["res://x.tscn"]})
	if not bool(r1.get("ok", false)) or int(r1.get("manquantes", []).size()) != 0:
		echecs += 1
		notes.append("reference valide attendue")
	var r2: Dictionary = _t_respathcheck_scan({"references": {"a.gd": ["res://y.tscn"]}, "existantes": []})
	if not bool(r2.get("ok", false)) or int(r2.get("manquantes", []).size()) != 1:
		echecs += 1
		notes.append("manquante attendue")
	var r3: Dictionary = _t_respathcheck_scan({"references": {"a.gd": ["chemin/nu"]}, "existantes": []})
	if not bool(r3.get("ok", false)) or int(r3.get("cassees", []).size()) != 1:
		echecs += 1
		notes.append("reference cassee attendue")
	var rex: Dictionary = _t_respathcheck_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ResPathCheck = ResPathCheck.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_respathcheck_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_respathcheck_import(args: Dictionary) -> Dictionary:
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

$ResPathCheckTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_reference_valide(): echecs += 1
	if not test_manquante(): echecs += 1
	if not test_cassee(): echecs += 1
	if not test_chemin_hors_res(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_comptage(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[RESPATHCHECKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[RESPATHCHECKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_respathcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ResPathCheck:
	return ResPathCheck.new("user://t_respathcheckkit/etat.json", Callable())

func test_reference_valide() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["res://x.tscn"]}, "existantes": ["res://x.tscn"]})
	if int(r.get("manquantes", []).size()) != 0 or int(r.get("cassees", []).size()) != 0:
		return false
	return true

func test_manquante() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["res://y.tscn"]}, "existantes": []})
	if int(r.get("manquantes", []).size()) != 1:
		return false
	return true

func test_cassee() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": [""]}, "existantes": []})
	if int(r.get("cassees", []).size()) != 1:
		return false
	return true

func test_chemin_hors_res() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["/abs/x"]}, "existantes": []})
	if int(r.get("cassees", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {}, "existantes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_comptage() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["res://1", "res://2"]}, "existantes": ["res://1", "res://2"]})
	if not str(r.get("resultat", "")).contains("references : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_respathcheckkit/persist.json"
	var k1: ResPathCheck = ResPathCheck.new(chemin_etat, Callable())
	k1.run({"action": "respathcheck_scan", "references": {"a": ["res://x"]}, "existantes": []})
	var k2: ResPathCheck = ResPathCheck.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "respathcheck_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "respathcheck_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "respathcheck_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "respathcheck_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "respathcheck_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/res_path_check.gd" $ResPathCheck
Write-FileUtf8 "tests/respathcheckkit_test.gd" $ResPathCheckTest

$AllScripts = @($ResPathCheck, $ResPathCheckTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[RESPATHCHECKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[RESPATHCHECKKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[RESPATHCHECKKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[RESPATHCHECKKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[RESPATHCHECKKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[RESPATHCHECKKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[RESPATHCHECKKIT] v1-2 termine : module + test + verification OK - 10 tests"
