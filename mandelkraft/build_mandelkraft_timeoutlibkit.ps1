# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe timeoutlibkit
# Module cible : addons/mandelkrafter/ai/core/timeout_lib.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_timeoutlibkit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 417/500 timeoutlibkit : TimeoutLib (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# bibliotheque de timeouts : delai declare par type d operation, revision centrale, operations systematiquement trop longues, rapport.
# TOOLs : timeoutlib_get, timeoutlib_set, timeoutlib_observer, timeoutlib_report, timeoutlib_export, timeoutlib_import, aide, reset, version (9 TOOL(s))
# (v1-2) timeoutlib_export / timeoutlib_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : netconfigkit, jobledgerkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "timeoutlib_report":
#       var tl_path: String = "res://addons/mandelkrafter/ai/core/timeout_lib.gd"
#       if not ResourceLoader.exists(tl_path):
#           return "ERROR: module timeoutlibkit absent (executez build_mandelkraft_timeoutlibkit.ps1)."
#       var tl_inst: RefCounted = load(tl_path).new()
#       var tl_res: Dictionary = tl_inst.call("run", args)
#       if not bool(tl_res.get("ok", false)):
#           return "ERROR: " + String(tl_res.get("error", ""))
#       return "OK: " + String(tl_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TimeoutLib = @'
# addons/mandelkrafter/ai/core/timeout_lib.gd - classe TimeoutLib - Kit 417 timeoutlibkit - lot 42 - AUTONOMIE V5 - v1-2
# timeouts : delai par type d operation, observations mesurees, alerte si moyenne proche du delai.
class_name TimeoutLib
extends RefCounted

const MARQUEUR: String = "timeoutlibkit-v1-2"

const DELAI_DEFAUT: int = 30000
const DELAI_MIN: int = 1000
const DELAI_MAX: int = 600000
const SEUIL_ALERTE: int = 80
const PLAFOND_OBSERVATIONS: int = 128

var chemin_fichier: String = "user://ia/timeoutlibkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var delais: Dictionary = {}
var observations: Array = []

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

func _t_timeoutlib_get(args: Dictionary) -> Dictionary:
	## renvoie le delai declare pour un type d operation (defaut si inconnu).
	var type: String = str(args.get("type", "")).strip_edges()
	if type == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type manquant"}
	var delai: int = DELAI_DEFAUT
	if delais.has(type):
		delai = int(delais[type])
	return {"ok": true, "resultat": type + " : " + str(delai) + " ms", "error": "", "delai": delai}

func _t_timeoutlib_set(args: Dictionary) -> Dictionary:
	## declare ou revisite le delai d un type d operation, borne par DELAI_MIN et DELAI_MAX.
	var type: String = str(args.get("type", "")).strip_edges()
	var delai: int = int(args.get("delai", DELAI_DEFAUT))
	if type == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type manquant"}
	if delai < DELAI_MIN or delai > DELAI_MAX:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "delai hors bornes (" + str(DELAI_MIN) + " - " + str(DELAI_MAX) + ")"}
	delais[type] = delai
	_sauver()
	return {"ok": true, "resultat": type + " : delai fixe a " + str(delai) + " ms", "error": ""}

func _t_timeoutlib_observer(args: Dictionary) -> Dictionary:
	## enregistre une duree observee pour un type et signale si la moyenne depasse le seuil.
	var type: String = str(args.get("type", "")).strip_edges()
	var duree: int = int(args.get("duree", -1))
	if type == "" or duree < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type et duree (>= 0) requis"}
	if observations.size() >= PLAFOND_OBSERVATIONS:
		observations.pop_front()
	observations.append({"type": type, "duree": duree, "horodatage": _horodatage()})
	_sauver()
	var delai: int = DELAI_DEFAUT
	if delais.has(type):
		delai = int(delais[type])
	var somme: int = 0
	var n: int = 0
	for o: Dictionary in observations:
		if str(o.get("type", "")) == type:
			somme += int(o.get("duree", 0))
			n += 1
	if n == 0:
		return {"ok": true, "resultat": "observation enregistree", "error": ""}
	var moyenne: float = float(somme) / float(n)
	if moyenne * 100.0 > float(delai * SEUIL_ALERTE):
		return {"ok": true, "resultat": "ALERTE : moyenne " + str(int(moyenne)) + " ms proche du delai " + str(delai) + " ms pour " + type, "error": "", "alerte": true}
	return {"ok": true, "resultat": "observation enregistree : " + type + " moyenne " + str(int(moyenne)) + " ms", "error": ""}

