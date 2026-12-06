# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agentonboardkit
# Module cible : addons/mandelkrafter/ai/core/agent_onboard.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agentonboardkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 471/500 agentonboardkit : AgentOnboard (EXPERIENCE DES AGENTS V2)
# brief d arrivee d un agent : paquet d accueil minimal (etat projet, conventions, tache en cours, plafonds), construction depuis les savoirs, mesure de la taille du brief.
# TOOLs : agentonboard_brief, agentonboard_export, agentonboard_import, aide, reset, version (6 TOOL(s))
# (v1-2) agentonboard_export / agentonboard_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : handoffkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agentonboard_brief":
#       var ob_path: String = "res://addons/mandelkrafter/ai/core/agent_onboard.gd"
#       if not ResourceLoader.exists(ob_path):
#           return "ERROR: module agentonboardkit absent (executez build_mandelkraft_agentonboardkit.ps1)."
#       var ob_inst: RefCounted = load(ob_path).new()
#       var ob_res: Dictionary = ob_inst.call("run", args)
#       if not bool(ob_res.get("ok", false)):
#           return "ERROR: " + String(ob_res.get("error", ""))
#       return "OK: " + String(ob_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentOnboard = @'
# addons/mandelkrafter/ai/core/agent_onboard.gd - classe AgentOnboard - Kit 471 agentonboardkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# brief : sections declarees (etat, conventions, tache), taille mesuree, plafond, minimal d abord.
class_name AgentOnboard
extends RefCounted

const MARQUEUR: String = "agentonboardkit-v1-2"

const PLAFOND_BRIEF: int = 2000

var chemin_fichier: String = "user://ia/agentonboardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_brief: String = ""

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

func _t_agentonboard_brief(args: Dictionary) -> Dictionary:
	## construit le brief minimal : etat, conventions, tache ; taille mesuree contre le plafond.
	var etat: String = str(args.get("etat", ""))
	var conventions: Array = args.get("conventions", [])
	var tache: String = str(args.get("tache", ""))
	if etat == "" or tache == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "etat et tache requis"}
	var lignes: Array = []
	lignes.append("[BRIEF] etat : " + etat)
	if conventions.size() > 0:
		lignes.append("[BRIEF] conventions : " + ", ".join(conventions))
	lignes.append("[BRIEF] tache : " + tache)
	var brief: String = "\n".join(lignes)
	var taille: int = brief.length()
	var alerte: String = ""
	if taille > PLAFOND_BRIEF:
		alerte = "brief trop long (" + str(taille) + " > " + str(PLAFOND_BRIEF) + "), reduire"
	dernier_brief = brief
	_sauver()
	var res: Array = []
	res.append(brief)
	res.append("taille : " + str(taille) + "/" + str(PLAFOND_BRIEF))
	if alerte != "":
		res.append("alerte : " + alerte)
	return {"ok": true, "resultat": "\n".join(res), "error": "", "taille": taille, "alerte": alerte}

const ACTIONS: Array = ["agentonboard_brief", "agentonboard_export", "agentonboard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentonboard_brief": "_t_agentonboard_brief", "agentonboard_export": "_t_agentonboard_export", "agentonboard_import": "_t_agentonboard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agentonboardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_brief = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentOnboard v1-2")
	lignes.append("plafond brief : " + str(PLAFOND_BRIEF))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agentonboard_brief({"etat": "projet ok", "conventions": ["tabs"], "tache": "kit 471"})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("[BRIEF] tache : kit 471"):
		echecs += 1
		notes.append("brief attendu")
	var r2: Dictionary = _t_agentonboard_brief({"etat": "", "tache": "x"})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("etat vide accepte")
	var r3: Dictionary = _t_agentonboard_brief({"etat": "e", "tache": "t"})
	if not bool(r3.get("ok", false)) or int(r3.get("taille", 0)) <= 0:
		echecs += 1
		notes.append("taille mesuree attendue")
	var rex: Dictionary = _t_agentonboard_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentOnboard = AgentOnboard.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_brief": dernier_brief, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentonboard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentonboard_import(args: Dictionary) -> Dictionary:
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

$AgentOnboardTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_brief_complet(): echecs += 1
	if not test_brief_minimal(): echecs += 1
	if not test_taille(): echecs += 1
	if not test_etat_manquant(): echecs += 1
	if not test_tache_manquante(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTONBOARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTONBOARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentonboardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentOnboard:
	return AgentOnboard.new("user://t_agentonboardkit/etat.json", Callable())

func test_brief_complet() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "conventions": ["c1"], "tache": "t"})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("etat : ok") or not texte.contains("conventions : c1") or not texte.contains("tache : t"):
		return false
	return true

func test_brief_minimal() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "tache": "t"})
	if not str(r.get("resultat", "")).contains("[BRIEF]"):
		return false
	return true

func test_taille() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "tache": "t"})
	if int(r.get("taille", 0)) <= 0:
		return false
	return true

func test_etat_manquant() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "", "tache": "t"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tache_manquante() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "tache": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: AgentOnboard = _k()
	var gros: String = ""
	for i: int in range(300):
		gros += "x"
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": gros, "tache": gros})
	if str(r.get("alerte", "x")) == "":
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentonboardkit/persist.json"
	var k1: AgentOnboard = AgentOnboard.new(chemin_etat, Callable())
	k1.run({"action": "agentonboard_brief", "etat": "ok", "tache": "t"})
	var k2: AgentOnboard = AgentOnboard.new(chemin_etat, Callable())
	if k2.dernier_brief == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentonboard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentonboard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentonboard_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentonboard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentonboard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/agent_onboard.gd" $AgentOnboard
Write-FileUtf8 "tests/agentonboardkit_test.gd" $AgentOnboardTest

$AllScripts = @($AgentOnboard, $AgentOnboardTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTONBOARDKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTONBOARDKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTONBOARDKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTONBOARDKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTONBOARDKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTONBOARDKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTONBOARDKIT] v1-2 termine : module + test + verification OK - 10 tests"
