# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe offlinefirstkit
# Module cible : addons/mandelkrafter/ai/tools/offline_first.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_offlinefirstkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 450/500 offlinefirstkit : OfflineFirst (RESEAU LOCAL V3)
# conception hors ligne d abord : pour chaque fonctionnalite declaree, chemin hors ligne declare (local, degrade ou refuse), rapport de couverture hors ligne, plafonds.
# TOOLs : offlinefirst_audit, offlinefirst_export, offlinefirst_import, aide, reset, version (6 TOOL(s))
# (v1-2) offlinefirst_export / offlinefirst_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : degradelibkit, netisolationkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "offlinefirst_audit":
#       var of_path: String = "res://addons/mandelkrafter/ai/tools/offline_first.gd"
#       if not ResourceLoader.exists(of_path):
#           return "ERROR: module offlinefirstkit absent (executez build_mandelkraft_offlinefirstkit.ps1)."
#       var of_inst: RefCounted = load(of_path).new()
#       var of_res: Dictionary = of_inst.call("run", args)
#       if not bool(of_res.get("ok", false)):
#           return "ERROR: " + String(of_res.get("error", ""))
#       return "OK: " + String(of_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$OfflineFirst = @'
# addons/mandelkrafter/ai/tools/offline_first.gd - classe OfflineFirst - Kit 450 offlinefirstkit - lot 45 - RESEAU LOCAL V3 - v1-2
# audit hors ligne : chemin declare par fonctionnalite (local, degrade, refuse), couverture.
class_name OfflineFirst
extends RefCounted

const MARQUEUR: String = "offlinefirstkit-v1-2"

const PLAFOND_FONCTIONNALITES: int = 128
const CHEMINS_VALIDES: Array = ["local", "degrade", "refuse"]

var chemin_fichier: String = "user://ia/offlinefirstkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var fonctionnalites: Dictionary = {}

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

func _t_offlinefirst_audit(args: Dictionary) -> Dictionary:
	## declare le chemin hors ligne d une fonctionnalite, ou audite la couverture si aucune declaration.
	var nom: String = str(args.get("fonctionnalite", "")).strip_edges()
	if nom == "":
		return _audit_couverture()
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if not CHEMINS_VALIDES.has(chemin):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin invalide (valides : " + ", ".join(CHEMINS_VALIDES) + ")"}
	if fonctionnalites.size() >= PLAFOND_FONCTIONNALITES and not fonctionnalites.has(nom):
		return {"ok": false, "resultat": "", "error": "plafond fonctionnalites atteint"}
	fonctionnalites[nom] = chemin
	_sauver()
	return {"ok": true, "resultat": nom + " : " + chemin, "error": ""}

func _audit_couverture() -> Dictionary:
	if fonctionnalites.is_empty():
		return {"ok": true, "resultat": "aucune fonctionnalite declaree", "error": ""}
	var local: int = 0
	var degrade: int = 0
	var refuse: int = 0
	for n: String in fonctionnalites:
		var c: String = str(fonctionnalites[n])
		if c == "local":
			local += 1
		elif c == "degrade":
			degrade += 1
		else:
			refuse += 1
	var total: int = fonctionnalites.size()
	var couverture: float = float(local + degrade) / float(total) * 100.0
	var lignes: Array = []
	lignes.append("fonctionnalites : " + str(total))
	lignes.append("local : " + str(local) + ", degrade : " + str(degrade) + ", refuse : " + str(refuse))
	lignes.append("couverture hors ligne : " + str(snappedf(couverture, 0.1)) + "%")
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "couverture": couverture}

const ACTIONS: Array = ["offlinefirst_audit", "offlinefirst_export", "offlinefirst_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"offlinefirst_audit": "_t_offlinefirst_audit", "offlinefirst_export": "_t_offlinefirst_export", "offlinefirst_import": "_t_offlinefirst_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "offlinefirstkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	fonctionnalites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("OfflineFirst v1-2")
	lignes.append("fonctionnalites : " + str(fonctionnalites.size()) + "/" + str(PLAFOND_FONCTIONNALITES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_offlinefirst_audit({"fonctionnalite": "chat", "chemin": "local"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declaration en echec")
	var r2: Dictionary = _t_offlinefirst_audit({"fonctionnalite": "surf", "chemin": "magie"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("chemin invalide accepte")
	var r3: Dictionary = _t_offlinefirst_audit({})
	if not bool(r3.get("ok", false)) or not r3.has("couverture"):
		echecs += 1
		notes.append("audit attendu")
	var rex: Dictionary = _t_offlinefirst_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: OfflineFirst = OfflineFirst.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "fonctionnalites": fonctionnalites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("fonctionnalites") and typeof(d["fonctionnalites"]) == TYPE_DICTIONARY:
		fonctionnalites = d["fonctionnalites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_offlinefirst_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_offlinefirst_import(args: Dictionary) -> Dictionary:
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

$OfflineFirstTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declaration(): echecs += 1
	if not test_chemin_invalide(): echecs += 1
	if not test_couverture(): echecs += 1
	if not test_couverture_pleine(): echecs += 1
	if not test_audit_vide(): echecs += 1
	if not test_fonctionnalite_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[OFFLINEFIRSTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[OFFLINEFIRSTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_offlinefirstkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> OfflineFirst:
	return OfflineFirst.new("user://t_offlinefirstkit/etat.json", Callable())

func test_declaration() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit", "fonctionnalite": "chat", "chemin": "local"})
	if not str(r.get("resultat", "")).contains("chat : local"):
		return false
	return true

func test_chemin_invalide() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit", "fonctionnalite": "x", "chemin": "nuage"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_couverture() -> bool:
	var k: OfflineFirst = _k()
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "a", "chemin": "local"})
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "b", "chemin": "degrade"})
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "c", "chemin": "refuse"})
	var r: Dictionary = k.run({"action": "offlinefirst_audit"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("local : 1, degrade : 1, refuse : 1"):
		return false
	return true

func test_couverture_pleine() -> bool:
	var k: OfflineFirst = _k()
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "a", "chemin": "local"})
	var r: Dictionary = k.run({"action": "offlinefirst_audit"})
	if not str(r.get("resultat", "")).contains("100%"):
		return false
	return true

func test_audit_vide() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit"})
	if not str(r.get("resultat", "")).contains("aucune fonctionnalite declaree"):
		return false
	return true

func test_fonctionnalite_vide() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit", "fonctionnalite": "", "chemin": "local"})
	if bool(r.get("ok", true)) or r.has("couverture") == false and str(r.get("resultat", "")).contains("chat"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_offlinefirstkit/persist.json"
	var k1: OfflineFirst = OfflineFirst.new(chemin_etat, Callable())
	k1.run({"action": "offlinefirst_audit", "fonctionnalite": "chat", "chemin": "local"})
	var k2: OfflineFirst = OfflineFirst.new(chemin_etat, Callable())
	if str(k2.fonctionnalites.get("chat", "")) != "local":
		return false
	return true

func test_self_test() -> bool:
	var k: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "offlinefirst_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "offlinefirst_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "offlinefirst_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "offlinefirst_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "offlinefirst_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/offline_first.gd" $OfflineFirst
Write-FileUtf8 "tests/offlinefirstkit_test.gd" $OfflineFirstTest

$AllScripts = @($OfflineFirst, $OfflineFirstTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[OFFLINEFIRSTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[OFFLINEFIRSTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[OFFLINEFIRSTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[OFFLINEFIRSTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[OFFLINEFIRSTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[OFFLINEFIRSTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[OFFLINEFIRSTKIT] v1-2 termine : module + test + verification OK - 10 tests"
