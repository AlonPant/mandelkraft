# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe successpatternkit
# Module cible : addons/mandelkrafter/ai/core/success_pattern.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_successpatternkit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 425/500 successpatternkit : SuccessPattern (IA V5 - AMELIORATION CONTINUE LOCALE)
# patterns de succes : sequences et configurations qui reussissent, detection par seuil, replication proposee (jamais automatique), plafonds.
# TOOLs : successpattern_record, successpattern_scan, successpattern_list, successpattern_export, successpattern_import, aide, reset, version (8 TOOL(s))
# (v1-2) successpattern_export / successpattern_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : habitkit, agentjournalkit, modelrecipekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "successpattern_scan":
#       var sp_path: String = "res://addons/mandelkrafter/ai/core/success_pattern.gd"
#       if not ResourceLoader.exists(sp_path):
#           return "ERROR: module successpatternkit absent (executez build_mandelkraft_successpatternkit.ps1)."
#       var sp_inst: RefCounted = load(sp_path).new()
#       var sp_res: Dictionary = sp_inst.call("run", args)
#       if not bool(sp_res.get("ok", false)):
#           return "ERROR: " + String(sp_res.get("error", ""))
#       return "OK: " + String(sp_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SuccessPattern = @'
# addons/mandelkrafter/ai/core/success_pattern.gd - classe SuccessPattern - Kit 425 successpatternkit - lot 43 - IA V5 - v1-2
# sequences enregistrees, detection des repetitions a succes, replication proposee jamais automatique.
class_name SuccessPattern
extends RefCounted

const MARQUEUR: String = "successpatternkit-v1-2"

const PLAFOND_SEQUENCES: int = 256
const PLAFOND_PATTERNS: int = 64
const SEUIL_DEFAUT: int = 2

var chemin_fichier: String = "user://ia/successpatternkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var sequences: Array = []
var patterns: Dictionary = {}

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

func _t_successpattern_record(args: Dictionary) -> Dictionary:
	## enregistre une sequence de pas et son issue (succes ou echec).
	var steps: Array = args.get("steps", []) as Array
	var succes: bool = bool(args.get("succes", false))
	if steps == null or steps.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "steps manquants ou vides"}
	if sequences.size() >= PLAFOND_SEQUENCES:
		sequences.pop_front()
	sequences.append({"steps": steps, "succes": succes, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "sequence enregistree (" + str(steps.size()) + " pas, " + ("succes" if succes else "echec") + ")", "error": ""}

func _t_successpattern_scan(args: Dictionary) -> Dictionary:
	## detecte les sequences qui reussissent au moins seuil fois : proposition de replication, jamais automatique.
	var seuil: int = int(args.get("seuil", SEUIL_DEFAUT))
	if seuil < 1 or seuil > 10:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "seuil hors bornes (1 - 10)"}
	var comptes: Dictionary = {}
	for s: Dictionary in sequences:
		if not bool(s.get("succes", false)):
			continue
		var cle: String = "->".join(s.get("steps", []))
		comptes[cle] = int(comptes.get(cle, 0)) + 1
	patterns.clear()
	var cles: Array = comptes.keys()
	cles.sort()
	for c: String in cles:
		if int(comptes[c]) >= seuil:
			patterns[c] = {"occurrences": int(comptes[c])}
	if patterns.is_empty():
		return {"ok": true, "resultat": "aucun pattern au seuil " + str(seuil), "error": ""}
	var lignes: Array = []
	for c: String in cles:
		if patterns.has(c):
			lignes.append("proposition de replication (jamais automatique) : " + c + " (" + str(int(comptes[c])) + " succes)")
	_sauver()
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "patterns": patterns}

