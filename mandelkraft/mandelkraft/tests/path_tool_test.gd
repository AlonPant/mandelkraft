extends RefCounted

## tests headless du module pathkit (PathTool).
## chaque methode test_ renvoie "" si elle passe, sinon un message d erreur.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/path_tool.gd").new()

func test_jointure_relative() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "scripts/main.gd", "res://projet")
	if str(r.get("chemin", "")) != "res://projet/scripts/main.gd":
		return "jointure : inattendu " + str(r.get("chemin", ""))
	return ""

func test_absolu_inchange() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a/b.gd", "res://x")
	if str(r.get("chemin", "")) != "res://a/b.gd":
		return "absolu : inattendu " + str(r.get("chemin", ""))
	return ""

func test_double_slash() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a//b/./c.gd", "")
	if str(r.get("chemin", "")) != "res://a/b/c.gd":
		return "slash : inattendu " + str(r.get("chemin", ""))
	return ""

func test_parent() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a/b/../c.gd", "")
	if str(r.get("chemin", "")) != "res://a/c.gd":
		return "parent : inattendu " + str(r.get("chemin", ""))
	return ""

func test_vide_refuse() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "", "res://")
	if bool(r.get("ok", true)):
		return "vide : aurait du etre refuse"
	return ""

func test_extension() -> String:
	var t: RefCounted = _tool()
	if str(t.call("extension", "res://a/B.GD")) != "gd":
		return "extension : attendu gd"
	if str(t.call("extension", "res://a/sans")) != "":
		return "extension : attendu vide"
	return ""

func test_relatif() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("relatif", "res://projet/scripts/x.gd", "res://projet")
	if str(r.get("chemin", "")) != "scripts/x.gd":
		return "relatif : inattendu " + str(r.get("chemin", ""))
	return ""

func test_report() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("norm", "res://a.gd", "")
	var rep: String = str(t.call("report", r))
	if rep != "chemin : res://a.gd":
		return "report : inattendu " + rep
	return ""
