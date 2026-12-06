# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe regexbuilderkit
# Module cible : addons/mandelkrafter/ai/tools/regex_builder.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_regexbuilderkit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 483/500 regexbuilderkit : RegexBuilder (UTILITAIRES V2)
# constructeur de regex assiste : motifs courants declares (nombre, chemin, date), explication pas a pas, test sur exemples, plafonds.
# TOOLs : regexbuilder_build, regexbuilder_test, regexbuilder_export, regexbuilder_import, aide, reset, version (7 TOOL(s))
# (v1-2) regexbuilder_export / regexbuilder_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : regexmini.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "regexbuilder_build":
#       var rb_path: String = "res://addons/mandelkrafter/ai/tools/regex_builder.gd"
#       if not ResourceLoader.exists(rb_path):
#           return "ERROR: module regexbuilderkit absent (executez build_mandelkraft_regexbuilderkit.ps1)."
#       var rb_inst: RefCounted = load(rb_path).new()
#       var rb_res: Dictionary = rb_inst.call("run", args)
#       if not bool(rb_res.get("ok", false)):
#           return "ERROR: " + String(rb_res.get("error", ""))
#       return "OK: " + String(rb_res.get("resultat", ""))
#   "regexbuilder_test":
#       var rb2_path: String = "res://addons/mandelkrafter/ai/tools/regex_builder.gd"
#       if not ResourceLoader.exists(rb2_path):
#           return "ERROR: module regexbuilderkit absent (executez build_mandelkraft_regexbuilderkit.ps1)."
#       var rb2_inst: RefCounted = load(rb2_path).new()
#       var rb2_res: Dictionary = rb2_inst.call("run", args)
#       if not bool(rb2_res.get("ok", false)):
#           return "ERROR: " + String(rb2_res.get("error", ""))
#       return "OK: " + String(rb2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$RegexBuilder = @'
# addons/mandelkrafter/ai/tools/regex_builder.gd - classe RegexBuilder - Kit 483 regexbuilderkit - lot 49 - UTILITAIRES V2 - v1-2
# regex : motifs nommes (nombre, chemin, date), explication, test sur exemples.
class_name RegexBuilder
extends RefCounted

const MARQUEUR: String = "regexbuilderkit-v1-2"

const MOTIFS: Dictionary = {"nombre": "[0-9]+", "chemin": "[a-zA-Z0-9_/]+", "date": "[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]"}

var chemin_fichier: String = "user://ia/regexbuilderkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var motifs_batis: Array = []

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

func _t_regexbuilder_build(args: Dictionary) -> Dictionary:
	## construit une regex depuis des motifs nommes, avec explication.
	var noms: Array = args.get("motifs", [])
	if noms.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucun motif demande"}
	var morceaux: Array = []
	var explication: Array = []
	for n: String in noms:
		var nom: String = str(n)
		if not MOTIFS.has(nom):
			return {"ok": false, "resultat": "", "error": "motif inconnu : " + nom}
		morceaux.append(str(MOTIFS[nom]))
		explication.append(nom + " -> " + str(MOTIFS[nom]))
	var regex: String = "^" + "".join(morceaux) + "$"
	motifs_batis.append(regex)
	_sauver()
	return {"ok": true, "resultat": regex + "\n" + "\n".join(explication), "error": "", "regex": regex}

func _t_regexbuilder_test(args: Dictionary) -> Dictionary:
	## teste une regex sur des exemples.
	var regex: String = str(args.get("regex", ""))
	var exemples: Array = args.get("exemples", [])
	if regex == "" or exemples.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "regex ou exemples manquants"}
	var re: RegEx = RegEx.new()
	if re.compile(regex) != OK:
		return {"ok": false, "resultat": "", "error": "regex invalide"}
	var resultats: Array = []
	for e: String in exemples:
		var s: String = str(e)
		resultats.append(s + " : " + ("ok" if re.search(s) != null else "non"))
	return {"ok": true, "resultat": "\n".join(resultats), "error": ""}

