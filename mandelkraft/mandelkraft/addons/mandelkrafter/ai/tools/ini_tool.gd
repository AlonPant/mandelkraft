class_name IniKit
extends RefCounted
# Mandelkraft v6.0 - kit 86/100 (volet 1, lot 9)
signal change(kind: String, cle: String)
const VERSION: String = "6.0"
const CLES_MAX: int = 512
const SECTIONS_MAX: int = 64
const TAILLE_MAX: int = 262144
const CHEMIN_ETAT: String = "user://mandelkraft/ini_tool_etat.json"
const OUTILS: Array = [{"nom": "ini_get", "genre": "process"}, {"nom": "ini_set", "genre": "process"}]
var _lignes: Array = []
var _sections: Dictionary = {}
var _nb_sets: int = 0
func _cle_composee(section: String, cle: String) -> String: return section + "/" + cle
func valide(texte: String) -> bool:
	if texte.length() > TAILLE_MAX: return false
	for ligne in texte.split("\n"):
		var brute: String = str(ligne).strip_edges()
		if brute.is_empty() or brute.begins_with(";") or brute.begins_with("#"): continue
		if brute.begins_with("[") and brute.ends_with("]") and brute.length() >= 2: continue
		if brute.find("=") <= 0: return false
	return true
func charge_texte(texte: String) -> int:
	if not valide(texte): return -1
	_lignes = []
	_sections = {}
	var section: String = ""
	for ligne in texte.split("\n"):
		var brute: String = str(ligne).strip_edges()
		if brute.is_empty():
			_lignes.append({"type": "vide"})
		elif brute.begins_with(";") or brute.begins_with("#"):
			_lignes.append({"type": "commentaire", "texte": brute})
		elif brute.begins_with("[") and brute.ends_with("]"):
			section = brute.substr(1, brute.length() - 2).strip_edges()
			if not _sections.has(section): _sections[section] = {}
			_lignes.append({"type": "section", "nom": section})
		else:
			var pos: int = brute.find("=")
			var cle: String = brute.substr(0, pos).strip_edges()
			var valeur: String = brute.substr(pos + 1).strip_edges()
			if not _sections.has(section): _sections[section] = {}
			_sections[section][cle] = valeur
			_lignes.append({"type": "cle", "section": section, "cle": cle, "valeur": valeur})
	emit_signal("change", "charge", str(_compte_cles()))
	return _compte_cles()
func _compte_cles() -> int:
	var n: int = 0
	for section in _sections.keys(): n = n + (_sections[section] as Dictionary).size()
	return n
func ini_get(section: String, cle: String, defaut: String = "") -> String:
	if not _sections.has(section): return defaut
	var dic: Dictionary = _sections[section]
	if not dic.has(cle): return defaut
	return str(dic[cle])
func ini_set(section: String, cle: String, valeur: String) -> bool:
	if cle.is_empty(): return false
	if not _sections.has(section):
		if _sections.size() >= SECTIONS_MAX: return false
		_sections[section] = {}
	var dic: Dictionary = _sections[section]
	if not dic.has(cle) and _compte_cles() >= CLES_MAX: return false
	dic[cle] = valeur
	_maj_ligne(section, cle, valeur)
	_nb_sets = _nb_sets + 1
	emit_signal("change", "set", _cle_composee(section, cle))
	return true
func _section_dans_lignes(section: String) -> bool:
	for l in _lignes:
		if str(l.get("type", "")) == "section" and str(l.get("nom", "")) == section: return true
	return false
func _maj_ligne(section: String, cle: String, valeur: String) -> void:
	for i in range(_lignes.size()):
		var l: Dictionary = _lignes[i]
		if str(l.get("type", "")) == "cle" and str(l.get("section", "")) == section and str(l.get("cle", "")) == cle:
			l["valeur"] = valeur
			_lignes[i] = l
			return
	if section != "" and not _section_dans_lignes(section):
		_lignes.append({"type": "section", "nom": section})
	var index_insertion: int = _lignes.size()
	if section != "":
		for i in range(_lignes.size()):
			var l: Dictionary = _lignes[i]
			if str(l.get("type", "")) == "section" and str(l.get("nom", "")) == section:
				index_insertion = i + 1
				break
	_lignes.insert(index_insertion, {"type": "cle", "section": section, "cle": cle, "valeur": valeur})
func texte() -> String:
	var sortie: String = ""
	for l in _lignes:
		var genre: String = str(l.get("type", ""))
		if genre == "vide": sortie = sortie + "\n"
		elif genre == "commentaire": sortie = sortie + str(l.get("texte", "")) + "\n"
		elif genre == "section": sortie = sortie + "[" + str(l.get("nom", "")) + "]\n"
		elif genre == "cle": sortie = sortie + str(l.get("cle", "")) + "=" + str(l.get("valeur", "")) + "\n"
	return sortie
func sections_liste() -> Array: return _sections.keys()
func cles_de(section: String) -> Array:
	if not _sections.has(section): return []
	return (_sections[section] as Dictionary).keys()
