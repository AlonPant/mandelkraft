extends RefCounted

## tests headless de BackoffPolicy (backoffkit v6.31). pur calcul :
## aucun disque, aucun reseau, aucun dossier d essai.

func _make() -> BackoffPolicy:
	return BackoffPolicy.new()

func test_plan_exponentiel() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(4, 500, 30000)
	if p.size() != 4:
		return "4 delais attendus : " + String.num(p.size())
	if int(p[0]) != 500 or int(p[1]) != 1000 or int(p[2]) != 2000 or int(p[3]) != 4000:
		return "progression 500 1000 2000 4000 attendue : " + str(p)
	return ""

func test_plafond() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(8, 5000, 20000)
	if int(p[2]) != 20000 or int(p[7]) != 20000:
		return "plafond 20000 attendu des le 3e essai : " + str(p)
	return ""

func test_gardes() -> String:
	var bp: BackoffPolicy = _make()
	if not bp.plan(0).is_empty():
		return "0 essai devrait donner un plan vide"
	if not bp.plan(-3).is_empty():
		return "essais negatif devrait donner un plan vide"
	var p: Array = bp.plan(3, -1, 100)
	if int(p[0]) != BackoffPolicy.DELAI_DEFAUT_MS:
		return "delai initial negatif devrait retomber sur le defaut : " + str(p)
	var p2: Array = bp.plan(2, 1000, 100)
	if int(p2[0]) != 1000 or int(p2[1]) != 1000:
		return "plafond inferieur a l initial devrait valoir l initial : " + str(p2)
	var gros: Array = bp.plan(1000, 500, 30000)
	if gros.size() != BackoffPolicy.MAX_ESSAIS_CALCUL:
		return "plafond d essais attendu " + String.num(BackoffPolicy.MAX_ESSAIS_CALCUL) + " : " + String.num(gros.size())
	return ""

func test_delai_pour() -> String:
	var bp: BackoffPolicy = _make()
	if bp.delai_pour(0) != 0:
		return "essai 0 devrait donner 0"
	if bp.delai_pour(1, 500, 30000) != 500:
		return "premier essai attendu 500"
	if bp.delai_pour(3, 500, 30000) != 2000:
		return "troisieme essai attendu 2000"
	if bp.delai_pour(1, 500, 300) != 300:
		return "plafond sous l initial devrait plafonner le premier essai"
	return ""

func test_doit_reessayer() -> String:
	var bp: BackoffPolicy = _make()
	if not bp.doit_reessayer(1, 6):
		return "apres le premier essai, reessai attendu"
	if not bp.doit_reessayer(5, 6):
		return "apres le 5e essai sur 6, reessai attendu"
	if bp.doit_reessayer(6, 6):
		return "apres le dernier essai, aucun reessai attendu"
	if bp.doit_reessayer(1, 0):
		return "essais_max 0 devrait interdire tout reessai"
	return ""

func test_total_plan() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(4, 500, 30000)
	if bp.total_plan(p) != 7500:
		return "total 7500 attendu : " + String.num(bp.total_plan(p))
	if bp.total_plan([]) != 0:
		return "plan vide devrait totaliser 0"
	return ""

func test_jitter_deterministe() -> String:
	var bp: BackoffPolicy = _make()
	var p: Array = bp.plan(3, 1000, 30000)
	var j1: Array = bp.ajoute_jitter(p, 42)
	var j2: Array = bp.ajoute_jitter(p, 42)
	if j1 != j2:
		return "meme graine devrait donner le meme jitter"
	if j1 == p:
		return "le jitter devrait modifier les delais"
	var i: int = 0
	while i < j1.size():
		if int(j1[i]) < int(p[i]) or int(j1[i]) > int(p[i]) * 15 / 10:
			return "jitter attendu entre 1.0 et 1.5 fois le delai : " + str(j1) + " vs " + str(p)
		i += 1
	var j3: Array = bp.ajoute_jitter(p, 0)
	if int(j3[0]) <= 0:
		return "graine nulle devrait rester utilisable"
	return ""

func test_report() -> String:
	var bp: BackoffPolicy = _make()
	var r: String = bp.report(6, 500, 30000)
	if not r.contains("6 essai") or not r.contains("500 ms") or not r.contains("30000 ms"):
		return "rapport attendu avec les trois valeurs : " + r
	return ""

func run_all() -> Dictionary:
	var tests: Array = [
		["plan_exponentiel", test_plan_exponentiel],
		["plafond", test_plafond],
		["gardes", test_gardes],
		["delai_pour", test_delai_pour],
		["doit_reessayer", test_doit_reessayer],
		["total_plan", test_total_plan],
		["jitter_deterministe", test_jitter_deterministe],
		["report", test_report]
	]
	var passes: int = 0
	var echecs: Array = []
	for t: Array in tests:
		var r: String = str(t[1].call())
		if r == "":
			passes += 1
		else:
			echecs.append(str(t[0]) + " : " + r)
	return {"total": tests.size(), "passes": passes, "echecs": echecs.size(), "echoues": echecs}
