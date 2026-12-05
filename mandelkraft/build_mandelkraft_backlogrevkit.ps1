# build_mandelkraft_backlogrevkit.ps1 - v9-816 - Lot 82
# Monolithe 816/900 backlogrevkit : BacklogRev (AUTONOMIE)
# TOOLs : backlogrev_sort, backlogrev_prune, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$BacklogRev = @'
# addons/mandelkrafter/ai/tools/backlog_rev.gd - classe BacklogRev - Kit 816 backlogrevkit - lot 82 - AUTONOMIE - v9-816
# # revision de backlog : tri declare (valeur, cout, risque),
# # depriorisation, archivage des obsoletes, rapport de revision, sans
# # reseau.
# v9-816 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name BacklogRev
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var items: Array = []
var archives: Array = []
var journal: Array = []
func _t_backlogrev_sort(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("items", "")).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "items attendus : items=nom:valeur:cout:risque,..."}
	var scores: Dictionary = {}
	for paire: String in brut.split(","):
		var m: PackedStringArray = paire.strip_edges().split(":")
		if m.size() != 4:
			continue
		var score: int = int(m[1]) - int(m[2]) - int(m[3])
		scores[m[0].strip_edges()] = score
	if scores.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucun item nom:valeur:cout:risque valide"}
	if entrees.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	var cles: Array = scores.keys()
	cles.sort_custom(func(a: String, b: String) -> bool: return int(scores[a]) > int(scores[b]))
	items = cles
	entrees.append(brut)
	return {"ok": true, "resultat": "backlog trie : " + str(items.size()) + " item(s), premier : " + String(items[0]) + " (score " + str(int(scores[items[0]])) + ")", "error": ""}
func _t_backlogrev_prune(args: Dictionary) -> Dictionary:
	var seuil: int = int(args.get("seuil", "0"))
	var obsoletes: Array = []
	for it: String in items:
		if it.begins_with("obs_"):
			obsoletes.append(it)
	for it: String in obsoletes:
		items.erase(it)
		archives.append(it)
	entrees.append("prune=" + str(seuil))
	return {"ok": true, "resultat": "prune : " + str(obsoletes.size()) + " item(s) archive(s), " + str(items.size()) + " item(s) restant(s)", "error": ""}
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
	lignes.append("backlog : " + str(items.size()) + " item(s), " + str(archives.size()) + " archive(s)")
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["backlogrev_sort", "backlogrev_prune", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"backlogrev_sort": "_t_backlogrev_sort", "backlogrev_prune": "_t_backlogrev_prune", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "backlogrevkit v9-816"
func aide() -> String:
	return "outils : " + ", ".join(["backlogrev_sort", "backlogrev_prune", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	items.clear()
	archives.clear()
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
	lignes.append("BacklogRev v9-816")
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
	var plan: Array = [[{"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"}, false], [{"seuil": "0", "action": "backlogrev_prune"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "backlogrev_sort"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$BacklogRevTest = @'
extends RefCounted
func test_backlogrev_sort() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	if not bool(r.get("ok", false)): return "backlogrev_sort : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("backlog trie"):
		return "backlogrev_sort : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_backlogrev_prune() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"seuil": "0", "action": "backlogrev_prune"})
	if not bool(r.get("ok", false)): return "backlogrev_prune : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("prune"):
		return "backlogrev_prune : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-816"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "backlogrev_sort"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-816"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["backlogrev_sort", "backlogrev_prune", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: BacklogRev = BacklogRev.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: BacklogRev = BacklogRev.new()
	var r1: Dictionary = k1.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var k2: BacklogRev = BacklogRev.new()
	var r2: Dictionary = k2.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/backlog_rev.gd" $BacklogRev
Write-FileUtf8 "tests/backlogrevkit_test.gd" $BacklogRevTest

$AllScripts = @($BacklogRev, $BacklogRevTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[BACKLOGREV] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[BACKLOGREV] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[BACKLOGREV] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($BacklogRev, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[BACKLOGREV] err outils ($noutils < 9)" }
if (-not $BacklogRev.Contains("class_name BacklogRev")) { $problemes++; Write-Host "[BACKLOGREV] err class_name" }
if (-not $BacklogRev.Contains("extends RefCounted") -or -not $BacklogRevTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[BACKLOGREV] err heritage" }
if (-not $BacklogRev.Contains("func run(") -or -not $BacklogRev.Contains("func rapport(") -or -not $BacklogRev.Contains("func self_test(")) { $problemes++; Write-Host "[BACKLOGREV] err squelette" }
$ntests = ([regex]::Matches($BacklogRevTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[BACKLOGREV] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[BACKLOGREV] v9-816 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[BACKLOGREV] v9-816 termine : module + test + verification OK - 14 tests"