const ACTIONS: Array = ["regexbuilder_build", "regexbuilder_test", "regexbuilder_export", "regexbuilder_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"regexbuilder_build": "_t_regexbuilder_build", "regexbuilder_test": "_t_regexbuilder_test", "regexbuilder_export": "_t_regexbuilder_export", "regexbuilder_import": "_t_regexbuilder_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "regexbuilderkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	motifs_batis.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("RegexBuilder v1-2")
	lignes.append("motifs disponibles : " + str(MOTIFS.keys()))
	lignes.append("regex batis : " + str(motifs_batis.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_regexbuilder_build({"motifs": ["nombre"]})
	if not bool(r1.get("ok", false)) or str(r1.get("regex", "")) != "^[0-9]+$":
		echecs += 1
		notes.append("motif nombre attendu")
	var r2: Dictionary = _t_regexbuilder_build({"motifs": ["inconnu"]})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("motif inconnu accepte")
	var r3: Dictionary = _t_regexbuilder_test({"regex": "^[0-9]+$", "exemples": ["42", "abc"]})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("42 : ok"):
		echecs += 1
		notes.append("test regex attendu")
	var rex: Dictionary = _t_regexbuilder_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: RegexBuilder = RegexBuilder.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "motifs_batis": motifs_batis, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("motifs_batis") and typeof(d["motifs_batis"]) == TYPE_ARRAY:
		motifs_batis = d["motifs_batis"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_regexbuilder_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_regexbuilder_import(args: Dictionary) -> Dictionary:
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

$RegexBuilderTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_motif_nombre(): echecs += 1
	if not test_motifs_combines(): echecs += 1
	if not test_motif_inconnu(): echecs += 1
	if not test_explication(): echecs += 1
	if not test_exemples_ok_et_non(): echecs += 1
	if not test_regex_invalide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[REGEXBUILDERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[REGEXBUILDERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_regexbuilderkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> RegexBuilder:
	return RegexBuilder.new("user://t_regexbuilderkit/etat.json", Callable())

func test_motif_nombre() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["nombre"]})
	if str(r.get("regex", "")) != "^[0-9]+$":
		return false
	return true

func test_motifs_combines() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["nombre", "chemin"]})
	if str(r.get("regex", "")) != "^[0-9]+[a-zA-Z0-9_/]+$":
		return false
	return true

func test_motif_inconnu() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["zz"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_explication() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["date"]})
	if not str(r.get("resultat", "")).contains("date -> [0-9]"):
		return false
	return true

func test_exemples_ok_et_non() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_test", "regex": "^[0-9]+$", "exemples": ["7", "x"]})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("7 : ok") or not texte.contains("x : non"):
		return false
	return true

func test_regex_invalide() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_test", "regex": "*", "exemples": ["a"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_regexbuilderkit/persist.json"
	var k1: RegexBuilder = RegexBuilder.new(chemin_etat, Callable())
	k1.run({"action": "regexbuilder_build", "motifs": ["nombre"]})
	var k2: RegexBuilder = RegexBuilder.new(chemin_etat, Callable())
	if k2.motifs_batis.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "regexbuilder_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "regexbuilder_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "regexbuilder_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "regexbuilder_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "regexbuilder_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/regex_builder.gd" $RegexBuilder
Write-FileUtf8 "tests/regexbuilderkit_test.gd" $RegexBuilderTest

$AllScripts = @($RegexBuilder, $RegexBuilderTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[REGEXBUILDERKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[REGEXBUILDERKIT] err walrus" }; $ss = $s -replace '"(?:[^"\\]|\\.)*"', '""'; $ss = $ss -replace "'(?:[^'\\]|\\.)*'", "''"; $oa = ([regex]::Matches($ss, '\{')).Count; $fa = ([regex]::Matches($ss, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[REGEXBUILDERKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($ss, '\(')).Count; $fb = ([regex]::Matches($ss, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[REGEXBUILDERKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($ss, '\[')).Count; $fc = ([regex]::Matches($ss, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[REGEXBUILDERKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[REGEXBUILDERKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[REGEXBUILDERKIT] v1-2 termine : module + test + verification OK - 10 tests"
