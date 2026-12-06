# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe blindspotkit
# Module cible : addons/mandelkrafter/ai/tools/blind_spot.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_blindspotkit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 419/500 blindspotkit : BlindSpot (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# angles morts : fichiers et modules peu visites, rapport, propositions d exploration plafonnees.
# TOOLs : blindspot_visiter, blindspot_scan, blindspot_report, blindspot_export, blindspot_import, aide, reset, version (8 TOOL(s))
# (v1-2) blindspot_export / blindspot_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : curiositykit, usagestatkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "blindspot_scan":
#       var bs_path: String = "res://addons/mandelkrafter/ai/tools/blind_spot.gd"
#       if not ResourceLoader.exists(bs_path):
#           return "ERROR: module blindspotkit absent (executez build_mandelkraft_blindspotkit.ps1)."
#       var bs_inst: RefCounted = load(bs_path).new()
#       var bs_res: Dictionary = bs_inst.call("run", args)
#       if not bool(bs_res.get("ok", false)):
#           return "ERROR: " + String(bs_res.get("error", ""))
#       return "OK: " + String(bs_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$BlindSpot = @'
# addons/mandelkrafter/ai/tools/blind_spot.gd - classe BlindSpot - Kit 419 blindspotkit - lot 42 - AUTONOMIE V5 - v1-2
# angles morts : compteur de visites par fichier, scan des jamais visites, propositions plafonnees.
class_name BlindSpot
extends RefCounted

const MARQUEUR: String = "blindspotkit-v1-2"

const PROPOSITIONS_MAX: int = 5
const PLAFOND_VISITES: int = 512

var chemin_fichier: String = "user://ia/blindspotkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var visites: Dictionary = {}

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

func _t_blindspot_visiter(args: Dictionary) -> Dictionary:
	## enregistre une visite de fichier (compteur).
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chemin manquant"}
	if visites.size() >= PLAFOND_VISITES and not visites.has(chemin):
		_rare_en_premier()
	visites[chemin] = int(visites.get(chemin, 0)) + 1
	_sauver()
	return {"ok": true, "resultat": chemin + " : " + str(int(visites[chemin])) + " visite(s)", "error": ""}

func _rare_en_premier() -> void:
	var plus_ancien: String = ""
	var min_v: int = -1
	var cles: Array = visites.keys()
	cles.sort()
	for c: String in cles:
		var v: int = int(visites[c])
		if min_v == -1 or v < min_v:
			min_v = v
			plus_ancien = c
	if plus_ancien != "":
		visites.erase(plus_ancien)

func _t_blindspot_scan(args: Dictionary) -> Dictionary:
	## compare un inventaire de fichiers aux visites : renvoie les jamais visites.
	var inventaire: Array = args.get("inventaire", []) as Array
	if inventaire == null or inventaire.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "inventaire manquant ou vide"}
	var jamais: Array = []
	for c: String in inventaire:
		if visites.has(c):
			continue
		jamais.append(c)
		if jamais.size() >= PROPOSITIONS_MAX:
			break
	if jamais.is_empty():
		return {"ok": true, "resultat": "aucun angle mort", "error": ""}
	return {"ok": true, "resultat": "propositions d exploration : " + ", ".join(jamais), "error": "", "jamais_visites": jamais}

