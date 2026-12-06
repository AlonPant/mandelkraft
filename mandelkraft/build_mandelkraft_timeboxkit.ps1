# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe timeboxkit
# Module cible : addons/mandelkrafter/ai/core/time_box.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_timeboxkit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 489/500 timeboxkit : TimeBox (UTILITAIRES V2)
# boites de temps : budget de temps declare par tache, alerte de depassement, bilan, complement de budgetguardkit (tours/tokens) par le temps humain.
# TOOLs : timebox_set, timebox_status, timebox_export, timebox_import, aide, reset, version (7 TOOL(s))
# (v1-2) timebox_export / timebox_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : budgetguardkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "timebox_set":
#       var tb_path: String = "res://addons/mandelkrafter/ai/core/time_box.gd"
#       if not ResourceLoader.exists(tb_path):
#           return "ERROR: module timeboxkit absent (executez build_mandelkraft_timeboxkit.ps1)."
#       var tb_inst: RefCounted = load(tb_path).new()
#       var tb_res: Dictionary = tb_inst.call("run", args)
#       if not bool(tb_res.get("ok", false)):
#           return "ERROR: " + String(tb_res.get("error", ""))
#       return "OK: " + String(tb_res.get("resultat", ""))
#   "timebox_status":
#       var tb2_path: String = "res://addons/mandelkrafter/ai/core/time_box.gd"
#       if not ResourceLoader.exists(tb2_path):
#           return "ERROR: module timeboxkit absent (executez build_mandelkraft_timeboxkit.ps1)."
#       var tb2_inst: RefCounted = load(tb2_path).new()
#       var tb2_res: Dictionary = tb2_inst.call("run", args)
#       if not bool(tb2_res.get("ok", false)):
#           return "ERROR: " + String(tb2_res.get("error", ""))
#       return "OK: " + String(tb2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TimeBox = @'
# addons/mandelkrafter/ai/core/time_box.gd - classe TimeBox - Kit 489 timeboxkit - lot 49 - UTILITAIRES V2 - v1-2
# boites de temps : budget par tache (minutes), consomme declare, alerte, bilan.
class_name TimeBox
extends RefCounted

const MARQUEUR: String = "timeboxkit-v1-2"

const BUDGET_DEFAUT: int = 30

var chemin_fichier: String = "user://ia/timeboxkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var boites: Dictionary = {}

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

func _t_timebox_set(args: Dictionary) -> Dictionary:
	## declare ou met a jour une boite : tache, budget (minutes), consomme optionnel.
	var tache: String = str(args.get("tache", ""))
	if tache == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tache manquante"}
	var budget: int = int(args.get("budget", BUDGET_DEFAUT))
	if budget <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "budget doit etre positif"}
	var boite: Dictionary = {"budget": budget, "consomme": int(args.get("consomme", 0))}
	if boites.has(tache) and not args.has("budget"):
		boite["budget"] = int(boites[tache].get("budget", budget))
	boites[tache] = boite
	_sauver()
	return {"ok": true, "resultat": "boite " + tache + " : " + str(boite["consomme"]) + "/" + str(boite["budget"]) + " min", "error": ""}

func _t_timebox_status(args: Dictionary) -> Dictionary:
	## bilan des boites : restant, alerte si consomme >= budget.
	var tache: String = str(args.get("tache", ""))
	var cibles: Array = []
	if tache == "":
		for t: String in boites.keys():
			cibles.append(t)
	elif boites.has(tache):
		cibles.append(tache)
	else:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tache inconnue"}
	var lignes: Array = []
	var alertes: int = 0
	for t: String in cibles:
		var b: Dictionary = boites[t]
		var restant: int = int(b.get("budget", 0)) - int(b.get("consomme", 0))
		var alerte: bool = int(b.get("consomme", 0)) >= int(b.get("budget", 1))
		if alerte:
			alertes += 1
		lignes.append(t + " : " + str(b.get("consomme", 0)) + "/" + str(b.get("budget", 0)) + " min, restant " + str(restant) + (" ALERTE" if alerte else ""))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "alertes": alertes}

