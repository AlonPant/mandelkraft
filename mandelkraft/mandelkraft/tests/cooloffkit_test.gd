extends RefCounted
extends RefCounted
func test_cooloff_start() -> String:
	var k: CoolOff = CoolOff.new()
	var r: Dictionary = k.run({"minutes": 5, "action": "cooloff_start"})
	if not bool(r.get("ok", false)): return "cooloff_start : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("refroidissement :"):
		return "cooloff_start : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_cooloff_resume() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	var r: Dictionary = k.run({"temperature": 60, "action": "cooloff_resume"})
	if not bool(r.get("ok", false)): return "cooloff_resume : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("reprise :"):
		return "cooloff_resume : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: CoolOff = CoolOff.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-879"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "cooloff_start"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: CoolOff = CoolOff.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-879"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: CoolOff = CoolOff.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["cooloff_start", "cooloff_resume", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: CoolOff = CoolOff.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: CoolOff = CoolOff.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: CoolOff = CoolOff.new()
	var r1: Dictionary = k1.run({"minutes": 5, "action": "cooloff_start"})
	var k2: CoolOff = CoolOff.new()
	var r2: Dictionary = k2.run({"minutes": 5, "action": "cooloff_start"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: CoolOff = CoolOff.new()
	k.run({"minutes": 5, "action": "cooloff_start"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""


Write-FileUtf8 "addons/mandelkrafter/ai/core/cool_off.gd" $CoolOff
Write-FileUtf8 "tests/cooloffkit_test.gd" $CoolOffTest

$AllScripts = @($CoolOff, $CoolOffTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[COOLOFF] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[COOLOFF] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[COOLOFF] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($CoolOff, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[COOLOFF] err outils ($noutils < 9)" }
if (-not $CoolOff.Contains("class_name CoolOff")) { $problemes++; Write-Host "[COOLOFF] err class_name" }
if (-not $CoolOff.Contains("extends RefCounted") -or -not $CoolOffTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[COOLOFF] err heritage" }
if (-not $CoolOff.Contains("func run(") -or -not $CoolOff.Contains("func rapport(") -or -not $CoolOff.Contains("func self_test(")) { $problemes++; Write-Host "[COOLOFF] err squelette" }
$ntests = ([regex]::Matches($CoolOffTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[COOLOFF] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[COOLOFF] v9-879 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[COOLOFF] v9-879 termine : module + test + verification OK - 14 tests"

