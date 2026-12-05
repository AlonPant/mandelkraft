extends RefCounted

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/quick_open.gd").new()

func test_fragment_vide() -> String:
	var q: RefCounted = _mod()
	var r: Dictionary = q.call("find", "  ")
	if bool(r.get("ok", true)):
		return "le fragment vide devrait etre refuse"
	return ""

func test_index_fourni() -> String:
	var q: RefCounted = _mod()
	var n: int = int(q.call("index_fichiers", ["res://a.gd", "res://b/c.gd", ""]))
	if n != 2:
		return "deux chemins attendus (chaine vide ignoree)"
	return ""

func test_correspondance_exacte_nom() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://scripts/joueur.gd", "res://docs/notes.md"])
	var r: Dictionary = q.call("find", "joueur.gd")
	var res: Array = r.get("resultats", [])
	if res.is_empty():
		return "le chemin devrait etre trouve"
	var rd: Dictionary = res[0]
	if str(rd.get("chemin", "")) != "res://scripts/joueur.gd":
		return "le mauvais chemin est renvoye en premier"
	return ""

func test_sous_sequence() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://scripts/joueur.gd"])
	var r: Dictionary = q.call("find", "jr")
	var res: Array = r.get("resultats", [])
	if res.is_empty():
		return "la sous-sequence jr devrait trouver joueur.gd"
	return ""

func test_insensible_casse() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://scripts/Joueur.gd"])
	var r: Dictionary = q.call("find", "JOUEUR")
	var res: Array = r.get("resultats", [])
	if res.is_empty():
		return "la recherche devrait etre insensible a la casse"
	return ""

func test_aucun_resultat() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://a.gd"])
	var r: Dictionary = q.call("find", "zzzzz")
	var res: Array = r.get("resultats", [])
	if not res.is_empty():
		return "aucun resultat attendu pour un fragment sans rapport"
	return ""

func test_top_trie() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://zz_aaa.gd", "res://aaa.gd", "res://long/chemin/aaa.gd"])
	var r: Dictionary = q.call("find", "aaa")
	var res: Array = r.get("resultats", [])
	if res.size() < 2:
		return "au moins deux resultats attendus"
	var premier: Dictionary = res[0]
	if str(premier.get("chemin", "")) != "res://aaa.gd":
		return "le nom exact court devrait etre premier (meilleur score)"
	return ""

func test_rapport() -> String:
	var q: RefCounted = _mod()
	q.call("index_fichiers", ["res://a.gd"])
	var r: Dictionary = q.call("find", "a.gd")
	var rep: String = str(q.call("report", r))
	if not rep.contains("res://a.gd"):
		return "le rapport devrait citer le chemin"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [:
		"test_fragment_vide", "test_index_fourni", "test_correspondance_exacte_nom",
		"test_sous_sequence", "test_insensible_casse", "test_aucun_resultat",
		"test_top_trie", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	if echecs.is_empty():
		print("QUICKOPENKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
