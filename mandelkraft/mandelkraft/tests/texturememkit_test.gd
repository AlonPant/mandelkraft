extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_texturememkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_texturemem_status() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/texturemem_status.json")
	var r: Dictionary = k.run({"action": "texturemem_status"})
	if not bool(r.get("ok", false)): return "texturemem_status : " + String(r.get("error", ""))
	return ""
func test_texturemem_purge() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/texturemem_purge.json")
	var r: Dictionary = k.run({"inactif_s": "60", "action": "texturemem_purge"})
	if not bool(r.get("ok", false)): return "texturemem_purge : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: TextureMem = TextureMem.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: TextureMem = TextureMem.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: TextureMem = TextureMem.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: TextureMem = TextureMem.new("user://t_texturememkit/stats.json")
	k.run({"action": "texturemem_status"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_texturememkit/persist.json"
	var k1: TextureMem = TextureMem.new(chemin)
	var r: Dictionary = k1.run({"inactif_s": "60", "action": "texturemem_purge"})
	if not bool(r.get("ok", false)): return "persistence : texturemem_purge en echec : " + String(r.get("error", ""))
	var k2: TextureMem = TextureMem.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
