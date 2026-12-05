# test todokit - banc v6-66
extends RefCounted

var k2: TodoUi = TodoUi.new()

func test_todo_add() -> String:
	var r: Dictionary = k2.run("todo_add", {"texte": "tache essai"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec todo_add"))
	return ""

func test_todo_done() -> String:
	var setup: Dictionary = k2.run("todo_add;texte=tache essai", {})
	if not bool(setup.get("ok", false)):
		return "setup todo_add;texte=tache essai en echec"
	var r: Dictionary = k2.run("todo_done", {"index": "1"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec todo_done"))
	return ""

func test_todo_list() -> String:
	var r: Dictionary = k2.run("todo_list", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec todo_list"))
	return ""

func test_capacites() -> String:
	var r: Dictionary = k2.run("capacites", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec capacites"))
	if not String(r.get("resultat", "")).contains("plafond"):
		return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"):
		return "err refus"
	if not String(r.get("resultat", "")).contains("taux"):
		return "err taux capacites"
	return ""

func test_version() -> String:
	var r: Dictionary = k2.run("version", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec version"))
	return ""

func test_aide() -> String:
	var r: Dictionary = k2.run("aide", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec aide"))
	return ""

func test_reset() -> String:
	var r: Dictionary = k2.run("reset", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec reset"))
	return ""

func test_action_inconnue() -> String:
	var r: Dictionary = k2.run("inconnu", {})
	if bool(r.get("ok", true)):
		return "outil inconnu accepte"
	return ""

func test_rapport() -> String:
	if k2.rapport() == "":
		return "rapport vide"
	return ""

func test_self_test() -> String:
	return k2.self_test()

func test_stats() -> String:
	var r: Dictionary = k2.run("todo_add", {"texte": "tache essai"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_persistence() -> String:
	k2._sauver()
	var k3: TodoUi = TodoUi.new()
	if not (k2.entrees.size() > 0):
		return "persistence en echec"
	return ""

func test_plafond() -> String:
	for i: int in range(PLAFOND + 2):
		k2.run("todo_add", {"texte": "tache essai"})
	if k2.entrees.size() > PLAFOND:
		return "plafond depasse"
	return ""

func test_taux() -> String:
	var k3: TodoUi = TodoUi.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: TodoUi = TodoUi.new()
	var saut: String = char(10)
	var fp: String = k4.formate_liste("a" + saut + "b", "puce")
	if not (fp == "- a" + saut + "- b"):
		return "err format puce"
	var fn: String = k4.formate_liste("a" + saut + "b", "num")
	if not (fn == "1. a" + saut + "2. b"):
		return "err format num"
	var fj: String = k4.formate_liste("a", "json")
	if not fj.contains("\"a\""):
		return "err format json"
	return ""

func _wipe() -> void:
	DirAccess.remove_absolute(k2.chemin_fichier)

