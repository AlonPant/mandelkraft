# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe treecomparekit
# Module cible : addons/mandelkrafter/ai/tools/tree_compare.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_treecomparekit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 451/500 treecomparekit : TreeCompare (FICHIERS ET ARBORESCENCE V3)
# comparaison de deux arbres : differences par empreinte (ajoutes, supprimes, modifies), rapport plafonne, complement de diffselfkit (projet) par la comparaison generique.
# TOOLs : treecompare_run, treecompare_export, treecompare_import, aide, reset, version (6 TOOL(s))
# (v1-2) treecompare_export / treecompare_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : snapshotkit, merge3kit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "treecompare_run":
#       var tc_path: String = "res://addons/mandelkrafter/ai/tools/tree_compare.gd"
#       if not ResourceLoader.exists(tc_path):
#           return "ERROR: module treecomparekit absent (executez build_mandelkraft_treecomparekit.ps1)."
#       var tc_inst: RefCounted = load(tc_path).new()
#       var tc_res: Dictionary = tc_inst.call("run", args)
#       if not bool(tc_res.get("ok", false)):
#           return "ERROR: " + String(tc_res.get("error", ""))
#       return "OK: " + String(tc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TreeCompare = @'
# addons/mandelkrafter/ai/tools/tree_compare.gd - classe TreeCompare - Kit 451 treecomparekit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# comparaison d arbres : dictionnaires chemin -> empreinte, ajouts, suppressions, modifications.
class_name TreeCompare
extends RefCounted

const MARQUEUR: String = "treecomparekit-v1-2"

const PLAFOND_RAPPORT: int = 256

var chemin_fichier: String = "user://ia/treecomparekit.json"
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

func _t_treecompare_run(args: Dictionary) -> Dictionary:
	## compare deux arbres declares (chemin -> empreinte) et classe les differences.
	var avant: Dictionary = args.get("avant", {})
	var apres: Dictionary = args.get("apres", {})
	if avant.is_empty() and apres.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "arbres manquants"}
	var ajoutes: Array = []
	var supprimes: Array = []
	var modifies: Array = []
	for c: String in apres:
		if not avant.has(c):
			ajoutes.append(c)
		elif str(avant[c]) != str(apres[c]):
			modifies.append(c)
	for c: String in avant:
		if not apres.has(c):
			supprimes.append(c)
	ajoutes.sort()
	supprimes.sort()
	modifies.sort()
	var lignes: Array = []
	lignes.append("ajoutes : " + str(ajoutes.size()))
	lignes.append("supprimes : " + str(supprimes.size()))
	lignes.append("modifies : " + str(modifies.size()))
	var total: int = ajoutes.size() + supprimes.size() + modifies.size()
	if total <= PLAFOND_RAPPORT:
		for c: String in ajoutes:
			lignes.append("+ " + c)
		for c: String in supprimes:
			lignes.append("- " + c)
		for c: String in modifies:
			lignes.append("~ " + c)
	else:
		lignes.append("rapport tronque (" + str(total) + " > " + str(PLAFOND_RAPPORT) + ")")
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "ajoutes": ajoutes, "supprimes": supprimes, "modifies": modifies}

const ACTIONS: Array = ["treecompare_run", "treecompare_export", "treecompare_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"treecompare_run": "_t_treecompare_run", "treecompare_export": "_t_treecompare_export", "treecompare_import": "_t_treecompare_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "treecomparekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TreeCompare v1-2")
	lignes.append("dernier rapport : " + ("disponible" if dernier_rapport != "" else "aucun"))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_treecompare_run({"avant": {"a.txt": "1", "b.txt": "2"}, "apres": {"a.txt": "1", "c.txt": "3"}})
	if not bool(r1.get("ok", false)) or int(r1.get("ajoutes", []).size()) != 1 or int(r1.get("supprimes", []).size()) != 1:
		echecs += 1
		notes.append("diff attendu : 1 ajoute, 1 supprime")
	var r2: Dictionary = _t_treecompare_run({})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("arbres vides acceptes")
	var r3: Dictionary = _t_treecompare_run({"avant": {"x": "1"}, "apres": {"x": "1"}})
	if not bool(r3.get("ok", false)) or not r3.get("modifies", []).is_empty() == false:
		echecs += 1
		notes.append("arbres identiques : aucune difference attendue")
	var rex: Dictionary = _t_treecompare_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TreeCompare = TreeCompare.new()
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

func _t_treecompare_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_treecompare_import(args: Dictionary) -> Dictionary:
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

$TreeCompareTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_ajoutes(): echecs += 1
	if not test_supprimes(): echecs += 1
	if not test_modifies(): echecs += 1
	if not test_inchange(): echecs += 1
	if not test_arbres_manquants(): echecs += 1
	if not test_rapport_tronque(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TREECOMPAREKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TREECOMPAREKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_treecomparekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TreeCompare:
	return TreeCompare.new("user://t_treecomparekit/etat.json", Callable())

func test_ajoutes() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {}, "apres": {"n.txt": "1"}})
	if not r.get("ajoutes", []).has("n.txt"):
		return false
	return true

func test_supprimes() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {"v.txt": "1"}, "apres": {}})
	if not r.get("supprimes", []).has("v.txt"):
		return false
	return true

func test_modifies() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {"m.txt": "1"}, "apres": {"m.txt": "2"}})
	if not r.get("modifies", []).has("m.txt"):
		return false
	return true

func test_inchange() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {"i.txt": "1"}, "apres": {"i.txt": "1"}})
	if not (r.get("ajoutes", []).is_empty() and r.get("supprimes", []).is_empty() and r.get("modifies", []).is_empty()):
		return false
	return true

func test_arbres_manquants() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport_tronque() -> bool:
	var k: TreeCompare = _k()
	var gros: Dictionary = {}
	for i: int in range(300):
		gros["f" + str(i) + ".txt"] = "e" + str(i)
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {}, "apres": gros})
	if not str(r.get("resultat", "")).contains("tronque"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_treecomparekit/persist.json"
	var k1: TreeCompare = TreeCompare.new(chemin_etat, Callable())
	k1.run({"action": "treecompare_run", "avant": {}, "apres": {"a": "1"}})
	var k2: TreeCompare = TreeCompare.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: TreeCompare = TreeCompare.new("user://t_treecomparekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TreeCompare = TreeCompare.new("user://t_treecomparekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "treecompare_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: TreeCompare = TreeCompare.new("user://t_treecomparekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "treecompare_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "treecompare_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TreeCompare = TreeCompare.new("user://t_treecomparekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "treecompare_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "treecompare_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/tree_compare.gd" $TreeCompare
Write-FileUtf8 "tests/treecomparekit_test.gd" $TreeCompareTest

$AllScripts = @($TreeCompare, $TreeCompareTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TREECOMPAREKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TREECOMPAREKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TREECOMPAREKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TREECOMPAREKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TREECOMPAREKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TREECOMPAREKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TREECOMPAREKIT] v1-2 termine : module + test + verification OK - 10 tests"
