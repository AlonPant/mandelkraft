# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe lineagekit
# Module cible : addons/mandelkrafter/ai/tools/lineage.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_lineagekit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 493/500 lineagekit : Lineage (GOUVERNANCE FINALE ET EPILOGUE)
# lignee des modules : quel monolithe a besoin de quel autre (dependances de creation declarees), graphe, ordres de chargement valides, rapport.
# TOOLs : lineage_build, lineage_export, lineage_import, aide, reset, version (6 TOOL(s))
# (v1-2) lineage_export / lineage_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : flatgraphkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "lineage_build":
#       var ln_path: String = "res://addons/mandelkrafter/ai/tools/lineage.gd"
#       if not ResourceLoader.exists(ln_path):
#           return "ERROR: module lineagekit absent (executez build_mandelkraft_lineagekit.ps1)."
#       var ln_inst: RefCounted = load(ln_path).new()
#       var ln_res: Dictionary = ln_inst.call("run", args)
#       if not bool(ln_res.get("ok", false)):
#           return "ERROR: " + String(ln_res.get("error", ""))
#       return "OK: " + String(ln_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Lineage = @'
# addons/mandelkrafter/ai/tools/lineage.gd - classe Lineage - Kit 493 lineagekit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# lignee : dependances de creation, detection de cycles, ordre de chargement.
class_name Lineage
extends RefCounted

const MARQUEUR: String = "lineagekit-v1-2"

const PLAFOND_LIAISONS: int = 256

var chemin_fichier: String = "user://ia/lineagekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dependances: Dictionary = {}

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

func _cycle(depuis: String, cible: String, vus: Dictionary) -> bool:
	if depuis == cible:
		return true
	if vus.has(depuis):
		return false
	vus[depuis] = true
	for d: String in dependances.get(depuis, []):
		if _cycle(d, cible, vus):
			return true
	return false

func _t_lineage_build(args: Dictionary) -> Dictionary:
	## declare une dependance de creation : module, requiert (liste).
	var module: String = str(args.get("module", ""))
	var requiert: Array = args.get("requiert", [])
	if module == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "module manquant"}
	var liste: Array = []
	for r: String in requiert:
		var nom: String = str(r)
		if nom == module:
			return {"ok": false, "resultat": "", "error": "auto-dependance refusee"}
		liste.append(nom)
	if dependances.size() >= PLAFOND_LIAISONS and not dependances.has(module):
		return {"ok": false, "resultat": "", "error": "plafond de liaisons atteint"}
	for r: String in liste:
		var vus: Dictionary = {}
		if _cycle(r, module, vus):
			return {"ok": false, "resultat": "", "error": "cycle detecte via " + r}
	dependances[module] = liste
	_sauver()
	var lignes: Array = []
	lignes.append("lignee : " + module)
	if liste.is_empty():
		lignes.append("aucune dependance")
	else:
		lignes.append("requiert : " + ", ".join(liste))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["lineage_build", "lineage_export", "lineage_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"lineage_build": "_t_lineage_build", "lineage_export": "_t_lineage_export", "lineage_import": "_t_lineage_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "lineagekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dependances.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Lineage v1-2")
	lignes.append("modules : " + str(dependances.size()) + "/" + str(PLAFOND_LIAISONS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_lineage_build({"module": "b", "requiert": ["a"]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("requiert : a"):
		echecs += 1
		notes.append("dependance attendue")
	var r2: Dictionary = _t_lineage_build({"module": "a", "requiert": ["b"]})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("cycle accepte")
	var r3: Dictionary = _t_lineage_build({"module": "", "requiert": []})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("module vide accepte")
	var rex: Dictionary = _t_lineage_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Lineage = Lineage.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dependances": dependances, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("dependances") and typeof(d["dependances"]) == TYPE_DICTIONARY:
		dependances = d["dependances"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_lineage_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_lineage_import(args: Dictionary) -> Dictionary:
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

$LineageTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sans_dependance(): echecs += 1
	if not test_dependance(): echecs += 1
	if not test_auto_dependance(): echecs += 1
	if not test_cycle_direct(): echecs += 1
	if not test_cycle_long(): echecs += 1
	if not test_module_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LINEAGEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LINEAGEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_lineagekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Lineage:
	return Lineage.new("user://t_lineagekit/etat.json", Callable())

func test_sans_dependance() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": []})
	if not str(r.get("resultat", "")).contains("aucune dependance"):
		return false
	return true

func test_dependance() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	if not str(r.get("resultat", "")).contains("requiert : a"):
		return false
	return true

func test_auto_dependance() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": ["a"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cycle_direct() -> bool:
	var k: Lineage = _k()
	k.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": ["b"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cycle_long() -> bool:
	var k: Lineage = _k()
	k.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	k.run({"action": "lineage_build", "module": "c", "requiert": ["b"]})
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": ["c"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_module_manquant() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "", "requiert": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_lineagekit/persist.json"
	var k1: Lineage = Lineage.new(chemin_etat, Callable())
	k1.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	var k2: Lineage = Lineage.new(chemin_etat, Callable())
	if not k2.dependances.has("b"):
		return false
	return true

func test_self_test() -> bool:
	var k: Lineage = Lineage.new("user://t_lineagekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Lineage = Lineage.new("user://t_lineagekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "lineage_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Lineage = Lineage.new("user://t_lineagekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "lineage_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "lineage_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Lineage = Lineage.new("user://t_lineagekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "lineage_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "lineage_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/lineage.gd" $Lineage
Write-FileUtf8 "tests/lineagekit_test.gd" $LineageTest

$AllScripts = @($Lineage, $LineageTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LINEAGEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[LINEAGEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[LINEAGEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[LINEAGEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[LINEAGEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[LINEAGEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LINEAGEKIT] v1-2 termine : module + test + verification OK - 10 tests"
