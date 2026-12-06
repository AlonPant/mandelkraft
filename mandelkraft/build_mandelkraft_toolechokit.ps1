# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe toolechokit
# Module cible : addons/mandelkrafter/ai/tools/tool_echo.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_toolechokit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 432/500 toolechokit : ToolEcho (PROTOCOLE ET OUTILS V2)
# echo de test d un TOOL : appel simule avec arguments d exemple declares, verification de la reponse (format, cles attendues), sans effet reel, journal.
# TOOLs : toolecho_call, toolecho_export, toolecho_import, aide, reset, version (6 TOOL(s))
# (v1-2) toolecho_export / toolecho_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : dryrunkit, protocolsimkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "toolecho_call":
#       var te_path: String = "res://addons/mandelkrafter/ai/tools/tool_echo.gd"
#       if not ResourceLoader.exists(te_path):
#           return "ERROR: module toolechokit absent (executez build_mandelkraft_toolechokit.ps1)."
#       var te_inst: RefCounted = load(te_path).new()
#       var te_res: Dictionary = te_inst.call("run", args)
#       if not bool(te_res.get("ok", false)):
#           return "ERROR: " + String(te_res.get("error", ""))
#       return "OK: " + String(te_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ToolEcho = @'
# addons/mandelkrafter/ai/tools/tool_echo.gd - classe ToolEcho - Kit 432 toolechokit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# echo simule : arguments d exemple, cles attendues verifiees, reponse factice conforme, aucun effet reel.
class_name ToolEcho
extends RefCounted

const MARQUEUR: String = "toolechokit-v1-2"

const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/toolechokit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []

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

func _t_toolecho_call(args: Dictionary) -> Dictionary:
	## simule un appel de TOOL : verifie les cles attendues des arguments, renvoie une reponse factice conforme, sans effet reel.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var arguments: Dictionary = args.get("arguments", {}) as Dictionary
	var attendus: Array = args.get("attendus", []) as Array
	if tool == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool manquant"}
	if arguments == null:
		arguments = {}
	var manquants: Array = []
	for c: String in attendus:
		if not (arguments as Dictionary).has(c):
			manquants.append(c)
	var conforme: bool = manquants.is_empty()
	var reponse: Dictionary = {"ok": conforme, "resultat": ("echo de " + tool) if conforme else "", "error": ("arguments manquants : " + ", ".join(manquants)) if not conforme else ""}
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append({"tool": tool, "conforme": conforme, "horodatage": _horodatage()})
	_sauver()
	var texte: String = ("reponse conforme : " + str(reponse["resultat"])) if conforme else ("reponse non conforme : " + str(reponse["error"]))
	return {"ok": true, "resultat": texte, "error": "", "reponse": reponse, "sans_effet": true}

const ACTIONS: Array = ["toolecho_call", "toolecho_export", "toolecho_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolecho_call": "_t_toolecho_call", "toolecho_export": "_t_toolecho_export", "toolecho_import": "_t_toolecho_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "toolechokit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolEcho v1-2")
	lignes.append("echos journalises : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_toolecho_call({"tool": "patch", "arguments": {"fichier": "a"}, "attendus": ["fichier"]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("conforme"):
		echecs += 1
		notes.append("echo conforme attendu")
	var r2: Dictionary = _t_toolecho_call({"tool": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("tool vide accepte")
	var r3: Dictionary = _t_toolecho_call({"tool": "x", "arguments": {}, "attendus": ["a"]})
	if str(r3.get("resultat", "")).contains("conforme"):
		echecs += 1
		notes.append("cle manquante non detectee")
	var rex: Dictionary = _t_toolecho_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolEcho = ToolEcho.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolecho_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolecho_import(args: Dictionary) -> Dictionary:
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

$ToolEchoTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_echo_conforme(): echecs += 1
	if not test_cle_manquante(): echecs += 1
	if not test_sans_effet_reel(): echecs += 1
	if not test_tool_manquant(): echecs += 1
	if not test_attendus_vides(): echecs += 1
	if not test_journal_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLECHOKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLECHOKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolechokit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolEcho:
	return ToolEcho.new("user://t_toolechokit/etat.json", Callable())

func test_echo_conforme() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "patch", "arguments": {"fichier": "a"}, "attendus": ["fichier"]})
	var rep: Dictionary = r.get("reponse", {}) as Dictionary
	if not bool(rep.get("ok", false)) or str(rep.get("resultat", "")) != "echo de patch":
		return false
	return true

func test_cle_manquante() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "patch", "arguments": {}, "attendus": ["fichier"]})
	var rep: Dictionary = r.get("reponse", {}) as Dictionary
	if bool(rep.get("ok", true)) or not str(rep.get("error", "")).contains("fichier"):
		return false
	return true

func test_sans_effet_reel() -> bool:
	var k: ToolEcho = _k()
	var avant: int = k.journal.size()
	k.run({"action": "toolecho_call", "tool": "patch", "arguments": {}, "attendus": []})
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "patch", "arguments": {}, "attendus": []})
	if not bool(r.get("sans_effet", false)):
		return false
	if k.journal.size() != avant + 2:
		return false
	return true

func test_tool_manquant() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_attendus_vides() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "x", "arguments": {}, "attendus": []})
	if not str(r.get("resultat", "")).contains("conforme"):
		return false
	return true

func test_journal_plafond() -> bool:
	var k: ToolEcho = _k()
	for i: int in range(70):
		k.run({"action": "toolecho_call", "tool": "t" + str(i), "arguments": {}, "attendus": []})
	if k.journal.size() != ToolEcho.PLAFOND_JOURNAL:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolechokit/persist.json"
	var k1: ToolEcho = ToolEcho.new(chemin_etat, Callable())
	k1.run({"action": "toolecho_call", "tool": "p", "arguments": {}, "attendus": []})
	var k2: ToolEcho = ToolEcho.new(chemin_etat, Callable())
	if k2.journal.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolEcho = ToolEcho.new("user://t_toolechokit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolEcho = ToolEcho.new("user://t_toolechokit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolecho_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ToolEcho = ToolEcho.new("user://t_toolechokit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolecho_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolecho_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolEcho = ToolEcho.new("user://t_toolechokit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolecho_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolecho_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tool_echo.gd" $ToolEcho
Write-FileUtf8 "tests/toolechokit_test.gd" $ToolEchoTest

$AllScripts = @($ToolEcho, $ToolEchoTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TOOLECHOKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TOOLECHOKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TOOLECHOKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TOOLECHOKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TOOLECHOKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TOOLECHOKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TOOLECHOKIT] v1-2 termine : module + test + verification OK - 10 tests"
