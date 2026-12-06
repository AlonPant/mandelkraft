# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe memregresskit
# Module cible : addons/mandelkrafter/ai/tools/mem_regress.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_memregresskit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 408/500 memregresskit : MemRegress (MEMOIRE V5 - REGRESSION)
# TOOLs : memregress_snapshot, memregress_compare, memregress_tendance, memregress_report, memregress_set, memregress_export, memregress_import, aide, reset, version (10 TOOL(s))
# (v1-2) memregress_tendance / memregress_export / memregress_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : versionstampkit, leakhuntkit, releasekit, benchregkit (evolutions).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "memregress_compare":
#       var mr_path: String = "res://addons/mandelkrafter/ai/tools/mem_regress.gd"
#       if not ResourceLoader.exists(mr_path):
#           return "ERROR: module memregresskit absent (executez build_mandelkraft_memregresskit.ps1)."
#       var mr: RefCounted = load(mr_path).new()
#       var mr_res: Dictionary = mr.call("run", args)
#       if not bool(mr_res.get("ok", false)):
#           return "ERROR: " + String(mr_res.get("error", ""))
#       return "OK: " + String(mr_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$MemRegress = @'
# addons/mandelkrafter/ai/tools/mem_regress.gd - classe MemRegress - Kit 408 memregresskit - lot 41 - MEMOIRE V5 - REGRESSION - v1-2
# regression memoire : empreinte mesuree par version (instantanes),
# comparaison entre versions, alerte de hausse au-dela d un seuil,
# rapport, complement de benchregkit (temps) par la memoire.
class_name MemRegress
extends RefCounted

const MARQUEUR: String = "memregresskit-v1-2"

const PLAFOND_INSTANTANES: int = 64
const SEUIL_HAUSSE_DEFAUT: int = 10
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/memregresskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var instantanes: Dictionary = {}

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

func _t_memregress_snapshot(args: Dictionary) -> Dictionary:
	var version: String = str(args.get("version", "")).strip_edges()
	var empreinte: int = int(args.get("empreinte", -1))
	if version == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "version manquante"}
	if empreinte < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "empreinte invalide"}
	if not instantanes.has(version) and instantanes.size() >= PLAFOND_INSTANTANES:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond d instantanes atteint"}
	instantanes[version] = {"empreinte": empreinte, "horodatage": _horodatage()}
	_journaliser("snapshot", version)
	_sauver()
	return {"ok": true, "resultat": "instantane " + version + " : " + str(empreinte), "error": ""}

func _t_memregress_compare(args: Dictionary) -> Dictionary:
	var v1: String = str(args.get("v1", "")).strip_edges()
	var v2: String = str(args.get("v2", "")).strip_edges()
	if not instantanes.has(v1) or not instantanes.has(v2):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant : " + v1 + " / " + v2}
	var e1: int = int((instantanes[v1] as Dictionary).get("empreinte", 0))
	var e2: int = int((instantanes[v2] as Dictionary).get("empreinte", 0))
	var seuil: int = int(config.get("seuil_hausse", SEUIL_HAUSSE_DEFAUT))
	var ecart: int = e2 - e1
	var texte: String = v1 + " -> " + v2 + " : " + str(e1) + " vers " + str(e2) + " (" + ("+" if ecart >= 0 else "") + str(ecart) + ")"
	var alerte: bool = e1 > 0 and ecart * 100 > e1 * seuil
	if alerte:
		texte += " - ALERTE hausse au-dela de " + str(seuil) + " pourcent"
	else:
		texte += " - hausse sous le seuil"
	_journaliser("compare", v1 + "->" + v2)
	_sauver()
	return {"ok": true, "resultat": texte, "error": "", "ecart": ecart, "alerte": alerte}

func _t_memregress_report(args: Dictionary) -> Dictionary:
	var lignes: Array = []
	lignes.append("instantanes : " + str(instantanes.size()) + "/" + str(PLAFOND_INSTANTANES))
	lignes.append("seuil de hausse : " + str(int(config.get("seuil_hausse", SEUIL_HAUSSE_DEFAUT))) + " pourcent")
	var versions: Array = instantanes.keys()
	versions.sort()
	for v: String in versions:
		lignes.append(v + " : " + str(int((instantanes[v] as Dictionary).get("empreinte", 0))))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

func _t_memregress_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("seuil_hausse", SEUIL_HAUSSE_DEFAUT)), 1, 100)
	config["seuil_hausse"] = valeur
	_sauver()
	return {"ok": true, "resultat": "seuil_hausse : " + str(valeur), "error": ""}

func _journaliser(operation: String, cle: String) -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_memregress_tendance(args: Dictionary) -> Dictionary:
	## compare la moyenne des empreintes : 1ere moitie vs 2e moitie de la serie triee.
	if instantanes.size() < 4:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 4 instantanes requis (actuels : " + str(instantanes.size()) + ")"}
	var versions: Array = instantanes.keys()
	versions.sort()
	var serie: Array = []
	for v: String in versions:
		serie.append(int((instantanes[v] as Dictionary).get("empreinte", 0)))
	var moitie: int = serie.size() / 2
	var somme_1: int = 0
	var somme_2: int = 0
	for i: int in range(moitie):
		somme_1 += int(serie[i])
		somme_2 += int(serie[serie.size() - 1 - i])
	var moyenne_1: float = float(somme_1) / float(moitie)
	var moyenne_2: float = float(somme_2) / float(moitie)
	var ecart: float = moyenne_2 - moyenne_1
	var texte: String = "tendance sur " + str(serie.size()) + " instantanes : 1ere moitie " + str(snappedf(moyenne_1, 0.1)) + " vs 2e moitie " + str(snappedf(moyenne_2, 0.1)) + " (" + ("+" if ecart >= 0.0 else "") + str(snappedf(ecart, 0.1)) + ")"
	return {"ok": true, "resultat": texte, "error": "", "ecart": snappedf(ecart, 0.1)}

