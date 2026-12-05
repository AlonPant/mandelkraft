extends RefCounted
## tests de FsmFlat : construction, transitions valides et interdites,
## hors bornes, machine non construite, transitions mal formees, plafonds.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/fsm_flat.gd")
	g.reload()
	return g.new()

func test_construit_et_avance() -> String:
	var f: RefCounted = _fresh()
	var r: Dictionary = f.call("construit", 2, 2, [[0, 0, 1], [1, 1, 0]])
	if not bool(r.get("ok", false)):
		return "la construction devrait reussir : " + str(r)
	var a: Dictionary = f.call("avance", 0, 0)
	if not bool(a.get("ok", false)) or int(a.get("etat", -1)) != 1:
		return "la transition 0 -event 0 devrait mener a 1 : " + str(a)
	var b: Dictionary = f.call("avance", 1, 1)
	if int(b.get("etat", -1)) != 0:
		return "la transition 1 -event 1 devrait mener a 0 : " + str(b)
	return ""

func test_transition_interdite() -> String:
	var f: RefCounted = _fresh()
	f.call("construit", 2, 2, [[0, 0, 1]])
	var a: Dictionary = f.call("avance", 0, 1)
	if bool(a.get("ok", false)):
		return "une transition non declaree devrait etre interdite"
	if str(a.get("error", "")) != "transition interdite":
		return "l erreur devrait nommer la transition interdite : " + str(a)
	return ""

func test_hors_bornes() -> String:
	var f: RefCounted = _fresh()
	f.call("construit", 2, 2, [[0, 0, 1]])
	if bool(f.call("avance", 2, 0).get("ok", false)):
		return "un etat hors bornes devrait echouer"
	if bool(f.call("avance", 0, 5).get("ok", false)):
		return "un event hors bornes devrait echouer"
	if bool(f.call("avance", -1, 0).get("ok", false)):
		return "un etat negatif devrait echouer"
	return ""

func test_machine_non_construite() -> String:
	var f: RefCounted = _fresh()
	var a: Dictionary = f.call("avance", 0, 0)
	if bool(a.get("ok", false)):
		return "avance sur machine non construite devrait echouer"
	if str(a.get("error", "")) != "machine non construite":
		return "l erreur devrait nommer la machine non construite : " + str(a)
	return ""

func test_transition_mal_formee() -> String:
	var f: RefCounted = _fresh()
	if bool(f.call("construit", 2, 2, [[0, 0]]).get("ok", false)):
		return "une transition a 2 elements devrait etre refusee"
	if bool(f.call("construit", 2, 2, [[0, 0, 9]]).get("ok", false)):
		return "une cible hors bornes devrait etre refusee"
	if int(f.call("nb_etats")) != 0:
		return "un echec de construction devrait laisser la machine vide"
	return ""

func test_plafonds() -> String:
	var f: RefCounted = _fresh()
	if bool(f.call("construit", 257, 2, []).get("ok", false)):
		return "257 etats devraient etre refuses"
	if bool(f.call("construit", 2, 65, []).get("ok", false)):
		return "65 events devraient etre refuses"
	if bool(f.call("construit", 0, 2, []).get("ok", false)):
		return "zero etat devrait etre refuse"
	return ""

func test_reconstruction() -> String:
	var f: RefCounted = _fresh()
	f.call("construit", 2, 2, [[0, 0, 1]])
	f.call("construit", 3, 2, [[0, 0, 2]])
	if int(f.call("nb_etats")) != 3:
		return "la reconstruction devrait remplacer la machine"
	if int(f.call("avance", 0, 0).get("etat", -1)) != 2:
		return "la nouvelle table devrait faire foi"
	return ""
