# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agentconflictkit
# Module cible : addons/mandelkrafter/ai/core/agent_conflict.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agentconflictkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 479/500 agentconflictkit : AgentConflict (EXPERIENCE DES AGENTS V2)
# conflits entre agents : meme fichier vise, verrous declares, arbitrage (priorite, ordre), journal des conflits.
# TOOLs : agentconflict_check, agentconflict_resolve, agentconflict_export, agentconflict_import, aide, reset, version (7 TOOL(s))
# (v1-2) agentconflict_export / agentconflict_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : filelockdetectkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agentconflict_check":
#       var ac_path: String = "res://addons/mandelkrafter/ai/core/agent_conflict.gd"
#       if not ResourceLoader.exists(ac_path):
#           return "ERROR: module agentconflictkit absent (executez build_mandelkraft_agentconflictkit.ps1)."
#       var ac_inst: RefCounted = load(ac_path).new()
#       var ac_res: Dictionary = ac_inst.call("run", args)
#       if not bool(ac_res.get("ok", false)):
#           return "ERROR: " + String(ac_res.get("error", ""))
#       return "OK: " + String(ac_res.get("resultat", ""))
#   "agentconflict_resolve":
#       var ac2_path: String = "res://addons/mandelkrafter/ai/core/agent_conflict.gd"
#       if not ResourceLoader.exists(ac2_path):
#           return "ERROR: module agentconflictkit absent (executez build_mandelkraft_agentconflictkit.ps1)."
#       var ac2_inst: RefCounted = load(ac2_path).new()
#       var ac2_res: Dictionary = ac2_inst.call("run", args)
#       if not bool(ac2_res.get("ok", false)):
#           return "ERROR: " + String(ac2_res.get("error", ""))
#       return "OK: " + String(ac2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentConflict = @'
# addons/mandelkrafter/ai/core/agent_conflict.gd - classe AgentConflict - Kit 479 agentconflictkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# conflits : deux agents visent le meme fichier ; arbitrage par priorite puis ordre ; verrous et journal.
class_name AgentConflict
extends RefCounted

const MARQUEUR: String = "agentconflictkit-v1-2"

const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/agentconflictkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var verrous: Dictionary = {}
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

func _t_agentconflict_check(args: Dictionary) -> Dictionary:
	## declare un verrou : agent, fichier, priorite ; signale le conflit si le fichier est deja verrouille.
	var agent: String = str(args.get("agent", ""))
	var fichier: String = str(args.get("fichier", ""))
	if agent == "" or fichier == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "agent ou fichier manquant"}
	var priorite: int = int(args.get("priorite", 1))
	var conflit: bool = verrous.has(fichier) and str(verrous[fichier].get("agent", "")) != agent
	verrous[fichier] = {"agent": agent, "priorite": priorite, "ordre": entrees.size()}
	entrees.append({"agent": agent, "fichier": fichier, "priorite": priorite})
	_sauver()
	if conflit:
		journal.append(_horodatage() + " conflit sur " + fichier)
		return {"ok": true, "resultat": "CONFLIT : " + fichier + " deja vise", "error": "", "conflit": true}
	return {"ok": true, "resultat": "verrou pose sur " + fichier + " par " + agent, "error": "", "conflit": false}

func _t_agentconflict_resolve(args: Dictionary) -> Dictionary:
	## arbitre un fichier : gagnant = priorite la plus haute, puis premier arrive.
	var fichier: String = str(args.get("fichier", ""))
	if fichier == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fichier manquant"}
	var candidats: Array = []
	for e: Dictionary in entrees:
		if str(e.get("fichier", "")) == fichier:
			candidats.append(e)
	if candidats.is_empty():
		return {"ok": false, "resultat": "", "error": "aucun verrou sur ce fichier"}
	var gagnant: Dictionary = candidats[0]
	for c: Dictionary in candidats:
		if int(c.get("priorite", 0)) > int(gagnant.get("priorite", 0)):
			gagnant = c
	if int(gagnant.get("priorite", 0)) >= 1:
		for c: Dictionary in candidats:
			if int(c.get("priorite", 0)) == int(gagnant.get("priorite", 0)) and entrees.find(c) < entrees.find(gagnant):
				gagnant = c
	journal.append(_horodatage() + " arbitrage " + fichier + " -> " + str(gagnant.get("agent", "")))
	verrous.erase(fichier)
	_sauver()
	return {"ok": true, "resultat": "gagnant : " + str(gagnant.get("agent", "")) + " sur " + fichier, "error": "", "gagnant": gagnant}

