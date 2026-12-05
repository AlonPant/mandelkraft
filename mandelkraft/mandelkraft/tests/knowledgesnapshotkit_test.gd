extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_make(): echecs += 1
	if not test_empreinte_deterministe(): echecs += 1
	if not test_nom_manquant(): echecs += 1
	if not test_diff_ajout(): echecs += 1
	if not test_diff_retrait(): echecs += 1
	if not test_diff_inconnu(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[KNOWLEDGESNAPSHOTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[KNOWLEDGESNAPSHOTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_knowledgesnapshotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> KnowledgeSnapshot:
	return KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/etat.json", Callable())

func test_make() -> bool:
	var k: KnowledgeSnapshot = _k()
	var r: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "s", "savoirs": ["a"]})
	if not String(r.get("resultat", "")).contains("1 savoirs"):
		return false
	return true

func test_empreinte_deterministe() -> bool:
	var k: KnowledgeSnapshot = _k()
	var r1: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a", "b"]})
	var r2: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "s2", "savoirs": ["a", "b"]})
	if String(r1.get("empreinte", "")) != String(r2.get("empreinte", "")):
		return false
	return true

func test_nom_manquant() -> bool:
	var k: KnowledgeSnapshot = _k()
	var r: Dictionary = k.run({"action": "knowledgesnapshot_make", "nom": "", "savoirs": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_diff_ajout() -> bool:
	var k: KnowledgeSnapshot = _k()
	k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a"]})
	k.run({"action": "knowledgesnapshot_make", "nom": "s2", "savoirs": ["a", "b"]})
	var r: Dictionary = k.run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "s2"})
	if not String(r.get("resultat", "")).contains("ajouts : b") or not String(r.get("resultat", "")).contains("retraits : aucun"):
		return false
	return true

func test_diff_retrait() -> bool:
	var k: KnowledgeSnapshot = _k()
	k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": ["a", "b"]})
	k.run({"action": "knowledgesnapshot_make", "nom": "s2", "savoirs": ["a"]})
	var r: Dictionary = k.run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "s2"})
	if not String(r.get("resultat", "")).contains("retraits : b"):
		return false
	return true

func test_diff_inconnu() -> bool:
	var k: KnowledgeSnapshot = _k()
	k.run({"action": "knowledgesnapshot_make", "nom": "s1", "savoirs": []})
	var r: Dictionary = k.run({"action": "knowledgesnapshot_diff", "avant": "s1", "apres": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_knowledgesnapshotkit/persist.json"
	var k1: KnowledgeSnapshot = KnowledgeSnapshot.new(chemin_etat, Callable())
	k1.run({"action": "knowledgesnapshot_make", "nom": "s", "savoirs": ["a"]})
	var k2: KnowledgeSnapshot = KnowledgeSnapshot.new(chemin_etat, Callable())
	if not k2.instantanes.has("s"):
		return false
	return true

func test_self_test() -> bool:
	var k: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "knowledgesnapshot_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "knowledgesnapshot_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "knowledgesnapshot_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: KnowledgeSnapshot = KnowledgeSnapshot.new("user://t_knowledgesnapshotkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "knowledgesnapshot_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "knowledgesnapshot_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
