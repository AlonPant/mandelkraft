# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe classnameregkit
# Module cible : addons/mandelkrafter/ai/tools/classname_reg.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_classnameregkit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 468/500 classnameregkit : ClassNameReg (GODOT SPECIFIQUE V2)
# registre des class_name : unicite globale, collisions avec les autoloads, conventions de nommage, rapport, complement de convlintkit, lecture seule.
# TOOLs : classnamereg_scan, classnamereg_export, classnamereg_import, aide, reset, version (6 TOOL(s))
# (v1-2) classnamereg_export / classnamereg_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : convlintkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "classnamereg_scan":
#       var cn_path: String = "res://addons/mandelkrafter/ai/tools/classname_reg.gd"
#       if not ResourceLoader.exists(cn_path):
#           return "ERROR: module classnameregkit absent (executez build_mandelkraft_classnameregkit.ps1)."
#       var cn_inst: RefCounted = load(cn_path).new()
#       var cn_res: Dictionary = cn_inst.call("run", args)
#       if not bool(cn_res.get("ok", false)):
#           return "ERROR: " + String(cn_res.get("error", ""))
#       return "OK: " + String(cn_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ClassNameReg = @'
# addons/mandelkrafter/ai/tools/classname_reg.gd - classe ClassNameReg - Kit 468 classnameregkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# class_name : fichier -> nom ; unicite, collisions autoloads, convention PascalCase, lecture seule.
class_name ClassNameReg
extends RefCounted

const MARQUEUR: String = "classnameregkit-v1-2"

const PLAFOND_CLASSES: int = 256

var chemin_fichier: String = "user://ia/classnameregkit.json"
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

func _est_pascalcase(nom: String) -> bool:
	## convention : commence par une majuscule, lettres et chiffres uniquement.
	if nom == "":
		return false
	var premier: String = nom.substr(0, 1)
	if premier != premier.to_upper() or premier == premier.to_lower():
		return false
	for c: String in nom:
		var ok: bool = (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9")
		if not ok:
			return false
	return true

func _t_classnamereg_scan(args: Dictionary) -> Dictionary:
	## scanne : classes : {fichier: nom} ; autoloads : [noms].
	var classes: Dictionary = args.get("classes", {})
	if classes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "classes manquantes"}
	var autoloads: Array = args.get("autoloads", [])
	var vus: Dictionary = {}
	var doublons: Array = []
	var collisions: Array = []
	var conventions: Array = []
	var nb: int = 0
	for f: String in classes:
		var nom: String = str(classes[f])
		if nb >= PLAFOND_CLASSES:
			break
		nb += 1
		if vus.has(nom):
			doublons.append(nom + " (" + str(vus[nom]) + " et " + f + ")")
		else:
			vus[nom] = f
		if autoloads.has(nom):
			collisions.append(nom + " en collision avec un autoload")
		if not _est_pascalcase(nom):
			conventions.append(f + " : " + nom + " (PascalCase attendu)")
	var lignes: Array = []
	lignes.append("classes : " + str(nb) + "/" + str(PLAFOND_CLASSES))
	lignes.append("doublons : " + str(doublons.size()))
	lignes.append("collisions autoloads : " + str(collisions.size()))
	lignes.append("conventions : " + str(conventions.size()))
	for c: String in conventions:
		lignes.append(c)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "doublons": doublons, "collisions": collisions}

const ACTIONS: Array = ["classnamereg_scan", "classnamereg_export", "classnamereg_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"classnamereg_scan": "_t_classnamereg_scan", "classnamereg_export": "_t_classnamereg_export", "classnamereg_import": "_t_classnamereg_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "classnameregkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ClassNameReg v1-2")
	lignes.append("plafond classes : " + str(PLAFOND_CLASSES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_classnamereg_scan({"classes": {"a.gd": "MaClasse"}, "autoloads": []})
	if not bool(r1.get("ok", false)) or int(r1.get("doublons", []).size()) != 0 or int(r1.get("collisions", []).size()) != 0:
		echecs += 1
		notes.append("classe valide attendue")
	var r2: Dictionary = _t_classnamereg_scan({"classes": {"a.gd": "X", "b.gd": "X"}})
	if not bool(r2.get("ok", false)) or int(r2.get("doublons", []).size()) != 1:
		echecs += 1
		notes.append("doublon attendu")
	var r3: Dictionary = _t_classnamereg_scan({"classes": {"a.gd": "ma_classe"}, "autoloads": []})
	if not bool(r3.get("ok", false)) or int(r3.get("conventions", []).size()) != 1:
		echecs += 1
		notes.append("convention attendue")
	var rex: Dictionary = _t_classnamereg_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ClassNameReg = ClassNameReg.new()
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

func _t_classnamereg_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_classnamereg_import(args: Dictionary) -> Dictionary:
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

$ClassNameRegTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_classe_valide(): echecs += 1
	if not test_doublon(): echecs += 1
	if not test_collision_autoload(): echecs += 1
	if not test_convention_minuscule(): echecs += 1
	if not test_convention_underscore(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CLASSNAMEREGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CLASSNAMEREGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_classnameregkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ClassNameReg:
	return ClassNameReg.new("user://t_classnameregkit/etat.json", Callable())

func test_classe_valide() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "Valide"}, "autoloads": []})
	if int(r.get("doublons", []).size()) != 0 or int(r.get("collisions", []).size()) != 0:
		return false
	return true

func test_doublon() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "X", "b": "X"}})
	if int(r.get("doublons", []).size()) != 1:
		return false
	return true

func test_collision_autoload() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "Glob"}, "autoloads": ["Glob"]})
	if int(r.get("collisions", []).size()) != 1:
		return false
	return true

func test_convention_minuscule() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "minuscule"}, "autoloads": []})
	if int(r.get("conventions", []).size()) != 1:
		return false
	return true

func test_convention_underscore() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "Ma_Classe"}, "autoloads": []})
	if int(r.get("conventions", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {}, "autoloads": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_classnameregkit/persist.json"
	var k1: ClassNameReg = ClassNameReg.new(chemin_etat, Callable())
	k1.run({"action": "classnamereg_scan", "classes": {"a": "Valide"}, "autoloads": []})
	var k2: ClassNameReg = ClassNameReg.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "classnamereg_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "classnamereg_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "classnamereg_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "classnamereg_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "classnamereg_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/classname_reg.gd" $ClassNameReg
Write-FileUtf8 "tests/classnameregkit_test.gd" $ClassNameRegTest

$AllScripts = @($ClassNameReg, $ClassNameRegTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CLASSNAMEREGKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[CLASSNAMEREGKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[CLASSNAMEREGKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[CLASSNAMEREGKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[CLASSNAMEREGKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[CLASSNAMEREGKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CLASSNAMEREGKIT] v1-2 termine : module + test + verification OK - 10 tests"
