# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe driftwatchkit
# Module cible : addons/mandelkrafter/ai/core/drift_watch.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_driftwatchkit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 428/500 driftwatchkit : DriftWatch (IA V5 - AMELIORATION CONTINUE LOCALE)
# derive des reponses : metriques stables suivies par periode (longueur, verdicts), alerte de derive au-dela du seuil declare, plafonds.
# TOOLs : driftwatch_track, driftwatch_report, driftwatch_export, driftwatch_import, aide, reset, version (7 TOOL(s))
# (v1-2) driftwatch_export / driftwatch_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : evalsuitekit, benchregkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "driftwatch_report":
#       var dw_path: String = "res://addons/mandelkrafter/ai/core/drift_watch.gd"
#       if not ResourceLoader.exists(dw_path):
#           return "ERROR: module driftwatchkit absent (executez build_mandelkraft_driftwatchkit.ps1)."
#       var dw_inst: RefCounted = load(dw_path).new()
#       var dw_res: Dictionary = dw_inst.call("run", args)
#       if not bool(dw_res.get("ok", false)):
#           return "ERROR: " + String(dw_res.get("error", ""))
#       return "OK: " + String(dw_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DriftWatch = @'
# addons/mandelkrafter/ai/core/drift_watch.gd - classe DriftWatch - Kit 428 driftwatchkit - lot 43 - IA V5 - v1-2
# metriques par periode : moyenne par periode, alerte si ecart entre periodes depasse le seuil.
class_name DriftWatch
extends RefCounted

const MARQUEUR: String = "driftwatchkit-v1-2"

const SEUIL_DERIVE: int = 20
const PLAFOND_MESURES: int = 512
const PLAFOND_ALERTES: int = 64

var chemin_fichier: String = "user://ia/driftwatchkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var mesures: Array = []
var alertes: Array = []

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

func _moyenne_periode(metrique: String, periode: String) -> float:
	var somme: float = 0.0
	var n: int = 0
	for m: Dictionary in mesures:
		if str(m.get("metrique", "")) == metrique and str(m.get("periode", "")) == periode:
			somme += float(m.get("valeur", 0))
			n += 1
	if n == 0:
		return -1.0
	return somme / float(n)

func _t_driftwatch_track(args: Dictionary) -> Dictionary:
	## enregistre une mesure : metrique + valeur + periode.
	var metrique: String = str(args.get("metrique", "")).strip_edges()
	var valeur: int = int(args.get("valeur", -1))
	var periode: String = str(args.get("periode", "p0")).strip_edges()
	if metrique == "" or valeur < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "metrique et valeur (>= 0) requises"}
	if mesures.size() >= PLAFOND_MESURES:
		mesures.pop_front()
	mesures.append({"metrique": metrique, "valeur": valeur, "periode": periode, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "mesure enregistree : " + metrique + " = " + str(valeur) + " (" + periode + ")", "error": ""}

func _t_driftwatch_report(args: Dictionary) -> Dictionary:
	## compare les periodes d une metrique : alerte si l ecart depasse le seuil.
	var metrique: String = str(args.get("metrique", "")).strip_edges()
	if metrique == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "metrique manquante"}
	var periodes: Array = []
	for m: Dictionary in mesures:
		if str(m.get("metrique", "")) == metrique and not periodes.has(str(m.get("periode", ""))):
			periodes.append(str(m.get("periode", "")))
	if periodes.is_empty():
		return {"ok": true, "resultat": "aucune mesure pour " + metrique, "error": ""}
	periodes.sort()
	var lignes: Array = []
	var derivee: bool = false
	var precedente: float = -1.0
	for p: String in periodes:
		var moy: float = _moyenne_periode(metrique, p)
		lignes.append(p + " : moyenne " + str(snappedf(moy, 0.1)))
		if precedente >= 0.0:
			var base: float = precedente
			if base <= 0.0:
				base = 1.0
			var ecart: float = absf(moy - precedente) / base * 100.0
			if ecart > float(SEUIL_DERIVE):
				derivee = true
				if alertes.size() >= PLAFOND_ALERTES:
					alertes.pop_front()
				var message: String = "ALERTE derive " + metrique + " entre " + periodes[periodes.find(p) - 1] + " et " + p + " : " + str(int(ecart)) + " pourcent"
				alertes.append({"message": message, "horodatage": _horodatage()})
				lignes.append(message)
		precedente = moy
	_sauver()
	if not derivee:
		lignes.append("derive : non (seuil " + str(SEUIL_DERIVE) + " pourcent)")
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "derivee": derivee}

