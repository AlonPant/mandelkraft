extends RefCounted
extends RefCounted
func test_memconf_scan() -> String:
	var k: MemConf = MemConf.new()
	var r: Dictionary = k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	if not bool(r.get("ok", false)): return "memconf_scan : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("conflit"):
		return "memconf_scan : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_memconf_resolve() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	var r: Dictionary = k.run({"cle": "cap", "resolution": "recent", "action": "memconf_resolve"})
	if not bool(r.get("ok", false)): return "memconf_resolve : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("resolu"):
		return "memconf_resolve : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: MemConf = MemConf.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-808"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "memconf_scan"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: MemConf = MemConf.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-808"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: MemConf = MemConf.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["memconf_scan", "memconf_resolve", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: MemConf = MemConf.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: MemConf = MemConf.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: MemConf = MemConf.new()
	var r1: Dictionary = k1.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	var k2: MemConf = MemConf.new()
	var r2: Dictionary = k2.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: MemConf = MemConf.new()
	k.run({"souvenirs": "cap=rouge,cap=bleu", "action": "memconf_scan"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""


Write-FileUtf8 "addons/mandelkrafter/ai/core/mem_conf.gd" $MemConf
Write-FileUtf8 "tests/memconfkit_test.gd" $MemConfTest

$AllScripts = @($MemConf, $MemConfTest); $problemes = 0
for ($i = 0; $i -lt $AllScripts.Count; $i++) { $s = $AllScripts[$i]; foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MEMCONF] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[MEMCONF] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; $po = ([regex]::Matches($s, '\(')).Count; $pf = ([regex]::Matches($s, '\)')).Count; if ($ouvrantes -ne $fermantes -or $po -ne $pf) { $problemes++; Write-Host "[MEMCONF] err equilibrage ($ouvrantes / $fermantes paren $po / $pf)" } }
$noutils = ([regex]::Matches($MemConf, 'func _t_')).Count; if ($noutils -lt 9) { $problemes++; Write-Host "[MEMCONF] err outils ($noutils < 9)" }
if (-not $MemConf.Contains("class_name MemConf")) { $problemes++; Write-Host "[MEMCONF] err class_name" }
if (-not $MemConf.Contains("extends RefCounted") -or -not $MemConfTest.Contains("extends RefCounted")) { $problemes++; Write-Host "[MEMCONF] err heritage" }
if (-not $MemConf.Contains("func run(") -or -not $MemConf.Contains("func rapport(") -or -not $MemConf.Contains("func self_test(")) { $problemes++; Write-Host "[MEMCONF] err squelette" }
$ntests = ([regex]::Matches($MemConfTest, 'func test_')).Count; if ($ntests -ne 14) { $problemes++; Write-Host "[MEMCONF] err tests ($ntests != 14)" }
if ($problemes -gt 0) { Write-Host "[MEMCONF] v9-808 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MEMCONF] v9-808 termine : module + test + verification OK - 14 tests"

