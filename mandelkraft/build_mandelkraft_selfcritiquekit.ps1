# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe selfcritiquekit
# Module cible : addons/mandelkrafter/ai/core/self_critique.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_selfcritiquekit.ps1 - v1-2 - Lot 43 - volet 5
# Monolithe 426/500 selfcritiquekit : SelfCritique (IA V5 - AMELIORATION CONTINUE LOCALE)
# auto-critique structuree : grille de criteres declaree (mot-cle attendu, gravite), application aux livrables, actions proposees, journal plafonne.
# TOOLs : selfcritique_define, selfcritique_run, selfcritique_report, selfcritique_export, selfcritique_import, aide, reset, version (8 TOOL(s))
# (v1-2) selfcritique_export / selfcritique_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : verifierkit, reviewkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "selfcritique_run":
#       var sc_path: String = "res://addons/mandelkrafter/ai/core/self_critique.gd"
#       if not ResourceLoader.exists(sc_path):
#           return "ERROR: module selfcritiquekit absent (executez build_mandelkraft_selfcritiquekit.ps1)."
#       var sc_inst: RefCounted = load(sc_path).new()
#       var sc_res: Dictionary = sc_inst.call("run", args)
#       if not bool(sc_res.get("ok", false)):
#           return "ERROR: " + String(sc_res.get("error", ""))
#       return "OK: " + String(sc_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SelfCritique = @'
# addons/mandelkrafter/ai/core/self_critique.gd - classe SelfCritique - Kit 426 selfcritiquekit - lot 43 - IA V5 - v1-2
# grille de critique : criteres avec mot-cle attendu et gravite, application aux livrables, journal.
class_name SelfCritique
extends RefCounted

const MARQUEUR: String = "selfcritiquekit-v1-2"

const PLAFOND_CRITERES: int = 32
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/selfcritiquekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var criteres: Dictionary = {}
var journal: Array = []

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

func _t_selfcritique_define(args: Dictionary) -> Dictionary:
	## declare un critere de critique : nom + mot-cle attendu + gravite (mineur ou majeur).
	var critere: String = str(args.get("critere", "")).strip_edges()
	var motcle: String = str(args.get("motcle", "")).strip_edges()
	var gravite: String = str(args.get("gravite", "mineur")).strip_edges()
	if critere == "" or motcle == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "critere et motcle requis"}
	if gravite != "mineur" and gravite != "majeur":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "gravite inconnue : " + gravite + " (mineur ou majeur)"}
	if criteres.size() >= PLAFOND_CRITERES and not criteres.has(critere):
		return {"ok": false, "resultat": "", "error": "plafond criteres atteint"}
	criteres[critere] = {"motcle": motcle, "gravite": gravite}
	_sauver()
	return {"ok": true, "resultat": "critere " + critere + " declare (" + gravite + ")", "error": ""}

func _t_selfcritique_run(args: Dictionary) -> Dictionary:
	## applique la grille a un livrable : liste les criteres non satisfaits et les actions proposees.
	var livrable: String = str(args.get("livrable", ""))
	if livrable == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "livrable manquant"}
	if criteres.is_empty():
		return {"ok": true, "resultat": "aucun critere declare", "error": ""}
	var problemes: Array = []
	var cles: Array = criteres.keys()
	cles.sort()
	for c: String in cles:
		var cr: Dictionary = criteres[c] as Dictionary
		if not livrable.contains(str(cr.get("motcle", ""))):
			problemes.append(c + " (" + str(cr.get("gravite", "mineur")) + ")")
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append({"problemes": problemes.size(), "horodatage": _horodatage()})
	_sauver()
	if problemes.is_empty():
		return {"ok": true, "resultat": "livrable conforme : tous les criteres satisfaits", "error": "", "problemes": problemes}
	var actions: Array = []
	for p: String in problemes:
		actions.append("action proposee : completer " + p.split(" ")[0])
	var texte: String = "problemes : " + ", ".join(problemes) + "\n" + "\n".join(actions)
	return {"ok": true, "resultat": texte, "error": "", "problemes": problemes}

func _t_selfcritique_report(args: Dictionary) -> Dictionary:
	## rapport : criteres declares et journal des critiques.
	var lignes: Array = []
	lignes.append("criteres : " + str(criteres.size()))
	var majeurs: int = 0
	var cles: Array = criteres.keys()
	cles.sort()
	for c: String in cles:
		var cr: Dictionary = criteres[c] as Dictionary
		if str(cr.get("gravite", "")) == "majeur":
			majeurs += 1
	lignes.append("criteres majeurs : " + str(majeurs))
	var total_problemes: int = 0
	for j: Dictionary in journal:
		total_problemes += int(j.get("problemes", 0))
	lignes.append("critiques journalisees : " + str(journal.size()) + " - problemes cumules : " + str(total_problemes))
	return {"ok": true, "resultat": "\n".join(lignes), "error": ""}

