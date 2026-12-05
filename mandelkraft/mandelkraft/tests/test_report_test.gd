extends RefCounted

## tests headless du module testreportkit (TestReport). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/test_report.gd").new()

func test_parse_succes() -> String:
	var t: RefCounted = _tool()
	var sortie: String = "bruit avant\n{\"status\": \"passed\", \"total_tests\": 42, \"passed\": 42, \"failed\": 0, \"errors\": []}\nbruit apres"
	var r: Dictionary = t.call("parse", sortie)
	if not bool(r.get("ok", false)):
		return "succes : " + str(r.get("resume", ""))
	return ""

func test_parse_echec() -> String:
	var t: RefCounted = _tool()
	var sortie: String = "{\"status\": \"failed\", \"total_tests\": 42, \"passed\": 40, \"failed\": 2, \"errors\": [{\"test\": \"test_a\", \"line\": 54, \"message\": \"hors bornes\"}]}"
	var r: Dictionary = t.call("parse", sortie)
	if bool(r.get("ok", true)):
		return "echec : verdict echec attendu"
	var e: Array = r.get("erreurs", [])
	if e.size() != 1 or str(e[0].get("test", "")) != "test_a":
		return "erreurs : test_a attendu"
	if int(e[0].get("line", 0)) != 54:
		return "erreurs : ligne 54 attendue"
	return ""

func test_sans_json() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", "pas de json ici")
	if bool(r.get("ok", true)):
		return "sans json : echec attendu"
	if str(r.get("verdict", "")) != "aucun json":
		return "verdict : aucun json attendu"
	return ""

func test_json_invalide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", char(123) + "\"status\": ")
	if str(r.get("verdict", "")) != "json invalide":
		return "verdict : json invalide attendu"
	return ""

func test_schema_incomplet() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", "{\"status\": \"passed\"}")
	if str(r.get("verdict", "")) != "schema invalide":
		return "verdict : schema invalide attendu"
	return ""

func test_extraire_json_imbrique() -> String:
	var t: RefCounted = _tool()
	var sortie: String = "x {\"a\": {\"b\": 1}, \"c\": 2} y"
	var j: String = t.call("extraire_json", sortie)
	if j != "{\"a\": {\"b\": 1}, \"c\": 2}":
		return "extraire_json : bloc imbrique mal delimite : " + j
	return ""

func test_historique_essais() -> String:
	var t: RefCounted = _tool()
	var n: int = 0
	for i in range(3):
		n = t.call("enregistrer", "patch1", false)
	if n != 3:
		return "historique : 3 echecs attendus"
	if not t.call("strategie_alternative", "patch1"):
		return "strategie alternative attendue apres 3 echecs"
	n = t.call("enregistrer", "patch1", true)
	if n != 0:
		return "succes : compteur remise a zero attendue"
	if t.call("strategie_alternative", "patch1"):
		return "strategie alternative : ne doit plus s appliquer"
	return ""

func test_verdict_texte() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", "{\"status\": \"failed\", \"total_tests\": 2, \"passed\": 1, \"failed\": 1, \"errors\": [{\"test\": \"t\", \"line\": 7, \"message\": \"boom\"}]}")
	var s: String = t.call("verdict_texte", r)
	if not s.contains("ECHEC") or not s.contains("t:7 boom"):
		return "verdict_texte : " + s
	return ""
