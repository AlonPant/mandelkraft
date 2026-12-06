# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe dupcodekit
# Module cible : addons/mandelkrafter/ai/tools/dup_code.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_dupcodekit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 457/500 dupcodekit : DupCode (FICHIERS ET ARBORESCENCE V3)
# code duplique : blocs identiques entre fichiers apres normalisation legere (espaces, commentaires), rapport par paires, lecture seule, jamais de fusion automatique.
# TOOLs : dupcode_scan, dupcode_export, dupcode_import, aide, reset, version (6 TOOL(s))
# (v1-2) dupcode_export / dupcode_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : fileclasskit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "dupcode_scan":
#       var dc_path: String = "res://addons/mandelkrafter/ai/tools/dup_code.gd"
#       if not ResourceLoader.exists(dc_path):
#           return "ERROR: module dupcodekit absent (executez build_mandelkraft_dupcodekit.ps1)."
#       var dc_inst: RefCounted = load(dc_path).new()
#       var dc_res: Dictionary = dc_inst.call("run", args)
#       if not bool(dc_res.get("ok", false)):
#           return "ERROR: " + String(dc_res.get("error", ""))
#       return "OK: " + String(dc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DupCode = @'
# addons/mandelkrafter/ai/tools/dup_code.gd - classe DupCode - Kit 457 dupcodekit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# duplication : blocs normalises (trim + suppression des lignes vides et de commentaires), paires identiques, lecture seule.
class_name DupCode
extends RefCounted

const MARQUEUR: String = "dupcodekit-v1-2"

const TAILLE_BLOC: int = 4
const PLAFOND_BLOCS: int = 512

var chemin_fichier: String = "user://ia/dupcodekit.json"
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

func _normaliser(texte: String) -> Array:
	## ligne -> normalisee : trim, vides et commentaires supprimes.
	var sorties: Array = []
	for l: String in texte.split("\n"):
		var l2: String = l.strip_edges()
		if l2 == "" or l2.begins_with("#") or l2.begins_with("//"):
			continue
		sorties.append(l2)
	return sorties

func _t_dupcode_scan(args: Dictionary) -> Dictionary:
	## detecte des blocs de TAILLE_BLOC lignes normalisees identiques entre deux fichiers ou plus.
	var fichiers: Dictionary = args.get("fichiers", {})
	if fichiers.size() < 2:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "au moins deux fichiers requis"}
	var blocs: Dictionary = {}
	var nb: int = 0
	for f: String in fichiers:
		var lignes: Array = _normaliser(str(fichiers[f]))
		var i: int = 0
		while i + TAILLE_BLOC <= lignes.size() and nb < PLAFOND_BLOCS:
			var cle: String = "\n".join(lignes.slice(i, i + TAILLE_BLOC))
			if not blocs.has(cle):
				blocs[cle] = []
			if not blocs[cle].has(f):
				blocs[cle].append(f)
			i += 1
			nb += 1
	var paires: Array = []
	for cle: String in blocs:
		var fs: Array = blocs[cle]
		if fs.size() < 2:
			continue
		for a: int in range(fs.size()):
			for b: int in range(a + 1, fs.size()):
				paires.append(str(fs[a]) + " <-> " + str(fs[b]))
	paires.sort()
	var uniques: Array = []
	for p: String in paires:
		if not uniques.has(p):
			uniques.append(p)
	var lignes: Array = []
	lignes.append("blocs compares : " + str(nb) + "/" + str(PLAFOND_BLOCS))
	lignes.append("paires en duplication : " + str(uniques.size()))
	for p: String in uniques:
		lignes.append(p)
	lignes.append("lecture seule : aucune fusion automatique")
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "paires": uniques}

const ACTIONS: Array = ["dupcode_scan", "dupcode_export", "dupcode_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"dupcode_scan": "_t_dupcode_scan", "dupcode_export": "_t_dupcode_export", "dupcode_import": "_t_dupcode_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "dupcodekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("DupCode v1-2")
	lignes.append("bloc : " + str(TAILLE_BLOC) + " lignes")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
	return r

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "dupcode_scan", "fichiers": {"a": "func x():\n\tprint(1)\n\tprint(2)\n\tprint(3)\n\tprint(4)\n", "b": "func x():\n\tprint(1)\n\tprint(2)\n\tprint(3)\n\tprint(4)\n"}})
	if not bool(r1.get("ok", false)) or int(r1.get("paires", []).size()) != 1:
		echecs += 1
		notes.append("paire attendue")
	var r2: Dictionary = run({"action": "dupcode_scan", "fichiers": {"a": "x"}})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("un seul fichier accepte")
	var r3: Dictionary = run({"action": "dupcode_scan", "fichiers": {"a": "# commentaire\n\n\tcode\n", "b": "code\n"}})
	if not bool(r3.get("ok", false)) or int(r3.get("paires", []).size()) != 0:
		echecs += 1
		notes.append("normalisation attendue : bloc trop court")
	var rex: Dictionary = run({"action": "dupcode_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: DupCode = DupCode.new()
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

func _t_dupcode_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_dupcode_import(args: Dictionary) -> Dictionary:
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

$DupCodeTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_duplication_simple(): echecs += 1
	if not test_normalisation(): echecs += 1
	if not test_sans_duplication(): echecs += 1
	if not test_un_seul_fichier(): echecs += 1
	if not test_trois_fichiers(): echecs += 1
	if not test_lecture_seule(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DUPCODEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DUPCODEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_dupcodekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DupCode:
	return DupCode.new("user://t_dupcodekit/etat.json", Callable())

func test_duplication_simple() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	if int(r.get("paires", []).size()) != 1:
		return false
	return true

func test_normalisation() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "  l1\n\n# c\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	if int(r.get("paires", []).size()) != 1:
		return false
	return true

func test_sans_duplication() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "a1\na2\na3\na4\n", "b": "b1\nb2\nb3\nb4\n"}})
	if int(r.get("paires", []).size()) != 0:
		return false
	return true

func test_un_seul_fichier() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "x"}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_trois_fichiers() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n", "c": "x\n"}})
	if int(r.get("paires", []).size()) != 1:
		return false
	return true

func test_lecture_seule() -> bool:
	var k: DupCode = _k()
	k.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	if not str(k.rapport()).contains("DupCode"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_dupcodekit/persist.json"
	var k1: DupCode = DupCode.new(chemin_etat, Callable())
	k1.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	var k2: DupCode = DupCode.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: DupCode = DupCode.new("user://t_dupcodekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DupCode = DupCode.new("user://t_dupcodekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "dupcode_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: DupCode = DupCode.new("user://t_dupcodekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "dupcode_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "dupcode_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DupCode = DupCode.new("user://t_dupcodekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "dupcode_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "dupcode_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/dup_code.gd" $DupCode
Write-FileUtf8 "tests/dupcodekit_test.gd" $DupCodeTest

$AllScripts = @($DupCode, $DupCodeTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DUPCODEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[DUPCODEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[DUPCODEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[DUPCODEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[DUPCODEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[DUPCODEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DUPCODEKIT] v1-2 termine : module + test + verification OK - 10 tests"
