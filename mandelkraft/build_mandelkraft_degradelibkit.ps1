# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe degradelibkit
# Module cible : addons/mandelkrafter/ai/core/degrade_lib.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_degradelibkit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 416/500 degradelibkit : DegradeLib (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# bibliotheque de degradations : mode degrade declare par service, declenchement, annonce, retour normal.
# TOOLs : degradelib_declare, degradelib_declencher, degradelib_restaurer, degradelib_status, degradelib_export, degradelib_import, aide, reset, version (9 TOOL(s))
# (v1-2) degradelib_export / degradelib_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : lowmemkit, offlinefirstkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "degradelib_status":
#       var dg_path: String = "res://addons/mandelkrafter/ai/core/degrade_lib.gd"
#       if not ResourceLoader.exists(dg_path):
#           return "ERROR: module degradelibkit absent (executez build_mandelkraft_degradelibkit.ps1)."
#       var dg_inst: RefCounted = load(dg_path).new()
#       var dg_res: Dictionary = dg_inst.call("run", args)
#       if not bool(dg_res.get("ok", false)):
#           return "ERROR: " + String(dg_res.get("error", ""))
#       return "OK: " + String(dg_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DegradeLib = @'
# addons/mandelkrafter/ai/core/degrade_lib.gd - classe DegradeLib - Kit 416 degradelibkit - lot 42 - AUTONOMIE V5 - v1-2
# degradations : service + mode normal + mode degrade + etat courant.
class_name DegradeLib
extends RefCounted

const MARQUEUR: String = "degradelibkit-v1-2"

const PLAFOND_SERVICES: int = 64

var chemin_fichier: String = "user://ia/degradelibkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var services: Dictionary = {}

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

func _t_degradelib_declare(args: Dictionary) -> Dictionary:
	## declare un service : mode normal + mode degrade (fonctionnalite reduite ou alternative).
	var service: String = str(args.get("service", "")).strip_edges()
	var normal: String = str(args.get("normal", "")).strip_edges()
	var degrade: String = str(args.get("degrade", "")).strip_edges()
	if service == "" or normal == "" or degrade == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "service, normal et degrade requis"}
	if services.size() >= PLAFOND_SERVICES and not services.has(service):
		return {"ok": false, "resultat": "", "error": "plafond services atteint"}
	services[service] = {"normal": normal, "degrade": degrade, "etat": "normal", "declenchements": 0}
	_sauver()
	return {"ok": true, "resultat": "service declare : " + service, "error": ""}

func _t_degradelib_declencher(args: Dictionary) -> Dictionary:
	## bascule un service en mode degrade et annonce le changement.
	var service: String = str(args.get("service", "")).strip_edges()
	if service == "" or not services.has(service):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "service inconnu : " + service}
	var s: Dictionary = services[service] as Dictionary
	if str(s.get("etat", "normal")) == "degrade":
		return {"ok": true, "resultat": "service deja en mode degrade : " + service, "error": ""}
	s["etat"] = "degrade"
	s["declenchements"] = int(s.get("declenchements", 0)) + 1
	services[service] = s
	_sauver()
	var annonce: String = "ANNONCE : " + service + " passe en mode degrade (alternative : " + str(s.get("degrade", "")) + ")"
	return {"ok": true, "resultat": annonce, "error": ""}

func _t_degradelib_restaurer(args: Dictionary) -> Dictionary:
	## retour au mode normal pour un service.
	var service: String = str(args.get("service", "")).strip_edges()
	if service == "" or not services.has(service):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "service inconnu : " + service}
	var s: Dictionary = services[service] as Dictionary
	s["etat"] = "normal"
	services[service] = s
	_sauver()
	return {"ok": true, "resultat": "service restaure : " + service, "error": ""}

