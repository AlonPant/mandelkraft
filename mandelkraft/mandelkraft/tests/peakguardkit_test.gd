extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_lissage_par_tick(): echecs += 1
	if not test_report_non_urgente(): echecs += 1
	if not test_pic_evite(): echecs += 1
	if not test_cout_invalide(): echecs += 1
	if not test_nom_manquant(): echecs += 1
	if not test_set_budget(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PEAKGUARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PEAKGUARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_peakguardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> PeakGuard:
	return PeakGuard.new("user://t_peakguardkit/etat.json", Callable())

func test_lissage_par_tick() -> bool:
	var k: PeakGuard = _k()
	k.run({"action": "peakguard_set", "budget_tick": 100})
	k.run({"action": "peakguard_submit", "nom": "a", "cout": 60})
	k.run({"action": "peakguard_submit", "nom": "b", "cout": 60})
	var r: Dictionary = k.run({"action": "peakguard_tick"})
	if not bool(r.get("ok", false)):
		return false
	if int(r.get("consomme", -1)) != 60:
		return false
	if int(r.get("traitees", -1)) != 1:
		return false
	return true

func test_report_non_urgente() -> bool:
	var k: PeakGuard = _k()
	k.run({"action": "peakguard_set", "budget_tick": 100})
	k.run({"action": "peakguard_submit", "nom": "a", "cout": 60})
	k.run({"action": "peakguard_submit", "nom": "b", "cout": 60})
	k.run({"action": "peakguard_tick"})
	if k.file.size() != 1:
		return false
	return true

func test_pic_evite() -> bool:
	var k: PeakGuard = _k()
	k.run({"action": "peakguard_set", "budget_tick": 10})
	k.run({"action": "peakguard_submit", "nom": "a", "cout": 50})
	var avant: int = k.pics_evites
	k.run({"action": "peakguard_tick"})
	if k.pics_evites != avant + 1:
		return false
	return true

func test_cout_invalide() -> bool:
	var k: PeakGuard = _k()
	var r: Dictionary = k.run({"action": "peakguard_submit", "nom": "x", "cout": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_nom_manquant() -> bool:
	var k: PeakGuard = _k()
	var r: Dictionary = k.run({"action": "peakguard_submit", "nom": "", "cout": 5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_set_budget() -> bool:
	var k: PeakGuard = _k()
	var r: Dictionary = k.run({"action": "peakguard_set", "budget_tick": 5000})
	if not bool(r.get("ok", false)):
		return false
	if int(k.config.get("budget_tick", -1)) != 5000:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_peakguardkit/persist.json"
	var k1: PeakGuard = PeakGuard.new(chemin_etat, Callable())
	k1.run({"action": "peakguard_submit", "nom": "p", "cout": 5})
	var k2: PeakGuard = PeakGuard.new(chemin_etat, Callable())
	if k2.file.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: PeakGuard = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: PeakGuard = PeakGuard.new("user://t_peakguardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "peakguard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: PeakGuard = PeakGuard.new("user://t_peakguardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "peakguard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "peakguard_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: PeakGuard = PeakGuard.new("user://t_peakguardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "peakguard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "peakguard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
