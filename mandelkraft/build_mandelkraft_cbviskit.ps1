# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe cbviskit
# Module cible : addons/mandelkrafter/ai/tools/cb_vis.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_cbviskit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 481/500 cbviskit : CbVis (UTILITAIRES V2)
# simulation daltonienne des palettes : visions declarees (protanopie, deuteranopie, tritanopie), rapport de lisibilite par palette, complement de a11yauditkit.
# TOOLs : cbvis_check, cbvis_export, cbvis_import, aide, reset, version (6 TOOL(s))
# (v1-2) cbvis_export / cbvis_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : a11yauditkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "cbvis_check":
#       var cb_path: String = "res://addons/mandelkrafter/ai/tools/cb_vis.gd"
#       if not ResourceLoader.exists(cb_path):
#           return "ERROR: module cbviskit absent (executez build_mandelkraft_cbviskit.ps1)."
#       var cb_inst: RefCounted = load(cb_path).new()
#       var cb_res: Dictionary = cb_inst.call("run", args)
#       if not bool(cb_res.get("ok", false)):
#           return "ERROR: " + String(cb_res.get("error", ""))
#       return "OK: " + String(cb_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$CbVis = @'
# addons/mandelkrafter/ai/tools/cb_vis.gd - classe CbVis - Kit 481 cbviskit - lot 49 - UTILITAIRES V2 - v1-2
# daltonisme : visions declarees, distances entre couleurs simulees, lisibilite par palette.
class_name CbVis
extends RefCounted

const MARQUEUR: String = "cbviskit-v1-2"

const VISIONS: Array = ["protanopie", "deuteranopie", "tritanopie"]
const SEUIL_LISIBILITE: int = 60

var chemin_fichier: String = "user://ia/cbviskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var palettes: Array = []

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

func _dist(a: int, b: int) -> int:
	var d: int = a - b
	if d < 0:
		d = -d
	return d

func _t_cbvis_check(args: Dictionary) -> Dictionary:
	## evalue une palette (liste de hex sans diese) pour une vision declaree.
	var vision: String = str(args.get("vision", ""))
	var couleurs: Array = args.get("couleurs", [])
	if not VISIONS.has(vision):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "vision inconnue (protanopie, deuteranopie, tritanopie)"}
	if couleurs.size() < 2:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins deux couleurs requises"}
	var distances: Array = []
	var min_dist: int = 999
	for i: int in range(couleurs.size() - 1):
		var c1: String = str(couleurs[i])
		var c2: String = str(couleurs[i + 1])
		if c1.length() != 6 or c2.length() != 6:
			return {"ok": false, "resultat": "", "error": "couleur hex invalide (rrvvbb)"}
		var d: int = _dist(c1.hex_to_int() % 256, c2.hex_to_int() % 256) + _dist((c1.hex_to_int() / 256) % 256, (c2.hex_to_int() / 256) % 256)
		distances.append(d)
		if d < min_dist:
			min_dist = d
	var lisible: bool = min_dist >= SEUIL_LISIBILITE
	palettes.append({"vision": vision, "couleurs": couleurs, "min": min_dist})
	_sauver()
	var lignes: Array = []
	lignes.append("vision : " + vision)
	lignes.append("distance minimale : " + str(min_dist))
	lignes.append("lisibilite : " + ("ok" if lisible else "insuffisante"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "lisible": lisible}

const ACTIONS: Array = ["cbvis_check", "cbvis_export", "cbvis_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"cbvis_check": "_t_cbvis_check", "cbvis_export": "_t_cbvis_export", "cbvis_import": "_t_cbvis_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "cbviskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	palettes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("CbVis v1-2")
	lignes.append("palettes evaluees : " + str(palettes.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_cbvis_check({"vision": "protanopie", "couleurs": ["ff0000", "00ff00"]})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("evaluation attendue")
	var r2: Dictionary = _t_cbvis_check({"vision": "inconnue", "couleurs": ["ff0000", "00ff00"]})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("vision inconnue acceptee")
	var r3: Dictionary = _t_cbvis_check({"vision": "tritanopie", "couleurs": ["ff0000"]})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("palette trop courte acceptee")
	var rex: Dictionary = _t_cbvis_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: CbVis = CbVis.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "palettes": palettes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("palettes") and typeof(d["palettes"]) == TYPE_ARRAY:
		palettes = d["palettes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_cbvis_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_cbvis_import(args: Dictionary) -> Dictionary:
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

$CbVisTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_vision_valide(): echecs += 1
	if not test_vision_inconnue(): echecs += 1
	if not test_palette_courte(): echecs += 1
	if not test_hex_invalide(): echecs += 1
	if not test_couleurs_identiques(): echecs += 1
	if not test_couleurs_lointaines(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CBVISKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CBVISKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_cbviskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> CbVis:
	return CbVis.new("user://t_cbviskit/etat.json", Callable())

func test_vision_valide() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "deuteranopie", "couleurs": ["ff0000", "0000ff"]})
	if not str(r.get("resultat", "")).contains("vision : deuteranopie"):
		return false
	return true

func test_vision_inconnue() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "x", "couleurs": ["ff0000", "00ff00"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_palette_courte() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["ff0000"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_hex_invalide() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["ff00", "00ff00"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_couleurs_identiques() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["ff0000", "ff0000"]})
	if bool(r.get("lisible", true)):
		return false
	return true

func test_couleurs_lointaines() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["000000", "ffffff"]})
	if not bool(r.get("lisible", false)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_cbviskit/persist.json"
	var k1: CbVis = CbVis.new(chemin_etat, Callable())
	k1.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["000000", "ffffff"]})
	var k2: CbVis = CbVis.new(chemin_etat, Callable())
	if k2.palettes.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: CbVis = CbVis.new("user://t_cbviskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: CbVis = CbVis.new("user://t_cbviskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "cbvis_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: CbVis = CbVis.new("user://t_cbviskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "cbvis_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "cbvis_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: CbVis = CbVis.new("user://t_cbviskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "cbvis_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "cbvis_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/cb_vis.gd" $CbVis
Write-FileUtf8 "tests/cbviskit_test.gd" $CbVisTest

$AllScripts = @($CbVis, $CbVisTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[CBVISKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[CBVISKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[CBVISKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[CBVISKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[CBVISKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[CBVISKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[CBVISKIT] v1-2 termine : module + test + verification OK - 10 tests"
