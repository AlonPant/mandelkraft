extends RefCounted

func _c(n: int) -> UnionFind:
	var u: UnionFind = UnionFind.new(n)
	return u

func test_isoles() -> String:
	var u: UnionFind = _c(5)
	if u.groupes() != 5:
		return "5 elements isoles devraient faire 5 groupes"
	if u.connectes(0, 1):
		return "des elements isoles ne devraient pas etre connectes"
	return ""

func test_union_fusionne() -> String:
	var u: UnionFind = _c(5)
	if not u.union(0, 1):
		return "la premiere union devrait reussir"
	if u.union(0, 1):
		return "refusionner les memes groupes devrait echouer"
	if not u.connectes(0, 1):
		return "0 et 1 devraient etre connectes"
	if u.groupes() != 4:
		return "il devrait rester 4 groupes"
	return ""

func test_hors_bornes() -> String:
	var u: UnionFind = _c(3)
	if u.trouver(-1) != -1:
		return "trouver -1 devrait rendre -1"
	if u.trouver(3) != -1:
		return "trouver 3 sur 3 elements devrait rendre -1"
	if u.union(0, 9):
		return "union avec un element hors bornes devrait echouer"
	if u.connectes(0, 9):
		return "des elements hors bornes ne devraient pas etre connectes"
	return ""

func test_taille_groupe() -> String:
	var u: UnionFind = _c(6)
	u.union(0, 1)
	u.union(1, 2)
	if u.taille_groupe(0) != 3:
		return "le groupe de 0 devrait contenir 3 elements"
	if u.taille_groupe(2) != 3:
		return "le groupe de 2 devrait contenir 3 elements"
	if u.taille_groupe(5) != 1:
		return "un element isole devrait faire un groupe de 1"
	if u.taille_groupe(99) != 0:
		return "un element hors bornes devrait rendre 0"
	return ""

func test_chaine() -> String:
	var u: UnionFind = _c(10)
	for i: int in range(9):
		u.union(i, i + 1)
	if u.groupes() != 1:
		return "une chaine complete devrait faire 1 groupe"
	if u.taille_groupe(0) != 10:
		return "le groupe devrait contenir les 10 elements"
	if not u.connectes(0, 9):
		return "les deux bouts de la chaine devraient etre connectes"
	return ""

func test_redemarrer() -> String:
	var u: UnionFind = _c(4)
	u.union(0, 1)
	u.redemarrer(4)
	if u.groupes() != 4:
		return "apres redemarrage les 4 groupes devraient revenir"
	if u.connectes(0, 1):
		return "apres redemarrage 0 et 1 ne devraient plus etre connectes"
	return ""

func test_zero_element() -> String:
	var u: UnionFind = _c(0)
	if u.groupes() != 0:
		return "aucun element devrait faire 0 groupe"
	if u.trouver(0) != -1:
		return "trouver sur un ensemble vide devrait rendre -1"
	return ""

func test_plafond() -> String:
	var u: UnionFind = _c(500000)
	if u.elements() != 100000:
		return "le plafond de 100000 elements devrait etre applique"
	return ""

func test_rapport() -> String:
	var u: UnionFind = _c(3)
	u.union(0, 1)
	if str(u.rapport()).find("2 groupe") < 0:
		return "le rapport devrait annoncer 2 groupes"
	return ""