func stats() -> Dictionary:
	return {"sections": _sections.size(), "cles": _compte_cles(), "lignes": _lignes.size(), "sets": _nb_sets, "plafond_cles": CLES_MAX, "plafond_sections": SECTIONS_MAX}
func sauve_etat() -> bool:
	DirAccess.make_dir_recursive_absolute("user://mandelkraft")
	var chemin_tmp: String = CHEMIN_ETAT + ".tmp"
	var donnees: Dictionary = {"version": VERSION, "sections": _sections, "lignes": _lignes}
	var fichier = FileAccess.open(chemin_tmp, FileAccess.WRITE)
	if fichier == null: return false
	fichier.store_string(JSON.stringify(donnees))
	fichier.close()
	DirAccess.remove_absolute(CHEMIN_ETAT)
	var erreur = DirAccess.rename_absolute(chemin_tmp, CHEMIN_ETAT)
	return erreur == OK
func charge_etat() -> int:
	var fichier = FileAccess.open(CHEMIN_ETAT, FileAccess.READ)
	if fichier == null: return 0
	var texte_etat: String = fichier.get_as_text()
	fichier.close()
	var donnees = JSON.parse_string(texte_etat)
	if not (donnees is Dictionary) or not donnees.has("sections"): return 0
	var sections_etat: Dictionary = donnees["sections"]
	if sections_etat.size() > SECTIONS_MAX: return 0
	_sections = sections_etat
	if donnees.has("lignes") and (donnees["lignes"] is Array): _lignes = donnees["lignes"]
	return _compte_cles()
func aide() -> Array:
	var entrees_aide: Array = [
		{"nom": "ini_get", "genre": "process", "usage": "outil ini_get"},
		{"nom": "ini_set", "genre": "process", "usage": "outil ini_set"}
	]
	return entrees_aide
func version() -> String: return VERSION
func actions_disponibles() -> Array:
	var noms: Array = ["charge_texte", "get", "set", "texte", "valide", "sections_liste", "cles_de", "stats", "sauve_etat", "charge_etat", "aide", "version", "run", "self_test"]
	for outil in OUTILS:
		noms.append(str(outil["nom"]))
	return noms
