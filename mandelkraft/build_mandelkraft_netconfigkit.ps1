# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe netconfigkit
# Module cible : addons/mandelkrafter/ai/core/net_config.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_netconfigkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 447/500 netconfigkit : NetConfig (RESEAU LOCAL V3)
# configuration reseau centralisee : endpoints, ports, timeouts, delais declares en un seul endroit, validation, distribution aux modules, plafonds.
# TOOLs : netconfig_get, netconfig_set, netconfig_validate, netconfig_export, netconfig_import, aide, reset, version (8 TOOL(s))
# (v1-2) netconfig_export / netconfig_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : portpickkit, timeoutlibkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "netconfig_validate":
#       var nc_path: String = "res://addons/mandelkrafter/ai/core/net_config.gd"
#       if not ResourceLoader.exists(nc_path):
#           return "ERROR: module netconfigkit absent (executez build_mandelkraft_netconfigkit.ps1)."
#       var nc_inst: RefCounted = load(nc_path).new()
#       var nc_res: Dictionary = nc_inst.call("run", args)
#       if not bool(nc_res.get("ok", false)):
#           return "ERROR: " + String(nc_res.get("error", ""))
#       return "OK: " + String(nc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$NetConfig = @'
# addons/mandelkrafter/ai/core/net_config.gd - classe NetConfig - Kit 447 netconfigkit - lot 45 - RESEAU LOCAL V3 - v1-2
# configuration centralisee : cles reseau, validation (endpoint non vide, port 1-65535, timeout > 0).
class_name NetConfig
extends RefCounted

const MARQUEUR: String = "netconfigkit-v1-2"

const PLAFOND_CLES: int = 64
const CLES_VALIDES: Array = ["endpoint", "port", "timeout_ms", "delai_reprise_ms"]

var chemin_fichier: String = "user://ia/netconfigkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var valeurs: Dictionary = {}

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

func _t_netconfig_get(args: Dictionary) -> Dictionary:
	## lit une cle de configuration reseau.
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle manquante"}
	if not valeurs.has(cle):
		return {"ok": false, "resultat": "", "error": "cle non configuree : " + cle}
	return {"ok": true, "resultat": cle + " = " + str(valeurs[cle]), "error": "", "valeur": valeurs[cle]}

func _t_netconfig_set(args: Dictionary) -> Dictionary:
	## ecrit une cle de configuration reseau (cle valide requise, valeur validee).
	var cle: String = str(args.get("cle", "")).strip_edges()
	if not CLES_VALIDES.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle invalide : " + cle + " (valides : " + ", ".join(CLES_VALIDES) + ")"}
	if valeurs.size() >= PLAFOND_CLES and not valeurs.has(cle):
		return {"ok": false, "resultat": "", "error": "plafond cles atteint"}
	if cle == "endpoint":
		var v: String = str(args.get("valeur", "")).strip_edges()
		if v == "" or not v.begins_with("http"):
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "endpoint invalide (http... requis)"}
		valeurs[cle] = v
		_sauver()
		return {"ok": true, "resultat": "endpoint = " + v, "error": ""}
	var n: int = int(args.get("valeur", -1))
	if cle == "port" and (n <= 0 or n > 65535):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "port invalide (1-65535)"}
	if (cle == "timeout_ms" or cle == "delai_reprise_ms") and n <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": cle + " doit etre > 0"}
	valeurs[cle] = n
	_sauver()
	return {"ok": true, "resultat": cle + " = " + str(n), "error": ""}

func _t_netconfig_validate(args: Dictionary) -> Dictionary:
	## valide l ensemble de la configuration declaree.
	var manquants: Array = []
	for c: String in CLES_VALIDES:
		if not valeurs.has(c):
			manquants.append(c)
	if not manquants.is_empty():
		return {"ok": true, "resultat": "incomplet : manquants " + ", ".join(manquants), "error": "", "valide": false}
	return {"ok": true, "resultat": "configuration complete et validee (" + str(valeurs.size()) + " cles)", "error": "", "valide": true}

const ACTIONS: Array = ["netconfig_get", "netconfig_set", "netconfig_validate", "netconfig_export", "netconfig_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"netconfig_get": "_t_netconfig_get", "netconfig_set": "_t_netconfig_set", "netconfig_validate": "_t_netconfig_validate", "netconfig_export": "_t_netconfig_export", "netconfig_import": "_t_netconfig_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "netconfigkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	valeurs.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("NetConfig v1-2")
	lignes.append("cles : " + str(valeurs.size()) + "/" + str(PLAFOND_CLES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_netconfig_set({"cle": "port", "valeur": 11434})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("set port en echec")
	var r2: Dictionary = _t_netconfig_set({"cle": "port", "valeur": 99999})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("port invalide accepte")
	var r3: Dictionary = _t_netconfig_get({"cle": "port"})
	if not bool(r3.get("ok", false)) or int(r3.get("valeur", 0)) != 11434:
		echecs += 1
		notes.append("get port attendu")
	var rex: Dictionary = _t_netconfig_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: NetConfig = NetConfig.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "valeurs": valeurs, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("valeurs") and typeof(d["valeurs"]) == TYPE_DICTIONARY:
		valeurs = d["valeurs"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_netconfig_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_netconfig_import(args: Dictionary) -> Dictionary:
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

$NetConfigTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_get(): echecs += 1
	if not test_cle_invalide(): echecs += 1
	if not test_port_hors_plage(): echecs += 1
	if not test_endpoint_invalide(): echecs += 1
	if not test_get_non_configuree(): echecs += 1
	if not test_validate_incomplet(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[NETCONFIGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[NETCONFIGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_netconfigkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> NetConfig:
	return NetConfig.new("user://t_netconfigkit/etat.json", Callable())

func test_set_get() -> bool:
	var k: NetConfig = _k()
	k.run({"action": "netconfig_set", "cle": "timeout_ms", "valeur": 30000})
	var r: Dictionary = k.run({"action": "netconfig_get", "cle": "timeout_ms"})
	if int(r.get("valeur", 0)) != 30000:
		return false
	return true

func test_cle_invalide() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_set", "cle": "magie", "valeur": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_port_hors_plage() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_set", "cle": "port", "valeur": 70000})
	if bool(r.get("ok", true)):
		return false
	return true

func test_endpoint_invalide() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_set", "cle": "endpoint", "valeur": "ftp://x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_get_non_configuree() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_get", "cle": "port"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_validate_incomplet() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_validate"})
	if bool(r.get("valide", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_netconfigkit/persist.json"
	var k1: NetConfig = NetConfig.new(chemin_etat, Callable())
	k1.run({"action": "netconfig_set", "cle": "port", "valeur": 8080})
	var k2: NetConfig = NetConfig.new(chemin_etat, Callable())
	if int(k2.valeurs.get("port", 0)) != 8080:
		return false
	return true

func test_self_test() -> bool:
	var k: NetConfig = NetConfig.new("user://t_netconfigkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: NetConfig = NetConfig.new("user://t_netconfigkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "netconfig_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: NetConfig = NetConfig.new("user://t_netconfigkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "netconfig_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "netconfig_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: NetConfig = NetConfig.new("user://t_netconfigkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "netconfig_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "netconfig_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/net_config.gd" $NetConfig
Write-FileUtf8 "tests/netconfigkit_test.gd" $NetConfigTest

$AllScripts = @($NetConfig, $NetConfigTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[NETCONFIGKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[NETCONFIGKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[NETCONFIGKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[NETCONFIGKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[NETCONFIGKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[NETCONFIGKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[NETCONFIGKIT] v1-2 termine : module + test + verification OK - 10 tests"
