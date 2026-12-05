extends RefCounted
## tests de ThemeManager : themes integres, application a un control,
## themes personnalises, persistance atomique, plafonds. aucun reseau.

const TMP_DIR: String = "user://mk_themekit_test"

func _tm() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/theme_manager.gd").new()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(TMP_DIR):
		var d: DirAccess = DirAccess.open(TMP_DIR)
		if d != null:
			for f in d.get_files():
				d.remove(str(f))
		DirAccess.remove_absolute(TMP_DIR)

func test_themes_integres() -> String:
	var t: RefCounted = _tm()
	var noms: Array = t.call("list_themes")
	if (noms as Array).size() != 3:
		return "3 themes integres attendus"
	if str(noms[0]) != "clair" or str(noms[1]) != "contraste" or str(noms[2]) != "sombre":
		return "liste triee clair, contraste, sombre attendue"
	if str(t.call("current_name")) != "sombre":
		return "theme par defaut attendu : sombre"
	return ""

func test_get_theme_inconnu() -> String:
	var t: RefCounted = _tm()
	var g: Dictionary = t.call("get_theme", "inexistant")
	if bool(g.get("ok", true)):
		return "un theme inconnu devrait echouer"
	if str(g.get("error", "")).is_empty():
		return "un message d erreur est attendu"
	var vide: Dictionary = t.call("get_theme", "")
	if bool(vide.get("ok", true)):
		return "un nom vide devrait echouer"
	return ""

func test_get_theme_sombre() -> String:
	var t: RefCounted = _tm()
	var g: Dictionary = t.call("get_theme", "sombre")
	if not bool(g.get("ok", false)):
		return "le theme sombre devrait etre trouve"
	var th: Dictionary = g.get("theme", {})
	if (th as Dictionary).is_empty():
		return "les couleurs du theme sombre sont attendues"
	var fond: Color = th.get("fond", Color(1, 1, 1))
	if not fond.is_equal_approx(Color(0.12, 0.13, 0.16)):
		return "fond du theme sombre inattendu"
	return ""

func test_apply_construit_theme() -> String:
	var t: RefCounted = _tm()
	var c: Control = Control.new()
	var r: Dictionary = t.call("apply", c, "clair")
	if not bool(r.get("ok", false)):
		return "application attendue ok : " + str(r.get("error", ""))
	if c.theme == null:
		return "un Theme devrait etre assigne au control"
	var coul: Color = c.theme.get_color("font_color", "Label")
	if not coul.is_equal_approx(Color(0.10, 0.10, 0.12)):
		return "couleur de police du theme clair inattendue"
	if str(t.call("current_name")) != "clair":
		return "le theme courant devrait passer a clair"
	c.free()
	var nul: Dictionary = t.call("apply", null, "clair")
	if bool(nul.get("ok", true)):
		return "un control nul devrait etre refuse"
	return ""

func test_register_custom_ok() -> String:
	_wipe()
	var t: RefCounted = _tm()
	t.set("custom_path", TMP_DIR + "/themes.json")
	var r: Dictionary = t.call("register_custom", "ocean", "#0a2a43", "#e8f4ff", "#39a0ed")
	if not bool(r.get("ok", false)):
		return "theme personnalise attendu ok : " + str(r.get("error", ""))
	var noms: Array = t.call("list_themes")
	if (noms as Array).size() != 4:
		return "4 themes attendus apres enregistrement"
	var g: Dictionary = t.call("get_theme", "ocean")
	if not bool(g.get("ok", false)):
		return "le theme ocean devrait etre retrouvable"
	_wipe()
	return ""

func test_register_custom_refus() -> String:
	_wipe()
	var t: RefCounted = _tm()
	t.set("custom_path", TMP_DIR + "/themes.json")
	t.call("register_custom", "ocean", "#0a2a43", "#e8f4ff", "#39a0ed")
	var dbl: Dictionary = t.call("register_custom", "ocean", "#112233", "#ffffff", "#0000ff")
	if bool(dbl.get("ok", true)):
		return "un doublon de theme personnalise devrait etre refuse"
	var reserve: Dictionary = t.call("register_custom", "sombre", "#112233", "#ffffff", "#0000ff")
	if bool(reserve.get("ok", true)):
		return "un nom de theme integre devrait etre refuse"
	var hex: Dictionary = t.call("register_custom", "mauvais", "zzzzzz", "#ffffff", "#0000ff")
	if bool(hex.get("ok", true)):
		return "une couleur html invalide devrait etre refusee"
	_wipe()
	return ""

func test_persistance_customs() -> String:
	_wipe()
	var t: RefCounted = _tm()
	var chemin: String = TMP_DIR + "/themes.json"
	t.set("custom_path", chemin)
	t.call("register_custom", "ocean", "#0a2a43", "#e8f4ff", "#39a0ed")
	var t2: RefCounted = _tm()
	t2.set("custom_path", chemin)
	var charg: Dictionary = t2.call("load_customs")
	if not bool(charg.get("ok", false)):
		return "rechargement attendu ok : " + str(charg.get("error", ""))
	if int(charg.get("themes", 0)) != 1:
		return "1 theme personnalise recharge attendu"
	var g: Dictionary = t2.call("get_theme", "ocean")
	if not bool(g.get("ok", false)):
		return "le theme ocean devrait survivre a la persistance"
	_wipe()
	return ""

func test_plafond_customs_et_shared() -> String:
	_wipe()
	var t: RefCounted = _tm()
	t.set("custom_path", TMP_DIR + "/themes.json")
	var i: int = 0
	while i < 8:
		var r: Dictionary = t.call("register_custom", "perso_" + str(i), "#101010", "#f0f0f0", "#ff8800")
		if not bool(r.get("ok", false)):
			return "les 8 premiers themes devraient passer : " + str(r.get("error", ""))
		i += 1
	var trop: Dictionary = t.call("register_custom", "perso_en_trop", "#101010", "#f0f0f0", "#ff8800")
	if bool(trop.get("ok", true)):
		return "le 9e theme personnalise devrait etre refuse (plafond 8)"
	var s1: RefCounted = t.call("shared")
	var s2: RefCounted = t.call("shared")
	if s1 != s2:
		return "shared() devrait retourner la meme instance"
	_wipe()
	return ""
