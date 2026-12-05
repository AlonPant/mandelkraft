extends RefCounted
## tests de CmdHistory : push + persistance + doublon, navigation,
## completion, cap + effacement. aucun reseau, aucun autoload.

const TMP_HIST: String = "user://tmp_cmd_history_test.txt"

func _fresh() -> RefCounted:
	var ch: RefCounted = load("res://addons/mandelkrafter/ai/ui/cmd_history.gd").new()
	ch.set("history_path", TMP_HIST)
	ch.call("_load_history")
	return ch

func _clean() -> void:
	DirAccess.remove_absolute(TMP_HIST)

func test_push_et_persistance() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	var vide: Dictionary = ch.call("push", "   ")
	if bool(vide.get("ok", false)):
		_clean()
		return "une commande vide devrait etre refusee"
	var r: Dictionary = ch.call("push", "/tests")
	if not bool(r.get("ok", false)):
		_clean()
		return "push attendu ok : " + str(r.get("error", ""))
	var dbl: Dictionary = ch.call("push", "/tests")
	if not bool(dbl.get("ignore", false)):
		_clean()
		return "un doublon consecutif devrait etre ignore"
	var ch2: RefCounted = _fresh()
	var l: Array = ch2.call("list_entries")
	_clean()
	if l.size() != 1 or str(l[0]) != "/tests":
		return "l historique relu devrait contenir /tests seule"
	return ""

func test_navigation() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	ch.call("push", "/tests")
	ch.call("push", "/plan")
	ch.call("push", "/snip")
	ch.call("nav_start", "/t")
	if bool(ch.call("is_navigating")):
		_clean()
		return "la navigation devrait demarrer en bas de pile"
	var p1: String = ch.call("prev")
	var p2: String = ch.call("prev")
	if p1 != "/snip" or p2 != "/plan":
		_clean()
		return "prev devrait remonter l historique, obtenu : " + p1 + " puis " + p2
	var n1: String = ch.call("next")
	var n2: String = ch.call("next")
	_clean()
	if n1 != "/snip":
		return "next devrait redescendre, obtenu : " + n1
	if n2 != "/t":
		return "next devrait rendre le brouillon en bas de pile, obtenu : " + n2
	return ""

func test_completion() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	var vide: Array = ch.call("complete", "  ")
	if vide.size() != 0:
		_clean()
		return "un prefixe vide devrait donner aucune suggestion"
	var cmds: Array = ch.call("complete", "/te")
	ch.call("push", "/tests suite")
	var mix: Array = ch.call("complete", "/te")
	_clean()
	if not cmds.has("/tests"):
		return "la completion devrait proposer /tests"
	if mix.size() < 2 or str(mix[mix.size() - 1]) != "/tests suite":
		return "la completion devrait inclure l historique apres les commandes"
	return ""

func test_cap_et_effacement() -> String:
	_clean()
	var ch: RefCounted = _fresh()
	var i: int = 0
	while i < 205:
		ch.call("push", "cmd_" + str(i))
		i += 1
	var l: Array = ch.call("list_entries")
	if l.size() != 200:
		_clean()
		return "l historique devrait etre plafonne a 200, obtenu : " + str(l.size())
	if str(l[0]) != "cmd_5":
		_clean()
		return "les plus anciennes devraient etre retirees (cmd_5 en tete)"
	var r: Dictionary = ch.call("clear")
	if not bool(r.get("ok", false)) or int(r.get("effacees", 0)) != 200:
		_clean()
		return "clear devrait effacer 200 entrees"
	var ch2: RefCounted = _fresh()
	var l2: Array = ch2.call("list_entries")
	_clean()
	if l2.size() != 0:
		return "l historique devrait etre vide apres clear"
	return ""
