extends RefCounted
extends RefCounted
func test_evlog_add() -> String:
	var k: EvLog = EvLog.new()
	var r: Dictionary = k.run({"evenement": "acces refuse", "action": "evlog_add"})
	if not bool(r.get("ok", false)): return "evlog_add : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement journalise"):
		return "evlog_add : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_evlog_read() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	var r: Dictionary = k.run({"filtre": "acces", "action": "evlog_read"})
	if not bool(r.get("ok", false)): return "evlog_read : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("lecture :"):
		return "evlog_read : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: EvLog = EvLog.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-831"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "evlog_add"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: EvLog = EvLog.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-831"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: EvLog = EvLog.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["evlog_add", "evlog_read", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: EvLog = EvLog.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: EvLog = EvLog.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: EvLog = EvLog.new()
	var r1: Dictionary = k1.run({"evenement": "acces refuse", "action": "evlog_add"})
	var k2: EvLog = EvLog.new()
	var r2: Dictionary = k2.run({"evenement": "acces refuse", "action": "evlog_add"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: EvLog = EvLog.new()
	k.run({"evenement": "acces refuse", "action": "evlog_add"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""


Write-FileUtf8 "addons/mandelkrafter/ai/core/ev_log.gd" $EvLog
Write-FileUtf8 "tests/evlogkit_test.gd" $EvLogTest

$AllScripts = @($EvLog, $EvLogTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[EVLOG] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[EVLOG] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[EVLOG] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($EvLog, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[EVLOG] err outils ($noutils < 9)" }
if (-not $EvLog.Contains("class_name EvLog")) { $problemes++; Write-Host "[EVLOG] err class_name" }
if (-not $EvLog.Contains("extends RefCounted") -or -not $EvLogTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[EVLOG] err heritage" }
if (-not $EvLog.Contains("func run(") -or -not $EvLog.Contains("func rapport(") -or -not $EvLog.Contains("func self_test(")) { $problemes++; Write-Host "[EVLOG] err squelette" }
$ntests = ([regex]::Matches($EvLogTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[EVLOG] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[EVLOG] v9-831 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[EVLOG] v9-831 termine : module + test + verification OK - 14 tests"

