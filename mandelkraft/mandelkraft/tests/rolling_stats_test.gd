extends RefCounted

func _r(f: int = 64) -> RollingStats:
	var r: RollingStats = RollingStats.new(f)
	return r

func test_instantane_aller_retour() -> String:
	var r: RollingStats = _r(8)
	r.enregistrer(2.0)
	var snap: Dictionary = r.vers_dico()
	r.enregistrer(8.0)
	if not r.charger_dico(snap):
		return "la restauration devrait reussir"
	if r.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if absf(r.moyenne() - 2.0) > 0.0001:
		return "la moyenne devrait etre restauree"
	return ""
func test_moyenne() -> String:
	var r: RollingStats = _r()
	r.enregistrer(10.0)
	r.enregistrer(20.0)
	r.enregistrer(30.0)
	if absf(r.moyenne() - 20.0) > 0.0001:
		return "la moyenne devrait valoir 20"
	return ""

func test_ecart_type_connu() -> String:
	var r: RollingStats = _r(16)
	r.enregistrer(2.0)
	r.enregistrer(4.0)
	r.enregistrer(4.0)
	r.enregistrer(4.0)
	r.enregistrer(5.0)
	r.enregistrer(5.0)
	r.enregistrer(7.0)
	r.enregistrer(9.0)
	if absf(r.ecart_type() - 2.0) > 0.0001:
		return "l ecart-type attendu est 2"
	return ""

func test_fenetre_glissante() -> String:
	var r: RollingStats = _r(4)
	r.enregistrer(100.0)
	r.enregistrer(1.0)
	r.enregistrer(1.0)
	r.enregistrer(1.0)
	if r.count() != 4:
		return "la fenetre devrait etre pleine"
	r.enregistrer(1.0)
	if r.count() != 4:
		return "la fenetre devrait rester a 4"
	if r.max_v() != 1.0:
		return "le 100 devrait avoir ete ecrase"
	return ""

func test_min_max() -> String:
	var r: RollingStats = _r()
	r.enregistrer(3.0)
	r.enregistrer(-2.0)
	r.enregistrer(8.0)
	if r.min_v() != -2.0:
		return "le min devrait valoir -2"
	if r.max_v() != 8.0:
		return "le max devrait valoir 8"
	return ""

func test_vide() -> String:
	var r: RollingStats = _r()
	if r.moyenne() != 0.0 or r.ecart_type() != 0.0:
		return "un etat vide devrait rendre zero"
	if r.min_v() != 0.0 or r.max_v() != 0.0:
		return "un etat vide devrait rendre zero partout"
	return ""

func test_fenetre_bornee() -> String:
	var r: RollingStats = _r(5000)
	if r.fenetre() != RollingStats.MAX_FENETRE:
		return "la fenetre devrait etre bornee a 1024"
	var r2: RollingStats = _r(1)
	if r2.fenetre() != 2:
		return "la fenetre devrait etre bornee a 2"
	return ""

func test_vider() -> String:
	var r: RollingStats = _r()
	r.enregistrer(5.0)
	r.vider()
	if r.count() != 0:
		return "apres vidage la fenetre devrait etre vide"
	if str(r.rapport()).find("0/64") < 0:
		return "le rapport devrait montrer la fenetre vide"
	return ""

func test_rapport() -> String:
	var r: RollingStats = _r()
	r.enregistrer(4.0)
	r.enregistrer(6.0)
	if str(r.rapport()).find("moyenne 5") < 0:
		return "le rapport devrait donner la moyenne"
	return ""