const ACTIONS: Array = ["driftwatch_track", "driftwatch_report", "driftwatch_export", "driftwatch_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"driftwatch_track": "_t_driftwatch_track", "driftwatch_report": "_t_driftwatch_report", "driftwatch_export": "_t_driftwatch_export", "driftwatch_import": "_t_driftwatch_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "driftwatchkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	mesures.clear()
	alertes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DriftWatch v1-2")
	lignes.append("mesures : " + str(mesures.size()) + "/" + str(PLAFOND_MESURES))
	lignes.append("alertes : " + str(alertes.size()) + "/" + str(PLAFOND_ALERTES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_driftwatch_track({"metrique": "longueur", "valeur": 120, "periode": "p0"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("track en echec")
	var r2: Dictionary = _t_driftwatch_track({"metrique": "x", "valeur": -1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("valeur negative acceptee")
	var r3: Dictionary = _t_driftwatch_report({"metrique": "longueur"})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("report en echec")
	var rex: Dictionary = _t_driftwatch_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DriftWatch = DriftWatch.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "mesures": mesures, "alertes": alertes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("mesures") and typeof(d["mesures"]) == TYPE_ARRAY:
		mesures = d["mesures"]
	if d.has("alertes") and typeof(d["alertes"]) == TYPE_ARRAY:
		alertes = d["alertes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_driftwatch_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_driftwatch_import(args: Dictionary) -> Dictionary:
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

$DriftWatchTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_track_et_report(): echecs += 1
	if not test_moyenne_par_periode(): echecs += 1
	if not test_derive_alerte(): echecs += 1
	if not test_pas_de_derive(): echecs += 1
	if not test_metrique_inconnue(): echecs += 1
	if not test_valeur_negative(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DRIFTWATCHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DRIFTWATCHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_driftwatchkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DriftWatch:
	return DriftWatch.new("user://t_driftwatchkit/etat.json", Callable())

func test_track_et_report() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "longueur", "valeur": 100, "periode": "p0"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "longueur"})
	if not str(r.get("resultat", "")).contains("p0 : moyenne 100"):
		return false
	return true

func test_moyenne_par_periode() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 100, "periode": "p0"})
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 200, "periode": "p0"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "m"})
	if not str(r.get("resultat", "")).contains("moyenne 150"):
		return false
	return true

func test_derive_alerte() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 100, "periode": "p0"})
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 200, "periode": "p1"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "m"})
	if not bool(r.get("derivee", true)):
		return false
	if not str(r.get("resultat", "")).contains("ALERTE derive"):
		return false
	return true

func test_pas_de_derive() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 100, "periode": "p0"})
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 110, "periode": "p1"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "m"})
	if bool(r.get("derivee", true)):
		return false
	return true

func test_metrique_inconnue() -> bool:
	var k: DriftWatch = _k()
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "zz"})
	if not str(r.get("resultat", "")).contains("aucune mesure"):
		return false
	return true

func test_valeur_negative() -> bool:
	var k: DriftWatch = _k()
	var r: Dictionary = k.run({"action": "driftwatch_track", "metrique": "m", "valeur": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_driftwatchkit/persist.json"
	var k1: DriftWatch = DriftWatch.new(chemin_etat, Callable())
	k1.run({"action": "driftwatch_track", "metrique": "m", "valeur": 42, "periode": "p0"})
	var k2: DriftWatch = DriftWatch.new(chemin_etat, Callable())
	if k2.mesures.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: DriftWatch = DriftWatch.new("user://t_driftwatchkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DriftWatch = DriftWatch.new("user://t_driftwatchkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "driftwatch_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: DriftWatch = DriftWatch.new("user://t_driftwatchkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "driftwatch_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "driftwatch_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DriftWatch = DriftWatch.new("user://t_driftwatchkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "driftwatch_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "driftwatch_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/drift_watch.gd" $DriftWatch
Write-FileUtf8 "tests/driftwatchkit_test.gd" $DriftWatchTest

$AllScripts = @($DriftWatch, $DriftWatchTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DRIFTWATCHKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[DRIFTWATCHKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[DRIFTWATCHKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[DRIFTWATCHKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[DRIFTWATCHKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[DRIFTWATCHKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DRIFTWATCHKIT] v1-2 termine : module + test + verification OK - 10 tests"
