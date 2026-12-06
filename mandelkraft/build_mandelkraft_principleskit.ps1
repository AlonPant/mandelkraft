# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe principleskit
# Module cible : addons/mandelkrafter/ai/core/principles.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_principleskit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 496/500 principleskit : Principles (GOUVERNANCE FINALE ET EPILOGUE)
# principes du projet : liste courte verrouillee (100 % local, aucune marque, ascii pur, plafonds partout), verification de conformite des livraisons, rapport, complement de convlintkit (style) par les principes.
# TOOLs : principles_check, principles_list, principles_export, principles_import, aide, reset, version (7 TOOL(s))
# (v1-2) principles_export / principles_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : convlintkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "principles_check":
#       var pr_path: String = "res://addons/mandelkrafter/ai/core/principles.gd"
#       if not ResourceLoader.exists(pr_path):
#           return "ERROR: module principleskit absent (executez build_mandelkraft_principleskit.ps1)."
#       var pr_inst: RefCounted = load(pr_path).new()
#       var pr_res: Dictionary = pr_inst.call("run", args)
#       if not bool(pr_res.get("ok", false)):
#           return "ERROR: " + String(pr_res.get("error", ""))
#       return "OK: " + String(pr_res.get("resultat", ""))
#   "principles_list":
#       var pr2_path: String = "res://addons/mandelkrafter/ai/core/principles.gd"
#       if not ResourceLoader.exists(pr2_path):
#           return "ERROR: module principleskit absent (executez build_mandelkraft_principleskit.ps1)."
#       var pr2_inst: RefCounted = load(pr2_path).new()
#       var pr2_res: Dictionary = pr2_inst.call("run", args)
#       if not bool(pr2_res.get("ok", false)):
#           return "ERROR: " + String(pr2_res.get("error", ""))
#       return "OK: " + String(pr2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Principles = @'
# addons/mandelkrafter/ai/core/principles.gd - classe Principles - Kit 496 principleskit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# principes : liste verrouillee, verification de conformite d une livraison, rapport.
class_name Principles
extends RefCounted

const MARQUEUR: String = "principleskit-v1-2"

const PRINCIPES: Array = ["100 pourcent local", "aucune marque", "ascii pur", "plafonds partout", "tests headless"]

var chemin_fichier: String = "user://ia/principleskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var verifications: Array = []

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

func _t_principles_list(args: Dictionary) -> Dictionary:
	## liste les principes verrouilles.
	var lignes: Array = []
	for i: int in range(PRINCIPES.size()):
		lignes.append(str(i + 1) + ". " + str(PRINCIPES[i]))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "principes": PRINCIPES}

func _t_principles_check(args: Dictionary) -> Dictionary:
	## verifie la conformite d une livraison : local, marque, ascii, plafonds, tests (booleans).
	var nom: String = str(args.get("livraison", ""))
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "livraison manquante"}
	var checks: Dictionary = {
		"100 pourcent local": bool(args.get("local", true)),
		"aucune marque": bool(args.get("sans_marque", true)),
		"ascii pur": bool(args.get("ascii", true)),
		"plafonds partout": bool(args.get("plafonds", true)),
		"tests headless": bool(args.get("tests", true))
	}
	var manquants: Array = []
	for p: String in PRINCIPES:
		if not bool(checks[p]):
			manquants.append(p)
	verifications.append({"livraison": nom, "manquants": manquants})
	_sauver()
	var lignes: Array = []
	lignes.append("livraison : " + nom)
	lignes.append("principes violes : " + (", ".join(manquants) if manquants.size() > 0 else "aucun"))
	lignes.append("conformite : " + ("OK" if manquants.is_empty() else "REFUSEE"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "conforme": manquants.is_empty()}

const ACTIONS: Array = ["principles_check", "principles_list", "principles_export", "principles_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"principles_check": "_t_principles_check", "principles_list": "_t_principles_list", "principles_export": "_t_principles_export", "principles_import": "_t_principles_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "principleskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	verifications.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Principles v1-2")
	lignes.append("principes verrouilles : " + str(PRINCIPES.size()))
	lignes.append("verifications : " + str(verifications.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_principles_list({})
	if not bool(r1.get("ok", false)) or (r1.get("principes", []) as Array).size() != 5:
		echecs += 1
		notes.append("cinq principes attendus")
	var r2: Dictionary = _t_principles_check({"livraison": "l1"})
	if not bool(r2.get("ok", false)) or not bool(r2.get("conforme", false)):
		echecs += 1
		notes.append("conformite attendue")
	var r3: Dictionary = _t_principles_check({"livraison": "l2", "ascii": false})
	if not bool(r3.get("ok", false)) or bool(r3.get("conforme", true)):
		echecs += 1
		notes.append("rejet attendu")
	var rex: Dictionary = _t_principles_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Principles = Principles.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "verifications": verifications, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("verifications") and typeof(d["verifications"]) == TYPE_ARRAY:
		verifications = d["verifications"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_principles_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_principles_import(args: Dictionary) -> Dictionary:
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

$PrinciplesTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_liste_principes(): echecs += 1
	if not test_conforme(): echecs += 1
	if not test_violation_ascii(): echecs += 1
	if not test_violation_multiple(): echecs += 1
	if not test_livraison_manquante(): echecs += 1
	if not test_compteur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PRINCIPLESKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PRINCIPLESKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_principleskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Principles:
	return Principles.new("user://t_principleskit/etat.json", Callable())

func test_liste_principes() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_list"})
	if not str(r.get("resultat", "")).contains("1. 100 pourcent local"):
		return false
	return true

func test_conforme() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": "l"})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_violation_ascii() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": "l", "ascii": false})
	if bool(r.get("conforme", true)) or not str(r.get("resultat", "")).contains("ascii pur"):
		return false
	return true

func test_violation_multiple() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": "l", "local": false, "tests": false})
	if bool(r.get("conforme", true)):
		return false
	return true

func test_livraison_manquante() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur() -> bool:
	var k: Principles = _k()
	k.run({"action": "principles_check", "livraison": "l1"})
	k.run({"action": "principles_check", "livraison": "l2"})
	if not str(k.rapport()).contains("verifications : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_principleskit/persist.json"
	var k1: Principles = Principles.new(chemin_etat, Callable())
	k1.run({"action": "principles_check", "livraison": "l"})
	var k2: Principles = Principles.new(chemin_etat, Callable())
	if k2.verifications.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: Principles = Principles.new("user://t_principleskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Principles = Principles.new("user://t_principleskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "principles_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Principles = Principles.new("user://t_principleskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "principles_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "principles_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Principles = Principles.new("user://t_principleskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "principles_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "principles_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/principles.gd" $Principles
Write-FileUtf8 "tests/principleskit_test.gd" $PrinciplesTest

$AllScripts = @($Principles, $PrinciplesTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PRINCIPLESKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PRINCIPLESKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PRINCIPLESKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PRINCIPLESKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PRINCIPLESKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PRINCIPLESKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PRINCIPLESKIT] v1-2 termine : module + test + verification OK - 10 tests"
