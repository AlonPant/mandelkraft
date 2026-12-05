extends RefCounted

func _uc() -> UpdateChecker:
	var u: UpdateChecker = UpdateChecker.new()
	return u

func test_etat_absent() -> String:
	var u: UpdateChecker = _uc()
	var r: Dictionary = u.etat_fichier("res://inexistant_zz.gd", "marqueur")
	if str(r.get("etat", "")) != "absent":
		return "fichier absent mal signale"
	return ""

func test_etat_obsolete() -> String:
	var u: UpdateChecker = _uc()
	var r: Dictionary = u.etat_fichier("res://project.godot", "marqueur_introuvable_zz")
	if str(r.get("etat", "")) != "obsolete":
		return "marqueur absent non detecte"
	return ""

func test_etat_a_jour() -> String:
	var u: UpdateChecker = _uc()
	var r: Dictionary = u.etat_fichier("res://project.godot", "application")
	if str(r.get("etat", "")) != "a_jour":
		return "marqueur present non detecte"
	return ""

func test_scanner_compte() -> String:
	var u: UpdateChecker = _uc()
	if u.scanner().size() != UpdateChecker.ATTENDUS.size():
		return "scan incomplet"
	return ""

func test_attendus_non_vides() -> String:
	for chemin: String in UpdateChecker.ATTENDUS.keys():
		if str(UpdateChecker.ATTENDUS[chemin]) == "":
			return "marqueur vide dans ATTENDUS"
	return ""

func test_obsoletes_type() -> String:
	var u: UpdateChecker = _uc()
	var obs: PackedStringArray = u.obsoletes()
	for nom: String in obs:
		if nom == "":
			return "nom vide dans obsoletes"
	return ""

func test_rapport_contient_entetes() -> String:
	var u: UpdateChecker = _uc()
	if u.rapport().find("res://main.gd") < 0:
		return "rapport sans main.gd"
	return ""

func test_rapport_conclusion() -> String:
	var u: UpdateChecker = _uc()
	var r: String = u.rapport()
	if r.find("aucune mise a jour requise") < 0 and r.find("obsolete") < 0:
		return "rapport sans conclusion"
	return ""
