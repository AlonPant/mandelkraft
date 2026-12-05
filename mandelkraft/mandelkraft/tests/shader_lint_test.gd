extends RefCounted

const DIR_ESSAI: String = "user://tmp_shaderkit_test/"

func _source_valide() -> String:
	var lignes: Array = []
	lignes.append("shader_type spatial;")
	lignes.append("render_mode unshaded;")
	lignes.append("")
	lignes.append("uniform float intensite = 1.0;")
	lignes.append("uniform vec4 teinte : source_color = vec4(1.0);")
	lignes.append("varying vec2 uv_local;")
	lignes.append("")
	lignes.append("void fragment() " + char(123))
	lignes.append("\tALBEDO = teinte.rgb;")
	lignes.append(char(125))
	return "\n".join(PackedStringArray(lignes)) + "\n"

func test_source_valide() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var r: Dictionary = sl.check_source(_source_valide(), "memoire")
	if not bool(r["ok"]):
		return "shader valide devrait passer : " + sl.dernier_rapport
	if int(r["uniforms"]) != 2:
		return "deux uniforms attendus"
	if int(r["fonctions"]) != 1:
		return "une fonction attendue"
	return ""

func test_shader_type_manquant() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var r: Dictionary = sl.check_source("uniform float x = 1.0;\n", "memoire")
	if bool(r["ok"]):
		return "shader_type manquant devrait etre signale"
	return ""

func test_uniform_duplique() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nuniform float x = 1.0;\nuniform float x = 2.0;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "uniform duplique devrait etre signale"
	return ""

func test_varying_duplique_et_type_inconnu() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nvarying vec2 uv_local;\nvarying vec2 uv_local;\nvarying chose x;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "varying duplique et type inconnu devraient etre signales"
	if r["problemes"].size() < 2:
		return "deux problemes attendus"
	return ""

func test_hint_source_color() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nuniform float x : source_color = 1.0;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "source_color sur float devrait etre signale"
	var src2: String = "shader_type spatial;\nuniform vec4 c : source_color = vec4(1.0);\n"
	var r2: Dictionary = sl.check_source(src2, "memoire")
	if not bool(r2["ok"]):
		return "source_color sur vec4 devrait passer"
	return ""

func test_point_virgule_manquant() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nuniform float x\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "point-virgule manquant devrait etre signale"
	return ""

func test_fonction_dupliquee() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nvoid fragment() " + char(123) + "\n" + char(125) + "\nvoid fragment() " + char(123) + "\n" + char(125) + "\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "fonction dupliquee devrait etre signalee"
	return ""

func test_accolade_en_trop() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial;\nvoid fragment() " + char(123) + "\n" + char(125) + "\n" + char(125) + "\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if bool(r["ok"]):
		return "accolade en trop devrait etre signalee"
	return ""

func test_commentaire_braces_ignores() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var src: String = "shader_type spatial; // " + char(123) + " " + char(125) + " " + char(123) + "\nuniform float x = 1.0;\n"
	var r: Dictionary = sl.check_source(src, "memoire")
	if not bool(r["ok"]):
		return "accolades en commentaire ne devraient pas compter"
	return ""

func test_parenthese_et_fichier_absent() -> String:
	var sl: ShaderLint = ShaderLint.new()
	var r: Dictionary = sl.check_file(DIR_ESSAI + "absent.gdshader")
	if bool(r["ok"]):
		return "fichier absent devrait echouer"
	if String(r["problemes"][0]["code"]) != "FICHIER_ABSENT":
		return "code FICHIER_ABSENT attendu"
	return ""