func _t_degradelib_status(args: Dictionary) -> Dictionary:
	## etat de tous les services, filtre optionnel par service.
	if services.is_empty():
		return {"ok": true, "resultat": "aucun service declare", "error": ""}
	var filtre: String = str(args.get("service", ""))
	var lignes: Array = []
	var cles: Array = services.keys()
	cles.sort()
	for c: String in cles:
		if filtre != "" and c != filtre:
			continue
		var s: Dictionary = services[c] as Dictionary
		lignes.append(c + " : " + str(s.get("etat", "?")) + " (degrade : " + str(s.get("degrade", "")) + ", declenchements : " + str(int(s.get("declenchements", 0))) + ")")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["degradelib_declare", "degradelib_declencher", "degradelib_restaurer", "degradelib_status", "degradelib_export", "degradelib_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"degradelib_declare": "_t_degradelib_declare", "degradelib_declencher": "_t_degradelib_declencher", "degradelib_restaurer": "_t_degradelib_restaurer", "degradelib_status": "_t_degradelib_status", "degradelib_export": "_t_degradelib_export", "degradelib_import": "_t_degradelib_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "degradelibkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	services.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DegradeLib v1-2")
	lignes.append("services : " + str(services.size()) + "/" + str(PLAFOND_SERVICES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_degradelib_declare({"service": "recherche", "normal": "index complet", "degrade": "index partiel"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declare en echec")
	var r2: Dictionary = _t_degradelib_declencher({"service": "recherche"})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).begins_with("ANNONCE"):
		echecs += 1
		notes.append("annonce attendue")
	var r3: Dictionary = _t_degradelib_declencher({"service": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("service inconnu accepte")
	var rex: Dictionary = _t_degradelib_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DegradeLib = DegradeLib.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "services": services, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("services") and typeof(d["services"]) == TYPE_DICTIONARY:
		services = d["services"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_degradelib_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_degradelib_import(args: Dictionary) -> Dictionary:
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

$DegradeLibTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declare_et_status(): echecs += 1
	if not test_declencher_et_annonce(): echecs += 1
	if not test_double_declenchement(): echecs += 1
	if not test_restaurer(): echecs += 1
	if not test_service_inconnu(): echecs += 1
	if not test_declare_incomplet(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DEGRADELIBKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DEGRADELIBKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_degradelibkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DegradeLib:
	return DegradeLib.new("user://t_degradelibkit/etat.json", Callable())

func test_declare_et_status() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	var r: Dictionary = k.run({"action": "degradelib_status"})
	if not str(r.get("resultat", "")).contains("s1 : normal"):
		return false
	return true

func test_declencher_et_annonce() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	var r: Dictionary = k.run({"action": "degradelib_declencher", "service": "s1"})
	if not str(r.get("resultat", "")).begins_with("ANNONCE"):
		return false
	return true

func test_double_declenchement() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	var r: Dictionary = k.run({"action": "degradelib_declencher", "service": "s1"})
	if not str(r.get("resultat", "")).contains("deja en mode degrade"):
		return false
	return true

func test_restaurer() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	k.run({"action": "degradelib_restaurer", "service": "s1"})
	var r: Dictionary = k.run({"action": "degradelib_status", "service": "s1"})
	if not str(r.get("resultat", "")).contains("s1 : normal"):
		return false
	return true

func test_service_inconnu() -> bool:
	var k: DegradeLib = _k()
	var r: Dictionary = k.run({"action": "degradelib_declencher", "service": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_declare_incomplet() -> bool:
	var k: DegradeLib = _k()
	var r: Dictionary = k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_declenchements_comptes() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	k.run({"action": "degradelib_restaurer", "service": "s1"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	var r: Dictionary = k.run({"action": "degradelib_status", "service": "s1"})
	if not str(r.get("resultat", "")).contains("declenchements : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_degradelibkit/persist.json"
	var k1: DegradeLib = DegradeLib.new(chemin_etat, Callable())
	k1.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	var k2: DegradeLib = DegradeLib.new(chemin_etat, Callable())
	if not k2.services.has("s1"):
		return false
	return true

func test_self_test() -> bool:
	var k: DegradeLib = DegradeLib.new("user://t_degradelibkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DegradeLib = DegradeLib.new("user://t_degradelibkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "degradelib_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: DegradeLib = DegradeLib.new("user://t_degradelibkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "degradelib_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "degradelib_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DegradeLib = DegradeLib.new("user://t_degradelibkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "degradelib_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "degradelib_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/degrade_lib.gd" $DegradeLib
Write-FileUtf8 "tests/degradelibkit_test.gd" $DegradeLibTest

$AllScripts = @($DegradeLib, $DegradeLibTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DEGRADELIBKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[DEGRADELIBKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[DEGRADELIBKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[DEGRADELIBKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[DEGRADELIBKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[DEGRADELIBKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DEGRADELIBKIT] v1-2 termine : module + test + verification OK - 10 tests"
