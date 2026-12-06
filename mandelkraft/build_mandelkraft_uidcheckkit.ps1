# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe uidcheckkit
# Module cible : addons/mandelkrafter/ai/tools/uid_check.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_uidcheckkit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 463/500 uidcheckkit : UidCheck (GODOT SPECIFIQUE V2)
# UIDs Godot : unicite, references coherentes, orphelins, rapport, plafonds, lecture seule.
# TOOLs : uidcheck_scan, uidcheck_export, uidcheck_import, aide, reset, version (6 TOOL(s))
# (v1-2) uidcheck_export / uidcheck_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : respathcheckkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "uidcheck_scan":
#       var uc_path: String = "res://addons/mandelkrafter/ai/tools/uid_check.gd"
#       if not ResourceLoader.exists(uc_path):
#           return "ERROR: module uidcheckkit absent (executez build_mandelkraft_uidcheckkit.ps1)."
#       var uc_inst: RefCounted = load(uc_path).new()
#       var uc_res: Dictionary = uc_inst.call("run", args)
#       if not bool(uc_res.get("ok", false)):
#           return "ERROR: " + String(uc_res.get("error", ""))
#       return "OK: " + String(uc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$UidCheck = @'
# addons/mandelkrafter/ai/tools/uid_check.gd - classe UidCheck - Kit 463 uidcheckkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# uids : fichiers declares avec leur uid, references declarees, doublons et orphelins, lecture seule.
class_name UidCheck
extends RefCounted

const MARQUEUR: String = "uidcheckkit-v1-2"

const PLAFOND_UIDS: int = 512

var chemin_fichier: String = "user://ia/uidcheckkit.json"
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

func _t_uidcheck_scan(args: Dictionary) -> Dictionary:
	## verifie des uids declares : fichiers -> {fichier: uid} ; references : [uid].
	var fichiers: Dictionary = args.get("fichiers", {})
	if fichiers.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichiers manquants"}
	var references: Array = args.get("references", [])
	var vus: Dictionary = {}
	var doublons: Array = []
	var invalides: Array = []
	var nb: int = 0
	for f: String in fichiers:
		var u: String = str(fichiers[f])
		if nb >= PLAFOND_UIDS:
			break
		nb += 1
		if not u.begins_with("uid://"):
			invalides.append(f + " : " + u)
			continue
		if vus.has(u):
			doublons.append(u + " (" + str(vus[u]) + " et " + f + ")")
		else:
			vus[u] = f
	var orphelins: Array = []
	for r: String in references:
		if not vus.has(str(r)):
			orphelins.append(str(r))
	var lignes: Array = []
	lignes.append("uids : " + str(nb) + "/" + str(PLAFOND_UIDS))
	lignes.append("doublons : " + str(doublons.size()))
	for d: String in doublons:
		lignes.append(d)
	lignes.append("invalides : " + str(invalides.size()))
	lignes.append("orphelins (references sans fichier) : " + str(orphelins.size()))
	for o: String in orphelins:
		lignes.append(o)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "doublons": doublons, "orphelins": orphelins}

const ACTIONS: Array = ["uidcheck_scan", "uidcheck_export", "uidcheck_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"uidcheck_scan": "_t_uidcheck_scan", "uidcheck_export": "_t_uidcheck_export", "uidcheck_import": "_t_uidcheck_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "uidcheckkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("UidCheck v1-2")
	lignes.append("plafond uids : " + str(PLAFOND_UIDS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_uidcheck_scan({"fichiers": {"a.tscn": "uid://abc"}, "references": ["uid://abc"]})
	if not bool(r1.get("ok", false)) or int(r1.get("doublons", []).size()) != 0 or int(r1.get("orphelins", []).size()) != 0:
		echecs += 1
		notes.append("etat sain attendu")
	var r2: Dictionary = _t_uidcheck_scan({"fichiers": {"a.tscn": "uid://abc", "b.tscn": "uid://abc"}})
	if not bool(r2.get("ok", false)) or int(r2.get("doublons", []).size()) != 1:
		echecs += 1
		notes.append("doublon attendu")
	var r3: Dictionary = _t_uidcheck_scan({"fichiers": {"a.tscn": "abc"}})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("invalides : 1"):
		echecs += 1
		notes.append("uid invalide attendu")
	var rex: Dictionary = _t_uidcheck_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: UidCheck = UidCheck.new()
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

func _t_uidcheck_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_uidcheck_import(args: Dictionary) -> Dictionary:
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

$UidCheckTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_unicite_ok(): echecs += 1
	if not test_doublon(): echecs += 1
	if not test_uid_invalide(): echecs += 1
	if not test_orphelin(): echecs += 1
	if not test_reference_coherente(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[UIDCHECKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[UIDCHECKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_uidcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> UidCheck:
	return UidCheck.new("user://t_uidcheckkit/etat.json", Callable())

func test_unicite_ok() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1", "b": "uid://2"}})
	if int(r.get("doublons", []).size()) != 0:
		return false
	return true

func test_doublon() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1", "b": "uid://1"}})
	if int(r.get("doublons", []).size()) != 1:
		return false
	return true

func test_uid_invalide() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "xyz"}})
	if not str(r.get("resultat", "")).contains("invalides : 1"):
		return false
	return true

func test_orphelin() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1"}, "references": ["uid://9"]})
	if int(r.get("orphelins", []).size()) != 1:
		return false
	return true

func test_reference_coherente() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1"}, "references": ["uid://1"]})
	if int(r.get("orphelins", []).size()) != 0:
		return false
	return true

func test_scan_vide() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_uidcheckkit/persist.json"
	var k1: UidCheck = UidCheck.new(chemin_etat, Callable())
	k1.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1"}})
	var k2: UidCheck = UidCheck.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: UidCheck = UidCheck.new("user://t_uidcheckkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: UidCheck = UidCheck.new("user://t_uidcheckkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "uidcheck_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: UidCheck = UidCheck.new("user://t_uidcheckkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "uidcheck_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "uidcheck_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: UidCheck = UidCheck.new("user://t_uidcheckkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "uidcheck_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "uidcheck_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/uid_check.gd" $UidCheck
Write-FileUtf8 "tests/uidcheckkit_test.gd" $UidCheckTest

$AllScripts = @($UidCheck, $UidCheckTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[UIDCHECKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[UIDCHECKKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[UIDCHECKKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[UIDCHECKKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[UIDCHECKKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[UIDCHECKKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[UIDCHECKKIT] v1-2 termine : module + test + verification OK - 10 tests"
