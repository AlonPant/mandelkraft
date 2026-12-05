extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_hote_liste(): echecs += 1
	if not test_hote_non_liste(): echecs += 1
	if not test_taille_trop_grande(): echecs += 1
	if not test_extraction_hote(): echecs += 1
	if not test_url_vide(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DOWNLOADGUARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DOWNLOADGUARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_downloadguardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DownloadGuard:
	return DownloadGuard.new("user://t_downloadguardkit/etat.json", Callable())

func test_hote_liste() -> bool:
	var k: DownloadGuard = _k()
	k.hotes["registry.ollama.ai"] = true
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": "https://registry.ollama.ai/x", "taille_mo": 10})
	if String(r.get("decision", "")) != "autorise":
		return false
	return true

func test_hote_non_liste() -> bool:
	var k: DownloadGuard = _k()
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": "https://autre.example/x", "taille_mo": 1})
	if String(r.get("decision", "")) != "refuse":
		return false
	return true

func test_taille_trop_grande() -> bool:
	var k: DownloadGuard = _k()
	k.hotes["registry.ollama.ai"] = true
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": "https://registry.ollama.ai/x", "taille_mo": TAILLE_DEFAUT_MO + 1})
	if String(r.get("decision", "")) != "refuse":
		return false
	return true

func test_extraction_hote() -> bool:
	var k: DownloadGuard = _k()
	if k._hote_de("https://registry.ollama.ai/library/llama") != "registry.ollama.ai":
		return false
	return true

func test_url_vide() -> bool:
	var k: DownloadGuard = _k()
	var r: Dictionary = k.run({"action": "downloadguard_check", "url": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_journal() -> bool:
	var k: DownloadGuard = _k()
	k.hotes["a.b"] = true
	k.run({"action": "downloadguard_check", "url": "https://a.b/x", "taille_mo": 1})
	if k.journal.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_downloadguardkit/persist.json"
	var k1: DownloadGuard = DownloadGuard.new(chemin_etat, Callable())
	k1.hotes["a.b"] = true
	k1.run({"action": "downloadguard_check", "url": "https://a.b/x", "taille_mo": 1})
	var k2: DownloadGuard = DownloadGuard.new(chemin_etat, Callable())
	if not k2.hotes.has("a.b") or k2.journal.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "downloadguard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "downloadguard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "downloadguard_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DownloadGuard = DownloadGuard.new("user://t_downloadguardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "downloadguard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "downloadguard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