const ACTIONS: Array = ["agentconflict_check", "agentconflict_resolve", "agentconflict_export", "agentconflict_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentconflict_check": "_t_agentconflict_check", "agentconflict_resolve": "_t_agentconflict_resolve", "agentconflict_export": "_t_agentconflict_export", "agentconflict_import": "_t_agentconflict_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agentconflictkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	verrous.clear()
	journal.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentConflict v1-2")
	lignes.append("verrous : " + str(verrous.size()))
	lignes.append("journal : " + str(journal.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agentconflict_check({"agent": "a", "fichier": "f.gd", "priorite": 1})
	if not bool(r1.get("ok", false)) or bool(r1.get("conflit", true)):
		echecs += 1
		notes.append("premier verrou sans conflit attendu")
	var r2: Dictionary = _t_agentconflict_check({"agent": "b", "fichier": "f.gd", "priorite": 2})
	if not bool(r2.get("ok", false)) or not bool(r2.get("conflit", false)):
		echecs += 1
		notes.append("conflit attendu")
	var r3: Dictionary = _t_agentconflict_check({"agent": "", "fichier": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("agent vide accepte")
	var rex: Dictionary = _t_agentconflict_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentConflict = AgentConflict.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "verrous": verrous, "journal": journal, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("verrous") and typeof(d["verrous"]) == TYPE_DICTIONARY:
		verrous = d["verrous"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentconflict_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentconflict_import(args: Dictionary) -> Dictionary:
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

$AgentConflictTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_pas_de_conflit(): echecs += 1
	if not test_conflit_meme_fichier(): echecs += 1
	if not test_pas_de_conflit_meme_agent(): echecs += 1
	if not test_arbitrage_priorite(): echecs += 1
	if not test_arbitrage_ordre(): echecs += 1
	if not test_resolve_sans_verrou(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTCONFLICTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTCONFLICTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentconflictkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentConflict:
	return AgentConflict.new("user://t_agentconflictkit/etat.json", Callable())

func test_pas_de_conflit() -> bool:
	var k: AgentConflict = _k()
	var r: Dictionary = k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f1.gd"})
	if bool(r.get("conflit", true)):
		return false
	return true

func test_conflit_meme_fichier() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	var r: Dictionary = k.run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd"})
	if not bool(r.get("conflit", false)):
		return false
	return true

func test_pas_de_conflit_meme_agent() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	var r: Dictionary = k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	if bool(r.get("conflit", true)):
		return false
	return true

func test_arbitrage_priorite() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd", "priorite": 1})
	k.run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd", "priorite": 3})
	var r: Dictionary = k.run({"action": "agentconflict_resolve", "fichier": "f.gd"})
	if not str(r.get("resultat", "")).contains("gagnant : b"):
		return false
	return true

func test_arbitrage_ordre() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd", "priorite": 2})
	k.run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd", "priorite": 2})
	var r: Dictionary = k.run({"action": "agentconflict_resolve", "fichier": "f.gd"})
	if not str(r.get("resultat", "")).contains("gagnant : a"):
		return false
	return true

func test_resolve_sans_verrou() -> bool:
	var k: AgentConflict = _k()
	var r: Dictionary = k.run({"action": "agentconflict_resolve", "fichier": "rien.gd"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentconflictkit/persist.json"
	var k1: AgentConflict = AgentConflict.new(chemin_etat, Callable())
	k1.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	var k2: AgentConflict = AgentConflict.new(chemin_etat, Callable())
	if not k2.verrous.has("f.gd"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentConflict = AgentConflict.new("user://t_agentconflictkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentConflict = AgentConflict.new("user://t_agentconflictkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentconflict_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentConflict = AgentConflict.new("user://t_agentconflictkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentconflict_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentconflict_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentConflict = AgentConflict.new("user://t_agentconflictkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentconflict_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentconflict_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/agent_conflict.gd" $AgentConflict
Write-FileUtf8 "tests/agentconflictkit_test.gd" $AgentConflictTest

$AllScripts = @($AgentConflict, $AgentConflictTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTCONFLICTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTCONFLICTKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTCONFLICTKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTCONFLICTKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTCONFLICTKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTCONFLICTKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTCONFLICTKIT] v1-2 termine : module + test + verification OK - 10 tests"
