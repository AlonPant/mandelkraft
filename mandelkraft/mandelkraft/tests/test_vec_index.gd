extends RefCounted

## tests de l index vectoriel local : vectorisation, ajout, remplacement,
## recherche triee, requete vide, suppression, persistance, chargement
## sans fichier. ascii pur, dossier user:// isole nettoye.

const VEC_PATH: String = "user://ia/vec_index.json"

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/vec_index.gd").new()

func _wipe() -> void:
	if FileAccess.file_exists(VEC_PATH):
		DirAccess.remove_absolute(VEC_PATH)

func test_vectorize() -> String:
	var m: RefCounted = _make()
	var v: Dictionary = m.call("vectorize", "alpha beta alpha")
	if v.is_empty():
		return "le vecteur ne devrait pas etre vide"
	for d in v.keys():
		if int(d) < 0 or int(d) >= 256:
			return "les dimensions devraient rester dans 0 a 255"
	var doublons: int = 0
	for d in v.keys():
		if float(v[d]) > 1.0:
			doublons += 1
	if doublons < 1:
		return "le token repete devrait peser plus lourd"
	return ""

func test_add_remplacement() -> String:
	_wipe()
	var m: RefCounted = _make()
	if not bool((m.call("add", "doc1", "reseau et sockets") as Dictionary).get("ok", false)):
		return "l ajout devrait reussir"
	if not bool((m.call("add", "doc1", "reseau et sockets en profondeur") as Dictionary).get("ok", false)):
		return "le remplacement devrait reussir"
	if int(m.call("count")) != 1:
		return "le remplacement ne devrait pas dupliquer le document"
	if not bool(m.call("has_doc", "doc1")):
		return "le document devrait etre indexe"
	return ""

func test_add_refus() -> String:
	var m: RefCounted = _make()
	if bool((m.call("add", "", "texte") as Dictionary).get("ok", true)):
		return "un identifiant vide devrait etre refuse"
	if bool((m.call("add", "doc2", "") as Dictionary).get("ok", true)):
		return "un texte vide devrait etre refuse"
	return ""

func test_search_trie() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("add", "reseau", "configuration du reseau local et des sockets")
	m.call("add", "cuisine", "recette de tarte aux pommes du verger")
	var hits: Array = m.call("search", "reseau sockets", 5)
	if (hits as Array).is_empty():
		return "la recherche devrait trouver le document reseau"
	if str((hits[0] as Dictionary).get("id", "")) != "reseau":
		return "le document le plus proche devrait etre premier"
	if float((hits[0] as Dictionary).get("score", 0.0)) <= 0.0:
		return "le score devrait etre positif"
	return ""

func test_search_vide() -> String:
	var m: RefCounted = _make()
	if not (m.call("search", "", 5) as Array).is_empty():
		return "une requete vide devrait renvoyer vide"
	if not (m.call("search", "!!!", 5) as Array).is_empty():
		return "une requete sans token devrait renvoyer vide"
	return ""

func test_remove() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("add", "doc3", "indexation et cache")
	if not bool(m.call("remove", "doc3")):
		return "la suppression devrait reussir"
	if bool(m.call("remove", "doc3")):
		return "une seconde suppression devrait echouer"
	if not (m.call("search", "cache", 5) as Array).is_empty():
		return "le document supprime ne devrait plus etre trouvable"
	return ""

func test_persistance() -> String:
	_wipe()
	var m: RefCounted = _make()
	m.call("add", "memoire", "souvenirs persistants et contexte permanent")
	if not bool((m.call("save") as Dictionary).get("ok", false)):
		return "la sauvegarde devrait reussir"
	var m2: RefCounted = _make()
	var l: Dictionary = m2.call("load_index")
	if not bool(l.get("ok", false)) or int(l.get("count", 0)) != 1:
		return "le chargement devrait restituer 1 document : " + str(l)
	var hits: Array = m2.call("search", "souvenirs", 5)
	if (hits as Array).is_empty() or str((hits[0] as Dictionary).get("id", "")) != "memoire":
		return "l index recharge devrait rester utilisable"
	_wipe()
	return ""

func test_load_sans_fichier() -> String:
	_wipe()
	var m: RefCounted = _make()
	if bool((m.call("load_index") as Dictionary).get("ok", true)):
		return "sans fichier, le chargement devrait echouer proprement"
	if int(m.call("count")) != 0:
		return "l index devrait rester vide"
	return ""
