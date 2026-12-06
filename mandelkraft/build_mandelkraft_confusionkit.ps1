# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe confusionkit
# Module cible : addons/mandelkrafter/ai/tools/confusion.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_confusionkit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 427/500 confusionkit : Confusion (IA V5 - AMELIORATION CONTINUE LOCALE)
# matrice de confusion des classifications du projet : verdicts predits vs resultats reels, taux par classe, classes confondues, rapport, plafonds.
# TOOLs : confusion_record, confusion_report, confusion_export, confusion_import, aide, reset, version (7 TOOL(s))
# (v1-2) confusion_export / confusion_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : errclasskit, calibkit, modelpickkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "confusion_report":
#       var cf_path: String = "res://addons/mandelkrafter/ai/tools/confusion.gd"
#       if not ResourceLoader.exists(cf_path):
#           return "ERROR: module confusionkit absent (executez build_mandelkraft_confusionkit.ps1)."
#       var cf_inst: RefCounted = load(cf_path).new()
#       var cf_res: Dictionary = cf_inst.call("run", args)
#       if not bool(cf_res.get("ok", false)):
#           return "ERROR: " + String(cf_res.get("error", ""))
#       return "OK: " + String(cf_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Confusion = @'
# addons/mandelkrafter/ai/tools/confusion.gd - classe Confusion - Kit 427 confusionkit - lot 43 - IA V5 - v1-2
# matrice de confusion : cle predite|reelle, taux de reussite par classe, classes confondues.
class_name Confusion
extends RefCounted

const MARQUEUR: String = "confusionkit-v1-2"

const PLAFOND_CELLULES: int = 256

var chemin_fichier: String = "user://ia/confusionkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var matrice: Dictionary = {}
var total: int = 0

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

func _t_confusion_record(args: Dictionary) -> Dictionary:
	## enregistre un verdict predit et le resultat reel.
	var predite: String = str(args.get("predite", "")).strip_edges()
	var reelle: String = str(args.get("reelle", "")).strip_edges()
	if predite == "" or reelle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "predite et reelle requises"}
	if matrice.size() >= PLAFOND_CELLULES and not matrice.has(predite + "|" + reelle):
		return {"ok": false, "resultat": "", "error": "plafond cellules atteint"}
	var cle: String = predite + "|" + reelle
	matrice[cle] = int(matrice.get(cle, 0)) + 1
	total += 1
	_sauver()
	var verdict: String = "correct" if predite == reelle else "confondu"
	return {"ok": true, "resultat": "enregistre : " + cle + " (" + verdict + ")", "error": ""}

