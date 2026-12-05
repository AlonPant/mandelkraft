extends RefCounted
## tests de TableJsonPath : descente simple, index de tableau, combinaison,
## erreurs (cle absente, index hors bornes, non numerique), plafonds,
## parse de fichier, fichier corrompu, has.

const TMP: String = "user://mk_jsonpathkit_test/data.json"

var echantillon: Dictionary = {"projet": {"nom": "mandelkraft", "kits": ["a", "b", "c"], "profond": {"liste": [10, {"cache": 42}]}}}

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/json_path_table.gd")
	g.reload()
	return g.new()

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_jsonpathkit_test"):
		d.dir_remove("mk_jsonpathkit_test")

func test_cle_simple() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("get_valeur", echantillon, "projet.nom")
	if not bool(r.get("ok", false)) or str(r.get("valeur", "")) != "mandelkraft":
		return "projet.nom devrait valoir mandelkraft : " + str(r)
	return ""

func test_index_tableau() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("get_valeur", echantillon, "projet.kits.1")
	if not bool(r.get("ok", false)) or str(r.get("valeur", "")) != "b":
		return "projet.kits.1 devrait valoir b : " + str(r)
	return ""

func test_profond() -> String:
	var j: RefCounted = _fresh()
	var r: Dictionary = j.call("get_valeur", echantillon, "projet.profond.liste.1.cache")
	if not bool(r.get("ok", false)) or int(r.get("valeur", 0)) != 42:
		return "le chemin profond devrait trouver 42 : " + str(r)
	return ""

func test_erreurs() -> String:
	var j: RefCounted = _fresh()
	if bool(j.call("get_valeur", echantillon, "projet.absent").get("ok", false)):
		return "une cle absente devrait echouer"
	if bool(j.call("get_valeur", echantillon, "projet.kits.9").get("ok", false)):
		return "un index hors bornes devrait echouer"
	if bool(j.call("get_valeur", echantillon, "projet.kits.x").get("ok", false)):
		return "un index non numerique devrait echouer"
	if bool(j.call("get_valeur", echantillon, "").get("ok", false)):
		return "un chemin vide devrait echouer"
	return ""

func test_has() -> String:
	var j: RefCounted = _fresh()
	if not bool(j.call("has", echantillon, "projet.nom")):
		return "has devrait confirmer projet.nom"
	if bool(j.call("has", echantillon, "projet.absent")):
		return "has devrait refuser projet.absent"
	return ""

func test_plafond_segments() -> String:
	var j: RefCounted = _fresh()
	var chemin: String = "a"
	var i: int = 0
	while i < 15:
		chemin += ".b"
		i += 1
	if bool(j.call("get_valeur", echantillon, chemin).get("ok", false)):
		return "un chemin de plus de 12 segments devrait etre refuse"
	return ""

func test_parse_fichier() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_jsonpathkit_test"):
		d.dir_remove("mk_jsonpathkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_jsonpathkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("{\"cle\": {\"valeur\": 7}}")
	f.close()
	var j: RefCounted = _fresh()
	var p: Dictionary = j.call("parse", TMP)
	if not bool(p.get("ok", false)):
		return "le parse devrait reussir : " + str(p)
	var r: Dictionary = j.call("get_valeur", p.get("data"), "cle.valeur")
	if int(r.get("valeur", 0)) != 7:
		return "la lecture pointee apres parse devrait trouver 7 : " + str(r)
	_clean()
	return ""

func test_parse_corrompu() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_jsonpathkit_test"):
		d.dir_remove("mk_jsonpathkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_jsonpathkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("pas du json ]")
	f.close()
	var j: RefCounted = _fresh()
	if bool(j.call("parse", TMP).get("ok", false)):
		return "un fichier corrompu devrait echouer"
	if bool(j.call("parse", "user://mk_jsonpathkit_test/absent.json").get("ok", false)):
		return "un fichier absent devrait echouer"
	_clean()
	return ""
