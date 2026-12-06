extends RefCounted
## tests de KnnFlat : meilleur match en tete, ordre decroissant, k borne,
## parametres invalides, orthogonalite, dimensions incompatibles.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/knn_flat.gd").replace("class_name KnnFlat\n", "")
	g.reload()
	return g.new()

func test_meilleur_en_tete() -> String:
	var k: RefCounted = _fresh()
	var requete: PackedFloat32Array = PackedFloat32Array([1.0, 0.0])
	var index: Array = [PackedFloat32Array([0.9, 0.1]), PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.5, 0.5])]
	var r: Dictionary = k.call("recherche", requete, index, 3)
	if not bool(r.get("ok", false)):
		return "la recherche devrait reussir : " + str(r)
	var res: Array = r.get("resultats", []) as Array
	if int((res[0] as Dictionary).get("index", -1)) != 1:
		return "le vecteur identique devrait etre premier : " + str(res)
	return ""

func test_ordre_decroissant() -> String:
	var k: RefCounted = _fresh()
	var requete: PackedFloat32Array = PackedFloat32Array([1.0, 0.0])
	var index: Array = [PackedFloat32Array([0.7, 0.7]), PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.1, 0.9])]
	var r: Dictionary = k.call("recherche", requete, index, 3)
	var res: Array = r.get("resultats", []) as Array
	for i: int in 2:
		if float((res[i] as Dictionary).get("score", 0.0)) < float((res[i + 1] as Dictionary).get("score", 0.0)) - 0.000001:
			return "les resultats devraient etre tries par score decroissant : " + str(res)
	return ""

func test_k_borne() -> String:
	var k: RefCounted = _fresh()
	var requete: PackedFloat32Array = PackedFloat32Array([1.0, 0.0])
	var index: Array = [PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.0, 1.0])]
	var r: Dictionary = k.call("recherche", requete, index, 10)
	if ((r.get("resultats", null) as Array).size()) != 2:
		return "k superieur a la taille de l index devrait renvoyer tout l index"
	if bool(k.call("recherche", requete, index, 0).get("ok", false)):
		return "k = 0 devrait etre refuse"
	if bool(k.call("recherche", requete, index, -3).get("ok", false)):
		return "k negatif devrait etre refuse"
	return ""

func test_orthogonal() -> String:
	var k: RefCounted = _fresh()
	var s: Dictionary = k.call("score", PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.0, 2.0]))
	if abs(float(s.get("score", 1.0))) > 0.000001:
		return "des vecteurs orthogonaux devraient avoir un score nul : " + str(s)
	return ""

func test_vecteur_nul() -> String:
	var k: RefCounted = _fresh()
	if bool(k.call("score", PackedFloat32Array([0.0, 0.0]), PackedFloat32Array([1.0, 0.0])).get("ok", false)):
		return "une requete nulle devrait etre refusee"
	if bool(k.call("score", PackedFloat32Array([1.0, 0.0]), PackedFloat32Array([0.0, 0.0])).get("ok", false)):
		return "un vecteur nul devrait etre refuse"
	return ""

func test_dimensions_incompatibles() -> String:
	var k: RefCounted = _fresh()
	var r: Dictionary = k.call("recherche", PackedFloat32Array([1.0, 0.0]), [PackedFloat32Array([1.0, 0.0, 0.0])], 1)
	if bool(r.get("ok", false)):
		return "une dimension incompatible devrait etre refusee"
	if str(r.get("error", "")).find("vecteur 0") < 0:
		return "l erreur devrait nommer le vecteur fautif : " + str(r)
	return ""

func test_parametres_invalides() -> String:
	var k: RefCounted = _fresh()
	if bool(k.call("recherche", PackedFloat32Array(), [PackedFloat32Array([1.0])], 1).get("ok", false)):
		return "une requete vide devrait etre refusee"
	if bool(k.call("recherche", PackedFloat32Array([1.0]), [], 1).get("ok", false)):
		return "un index vide devrait etre refuse"
	return ""