const ACTIONS: Array = ["selfcritique_define", "selfcritique_run", "selfcritique_report", "selfcritique_export", "selfcritique_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"selfcritique_define": "_t_selfcritique_define", "selfcritique_run": "_t_selfcritique_run", "selfcritique_report": "_t_selfcritique_report", "selfcritique_export": "_t_selfcritique_export", "selfcritique_import": "_t_selfcritique_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "selfcritiquekit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	criteres.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SelfCritique v1-2")
	lignes.append("criteres : " + str(criteres.size()) + "/" + str(PLAFOND_CRITERES))
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_selfcritique_define({"critere": "tests", "motcle": "tests:", "gravite": "majeur"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("define en echec")
	var r2: Dictionary = _t_selfcritique_define({"critere": "x", "motcle": "y", "gravite": "grave"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("gravite inconnue acceptee")
	var r3: Dictionary = _t_selfcritique_run({"livrable": "tests: ok"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("conforme"):
		echecs += 1
		notes.append("conformite attendue")
	var rex: Dictionary = _t_selfcritique_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SelfCritique = SelfCritique.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "criteres": criteres, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("criteres") and typeof(d["criteres"]) == TYPE_DICTIONARY:
		criteres = d["criteres"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_selfcritique_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_selfcritique_import(args: Dictionary) -> Dictionary:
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

$SelfCritiqueTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_conforme(): echecs += 1
	if not test_probleme_detecte(): echecs += 1
	if not test_action_proposee(): echecs += 1
	if not test_gravite_inconnue(): echecs += 1
	if not test_livrable_manquant(): echecs += 1
	if not test_sans_criteres(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SELFCRITIQUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SELFCRITIQUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_selfcritiquekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SelfCritique:
	return SelfCritique.new("user://t_selfcritiquekit/etat.json", Callable())

func test_conforme() -> bool:
	var k: SelfCritique = _k()
	k.run({"action": "selfcritique_define", "critere": "tests", "motcle": "tests:"})
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "patch tests: ok"})
	if not str(r.get("resultat", "")).contains("conforme"):
		return false
	return true

func test_probleme_detecte() -> bool:
	var k: SelfCritique = _k()
	k.run({"action": "selfcritique_define", "critere": "tests", "motcle": "tests:", "gravite": "majeur"})
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "patch sans tests"})
	if not str(r.get("resultat", "")).contains("tests (majeur)"):
		return false
	return true

func test_action_proposee() -> bool:
	var k: SelfCritique = _k()
	k.run({"action": "selfcritique_define", "critere": "docs", "motcle": "docs:"})
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "code seul"})
	if not str(r.get("resultat", "")).contains("action proposee : completer docs"):
		return false
	return true

func test_gravite_inconnue() -> bool:
	var k: SelfCritique = _k()
	var r: Dictionary = k.run({"action": "selfcritique_define", "critere": "c", "motcle": "m", "gravite": "grave"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_livrable_manquant() -> bool:
	var k: SelfCritique = _k()
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_sans_criteres() -> bool:
	var k: SelfCritique = _k()
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "x"})
	if not str(r.get("resultat", "")).contains("aucun critere"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_selfcritiquekit/persist.json"
	var k1: SelfCritique = SelfCritique.new(chemin_etat, Callable())
	k1.run({"action": "selfcritique_define", "critere": "c", "motcle": "m"})
	var k2: SelfCritique = SelfCritique.new(chemin_etat, Callable())
	if not k2.criteres.has("c"):
		return false
	return true

func test_self_test() -> bool:
	var k: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "selfcritique_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "selfcritique_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "selfcritique_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "selfcritique_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "selfcritique_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/self_critique.gd" $SelfCritique
Write-FileUtf8 "tests/selfcritiquekit_test.gd" $SelfCritiqueTest

$AllScripts = @($SelfCritique, $SelfCritiqueTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SELFCRITIQUEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SELFCRITIQUEKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[SELFCRITIQUEKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[SELFCRITIQUEKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[SELFCRITIQUEKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[SELFCRITIQUEKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SELFCRITIQUEKIT] v1-2 termine : module + test + verification OK - 10 tests"
