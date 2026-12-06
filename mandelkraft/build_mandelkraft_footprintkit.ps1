# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe footprintkit
# Module cible : addons/mandelkrafter/ai/core/footprint.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_footprintkit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 407/500 footprintkit : Footprint (MEMOIRE V5 - EMPREINTE CIBLE)
# TOOLs : footprint_set, footprint_usage, footprint_top, footprint_status, footprint_export, footprint_import, aide, reset, version (9 TOOL(s))
# (v1-2) footprint_top / footprint_export / footprint_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : ramledgerkit, vramguardkit, powermodekit (evolutions).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "footprint_status":
#       var fp_path: String = "res://addons/mandelkrafter/ai/core/footprint.gd"
#       if not ResourceLoader.exists(fp_path):
#           return "ERROR: module footprintkit absent (executez build_mandelkraft_footprintkit.ps1)."
#       var fp: RefCounted = load(fp_path).new()
#       var fp_res: Dictionary = fp.call("run", args)
#       if not bool(fp_res.get("ok", false)):
#           return "ERROR: " + String(fp_res.get("error", ""))
#       return "OK: " + String(fp_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Footprint = @'
# addons/mandelkrafter/ai/core/footprint.gd - classe Footprint - Kit 407 footprintkit - lot 41 - MEMOIRE V5 - EMPREINTE CIBLE - v1-2
# empreinte cible globale : budget memoire total du projet declare
# (RAM + VRAM), repartition par domaine, suivi de la consommation
# reelle vs cible, alertes, rapport.
class_name Footprint
extends RefCounted

const MARQUEUR: String = "footprintkit-v1-2"

const BUDGET_RAM_DEFAUT: int = 1048576
const BUDGET_VRAM_DEFAUT: int = 524288
const BUDGET_MAX: int = 16777216
const SEUIL_ALERTE: int = 90
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/footprintkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var consommation: Dictionary = {}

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

func _budget_ram() -> int:
	return int(config.get("budget_ram", BUDGET_RAM_DEFAUT))

func _budget_vram() -> int:
	return int(config.get("budget_vram", BUDGET_VRAM_DEFAUT))

func _t_footprint_set(args: Dictionary) -> Dictionary:
	var ram: int = clampi(int(args.get("budget_ram", _budget_ram())), 1024, BUDGET_MAX)
	var vram: int = clampi(int(args.get("budget_vram", _budget_vram())), 1024, BUDGET_MAX)
	config["budget_ram"] = ram
	config["budget_vram"] = vram
	_sauver()
	return {"ok": true, "resultat": "budgets : ram " + str(ram) + " - vram " + str(vram), "error": ""}

func _t_footprint_usage(args: Dictionary) -> Dictionary:
	var domaine: String = str(args.get("domaine", "")).strip_edges()
	var ram: int = int(args.get("ram", 0))
	var vram: int = int(args.get("vram", 0))
	if domaine == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "domaine manquant"}
	if ram < 0 or vram < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "valeurs negatives refusees"}
	var precedent: Dictionary = consommation.get(domaine, {}) as Dictionary
	consommation[domaine] = {"ram": ram, "vram": vram, "horodatage": _horodatage()}
	_journaliser("usage", domaine)
	_sauver()
	return {"ok": true, "resultat": "consommation " + domaine + " : ram " + str(ram) + " (precedent " + str(int(precedent.get("ram", 0))) + ") - vram " + str(vram), "error": ""}

func _t_footprint_status(args: Dictionary) -> Dictionary:
	var total_ram: int = 0
	var total_vram: int = 0
	for d: String in consommation.keys():
		var e: Dictionary = consommation[d]
		total_ram += int(e.get("ram", 0))
		total_vram += int(e.get("vram", 0))
	var alertes: Array = []
	if total_ram * 100 > _budget_ram() * SEUIL_ALERTE:
		alertes.append("RAM proche ou au-dela du budget")
	if total_vram * 100 > _budget_vram() * SEUIL_ALERTE:
		alertes.append("VRAM proche ou au-dela du budget")
	var texte: String = "ram " + str(total_ram) + "/" + str(_budget_ram()) + " - vram " + str(total_vram) + "/" + str(_budget_vram()) + " - domaines " + str(consommation.size())
	if alertes.is_empty():
		texte += " - alertes : aucune"
	else:
		texte += " - alertes : " + ", ".join(alertes)
	return {"ok": true, "resultat": texte, "error": "", "total_ram": total_ram, "total_vram": total_vram, "alertes": alertes}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_footprint_top(args: Dictionary) -> Dictionary:
	## classe les domaines par consommation ram+vram decroissante.
	var nombre: int = clampi(int(args.get("nombre", 5)), 1, 64)
	var totaux: Array = []
	for d: String in consommation.keys():
		var e: Dictionary = consommation[d]
		totaux.append({"domaine": d, "total": int(e.get("ram", 0)) + int(e.get("vram", 0))})
	totaux.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("total", 0)) > int(b.get("total", 0)))
	var lignes: Array = []
	for i: int in range(mini(nombre, totaux.size())):
		var t: Dictionary = totaux[i]
		lignes.append(str(t.get("domaine", "")) + " : " + str(int(t.get("total", 0))) + " octet(s) ram+vram")
	var texte: String = "top domaines par consommation ram+vram decroissante : " + (", ".join(lignes) if not lignes.is_empty() else "aucun")
	return {"ok": true, "resultat": texte, "error": "", "top": lignes}

