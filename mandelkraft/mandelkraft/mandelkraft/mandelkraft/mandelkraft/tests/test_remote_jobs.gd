extends RefCounted

## tests du RemoteJobs : soumission synchrone (repli force), tag vide,
## callable invalide, vidage de file, plusieurs taches, resultat
## dictionnaire, dest transporte. aucun reseau, aucun pool (force_sync).

func _make_kit() -> RefCounted:
	var k: RefCounted = load("res://addons/mandelkrafter/ai/net/remote_jobs.gd").new()
	k.set("force_sync", true)
	return k

func _fabrique_chaine() -> String:
	return "valeur"

func _fabrique_dict() -> Dictionary:
	return {"a": 1}

func test_submit_sync() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("submit", "tache-a", Callable(self, "_fabrique_chaine"))
	if not bool(r.get("ok", false)):
		return "la soumission valide devrait aboutir : " + str(r.get("error", ""))
	if str(r.get("mode", "")) != "sync":
		return "sans pool (repli force), le mode devrait etre sync"
	if int(k.call("done_count")) != 1:
		return "un resultat devrait etre pret"
	var resultats: Array = k.call("take_results")
	var e: Dictionary = resultats[0]
	if str(e.get("tag", "")) != "tache-a" or str(e.get("resultat", "")) != "valeur":
		return "le resultat devrait porter le tag et la valeur"
	return ""

func test_tag_vide() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("submit", "  ", Callable(self, "_fabrique_chaine"))
	if bool(r.get("ok", true)):
		return "un tag vide devrait etre refuse"
	if not str(r.get("error", "")).contains("tag"):
		return "l erreur devrait nommer le tag"
	return ""

func test_callable_invalide() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("submit", "tache-b", Callable())
	if bool(r.get("ok", true)):
		return "un callable invalide devrait etre refuse"
	if not str(r.get("error", "")).contains("callable"):
		return "l erreur devrait nommer le callable"
	return ""

func test_take_results_vide() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "tache-c", Callable(self, "_fabrique_chaine"))
	k.call("take_results")
	if int(k.call("done_count")) != 0:
		return "la file devrait etre vide apres take_results"
	var second: Array = k.call("take_results")
	if second.size() != 0:
		return "un second take_results devrait rendre une liste vide"
	return ""

func test_plusieurs() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "un", Callable(self, "_fabrique_chaine"))
	k.call("submit", "deux", Callable(self, "_fabrique_chaine"))
	k.call("submit", "trois", Callable(self, "_fabrique_chaine"))
	var resultats: Array = k.call("take_results")
	if resultats.size() != 3:
		return "3 taches devraient rendre 3 resultats"
	if str(resultats[0].get("tag", "")) != "un" or str(resultats[2].get("tag", "")) != "trois":
		return "l ordre des resultats devrait etre conserve"
	return ""

func test_resultat_dictionnaire() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "dict", Callable(self, "_fabrique_dict"))
	var resultats: Array = k.call("take_results")
	var e: Dictionary = resultats[0]
	if (e.get("resultat", {}) as Dictionary).size() != 1:
		return "un resultat de type dictionnaire devrait etre conserve tel quel"
	return ""

func test_dest() -> String:
	var k: RefCounted = _make_kit()
	k.call("submit", "tache-d", Callable(self, "_fabrique_chaine"), 7)
	var resultats: Array = k.call("take_results")
	var e: Dictionary = resultats[0]
	if int(e.get("dest", 0)) != 7:
		return "le destinataire devrait etre transporte dans le resultat"
	return ""
