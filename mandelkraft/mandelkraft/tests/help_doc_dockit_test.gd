extends RefCounted

## tests headless du module helpdockit (HelpDoc, dossier isole nettoye).

const DIR_TEST: String = "user://tmp_helpdoc_test/"

func _tool() -> RefCounted:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/help_doc.gd").new()
	t.set("help_path", DIR_TEST + "helpdoc.json")
	return t

func _nettoyer() -> void:
	if DirAccess.dir_exists_absolute(DIR_TEST):
		for f in DirAccess.get_files_at(DIR_TEST):
			DirAccess.remove_absolute(DIR_TEST + str(f))
		DirAccess.remove_absolute(DIR_TEST)

func test_base_integree() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if str(t.call("voir", "tests")).is_empty():
		return "base integree : entree tests attendue"
	return ""

func test_ajouter_voir() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	var r: String = t.call("ajouter", "MonConcept", "explication de test")
	if not r.begins_with("ajoute"):
		return "ajouter : " + r
	if str(t.call("voir", "monconcept")) != "explication de test":
		return "voir : texte attendu"
	return ""

func test_ajouter_vide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if not t.call("ajouter", "", "x").begins_with("cle ou texte"):
		return "cle vide : refus attendu"
	return ""

func test_persistance() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("ajouter", "persiste", "valeur")
	var t2: RefCounted = _tool()
	t2.call("charger")
	if str(t2.call("voir", "persiste")) != "valeur":
		return "persistance : entree attendue apres rechargement"
	return ""

func test_retirer() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("ajouter", "temporaire", "x")
	if not t.call("retirer", "temporaire").begins_with("retire"):
		return "retirer : succes attendu"
	if not t.call("retirer", "temporaire").begins_with("cle inconnue"):
		return "retirer deux fois : echec attendu"
	if not t.call("retirer", "tests").begins_with("cle integree"):
		return "retirer integree : refus attendu"
	return ""

func test_chercher() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("ajouter", "reseau", "enet hub serveur client port")
	var r: Array = t.call("chercher", "enet port", 5)
	if r.is_empty() or str(r[0]) != "reseau":
		return "chercher : entree reseau attendue en premier"
	return ""

func test_chercher_vide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if not t.call("chercher", "", 5).is_empty():
		return "chercher vide : liste vide attendue"
	if not t.call("chercher", "zzzzintrouvable", 5).is_empty():
		return "chercher inconnu : liste vide attendue"
	return ""

func test_summary() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	var s: String = t.call("summary")
	if not s.begins_with("aide : "):
		return "summary : " + s
	return ""
