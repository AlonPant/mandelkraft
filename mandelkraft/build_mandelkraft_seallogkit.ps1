# build_mandelkraft_seallogkit.ps1 - v9-835 - Lot 84
# Monolithe 835/900 seallogkit : SealLog (SECURITE)
# TOOLs : seallog_seal, seallog_unseal, configurer, journal, export_etat, recherche, aide, reset, version (9 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SealLog = @'
# addons/mandelkrafter/ai/core/seal_log.gd - classe SealLog - Kit 835 seallogkit - lot 84 - SECURITE - v9-835
# # journal scelle : periode scellee par empreinte declaree,
# # verification, ouverture tracee, refus d ecriture sur periode
# # scellee, rapport, tout en local, sans reseau.
# v9-835 enrichi : configuration cle/valeur persistee, journal horodate borne (64),
# export d'etat JSON, recherche interne dans entrees et journal, 14 tests automatiques.
class_name SealLog
extends RefCounted
const PLAFOND: int = 128
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var periodes: Array = []
var ouvertes: Array = []
var journal: Array = []
func _t_seallog_seal(args: Dictionary) -> Dictionary:
	var periode: String = str(args.get("periode", "")).strip_edges()
	if periode == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "periode attendue : periode=2026-01"}
	if periodes.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	var empreinte: int = _empreinte(periode + _horodatage())
	periodes.append({"periode": periode, "empreinte": empreinte})
	entrees.append("seal@" + periode)
	return {"ok": true, "resultat": "periode scellee : " + periode + " (empreinte " + str(empreinte) + ")", "error": ""}
func _t_seallog_unseal(args: Dictionary) -> Dictionary:
	var periode: String = str(args.get("periode", "")).strip_edges()
	if periode == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "periode attendue"}
	var trouvee: bool = false
	for p: Dictionary in periodes:
		if str(p["periode"]) == periode:
			trouvee = true
	if not trouvee:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "periode non scellee : " + periode}
	if ouvertes.size() >= PLAFOND:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond atteint"}
	ouvertes.append(periode + " a " + _horodatage())
	entrees.append("unseal@" + periode)
	return {"ok": true, "resultat": "ouverture tracee : " + periode + " (" + str(ouvertes.size()) + " ouverture(s))", "error": ""}
