# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe modelrecipekit
# Module cible : addons/mandelkrafter/ai/core/model_recipe.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_modelrecipekit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 424/500 modelrecipekit : ModelRecipe (IA V5 - AMELIORATION CONTINUE LOCALE)
# recettes par tache : modele + sampling + prompt + outils declares comme recette versionnee, selection par type de tache, plafonds.
# TOOLs : modelrecipe_save, modelrecipe_pick, modelrecipe_report, modelrecipe_export, modelrecipe_import, aide, reset, version (8 TOOL(s))
# (v1-2) modelrecipe_export / modelrecipe_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : modelcardkit, temperaturekit, memprofilekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "modelrecipe_pick":
#       var mr_path: String = "res://addons/mandelkrafter/ai/core/model_recipe.gd"
#       if not ResourceLoader.exists(mr_path):
#           return "ERROR: module modelrecipekit absent (executez build_mandelkraft_modelrecipekit.ps1)."
#       var mr_inst: RefCounted = load(mr_path).new()
#       var mr_res: Dictionary = mr_inst.call("run", args)
#       if not bool(mr_res.get("ok", false)):
#           return "ERROR: " + String(mr_res.get("error", ""))
#       return "OK: " + String(mr_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ModelRecipe = @'
# addons/mandelkrafter/ai/core/model_recipe.gd - classe ModelRecipe - Kit 424 modelrecipekit - lot 43 - IA V5 - v1-2
# recettes versionnees : modele, sampling, prompt, outils, par type de tache.
class_name ModelRecipe
extends RefCounted

const MARQUEUR: String = "modelrecipekit-v1-2"

const PLAFOND_RECETTES: int = 64

var chemin_fichier: String = "user://ia/modelrecipekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var recettes: Dictionary = {}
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

func _t_modelrecipe_save(args: Dictionary) -> Dictionary:
	## declare ou revisite une recette versionnee pour un type de tache.
	var tache: String = str(args.get("tache", "")).strip_edges()
	var modele: String = str(args.get("modele", "")).strip_edges()
	var sampling: String = str(args.get("sampling", "")).strip_edges()
	var prompt: String = str(args.get("prompt", "")).strip_edges()
	var outils: Array = args.get("outils", []) as Array
	if tache == "" or modele == "" or sampling == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tache, modele et sampling requis"}
	if recettes.size() >= PLAFOND_RECETTES and not recettes.has(tache):
		return {"ok": false, "resultat": "", "error": "plafond recettes atteint"}
	var version: int = 1
	if recettes.has(tache):
		version = int((recettes[tache] as Dictionary).get("version", 1)) + 1
	recettes[tache] = {"modele": modele, "sampling": sampling, "prompt": prompt, "outils": outils, "version": version}
	_sauver()
	return {"ok": true, "resultat": "recette " + tache + " v" + str(version) + " (" + modele + ")", "error": "", "version": version}

func _t_modelrecipe_pick(args: Dictionary) -> Dictionary:
	## selectionne la recette d un type de tache.
	var tache: String = str(args.get("tache", "")).strip_edges()
	if tache == "" or not recettes.has(tache):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "recette inconnue : " + tache}
	var r: Dictionary = recettes[tache] as Dictionary
	var texte: String = tache + " -> " + str(r.get("modele", "")) + " (" + str(r.get("sampling", "")) + ") v" + str(int(r.get("version", 1)))
	var n_outils: int = (r.get("outils", []) as Array).size()
	if n_outils > 0:
		texte += " - " + str(n_outils) + " outil(s)"
	return {"ok": true, "resultat": texte, "error": "", "recette": r}

