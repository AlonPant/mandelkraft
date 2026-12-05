extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_conforme_universel(): echecs += 1
	if not test_champs_requis(): echecs += 1
	if not test_champ_requis_manquant(): echecs += 1
	if not test_non_conformite_enregistree(): echecs += 1
	if not test_domaine_manquant(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLRESULTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLRESULTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolresultkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolResult:
	return ToolResult.new("user://t_toolresultkit/etat.json", Callable())

func test_conforme_universel() -> bool:
	var k: ToolResult = _k()
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "d", "resultat": {"ok": true, "resultat": "x", "error": ""}})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_champs_requis() -> bool:
	var k: ToolResult = _k()
	k.normes["d"] = ["chemin"]
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "d", "resultat": {"ok": true, "resultat": "x", "error": "", "chemin": "/a"}})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_champ_requis_manquant() -> bool:
	var k: ToolResult = _k()
	k.normes["d"] = ["chemin"]
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "d", "resultat": {"ok": true, "resultat": "x", "error": ""}})
	if bool(r.get("conforme", true)) or not r.get("manquants", []).has("chemin"):
		return false
	return true

func test_non_conformite_enregistree() -> bool:
	var k: ToolResult = _k()
	k.run({"action": "toolresult_check", "domaine": "d", "resultat": {}})
	if k.non_conformites.size() != 1:
		return false
	return true

func test_domaine_manquant() -> bool:
	var k: ToolResult = _k()
	var r: Dictionary = k.run({"action": "toolresult_check", "domaine": "", "resultat": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: ToolResult = _k()
	k.run({"action": "toolresult_check", "domaine": "d", "resultat": {}})
	if not k.rapport().contains("non-conformites : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolresultkit/persist.json"
	var k1: ToolResult = ToolResult.new(chemin_etat, Callable())
	k1.run({"action": "toolresult_check", "domaine": "d", "resultat": {}})
	var k2: ToolResult = ToolResult.new(chemin_etat, Callable())
	if k2.non_conformites.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolResult = ToolResult.new("user://t_toolresultkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolResult = ToolResult.new("user://t_toolresultkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolresult_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolResult = ToolResult.new("user://t_toolresultkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolresult_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolresult_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolResult = ToolResult.new("user://t_toolresultkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolresult_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolresult_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
