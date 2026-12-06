# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe gcpressurekit
# Module cible : addons/mandelkrafter/ai/core/gc_pressure.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_gcpressurekit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 409/500 gcpressurekit : GcPressure (MEMOIRE V5 - PRESSION DE COLLECTE)
# TOOLs : gcpressure_record, gcpressure_report, gcpressure_tendance, gcpressure_set, gcpressure_export, gcpressure_import, aide, reset, version (9 TOOL(s))
# (v1-2) gcpressure_tendance / gcpressure_set / gcpressure_export / gcpressure_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : gcadvisorkit, slabkit, allocwatchkit, memreportkit (evolutions).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "gcpressure_report":
#       var gp_path: String = "res://addons/mandelkrafter/ai/core/gc_pressure.gd"
#       if not ResourceLoader.exists(gp_path):
#           return "ERROR: module gcpressurekit absent (executez build_mandelkraft_gcpressurekit.ps1)."
#       var gp: RefCounted = load(gp_path).new()
#       var gp_res: Dictionary = gp.call("run", args)
#       if not bool(gp_res.get("ok", false)):
#           return "ERROR: " + String(gp_res.get("error", ""))
#       return "OK: " + String(gp_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$GcPressure = @'
# addons/mandelkrafter/ai/core/gc_pressure.gd - classe GcPressure - Kit 409 gcpressurekit - lot 41 - MEMOIRE V5 - PRESSION DE COLLECTE - v1-2
# pression de collecte : frequence et cout des collectes mesures,
# correlation avec les sites chauds (allocwatchkit), recommandations
# de reduction, rapport, plafonds.
class_name GcPressure
extends RefCounted

const MARQUEUR: String = "gcpressurekit-v1-2"

const PLAFOND_MESURES: int = 256
const PLAFOND_SITES: int = 32
const FREQUENCE_ALERTE: int = 20
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/gcpressurekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var mesures: Array = []
var sites: Dictionary = {}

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

func _t_gcpressure_record(args: Dictionary) -> Dictionary:
	var site: String = str(args.get("site", "")).strip_edges()
	var duree_ms: int = int(args.get("duree_ms", 0))
	if site == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "site manquant"}
	if duree_ms < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "duree negative refusee"}
	if mesures.size() >= PLAFOND_MESURES:
		mesures.pop_front()
	mesures.append({"site": site, "duree_ms": duree_ms, "horodatage": _horodatage()})
	sites[site] = int(sites.get(site, 0)) + 1
	if sites.size() > PLAFOND_SITES:
		var plus_ancien: String = str(sites.keys()[0])
		sites.erase(plus_ancien)
	_journaliser("record", site)
	_sauver()
	return {"ok": true, "resultat": "collecte enregistree : " + site + " - " + str(duree_ms) + " ms", "error": ""}

func _t_gcpressure_report(args: Dictionary) -> Dictionary:
	var total: int = mesures.size()
	if total == 0:
		return {"ok": true, "resultat": "aucune mesure enregistree", "error": ""}
	var somme: int = 0
	for m: Dictionary in mesures:
		somme += int(m.get("duree_ms", 0))
	var moyenne: float = float(somme) / float(total)
	var sites_tries: Array = sites.keys()
	sites_tries.sort_custom(func(a: String, b: String) -> bool: return int(sites[a]) > int(sites[b]))
	var top: Array = []
	for i: int in range(mini(3, sites_tries.size())):
		top.append(str(sites_tries[i]) + " (" + str(int(sites[sites_tries[i]])) + ")")
	var recommandations: Array = []
	if total >= int(config.get("frequence_alerte", FREQUENCE_ALERTE)):
		recommandations.append("frequence elevee : reduire les allocations dans les sites chauds")
	if moyenne > 50.0:
		recommandations.append("cout moyen eleve : fractionner les grosses structures")
	var texte: String = "collectes : " + str(total) + " - duree moyenne " + str(snappedf(moyenne, 0.1)) + " ms - top sites : " + ", ".join(top)
	if recommandations.is_empty():
		texte += " - recommandations : aucune"
	else:
		texte += " - recommandations : " + ", ".join(recommandations)
	return {"ok": true, "resultat": texte, "error": "", "total": total, "moyenne_ms": snappedf(moyenne, 0.1)}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_gcpressure_tendance(args: Dictionary) -> Dictionary:
	## compare la duree moyenne des collectes : 1ere moitie vs 2e moitie de la serie.
	if mesures.size() < 4:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 4 mesures requises (actuelles : " + str(mesures.size()) + ")"}
	var moitie: int = mesures.size() / 2
	var somme_1: int = 0
	var somme_2: int = 0
	for i: int in range(moitie):
		somme_1 += int((mesures[i] as Dictionary).get("duree_ms", 0))
		somme_2 += int((mesures[mesures.size() - 1 - i] as Dictionary).get("duree_ms", 0))
	var moyenne_1: float = float(somme_1) / float(moitie)
	var moyenne_2: float = float(somme_2) / float(moitie)
	var ecart: float = moyenne_2 - moyenne_1
	var texte: String = "tendance GC : 1ere moitie " + str(snappedf(moyenne_1, 0.1)) + " ms vs 2e moitie " + str(snappedf(moyenne_2, 0.1)) + " ms (" + ("+" if ecart >= 0.0 else "") + str(snappedf(ecart, 0.1)) + ")"
	return {"ok": true, "resultat": texte, "error": "", "ecart": snappedf(ecart, 0.1)}

