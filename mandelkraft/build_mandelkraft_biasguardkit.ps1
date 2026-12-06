# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe biasguardkit
# Module cible : addons/mandelkrafter/ai/core/bias_guard.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_biasguardkit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 430/500 biasguardkit : BiasGuard (IA V5 - AMELIORATION CONTINUE LOCALE)
# biais detectables : reponses trop longues, trop confiantes, repetitives, bilingue melange ; metriques, alertes et rapport, plafonds.
# TOOLs : biasguard_check, biasguard_report, biasguard_export, biasguard_import, aide, reset, version (7 TOOL(s))
# (v1-2) biasguard_export / biasguard_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : calibkit, replyguardkit, driftwatchkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "biasguard_check":
#       var bg_path: String = "res://addons/mandelkrafter/ai/core/bias_guard.gd"
#       if not ResourceLoader.exists(bg_path):
#           return "ERROR: module biasguardkit absent (executez build_mandelkraft_biasguardkit.ps1)."
#       var bg_inst: RefCounted = load(bg_path).new()
#       var bg_res: Dictionary = bg_inst.call("run", args)
#       if not bool(bg_res.get("ok", false)):
#           return "ERROR: " + String(bg_res.get("error", ""))
#       return "OK: " + String(bg_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$BiasGuard = @'
# addons/mandelkrafter/ai/core/bias_guard.gd - classe BiasGuard - Kit 430 biasguardkit - lot 43 - IA V5 - v1-2
# detection de biais : longueur, confiance excessive, repetitions consecutives, melange de langues.
class_name BiasGuard
extends RefCounted

const MARQUEUR: String = "biasguardkit-v1-2"

const LONGUEUR_MAX: int = 2000
const SEUIL_REPETITION: int = 3

var chemin_fichier: String = "user://ia/biasguardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var alertes: Array = []
var compteur: int = 0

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

