extends RefCounted

func _p() -> PhysSolver:
	var p: PhysSolver = PhysSolver.new()
	return p

func test_instantane_aller_retour() -> String:
	var p: PhysSolver = _p()
	p.ajouter_corps(Vector2(0.0, 0.0), 1.0, 1.0)
	var snap: Dictionary = p.vers_dico()
	p.ajouter_corps(Vector2(5.0, 0.0), 1.0, 1.0)
	if not p.charger_dico(snap):
		return "la restauration devrait reussir"
	if p.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if p.nb_corps() != 1:
		return "un seul corps devrait etre restaure"
	return ""
func test_ajout_corps() -> String:
	var p: PhysSolver = _p()
	var idx: int = p.ajouter_corps(Vector2(0, 0), 10.0, 1.0)
	if idx != 0:
		return "le premier corps devrait avoir l index 0"
	if p.ajouter_corps(Vector2(0, 0), -1.0, 1.0) != -1:
		return "un rayon negatif devrait etre refuse"
	if p.nb_corps() != 1:
		return "1 corps devrait etre compte"
	return ""

func test_chute_libre_deterministe() -> String:
	var p: PhysSolver = _p()
	p.definir_gravite(Vector2(0, 100))
	p.ajouter_corps(Vector2(0, 0), 1.0, 1.0)
	p.pas(0.1)
	var y1: float = p.position(0).y
	p.reset()
	p.ajouter_corps(Vector2(0, 0), 1.0, 1.0)
	p.pas(0.1)
	if absf(p.position(0).y - y1) > 0.0001:
		return "le pas devrait etre deterministe"
	if y1 <= 0.0:
		return "le corps devrait tomber"
	return ""

func test_statique_immobile() -> String:
	var p: PhysSolver = _p()
	p.definir_gravite(Vector2(0, 100))
	p.ajouter_corps(Vector2(0, 0), 5.0, 0.0)
	p.pas(0.1)
	if p.position(0) != Vector2.ZERO:
		return "un corps statique devrait rester immobile"
	return ""

func test_collision_impulsion() -> String:
	var p: PhysSolver = _p()
	p.definir_gravite(Vector2.ZERO)
	p.definir_restitution(1.0)
	p.ajouter_corps(Vector2(0, 0), 2.0, 1.0, Vector2(10, 0))
	p.ajouter_corps(Vector2(10, 0), 2.0, 1.0, Vector2(-10, 0))
	p.pas(0.1)
	var v0: Vector2 = p.vitesse(0)
	var v1: Vector2 = p.vitesse(1)
	if v0.x >= 0.0:
		return "le corps 0 devrait rebondir vers la gauche"
	if v1.x <= 0.0:
		return "le corps 1 devrait rebondir vers la droite"
	if p.collisions() < 1:
		return "une collision devrait etre comptee"
	return ""

func test_separation_penetration() -> String:
	var p: PhysSolver = _p()
	p.definir_gravite(Vector2.ZERO)
	p.ajouter_corps(Vector2(0, 0), 5.0, 1.0)
	p.ajouter_corps(Vector2(2, 0), 5.0, 1.0)
	p.pas(0.01)
	var d: float = (p.position(1) - p.position(0)).length()
	if d < 10.0 - 0.001:
		return "les corps devraient etre separes apres resolution"
	return ""

func test_plafond_corps() -> String:
	var p: PhysSolver = PhysSolver.new(4)
	for i: int in range(6):
		p.ajouter_corps(Vector2.ZERO, 1.0, 1.0)
	if p.nb_corps() != 4:
		return "le plafond de 4 corps devrait tenir"
	return ""

func test_reset() -> String:
	var p: PhysSolver = _p()
	p.ajouter_corps(Vector2.ZERO, 1.0, 1.0)
	p.reset()
	if p.nb_corps() != 0:
		return "apres reset il ne devrait plus y avoir de corps"
	if str(p.rapport()).find("0 corps") < 0:
		return "le rapport devrait montrer zero corps"
	return ""

func test_rapport() -> String:
	var p: PhysSolver = _p()
	p.ajouter_corps(Vector2.ZERO, 1.0, 1.0)
	if str(p.rapport()).find("1 corps") < 0:
		return "le rapport devrait compter les corps"
	return ""