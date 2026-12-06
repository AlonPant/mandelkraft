# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe trustscorekit
# Module cible : addons/mandelkrafter/ai/core/trust_score.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_trustscorekit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 412/500 trustscorekit : TrustScore (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# score de confiance utilisateur : taux d approbation des decisions de l agent, tendances, corrections humaines, rapport.
# TOOLs : trustscore_record, trustscore_report, trustscore_tendance, trustscore_export, trustscore_import, aide, reset, version (8 TOOL(s))
# (v1-2) trustscore_export / trustscore_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : humanloopkit, usagestatkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "trustscore_report":
#       var ts_path: String = "res://addons/mandelkrafter/ai/core/trust_score.gd"
#       if not ResourceLoader.exists(ts_path):
#           return "ERROR: module trustscorekit absent (executez build_mandelkraft_trustscorekit.ps1)."
#       var ts_inst: RefCounted = load(ts_path).new()
#       var ts_res: Dictionary = ts_inst.call("run", args)
#       if not bool(ts_res.get("ok", false)):
#           return "ERROR: " + String(ts_res.get("error", ""))
#       return "OK: " + String(ts_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TrustScore = @'
# addons/mandelkrafter/ai/core/trust_score.gd - classe TrustScore - Kit 412 trustscorekit - lot 42 - AUTONOMIE V5 - v1-2
# score de confiance utilisateur : approbation des decisions, corrections humaines, tendance par moitie de serie.
class_name TrustScore
extends RefCounted

const MARQUEUR: String = "trustscorekit-v1-2"

const PLAFOND_DECISIONS: int = 256
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/trustscorekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var decisions: Array = []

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

func _taux(donnees: Array) -> float:
	if donnees.is_empty():
		return 0.0
	var somme: int = 0
	for d: Dictionary in donnees:
		if bool(d.get("approuvee", false)):
			somme += 1
	return float(somme) / float(donnees.size()) * 100.0

