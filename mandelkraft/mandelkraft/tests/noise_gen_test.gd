extends RefCounted

func test_instantane_aller_retour() -> String:
	var g: NoiseGen = NoiseGen.new(42)
	var snap: Dictionary = g.vers_dico()
	var v1: int = g.entier(1000)
	if not g.charger_dico(snap):
		return "la restauration devrait reussir"
	if g.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if g.entier(1000) != v1:
		return "la sequence devrait reprendre exactement"
	return ""
func test_determinisme_sequence() -> String:
	var a: NoiseGen = NoiseGen.new(42)
	var b: NoiseGen = NoiseGen.new(42)
	for i: int in range(10):
		if a.entier(1000) != b.entier(1000):
			return "deux instances de meme graine devraient produire la meme sequence"
	return ""

func test_graines_differentes() -> String:
	var a: NoiseGen = NoiseGen.new(1)
	var b: NoiseGen = NoiseGen.new(2)
	var diff: bool = false
	for i: int in range(20):
		if a.entier(1000000) != b.entier(1000000):
			diff = true
			break
	if not diff:
		return "deux graines differentes devraient diverger"
	return ""

func test_entier_borne() -> String:
	var g: NoiseGen = NoiseGen.new(7)
	for i: int in range(200):
		var v: int = g.entier(10)
		if v < 0 or v >= 10:
			return "entier hors bornes [0, 10["
	return ""

func test_flottant_borne() -> String:
	var g: NoiseGen = NoiseGen.new(11)
	for i: int in range(200):
		var v: float = g.flottant()
		if v < 0.0 or v >= 1.0:
			return "flottant hors bornes [0, 1["
	return ""

func test_choix() -> String:
	var g: NoiseGen = NoiseGen.new(3)
	var liste: Array = ["a", "b", "c"]
	var v: Variant = g.choix(liste)
	if v == null:
		return "le choix devrait rendre un element"
	if not liste.has(v):
		return "le choix devrait rendre un element de la liste"
	if g.choix([]) != null:
		return "le choix d une liste vide devrait rendre null"
	return ""

func test_bruit_continu() -> String:
	var g: NoiseGen = NoiseGen.new(5)
	var prec: float = g.bruit_1d(0.0)
	for i: int in range(1, 100):
		var v: float = g.bruit_1d(float(i) * 0.1)
		if absf(v - prec) > 0.35:
			return "le bruit 1D devrait etre continu entre deux echantillons proches"
		prec = v
	return ""

func test_bruit_2d_borne() -> String:
	var g: NoiseGen = NoiseGen.new(9)
	for i: int in range(50):
		var v: float = g.bruit_2d(float(i) * 0.37, float(i) * 0.11)
		if v < 0.0 or v >= 1.0:
			return "bruit 2D hors bornes [0, 1["
	return ""

func test_fbm_borne() -> String:
	var g: NoiseGen = NoiseGen.new(13)
	for i: int in range(50):
		var v: float = g.fbm_2d(float(i) * 0.21, float(i) * 0.53, 5)
		if v < 0.0 or v >= 1.0:
			return "fbm hors bornes [0, 1["
	var a: NoiseGen = NoiseGen.new(13)
	var b: NoiseGen = NoiseGen.new(13)
	if absf(a.fbm_2d(1.5, 2.5, 4) - b.fbm_2d(1.5, 2.5, 4)) > 0.0001:
		return "le fbm devrait etre deterministe par graine"
	return ""