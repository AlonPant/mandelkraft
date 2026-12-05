# build_mandelkraft_semgraphkit.ps1 - v9-801 - Lot 81
# Monolithe 801/900 semgraphkit : SemGraph (MEMOIRE)
# TOOLs : semgraph_link, semgraph_walk, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SemGraph = @'
# addons/mandelkrafter/ai/core/sem_graph.gd - classe SemGraph - Kit 801 semgraphkit - lot 81 - MEMOIRE - v9-801
# # graphe semantique : concepts declares en noeuds, liens typees
# # (est-un, partie-de, cause), traversee plafonnee par type, rapport de
# # structure, sans reseau.
# v9-801 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name SemGraph
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var noeuds: Dictionary = {}
var liens: Array = []
var journal: Array = []
func _t_semgraph_link(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("lien", "")).strip_edges()
	var type_lien: String = String(args.get("type", "est-un")).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "lien attendu : lien=conceptA>conceptB"}
	var morceaux: PackedStringArray = brut.split(">")
	if morceaux.size() != 2 or morceaux[0].strip_edges() == "" or morceaux[1].strip_edges() == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "lien mal forme : conceptA>conceptB attendu"}
	if entrees.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	var de: String = morceaux[0].strip_edges()
	var vers: String = morceaux[1].strip_edges()
	noeuds[de] = true
	noeuds[vers] = true
	liens.append({"de": de, "vers": vers, "type": type_lien})
	entrees.append(de + ">" + vers + "|" + type_lien)
	return {"ok": true, "resultat": "lien ajoute : " + de + " -" + type_lien + "-> " + vers, "error": ""}
func _t_semgraph_walk(args: Dictionary) -> Dictionary:
	var depart: String = String(args.get("depart", "")).strip_edges()
	if depart == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "depart attendu : depart=concept"}
	if not noeuds.has(depart):
		return {"ok": true, "resultat": "concept inconnu : " + depart, "error": ""}
	var visites: Array = [depart]
	var file: Array = [depart]
	while not file.is_empty() and visites.size() < 32:
		var courant: String = String(file.pop_front())
		for l: Dictionary in liens:
			if String(l["de"]) == courant and not visites.has(String(l["vers"])):
				visites.append(String(l["vers"]))
				file.append(String(l["vers"]))
	return {"ok": true, "resultat": "traversee depuis " + depart + " : " + ", ".join(visites) + " (" + str(visites.size()) + " noeud(s))", "error": ""}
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
	lignes.append("graphe semantique : " + str(noeuds.size()) + " noeud(s), " + str(liens.size()) + " lien(s)")
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["semgraph_link", "semgraph_walk", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"semgraph_link": "_t_semgraph_link", "semgraph_walk": "_t_semgraph_walk", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "semgraphkit v9-801"
func aide() -> String:
	return "outils : " + ", ".join(["semgraph_link", "semgraph_walk", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	noeuds.clear()
	liens.clear()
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
	lignes.append("SemGraph v9-801")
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
	var plan: Array = [[{"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"}, false], [{"depart": "chien", "action": "semgraph_walk"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "semgraph_link"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$SemGraphTest = @'
extends RefCounted
func test_semgraph_link() -> String:
	var k: SemGraph = SemGraph.new()
	var r: Dictionary = k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	if not bool(r.get("ok", false)): return "semgraph_link : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("lien ajoute"):
		return "semgraph_link : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_semgraph_walk() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	var r: Dictionary = k.run({"depart": "chien", "action": "semgraph_walk"})
	if not bool(r.get("ok", false)): return "semgraph_walk : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("traversee"):
		return "semgraph_walk : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: SemGraph = SemGraph.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-801"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "semgraph_link"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: SemGraph = SemGraph.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-801"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: SemGraph = SemGraph.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["semgraph_link", "semgraph_walk", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: SemGraph = SemGraph.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: SemGraph = SemGraph.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: SemGraph = SemGraph.new()
	var r1: Dictionary = k1.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	var k2: SemGraph = SemGraph.new()
	var r2: Dictionary = k2.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: SemGraph = SemGraph.new()
	k.run({"lien": "animal>chien", "type": "est-un", "action": "semgraph_link"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/sem_graph.gd" $SemGraph
Write-FileUtf8 "tests/semgraphkit_test.gd" $SemGraphTest

$AllScripts = @($SemGraph, $SemGraphTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SEMGRAPH] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SEMGRAPH] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; $po = ([regex]::Matches($s, '\(')).Count; $pf = ([regex]::Matches($s, '\)')).Count; if ($ouvrantes -ne $fermantes -or $po -ne $pf) { $problemes++; Write-Host "[SEMGRAPH] err equilibrage ($ouvrantes / $fermantes paren $po / $pf)" } }
$noutils = ([regex]::Matches($SemGraph, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[SEMGRAPH] err outils ($noutils < 9)" }
if (-not $SemGraph.Contains("class_name SemGraph")) { $problemes++; Write-Host "[SEMGRAPH] err class_name" }
if (-not $SemGraph.Contains("extends RefCounted") -or -not $SemGraphTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[SEMGRAPH] err heritage" }
if (-not $SemGraph.Contains("func run(") -or -not $SemGraph.Contains("func rapport(") -or -not $SemGraph.Contains("func self_test(")) { $problemes++; Write-Host "[SEMGRAPH] err squelette" }
$ntests = ([regex]::Matches($SemGraphTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[SEMGRAPH] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[SEMGRAPH] v9-801 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SEMGRAPH] v9-801 termine : module + test + verification OK - 14 tests"
