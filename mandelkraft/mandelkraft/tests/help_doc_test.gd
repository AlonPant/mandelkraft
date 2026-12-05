extends RefCounted
## tests de HelpDoc : sujet par defaut, sujet inconnu, ajout personnel
## persistant, recherche. dossier isole user://tmp_helpkit_test/.

const TMP: String = "user://tmp_helpkit_test/"

func _make() -> Node:
	var n: Node = load("res://servers/agent/help_doc.gd").new()
	n.set("perso_path", TMP + "help.json")
	n.call("_load_perso")
	return n

func _clean() -> void:
	DirAccess.remove_absolute(TMP + "help.json")
	DirAccess.remove_absolute(TMP)

func _init() -> void:
	_clean()

func test_sujet_par_defaut() -> String:
	var n: Node = _make()
	var t: String = str(n.call("get_help", "tests"))
	n.free()
	if t == "":
		return "le sujet tests devrait avoir une aide par defaut"
	return ""

func test_sujet_inconnu() -> String:
	var n: Node = _make()
	var t: String = str(n.call("get_help", "sujet_inexistant_xyz"))
	n.free()
	if t != "":
		return "un sujet inconnu devrait renvoyer vide"
	return ""

func test_ajout_perso() -> String:
	var n: Node = _make()
	var r: Dictionary = n.call("add_help", "Essai", "texte d essai")
	if not bool(r.get("ok", false)):
		return "l ajout devrait reussir : " + str(r.get("error", ""))
	if str(n.call("get_help", "essai")) != "texte d essai":
		return "le sujet personnel devrait etre lisible (cle minuscule)"
	var ok: bool = bool(n.call("remove_help", "essai"))
	n.free()
	if not ok:
		return "la suppression du sujet personnel devrait reussir"
	return ""

func test_recherche() -> String:
	var n: Node = _make()
	var res: PackedStringArray = n.call("search", "headless")
	n.free()
	if res.size() == 0:
		return "la recherche headless devrait trouver au moins un sujet"
	return ""
