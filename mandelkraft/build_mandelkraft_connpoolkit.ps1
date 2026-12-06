# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe connpoolkit
# Module cible : addons/mandelkrafter/ai/net/conn_pool.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_connpoolkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 449/500 connpoolkit : ConnPool (RESEAU LOCAL V3)
# pool de connexions : HTTPClient reutilisables plafonnes par hote, sante des connexions, statistiques, complement de connpool pour reduire les couts d etablissement.
# TOOLs : connpool_stats, connpool_set, connpool_export, connpool_import, aide, reset, version (7 TOOL(s))
# (v1-2) connpool_export / connpool_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : objpoolkit, providerpoolkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "connpool_stats":
#       var cp_path: String = "res://addons/mandelkrafter/ai/net/conn_pool.gd"
#       if not ResourceLoader.exists(cp_path):
#           return "ERROR: module connpoolkit absent (executez build_mandelkraft_connpoolkit.ps1)."
#       var cp_inst: RefCounted = load(cp_path).new()
#       var cp_res: Dictionary = cp_inst.call("run", args)
#       if not bool(cp_res.get("ok", false)):
#           return "ERROR: " + String(cp_res.get("error", ""))
#       return "OK: " + String(cp_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ConnPool = @'
# addons/mandelkrafter/ai/net/conn_pool.gd - classe ConnPool - Kit 449 connpoolkit - lot 45 - RESEAU LOCAL V3 - v1-2
# pool : connexions par hote (plafond), acquisitions, creations evitees, stats.
class_name ConnPool
extends RefCounted

const MARQUEUR: String = "connpoolkit-v1-2"

const PLAFOND_PAR_HOTE: int = 4

var chemin_fichier: String = "user://ia/connpoolkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var pool: Dictionary = {}
var acquisitions: int = 0
var creations: int = 0
var refus_pool: int = 0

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

func _t_connpool_set(args: Dictionary) -> Dictionary:
	## configure le plafond de connexions par hote (1-16).
	var plafond: int = int(args.get("plafond", 0))
	if plafond < 1 or plafond > 16:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond invalide (1-16)"}
	config["plafond_par_hote"] = plafond
	_sauver()
	return {"ok": true, "resultat": "plafond par hote : " + str(plafond), "error": ""}

func _t_connpool_stats(args: Dictionary) -> Dictionary:
	## statistiques du pool : hotes, connexions actives, acquisitions, creations evitees.
	var actives: int = 0
	for h: String in pool:
		actives += int(pool[h])
	var evitees: int = acquisitions - creations
	var lignes: Array = []
	lignes.append("hotes : " + str(pool.size()))
	lignes.append("connexions actives : " + str(actives))
	lignes.append("acquisitions : " + str(acquisitions))
	lignes.append("creations : " + str(creations) + " (evitees : " + str(evitees) + ")")
	lignes.append("refus : " + str(refus_pool))
	var plafond: int = int(config.get("plafond_par_hote", PLAFOND_PAR_HOTE))
	lignes.append("plafond par hote : " + str(plafond))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func acquisition(hote: String) -> Dictionary:
	## API d instrumentation : acquire une connexion du pool (factice pour tests).
	if hote == "":
		refus_pool += 1
		return {"ok": false}
	var plafond: int = int(config.get("plafond_par_hote", PLAFOND_PAR_HOTE))
	var actuelles: int = int(pool.get(hote, 0))
	acquisitions += 1
	if actuelles >= plafond:
		refus_pool += 1
		return {"ok": false, "error": "plafond atteint pour " + hote}
	if actuelles > 0:
		pool[hote] = actuelles
	else:
		pool[hote] = 1
		creations += 1
	_sauver()
	return {"ok": true}

