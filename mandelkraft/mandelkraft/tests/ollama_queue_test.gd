extends RefCounted

func _q(capacite: int) -> OllamaQueue:
	var q: OllamaQueue = OllamaQueue.new(capacite)
	return q

func test_instantane_aller_retour() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("p1", "m1", 1)
	var snap: Dictionary = q.vers_dico()
	q.suivant()
	if not q.charger_dico(snap):
		return "la restauration devrait reussir"
	if q.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if q.en_file() != 1 or q.en_cours() != 0:
		return "la requete devrait etre restoree en file"
	return ""
func test_pousser_et_suivant() -> String:
	var q: OllamaQueue = _q(8)
	var r: Dictionary = q.pousser("bonjour", "m1", 1)
	if not bool(r.get("ok", false)):
		return "l inscription devrait reussir"
	var s: Dictionary = q.suivant()
	if not bool(s.get("ok", false)):
		return "la consommation devrait reussir"
	if str(s.get("prompt", "")) != "bonjour":
		return "le prompt consomme devrait etre bonjour"
	if str(s.get("modele", "")) != "m1":
		return "le modele consomme devrait etre m1"
	return ""

func test_priorite_puis_anciennete() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("a", "m", 1)
	q.pousser("b", "m", 0)
	q.pousser("c", "m", 2)
	q.pousser("d", "m", 0)
	var s: Dictionary = q.suivant()
	if str(s.get("prompt", "")) != "b":
		return "la priorite 0 la plus ancienne devrait sortir d abord"
	q.terminer(int(s.get("id", -1)))
	var s2: Dictionary = q.suivant()
	if str(s2.get("prompt", "")) != "d":
		return "la seconde priorite 0 devrait sortir ensuite"
	return ""

func test_prompt_vide_refuse() -> String:
	var q: OllamaQueue = _q(8)
	if bool(q.pousser("   ", "m", 1).get("ok", true)):
		return "un prompt vide devrait etre refuse"
	return ""

func test_saturation() -> String:
	var q: OllamaQueue = _q(4)
	for i: int in range(4):
		if not bool(q.pousser("p" + str(i), "m", 1).get("ok", false)):
			return "l inscription " + str(i) + " devrait reussir"
	if bool(q.pousser("px", "m", 1).get("ok", true)):
		return "la file saturee devrait refuser"
	if q.en_file() != 4:
		return "la file devrait compter 4 requetes en attente"
	return ""

func test_terminer_et_echec() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("a", "m", 1)
	var s: Dictionary = q.suivant()
	var id: int = int(s.get("id", -1))
	if not q.terminer(id):
		return "terminer devrait reussir sur une requete en cours"
	if q.terminer(id):
		return "terminer deux fois devrait echouer"
	q.pousser("b", "m", 1)
	var s2: Dictionary = q.suivant()
	if not q.echec(int(s2.get("id", -1))):
		return "echec devrait reussir sur une requete en cours"
	if int(q.traites) != 1 or int(q.echecs) != 1:
		return "les compteurs devraient valoir 1 et 1"
	return ""

func test_suivant_file_vide() -> String:
	var q: OllamaQueue = _q(8)
	if bool(q.suivant().get("ok", true)):
		return "consommer une file vide devrait echouer"
	q.pousser("a", "m", 1)
	var s: Dictionary = q.suivant()
	q.terminer(int(s.get("id", -1)))
	if bool(q.suivant().get("ok", true)):
		return "consommer une file videe devrait echouer"
	return ""

func test_slot_libere_reutilise() -> String:
	var q: OllamaQueue = _q(4)
	q.pousser("a", "m", 1)
	var s: Dictionary = q.suivant()
	var id: int = int(s.get("id", -1))
	q.terminer(id)
	var r: Dictionary = q.pousser("b", "m", 1)
	if int(r.get("id", -1)) != id:
		return "le slot libere devrait etre reutilise en premier"
	return ""

func test_vider_et_rapport() -> String:
	var q: OllamaQueue = _q(8)
	q.pousser("a", "m", 1)
	q.pousser("b", "m", 1)
	q.vider()
	if q.en_file() != 0:
		return "apres purge la file devrait etre vide"
	var r: String = q.rapport()
	if r.find("0 en attente") < 0:
		return "le rapport devrait afficher 0 en attente"
	return ""