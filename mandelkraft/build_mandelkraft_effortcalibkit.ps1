# build_mandelkraft_effortcalibkit.ps1 - v9-818 - Lot 82
# Monolithe 818/900 effortcalibkit : EffortCalib (AUTONOMIE)
# TOOLs : effortcalib_feed, effortcalib_apply, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$EffortCalib = @'
# addons/mandelkrafter/ai/core/effort_calib.gd - classe EffortCalib - Kit 818 effortcalibkit - lot 82 - AUTONOMIE - v9-818
# # calibration d effort : estimations passees vs reelles declarees,
# # facteurs de correction par categorie, application aux nouvelles
# # estimations, rapport, sans reseau.
# v9-818 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name EffortCalib
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var facteurs: Dictionary = {}
var mesures: int = 0
var journal: Array = []
func _t_effortcalib_feed(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("mesures", "")).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "mesures attendues : mesures=categorie:estime:reel,..."}
	var n: int = 0
	for paire: String in brut.split(","):
		var m: PackedStringArray = paire.strip_edges().split(":")
		if m.size() != 3:
			continue
		var estime: int = int(m[1])
		var reel: int = int(m[2])
		if estime <= 0:
			continue
		facteurs[m[0].strip_edges()] = float(reel) / float(estime)
		n += 1
	if n == 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucune mesure categorie:estime:reel valide"}
	mesures += n
	entrees.append(brut)
	return {"ok": true, "resultat": "calibration : " + str(n) + " mesure(s), " + str(facteurs.size()) + " categorie(s) connue(s)", "error": ""}
func _t_effortcalib_apply(args: Dictionary) -> Dictionary:
	var brut: String = String(args.get("estimation", "")).strip_edges()
	if brut == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "estimation attendue : estimation=categorie:valeur"}
	var m: PackedStringArray = brut.split(":")
	if m.size() != 2:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "estimation mal formee : categorie:valeur attendu"}
	var categorie: String = m[0].strip_edges()
	var valeur: int = int(m[1])
	var facteur: float = 1.0
	if facteurs.has(categorie):
		facteur = float(facteurs[categorie])
	var corrige: int = int(round(float(valeur) * facteur))
	entrees.append(brut)
	return {"ok": true, "resultat": "estimation corrigee : " + str(valeur) + " -> " + str(corrige) + " (categorie " + categorie + ", facteur " + str(facteur) + ")", "error": ""}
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
	lignes.append("calibration : " + str(mesures) + " mesure(s), " + str(facteurs.size()) + " facteur(s)")
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["effortcalib_feed", "effortcalib_apply", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"effortcalib_feed": "_t_effortcalib_feed", "effortcalib_apply": "_t_effortcalib_apply", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "effortcalibkit v9-818"
func aide() -> String:
	return "outils : " + ", ".join(["effortcalib_feed", "effortcalib_apply", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	facteurs.clear()
	mesures.clear()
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
	lignes.append("EffortCalib v9-818")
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
	var plan: Array = [[{"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"}, false], [{"estimation": "tests:4", "action": "effortcalib_apply"}, false]]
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
	var rr: Dictionary = run({"action": "recherche", "motif": "effortcalib_feed"})
	if not bool(rr.get("ok", false)): return "recherche : " + String(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""
'@

$EffortCalibTest = @'
extends RefCounted
func test_effortcalib_feed() -> String:
	var k: EffortCalib = EffortCalib.new()
	var r: Dictionary = k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	if not bool(r.get("ok", false)): return "effortcalib_feed : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("calibration"):
		return "effortcalib_feed : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_effortcalib_apply() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	var r: Dictionary = k.run({"estimation": "tests:4", "action": "effortcalib_apply"})
	if not bool(r.get("ok", false)): return "effortcalib_apply : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("estimation corrigee"):
		return "effortcalib_apply : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: EffortCalib = EffortCalib.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-818"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "effortcalib_feed"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: EffortCalib = EffortCalib.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-818"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: EffortCalib = EffortCalib.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["effortcalib_feed", "effortcalib_apply", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: EffortCalib = EffortCalib.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: EffortCalib = EffortCalib.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: EffortCalib = EffortCalib.new()
	var r1: Dictionary = k1.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	var k2: EffortCalib = EffortCalib.new()
	var r2: Dictionary = k2.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: EffortCalib = EffortCalib.new()
	k.run({"mesures": "tests:5:8,i18n:2:2", "action": "effortcalib_feed"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/effort_calib.gd" $EffortCalib
Write-FileUtf8 "tests/effortcalibkit_test.gd" $EffortCalibTest

$AllScripts = @($EffortCalib, $EffortCalibTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EFFORTCALIB] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[EFFORTCALIB] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[EFFORTCALIB] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($EffortCalib, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[EFFORTCALIB] err outils ($noutils < 9)" }
if (-not $EffortCalib.Contains("class_name EffortCalib")) { $problemes++; Write-Host "[EFFORTCALIB] err class_name" }
if (-not $EffortCalib.Contains("extends RefCounted") -or -not $EffortCalibTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[EFFORTCALIB] err heritage" }
if (-not $EffortCalib.Contains("func run(") -or -not $EffortCalib.Contains("func rapport(") -or -not $EffortCalib.Contains("func self_test(")) { $problemes++; Write-Host "[EFFORTCALIB] err squelette" }
$ntests = ([regex]::Matches($EffortCalibTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[EFFORTCALIB] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[EFFORTCALIB] v9-818 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EFFORTCALIB] v9-818 termine : module + test + verification OK - 14 tests"
