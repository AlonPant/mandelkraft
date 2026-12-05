extends RefCounted
extends RefCounted
func test_thermalbudget_set() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	var r: Dictionary = k.run({"plafond": 80, "action": "thermalbudget_set"})
	if not bool(r.get("ok", false)): return "thermalbudget_set : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond thermique"):
		return "thermalbudget_set : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_thermalbudget_throttle() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	var r: Dictionary = k.run({"temperature": 85, "action": "thermalbudget_throttle"})
	if not bool(r.get("ok", false)): return "thermalbudget_throttle : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("ralentissement"):
		return "thermalbudget_throttle : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-874"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "thermalbudget_set"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-874"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["thermalbudget_set", "thermalbudget_throttle", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: ThermalBudget = ThermalBudget.new()
	var r1: Dictionary = k1.run({"plafond": 80, "action": "thermalbudget_set"})
	var k2: ThermalBudget = ThermalBudget.new()
	var r2: Dictionary = k2.run({"plafond": 80, "action": "thermalbudget_set"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: ThermalBudget = ThermalBudget.new()
	k.run({"plafond": 80, "action": "thermalbudget_set"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""


Write-FileUtf8 "addons/mandelkrafter/ai/core/thermal_budget.gd" $ThermalBudget
Write-FileUtf8 "tests/thermalbudgetkit_test.gd" $ThermalBudgetTest

$AllScripts = @($ThermalBudget, $ThermalBudgetTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[THERMALBUDGET] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[THERMALBUDGET] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[THERMALBUDGET] err accolades ($ouvrantes / $fermantes)" } }
$noutils = ([regex]::Matches($ThermalBudget, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[THERMALBUDGET] err outils ($noutils < 9)" }
if (-not $ThermalBudget.Contains("class_name ThermalBudget")) { $problemes++; Write-Host "[THERMALBUDGET] err class_name" }
if (-not $ThermalBudget.Contains("extends RefCounted") -or -not $ThermalBudgetTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[THERMALBUDGET] err heritage" }
if (-not $ThermalBudget.Contains("func run(") -or -not $ThermalBudget.Contains("func rapport(") -or -not $ThermalBudget.Contains("func self_test(")) { $problemes++; Write-Host "[THERMALBUDGET] err squelette" }
$ntests = ([regex]::Matches($ThermalBudgetTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[THERMALBUDGET] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[THERMALBUDGET] v9-874 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[THERMALBUDGET] v9-874 termine : module + test + verification OK - 14 tests"

