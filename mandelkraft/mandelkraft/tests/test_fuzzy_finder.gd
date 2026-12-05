extends RefCounted

## tests de la recherche floue : correspondance exacte, sous-sequence,
## casse, limite, registre dynamique, liste, requete vide. ascii pur.

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/fuzzy_finder.gd").new()

func test_exact() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "undo", 8)
	if (hits as Array).is_empty():
		return "undo devrait trouver au moins une entree"
	if not str((hits[0] as Dictionary).get("cmd", "")).begins_with("/undo"):
		return "la correspondance exacte devrait etre premiere : " + str((hits[0] as Dictionary).get("cmd", ""))
	return ""

func test_sous_sequence() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "grph", 8)
	if (hits as Array).is_empty():
		return "grph devrait trouver /graph (sous-sequence)"
	if not str((hits[0] as Dictionary).get("cmd", "")).begins_with("/graph"):
		return "grph devrait classer /graph premier"
	return ""

func test_aucune() -> String:
	var m: RefCounted = _make()
	if not (m.call("search", "zzzzqqqq", 8) as Array).is_empty():
		return "une requete sans correspondance devrait renvoyer vide"
	return ""

func test_casse() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "TESTS", 8)
	if (hits as Array).is_empty() or not str((hits[0] as Dictionary).get("cmd", "")).begins_with("/tests"):
		return "la recherche devrait etre insensible a la casse"
	return ""

func test_limite() -> String:
	var m: RefCounted = _make()
	var hits: Array = m.call("search", "e", 3)
	if (hits as Array).size() > 3:
		return "la limite de resultats devrait etre respectee"
	return ""

func test_requete_vide() -> String:
	var m: RefCounted = _make()
	if not (m.call("search", "", 8) as Array).is_empty():
		return "une requete vide devrait renvoyer vide"
	return ""

func test_register() -> String:
	var m: RefCounted = _make()
	if not bool(m.call("register", "/demo : commande de demonstration")):
		return "register devrait accepter une entree valide"
	if bool(m.call("register", "/demo : commande de demonstration")):
		return "register devrait refuser un doublon"
	if bool(m.call("register", "")):
		return "register devrait refuser une entree vide"
	var hits: Array = m.call("search", "demonstration", 8)
	if (hits as Array).is_empty():
		return "l entree enregistree devrait etre trouvable"
	return ""

func test_liste() -> String:
	var m: RefCounted = _make()
	var all: Array = m.call("list_all")
	if (all as Array).size() < 20 or int(m.call("count")) != (all as Array).size():
		return "la liste devrait contenir toutes les commandes"
	return ""
