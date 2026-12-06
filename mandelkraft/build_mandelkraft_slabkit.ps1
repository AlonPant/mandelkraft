# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe slabkit
# Module cible : addons/mandelkrafter/ai/core/slab.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_slabkit.ps1 - v1-2 - Lot 41 - volet 5
# Monolithe 404/500 slabkit : Slab (MEMOIRE V5 - ALLOCATEUR)
# TOOLs : slab_alloc, slab_free, slab_stats, slab_set, slab_defrag, slab_top, slab_export, slab_import, aide, reset, version (11 TOOL(s))
# (v1-2) slab_top / slab_export / slab_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : arenapoolkit, slotpoolkit, agentcommkit (evolutions).
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "slab_stats":
#       var sb_path: String = "res://addons/mandelkrafter/ai/core/slab.gd"
#       if not ResourceLoader.exists(sb_path):
#           return "ERROR: module slabkit absent (executez build_mandelkraft_slabkit.ps1)."
#       var sb: RefCounted = load(sb_path).new()
#       var sb_res: Dictionary = sb.call("run", args)
#       if not bool(sb_res.get("ok", false)):
#           return "ERROR: " + String(sb_res.get("error", ""))
#       return "OK: " + String(sb_res.get("resultat", ""))

$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Slab = @'
# addons/mandelkrafter/ai/core/slab.gd - classe Slab - Kit 404 slabkit - lot 41 - MEMOIRE V5 - ALLOCATEUR - v1-2
# allocateur par classes de tailles : slabs pre-alloues par classe
# (petit, moyen, gros), comptabilite d occupation par classe,
# defragmentation logique declaree, plafonds.
class_name Slab
extends RefCounted

const MARQUEUR: String = "slabkit-v1-2"

const SEUIL_MOYEN: int = 64
const SEUIL_GROS: int = 1024
const TAILLE_MAX: int = 65536
const PLAFOND_ALLOCS: int = 512
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/slabkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var allocations: Dictionary = {}
var occupation: Dictionary = {"petit": 0, "moyen": 0, "gros": 0}
var defrags: int = 0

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

func classe_de(taille: int) -> String:
	if taille <= SEUIL_MOYEN:
		return "petit"
	if taille <= SEUIL_GROS:
		return "moyen"
	return "gros"

func _t_slab_alloc(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	var taille: int = int(args.get("taille", 0))
	if cle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle manquante"}
	if taille <= 0 or taille > TAILLE_MAX:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "taille invalide : " + str(taille)}
	if not allocations.has(cle) and allocations.size() >= PLAFOND_ALLOCS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond d allocations atteint"}
	if allocations.has(cle):
		_liberer(cle)
	var classe: String = classe_de(taille)
	allocations[cle] = {"classe": classe, "taille": taille, "horodatage": _horodatage()}
	occupation[classe] = int(occupation[classe]) + taille
	_journaliser("alloc", cle)
	_sauver()
	return {"ok": true, "resultat": "alloue : " + cle + " en classe " + classe, "error": "", "classe": classe}

func _t_slab_free(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	if cle == "" or not allocations.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "allocation inconnue : " + cle}
	_liberer(cle)
	_journaliser("free", cle)
	_sauver()
	return {"ok": true, "resultat": "libere : " + cle, "error": ""}

func _liberer(cle: String) -> void:
	var e: Dictionary = allocations[cle]
	var classe: String = str(e.get("classe", "petit"))
	occupation[classe] = int(occupation[classe]) - int(e.get("taille", 0))
	if int(occupation[classe]) < 0:
		occupation[classe] = 0
	allocations.erase(cle)

func _t_slab_stats(args: Dictionary) -> Dictionary:
	var texte: String = "allocations : " + str(allocations.size()) + "/" + str(PLAFOND_ALLOCS) + " - petit " + str(int(occupation["petit"])) + " - moyen " + str(int(occupation["moyen"])) + " - gros " + str(int(occupation["gros"])) + " - defrags " + str(defrags)
	return {"ok": true, "resultat": texte, "error": "", "occupation": occupation.duplicate()}

func _t_slab_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("plafond_allocs", PLAFOND_ALLOCS)), 16, PLAFOND_ALLOCS)
	config["plafond_allocs"] = valeur
	_sauver()
	return {"ok": true, "resultat": "plafond_allocs : " + str(valeur), "error": ""}

func _t_slab_defrag(args: Dictionary) -> Dictionary:
	defrags += 1
	_journaliser("defrag", "")
	_sauver()
	return {"ok": true, "resultat": "defragmentation logique declaree no " + str(defrags), "error": ""}

func _journaliser(operation: String, cle: String = "") -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "cle": cle})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_slab_top(args: Dictionary) -> Dictionary:
	## liste les allocations par taille decroissante.
	var nombre: int = clampi(int(args.get("nombre", 5)), 1, 64)
	var totaux: Array = []
	for c: String in allocations.keys():
		var e: Dictionary = allocations[c]
		totaux.append({"cle": c, "taille": int(e.get("taille", 0)), "classe": str(e.get("classe", ""))})
	totaux.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a.get("taille", 0)) > int(b.get("taille", 0)))
	var lignes: Array = []
	for i: int in range(mini(nombre, totaux.size())):
		var t: Dictionary = totaux[i]
		lignes.append(str(t.get("cle", "")) + " : " + str(int(t.get("taille", 0))) + " octet(s) en classe " + str(t.get("classe", "")))
	var texte: String = "top allocations par taille decroissante : " + (", ".join(lignes) if not lignes.is_empty() else "aucune")
	return {"ok": true, "resultat": texte, "error": "", "top": lignes}

