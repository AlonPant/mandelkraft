# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe loadlevellingkit
# Module cible : addons/mandelkrafter/ai/core/load_levelling.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_loadlevellingkit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 410/500 loadlevellingkit : LoadLevelling (MEMOIRE V5 - NIVELLEMENT)
# TOOLs : loadlevelling_plan, loadlevelling_execute, loadlevelling_tendance, loadlevelling_status, loadlevelling_reset_fenetre, loadlevelling_export, loadlevelling_import, aide, reset, version (11 TOOL(s))
# (v1-2) loadlevelling_tendance / loadlevelling_export / loadlevelling_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : cronkit, iobudgetkit, powermodekit, peakguardkit (evolutions).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "loadlevelling_status":
#       var ll_path: String = "res://addons/mandelkrafter/ai/core/load_levelling.gd"
#       if not ResourceLoader.exists(ll_path):
#           return "ERROR: module loadlevellingkit absent (executez build_mandelkraft_loadlevellingkit.ps1)."
#       var ll: RefCounted = load(ll_path).new()
#       var ll_res: Dictionary = ll.call("run", args)
#       if not bool(ll_res.get("ok", false)):
#           return "ERROR: " + String(ll_res.get("error", ""))
#       return "OK: " + String(ll_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$LoadLevelling = @'
# addons/mandelkrafter/ai/core/load_levelling.gd - classe LoadLevelling - Kit 410 loadlevellingkit - lot 41 - MEMOIRE V5 - NIVELLEMENT - v1-2
# nivellement de charge : plan d etalement des grosses operations dans
# le temps (fenetres declarees, debit maximal), respect du plan,
# rapport d ecart, complement de peakguardkit (reaction) par la
# planification. Horloge injectable.
class_name LoadLevelling
extends RefCounted

const MARQUEUR: String = "loadlevellingkit-v1-2"

const DEBIT_DEFAUT: int = 1000
const DEBIT_MAX: int = 100000
const PLAFOND_FENETRES: int = 32
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/loadlevellingkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var fenetres: Dictionary = {}
var executions: Array = []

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

func _t_loadlevelling_plan(args: Dictionary) -> Dictionary:
	var nom: String = str(args.get("nom", "")).strip_edges()
	var debit: int = clampi(int(args.get("debit", DEBIT_DEFAUT)), 1, DEBIT_MAX)
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom de fenetre manquant"}
	if not fenetres.has(nom) and fenetres.size() >= PLAFOND_FENETRES:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond de fenetres atteint"}
	fenetres[nom] = {"debit": debit, "consomme": 0}
	_journaliser("plan", nom)
	_sauver()
	return {"ok": true, "resultat": "fenetre declaree : " + nom + " - debit " + str(debit), "error": ""}

func _t_loadlevelling_execute(args: Dictionary) -> Dictionary:
	var nom: String = str(args.get("nom", "")).strip_edges()
	var cout: int = int(args.get("cout", 0))
	if not fenetres.has(nom):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fenetre inconnue : " + nom}
	if cout <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cout invalide"}
	var f: Dictionary = fenetres[nom]
	var debit: int = int(f.get("debit", DEBIT_DEFAUT))
	var consomme_avant: int = int(f.get("consomme", 0))
	var accepte: bool = consomme_avant + cout <= debit
	if accepte:
		f["consomme"] = consomme_avant + cout
	executions.append({"fenetre": nom, "cout": cout, "accepte": accepte, "horodatage": _horodatage()})
	while executions.size() > PLAFOND_JOURNAL:
		executions.pop_front()
	_journaliser("execute", nom)
	_sauver()
	if accepte:
		return {"ok": true, "resultat": "operation planifiee : " + nom + " - cout " + str(cout), "error": "", "accepte": true}
	stats["refus"] = int(stats["refus"]) + 1
	return {"ok": false, "resultat": "", "error": "debit de la fenetre depasse : " + nom + " (" + str(consomme_avant) + "+" + str(cout) + " > " + str(debit) + ")", "accepte": false}