const ACTIONS: Array = ["timebox_set", "timebox_status", "timebox_export", "timebox_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"timebox_set": "_t_timebox_set", "timebox_status": "_t_timebox_status", "timebox_export": "_t_timebox_export", "timebox_import": "_t_timebox_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "timeboxkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	boites.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TimeBox v1-2")
	lignes.append("boites : " + str(boites.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_timebox_set({"tache": "tri", "budget": 20, "consomme": 5})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("5/20"):
		echecs += 1
		notes.append("boite attendue")
	var r2: Dictionary = _t_timebox_set({"tache": "x", "budget": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("budget nul accepte")
	var r3: Dictionary = _t_timebox_status({"tache": "inconnue"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("tache inconnue acceptee")
	var rex: Dictionary = _t_timebox_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TimeBox = TimeBox.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "boites": boites, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("boites") and typeof(d["boites"]) == TYPE_DICTIONARY:
		boites = d["boites"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_timebox_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_timebox_import(args: Dictionary) -> Dictionary:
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

$TimeBoxTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_creation(): echecs += 1
	if not test_defaut(): echecs += 1
	if not test_budget_nul(): echecs += 1
	if not test_consome_maj(): echecs += 1
	if not test_alerte_depassement(): echecs += 1
	if not test_bilan_global(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TIMEBOXKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TIMEBOXKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_timeboxkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TimeBox:
	return TimeBox.new("user://t_timeboxkit/etat.json", Callable())

func test_creation() -> bool:
	var k: TimeBox = _k()
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t", "budget": 15})
	if not str(r.get("resultat", "")).contains("0/15"):
		return false
	return true

func test_defaut() -> bool:
	var k: TimeBox = _k()
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t"})
	if not str(r.get("resultat", "")).contains("0/" + str(TimeBox.BUDGET_DEFAUT)):
		return false
	return true

func test_budget_nul() -> bool:
	var k: TimeBox = _k()
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t", "budget": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_consome_maj() -> bool:
	var k: TimeBox = _k()
	k.run({"action": "timebox_set", "tache": "t", "budget": 10})
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t", "consomme": 4})
	if not str(r.get("resultat", "")).contains("4/10"):
		return false
	return true

func test_alerte_depassement() -> bool:
	var k: TimeBox = _k()
	k.run({"action": "timebox_set", "tache": "t", "budget": 10, "consomme": 10})
	var r: Dictionary = k.run({"action": "timebox_status", "tache": "t"})
	if not str(r.get("resultat", "")).contains("ALERTE") or int(r.get("alertes", 0)) != 1:
		return false
	return true

func test_bilan_global() -> bool:
	var k: TimeBox = _k()
	k.run({"action": "timebox_set", "tache": "a", "budget": 10})
	k.run({"action": "timebox_set", "tache": "b", "budget": 20})
	var r: Dictionary = k.run({"action": "timebox_status"})
	if not str(r.get("resultat", "")).contains("a :") or not str(r.get("resultat", "")).contains("b :"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_timeboxkit/persist.json"
	var k1: TimeBox = TimeBox.new(chemin_etat, Callable())
	k1.run({"action": "timebox_set", "tache": "t", "budget": 9})
	var k2: TimeBox = TimeBox.new(chemin_etat, Callable())
	if not k2.boites.has("t"):
		return false
	return true

func test_self_test() -> bool:
	var k: TimeBox = TimeBox.new("user://t_timeboxkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TimeBox = TimeBox.new("user://t_timeboxkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "timebox_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: TimeBox = TimeBox.new("user://t_timeboxkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "timebox_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "timebox_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TimeBox = TimeBox.new("user://t_timeboxkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "timebox_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "timebox_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/time_box.gd" $TimeBox
Write-FileUtf8 "tests/timeboxkit_test.gd" $TimeBoxTest

$AllScripts = @($TimeBox, $TimeBoxTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TIMEBOXKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TIMEBOXKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TIMEBOXKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TIMEBOXKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TIMEBOXKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TIMEBOXKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TIMEBOXKIT] v1-2 termine : module + test + verification OK - 10 tests"
