extends RefCounted

func _grille() -> SpatialGrid:
	var g: SpatialGrid = SpatialGrid.new(10.0, 64)
	return g

func test_instantane_aller_retour() -> String:
	var s: SpatialGrid = _grille()
	var aj: Dictionary = s.ajouter(10.0, 10.0)
	var id: int = int(aj.get("id", -1))
	var snap: Dictionary = s.vers_dico()
	s.ajouter(20.0, 20.0)
	if not s.charger_dico(snap):
		return "la restauration devrait reussir"
	if s.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if s.compte != 1 or s.position_de(id) != Vector2(10.0, 10.0):
		return "la seule entite devrait etre restoree"
	return ""
func test_ajouter_et_proches() -> String:
	var g: SpatialGrid = _grille()
	g.ajouter(5.0, 5.0)
	g.ajouter(50.0, 50.0)
	var r: PackedInt64Array = g.proches(6.0, 6.0, 3.0)
	if r.size() != 1:
		return "un seul voisin devrait etre trouve a portee 3"
	if int(r[0]) != 0:
		return "le voisin trouve devrait etre l entite 0"
	return ""

func test_hors_grille() -> String:
	var g: SpatialGrid = _grille()
	if bool(g.ajouter(-5.0, 5.0).get("ok", true)):
		return "une position negative devrait etre refusee"
	if bool(g.ajouter(1000.0, 5.0).get("ok", true)):
		return "une position hors grille devrait etre refusee"
	return ""

func test_deplacement_changement_cellule() -> String:
	var g: SpatialGrid = _grille()
	var id: int = int(g.ajouter(5.0, 5.0).get("id", -1))
	if not g.deplacer(id, 55.0, 55.0):
		return "le deplacement devrait reussir"
	var r: PackedInt64Array = g.proches(56.0, 56.0, 2.0)
	if r.size() != 1:
		return "l entite deplacee devrait etre trouvee dans sa nouvelle cellule"
	if not g.deplacer(id, -1.0, 0.0):
		return "un deplacement hors grille devrait etre refuse"
	return ""

func test_retrait() -> String:
	var g: SpatialGrid = _grille()
	var id: int = int(g.ajouter(5.0, 5.0).get("id", -1))
	if not g.retirer(id):
		return "le retrait devrait reussir"
	if g.retirer(id):
		return "retirer deux fois devrait echouer"
	if g.proches(5.0, 5.0, 10.0).size() != 0:
		return "l entite retiree ne devrait plus etre trouvee"
	return ""

func test_rayon_zero() -> String:
	var g: SpatialGrid = _grille()
	g.ajouter(5.0, 5.0)
	if g.proches(5.0, 5.0, 0.0).size() != 1:
		return "le point exact devrait etre trouve a rayon 0"
	return ""

func test_rayon_large() -> String:
	var g: SpatialGrid = _grille()
	g.ajouter(5.0, 5.0)
	g.ajouter(15.0, 5.0)
	g.ajouter(95.0, 5.0)
	if g.proches(5.0, 5.0, 20.0).size() != 2:
		return "deux entites devraient etre trouvees a rayon 20"
	return ""

func test_position_de() -> String:
	var g: SpatialGrid = _grille()
	var id: int = int(g.ajouter(12.0, 34.0).get("id", -1))
	var p: Vector2 = g.position_de(id)
	if absf(p.x - 12.0) > 0.001 or absf(p.y - 34.0) > 0.001:
		return "la position rendue devrait correspondre"
	if g.position_de(999) != Vector2.ZERO:
		return "un identifiant inconnu devrait rendre le vecteur nul"
	return ""

func test_saturation_et_rapport() -> String:
	var g: SpatialGrid = SpatialGrid.new(10.0, 4)
	var poses: int = 0
	for i: int in range(6):
		if bool(g.ajouter(1.0 + float(i), 1.0).get("ok", false)):
			poses += 1
	if poses != 4:
		return "la capacite 4 devrait saturer a 4 entites"
	if str(g.rapport()).find("4 entite") < 0:
		return "le rapport devrait afficher 4 entites"
	return ""