func _t_modelrecipe_report(args: Dictionary) -> Dictionary:
	## liste des recettes par tache.
	if recettes.is_empty():
		return {"ok": true, "resultat": "aucune recette", "error": ""}
	var lignes: Array = []
	var cles: Array = recettes.keys()
	cles.sort()
	for c: String in cles:
		var r: Dictionary = recettes[c] as Dictionary
		lignes.append(c + " : " + str(r.get("modele", "")) + " v" + str(int(r.get("version", 1))))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["modelrecipe_save", "modelrecipe_pick", "modelrecipe_report", "modelrecipe_export", "modelrecipe_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"modelrecipe_save": "_t_modelrecipe_save", "modelrecipe_pick": "_t_modelrecipe_pick", "modelrecipe_report": "_t_modelrecipe_report", "modelrecipe_export": "_t_modelrecipe_export", "modelrecipe_import": "_t_modelrecipe_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "modelrecipekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	recettes.clear()
	compteur = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ModelRecipe v1-2")
	lignes.append("recettes : " + str(recettes.size()) + "/" + str(PLAFOND_RECETTES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_modelrecipe_save({"tache": "patch", "modele": "local-mini", "sampling": "temp=0.2"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("save en echec")
	var r2: Dictionary = _t_modelrecipe_save({"tache": "x", "modele": "", "sampling": "s"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("modele vide accepte")
	var r3: Dictionary = _t_modelrecipe_pick({"tache": "patch"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("local-mini"):
		echecs += 1
		notes.append("pick attendu")
	var rex: Dictionary = _t_modelrecipe_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ModelRecipe = ModelRecipe.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "recettes": recettes, "compteur": compteur, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("recettes") and typeof(d["recettes"]) == TYPE_DICTIONARY:
		recettes = d["recettes"]
	if d.has("compteur") and typeof(d["compteur"]) == TYPE_INT:
		compteur = int(d["compteur"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_modelrecipe_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_modelrecipe_import(args: Dictionary) -> Dictionary:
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

$ModelRecipeTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_save_et_pick(): echecs += 1
	if not test_pick_inconnu(): echecs += 1
	if not test_versionnement(): echecs += 1
	if not test_save_incomplet(): echecs += 1
	if not test_outils_comptes(): echecs += 1
	if not test_report(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MODELRECIPEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MODELRECIPEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_modelrecipekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ModelRecipe:
	return ModelRecipe.new("user://t_modelrecipekit/etat.json", Callable())

func test_save_et_pick() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "patch", "modele": "m1", "sampling": "temp=0.1"})
	var r: Dictionary = k.run({"action": "modelrecipe_pick", "tache": "patch"})
	if str(r.get("resultat", "")).find("m1") == -1:
		return false
	return true

func test_pick_inconnu() -> bool:
	var k: ModelRecipe = _k()
	var r: Dictionary = k.run({"action": "modelrecipe_pick", "tache": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_versionnement() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m1", "sampling": "s"})
	var r: Dictionary = k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m2", "sampling": "s"})
	if int(r.get("version", 0)) != 2:
		return false
	return true

func test_save_incomplet() -> bool:
	var k: ModelRecipe = _k()
	var r: Dictionary = k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m", "sampling": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_outils_comptes() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m", "sampling": "s", "outils": ["a", "b", "c"]})
	var r: Dictionary = k.run({"action": "modelrecipe_pick", "tache": "t"})
	if not str(r.get("resultat", "")).contains("3 outil(s)"):
		return false
	return true

func test_report() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "a", "modele": "m1", "sampling": "s"})
	k.run({"action": "modelrecipe_save", "tache": "b", "modele": "m2", "sampling": "s"})
	var r: Dictionary = k.run({"action": "modelrecipe_report"})
	if not str(r.get("resultat", "")).contains("a : m1 v1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_modelrecipekit/persist.json"
	var k1: ModelRecipe = ModelRecipe.new(chemin_etat, Callable())
	k1.run({"action": "modelrecipe_save", "tache": "p", "modele": "m", "sampling": "s"})
	var k2: ModelRecipe = ModelRecipe.new(chemin_etat, Callable())
	if not k2.recettes.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "modelrecipe_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "modelrecipe_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "modelrecipe_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "modelrecipe_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "modelrecipe_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/model_recipe.gd" $ModelRecipe
Write-FileUtf8 "tests/modelrecipekit_test.gd" $ModelRecipeTest

$AllScripts = @($ModelRecipe, $ModelRecipeTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MODELRECIPEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[MODELRECIPEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[MODELRECIPEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[MODELRECIPEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[MODELRECIPEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[MODELRECIPEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MODELRECIPEKIT] v1-2 termine : module + test + verification OK - 10 tests"