func ini_get_outil(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", ""))
	if cle.is_empty(): return {"ok": false, "resultat": "", "error": "cle vide"}
	var valeur: String = ini_get(str(args.get("section", "")), cle, str(args.get("defaut", "")))
	return {"ok": true, "resultat": valeur, "error": ""}
func ini_set_outil(args: Dictionary) -> Dictionary:
	var cle: String = str(args.get("cle", ""))
	if cle.is_empty(): return {"ok": false, "resultat": false, "error": "cle vide"}
	var fait: bool = ini_set(str(args.get("section", "")), cle, str(args.get("valeur", "")))
	return {"ok": fait, "resultat": fait, "error": ""}
func run(action: String, args: Dictionary = {}):
	var simples: Dictionary = {"stats": stats, "sections_liste": sections_liste, "texte": texte, "sauve_etat": sauve_etat, "charge_etat": charge_etat, "aide": aide, "version": version, "self_test": self_test}
	if simples.has(action): return simples[action].call()
	if action == "charge_texte": return charge_texte(str(args.get("texte", "")))
	if action == "get": return ini_get(str(args.get("section", "")), str(args.get("cle", "")), str(args.get("defaut", "")))
	if action == "set": return ini_set(str(args.get("section", "")), str(args.get("cle", "")), str(args.get("valeur", "")))
	if action == "cles_de": return cles_de(str(args.get("section", "")))
	if action == "valide": return valide(str(args.get("texte", "")))
	return _dispatch_outil(action, args)
func _dispatch_outil(action: String, args: Dictionary):
	match action:
		"ini_get":
			return ini_get_outil(args)
		"ini_set":
			return ini_set_outil(args)
		_:
			return null
func self_test() -> bool:
	var ok: bool = true
	for essai in ["test_parse", "test_get", "test_set", "test_commentaires", "test_sections", "test_atomique", "test_validation", "test_run"]:
		ok = ok and call(essai)
	return ok
func test_parse() -> bool:
	var frache = get_script().new()
	var n: int = frache.charge_texte("; haut\n[core]\nnom=alfa\n\nport=80\n")
	var ok: bool = n == 2 and frache.sections_liste().size() == 1 and frache.cles_de("core").size() == 2
	ok = ok and frache.charge_texte("[a]\nx=1\n[ b ]\ny=2") == 2 and frache.sections_liste().size() == 2
	ok = ok and frache.charge_texte("nimporte") == -1 and frache.charge_texte("=x") == -1
	return ok and frache.charge_texte("") == 0 and int(frache.stats()["lignes"]) == 1
func test_get() -> bool:
	var frache = get_script().new()
	frache.charge_texte("[core]\nnom=alfa\nport=80\n[reseau]\ntimeout=5\n")
	var ok: bool = frache.ini_get("core", "nom", "z") == "alfa" and frache.ini_get("core", "port", "z") == "80"
	ok = ok and frache.ini_get("core", "absent", "z") == "z" and frache.ini_get("absente", "nom", "z") == "z"
	ok = ok and frache.ini_get("", "nom", "z") == "z" and str(frache.cles_de("core")[0]) == "nom"
	return ok and frache.run("get", {"section": "reseau", "cle": "timeout"}) == "5"
func test_set() -> bool:
	var frache = get_script().new()
	frache.charge_texte("[core]\nnom=alfa\n")
	var ok: bool = frache.ini_set("core", "nom", "beta") and frache.ini_get("core", "nom") == "beta"
	ok = ok and frache.ini_set("core", "port", "80") and frache.ini_get("core", "port") == "80"
	ok = ok and frache.ini_set("autre", "cle", "v") and frache.ini_get("autre", "cle") == "v" and frache.sections_liste().size() == 2
	ok = ok and not frache.ini_set("core", "", "x") and frache.texte().find("port=80") >= 0
	return ok and frache._nb_sets == 3
func test_commentaires() -> bool:
	var frache = get_script().new()
	frache.charge_texte("; entete\n# remarque\n[core]\n; note interne\nnom=alfa\n\n")
	var lignes: Array = frache._lignes
	var ok: bool = str(lignes[0]["type"]) == "commentaire" and str(lignes[1]["type"]) == "commentaire" and str(lignes[3]["type"]) == "commentaire" and str(lignes[5]["type"]) == "vide"
	ok = ok and frache.ini_set("core", "nom", "beta") and frache.texte().find("; entete") >= 0 and frache.texte().find("# remarque") >= 0
	return ok and frache.texte().find("; note interne") >= 0 and frache.charge_texte(frache.texte()) == 1
func test_sections() -> bool:
	var frache = get_script().new()
	frache.charge_texte("[a]\nx=1\n[b]\ny=2\n")
	var ok: bool = frache.sections_liste().size() == 2 and frache.cles_de("a").size() == 1 and frache.cles_de("z").is_empty()
	ok = ok and frache.ini_set("c", "z", "9") and frache.texte().find("[c]") >= 0 and frache.texte().find("z=9") >= 0
	return ok and int(frache.stats()["sections"]) == 3 and frache.run("sections_liste", {}).size() == 3
func test_atomique() -> bool:
	var frache = get_script().new()
	frache.charge_texte("[core]\nnom=alfa\n")
	frache.ini_set("core", "nom", "delta")
	if not frache.sauve_etat():
		return false
	var autre = get_script().new()
	var n: int = autre.charge_etat()
	return n == 1 and autre.ini_get("core", "nom") == "delta" and autre.run("sauve_etat", {}) == true
func test_validation() -> bool:
	var frache = get_script().new()
	var ok: bool = frache.valide("[a]\nx=1\n") and not frache.valide("x\n") and not frache.valide("[a\n")
	ok = ok and frache.valide("; c\n") and frache.valide("") and frache.valide("x=") and not frache.valide("=x")
	var gros: String = "[" + "a".repeat(TAILLE_MAX) + "]\n"
	ok = ok and not frache.valide(gros)
	return ok and frache.charge_texte("x=1\ny=2\n") == 2 and frache.texte() == "x=1\ny=2\n"
func test_run() -> bool:
	var frache = get_script().new()
	var ok: bool = true
	for outil in OUTILS:
		var nom: String = str(outil["nom"])
		var genre: String = str(outil["genre"])
		if genre == "ecrit":
			ok = ok and frache.run(nom, {"valeur": 1})
		else:
			var resultat = frache.run(nom, {"section": "s", "cle": "k", "valeur": "v"})
			ok = ok and (resultat is Dictionary) and resultat.has("ok") and (genre != "supprime" or resultat == true) and (genre != "lit" or resultat != null)
	var liste: Array = frache.aide()
	var noms: Array = frache.actions_disponibles()
	ok = ok and not liste.is_empty() and liste[0].has("nom") and liste[0].has("genre") and noms.has("charge_texte") and noms.has("sauve_etat") and noms.has(str(OUTILS[0]["nom"])) and noms.has(str(OUTILS[1]["nom"]))
	frache.charge_texte("[core]\nnom=alfa\n")
	ok = ok and frache.run("set", {"section": "core", "cle": "nom", "valeur": "beta"}) == true and frache.run("get", {"section": "core", "cle": "nom"}) == "beta"
	ok = ok and frache.run("valide", {"texte": "[a]\nx=1\n"}) == true and frache.run("version", {}) == "6.0"
	frache.run("ini_set", {"section": "d", "cle": "e", "valeur": "f"})
	if not frache.run("sauve_etat", {}):
		return false
	var autre = get_script().new()
	return ok and int(autre.run("charge_etat", {})) >= 1 and autre.run("get", {"section": "d", "cle": "e"}) == "f" and frache.run("charge_texte", {"texte": "x"}) == -1 and frache.run("inconnu", {}) == null