func _t_confusion_report(args: Dictionary) -> Dictionary:
	## taux de reussite par classe reelle + classes confondues.
	if matrice.is_empty():
		return {"ok": true, "resultat": "aucune classification enregistree", "error": ""}
	var par_reelle: Dictionary = {}
	var corrects: Dictionary = {}
	var confondues: Array = []
	var cles: Array = matrice.keys()
	cles.sort()
	for c: String in cles:
		var parts: PackedStringArray = c.split("|")
		var p: String = parts[0]
		var r: String = parts[1]
		par_reelle[r] = int(par_reelle.get(r, 0)) + int(matrice[c])
		if p == r:
			corrects[r] = int(corrects.get(r, 0)) + int(matrice[c])
		else:
			confondues.append(c + " (" + str(int(matrice[c])) + ")")
	var lignes: Array = []
	var r_cles: Array = par_reelle.keys()
	r_cles.sort()
	for r: String in r_cles:
		var taux: float = 0.0
		if int(par_reelle[r]) > 0:
			taux = float(int(corrects.get(r, 0))) / float(int(par_reelle[r])) * 100.0
		lignes.append(r + " : " + str(snappedf(taux, 0.1)) + " pourcent (" + str(int(par_reelle[r])) + " cas)")
	if not confondues.is_empty():
		lignes.append("classes confondues : " + ", ".join(confondues))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["confusion_record", "confusion_report", "confusion_export", "confusion_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"confusion_record": "_t_confusion_record", "confusion_report": "_t_confusion_report", "confusion_export": "_t_confusion_export", "confusion_import": "_t_confusion_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "confusionkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	matrice.clear()
	total = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Confusion v1-2")
	lignes.append("cellules : " + str(matrice.size()) + "/" + str(PLAFOND_CELLULES))
	lignes.append("total : " + str(total))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_confusion_record({"predite": "bug", "reelle": "bug"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("record en echec")
	var r2: Dictionary = _t_confusion_record({"predite": "", "reelle": "bug"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("predite vide acceptee")
	var r3: Dictionary = _t_confusion_report({})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("report en echec")
	var rex: Dictionary = _t_confusion_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Confusion = Confusion.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "matrice": matrice, "total": total, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("matrice") and typeof(d["matrice"]) == TYPE_DICTIONARY:
		matrice = d["matrice"]
	if d.has("total") and typeof(d["total"]) == TYPE_INT:
		total = int(d["total"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_confusion_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_confusion_import(args: Dictionary) -> Dictionary:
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

$ConfusionTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record_correct(): echecs += 1
	if not test_record_confondu(): echecs += 1
	if not test_champ_manquant(): echecs += 1
	if not test_taux_par_classe(): echecs += 1
	if not test_classes_confondues_listees(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CONFUSIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CONFUSIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_confusionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Confusion:
	return Confusion.new("user://t_confusionkit/etat.json", Callable())

func test_record_correct() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_record", "predite": "bug", "reelle": "bug"})
	if not str(r.get("resultat", "")).contains("correct"):
		return false
	return true

func test_record_confondu() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_record", "predite": "perf", "reelle": "bug"})
	if not str(r.get("resultat", "")).contains("confondu"):
		return false
	return true

func test_champ_manquant() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_record", "predite": "bug", "reelle": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_taux_par_classe() -> bool:
	var k: Confusion = _k()
	k.run({"action": "confusion_record", "predite": "bug", "reelle": "bug"})
	k.run({"action": "confusion_record", "predite": "bug", "reelle": "bug"})
	k.run({"action": "confusion_record", "predite": "perf", "reelle": "bug"})
	var r: Dictionary = k.run({"action": "confusion_report"})
	if not str(r.get("resultat", "")).contains("bug : 66.7 pourcent"):
		return false
	return true

func test_classes_confondues_listees() -> bool:
	var k: Confusion = _k()
	k.run({"action": "confusion_record", "predite": "perf", "reelle": "bug"})
	var r: Dictionary = k.run({"action": "confusion_report"})
	if not str(r.get("resultat", "")).contains("classes confondues : perf|bug (1)"):
		return false
	return true

func test_report_vide() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_report"})
	if not str(r.get("resultat", "")).contains("aucune classification"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_confusionkit/persist.json"
	var k1: Confusion = Confusion.new(chemin_etat, Callable())
	k1.run({"action": "confusion_record", "predite": "a", "reelle": "b"})
	var k2: Confusion = Confusion.new(chemin_etat, Callable())
	if not k2.matrice.has("a|b"):
		return false
	return true

func test_self_test() -> bool:
	var k: Confusion = Confusion.new("user://t_confusionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Confusion = Confusion.new("user://t_confusionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "confusion_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Confusion = Confusion.new("user://t_confusionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "confusion_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "confusion_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Confusion = Confusion.new("user://t_confusionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "confusion_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "confusion_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/confusion.gd" $Confusion
Write-FileUtf8 "tests/confusionkit_test.gd" $ConfusionTest

$AllScripts = @($Confusion, $ConfusionTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CONFUSIONKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[CONFUSIONKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[CONFUSIONKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[CONFUSIONKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[CONFUSIONKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[CONFUSIONKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CONFUSIONKIT] v1-2 termine : module + test + verification OK - 10 tests"
