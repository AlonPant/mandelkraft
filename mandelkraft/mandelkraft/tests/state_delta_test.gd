extends RefCounted

func _sd() -> StateDelta:
	var s: StateDelta = StateDelta.new()
	return s

func test_appliquer_inverse() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var b: Dictionary = {"x": 1.0, "z": 3.0}
	var d: Dictionary = s.delta(a, b)
	var c: Dictionary = s.appliquer(a, d)
	if c != b:
		return "le delta devrait mener de a a b"
	var inv: Dictionary = s.appliquer_inverse(a, d)
	if inv != a:
		return "l inverse du delta devrait rendre a"
	return ""
func test_etat_identique_delta_vide() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var d: Dictionary = s.delta(a, a)
	if s.taille_delta(d) != 0:
		return "un etat identique devrait produire un delta vide"
	return ""

func test_modification_seule() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var b: Dictionary = {"x": 1.0, "y": 9.0}
	var d: Dictionary = s.delta(a, b)
	if s.taille_delta(d) != 1:
		return "seule la cle modifiee devrait etre transportee"
	var posees: Dictionary = d.get("posees", Dictionary())
	if absf(float(posees.get("y", 0.0)) - 9.0) > 0.0001:
		return "le delta devrait porter la nouvelle valeur de y"
	return ""

func test_ajout_et_suppression() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0}
	var b: Dictionary = {"x": 1.0, "z": 3.0}
	var d: Dictionary = s.delta(a, b)
	var posees: Dictionary = d.get("posees", Dictionary())
	var retirees: Array = d.get("retirees", Array())
	if posees.size() != 1 or absf(float(posees.get("z", 0.0)) - 3.0) > 0.0001:
		return "z devrait etre ajoute"
	if s.taille_delta(d) != 1:
		return "le delta devrait transporter 1 changement"
	var c: Dictionary = {"x": 1.0}
	var d2: Dictionary = s.delta(b, c)
	if int(d2.get("retirees", Array()).size()) != 1:
		return "z devrait etre retire"
	return ""

func test_aller_retour_appliquer() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0, "z": 3.0}
	var b: Dictionary = {"x": 5.0, "y": 2.0, "w": 4.0}
	var d: Dictionary = s.delta(a, b)
	var r: Dictionary = s.appliquer(a, d)
	if absf(float(r.get("x", 0.0)) - 5.0) > 0.0001:
		return "x devrait valoir 5 apres application"
	if r.has("z"):
		return "z devrait etre supprime apres application"
	if absf(float(r.get("w", 0.0)) - 4.0) > 0.0001:
		return "w devrait etre ajoute"
	return ""

func test_source_non_modifiee() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0}
	var b: Dictionary = {"x": 2.0}
	var d: Dictionary = s.delta(a, b)
	s.appliquer(a, d)
	if absf(float(a.get("x", 0.0)) - 1.0) > 0.0001:
		return "l etat source ne devrait pas etre modifie"
	return ""

func test_instantane_normalise() -> String:
	var s: StateDelta = _sd()
	var e: Dictionary = s.instantane({"a": 3, "b": "2.5"})
	if absf(float(e.get("a", 0.0)) - 3.0) > 0.0001:
		return "un entier devrait etre normalise en flottant"
	if absf(float(e.get("b", 0.0)) - 2.5) > 0.0001:
		return "une chaine numerique devrait etre convertie"
	return ""

func test_empreinte_deterministe() -> String:
	var s: StateDelta = _sd()
	var e1: String = s.empreinte({"a": 1.0, "b": 2.0})
	var e2: String = s.empreinte({"b": 2.0, "a": 1.0})
	if e1 != e2:
		return "l empreinte devrait etre independante de l ordre des cles"
	var e3: String = s.empreinte({"a": 1.0, "b": 3.0})
	if e1 == e3:
		return "un etat different devrait avoir une empreinte differente"
	return ""

func test_rapport() -> String:
	var s: StateDelta = _sd()
	var a: Dictionary = {"x": 1.0, "y": 2.0}
	var b: Dictionary = {"x": 2.0}
	var r: String = s.rapport(a, b)
	if r.find("1 posee") < 0 or r.find("1 retiree") < 0:
		return "le rapport devrait compter 1 posee et 1 retiree"
	return ""