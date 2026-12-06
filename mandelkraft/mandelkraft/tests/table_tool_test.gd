extends RefCounted
## tests de TableTool : rendu, largeurs, troncature, coherence des lignes,
## dicos, plafonds, cas limites, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/table_tool.gd").replace("class_name TableTool\n", "")
	g.reload()
	return g.new()

func test_render_simple() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["Nom", "Age"], [["Ada", 36], ["Alan", 41]])
	if not bool(r.get("ok", false)):
		return "rendu en echec : " + str(r)
	var s: String = str(r.get("table", ""))
	if not s.contains("Ada") or not s.contains("36"):
		return "le tableau devrait contenir les valeurs"
	if not s.begins_with("+"):
		return "le tableau devrait commencer par une bordure"
	return ""

func test_largeurs() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["A", "B"], [["longvaleur", 1]])
	var s: String = str(r.get("table", ""))
	if not s.contains("longvaleur"):
		return "la colonne devrait s elargir au contenu"
	var lignes: PackedStringArray = s.split("\n", false)
	if lignes.size() != 5:
		return "entete + 1 ligne + 3 bordures = 5 lignes : " + str(lignes.size())
	return ""

func test_troncature() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["Texte"], [["x".repeat(50)]], 12)
	var s: String = str(r.get("table", ""))
	if not s.contains("..."):
		return "une cellule trop longue devrait etre tronquee"
	if s.contains("x".repeat(50)):
		return "la cellule ne devrait pas rester entiere"
	return ""

func test_coherence() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["A", "B"], [["seule"]])
	if bool(r.get("ok", false)):
		return "une ligne incoherente devrait echouer"
	if not str(r.get("error", "")).contains("au lieu de"):
		return "l erreur devrait expliquer : " + str(r)
	return ""

func test_dicos() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("table_from_dicos", [{"b": 2, "a": 1}, {"a": 3, "b": 4, "c": 5}])
	if not bool(r.get("ok", false)):
		return "rendu dicos en echec : " + str(r)
	var s: String = str(r.get("table", ""))
	if not s.contains("c") or not s.contains("5"):
		return "les cles communes devraient inclure c : " + s
	return ""

func test_plafonds() -> String:
	var t: RefCounted = _fresh()
	var grosses: Array = []
	for i: int in range(201):
		grosses.append([i])
	if bool(t.call("render", ["N"], grosses).get("ok", false)):
		return "plus de 200 lignes devrait echouer"
	if bool(t.call("render", [], []).get("ok", false)):
		return "des entetes vides devraient echouer"
	return ""

func test_valeurs_multilignes() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("render", ["V"], [["a\nb"]])
	if not bool(r.get("ok", false)):
		return "rendu en echec : " + str(r)
	var s: String = str(r.get("table", ""))
	if s.split("\n", false).size() != 5:
		return "les retours de ligne devraient etre aplaties"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not str(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = t.call("render", ["X"], [[1]])
	if not str(t.call("report", r)).begins_with("table :"):
		return "le report devrait contenir le tableau"
	return ""

