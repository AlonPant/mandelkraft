# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe toolresultkit
# Module cible : addons/mandelkrafter/ai/core/tool_result.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_toolresultkit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 438/500 toolresultkit : ToolResult (PROTOCOLE ET OUTILS V2)
# normes de resultat : format standard du Dictionary de retour declare par domaine, verification de conformite, rapport des non-conformites, plafonds.
# TOOLs : toolresult_check, toolresult_export, toolresult_import, aide, reset, version (6 TOOL(s))
# (v1-2) toolresult_export / toolresult_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : argvalidkit, structuredoutkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "toolresult_check":
#       var tr_path: String = "res://addons/mandelkrafter/ai/core/tool_result.gd"
#       if not ResourceLoader.exists(tr_path):
#           return "ERROR: module toolresultkit absent (executez build_mandelkraft_toolresultkit.ps1)."
#       var tr_inst: RefCounted = load(tr_path).new()
#       var tr_res: Dictionary = tr_inst.call("run", args)
#       if not bool(tr_res.get("ok", false)):
#           return "ERROR: " + String(tr_res.get("error", ""))
#       return "OK: " + String(tr_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ToolResult = @'
# addons/mandelkrafter/ai/core/tool_result.gd - classe ToolResult - Kit 438 toolresultkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# normes de resultat : champs requis par domaine, conformite, non-conformites comptees.
class_name ToolResult
extends RefCounted

const MARQUEUR: String = "toolresultkit-v1-2"

const PLAFOND_NORMES: int = 64
const CHAMPS_UNIVERSELS: Array = ["ok", "resultat", "error"]

var chemin_fichier: String = "user://ia/toolresultkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var normes: Dictionary = {}
var non_conformites: Array = []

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

func _t_toolresult_check(args: Dictionary) -> Dictionary:
	## verifie un resultat contre la norme du domaine (champs universels + champs requis du domaine).
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	var resultat: Dictionary = args.get("resultat", {})
	if domaine == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine manquant"}
	var requis: Array = normes.get(domaine, [])
	var manquants: Array = []
	for c: String in CHAMPS_UNIVERSELS:
		if not resultat.has(c):
			manquants.append(c)
	for c: String in requis:
		if not resultat.has(c):
			manquants.append(c)
	var conforme: bool = manquants.is_empty()
	if not conforme:
		if non_conformites.size() >= PLAFOND_NORMES:
			non_conformites.pop_front()
		non_conformites.append({"domaine": domaine, "manquants": manquants, "horodatage": _horodatage()})
		_sauver()
	var texte: String = "conforme" if conforme else "non conforme : manquants " + ", ".join(manquants)
	return {"ok": true, "resultat": texte, "error": "", "conforme": conforme, "manquants": manquants}

const ACTIONS: Array = ["toolresult_check", "toolresult_export", "toolresult_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolresult_check": "_t_toolresult_check", "toolresult_export": "_t_toolresult_export", "toolresult_import": "_t_toolresult_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "toolresultkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	non_conformites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolResult v1-2")
	lignes.append("normes declarees : " + str(normes.size()) + "/" + str(PLAFOND_NORMES))
	lignes.append("non-conformites : " + str(non_conformites.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_toolresult_check({"domaine": "fichiers", "resultat": {"ok": true, "resultat": "r", "error": ""}})
	if not bool(r1.get("ok", false)) or not bool(r1.get("conforme", false)):
		echecs += 1
		notes.append("resultat universel attendu conforme")
	var r2: Dictionary = _t_toolresult_check({"domaine": "fichiers", "resultat": {"ok": true}})
	if bool(r2.get("conforme", true)):
		echecs += 1
		notes.append("champs manquants non detectes")
	var r3: Dictionary = _t_toolresult_check({"domaine": "", "resultat": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("domaine vide accepte")
	var rex: Dictionary = _t_toolresult_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolResult = ToolResult.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "normes": normes, "non_conformites": non_conformites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("normes") and typeof(d["normes"]) == TYPE_DICTIONARY:
		normes = d["normes"]
	if d.has("non_conformites") and typeof(d["non_conformites"]) == TYPE_ARRAY:
		non_conformites = d["non_conformites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolresult_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolresult_import(args: Dictionary) -> Dictionary:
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

$ToolResultTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_conforme_universel(): echecs += 1
	if not test_champs_requis(): echecs += 1
	if not test_champ_requis_manquant(): echecs += 1
	if not test_non_conformite_enregistree(): echecs += 1
	if not test_domaine_manquant(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLRESULTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLRESULTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolresultkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolResult:
	return ToolResult.new("user://t_toolresultkit/etat.json", Callable())

func test_conforme_universel() -> bool:
	var k: ToolResult = _k()
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "d", "resultat": {"ok": true, "resultat": "x", "error": ""}})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_champs_requis() -> bool:
	var k: ToolResult = _k()
	k.normes["d"] = ["chemin"]
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "d", "resultat": {"ok": true, "resultat": "x", "error": "", "chemin": "/a"}})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_champ_requis_manquant() -> bool:
	var k: ToolResult = _k()
	k.normes["d"] = ["chemin"]
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "d", "resultat": {"ok": true, "resultat": "x", "error": ""}})
	if bool(r.get("conforme", true)) or not r.get("manquants", []).has("chemin"):
		return false
	return true

func test_non_conformite_enregistree() -> bool:
	var k: ToolResult = _k()
	k.run({"action": "toolresult_check", "domaine": "d", "resultat": {}})
	if k.non_conformites.size() != 1:
		return false
	return true

func test_domaine_manquant() -> bool:
	var k: ToolResult = _k()
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "", "resultat": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: ToolResult = _k()
	k.run({"action": "toolresult_check", "domaine": "d", "resultat": {}})
	if not k.rapport().contains("non-conformites : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolresultkit/persist.json"
	var k1: ToolResult = ToolResult.new(chemin_etat, Callable())
	k1.run({"action": "toolresult_check", "domaine": "d", "resultat": {}})
	var k2: ToolResult = ToolResult.new(chemin_etat, Callable())
	if k2.non_conformites.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolResult = ToolResult.new("user://t_toolresultkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolResult = ToolResult.new("user://t_toolresultkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolresult_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ToolResult = ToolResult.new("user://t_toolresultkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolresult_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolresult_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolResult = ToolResult.new("user://t_toolresultkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolresult_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolresult_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/tool_result.gd" $ToolResult
Write-FileUtf8 "tests/toolresultkit_test.gd" $ToolResultTest

$AllScripts = @($ToolResult, $ToolResultTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TOOLRESULTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TOOLRESULTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TOOLRESULTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TOOLRESULTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TOOLRESULTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TOOLRESULTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TOOLRESULTKIT] v1-2 termine : module + test + verification OK - 10 tests"