func _t_footprint_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_footprint_import(args: Dictionary) -> Dictionary:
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

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "config": config, "consommation": consommation, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("consommation") and typeof(d["consommation"]) == TYPE_DICTIONARY:
		consommation = d["consommation"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true
const ACTIONS: Array = ["footprint_set", "footprint_usage", "footprint_top", "footprint_status", "footprint_export", "footprint_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"footprint_set": "_t_footprint_set", "footprint_usage": "_t_footprint_usage", "footprint_top": "_t_footprint_top", "footprint_status": "_t_footprint_status", "footprint_export": "_t_footprint_export", "footprint_import": "_t_footprint_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "footprintkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	consommation.clear()
	_sauver()
	return "etat reinitialise"

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action, "")
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action, "")
	else:
		_journaliser("refus " + action, "")
	return r

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Footprint v1-2")
	lignes.append("config : " + str(config))
	lignes.append("domaines suivis : " + str(consommation.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"action": "footprint_set", "budget_ram": 1000, "budget_vram": 500})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("set en echec")
	var r2: Dictionary = run({"action": "footprint_usage", "domaine": "test", "ram": 950, "vram": 0})
	if not bool(r2.get("ok", false)):
		echecs += 1
		notes.append("usage en echec")
	var r3: Dictionary = run({"action": "footprint_status"})
	var alertes: Array = r3.get("alertes", []) as Array
	if alertes.is_empty():
		echecs += 1
		notes.append("alerte attendue absente")
	var rex: Dictionary = run({"action": "footprint_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Footprint = Footprint.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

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

$FootprintTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_budgets(): echecs += 1
	if not test_usage_par_domaine(): echecs += 1
	if not test_alerte_budget(): echecs += 1
	if not test_sans_alerte(): echecs += 1
	if not test_domaine_manquant(): echecs += 1
	if not test_valeur_negative(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FOOTPRINTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FOOTPRINTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_footprintkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Footprint:
	return Footprint.new("user://t_footprintkit/etat.json", Callable())

func test_set_budgets() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.run({"action": "footprint_set", "budget_ram": 2000, "budget_vram": 1000})
	if not bool(r.get("ok", false)):
		return false
	if int(k.config.get("budget_ram", -1)) != 2000:
		return false
	return true

func test_usage_par_domaine() -> bool:
	var k: Footprint = _k()
	k.run({"action": "footprint_usage", "domaine": "ia", "ram": 100, "vram": 50})
	k.run({"action": "footprint_usage", "domaine": "ui", "ram": 30, "vram": 20})
	var r: Dictionary = k.run({"action": "footprint_status"})
	if int(r.get("total_ram", -1)) != 130:
		return false
	if int(r.get("total_vram", -1)) != 70:
		return false
	return true

func test_alerte_budget() -> bool:
	var k: Footprint = _k()
	k.run({"action": "footprint_set", "budget_ram": 1000, "budget_vram": 1000})
	k.run({"action": "footprint_usage", "domaine": "ia", "ram": 950, "vram": 0})
	var r: Dictionary = k.run({"action": "footprint_status"})
	var alertes: Array = r.get("alertes", []) as Array
	if alertes.is_empty():
		return false
	return true

func test_sans_alerte() -> bool:
	var k: Footprint = _k()
	k.run({"action": "footprint_set", "budget_ram": 100000, "budget_vram": 100000})
	k.run({"action": "footprint_usage", "domaine": "ia", "ram": 100, "vram": 100})
	var r: Dictionary = k.run({"action": "footprint_status"})
	var alertes: Array = r.get("alertes", []) as Array
	if not alertes.is_empty():
		return false
	return true

func test_domaine_manquant() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.run({"action": "footprint_usage", "domaine": "", "ram": 1, "vram": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_valeur_negative() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.run({"action": "footprint_usage", "domaine": "x", "ram": -5, "vram": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_footprintkit/persist.json"
	var k1: Footprint = Footprint.new(chemin_etat, Callable())
	k1.run({"action": "footprint_usage", "domaine": "ia", "ram": 111, "vram": 22})
	var k2: Footprint = Footprint.new(chemin_etat, Callable())
	if not k2.consommation.has("ia"):
		return false
	return true

func test_self_test() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: Footprint = Footprint.new("user://t_footprintkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "footprint_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Footprint = Footprint.new("user://t_footprintkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "footprint_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "footprint_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Footprint = Footprint.new("user://t_footprintkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "footprint_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "footprint_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/footprint.gd" $Footprint
Write-FileUtf8 "tests/footprintkit_test.gd" $FootprintTest

$AllScripts = @($Footprint, $FootprintTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FOOTPRINTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FOOTPRINTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[FOOTPRINTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[FOOTPRINTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[FOOTPRINTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[FOOTPRINTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FOOTPRINTKIT] v1-2 termine : module + test + verification OK - 10 tests"
