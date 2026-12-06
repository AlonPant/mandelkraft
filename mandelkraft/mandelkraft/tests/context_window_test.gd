extends RefCounted

func _w(taille: int) -> ContextWindow:
	var w: ContextWindow = ContextWindow.new(taille)
	return w

func test_instantane_aller_retour() -> String:
	var f: ContextWindow = _w(8)
	f.definir_tete("sys")
	f.ajouter("tour1")
	var snap: Dictionary = f.vers_dico()
	f.ajouter("tour2")
	if not f.charger_dico(snap):
		return "la restauration devrait reussir"
	if f.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if f.tours() != 1:
		return "un seul tour devrait etre restaure"
	return ""
func test_ajout_et_tours() -> String:
	var w: ContextWindow = _w(8)
	w.ajouter("tour un")
	w.ajouter("tour deux")
	if w.tours() != 2:
		return "2 tours devraient etre comptes"
	w.ajouter("   ")
	if w.tours() != 2:
		return "un tour vide devrait etre refuse"
	return ""

func test_ecrasement_plus_ancien() -> String:
	var w: ContextWindow = _w(4)
	for i: int in range(6):
		w.ajouter("tour " + str(i))
	if w.tours() != 4:
		return "l anneau devrait etre sature a 4"
	var s: Dictionary = w.stats()
	if int(s.get("ecartes", -1)) != 2:
		return "2 tours devraient avoir ete ecartes"
	return ""

func test_tete_preservee() -> String:
	var w: ContextWindow = _w(4)
	w.definir_tete("SYSTEME: regles du projet")
	w.ajouter("un")
	var r: Dictionary = w.construire(4096)
	var f: String = str(r.get("fenetre", ""))
	if not f.begins_with("SYSTEME: regles du projet"):
		return "la tete devrait ouvrir la fenetre"
	if f.find("un") < 0:
		return "le tour devrait suivre la tete"
	return ""

func test_budget_respecte() -> String:
	var w: ContextWindow = _w(8)
	w.definir_tete("TETE")
	for i: int in range(8):
		w.ajouter("ligne numero " + str(i) + " avec du contenu")
	var r: Dictionary = w.construire(120)
	if int(r.get("taille", 9999)) > 120:
		return "la fenetre devrait tenir dans le budget"
	var conserves: int = int(r.get("tours_conserves", -1))
	if conserves < 1:
		return "au moins un tour devrait etre conserve"
	if int(r.get("tours_ecartes", -1)) < 1:
		return "des tours devraient etre ecartes"
	return ""

func test_ordre_chronologique() -> String:
	var w: ContextWindow = _w(8)
	w.ajouter("AAA")
	w.ajouter("BBB")
	w.ajouter("CCC")
	var r: Dictionary = w.construire(4096)
	var f: String = str(r.get("fenetre", ""))
	if f.find("AAA") > f.find("BBB") or f.find("BBB") > f.find("CCC"):
		return "l ordre chronologique devrait etre retabli"
	return ""

func test_bornes_budget() -> String:
	var w: ContextWindow = _w(4)
	w.ajouter("x")
	var r: Dictionary = w.construire(10)
	if not bool(r.get("ok", false)):
		return "un budget trop petit devrait etre borne et non refuse"
	return ""

func test_reset() -> String:
	var w: ContextWindow = _w(4)
	w.ajouter("a")
	w.reset()
	if w.tours() != 0:
		return "apres reset l anneau devrait etre vide"
	if str(w.rapport()).find("0/4") < 0:
		return "le rapport devrait montrer l anneau vide"
	return ""

func test_tete_tronquee() -> String:
	var w: ContextWindow = _w(4)
	var grande: String = ""
	for i: int in range(600):
		grande += "x"
	w.definir_tete(grande)
	if w.construire(4096).get("ok", false) == false:
		return "la tete tronquee devrait rester utilisable"
	return ""