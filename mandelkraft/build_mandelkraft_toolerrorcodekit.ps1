# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe toolerrorcodekit
# Module cible : addons/mandelkrafter/ai/tools/tool_error_code.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_toolerrorcodekit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 439/500 toolerrorcodekit : ToolErrorCode (PROTOCOLE ET OUTILS V2)
# codes d erreur standardises : catalogue declare par TOOL (code, message fr/en, remede), verification de l usage, rapport, complement d errdictkit (erreurs Godot) par les erreurs des TOOLs.
# TOOLs : toolerrorcode_add, toolerrorcode_lookup, toolerrorcode_export, toolerrorcode_import, aide, reset, version (7 TOOL(s))
# (v1-2) toolerrorcode_export / toolerrorcode_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : errdictkit, quickfixkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "toolerrorcode_lookup":
#       var te_path: String = "res://addons/mandelkrafter/ai/tools/tool_error_code.gd"
#       if not ResourceLoader.exists(te_path):
#           return "ERROR: module toolerrorcodekit absent (executez build_mandelkraft_toolerrorcodekit.ps1)."
#       var te_inst: RefCounted = load(te_path).new()
#       var te_res: Dictionary = te_inst.call("run", args)
#       if not bool(te_res.get("ok", false)):
#           return "ERROR: " + String(te_res.get("error", ""))
#       return "OK: " + String(te_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ToolErrorCode = @'
# addons/mandelkrafter/ai/tools/tool_error_code.gd - classe ToolErrorCode - Kit 439 toolerrorcodekit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# catalogue de codes : code, message fr/en, remede, par TOOL.
class_name ToolErrorCode
extends RefCounted

const MARQUEUR: String = "toolerrorcodekit-v1-2"

const PLAFOND_CODES: int = 256

var chemin_fichier: String = "user://ia/toolerrorcodekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var codes: Dictionary = {}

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

func _t_toolerrorcode_add(args: Dictionary) -> Dictionary:
	## declare un code d erreur : cle = TOOL + code, avec message fr/en et remede.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var code: String = str(args.get("code", "")).strip_edges()
	var message_fr: String = str(args.get("message_fr", "")).strip_edges()
	var message_en: String = str(args.get("message_en", "")).strip_edges()
	var remede: String = str(args.get("remede", "")).strip_edges()
	if tool == "" or code == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool et code requis"}
	if codes.size() >= PLAFOND_CODES and not codes.has(tool + ":" + code):
		return {"ok": false, "resultat": "", "error": "plafond codes atteint"}
	codes[tool + ":" + code] = {"message_fr": message_fr, "message_en": message_en, "remede": remede}
	_sauver()
	return {"ok": true, "resultat": "code " + code + " declare pour " + tool, "error": ""}

func _t_toolerrorcode_lookup(args: Dictionary) -> Dictionary:
	## cherche un code declare pour un TOOL.
	var tool: String = str(args.get("tool", "")).strip_edges()
	var code: String = str(args.get("code", "")).strip_edges()
	if tool == "" or code == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tool et code requis"}
	var cle: String = tool + ":" + code
	if not codes.has(cle):
		return {"ok": false, "resultat": "", "error": "code inconnu : " + cle}
	var e: Dictionary = codes[cle]
	var lignes: Array = []
	lignes.append(cle)
	lignes.append("fr : " + str(e.get("message_fr", "")))
	lignes.append("en : " + str(e.get("message_en", "")))
	lignes.append("remede : " + str(e.get("remede", "")))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["toolerrorcode_add", "toolerrorcode_lookup", "toolerrorcode_export", "toolerrorcode_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"toolerrorcode_add": "_t_toolerrorcode_add", "toolerrorcode_lookup": "_t_toolerrorcode_lookup", "toolerrorcode_export": "_t_toolerrorcode_export", "toolerrorcode_import": "_t_toolerrorcode_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "toolerrorcodekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	codes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolErrorCode v1-2")
	lignes.append("codes : " + str(codes.size()) + "/" + str(PLAFOND_CODES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_toolerrorcode_add({"tool": "patch", "code": "E1", "message_fr": "fichier absent", "message_en": "file missing", "remede": "verifier le chemin"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("add en echec")
	var r2: Dictionary = _t_toolerrorcode_lookup({"tool": "patch", "code": "E1"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("file missing"):
		echecs += 1
		notes.append("lookup attendu")
	var r3: Dictionary = _t_toolerrorcode_lookup({"tool": "patch", "code": "E9"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("code inconnu accepte")
	var rex: Dictionary = _t_toolerrorcode_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolErrorCode = ToolErrorCode.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "codes": codes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("codes") and typeof(d["codes"]) == TYPE_DICTIONARY:
		codes = d["codes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_toolerrorcode_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_toolerrorcode_import(args: Dictionary) -> Dictionary:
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

$ToolErrorCodeTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_et_lookup(): echecs += 1
	if not test_messages(): echecs += 1
	if not test_code_inconnu(): echecs += 1
	if not test_champ_manquant(): echecs += 1
	if not test_champs_optionnels_vides(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLERRORCODEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLERRORCODEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolerrorcodekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolErrorCode:
	return ToolErrorCode.new("user://t_toolerrorcodekit/etat.json", Callable())

func test_add_et_lookup() -> bool:
	var k: ToolErrorCode = _k()
	k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E1", "message_fr": "fr", "message_en": "en", "remede": "r"})
	var r: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E1"})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_messages() -> bool:
	var k: ToolErrorCode = _k()
	k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E1", "message_fr": "probleme", "message_en": "issue", "remede": "corriger"})
	var r: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E1"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("probleme") or not texte.contains("issue") or not texte.contains("corriger"):
		return false
	return true

func test_code_inconnu() -> bool:
	var k: ToolErrorCode = _k()
	var r: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E99"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_champ_manquant() -> bool:
	var k: ToolErrorCode = _k()
	var r: Dictionary = k.run({"action": "toolerrorcode_add", "tool": "", "code": "E1"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_champs_optionnels_vides() -> bool:
	var k: ToolErrorCode = _k()
	var r: Dictionary = k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E2"})
	if not bool(r.get("ok", false)):
		return false
	var l: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E2"})
	if not str(l.get("resultat", "")).contains("fr : "):
		return false
	return true

func test_rapport() -> bool:
	var k: ToolErrorCode = _k()
	k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E1"})
	if not k.rapport().contains("codes : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolerrorcodekit/persist.json"
	var k1: ToolErrorCode = ToolErrorCode.new(chemin_etat, Callable())
	k1.run({"action": "toolerrorcode_add", "tool": "t", "code": "E5", "message_fr": "m"})
	var k2: ToolErrorCode = ToolErrorCode.new(chemin_etat, Callable())
	if not k2.codes.has("t:E5"):
		return false
	return true

func test_self_test() -> bool:
	var k: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolerrorcode_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolerrorcode_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolerrorcode_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolerrorcode_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolerrorcode_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tool_error_code.gd" $ToolErrorCode
Write-FileUtf8 "tests/toolerrorcodekit_test.gd" $ToolErrorCodeTest

$AllScripts = @($ToolErrorCode, $ToolErrorCodeTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TOOLERRORCODEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TOOLERRORCODEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TOOLERRORCODEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TOOLERRORCODEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TOOLERRORCODEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TOOLERRORCODEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TOOLERRORCODEKIT] v1-2 termine : module + test + verification OK - 10 tests"
