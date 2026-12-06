extends RefCounted
## tests de UuidTool : format, determinisme, unicite de lot, bornes,
## validation, court, variante, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/uuid_tool.gd").replace("class_name UuidTool\n", "")
	g.reload()
	return g.new()

func test_format() -> String:
	var t: RefCounted = _fresh()
	var u: String = str(t.call("genere", 42))
	if not bool(t.call("est_uuid", u)):
		return "uuid genere devrait etre valide : " + u
	if u.length() != 36:
		return "un uuid fait 36 caracteres : " + u
	return ""

func test_determinisme() -> String:
	var t: RefCounted = _fresh()
	if str(t.call("genere", 7)) != str(t.call("genere", 7)):
		return "meme graine devrait donner le meme uuid"
	return ""

func test_variante() -> String:
	var t: RefCounted = _fresh()
	var u: String = str(t.call("genere", 123))
	if u.split("-")[2].substr(0, 1) != "4":
		return "le 3e groupe devrait commencer par 4 : " + u
	return ""

func test_lot() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("genere_lot", 5, 10)
	var us: Array = r.get("uuids", [])
	if not bool(r.get("ok", false)) or us.size() != 10:
		return "lot de 10 attendu : " + str(r)
	var vus: Dictionary = {}
	for u: Variant in us:
		if vus.has(u):
			return "doublon dans le lot : " + str(u)
		vus[str(u)] = true
	return ""

func test_lot_bornes() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("genere_lot", 5, 0).get("ok", false)):
		return "un lot de 0 devrait echouer"
	if bool(t.call("genere_lot", 5, 65).get("ok", false)):
		return "un lot de 65 devrait echouer"
	return ""

func test_est_uuid() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("est_uuid", "pas-un-uuid")):
		return "un format libre devrait etre refuse"
	if bool(t.call("est_uuid", "12345678-1234-41234-1234-123456789012")):
		return "une mauvaise taille devrait etre refusee"
	if bool(t.call("est_uuid", "12345678-1234-3123-1234-123456789012")):
		return "une variante autre que 4 devrait etre refusee"
	return ""

func test_court() -> String:
	var t: RefCounted = _fresh()
	var c: String = str(t.call("court", 99))
	if c.length() != 8:
		return "l identifiant court fait 8 caracteres : " + c
	if str(t.call("court", 99)) != c:
		return "l identifiant court devrait etre deterministe"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not str(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = t.call("genere_lot", 3, 2)
	if not str(t.call("report", r)).begins_with("uuid : "):
		return "le report devrait citer les uuids"
	return ""

