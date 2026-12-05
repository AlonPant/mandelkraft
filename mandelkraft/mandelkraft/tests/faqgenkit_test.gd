extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_entree(): echecs += 1
	if not test_frequence(): echecs += 1
	if not test_champs_manquants(): echecs += 1
	if not test_reponse_trop_longue(): echecs += 1
	if not test_reponse_courte(): echecs += 1
	if not test_taille_faq(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FAQGENKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FAQGENKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_faqgenkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FaqGen:
	return FaqGen.new("user://t_faqgenkit/etat.json", Callable())

func test_entree() -> bool:
	var k: FaqGen = _k()
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	if not String(r.get("resultat", "")).contains("Q: q"):
		return false
	return true

func test_frequence() -> bool:
	var k: FaqGen = _k()
	k.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "Q", "reponse": "r"})
	if not String(r.get("resultat", "")).contains("freq 2"):
		return false
	return true

func test_champs_manquants() -> bool:
	var k: FaqGen = _k()
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "", "reponse": "r"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reponse_trop_longue() -> bool:
	var k: FaqGen = _k()
	var gros: String = ""
	for i: int in range(250):
		gros += "x"
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "q", "reponse": gros})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reponse_courte() -> bool:
	var k: FaqGen = _k()
	var r: Dictionary = k.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	if bool(r.get("ok", true)) == false:
		return false
	return true

func test_taille_faq() -> bool:
	var k: FaqGen = _k()
	k.run({"action": "faqgen_build", "question": "q1", "reponse": "r"})
	k.run({"action": "faqgen_build", "question": "q2", "reponse": "r"})
	if not String(k.rapport()).contains("entrees : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_faqgenkit/persist.json"
	var k1: FaqGen = FaqGen.new(chemin_etat, Callable())
	k1.run({"action": "faqgen_build", "question": "q", "reponse": "r"})
	var k2: FaqGen = FaqGen.new(chemin_etat, Callable())
	if not k2.faq.has("q"):
		return false
	return true

func test_self_test() -> bool:
	var k: FaqGen = FaqGen.new("user://t_faqgenkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FaqGen = FaqGen.new("user://t_faqgenkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "faqgen_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: FaqGen = FaqGen.new("user://t_faqgenkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "faqgen_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "faqgen_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FaqGen = FaqGen.new("user://t_faqgenkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "faqgen_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "faqgen_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
