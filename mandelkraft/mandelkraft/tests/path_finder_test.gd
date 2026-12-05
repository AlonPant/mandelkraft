extends RefCounted
## tests du PathFinder : lignes droites, murs, inaccessible, diagonale,
## couts, parse_grid, depart = arrivee, grilles invalides.

func _pf() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/path_finder.gd").new()

func test_ligne_droite() -> String:
	var pf: RefCounted = _pf()
	var g: PackedInt32Array = PackedInt32Array()
	g.resize(5)
	var i: int = 0
	while i < 5:
		g[i] = 1
		i += 1
	var r: Dictionary = pf.call("find_path", g, 5, 1, Vector2i(0, 0), Vector2i(4, 0))
	if not bool(r.get("ok", false)):
		return "chemin attendu ok : " + str(r.get("error", ""))
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 5:
		return "5 cases attendues, obtenu : " + str(chemin.size())
	if float(r.get("cout", 0.0)) != 4.0:
		return "cout attendu 4.0"
	return ""

func test_contournement() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray(["...", ".#.", "..."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	if not bool(pg.get("ok", false)):
		return "parse attendu ok : " + str(pg.get("error", ""))
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1))
	if not bool(r.get("ok", false)):
		return "chemin attendu ok : " + str(r.get("error", ""))
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 5:
		return "contournement attendu en 5 cases, obtenu : " + str(chemin.size())
	if float(r.get("cout", 0.0)) != 4.0:
		return "cout attendu 4.0"
	return ""

func test_inaccessible() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray([".#.", ".#.", ".#."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1))
	if bool(r.get("ok", true)):
		return "aucun chemin ne devrait exister"
	if str(r.get("error", "")) != "aucun chemin":
		return "erreur attendue : aucun chemin"
	return ""

func test_diagonale() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray(["...", ".#.", "..."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1), true)
	if not bool(r.get("ok", false)):
		return "chemin diagonal attendu ok : " + str(r.get("error", ""))
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 3:
		return "chemin diagonal attendu en 3 cases, obtenu : " + str(chemin.size())
	if float(r.get("cout", 0.0)) >= 3.0:
		return "cout diagonal attendu sous 3.0"
	return ""

func test_couts() -> String:
	var pf: RefCounted = _pf()
	var lignes: PackedStringArray = PackedStringArray([".9.", "...", "..."])
	var pg: Dictionary = pf.call("parse_grid", lignes)
	var r: Dictionary = pf.call("find_path", pg.get("grille", PackedInt32Array()), int(pg.get("largeur", 0)), int(pg.get("hauteur", 0)), Vector2i(0, 1), Vector2i(2, 1))
	if not bool(r.get("ok", false)):
		return "chemin attendu ok : " + str(r.get("error", ""))
	if float(r.get("cout", 0.0)) != 4.0:
		return "le detour par la ligne 0 (cout 4) devrait gagner contre la case a 9"
	var chemin: Array = r.get("chemin", [])
	for c in chemin:
		var v: Vector2i = c
		if v == Vector2i(1, 1):
			return "la case couteuse (1,1) ne devrait pas etre sur le chemin"
	return ""

func test_parse_grid() -> String:
	var pf: RefCounted = _pf()
	var pg: Dictionary = pf.call("parse_grid", PackedStringArray([".9.", ".#."]))
	if not bool(pg.get("ok", false)):
		return "parse attendu ok : " + str(pg.get("error", ""))
	if int(pg.get("largeur", 0)) != 3 or int(pg.get("hauteur", 0)) != 2:
		return "dimensions attendues 3x2"
	var g: PackedInt32Array = pg.get("grille", PackedInt32Array())
	if int(g[1]) != 9:
		return "cout 9 attendu a l index 1"
	if int(g[4]) != -1:
		return "mur attendu a l index 4"
	if int(g[0]) != 1:
		return "case libre attendue a l index 0"
	return ""

func test_depart_egale_arrivee() -> String:
	var pf: RefCounted = _pf()
	var g: PackedInt32Array = PackedInt32Array([1, 1, 1, 1])
	var r: Dictionary = pf.call("find_path", g, 2, 2, Vector2i(1, 1), Vector2i(1, 1))
	if not bool(r.get("ok", false)):
		return "chemin trivial attendu ok"
	var chemin: Array = r.get("chemin", [])
	if chemin.size() != 1:
		return "une seule case attendue"
	if float(r.get("cout", -1.0)) != 0.0:
		return "cout nul attendu"
	return ""

func test_grilles_invalides() -> String:
	var pf: RefCounted = _pf()
	var r1: Dictionary = pf.call("find_path", PackedInt32Array([1, 1, 1]), 2, 2, Vector2i(0, 0), Vector2i(1, 1))
	if bool(r1.get("ok", true)):
		return "des dimensions incoherentes devraient etre refusees"
	var r2: Dictionary = pf.call("find_path", PackedInt32Array([1, 1, 1, 1]), 2, 2, Vector2i(0, 0), Vector2i(5, 5))
	if bool(r2.get("ok", true)):
		return "une arrivee hors grille devrait etre refusee"
	var r3: Dictionary = pf.call("parse_grid", PackedStringArray(["..", ".x"]))
	if bool(r3.get("ok", true)):
		return "un caractere inconnu devrait etre refuse"
	var r4: Dictionary = pf.call("parse_grid", PackedStringArray(["..", "."]))
	if bool(r4.get("ok", true)):
		return "une largeur inconstante devrait etre refusee"
	return ""
