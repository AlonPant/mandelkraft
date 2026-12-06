# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agentexplainkit
# Module cible : addons/mandelkrafter/ai/core/agent_explain.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agentexplainkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 478/500 agentexplainkit : AgentExplain (EXPERIENCE DES AGENTS V2)
# explications a l utilisateur : pourquoi cette action (decision, outil, fichier), format court declare, plafonds, complement de agentetiquettekit (forme) par le fond.
# TOOLs : agentexplain_why, agentexplain_export, agentexplain_import, aide, reset, version (6 TOOL(s))
# (v1-2) agentexplain_export / agentexplain_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : adrkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agentexplain_why":
#       var ex_path: String = "res://addons/mandelkrafter/ai/core/agent_explain.gd"
#       if not ResourceLoader.exists(ex_path):
#           return "ERROR: module agentexplainkit absent (executez build_mandelkraft_agentexplainkit.ps1)."
#       var ex_inst: RefCounted = load(ex_path).new()
#       var ex_res: Dictionary = ex_inst.call("run", args)
#       if not bool(ex_res.get("ok", false)):
#           return "ERROR: " + String(ex_res.get("error", ""))
#       return "OK: " + String(ex_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentExplain = @'
# addons/mandelkrafter/ai/core/agent_explain.gd - classe AgentExplain - Kit 478 agentexplainkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# pourquoi : decision, outil, fichier ; format court, plafond de longueur, historique.
class_name AgentExplain
extends RefCounted

const MARQUEUR: String = "agentexplainkit-v1-2"

const PLAFOND_LONGUEUR: int = 300
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/agentexplainkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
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

func _t_agentexplain_why(args: Dictionary) -> Dictionary:
	## explique une action : decision, outil, fichier ; format court, plafond.
	var decision: String = str(args.get("decision", ""))
	var outil: String = str(args.get("outil", ""))
	var fichier: String = str(args.get("fichier", ""))
	if decision == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "decision manquante"}
	var lignes: Array = []
	lignes.append("POURQUOI : " + decision)
	if outil != "":
		lignes.append("outil : " + outil)
	if fichier != "":
		lignes.append("fichier : " + fichier)
	var texte: String = "\n".join(lignes)
	var tronque: bool = texte.length() > PLAFOND_LONGUEUR
	if tronque:
		texte = texte.substr(0, PLAFOND_LONGUEUR) + "..."
	if journal.size() >= PLAFOND_JOURNAL:
		journal.pop_front()
	journal.append(_horodatage() + " " + decision)
	_sauver()
	return {"ok": true, "resultat": texte, "error": "", "tronque": tronque}

const ACTIONS: Array = ["agentexplain_why", "agentexplain_export", "agentexplain_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentexplain_why": "_t_agentexplain_why", "agentexplain_export": "_t_agentexplain_export", "agentexplain_import": "_t_agentexplain_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agentexplainkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentExplain v1-2")
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agentexplain_why({"decision": "tri des fichiers", "outil": "fileclasskit", "fichier": "a.gd"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("POURQUOI : tri des fichiers"):
		echecs += 1
		notes.append("explication attendue")
	var r2: Dictionary = _t_agentexplain_why({"decision": ""})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("decision vide acceptee")
	var r3: Dictionary = _t_agentexplain_why({"decision": "d"})
	if not bool(r3.get("ok", false)) or journal.size() != 2:
		echecs += 1
		notes.append("journal attendu")
	var rex: Dictionary = _t_agentexplain_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentExplain = AgentExplain.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentexplain_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentexplain_import(args: Dictionary) -> Dictionary:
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

$AgentExplainTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_explication_complete(): echecs += 1
	if not test_decision_seule(): echecs += 1
	if not test_decision_manquante(): echecs += 1
	if not test_troncature(): echecs += 1
	if not test_pas_de_troncature(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTEXPLAINKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTEXPLAINKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentexplainkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentExplain:
	return AgentExplain.new("user://t_agentexplainkit/etat.json", Callable())

func test_explication_complete() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": "d", "outil": "o", "fichier": "f"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("POURQUOI : d") or not texte.contains("outil : o") or not texte.contains("fichier : f"):
		return false
	return true

func test_decision_seule() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": "d"})
	var texte: String = str(r.get("resultat", ""))
	if texte.contains("outil :") or texte.contains("fichier :"):
		return false
	return true

func test_decision_manquante() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_troncature() -> bool:
	var k: AgentExplain = _k()
	var gros: String = ""
	for i: int in range(200):
		gros += "x"
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": gros})
	if not bool(r.get("tronque", false)):
		return false
	return true

func test_pas_de_troncature() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": "court"})
	if bool(r.get("tronque", true)):
		return false
	return true

func test_journal() -> bool:
	var k: AgentExplain = _k()
	k.run({"action": "agentexplain_why", "decision": "d1"})
	k.run({"action": "agentexplain_why", "decision": "d2"})
	if not str(k.rapport()).contains("journal : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentexplainkit/persist.json"
	var k1: AgentExplain = AgentExplain.new(chemin_etat, Callable())
	k1.run({"action": "agentexplain_why", "decision": "d"})
	var k2: AgentExplain = AgentExplain.new(chemin_etat, Callable())
	if k2.journal.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: AgentExplain = AgentExplain.new("user://t_agentexplainkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentExplain = AgentExplain.new("user://t_agentexplainkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentexplain_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentExplain = AgentExplain.new("user://t_agentexplainkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentexplain_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentexplain_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentExplain = AgentExplain.new("user://t_agentexplainkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentexplain_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentexplain_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/agent_explain.gd" $AgentExplain
Write-FileUtf8 "tests/agentexplainkit_test.gd" $AgentExplainTest

$AllScripts = @($AgentExplain, $AgentExplainTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTEXPLAINKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTEXPLAINKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTEXPLAINKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTEXPLAINKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTEXPLAINKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTEXPLAINKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTEXPLAINKIT] v1-2 termine : module + test + verification OK - 10 tests"
