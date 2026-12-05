extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_deduplication(): echecs += 1
	if not test_court_non_deduplique(): echecs += 1
	if not test_gain(): echecs += 1
	if not test_charge_vide(): echecs += 1
	if not test_stats_vides(): echecs += 1
	if not test_stats_cumulees(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PAYLOADCOMPACTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PAYLOADCOMPACTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_payloadcompactkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> PayloadCompact:
	return PayloadCompact.new("user://t_payloadcompactkit/etat.json", Callable())

func test_deduplication() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test\nfin"})
	if not String(r.get("resultat", "")).contains("[repete]"):
		return false
	return true

func test_court_non_deduplique() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": "court\ncourt\nfin"})
	if String(r.get("resultat", "")).contains("[repete]"):
		return false
	return true

func test_gain() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test"})
	if int(r.get("gain", 0)) <= 0:
		return false
	return true

func test_charge_vide() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_pack", "charge": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_stats_vides() -> bool:
	var k: PayloadCompact = _k()
	var r: Dictionary = k.run({"action": "payloadcompact_stats"})
	if not String(r.get("resultat", "")).contains("aucun compactage"):
		return false
	return true

func test_stats_cumulees() -> bool:
	var k: PayloadCompact = _k()
	k.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test"})
	var r: Dictionary = k.run({"action": "payloadcompact_stats"})
	if not String(r.get("resultat", "")).contains("1 charge(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_payloadcompactkit/persist.json"
	var k1: PayloadCompact = PayloadCompact.new(chemin_etat, Callable())
	k1.run({"action": "payloadcompact_pack", "charge": "bloc repetition test\nbloc repetition test"})
	var k2: PayloadCompact = PayloadCompact.new(chemin_etat, Callable())
	if int(k2.octets_avant) == 0:
		return false
	return true

func test_self_test() -> bool:
	var k: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "payloadcompact_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "payloadcompact_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "payloadcompact_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: PayloadCompact = PayloadCompact.new("user://t_payloadcompactkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "payloadcompact_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "payloadcompact_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
