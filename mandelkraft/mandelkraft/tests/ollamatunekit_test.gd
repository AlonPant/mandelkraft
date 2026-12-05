extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_ollamatunekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_ollamatune_set() -> String:
	_wipe()
	var k: OllamaTune = OllamaTune.new("user://t_ollamatunekit/ollamatune_set.json")
	var r: Dictionary = k.run({"modele": "qwen", "num_thread": "4", "action": "ollamatune_set"})
	if not bool(r.get("ok", false)): return "ollamatune_set : " + String(r.get("error", ""))
	return ""
func test_ollamatune_show() -> String:
	_wipe()
	var k: OllamaTune = OllamaTune.new("user://t_ollamatunekit/ollamatune_show.json")
	var r: Dictionary = k.run({"modele": "qwen", "action": "ollamatune_show"})
	if not bool(r.get("ok", false)): return "ollamatune_show : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: OllamaTune = OllamaTune.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: OllamaTune = OllamaTune.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: OllamaTune = OllamaTune.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: OllamaTune = OllamaTune.new("user://t_ollamatunekit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: OllamaTune = OllamaTune.new("user://t_ollamatunekit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: OllamaTune = OllamaTune.new("user://t_ollamatunekit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: OllamaTune = OllamaTune.new("user://t_ollamatunekit/stats.json")
	k.run({"modele": "qwen", "num_thread": "4", "action": "ollamatune_set"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_ollamatunekit/persist.json"
	var k1: OllamaTune = OllamaTune.new(chemin)
	var r: Dictionary = k1.run({"modele": "qwen", "num_thread": "4", "action": "ollamatune_set"})
	if not bool(r.get("ok", false)): return "persistence : ollamatune_set en echec : " + String(r.get("error", ""))
	var k2: OllamaTune = OllamaTune.new(chemin)
	if not (bool(k2.config.has("qwen"))):
		return "persistence : etat perdu apres rechargement"
	return ""
