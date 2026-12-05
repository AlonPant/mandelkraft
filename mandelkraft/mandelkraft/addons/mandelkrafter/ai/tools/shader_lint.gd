class_name ShaderLint
extends RefCounted

# Analyse statique lecture seule des shaders .gdshader : shader_type
# obligatoire, uniforms et varyings (type whitelist, doublon refuse,
# point-virgule obligatoire), hint source_color reserve aux types
# couleur, fonctions dupliquees refusees, equilibre des accolades hors
# commentaires. Aucune ecriture, plafond de problemes.

const TYPES_CONNUS: Array = ["float", "int", "uint", "bool", "vec2", "vec3", "vec4", "ivec2", "ivec3", "ivec4", "uvec2", "uvec3", "uvec4", "mat2", "mat3", "mat4", "sampler2D", "samplerCube"]
const COULEURS: Array = ["vec3", "vec4"]
const RETOURS: Array = ["void", "float", "int", "bool", "vec2", "vec3", "vec4", "mat2", "mat3", "mat4"]
const PLAFOND: int = 200

var dernier_rapport: String = ""

func _probleme(liste: Array, ligne: int, code: String, detail: String) -> void:
	if liste.size() < PLAFOND:
		liste.append({"ligne": ligne, "code": code, "detail": detail})

func check_source(source: String, chemin: String) -> Dictionary:
	var problemes: Array = []
	var uniforms: Dictionary = {}
	var varyings: Dictionary = {}
	var fonctions: Dictionary = {}
	var nb_uniforms: int = 0
	var nb_fonctions: int = 0
	var type_vu: bool = false
	var lignes: PackedStringArray = source.split("\n")
	var accolades: int = 0
	for i: int in range(lignes.size()):
		var brute: String = String(lignes[i])
		var l: String = brute
		var idx_com: int = l.find("//")
		if idx_com != -1:
			l = l.substr(0, idx_com)
		var ligne_num: int = i + 1
		var trim: String = l.strip_edges()
		if trim == "":
			continue
		if not type_vu:
			type_vu = trim.begins_with("shader_type")
		if trim.begins_with("render_mode") or trim.begins_with("shader_type") or trim.begins_with("["):
			continue
		if trim.begins_with("uniform "):
			nb_uniforms += 1
			var ru: Dictionary = _verifie_declaration(trim, ligne_num, uniforms, "uniform", problemes)
			if String(ru["type"]) != "" and not COULEURS.has(String(ru["type"])) and trim.contains("source_color"):
				_probleme(problemes, ligne_num, "HINT_COULEUR", "source_color sur type non couleur : " + String(ru["type"]))
		elif trim.begins_with("varying "):
			_verifie_declaration(trim, ligne_num, varyings, "varying", problemes)
		else:
			var nom_f: String = _est_fonction(trim)
			if nom_f != "":
				if fonctions.has(nom_f):
					_probleme(problemes, ligne_num, "FONCTION_DUPLIQUEE", nom_f)
				else:
					fonctions[nom_f] = 1
					nb_fonctions += 1
		if not type_vu:
			_probleme(problemes, ligne_num, "SHADER_TYPE", "premiere instruction sans shader_type")
			type_vu = true
		accolades += l.count("{") - l.count("}")
	if accolades != 0:
		_probleme(problemes, 0, "ACCOLADES", "equilibre des accolades : ecart de " + str(accolades))
	var r: Dictionary = {}
	r["ok"] = problemes.is_empty()
	r["problemes"] = problemes
	r["uniforms"] = nb_uniforms
	r["fonctions"] = nb_fonctions
	r["chemin"] = chemin
	dernier_rapport = _rapport(r)
	return r

func _verifie_declaration(trim: String, ligne_num: int, vus: Dictionary, genre: String, problemes: Array) -> Dictionary:
	var res: Dictionary = {"type": "", "nom": ""}
	if not trim.ends_with(";"):
		_probleme(problemes, ligne_num, "POINT_VIRGULE", genre + " sans point-virgule final")
	var reste: String = trim.substr(genre.length()).strip_edges()
	var morceaux: PackedStringArray = reste.split(" ", false)
	if morceaux.size() < 2:
		_probleme(problemes, ligne_num, "DECLARATION", genre + " mal forme")
		return res
	var t: String = String(morceaux[0])
	res["type"] = t
	if not TYPES_CONNUS.has(t):
		_probleme(problemes, ligne_num, "TYPE_INCONNU", "type " + genre + " inconnu : " + t)
	var nom_brut: String = String(morceaux[1])
	var nom: String = nom_brut.split(":")[0].split("=")[0].strip_edges()
	res["nom"] = nom
	if vus.has(nom):
		_probleme(problemes, ligne_num, "DUPLIQUE", genre + " duplique : " + nom)
	else:
		vus[nom] = 1
	return res

func _est_fonction(trim: String) -> String:
	var morceaux: PackedStringArray = trim.split(" ", false)
	if morceaux.size() < 2:
		return ""
	var t: String = String(morceaux[0])
	if not RETOURS.has(t):
		return ""
	var nom: String = String(morceaux[1])
	var p: int = nom.find("(")
	if p <= 0:
		return ""
	return nom.substr(0, p)

func check_file(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		var r: Dictionary = {"ok": false, "problemes": [{"ligne": 0, "code": "FICHIER_ABSENT", "detail": chemin}], "uniforms": 0, "fonctions": 0, "chemin": chemin}
		dernier_rapport = _rapport(r)
		return r
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		var r2: Dictionary = {"ok": false, "problemes": [{"ligne": 0, "code": "LECTURE", "detail": chemin}], "uniforms": 0, "fonctions": 0, "chemin": chemin}
		dernier_rapport = _rapport(r2)
		return r2
	var texte: String = f.get_as_text()
	f.close()
	return check_source(texte, chemin)

func _rapport(r: Dictionary) -> String:
	var lignes: Array = []
	if bool(r["ok"]):
		lignes.append("Shader valide : " + String(r["chemin"]))
	else:
		lignes.append("Shader en erreur : " + String(r["chemin"]))
		var ps: Array = r["problemes"]
		for i: int in range(ps.size()):
			var p: Dictionary = ps[i]
			lignes.append("  ligne " + str(int(p["ligne"])) + " " + String(p["code"]) + " : " + String(p["detail"]))
	lignes.append("uniforms : " + str(int(r["uniforms"])) + ", fonctions : " + str(int(r["fonctions"])))
	return "\n".join(PackedStringArray(lignes))
