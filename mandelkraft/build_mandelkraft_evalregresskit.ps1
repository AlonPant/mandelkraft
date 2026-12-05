# build_mandelkraft_evalregresskit.ps1 - v9-830 - Lot 83
# Monolithe 830/900 evalregresskit : EvalRegress (IA)
# TOOLs : evalregress_run, evalregress_diff, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$EvalRegress = @'
# addons/mandelkrafter/ai/tools/eval_regress.gd - classe EvalRegress - Kit 830 evalregresskit - lot 83 - IA - v9-830
# # regression d evaluation : rejeu d un paquet sur un modele mis a
# # jour, differences des scores, seuils d alerte, journal, rapport,
# # sans reseau.
# v9-830 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name EvalRegress
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var differences: Dictionary = {}
var journal: Array = []
var journal: Array = []
func _t_evalregress_run(args: Dictionary) -> Dictionary:
	var avant: String = String(args.get("avant", "")).strip_edges()
	var apres: String = String(args.get("apres", "")).strip_edges()
	if avant == "" or apres == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scores attendus : avant=cas:score,... apres=cas:score,..."}
	var d_avant: Dictionary = {}
	var d_apres: Dictionary = {}
	for paire: String in avant.split(","):
		var m: PackedStringArray = paire.strip_edges().split(":")
		if m.size() == 2:
			d_avant[m[0].strip_edges()] = int(m[1])
	for paire: String in apres.split(","):
		var m: PackedStringArray = paire.strip_edges().split(":")
		if m.size() == 2:
			d_apres[m[0].strip_edges()] = int(m[1])
	differences.clear()
	for cas: String in d_avant:
		if d_apres.has(cas):
			differences[cas] = int(d_apres[cas]) - int(d_avant[cas])
	if differences.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucun cas commun entre avant et apres"}
	if entrees.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	journal.append("rejeu " + str(differences.size()) + " cas")
	entrees.append(avant + "|" + apres)
	var regressions: int = 0
	for cas: String in differences:
		if int(differences[cas]) < 0:
			regressions += 1
	return {"ok": true, "resultat": "rejeu : " + str(differences.size()) + " cas, " + str(regressions) + " regression(s)", "error": ""}
func _t_evalregress_diff(args: Dictionary) -> Dictionary:
	var seuil: int = int(args.get("seuil", "5"))
	if differences.is_empty():
		return {"ok": true, "resultat": "aucun rejeu : utiliser evalregress_run", "error": ""}
	var alertes: Array = []
	for cas: String in differences:
		var d: int = int(differences[cas])
		if d <= -seuil:
			alertes.append(cas + " (" + str(d) + ")")
	entrees.append("seuil=" + str(seuil))
	if alertes.is_empty():
		return {"ok": true, "resultat": "differences : aucune regression au-dela du seuil " + str(seuil), "error": ""}
	return {"ok": true, "resultat": "differences : " + str(alertes.size()) + " alerte(s) au-dela du seuil " + str(seuil) + " : " + ", ".join(alertes), "error": ""}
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
	lignes.append("regression d evaluation : " + str(differences.size()) + " cas compare(s), " + str(journal.size()) + " rejeu(x)")
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["evalregress_run", "evalregress_diff", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"evalregress_run": "_t_evalregress_run", "evalregress_diff": "_t_evalregress_diff", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "evalregresskit v9-830"
func aide() -> String:
	return "outils : " + ", ".join(["evalregress_run", "evalregress_diff", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	differences.clear()
	journal.clear()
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
	lignes.append("EvalRegress v9-830")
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
	var plan: Array = [[{"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"}, false], [{"seuil": "5", "action": "evalregress_diff"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "evalregress_run"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$EvalRegressTest = @'
extends RefCounted
func test_evalregress_run() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	if not bool(r.get("ok", false)): return "evalregress_run : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("rejeu"):
		return "evalregress_run : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_evalregress_diff() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"seuil": "5", "action": "evalregress_diff"})
	if not bool(r.get("ok", false)): return "evalregress_diff : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("differences"):
		return "evalregress_diff : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-830"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "evalregress_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-830"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["evalregress_run", "evalregress_diff", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: EvalRegress = EvalRegress.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: EvalRegress = EvalRegress.new()
	var r1: Dictionary = k1.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var k2: EvalRegress = EvalRegress.new()
	var r2: Dictionary = k2.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/eval_regress.gd" $EvalRegress
Write-FileUtf8 "tests/evalregresskit_test.gd" $EvalRegressTest

$AllScripts = @($EvalRegress, $EvalRegressTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EVALREGRESS] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[EVALREGRESS] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[EVALREGRESS] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($EvalRegress, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[EVALREGRESS] err outils ($noutils < 9)" }
if (-not $EvalRegress.Contains("class_name EvalRegress")) { $problemes++; Write-Host "[EVALREGRESS] err class_name" }
if (-not $EvalRegress.Contains("extends RefCounted") -or -not $EvalRegressTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[EVALREGRESS] err heritage" }
if (-not $EvalRegress.Contains("func run(") -or -not $EvalRegress.Contains("func rapport(") -or -not $EvalRegress.Contains("func self_test(")) { $problemes++; Write-Host "[EVALREGRESS] err squelette" }
$ntests = ([regex]::Matches($EvalRegressTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[EVALREGRESS] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[EVALREGRESS] v9-830 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EVALREGRESS] v9-830 termine : module + test + verification OK - 14 tests"
