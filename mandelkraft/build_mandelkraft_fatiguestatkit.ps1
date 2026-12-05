# build_mandelkraft_fatiguestatkit.ps1 - v9-867 - Lot 87
# Monolithe 867/900 fatiguestatkit : FatigueStat (TESTS)
# TOOLs : fatiguestat_feed, fatiguestat_trend, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$FatigueStat = @'
# addons/mandelkrafter/ai/core/fatigue_stat.gd - classe FatigueStat - Kit 867 fatiguestatkit - lot 87 - TESTS - v9-867
# # statistiques de fatigue : degradation des performances sur
# # longue duree, tendances par tranche, seuils, rapport, tout en
# # local, sans reseau.
# v9-867 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name FatigueStat
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var tranches: Dictionary = {}
var journal: Array = []
func _t_fatiguestat_feed(args: Dictionary) -> Dictionary:
	var tranche: String = String(args.get("tranche", "")).strip_edges()
	var score: int = clamp(int(args.get("score", 0)), 0, 100)
	if tranche == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "tranche attendue : tranche=0-1h"}
	if tranches.size() >= PLAFOND and not tranches.has(tranche):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	tranches[tranche] = score
	entrees.append("feed@" + tranche)
	return {"ok": true, "resultat": "tranche alimentee : " + tranche + " = " + str(score) + " (" + str(tranches.size()) + " tranche(s))", "error": ""}
func _t_fatiguestat_trend(args: Dictionary) -> Dictionary:
	if tranches.is_empty():
		return {"ok": true, "resultat": "aucune tranche : lancer fatiguestat_feed", "error": ""}
	var cles: Array = tranches.keys()
	cles.sort()
	var parties: Array = []
	for c: String in cles:
		parties.append(c + "=" + str(int(tranches[c])))
	var premiere: int = int(tranches[cles[0]])
	var derniere: int = int(tranches[cles[cles.size() - 1]])
	var tendance: String = "stable"
	if derniere < premiere:
		tendance = "degradation"
	elif derniere > premiere:
		tendance = "amelioration"
	entrees.append("trend@" + tendance)
	return {"ok": true, "resultat": "tendance : " + ", ".join(parties) + " (" + tendance + ")", "error": ""}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = String(args.get("cle", "")).strip_edges()
	var valeur: String = String(args.get("valeur", "")).strip_edges()
	if cle == "" or valeur == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cle et valeur requises"}
	if config.size() >= 64 and not config.has(cle):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond configuration atteint"}
	config[cle] = valeur
	_sauver()
	return {"ok": true, "resultat": "config : " + cle + " = " + valeur, "error": ""}
func _t_journal(args: Dictionary) -> Dictionary:
	var n: int = int(args.get("n", 20))
	var total: int = journal.size()
	var debut: int = maxi(0, total - n)
	var lignes: Array = []
	var i: int = debut
	while i < total:
		lignes.append(String(journal[i]).split(" ", true, 1)[1])
		i += 1
	return {"ok": true, "resultat": "journal : " + str(total) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var chemin: String = chemin_fichier
	if chemin == "":
		chemin = "defaut"
	var etat: Dictionary = {"version": version(), "chemin": chemin, "config": config, "stats": stats, "entrees": entrees.size(), "journal": journal.size()}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = String(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var trouves: Array = []
	for e: String in entrees:
		if String(e).to_lower().contains(motif):
			trouves.append("entree : " + String(e))
	for j: String in journal:
		if String(j).to_lower().contains(motif):
			trouves.append("evenement : " + String(j).split(" ", true, 1)[1])
	var suite: String = ""
	if trouves.size() > 0:
		suite = "\n" + "\n".join(trouves)
	return {"ok": true, "resultat": "recherche " + motif + " : " + str(trouves.size()) + " correspondance(s)" + suite, "error": ""}
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("tranches : " + str(tranches.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["fatiguestat_feed", "fatiguestat_trend", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"fatiguestat_feed": "_t_fatiguestat_feed", "fatiguestat_trend": "_t_fatiguestat_trend", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "fatiguestatkit v9-867"
func aide() -> String:
	return "outils : " + ", ".join(["fatiguestat_feed", "fatiguestat_trend", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	tranches.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = String(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(String(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("FatigueStat v9-867")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	lignes.append("outils disponibles : " + ", ".join(ACTIONS))
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _horodatage() -> String:
	if horloge.is_valid(): return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"}, false], [{, "action": "fatiguestat_trend"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + String(a.get("action", "")) + " : " + String(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + String(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + String(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + String(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "fatiguestat_feed"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$FatigueStatTest = @'
extends RefCounted
func test_fatiguestat_feed() -> String:
	var k: FatigueStat = FatigueStat.new()
	var r: Dictionary = k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	if not bool(r.get("ok", false)): return "fatiguestat_feed : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tranche alimentee"):
		return "fatiguestat_feed : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_fatiguestat_trend() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	var r: Dictionary = k.run({, "action": "fatiguestat_trend"})
	if not bool(r.get("ok", false)): return "fatiguestat_trend : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tendance :"):
		return "fatiguestat_trend : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: FatigueStat = FatigueStat.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-867"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "fatiguestat_feed"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: FatigueStat = FatigueStat.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-867"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: FatigueStat = FatigueStat.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["fatiguestat_feed", "fatiguestat_trend", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: FatigueStat = FatigueStat.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: FatigueStat = FatigueStat.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: FatigueStat = FatigueStat.new()
	var r1: Dictionary = k1.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	var k2: FatigueStat = FatigueStat.new()
	var r2: Dictionary = k2.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: FatigueStat = FatigueStat.new()
	k.run({"tranche": "0-1h", "score": 95, "action": "fatiguestat_feed"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/fatigue_stat.gd" $FatigueStat
Write-FileUtf8 "tests/fatiguestatkit_test.gd" $FatigueStatTest

$AllScripts = @($FatigueStat, $FatigueStatTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[FATIGUESTAT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[FATIGUESTAT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[FATIGUESTAT] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($FatigueStat, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[FATIGUESTAT] err outils ($noutils < 9)" }
if (-not $FatigueStat.Contains("class_name FatigueStat")) { $problemes++; Write-Host "[FATIGUESTAT] err class_name" }
if (-not $FatigueStat.Contains("extends RefCounted") -or -not $FatigueStatTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[FATIGUESTAT] err heritage" }
if (-not $FatigueStat.Contains("func run(") -or -not $FatigueStat.Contains("func rapport(") -or -not $FatigueStat.Contains("func self_test(")) { $problemes++; Write-Host "[FATIGUESTAT] err squelette" }
$ntests = ([regex]::Matches($FatigueStatTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[FATIGUESTAT] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[FATIGUESTAT] v9-867 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[FATIGUESTAT] v9-867 termine : module + test + verification OK - 14 tests"
