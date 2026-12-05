extends RefCounted
## tests de ColorTool : conversions hex, erreurs, luminance, contraste
## noir/blanc, lisibilite, report, bornage rgb_to_hex, casse.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/color_tool.gd")
	g.reload()
	return g.new()

func test_hex_to_rgb() -> String:
	var c: RefCounted = _fresh()
	var r: Dictionary = c.call("hex_to_rgb", "#FF8000")
	if not bool(r.get("ok", false)) or int(r.get("r", 0)) != 255 or int(r.get("g", 0)) != 128 or int(r.get("b", 0)) != 0:
		return "#FF8000 devrait donner 255/128/0 : " + str(r)
	return ""

func test_hex_sans_diese() -> String:
	var c: RefCounted = _fresh()
	var r: Dictionary = c.call("hex_to_rgb", "ff8000")
	if not bool(r.get("ok", false)) or int(r.get("r", 0)) != 255:
		return "le hex sans diese devrait etre accepte : " + str(r)
	return ""

func test_hex_invalide() -> String:
	var c: RefCounted = _fresh()
	if bool(c.call("hex_to_rgb", "#FF80").get("ok", false)):
		return "un hex trop court devrait etre refuse"
	if bool(c.call("hex_to_rgb", "#GG8000").get("ok", false)):
		return "un hex non hexadecimal devrait etre refuse"
	return ""

func test_rgb_to_hex_et_aller_retour() -> String:
	var c: RefCounted = _fresh()
	var hex: String = str(c.call("rgb_to_hex", 255, 128, 0))
	if hex != "ff8000":
		return "rgb_to_hex devrait donner ff8000 : " + hex
	var r: Dictionary = c.call("hex_to_rgb", hex)
	if int(r.get("g", 0)) != 128:
		return "l aller-retour devrait conserver le canal vert"
	return ""

func test_bornage_rgb() -> String:
	var c: RefCounted = _fresh()
	if str(c.call("rgb_to_hex", 300, -5, 0)) != "ff0000":
		return "rgb_to_hex devrait borner les canaux a 0-255"
	return ""

func test_contraste_noir_blanc() -> String:
	var c: RefCounted = _fresh()
	var r: float = float(c.call("ratio_contraste", "#000000", "#FFFFFF"))
	if r < 20.9 or r > 21.1:
		return "le contraste noir/blanc devrait valoir 21 : " + str(r)
	return ""

func test_contraste_identique() -> String:
	var c: RefCounted = _fresh()
	var r: float = float(c.call("ratio_contraste", "#808080", "#808080"))
	if r < 0.99 or r > 1.01:
		return "le contraste d une couleur avec elle-meme devrait valoir 1 : " + str(r)
	return ""

func test_lisibilite_et_report() -> String:
	var c: RefCounted = _fresh()
	if str(c.call("lisibilite", "#FFFFFF")) != "noir":
		return "sur fond blanc le texte devrait etre noir"
	if str(c.call("lisibilite", "#000000")) != "blanc":
		return "sur fond noir le texte devrait etre blanc"
	var rep: String = str(c.call("report", "#000000", "#FFFFFF"))
	if not rep.contains("AAA"):
		return "le report devrait annoncer AAA pour noir/blanc : " + rep
	return ""
