extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_muette(): echecs += 1
	if not test_set_audible(): echecs += 1
	if not test_categorie_inconnue(): echecs += 1
	if not test_status(): echecs += 1
	if not test_essentiel_toujours(): echecs += 1
	if not test_restauration(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTQUIETKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTQUIETKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentquietkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentQuiet:
	return AgentQuiet.new("user://t_agentquietkit/etat.json", Callable())

func test_set_muette() -> bool:
	var k: AgentQuiet = _k()
	var r: Dictionary = k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	if not String(r.get("resultat", "")).contains("progres : muet"):
		return false
	return true

func test_set_audible() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	var r: Dictionary = k.run({"action": "agentquiet_set", "categorie": "progres", "muette": false})
	if not String(r.get("resultat", "")).contains("audible"):
		return false
	return true

func test_categorie_inconnue() -> bool:
	var k: AgentQuiet = _k()
	var r: Dictionary = k.run({"action": "agentquiet_set", "categorie": "x", "muette": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_status() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "details", "muette": true})
	var r: Dictionary = k.run({"action": "agentquiet_status"})
	if not String(r.get("resultat", "")).contains("muettes : 1/3"):
		return false
	return true

func test_essentiel_toujours() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	var r: Dictionary = k.run({"action": "agentquiet_status"})
	if not String(r.get("resultat", "")).contains("essentiel : toujours affiche"):
		return false
	return true

func test_restauration() -> bool:
	var k: AgentQuiet = _k()
	k.run({"action": "agentquiet_set", "categorie": "progres", "muette": true})
	k.run({"action": "agentquiet_set", "categorie": "details", "muette": true})
	k.run({"action": "agentquiet_set", "restaure": true})
	if k.muettes.size() != 0:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentquietkit/persist.json"
	var k1: AgentQuiet = AgentQuiet.new(chemin_etat, Callable())
	k1.run({"action": "agentquiet_set", "categorie": "rappels", "muette": true})
	var k2: AgentQuiet = AgentQuiet.new(chemin_etat, Callable())
	if not k2.muettes.has("rappels"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentquiet_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentquiet_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentquiet_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentQuiet = AgentQuiet.new("user://t_agentquietkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentquiet_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentquiet_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
