extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_proposition(): echecs += 1
	if not test_proposition_manquante(): echecs += 1
	if not test_ecart_oui(): echecs += 1
	if not test_ecart_non(): echecs += 1
	if not test_etape_inconnue(): echecs += 1
	if not test_rapport_ecarts(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTSHADOWKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTSHADOWKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentshadowkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentShadow:
	return AgentShadow.new("user://t_agentshadowkit/etat.json", Callable())

func test_proposition() -> bool:
	var k: AgentShadow = _k()
	var r: Dictionary = k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p"})
	if not String(r.get("resultat", "")).contains("e1"):
		return false
	return true

func test_proposition_manquante() -> bool:
	var k: AgentShadow = _k()
	var r: Dictionary = k.run({"action": "agentshadow_start", "etape": "e1", "proposition": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_ecart_oui() -> bool:
	var k: AgentShadow = _k()
	k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p1"})
	var r: Dictionary = k.run({"action": "agentshadow_report", "etape": "e1", "reel": "p2"})
	if not bool(r.get("ecart", true)):
		return false
	return true

func test_ecart_non() -> bool:
	var k: AgentShadow = _k()
	k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p"})
	var r: Dictionary = k.run({"action": "agentshadow_report", "etape": "e1", "reel": "p"})
	if bool(r.get("ecart", true)):
		return false
	return true

func test_etape_inconnue() -> bool:
	var k: AgentShadow = _k()
	var r: Dictionary = k.run({"action": "agentshadow_report", "etape": "zz", "reel": "x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport_ecarts() -> bool:
	var k: AgentShadow = _k()
	k.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p1"})
	k.run({"action": "agentshadow_report", "etape": "e1", "reel": "p2"})
	if not String(k.rapport()).contains("ecarts : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentshadowkit/persist.json"
	var k1: AgentShadow = AgentShadow.new(chemin_etat, Callable())
	k1.run({"action": "agentshadow_start", "etape": "e1", "proposition": "p"})
	var k2: AgentShadow = AgentShadow.new(chemin_etat, Callable())
	if not k2.propositions.has("e1"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentShadow = AgentShadow.new("user://t_agentshadowkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentShadow = AgentShadow.new("user://t_agentshadowkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentshadow_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentShadow = AgentShadow.new("user://t_agentshadowkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentshadow_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentshadow_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentShadow = AgentShadow.new("user://t_agentshadowkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentshadow_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentshadow_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
