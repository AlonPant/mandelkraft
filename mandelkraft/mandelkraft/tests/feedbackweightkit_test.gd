extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_confirme_monte(): echecs += 1
	if not test_infirme_descend(): echecs += 1
	if not test_bornes_poids(): echecs += 1
	if not test_pas_hors_bornes(): echecs += 1
	if not test_list_tri_decroissant(): echecs += 1
	if not test_decay(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FEEDBACKWEIGHTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FEEDBACKWEIGHTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_feedbackweightkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FeedbackWeight:
	return FeedbackWeight.new("user://t_feedbackweightkit/etat.json", Callable())

func test_confirme_monte() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_update", "texte": "a", "event": "confirme"})
	if int(r.get("poids", 0)) != FeedbackWeight.POIDS_DEFAUT + FeedbackWeight.PAS_DEFAUT:
		return false
	return true

func test_infirme_descend() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_update", "texte": "a", "event": "infirme"})
	if int(r.get("poids", 0)) != FeedbackWeight.POIDS_DEFAUT - FeedbackWeight.PAS_DEFAUT:
		return false
	return true

func test_bornes_poids() -> bool:
	var k: FeedbackWeight = _k()
	for i: int in range(20):
		k.run({"action": "feedbackweight_update", "texte": "a", "event": "infirme"})
	var l: Dictionary = k.lecons["l1"] as Dictionary
	if int(l.get("poids", -1)) != FeedbackWeight.POIDS_MIN:
		return false
	return true

func test_pas_hors_bornes() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_update", "texte": "a", "event": "confirme", "pas": 51})
	if bool(r.get("ok", true)):
		return false
	return true

func test_list_tri_decroissant() -> bool:
	var k: FeedbackWeight = _k()
	k.run({"action": "feedbackweight_update", "texte": "faible", "event": "infirme"})
	k.run({"action": "feedbackweight_update", "texte": "fort", "event": "confirme"})
	var r: Dictionary = k.run({"action": "feedbackweight_list"})
	var lignes: PackedStringArray = str(r.get("resultat", "")).split("\n")
	if lignes.size() != 2 or not lignes[0].contains("fort"):
		return false
	return true

func test_list_vide() -> bool:
	var k: FeedbackWeight = _k()
	var r: Dictionary = k.run({"action": "feedbackweight_list"})
	if not str(r.get("resultat", "")).contains("aucune lecon"):
		return false
	return true

func test_decay() -> bool:
	var k: FeedbackWeight = _k()
	k.run({"action": "feedbackweight_update", "texte": "a", "event": "confirme", "pas": 50})
	k.run({"action": "feedbackweight_decay", "facteur": 50})
	var l: Dictionary = k.lecons["l1"] as Dictionary
	if int(l.get("poids", -1)) != 50:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_feedbackweightkit/persist.json"
	var k1: FeedbackWeight = FeedbackWeight.new(chemin_etat, Callable())
	k1.run({"action": "feedbackweight_update", "texte": "p", "event": "confirme"})
	var k2: FeedbackWeight = FeedbackWeight.new(chemin_etat, Callable())
	if not k2.lecons.has("l1"):
		return false
	return true

func test_self_test() -> bool:
	var k: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "feedbackweight_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "feedbackweight_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "feedbackweight_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FeedbackWeight = FeedbackWeight.new("user://t_feedbackweightkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "feedbackweight_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "feedbackweight_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
