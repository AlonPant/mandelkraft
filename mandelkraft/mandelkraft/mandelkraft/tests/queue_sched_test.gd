
extends SceneTree

# Harnais headless pour QueueSched (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/queue_sched.gd").new()

func _verifier_fifo() -> bool:
	var r: Object = _fabriquer()
	r.pousse("a", 2)
	r.pousse("b", 2)
	var v: Dictionary = r.tire()
	return str(v.get("resultat", {}).get("nom", "")) == "a"

func _verifier_priorite() -> bool:
	var r: Object = _fabriquer()
	r.pousse("a", 2)
	r.pousse("b", 1)
	var v: Dictionary = r.tire()
	return str(v.get("resultat", {}).get("nom", "")) == "b"

func _verifier_ordre_meme_priorite() -> bool:
	var r: Object = _fabriquer()
	r.pousse("x", 2)
	r.pousse("y", 2)
	r.pousse("z", 2)
	var v: Dictionary = r.tire()
	return str(v.get("resultat", {}).get("nom", "")) == "x"

func _verifier_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.tire()
	return not bool(v.get("ok", true))

func _verifier_priorite_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.pousse("m", 5)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.pousse("t" + str(i), 2)
		i += 1
	var v: Dictionary = r.pousse("de_trop", 2)
	return not bool(v.get("ok", true))

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	r.pousse("u", 1)
	r.pousse("v", 3)
	var c: Dictionary = r.compte().get("resultat", {})
	return int(c.get("urgentes", 0)) == 1 and int(c.get("basses", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["fifo", _verifier_fifo],
		["priorite", _verifier_priorite],
		["ordre_meme_priorite", _verifier_ordre_meme_priorite],
		["vide", _verifier_vide],
		["priorite_invalide", _verifier_priorite_invalide],
		["plafond", _verifier_plafond],
		["compte", _verifier_compte],
		["self_test", _verifier_self_test],
	]
	var echecs: int = 0
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("queuesched_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
