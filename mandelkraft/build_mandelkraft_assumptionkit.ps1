# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe assumptionkit
# Module cible : addons/mandelkrafter/ai/core/assumption.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_assumptionkit.ps1 - v1-2 - Lot 42 - volet 5
# Monolithe 420/500 assumptionkit : Assumption (AUTONOMIE V5 - CONFIANCE ET MODES DEGRADES)
# registre des hypotheses : hypotheses de l agent, verification, invalidation, impact, plafonds.
# TOOLs : assumption_add, assumption_check, assumption_report, assumption_export, assumption_import, aide, reset, version (8 TOOL(s))
# (v1-2) assumption_export / assumption_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : verifychainkit, lessonskit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "assumption_check":
#       var ass_path: String = "res://addons/mandelkrafter/ai/core/assumption.gd"
#       if not ResourceLoader.exists(ass_path):
#           return "ERROR: module assumptionkit absent (executez build_mandelkraft_assumptionkit.ps1)."
#       var ass_inst: RefCounted = load(ass_path).new()
#       var ass_res: Dictionary = ass_inst.call("run", args)
#       if not bool(ass_res.get("ok", false)):
#           return "ERROR: " + String(ass_res.get("error", ""))
#       return "OK: " + String(ass_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Assumption = @'
# addons/mandelkrafter/ai/core/assumption.gd - classe Assumption - Kit 420 assumptionkit - lot 42 - AUTONOMIE V5 - v1-2
# hypotheses : id h1 h2, etats en_attente / verifiee / invalide, impact declare.
class_name Assumption
extends RefCounted

const MARQUEUR: String = "assumptionkit-v1-2"

const PLAFOND_HYPOTHESES: int = 128

var chemin_fichier: String = "user://ia/assumptionkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var hypotheses: Dictionary = {}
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

func _t_assumption_add(args: Dictionary) -> Dictionary:
	## declare une hypothese : texte + impact attendu si elle est fausse.
	var texte: String = str(args.get("texte", "")).strip_edges()
	var impact: String = str(args.get("impact", "")).strip_edges()
	if texte == "" or impact == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte et impact requis"}
	if hypotheses.size() >= PLAFOND_HYPOTHESES:
		return {"ok": false, "resultat": "", "error": "plafond hypotheses atteint"}
	compteur += 1
	var hid: String = "h" + str(compteur)
	hypotheses[hid] = {"texte": texte, "impact": impact, "etat": "en_attente", "horodatage": _horodatage()}
	_sauver()
	return {"ok": true, "resultat": "hypothese " + hid + " enregistree", "error": "", "id": hid}

func _t_assumption_check(args: Dictionary) -> Dictionary:
	## verifie ou invalide une hypothese par id.
	var hid: String = str(args.get("id", "")).strip_edges()
	var valide: bool = bool(args.get("valide", false))
	if hid == "" or not hypotheses.has(hid):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id inconnu : " + hid}
	var h: Dictionary = hypotheses[hid] as Dictionary
	h["etat"] = "verifiee" if valide else "invalide"
	hypotheses[hid] = h
	_sauver()
	var texte: String = "hypothese " + hid + (" verifiee" if valide else " INVALIDE - impact : " + str(h.get("impact", "")))
	return {"ok": true, "resultat": texte, "error": "", "etat": str(h["etat"])}

func _t_assumption_report(args: Dictionary) -> Dictionary:
	## rapport : hypotheses par etat, invalides listees avec impact.
	if hypotheses.is_empty():
		return {"ok": true, "resultat": "aucune hypothese", "error": ""}
	var cles: Array = hypotheses.keys()
	cles.sort()
	var en_attente: int = 0
	var verifiees: int = 0
	var invalides: Array = []
	for c: String in cles:
		var h: Dictionary = hypotheses[c] as Dictionary
		var etat: String = str(h.get("etat", ""))
		if etat == "en_attente":
			en_attente += 1
		elif etat == "verifiee":
			verifiees += 1
		else:
			invalides.append(c + " (impact : " + str(h.get("impact", "")) + ")")
	var texte: String = "en attente : " + str(en_attente) + " - verifiees : " + str(verifiees) + " - invalides : " + str(invalides.size())
	if not invalides.is_empty():
		texte += "\n" + "\n".join(invalides)
	return {"ok": true, "resultat": texte, "error": ""}