func _t_memregress_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_memregress_import(args: Dictionary) -> Dictionary:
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
	return {"marqueur": MARQUEUR, "instantanes": instantanes, "config": config, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("instantanes") and typeof(d["instantanes"]) == TYPE_DICTIONARY:
		instantanes = d["instantanes"]
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true
const ACTIONS: Array = ["memregress_snapshot", "memregress_compare", "memregress_tendance", "memregress_report", "memregress_set", "memregress_export", "memregress_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"memregress_snapshot": "_t_memregress_snapshot", "memregress_compare": "_t_memregress_compare", "memregress_tendance": "_t_memregress_tendance", "memregress_report": "_t_memregress_report", "memregress_set": "_t_memregress_set", "memregress_export": "_t_memregress_export", "memregress_import": "_t_memregress_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "memregresskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	instantanes.clear()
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
	return r

func rapport() -> String:
	var lignes: Array = []
	lignes.append("MemRegress v1-2")
	lignes.append("config : " + str(config))
	lignes.append("instantanes : " + str(instantanes.size()) + "/" + str(PLAFOND_INSTANTANES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	run({"action": "memregress_snapshot", "version": "a", "empreinte": 100})
	run({"action": "memregress_snapshot", "version": "b", "empreinte": 200})
	var r: Dictionary = run({"action": "memregress_compare", "v1": "a", "v2": "b"})
	if not bool(r.get("ok", false)) or not bool(r.get("alerte", false)):
		echecs += 1
		notes.append("hausse de 100 pourcent non alertee")
	var r2: Dictionary = run({"action": "memregress_compare", "v1": "a", "v2": "inconnue"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("version inconnue acceptee")
	var rex: Dictionary = run({"action": "memregress_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: MemRegress = MemRegress.new()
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

$MemRegressTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_snapshot(): echecs += 1
	if not test_compare_sous_seuil(): echecs += 1
	if not test_compare_alerte(): echecs += 1
	if not test_version_inconnue(): echecs += 1
	if not test_empreinte_invalide(): echecs += 1
	if not test_set_seuil(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MEMREGRESSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MEMREGRESSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_memregresskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> MemRegress:
	return MemRegress.new("user://t_memregresskit/etat.json", Callable())

func test_snapshot() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.run({"action": "memregress_snapshot", "version": "v1", "empreinte": 500})
	if not bool(r.get("ok", false)):
		return false
	if k.instantanes.size() != 1:
		return false
	return true

func test_compare_sous_seuil() -> bool:
	var k: MemRegress = _k()
	k.run({"action": "memregress_snapshot", "version": "a", "empreinte": 1000})
	k.run({"action": "memregress_snapshot", "version": "b", "empreinte": 1050})
	var r: Dictionary = k.run({"action": "memregress_compare", "v1": "a", "v2": "b"})
	if not bool(r.get("ok", false)):
		return false
	if bool(r.get("alerte", true)):
		return false
	if int(r.get("ecart", 999)) != 50:
		return false
	return true

func test_compare_alerte() -> bool:
	var k: MemRegress = _k()
	k.run({"action": "memregress_snapshot", "version": "a", "empreinte": 1000})
	k.run({"action": "memregress_snapshot", "version": "b", "empreinte": 1200})
	var r: Dictionary = k.run({"action": "memregress_compare", "v1": "a", "v2": "b"})
	if not bool(r.get("alerte", true)):
		return false
	return true

func test_version_inconnue() -> bool:
	var k: MemRegress = _k()
	k.run({"action": "memregress_snapshot", "version": "a", "empreinte": 100})
	var r: Dictionary = k.run({"action": "memregress_compare", "v1": "a", "v2": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_empreinte_invalide() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.run({"action": "memregress_snapshot", "version": "v", "empreinte": -1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_set_seuil() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.run({"action": "memregress_set", "seuil_hausse": 25})
	if not bool(r.get("ok", false)):
		return false
	if int(k.config.get("seuil_hausse", -1)) != 25:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_memregresskit/persist.json"
	var k1: MemRegress = MemRegress.new(chemin_etat, Callable())
	k1.run({"action": "memregress_snapshot", "version": "p", "empreinte": 77})
	var k2: MemRegress = MemRegress.new(chemin_etat, Callable())
	if not k2.instantanes.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: MemRegress = MemRegress.new("user://t_memregresskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "memregress_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: MemRegress = MemRegress.new("user://t_memregresskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "memregress_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "memregress_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: MemRegress = MemRegress.new("user://t_memregresskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "memregress_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "memregress_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/mem_regress.gd" $MemRegress
Write-FileUtf8 "tests/memregresskit_test.gd" $MemRegressTest

$AllScripts = @($MemRegress, $MemRegressTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MEMREGRESSKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[MEMREGRESSKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[MEMREGRESSKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[MEMREGRESSKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[MEMREGRESSKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[MEMREGRESSKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MEMREGRESSKIT] v1-2 termine : module + test + verification OK - 10 tests"
