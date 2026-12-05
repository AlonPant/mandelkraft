extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_signcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_signcheck_make() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/signcheck_make.json")
	var r: Dictionary = k.run({"contenu": "fichier1 fichier2", "action": "signcheck_make"})
	if not bool(r.get("ok", false)): return "signcheck_make : " + String(r.get("error", ""))
	return ""
func test_signcheck_verify() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/signcheck_verify.json")
	k.run({"contenu": "fichier1 fichier2"})
	var r: Dictionary = k.run({"contenu": "fichier1 fichier2", "action": "signcheck_verify"})
	if not bool(r.get("ok", false)): return "signcheck_verify : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SignCheck = SignCheck.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SignCheck = SignCheck.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SignCheck = SignCheck.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SignCheck = SignCheck.new("user://t_signcheckkit/stats.json")
	k.run({"contenu": "fichier1 fichier2", "action": "signcheck_make"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_signcheckkit/persist.json"
	var k1: SignCheck = SignCheck.new(chemin)
	var r: Dictionary = k1.run({"contenu": "fichier1 fichier2", "action": "signcheck_make"})
	if not bool(r.get("ok", false)): return "persistence : signcheck_make en echec : " + String(r.get("error", ""))
	var k2: SignCheck = SignCheck.new(chemin)
	if not (bool(k2.config.has("manifeste"))):
		return "persistence : etat perdu apres rechargement"
	return ""
