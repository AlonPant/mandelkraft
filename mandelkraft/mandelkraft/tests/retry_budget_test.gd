extends RefCounted
## tests headless de RetryBudget (horloge factaire injectable).
## aucun reseau, aucun thread.

var _tic: int = 1000

func _horloge_test() -> int:
	_tic += 1
	return _tic

func _avancer(secondes: int) -> void:
	_tic += secondes

func _rb() -> RefCounted:
	var rb: RefCounted = load("res://addons/mandelkrafter/ai/net/retry_budget.gd").new()
	rb.call("set_horloge", Callable(self, "_horloge_test"))
	return rb

func test_puiser_jusqua_vide() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 4)
	for i: int in range(4):
		if not bool(rb.call("try_take", 1)):
			return "le jeton " + str(i) + " devrait etre disponible"
	if bool(rb.call("try_take", 1)):
		return "le budget vide ne devrait plus preter"
	if int(rb.call("disponible")) != 0:
		return "budget vide attendu"
	return ""

func test_refund() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 2)
	rb.call("try_take", 2)
	if bool(rb.call("try_take", 1)):
		return "budget vide attendu avant refund"
	rb.call("refund", 1)
	if not bool(rb.call("try_take", 1)):
		return "le jeton rendu devrait etre repris"
	return ""

func test_refund_plafonne() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 3)
	rb.call("try_take", 1)
	rb.call("refund", 10)
	if int(rb.call("disponible")) != 3:
		return "le refund ne devrait pas depasser la capacite"
	return ""

func test_remplissage_temporel() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 8)
	rb.call("set_remplissage", 2.0)
	rb.call("try_take", 8)
	if bool(rb.call("try_take", 1)):
		return "budget vide attendu"
	_avancer(2)
	if not bool(rb.call("try_take", 1)):
		return "2 secondes a 2 jetons/s devraient rendre 4 jetons (1 requis)"
	return ""

func test_gardes() -> String:
	var rb: RefCounted = _rb()
	if bool(rb.call("try_take", 0)):
		return "try_take(0) devrait refuser"
	if bool(rb.call("try_take", -1)):
		return "try_take(-1) devrait refuser"
	rb.call("set_capacite", 100)
	if int(rb.call("disponible")) > 64:
		return "la capacite devrait etre plafonnee a 64"
	return ""

func test_attendre_suggeree() -> String:
	var rb: RefCounted = _rb()
	rb.call("set_capacite", 2)
	rb.call("set_remplissage", 1.0)
	rb.call("try_take", 2)
	var att: float = float(rb.call("attendre_suggeree"))
	if att < 0.5 or att > 1.5:
		return "attente d environ 1 s attendue, obtenu : " + str(att)
	rb.call("refund", 1)
	if float(rb.call("attendre_suggeree")) != 0.0:
		return "attente nulle attendue avec un jeton disponible"
	return ""

func test_capacite_par_defaut() -> String:
	var rb: RefCounted = _rb()
	if int(rb.call("disponible")) != 8:
		return "8 jetons attendus par defaut"
	return ""
