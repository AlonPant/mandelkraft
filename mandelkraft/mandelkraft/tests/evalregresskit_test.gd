extends RefCounted
extends RefCounted
func test_evalregress_run() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	if not bool(r.get("ok", false)): return "evalregress_run : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("rejeu"):
		return "evalregress_run : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_evalregress_diff() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"seuil": "5", "action": "evalregress_diff"})
	if not bool(r.get("ok", false)): return "evalregress_diff : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("differences"):
		return "evalregress_diff : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-830"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "evalregress_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-830"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: EvalRegress = EvalRegress.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["evalregress_run", "evalregress_diff", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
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
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: EvalRegress = EvalRegress.new()
	k.run({"avant": "resume:80,traduction:70", "apres": "resume:75,traduction:72", "action": "evalregress_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""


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

