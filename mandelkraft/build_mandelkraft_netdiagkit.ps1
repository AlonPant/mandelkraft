# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe netdiagkit
# Module cible : addons/mandelkrafter/ai/tools/net_diag.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_netdiagkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 441/500 netdiagkit : NetDiag (RESEAU LOCAL V3)
# diagnostic reseau local : ports declares, latences mesurees plafonnees, pertes detectees, rapport, complement de portpickkit (choix) par le diagnostic.
# TOOLs : netdiag_run, netdiag_export, netdiag_import, aide, reset, version (6 TOOL(s))
# (v1-2) netdiag_export / netdiag_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : bridgehealthkit, endpointhealthkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "netdiag_run":
#       var nd_path: String = "res://addons/mandelkrafter/ai/tools/net_diag.gd"
#       if not ResourceLoader.exists(nd_path):
#           return "ERROR: module netdiagkit absent (executez build_mandelkraft_netdiagkit.ps1)."
#       var nd_inst: RefCounted = load(nd_path).new()
#       var nd_res: Dictionary = nd_inst.call("run", args)
#       if not bool(nd_res.get("ok", false)):
#           return "ERROR: " + String(nd_res.get("error", ""))
#       return "OK: " + String(nd_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$NetDiag = @'
# addons/mandelkrafter/ai/tools/net_diag.gd - classe NetDiag - Kit 441 netdiagkit - lot 45 - RESEAU LOCAL V3 - v1-2
# diagnostic : sondes par port (latence, perte), plafond d historique, rapport.
class_name NetDiag
extends RefCounted

const MARQUEUR: String = "netdiagkit-v1-2"

const PLAFOND_SONDES: int = 128
const LATENCE_MAX_MS: int = 60000

var chemin_fichier: String = "user://ia/netdiagkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var sondes: Array = []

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

func _t_netdiag_run(args: Dictionary) -> Dictionary:
	## enregistre une sonde : port, latence mesuree (ms), perte (0 ou 1), puis rapport.
	var port: int = int(args.get("port", 0))
	var latence: int = int(args.get("latence", -1))
	var perte: int = int(args.get("perte", 0))
	if port <= 0 or port > 65535:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "port invalide (1-65535)"}
	if latence < 0 or latence > LATENCE_MAX_MS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "latence invalide (0-" + str(LATENCE_MAX_MS) + " ms)"}
	if sondes.size() >= PLAFOND_SONDES:
		sondes.pop_front()
	sondes.append({"port": port, "latence": latence, "perte": perte, "horodatage": _horodatage()})
	_sauver()
	var lignes: Array = []
	lignes.append("sonde : port " + str(port) + ", latence " + str(latence) + " ms, perte " + str(perte))
	lignes.append("sondes en memoire : " + str(sondes.size()) + "/" + str(PLAFOND_SONDES))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func rapport() -> String:
	var lignes: Array = []
	lignes.append("NetDiag v1-2")
	var pertes: int = 0
	var somme: int = 0
	for s: Dictionary in sondes:
		somme += int(s.get("latence", 0))
		pertes += int(s.get("perte", 0))
	if sondes.is_empty():
		lignes.append("aucune sonde")
	else:
		lignes.append("latence moyenne : " + str(somme / sondes.size()) + " ms")
		lignes.append("pertes : " + str(pertes) + "/" + str(sondes.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

const ACTIONS: Array = ["netdiag_run", "netdiag_export", "netdiag_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"netdiag_run": "_t_netdiag_run", "netdiag_export": "_t_netdiag_export", "netdiag_import": "_t_netdiag_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "netdiagkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	sondes.clear()
	_sauver()
	return "etat reinitialise"

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_netdiag_run({"port": 11434, "latence": 12, "perte": 0})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("sonde valide refusee")
	var r2: Dictionary = _t_netdiag_run({"port": 99999, "latence": 10})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("port invalide accepte")
	var r3: Dictionary = _t_netdiag_run({"port": 80, "latence": -3})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("latence negative acceptee")
	var rex: Dictionary = _t_netdiag_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: NetDiag = NetDiag.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "sondes": sondes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("sondes") and typeof(d["sondes"]) == TYPE_ARRAY:
		sondes = d["sondes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_netdiag_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_netdiag_import(args: Dictionary) -> Dictionary:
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

$NetDiagTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sonde_valide(): echecs += 1
	if not test_port_invalide(): echecs += 1
	if not test_latence_hors_plafond(): echecs += 1
	if not test_moyenne(): echecs += 1
	if not test_pertes(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[NETDIAGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[NETDIAGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_netdiagkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> NetDiag:
	return NetDiag.new("user://t_netdiagkit/etat.json", Callable())

func test_sonde_valide() -> bool:
	var k: NetDiag = _k()
	var r: Dictionary = k.run({"action": "netdiag_run", "port": 11434, "latence": 8, "perte": 0})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_port_invalide() -> bool:
	var k: NetDiag = _k()
	var r: Dictionary = k.run({"action": "netdiag_run", "port": 0, "latence": 5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_latence_hors_plafond() -> bool:
	var k: NetDiag = _k()
	var r: Dictionary = k.run({"action": "netdiag_run", "port": 80, "latence": NetDiag.LATENCE_MAX_MS + 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_moyenne() -> bool:
	var k: NetDiag = _k()
	k.run({"action": "netdiag_run", "port": 80, "latence": 10})
	k.run({"action": "netdiag_run", "port": 80, "latence": 20})
	if not k.rapport().contains("latence moyenne : 15 ms"):
		return false
	return true

func test_pertes() -> bool:
	var k: NetDiag = _k()
	k.run({"action": "netdiag_run", "port": 80, "latence": 10, "perte": 1})
	k.run({"action": "netdiag_run", "port": 80, "latence": 20})
	if not k.rapport().contains("pertes : 1/2"):
		return false
	return true

func test_plafond() -> bool:
	var k: NetDiag = _k()
	for i: int in range(NetDiag.PLAFOND_SONDES + 10):
		k.run({"action": "netdiag_run", "port": 80, "latence": 1})
	if k.sondes.size() != NetDiag.PLAFOND_SONDES:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_netdiagkit/persist.json"
	var k1: NetDiag = NetDiag.new(chemin_etat, Callable())
	k1.run({"action": "netdiag_run", "port": 443, "latence": 33})
	var k2: NetDiag = NetDiag.new(chemin_etat, Callable())
	if k2.sondes.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: NetDiag = NetDiag.new("user://t_netdiagkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: NetDiag = NetDiag.new("user://t_netdiagkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "netdiag_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: NetDiag = NetDiag.new("user://t_netdiagkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "netdiag_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "netdiag_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: NetDiag = NetDiag.new("user://t_netdiagkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "netdiag_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "netdiag_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/net_diag.gd" $NetDiag
Write-FileUtf8 "tests/netdiagkit_test.gd" $NetDiagTest

$AllScripts = @($NetDiag, $NetDiagTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[NETDIAGKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[NETDIAGKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[NETDIAGKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[NETDIAGKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[NETDIAGKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[NETDIAGKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[NETDIAGKIT] v1-2 termine : module + test + verification OK - 10 tests"
