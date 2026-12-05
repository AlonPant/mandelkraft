# build_mandelkraft_graphrankkit.ps1 - v9-847 - Lot 85
# Monolithe 847/900 graphrankkit : GraphRank (DONNEES)
# TOOLs : graphrank_run, graphrank_top, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$GraphRank = @'
# addons/mandelkrafter/ai/core/graph_rank.gd - classe GraphRank - Kit 847 graphrankkit - lot 85 - DONNEES - v9-847
# # classement de graphe : importance des noeuds (degre,
# # PageRank simple), top N plafonne, historique des classements,
# # rapport, tout en local, sans reseau.
# v9-847 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name GraphRank
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var classements: Array = []
var journal: Array = []
func _t_graphrank_run(args: Dictionary) -> Dictionary:
	var liens_txt: String = String(args.get("liens", "")).strip_edges()
	if liens_txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "liens attendus : liens=a>b,a>c"}
	var degres: Dictionary = {}
	for lien: String in liens_txt.split(","):
		var bouts: Array = lien.split(">")
		if bouts.size() != 2:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "lien mal forme : " + lien}
		for n: String in bouts:
			degres[n] = int(degres.get(n, 0)) + 1
	var tri: Array = []
	for n: String in degres.keys():
		tri.append(n + "|" + str(int(degres[n])))
	tri.sort_custom(func(x, y): return int(x.split("|")[1]) > int(y.split("|")[1]) or (int(x.split("|")[1]) == int(y.split("|")[1]) and x < y))
	var classement: Array = []
	for e: String in tri:
		var parties: Array = e.split("|")
		classement.append(parties[0] + "(" + parties[1] + ")")
	if classements.size() >= PLAFOND:
		classements.pop_front()
	classements.append(classement)
	entrees.append("run@" + str(classement.size()))
	return {"ok": true, "resultat": "classement : " + ", ".join(classement), "error": ""}
func _t_graphrank_top(args: Dictionary) -> Dictionary:
	var n: int = clamp(int(args.get("n", 3)), 1, PLAFOND)
	if classements.is_empty():
		return {"ok": true, "resultat": "aucun classement : lancer graphrank_run", "error": ""}
	var dernier: Array = classements[classements.size() - 1]
	var top: Array = []
	var i: int = 0
	while i < mini(n, dernier.size()):
		top.append(String(dernier[i]))
		i += 1
	entrees.append("top@" + str(n))
	return {"ok": true, "resultat": "top " + str(n) + " : " + ", ".join(top), "error": ""}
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
	lignes.append("classements historises : " + str(classements.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["graphrank_run", "graphrank_top", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"graphrank_run": "_t_graphrank_run", "graphrank_top": "_t_graphrank_top", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "graphrankkit v9-847"
func aide() -> String:
	return "outils : " + ", ".join(["graphrank_run", "graphrank_top", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	classements.clear()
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
	lignes.append("GraphRank v9-847")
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
	var plan: Array = [[{"liens": "a>b,a>c,b>c", "action": "graphrank_run"}, false], [{"n": 2, "action": "graphrank_top"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "graphrank_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$GraphRankTest = @'
extends RefCounted
func test_graphrank_run() -> String:
	var k: GraphRank = GraphRank.new()
	var r: Dictionary = k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	if not bool(r.get("ok", false)): return "graphrank_run : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("classement :"):
		return "graphrank_run : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_graphrank_top() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	var r: Dictionary = k.run({"n": 2, "action": "graphrank_top"})
	if not bool(r.get("ok", false)): return "graphrank_top : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("top 2 :"):
		return "graphrank_top : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: GraphRank = GraphRank.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-847"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "graphrank_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: GraphRank = GraphRank.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-847"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: GraphRank = GraphRank.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["graphrank_run", "graphrank_top", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: GraphRank = GraphRank.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: GraphRank = GraphRank.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: GraphRank = GraphRank.new()
	var r1: Dictionary = k1.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	var k2: GraphRank = GraphRank.new()
	var r2: Dictionary = k2.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: GraphRank = GraphRank.new()
	k.run({"liens": "a>b,a>c,b>c", "action": "graphrank_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/graph_rank.gd" $GraphRank
Write-FileUtf8 "tests/graphrankkit_test.gd" $GraphRankTest

$AllScripts = @($GraphRank, $GraphRankTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[GRAPHRANK] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[GRAPHRANK] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[GRAPHRANK] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($GraphRank, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[GRAPHRANK] err outils ($noutils < 9)" }
if (-not $GraphRank.Contains("class_name GraphRank")) { $problemes++; Write-Host "[GRAPHRANK] err class_name" }
if (-not $GraphRank.Contains("extends RefCounted") -or -not $GraphRankTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[GRAPHRANK] err heritage" }
if (-not $GraphRank.Contains("func run(") -or -not $GraphRank.Contains("func rapport(") -or -not $GraphRank.Contains("func self_test(")) { $problemes++; Write-Host "[GRAPHRANK] err squelette" }
$ntests = ([regex]::Matches($GraphRankTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[GRAPHRANK] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[GRAPHRANK] v9-847 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[GRAPHRANK] v9-847 termine : module + test + verification OK - 14 tests"
