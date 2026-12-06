extends RefCounted

func _c() -> RationalTool:
	var t: RationalTool = RationalTool.new()
	return t

func test_fabriquer_reduit() -> String:
	var t: RationalTool = _c()
	var r: Dictionary = t.fabriquer(4, 8)
	if int(r["num"]) != 1 or int(r["den"]) != 2:
		return "4 sur 8 devrait se reduire en 1 sur 2"
	return ""

func test_signe() -> String:
	var t: RationalTool = _c()
	var r: Dictionary = t.fabriquer(1, -2)
	if int(r["num"]) != -1 or int(r["den"]) != 2:
		return "le signe devrait porter sur le numerateur"
	var r2: Dictionary = t.fabriquer(-1, -2)
	if int(r2["num"]) != 1 or int(r2["den"]) != 2:
		return "deux signes negatifs devraient s annuler"
	return ""

func test_denominateur_nul() -> String:
	var t: RationalTool = _c()
	if bool(t.fabriquer(1, 0)["ok"]):
		return "un denominateur nul devrait etre refuse"
	return ""

func test_ajouter() -> String:
	var t: RationalTool = _c()
	var a: Dictionary = t.fabriquer(1, 2)
	var b: Dictionary = t.fabriquer(1, 3)
	var r: Dictionary = t.ajouter(a, b)
	if int(r["num"]) != 5 or int(r["den"]) != 6:
		return "un demi plus un tiers devrait faire cinq sixiemes"
	return ""

func test_multiplier() -> String:
	var t: RationalTool = _c()
	var a: Dictionary = t.fabriquer(2, 3)
	var b: Dictionary = t.fabriquer(3, 4)
	var r: Dictionary = t.multiplier(a, b)
	if int(r["num"]) != 1 or int(r["den"]) != 2:
		return "deux tiers fois trois quarts devrait faire un demi"
	return ""

func test_comparer() -> String:
	var t: RationalTool = _c()
	var a: Dictionary = t.fabriquer(1, 2)
	var b: Dictionary = t.fabriquer(2, 3)
	if t.comparer(a, b) != -1:
		return "un demi devrait etre plus petit que deux tiers"
	if t.comparer(b, a) != 1:
		return "deux tiers devrait etre plus grand qu un demi"
	if t.comparer(a, t.fabriquer(2, 4)) != 0:
		return "un demi devrait egaler deux quarts"
	return ""

func test_vers_flottant() -> String:
	var t: RationalTool = _c()
	var r: Dictionary = t.fabriquer(1, 4)
	if absf(t.vers_flottant(r) - 0.25) > 0.0000001:
		return "un quart devrait valoir 0.25"
	return ""

func test_rendre() -> String:
	var t: RationalTool = _c()
	if t.rendre(t.fabriquer(3, 4)) != "3/4":
		return "le rendu attendu est 3/4"
	if t.rendre(t.fabriquer(5, 1)) != "5":
		return "le rendu attendu est 5"
	if t.rendre(t.fabriquer(-2, 4)) != "-1/2":
		return "le rendu attendu est -1/2"
	if t.rendre({"num": 1}) != "":
		return "une fraction incomplete devrait rendre une chaine vide"
	return ""

func test_rapport() -> String:
	var t: RationalTool = _c()
	if str(t.rapport()).find("fractions") < 0:
		return "le rapport devrait annoncer fractions"
	return ""