const ACTIONS: Array = ["connpool_stats", "connpool_set", "connpool_export", "connpool_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"connpool_stats": "_t_connpool_stats", "connpool_set": "_t_connpool_set", "connpool_export": "_t_connpool_export", "connpool_import": "_t_connpool_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "connpoolkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	pool.clear()
	acquisitions = 0
	creations = 0
	refus_pool = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ConnPool v1-2")
	lignes.append("hotes : " + str(pool.size()))
	lignes.append("acquisitions : " + str(acquisitions))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_connpool_set({"plafond": 2})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("set plafond en echec")
	var r2: Dictionary = _t_connpool_set({"plafond": 0})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("plafond nul accepte")
	var r3: Dictionary = _t_connpool_stats({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("stats en echec")
	var rex: Dictionary = _t_connpool_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ConnPool = ConnPool.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "pool": pool, "acquisitions": acquisitions, "creations": creations, "refus_pool": refus_pool, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("pool") and typeof(d["pool"]) == TYPE_DICTIONARY:
		pool = d["pool"]
	if d.has("acquisitions") and typeof(d["acquisitions"]) == TYPE_INT:
		acquisitions = int(d["acquisitions"])
	if d.has("creations") and typeof(d["creations"]) == TYPE_INT:
		creations = int(d["creations"])
	if d.has("refus_pool") and typeof(d["refus_pool"]) == TYPE_INT:
		refus_pool = int(d["refus_pool"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_connpool_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_connpool_import(args: Dictionary) -> Dictionary:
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

$ConnPoolTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_plafond(): echecs += 1
	if not test_plafond_invalide(): echecs += 1
	if not test_acquisition_creation(): echecs += 1
	if not test_plafond_par_hote(): echecs += 1
	if not test_hote_vide(): echecs += 1
	if not test_stats(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CONNPOOLKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CONNPOOLKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_connpoolkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ConnPool:
	return ConnPool.new("user://t_connpoolkit/etat.json", Callable())

func test_set_plafond() -> bool:
	var k: ConnPool = _k()
	var r: Dictionary = k.run({"action": "connpool_set", "plafond": 3})
	if not str(r.get("resultat", "")).contains("plafond par hote : 3"):
		return false
	return true

func test_plafond_invalide() -> bool:
	var k: ConnPool = _k()
	var r: Dictionary = k.run({"action": "connpool_set", "plafond": 20})
	if bool(r.get("ok", true)):
		return false
	return true

func test_acquisition_creation() -> bool:
	var k: ConnPool = _k()
	k.acquisition("h1")
	if int(k.pool.get("h1", 0)) != 1 or k.creations != 1:
		return false
	return true

func test_plafond_par_hote() -> bool:
	var k: ConnPool = _k()
	k.run({"action": "connpool_set", "plafond": 1})
	var a: Dictionary = k.acquisition("h1")
	var b: Dictionary = k.acquisition("h1")
	if bool(a.get("ok", false)) or bool(b.get("ok", true)):
		return false
	return true

func test_hote_vide() -> bool:
	var k: ConnPool = _k()
	var r: Dictionary = k.acquisition("")
	if bool(r.get("ok", true)):
		return false
	return true

func test_stats() -> bool:
	var k: ConnPool = _k()
	k.acquisition("h1")
	k.acquisition("h1")
	var r: Dictionary = k.run({"action": "connpool_stats"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("acquisitions : 2") or not texte.contains("creations : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_connpoolkit/persist.json"
	var k1: ConnPool = ConnPool.new(chemin_etat, Callable())
	k1.acquisition("h1")
	var k2: ConnPool = ConnPool.new(chemin_etat, Callable())
	if int(k2.pool.get("h1", 0)) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ConnPool = ConnPool.new("user://t_connpoolkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ConnPool = ConnPool.new("user://t_connpoolkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "connpool_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ConnPool = ConnPool.new("user://t_connpoolkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "connpool_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "connpool_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ConnPool = ConnPool.new("user://t_connpoolkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "connpool_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "connpool_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/net/conn_pool.gd" $ConnPool
Write-FileUtf8 "tests/connpoolkit_test.gd" $ConnPoolTest

$AllScripts = @($ConnPool, $ConnPoolTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CONNPOOLKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[CONNPOOLKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[CONNPOOLKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[CONNPOOLKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[CONNPOOLKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[CONNPOOLKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CONNPOOLKIT] v1-2 termine : module + test + verification OK - 10 tests"