func _t_trustscore_record(args: Dictionary) -> Dictionary:
	## enregistre une decision de l agent et son sort (approuvee, corrigee).
	var action_faite: String = str(args.get("action_faite", "")).strip_edges()
	var approuvee: bool = bool(args.get("approuvee", false))
	var corrigee: bool = bool(args.get("corrigee", false))
	if action_faite == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action manquante"}
	if decisions.size() >= PLAFOND_DECISIONS:
		decisions.pop_front()
	decisions.append({"action_faite": action_faite, "approuvee": approuvee, "corrigee": corrigee, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "decision enregistree : " + action_faite, "error": ""}

func _t_trustscore_report(args: Dictionary) -> Dictionary:
	## taux d approbation, corrections humaines, tendance par moitie.
	if decisions.is_empty():
		return {"ok": true, "resultat": "aucune decision enregistree", "error": ""}
	var corrections: int = 0
	for d: Dictionary in decisions:
		if bool(d.get("corrigee", false)):
			corrections += 1
	var moitie: int = decisions.size() / 2
	var taux_1: float = _taux(decisions.slice(0, moitie))
	var taux_2: float = _taux(decisions.slice(decisions.size() - moitie))
	var texte: String = "decisions : " + str(decisions.size()) + " - approbation " + str(snappedf(_taux(decisions), 0.1)) + " pourcent - corrections " + str(corrections) + " - tendance " + str(snappedf(taux_1, 0.1)) + " vers " + str(snappedf(taux_2, 0.1))
	return {"ok": true, "resultat": texte, "error": "", "taux": snappedf(_taux(decisions), 0.1), "corrections": corrections}

func _t_trustscore_tendance(args: Dictionary) -> Dictionary:
	## compare le taux d approbation : 1ere moitie vs 2e moitie de la serie.
	if decisions.size() < 4:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins 4 decisions requises (actuelles : " + str(decisions.size()) + ")"}
	var moitie: int = decisions.size() / 2
	var ecart: float = _taux(decisions.slice(decisions.size() - moitie)) - _taux(decisions.slice(0, moitie))
	var texte: String = "tendance : " + ("hausse " if ecart >= 0.0 else "baisse ") + str(snappedf(absf(ecart), 0.1)) + " point(s)"
	return {"ok": true, "resultat": texte, "error": "", "ecart": snappedf(ecart, 0.1)}

const ACTIONS: Array = ["trustscore_record", "trustscore_report", "trustscore_tendance", "trustscore_export", "trustscore_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"trustscore_record": "_t_trustscore_record", "trustscore_report": "_t_trustscore_report", "trustscore_tendance": "_t_trustscore_tendance", "trustscore_export": "_t_trustscore_export", "trustscore_import": "_t_trustscore_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "trustscorekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	decisions.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("TrustScore v1-2")
	lignes.append("decisions : " + str(decisions.size()) + "/" + str(PLAFOND_DECISIONS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_trustscore_record({"action_faite": "patch", "approuvee": true})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = _t_trustscore_report({})
	if not bool(r2.get("ok", false)) or absf(float(r2.get("taux", 0.0)) - 100.0) > 0.01:
		echecs += 1
		notes.append("taux approbation attendu")
	var r3: Dictionary = _t_trustscore_record({"action_faite": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("action vide acceptee")
	var rex: Dictionary = _t_trustscore_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: TrustScore = TrustScore.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "decisions": decisions, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("decisions") and typeof(d["decisions"]) == TYPE_ARRAY:
		decisions = d["decisions"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_trustscore_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_trustscore_import(args: Dictionary) -> Dictionary:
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

$TrustScoreTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record_et_taux(): echecs += 1
	if not test_action_manquante(): echecs += 1
	if not test_tendance_baisse(): echecs += 1
	if not test_tendance_insuffisante(): echecs += 1
	if not test_corrections(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TRUSTSCOREKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TRUSTSCOREKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_trustscorekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TrustScore:
	return TrustScore.new("user://t_trustscorekit/etat.json", Callable())

func test_record_et_taux() -> bool:
	var k: TrustScore = _k()
	k.run({"action": "trustscore_record", "action_faite": "a", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "b", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "c", "approuvee": false})
	var r: Dictionary = k.run({"action": "trustscore_report"})
	if not bool(r.get("ok", false)):
		return false
	if float(r.get("taux", -1.0)) < 60.0 or float(r.get("taux", -1.0)) > 70.0:
		return false
	return true

func test_action_manquante() -> bool:
	var k: TrustScore = _k()
	var r: Dictionary = k.run({"action": "trustscore_record", "action_faite": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tendance_baisse() -> bool:
	var k: TrustScore = _k()
	k.run({"action": "trustscore_record", "action_faite": "a", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "b", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "c", "approuvee": false})
	k.run({"action": "trustscore_record", "action_faite": "d", "approuvee": false})
	var r: Dictionary = k.run({"action": "trustscore_tendance"})
	if not bool(r.get("ok", false)):
		return false
	if float(r.get("ecart", 0.0)) >= 0.0:
		return false
	return true

func test_tendance_insuffisante() -> bool:
	var k: TrustScore = _k()
	var r: Dictionary = k.run({"action": "trustscore_tendance"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_corrections() -> bool:
	var k: TrustScore = _k()
	k.run({"action": "trustscore_record", "action_faite": "a", "approuvee": false, "corrigee": true})
	var r: Dictionary = k.run({"action": "trustscore_report"})
	if int(r.get("corrections", -1)) != 1:
		return false
	return true

func test_report_vide() -> bool:
	var k: TrustScore = _k()
	var r: Dictionary = k.run({"action": "trustscore_report"})
	if not bool(r.get("ok", false)):
		return false
	if not str(r.get("resultat", "")).contains("aucune decision"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_trustscorekit/persist.json"
	var k1: TrustScore = TrustScore.new(chemin_etat, Callable())
	k1.run({"action": "trustscore_record", "action_faite": "p", "approuvee": true})
	var k2: TrustScore = TrustScore.new(chemin_etat, Callable())
	if k2.decisions.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: TrustScore = TrustScore.new("user://t_trustscorekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TrustScore = TrustScore.new("user://t_trustscorekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "trustscore_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: TrustScore = TrustScore.new("user://t_trustscorekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "trustscore_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "trustscore_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TrustScore = TrustScore.new("user://t_trustscorekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "trustscore_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "trustscore_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/trust_score.gd" $TrustScore
Write-FileUtf8 "tests/trustscorekit_test.gd" $TrustScoreTest

$AllScripts = @($TrustScore, $TrustScoreTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TRUSTSCOREKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TRUSTSCOREKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[TRUSTSCOREKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[TRUSTSCOREKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[TRUSTSCOREKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[TRUSTSCOREKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TRUSTSCOREKIT] v1-2 termine : module + test + verification OK - 10 tests"
