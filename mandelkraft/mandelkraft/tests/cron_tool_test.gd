extends RefCounted

## tests headless du module cronkit (CronTool), horloge injectee deterministe.
## chaque methode test_ renvoie "" si elle passe, sinon un message d erreur.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/cron_tool.gd").new()

func _epoch(jour: int, heure: int, minute: int) -> int:
	return Time.get_unix_time_from_datetime_dict({
		"year": 2026, "month": 6, "day": jour,
		"hour": heure, "minute": minute, "second": 0
	})

func test_parse_simple() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse_regle", "30 2 1 1 *")
	if not bool(r.get("ok", false)):
		return "parse : echec " + str(r.get("error", ""))
	return ""

func test_parse_invalide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse_regle", "99 2 1 1 *")
	if bool(r.get("ok", true)):
		return "parse : minute 99 aurait du etre refusee"
	var r2: Dictionary = t.call("parse_regle", "30 2 1 1")
	if bool(r2.get("ok", true)):
		return "parse : 4 champs auraient du etre refuses"
	return ""

func test_prochaines_joker() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 12 * * *", _epoch(10, 8, 0), 3)
	if not bool(r.get("ok", false)):
		return "joker : echec " + str(r.get("error", ""))
	var dates: Array = r.get("dates", [])
	if dates.size() != 3:
		return "joker : 3 dates attendues"
	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(int(dates[0]))
	if int(d1.get("hour", 0)) != 12 or int(d1.get("minute", 0)) != 0:
		return "joker : premiere occurrence inattendue"
	return ""

func test_pas_quotidien() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 */6 * * *", _epoch(10, 7, 30), 2)
	var dates: Array = r.get("dates", [])
	if dates.size() != 2:
		return "pas : 2 dates attendues"
	var ecart: int = int(dates[1]) - int(dates[0])
	if ecart != 6 * 3600:
		return "pas : ecart attendu 21600 s, obtenu " + str(ecart)
	return ""

func test_plage() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 9-11 * * *", _epoch(10, 14, 0), 1)
	var dates: Array = r.get("dates", [])
	if dates.size() != 1:
		return "plage : 1 date attendue"
	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(int(dates[0]))
	if int(d1.get("day", 0)) != 11 or int(d1.get("hour", 0)) != 9:
		return "plage : occurrence inattendue"
	return ""

func test_jour_semaine() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "0 0 * * 1", _epoch(10, 12, 0), 1)
	var dates: Array = r.get("dates", [])
	var d1: Dictionary = Time.get_datetime_dict_from_unix_time(int(dates[0]))
	if int(d1.get("weekday", 0)) != 1:
		return "jsemaine : attendu lundi"
	return ""

func test_nb_borne() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "* * * * *", _epoch(10, 0, 0), 500)
	if int(r.get("dates", []).size()) > 64:
		return "borne : nb plafonne a 64"
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("prochaines_depuis", "5 4 * * *", _epoch(10, 0, 0), 1)
	var rep: String = str(t.call("report", r))
	if not rep.begins_with("cron : 1 occurrence(s) : 2026-06-10 04:05"):
		return "report : inattendu " + rep
	return ""
