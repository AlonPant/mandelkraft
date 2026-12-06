# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe fshealthkit
# Module cible : addons/mandelkrafter/ai/tools/fs_health.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_fshealthkit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 460/500 fshealthkit : FsHealth (FICHIERS ET ARBORESCENCE V3)
# sante du systeme de fichiers : espace libre par volume, erreurs de lecture, temps d acces plafonnes, rapport, lecture seule.
# TOOLs : fshealth_check, fshealth_export, fshealth_import, aide, reset, version (6 TOOL(s))
# (v1-2) fshealth_export / fshealth_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : netdiagkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "fshealth_check":
#       var fh_path: String = "res://addons/mandelkrafter/ai/tools/fs_health.gd"
#       if not ResourceLoader.exists(fh_path):
#           return "ERROR: module fshealthkit absent (executez build_mandelkraft_fshealthkit.ps1)."
#       var fh_inst: RefCounted = load(fh_path).new()
#       var fh_res: Dictionary = fh_inst.call("run", args)
#       if not bool(fh_res.get("ok", false)):
#           return "ERROR: " + String(fh_res.get("error", ""))
#       return "OK: " + String(fh_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FsHealth = @'
# addons/mandelkrafter/ai/tools/fs_health.gd - classe FsHealth - Kit 460 fshealthkit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# sante : volumes declares (libre, total), erreurs de lecture, temps d acces plafonnes, lecture seule.
class_name FsHealth
extends RefCounted

const MARQUEUR: String = "fshealthkit-v1-2"

const PLAFOND_MS: int = 5000
const SEUIL_LIBRE: int = 100

var chemin_fichier: String = "user://ia/fshealthkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_rapport: String = ""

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

func _t_fshealth_check(args: Dictionary) -> Dictionary:
	## verifie des volumes declares : volume -> {libre: Mo, total: Mo, erreurs: n, acces_ms: n}.
	var volumes: Dictionary = args.get("volumes", {})
	if volumes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "volumes manquants"}
	var alertes: Array = []
	var lignes: Array = []
	for v: String in volumes:
		var d: Dictionary = volumes[v]
		var libre: int = int(d.get("libre", 0))
		var total: int = int(d.get("total", 0))
		var erreurs: int = int(d.get("erreurs", 0))
		var acces: int = int(d.get("acces_ms", 0))
		var ligne: String = v + " : libre " + str(libre) + "/" + str(total) + " Mo"
		if total > 0 and libre * 100 / total < 10:
			alertes.append(v + " : espace libre < 10%")
		if erreurs > 0:
			alertes.append(v + " : " + str(erreurs) + " erreur(s) de lecture")
		if acces > PLAFOND_MS:
			alertes.append(v + " : temps d acces " + str(acces) + " ms > " + str(PLAFOND_MS) + " ms")
		lignes.append(ligne)
	var res: Array = []
	res.append("volumes : " + str(volumes.size()))
	for l: String in lignes:
		res.append(l)
	res.append("alertes : " + str(alertes.size()))
	for a: String in alertes:
		res.append(a)
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "alertes": alertes}

const ACTIONS: Array = ["fshealth_check", "fshealth_export", "fshealth_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"fshealth_check": "_t_fshealth_check", "fshealth_export": "_t_fshealth_export", "fshealth_import": "_t_fshealth_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "fshealthkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FsHealth v1-2")
	lignes.append("plafond acces : " + str(PLAFOND_MS) + " ms")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_fshealth_check({"volumes": {"c": {"libre": 50, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if not bool(r1.get("ok", false)) or int(r1.get("alertes", []).size()) != 1:
		echecs += 1
		notes.append("alerte espace attendue")
	var r2: Dictionary = _t_fshealth_check({"volumes": {}})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("check vide accepte")
	var r3: Dictionary = _t_fshealth_check({"volumes": {"d": {"libre": 500, "total": 1000, "erreurs": 2, "acces_ms": 9000}}})
	if not bool(r3.get("ok", false)) or int(r3.get("alertes", []).size()) != 2:
		echecs += 1
		notes.append("2 alertes attendues")
	var rex: Dictionary = _t_fshealth_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FsHealth = FsHealth.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_fshealth_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_fshealth_import(args: Dictionary) -> Dictionary:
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

$FsHealthTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_volume_sain(): echecs += 1
	if not test_espace_faible(): echecs += 1
	if not test_erreurs_lecture(): echecs += 1
	if not test_acces_plafond(): echecs += 1
	if not test_check_vide(): echecs += 1
	if not test_plusieurs_volumes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FSHEALTHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FSHEALTHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_fshealthkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FsHealth:
	return FsHealth.new("user://t_fshealthkit/etat.json", Callable())

func test_volume_sain() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if int(r.get("alertes", []).size()) != 0:
		return false
	return true

func test_espace_faible() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 50, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if not str(str(r.get("resultat", ""))).contains("espace libre < 10%"):
		return false
	return true

func test_erreurs_lecture() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 3, "acces_ms": 10}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_acces_plafond() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 6000}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_check_vide() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plusieurs_volumes() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 10}, "d": {"libre": 10, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if not str(r.get("resultat", "")).contains("volumes : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_fshealthkit/persist.json"
	var k1: FsHealth = FsHealth.new(chemin_etat, Callable())
	k1.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	var k2: FsHealth = FsHealth.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: FsHealth = FsHealth.new("user://t_fshealthkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FsHealth = FsHealth.new("user://t_fshealthkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "fshealth_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FsHealth = FsHealth.new("user://t_fshealthkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "fshealth_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "fshealth_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FsHealth = FsHealth.new("user://t_fshealthkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "fshealth_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "fshealth_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/fs_health.gd" $FsHealth
Write-FileUtf8 "tests/fshealthkit_test.gd" $FsHealthTest

$AllScripts = @($FsHealth, $FsHealthTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FSHEALTHKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FSHEALTHKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[FSHEALTHKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[FSHEALTHKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[FSHEALTHKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[FSHEALTHKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FSHEALTHKIT] v1-2 termine : module + test + verification OK - 10 tests"
