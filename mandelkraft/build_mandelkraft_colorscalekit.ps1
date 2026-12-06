# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe colorscalekit
# Module cible : addons/mandelkrafter/ai/tools/color_scale.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_colorscalekit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 490/500 colorscalekit : ColorScale (UTILITAIRES V2)
# echelles de couleurs continues : interpolation entre bornes, echantillonnage plafonne, sortie hex, pour les rapports et jauges, deterministe.
# TOOLs : colorscale_sample, colorscale_export, colorscale_import, aide, reset, version (6 TOOL(s))
# (v1-2) colorscale_export / colorscale_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : colorkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "colorscale_sample":
#       var cs_path: String = "res://addons/mandelkrafter/ai/tools/color_scale.gd"
#       if not ResourceLoader.exists(cs_path):
#           return "ERROR: module colorscalekit absent (executez build_mandelkraft_colorscalekit.ps1)."
#       var cs_inst: RefCounted = load(cs_path).new()
#       var cs_res: Dictionary = cs_inst.call("run", args)
#       if not bool(cs_res.get("ok", false)):
#           return "ERROR: " + String(cs_res.get("error", ""))
#       return "OK: " + String(cs_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ColorScale = @'
# addons/mandelkrafter/ai/tools/color_scale.gd - classe ColorScale - Kit 490 colorscalekit - lot 49 - UTILITAIRES V2 - v1-2
# echelles : interpolation lineaire entre deux hex, echantillonnage plafonne, deterministe.
class_name ColorScale
extends RefCounted

const MARQUEUR: String = "colorscalekit-v1-2"

const PLAFOND_ECHANTILLONS: int = 64

var chemin_fichier: String = "user://ia/colorscalekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var echelles: Array = []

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

func _canal(v: int) -> int:
	if v < 0:
		return 0
	if v > 255:
		return 255
	return v

func _t_colorscale_sample(args: Dictionary) -> Dictionary:
	## echantillonne une echelle : hex depart, hex arrivee, nombre de points.
	var depart: String = str(args.get("depart", ""))
	var arrivee: String = str(args.get("arrivee", ""))
	var nombre: int = int(args.get("nombre", 5))
	if depart.length() != 6 or arrivee.length() != 6:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "hex invalide (rrvvbb)"}
	if nombre < 2 or nombre > PLAFOND_ECHANTILLONS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nombre hors plafond (2-" + str(PLAFOND_ECHANTILLONS) + ")"}
	var d: int = depart.hex_to_int()
	var a: int = arrivee.hex_to_int()
	var dr: int = (d >> 16) & 255
	var dv: int = (d >> 8) & 255
	var db: int = d & 255
	var ar: int = (a >> 16) & 255
	var av: int = (a >> 8) & 255
	var ab: int = a & 255
	var couleurs: Array = []
	for i: int in range(nombre):
		var t: float = float(i) / float(nombre - 1)
		var r: int = _canal(dr + int(float(ar - dr) * t))
		var v: int = _canal(dv + int(float(av - dv) * t))
		var b: int = _canal(db + int(float(ab - db) * t))
		couleurs.append("%02x%02x%02x" % [r, v, b])
	echelles.append({"depart": depart, "arrivee": arrivee, "nombre": nombre})
	_sauver()
	return {"ok": true, "resultat": ", ".join(couleurs), "error": "", "couleurs": couleurs}

const ACTIONS: Array = ["colorscale_sample", "colorscale_export", "colorscale_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"colorscale_sample": "_t_colorscale_sample", "colorscale_export": "_t_colorscale_export", "colorscale_import": "_t_colorscale_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "colorscalekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	echelles.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ColorScale v1-2")
	lignes.append("echelles : " + str(echelles.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_colorscale_sample({"depart": "000000", "arrivee": "ffffff", "nombre": 3})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("000000"):
		echecs += 1
		notes.append("echelle attendue")
	var r2: Dictionary = _t_colorscale_sample({"depart": "zz", "arrivee": "ffffff", "nombre": 3})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("hex invalide accepte")
	var r3: Dictionary = _t_colorscale_sample({"depart": "000000", "arrivee": "ffffff", "nombre": 1})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("nombre trop petit accepte")
	var rex: Dictionary = _t_colorscale_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ColorScale = ColorScale.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "echelles": echelles, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("echelles") and typeof(d["echelles"]) == TYPE_ARRAY:
		echelles = d["echelles"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_colorscale_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_colorscale_import(args: Dictionary) -> Dictionary:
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

$ColorScaleTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_bornes(): echecs += 1
	if not test_milieu(): echecs += 1
	if not test_deterministe(): echecs += 1
	if not test_hex_invalide(): echecs += 1
	if not test_nombre_hors_plafond(): echecs += 1
	if not test_nombre_minimum(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[COLORSCALEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[COLORSCALEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_colorscalekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ColorScale:
	return ColorScale.new("user://t_colorscalekit/etat.json", Callable())

func test_bornes() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 3})
	var c: Array = r.get("couleurs", [])
	if c.size() != 3 or str(c[0]) != "000000" or str(c[2]) != "ffffff":
		return false
	return true

func test_milieu() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 3})
	var c: Array = r.get("couleurs", [])
	if str(c[1]) != "808080":
		return false
	return true

func test_deterministe() -> bool:
	var k: ColorScale = _k()
	var r1: Dictionary = k.run({"action": "colorscale_sample", "depart": "ff0000", "arrivee": "00ff00", "nombre": 5})
	var r2: Dictionary = k.run({"action": "colorscale_sample", "depart": "ff0000", "arrivee": "00ff00", "nombre": 5})
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return false
	return true

func test_hex_invalide() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "zzz", "arrivee": "ffffff", "nombre": 3})
	if bool(r.get("ok", true)):
		return false
	return true

func test_nombre_hors_plafond() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 100})
	if bool(r.get("ok", true)):
		return false
	return true

func test_nombre_minimum() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 2})
	var c: Array = r.get("couleurs", [])
	if c.size() != 2:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_colorscalekit/persist.json"
	var k1: ColorScale = ColorScale.new(chemin_etat, Callable())
	k1.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 3})
	var k2: ColorScale = ColorScale.new(chemin_etat, Callable())
	if k2.echelles.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ColorScale = ColorScale.new("user://t_colorscalekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ColorScale = ColorScale.new("user://t_colorscalekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "colorscale_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ColorScale = ColorScale.new("user://t_colorscalekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "colorscale_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "colorscale_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ColorScale = ColorScale.new("user://t_colorscalekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "colorscale_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "colorscale_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/color_scale.gd" $ColorScale
Write-FileUtf8 "tests/colorscalekit_test.gd" $ColorScaleTest

$AllScripts = @($ColorScale, $ColorScaleTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[COLORSCALEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[COLORSCALEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[COLORSCALEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[COLORSCALEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[COLORSCALEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[COLORSCALEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[COLORSCALEKIT] v1-2 termine : module + test + verification OK - 10 tests"