func _t_blindspot_report(args: Dictionary) -> Dictionary:
	## rapport : fichiers visites tries par nombre de visites croissant.
	if visites.is_empty():
		return {"ok": true, "resultat": "aucune visite enregistree", "error": ""}
	var cles: Array = visites.keys()
	cles.sort()
	var lignes: Array = []
	for c: String in cles:
		lignes.append(c + " : " + str(int(visites[c])) + " visite(s)")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["blindspot_visiter", "blindspot_scan", "blindspot_report", "blindspot_export", "blindspot_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"blindspot_visiter": "_t_blindspot_visiter", "blindspot_scan": "_t_blindspot_scan", "blindspot_report": "_t_blindspot_report", "blindspot_export": "_t_blindspot_export", "blindspot_import": "_t_blindspot_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "blindspotkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	visites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("BlindSpot v1-2")
	lignes.append("fichiers suivis : " + str(visites.size()) + "/" + str(PLAFOND_VISITES))
	lignes.append("propositions max : " + str(PROPOSITIONS_MAX))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_blindspot_visiter({"chemin": "res://a.gd"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("visiter en echec")
	var r2: Dictionary = _t_blindspot_scan({"inventaire": ["res://a.gd", "res://b.gd"]})
	if not bool(r2.get("ok", false)) or not str(r2.get("resultat", "")).contains("b.gd"):
		echecs += 1
		notes.append("scan attendu b.gd")
	var r3: Dictionary = _t_blindspot_scan({"inventaire": []})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("inventaire vide accepte")
	var rex: Dictionary = _t_blindspot_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: BlindSpot = BlindSpot.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "visites": visites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("visites") and typeof(d["visites"]) == TYPE_DICTIONARY:
		visites = d["visites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_blindspot_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_blindspot_import(args: Dictionary) -> Dictionary:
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

$BlindSpotTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_visiter_et_scan(): echecs += 1
	if not test_scan_sans_angle_mort(): echecs += 1
	if not test_scan_plafond_propositions(): echecs += 1
	if not test_chemin_manquant(): echecs += 1
	if not test_inventaire_vide(): echecs += 1
	if not test_compteur_visites(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[BLINDSPOTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[BLINDSPOTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_blindspotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> BlindSpot:
	return BlindSpot.new("user://t_blindspotkit/etat.json", Callable())

func test_visiter_et_scan() -> bool:
	var k: BlindSpot = _k()
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": ["res://a.gd", "res://b.gd"]})
	if str(r.get("resultat", "")) != "propositions d exploration : res://b.gd":
		return false
	return true

func test_scan_sans_angle_mort() -> bool:
	var k: BlindSpot = _k()
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": ["res://a.gd"]})
	if not str(r.get("resultat", "")).contains("aucun angle mort"):
		return false
	return true

func test_scan_plafond_propositions() -> bool:
	var k: BlindSpot = _k()
	var inv: Array = ["f1", "f2", "f3", "f4", "f5", "f6", "f7"]
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": inv})
	if (r.get("jamais_visites", []) as Array).size() != BlindSpot.PROPOSITIONS_MAX:
		return false
	return true

func test_chemin_manquant() -> bool:
	var k: BlindSpot = _k()
	var r: Dictionary = k.run({"action": "blindspot_visiter", "chemin": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_inventaire_vide() -> bool:
	var k: BlindSpot = _k()
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur_visites() -> bool:
	var k: BlindSpot = _k()
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	var r: Dictionary = k.run({"action": "blindspot_report"})
	if not str(r.get("resultat", "")).contains("res://a.gd : 2 visite(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_blindspotkit/persist.json"
	var k1: BlindSpot = BlindSpot.new(chemin_etat, Callable())
	k1.run({"action": "blindspot_visiter", "chemin": "res://p.gd"})
	var k2: BlindSpot = BlindSpot.new(chemin_etat, Callable())
	if int(k2.visites.get("res://p.gd", 0)) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: BlindSpot = BlindSpot.new("user://t_blindspotkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: BlindSpot = BlindSpot.new("user://t_blindspotkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "blindspot_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: BlindSpot = BlindSpot.new("user://t_blindspotkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "blindspot_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "blindspot_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: BlindSpot = BlindSpot.new("user://t_blindspotkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "blindspot_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "blindspot_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/blind_spot.gd" $BlindSpot
Write-FileUtf8 "tests/blindspotkit_test.gd" $BlindSpotTest

$AllScripts = @($BlindSpot, $BlindSpotTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BLINDSPOTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[BLINDSPOTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[BLINDSPOTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[BLINDSPOTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[BLINDSPOTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[BLINDSPOTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BLINDSPOTKIT] v1-2 termine : module + test + verification OK - 10 tests"