const ACTIONS: Array = ["assumption_add", "assumption_check", "assumption_report", "assumption_export", "assumption_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"assumption_add": "_t_assumption_add", "assumption_check": "_t_assumption_check", "assumption_report": "_t_assumption_report", "assumption_export": "_t_assumption_export", "assumption_import": "_t_assumption_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "assumptionkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	hypotheses.clear()
	compteur = 0
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("Assumption v1-2")
	lignes.append("hypotheses : " + str(hypotheses.size()) + "/" + str(PLAFOND_HYPOTHESES))
	lignes.append("compteur : " + str(compteur))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_assumption_add({"texte": "fichier present", "impact": "patch echoue"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("add en echec")
	var r2: Dictionary = _t_assumption_add({"texte": "", "impact": "x"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("texte vide accepte")
	var r3: Dictionary = _t_assumption_check({"id": "h1", "valide": false})
	if not bool(r3.get("ok", false)) or str(r3.get("etat", "")) != "invalide":
		echecs += 1
		notes.append("invalidation attendue")
	var rex: Dictionary = _t_assumption_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: Assumption = Assumption.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "hypotheses": hypotheses, "compteur": compteur, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("hypotheses") and typeof(d["hypotheses"]) == TYPE_DICTIONARY:
		hypotheses = d["hypotheses"]
	if d.has("compteur") and typeof(d["compteur"]) == TYPE_INT:
		compteur = int(d["compteur"])
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_assumption_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_assumption_import(args: Dictionary) -> Dictionary:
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

$AssumptionTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_ids_sequentiels(): echecs += 1
	if not test_verifier(): echecs += 1
	if not test_invalider_et_impact(): echecs += 1
	if not test_id_inconnu(): echecs += 1
	if not test_add_incomplet(): echecs += 1
	if not test_report_etats(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[ASSUMPTIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[ASSUMPTIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_assumptionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Assumption:
	return Assumption.new("user://t_assumptionkit/etat.json", Callable())

func test_add_ids_sequentiels() -> bool:
	var k: Assumption = _k()
	var r1: Dictionary = k.run({"action": "assumption_add", "texte": "a", "impact": "i"})
	var r2: Dictionary = k.run({"action": "assumption_add", "texte": "b", "impact": "j"})
	if str(r1.get("id", "")) != "h1" or str(r2.get("id", "")) != "h2":
		return false
	return true

func test_verifier() -> bool:
	var k: Assumption = _k()
	k.run({"action": "assumption_add", "texte": "a", "impact": "i"})
	var r: Dictionary = k.run({"action": "assumption_check", "id": "h1", "valide": true})
	if str(r.get("etat", "")) != "verifiee":
		return false
	return true

func test_invalider_et_impact() -> bool:
	var k: Assumption = _k()
	k.run({"action": "assumption_add", "texte": "a", "impact": "patch echoue"})
	var r: Dictionary = k.run({"action": "assumption_check", "id": "h1", "valide": false})
	if not str(r.get("resultat", "")).contains("impact : patch echoue"):
		return false
	return true

func test_id_inconnu() -> bool:
	var k: Assumption = _k()
	var r: Dictionary = k.run({"action": "assumption_check", "id": "h99", "valide": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_add_incomplet() -> bool:
	var k: Assumption = _k()
	var r: Dictionary = k.run({"action": "assumption_add", "texte": "a", "impact": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report_vide() -> bool:
	var k: Assumption = _k()
	var r: Dictionary = k.run({"action": "assumption_report"})
	if not str(r.get("resultat", "")).contains("aucune hypothese"):
		return false
	return true

func test_report_etats() -> bool:
	var k: Assumption = _k()
	k.run({"action": "assumption_add", "texte": "a", "impact": "i"})
	k.run({"action": "assumption_add", "texte": "b", "impact": "j"})
	k.run({"action": "assumption_check", "id": "h1", "valide": true})
	k.run({"action": "assumption_check", "id": "h2", "valide": false})
	var r: Dictionary = k.run({"action": "assumption_report"})
	if not str(r.get("resultat", "")).contains("verifiees : 1 - invalides : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_assumptionkit/persist.json"
	var k1: Assumption = Assumption.new(chemin_etat, Callable())
	k1.run({"action": "assumption_add", "texte": "p", "impact": "q"})
	var k2: Assumption = Assumption.new(chemin_etat, Callable())
	if not k2.hypotheses.has("h1"):
		return false
	return true

func test_self_test() -> bool:
	var k: Assumption = Assumption.new("user://t_assumptionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Assumption = Assumption.new("user://t_assumptionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "assumption_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Assumption = Assumption.new("user://t_assumptionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "assumption_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "assumption_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Assumption = Assumption.new("user://t_assumptionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "assumption_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "assumption_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/assumption.gd" $Assumption
Write-FileUtf8 "tests/assumptionkit_test.gd" $AssumptionTest

$AllScripts = @($Assumption, $AssumptionTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[ASSUMPTIONKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[ASSUMPTIONKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[ASSUMPTIONKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[ASSUMPTIONKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[ASSUMPTIONKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[ASSUMPTIONKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[ASSUMPTIONKIT] v1-2 termine : module + test + verification OK - 10 tests"
