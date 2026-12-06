# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agentshadowkit
# Module cible : addons/mandelkrafter/ai/core/agent_shadow.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agentshadowkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 480/500 agentshadowkit : AgentShadow (EXPERIENCE DES AGENTS V2)
# mode ombre : un agent observe sans agir et propose ce qu il aurait fait, comparaison avec l action reelle, rapport d ecarts, plafonds.
# TOOLs : agentshadow_start, agentshadow_report, agentshadow_export, agentshadow_import, aide, reset, version (7 TOOL(s))
# (v1-2) agentshadow_export / agentshadow_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : shadowrun.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agentshadow_start":
#       var ash_path: String = "res://addons/mandelkrafter/ai/core/agent_shadow.gd"
#       if not ResourceLoader.exists(ash_path):
#           return "ERROR: module agentshadowkit absent (executez build_mandelkraft_agentshadowkit.ps1)."
#       var ash_inst: RefCounted = load(ash_path).new()
#       var ash_res: Dictionary = ash_inst.call("run", args)
#       if not bool(ash_res.get("ok", false)):
#           return "ERROR: " + String(ash_res.get("error", ""))
#       return "OK: " + String(ash_res.get("resultat", ""))
#   "agentshadow_report":
#       var ash2_path: String = "res://addons/mandelkrafter/ai/core/agent_shadow.gd"
#       if not ResourceLoader.exists(ash2_path):
#           return "ERROR: module agentshadowkit absent (executez build_mandelkraft_agentshadowkit.ps1)."
#       var ash2_inst: RefCounted = load(ash2_path).new()
#       var ash2_res: Dictionary = ash2_inst.call("run", args)
#       if not bool(ash2_res.get("ok", false)):
#           return "ERROR: " + String(ash2_res.get("error", ""))
#       return "OK: " + String(ash2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentShadow = @'
# addons/mandelkrafter/ai/core/agent_shadow.gd - classe AgentShadow - Kit 480 agentshadowkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# ombre : l agent ombre propose, l agent reel agit ; ecarts comptes, rapport, plafonds.
class_name AgentShadow
extends RefCounted

const MARQUEUR: String = "agentshadowkit-v1-2"

const PLAFOND_PROPOSITIONS: int = 64
const PLAFOND_ECARTS: int = 64

var chemin_fichier: String = "user://ia/agentshadowkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var propositions: Dictionary = {}
var ecarts: Array = []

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

func _t_agentshadow_start(args: Dictionary) -> Dictionary:
	## enregistre la proposition de l agent ombre pour une etape ; l agent reel agit a cote.
	var etape: String = str(args.get("etape", ""))
	var proposition: String = str(args.get("proposition", ""))
	if etape == "" or proposition == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "etape ou proposition manquante"}
	if propositions.size() >= PLAFOND_PROPOSITIONS:
		return {"ok": false, "resultat": "", "error": "plafond de propositions atteint"}
	propositions[etape] = proposition
	entrees.append({"etape": etape, "proposition": proposition})
	_sauver()
	return {"ok": true, "resultat": "proposition ombre enregistree pour " + etape, "error": ""}

