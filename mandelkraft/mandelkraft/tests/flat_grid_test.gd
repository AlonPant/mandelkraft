extends RefCounted

func _g(l: int = 8, h: int = 8) -> FlatGrid:
	var g: FlatGrid = FlatGrid.new(l, h)
	return g

func test_instantane_aller_retour() -> String:
	var g: FlatGrid = _g(8, 8)
	g.definir(1, 1, 7)
	var snap: Dictionary = g.vers_dico()
	g.definir(2, 2, 9)
	if not g.charger_dico(snap):
		return "la restauration devrait reussir"
	if g.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if g.valeur(1, 1) != 7 or g.valeur(2, 2) != 0:
		return "les cellules devraient etre restaurees a l identique"
	return ""
func test_definir_valeur() -> String:
	var g: FlatGrid = _g()
	if not bool(g.definir(3, 4, 7)):
		return "definir devrait reussir dans la grille"
	if g.valeur(3, 4) != 7:
		return "la valeur devrait etre relue"
	return ""

func test_hors_bornes() -> String:
	var g: FlatGrid = _g()
	if bool(g.definir(8, 0, 1)):
		return "x hors grille devrait etre refuse"
	if g.valeur(0, -1) != -1:
		return "hors bornes devrait rendre -1"
	return ""

func test_remplir_compter() -> String:
	var g: FlatGrid = _g(4, 4)
	g.remplir(5)
	if g.compter(5) != 16:
		return "16 cellules devraient valoir 5"
	if g.compter(0) != 0:
		return "aucune cellule ne devrait valoir 0"
	return ""

func test_voisins() -> String:
	var g: FlatGrid = _g(4, 4)
	g.definir(1, 0, 9)
	var v: PackedInt32Array = g.voisins(1, 1)
	if v.size() != 4:
		return "4 voisins devraient etre rendus"
	if int(v[0]) != 9:
		return "le voisin du haut devrait etre lu"
	if int(v[1]) != 0 or int(v[2]) != 0 or int(v[3]) != 0:
		return "les autres voisins devraient etre vides"
	return ""

func test_region_l_shape() -> String:
	var g: FlatGrid = _g(4, 4)
	g.definir(0, 0, 1)
	g.definir(1, 0, 1)
	g.definir(1, 1, 1)
	if g.region(0, 0) != 3:
		return "la region en L devrait compter 3 cellules"
	if g.region(3, 3) != 0:
		return "une cellule vide devrait rendre 0"
	return ""

func test_region_separees() -> String:
	var g: FlatGrid = _g(5, 1)
	g.definir(0, 0, 2)
	g.definir(2, 0, 2)
	g.definir(4, 0, 2)
	if g.region(0, 0) != 1:
		return "chaque ile devrait compter 1 cellule"
	if g.region(4, 0) != 1:
		return "la seconde ile devrait compter 1 cellule"
	return ""

func test_plafond_cellules() -> String:
	var g: FlatGrid = FlatGrid.new(1024, 1024)
	if g.largeur() * g.hauteur() > FlatGrid.CELLULES_MAX:
		return "le plafond de cellules devrait tenir"
	if g.largeur() != 1024 or g.hauteur() != 1024:
		return "1024x1024 devrait etre accepte en entier"
	return ""

func test_rapport() -> String:
	var g: FlatGrid = _g(4, 4)
	g.definir(0, 0, 1)
	if str(g.rapport()).find("4x4") < 0:
		return "le rapport devrait donner les dimensions"
	return ""