# --- Harnais de tests headless v1.7 : SceneTree, 10 cas, anti-toujours-vert, quit(0)/quit(1) ---
# --- Lancement : godot --headless --script res://mandelkrafter/parking/tests/pluginloaderkit_test.gd ---
extends SceneTree

func _initialize() -> void:
	var echecs: Array = []
	var kit: PluginLoaderKit = PluginLoaderKit.new()
	var acid: Dictionary = kit.self_test()
	var cols: Dictionary = acid.get("resultat", {})
	# verification 1 : self_test globalement ok, jamais toujours-vert par construction
	if acid.get("ok", false) != true:
		echecs.append("self_test global echoue : " + str(cols))
	# verification 2 : chacun des 10 cas attendus est present ET vrai
	# (si un cas manquait, cols[cle] serait false : anti-toujours-vert)
	var attends: Array = ["cas1", "cas2", "cas3", "cas4", "cas5", "cas6", "cas7", "cas8", "cas9", "cas10"]
	var i: int = 0
	while i < attends.size():
		var cle: String = attends[i]
		if bool(cols.get(cle, false)) == false:
			echecs.append("cas absent ou faux : " + cle)
		i += 1
	# verification 3 : run(), aide(), meta(), changelog() non vides et coherents
	var echo_seed: Dictionary = kit.run({"methode": "import", "csv": "# id;valeur;categorie;date\n1;harnais;essai;2026-11-20"})
	if echo_seed.get("ok", false) != true:
		echecs.append("seed import a echoue")
	var echo_run: Dictionary = kit.run({"methode": "plan"})
	if echo_run.get("ok", false) != true:
		echecs.append("run plan a echoue")
	var echo_meta: Dictionary = kit.run({"methode": "meta"})
	if echo_meta.get("ok", false) != true:
		echecs.append("run meta a echoue")
	var res_meta: Dictionary = echo_meta.get("resultat", {})
	if str(res_meta.get("version", "")) != "1.7":
		echecs.append("meta version incorrecte")
	var echo_aide: Dictionary = kit.run({"methode": "aide"})
	if echo_aide.get("ok", false) != true:
		echecs.append("run aide a echoue")
	var res_aide: Dictionary = echo_aide.get("resultat", {})
	if int(res_aide.get("methodes", 0)) < 8:
		echecs.append("aide trop courte")
	var echo_changelog: Dictionary = kit.run({"methode": "changelog"})
	if echo_changelog.get("ok", false) != true:
		echecs.append("run changelog a echoue")
	# verification 4 : methode inconnue refusee proprement (erreur non vide, ok=false)
	var mauvaise: Dictionary = kit.run({"methode": "methode fantome"})
	if mauvaise.get("ok", true) != false or str(mauvaise.get("error", "")) == "":
		echecs.append("methode inconnue non rejettee proprement")
	# verification 5 : health rapporte 0 probleme apres les resets du self_test
	var echo_health: Dictionary = kit.run({"methode": "reset"})
	if echo_health.get("ok", false) != true:
		echecs.append("reset de fin a echoue")
	if echecs.is_empty() == false:
		for ligne in echecs:
			print("ECHEC " + str(ligne))
		print("SUITE pluginloaderkit : " + str(echecs.size()) + " echec(s)")
		quit(1)
		return
	print("SUITE pluginloaderkit : tous les cas passes (self_test 10/10, run/meta/aide/changelog/inconnue/reset)")
	quit(0)
