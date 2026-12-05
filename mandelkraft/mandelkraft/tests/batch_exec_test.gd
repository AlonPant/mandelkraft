extends RefCounted
## tests de BatchExec sur des handlers factices : handlers absents refuses,
## liste vide refusee, sequence reussie, retour arriere au premier echec.

class FakeHandlers extends RefCounted:
	var calls: Array = []
	var fail_on: int = -1
	var files: Dictionary = {}
	func exec(op: Dictionary) -> Dictionary:
		calls.append(op)
		if calls.size() - 1 == fail_on:
			return {"ok": false, "error": "echec simule"}
		return {"ok": true, "error": ""}
	func snapshot(target: String) -> String:
		return str(files.get(target, ""))
	func restore(target: String, content: String) -> Dictionary:
		files[target] = content
		return {"ok": true, "error": ""}

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/batch_exec.gd").new()

func test_handlers_absents() -> String:
	var m: RefCounted = _make()
	var r: Dictionary = m.call("run", [{"outil": "x"}], {})
	if bool(r.get("ok", true)):
		return "des handlers absents devraient etre refusses"
	if not str(r.get("error", "")).contains("handlers"):
		return "l erreur devrait mentionner les handlers"
	return ""

func test_liste_vide() -> String:
	var m: RefCounted = _make()
	var h: FakeHandlers = FakeHandlers.new()
	var r: Dictionary = m.call("run", [], {"exec": Callable(h, "exec"), "snapshot": Callable(h, "snapshot"), "restore": Callable(h, "restore")})
	if bool(r.get("ok", true)):
		return "une liste vide devrait etre refusee"
	if int(h.calls.size()) != 0:
		return "aucune operation ne devrait etre executee"
	return ""

func test_sequence_reussie() -> String:
	var m: RefCounted = _make()
	var h: FakeHandlers = FakeHandlers.new()
	var ops: Array = [{"outil": "a", "target": "res://x.gd"}, {"outil": "b", "target": "res://y.gd"}]
	var r: Dictionary = m.call("run", ops, {"exec": Callable(h, "exec"), "snapshot": Callable(h, "snapshot"), "restore": Callable(h, "restore")})
	if not bool(r.get("ok", false)):
		return "sequence attendue ok : " + str(r.get("error", ""))
	if int(r.get("executed", 0)) != 2:
		return "2 operations executees attendues"
	if bool(r.get("rolled_back", true)):
		return "aucun retour arriere attendu"
	return ""

func test_retour_arriere() -> String:
	var m: RefCounted = _make()
	var h: FakeHandlers = FakeHandlers.new()
	h.fail_on = 1
	var ops: Array = [{"outil": "a", "target": "res://x.gd"}, {"outil": "b", "target": "res://y.gd"}, {"outil": "c", "target": "res://z.gd"}]
	var r: Dictionary = m.call("run", ops, {"exec": Callable(h, "exec"), "snapshot": Callable(h, "snapshot"), "restore": Callable(h, "restore")})
	if bool(r.get("ok", true)):
		return "la sequence devrait echouer a l operation 1"
	if int(r.get("failed_index", -1)) != 1:
		return "failed_index attendu : 1"
	if int(r.get("executed", -1)) != 1:
		return "seule l operation 0 devrait etre comptee executee"
	if not bool(r.get("rolled_back", false)):
		return "un retour arriere est attendu"
	if int(h.calls.size()) != 2:
		return "l operation 2 ne devrait pas avoir ete executee"
	return ""
