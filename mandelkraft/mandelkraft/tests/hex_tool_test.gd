extends RefCounted
## tests de HexTool : aller-retour utf8, validation, dump, colonne ascii,
## plafonds, cas limites, report.

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/hex_tool.gd")
	g.reload()
	return g.new()

func test_aller_retour() -> String:
	var t: RefCounted = _fresh()
	var e: Dictionary = t.call("texte_vers_hex", "Abc123")
	if not bool(e.get("ok", false)):
		return "encodage en echec : " + str(e)
	var d: Dictionary = t.call("hex_vers_texte", str(e.get("hex", "")))
	if str(d.get("texte", "")) != "Abc123":
		return "aller-retour attendu Abc123 : " + str(d)
	return ""

func test_est_hex() -> String:
	var t: RefCounted = _fresh()
	if not bool(t.call("est_hex", "deadBEEF")):
		return "deadBEEF devrait etre valide"
	if bool(t.call("est_hex", "xyz")):
		return "xyz devrait etre refuse"
	if bool(t.call("est_hex", "abc")):
		return "une longueur impaire devrait etre refusee"
	if bool(t.call("est_hex", "")):
		return "une chaine vide devrait etre refusee"
	return ""

func test_hex_invalide() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("hex_vers_texte", "zz")
	if bool(r.get("ok", false)):
		return "un hex invalide devrait echouer"
	if not str(r.get("error", "")).contains("invalide"):
		return "l erreur devrait expliquer : " + str(r)
	return ""

func test_dump_simple() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("dump_hex", "AB")
	if not bool(r.get("ok", false)):
		return "dump en echec : " + str(r)
	if not str(r.get("dump", "")).contains("4142"):
		return "le dump devrait contenir 4142 : " + str(r)
	if not str(r.get("dump", "")).contains("AB"):
		return "la colonne ascii devrait contenir AB"
	return ""

func test_dump_offsets() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("dump_hex", "x".repeat(20), 8)
	if not bool(r.get("ok", false)):
		return "dump en echec : " + str(r)
	if not str(r.get("dump", "")).contains("00000010"):
		return "le second offset devrait etre 00000010"
	return ""

func test_dump_plafond() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("dump_hex", "x".repeat(5000)).get("ok", false)):
		return "un dump de plus de 4096 octets devrait echouer"
	if bool(t.call("texte_vers_hex", "").get("ok", false)):
		return "un texte vide devrait echouer"
	return ""

func test_caracteres_non_ascii() -> String:
	var t: RefCounted = _fresh()
	var r: Dictionary = t.call("dump_hex", "\t")
	if not str(r.get("dump", "")).contains("."):
		return "un octet non imprimable devrait devenir un point"
	return ""

func test_report() -> String:
	var t: RefCounted = _fresh()
	if not str(t.call("report", {"ok": false, "error": "test"})).contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var e: Dictionary = t.call("texte_vers_hex", "ok")
	if not str(t.call("report", e)).contains(str(e.get("hex", ""))):
		return "le report devrait citer l hex"
	return ""
