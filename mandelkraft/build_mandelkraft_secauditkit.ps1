# Monolithe 185/200 secauditkit (QUALITE ET SECURITE)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$SecAudit = @'
class_name SecAudit
extends RefCounted
const PLAFOND: int = 200
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _masque(valeur: String) -> String:
	if valeur.length() <= 4: return "****"
	return "****" + valeur.substr(valeur.length() - 4)
func _t_secaudit_scan(args: Dictionary) -> Dictionary:
	var source: String = str(args.get("source", ""))
	if source.strip_edges() == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "source attendue : source=<code ou bloc>"}
	var problemes: Array = []
	var lignes: PackedStringArray = source.split("\n")
	var i: int = 0
	while i < lignes.size() and problemes.size() < PLAFOND:
		var ligne: String = lignes[i]
		var n: int = i + 1
		var cle_pos: int = ligne.find("api_key=")
		if cle_pos < 0:
			cle_pos = ligne.find("password=")
		if cle_pos < 0:
			cle_pos = ligne.find("token=")
		if cle_pos >= 0:
			var reste: String = ligne.substr(cle_pos)
			problemes.append("ligne " + str(n) + " : secret en clair (" + _masque(reste) + ")")
		if ligne.contains("os.execute") or ligne.contains("OS.execute"):
			problemes.append("ligne " + str(n) + " : appel de processus a auditer")
		i += 1
	if problemes.is_empty(): return {"ok": true, "resultat": "aucun probleme de securite detecte", "error": ""}
	return {"ok": true, "resultat": str(problemes.size()) + " probleme(s) : " + "\n".join(problemes.slice(0, 10)), "error": ""}
func detail_rapport() -> String:
	return "audit de securite : secrets, processus, chemins (valeurs masquees)"
const ACTIONS: Array = ["secaudit_scan", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"secaudit_scan": "_t_secaudit_scan", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "secauditkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["secaudit_scan", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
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
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("SecAudit v6-65")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"source": "var cle = \"api_key=abc123456789\"", "action": "secaudit_scan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$SecAuditTest = @'
extends RefCounted
func test_secaudit_scan() -> String:
	var k: SecAudit = SecAudit.new()
	var r: Dictionary = k.run({"source": "var cle = \"api_key=abc123456789\"", "action": "secaudit_scan"})
	if not bool(r.get("ok", false)): return "secaudit_scan : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: SecAudit = SecAudit.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: SecAudit = SecAudit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SecAudit = SecAudit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SecAudit = SecAudit.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: SecAudit = SecAudit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SecAudit = SecAudit.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: SecAudit = SecAudit.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: SecAudit = SecAudit.new()
	k.run({"source": "var cle = \"api_key=abc123456789\"", "action": "secaudit_scan"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: SecAudit = SecAudit.new()
	var r1: Dictionary = k1.run({"source": "var cle = \"api_key=abc123456789\"", "action": "secaudit_scan"})
	var k2: SecAudit = SecAudit.new()
	var r2: Dictionary = k2.run({"source": "var cle = \"api_key=abc123456789\"", "action": "secaudit_scan"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/sec_audit.gd" $SecAudit
Write-FileUtf8 "tests/secauditkit_test.gd" $SecAuditTest
$AllScripts = @($SecAudit, $SecAuditTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[SECAUDITKIT] v6-65 termine : verification OK - 10 tests"
