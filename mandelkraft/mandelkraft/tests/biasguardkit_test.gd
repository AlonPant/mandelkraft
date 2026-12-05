extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_saine(): echecs += 1
	if not test_trop_longue(): echecs += 1
	if not test_trop_confiance(): echecs += 1
	if not test_repetitive(): echecs += 1
	if not test_bilingue(): echecs += 1
	if not test_texte_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[BIASGUARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[BIASGUARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_biasguardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> BiasGuard:
	return BiasGuard.new("user://t_biasguardkit/etat.json", Callable())

func test_saine() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "voici le patch demande, teste et documente"})
	if (r.get("biais", []) as Array).size() != 0:
		return false
	return true

func test_trop_longue() -> bool:
	var k: BiasGuard = _k()
	var long: String = "x".repeat(LONGUEUR_MAX + 1)
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": long})
	if not String(r.get("resultat", "")).contains("trop longue"):
		return false
	return true

func test_trop_confiance() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "c est certainement corrige sans aucun doute"})
	if not String(r.get("resultat", "")).contains("trop confiante"):
		return false
	return true

func test_repetitive() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "erreur erreur erreur ailleurs"})
	if not String(r.get("resultat", "")).contains("repetitive"):
		return false
	return true

func test_bilingue() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": "le patch est done and the test is ok et le build passe"})
	if not String(r.get("resultat", "")).contains("bilingue melange"):
		return false
	return true

func test_texte_manquant() -> bool:
	var k: BiasGuard = _k()
	var r: Dictionary = k.run({"action": "biasguard_check", "texte": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_biasguardkit/persist.json"
	var k1: BiasGuard = BiasGuard.new(chemin_etat, Callable())
	k1.run({"action": "biasguard_check", "texte": "exemple simple"})
	var k2: BiasGuard = BiasGuard.new(chemin_etat, Callable())
	if k2.compteur != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: BiasGuard = BiasGuard.new("user://t_biasguardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: BiasGuard = BiasGuard.new("user://t_biasguardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "biasguard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: BiasGuard = BiasGuard.new("user://t_biasguardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "biasguard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "biasguard_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: BiasGuard = BiasGuard.new("user://t_biasguardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "biasguard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "biasguard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