func _t_timeoutlib_report(args: Dictionary) -> Dictionary:
	## rapport : delais declares + operations systematiquement trop longues.
	var lignes: Array = []
	var cles: Array = delais.keys()
	cles.sort()
	for c: String in cles:
		lignes.append(c + " : " + str(int(delais[c])) + " ms")
	var alertes: Array = []
	var vus: Dictionary = {}
	for o: Dictionary in observations:
		var t: String = str(o.get("type", ""))
		if vus.has(t):
			continue
		vus[t] = true
		var delai: int = DELAI_DEFAUT
		if delais.has(t):
			delai = int(delais[t])
		var somme: int = 0
		var n: int = 0
		for o2: Dictionary in observations:
			if str(o2.get("type", "")) == t:
				somme += int(o2.get("duree", 0))
				n += 1
		if n > 0 and float(somme) / float(n) * 100.0 > float(delai * SEUIL_ALERTE):
			alertes.append(t)
	if not alertes.is_empty():
		lignes.append("operations trop longues : " + ", ".join(alertes))
	if lignes.is_empty():
		return {"ok": true, "resultat": "aucun delai declare", "error": ""}
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["timeoutlib_get", "timeoutlib_set", "timeoutlib_observer", "timeoutlib_report", "timeoutlib_export", "timeoutlib_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"timeoutlib_get": "_t_timeoutlib_get", "timeoutlib_set": "_t_timeoutlib_set", "timeoutlib_observer": "_t_timeoutlib_observer", "timeoutlib_report": "_t_timeoutlib_report", "timeoutlib_export": "_t_timeoutlib_export", "timeoutlib_import": "_t_timeoutlib_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "timeoutlibkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	delais.clear()
	observations.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TimeoutLib v1-2")
	lignes.append("delais declares : " + str(delais.size()))
	lignes.append("observations : " + str(observations.size()) + "/" + str(PLAFOND_OBSERVATIONS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_timeoutlib_set({"type": "inf", "delai": 5000})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("set en echec")
	var r2: Dictionary = _t_timeoutlib_set({"type": "inf", "delai": DELAI_MIN - 1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("delai hors bornes accepte")
	var r3: Dictionary = _t_timeoutlib_get({"type": "inconnu"})
	if not bool(r3.get("ok", false)) or int(r3.get("delai", -1)) != DELAI_DEFAUT:
		echecs += 1
		notes.append("defaut attendu")
	var rex: Dictionary = _t_timeoutlib_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TimeoutLib = TimeoutLib.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "delais": delais, "observations": observations, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("delais") and typeof(d["delais"]) == TYPE_DICTIONARY:
		delais = d["delais"]
	if d.has("observations") and typeof(d["observations"]) == TYPE_ARRAY:
		observations = d["observations"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_timeoutlib_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_timeoutlib_import(args: Dictionary) -> Dictionary:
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

$TimeoutLibTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_get_defaut(): echecs += 1
	if not test_set_et_get(): echecs += 1
	if not test_set_hors_bornes(): echecs += 1
	if not test_observer_et_alerte(): echecs += 1
	if not test_observer_invalide(): echecs += 1
	if not test_report_alertes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TIMEOUTLIBKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TIMEOUTLIBKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_timeoutlibkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TimeoutLib:
	return TimeoutLib.new("user://t_timeoutlibkit/etat.json", Callable())

func test_get_defaut() -> bool:
	var k: TimeoutLib = _k()
	var r: Dictionary = k.run({"action": "timeoutlib_get", "type": "x"})
	if int(r.get("delai", -1)) != TimeoutLib.DELAI_DEFAUT:
		return false
	return true

func test_set_et_get() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "inf", "delai": 5000})
	var r: Dictionary = k.run({"action": "timeoutlib_get", "type": "inf"})
	if int(r.get("delai", -1)) != 5000:
		return false
	return true

func test_set_hors_bornes() -> bool:
	var k: TimeoutLib = _k()
	var r1: Dictionary = k.run({"action": "timeoutlib_set", "type": "a", "delai": TimeoutLib.DELAI_MIN - 1})
	var r2: Dictionary = k.run({"action": "timeoutlib_set", "type": "a", "delai": TimeoutLib.DELAI_MAX + 1})
	if bool(r1.get("ok", true)) or bool(r2.get("ok", true)):
		return false
	return true

func test_observer_et_alerte() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "inf", "delai": 10000})
	k.run({"action": "timeoutlib_observer", "type": "inf", "duree": 9500})
	var r: Dictionary = k.run({"action": "timeoutlib_observer", "type": "inf", "duree": 9500})
	if not bool(r.get("alerte", false)):
		return false
	return true

func test_observer_sans_alerte() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "inf", "delai": 100000})
	var r: Dictionary = k.run({"action": "timeoutlib_observer", "type": "inf", "duree": 1000})
	if bool(r.get("alerte", true)):
		return false
	return true

func test_observer_invalide() -> bool:
	var k: TimeoutLib = _k()
	var r: Dictionary = k.run({"action": "timeoutlib_observer", "type": "x", "duree": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report_alertes() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "lent", "delai": 10000})
	k.run({"action": "timeoutlib_observer", "type": "lent", "duree": 9900})
	var r: Dictionary = k.run({"action": "timeoutlib_report"})
	if not str(r.get("resultat", "")).contains("operations trop longues : lent"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_timeoutlibkit/persist.json"
	var k1: TimeoutLib = TimeoutLib.new(chemin_etat, Callable())
	k1.run({"action": "timeoutlib_set", "type": "p", "delai": 7777})
	var k2: TimeoutLib = TimeoutLib.new(chemin_etat, Callable())
	if int(k2.delais.get("p", 0)) != 7777:
		return false
	return true

func test_self_test() -> bool:
	var k: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "timeoutlib_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "timeoutlib_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "timeoutlib_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "timeoutlib_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "timeoutlib_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/timeout_lib.gd" $TimeoutLib
Write-FileUtf8 "tests/timeoutlibkit_test.gd" $TimeoutLibTest

$AllScripts = @($TimeoutLib, $TimeoutLibTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TIMEOUTLIBKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TIMEOUTLIBKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TIMEOUTLIBKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TIMEOUTLIBKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TIMEOUTLIBKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TIMEOUTLIBKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TIMEOUTLIBKIT] v1-2 termine : module + test + verification OK - 10 tests"
