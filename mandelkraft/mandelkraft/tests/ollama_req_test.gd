extends RefCounted

func _r() -> OllamaReq:
	var o: OllamaReq = OllamaReq.new()
	return o

func test_instantane_aller_retour() -> String:
	var r: OllamaReq = _r()
	r.construire("modele", "salut", 0.2, 64)
	var snap: Dictionary = r.vers_dico()
	r.construire("autre", "encore", 0.2, 64)
	if not r.charger_dico(snap):
		return "la restauration devrait reussir"
	if r.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if r.dernier_corps.size() == 0:
		return "la derniere trame devrait etre restauree"
	return ""
func test_trame_complete() -> String:
	var o: OllamaReq = _r()
	var t: PackedByteArray = o.construire("qwen2.5-coder:1.5b", "bonjour", 0.2, 512)
	var texte: String = t.get_string_from_utf8()
	if not texte.begins_with("POST /api/generate HTTP/1.1"):
		return "la trame devrait commencer par la ligne de requete"
	if texte.find("Host: 127.0.0.1:11434") < 0:
		return "l hote devrait etre 127.0.0.1 explicite"
	if texte.find("Content-Type: application/json") < 0:
		return "l en-tete de type devrait etre present"
	return ""

func test_content_length_exact() -> String:
	var o: OllamaReq = _r()
	var t: PackedByteArray = o.construire("m", "abc", 0.2, 16)
	var texte: String = t.get_string_from_utf8()
	var corps: PackedByteArray = o.dernier_corps
	if texte.find("Content-Length: " + str(corps.size())) < 0:
		return "la longueur devrait correspondre au corps reel"
	var sep: int = texte.find("\r\n\r\n")
	if texte.substr(sep + 4).length() != corps.size():
		return "le corps transporte devrait faire la taille annoncee"
	return ""

func test_echappement_prompt() -> String:
	var o: OllamaReq = _r()
	var corps: PackedByteArray = o.corps_generate("m", "dit \"bonjour\"\nsuite\tfin\\", 0.2, 16)
	var s: String = corps.get_string_from_utf8()
	if s.find("dit \\\"bonjour\\\"") < 0:
		return "les guillemets devraient etre echappes"
	if s.find("\\nsuite") < 0:
		return "les retours a la ligne devraient etre echappes"
	if s.find("\\tfin") < 0:
		return "les tabulations devraient etre echappees"
	if s.find("\\\\") < 0:
		return "les antislashs devraient etre echappes"
	return ""

func test_bornes_options() -> String:
	var o: OllamaReq = _r()
	var corps: PackedByteArray = o.corps_generate("m", "x", 5.0, 99999)
	var s: String = corps.get_string_from_utf8()
	if s.find("5.00") < 0:
		return "la temperature devrait etre bornee et formatee"
	if s.find("8192") < 0:
		return "num_predict devrait etre borne a 8192"
	return ""

func test_refus() -> String:
	var o: OllamaReq = _r()
	if o.construire("", "x").size() != 0:
		return "un modele vide devrait produire une trame vide"
	if o.construire("m", "   ").size() != 0:
		return "un prompt vide devrait produire une trame vide"
	return ""

func test_decoupage_ndjson() -> String:
	var o: OllamaReq = _r()
	var lignes: PackedStringArray = o.decouper_ndjson("{\"a\":1}\n{\"b\":2}\n\n  \n{\"c\":3}\n")
	if lignes.size() != 3:
		return "3 lignes non vides devraient etre rendues"
	if lignes[2] != "{\"c\":3}":
		return "la troisieme ligne devrait etre conservee"
	return ""

func test_extraire_champ() -> String:
	var o: OllamaReq = _r()
	if o.extraire_champ("{\"response\": \"salut\", \"done\": false}", "response") != "salut":
		return "le champ texte devrait etre extrait"
	if o.extraire_champ("{\"done\": false}", "done") != "false":
		return "le champ booleen devrait etre extrait"
	if o.extraire_champ("{\"done\": true}", "absent") != "":
		return "un champ absent devrait rendre une chaine vide"
	return ""

func test_rapport() -> String:
	var o: OllamaReq = _r()
	o.construire("m", "x", 0.2, 16)
	if str(o.rapport()).find("dernier corps") < 0:
		return "le rapport devrait mentionner le dernier corps"
	return ""