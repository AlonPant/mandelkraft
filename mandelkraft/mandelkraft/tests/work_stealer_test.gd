extends RefCounted

func _ws() -> WorkStealer:
	var w: WorkStealer = WorkStealer.new(3)
	return w

func test_instantane_aller_retour() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "t1")
	var snap: Dictionary = w.vers_dico()
	w.soumettre(0, "t2")
	if not w.charger_dico(snap):
		return "la restauration devrait reussir"
	if w.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if w.charges()[0] != 1:
		return "une seule tache devrait rester"
	return ""
func test_soumettre_et_consommer() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(0, "b")
	var t1: Dictionary = w.consommer(0)
	if str(t1.get("label", "")) != "a":
		return "la consommation devrait etre FIFO"
	var t2: Dictionary = w.consommer(0)
	if str(t2.get("label", "")) != "b":
		return "la seconde consommation devrait rendre b"
	return ""

func test_file_vide() -> String:
	var w: WorkStealer = _ws()
	if bool(w.consommer(0).get("ok", true)):
		return "consommer une file vide devrait echouer"
	return ""

func test_travailleur_inconnu() -> String:
	var w: WorkStealer = _ws()
	if bool(w.soumettre(9, "x").get("ok", true)):
		return "un travailleur inconnu devrait etre refuse"
	if bool(w.consommer(9).get("ok", true)):
		return "consommer un travailleur inconnu devrait echouer"
	return ""

func test_etiquette_vide_refusee() -> String:
	var w: WorkStealer = _ws()
	if bool(w.soumettre(0, "   ").get("ok", true)):
		return "une etiquette vide devrait etre refusee"
	return ""

func test_voler_reequilibre() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(0, "b")
	w.soumettre(0, "c")
	w.soumettre(1, "d")
	var v: Dictionary = w.voler()
	if not bool(v.get("ok", false)):
		return "le vol devrait reussir : " + str(v.get("erreur", ""))
	if int(v.get("de", -1)) != 0 or int(v.get("vers", -1)) != 1:
		return "le vol devrait aller du travailleur 0 vers le 1"
	var c: PackedInt64Array = w.charges()
	if int(c[0]) != 2 or int(c[1]) != 2:
		return "les charges devraient etre equilibrees apres le vol"
	return ""

func test_voler_deja_equilibre() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(1, "b")
	if bool(w.voler().get("ok", true)):
		return "un vol devrait etre refuse quand les charges sont equilibrees"
	return ""

func test_slot_libere_reutilise() -> String:
	var w: WorkStealer = _ws()
	var t: Dictionary = w.soumettre(0, "a")
	w.consommer(0)
	var t2: Dictionary = w.soumettre(1, "b")
	if int(t2.get("id", -1)) != int(t.get("id", -2)):
		return "le slot libere devrait etre reutilise"
	return ""

func test_rapport() -> String:
	var w: WorkStealer = _ws()
	w.soumettre(0, "a")
	w.soumettre(2, "b")
	if str(w.rapport()).find("1/0/1") < 0:
		return "le rapport devrait afficher les charges 1/0/1"
	return ""