func _t_gcpressure_set(args: Dictionary) -> Dictionary:
	## regle la frequence d alerte (nombre de collectes avant recommandation).
	var valeur: int = clampi(int(args.get("frequence_alerte", FREQUENCE_ALERTE)), 1, PLAFOND_MESURES)
	config["frequence_alerte"] = valeur
	_sauver()
	return {"ok": true, "resultat": "frequence_alerte : " + str(valeur), "error": ""}

func _t_gcpressure_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_gcpressure_import(args: Dictionary) -> Dictionary:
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
	return {"marqueur": MARQUEUR, "mesures": mesures, "sites": sites, "config": config, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("mesures") and typeof(d["mesures"]) == TYPE_ARRAY:
		mesures = d["mesures"]
	if d.has("sites") and typeof(d["sites"]) == TYPE_DICTIONARY:
		sites = d["sites"]
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true
const ACTIONS: Array = ["gcpressure_record", "gcpressure_report", "gcpressure_tendance", "gcpressure_set", "gcpressure_export", "gcpressure_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"gcpressure_record": "_t_gcpressure_record", "gcpressure_report": "_t_gcpressure_report", "gcpressure_tendance": "_t_gcpressure_tendance", "gcpressure_set": "_t_gcpressure_set", "gcpressure_export": "_t_gcpressure_export", "gcpressure_import": "_t_gcpressure_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "gcpressurekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	mesures.clear()
	sites.clear()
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
	lignes.append("GcPressure v1-2")
	lignes.append("config : " + str(config))
	lignes.append("mesures : " + str(mesures.size()) + "/" + str(PLAFOND_MESURES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r: Dictionary = run({"action": "gcpressure_record", "site": "s1", "duree_ms": 10})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = run({"action": "gcpressure_record", "site": "", "duree_ms": 10})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("site vide accepte")
	var rex: Dictionary = run({"action": "gcpressure_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: GcPressure = GcPressure.new()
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

$GcPressureTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_report_moyenne(): echecs += 1
	if not test_top_sites(): echecs += 1
	if not test_site_vide(): echecs += 1
	if not test_duree_negative(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[GCPRESSUREKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[GCPRESSUREKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_gcpressurekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> GcPressure:
	return GcPressure.new("user://t_gcpressurekit/etat.json", Callable())

func test_record() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_record", "site": "site1", "duree_ms": 12})
	if not bool(r.get("ok", false)):
		return false
	if k.mesures.size() != 1:
		return false
	return true

func test_report_vide() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_report"})
	if not bool(r.get("ok", false)):
		return false
	if not str(r.get("resultat", "")).contains("aucune mesure"):
		return false
	return true

func test_report_moyenne() -> bool:
	var k: GcPressure = _k()
	k.run({"action": "gcpressure_record", "site": "a", "duree_ms": 10})
	k.run({"action": "gcpressure_record", "site": "b", "duree_ms": 30})
	var r: Dictionary = k.run({"action": "gcpressure_report"})
	if int(r.get("total", -1)) != 2:
		return false
	if float(r.get("moyenne_ms", -1.0)) != 20.0:
		return false
	return true

func test_top_sites() -> bool:
	var k: GcPressure = _k()
	for i: int in range(3):
		k.run({"action": "gcpressure_record", "site": "chaud", "duree_ms": 5})
	k.run({"action": "gcpressure_record", "site": "froid", "duree_ms": 5})
	var r: Dictionary = k.run({"action": "gcpressure_report"})
	if not str(r.get("resultat", "")).contains("chaud (3)"):
		return false
	return true

func test_site_vide() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_record", "site": "", "duree_ms": 5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_duree_negative() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_record", "site": "x", "duree_ms": -2})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_gcpressurekit/persist.json"
	var k1: GcPressure = GcPressure.new(chemin_etat, Callable())
	k1.run({"action": "gcpressure_record", "site": "p", "duree_ms": 7})
	var k2: GcPressure = GcPressure.new(chemin_etat, Callable())
	if k2.mesures.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: GcPressure = GcPressure.new("user://t_gcpressurekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "gcpressure_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: GcPressure = GcPressure.new("user://t_gcpressurekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "gcpressure_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "gcpressure_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: GcPressure = GcPressure.new("user://t_gcpressurekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "gcpressure_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "gcpressure_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/gc_pressure.gd" $GcPressure
Write-FileUtf8 "tests/gcpressurekit_test.gd" $GcPressureTest

$AllScripts = @($GcPressure, $GcPressureTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[GCPRESSUREKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[GCPRESSUREKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[GCPRESSUREKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[GCPRESSUREKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[GCPRESSUREKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[GCPRESSUREKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[GCPRESSUREKIT] v1-2 termine : module + test + verification OK - 10 tests"
