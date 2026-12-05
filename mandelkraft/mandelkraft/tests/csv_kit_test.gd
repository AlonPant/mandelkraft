extends RefCounted
## tests de CsvKit : 8 tests headless.

func _csv() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/csv_kit.gd").new()

func test_parse_simple() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "a,b,c\n1,2,3\n")
	if not bool(r.get("ok", false)):
		return "parse simple devrait reussir : " + str(r.get("error", ""))
	if int(r.get("nb_lignes", 0)) != 2:
		return "2 lignes attendues"
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if str(l0[0]) != "a" or str(l0[2]) != "c":
		return "les cellules attendues ne correspondent pas"
	return ""

func test_delimiteur_cite() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "\"a,b\",c\n")
	if not bool(r.get("ok", false)):
		return "parse cite devrait reussir : " + str(r.get("error", ""))
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if str(l0[0]) != "a,b" or str(l0[1]) != "c":
		return "la cellule citee devrait contenir le delimiteur"
	return ""

func test_guillemet_double() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "\"il a dit \"\"bonjour\"\"\",fin\n")
	if not bool(r.get("ok", false)):
		return "parse echappe devrait reussir : " + str(r.get("error", ""))
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if str(l0[0]) != "il a dit \"bonjour\"":
		return "le guillemet double devrait devenir un guillemet simple"
	return ""

func test_retour_ligne_cite() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "\"ligne1\nligne2\",suite\n")
	if not bool(r.get("ok", false)):
		return "le retour ligne cite devrait passer : " + str(r.get("error", ""))
	if int(r.get("nb_lignes", 0)) != 1:
		return "une seule ligne logique attendue"
	var l0: Array = ((r.get("lignes", []) as Array)[0]) as Array
	if str(l0[0]) != "ligne1\nligne2":
		return "la cellule devrait contenir le retour ligne"
	return ""

func test_aller_retour() -> String:
	var k: RefCounted = _csv()
	var rows: Array = [["nom", "note"], ["duval", "a, b et c"], ["vide", ""]]
	var s: Dictionary = k.call("serialize", rows, ",")
	if not bool(s.get("ok", false)):
		return "serialize devrait reussir : " + str(s.get("error", ""))
	var p: Dictionary = k.call("parse", str(s.get("texte", "")), ",")
	if not bool(p.get("ok", false)):
		return "le texte serialize devrait repasser au parse : " + str(p.get("error", ""))
	var l1: Array = ((p.get("lignes", []) as Array)[1]) as Array
	if str(l1[1]) != "a, b et c":
		return "l aller-retour devrait conserver la cellule citee"
	return ""

func test_delimiteur_invalide() -> String:
	var k: RefCounted = _csv()
	var r: Dictionary = k.call("parse", "a;b\n", ";,")
	if bool(r.get("ok", true)):
		return "un delimiteur de 2 caracteres devrait etre refuse"
	var r2: Dictionary = k.call("serialize", [["a"]], "")
	if bool(r2.get("ok", true)):
		return "un delimiteur vide devrait etre refuse"
	return ""

func test_trop_de_colonnes() -> String:
	var k: RefCounted = _csv()
	var rows: Array = []
	var i: int = 0
	var ligne: Array = []
	while i < 65:
		ligne.append("c" + str(i))
		i += 1
	rows.append(ligne)
	var r: Dictionary = k.call("serialize", rows, ",")
	if bool(r.get("ok", true)):
		return "65 colonnes devraient etre refusees"
	return ""

func test_cellule_trop_longue() -> String:
	var k: RefCounted = _csv()
	var gros: String = ""
	var i2: int = 0
	while i2 < 401:
		gros += "0123456789"
		i2 += 1
	var r: Dictionary = k.call("parse", gros + ",fin\n")
	if bool(r.get("ok", true)):
		return "une cellule au-dela du plafond devrait etre refusee"
	return ""
