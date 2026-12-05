extends RefCounted
## tests de BookmarkStore : 8 tests headless.

const CHEMIN: String = "user://ia/bookmarks.json"

func _bs() -> RefCounted:
	var b: RefCounted = load("res://addons/mandelkrafter/ai/core/bookmark_store.gd").new()
	b.call("clear")
	return b

func _wipe() -> void:
	DirAccess.remove_absolute(CHEMIN)

func test_add() -> String:
	_wipe()
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("add", "res://a.gd", 12, "point d entree")
	if not bool(r.get("ok", false)):
		return "add devrait reussir : " + str(r.get("error", ""))
	if b.call("count") != 1:
		return "1 signet attendu"
	return ""

func test_doublon_mise_a_jour() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 12, "ancienne note")
	var r: Dictionary = b.call("add", "res://a.gd", 12, "nouvelle note")
	if not bool(r.get("ok", false)):
		return "un doublon devrait mettre a jour la note"
	if b.call("count") != 1:
		return "le doublon ne devrait pas creer un 2e signet"
	var liste: Array = b.call("list_all")
	if str((liste[0] as Dictionary).get("note", "")) != "nouvelle note":
		return "la note devrait avoir ete remplacee"
	return ""

func test_remove() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 5, "x")
	if not b.call("remove", "res://a.gd", 5):
		return "remove devrait reussir sur un signet existant"
	if b.call("remove", "res://a.gd", 5):
		return "remove devrait echouer sur un signet absent"
	return ""

func test_liste_triee() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://b.gd", 2, "b2")
	b.call("add", "res://a.gd", 9, "a9")
	b.call("add", "res://a.gd", 3, "a3")
	var liste: Array = b.call("list_all")
	if liste.size() != 3:
		return "3 signets attendus"
	if str((liste[0] as Dictionary).get("chemin", "")) != "res://a.gd":
		return "le tri par chemin devrait venir d abord"
	if int((liste[0] as Dictionary).get("ligne", 0)) != 3:
		return "le tri par ligne devrait suivre dans le meme chemin"
	return ""

func test_for_file() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 1, "un")
	b.call("add", "res://a.gd", 2, "deux")
	b.call("add", "res://b.gd", 1, "autre")
	var liste: Array = b.call("for_file", "res://a.gd")
	if liste.size() != 2:
		return "2 signets attendus pour ce fichier"
	return ""

func test_search() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://parseur.gd", 10, "regex principale")
	b.call("add", "res://autre.gd", 20, "a revoir")
	var r1: Array = b.call("search", "PARSEUR")
	if r1.size() != 1:
		return "la recherche insensible a la casse devrait trouver le chemin"
	var r2: Array = b.call("search", "revoir")
	if r2.size() != 1:
		return "la recherche devrait trouver la note"
	if not (b.call("search", "") as Array).is_empty():
		return "un mot vide devrait retourner une liste vide"
	return ""

func test_persistance() -> String:
	_wipe()
	var b: RefCounted = _bs()
	b.call("add", "res://a.gd", 7, "persiste")
	var b2: RefCounted = load("res://addons/mandelkrafter/ai/core/bookmark_store.gd").new()
	b2.call("reload")
	if b2.call("count") != 1:
		return "le signet devrait survivre a une nouvelle instance"
	var liste: Array = b2.call("list_all")
	if str((liste[0] as Dictionary).get("note", "")) != "persiste":
		return "la note rechargee devrait correspondre"
	return ""

func test_refus() -> String:
	_wipe()
	var b: RefCounted = _bs()
	if bool((b.call("add", "  ", 1, "x") as Dictionary).get("ok", true)):
		return "un chemin vide devrait etre refuse"
	if bool((b.call("add", "res://a.gd", 0, "x") as Dictionary).get("ok", true)):
		return "une ligne 0 devrait etre refusee"
	var grosse: String = ""
	var i: int = 0
	while i < 21:
		grosse += "0123456789"
		i += 1
	if bool((b.call("add", "res://a.gd", 1, grosse) as Dictionary).get("ok", true)):
		return "une note au-dela du plafond devrait etre refusee"
	_wipe()
	return ""
