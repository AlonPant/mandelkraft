# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agentquietkit
# Module cible : addons/mandelkrafter/ai/ui/agent_quiet.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agentquietkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 477/500 agentquietkit : AgentQuiet (EXPERIENCE DES AGENTS V2)
# mode silencieux : reduction des messages non essentiels de l agent (progres, rappels), reglages par categorie, restauration, plafonds.
# TOOLs : agentquiet_set, agentquiet_status, agentquiet_export, agentquiet_import, aide, reset, version (7 TOOL(s))
# (v1-2) agentquiet_export / agentquiet_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : zenmodekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agentquiet_set":
#       var aq_path: String = "res://addons/mandelkrafter/ai/ui/agent_quiet.gd"
#       if not ResourceLoader.exists(aq_path):
#           return "ERROR: module agentquietkit absent (executez build_mandelkraft_agentquietkit.ps1)."
#       var aq_inst: RefCounted = load(aq_path).new()
#       var aq_res: Dictionary = aq_inst.call("run", args)
#       if not bool(aq_res.get("ok", false)):
#           return "ERROR: " + String(aq_res.get("error", ""))
#       return "OK: " + String(aq_res.get("resultat", ""))
#   "agentquiet_status":
#       var aq2_path: String = "res://addons/mandelkrafter/ai/ui/agent_quiet.gd"
#       if not ResourceLoader.exists(aq2_path):
#           return "ERROR: module agentquietkit absent (executez build_mandelkraft_agentquietkit.ps1)."
#       var aq2_inst: RefCounted = load(aq2_path).new()
#       var aq2_res: Dictionary = aq2_inst.call("run", args)
#       if not bool(aq2_res.get("ok", false)):
#           return "ERROR: " + String(aq2_res.get("error", ""))
#       return "OK: " + String(aq2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentQuiet = @'
# addons/mandelkrafter/ai/ui/agent_quiet.gd - classe AgentQuiet - Kit 477 agentquietkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# silence : categories (progres, rappels, details) muettes ou non, restauration, essentiel toujours affiche.
class_name AgentQuiet
extends RefCounted

const MARQUEUR: String = "agentquietkit-v1-2"

const CATEGORIES: Array = ["progres", "rappels", "details"]

var chemin_fichier: String = "user://ia/agentquietkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var muettes: Array = []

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

func _t_agentquiet_set(args: Dictionary) -> Dictionary:
	## regle une categorie : muette : bool ; restaure tout si restaure:true.
	if bool(args.get("restaure", false)):
		muettes.clear()
		_sauver()
		return {"ok": true, "resultat": "toutes les categories restaurees", "error": ""}
	var cat: String = str(args.get("categorie", ""))
	if not CATEGORIES.has(cat):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "categorie inconnue (progres, rappels, details)"}
	var muette: bool = bool(args.get("muette", true))
	if muette and not muettes.has(cat):
		muettes.append(cat)
	elif not muette and muettes.has(cat):
		muettes.erase(cat)
	_sauver()
	return {"ok": true, "resultat": cat + " : " + ("muet" if muette else "audible"), "error": ""}

func _t_agentquiet_status(args: Dictionary) -> Dictionary:
	## statut : categories muettes, essentiel toujours affiche.
	var lignes: Array = []
	lignes.append("muettes : " + str(muettes.size()) + "/" + str(CATEGORIES.size()))
	for m: String in muettes:
		lignes.append(m + " : muet")
	lignes.append("essentiel : toujours affiche")
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "muettes": muettes}

const ACTIONS: Array = ["agentquiet_set", "agentquiet_status", "agentquiet_export", "agentquiet_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentquiet_set": "_t_agentquiet_set", "agentquiet_status": "_t_agentquiet_status", "agentquiet_export": "_t_agentquiet_export", "agentquiet_import": "_t_agentquiet_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agentquietkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	muettes.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentQuiet v1-2")
	lignes.append("muettes : " + str(muettes))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agentquiet_set({"categorie": "progres", "muette": true})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("muet"):
		echecs += 1
		notes.append("categorie muette attendue")
	var r2: Dictionary = _t_agentquiet_set({"categorie": "inconnue", "muette": true})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("categorie inconnue acceptee")
	var r3: Dictionary = _t_agentquiet_set({"restaure": true})
	if not bool(r3.get("ok", false)) or muettes.size() != 0:
		echecs += 1
		notes.append("restauration attendue")
	var rex: Dictionary = _t_agentquiet_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentQuiet = AgentQuiet.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "muettes": muettes, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("muettes") and typeof(d["muettes"]) == TYPE_ARRAY:
		muettes = d["muettes"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentquiet_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentquiet_import(args: Dictionary) -> Dictionary:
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

$AgentQuietTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_muette(): echecs += 1
	if not test_set_audible(): echecs += 1
	if not test_categorie_inconnue(): echecs += 1
	if not test_status(): echecs += 1
	if not test_essentiel_toujours(): echecs += 1
	if not test_restauration(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTQUIETKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTQUIETKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentquietkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentQuiet:
	return AgentQuiet.new("user://t_agentquietkit/etat.json", Callable())

func test_set_muette() -> bool:
	var k: AgentQuiet = _k()
	var r: Dictionary = k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	if not str(r.get("resultat", "")).contains("progres : muet"):
		return false
	return true

func test_set_audible() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	var r: Dictionary = k.run({"action": "agentquiet_set", "categorie": "progres", "muette": false})
	if not str(r.get("resultat", "")).contains("audible"):
		return false
	return true

func test_categorie_inconnue() -> bool:
	var k: AgentQuiet = _k()
	var r: Dictionary = k.run({"action": "agentquiet_set", "categorie": "x", "muette": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_status() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "details", "muette": true})
	var r: Dictionary = k.run({"action": "agentquiet_status"})
	if not str(r.get("resultat", "")).contains("muettes : 1/3"):
		return false
	return true

func test_essentiel_toujours() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	var r: Dictionary = k.run({"action": "agentquiet_status"})
	if not str(r.get("resultat", "")).contains("essentiel : toujours affiche"):
		return false
	return true

func test_restauration() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	k.run({"action": "agentquiet_set", "categorie": "details", "muette": true})
	k.run({"action": "agentquiet_set", "restaure": true})
	if k.muettes.size() != 0:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentquietkit/persist.json"
	var k1: AgentQuiet = AgentQuiet.new(chemin_etat, Callable())
	k1.run({"action": "agentquiet_set", "categorie": "rappels", "muette": true})
	var k2: AgentQuiet = AgentQuiet.new(chemin_etat, Callable())
	if not k2.muettes.has("rappels"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentquiet_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentquiet_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentquiet_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentquiet_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentquiet_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/ui/agent_quiet.gd" $AgentQuiet
Write-FileUtf8 "tests/agentquietkit_test.gd" $AgentQuietTest

$AllScripts = @($AgentQuiet, $AgentQuietTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTQUIETKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTQUIETKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTQUIETKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTQUIETKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTQUIETKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTQUIETKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTQUIETKIT] v1-2 termine : module + test + verification OK - 10 tests"
