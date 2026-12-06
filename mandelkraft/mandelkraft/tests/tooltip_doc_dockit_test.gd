extends RefCounted

## tests headless du module tooltipkit (TooltipDoc, dossier isole nettoye).

const DIR_TEST: String = "user://tmp_tooltip_test/"

func _tool() -> RefCounted:
	var t: RefCounted = load("res://addons/mandelkrafter/ai/core/tooltip_doc.gd").new()
	t.set("tooltips_path", DIR_TEST + "tooltips.json")
	return t

func _nettoyer() -> void:
	if DirAccess.dir_exists_absolute(DIR_TEST):
		for f in DirAccess.get_files_at(DIR_TEST):
			DirAccess.remove_absolute(DIR_TEST + str(f))
		DirAccess.remove_absolute(DIR_TEST)

func test_definir() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	var r: String = t.call("definir", "/root/Main/Bouton", "Lancer", "Run")
	if not r.begins_with("defini"):
		return "definir : " + r
	return ""

func test_definir_vide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if not t.call("definir", "", "x", "x").begins_with("chemin ou textes"):
		return "chemin vide : refus attendu"
	return ""

func test_texte_fr_en() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/a/b", "Bonjour", "Hello")
	t.call("set_langue", "fr")
	if str(t.call("texte_pour", "/a/b")) != "Bonjour":
		return "fr attendu"
	t.call("set_langue", "en")
	if str(t.call("texte_pour", "/a/b")) != "Hello":
		return "en attendu"
	return ""

func test_repli() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/a/c", "Seul", "")
	t.call("set_langue", "en")
	if str(t.call("texte_pour", "/a/c")) != "Seul":
		return "repli fr attendu quand en vide"
	return ""

func test_inconnu() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	if t.call("texte_pour", "/n/importe") != "":
		return "chemin inconnu : chaine vide attendue"
	return ""

func test_persistance() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/p/q", "Per", "Keep")
	var t2: RefCounted = _tool()
	t2.call("charger")
	if str(t2.call("texte_pour", "/p/q")) != "Per":
		return "persistance : entree attendue"
	return ""

func test_retirer() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("definir", "/r", "x", "y")
	if not t.call("retirer", "/r").begins_with("retire"):
		return "retirer : succes attendu"
	if not t.call("retirer", "/r").begins_with("chemin inconnu"):
		return "retirer deux fois : echec attendu"
	return ""

func test_langue_invalide() -> String:
	_nettoyer()
	var t: RefCounted = _tool()
	t.call("charger")
	t.call("set_langue", "de")
	if str(t.get("langue")) == "de":
		return "langue invalide : refus attendu"
	return ""
