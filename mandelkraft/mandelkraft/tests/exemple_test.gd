extends RefCounted
## Exemple de test unitaire pour le banc de tests de mandelkraft.
## chaque methode test_ renvoie "" si le test passe, sinon le message
## d erreur. ajoutez autant de fichiers *_test.gd que voulu dans
## res://tests/ : TOOL run_tests ou /tests les execute tous.

func test_exemple_addition() -> String:
	if 2 + 2 == 4:
		return ""
	return "2 + 2 devrait faire 4"

func test_exemple_lecture_contexte() -> String:
	var contenu: String = AICmd.read_file("res://ai_context.md")
	if contenu.begins_with("ERROR"):
		return "ai_context.md illisible : " + contenu
	return ""

func test_exemple_workspace_inactif() -> String:
	if AICmd.active_workspace != "":
		AICmd.set_workspace("")
	var path: String = AICmd.resolve_path("res://main.gd")
	if path != "res://main.gd":
		return "resolve_path sans workspace devrait renvoyer res://main.gd, obtenu : " + path
	return ""
