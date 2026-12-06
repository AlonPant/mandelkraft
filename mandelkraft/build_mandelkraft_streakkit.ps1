# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe streakkit
# Module cible : addons/mandelkrafter/ai/core/streak.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_streakkit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 413/500 streakkit : Streak (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# series de fiabilite : missions reussies d affilee, interruptions, taux de succes par type de tache, historique plafonne, rapport.
# TOOLs : streak_record, streak_report, streak_reset, streak_export, streak_import, aide, reset, version (8 TOOL(s))
# (v1-2) streak_export / streak_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : agentjournalkit, healthscorekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "streak_report":
#       var st_path: String = "res://addons/mandelkrafter/ai/core/streak.gd"
#       if not ResourceLoader.exists(st_path):
#           return "ERROR: module streakkit absent (executez build_mandelkraft_streakkit.ps1)."
#       var st_inst: RefCounted = load(st_path).new()
#       var st_res: Dictionary = st_inst.call("run", args)
#       if not bool(st_res.get("ok", false)):
#           return "ERROR: " + String(st_res.get("error", ""))
#       return "OK: " + String(st_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Streak = @'
# addons/mandelkrafter/ai/core/streak.gd - classe Streak - Kit 413 streakkit - lot 42 - AUTONOMIE V5 - v1-2
# series de fiabilite : serie courante, meilleure serie, taux par type de tache.
class_name Streak
extends RefCounted

const MARQUEUR: String = "streakkit-v1-2"

const PLAFOND_HISTORIQUE: int = 256
const PLAFOND_TYPES: int = 32

var chemin_fichier: String = "user://ia/streakkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var serie_courante: int = 0
var meilleure_serie: int = 0
var interruptions: int = 0
var historique: Array = []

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

func _t_streak_record(args: Dictionary) -> Dictionary:
	## enregistre le resultat d une mission (reussie ou non) et son type.
	var type_tache: String = str(args.get("type_tache", "")).strip_edges()
	var reussie: bool = bool(args.get("reussie", false))
	if type_tache == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "type de tache manquant"}
	if reussie:
		serie_courante += 1
		if serie_courante > meilleure_serie:
			meilleure_serie = serie_courante
	else:
		if serie_courante > 0:
			interruptions += 1
		serie_courante = 0
	if historique.size() >= PLAFOND_HISTORIQUE:
		historique.pop_front()
	historique.append({"type_tache": type_tache, "reussie": reussie, "horodatage": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "serie courante : " + str(serie_courante), "error": ""}

func _t_streak_report(args: Dictionary) -> Dictionary:
	## serie courante, meilleure serie, interruptions, taux par type.
	var par_type: Dictionary = {}
	for h: Dictionary in historique:
		var t: String = str(h.get("type_tache", "?"))
		if not par_type.has(t):
			par_type[t] = {"total": 0, "ok": 0}
		par_type[t]["total"] = int(par_type[t]["total"]) + 1
		if bool(h.get("reussie", false)):
			par_type[t]["ok"] = int(par_type[t]["ok"]) + 1
	var lignes: Array = []
	lignes.append("serie courante : " + str(serie_courante) + " - meilleure : " + str(meilleure_serie) + " - interruptions : " + str(interruptions))
	for t: String in par_type.keys():
		var total: int = int(par_type[t]["total"])
		var ok_count: int = int(par_type[t]["ok"])
		lignes.append(t + " : " + str(ok_count) + "/" + str(total))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "serie": serie_courante, "meilleure": meilleure_serie}

func _t_streak_reset(args: Dictionary) -> Dictionary:
	## remet la serie courante a zero (interruption manuelle declaree).
	if serie_courante > 0:
		interruptions += 1
	serie_courante = 0
	_sauver()
	return {"ok": true, "resultat": "serie remise a zero", "error": ""}

