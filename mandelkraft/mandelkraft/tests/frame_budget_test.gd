extends RefCounted

func _f() -> FrameBudget:
	var f: FrameBudget = FrameBudget.new(16)
	return f

func test_instantane_aller_retour() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	var snap: Dictionary = f.vers_dico()
	f.enregistrer(50.0)
	if not f.charger_dico(snap):
		return "la restauration devrait reussir"
	if f.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if absf(f.moyenne() - 10.0) > 0.0001:
		return "la moyenne devrait etre restauree"
	return ""
func test_enregistrer_retour() -> String:
	var f: FrameBudget = _f()
	if bool(f.enregistrer(10.0)):
		return "10 ms sous budget de 16.6 ne devrait pas depasser"
	if not bool(f.enregistrer(50.0)):
		return "50 ms au-dela du budget devrait depasser"
	return ""

func test_moyenne() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	f.enregistrer(20.0)
	if absf(f.moyenne() - 15.0) > 0.0001:
		return "la moyenne devrait valoir 15"
	return ""

func test_pire() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	f.enregistrer(40.0)
	f.enregistrer(20.0)
	if absf(f.pire() - 40.0) > 0.0001:
		return "la pire duree devrait valoir 40"
	return ""

func test_budget_borne() -> String:
	var f: FrameBudget = _f()
	f.definir_budget(5000.0)
	if absf(f.budget() - 1000.0) > 0.0001:
		return "le budget devrait etre borne a 1000 ms"
	f.definir_budget(0.1)
	if absf(f.budget() - 1.0) > 0.0001:
		return "le budget devrait etre borne a 1 ms"
	return ""

func test_anneau_ecrase() -> String:
	var f: FrameBudget = FrameBudget.new(8)
	for i: int in range(12):
		f.enregistrer(float(i))
	if f.echantillons() != 8:
		return "l anneau devrait etre sature a 8"
	if absf(f.pire() - 11.0) > 0.0001:
		return "la pire duree devrait venir des derniers echantillons"
	return ""

func test_taux_et_sain() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(10.0)
	f.enregistrer(10.0)
	f.enregistrer(10.0)
	f.enregistrer(10.0)
	if not bool(f.sain()):
		return "zero depassement devrait etre sain"
	f.enregistrer(900.0)
	if absf(f.taux_depassement() - 0.2) > 0.0001:
		return "1 depassement sur 5 devrait faire 20 pourcent"
	if bool(f.sain()):
		return "20 pourcent de depassements ne devrait pas etre sain"
	return ""

func test_reset() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(50.0)
	f.reset()
	if f.echantillons() != 0:
		return "apres reset l anneau devrait etre vide"
	if f.taux_depassement() != 0.0:
		return "apres reset le taux devrait etre zero"
	return ""

func test_rapport() -> String:
	var f: FrameBudget = _f()
	f.enregistrer(5.0)
	if str(f.rapport()).find("sain true") < 0:
		return "le rapport devrait donner le verdict sain"
	return ""