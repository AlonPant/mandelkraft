extends RefCounted
## tests de RandTool : determinisme, bornes, choix, melange, echantillon,
## listes vides, bornes inversees, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/rand_tool.gd")
	g.reload()
	return g.new()

func test_determinisme() -> String:
	var t: RefCounted = _fresh()
	var a: Dictionary = t.call("int_borne", 42, 0, 100)
	var b: Dictionary = t.call("int_borne", 42, 0, 100)
	if int(a.get("valeur", -1)) != int(b.get("valeur", -2)):
		return "meme graine devrait donner la meme valeur"
	return ""

func test_bornes() -> String:
	var t: RefCounted = _fresh()
	for graine: int in range(1, 30):
		var r: Dictionary = t.call("int_borne", graine, 5, 9)
		var v: int = int(r.get("valeur", -1))
		if v < 5 or v > 9:
			return "valeur hors bornes : " + str(v)
	return ""

func test_bornes_inversees() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("int_borne", 7, 9, 5)
	if not bool(r.get("ok", false)) or int(r.get("valeur", -1)) < 5 or int(r.get("valeur", -1)) > 9:
		return "bornes inversees devraient etre corrigees : " + str(r)
	return ""

func test_flottant() -> String:
	var t: RefCounted = _fresh()
	for graine: int in range(1, 20):
		var f: float = float(t.call("flottant", graine))
		if f < 0.0 or f >= 1.0:
			return "flottant hors [0, 1) : " + str(f)
	return ""

func test_choix() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("choix", 3, ["a", "b", "c"])
	if not bool(r.get("ok", false)) or not ["a", "b", "c"].has(r.get("valeur")):
		return "choix devrait appartenir a la liste : " + str(r)
	if bool(t.call("choix", 3, []).get("ok", false)):
		return "une liste vide devrait echouer"
	return ""

func test_melange() -> String:
	var t: RefCounted = _fresh()
	var src: Array = [1, 2, 3, 4, 5, 6, 7, 8]
	var m1: Array = t.call("melange", 11, src)
	var m2: Array = t.call("melange", 11, src)
	if m1 != m2:
		return "meme graine devrait donner le meme melange"
	if m1.size() != src.size():
		return "le melange devrait conserver la taille"
	var somme: int = 0
	for v: Variant in m1:
		somme += int(v)
	if somme != 36:
		return "le melange devrait conserver les elements"
	return ""

func test_echantillon() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("echantillon", 5, [1, 2, 3, 4, 5], 3)
	if not bool(r.get("ok", false)) or (r.get("valeurs", []) as Array).size() != 3:
		return "echantillon de 3 attendu : " + str(r)
	if bool(t.call("echantillon", 5, [1, 2], 5).get("ok", false)):
		return "n superieur a la taille devrait echouer"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not str(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = t.call("int_borne", 9, 0, 10)
	if not str(t.call("report", r)).begins_with("rand : "):
		return "le report devrait citer la valeur"
	return ""