const ACTIONS: Array = ["streak_record", "streak_report", "streak_reset", "streak_export", "streak_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"streak_record": "_t_streak_record", "streak_report": "_t_streak_report", "streak_reset": "_t_streak_reset", "streak_export": "_t_streak_export", "streak_import": "_t_streak_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "streakkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	serie_courante = 0
	meilleure_serie = 0
	interruptions = 0
	historique.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Streak v1-2")
	lignes.append("serie : " + str(serie_courante) + " - meilleure : " + str(meilleure_serie))
	lignes.append("historique : " + str(historique.size()) + "/" + str(PLAFOND_HISTORIQUE))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_streak_record({"type_tache": "patch", "reussie": true})
	if not bool(r1.get("ok", false)) or int(r1.get("resultat", "-1").split(": ")[1]) != 1:
		echecs += 1
		notes.append("serie attendue a 1")
	var r2: Dictionary = _t_streak_record({"type_tache": "patch", "reussie": false})
	if not bool(r2.get("ok", false)):
		echecs += 1
		notes.append("echec non enregistre")
	var r3: Dictionary = _t_streak_record({"type_tache": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("type vide accepte")
	var rex: Dictionary = _t_streak_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Streak = Streak.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "serie_courante": serie_courante, "meilleure_serie": meilleure_serie, "interruptions": interruptions, "historique": historique, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("serie_courante") and typeof(d["serie_courante"]) == TYPE_INT:
		serie_courante = int(d["serie_courante"])
	if d.has("meilleure_serie") and typeof(d["meilleure_serie"]) == TYPE_INT:
		meilleure_serie = int(d["meilleure_serie"])
	if d.has("interruptions") and typeof(d["interruptions"]) == TYPE_INT:
		interruptions = int(d["interruptions"])
	if d.has("historique") and typeof(d["historique"]) == TYPE_ARRAY:
		historique = d["historique"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_streak_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_streak_import(args: Dictionary) -> Dictionary:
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

$StreakTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_serie_et_meilleure(): echecs += 1
	if not test_interruptions(): echecs += 1
	if not test_reset_manuel(): echecs += 1
	if not test_type_manquant(): echecs += 1
	if not test_taux_par_type(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[STREAKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[STREAKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_streakkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Streak:
	return Streak.new("user://t_streakkit/etat.json", Callable())

func test_serie_et_meilleure() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": false})
	if k.serie_courante != 0:
		return false
	if k.meilleure_serie != 2:
		return false
	return true

func test_interruptions() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": false})
	if k.interruptions != 1:
		return false
	return true

func test_reset_manuel() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	var r: Dictionary = k.run({"action": "streak_reset"})
	if not bool(r.get("ok", false)):
		return false
	if k.serie_courante != 0 or k.interruptions != 1:
		return false
	return true

func test_type_manquant() -> bool:
	var k: Streak = _k()
	var r: Dictionary = k.run({"action": "streak_record", "type_tache": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_taux_par_type() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": false})
	k.run({"action": "streak_record", "type_tache": "b", "reussie": true})
	var r: Dictionary = k.run({"action": "streak_report"})
	if not bool(r.get("ok", false)):
		return false
	if not str(r.get("resultat", "")).contains("a : 1/2"):
		return false
	if not str(r.get("resultat", "")).contains("b : 1/1"):
		return false
	return true

func test_report_vide() -> bool:
	var k: Streak = _k()
	var r: Dictionary = k.run({"action": "streak_report"})
	if not bool(r.get("ok", false)):
		return false
	if not str(r.get("resultat", "")).contains("serie courante : 0"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_streakkit/persist.json"
	var k1: Streak = Streak.new(chemin_etat, Callable())
	k1.run({"action": "streak_record", "type_tache": "p", "reussie": true})
	var k2: Streak = Streak.new(chemin_etat, Callable())
	if k2.serie_courante != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: Streak = Streak.new("user://t_streakkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Streak = Streak.new("user://t_streakkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "streak_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Streak = Streak.new("user://t_streakkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "streak_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "streak_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Streak = Streak.new("user://t_streakkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "streak_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "streak_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/streak.gd" $Streak
Write-FileUtf8 "tests/streakkit_test.gd" $StreakTest

$AllScripts = @($Streak, $StreakTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[STREAKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[STREAKKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[STREAKKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[STREAKKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[STREAKKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[STREAKKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[STREAKKIT] v1-2 termine : module + test + verification OK - 10 tests"