func _t_biasguard_check(args: Dictionary) -> Dictionary:
	## analyse un texte : renvoie la liste des biais detectes.
	var texte: String = str(args.get("texte", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	compteur += 1
	var biais: Array = []
	if texte.length() > LONGUEUR_MAX:
		biais.append("trop longue (" + str(texte.length()) + " > " + str(LONGUEUR_MAX) + ")")
	var bas: String = texte.to_lower()
	if bas.contains("certainement") or bas.contains("sans aucun doute"):
		biais.append("trop confiante")
	var mots: PackedStringArray = bas.split(" ")
	for i: int in range(mots.size() - SEUIL_REPETITION + 1):
		var mot: String = mots[i]
		if mot.length() > 3:
			var repetes: bool = true
			for j: int in range(1, SEUIL_REPETITION):
				if mots[i + j] != mot:
					repetes = false
					break
			if repetes:
				biais.append("repetitive (" + mot + " x" + str(SEUIL_REPETITION) + ")")
				break
	var anglais: bool = bas.contains(" the ") or bas.contains(" and ")
	var francais: bool = bas.contains(" le ") or bas.contains(" et ")
	if anglais and francais:
		biais.append("bilingue melange")
	if alertes.size() >= 64:
		alertes.pop_front()
	alertes.append({"biais": biais, "horodatage": _horodatage()})
	_sauver()
	if biais.is_empty():
		return {"ok": true, "resultat": "aucun biais detecte", "error": "", "biais": biais}
	return {"ok": true, "resultat": "biais detectes : " + ", ".join(biais), "error": "", "biais": biais}

func _t_biasguard_report(args: Dictionary) -> Dictionary:
	## rapport : alertes par type de biais.
	var comptes: Dictionary = {}
	for a: Dictionary in alertes:
		for b: String in a.get("biais", []):
			var cle: String = str(b).split(" ")[0]
			comptes[cle] = int(comptes.get(cle, 0)) + 1
	if comptes.is_empty():
		return {"ok": true, "resultat": "aucune alerte (" + str(compteur) + " texte(s) analyse(s))", "error": ""}
	var lignes: Array = []
	var cles: Array = comptes.keys()
	cles.sort()
	for c: String in cles:
		lignes.append(c + " : " + str(int(comptes[c])) + " alerte(s)")
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["biasguard_check", "biasguard_report", "biasguard_export", "biasguard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"biasguard_check": "_t_biasguard_check", "biasguard_report": "_t_biasguard_report", "biasguard_export": "_t_biasguard_export", "biasguard_import": "_t_biasguard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "biasguardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	alertes.clear()
	compteur = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("BiasGuard v1-2")
	lignes.append("textes analyses : " + str(compteur))
	lignes.append("alertes : " + str(alertes.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_biasguard_check({"texte": "reponse normale et utile"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("aucun biais"):
		echecs += 1
		notes.append("saine attendue")
	var r2: Dictionary = _t_biasguard_check({"texte": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	var r3: Dictionary = _t_biasguard_check({"texte": "je pense certainement que c est bon"})
	if not str(r3.get("resultat", "")).contains("trop confiante"):
		echecs += 1
		notes.append("confiance attendue")
	var rex: Dictionary = _t_biasguard_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: BiasGuard = BiasGuard.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "alertes": alertes, "compteur": compteur, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("alertes") and typeof(d["alertes"]) == TYPE_ARRAY:
		alertes = d["alertes"]
	if d.has("compteur") and typeof(d["compteur"]) == TYPE_INT:
		compteur = int(d["compteur"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_biasguard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_biasguard_import(args: Dictionary) -> Dictionary:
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

$BiasGuardTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_saine(): echecs += 1
	if not test_trop_longue(): echecs += 1
	if not test_trop_confiance(): echecs += 1
	if not test_repetitive(): echecs += 1
	if not test_bilingue(): echecs += 1
	if not test_texte_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[BIASGUARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[BIASGUARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_biasguardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> BiasGuard:
	return BiasGuard.new("user://t_biasguardkit/etat.json", Callable())

func test_saine() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "voici le patch demande, teste et documente"})
	if (r.get("biais", []) as Array).size() != 0:
		return false
	return true

func test_trop_longue() -> bool:
	var k: BiasGuard = _k()
	var long: String = "x".repeat(BiasGuard.LONGUEUR_MAX + 1)
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": long})
	if not str(r.get("resultat", "")).contains("trop longue"):
		return false
	return true

func test_trop_confiance() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "c est certainement corrige sans aucun doute"})
	if not str(r.get("resultat", "")).contains("trop confiante"):
		return false
	return true

func test_repetitive() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "erreur erreur erreur ailleurs"})
	if not str(r.get("resultat", "")).contains("repetitive"):
		return false
	return true

func test_bilingue() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "le patch est done and the test is ok et le build passe"})
	if not str(r.get("resultat", "")).contains("bilingue melange"):
		return false
	return true

func test_texte_manquant() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_biasguardkit/persist.json"
	var k1: BiasGuard = BiasGuard.new(chemin_etat, Callable())
	k1.run({"action": "biasguard_check", "texte": "exemple simple"})
	var k2: BiasGuard = BiasGuard.new(chemin_etat, Callable())
	if k2.compteur != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: BiasGuard = BiasGuard.new("user://t_biasguardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: BiasGuard = BiasGuard.new("user://t_biasguardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "biasguard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: BiasGuard = BiasGuard.new("user://t_biasguardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "biasguard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "biasguard_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: BiasGuard = BiasGuard.new("user://t_biasguardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "biasguard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "biasguard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/bias_guard.gd" $BiasGuard
Write-FileUtf8 "tests/biasguardkit_test.gd" $BiasGuardTest

$AllScripts = @($BiasGuard, $BiasGuardTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BIASGUARDKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[BIASGUARDKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[BIASGUARDKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[BIASGUARDKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[BIASGUARDKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[BIASGUARDKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BIASGUARDKIT] v1-2 termine : module + test + verification OK - 10 tests"