func _t_successpattern_list(args: Dictionary) -> Dictionary:
	## patterns detectes tries par occurrences decroissantes.
	if patterns.is_empty():
		return {"ok": true, "resultat": "aucun pattern detecte (lancez successpattern_scan)", "error": ""}
	var liste: Array = []
	var cles: Array = patterns.keys()
	cles.sort()
	for c: String in cles:
		var p: Dictionary = patterns[c] as Dictionary
		liste.append({"cle": c, "occurrences": int(p.get("occurrences", 0))})
	liste.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["occurrences"]) > int(b["occurrences"]))
	var lignes: Array = []
	for e: Dictionary in liste:
		lignes.append(str(e["cle"]) + " : " + str(int(e["occurrences"])) + " succes")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["successpattern_record", "successpattern_scan", "successpattern_list", "successpattern_export", "successpattern_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"successpattern_record": "_t_successpattern_record", "successpattern_scan": "_t_successpattern_scan", "successpattern_list": "_t_successpattern_list", "successpattern_export": "_t_successpattern_export", "successpattern_import": "_t_successpattern_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "successpatternkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	sequences.clear()
	patterns.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SuccessPattern v1-2")
	lignes.append("sequences : " + str(sequences.size()) + "/" + str(PLAFOND_SEQUENCES))
	lignes.append("patterns : " + str(patterns.size()) + "/" + str(PLAFOND_PATTERNS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_successpattern_record({"steps": ["lire", "patcher", "tester"], "succes": true})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = _t_successpattern_record({"steps": [], "succes": true})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("steps vides acceptes")
	var r3: Dictionary = _t_successpattern_scan({"seuil": 99})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("seuil hors bornes accepte")
	var rex: Dictionary = _t_successpattern_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SuccessPattern = SuccessPattern.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "sequences": sequences, "patterns": patterns, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("sequences") and typeof(d["sequences"]) == TYPE_ARRAY:
		sequences = d["sequences"]
	if d.has("patterns") and typeof(d["patterns"]) == TYPE_DICTIONARY:
		patterns = d["patterns"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_successpattern_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_successpattern_import(args: Dictionary) -> Dictionary:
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

$SuccessPatternTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_scan_detecte(): echecs += 1
	if not test_scan_sous_seuil(): echecs += 1
	if not test_echecs_ignores(): echecs += 1
	if not test_replication_jamais_automatique(): echecs += 1
	if not test_steps_vides(): echecs += 1
	if not test_list_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SUCCESSPATTERNKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SUCCESSPATTERNKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_successpatternkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SuccessPattern:
	return SuccessPattern.new("user://t_successpatternkit/etat.json", Callable())

func test_scan_detecte() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["lire", "patcher"], "succes": true})
	k.run({"action": "successpattern_record", "steps": ["lire", "patcher"], "succes": true})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not str(r.get("resultat", "")).contains("lire->patcher"):
		return false
	return true

func test_scan_sous_seuil() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["a", "b"], "succes": true})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not str(r.get("resultat", "")).contains("aucun pattern"):
		return false
	return true

func test_echecs_ignores() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["a", "b"], "succes": false})
	k.run({"action": "successpattern_record", "steps": ["a", "b"], "succes": false})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not str(r.get("resultat", "")).contains("aucun pattern"):
		return false
	return true

func test_replication_jamais_automatique() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["a"], "succes": true})
	k.run({"action": "successpattern_record", "steps": ["a"], "succes": true})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not str(r.get("resultat", "")).contains("jamais automatique"):
		return false
	return true

func test_steps_vides() -> bool:
	var k: SuccessPattern = _k()
	var r: Dictionary = k.run({"action": "successpattern_record", "steps": [], "succes": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_list_vide() -> bool:
	var k: SuccessPattern = _k()
	var r: Dictionary = k.run({"action": "successpattern_list"})
	if not str(r.get("resultat", "")).contains("aucun pattern"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_successpatternkit/persist.json"
	var k1: SuccessPattern = SuccessPattern.new(chemin_etat, Callable())
	k1.run({"action": "successpattern_record", "steps": ["a"], "succes": true})
	var k2: SuccessPattern = SuccessPattern.new(chemin_etat, Callable())
	if k2.sequences.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "successpattern_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "successpattern_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "successpattern_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "successpattern_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "successpattern_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/success_pattern.gd" $SuccessPattern
Write-FileUtf8 "tests/successpatternkit_test.gd" $SuccessPatternTest

$AllScripts = @($SuccessPattern, $SuccessPatternTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SUCCESSPATTERNKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SUCCESSPATTERNKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[SUCCESSPATTERNKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[SUCCESSPATTERNKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[SUCCESSPATTERNKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[SUCCESSPATTERNKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SUCCESSPATTERNKIT] v1-2 termine : module + test + verification OK - 10 tests"