func _t_agentshadow_report(args: Dictionary) -> Dictionary:
	## compare la proposition ombre a l action reelle d une etape ; compte l ecart.
	var etape: String = str(args.get("etape", ""))
	var reel: String = str(args.get("reel", ""))
	if etape == "" or not propositions.has(etape):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "etape inconnue ou manquante"}
	var ombre: String = str(propositions[etape])
	var ecart: bool = ombre != reel
	if ecart and ecarts.size() < PLAFOND_ECARTS:
		ecarts.append(etape)
	var lignes: Array = []
	lignes.append("etape : " + etape)
	lignes.append("ombre : " + ombre)
	lignes.append("reel : " + reel)
	lignes.append("ecart : " + ("oui" if ecart else "non"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "ecart": ecart}

const ACTIONS: Array = ["agentshadow_start", "agentshadow_report", "agentshadow_export", "agentshadow_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agentshadow_start": "_t_agentshadow_start", "agentshadow_report": "_t_agentshadow_report", "agentshadow_export": "_t_agentshadow_export", "agentshadow_import": "_t_agentshadow_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agentshadowkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	propositions.clear()
	ecarts.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentShadow v1-2")
	lignes.append("propositions : " + str(propositions.size()) + "/" + str(PLAFOND_PROPOSITIONS))
	lignes.append("ecarts : " + str(ecarts.size()) + "/" + str(PLAFOND_ECARTS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agentshadow_start({"etape": "e1", "proposition": "creer le fichier"})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("proposition attendue")
	var r2: Dictionary = _t_agentshadow_report({"etape": "e1", "reel": "creer le fichier"})
	if not bool(r2.get("ok", false)) or bool(r2.get("ecart", true)):
		echecs += 1
		notes.append("pas d ecart attendu")
	var r3: Dictionary = _t_agentshadow_report({"etape": "inconnue", "reel": "x"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("etape inconnue acceptee")
	var rex: Dictionary = _t_agentshadow_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentShadow = AgentShadow.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "propositions": propositions, "ecarts": ecarts, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("propositions") and typeof(d["propositions"]) == TYPE_DICTIONARY:
		propositions = d["propositions"]
	if d.has("ecarts") and typeof(d["ecarts"]) == TYPE_ARRAY:
		ecarts = d["ecarts"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_agentshadow_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agentshadow_import(args: Dictionary) -> Dictionary:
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

$AgentShadowTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_proposition(): echecs += 1
	if not test_proposition_manquante(): echecs += 1
	if not test_ecart_oui(): echecs += 1
	if not test_ecart_non(): echecs += 1
	if not test_etape_inconnue(): echecs += 1
	if not test_rapport_ecarts(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTSHADOWKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTSHADOWKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentshadowkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentShadow:
	return AgentShadow.new("user://t_agentshadowkit/etat.json", Callable())

func test_proposition() -> bool:
	var k: AgentShadow = _k()
	var r: Dictionary = k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p"})
	if not str(r.get("resultat", "")).contains("e1"):
		return false
	return true

func test_proposition_manquante() -> bool:
	var k: AgentShadow = _k()
	var r: Dictionary = k.run({"action": "agentshadow_start", "etape": "e1", "proposition": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_ecart_oui() -> bool:
	var k: AgentShadow = _k()
	k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p1"})
	var r: Dictionary = k.run({"action": "agentshadow_report", "etape": "e1", "reel": "p2"})
	if not bool(r.get("ecart", true)):
		return false
	return true

func test_ecart_non() -> bool:
	var k: AgentShadow = _k()
	k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p"})
	var r: Dictionary = k.run({"action": "agentshadow_report", "etape": "e1", "reel": "p"})
	if bool(r.get("ecart", true)):
		return false
	return true

func test_etape_inconnue() -> bool:
	var k: AgentShadow = _k()
	var r: Dictionary = k.run({"action": "agentshadow_report", "etape": "zz", "reel": "x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport_ecarts() -> bool:
	var k: AgentShadow = _k()
	k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p1"})
	k.run({"action": "agentshadow_report", "etape": "e1", "reel": "p2"})
	if not str(k.rapport()).contains("ecarts : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentshadowkit/persist.json"
	var k1: AgentShadow = AgentShadow.new(chemin_etat, Callable())
	k1.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p"})
	var k2: AgentShadow = AgentShadow.new(chemin_etat, Callable())
	if not k2.propositions.has("e1"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentShadow = AgentShadow.new("user://t_agentshadowkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentShadow = AgentShadow.new("user://t_agentshadowkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentshadow_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentShadow = AgentShadow.new("user://t_agentshadowkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentshadow_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentshadow_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentShadow = AgentShadow.new("user://t_agentshadowkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentshadow_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentshadow_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/agent_shadow.gd" $AgentShadow
Write-FileUtf8 "tests/agentshadowkit_test.gd" $AgentShadowTest

$AllScripts = @($AgentShadow, $AgentShadowTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTSHADOWKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTSHADOWKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTSHADOWKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTSHADOWKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTSHADOWKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTSHADOWKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTSHADOWKIT] v1-2 termine : module + test + verification OK - 10 tests"
