extends RefCounted
## Tests du connecteur saga en flux : parseur sse, chemin de requete et
## refus sans cle. aucun reseau : le banc /tests (TOOL run_tests) peut les
## executer sans connexion. chaque methode test_ renvoie "" si le test
## passe, sinon le message d erreur.

var errors: Array = []

func _noter_erreur(msg: String) -> void:
	## recepteur nomme du signal error_occurred (jamais de lambda).
	errors.append(str(msg))

func _make_client() -> Node:
	var script: GDScript = load("res://servers/llm/saga_stream.gd")
	if script == null:
		return null
	return script.new()

func test_sse_delta_texte() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var line: String = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"bonjour\"}]}}]}"
	var info: Dictionary = client.parse_sse_line(line)
	if not bool(info.get("valid", false)):
		return "une ligne sse correcte devrait etre valide"
	if str(info.get("text", "")) != "bonjour":
		return "delta attendu bonjour, obtenu : " + str(info.get("text", ""))
	return ""

func test_sse_fin_de_generation() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var line: String = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"ok\"}]},\"finishReason\":\"STOP\"}]}"
	var info: Dictionary = client.parse_sse_line(line)
	if not bool(info.get("done", false)):
		return "un fragment avec finishReason devrait marquer la fin"
	if str(info.get("text", "")) != "ok":
		return "le texte du fragment final devrait etre conserve"
	return ""

func test_sse_lignes_ignorees() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	if bool(client.parse_sse_line(": keep-alive").get("valid", false)):
		return "un commentaire sse ne devrait pas etre valide"
	if bool(client.parse_sse_line("data: pas du json").get("valid", false)):
		return "un json invalide ne devrait pas etre valide"
	if bool(client.parse_sse_line("event: x").get("valid", false)):
		return "une ligne event ne devrait pas etre valide"
	return ""

func test_sse_fragment_multiparts() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var line: String = "data: {\"candidates\":[{\"content\":{\"parts\":[{\"text\":\"a\"},{\"text\":\"b\"}]}}]}"
	var info: Dictionary = client.parse_sse_line(line)
	if str(info.get("text", "")) != "ab":
		return "les parts multiples devraient se concatener, obtenu : " + str(info.get("text", ""))
	return ""

func test_chemin_requete_sse() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	var path: String = client._build_request_path("gemini-2.0-flash", "ABC")
	if not path.begins_with("/v1beta/models/gemini-2.0-flash:streamGenerateContent"):
		return "chemin sse incorrect : " + path
	if not path.contains("alt=sse"):
		return "le chemin doit demander alt=sse : " + path
	if not path.contains("key=ABC"):
		return "la cle doit etre passee en parametre : " + path
	return ""

func test_cle_absente_refusee() -> String:
	var client: Node = _make_client()
	if client == null:
		return "saga_stream.gd introuvable"
	client.set("api_key", "")
	OS.set_environment("SAGA_API_KEY", "")
	OS.set_environment("GEMINI_API_KEY", "")
	errors.clear()
	client.error_occurred.connect(_noter_erreur)
	client.generate_completion("t_cle", "coucou")
	if errors.is_empty():
		return "une cle absente devrait emettre error_occurred"
	var msg: String = str(errors[0])
	if not msg.contains("cle"):
		return "le message d erreur devrait mentionner la cle : " + msg
	return ""
