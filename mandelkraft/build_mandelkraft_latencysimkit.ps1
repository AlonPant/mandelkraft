# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe latencysimkit
# Module cible : addons/mandelkrafter/ai/tools/latency_sim.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_latencysimkit.ps1 - v1-2 - Lot 45 - volet 5
# Monolithe 446/500 latencysimkit : LatencySim (RESEAU LOCAL V3)
# simulateur de latence : delais injectes declares (fixe, variable, coupures), scenarios de test des timeouts et reprises, plafonds, determinisme.
# TOOLs : latencysim_run, latencysim_export, latencysim_import, aide, reset, version (6 TOOL(s))
# (v1-2) latencysim_export / latencysim_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : timeoutlibkit, streamresumekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "latencysim_run":
#       var ls_path: String = "res://addons/mandelkrafter/ai/tools/latency_sim.gd"
#       if not ResourceLoader.exists(ls_path):
#           return "ERROR: module latencysimkit absent (executez build_mandelkraft_latencysimkit.ps1)."
#       var ls_inst: RefCounted = load(ls_path).new()
#       var ls_res: Dictionary = ls_inst.call("run", args)
#       if not bool(ls_res.get("ok", false)):
#           return "ERROR: " + String(ls_res.get("error", ""))
#       return "OK: " + String(ls_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$LatencySim = @'
# addons/mandelkrafter/ai/tools/latency_sim.gd - classe LatencySim - Kit 446 latencysimkit - lot 45 - RESEAU LOCAL V3 - v1-2
# simulation deterministe : delai fixe ou variable (amplitude), coupures declarees, scenarios.
class_name LatencySim
extends RefCounted

const MARQUEUR: String = "latencysimkit-v1-2"

const PLAFOND_ETAPES: int = 64
const DELAI_MAX_MS: int = 600000

var chemin_fichier: String = "user://ia/latencysimkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_resultat: String = ""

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

func _t_latencysim_run(args: Dictionary) -> Dictionary:
	## joue un scenario deterministe : etapes avec delai fixe, variable (base +/- amplitude) ou coupure.
	var etapes: Array = args.get("etapes", [])
	if etapes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "etapes manquantes"}
	if etapes.size() > PLAFOND_ETAPES:
		return {"ok": false, "resultat": "", "error": "trop d etapes (" + str(etapes.size()) + " > " + str(PLAFOND_ETAPES) + ")"}
	var lignes: Array = []
	var total: int = 0
	var coupures: int = 0
	for i: int in range(etapes.size()):
		var e: Dictionary = etapes[i]
		var type: String = str(e.get("type", "fixe"))
		if type == "coupure":
			coupures += 1
			lignes.append(str(i + 1) + ". coupure")
			continue
		var base: int = int(e.get("delai", 0))
		if base < 0 or base > DELAI_MAX_MS:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "delai invalide a l etape " + str(i + 1)}
		var effectif: int = base
		if type == "variable":
			var amplitude: int = int(e.get("amplitude", 0))
			effectif = base + (i * amplitude) % (amplitude + 1) if amplitude > 0 else base
		total += effectif
		lignes.append(str(i + 1) + ". " + type + " " + str(effectif) + " ms")
	dernier_resultat = "total " + str(total) + " ms, " + str(coupures) + " coupure(s)"
	lignes.append(dernier_resultat)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "total": total, "coupures": coupures}

const ACTIONS: Array = ["latencysim_run", "latencysim_export", "latencysim_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"latencysim_run": "_t_latencysim_run", "latencysim_export": "_t_latencysim_export", "latencysim_import": "_t_latencysim_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "latencysimkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_resultat = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("LatencySim v1-2")
	lignes.append("dernier : " + dernier_resultat)
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_latencysim_run({"etapes": [{"type": "fixe", "delai": 100}, {"type": "coupure"}]})
	if not bool(r1.get("ok", false)) or int(r1.get("coupures", 0)) != 1 or int(r1.get("total", 0)) != 100:
		echecs += 1
		notes.append("scenario simple attendu")
	var r2: Dictionary = _t_latencysim_run({"etapes": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("etapes vides acceptees")
	var r3: Dictionary = _t_latencysim_run({"etapes": [{"type": "fixe", "delai": -1}]})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("delai negatif accepte")
	var rex: Dictionary = _t_latencysim_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: LatencySim = LatencySim.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_resultat": dernier_resultat, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_latencysim_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_latencysim_import(args: Dictionary) -> Dictionary:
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

$LatencySimTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_delai_fixe(): echecs += 1
	if not test_coupure(): echecs += 1
	if not test_determinisme(): echecs += 1
	if not test_delai_negatif(): echecs += 1
	if not test_etapes_vides(): echecs += 1
	if not test_total_cumule(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LATENCYSIMKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LATENCYSIMKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_latencysimkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> LatencySim:
	return LatencySim.new("user://t_latencysimkit/etat.json", Callable())

func test_delai_fixe() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 50}]})
	if int(r.get("total", 0)) != 50:
		return false
	return true

func test_coupure() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "coupure"}]})
	if int(r.get("coupures", 0)) != 1:
		return false
	return true

func test_determinisme() -> bool:
	var k: LatencySim = _k()
	var etapes: Array = [{"type": "variable", "delai": 100, "amplitude": 50}, {"type": "variable", "delai": 100, "amplitude": 50}]
	var r1: Dictionary = k.run({"action": "latencysim_run", "etapes": etapes})
	var r2: Dictionary = k.run({"action": "latencysim_run", "etapes": etapes})
	if int(r1.get("total", 0)) != int(r2.get("total", -1)):
		return false
	return true

func test_delai_negatif() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": -5}]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_etapes_vides() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_total_cumule() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 10}, {"type": "fixe", "delai": 20}, {"type": "fixe", "delai": 30}]})
	if int(r.get("total", 0)) != 60:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_latencysimkit/persist.json"
	var k1: LatencySim = LatencySim.new(chemin_etat, Callable())
	k1.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 42}]})
	var k2: LatencySim = LatencySim.new(chemin_etat, Callable())
	if not k2.dernier_resultat.contains("42 ms"):
		return false
	return true

func test_self_test() -> bool:
	var k: LatencySim = LatencySim.new("user://t_latencysimkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: LatencySim = LatencySim.new("user://t_latencysimkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "latencysim_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: LatencySim = LatencySim.new("user://t_latencysimkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "latencysim_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "latencysim_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LatencySim = LatencySim.new("user://t_latencysimkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "latencysim_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "latencysim_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/latency_sim.gd" $LatencySim
Write-FileUtf8 "tests/latencysimkit_test.gd" $LatencySimTest

$AllScripts = @($LatencySim, $LatencySimTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LATENCYSIMKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[LATENCYSIMKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[LATENCYSIMKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[LATENCYSIMKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[LATENCYSIMKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[LATENCYSIMKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LATENCYSIMKIT] v1-2 termine : module + test + verification OK - 10 tests"
