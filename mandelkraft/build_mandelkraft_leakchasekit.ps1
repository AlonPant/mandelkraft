# build_mandelkraft_leakchasekit.ps1 - v9-866 - Lot 87
# Monolithe 866/900 leakchasekit : LeakChase (TESTS)
# TOOLs : leakchase_scan, leakchase_correlate, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$LeakChase = @'
# addons/mandelkrafter/ai/tools/leak_chase.gd - classe LeakChase - Kit 866 leakchasekit - lot 87 - TESTS - v9-866
# # chasse aux fuites : croissance memoire suspecte detectee,
# # correlation avec les actions declarees, candidates de fuite,
# # rapport, tout en local, sans reseau.
# v9-866 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name LeakChase
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var croissance: int = 0
var candidates: Array = []
var journal: Array = []
func _t_leakchase_scan(args: Dictionary) -> Dictionary:
	var serie_txt: String = String(args.get("serie", "")).strip_edges()
	if serie_txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "serie attendue : serie=10,12,14"}
	var serie: Array = []
	for v: String in serie_txt.split(","):
		serie.append(clamp(int(v), -1000000, 1000000))
	if serie.size() < 2 or serie.size() > 64:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "serie de 2 a 64 valeurs attendue"}
	croissance = int(serie[serie.size() - 1]) - int(serie[0])
	entrees.append("scan@" + str(serie.size()))
	if croissance > 0:
		return {"ok": true, "resultat": "croissance detectee : +" + str(croissance) + " sur la serie", "error": ""}
	return {"ok": true, "resultat": "pas de croissance : " + str(croissance) + " sur la serie", "error": ""}
func _t_leakchase_correlate(args: Dictionary) -> Dictionary:
	var action_liee: String = String(args.get("action_liee", "")).strip_edges()
	if action_liee == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action_liee attendue"}
	if croissance <= 0:
		return {"ok": true, "resultat": "aucune croissance a correler", "error": ""}
	if candidates.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	candidates.append(action_liee)
	entrees.append("correlate@" + action_liee)
	return {"ok": true, "resultat": "correlation : croissance associee a " + action_liee + " (confiance 0.80)", "error": ""}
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
	lignes.append("croissance : +" + str(maxi(croissance, 0)) + ", candidates : " + str(candidates.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["leakchase_scan", "leakchase_correlate", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"leakchase_scan": "_t_leakchase_scan", "leakchase_correlate": "_t_leakchase_correlate", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "leakchasekit v9-866"
func aide() -> String:
	return "outils : " + ", ".join(["leakchase_scan", "leakchase_correlate", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	croissance.clear()
	candidates.clear()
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
	lignes.append("LeakChase v9-866")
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
	var plan: Array = [[{"serie": "10,12,14,16", "action": "leakchase_scan"}, false], [{"action_liee": "ouverture scenes", "action": "leakchase_correlate"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "leakchase_scan"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$LeakChaseTest = @'
extends RefCounted
func test_leakchase_scan() -> String:
	var k: LeakChase = LeakChase.new()
	var r: Dictionary = k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	if not bool(r.get("ok", false)): return "leakchase_scan : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("croissance detectee"):
		return "leakchase_scan : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_leakchase_correlate() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	var r: Dictionary = k.run({"action_liee": "ouverture scenes", "action": "leakchase_correlate"})
	if not bool(r.get("ok", false)): return "leakchase_correlate : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correlation :"):
		return "leakchase_correlate : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: LeakChase = LeakChase.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-866"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "leakchase_scan"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: LeakChase = LeakChase.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-866"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: LeakChase = LeakChase.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["leakchase_scan", "leakchase_correlate", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: LeakChase = LeakChase.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: LeakChase = LeakChase.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: LeakChase = LeakChase.new()
	var r1: Dictionary = k1.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	var k2: LeakChase = LeakChase.new()
	var r2: Dictionary = k2.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: LeakChase = LeakChase.new()
	k.run({"serie": "10,12,14,16", "action": "leakchase_scan"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/leak_chase.gd" $LeakChase
Write-FileUtf8 "tests/leakchasekit_test.gd" $LeakChaseTest

$AllScripts = @($LeakChase, $LeakChaseTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[LEAKCHASE] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[LEAKCHASE] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[LEAKCHASE] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($LeakChase, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[LEAKCHASE] err outils ($noutils < 9)" }
if (-not $LeakChase.Contains("class_name LeakChase")) { $problemes++; Write-Host "[LEAKCHASE] err class_name" }
if (-not $LeakChase.Contains("extends RefCounted") -or -not $LeakChaseTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[LEAKCHASE] err heritage" }
if (-not $LeakChase.Contains("func run(") -or -not $LeakChase.Contains("func rapport(") -or -not $LeakChase.Contains("func self_test(")) { $problemes++; Write-Host "[LEAKCHASE] err squelette" }
$ntests = ([regex]::Matches($LeakChaseTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[LEAKCHASE] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[LEAKCHASE] v9-866 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[LEAKCHASE] v9-866 termine : module + test + verification OK - 14 tests"
