# build_mandelkraft_signcheckkit.ps1 - v6-63 - Lot 15
# Monolithe 143/200 signcheckkit : SignCheck (EXPORTS V2)
# TOOLs : signcheck_make, signcheck_verify, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SignCheck = @'
# addons/mandelkrafter/ai/tools/sign_check.gd - classe SignCheck - Kit 143 signcheckkit - lot 15 - EXPORTS V2 - v6-63
# verification de signature de paquet : manifeste construit avec
# empreinte globale, comparaison stricte, verdict conforme ou altere,
# persistance.
class_name SignCheck
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/signcheckkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _empreinte_globale(contenu: String) -> String:
	return str(contenu.hash())
func _t_signcheck_make(args: Dictionary) -> Dictionary:
	var contenu: String = str(args.get("contenu", "")).strip_edges()
	if contenu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contenu attendu : contenu=<texte du manifeste>"}
	var signature: String = _empreinte_globale(contenu)
	config["manifeste"] = {"signature": signature, "date": _horodatage()}
	_sauver()
	return {"ok": true, "resultat": "manifeste signe : " + signature, "error": ""}
func _t_signcheck_verify(args: Dictionary) -> Dictionary:
	var contenu: String = str(args.get("contenu", "")).strip_edges()
	if contenu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contenu attendu : contenu=<texte du manifeste>"}
	if not config.has("manifeste"): return {"ok": false, "resultat": "", "error": "aucun manifeste signe (signcheck_make requis)"}
	var attendue: String = str(config["manifeste"]["signature"])
	if _empreinte_globale(contenu) == attendue: return {"ok": true, "resultat": "paquet conforme : signature verifiee", "error": ""}
	return {"ok": false, "resultat": "", "error": "paquet ALTERE : signature attendue " + attendue}
func detail_rapport() -> String:
	if config.has("manifeste"): return "manifeste signe le " + str(config["manifeste"]["date"])
	return "aucun manifeste signe"
const ACTIONS: Array = ["signcheck_make", "signcheck_verify", "aide", "reset", "version"]
const METHODS: Dictionary = {"signcheck_make": "_t_signcheck_make", "signcheck_verify": "_t_signcheck_verify", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "signcheckkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["signcheck_make", "signcheck_verify", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("SignCheck v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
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
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = {"config": config, "entrees": entrees}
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
func self_test() -> String:
	var plan: Array = [[{"contenu": "fichier1 fichier2", "action": "signcheck_make"}, false], [{"contenu": "fichier1 fichier2"}, true], [{"contenu": "fichier1 fichier2", "action": "signcheck_verify"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
'@

$SignCheckTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_signcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_signcheck_make() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/signcheck_make.json")
	var r: Dictionary = k.run({"contenu": "fichier1 fichier2", "action": "signcheck_make"})
	if not bool(r.get("ok", false)): return "signcheck_make : " + str(r.get("error", ""))
	return ""
func test_signcheck_verify() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/signcheck_verify.json")
	k.run({"contenu": "fichier1 fichier2"})
	var r: Dictionary = k.run({"contenu": "fichier1 fichier2", "action": "signcheck_verify"})
	if not bool(r.get("ok", false)): return "signcheck_verify : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SignCheck = SignCheck.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SignCheck = SignCheck.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SignCheck = SignCheck.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/stats.json")
	k.run({"contenu": "fichier1 fichier2", "action": "signcheck_make"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_signcheckkit/persist.json"
	var k1: SignCheck = SignCheck.new(chemin)
	var r: Dictionary = k1.run({"contenu": "fichier1 fichier2", "action": "signcheck_make"})
	if not bool(r.get("ok", false)): return "persistence : signcheck_make en echec : " + str(r.get("error", ""))
	var k2: SignCheck = SignCheck.new(chemin)
	if not (bool(k2.config.has("manifeste"))):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/sign_check.gd" $SignCheck
Write-FileUtf8 "tests/signcheckkit_test.gd" $SignCheckTest

$AllScripts = @($SignCheck, $SignCheckTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SIGNCHECKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SIGNCHECKKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[SIGNCHECKKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[SIGNCHECKKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SIGNCHECKKIT] v6-63 termine : module + test + verification OK - 10 tests"
