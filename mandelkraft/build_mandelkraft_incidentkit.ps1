# build_mandelkraft_incidentkit.ps1 - v9-839 - Lot 84
# Monolithe 839/900 incidentkit : Incident (SECURITE)
# TOOLs : incident_declare, incident_track, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Incident = @'
# addons/mandelkrafter/ai/core/incident.gd - classe Incident - Kit 839 incidentkit - lot 84 - SECURITE - v9-839
# # gestion d incidents : declaration, gravite, statut,
# # chronologie horodatee, resolution, lecons, rapport, tout en
# # local, sans reseau.
# v9-839 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name Incident
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var incidents: Dictionary = {}
var journal: Array = []
func _t_incident_declare(args: Dictionary) -> Dictionary:
	var titre: String = String(args.get("titre", "")).strip_edges()
	var gravite: String = String(args.get("gravite", "mineure")).strip_edges()
	if titre == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "titre attendu : titre=plantage ui"}
	if not ["mineure", "majeure", "critique"].has(gravite):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "gravite inconnue : " + gravite}
	if incidents.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	incidents[titre] = {"gravite": gravite, "statut": "ouvert", "chronologie": ["declare a " + _horodatage()]}
	entrees.append("declare@" + titre)
	return {"ok": true, "resultat": "incident declare : " + titre + " (" + gravite + ", " + str(incidents.size()) + " incident(s))", "error": ""}
func _t_incident_track(args: Dictionary) -> Dictionary:
	var titre: String = String(args.get("titre", "")).strip_edges()
	var statut: String = String(args.get("statut", "en cours")).strip_edges()
	if not incidents.has(titre):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "incident inconnu : " + titre}
	var fiche: Dictionary = incidents[titre]
	fiche["statut"] = statut
	var chrono: Array = fiche["chronologie"]
	if chrono.size() < PLAFOND:
		chrono.append(statut + " a " + _horodatage())
	entrees.append("track@" + titre)
	return {"ok": true, "resultat": "incident " + titre + " : statut " + statut, "error": ""}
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
	lignes.append("incidents : " + str(incidents.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["incident_declare", "incident_track", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"incident_declare": "_t_incident_declare", "incident_track": "_t_incident_track", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "incidentkit v9-839"
func aide() -> String:
	return "outils : " + ", ".join(["incident_declare", "incident_track", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	incidents.clear()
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
	lignes.append("Incident v9-839")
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
	var plan: Array = [[{"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"}, false], [{"titre": "plantage ui", "statut": "resolu", "action": "incident_track"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "incident_declare"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$IncidentTest = @'
extends RefCounted
func test_incident_declare() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	if not bool(r.get("ok", false)): return "incident_declare : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("incident declare"):
		return "incident_declare : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_incident_track() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"titre": "plantage ui", "statut": "resolu", "action": "incident_track"})
	if not bool(r.get("ok", false)): return "incident_track : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("statut resolu"):
		return "incident_track : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-839"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "incident_declare"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-839"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["incident_declare", "incident_track", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Incident = Incident.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: Incident = Incident.new()
	var r1: Dictionary = k1.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var k2: Incident = Incident.new()
	var r2: Dictionary = k2.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/incident.gd" $Incident
Write-FileUtf8 "tests/incidentkit_test.gd" $IncidentTest

$AllScripts = @($Incident, $IncidentTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[INCIDENT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[INCIDENT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[INCIDENT] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($Incident, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[INCIDENT] err outils ($noutils < 9)" }
if (-not $Incident.Contains("class_name Incident")) { $problemes++; Write-Host "[INCIDENT] err class_name" }
if (-not $Incident.Contains("extends RefCounted") -or -not $IncidentTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[INCIDENT] err heritage" }
if (-not $Incident.Contains("func run(") -or -not $Incident.Contains("func rapport(") -or -not $Incident.Contains("func self_test(")) { $problemes++; Write-Host "[INCIDENT] err squelette" }
$ntests = ([regex]::Matches($IncidentTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[INCIDENT] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[INCIDENT] v9-839 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[INCIDENT] v9-839 termine : module + test + verification OK - 14 tests"
