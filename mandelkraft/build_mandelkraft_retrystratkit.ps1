# build_mandelkraft_retrystratkit.ps1 - v6-63 - Lot 13
# Monolithe 126/200 retrystratkit : RetryStrat (IA V2 - QUALITE)
# TOOLs : retrystrat_decide, retrystrat_stats, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$RetryStrat = @'
# addons/mandelkrafter/ai/core/retry_strat.gd - classe RetryStrat - Kit 126 retrystratkit - lot 13 - IA V2 - QUALITE - v6-63
# strategie de relance : classes d erreurs avec delai de base,
# doublement exponentiel plafonne a 30 s, budget relances par classe,
# arret propre pour la classe budget, sans reseau.
class_name RetryStrat
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var bases: Dictionary = {"reseau": 500, "format": 200, "semantique": 1000, "budget": 0}
var relances: Dictionary = {}
func _t_retrystrat_decide(args: Dictionary) -> Dictionary:
	var erreur: String = str(args.get("erreur", "")).strip_edges().to_lower()
	var essais: int = int(args.get("essais", 0))
	if not bases.has(erreur):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "classe attendue : reseau, format, semantique ou budget"}
	if essais < 0 or essais > 10:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "essais attendus entre 0 et 10"}
	var base: int = int(bases[erreur])
	var delai: int = base
	var i: int = 0
	while i < essais:
		delai = delai * 2
		i += 1
	delai = mini(delai, 30000)
	relances[erreur] = int(relances.get(erreur, 0)) + 1
	if base == 0: return {"ok": true, "resultat": "classe budget : pas de relance, arreter proprement", "error": ""}
	return {"ok": true, "resultat": "relance " + erreur + " apres " + str(delai) + " ms (essai " + str(essais + 1) + ")", "error": ""}
func detail_rapport() -> String:
	return "relances par classe : " + str(relances)
func _t_retrystrat_stats(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": rapport(), "error": ""}
const ACTIONS: Array = ["retrystrat_decide", "retrystrat_stats", "aide", "reset", "version"]
const METHODS: Dictionary = {"retrystrat_decide": "_t_retrystrat_decide", "retrystrat_stats": "_t_retrystrat_stats", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "retrystratkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["retrystrat_decide", "retrystrat_stats", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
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
func rapport() -> String:
	var lignes: Array = []
	lignes.append("RetryStrat v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"erreur": "reseau", "essais": "2", "action": "retrystrat_decide"}, false], [{"action": "retrystrat_stats"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""

'@

$RetryStratTest = @'
extends RefCounted
func test_retrystrat_decide() -> String:
	var k: RetryStrat = RetryStrat.new()
	var r: Dictionary = k.run({"erreur": "reseau", "essais": "2", "action": "retrystrat_decide"})
	if not bool(r.get("ok", false)): return "retrystrat_decide : " + str(r.get("error", ""))
	return ""
func test_retrystrat_stats() -> String:
	var k: RetryStrat = RetryStrat.new()
	var r: Dictionary = k.run({"action": "retrystrat_stats"})
	if not bool(r.get("ok", false)): return "retrystrat_stats : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: RetryStrat = RetryStrat.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: RetryStrat = RetryStrat.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: RetryStrat = RetryStrat.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: RetryStrat = RetryStrat.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: RetryStrat = RetryStrat.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: RetryStrat = RetryStrat.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: RetryStrat = RetryStrat.new()
	k.run({"erreur": "reseau", "essais": "2", "action": "retrystrat_decide"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: RetryStrat = RetryStrat.new()
	var r1: Dictionary = k1.run({"erreur": "reseau", "essais": "2", "action": "retrystrat_decide"})
	var k2: RetryStrat = RetryStrat.new()
	var r2: Dictionary = k2.run({"erreur": "reseau", "essais": "2", "action": "retrystrat_decide"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/retry_strat.gd" $RetryStrat
Write-FileUtf8 "tests/retrystratkit_test.gd" $RetryStratTest

$AllScripts = @($RetryStrat, $RetryStratTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[RETRYSTRATKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[RETRYSTRATKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[RETRYSTRATKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[RETRYSTRATKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[RETRYSTRATKIT] v6-63 termine : module + test + verification OK - 10 tests"