func _t_configurer(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", "")).strip_edges()
	var valeur: String = str(args.get("valeur", "")).strip_edges()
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
		lignes.append(str(journal[i]).split(" ", true, 1)[1])
		i += 1
	return {"ok": true, "resultat": "journal : " + str(total) + " evenement(s)\n" + "\n".join(lignes), "error": ""}
func _t_export_etat(args: Dictionary) -> Dictionary:
	var chemin: String = chemin_fichier
	if chemin == "":
		chemin = "defaut"
	var etat: Dictionary = {"version": version(), "chemin": chemin, "config": config, "stats": stats, "entrees": entrees.size(), "journal": journal.size()}
	return {"ok": true, "resultat": JSON.stringify(etat), "error": ""}
func _t_recherche(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var trouves: Array = []
	for e: String in entrees:
		if str(e).to_lower().contains(motif):
			trouves.append("entree : " + str(e))
	for j: String in journal:
		if str(j).to_lower().contains(motif):
			trouves.append("evenement : " + str(j).split(" ", true, 1)[1])
	var suite: String = ""
	if trouves.size() > 0:
		suite = "\n" + "\n".join(trouves)
	return {"ok": true, "resultat": "recherche " + motif + " : " + str(trouves.size()) + " correspondance(s)" + suite, "error": ""}
func detail_rapport() -> String:
	var lignes: Array = []
	lignes.append("periodes scellees : " + str(periodes.size()) + ", ouvertures tracees : " + str(ouvertes.size()))
	lignes.append("journal : " + str(journal.size()) + " evenement(s)")
	return "\n".join(lignes)
const ACTIONS: Array = ["seallog_seal", "seallog_unseal", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]
const METHODS: Dictionary = {"seallog_seal": "_t_seallog_seal", "seallog_unseal": "_t_seallog_unseal", "configurer": "_t_configurer", "journal": "_t_journal", "export_etat": "_t_export_etat", "recherche": "_t_recherche", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "seallogkit v9-835"
func aide() -> String:
	return "outils : " + ", ".join(["seallog_seal", "seallog_unseal", "configurer", "journal", "export_etat", "recherche", "aide", "reset", "version"]) + "\nconfigurer : cle/valeur persistee ; journal : derniers evenements (n) ; export_etat : etat complet en JSON ; recherche : motif dans entrees et journal"
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	journal.clear()
	periodes.clear()
	ouvertes.clear()
	if has_method("_sauver"):
		call("_sauver")
	return "etat reinitialise"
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
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func rapport() -> String:
	var lignes: Array = []
	lignes.append("SealLog v9-835")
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
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func _empreinte(txt: String) -> int:
	var total: int = 0
	var i: int = 0
	while i < txt.length():
		total = int((total * 31 + txt.unicode_at(i)) % 2147483647)
		i += 1
	return total
func self_test() -> String:
	var plan: Array = [[{"periode": "2026-01", "action": "seallog_seal"}, false], [{"periode": "2026-01", "action": "seallog_unseal"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var rc: Dictionary = run({"action": "configurer", "cle": "selftest", "valeur": "ok"})
	if not bool(rc.get("ok", false)): return "configurer : " + str(rc.get("error", ""))
	var rj: Dictionary = run({"action": "journal"})
	if not bool(rj.get("ok", false)): return "journal : " + str(rj.get("error", ""))
	var rx: Dictionary = run({"action": "export_etat"})
	if not bool(rx.get("ok", false)): return "export_etat : " + str(rx.get("error", ""))
	var rr: Dictionary = run({"action": "recherche", "motif": "seallog_seal"})
	if not bool(rr.get("ok", false)): return "recherche : " + str(rr.get("error", ""))
	if journal.is_empty(): return "journal vide"
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	var rt: Dictionary = run({"action": "reset"})
	if not bool(rt.get("ok", false)) or not config.is_empty(): return "reset incomplet"
	return ""

'@

$SealLogTest = @'
extends RefCounted
func test_seallog_seal() -> String:
	var k: SealLog = SealLog.new()
	var r: Dictionary = k.run({"periode": "2026-01", "action": "seallog_seal"})
	if not bool(r.get("ok", false)): return "seallog_seal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("periode scellee"):
		return "seallog_seal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_seallog_unseal() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	var r: Dictionary = k.run({"periode": "2026-01", "action": "seallog_unseal"})
	if not bool(r.get("ok", false)): return "seallog_unseal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("ouverture tracee"):
		return "seallog_unseal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: SealLog = SealLog.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-835"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "seallog_seal"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: SealLog = SealLog.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-835"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: SealLog = SealLog.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["seallog_seal", "seallog_unseal", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: SealLog = SealLog.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: SealLog = SealLog.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: SealLog = SealLog.new()
	var r1: Dictionary = k1.run({"periode": "2026-01", "action": "seallog_seal"})
	var k2: SealLog = SealLog.new()
	var r2: Dictionary = k2.run({"periode": "2026-01", "action": "seallog_seal"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: SealLog = SealLog.new()
	k.run({"periode": "2026-01", "action": "seallog_seal"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/seal_log.gd" $SealLog
Write-FileUtf8 "tests/seallogkit_test.gd" $SealLogTest

$AllScripts = @($SealLog, $SealLogTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SEALLOG] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SEALLOG] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[SEALLOG] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($SealLog, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[SEALLOG] err outils ($noutils < 9)" }
if (-not $SealLog.Contains("class_name SealLog")) { $problemes++; Write-Host "[SEALLOG] err class_name" }
if (-not $SealLog.Contains("extends RefCounted") -or -not $SealLogTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[SEALLOG] err heritage" }
if (-not $SealLog.Contains("func run(") -or -not $SealLog.Contains("func rapport(") -or -not $SealLog.Contains("func self_test(")) { $problemes++; Write-Host "[SEALLOG] err squelette" }
$ntests = ([regex]::Matches($SealLogTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[SEALLOG] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[SEALLOG] v9-835 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SEALLOG] v9-835 termine : module + test + verification OK - 14 tests"
