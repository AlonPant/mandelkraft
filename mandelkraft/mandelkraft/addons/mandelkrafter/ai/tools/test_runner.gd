class_name TestRunner
extends RefCounted
## TestRunner : execute le harnais de tests en mode headless et renvoie la
## sortie complete (pass / echec par test + bilan). les tests sont des
## scripts *_test.gd dans res://tests/ ; chaque methode commencant par
## test_ renvoie "" si le test passe, sinon un message d erreur.
## bloquant (os.execute) : reserve a la verification, jamais par frame.

static func run() -> String:
	var exec: String = OS.get_executable_path()
	var proj_dir: String = ProjectSettings.globalize_path("res://")
	var args: PackedStringArray = PackedStringArray(["--headless", "--path", proj_dir, "-s", "res://servers/testing/test_harness.gd"])
	var output: Array = []
	var code: int = OS.execute(exec, args, output, true)
	var text: String = ""
	for l in output:
		text += str(l) + "\n"
	if code == 0:
		return "OK: banc de tests termine.\n" + text
	return "ERROR: echecs dans le banc de tests (code " + str(code) + ").\n" + text
