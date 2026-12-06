# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe bigdirkit
# Module cible : addons/mandelkrafter/ai/tools/big_dir.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_bigdirkit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 458/500 bigdirkit : BigDir (FICHIERS ET ARBORESCENCE V3)
# dossiers tres peuples : comptage par dossier, seuil configurable, recommandation de sous-dossiers JAMAIS automatique, lecture seule.
# TOOLs : bigdir_scan, bigdir_export, bigdir_import, aide, reset, version (6 TOOL(s))
# (v1-2) bigdir_export / bigdir_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : treecomparekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "bigdir_scan":
#       var bd_path: String = "res://addons/mandelkrafter/ai/tools/big_dir.gd"
#       if not ResourceLoader.exists(bd_path):
#           return "ERROR: module bigdirkit absent (executez build_mandelkraft_bigdirkit.ps1)."
#       var bd_inst: RefCounted = load(bd_path).new()
#       var bd_res: Dictionary = bd_inst.call("run", args)
#       if not bool(bd_res.get("ok", false)):
#           return "ERROR: " + String(bd_res.get("error", ""))
#       return "OK: " + String(bd_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$BigDir = @'
# addons/mandelkrafter/ai/tools/big_dir.gd - classe BigDir - Kit 458 bigdirkit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# gros dossiers : comptage declare, seuil, recommandation humaine seulement, lecture seule.
class_name BigDir
extends RefCounted

const MARQUEUR: String = "bigdirkit-v1-2"

const SEUIL_DEFAUT: int = 50
const PLAFOND_RAPPORT: int = 64

var chemin_fichier: String = "user://ia/bigdirkit.json"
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

func _t_bigdir_scan(args: Dictionary) -> Dictionary:
	## scanne des comptages declares : dossier -> nombre d entrees ; signale les depassements du seuil.
	var comptages: Dictionary = args.get("comptages", {})
	if comptages.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "comptages manquants"}
	var seuil: int = int(args.get("seuil", SEUIL_DEFAUT))
	if seuil < 1:
		seuil = SEUIL_DEFAUT
	var gros: Array = []
	for d: String in comptages:
		var n: int = int(comptages[d])
		if n > seuil and gros.size() < PLAFOND_RAPPORT:
			gros.append(d + " : " + str(n) + " entrees (seuil " + str(seuil) + ") : envisager des sous-dossiers (decision humaine)")
	gros.sort()
	var lignes: Array = []
	lignes.append("dossiers : " + str(comptages.size()))
	lignes.append("au-dessus du seuil : " + str(gros.size()))
	for g: String in gros:
		lignes.append(g)
	lignes.append("lecture seule : aucune reorganisation automatique")
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "gros": gros}

const ACTIONS: Array = ["bigdir_scan", "bigdir_export", "bigdir_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"bigdir_scan": "_t_bigdir_scan", "bigdir_export": "_t_bigdir_export", "bigdir_import": "_t_bigdir_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "bigdirkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("BigDir v1-2")
	lignes.append("seuil par defaut : " + str(SEUIL_DEFAUT))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_bigdir_scan({"comptages": {"res://scenes": 120, "res://scripts": 10}})
	if not bool(r1.get("ok", false)) or int(r1.get("gros", []).size()) != 1:
		echecs += 1
		notes.append("1 gros dossier attendu")
	var r2: Dictionary = _t_bigdir_scan({"comptages": {}})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("scan vide accepte")
	var r3: Dictionary = _t_bigdir_scan({"comptages": {"res://scenes": 120}})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("decision humaine"):
		echecs += 1
		notes.append("mention decision humaine attendue")
	var rex: Dictionary = _t_bigdir_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: BigDir = BigDir.new()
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

func _t_bigdir_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_bigdir_import(args: Dictionary) -> Dictionary:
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

$BigDirTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_depassement(): echecs += 1
	if not test_sous_seuil(): echecs += 1
	if not test_seuil_egale(): echecs += 1
	if not test_seuil_personnalise(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_pas_dautomatique(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[BIGDIRKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[BIGDIRKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_bigdirkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> BigDir:
	return BigDir.new("user://t_bigdirkit/etat.json", Callable())

func test_depassement() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 120}})
	if int(r.get("gros", []).size()) != 1:
		return false
	return true

func test_sous_seuil() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 10}})
	if int(r.get("gros", []).size()) != 0:
		return false
	return true

func test_seuil_egale() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 50}})
	if int(r.get("gros", []).size()) != 0:
		return false
	return true

func test_seuil_personnalise() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 15}, "seuil": 10})
	if int(r.get("gros", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_pas_dautomatique() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 999}})
	if not str(r.get("resultat", "")).contains("decision humaine"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_bigdirkit/persist.json"
	var k1: BigDir = BigDir.new(chemin_etat, Callable())
	k1.run({"action": "bigdir_scan", "comptages": {"d": 120}})
	var k2: BigDir = BigDir.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: BigDir = BigDir.new("user://t_bigdirkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: BigDir = BigDir.new("user://t_bigdirkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "bigdir_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: BigDir = BigDir.new("user://t_bigdirkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "bigdir_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "bigdir_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: BigDir = BigDir.new("user://t_bigdirkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "bigdir_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "bigdir_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/big_dir.gd" $BigDir
Write-FileUtf8 "tests/bigdirkit_test.gd" $BigDirTest

$AllScripts = @($BigDir, $BigDirTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BIGDIRKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[BIGDIRKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[BIGDIRKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[BIGDIRKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[BIGDIRKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[BIGDIRKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BIGDIRKIT] v1-2 termine : module + test + verification OK - 10 tests"