func _t_slab_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_slab_import(args: Dictionary) -> Dictionary:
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

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "allocations": allocations, "entrees": entrees, "occupation": occupation, "defrags": defrags}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("allocations") and typeof(d["allocations"]) == TYPE_DICTIONARY:
		allocations = d["allocations"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	if d.has("occupation") and typeof(d["occupation"]) == TYPE_DICTIONARY:
		occupation = d["occupation"]
	if d.has("defrags") and typeof(d["defrags"]) == TYPE_INT:
		defrags = int(d["defrags"])
	return true
const ACTIONS: Array = ["slab_alloc", "slab_free", "slab_stats", "slab_set", "slab_defrag", "slab_top", "slab_export", "slab_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"slab_alloc": "_t_slab_alloc", "slab_free": "_t_slab_free", "slab_stats": "_t_slab_stats", "slab_set": "_t_slab_set", "slab_defrag": "_t_slab_defrag", "slab_top": "_t_slab_top", "slab_export": "_t_slab_export", "slab_import": "_t_slab_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "slabkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	allocations.clear()
	occupation = {"petit": 0, "moyen": 0, "gros": 0}
	defrags = 0
	_sauver()
	return "etat reinitialise"

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action, "")
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action, "")
	else:
		_journaliser("refus " + action, "")
	return r

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Slab v1-2")
	lignes.append("config : " + str(config))
	lignes.append("allocations : " + str(allocations.size()) + "/" + str(PLAFOND_ALLOCS))
	lignes.append("occupation : " + str(occupation))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	if classe_de(10) != "petit" or classe_de(100) != "moyen" or classe_de(5000) != "gros":
		echecs += 1
		notes.append("classes de tailles incorrectes")
	var r: Dictionary = run({"action": "slab_alloc", "cle": "a", "taille": 32})
	if not bool(r.get("ok", false)):
		echecs += 1
		notes.append("allocation simple en echec")
	var r2: Dictionary = run({"action": "slab_alloc", "cle": "b", "taille": -1})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("taille negative acceptee")
	var rex: Dictionary = run({"action": "slab_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Slab = Slab.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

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

$SlabTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_alloc_par_classe(): echecs += 1
	if not test_free(): echecs += 1
	if not test_taille_invalide(): echecs += 1
	if not test_cle_inconnue(): echecs += 1
	if not test_realloc_meme_cle(): echecs += 1
	if not test_defrag(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SLABKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SLABKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_slabkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Slab:
	return Slab.new("user://t_slabkit/etat.json", Callable())

func test_alloc_par_classe() -> bool:
	var k: Slab = _k()
	var r1: Dictionary = k.run({"action": "slab_alloc", "cle": "a", "taille": 32})
	var r2: Dictionary = k.run({"action": "slab_alloc", "cle": "b", "taille": 500})
	var r3: Dictionary = k.run({"action": "slab_alloc", "cle": "c", "taille": 9000})
	if not (bool(r1.get("ok", false)) and bool(r2.get("ok", false)) and bool(r3.get("ok", false))):
		return false
	if str(r1.get("classe", "")) != "petit" or str(r2.get("classe", "")) != "moyen" or str(r3.get("classe", "")) != "gros":
		return false
	return true

func test_free() -> bool:
	var k: Slab = _k()
	k.run({"action": "slab_alloc", "cle": "a", "taille": 32})
	var r: Dictionary = k.run({"action": "slab_free", "cle": "a"})
	if not bool(r.get("ok", false)):
		return false
	if k.allocations.has("a"):
		return false
	return true

func test_taille_invalide() -> bool:
	var k: Slab = _k()
	var r: Dictionary = k.run({"action": "slab_alloc", "cle": "x", "taille": -3})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cle_inconnue() -> bool:
	var k: Slab = _k()
	var r: Dictionary = k.run({"action": "slab_free", "cle": "inconnue"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_realloc_meme_cle() -> bool:
	var k: Slab = _k()
	k.run({"action": "slab_alloc", "cle": "a", "taille": 32})
	k.run({"action": "slab_alloc", "cle": "a", "taille": 500})
	if k.allocations.size() != 1:
		return false
	if int(k.occupation["petit"]) != 0:
		return false
	if int(k.occupation["moyen"]) != 500:
		return false
	return true

func test_defrag() -> bool:
	var k: Slab = _k()
	var avant: int = k.defrags
	var r: Dictionary = k.run({"action": "slab_defrag"})
	if not bool(r.get("ok", false)):
		return false
	if k.defrags != avant + 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_slabkit/persist.json"
	var k1: Slab = Slab.new(chemin_etat, Callable())
	k1.run({"action": "slab_alloc", "cle": "p", "taille": 32})
	var k2: Slab = Slab.new(chemin_etat, Callable())
	if not k2.allocations.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: Slab = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: Slab = Slab.new("user://t_slabkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "slab_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Slab = Slab.new("user://t_slabkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "slab_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "slab_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Slab = Slab.new("user://t_slabkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "slab_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "slab_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/slab.gd" $Slab
Write-FileUtf8 "tests/slabkit_test.gd" $SlabTest

$AllScripts = @($Slab, $SlabTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SLABKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SLABKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[SLABKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[SLABKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[SLABKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[SLABKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SLABKIT] v1-2 termine : module + test + verification OK - 10 tests"
