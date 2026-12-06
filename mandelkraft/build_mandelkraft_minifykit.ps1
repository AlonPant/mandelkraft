# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe minifykit
# Module cible : addons/mandelkrafter/ai/tools/minify.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_minifykit.ps1 - v1-2 - Lot 49 - volet 5
# Monolithe 482/500 minifykit : Minify (UTILITAIRES V2)
# minification des .gd generes : espaces, commentaires optionnels, gains mesures, jamais par defaut (lisibilite d abord), rapport, plafonds.
# TOOLs : minify_run, minify_export, minify_import, aide, reset, version (6 TOOL(s))
# (v1-2) minify_export / minify_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : langkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "minify_run":
#       var mn_path: String = "res://addons/mandelkrafter/ai/tools/minify.gd"
#       if not ResourceLoader.exists(mn_path):
#           return "ERROR: module minifykit absent (executez build_mandelkraft_minifykit.ps1)."
#       var mn_inst: RefCounted = load(mn_path).new()
#       var mn_res: Dictionary = mn_inst.call("run", args)
#       if not bool(mn_res.get("ok", false)):
#           return "ERROR: " + String(mn_res.get("error", ""))
#       return "OK: " + String(mn_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Minify = @'
# addons/mandelkrafter/ai/tools/minify.gd - classe Minify - Kit 482 minifykit - lot 49 - UTILITAIRES V2 - v1-2
# minification : espaces reduits, commentaires retires sur demande, gains mesures, jamais par defaut.
class_name Minify
extends RefCounted

const MARQUEUR: String = "minifykit-v1-2"

const PLAFOND_TAILLE: int = 200000

var chemin_fichier: String = "user://ia/minifykit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var gains: Array = []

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

func _t_minify_run(args: Dictionary) -> Dictionary:
	## minifie un texte : espaces multiples, indentation, commentaires si retire_commentaires.
	var texte: String = str(args.get("texte", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte manquant"}
	if texte.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": "", "error": "texte trop long (plafond " + str(PLAFOND_TAILLE) + ")"}
	var avant: int = texte.length()
	var lignes: Array = []
	var retirer: bool = bool(args.get("retire_commentaires", false))
	for l: String in texte.split("\n"):
		var l2: String = l.strip_edges()
		if retirer and l2.begins_with("#"):
			continue
		while l2.contains("  "):
			l2 = l2.replace("  ", " ")
		if l2 != "":
			lignes.append(l2)
	var apres: String = "\n".join(lignes)
	var gain: int = avant - apres.length()
	gains.append({"avant": avant, "apres": apres.length(), "gain": gain})
	_sauver()
	return {"ok": true, "resultat": "gain : " + str(gain) + " caracteres (" + str(avant) + " -> " + str(apres.length()) + ")", "error": "", "texte": apres, "gain": gain}

const ACTIONS: Array = ["minify_run", "minify_export", "minify_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"minify_run": "_t_minify_run", "minify_export": "_t_minify_export", "minify_import": "_t_minify_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "minifykit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	gains.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Minify v1-2")
	lignes.append("minifications : " + str(gains.size()))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_minify_run({"texte": "var a = 1  \n\n# commentaire\nvar b = 2"})
	if not bool(r1.get("ok", false)) or int(r1.get("gain", -1)) <= 0:
		echecs += 1
		notes.append("gain attendu")
	var r2: Dictionary = _t_minify_run({"texte": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	var r3: Dictionary = _t_minify_run({"texte": "var a = 1", "retire_commentaires": true})
	if not bool(r3.get("ok", false)):
		echecs += 1
		notes.append("option commentaires attendue")
	var rex: Dictionary = _t_minify_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Minify = Minify.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "gains": gains, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("gains") and typeof(d["gains"]) == TYPE_ARRAY:
		gains = d["gains"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_minify_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_minify_import(args: Dictionary) -> Dictionary:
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

$MinifyTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_espaces_reduits(): echecs += 1
	if not test_lignes_vides_retirees(): echecs += 1
	if not test_commentaires_conserves(): echecs += 1
	if not test_commentaires_retires(): echecs += 1
	if not test_gain_mesure(): echecs += 1
	if not test_texte_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MINIFYKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MINIFYKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_minifykit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Minify:
	return Minify.new("user://t_minifykit/etat.json", Callable())

func test_espaces_reduits() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "var  a  =  1"})
	if str(r.get("texte", "")) != "var a = 1":
		return false
	return true

func test_lignes_vides_retirees() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "a\n\n\nb"})
	if str(r.get("texte", "")) != "a\nb":
		return false
	return true

func test_commentaires_conserves() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "# note\na"})
	if not str(r.get("texte", "")).contains("# note"):
		return false
	return true

func test_commentaires_retires() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "# note\na", "retire_commentaires": true})
	if str(r.get("texte", "")).contains("#"):
		return false
	return true

func test_gain_mesure() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "a   b"})
	if int(r.get("gain", 0)) != 2:
		return false
	return true

func test_texte_vide() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_minifykit/persist.json"
	var k1: Minify = Minify.new(chemin_etat, Callable())
	k1.run({"action": "minify_run", "texte": "a  b"})
	var k2: Minify = Minify.new(chemin_etat, Callable())
	if k2.gains.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: Minify = Minify.new("user://t_minifykit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Minify = Minify.new("user://t_minifykit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "minify_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Minify = Minify.new("user://t_minifykit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "minify_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "minify_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Minify = Minify.new("user://t_minifykit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "minify_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "minify_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/minify.gd" $Minify
Write-FileUtf8 "tests/minifykit_test.gd" $MinifyTest

$AllScripts = @($Minify, $MinifyTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MINIFYKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[MINIFYKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[MINIFYKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[MINIFYKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[MINIFYKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[MINIFYKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MINIFYKIT] v1-2 termine : module + test + verification OK - 10 tests"
