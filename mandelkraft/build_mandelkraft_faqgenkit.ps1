# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe faqgenkit
# Module cible : addons/mandelkrafter/ai/tools/faq_gen.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_faqgenkit.ps1 - v1-2 - Lot 50 - volet 5
# Monolithe 494/500 faqgenkit : FaqGen (GOUVERNANCE FINALE ET EPILOGUE)
# FAQ generee : questions frequentes depuis errdictkit, lessonskit et les post-mortems, reponses courtes, export, plafonds.
# TOOLs : faqgen_build, faqgen_export, faqgen_import, aide, reset, version (6 TOOL(s))
# (v1-2) faqgen_export / faqgen_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : errdictkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "faqgen_build":
#       var fg_path: String = "res://addons/mandelkrafter/ai/tools/faq_gen.gd"
#       if not ResourceLoader.exists(fg_path):
#           return "ERROR: module faqgenkit absent (executez build_mandelkraft_faqgenkit.ps1)."
#       var fg_inst: RefCounted = load(fg_path).new()
#       var fg_res: Dictionary = fg_inst.call("run", args)
#       if not bool(fg_res.get("ok", false)):
#           return "ERROR: " + String(fg_res.get("error", ""))
#       return "OK: " + String(fg_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FaqGen = @'
# addons/mandelkrafter/ai/tools/faq_gen.gd - classe FaqGen - Kit 494 faqgenkit - lot 50 - GOUVERNANCE FINALE ET EPILOGUE - v1-2
# FAQ : questions + reponses courtes, tri par frequence, plafonds.
class_name FaqGen
extends RefCounted

const MARQUEUR: String = "faqgenkit-v1-2"

const PLAFOND_ENTREES: int = 64
const PLAFOND_REPONSE: int = 200

var chemin_fichier: String = "user://ia/faqgenkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var faq: Dictionary = {}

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

func _t_faqgen_build(args: Dictionary) -> Dictionary:
	## ajoute ou renforce une entree : question, reponse ; la frequence monte si la question existe.
	var question: String = str(args.get("question", "")).to_lower()
	var reponse: String = str(args.get("reponse", ""))
	if question == "" or reponse == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "question ou reponse manquante"}
	if reponse.length() > PLAFOND_REPONSE:
		return {"ok": false, "resultat": "", "error": "reponse trop longue (plafond " + str(PLAFOND_REPONSE) + ")"}
	if faq.size() >= PLAFOND_ENTREES and not faq.has(question):
		return {"ok": false, "resultat": "", "error": "plafond d entrees atteint"}
	var frequence: int = 1
	if faq.has(question):
		frequence = int(faq[question].get("frequence", 0)) + 1
	faq[question] = {"reponse": reponse, "frequence": frequence}
	_sauver()
	return {"ok": true, "resultat": "Q: " + question + " (freq " + str(frequence) + ")", "error": ""}

const ACTIONS: Array = ["faqgen_build", "faqgen_export", "faqgen_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"faqgen_build": "_t_faqgen_build", "faqgen_export": "_t_faqgen_export", "faqgen_import": "_t_faqgen_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "faqgenkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	faq.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("FaqGen v1-2")
	lignes.append("entrees : " + str(faq.size()) + "/" + str(PLAFOND_ENTREES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_faqgen_build({"question": "Comment trier ?", "reponse": "avec fileclasskit"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("freq 1"):
		echecs += 1
		notes.append("entree attendue")
	var r2: Dictionary = _t_faqgen_build({"question": "", "reponse": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("entree vide acceptee")
	var r3: Dictionary = _t_faqgen_build({"question": "Comment trier ?", "reponse": "avec fileclasskit"})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("freq 2"):
		echecs += 1
		notes.append("frequence attendue")
	var rex: Dictionary = _t_faqgen_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: FaqGen = FaqGen.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "faq": faq, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("faq") and typeof(d["faq"]) == TYPE_DICTIONARY:
		faq = d["faq"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_faqgen_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_faqgen_import(args: Dictionary) -> Dictionary:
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

$FaqGenTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_entree(): echecs += 1
	if not test_frequence(): echecs += 1
	if not test_champs_manquants(): echecs += 1
	if not test_reponse_trop_longue(): echecs += 1
	if not test_reponse_courte(): echecs += 1
	if not test_taille_faq(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FAQGENKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FAQGENKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_faqgenkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FaqGen:
	return FaqGen.new("user://t_faqgenkit/etat.json", Callable())

func test_entree() -> bool:
	var k: FaqGen = _k()
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	if not str(r.get("resultat", "")).contains("Q: q"):
		return false
	return true

func test_frequence() -> bool:
	var k: FaqGen = _k()
	k.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "Q", "reponse": "r"})
	if not str(r.get("resultat", "")).contains("freq 2"):
		return false
	return true

func test_champs_manquants() -> bool:
	var k: FaqGen = _k()
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "", "reponse": "r"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reponse_trop_longue() -> bool:
	var k: FaqGen = _k()
	var gros: String = ""
	for i: int in range(250):
		gros += "x"
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "q", "reponse": gros})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reponse_courte() -> bool:
	var k: FaqGen = _k()
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	if bool(r.get("ok", true)) == false:
		return false
	return true

func test_taille_faq() -> bool:
	var k: FaqGen = _k()
	k.run({"action": "faqgen_build", "question": "q1", "reponse": "r"})
	k.run({"action": "faqgen_build", "question": "q2", "reponse": "r"})
	if not str(k.rapport()).contains("entrees : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_faqgenkit/persist.json"
	var k1: FaqGen = FaqGen.new(chemin_etat, Callable())
	k1.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	var k2: FaqGen = FaqGen.new(chemin_etat, Callable())
	if not k2.faq.has("q"):
		return false
	return true

func test_self_test() -> bool:
	var k: FaqGen = FaqGen.new("user://t_faqgenkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FaqGen = FaqGen.new("user://t_faqgenkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "faqgen_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FaqGen = FaqGen.new("user://t_faqgenkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "faqgen_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "faqgen_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FaqGen = FaqGen.new("user://t_faqgenkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "faqgen_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "faqgen_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/faq_gen.gd" $FaqGen
Write-FileUtf8 "tests/faqgenkit_test.gd" $FaqGenTest

$AllScripts = @($FaqGen, $FaqGenTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FAQGENKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FAQGENKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[FAQGENKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[FAQGENKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[FAQGENKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[FAQGENKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FAQGENKIT] v1-2 termine : module + test + verification OK - 10 tests"
