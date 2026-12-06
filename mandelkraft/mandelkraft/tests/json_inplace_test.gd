extends RefCounted
## tests de JsonInplace : objets, tableaux, imbrication, nombres,
## booleens/null, echappements unicode, erreurs de syntaxe, plafonds.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/json_inplace.gd").replace("class_name JsonInplace\n", "")
	g.reload()
	return g.new()

func test_objet_simple() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"nom\": \"mandelkraft\", \"version\": 53}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	if str(v.get("nom", "")) != "mandelkraft" or int(v.get("version", 0)) != 53:
		return "les champs devraient etre restitues : " + str(v)
	return ""

func test_tableau_et_imbrication() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"kits\": [\"a\", \"b\"], \"profond\": {\"n\": 42}}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	var kits: Array = v.get("kits", []) as Array
	if kits.size() != 2 or str(kits[1]) != "b":
		return "le tableau devrait contenir a et b : " + str(kits)
	var profond: Dictionary = v.get("profond", {}) as Dictionary
	if int(profond.get("n", 0)) != 42:
		return "l imbrication devrait trouver n = 42 : " + str(profond)
	return ""

func test_nombres() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "[1, -2, 3.5, -0.25]")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Array = r.get("valeur", []) as Array
	if int(v[0]) != 1 or int(v[1]) != -2:
		return "les entiers devraient etre restitues : " + str(v)
	if abs(float(v[2]) - 3.5) > 0.0001 or abs(float(v[3]) + 0.25) > 0.0001:
		return "les flottants devraient etre restitues : " + str(v)
	return ""

func test_booleens_et_null() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"vrai\": true, \"faux\": false, \"rien\": null}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	if bool(v.get("vrai", false)) != true or bool(v.get("faux", true)) != false:
		return "les booleens devraient etre restitues : " + str(v)
	if v.has("rien") == false or v.get("rien", 0) != null:
		return "null devrait etre restitue : " + str(v)
	return ""

func test_echappements() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("parse_texte", "{\"e\": \"\\u00e9\", \"n\": \"a\\nb\"}")
	if not bool(r.get("ok", false)):
		return "le parse devrait reussir : " + str(r)
	var v: Dictionary = r.get("valeur", {}) as Dictionary
	if str(v.get("e", "")) != String.chr(233):
		return "l echappement unicode devrait donner e accentue : " + str(v)
	if str(v.get("n", "")) != "a" + String.chr(10) + "b":
		return "l echappement n devrait donner un saut de ligne : " + str(v)
	return ""

func test_erreurs_syntaxe() -> String:
	var j: RefCounted = _fresh()
	if bool(j.call("parse_texte", "{\"a\": }").get("ok", false)):
		return "un objet sans valeur devrait echouer"
	if bool(j.call("parse_texte", "{\"a\" 1}").get("ok", false)):
		return "des deux-points absents devraient echouer"
	if bool(j.call("parse_texte", "[1 2]").get("ok", false)):
		return "une virgule absente devrait echouer"
	if bool(j.call("parse_texte", "[1] x").get("ok", false)):
		return "des donnees apres la valeur principale devraient echouer"
	return ""

func test_plafond_profondeur() -> String:
	var j: RefCounted = _fresh()
	var texte: String = ""
	var i: int = 0
	while i < 40:
		texte += "["
		i += 1
	var r: Dictionary = j.call("parse_texte", texte)
	if bool(r.get("ok", false)):
		return "une profondeur de 40 devrait etre refusee (max 32)"
	return ""

func test_objet_et_tableau_vides() -> String:
	var j: RefCounted = _fresh()
	var ro: Dictionary = j.call("parse_texte", "{}")
	if not bool(ro.get("ok", false)) or (ro.get("valeur", null) as Dictionary).size() != 0:
		return "un objet vide devrait parser en dictionnaire vide : " + str(ro)
	var ra: Dictionary = j.call("parse_texte", "[]")
	if not bool(ra.get("ok", false)) or (ra.get("valeur", null) as Array).size() != 0:
		return "un tableau vide devrait parser en tableau vide : " + str(ra)
	return ""

