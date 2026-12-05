extends RefCounted

func _pl() -> PluginLoader:
	var p: PluginLoader = PluginLoader.new()
	p.chemin = "user://tmp_plugins_test.json"
	p.actifs = {}
	return p

func test_chemin_sure_refus_points() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("../malveillant.gd") != "":
		return "points acceptes"
	return ""

func test_chemin_sure_refus_absolu() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("/etc/passwd") != "":
		return "chemin absolu accepte"
	return ""

func test_chemin_sure_refus_extension() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("plugin.txt") != "":
		return "extension non gd acceptee"
	return ""

func test_chemin_sure_ok() -> String:
	var p: PluginLoader = _pl()
	if p.chemin_sure("mon_plugin.gd") != "res://plugins/mon_plugin.gd":
		return "chemin valide mal construit"
	return ""

func test_activer_absent() -> String:
	var p: PluginLoader = _pl()
	var r: Dictionary = p.activer("inconnu.gd", true)
	if r.get("ok", false):
		return "plugin absent active"
	return ""

func test_est_actif_defaut() -> String:
	var p: PluginLoader = _pl()
	if p.est_actif("x.gd"):
		return "plugin inconnu actif par defaut"
	return ""

func test_activer_inconnu_nom() -> String:
	var p: PluginLoader = _pl()
	var r: Dictionary = p.activer("", true)
	if r.get("ok", false):
		return "nom vide accepte"
	return ""

func test_rapport_vide() -> String:
	var p: PluginLoader = _pl()
	if p.rapport() != "plugins : aucun":
		return "rapport non vide inattendu"
	return ""
