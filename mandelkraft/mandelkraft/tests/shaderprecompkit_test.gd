extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_shaderprecompkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_shaderprecomp_warm() -> String:
	_wipe()
	var k: ShaderPrecomp = ShaderPrecomp.new("user://t_shaderprecompkit/shaderprecomp_warm.json")
	var r: Dictionary = k.run({"chemin": "a.gdshader", "empreinte": "aa", "action": "shaderprecomp_warm"})
	if not bool(r.get("ok", false)): return "shaderprecomp_warm : " + String(r.get("error", ""))
	return ""
func test_shaderprecomp_report() -> String:
	_wipe()
	var k: ShaderPrecomp = ShaderPrecomp.new("user://t_shaderprecompkit/shaderprecomp_report.json")
	var r: Dictionary = k.run({"action": "shaderprecomp_report"})
	if not bool(r.get("ok", false)): return "shaderprecomp_report : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: ShaderPrecomp = ShaderPrecomp.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: ShaderPrecomp = ShaderPrecomp.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: ShaderPrecomp = ShaderPrecomp.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: ShaderPrecomp = ShaderPrecomp.new("user://t_shaderprecompkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: ShaderPrecomp = ShaderPrecomp.new("user://t_shaderprecompkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: ShaderPrecomp = ShaderPrecomp.new("user://t_shaderprecompkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: ShaderPrecomp = ShaderPrecomp.new("user://t_shaderprecompkit/stats.json")
	k.run({"chemin": "a.gdshader", "empreinte": "aa", "action": "shaderprecomp_warm"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_shaderprecompkit/persist.json"
	var k1: ShaderPrecomp = ShaderPrecomp.new(chemin)
	var r: Dictionary = k1.run({"chemin": "a.gdshader", "empreinte": "aa", "action": "shaderprecomp_warm"})
	if not bool(r.get("ok", false)): return "persistence : shaderprecomp_warm en echec : " + String(r.get("error", ""))
	var k2: ShaderPrecomp = ShaderPrecomp.new(chemin)
	if not (bool(k2.config.has("a.gdshader"))):
		return "persistence : etat perdu apres rechargement"
	return ""
