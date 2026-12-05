extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_et_lookup(): echecs += 1
	if not test_messages(): echecs += 1
	if not test_code_inconnu(): echecs += 1
	if not test_champ_manquant(): echecs += 1
	if not test_champs_optionnels_vides(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLERRORCODEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLERRORCODEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolerrorcodekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolErrorCode:
	return ToolErrorCode.new("user://t_toolerrorcodekit/etat.json", Callable())

func test_add_et_lookup() -> bool:
	var k: ToolErrorCode = _k()
	k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E1", "message_fr": "fr", "message_en": "en", "remede": "r"})
	var r: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E1"})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_messages() -> bool:
	var k: ToolErrorCode = _k()
	k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E1", "message_fr": "probleme", "message_en": "issue", "remede": "corriger"})
	var r: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E1"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("probleme") or not texte.contains("issue") or not texte.contains("corriger"):
		return false
	return true

func test_code_inconnu() -> bool:
	var k: ToolErrorCode = _k()
	var r: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E99"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_champ_manquant() -> bool:
	var k: ToolErrorCode = _k()
	var r: Dictionary = k.run({"action": "toolerrorcode_add", "tool": "", "code": "E1"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_champs_optionnels_vides() -> bool:
	var k: ToolErrorCode = _k()
	var r: Dictionary = k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E2"})
	if not bool(r.get("ok", false)):
		return false
	var l: Dictionary = k.run({"action": "toolerrorcode_lookup", "tool": "t", "code": "E2"})
	if not String(l.get("resultat", "")).contains("fr : "):
		return false
	return true

func test_rapport() -> bool:
	var k: ToolErrorCode = _k()
	k.run({"action": "toolerrorcode_add", "tool": "t", "code": "E1"})
	if not k.rapport().contains("codes : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolerrorcodekit/persist.json"
	var k1: ToolErrorCode = ToolErrorCode.new(chemin_etat, Callable())
	k1.run({"action": "toolerrorcode_add", "tool": "t", "code": "E5", "message_fr": "m"})
	var k2: ToolErrorCode = ToolErrorCode.new(chemin_etat, Callable())
	if not k2.codes.has("t:E5"):
		return false
	return true

func test_self_test() -> bool:
	var k: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolerrorcode_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolerrorcode_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolerrorcode_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolErrorCode = ToolErrorCode.new("user://t_toolerrorcodekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolerrorcode_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolerrorcode_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
