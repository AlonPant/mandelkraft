extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_et_check(): echecs += 1
	if not test_check_sans_match(): echecs += 1
	if not test_versionnement(): echecs += 1
	if not test_domaine_vide(): echecs += 1
	if not test_remove(): echecs += 1
	if not test_journal_application(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[POLICYKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[POLICYKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_policykit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Policy:
	return Policy.new("user://t_policykit/etat.json", Callable())

func test_add_et_check() -> bool:
	var k: Policy = _k()
	k.run({"action": "policy_add", "domaine": "ecriture", "condition": "gros", "action_cible": "demander"})
	var r: Dictionary = k.run({"action": "policy_check", "domaine": "ecriture", "decision": "patch gros fichier"})
	if str(r.get("action", "")) != "demander":
		return false
	return true

func test_check_sans_match() -> bool:
	var k: Policy = _k()
	k.run({"action": "policy_add", "domaine": "ecriture", "condition": "gros", "action_cible": "demander"})
	var r: Dictionary = k.run({"action": "policy_check", "domaine": "ecriture", "decision": "petit fichier"})
	if not str(r.get("resultat", "")).contains("aucune politique"):
		return false
	return true

func test_versionnement() -> bool:
	var k: Policy = _k()
	k.run({"action": "policy_add", "domaine": "d", "condition": "c", "action_cible": "a1"})
	var r: Dictionary = k.run({"action": "policy_add", "domaine": "d", "condition": "c", "action_cible": "a2"})
	if not str(r.get("resultat", "")).contains("v2"):
		return false
	return true

func test_domaine_vide() -> bool:
	var k: Policy = _k()
	var r: Dictionary = k.run({"action": "policy_add", "domaine": "", "condition": "c", "action_cible": "a"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_liste_filtre() -> bool:
	var k: Policy = _k()
	k.run({"action": "policy_add", "domaine": "a", "condition": "c1", "action_cible": "x"})
	k.run({"action": "policy_add", "domaine": "b", "condition": "c2", "action_cible": "y"})
	var r: Dictionary = k.run({"action": "policy_list", "domaine": "b"})
	if not str(r.get("resultat", "")).contains("b:c2"):
		return false
	if str(r.get("resultat", "")).contains("a:c1"):
		return false
	return true

func test_remove() -> bool:
	var k: Policy = _k()
	k.run({"action": "policy_add", "domaine": "d", "condition": "c", "action_cible": "a"})
	var r1: Dictionary = k.run({"action": "policy_remove", "cle": "d:c"})
	if not bool(r1.get("ok", false)):
		return false
	var r2: Dictionary = k.run({"action": "policy_remove", "cle": "d:c"})
	if bool(r2.get("ok", true)):
		return false
	return true

func test_journal_application() -> bool:
	var k: Policy = _k()
	k.run({"action": "policy_add", "domaine": "d", "condition": "c", "action_cible": "a"})
	k.run({"action": "policy_check", "domaine": "d", "decision": "texte c"})
	if k.applications.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_policykit/persist.json"
	var k1: Policy = Policy.new(chemin_etat, Callable())
	k1.run({"action": "policy_add", "domaine": "d", "condition": "c", "action_cible": "a"})
	var k2: Policy = Policy.new(chemin_etat, Callable())
	if not k2.politiques.has("d:c"):
		return false
	return true

func test_self_test() -> bool:
	var k: Policy = Policy.new("user://t_policykit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Policy = Policy.new("user://t_policykit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "policy_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: Policy = Policy.new("user://t_policykit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "policy_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "policy_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Policy = Policy.new("user://t_policykit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "policy_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "policy_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