func _t_loadlevelling_status(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	var ecarts: int = 0
	for nom: String in fenetres.keys():
		var f: Dictionary = fenetres[nom]
		var debit: int = int(f.get("debit", 0))
		var consomme: int = int(f.get("consomme", 0))
		if consomme > debit:
			ecarts += 1
		lignes.append(nom + " : " + str(consomme) + "/" + str(debit))
	var texte: String = "fenetres : " + str(fenetres.size()) + " - ecarts : " + str(ecarts)
	if not lignes.is_empty():
		texte += " - " + ", ".join(lignes)
	return {"ok": true, "resultat": texte, "error": "", "ecarts": ecarts}

func _t_loadlevelling_reset_fenetre(args: Dictionary) -> Dictionary:
	var nom: String = str(args.get("nom", "")).strip_edges()
	if not fenetres.has(nom):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fenetre inconnue : " + nom}
	(fenetres[nom] as Dictionary)["consomme"] = 0
	_sauver()
	return {"ok": true, "resultat": "compteur remis a zero : " + nom, "error": ""}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_loadlevelling_tendance(args: Dictionary) -> Dictionary:
	## compare le cout moyen des executions : 1ere moitie vs 2e moitie de la serie.
	if executions.size() < 4:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 4 executions requises (actuelles : " + str(executions.size()) + ")"}
	var moitie: int = executions.size() / 2
	var somme_1: int = 0
	var somme_2: int = 0
	for i: int in range(moitie):
		somme_1 += int((executions[i] as Dictionary).get("cout", 0))
		somme_2 += int((executions[executions.size() - 1 - i] as Dictionary).get("cout", 0))
	var moyenne_1: float = float(somme_1) / float(moitie)
	var moyenne_2: float = float(somme_2) / float(moitie)
	var ecart: float = moyenne_2 - moyenne_1
	var texte: String = "tendance des executions : 1ere moitie " + str(snappedf(moyenne_1, 0.1)) + " vs 2e moitie " + str(snappedf(moyenne_2, 0.1)) + " (" + ("+" if ecart >= 0.0 else "") + str(snappedf(ecart, 0.1)) + ")"
	return {"ok": true, "resultat": texte, "error": "", "ecart": snappedf(ecart, 0.1)}

func _t_loadlevelling_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_loadlevelling_import(args: Dictionary) -> Dictionary:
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
	return {"marqueur": MARQUEUR, "fenetres": fenetres, "entrees": entrees, "executions": executions}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("fenetres") and typeof(d["fenetres"]) == TYPE_DICTIONARY:
		fenetres = d["fenetres"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("executions") and typeof(d["executions"]) == TYPE_ARRAY:
		executions = d["executions"]
	return true
const ACTIONS: Array = ["loadlevelling_plan", "loadlevelling_execute", "loadlevelling_tendance", "loadlevelling_status", "loadlevelling_reset_fenetre", "loadlevelling_export", "loadlevelling_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"loadlevelling_plan": "_t_loadlevelling_plan", "loadlevelling_execute": "_t_loadlevelling_execute", "loadlevelling_tendance": "_t_loadlevelling_tendance", "loadlevelling_status": "_t_loadlevelling_status", "loadlevelling_reset_fenetre": "_t_loadlevelling_reset_fenetre", "loadlevelling_export": "_t_loadlevelling_export", "loadlevelling_import": "_t_loadlevelling_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "loadlevellingkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	fenetres.clear()
	executions.clear()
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
	lignes.append("LoadLevelling v1-2")
	lignes.append("config : " + str(config))
	lignes.append("fenetres : " + str(fenetres.size()) + "/" + str(PLAFOND_FENETRES))
	lignes.append("executions journalisees : " + str(executions.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("plan en echec")
	var r2: Dictionary = run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 200})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("depassement de debit accepte")
	var rex: Dictionary = run({"action": "loadlevelling_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: LoadLevelling = LoadLevelling.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 4, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(4 - echecs) + "/4 tests reussis"}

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

$LoadLevellingTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_plan(): echecs += 1
	if not test_execute_dans_debit(): echecs += 1
	if not test_depassement_debit(): echecs += 1
	if not test_fenetre_inconnue(): echecs += 1
	if not test_cout_invalide(): echecs += 1
	if not test_reset_fenetre(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LOADLEVELLINGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LOADLEVELLINGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_loadlevellingkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> LoadLevelling:
	return LoadLevelling.new("user://t_loadlevellingkit/etat.json", Callable())

func test_plan() -> bool:
	var k: LoadLevelling = _k()
	var r: Dictionary = k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 500})
	if not bool(r.get("ok", false)):
		return false
	if k.fenetres.size() != 1:
		return false
	return true

func test_execute_dans_debit() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 500})
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 300})
	if not bool(r.get("ok", false)):
		return false
	if int((k.fenetres["nuit"] as Dictionary).get("consomme", -1)) != 300:
		return false
	return true

func test_depassement_debit() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 200})
	if bool(r.get("ok", true)):
		return false
	return true

func test_fenetre_inconnue() -> bool:
	var k: LoadLevelling = _k()
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "zz", "cout": 10})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cout_invalide() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reset_fenetre() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 50})
	var r: Dictionary = k.run({"action": "loadlevelling_reset_fenetre", "nom": "nuit"})
	if not bool(r.get("ok", false)):
		return false
	if int((k.fenetres["nuit"] as Dictionary).get("consomme", -1)) != 0:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_loadlevellingkit/persist.json"
	var k1: LoadLevelling = LoadLevelling.new(chemin_etat, Callable())
	k1.run({"action": "loadlevelling_plan", "nom": "p", "debit": 42})
	var k2: LoadLevelling = LoadLevelling.new(chemin_etat, Callable())
	if not k2.fenetres.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: LoadLevelling = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: LoadLevelling = LoadLevelling.new("user://t_loadlevellingkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "loadlevelling_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: LoadLevelling = LoadLevelling.new("user://t_loadlevellingkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "loadlevelling_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "loadlevelling_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LoadLevelling = LoadLevelling.new("user://t_loadlevellingkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "loadlevelling_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "loadlevelling_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/load_levelling.gd" $LoadLevelling
Write-FileUtf8 "tests/loadlevellingkit_test.gd" $LoadLevellingTest

$AllScripts = @($LoadLevelling, $LoadLevellingTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LOADLEVELLINGKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[LOADLEVELLINGKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[LOADLEVELLINGKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[LOADLEVELLINGKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[LOADLEVELLINGKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[LOADLEVELLINGKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LOADLEVELLINGKIT] v1-2 termine : module + test + verification OK - 10 tests"
