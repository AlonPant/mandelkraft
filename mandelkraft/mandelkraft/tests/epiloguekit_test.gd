extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_bilan_volet(): echecs += 1
	if not test_volet_en_cours(): echecs += 1
	if not test_volet_inconnu(): echecs += 1
	if not test_lecon(): echecs += 1
	if not test_sans_argument(): echecs += 1
	if not test_rapport_final(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[EPILOGUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[EPILOGUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_epiloguekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Epilogue:
	return Epilogue.new("user://t_epiloguekit/etat.json", Callable())

func test_bilan_volet() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "volet": "volet1", "livres": 100, "total": 100})
	if not String(r.get("resultat", "")).contains("volet1 : 100/100 COMPLETE"):
		return false
	return true

func test_volet_en_cours() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "volet": "volet2", "livres": 50, "total": 100})
	if not String(r.get("resultat", "")).contains("EN COURS"):
		return false
	return true

func test_volet_inconnu() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "volet": "volet9", "livres": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_lecon() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build", "lecon": "l"})
	if not String(r.get("resultat", "")).contains("lecon enregistree"):
		return false
	return true

func test_sans_argument() -> bool:
	var k: Epilogue = _k()
	var r: Dictionary = k.run({"action": "epilogue_build"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport_final() -> bool:
	var k: Epilogue = _k()
	for v: String in ["volet1", "volet2", "volet3", "volet4", "volet5"]:
		k.run({"action": "epilogue_build", "volet": v, "livres": 100, "total": 100})
	var texte: String = k.rapport()
	if not texte.contains("bilan des cinq volets") or not texte.contains("volet5 : 100/100"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_epiloguekit/persist.json"
	var k1: Epilogue = Epilogue.new(chemin_etat, Callable())
	k1.run({"action": "epilogue_build", "volet": "volet1", "livres": 100, "total": 100})
	var k2: Epilogue = Epilogue.new(chemin_etat, Callable())
	if not k2.bilans.has("volet1"):
		return false
	return true

func test_self_test() -> bool:
	var k: Epilogue = Epilogue.new("user://t_epiloguekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Epilogue = Epilogue.new("user://t_epiloguekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "epilogue_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Epilogue = Epilogue.new("user://t_epiloguekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "epilogue_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "epilogue_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Epilogue = Epilogue.new("user://t_epiloguekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "epilogue_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "epilogue_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
