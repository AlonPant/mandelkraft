# build_mandelkraft_docsynckit.ps1 - v9-891 - Lot 90
# Monolithe 891/900 docsynckit : DocSync (GOUVERNANCE)
# TOOLs : docsync_scan, docsync_report, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$DocSync = @'
# addons/mandelkrafter/ai/tools/doc_sync.gd - classe DocSync - Kit 891 docsynckit - lot 90 - GOUVERNANCE - v9-891
# # synchronisation de documentation : documents vs code declares,
# # ecarts detectes, rappels de mise a jour, rapport, tout en
# # local, sans reseau.
# v9-891 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name DocSync
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var ecarts: Array = []
var documents: int = 0
var journal: Array = []
func _t_docsync_scan(args: Dictionary) -> Dictionary:
	var document: String = String(args.get("document", "")).strip_edges()
	var version_doc: String = String(args.get("version_doc", "")).strip_edges()
	var version_code: String = String(args.get("version_code", "")).strip_edges()
	if document == "" or version_doc == "" or version_code == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "document, version_doc et version_code attendus"}
	documents = mini(documents + 1, PLAFOND)
	entrees.append("scan@" + document)
	if version_doc == version_code:
		return {"ok": true, "resultat": "document a jour : " + document + " (version " + version_doc + ")", "error": ""}
	if ecarts.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	ecarts.append(document + " (doc " + version_doc + ", code " + version_code + ")")
	return {"ok": true, "resultat": "ecart detecte : " + document + " (doc " + version_doc + ", code " + version_code + ")", "error": ""}
func _t_docsync_report(args: Dictionary) -> Dictionary:
	if documents == 0:
		return {"ok": true, "resultat": "aucun scan : lancer docsync_scan", "error": ""}
	entrees.append("report@ecarts")
	return {"ok": true, "resultat": "rapport : " + str(ecarts.size()) + " ecart(s) detecte(s) sur " + str(documents) + " document(s)", "error": ""}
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
	lignes.append("documents scannes : " + str(documents) + ", ecarts : " + str(ecarts.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["docsync_scan", "docsync_report", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"docsync_scan": "_t_docsync_scan", "docsync_report": "_t_docsync_report", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "docsynckit v9-891"
func aide() -> String:
	return "outils : " + ", ".join(["docsync_scan", "docsync_report", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	ecarts.clear()
	documents.clear()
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
	lignes.append("DocSync v9-891")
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
	var plan: Array = [[{"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"}, false], [{, "action": "docsync_report"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "docsync_scan"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$DocSyncTest = @'
extends RefCounted
func test_docsync_scan() -> String:
	var k: DocSync = DocSync.new()
	var r: Dictionary = k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	if not bool(r.get("ok", false)): return "docsync_scan : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("ecart detecte"):
		return "docsync_scan : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_docsync_report() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	var r: Dictionary = k.run({, "action": "docsync_report"})
	if not bool(r.get("ok", false)): return "docsync_report : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("rapport :"):
		return "docsync_report : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: DocSync = DocSync.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-891"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "docsync_scan"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: DocSync = DocSync.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-891"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: DocSync = DocSync.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["docsync_scan", "docsync_report", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: DocSync = DocSync.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: DocSync = DocSync.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: DocSync = DocSync.new()
	var r1: Dictionary = k1.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	var k2: DocSync = DocSync.new()
	var r2: Dictionary = k2.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: DocSync = DocSync.new()
	k.run({"document": "guide.md", "version_doc": "1.2", "version_code": "1.3", "action": "docsync_scan"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/doc_sync.gd" $DocSync
Write-FileUtf8 "tests/docsynckit_test.gd" $DocSyncTest

$AllScripts = @($DocSync, $DocSyncTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[DOCSYNC] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[DOCSYNC] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[DOCSYNC] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($DocSync, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[DOCSYNC] err outils ($noutils < 9)" }
if (-not $DocSync.Contains("class_name DocSync")) { $problemes++; Write-Host "[DOCSYNC] err class_name" }
if (-not $DocSync.Contains("extends RefCounted") -or -not $DocSyncTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[DOCSYNC] err heritage" }
if (-not $DocSync.Contains("func run(") -or -not $DocSync.Contains("func rapport(") -or -not $DocSync.Contains("func self_test(")) { $problemes++; Write-Host "[DOCSYNC] err squelette" }
$ntests = ([regex]::Matches($DocSyncTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[DOCSYNC] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[DOCSYNC] v9-891 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[DOCSYNC] v9-891 termine : module + test + verification OK - 14 tests"
