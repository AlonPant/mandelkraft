# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe tooldiffkit
# Module cible : addons/mandelkrafter/ai/tools/tool_diff.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_tooldiffkit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 431/500 tooldiffkit : ToolDiff (PROTOCOLE ET OUTILS V2)
# diff du protocole : TOOLs ajoutes, retires et inchanges entre deux versions declarees, detection d incoherence (TOOL sans dispatch), historique.
# TOOLs : tooldiff_compare, tooldiff_export, tooldiff_import, aide, reset, version (6 TOOL(s))
# (v1-2) tooldiff_export / tooldiff_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : protocoverkit, versionlockkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "tooldiff_compare":
#       var td_path: String = "res://addons/mandelkrafter/ai/tools/tool_diff.gd"
#       if not ResourceLoader.exists(td_path):
#           return "ERROR: module tooldiffkit absent (executez build_mandelkraft_tooldiffkit.ps1)."
#       var td_inst: RefCounted = load(td_path).new()
#       var td_res: Dictionary = td_inst.call("run", args)
#       if not bool(td_res.get("ok", false)):
#           return "ERROR: " + String(td_res.get("error", ""))
#       return "OK: " + String(td_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ToolDiff = @'
# addons/mandelkrafter/ai/tools/tool_diff.gd - classe ToolDiff - Kit 431 tooldiffkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# diff de protocole : ajouts, retraits, inchanges, incoherences de dispatch.
class_name ToolDiff
extends RefCounted

const MARQUEUR: String = "tooldiffkit-v1-2"

const PLAFOND_HISTORIQUE: int = 64

var chemin_fichier: String = "user://ia/tooldiffkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var historique: Array = []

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

func _t_tooldiff_compare(args: Dictionary) -> Dictionary:
	## compare deux versions declarees du protocole (listes de TOOLs) + liste optionnelle des TOOLs disposes au dispatch.
	var avant: Array = args.get("avant", []) as Array
	var apres: Array = args.get("apres", []) as Array
	var dispatch: Array = args.get("dispatch", []) as Array
	if avant == null or apres == null:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "avant et apres requis"}
	if (avant as Array).is_empty() and (apres as Array).is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "les deux versions sont vides"}
	var ajoutes: Array = []
	var retires: Array = []
	var inchanges: Array = []
	for t: String in apres:
		if not avant.has(t):
			ajoutes.append(t)
		else:
			inchanges.append(t)
	for t: String in avant:
		if not apres.has(t):
			retires.append(t)
	var incoherences: Array = []
	for t: String in apres:
		if not dispatch.is_empty() and not dispatch.has(t):
			incoherences.append(t)
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"ajoutes": ajoutes.size(), "retires": retires.size(), "horodatage": _horodatage()})
	_sauver()
	var lignes: Array = []
	lignes.append("ajoutes : " + (", ".join(ajoutes) if not ajoutes.is_empty() else "aucun"))
	lignes.append("retires : " + (", ".join(retires) if not retires.is_empty() else "aucun"))
	lignes.append("inchanges : " + str(inchanges.size()))
	if not incoherences.is_empty():
		lignes.append("INCOHERENCE : TOOL(s) sans dispatch : " + ", ".join(incoherences))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "ajoutes": ajoutes, "retires": retires, "incoherences": incoherences}

const ACTIONS: Array = ["tooldiff_compare", "tooldiff_export", "tooldiff_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"tooldiff_compare": "_t_tooldiff_compare", "tooldiff_export": "_t_tooldiff_export", "tooldiff_import": "_t_tooldiff_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "tooldiffkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	historique.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ToolDiff v1-2")
	lignes.append("comparaisons journalisees : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_tooldiff_compare({"avant": ["a", "b"], "apres": ["b", "c"], "dispatch": ["b", "c"]})
	if not bool(r1.get("ok", false)) or (r1.get("ajoutes", []) as Array) != ["c"]:
		echecs += 1
		notes.append("ajout c attendu")
	var r2: Dictionary = _t_tooldiff_compare({"avant": [], "apres": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("versions vides acceptees")
	var r3: Dictionary = _t_tooldiff_compare({"avant": ["a"], "apres": ["a"], "dispatch": []})
	if not str(r3.get("resultat", "")).contains("inchanges : 1"):
		echecs += 1
		notes.append("inchange attendu")
	var rex: Dictionary = _t_tooldiff_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ToolDiff = ToolDiff.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "historique": historique, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_tooldiff_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_tooldiff_import(args: Dictionary) -> Dictionary:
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

$ToolDiffTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_ajoutes(): echecs += 1
	if not test_retires(): echecs += 1
	if not test_inchange(): echecs += 1
	if not test_incoherence_dispatch(): echecs += 1
	if not test_versions_vides(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLDIFFKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLDIFFKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_tooldiffkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolDiff:
	return ToolDiff.new("user://t_tooldiffkit/etat.json", Callable())

func test_ajoutes() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": ["a"], "apres": ["a", "b"]})
	if (r.get("ajoutes", []) as Array) != ["b"]:
		return false
	return true

func test_retires() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": ["a", "b"], "apres": ["a"]})
	if (r.get("retires", []) as Array) != ["b"]:
		return false
	return true

func test_inchange() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": ["a", "b"], "apres": ["a", "b"]})
	if not str(r.get("resultat", "")).contains("inchanges : 2"):
		return false
	return true

func test_incoherence_dispatch() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": [], "apres": ["a", "b"], "dispatch": ["a"]})
	if not str(r.get("resultat", "")).contains("INCOHERENCE") or not str(r.get("resultat", "")).contains("b"):
		return false
	return true

func test_versions_vides() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": [], "apres": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_journal() -> bool:
	var k: ToolDiff = _k()
	k.run({"action": "tooldiff_compare", "avant": ["a"], "apres": ["a"]})
	if k.historique.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_tooldiffkit/persist.json"
	var k1: ToolDiff = ToolDiff.new(chemin_etat, Callable())
	k1.run({"action": "tooldiff_compare", "avant": ["a"], "apres": ["a"]})
	var k2: ToolDiff = ToolDiff.new(chemin_etat, Callable())
	if k2.historique.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolDiff = ToolDiff.new("user://t_tooldiffkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolDiff = ToolDiff.new("user://t_tooldiffkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "tooldiff_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ToolDiff = ToolDiff.new("user://t_tooldiffkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "tooldiff_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "tooldiff_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolDiff = ToolDiff.new("user://t_tooldiffkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "tooldiff_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "tooldiff_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tool_diff.gd" $ToolDiff
Write-FileUtf8 "tests/tooldiffkit_test.gd" $ToolDiffTest

$AllScripts = @($ToolDiff, $ToolDiffTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TOOLDIFFKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TOOLDIFFKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TOOLDIFFKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TOOLDIFFKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TOOLDIFFKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TOOLDIFFKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TOOLDIFFKIT] v1-2 termine : module + test + verification OK - 10 tests"
